#!/usr/bin/env python3
"""Export the original Win16 decompilation without the added features.

    uv run --frozen python tools/export_original.py [--no-build] DIRECTORY

Resolves the FEATURES conditionals in the Pascal source, keeps the units
HOLIDAY.DPR still reaches or the function metadata names, and adds the files in
INCLUDED. DIRECTORY must be new or empty. Fails when feature text is left.
Unless --no-build is given, a copy of the export then builds both editions and
compares them with the original hashes.
"""
from __future__ import annotations

import argparse
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

from pascal_source import CONDITIONAL

ROOT = Path(__file__).resolve().parent.parent
TEMPLATES = "tools/original"
FEATURES = {"HD", "HD_WIN32", "MULTIPLAYER", "FREE_DATA", "FREE_TERRAIN_PASS", "BILINGUAL", "FILM_END_CHECK"}
INCLUDED = (
    ".gitignore", ".python-version", "pyproject.toml", "uv.lock", "original/README.md", "layout/main",
    "rebrew-project.toml", "rebrew-functions.toml", "rebrew-data.toml",
    "src/main", "src/data", "src/forms", "src/runtime", "src/english", "src/uninst", "src/holiuvbe",
    "tools/prepare_build_inputs.py", "tools/gen_forms.py", "tools/unit_names.py",
    "tools/optimize_executable.py", "tools/build_holiuvbe.py",
    "docs/native-format.md", "docs/game-binaries.md", "docs/units.md", "docs/source-layout.md", "docs/forms.md",
    "docs/game-model.md", "docs/data-ownership.md", "docs/calling-convention.md", "docs/codegen-patterns.md",
    "docs/codegen-walls.md", "docs/findings.md", "docs/evidence",
)
EXCLUDED = {"src/data/free-data-icon.json"}
LINE_LIMIT = 120
PASCAL = {".PAS", ".DPR", ".INC"}
FEATURE_TEXT = re.compile(r"\b(?:HD|HD_WIN32|LAN|MULTIPLAYER|FREE_DATA|FREE_TERRAIN_PASS|BILINGUAL|FILM_END_CHECK)\b|(?i:multiplayer|bilingual|free[-_ ]data)")
LINK = re.compile(r"\[([^\]]*)\]\(([^)#\s]+)(#[^)\s]*)?\)")


def strip_features(text: str) -> str:
    """Resolve the FEATURES conditionals as undefined and remove the lines they leave empty."""
    parts: list[str] = []
    stack: list[bool | None] = []  # None: a conditional that stays
    at = 0

    def keep(end: int) -> None:
        if False not in stack:
            parts.append(text[at:end])

    for match in CONDITIONAL.finditer(text):
        keep(match.start())
        at = match.end()
        word = match[1].upper()
        if word in ("IFDEF", "IFNDEF"):
            stack.append(word == "IFNDEF" if match[2].upper() in FEATURES else None)
            feature = stack[-1] is not None
        else:
            if not stack:
                raise ValueError("Unbalanced conditional")
            feature = stack[-1] is not None
            if word == "ENDIF":
                stack.pop()
            elif feature:
                stack[-1] = not stack[-1]
        # The mark tells a line emptied here from a blank line of the source.
        if feature:
            parts.append("\0")
        elif False not in stack:
            parts.append(match[0])
    keep(len(text))
    if stack:
        raise ValueError("Unbalanced conditional")
    lines: list[str] = []
    removed = False
    for line in "".join(parts).split("\n"):
        if "\0" in line:
            removed = True
            line = re.sub(r"(?<=\S) \0+(?= )", "", line).replace("\0", "").rstrip()
            if not line:
                continue
        if removed and lines:
            before, after = lines[-1], line.lstrip()
            if not line and not before:
                continue
            # A statement split only to make room for a conditional.
            gap = " " if after == "then" or before.endswith(" if") else ""
            if (gap or after[:1] in tuple(";,()")) and len(before + gap + after) <= LINE_LIMIT:
                lines[-1] += gap + after
                removed = False
                continue
        removed = False
        lines.append(line)
    result = "\n".join(lines)
    while True:
        shorter = re.sub(r"\{\$IFN?DEF \w+\}\s*(?:\{\$ELSE\}\s*)?\{\$ENDIF\}\n?", "", result)
        shorter = re.sub(r"\{\$ELSE\}\s*(\{\$ENDIF\})", r"\1", shorter)
        shorter = re.sub(r"\{\$IF(N?)DEF (\w+)\}\s*\{\$ELSE\}", lambda m: f"{{$IF{'' if m[1] else 'N'}DEF {m[2]}}}", shorter)
        if shorter == result:
            return result
        result = shorter


