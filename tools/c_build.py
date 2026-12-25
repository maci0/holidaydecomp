"""Build both executables with the routines in src/c compiled from C.

    uv run --frozen python tools/c_build.py [--target main|english]

Each `src/c/<area>/<name>.c` names a Pascal unit on its first line (`/* ANIM.PAS: ... */`, see
`cbuild/sources.py`) and holds C for the last routines of `src/main/<UNIT>.PAS`,
each preceded by `/* ADDRESS: MAIN 0x........ */` in ascending address order.
Delphi 1 appends `{$L}` object code after the unit's own code, so the C must
be a suffix of the unit: exactly the routines with the highest MAIN addresses
(nested routines included), linked in address order. Anything else moves code
and is refused before building.

Per unit: Borland C++ 3.1 `-S`, `cbuild/asmopt.py`, Open Watcom `wasm`
(again while `cbuild/reach.py` lengthens jumps), `cbuild/delphify.py`. The project is staged in .scratch/c-build; there each
C routine's Pascal body becomes `external` and the unit links the object.
Each file is compiled twice, the second time with `-DENGLISH` for the English
build; routines the Pascal keeps under `{$IFNDEF ENGLISH}` sit under
`#ifndef ENGLISH` in the C. Routines under `#ifdef SPLICE` are not linked: they
call System helpers, which `{$L}` objects cannot name. Their Pascal is built
as usual and the C code bytes are written over it in the main EXE, relocated
positions excepted (see `splice`); they are exempt from the suffix rule.
Each target is built with ./build.sh and its SHA-256 compared with
status.json. Exit 1 on any mismatch or refusal.

`--check` only compiles and compares each C routine with the reference bytes
of original/holiday.exe (relocated bytes masked), in seconds instead of a
full build; `--show` adds side-by-side listings for the mismatches. A
routine's reference may end in alignment padding the C does not emit, so
only the C object's length is compared.

`--check --edition english|hd` compares the C routines of that edition with its
code instead (see `cbuild/editions.py`): original/holiday_en.exe, or the
Pascal build dist/HOLIDAYHD.EXE, which `./build.sh hd` makes.
"""

import argparse
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from itertools import groupby
from pathlib import Path

from cbuild.arms import spell_arms
from cbuild.based import spell_based
from cbuild.cases import edition, spell_cases
from cbuild.cells import spell_cells
from cbuild.editions import EDITIONS, TEXT_BASE, compare, name_conflicts, spell_texts
from cbuild.link import Routine, Segment, link_routine, read_symbols
from cbuild.omf import LEADING, SEGMENT_TARGET, detached_tables, fixup_targets, read_omf, table_places
from cbuild.locals import spell_locals
from cbuild.loops import spell_out
from cbuild.stores import spell_stores
from cbuild.sums import spell_sums
from cbuild.objects import spell_objects
from cbuild.operands import spell_operands
from cbuild.oracle import PROBE_USES, Oracle
from cbuild.pascal import lex, string_value
from cbuild.reach import widen
from cbuild.results import spell_results
from cbuild.sources import C_INCLUDE, C_ROOT, c_sources, unit_of

BORLAND_IMAGE = "fx8-d2-fixed/borland:3.1-decompme-win16"
WATCOM_IMAGE = "fx9-v1196/watcom:2.0-win16"
# -p: pascal by default; -r-: no register variables, required by the BX->DI rename; -w-par: event handlers
# ignore most of their parameters, and Borland stops at 100 warnings
BORLAND_FLAGS = ["-ml", "-p", "-2", "-O-", "-r-", "-w-par"]
SKIP = {".git", ".scratch", ".venv", "build", "output", "dist", "bin", ".rebrew", ".pytest_cache"}
TARGETS = {"main": ("measurement", "HOLIDAY.EXE"), "english": ("english_measurement", "HOLIDAYE.EXE")}
C_ADDRESS = re.compile(r"/\* ADDRESS: MAIN (0x[0-9a-fA-F]+) \*/")
PAS_ADDRESS = re.compile(r"\{ ADDRESS: MAIN (0x[0-9a-fA-F]+) \}")
TOP_ROUTINE = re.compile(r"\{ ADDRESS: MAIN (0x[0-9a-fA-F]+) \}\r?\n((?:procedure|function) )", re.I)
NAMED_ROUTINE = re.compile(r"\{ ADDRESS: MAIN (0x[0-9a-fA-F]+) \}\r?\n((?:procedure|function|constructor|destructor) )", re.I)


def project_root() -> Path:
    for path in Path(__file__).resolve().parents:
        if (path / "rebrew-project.toml").is_file():
            return path
    raise SystemExit("rebrew-project.toml not found above " + __file__)




def routine_span(text: str, start: int) -> tuple[int, int, str]:
    """(header end, body end, header) of the top-level routine whose header starts at start."""
    depth, i = 0, start
    while True:
        ch = text[i]
        depth += ch == "("
        depth -= ch == ")"
        if ch == ";" and depth == 0:
            break
        i += 1
    header_end = i + 1
    end = re.compile(r"^end;[ \t]*\r?\n", re.M).search(text, header_end)
    if end is None:
        raise SystemExit(f"no top-level `end;` after offset {start}")
    return header_end, end.end(), text[start:header_end]


def swap_unit(text: str, addresses: list[int], link: str) -> str:
    """Replace the routines at addresses with `external` declarations; the link directive goes before `end.`."""
    all_addresses = sorted(int(a, 16) for a in PAS_ADDRESS.findall(text))
    if addresses != sorted(addresses) or len(set(addresses)) != len(addresses):
        raise SystemExit("C routines must be listed once each in ascending address order")
    if set(addresses) != set(all_addresses[len(all_addresses) - len(addresses):]):
        raise SystemExit("C routines are not the unit's last routines; Delphi appends linked code, "
                         "so only a suffix keeps the layout")
    covered: set[int] = set()
    newline = "\r\n" if "\r\n" in text else "\n"
    out, cursor = [], 0
    for m in TOP_ROUTINE.finditer(text):
        if int(m.group(1), 16) not in addresses:
            continue
        header_end, body_end, header = routine_span(text, m.start(2))
        covered |= {int(a, 16) for a in PAS_ADDRESS.findall(text, m.start(), body_end)}
        out += [text[cursor:m.start(2)], header, " external;", newline]
        cursor = body_end
    if covered != set(addresses):
        raise SystemExit(f"C must cover exactly the removed routines and their nested ones: {sorted(map(hex, covered ^ set(addresses)))}")
    out.append(text[cursor:])
    joined = "".join(out)
    final = joined.rindex("end.")
    return joined[:final] + link + newline + joined[final:]


