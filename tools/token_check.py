#!/usr/bin/env python3
"""Report exact tokens a prose edit dropped.

Compares each changed Markdown or Python file against a git ref and lists code
spans, link targets, hex values, segment:offset addresses and numbers that occur
fewer times in the working tree than at the ref. Exit 1 when any are missing.
Moved facts pass; a dropped address, count, path or link does not. Counts are
compared, so deleting a repeat of a token still stated elsewhere in the file is
also listed: review each entry and restore the ones whose fact is gone.

    uv run python tools/token_check.py [--base HEAD] [PATH ...]
"""

from __future__ import annotations

import argparse
import re
import subprocess
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SUFFIXES = {".md", ".py"}
# code span; may wrap lines but never crosses a blank line, as in Markdown
SPAN = re.compile(r"``(?:[^\n]|\n(?!\s*\n))+?``|`(?:[^`\n]|\n(?!\s*\n))+`")
ATOM = re.compile(
    r"\]\([^)\s]+\)"                 # link target
    r"|\b\d+:0x[0-9A-Fa-f]+\b"        # segment:offset
    r"|\b0x[0-9A-Fa-f]+\b"            # hex
    r"|\b\d[\d,.]*\d\b|\b\d\b"        # decimal number
)
WRAP = re.compile(r"\s*\n\s*(?:#:?\s*)?")  # line break plus any comment marker


def tokens(text: str) -> Counter[str]:
    """Code spans (whitespace-normalized, so reflowing passes) plus atoms anywhere, spans included."""
    spans = (WRAP.sub(" ", span) for span in SPAN.findall(text))
    return Counter(spans) + Counter(ATOM.findall(text))


def missing(old: str, new: str) -> Counter[str]:
    return tokens(old) - tokens(new)


def git(*args: str) -> str:
    # git has no in-process API without adding a dependency
    return subprocess.run(["git", *args], cwd=ROOT, check=True, capture_output=True, text=True).stdout


def changed(base: str) -> list[str]:
    return [p for p in git("diff", "--name-only", base, "--").splitlines() if Path(p).suffix in SUFFIXES]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--base", default="HEAD", help="git ref to compare against (default HEAD)")
    parser.add_argument("paths", nargs="*", help="files to check (default: changed .md/.py files)")
    args = parser.parse_args()
    failed = False
    for path in args.paths or changed(args.base):
        file = ROOT / path
        try:
            old = git("show", f"{args.base}:{path}")
        except subprocess.CalledProcessError:
            continue  # new at the working tree: nothing to lose
        new = file.read_text() if file.exists() else ""
        lost = missing(old, new)
        if lost:
            failed = True
            print(f"{path}: " + ", ".join(f"{t} x{n}" for t, n in sorted(lost.items())))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
