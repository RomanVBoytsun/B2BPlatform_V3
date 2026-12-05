#!/usr/bin/env python3
"""Read-only architecture validation; Python 3.10+, standard library."""
import argparse
from collections import Counter
import hashlib
import json
import re
import struct
import subprocess
import sys
from pathlib import Path
from urllib.parse import unquote, urlsplit
from xml.etree import ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
DOMAIN = ROOT / "03-architecture/02-domain-model"
DIAGRAMS = DOMAIN.parent / "diagrams"
sys.dont_write_bytecode = True
sys.path.insert(0, str(DOMAIN))
from verify_joining_images import inspect
from verify_md_json import audit_md_json
from verify_navigation import audit_navigation
from verify_traceability_images import audit_traceability_images

def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT)

def load(path):
    return json.loads(path.read_text(encoding="utf-8"))

def blob(raw):
    return hashlib.sha1(b"blob " + str(len(raw)).encode() + b"\0" + raw).hexdigest()

def unique(items, key):
    result = {}
    for item in items:
        k = item[key]
        if k in result:
            raise ValueError("Duplicate " + key + ": " + k)
        result[k] = item
    return result

def audit_images():
    registry = load(DOMAIN / "joining-contract-image-audit.json")
    records = unique(registry["records"], "image")
    report = load(DIAGRAMS / "png/render-report.json")
    renders = unique(report["results"], "image")
    errors, results, names = [], [], set()
    if set(records) != set(renders):
        errors.append("Registry and render image sets differ")
    if report["total"] != len(records) or report["rendered"] != len(records) or report["failed"]:
        errors.append("Render totals inconsistent")
    # The registry includes CT-001 and its related DDD/status documents.
    # Resolve links relative to their actual source, not just CT-001.
    refs = set()
    for source in sorted({rec["source"] for rec in records.values()}):
        owner = (DOMAIN / source).resolve()
        if not owner.is_relative_to(DOMAIN.resolve()) or not owner.exists():
            errors.append("Invalid registry source: " + source)
            continue
        docs = sorted(owner.rglob("*.md")) if owner.is_dir() else [owner]
        for doc in docs:
            for ref in re.findall(r"!\[[^\]]*\]\(([^)]+\.svg)\)", doc.read_text(encoding="utf-8")):
                target = (doc.parent / ref).resolve()
                if target.is_relative_to(DIAGRAMS.resolve()):
                    refs.add("../diagrams/" + target.relative_to(DIAGRAMS.resolve()).as_posix())
    if refs != set(records):
        errors.append("Source SVG references and registry differ: " + repr(sorted(refs ^ set(records))))
    for name, rec in records.items():
        item = {"image": name, "errors": [], "warnings": []}
        e = item["errors"]
        try:
            svg = (DOMAIN / name).resolve()
            if not svg.is_relative_to(DIAGRAMS.resolve()) or svg.suffix != ".svg":
                raise ValueError("Invalid SVG path")
            checked = inspect(svg, rec["blob"])
            e.extend(checked["errors"])
            item["warnings"].extend(checked["warnings"])
            item["svg_blob"] = checked["blob"]
            y = renders[name]
            if y["blob"] != checked["blob"] or y["errors"] or not y["render"].startswith("Rendered"):
                e.append("Stale or failed render evidence")
            png = svg.stem + ".png"
            if y["png"] != png or png in names:
                raise ValueError("Invalid or duplicate PNG name")
            names.add(png)
            raw = (DIAGRAMS / "png" / png).read_bytes()
            if len(raw) < 33 or raw[:16] != b"\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR":
                raise ValueError("Invalid PNG header")
            w, h = struct.unpack(">II", raw[16:24])
            sha, pb = hashlib.sha256(raw).hexdigest(), blob(raw)
            item.update(png=png, png_sha256=sha, png_blob=pb, width=w, height=h)
            root = ET.parse(svg).getroot()
            if sha != y["png_sha256"] or (w,h) != (y["width"],y["height"]):
                e.append("PNG checksum or report dimensions mismatch")
            if (w,h) != (int(float(root.attrib["width"])),int(float(root.attrib["height"]))):
                e.append("SVG/PNG dimensions mismatch")
            visual = rec.get("visual_check", {})
            if visual.get("blob") != checked["blob"]:
                item["warnings"].append("Visual evidence not bound to current SVG")
            if not visual.get("png_blob"):
                item["warnings"].append("Visual evidence missing PNG blob binding")
            elif visual["png_blob"] != pb:
                e.append("Visual evidence PNG blob mismatch")
        except (OSError, ValueError, KeyError, TypeError, ET.ParseError) as exc:
            e.append(str(exc))
        results.append(item)
    return {"total":len(results), "passed":sum(not x["errors"] for x in results),
            "failed":sum(bool(x["errors"]) for x in results), "errors":errors,
            "unregistered_png":sorted(p.name for p in (DIAGRAMS/"png").glob("*.png") if p.name not in names),
            "results":results}

def markdown(path):
    s = path.read_text(encoding="utf-8-sig")
    s = re.sub(r"(?ms)^[ \t]*(\x60{3,}|~{3,})[^\n]*\n.*?^[ \t]*\1[ \t]*$", "", s)
    return re.sub(r"(?s)<!--.*?-->", "", s)