FRAME_OVERHEAD, BARE_OVERHEAD = 7, 1  # assembler entry/exit: `push bp; mov bp, sp` .. `pop bp; ret n`, or `ret`
PASCAL_BARE_OVERHEAD = 5  # a Pascal body always has a frame: `push bp; mov bp, sp` .. `leave; ret`
# a live test of a type reference keeps its VMT linked: `mov ax, offset; mov dx, seg|ds; or ax, dx; jne $+2`
CLASS_TEST_SIZE, OBJECT_TEST_SIZE = 10, 9
KEEP_LITERAL = "procedure KeepLiteral(const S: string); begin end;"  # never called: smart linking drops it
# a function's Pascal body reserves its result (`enter 2, 0`, a byte more than a bare frame) and loads it (3 bytes)
RESULT_OVERHEAD = dict.fromkeys(("boolean", "byte", "shortint", "char", "word", "integer"), 4)
FILLER_BYTE = "90h"
# shortcut: DCC's BASM rejects a longer name (Error 3) though Pascal takes it; the filler skips such a call
BASM_IDENTIFIER = 32
VMT_SUFFIX = "_VMT"  # the C name of a class reference (src/c/include: `extern uint8_t FAR CDECL TX_VMT[]`)
# DCC's BASM cannot call System's standard routines (FreeMem, GetMem) but can call this method, which
# DCC places in the System segment: (its symbols.txt name, its BASM name)
SYSTEM_STAND_IN = ("TOBJECT@FREE", "TObject.Free")
# System routines no other linked code calls, so DCC links them only for a Pascal caller; such a caller keeps its Pascal
SOLE_BUILTINS = {"FILESIZE", "READCHAR"}
# private VCL property setters only game code calls: BASM cannot name them, so the filler assigns the property.
# `push 0; les di, [Screen]; push es; push di; call far`
PROPERTY_SETTERS = {"TSCREEN@SETCURSOR": ("Screen.Cursor := 0;", 13)}
FAR_CALL, FAR_CALL_SIZE = 0x9A, 5
SOURCE_SELECTOR, SOURCE_FAR_POINTER = 2, 3  # NE relocation sources
NEAR_CALL, NEAR_CALL_SIZE, PUSH_CS = 0xE8, 3, 0x0E
MOV_IMMEDIATE_SIZE = 3  # mov ax, imm16
LOCATION_OFFSET, LOCATION_SEGMENT = 1, 2  # OMF fixup locations
POINTER_PAIR = 8  # bytes after an offset fixup in which its selector fixup belongs to the same pointer


def is_statement(entry: str) -> bool:
    """Whether a filler entry is Pascal, not a BASM instruction."""
    return entry.endswith(";")


def fill_unit(text: str, fills: dict[int, int], calls: dict[int, list[tuple[str, int]]],
              literals: dict[int, list[str]]) -> str:
    """Give each top-level routine at an address in fills an `assembler` body of that many bytes in total,
    German build only, so DCC keeps the layout and emits none of its Pascal (link.py writes the C there).
    The body first holds each (BASM instruction or Pascal statement, code size) of calls[address], in the
    C's order, so smart linking keeps those routines and types and DCC creates their relocation records as the
    Pascal did; link.py drops these sites.
    A routine with such a statement or with code-segment string literals (literals[address], Pascal spellings)
    gets a Pascal body instead: dead `KeepLiteral` calls make DCC emit the literals before the entry."""
    newline = "\r\n" if "\r\n" in text else "\n"
    out, cursor, done = [], 0, set()
    for m in TOP_ROUTINE.finditer(text):
        address = int(m.group(1), 16)
        if address not in fills:
            continue
        header_end, body_end, header = routine_span(text, m.start(2))
        if closed := re.compile(r"\r?\n\{\$ENDIF\}").match(text, header_end):  # the header is a conditional's last arm
            header_end = closed.end()
        name = header.split("(")[0]
        framed = "(" in header or "." in name or re.search(r":\s*string\s*;\s*$", header, re.I)
        kept = literals.get(address, [])
        entries = calls.get(address, [])
        pascal = bool(kept) or any(is_statement(entry) for entry, _ in entries)
        size = fills[address] - (FRAME_OVERHEAD if framed else PASCAL_BARE_OVERHEAD if pascal else BARE_OVERHEAD)
        returns = re.search(r":\s*(\w+)\s*;\s*$", header)
        if pascal and returns and returns[1].lower() != "string":
            if returns[1].lower() not in RESULT_OVERHEAD:
                raise SystemExit(f"{address:#x}: a Pascal filler cannot return {returns[1]}")
            size -= RESULT_OVERHEAD[returns[1].lower()]
        size -= sum(n for _, n in entries)
        if size < 0:
            raise SystemExit(f"{address:#x}: {fills[address]} bytes leave no room for an assembler filler")
        rows = [", ".join([FILLER_BYTE] * min(16, size - k)) for k in range(0, size, 16)]
        body = [*(entry for entry, _ in entries), *(f"db {row}" for row in rows)]
        if pascal:
            first = kept and not any(literals.get(a) for a in done)
            out += [text[cursor:m.start()],
                    *([f"{{$IFNDEF ENGLISH}}{KEEP_LITERAL}{{$ENDIF}}", newline, newline] if first else []),
                    text[m.start():header_end], newline, "{$IFNDEF ENGLISH}", newline, "begin", newline,
                    *(["  if False then begin", newline, *(f"    KeepLiteral({k});{newline}" for k in kept), "  end;",
                       newline] if kept else []),
                    *(f"  {line}{newline}" for outside, group in groupby(body, is_statement)
                      for line in (group if outside else ["asm", *group, "end;"])),
                    "end;", newline]
        else:
            out += [text[cursor:header_end], newline, "{$IFNDEF ENGLISH} assembler;", newline, "asm", newline,
                    *(f"  {line}{newline}" for line in body), "end;", newline]
        out += ["{$ELSE}", text[header_end:body_end], "{$ENDIF}", newline]
        cursor = body_end
        done.add(address)
    if done != set(fills):
        raise SystemExit(f"no top-level routine at {sorted(map(hex, set(fills) - done))}")
    return "".join(out) + text[cursor:]


INCLUDE = re.compile(r'^#include "([\w./]+)"[^\n]*\n', re.M)


def flatten(source: Path, seen: set[str] | None = None) -> str:
    """source with each `#include "x.h"` from src/c/include inlined once: the compiler gets one file, and
    asmopt.py reads the declarations it needs from that same file."""
    seen = set() if seen is None else seen
    def inline(m: re.Match[str]) -> str:
        if m.group(1) in seen:
            return ""
        seen.add(m.group(1))
        return flatten(C_ROOT / m.group(1) if (C_ROOT / m.group(1)).is_file() else C_INCLUDE / m.group(1), seen)
    return INCLUDE.sub(inline, source.read_text(encoding="latin-1"))


COMPILERS = 8  # compiler containers run at once; every file is named after its unit


