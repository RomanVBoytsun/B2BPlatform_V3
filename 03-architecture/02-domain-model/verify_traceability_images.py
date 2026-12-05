"""Extended CT-001 image audit, using the existing SVG validator."""
import json
from xml.etree import ElementTree as ET
from pathlib import Path
from verify_joining_images import inspect

def audit_traceability_images(domain):
    directory = (domain / "joining-contract-traceability").resolve()
    registry = json.loads((directory / "image-review.json").read_text(encoding="utf-8"))
    shared = (domain.parent / "diagrams").resolve()
    original = json.loads((domain / "joining-contract-image-audit.json").read_text(encoding="utf-8"))
    original_paths = {(domain / r["image"]).resolve() for r in original["records"]}
    results, errors, seen = [], [], set()
    expected_shared = set()
    import re
    for doc in directory.rglob("*.md"):
        for ref in re.findall(r"!\[[^\]]*\]\(([^)]+\.svg)\)", doc.read_text(encoding="utf-8")):
            target = (doc.parent / ref).resolve()
            if target.parent == shared and target not in original_paths:
                expected_shared.add(target)
    for record in registry["records"]:
        name = record["image"]
        path = (domain / name).resolve()
        if not (path.is_relative_to(directory) or path.parent == shared) or path.suffix != ".svg" or path in seen or path in original_paths:
            errors.append("Invalid or duplicate registry path: " + name)
            continue
        seen.add(path)
        try:
            result = inspect(path, record["blob"])
            result["image"] = name
        except (OSError, ValueError, ET.ParseError) as exc:
            result = {"image": name, "errors": [str(exc)], "warnings": []}
        results.append(result)
    actual = set(directory.rglob("*.svg")) | expected_shared
    if actual != seen:
        errors.append("Registry and directory differ: " + str(sorted(str(p) for p in actual ^ seen)))
    return {"total": len(results), "passed": sum(not r["errors"] for r in results),
            "failed": sum(bool(r["errors"]) for r in results), "errors": errors,
            "warnings": sum(len(r["warnings"]) for r in results), "results": results,
            "scope": "Structural and blob checks; rendering and visual/semantic approval not established"}
