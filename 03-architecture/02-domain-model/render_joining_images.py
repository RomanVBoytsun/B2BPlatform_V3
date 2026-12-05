#!/usr/bin/env python3
"""Render CT-001 SVGs in local Microsoft Edge, without extra Python packages.
Outputs are evidence of rendering, not manual visual approval.
"""
import argparse
import hashlib
import json
import os
import re
import shutil
import struct
import subprocess
import tempfile
from pathlib import Path
from xml.etree import ElementTree as ET
from verify_joining_images import BASE, REGISTRY, inspect

def edge_path(explicit):
    candidates = [explicit, shutil.which("msedge")]
    for env in ("ProgramFiles(x86)", "ProgramFiles", "LOCALAPPDATA"):
        if os.environ.get(env):
            candidates.append(str(Path(os.environ[env]) / "Microsoft/Edge/Application/msedge.exe"))
    for candidate in candidates:
        if candidate and Path(candidate).is_file():
            return str(Path(candidate).resolve())
    raise SystemExit("Microsoft Edge not found. Pass --edge with full executable path.")

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--edge")
    parser.add_argument("--output", type=Path, default=Path("svg-visual-audit"))
    parser.add_argument("--start", type=int, default=1)
    parser.add_argument("--limit", type=int)
    parser.add_argument("--scope", choices=("original", "traceability", "all"), default="original")
    args = parser.parse_args()
    if args.start < 1 or (args.limit is not None and args.limit < 1):
        parser.error("--start and --limit must be positive")
    edge = edge_path(args.edge)
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    records = json.loads(REGISTRY.read_text(encoding="utf-8"))["records"]
    extra = BASE / "joining-contract-traceability/image-review.json"
    if args.scope != "original":
        extended = json.loads(extra.read_text(encoding="utf-8"))["records"]
        records = extended if args.scope == "traceability" else records + extended
    results = []
    with tempfile.TemporaryDirectory(prefix="ct001-edge-") as temp:
        temp = Path(temp)
        for index, rec in enumerate(records[args.start-1:None if args.limit is None else args.start-1+args.limit], args.start):
            path = (BASE / rec["image"]).resolve()
            item = {"index": index, "image": rec["image"], "blob": rec["blob"], "errors": [], "visual": "Not Run (Не выполнено)"}
            png = output / (path.stem + ".png")
            try:
                if not (path.is_relative_to((BASE.parent / "diagrams").resolve()) or path.parent == (BASE / "joining-contract-traceability").resolve()):
                    raise ValueError("Path outside diagrams directory")
                check = inspect(path, rec["blob"])
                if check["errors"]:
                    raise ValueError(str(check["errors"]))
                root = ET.parse(path).getroot()
                w, h = int(float(root.attrib["width"])), int(float(root.attrib["height"]))
                if not (0 < w <= 10000 and 0 < h <= 10000):
                    raise ValueError("Unsupported viewport")
                # Render the verified SVG directly, with an isolated browser profile.
                png.unlink(missing_ok=True)
                run = subprocess.run([edge, "--headless=new", "--disable-gpu",
                    "--no-first-run", "--no-default-browser-check",
                    "--disable-background-networking", "--force-device-scale-factor=1",
                    "--user-data-dir=" + str(temp / "profile"),
                    "--window-size=" + str(w) + "," + str(h),
                    "--screenshot=" + str(png), path.as_uri()],
                    capture_output=True, timeout=60)
                if run.returncode or not png.is_file():
                    raise RuntimeError("Edge render failed: " + run.stderr.decode(errors="replace")[-500:])
                raw = png.read_bytes()
                if raw[:8] != b"\x89PNG\r\n\x1a\n" or len(raw) < 33:
                    raise ValueError("Invalid PNG output")
                pw, ph = struct.unpack(">II", raw[16:24])
                if (pw, ph) != (w, h):
                    raise ValueError(f"PNG dimensions {pw}x{ph} differ from expected {w}x{h}")
                item.update(render="Rendered (Визуализировано)", png=png.name,
                            width=pw, height=ph, png_sha256=hashlib.sha256(raw).hexdigest())
            except (OSError, ValueError, RuntimeError, ET.ParseError, subprocess.TimeoutExpired) as exc:
                item["errors"].append(str(exc))
                item["render"] = "Failed (Не пройдено)"
            results.append(item)
            print(f"{index}/{len(records)} {path.name}: {item['render']}", flush=True)
    report = {"total": len(results), "rendered": sum(not x["errors"] for x in results),
              "failed": sum(bool(x["errors"]) for x in results), "results": results}
    (output / "render-report.json").write_text(json.dumps(report, ensure_ascii=False, indent=2)+"\n", encoding="utf-8")
    # A local review gallery retains original dimensions; no external resources.
    import html
    cards = []
    for item in results:
        if not item["errors"]:
            cards.append("<section><h2>"+html.escape(str(item["index"])+" — "+item["image"])+"</h2><p>SHA: "+html.escape(item["blob"])+"</p><img src='"+html.escape(item["png"], quote=True)+"' alt='SVG preview'></section>")
    (output / "index.html").write_text("<!doctype html><meta charset='utf-8'><title>CT-001 visual review</title><style>body{font:16px Arial;margin:24px;background:#eee}section{background:white;padding:16px;margin-bottom:24px;overflow:auto}h2{font-size:18px}p{font:12px monospace}img{display:block;max-width:none}</style>"+"".join(cards), encoding="utf-8")
    print(json.dumps({k:v for k,v in report.items() if k!="results"}, ensure_ascii=False))
    return int(bool(report["failed"]))

if __name__ == "__main__":
    raise SystemExit(main())