def compile_unit(root: Path, source: Path, name: str, work: Path, defines: tuple[str, ...] = (),
                 cache: Path | None = None) -> Path:
    """C file -> Delphi-shaped OMF object work/<name>[-<define initials>].obj, with each of defines `-D`efined.
    cache: a directory of Borland listings and finished objects, by the hash of what makes them."""
    tools = root / "tools" / "cbuild"
    stem = name + "".join(f"-{d[0].lower()}" for d in defines)
    # Borland compares 32 characters of a name, but all of one that straddles its input buffer
    text = re.sub(r"\b([A-Za-z_]\w{31})\w+", r"\1", spell_cells(spell_operands(spell_stores(spell_cases(spell_out(spell_locals(spell_results(spell_arms(spell_sums(spell_based(spell_objects(spell_texts(edition(flatten(source), defines))[0]))))))))))))
    (work / f"{stem}.c").write_text(text, encoding="latin-1")
    def run(*argv: str) -> None:
        result = subprocess.run(argv, capture_output=True, text=True)
        if result.returncode:
            log = work / f"{stem}.log"
            detail = result.stdout + result.stderr + (log.read_text(errors="replace") if log.is_file() else "")
            raise SystemExit(f"{source.name}: {argv[0]} {' '.join(argv[-2:])} failed\n{detail}")
    # Borland C++ and wasm are DOS/Linux tools in Docker images; no in-process API exists.
    inputs = "\0".join([BORLAND_IMAGE, *BORLAND_FLAGS, *defines, (tools / "bcc-asm.sh").read_text(), (work / f"{stem}.c").read_text("latin-1")])
    kept = cache / f"{hashlib.sha256(inputs.encode()).hexdigest()}.asm" if cache is not None else None
    refused = kept.with_suffix(".log") if kept is not None else None
    if refused is not None and refused.is_file():
        raise SystemExit(refused.read_text())
    if kept is not None and kept.is_file():
        shutil.copyfile(kept, work / f"{stem}.asm")
    else:
        try:
            run("docker", "run", "--rm", "--entrypoint", "sh", "-v", f"{work}:/work", "-v", f"{tools}/bcc-asm.sh:/bcc-asm.sh",
                "-w", "/work", BORLAND_IMAGE, "/bcc-asm.sh", f"{stem}.c", *BORLAND_FLAGS, *(f"-D{d}" for d in defines))
        except SystemExit as e:
            if refused is not None and re.search(r"^Error ", str(e), re.M):  # the compiler's verdict, not Docker's
                refused.parent.mkdir(parents=True, exist_ok=True)
                refused.write_text(str(e))
            raise
        if kept is not None:
            kept.parent.mkdir(parents=True, exist_ok=True)
            partial = kept.with_suffix(f".{stem}")
            shutil.copyfile(work / f"{stem}.asm", partial)
            partial.replace(kept)
    key = "\0".join([inputs, WATCOM_IMAGE, *((tools / f).read_text() for f in ("asmopt.py", "reach.py", "delphify.py"))])
    built = cache / f"{hashlib.sha256(key.encode()).hexdigest()}.obj" if cache is not None else None
    if built is not None and built.is_file():
        shutil.copyfile(built, work / f"{stem}.obj")  # callees.py reads the objects from work
        return work / f"{stem}.obj"
    run(sys.executable, str(tools / "asmopt.py"), str(work / f"{stem}.asm"), str(work / f"{stem}-opt.asm"),
        str(work / f"{stem}.c"), *(["--splice"] if "SPLICE" in defines else []))
    listing = work / f"{stem}-opt.asm"
    while True:  # each round only lengthens jumps, so it ends
        run("docker", "run", "--rm", "--entrypoint", "wasm", "-v", f"{work}:/w", "-w", "/w", WATCOM_IMAGE, "-q",
            f"-fo=/w/{stem}-w.obj", listing.name)
        routines = {n: code for n, (code, _, _) in read_omf(work / f"{stem}-w.obj").items()}
        if (longer := widen(listing.read_text("latin-1"), routines)) is None:
            break
        listing.write_text(longer, encoding="latin-1")
    run(sys.executable, str(tools / "delphify.py"), str(work / f"{stem}-w.obj"), str(work / f"{stem}.obj"))
    if built is not None:
        partial = built.with_suffix(f".{stem}")
        shutil.copyfile(work / f"{stem}.obj", partial)
        partial.replace(built)
    return work / f"{stem}.obj"


def splice(exe: Path, routines: list[tuple[int, bytes, set[int]]]) -> None:
    """Write each routine's code over its MAIN address in exe, keeping the built bytes at relocated positions.

    For routines Delphi cannot link from an object (they call System helpers, which have no EXTRN
    name): the Pascal build lays them out and owns their relocation records; the C owns every other
    code byte. Fixup targets are not compared: a wrong callee shows only as a hash mismatch elsewhere
    or not at all, so a spliced routine is only as trustworthy as its `--check` and its C callee names.
    """
    from rebrew.formats.ne_analysis import NeImage

    image = NeImage(exe)
    data = bytearray(exe.read_bytes())
    for address, code, relocated in routines:
        file_offset, length, _ = image.segments[address >> 16]
        start = address & 0xFFFF
        if any(code[length - start:]):  # the loader zero-fills past the stored bytes; only zeros may go there
            raise SystemExit(f"{address:#010x}: {len(code)} bytes run past segment end {length:#x}")
        code = code[:length - start]
        for i, byte in enumerate(code):
            if i not in relocated:
                data[file_offset + start + i] = byte
    exe.write_bytes(bytes(data))


def target_of(routine: Routine, position: int, name: str,
              symbols: dict[str, tuple[int, int, int]]) -> tuple[int | None, int, int]:
    """(kind, segment, offset) of a fixup: through the symbol table, or for a call into the same C object
    (`@SEG+disp`) through the routine's object-local map; (None, 0, 0) when neither knows it."""
    if name.startswith(SEGMENT_TARGET):
        word = int.from_bytes(routine.code[position:position + 2], "little") + int(name.partition("+")[2] or 0)
        return (0, *routine.local[word]) if word in routine.local else (None, 0, 0)
    return symbols.get(name, (None, 0, 0))


SIGNIFICANT = 31  # characters of a C name Borland keeps


def type_of_vmt(name: str, game_types: dict[str, tuple[str, str]]) -> tuple[str, str] | None:
    """The game type a C name T_VMT means. Borland keeps 31 characters, so TX may shorten TNativeX, or the start of the
    only TNativeX... that fits. TX is often its ancestor, with another VMT, so TNativeX goes first. A name cut inside
    _VMT stops the build: its type would lose its last use."""
    if not name.upper().endswith(VMT_SUFFIX):
        cut = name.lstrip("_")
        if len(cut) == SIGNIFICANT and re.sub(r"_V?M?$", "", cut, flags=re.I).lower() in game_types:
            raise SystemExit(f"{cut}..._VMT: longer than {SIGNIFICANT} characters")
        return None
    key = name.lstrip("_")[:-len(VMT_SUFFIX)].lower()
    native = "tnative" + key[1:]
    if (known := game_types.get(native) or game_types.get(key)) is not None:
        return known
    longer = [value for full, value in game_types.items() if full.startswith(native)]
    return longer[0] if len(longer) == 1 else None