def used_units(sources: dict[str, str]) -> set[str]:
    """Return the names in SOURCES that HOLIDAY.DPR reaches in either edition."""
    reached: set[str] = set()
    pending = ["HOLIDAY"]
    while pending:
        unit = pending.pop()
        if unit in reached or unit not in sources:
            continue
        reached.add(unit)
        code = re.sub(r"\{.*?\}|'[^'\n]*'", " ", sources[unit], flags=re.S)
        for clause in re.findall(r"\buses\b([^;]*);", code, re.I):
            pending += re.findall(r"\w+", clause.upper())
    return reached


def export(destination: Path) -> None:
    """Write the clean tree to DESTINATION, which must be new or empty."""
    if destination.exists() and any(destination.iterdir()):
        raise SystemExit(f"{destination} is not empty")
    listed = subprocess.run(["git", "ls-files", "-z", "--", *INCLUDED, TEMPLATES], cwd=ROOT,
                            check=True, capture_output=True, text=True).stdout
    tracked = [name for name in listed.split("\0") if name and name not in EXCLUDED]
    stripped = {name: strip_features((ROOT / name).read_bytes().decode("latin-1"))
                for name in tracked if Path(name).suffix in PASCAL}
    units = {Path(name).stem: text for name, text in stripped.items()
             if Path(name).parent.as_posix() == "src/main" and not name.endswith(".INC")}
    metadata = (ROOT / "rebrew-functions.toml").read_text()
    documented = {unit for unit in units if f'"src/main/{unit}.PAS"' in metadata}
    dropped = units.keys() - used_units(units) - documented
    files = {}
    for name in tracked:
        path = Path(name)
        if path.parent.as_posix() in ("src/main", "src/data") and path.suffix in PASCAL and path.stem in dropped:
            continue
        files[name.removeprefix(TEMPLATES + "/")] = name
    names = re.compile(r"\b(?:" + "|".join(sorted(dropped)) + r")(?:\.PAS)?\b") if dropped else None
    problems = []
    for target, name in files.items():
        output = destination / target
        output.parent.mkdir(parents=True, exist_ok=True)
        data = stripped[name].encode("latin-1") if name in stripped else (ROOT / name).read_bytes()
        if output.suffix == ".md":
            data = unlink_missing(data.decode(), target, files).encode()
        output.write_bytes(data)
        output.chmod((ROOT / name).stat().st_mode & 0o777)
        for number, line in enumerate(data.decode("latin-1").splitlines(), 1):
            found = FEATURE_TEXT.search(line) or (names and names.search(line))
            if found or (name in stripped and re.search(r"win32", line, re.I)):
                problems.append(f"{target}:{number}: {line.strip()[:120]}")
    if problems:
        raise SystemExit("Feature text left in the export:\n" + "\n".join(problems))


def unlink_missing(text: str, page: str, files: dict[str, str]) -> str:
    """Turn links to files outside the export into plain text."""
    def replace(match: re.Match[str]) -> str:
        if ":" in match[2]:
            return match[0]
        target = os.path.normpath(os.path.join(os.path.dirname(page), match[2]))
        exists = target in files or any(name.startswith(target + "/") for name in files)
        return match[0] if exists else match[1]
    return LINK.sub(replace, text)


def build(tree: Path) -> None:
    """Build both editions in a copy of TREE and compare them with SHA256SUMS."""
    (ROOT / "build").mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=ROOT / "build", prefix="original-") as temporary:
        copy = Path(temporary) / "tree"
        shutil.copytree(tree, copy)
        packager = ROOT / "toolchain/W8LOSS.EXE"
        if packager.is_file():
            (copy / "toolchain").mkdir()
            shutil.copyfile(packager, copy / "toolchain/W8LOSS.EXE")
        subprocess.run(["make", "check"], cwd=copy, check=True,
                       env={**os.environ, "UV_PROJECT_ENVIRONMENT": str(ROOT / ".venv")})


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("directory", type=Path)
    parser.add_argument("--no-build", action="store_true", help="skip the build and hash comparison")
    args = parser.parse_args()
    export(args.directory)
    if not args.no_build:
        build(args.directory)
    print(f"Exported the original decompilation to {args.directory}")


if __name__ == "__main__":
    main()
