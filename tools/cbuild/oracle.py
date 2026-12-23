"""Answer questions about names the Pascal tree does not declare (VCL, WinTypes) by compiling probes.

Each question becomes one routine of a probe program built by the same Delphi 1 DCC; its machine code is
the answer. Answers are cached in a JSON file, keyed by the question.

Questions:
  ("instance", Class)       -> instance size: the offset DCC gives a Byte field added in a subclass
  ("const", Name)           -> integer value of a constant
  ("size", Type)            -> SizeOf(Type)
  ("member", Class, Member) -> how `X.Member := X.Member` compiles: {"read": access, "write": access}
  ("method", Class, Member) -> how the call `X.Member` (no arguments) compiles: an access
  ("basm", Name, Uses)      -> "kind:segment:offset" (kind 0 internal, 1 or 2 import) a BASM `call Name` reaches with only the units Uses in scope,
                               None when BASM rejects it
  ("unit", Name)            -> the unit a BASM `call Name` reaches with every probe unit in scope, None when BASM rejects it
An access is ["field", offset, width] | ["call", target, words pushed incl. Self] | ["virtual", VMT slot].
Targets are "segment:offset" in the probe EXE: equal targets are the same routine. A question DCC rejects
is answered None.
"""

from __future__ import annotations

import json
import re
import subprocess
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from capstone import CS_ARCH_X86, CS_MODE_16, Cs
from rebrew.formats.ne_analysis import NeImage
from rebrew.formats.ne_relocations import read_segment_fixups

DELPHI_IMAGE = "192.168.0.100:5000/rebrew/delphi:1.0-win16"
PROBE_USES = ("WinTypes", "WinProcs", "SysUtils", "Classes", "Graphics", "Controls", "Forms", "StdCtrls",
              "ExtCtrls", "Buttons", "Dialogs", "Menus", "FileCtrl", "MPlayer")
PARALLEL_PROBES = 4
LIBRARY_UNIT = "System"  # in every program's scope
IMPORT_UNIT = "WinProcs"  # declares the Windows imports
BASM_KINDS = ("basm", "unit")
LINE_LIMIT = 120  # DCC rejects a source line over 127 characters (Error 11)
PUBLIC = re.compile(r"^\s*([0-9A-F]{4}):([0-9A-F]{4})\s+(\w+)\s*$", re.M)
PROBE_NAME = re.compile(r"P(\d+)")
UNIT_CODE = re.compile(r"^\s*([0-9A-F]{4}):([0-9A-F]{4})\s+([0-9A-F]+)H\s+(\w+)\s+CODE\s*$", re.M)
ERROR_LINE = re.compile(r"PROBE\.DPR\((\d+)\): Error")
FIELD = re.compile(r"(byte|word|dword) ptr es:\[di(?: \+ (0x[0-9a-f]+|\d+))?\]")
RESULT_SLOT = re.compile(r"word ptr \[bp - (\d+)\], (0x[0-9a-f]+|\d+)")
WIDTH = {"byte": 1, "word": 2, "dword": 4}
FAR_POINTER_SOURCE = 3


def question_source(i: int, q: tuple) -> str:
    kind = q[0]
    if kind == "instance":
        return f"type X{i} = class({q[1]}) public F{i}: Byte; end;\nprocedure P{i}(X: X{i}); begin X.F{i} := 0; end;"
    if kind == "const":
        return f"function P{i}: LongInt; begin P{i} := {q[1]}; end;"
    if kind == "size":
        return f"function P{i}: Word; begin P{i} := SizeOf({q[1]}); end;"
    if kind == "member":
        return f"procedure P{i}(X: {q[1]}); begin X.{q[2]} := X.{q[2]}; end;"
    if kind == "method":
        return f"procedure P{i}(X: {q[1]}); begin X.{q[2]}; end;"
    if kind in BASM_KINDS:
        return f"procedure P{i}; assembler; asm call {q[1]} end;"
    raise ValueError(f"unknown question {q}")


