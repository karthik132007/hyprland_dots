#!/usr/bin/env python3
"""Typo-tolerant fuzzy matcher for wofi — stdlib only, no deps.

Combines 3 signals so bad spelling still finds the right app:
  1. subsequence score  (ffox -> firefox, like wofi native fuzzy)
  2. SequenceMatcher ratio (handles missing/extra letters)
  3. Damerau-Levenshtein-ish score (handles transpositions: fierfox -> firefox,
     plus substitutions/deletions: chrme -> chrome, vsocde -> vscode)

Usage:
  fuzzy-match.py "query"              # rank .desktop app names for query
  fuzzy-match.py --list               # list all known app names (one per line)
  fuzzy-match.py --best "query"       # print single best match name
  echo -e "Firefox\\nChrome" | fuzzy-match.py --rank "fierfox"
                                      # rank stdin lines for query

Output of default mode: "score\\tName" lines sorted best-first.
Exit 0 always (empty query lists everything unscored).
"""
import configparser
import os
import sys
from difflib import SequenceMatcher
from pathlib import Path


def damerau_levenshtein(a: str, b: str, max_dist: int = 8) -> int:
    """Optimal string alignment distance (Damerau: adjacent transposition = 1).
    Early-exits with max_dist+1 if length diff already exceeds it."""
    if a == b:
        return 0
    la, lb = len(a), len(b)
    if abs(la - lb) > max_dist:
        return max_dist + 1
    if la == 0:
        return lb
    if lb == 0:
        return la
    # only 3 rows needed for OSA
    d0 = list(range(lb + 1))
    d1 = [0] * (lb + 1)
    d2 = [0] * (lb + 1)
    for i in range(1, la + 1):
        d1[0] = i
        ca = a[i - 1]
        for j in range(1, lb + 1):
            cb = b[j - 1]
            cost = 0 if ca == cb else 1
            deletion = d1[j - 1] + 1 if False else d0[j] + 1  # d0[j] = prev row
            insertion = d1[j - 1] + 1
            substitution = d0[j - 1] + cost
            best = deletion if deletion < insertion else insertion
            if substitution < best:
                best = substitution
            # adjacent transposition
            if (
                i > 1
                and j > 1
                and ca == b[j - 2]
                and a[i - 2] == cb
            ):
                t = d2[j - 2] + cost
                if t < best:
                    best = t
            d1[j] = best
        d2, d0, d1 = d0, d1, d2  # rotate: d0=prev, d1=cur, d2=prev-prev
        # early exit if whole row already too big
        if min(d0) > max_dist:
            return max_dist + 1
    return d0[lb]


def subsequence_score(query: str, target: str) -> float:
    """0..1 — how cleanly query is a subsequence of target.
    Rewards consecutive runs + word-boundary + prefix matches."""
    if not query:
        return 0.0
    qi = 0
    score = 0.0
    consec = 0
    first_pos = -1
    for ti, ch in enumerate(target):
        if qi < len(query) and ch == query[qi]:
            if first_pos == -1:
                first_pos = ti
            consec += 1
            # bonus for word start / camel boundary
            if ti == 0 or target[ti - 1] in " -_./":
                score += 3.0
            else:
                score += 1.0 + min(consec, 5) * 0.4
            qi += 1
        else:
            consec = 0
    if qi < len(query):
        return 0.0  # not a subsequence at all
    # normalize by target length, reward early first match
    score = score / max(len(target), 1) * 4.0
    if first_pos == 0:
        score += 1.5
    elif first_pos <= 2:
        score += 0.7
    return min(score, 5.0)


def combined_score(query: str, name: str) -> float:
    """Higher = better. Roughly 0..10."""
    q = query.lower().strip()
    n = name.lower().strip()
    if not q:
        return 0.0
    if q == n:
        return 100.0
    if n.startswith(q):
        return 50.0 + len(q) / max(len(n), 1) * 10.0

    sub = subsequence_score(q, n)  # 0..5
    ratio = SequenceMatcher(None, q, n).ratio()  # 0..1

    # edit-distance similarity on the short strings (name + also generic name)
    dist = damerau_levenshtein(q, n[: max(len(n), len(q) + 4)])
    # allow ~40% of query length as typos, min 1, max 4
    allowed = min(4, max(1, int(len(q) * 0.4) + 1))
    if dist <= allowed:
        edit = (allowed + 1 - dist) / (allowed + 1) * 5.0  # 0..5
    else:
        # still give partial credit for close-ish strings
        edit = max(0.0, (1.0 - dist / max(len(q), len(n), 1)) * 2.0)

    # substring bonus (query contained with 1 typo won't be exact substring,
    # but plain substring should win)
    substr = 2.0 if q in n else 0.0

    return sub * 1.2 + ratio * 3.0 + edit * 1.4 + substr


