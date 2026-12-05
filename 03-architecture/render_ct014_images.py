#!/usr/bin/env python3
"""Render CT-014 SVGs to PNG and report source hashes; visual approval is separate."""
import argparse
import hashlib
import json
from pathlib import Path
from xml.etree import ElementTree as ET

import cairosvg

ROOT = Path(__file__).resolve().parents[1]
DIAGRAMS = ROOT / "02-architecture" / "diagrams"

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=Path("ct014-render"))
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    results = []
    for source in sorted(DIAGRAMS.glob("ct-014-*.svg")):
        raw = source.read_bytes()
        target = args.output / (source.stem + ".png")
        entry = {"source": source.name, "sha256": hashlib.sha256(raw).hexdigest(),
                 "visual": "Not Run"}
        try:
            ET.fromstring(raw)
            target.unlink(missing_ok=True)
            cairosvg.svg2png(bytestring=raw, write_to=str(target))
            png = target.read_bytes()
            if not png.startswith(b"\x89PNG\r\n\x1a\n"):
                raise ValueError("Invalid PNG signature")
            entry.update(render="Rendered", png=target.name,
                         png_sha256=hashlib.sha256(png).hexdigest())
        except Exception as exc:
            entry.update(render="Failed", error=str(exc))
        results.append(entry)
    failed = sum(r["render"] == "Failed" for r in results)
    report = {"total": len(results), "rendered": len(results) - failed,
              "failed": failed, "results": results}
    (args.output / "render-report.json").write_text(json.dumps(report, indent=2), encoding="utf-8")
    print(json.dumps({k: report[k] for k in ("total", "rendered", "failed")}))
    return 1 if failed or not results else 0

if __name__ == "__main__":
    raise SystemExit(main())
