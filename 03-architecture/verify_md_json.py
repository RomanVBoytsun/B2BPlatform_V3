"""FIN-03: structural checks, not full semantic equivalence."""
import json
import re

def audit_md_json(root):
    domain = root / "03-architecture/02-domain-model/joining-contract-traceability"
    paths = sorted(domain.rglob("*.json")) + [root / "08-development/02-proof-of-concept/poc-audit.json"]
    errors, results = [], []
    def walk(x):
        if isinstance(x, dict):
            yield x
            for v in x.values():
                yield from walk(v)
        elif isinstance(x, list):
            for v in x:
                yield from walk(v)
    def unique(ids):
        return len(ids) == len(set(ids))
    def token_present(value, text):
        return bool(re.search(r"(?<![\w-])" + re.escape(value) + r"(?![\w-])", text))
    for path in paths:
        md = path.with_suffix(".md")
        if not md.exists():
            continue
        data = json.loads(path.read_text(encoding="utf-8"))
        text = md.read_text(encoding="utf-8")
        name = path.stem
        issues = []
        rows = list(walk(data))
        criteria = [r for r in rows if isinstance(r.get("criterion"), str)]
        if "Режим MD/JSON:" not in text:
            issues.append("Missing representation mode")
        if name.startswith("td-"):
            topics = data["topics"]
            if len(topics) != 9 or not unique([r["id"] for r in topics]):
                issues.append("Invalid topic count or duplicate topic")
            header = text.split("\n\n")[2]
            if data["detail_status"] not in header or data["status"] not in header:
                issues.append("Header status mismatch")
            # Require a criterion or topic title in the row of its own ID.
            table_rows = [list(map(str.strip, line.split("|")[1:-1]))
                          for line in text.splitlines() if line.startswith("|")]
            def row_matches(identifier, value):
                return any(cells and cells[0] == identifier and value in cells[1:]
                           for cells in table_rows)
            for topic in topics:
                if not row_matches(topic["id"], topic["title"]):
                    issues.append("Topic row mismatch: " + topic["id"])
            for row in criteria:
                if isinstance(row.get("id"), str):
                    if not row_matches(row["id"], row["criterion"]):
                        issues.append("Criterion row mismatch: " + row["id"])
                elif row["criterion"] not in text:
                    issues.append("Criterion text absent: " + str(row.get("id")))
            # IDs are unique within definition collections; references may repeat.
            for row in rows:
                if isinstance(row.get("id"), str) and not token_present(row["id"], text):
                    issues.append("ID absent: " + row["id"])
        if name in ("traceability", "residual-guarantees"):
            ids = [r["rule_id"] for r in data["records"]]
            if set(ids) != {"JC-" + str(i).zfill(2) for i in range(1, 511)} or len(ids) != 510:
                issues.append("Invalid JC set")
            if name == "traceability" and not set(ids) <= set(re.findall(r"\bJC-\d+\b", text)):
                issues.append("JC absent from Markdown")
        if name == "residual-guarantees":
            review = data["sufficiency_review"]
            # The Markdown file is a summary view; detailed CT-V and SC-V indexes remain JSON-only.
            for entries, count in [(review["proposed_checks"], 74), (review["control_crosswalk"]["records"], 100)]:
                ids = [r["id"] for r in entries]
                if len(ids) != count or not unique(ids):
                    issues.append("Invalid residual index")
        if name == "poc-audit":
            ids = [s["id"] for r in data["records"] for s in r["scenarios"]]
            if len(data["records"]) != 8 or len(ids) != 95 or not unique(ids):
                issues.append("Invalid PoC count or duplicate scenario")
            if any(not token_present(i, text) for i in ids):
                issues.append("Scenario absent from index")
        if name in ("ddd-audit", "security-audit", "transaction-audit", "technical-decisions"):
            ids = [r["id"] for r in data["records"]]
            if not unique(ids) or any(not token_present(i, text) for i in ids):
                issues.append("Invalid primary record index")
        # Compare the documented representation, rather than requiring overview
        # documents to reproduce all machine-only fields.
        table = [list(map(str.strip, line.split("|")[1:-1]))
                 for line in text.splitlines() if line.startswith("|")]
        expected, pattern, columns = [], None, []
        if name == "traceability":
            expected = [[r["rule_id"], "; ".join(r["scenario_references"]),
                         "; ".join(r["acceptance_criteria"]), "; ".join(r["verification_methods"]),
                         r["coverage_status"], r["verification_status"]] for r in data["records"]]
            pattern, columns = r"JC-\d+", [0, 2, 3, 4, 6, 7]
        elif name == "residual-guarantees":
            expected = [[str(r[k]) for k in ("group_id", "total", "both", "control_only",
                         "poc_only", "neither")] for r in data["groups"]]
            pattern, columns = r"TG-\d+", list(range(6))
        elif name == "technical-decisions":
            expected = [[r["id"], r["title"], r["audit_priority"], ", ".join(r["scope_group_ids"]),
                         "; ".join(r["open_topics"]), r["closure_criteria"], r["blocked_scope"]]
                        for r in data["records"]]
            pattern, columns = r"TD-\d+", list(range(7))
        elif name == "transaction-audit":
            expected = [[r["id"], r["pair"], r["expected"], r["logical_coordination_scope"],
                         ", ".join(r["ctv_ids"]) + " / " + ", ".join(r["td_ids"]), r["evidence_plan"]]
                        for r in data["records"]]
            pattern, columns = r"TX-\d+", list(range(6))
        elif name == "final-audit":
            expected = [[r["id"], r["title"]] for r in data["records"]]
            pattern, columns = r"FN-\d+", [0, 1]
        elif name == "poc-audit":
            expected = [[r["id"], r["original_criterion"]] for r in data["records"]]
            pattern, columns = r"PoC-\d+", [0, 1]
        if pattern:
            for row in expected:
                if not any(len(cells) > max(columns) and
                           all(cells[col] == value for col, value in zip(columns, row))
                           for cells in table):
                    issues.append("Primary row mismatch: " + row[0])
            extra = {cells[0] for cells in table if cells and re.fullmatch(pattern, cells[0])}
            extra -= {row[0] for row in expected}
            for identifier in sorted(extra):
                issues.append("Unregistered primary row: " + identifier)
        if name in ("security-audit", "ddd-audit"):
            pattern = r"ST-\d+\.\d+" if name == "security-audit" else r"DD-\d+\.\d+"
            for row in data["checks"]:
                values = [row["criterion"]] if name == "ddd-audit" else [row["operation"], row["condition"]]
                # Security uses either separate columns, a combined "operation: condition"
                # cell, or a single cell when operation and condition are identical.
                combined = ": ".join(values)
                if not any(cells and cells[0] == row["id"] and
                           (all(v in cells[1:] for v in values) or combined in cells[1:])
                           for cells in table):
                    issues.append("Audit check row mismatch: " + row["id"])
            extra = {cells[0] for cells in table if cells and re.fullmatch(pattern, cells[0])}
            for identifier in sorted(extra - {row["id"] for row in data["checks"]}):
                issues.append("Unregistered audit check: " + identifier)
        errors.extend(name + ": " + i for i in issues)
        results.append({"pair":name,"criterion_fields":len(criteria),"errors":issues})
    if len(results) != 19:
        errors.append("Expected 19 CT-001 Markdown/JSON pairs; image-review.json is intentionally JSON-only")
    return {"pairs":len(results),"errors":errors,"results":results,"scope":"Structural subset; not semantic equivalence or technical verification"}