def load_apps() -> list[dict]:
    """Parse Name/Exec/Icon/Comment/Keywords from .desktop files."""
    dirs = [
        Path(os.path.expanduser("~/.local/share/applications")),
        Path("/usr/share/applications"),
        Path("/usr/local/share/applications"),
    ]
    # flatpak
    dirs += [
        Path(os.path.expanduser("~/.local/share/flatpak/exports/share/applications")),
        Path("/var/lib/flatpak/exports/share/applications"),
    ]
    apps: dict[str, dict] = {}
    for d in dirs:
        if not d.is_dir():
            continue
        for fp in sorted(d.glob("*.desktop")):
            try:
                cp = configparser.ConfigParser(interpolation=None, strict=False)
                cp.optionxform = str  # keep case
                try:
                    text = fp.read_text(encoding="utf-8", errors="ignore")
                except Exception:
                    continue
                cp.read_string(text)
                if "Desktop Entry" not in cp:
                    continue
                e = cp["Desktop Entry"]
                if e.get("NoDisplay", "false").lower() == "true":
                    continue
                if e.get("Hidden", "false").lower() == "true":
                    continue
                name = (e.get("Name") or "").strip()
                if not name or name in apps:
                    continue
                apps[name] = {
                    "name": name,
                    "exec": (e.get("Exec") or "").strip(),
                    "icon": (e.get("Icon") or "").strip(),
                    "comment": (e.get("Comment") or "").strip(),
                    "keywords": (e.get("Keywords") or "").strip(),
                    "file": str(fp),
                }
            except Exception:
                continue
    return sorted(apps.values(), key=lambda a: a["name"].lower())


def rank(query: str, candidates: list[str], limit: int = 0) -> list[tuple[float, str]]:
    scored = [(combined_score(query, c), c) for c in candidates]
    # keep anything with a pulse; threshold scales with query length
    thr = 1.2 if len(query.strip()) <= 3 else 0.9
    scored = [s for s in scored if s[0] >= thr]
    scored.sort(key=lambda t: (-t[0], t[1].lower()))
    return scored[:limit] if limit else scored


def main(argv: list[str]) -> int:
    if "--list" in argv:
        for a in load_apps():
            print(a["name"])
        return 0

    # --rank MODE: read candidates from stdin
    if "--rank" in argv:
        i = argv.index("--rank")
        query = argv[i + 1] if i + 1 < len(argv) else ""
        cands = [l.rstrip("\n") for l in sys.stdin if l.strip()]
        if not query.strip():
            for c in cands:
                print(f"0.00\t{c}")
            return 0
        for s, c in rank(query, cands):
            print(f"{s:.2f}\t{c}")
        return 0

    # --best MODE
    if "--best" in argv:
        i = argv.index("--best")
        query = argv[i + 1] if i + 1 < len(argv) else ""
        apps = load_apps()
        if not query.strip():
            return 1
        # score against "Name + keywords + exec-basename" for recall
        best, best_app = -1.0, None
        for a in apps:
            hay = a["name"]
            s = combined_score(query, hay)
            # small boost if query matches keywords/comment/exec
            ql = query.lower()
            if ql and (
                ql in a["keywords"].lower()
                or ql in a["comment"].lower()
                or ql in os.path.basename(a["exec"].lower().split()[0] if a["exec"] else "")
            ):
                s += 1.5
            if s > best:
                best, best_app = s, a
        thr = 1.2 if len(query.strip()) <= 3 else 0.9
        if best_app is None or best < thr:
            return 1
        print(best_app["name"])
        return 0

    # default: rank installed apps for query, print score\\tName
    query = argv[1] if len(argv) > 1 and not argv[1].startswith("-") else ""
    apps = load_apps()
    names = [a["name"] for a in apps]
    if not query.strip():
        for n in names:
            print(f"0.00\t{n}")
        return 0
    for s, n in rank(query, names):
        print(f"{s:.2f}\t{n}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