def anchors(path):
    s = markdown(path)
    out = set(re.findall(r'\b(?:id|name)=["\x27]([^"\x27]+)["\x27]',s))
    used = set()
    for heading in re.findall(r"(?m)^ {0,3}#{1,6}\s+(.+?)\s*#*\s*$",s):
        heading = re.sub(r"\[([^\]]+)\]\([^)]+\)",r"\1",heading)
        heading = re.sub(r"<[^>]+>","",heading)
        slug = re.sub(r"[^\w\- ]","",heading.lower()).replace(" ","-")
        candidate, n = slug, 1
        while candidate in used:
            candidate = f"{slug}-{n}"
            n += 1
        used.add(candidate)
        out.add(candidate)
    return out

def audit_links():
    files = [ROOT/p for p in git("ls-files","-z").decode("utf-8").split("\0") if p.lower().endswith(".md")]
    errors, warnings, cache, count = [], [], {}, 0
    for path in files:
        if not path.is_file():
            errors.append({"file":str(path.relative_to(ROOT)), "error":"Missing tracked Markdown"})
            continue
        s = markdown(path)
        links = re.findall(r"!?\[[^\]\n]*\]\(\s*(<[^>]+>|[^)\s]+)",s)
        links += re.findall(r"(?m)^ {0,3}\[[^\]]+\]:\s*(<[^>]+>|[^\s]+)",s)
        for link in links:
            entry = {"file":path.relative_to(ROOT).as_posix(), "target":link}
            try:
                u = urlsplit(link.strip("<>"))
            except ValueError:
                warnings.append(dict(entry,error="Unparsed link"))
                continue
            if u.scheme or u.netloc:
                continue
            count += 1
            target = ((ROOT / unquote(u.path.lstrip("/"))) if u.path.startswith("/") else (path.parent / unquote(u.path))).resolve() if u.path else path
            if not target.is_relative_to(ROOT) or not target.exists():
                errors.append(dict(entry,error="Missing or outside-repository local target"))
            elif u.fragment and target.suffix.lower()==".md":
                if target not in cache:
                    cache[target]=anchors(target)
                if unquote(u.fragment) not in cache[target]:
                    warnings.append(dict(entry,error="Anchor candidate not found; confirm GitHub rendering"))
    return {"markdown_files":len(files),"local_links":count,"errors":errors,"warnings":warnings,
            "scope":"Tracked Markdown, inline links and reference definitions; external URLs excluded; anchors heuristic"}

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--report",type=Path,default=ROOT/"architecture-audit.json")
    args=parser.parse_args()
    report={"schema_version":1,"commit":git("rev-parse","HEAD").decode().strip(),
            "dirty":bool(git("status","--porcelain","--untracked-files=no")),
            "scope":"CT-001 image registry and repository Markdown local links; no visual or semantic approval"}
    try:
        report["images"]=audit_images()
        report["traceability_images"]=audit_traceability_images(DOMAIN)
        report["links"]=audit_links()
        report["md_json"]=audit_md_json(ROOT)
        files=[ROOT/p for p in git("ls-files","-z").decode("utf-8").split("\0") if p.lower().endswith(".md") and (ROOT/p).is_file()]
        report["navigation"]=audit_navigation(ROOT,files,markdown)
        report["passed"]=not(report["dirty"] or report["images"]["failed"] or report["images"]["errors"] or report["links"]["errors"] or report["md_json"]["errors"] or report["traceability_images"]["failed"] or report["traceability_images"]["errors"])
    except (OSError,ValueError,KeyError,TypeError,ET.ParseError,subprocess.CalledProcessError) as exc:
        report.update(passed=False,fatal=str(exc))
    args.report.write_text(json.dumps(report,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    print(json.dumps({k:v for k,v in report.items() if k not in ("images","links","navigation","traceability_images")},ensure_ascii=False))
    if "images" in report:
        print("Images:",report["images"]["passed"],"/",report["images"]["total"])
        for error in report["images"]["errors"]:
            print("Image registry error:",error)
        print("Image warnings:",sum(len(x["warnings"]) for x in report["images"]["results"]))
    if "traceability_images" in report:
        ext=report["traceability_images"]
        print("Traceability SVG:",ext["passed"],"/",ext["total"],"warnings:",ext["warnings"])
        for item in ext["results"]:
            if item["errors"] or item["warnings"]:
                print("Traceability SVG finding:",json.dumps(item,ensure_ascii=False))
        for error in ext["errors"]:
            print("Traceability SVG registry error:",error)
    if "links" in report:
        print("Local links:",report["links"]["local_links"],"errors:",len(report["links"]["errors"]),"warnings:",len(report["links"]["warnings"]))
        for item in report["links"]["errors"][:50]:
            print("Broken local link:", json.dumps(item, ensure_ascii=False))
        target_counts = Counter(item["target"] for item in report["links"]["errors"])
        for target, count in target_counts.most_common(100):
            print("Broken target count:", count, target)
        for item in report["links"]["warnings"][:20]:
            print("Link warning:", json.dumps(item, ensure_ascii=False))
    if "md_json" in report:
        for item in report["md_json"]["errors"][:100]:
            print("MD/JSON error:", item)
    if "navigation" in report:
        nav=report["navigation"]
        print("Navigation:",json.dumps({k:v for k,v in nav.items() if k != "graph"},ensure_ascii=False))
    return 0 if report["passed"] else 1

if __name__=="__main__":
    raise SystemExit(main())
