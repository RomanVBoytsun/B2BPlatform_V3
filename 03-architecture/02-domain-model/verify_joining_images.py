#!/usr/bin/env python3
"""Read-only CT-001 SVG audit. Run from a checked-out repository.
Exit 1 on structural/version failures; rendering is optional and not visual approval.
"""
import argparse
import hashlib
import json
import re
import sys
from pathlib import Path
from xml.etree import ElementTree as ET

BASE = Path(__file__).resolve().parent
REGISTRY = BASE / "joining-contract-image-audit.json"
SVG = "{http://www.w3.org/2000/svg}"

def inspect(path, expected):
    result = {"image": str(path.relative_to(BASE.parent)), "errors": [], "warnings": []}
    errors = result["errors"]
    raw = path.read_bytes()
    blob = hashlib.sha1(b"blob " + str(len(raw)).encode() + b"\0" + raw).hexdigest()
    result["blob"] = blob
    if blob != expected:
        errors.append("Registry blob mismatch")
    if re.search(br"<!\s*(DOCTYPE|ENTITY)\b", raw, re.I):
        errors.append("DTD/entity declarations are not permitted")
        return result
    root = ET.fromstring(raw)
    if root.tag != SVG + "svg":
        errors.append("Root is not SVG in the SVG namespace")
    try:
        w, h = float(root.attrib["width"]), float(root.attrib["height"])
        x, y, vw, vh = map(float, re.split(r"[\s,]+", root.attrib["viewBox"].strip()))
        if min(w, h, vw, vh) <= 0:
            raise ValueError("Nonpositive size")
        if abs(w / h - vw / vh) > 0.001:
            result["warnings"].append("Viewport and viewBox aspect ratios differ")
    except (KeyError, ValueError) as exc:
        errors.append("Invalid dimensions: " + str(exc))
        x = y = 0
        vw = vh = None
    ids = set()
    refs = set()
    for node in root.iter():
        ident = node.get("id")
        if ident:
            if ident in ids:
                errors.append("Duplicate id: " + ident)
            ids.add(ident)
        for name, value in node.attrib.items():
            refs.update(re.findall(r"url\(\s*#([^\s)]+)\s*\)", value))
            if name.endswith("href") and value.startswith("#"):
                refs.add(value[1:])
        if node.tag == SVG + "text" and vw is not None:
            try:
                tx, ty = float(node.attrib["x"]), float(node.attrib["y"])
                if not (x <= tx <= x + vw and y <= ty <= y + vh):
                    result["warnings"].append("Text anchor outside viewBox: " + "".join(node.itertext()))
            except (KeyError, ValueError):
                pass
    errors.extend("Missing local reference: " + ref for ref in sorted(refs - ids))
    return result

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--report", type=Path, help="Write JSON report")
    parser.add_argument("--render-dir", type=Path, help="Optional PNG rendering using CairoSVG")
    args = parser.parse_args()
    if args.render_dir:
        import cairosvg
        args.render_dir.mkdir(parents=True, exist_ok=True)
    records = json.loads(REGISTRY.read_text(encoding="utf-8"))["records"]
    results = []
    seen = set()
    for record in records:
        image = record["image"]
        path = (BASE / image).resolve()
        try:
            if not path.is_relative_to((BASE.parent / "diagrams").resolve()):
                raise ValueError("Path outside diagrams directory")
            item = inspect(path, record["blob"])
            if path in seen:
                item["errors"].append("Duplicate registry path")
            seen.add(path)
            if args.render_dir and not item["errors"]:
                try:
                    cairosvg.svg2png(url=str(path), write_to=str(args.render_dir / (path.stem + ".png")))
                    item["render"] = "Rendered; manual visual review required"
                except Exception as exc:
                    item["errors"].append("Render error: " + str(exc))
        except (OSError, ValueError, ET.ParseError) as exc:
            item = {"image": image, "errors": [str(exc)], "warnings": []}
        results.append(item)
    report = {"total": len(results), "passed": sum(not i["errors"] for i in results),
              "failed": sum(bool(i["errors"]) for i in results), "results": results}
    output = json.dumps(report, ensure_ascii=False, indent=2)
    if args.report:
        args.report.write_text(output + "\n", encoding="utf-8")
    print(output)
    return int(bool(report["failed"]))

if __name__ == "__main__":
    sys.exit(main())
