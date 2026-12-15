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
An access is ["field", offset, width] | ["call", target, words pushed incl. Self] | ["virtual", VMT slot].
Targets are "segment:offset" in the probe EXE: equal targets are the same routine. A question DCC rejects
is answered None.
"""

from __future__ import annotations

import json
import re
import subprocess
from pathlib import Path

from capstone import CS_ARCH_X86, CS_MODE_16, Cs
from rebrew.formats.ne_analysis import NeImage
from rebrew.formats.ne_relocations import read_segment_fixups

DELPHI_IMAGE = "192.168.0.100:5000/rebrew/delphi:1.0-win16"
PROBE_USES = ("WinTypes", "WinProcs", "SysUtils", "Classes", "Graphics", "Controls", "Forms", "StdCtrls",
              "ExtCtrls", "Buttons", "Dialogs", "Menus", "FileCtrl", "MPlayer")
LINE_LIMIT = 120  # DCC rejects a source line over 127 characters (Error 11)
PUBLIC = re.compile(r"^\s*([0-9A-F]{4}):([0-9A-F]{4})\s+(\w+)\s*$", re.M)
PROBE_NAME = re.compile(r"P(\d+)")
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
    if kind == "basm":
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
        todo = list(dict.fromkeys(q for q in questions if not self.known(q)))
        if todo:
            groups: dict[tuple, list[tuple]] = {}
            for q in todo:  # one probe program per uses list
                groups.setdefault(tuple(q[2]) if q[0] == "basm" else PROBE_USES, []).append(q)
            for uses, group in groups.items():
                self.run(group, uses)
            self.cache_path.parent.mkdir(parents=True, exist_ok=True)
            self.cache_path.write_text(json.dumps(self.answers, indent=0, sort_keys=True))

    def run(self, todo: list[tuple], uses: tuple[str, ...]) -> None:
        """One DCC run for the batch; DCC stops at the first error, so a failed batch is bisected."""
        exe = self.compile(todo, uses)
        if exe is None:
            if len(todo) == 1:
                self.answers[json.dumps(todo[0])] = None
                return
            half = len(todo) // 2
            self.run(todo[:half], uses)
            self.run(todo[half:], uses)
            return
        image = NeImage(exe)
        found = PUBLIC.findall((self.work / "PROBE.MAP").read_text(errors="replace"))
        starts = sorted((int(s, 16), int(o, 16), n) for s, o, n in found)  # every public bounds a routine
        for k, (segment, offset, name) in enumerate(starts):
            probe = PROBE_NAME.fullmatch(name)
            if probe:
                index = int(probe.group(1))
                end = next((o for s, o, _ in starts[k + 1:] if s == segment), None)
                self.answers[json.dumps(todo[index])] = classify(image, segment, offset, end, todo[index])

    def compile(self, todo: list[tuple], uses: tuple[str, ...]) -> Path | None:
        self.work.mkdir(parents=True, exist_ok=True)
        for old in self.work.glob("PROBE.*"):
            old.unlink()
        body = "\n".join(question_source(i, q) for i, q in enumerate(todo))
        refs, line = [], "  "
        for i, q in enumerate(todo):  # reference every probe so smart linking keeps it
            item = f"Keep(@P{i}); " if q[0] in ("member", "method", "instance", "basm") else f"if P{i} = 0 then; "
            if len(line) + len(item) > LINE_LIMIT:
                refs.append(line)
                line = "  "
            line += item
        refs.append(line)
        text = ("program PROBE;\n{$F+,S-}\n" + ("uses\n  " + ",\n  ".join(uses) + ";\n" if uses else "")
                + f"procedure Keep(P: Pointer); begin end;\n{body}\nbegin\n" + "\n".join(refs) + "\nend.\n")
        (self.work / "PROBE.DPR").write_text(text, encoding="latin-1")
        # DCC is a 16-bit DOS program in a Docker image; no in-process API exists
        subprocess.run(["docker", "run", "--rm", "-v", f"{self.work}:/work", "-w", "/work", "--entrypoint", "dcc",
                        DELPHI_IMAGE, "-GD", "PROBE.DPR"], capture_output=True)
        exe = self.work / "PROBE.EXE"
        return exe if exe.is_file() and (self.work / "PROBE.MAP").is_file() else None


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
    if kind == "basm":  # BASM falls back to a same-named import when a method is out of scope: keep the kind
        site = next((k for i in code if i.mnemonic == "lcall"
                     for k in fixups if i.address <= k < i.address + i.size), None)
        return f"{fixups[site].flags & 3}:{accesses[0][1]}" if site is not None and accesses[0][0] == "call" else None
    if not accesses:
        return None
    read, write = accesses[0], accesses[-1]
    if read[0] == "field" and len(accesses) > 2:  # a 4-byte field moves as two words
        read = write = ["field", read[1], sum(a[2] for a in accesses if a[0] == "field") // 2]
    return {"read": read, "write": write}