def filler_calls(units: Path, candidates: dict[int, tuple[Path, Routine]],
                 symbols: dict[str, tuple[int, int, int]], oracle: Oracle
                 ) -> tuple[dict[int, list[tuple[str, int]]], set[int], dict[int, set[tuple]]]:
    """What each filler candidate's filler references, so smart linking keeps what the Pascal kept and DCC
    emits the relocation records the C needs (see fill_unit):
    - address -> (BASM instruction, bytes): a call of each named routine or import its C calls, a
      `mov ax, seg|offset` for each procedure pointer, a Pascal test of each game class or object type, an
      assignment for each of PROPERTY_SETTERS, and one stand-in call per other segment reached only through
      routines BASM cannot name (System's built-ins, private VCL methods);
    - the candidates whose C reaches a segment with no stand-in: those keep their Pascal;
    - segment -> keys (source, kind, target, addend) of the relocation records the fillers create."""
    shorten_long_names(units)
    library_units = {u.lower() for u in PROBE_USES}  # the tree vendors some (GRAPHICS.PAS): their code keeps their VMTs
    game_types = {m.group(1).lower(): (f"{unit.stem}.{m.group(1)}", m.group(2).lower())
                  for unit in [*units.glob("*.INC"), *units.glob("*.PAS")] if unit.stem.lower() not in library_units
                  for m in re.finditer(r"^\s*(\w+)\s*=\s*(class|object)\b", unit.read_bytes().decode("latin-1"),
                                       re.I | re.M)}
    names: dict[tuple[int, int], str] = {}
    home: dict[tuple[int, int], str] = {}  # (segment, offset) -> lowercased game unit declaring the routine
    for unit in units.glob("*.PAS"):
        text = unit.read_bytes().decode("latin-1")
        interface = text[:re.search(r"^implementation\b", text, re.I | re.M).start()].lower()
        for m in NAMED_ROUTINE.finditer(text):  # a filler may call a constructor or destructor too
            a = int(m.group(1), 16)
            name = re.match(r"[\w.]+", text[m.end():]).group(0)
            if "." in name or re.search(rf"\b(procedure|function)\s+{name.lower()}\b", interface):
                home[((a >> 16) + 1, a & 0xFFFF)] = unit.stem.lower()
            else:  # implementation-only: visible in its own unit alone
                home[((a >> 16) + 1, a & 0xFFFF)] = f"{unit.stem.lower()}!"
            names[((a >> 16) + 1, a & 0xFFFF)] = name if "." in name else f"{unit.stem}.{name}"  # as DATEN writes SCHIRM.X
    callable = {k: v for k, v in names.items() if len(v.rpartition(".")[2]) <= BASM_IDENTIFIER}
    # library routines and imports the C names: BASM may call them by their Pascal name, if the oracle's
    # probe compiles; the name's case does not matter to DCC
    library = {name: (kind, a, b) for name, (kind, a, b) in symbols.items()
               if kind in (1, 2) or kind == 0 and (a, b) not in names}
    spelled = {name: name.replace("@", ".") for name in library}
    # BASM sees what the filler's unit uses: a probe with the same library units asks whether a name resolves
    used = {path: used_units(path) for path, _ in candidates.values()}
    probe_units = {u.lower(): u for u in PROBE_USES}
    scopes = {path: tuple(probe_units[u] for u in units if u in probe_units) for path, units in used.items()}
    # a private method's public constructor sits in the same unit, so the same segment, and the forms keep it linked
    constructors = {name: name.split("@")[0] + ".Create" for name, (kind, _, _) in library.items()
                    if kind == 0 and "@" in name}
    oracle.ask([("basm", p, scope) for scope in set(scopes.values())
                for p in [*spelled.values(), *set(constructors.values())]])
    system = symbols[SYSTEM_STAND_IN[0]][1]
    per_scope: dict[tuple[str, ...], tuple[dict, dict, dict]] = {}
    for scope in set(scopes.values()):
        ok = {name for name in library  # the call must reach the same kind of target the C names
              if (oracle.get(("basm", spelled[name], scope)) or "").split(":")[0] == str(library[name][0])}
        reach = dict(callable)
        for name in ok:
            kind, a, b = library[name]
            if kind == 0:
                reach.setdefault((a, b), spelled[name])
        imp = {library[name]: spelled[name] for name in ok if library[name][0] in (1, 2)}
        extra = {library[name][1]: create for name, create in sorted(constructors.items())
                 if (oracle.get(("basm", create, scope)) or "").startswith("0:")}
        per_scope[scope] = (reach, imp, extra)
    # a far callee in the segment is called `push cs; call near`; a lone 0x0E before one site may be an operand
    pushes: dict[tuple[int, int], list[bool]] = {}
    for _, routine in candidates.values():
        for position, name, location, segment_relative in routine.fixups:
            kind, segment, offset = target_of(routine, position, name, symbols)
            if kind == 0 and routine.code[position - 1] == NEAR_CALL:
                pushes.setdefault((segment, offset), []).append(position >= 2 and routine.code[position - 2] == PUSH_CS)
    far_callee = {k for k, v in pushes.items() if all(v)}
    out: dict[int, list[tuple[str, int]]] = {}
    unreachable: set[int] = set()
    created: dict[int, set[tuple]] = {}
    def visible_callable(path: Path) -> dict[tuple[int, int], str]:
        """What a filler in this unit may call: a game routine only where its unit is used."""
        visible = set(used[path]) | {path.stem.lower()}
        return {k: v for k, v in per_scope[scopes[path]][0].items()
                if home.get(k, path.stem.lower()).rstrip("!") == path.stem.lower() or home.get(k) in visible}

    # a game routine some filler names stays linked; one none names lives only if its Pascal callers stay
    named = {target_of(r, q, n, symbols)[1:] for path, r in candidates.values() for k in [visible_callable(path)]
             for q, n, _, _ in r.fixups if target_of(r, q, n, symbols)[1:] in k}
    for address, (path, routine) in candidates.items():
        _, imports, extra = per_scope[scopes[path]]
        callable = visible_callable(path)
        imports = {**imports, **own_imports(path, symbols)}
        stand_in = {system: SYSTEM_STAND_IN[1]}
        for (segment, offset), name in sorted(callable.items()):
            stand_in.setdefault(segment, name)
        for segment, name in extra.items():
            stand_in.setdefault(segment, name)
        refs: list[tuple[str, int]] = []
        keys: set[tuple] = set()
        reached: set[int] = set()
        selectors = {p for p, _, location, _ in routine.fixups if location == LOCATION_SEGMENT}
        for position, name, location, segment_relative in routine.fixups:
            kind, segment, offset = target_of(routine, position, name, symbols)
            code = routine.code[position - 1]
            if name in SOLE_BUILTINS or kind == 0 and code in (NEAR_CALL, FAR_CALL) and (segment, offset) in names \
                    and (segment, offset) not in callable and (segment, offset) not in named:
                unreachable.add(address)
                break
            if name in PROPERTY_SETTERS:
                if PROPERTY_SETTERS[name] not in refs:
                    refs.append(PROPERTY_SETTERS[name])
                reached.add(segment)
                keys.add((SOURCE_SELECTOR, 0, segment, 0))
                continue
            if (vmt_type := type_of_vmt(name, game_types)) is not None:
                # a game class or object: its creation sites alone keep the VMT, BASM cannot name it, so the
                # filler gets a live Pascal test of the type
                spelled, kind_word = vmt_type
                test = (f"if Pointer({spelled}) = nil then;", CLASS_TEST_SIZE) if kind_word == "class" \
                    else (f"if TypeOf({spelled}) = nil then;", OBJECT_TEST_SIZE)
                if test not in refs:
                    refs.append(test)
                continue
            if kind == 0 and location == LOCATION_OFFSET and segment_relative and (segment, offset) in callable:
                # a procedure pointer (`@P` as an argument): `seg` when the C also takes its selector
                paired = any(position < q <= position + POINTER_PAIR for q in selectors)
                refs.append((f"mov ax, {'seg' if paired else 'offset'} {callable[(segment, offset)]}", MOV_IMMEDIATE_SIZE))
                if paired:
                    keys.add((SOURCE_SELECTOR, 0, segment, 0))
            elif kind == 0 and code == NEAR_CALL and (segment, offset) in callable:
                # a call within the segment keeps a unit-private callee alive; `push cs` before it is a far one
                far = (segment, offset) in far_callee
                refs.append((f"call {callable[(segment, offset)]}", NEAR_CALL_SIZE + far))
            elif kind in (1, 2) and code == FAR_CALL:
                if (kind, segment, offset) not in imports:
                    continue  # an import BASM cannot name: record_keepers keeps a routine for its record
                refs.append((f"call {imports[(kind, segment, offset)]}", FAR_CALL_SIZE))
                keys.add((SOURCE_FAR_POINTER, kind, segment, offset))
            elif kind == 0 and code == FAR_CALL:
                if (segment, offset) in callable:  # Delphi calls an interface routine far, in its own segment too
                    refs.append((f"call {callable[(segment, offset)]}", FAR_CALL_SIZE))
                elif segment != routine.segment and segment not in reached:
                    if segment not in stand_in:
                        continue  # the callee lives on through its other callers; record_keepers keeps the record
                    refs.append((f"call {stand_in[segment]}", FAR_CALL_SIZE))
                else:
                    continue
                reached.add(segment)
                keys.add((SOURCE_SELECTOR, 0, segment, 0))
        else:
            if refs:
                out[address] = refs
            created.setdefault(routine.segment, set()).update(keys)
    return out, unreachable, created


