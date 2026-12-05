#!/usr/bin/env python3
"""Reject links to GitHub repositories other than this repository."""
from pathlib import Path
from urllib.parse import urlsplit
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
CANONICAL = ("RomanVBoytsun", "B2BPlatform_V3")
TEXT_SUFFIXES = {".md", ".mdx", ".yml", ".yaml", ".json", ".dsl", ".txt", ".py", ".svg", ".html", ".xml", ".sh", ".toml", ".cs", ".csproj", ".sln", ".ts", ".tsx", ".js", ".jsx", ".css"}
URL_RE = re.compile(r"https?://[^\s<>\x22']+")
SSH_RE = re.compile(r"(?:git@|ssh://git@)github\.com[:/]([^/\s:]+)/([^/\s]+?)(?:\.git)?(?:$|[\s\x22'])")

def repo_from_url(value):
    value = value.rstrip(".,;:!?)]}")
    try:
        u = urlsplit(value)
    except ValueError:
        return None
    host = (u.hostname or "").lower()
    parts = [p for p in u.path.split("/") if p]
    if host in {"github.com", "www.github.com", "raw.githubusercontent.com"} and len(parts) >= 2:
        return parts[0], parts[1].removesuffix(".git")
    if host == "api.github.com" and len(parts) >= 3 and parts[0] == "repos":
        return parts[1], parts[2].removesuffix(".git")
    return None

def main():
    tracked = subprocess.check_output(["git", "ls-files", "-z"], cwd=ROOT).decode("utf-8").split("\0")
    errors = []
    scanned = 0
    for name in filter(None, tracked):
        path = ROOT / name
        if path.suffix.lower() not in TEXT_SUFFIXES or not path.is_file():
            continue
        scanned += 1
        try:
            content = path.read_text(encoding="utf-8-sig")
        except UnicodeDecodeError:
            continue
        for match in URL_RE.finditer(content):
            repo = repo_from_url(match.group(0))
            if repo and repo != CANONICAL:
                errors.append((name, repo, match.group(0)))
        for match in SSH_RE.finditer(content):
            repo = (match.group(1), match.group(2))
            if repo != CANONICAL:
                errors.append((name, repo, match.group(0)))
    print(f"Scanned text files: {scanned}")
    if errors:
        for name, repo, url in errors:
            print(f"External repository link: {name}: {repo[0]}/{repo[1]}: {url}")
        print(f"FAILED: {len(errors)} link(s) to other repositories")
        return 1
    print("PASSED: no links to other GitHub repositories")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
