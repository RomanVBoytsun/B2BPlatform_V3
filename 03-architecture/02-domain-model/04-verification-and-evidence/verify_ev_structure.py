#!/usr/bin/env python3
"""Structural audit of AH, UC, RV and EV. Not semantic or implementation verification."""
import json
from pathlib import Path
import subprocess
import argparse

BASE = Path(__file__).resolve().parent
DOMAIN = BASE.parent
USE_CASES = DOMAIN / "03-use-cases-and-traceability"
def load(name):
    if name in ("34-uc-appendix-audit.json", "33-uc-passport-index.json"):
        path = USE_CASES / name
    else:
        path = BASE / name
    return json.loads(path.read_text(encoding="utf-8"))
def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--report", type=Path, required=True)
    args = parser.parse_args()
    ah, uc, rv, ev = [load(n) for n in ("34-uc-appendix-audit.json", "33-uc-passport-index.json", "36-rv-acceptance-criteria.json", "37-ev-evidence-plan.json")]
    checks = {}
    for name, data, count in (("AH", ah, 44), ("UC", uc, 78), ("RV", rv, 60), ("EV", ev, 15)):
        ids = [r["id"] for r in data["records"]]
        checks[name+"_count_unique"] = len(ids) == len(set(ids)) == count
    ids = {r["id"] for r in uc["records"]}
    checks["UC_sections"] = all(r["section_count"] == len(r["sections"]) == 15 for r in uc["records"])
    checks["AH_references"] = all(u in ids for r in ah["records"] for u in r["uc"])
    expected = {u: sorted(r["id"] for r in ah["records"] if u in r["uc"]) for u in ah["reverse_uc"]}
    checks["AH_reverse"] = all(sorted(ah["reverse_uc"][u]) == v for u,v in expected.items()) and all(u in expected for r in ah["records"] for u in r["uc"])
    checks["EV_RV"] = all({r["rv"]+"."+str(i) for i in range(1,5)} <= {v["id"] for v in rv["records"]} for r in ev["records"])
    # Compare actual passport rows to the machine-readable index.
    import re
    by_id = {r["id"]: r for r in uc["records"]}
    seen = []
    mismatches = []
    for name in sorted({r["path"] for r in uc["records"]}):
        doc = (DOMAIN / name).read_text(encoding="utf-8")
        for block in re.split(r"^## (?=UC-)", doc, flags=re.M)[1:]:
            uid = block.splitlines()[0].strip()
            seen.append(uid)
            rows = [line.split("|")[1:-1] for line in block.splitlines() if re.match(r"^\| \d+ \|", line)]
            actual = {row[1].strip(): row[2].strip() for row in rows if len(row) == 3}
            rec = by_id.get(uid)
            if not rec or rec["path"] != name or len(rows) != 15 or actual != rec["sections"]:
                mismatches.append(uid)
    checks["UC_MD_JSON_content"] = not mismatches and len(seen) == len(set(seen)) == len(by_id) and set(seen) == set(by_id)
    report = {"commit": subprocess.check_output(["git","rev-parse","HEAD"],cwd=DOMAIN,text=True).strip(), "checks": checks, "passed": all(checks.values()), "scope":"structural only", "unmapped_AH": [u for u,v in expected.items() if not v]}
    args.report.write_text(json.dumps(report,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    print(json.dumps(report,ensure_ascii=False))
    return 0 if report["passed"] else 1
if __name__ == "__main__":
    raise SystemExit(main())