def shorten_long_names(units: Path) -> None:
    """Rename, in the staged sources, each plain routine whose name BASM cannot spell (over BASM_IDENTIFIER
    characters) to a short alias. The EXE holds no names of plain routines; a published method is looked up
    by name from the form data, so methods keep theirs."""
    files = [*units.glob("*.PAS"), *units.glob("*.INC")]
    texts = {f: f.read_bytes().decode("latin-1") for f in files}
    long = sorted({m.group(1) for t in texts.values()
                   for m in re.finditer(r"^(?:procedure|function)\s+(\w+)\b(?!\.)", t, re.I | re.M)
                   if len(m.group(1)) > BASM_IDENTIFIER}, key=str.lower)
    if not long:
        return
    alias = {n.lower(): f"{n[:BASM_IDENTIFIER - 4]}_{i:03d}" for i, n in enumerate(long)}
    word = re.compile(r"\b(" + "|".join(map(re.escape, long)) + r")\b", re.I)
    for f, t in texts.items():
        new = word.sub(lambda m: alias[m.group(1).lower()], t)
        if new != t:
            f.write_bytes(new.encode("latin-1"))


DEFINE = re.compile(r"^#define\s+(\w+)(.*)$", re.M)


def code_literals(text: str, address: int, gap: int | None) -> list[str] | None:
    """The Pascal spellings of the string literals DCC places in the gap bytes before the German routine at
    address, in order of first use, or None when no reading of its literals fills the gap: a one-character
    literal is a Char unless used as a string, and a comparison with '' needs no literal, so each reading is
    tried. With the gap unknown (the routine before has no C size) every literal is taken; the layout check
    catches a wrong reading."""
    m = next(m for m in TOP_ROUTINE.finditer(text) if int(m.group(1), 16) == address)
    header_end, body_end, _ = routine_span(text, m.start(2))
    seen: dict[str, str] = {}
    tokens = lex(text[header_end:body_end])
    constants: dict[str, str] = {}  # `Name = 'text';`: placed where the name is first used
    for k, token in enumerate(tokens):
        if token.kind == "string" and k > 1 and tokens[k - 1].text == "=" and tokens[k - 2].kind == "name" \
                and tokens[k + 1].text == ";" and tokens[k - 3].text.lower() in ("const", ";"):
            constants[tokens[k - 2].text.lower()] = token.text
            continue
        spelled = token.text if token.kind == "string" else constants.get(token.text.lower()) if token.kind == "name" else None
        if spelled is not None:
            seen.setdefault(string_value(spelled), spelled)
    for dropped in ((), (1,), (0,), (0, 1)):
        keep = {v: t for v, t in seen.items() if len(v) not in dropped}
        if keep and (gap is None or sum(len(v.encode("latin-1")) + 1 for v in keep) == gap):
            return list(keep.values())
    return None


def table_literal(size: int, number: int = 0) -> str:
    """The Pascal spelling of a string literal that takes size bytes, for a routine's jump tables to overwrite; DCC would
    store two equal ones once, so each number has its own."""
    text = chr(ord("T") + number) * (size - 1)  # DCC stores a length byte first
    if not 1 < len(text) < 256:
        raise SystemExit(f"a jump table of {size} bytes does not fit one string literal")
    return "+\r\n      ".join(f"'{text[k:k + 64]}'" for k in range(0, len(text), 64))


def literal_size(spelled: str) -> int:
    """The bytes DCC stores for a string literal, its length byte included."""
    return 1 + sum(len(string_value(t.text).encode("latin-1")) for t in lex(spelled) if t.kind == "string")


def with_table(literals: list[str], table: str, before: int) -> list[str]:
    """literals (Pascal spellings, in code order) with table, a table_literal, for the jump tables that start before bytes
    ahead of the entry."""
    for k in range(len(literals) + 1):
        if literal_size(table) + sum(map(literal_size, literals[k:])) == before:
            return [*literals[:k], table, *literals[k:]]
    raise SystemExit(f"no string literal ends {before} bytes before the entry, where the jump tables start")


def check_literals(segment: bytes, address: int, literals: list[str], tables: list[str]) -> None:
    """The original must hold the same literals, in the same order, before the routine's entry; a link proves it only
    after a whole build. Those of jump tables count for their size."""
    at = address & 0xFFFF
    for spelled in reversed(literals):
        at -= literal_size(spelled)
        if spelled in tables:
            continue
        text = string_value(spelled).encode("latin-1")
        if segment[at:at + len(text) + 1] != bytes([len(text)]) + text:
            raise SystemExit(f"{address:#x}: the original has another literal than {spelled} at {at:#x}")


LITERAL_OFFSET = re.compile(r"\bCODE_LITERAL\((0x\w+)\)")
# the end of a routine's `#ifdef SPLICE` block; other conditionals may come before it
BLOCK_END = re.compile(r"^\}\n(?:#pragma[^\n]*\n)?#endif", re.M)


