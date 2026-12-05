"""Read-only Markdown navigation graph; unreachable pages are review candidates."""
import re
from collections import deque
from urllib.parse import unquote, urlsplit

def audit_navigation(root, files, markdown):
    nodes = {p.relative_to(root).as_posix(): p for p in files}
    edges = {name: set() for name in nodes}
    external = {}
    for name, path in nodes.items():
        text = markdown(path)
        refs = re.findall(r"(?<!!)\[[^\]\n]*\]\(\s*(<[^>]+>|[^)\s]+)", text)
        refs += re.findall(r"(?m)^ {0,3}\[[^\]]+\]:\s*(<[^>]+>|[^\s]+)", text)
        for ref in refs:
            try:
                u = urlsplit(ref.strip("<>"))
            except ValueError:
                continue
            if u.scheme or u.netloc:
                if u.scheme in ("http", "https"):
                    external.setdefault(u.geturl(), set()).add(name)
                continue
            if not u.path:
                continue
            target = (root / unquote(u.path.lstrip("/")) if u.path.startswith("/") else path.parent / unquote(u.path)).resolve()
            if target.is_dir():
                target = target / "README.md"
            if not target.is_relative_to(root):
                continue
            key = target.relative_to(root).as_posix()
            if key in nodes and key != name:
                edges[name].add(key)
    incoming = {name: set() for name in nodes}
    for name, targets in edges.items():
        for target in targets:
            incoming[target].add(name)
    reached = set()
    queue = deque(["README.md"] if "README.md" in nodes else [])
    while queue:
        name = queue.popleft()
        if name not in reached:
            reached.add(name)
            queue.extend(sorted(edges[name] - reached))
    return {
        "documents": len(nodes),
        "directed_edges": sum(map(len, edges.values())),
        "reachable_from_root": len(reached),
        "unreachable": sorted(set(nodes) - reached),
        "no_incoming": sorted(n for n in nodes if n != "README.md" and not incoming[n]),
        "no_outgoing": sorted(n for n in nodes if not edges[n]),
        "external_url_count": len(external),
        "external_urls": [{"url": u, "sources": sorted(s)} for u, s in sorted(external.items())],
        "graph": [{"path": n, "incoming": sorted(incoming[n]), "outgoing": sorted(edges[n])} for n in sorted(nodes)],
        "scope": "Tracked Markdown inline links and reference definitions; external URLs inventoried only; unreachable pages require review, not automatic deletion."
    }
