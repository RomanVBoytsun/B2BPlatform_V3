#!/usr/bin/env python3
"""Render extended SVG inventory with CairoSVG. Rendering is not visual approval."""
import argparse
import hashlib
import html
import json
import struct
import subprocess
from pathlib import Path
from xml.etree import ElementTree as ET
from verify_joining_images import BASE, inspect

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    import cairosvg
    out = args.output.resolve()
    out.mkdir(parents=True, exist_ok=True)
    directory = (BASE / "joining-contract-traceability").resolve()
    registry = json.loads((directory / "image-review.json").read_text(encoding="utf-8"))
    results = []
    cards = []
    for record in registry["records"]:
        path = (BASE / record["image"]).resolve()
        item = {"image": record["image"], "svg_blob": record["blob"], "errors": [],
                "visual_status": "Not Run (Не выполнено)"}
        try:
            if not (path.is_relative_to(directory) or path.parent == (BASE.parent / "diagrams").resolve()) or path.suffix != ".svg":
                raise ValueError("Invalid source path")
            checked = inspect(path, record["blob"])
            if checked["errors"]:
                raise ValueError(str(checked["errors"]))
            svg = ET.parse(path).getroot()
            w, h = float(svg.attrib["width"]), float(svg.attrib["height"])
            if not (0 < w <= 10000 and 0 < h <= 10000):
                raise ValueError("Invalid viewport")
            # Reject external resources and active content in these static diagrams.
            for node in svg.iter():
                if node.tag.rsplit("}", 1)[-1] in ("script", "foreignObject"):
                    raise ValueError("Unsupported active SVG content")
                for key, value in node.attrib.items():
                    if key.rsplit("}", 1)[-1] == "href" and not value.startswith("#"):
                        raise ValueError("External SVG reference")
            png = out / (path.stem + ".png")
            cairosvg.svg2png(bytestring=path.read_bytes(), write_to=str(png), unsafe=False)
            raw = png.read_bytes()
            if raw[:8] != b"\x89PNG\r\n\x1a\n" or len(raw) < 33:
                raise ValueError("Invalid PNG output")
            pw, ph = struct.unpack(">II", raw[16:24])
            if (pw, ph) != (int(w), int(h)):
                raise ValueError(f"PNG dimensions {pw}x{ph} differ from SVG")
            item.update(render_status="Rendered (Визуализировано)", png=png.name,
                        width=pw, height=ph, png_sha256=hashlib.sha256(raw).hexdigest(),
                        png_blob=hashlib.sha1(b"blob "+str(len(raw)).encode()+b"\0"+raw).hexdigest())
            cards.append("<section><h2>"+html.escape(path.name)+"</h2><p>"+html.escape(record["blob"])+"</p><img src='"+html.escape(png.name, quote=True)+"' alt='SVG preview'></section>")
        except Exception as exc:
            item["errors"].append(str(exc))
            item["render_status"] = "Failed (Не пройдено)"
        results.append(item)
        print(path.name, item["render_status"], "; ".join(item["errors"]), flush=True)
    report = {"commit": subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=BASE, text=True).strip(),
              "renderer": "CairoSVG " + cairosvg.__version__, "total": len(results),
              "rendered": sum(not x["errors"] for x in results),
              "failed": sum(bool(x["errors"]) for x in results), "results": results}
    (out / "render-report.json").write_text(json.dumps(report, ensure_ascii=False, indent=2)+"\n", encoding="utf-8")
    (out / "index.html").write_text("<!doctype html><meta charset='utf-8'><title>CT-001 traceability visual review</title><style>body{font:16px Arial;margin:24px;background:#eee}section{background:white;padding:16px;margin-bottom:24px;overflow:auto}img{display:block;max-width:none}</style>"+"".join(cards), encoding="utf-8")
    print(json.dumps({k:v for k,v in report.items() if k!="results"}, ensure_ascii=False))
    return int(bool(report["failed"]))

if __name__ == "__main__":
    raise SystemExit(main())
