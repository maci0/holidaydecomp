"""Read native bindings from the committed Pascal sources.

Each bound routine in `src/main` carries `{ ADDRESS: <module> 0x<va> }` on the
line above its header; those comments are the binding source of truth.
"""
from __future__ import annotations

from bisect import bisect_left
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parent.parent

# Conditional symbols of each module's build, as in rebrew-project.toml.
DEFINES = {"MAIN": frozenset(), "ENGLISH": frozenset({"EXPANDED", "ENGLISH"}), "ERWEITERT": frozenset({"EXPANDED", "ERWEITERT"})}
ADDRESS = re.compile(r"\{ ADDRESS: (\S+) 0x([0-9a-fA-F]+) \}")
HEADER = re.compile(r"[ \t]*(?:procedure|function|constructor|destructor)\s+([\w.]+)", re.I)
TOKEN = re.compile(r"\{[^}]*\}|\(\*.*?\*\)|//[^\n]*|'[^']*'|([A-Za-z_]\w*)|[;()=:]", re.S)
ROUTINE = {"procedure", "function", "constructor", "destructor"}
CONDITIONAL = re.compile(r"\{\$(IFDEF|IFNDEF|ELSE|ENDIF)\s*(\w*)\s*\}", re.I)


def tokens(text: str, defines: frozenset[str] = frozenset()) -> tuple[list[str], list[int]]:
    """Lowercased identifiers and `; ( ) = :` with their offsets in the edition compiled
    with *defines*; comments, strings and inactive `{$IFDEF}` arms dropped."""
    words, starts = [], []
    active: list[bool] = []  # one entry per open conditional: is its current arm compiled
    for match in TOKEN.finditer(text):
        token = match[0]
        directive = CONDITIONAL.fullmatch(token)
        if directive:
            kind = directive[1].upper()
            if kind == "ENDIF":
                active.pop()
            elif kind == "ELSE":
                active[-1] = not active[-1]
            else:
                active.append((directive[2].upper() in defines) == (kind == "IFDEF"))
        elif all(active) and (match[1] or token in ";()=:"):
            words.append(token.lower())
            starts.append(match.start())
    return words, starts


def _opens(words: list[str], index: int, stack: list[str]) -> bool:
    word = words[index]
    if word in ("begin", "try", "asm", "record"):
        return True
    if word == "case":  # a variant part shares its record's `end`
        return not stack or stack[-1] != "record"
    if word in ("object", "class"):  # type bodies, not `of object` or `class of`
        return words[index - 1] == "=" and words[index + 1] not in (";", "of")
    return False


def skip_block(words: list[str], at: int) -> int:
    """Index after the `end` closing the block opened at *at*."""
    stack: list[str] = []
    for index in range(at, len(words)):
        if _opens(words, index, stack):
            stack.append(words[index])
        elif words[index] == "end":
            stack.pop()
            if not stack:
                return index + 1
    raise ValueError("unterminated block")


def skip_routine(words: list[str], at: int) -> tuple[int, bool]:
    """Skip the routine whose header starts at *at*; return (end index, body is `begin end`)."""
    index, parens = at + 1, 0
    while parens or words[index] != ";":
        parens += {"(": 1, ")": -1}.get(words[index], 0)
        index += 1
    while index < len(words):
        word = words[index]
        if word in ("forward", "external"):
            return index, False
        if word in ROUTINE and words[index - 1] not in ("=", ":"):
            index, _ = skip_routine(words, index)
        elif word in ("begin", "asm"):
            end = skip_block(words, index)
            return end, word == "begin" and end == index + 2
        elif word in ("record", "object", "class", "case") and _opens(words, index, []):
            index = skip_block(words, index)
        else:
            index += 1
    raise ValueError("routine without a body")


def routines(text: str, defines: frozenset[str] = frozenset()) -> list[tuple[str, str]]:
    """(header, full text) of each top-level routine a unit's implementation defines in
    the edition compiled with *defines*; the text keeps both arms of inner conditionals."""
    start = re.search(r"(?mi)^implementation\b", text)
    if not start:
        return []
    words, starts = tokens(text, defines)
    index = bisect_left(starts, start.end())
    out = []
    while index < len(words):
        word = words[index]
        if word in ("initialization", "begin") or (word == "end" and words[index + 1:index + 2] != [";"]):
            break
        if word in ROUTINE and words[index - 1] not in ("=", ":"):
            header, parens = index + 1, 0
            while parens or words[header] != ";":
                parens += {"(": 1, ")": -1}.get(words[header], 0)
                header += 1
            end, _ = skip_routine(words, index)
            if words[end - 1] == "end":  # a definition, not a forward or external declaration
                out.append((text[starts[index]:starts[header] + 1], text[starts[index]:starts[end] + 1]))
            index = end
        elif _opens(words, index, []):
            index = skip_block(words, index)
        else:
            index += 1
    return out


def segment_routines(segment: int, root: Path = ROOT,
                     defines: frozenset[str] = frozenset()) -> list[tuple[str, str]]:
    """`routines()` of every source unit in a native code segment, in unit order."""
    import unit_names

    units = [unit for index, unit, _, _ in unit_names.SOURCE_UNITS if index == segment]
    if segment == 0:
        units.insert(0, "STATEIO")
    return [row for unit in units
            for row in routines((root / "src/main" / f"{unit}.PAS").read_text(encoding="latin-1"), defines)]


def bindings(module: str = "MAIN", root: Path = ROOT) -> dict[int, tuple[str, str, bool]]:
    """va -> (repo-relative file, symbol, body is `begin end`) for every bound routine,
    read in the edition of the module (see DEFINES)."""
    out: dict[int, tuple[str, str, bool]] = {}
    defines = DEFINES[module]

    def bind(va: int, row: tuple[str, str, bool]) -> None:
        if va in out:
            raise ValueError(f"{row[0]}: {module} {va:#x} bound twice")
        out[va] = row

    source = root / "src/main"
    program = source / "HOLIDAY.DPR"
    for line in program.read_text(encoding="latin-1").splitlines():
        match = ADDRESS.fullmatch(line)
        if not match:
            break
        if match[1] == module:
            bind(int(match[2], 16), (program.relative_to(root).as_posix(), "HOLIDAY", False))
    for path in sorted(source.glob("*.PAS")):
        text = path.read_text(encoding="latin-1")
        file = path.relative_to(root).as_posix()
        start = re.search(r"(?mi)^implementation\b", text)
        if not start:
            continue
        words, starts = tokens(text, defines)
        pending: list[int] = []
        offset = start.end()
        for line in text[offset:].splitlines(keepends=True):
            match = ADDRESS.fullmatch(line.strip())
            if match:
                if match[1] == module:
                    pending.append(int(match[2], 16))
            elif pending and line.strip():
                header = HEADER.match(line)
                if not header:
                    raise ValueError(f"{file}: ADDRESS comment above a non-routine line: {line.strip()}")
                at = bisect_left(starts, offset + len(line) - len(line.lstrip()))
                if at == len(starts) or starts[at] != offset + len(line) - len(line.lstrip()):
                    raise ValueError(f"{file}: {module} binding on a header outside its edition: {line.strip()}")
                _, empty = skip_routine(words, at)
                empty = empty and words[at] != "destructor"  # old-object destructors still emit lifecycle code
                for va in pending:
                    bind(va, (file, header[1], empty))
                pending = []
            offset += len(line)
    return out