def literal_macros(c_text: str) -> re.Pattern[str]:
    """Matches a use of CODE_LITERAL or of a macro that expands to it."""
    names = {"CODE_LITERAL"}
    c_text = c_text.replace("\\\n", " ")  # a wrapped #define is one logical line
    while True:
        more = {m.group(1) for m in DEFINE.finditer(c_text)
                if any(re.search(rf"\b{n}\b", m.group(2)) for n in names)} - names
        if not more:
            return re.compile(r"\b(" + "|".join(sorted(names)) + r")\b")
        names |= more




EXTERNAL = re.compile(r"^\s*(?:procedure|function)\s+(\w+)\s*(?:\([^)]*\))?\s*(?::\s*\w+)?\s*;"
                      r"\s*(?:far\s*;\s*)?external\b", re.I | re.M)


def own_imports(path: Path, symbols: dict[str, tuple[int, int, int]]) -> dict[tuple[int, int, int], str]:
    """Imports the unit itself declares `external`, keyed as symbols.txt keys them: BASM in the unit names them."""
    found = {}
    for m in EXTERNAL.finditer(path.read_bytes().decode("latin-1")):
        target = symbols.get(m.group(1).upper())
        if target and target[0] in (1, 2):
            found[target] = m.group(1)
    return found


def used_units(path: Path) -> list[str]:
    """The lowercased unit names the German build's uses clauses name, in order: a later unit's
    identifier hides an earlier one's (WinTypes.TBitmap hides Graphics.TBitmap)."""
    names, inside = [], False
    for token in lex(path.read_bytes().decode("latin-1")):
        if token.kind == "keyword" and token.text.lower() == "uses":
            inside = True
        elif inside and token.text == ";":
            inside = False
        elif inside and token.kind == "name":
            names.append(token.text.lower())
    return list(dict.fromkeys(names))


TYPED_CONSTANT = re.compile(r"^  (\w+): [^;=]*=", re.M)
ALIAS = re.compile(r"^\s*(\w+)\s*:[^;]*\babsolute\s+(?:\w+\.)?(\w+)\s*;", re.M)
DATA_READ_SIZE = 3  # mov al, moffs8


def data_reads(units: Path, fills: set[int]) -> dict[int, list[tuple[str, int]]]:
    """address -> a BASM read of each typed constant (UNIT.INC) that only filled routines name: without one,
    smart linking drops the constant and every later data address moves."""
    kept: list[str] = []  # code left in Pascal
    filled: dict[str, dict[int, str]] = {}
    for unit in units.glob("*.PAS"):
        if unit.stem.upper() in ("DATAVAL", "SPANDATA"):  # extraction units, not linked into the game
            continue
        text, cursor = unit.read_bytes().decode("latin-1"), 0
        for m in TOP_ROUTINE.finditer(text):
            if (address := int(m.group(1), 16)) in fills:
                _, end, _ = routine_span(text, m.start(2))
                kept.append(text[cursor:m.start()])
                filled.setdefault(unit.stem.upper(), {})[address] = text[m.start():end]
                cursor = end
        kept.append(text[cursor:])
    left = {w.upper() for text in kept for w in re.findall(r"\w+", ALIAS.sub("", re.sub(r"\{[^$][^}]*\}", "", text)))}
    out: dict[int, list[tuple[str, int]]] = {}
    for include in units.glob("*.INC"):
        text = include.read_bytes().decode("latin-1")
        for constant in TYPED_CONSTANT.findall(text):
            names = {constant.upper()} | {a.upper() for a, base in ALIAS.findall(text) if base.upper() == constant.upper()}
            if names & left:
                continue
            own = include.stem.upper()  # its own unit's routines first, then those of the units that use it
            reader = next((a for unit in sorted(filled, key=lambda u: (u != own, u)) for a, body in sorted(filled[unit].items())
                           if names & {w.upper() for w in re.findall(r"\w+", body)}), None)
            if reader is not None:
                name = min((n for n in [constant, *(a for a, base in ALIAS.findall(text) if base.upper() == constant.upper())]
                            if len(n) <= BASM_IDENTIFIER), key=lambda n: n != constant, default=None)
                if name is None:
                    raise SystemExit(f"{include.name}: {constant} is too long for BASM and has no shorter alias")
                read = f"mov al, byte ptr {name}", DATA_READ_SIZE
                if read not in out.setdefault(reader, []):
                    out[reader].append(read)
    return out


def record_keepers(candidates: dict[int, tuple[Path, Routine]], created: dict[int, set[tuple]]) -> set[int]:
    """Filler candidates to keep spliced so DCC still emits every relocation record of the original.

    A filler drops its routine's relocations from the DCC build; link.py can thread a C site into a chain
    but not add a record. Where every site of an original record lies in filler candidates and no filler in
    the segment references its target (created: segment -> record keys, see filler_calls), the candidate
    holding the chain's head (its first-emitted site) keeps its Pascal."""
    sys.path.insert(0, str(project_root() / "tools"))
    from decompile import ORIGINAL
    from rebrew.formats.ne_analysis import NeImage
    from rebrew.formats.ne_relocations import walk_fixup_chain

    image = NeImage(ORIGINAL)
    spans: dict[int, list[tuple[int, int, int]]] = {}
    for address, (_, routine) in candidates.items():
        spans.setdefault(routine.segment, []).append((routine.offset, routine.offset + len(routine.code), address))
    keep: set[int] = set()
    for segment, ranges in spans.items():
        raw = image.seg_bytes(segment - 1)
        for location, fixup in image.fixup_records(segment - 1):
            key = (fixup.address_type & 0xF, fixup.relocation_type & 3, fixup.target, fixup.addend)
            if key in created.get(segment, ()):
                continue
            chain = [location] if fixup.relocation_type & 4 else list(walk_fixup_chain(raw, location))
            owners = [next((a for lo, hi, a in ranges if lo <= site < hi), None) for site in chain]
            if all(owners):
                keep.add(owners[0])
    return keep


def link_into(exe: Path, routines: list[Routine], symbols: dict[str, tuple[int, int, int]]) -> None:
    """Write each C routine and its relocations into the filler DCC left at its address (see link.py)."""
    from rebrew.formats.ne_analysis import NeImage

    image = NeImage(exe)
    data = bytearray(exe.read_bytes())
    segments: dict[int, Segment] = {}
    for routine in routines:
        record = image.segment_records[routine.segment - 1]
        segment = segments.setdefault(routine.segment, Segment(data, record.file_offset, record.length))
        link_routine(segment, routine, symbols)
    for segment in segments.values():
        segment.relink()
    exe.write_bytes(bytes(data))