class Oracle:
    def __init__(self, cache: Path, work: Path) -> None:
        self.cache_path, self.work = cache, work
        self.answers: dict[str, object] = json.loads(cache.read_text()) if cache.is_file() else {}

    def known(self, q: tuple) -> bool:
        return json.dumps(q) in self.answers

    def get(self, q: tuple) -> object:
        return self.answers.get(json.dumps(q))

    def ask(self, questions: list[tuple]) -> None:
        """A BASM name's unit is asked first: a scope without that unit rejects the name, so no probe is spent on it."""
        todo = list(dict.fromkeys(q for q in questions if not self.known(q)))
        names = {q[1] for q in todo if q[0] == "basm"}
        if names:
            self.ask([("unit", name) for name in sorted(names)])
            for q in [q for q in todo if q[0] == "basm"]:
                unit = self.get(("unit", q[1]))
                if unit is None or unit != LIBRARY_UNIT and unit not in q[2]:
                    self.answers[json.dumps(q)] = None
                    todo.remove(q)
        if todo:
            groups: dict[tuple, list[tuple]] = {}
            for q in todo:  # one probe program per uses list
                groups.setdefault(tuple(q[2]) if q[0] == "basm" else PROBE_USES, []).append(q)
            batches = [(group, uses) for uses, group in groups.items()]
            with ThreadPoolExecutor(PARALLEL_PROBES) as pool:
                while batches:
                    batches = [half for halves in pool.map(lambda batch: self.run(*batch), batches) for half in halves]
            self.cache_path.parent.mkdir(parents=True, exist_ok=True)
            self.cache_path.write_text(json.dumps(self.answers, indent=0, sort_keys=True))

    def run(self, todo: list[tuple], uses: tuple[str, ...]) -> list[tuple[list[tuple], tuple[str, ...]]]:
        """One DCC run for the batch. DCC stops at the first error: the parts around the question it names (the halves when it
        names none) are returned to run next."""
        self.work.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=self.work) as name:
            work = Path(name)
            if self.compile(todo, uses, work):
                self.classify_all(todo, work)
                return []
            bad = rejected(todo, uses, work)
        if len(todo) == 1:
            bad = 0
        if bad is None:
            parts = [todo[:len(todo) // 2], todo[len(todo) // 2:]]
        else:
            self.answers[json.dumps(todo[bad])] = None
            rest = todo[bad + 1:]
            parts = [todo[:bad], rest[:len(rest) // 2], rest[len(rest) // 2:]]
        return [(part, uses) for part in parts if part]

    def classify_all(self, todo: list[tuple], work: Path) -> None:
        image = NeImage(work / "PROBE.EXE")
        text = (work / "PROBE.MAP").read_text(errors="replace")
        found = PUBLIC.findall(text)
        units = [(int(s, 16), int(o, 16), int(n, 16), unit) for s, o, n, unit in UNIT_CODE.findall(text)]
        starts = sorted((int(s, 16), int(o, 16), n) for s, o, n in found)  # every public bounds a routine
        for k, (segment, offset, name) in enumerate(starts):
            probe = PROBE_NAME.fullmatch(name)
            if probe:
                index = int(probe.group(1))
                end = next((o for s, o, _ in starts[k + 1:] if s == segment), None)
                answer = classify(image, segment, offset, end, todo[index])
                self.answers[json.dumps(todo[index])] = unit_of(answer, units) if todo[index][0] == "unit" else answer

    def compile(self, todo: list[tuple], uses: tuple[str, ...], work: Path) -> bool:
        body = "\n".join(question_source(i, q) for i, q in enumerate(todo))
        head = probe_head(uses)
        refs, line = [], "  "
        for i, q in enumerate(todo):  # reference every probe so smart linking keeps it
            item = f"Keep(@P{i}); " if q[0] in ("member", "method", "instance", *BASM_KINDS) else f"if P{i} = 0 then; "
            if len(line) + len(item) > LINE_LIMIT:
                refs.append(line)
                line = "  "
            line += item
        refs.append(line)
        text = f"{head}{body}\nbegin\n" + "\n".join(refs) + "\nend.\n"
        (work / "PROBE.DPR").write_text(text, encoding="latin-1")
        # DCC is a 16-bit DOS program in a Docker image; no in-process API exists
        subprocess.run(["docker", "run", "--rm", "-v", f"{work}:/work", "-w", "/work", "--entrypoint", "dcc",
                        DELPHI_IMAGE, "-GD", "PROBE.DPR"], capture_output=True)
        return (work / "PROBE.EXE").is_file() and (work / "PROBE.MAP").is_file()


def probe_head(uses: tuple[str, ...]) -> str:
    units = "uses\n  " + ",\n  ".join(uses) + ";\n" if uses else ""
    return f"program PROBE;\n{{$F+,S-}}\n{units}procedure Keep(P: Pointer); begin end;\n"


def rejected(todo: list[tuple], uses: tuple[str, ...], work: Path) -> int | None:
    """The question whose line DCC's error message names, None when it names another line."""
    log = work / "dccout.txt"
    error = ERROR_LINE.search(log.read_text(errors="replace")) if log.is_file() else None
    if error is None:
        return None
    line = int(error[1]) - probe_head(uses).count("\n")  # from 1 at the first question
    owners = [i for i, q in enumerate(todo) for _ in question_source(i, q).splitlines()]
    return owners[line - 1] if 0 < line <= len(owners) else None


def unit_of(answer: object, units: list[tuple[int, int, int, str]]) -> str | None:
    """The unit an answer to a BASM question lies in."""
    if not isinstance(answer, str):
        return None
    kind, segment, offset = answer.split(":")
    if kind != "0":
        return IMPORT_UNIT
    at = int(segment, 16), int(offset, 16)
    return next((unit for s, o, size, unit in units if s == at[0] and o <= at[1] < o + size), None)


def classify(image: NeImage, segment: int, start: int, end: int | None, q: tuple) -> object:
    raw = image.seg_bytes(segment - 1)
    fixups = read_segment_fixups(image.data, image.segment_records[segment - 1], raw)
    code = []
    for i in Cs(CS_ARCH_X86, CS_MODE_16).disasm(raw[start:end or len(raw)], start):
        code.append(i)
        if i.mnemonic in ("ret", "retf"):  # a probe has one exit; the main block after the last has no public
            break
    kind = q[0]
    if kind in ("const", "size"):
        slots = {int(m.group(1)): int(m.group(2), 0) for i in code if i.mnemonic == "mov"
                 for m in [RESULT_SLOT.fullmatch(i.op_str)] if m}
        if not slots:
            return None
        low = max(slots)  # [bp-4] low word, [bp-2] high word of a LongInt result
        if kind == "size":
            return slots[low]
        value = slots[low] | slots.get(low - 2, 0) << 16
        return value - (1 << 32) if value >= 1 << 31 else value
    accesses: list[list] = []
    pushes = 0
    for i in code:
        if i.mnemonic == "push" and i.op_str != "bp":
            pushes += 1
        if i.mnemonic == "lcall":
            site = next((k for k in fixups if i.address <= k < i.address + i.size), None)
            if site is not None:
                f = fixups[site]
                offset = f.target2 if f.source == FAR_POINTER_SOURCE else int.from_bytes(raw[i.address + 1:i.address + 3], "little")
                accesses.append(["call", f"{f.target1:x}:{offset:x}", pushes])
            else:
                m = re.search(r"\[di(?: \+ (0x[0-9a-f]+|\d+))?\]", i.op_str)
                accesses.append(["virtual", int(m.group(1), 0) if m and m.group(1) else 0])
            pushes = 0
        elif i.mnemonic in ("mov", "push") or i.mnemonic == "les" and not i.op_str.startswith("di"):
            m = FIELD.search(i.op_str)
            if m:  # a field read or write; `les di, es:[di]` (the VMT load) is not one
                accesses.append(["field", int(m.group(2), 0) if m.group(2) else 0, WIDTH[m.group(1)]])
    if kind == "instance":
        return accesses[0][1] if accesses and accesses[0][0] == "field" else None
    if kind == "method":
        return accesses[-1] if accesses else None
    if kind in BASM_KINDS:  # BASM falls back to a same-named import when a method is out of scope: keep the kind
        site = next((k for i in code if i.mnemonic == "lcall"
                     for k in fixups if i.address <= k < i.address + i.size), None)
        return f"{fixups[site].flags & 3}:{accesses[0][1]}" if site is not None and accesses[0][0] == "call" else None
    if not accesses:
        return None
    read, write = accesses[0], accesses[-1]
    if read[0] == "field" and len(accesses) > 2:  # a 4-byte field moves as two words
        read = write = ["field", read[1], sum(a[2] for a in accesses if a[0] == "field") // 2]
    return {"read": read, "write": write}
