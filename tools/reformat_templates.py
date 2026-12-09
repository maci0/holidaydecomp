#!/usr/bin/env python3
"""Write a patch_gen_tree spec that reformats Pascal template bodies without changing a token.

    uv run python tools/reformat_templates.py SPEC.json "why" BODY.pas [BODY.pas ...]
    uv run python tools/patch_gen_tree.py SPEC.json

Each BODY.pas holds the new text of one routine body in
`tools/pascal_templates/routines.py`; its first line must equal the first line
of exactly one raw template body (`r\"\"\"<line>`). The spec is written only if every
old and new body has the same Pascal token stream: identifiers, literals,
symbols and compiler directives in order, with whitespace inside comments
collapsed. Layout (indentation, line breaks, spaces) is the only change that
passes, so DCC sees the same program. Rebuild both editions and compare them
with the originals afterwards; this check does not replace that.

Exit status: 0 spec written, 1 refused (header not unique, token mismatch).
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TEMPLATES = ROOT / "tools/pascal_templates/routines.py"
TOKEN = re.compile(
    r"""(?P<comment>\{[^}]*\}|\(\*.*?\*\)|//[^\n]*)
      |(?P<string>(?:'[^']*')+|\#\$?[0-9A-Fa-f]+)
      |(?P<word>[A-Za-z_][A-Za-z0-9_]*|\$[0-9A-Fa-f]+|\d+(?:\.\d+)?(?:[eE][+-]?\d+)?)
      |(?P<symbol>:=|<>|<=|>=|\.\.|\S)""",
    re.X | re.S,
)


def tokens(text: str) -> list[str]:
    """Pascal tokens of *text*; comment and directive text with whitespace collapsed."""
    return [" ".join(m.group().split()) if m.lastgroup == "comment" else m.group()
            for m in TOKEN.finditer(text)]


def replacement(template: str, new: str) -> dict[str, str]:
    """The patch replacement turning the template body that *new* reformats into *new*."""
    opener = 'r"""' + new.split("\n", 1)[0] + "\n"
    if template.count(opener) != 1:
        raise ValueError(f"header occurs {template.count(opener)} times: {opener[4:].strip()}")
    start = template.index(opener) + len('r"""')
    old = template[start:template.index('"""', start)]
    before, after = tokens(old), tokens(new)
    if before != after:
        at = next((i for i, pair in enumerate(zip(before, after)) if pair[0] != pair[1]),
                  min(len(before), len(after)))
        raise ValueError(f"token {at} differs: {before[at - 2:at + 3]} became {after[at - 2:at + 3]}")
    return {"anchor": old, "replacement": new}


def main() -> int:
    if len(sys.argv) < 4:
        print(__doc__)
        return 1
    spec, why, bodies = Path(sys.argv[1]), sys.argv[2], [Path(p) for p in sys.argv[3:]]
    template = TEMPLATES.read_text()
    replacements = []
    for body in bodies:
        try:
            replacements.append(replacement(template, body.read_text().rstrip("\n")))
        except ValueError as error:
            print(f"{body.name}: {error}")
            return 1
        print(f"{body.name}: {len(tokens(replacements[-1]['anchor']))} tokens unchanged")
    spec.write_text(json.dumps({"why": why, "replacements": replacements}, indent=1) + "\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