def check(root: Path, objects: dict[Path, Path], show: bool) -> bool:
    """Compare each compiled routine with its reference bytes; True when all match."""
    sys.path.insert(0, str(root / "tools"))
    from cbuild.omf import listing, mask, mask_far_calls, read_omf
    from decompile import ORIGINAL, logical_segment_bytes
    from rebrew.formats.ne_analysis import NeImage

    image = NeImage(ORIGINAL)
    ok = True
    for source, obj in objects.items():
        addresses = [int(a, 16) for a in C_ADDRESS.findall(source.read_text(encoding="latin-1"))]
        routines = sorted(read_omf(obj).items(), key=lambda kv: kv[1][2])
        if len(routines) != len(addresses):
            raise SystemExit(f"{source.name}: {len(addresses)} ADDRESS comments, {len(routines)} public routines")
        for address, (name, (code, relocated, _)) in zip(addresses, routines):
            segment, offset = address >> 16, address & 0xFFFF
            # Bytes past the stored segment are zero-filled by the loader up to its allocation.
            reference = logical_segment_bytes(image, segment)[offset:offset + len(code)].ljust(len(code), b"\0")
            want = mask(mask_far_calls(reference), relocated)
            got = mask(mask_far_calls(code), relocated)
            ok &= want == got
            print(f"  {unit_of(source)}:{address:#010x} {name:32} {'EXACT' if want == got else 'diff'}")
            if show and want != got:
                for left, right in zip(listing(want) + [""] * 60, listing(got) + [""] * 60):
                    if left or right:
                        print(f"      {left:44} | {right}")
    return ok


