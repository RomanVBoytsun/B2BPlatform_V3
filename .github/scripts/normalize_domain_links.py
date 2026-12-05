#!/usr/bin/env python3
"""One-time normalization of broken local Markdown links after domain-model moves."""
from pathlib import Path
import re
from urllib.parse import urlsplit, unquote

ROOT = Path(__file__).resolve().parents[2]
ALL_FILES = [p.relative_to(ROOT).as_posix() for p in ROOT.rglob("*") if p.is_file()]
FILE_SET = set(ALL_FILES)

def normalize(path):
    parts = []
    for part in path.split("/"):
        if part in ("", "."):
            continue
        if part == "..":
            if parts:
                parts.pop()
        else:
            parts.append(part)
    return "/".join(parts)

def relative(source_dir, target):
    a = source_dir.split("/") if source_dir else []
    b = target.split("/") if target else []
    i = 0
    while i < min(len(a), len(b)) and a[i] == b[i]:
        i += 1
    return "/".join([".."] * (len(a) - i) + b[i:]) or "."

def choose_candidate(raw_path):
    segments = [x for x in unquote(raw_path).replace("\\", "/").split("/") if x not in ("", ".", "..")]
    if not segments:
        return None
    scored = []
    for filename in ALL_FILES:
        parts = filename.split("/")
        n = 0
        while n < min(len(segments), len(parts)) and segments[-1 - n] == parts[-1 - n]:
            n += 1
        if n:
            scored.append((n, filename))
    if not scored:
        return None
    best = max(score for score, _ in scored)
    winners = [filename for score, filename in scored if score == best]
    if len(winners) == 1:
        return winners[0]
    preferred = [x for x in winners if x.startswith("03-architecture/02-domain-model/")]
    return preferred[0] if len(preferred) == 1 else None

def rewrite(text, source_dir):
    fixes = 0
    def replace(match):
        nonlocal fixes
        prefix, raw, suffix = match.group(1), match.group(2), match.group(3)
        wrapped = raw.startswith("<") and raw.endswith(">")
        value = raw[1:-1] if wrapped else raw
        try:
            url = urlsplit(value)
        except ValueError:
            return match.group(0)
        if url.scheme or url.netloc or value.startswith("#") or not url.path:
            return match.group(0)
        path = unquote(url.path)
        resolved = normalize(path.lstrip("/")) if path.startswith("/") else normalize(source_dir + "/" + path)
        if resolved in FILE_SET:
            return match.group(0)
        candidate = choose_candidate(path)
        if not candidate:
            return match.group(0)
        new = relative(source_dir, candidate)
        if url.query:
            new += "?" + url.query
        if url.fragment:
            new += "#" + url.fragment
        if wrapped:
            new = "<" + new + ">"
        fixes += 1
        return prefix + new + suffix

    text = re.sub(r"(\]\()(<[^>]+>|[^)\s]+)(\))", replace, text)
    def replace_reference(match):
        nonlocal fixes
        prefix, raw, suffix = match.group(1), match.group(2), match.group(3)
        wrapped = raw.startswith("<") and raw.endswith(">")
        value = raw[1:-1] if wrapped else raw
        try:
            url = urlsplit(value)
        except ValueError:
            return match.group(0)
        if url.scheme or url.netloc or value.startswith("#") or not url.path:
            return match.group(0)
        path = unquote(url.path)
        resolved = normalize(path.lstrip("/")) if path.startswith("/") else normalize(source_dir + "/" + path)
        if resolved in FILE_SET:
            return match.group(0)
        candidate = choose_candidate(path)
        if not candidate:
            return match.group(0)
        new = relative(source_dir, candidate)
        if url.query:
            new += "?" + url.query
        if url.fragment:
            new += "#" + url.fragment
        if wrapped:
            new = "<" + new + ">"
        fixes += 1
        return prefix + new + suffix

    text = re.sub(r"(?m)^([ \\t]*\\[[^\\]]+\\]:[ \\t]*)(<[^>]+>|[^\\s]+)(.*)$", replace_reference, text)
    return text, fixes

changed = 0
fixes = 0
for path in ROOT.rglob("*.md"):
    relative_path = path.relative_to(ROOT).as_posix()
    source_dir = relative_path.rsplit("/", 1)[0] if "/" in relative_path else ""
    original = path.read_text(encoding="utf-8")
    updated, count = rewrite(original, source_dir)
    if updated != original:
        path.write_text(updated, encoding="utf-8")
        changed += 1
        fixes += count
print(f"Normalized {fixes} local link(s) in {changed} Markdown file(s).")