def check_edition(root: Path, name: str, sources: list[Path], work: Path, cache: Path) -> bool:
    """Compare the C routines of another edition with its code; True when all match."""
    from decompile import ORIGINAL, logical_segment_bytes
    from rebrew.formats.ne_analysis import NeImage

    exe, map_file, defines = EDITIONS[name]
    if missing := [p for p in (exe, map_file) if not (root / p).is_file()]:
        raise SystemExit(f"--edition {name} needs {', '.join(missing)}")
    german = NeImage(ORIGINAL)
    def compiled(source: Path) -> tuple[Path, bytes]:
        """The unit's object and the constants its offsets name: the German segment's, then the texts of the C."""
        obj = compile_unit(root, source, unit_of(source).lower(), work, defines, cache)
        first = C_ADDRESS.search(source.read_text(encoding="latin-1"))
        segment = logical_segment_bytes(german, int(first[1], 16) >> 16) if first else b""
        return obj, segment.ljust(TEXT_BASE, b"\0") + spell_texts(edition(flatten(source), defines))[1]
    with ThreadPoolExecutor(COMPILERS) as pool:
        objects = dict(zip(map(unit_of, sources), pool.map(compiled, sources), strict=True))
    found = compare(root / exe, root / map_file, objects)
    for unit, rows in found.items():
        for routine, span in rows:
            print(f"  {unit}:{routine:32} " + (f"EXACT at {span.segment + 1:04X}:{span.start:04X}" if span else "diff"))
    total, same = sum(map(len, found.values())), sum(span is not None for rows in found.values() for _, span in rows)
    print(f"{name}: {same} of {total} routines match")
    names, conflicts = name_conflicts(root / exe, objects, found)
    print("\n".join([*conflicts, f"{names} names called or read, {len(conflicts)} conflicts"]))
    return same == total and not conflicts


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--target", choices=TARGETS, action="append", help="default: both")
    parser.add_argument("--check", action="store_true", help="compare routines with the reference, no EXE build")
    parser.add_argument("--edition", choices=EDITIONS, help="with --check: another edition than the German original")
    parser.add_argument("--show", action="store_true", help="with --check: listings for mismatches")
    parser.add_argument("units", nargs="*", help="Pascal units to check, as DUMMY (default: all)")
    args = parser.parse_args()
    root = project_root()
    stage = root / ".scratch" / "c-build"
    work = root / "build" / "c"
    shutil.rmtree(work, ignore_errors=True)
    work.mkdir(parents=True)
    wanted = {u.upper() for u in args.units}
    if wanted - c_sources().keys():
        raise SystemExit(f"no C for {', '.join(sorted(wanted - c_sources().keys()))}")
    sources = [s for u, s in c_sources().items() if not wanted or u in wanted]
    cache = root / ".scratch" / "convert" / "listings"
    if args.edition and not args.check:
        parser.error("--edition needs --check")
    if args.edition:
        return 0 if check_edition(root, args.edition, sources, work, cache) else 1
    if args.check:
        with ThreadPoolExecutor(COMPILERS) as pool:
            objects = pool.map(lambda s: compile_unit(root, s, unit_of(s).lower(), work, ("SPLICE",), cache), sources)
            return 0 if check(root, dict(zip(sources, objects, strict=True)), args.show) else 1
    shutil.rmtree(stage, ignore_errors=True)
    shutil.copytree(root, stage, ignore=lambda d, names: SKIP & set(names) if Path(d) == root else ())
    for include in (stage / "src" / "data").glob("*.INC"):  # build.sh copies them too, but data_reads needs them before
        shutil.copyfile(include, stage / "src" / "main" / include.name)
    total = 0
    spliced: list[tuple[int, bytes, set[int]]] = []
    linked_c: list[Routine] = []
    candidates: dict[int, tuple[Path, Routine]] = {}  # address -> (staged unit, C routine) for a filler
    from decompile import ORIGINAL
    from rebrew.formats.ne_analysis import NeImage
    original = NeImage(ORIGINAL)
    tables: dict[int, list[Routine]] = {}  # address -> its jump tables, where they do not follow the C routine before
    literals: dict[int, list[str]] = {}  # address -> Pascal string literals a filler emits before its entry
    counts: dict[str, tuple[int, int]] = {}  # C file -> (routines, linked by DCC)
    with ThreadPoolExecutor(COMPILERS) as pool:  # each unit as DCC links it, and with its spliced routines
        jobs = [(s, defines) for s in sources for defines in ((), ("SPLICE",))]
        objects = dict(zip(jobs, pool.map(lambda j: compile_unit(root, j[0], unit_of(j[0]).lower(), work, j[1], cache), jobs),
                           strict=True))
    for source in sources:
        unit_name = unit_of(source)
        unit = stage / "src" / "main" / f"{unit_name}.PAS"
        if not unit.is_file():
            raise SystemExit(f"{source.name}: no unit {unit.name}")
        addresses = [int(a, 16) for a in C_ADDRESS.findall(source.read_text(encoding="latin-1"))]
        # Rebrew stages only .pas/.dcu/.dfm/.res/.inc siblings, and DOSBox needs 8.3 names.
        # German-only routines sit under `#ifndef ENGLISH`, as their Pascal under {$IFNDEF ENGLISH}.
        german, english = f"C{unit_name[:7]}.INC", f"E{unit_name[:7]}.INC"
        german_obj = objects[source, ()]
        linked_names = set(read_omf(german_obj))
        everything = sorted(read_omf(objects[source, ("SPLICE",)]).items(), key=lambda kv: kv[1][2])
        if len(everything) != len(addresses):
            raise SystemExit(f"{source.name}: {len(addresses)} ADDRESS comments, {len(everything)} routines with SPLICE")
        text = unit.read_bytes().decode("latin-1")
        # a filler would drop the routines nested in the Pascal body
        tops = {int(m.group(1), 16) for m in TOP_ROUTINE.finditer(text)
                if len(PAS_ADDRESS.findall(text, m.start(), routine_span(text, m.start(2))[1])) == 1}
        c_text = source.read_text(encoding="latin-1")
        bodies = {a: BLOCK_END.split(body)[0] for a, body in zip(addresses, C_ADDRESS.split(c_text)[2::2])}
        literal = literal_macros(c_text)
        sizes = {a: len(code) for a, (_, (code, _, _)) in zip(addresses, everything)}
        starts = sorted(int(x, 16) for x in PAS_ADDRESS.findall(text))
        sites = fixup_targets(work / f"{unit_name.lower()}-s.obj")
        local = {start: ((a >> 16) + 1, a & 0xFFFF) for a, (_, (_, _, start)) in zip(addresses, everything)}
        if len(first := read_omf(work / f"{unit_name.lower()}-s.obj", leading=True)) > len(everything):
            everything.insert(0, (LEADING, first[LEADING]))
            addresses.insert(0, addresses[0] - len(first[LEADING][0]) - 1)  # never right before its routine: detached
        for i, cut in detached_tables(addresses, everything).items():
            name, (code, relocated, start) = everything[i]
            a, segment = addresses[i + 1], (addresses[i + 1] >> 16) + 1
            tables[a] = []
            for first_byte, stop, place in table_places(original.seg_bytes(segment - 1), a, everything[i + 1][1], start + len(code)):
                local[first_byte] = segment, place
                here = range(first_byte - start, stop - start)
                tables[a].append(Routine(segment, place, code[here.start:here.stop],
                                         [(p - here.start, *rest) for p, *rest in sites.get(name, []) if p in here], local,
                                         {p - here.start for p in relocated if p in here}))
            sites[name] = [f for f in sites.get(name, []) if f[0] < cut]
            everything[i] = name, (code[:cut], {p for p in relocated if p < cut}, start)
            sizes[addresses[i]] = cut
        if everything[0][0] == LEADING:
            del everything[0], addresses[0]
        for a, (name, (code, relocated, _)) in zip(addresses, everything):
            if name in linked_names:
                continue
            # a routine that uses a code-segment string literal keeps its Pascal: DCC places the literal
            # before the routine's entry, outside the span the filler replaces
            kept = None
            reserved = sum(len(t.code) for t in tables.get(a, []))  # for jump tables, before the entry
            if a in tops and literal.search(bodies[a]):
                # DCC places the literals in the gap after the routine before, so its size must be known
                before = max((x for x in starts if x < a and x >> 16 == a >> 16), default=None)
                gap = a - before - sizes[before] - reserved if before in sizes else None
                if gap is None and (offsets := [int(x, 16) for x in LITERAL_OFFSET.findall(bodies[a])]):
                    gap = (a & 0xFFFF) - min(offsets) - reserved
                if gap is None or gap > 0:
                    kept = code_literals(text, a, gap)
            if a in tops and (kept or not literal.search(bodies[a])):
                spelled = [table_literal(len(t.code), k) for k, t in enumerate(tables.get(a, []))]
                for t, table in sorted(zip(tables.get(a, []), spelled), key=lambda pair: -pair[0].offset):
                    kept = with_table(kept or [], table, (a & 0xFFFF) - t.offset)
                if kept:
                    check_literals(original.seg_bytes(a >> 16), a, kept, spelled)
                    literals[a] = kept
                candidates[a] = (unit, Routine((a >> 16) + 1, a & 0xFFFF, code, sites.get(name, []), local, relocated))
            else:
                spliced.append((a, code, relocated))
        total += len(addresses)
        addresses = [a for a, (name, _) in zip(addresses, everything) if name in linked_names]
        counts[unit_name] = (len(everything), len(addresses))
        if not addresses:
            continue
        shutil.copy(german_obj, unit.parent / german)
        english_obj = compile_unit(root, source, unit_name.lower(), work, ("ENGLISH",), cache)
        if read_omf(english_obj):
            shutil.copy(english_obj, unit.parent / english)
            link = f"{{$IFDEF ENGLISH}}{{$L {english}}}{{$ELSE}}{{$L {german}}}{{$ENDIF}}"
        else:
            link = f"{{$IFNDEF ENGLISH}}{{$L {german}}}{{$ENDIF}}"
        try:
            text = swap_unit(unit.read_bytes().decode("latin-1"), addresses, link)
        except SystemExit as e:
            raise SystemExit(f"{source.name}: {e}") from None
        unit.write_bytes(text.encode("latin-1"))
    # spliced routines keep the Pascal build's relocated bytes: require their calls, data names and
    # relocated sites to match the original first (reads the SPLICE objects compiled above)
    if not args.units:
        subprocess.run([sys.executable, str(root / "tools" / "cbuild" / "callees.py")], check=True, capture_output=True)
    calls, unreachable, created = filler_calls(stage / "src" / "main", candidates, read_symbols(work / "symbols.txt"),
                                               Oracle(root / ".scratch" / "oracle" / "oracle.json", root / ".scratch" / "oracle")) \
        if not args.units else ({}, set(), {})
    keepers = record_keepers({a: c for a, c in candidates.items() if a not in unreachable}, created)
    print(f"spliced: {len(spliced)} nested or code literal, {len(unreachable)} calling what no filler can name, "
          f"{len(keepers)} keeping a relocation record")
    for address in sorted(unreachable | keepers):
        _, routine = candidates.pop(address)
        spliced.append((address, routine.code, routine.relocated))
    for address, reads in data_reads(stage / "src" / "main", set(candidates)).items():
        calls.setdefault(address, []).extend(reads)
    for unit in sorted({u for u, _ in candidates.values()}):
        fills = {a: len(r.code) for a, (u, r) in candidates.items() if u == unit}
        unit.write_bytes(fill_unit(unit.read_bytes().decode("latin-1"), fills, calls, literals).encode("latin-1"))
    linked_c = [r for _, r in candidates.values()] + [t for a, runs in tables.items() if a in candidates for t in runs]
    for name, (count, by_dcc) in counts.items():
        filled = sum(u.stem == name for u, _ in candidates.values())
        print(f"{c_sources()[name].relative_to(C_ROOT)} ({name}.PAS): {count} routines from C, {by_dcc} linked by DCC, {filled} linked into fillers, "
              f"{count - by_dcc - filled} spliced")
    refs = json.loads((root / "status.json").read_text())
    env = os.environ | {"UV_PROJECT_ENVIRONMENT": str(root / ".venv")}
    failed = False
    for target in args.target or list(TARGETS):
        key, exe = TARGETS[target]
        built = subprocess.run(["./build.sh", target], cwd=stage, env=env, capture_output=True, text=True, errors="replace")
        if built.returncode:
            raise SystemExit(f"build.sh {target} failed:\n{(built.stdout + built.stderr)[-3000:]}")
        if target == "main" and linked_c:
            link_into(stage / "dist" / exe, linked_c, read_symbols(work / "symbols.txt"))
        if target == "main" and spliced:
            splice(stage / "dist" / exe, spliced)
        got = hashlib.sha256((stage / "dist" / exe).read_bytes()).hexdigest()
        want = refs[key]["reference_sha256"]
        print(f"{target}: {exe} {got} {'MATCH' if got == want else 'MISMATCH, want ' + want}")
        failed |= got != want
    print(f"{total} routines built from C")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
