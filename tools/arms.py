#!/usr/bin/env python3
"""arms.py — print a decision-table body as one line per leaf, with the guards that select it.

    python3 tools/arms.py 22:0x424F
    python3 tools/arms.py 22:0x424F --store "[bp - 3]"

The bodies in the queue are structured compiler output, so the guards form a tree that can be read off
the linear instruction order: a `cmp`/`jne T` pair means "the path that follows holds when the
comparison is equal, and the path at T holds when it is not", and a leaf is a store of a constant.
Walking the order with a stack of pending negations therefore recovers each leaf's guard path without
a general control-flow reconstruction — which matters because 29 of them in one body is a table, and a
table should be emitted by a generator rather than transcribed by hand.
"""

from __future__ import annotations

import argparse
import re
import sys
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))

import decompile  # noqa: E402


def char_code(value: str) -> str:
    """`#N` for a byte constant, so a `Char` comparison or store type-checks.

    Pascal spells a character code in DECIMAL (`#255`), not hex, and the disassembler prints the
    constant as `0x...`. Round 683: without this the decision-table output cannot be used for a body
    whose operands D1 keeps in a register, which needs `Char` rather than `Byte` (round 682).
    """
    try:
        number = int(value, 0)
    except ValueError:
        return value
    return f"#{number}"


def operand_guard(instruction) -> tuple[str, str] | None:
    """(lhs, rhs) for a `cmp` whose left side is not `al`.

    The name keeps the addressing mode, so a reader can see which record and which field a guard is
    about, and the caller declares the type the name refers to.
    """
    match = re.fullmatch(r"(byte ptr |word ptr )?(.+),\s*(.+)$", instruction.op_str)
    if not match or instruction.mnemonic != "cmp":
        return None
    size, lhs, rhs = match.group(1) or "", match.group(2).strip(), match.group(3).strip()
    if lhs == "al":                       # handled by the two-instruction window below
        return None
    memory = re.fullmatch(r"(es|ss|ds):\[di(?: ([+-]) (0x[0-9a-f]+|\d+))?\]", lhs)
    if memory:
        base = "es" if memory.group(1) == "es" else "ss"
        offset = memory.group(3) or "0"
        sign = memory.group(2) or "+"
        lhs = f"{base}[di{'' if sign == '+' and offset == '0' else f' {sign} {offset}'}]"
    return f"{size}{lhs}", rhs


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("target", help="SEGMENT:OFFSET, e.g. 22:0x424F")
    parser.add_argument("--store", default=None,
                        help="regex for the result slot's operand; detected when omitted")
    parser.add_argument("--binary", type=Path, default=None)
    parser.add_argument("--pascal", action="store_true",
                        help="emit the leaf table as nested `if` source, one store per leaf")
    parser.add_argument("--result", default="Result", help="name for the slot the leaves store into")
    parser.add_argument("--case", action="store_true",
                        help="emit the tree as nested `case` statements, the shape D1 gives a selector")
    parser.add_argument("--chars", action="store_true",
                        help="render constants as Pascal character codes (#N) for Char operands")
    args = parser.parse_args()

    match = re.fullmatch(r"(\d+):(0x[0-9a-fA-F]+|\d+)", args.target)
    if not match:
        raise SystemExit("target must look like 22:0x424F")
    segment, offset = int(match.group(1)), int(match.group(2), 0)
    image = decompile.Image(args.binary or decompile.ORIGINAL)
    classes = decompile.form_classes_by_segment(image)
    function = {f.offset: f for f in decompile.discover(image.segments[segment],
                                                        classes.get(segment, []))}[offset]
    body = decompile.procedure_body(image.segments[segment], function)
    # Default result slot: the local receiving the most constant stores. A slot hard-coded for
    # `22:0x424f` gave other bodies zero leaves (round 696).
    if args.store is None:
        counts: Counter[str] = Counter()
        for instruction in body:
            found = re.fullmatch(r"mov (?:byte|word) ptr (\[bp [-+] (?:0x[0-9a-f]+|\d+)\]), "
                                 r"(?:0x[0-9a-f]+|\d+)",
                                 f"{instruction.mnemonic} {instruction.op_str}")
            if found:
                counts[found.group(1)] += 1
        if not counts:
            raise SystemExit("no constant store found; pass --store")
        slot = counts.most_common(1)[0][0]
        args.store = re.escape(slot)
        print(f"result slot: {slot}")
    store = re.compile(rf"mov\s+byte ptr {args.store},\s*(\S+)$")
    # Carry the compared constant from the `cmp` to its branch.
    comment = re.compile(r"cmp\s+al,\s*(0x[0-9a-f]+|\d+)$")
    # Guards may compare a memory operand (`cmp byte ptr es:[di + 4], 0xff`) or register
    # (`cmp ax, dx`) instead of `al`; these are named, not dropped (rounds 626-627, `operand_guard`).
    out: list[tuple[str, list[str]]] = []
    # The `al` source map is per path and travels with the pending stack (round 674, `22:0x424f`:
    # offset 99 is reached only from the `jne` at 74, so its `al` is `B2` despite `B1` loaded at 76).
    pending: list[tuple[int, str, list[str], dict[str, str]]] = []
    path: list[str] = []
    previous_constant: str | None = None
    previous_guard: tuple[str, str] | None = None
    loaded_from: dict[str, str] = {}          # `al` -> the variable the last load named
    dead = False                              # the previous instruction was an unconditional jump
    for instruction in body:
        address = instruction.address
        matched = False
        # Take every pending entry targeting HERE, not only the top: in an `if/else`, `je L ; <then> ; jmp M`, the
        # following test's `jne`s bury L's entry (round 677). The last pushed match wins, keeping
        # nesting order.
        while True:
            index = None
            for position in range(len(pending) - 1, -1, -1):
                if pending[position][0] == address:
                    index = position
                    break
            if index is None:
                break
            _, guard, saved, saved_loads = pending.pop(index)
            path = saved + ([guard] if guard is not None else [])
            loaded_from.clear()
            loaded_from.update(saved_loads)
            matched = True
        if dead and not matched:
            # After an unconditional jump with no pending target here, the accumulated path does not
            # reach this point: drop it (round 676: an `if/else` printed `P4 <> 1 ; P4 = 1`).
            path = []
        if instruction.mnemonic == "jmp" and instruction.op_str.startswith("0x"):
            # A `jmp` target inherits the current path and `al` map (round 678: without a snapshot
            # `22:0x424f` printed `P4 = 1 ; P4 = 0`).
            pending.append((int(instruction.op_str, 16), None, list(path), dict(loaded_from)))
        dead = instruction.mnemonic == "jmp"
        text = f"{instruction.mnemonic} {instruction.op_str}"
        if instruction.mnemonic == "mov" and instruction.op_str.startswith("al,"):
            loaded = re.fullmatch(r"al, byte ptr \[bp ([+-]) (0x[0-9a-f]+|\d+)\]",
                                  instruction.op_str)
            if loaded:
                sign, raw = loaded.group(1), loaded.group(2)
                depth = -int(raw, 0) if sign == "-" else int(raw, 0)
                loaded_from["al"] = f"B{-depth}" if depth < 0 else f"P{depth}"
            else:
                # Any other `al` load (e.g. `mov al, byte ptr es:[di]`) invalidates the name
                # (round 674 printed `if B1 = 3 then ... if B1 = 0` for `22:0x424f`).
                loaded_from.pop("al", None)
        if (m := comment.match(text)):
            previous_constant = m.group(1)
            previous_guard = None
            continue
        if (named := operand_guard(instruction)) is not None:
            previous_constant = None
            previous_guard = named
            continue
        if (m := store.search(text)):
            out.append((m.group(1), list(path)))
            continue
        if instruction.mnemonic in ("jne", "je") and (previous_constant is not None
                                                      or previous_guard is not None):
            target = int(instruction.op_str, 0)
            if previous_guard is not None:
                # A memory-operand guard: keep both sides as the disassembler names them.
                left, right = previous_guard
                shown = char_code(right) if args.chars else (
                    f"${right[2:]}" if right.lower().startswith("0x") else right)
                equal, unequal = f"{left} = {shown}", f"{left} <> {shown}"
            else:
                # Resolve `al` now, not at print time: each comparison reloads it.
                name = loaded_from.get("al", "al")
                shown = char_code(previous_constant) if args.chars else (
                    f"${previous_constant[2:]}" if previous_constant.lower().startswith("0x")
                    else previous_constant)
                equal, unequal = f"{name} = {shown}", f"{name} <> {shown}"
            if instruction.mnemonic == "jne":
                pending.append((target, unequal, list(path), dict(loaded_from)))
                path = path + [equal]
            else:
                pending.append((target, equal, list(path), dict(loaded_from)))
                path = path + [unequal]
            previous_constant = None
            previous_guard = None
    print(f"{segment}:{offset:#06x}  {function.size} bytes  {len(body)} instructions  "
          f"{len(out)} leaves into `{args.store}`")
    if args.pascal:
        # Unguarded leaves are defaults, emitted first as plain stores (`Result := $ff`).
        def literal(value: str) -> str:
            # Pascal hex is `$`, the disassembler prints `0x`.
            if args.chars:
                return char_code(value)
            return f"${value[2:]}" if value.lower().startswith("0x") else value

        default = [(value, guards) for value, guards in out if not guards]
        for value, _ in default:
            print(f"  {args.result} := {literal(value)};")
        out = [(value, guards) for value, guards in out if guards]
        # Nested, not a flat conjunction: the branch structure decides the bytes.
        def emit(entries, depth: int):
            if not entries:
                return
            if len(entries) == 1 and not entries[0][1]:
                print(f"{'  ' * depth}{args.result} := {entries[0][0]};")
                return
            guard = entries[0][1][0]
            same = [(value, guards[1:]) for value, guards in entries if guards and guards[0] == guard]
            other = [(value, guards) for value, guards in entries if not guards or guards[0] != guard]
            # Exact complements (`x = 0`, `x <> 0`): the else needs no test of its own.
            complements = {guard.replace(" = ", " <> ") if " = " in guard
                           else guard.replace(" <> ", " = ")}
            collapse = bool(other) and all(guards and guards[0] in complements
                                           for _value, guards in other)
            rest = [(value, guards[1:] if guards and guards[0] in complements else guards)
                    for value, guards in other] if collapse else other
            # `end` takes a semicolon unless an `else` follows; DCC rejects it otherwise.
            terminator = "end" if other else "end;"
            print(f"{'  ' * depth}if {guard} then")
            print(f"{'  ' * depth}begin")
            emit(same, depth + 1)
            print(f"{'  ' * depth}{terminator}")
            if other:
                print(f"{'  ' * depth}else")
                print(f"{'  ' * depth}begin")
                emit(rest, depth + 1)
                print(f"{'  ' * depth}end;")

        out = [(literal(value), guards) for value, guards in out]

        def split(guard: str) -> tuple[str, str, str]:
            """(selector, operator, value) for `X = v` and `X <> v`."""
            for operator in (" = ", " <> "):
                if operator in guard:
                    left, _, right = guard.partition(operator)
                    return left, operator, right
            return guard, " = ", "?"

        def emit_case(entries, depth: int):
            """Emit the same tree as `case` statements.

            Round 685 measured that D1 loads a `case` selector into `al` before comparing it, which is
            the `mov al, <operand> ; cmp al, <imm>` shape the targets have. The tree is unchanged: the
            first guard names the selector, the entries sharing it are that case's arms, and everything
            else — including the `<>` complements of the arms already taken — is the `else`.
            """
            if not entries:
                return
            # Fully consumed paths are this level's plain stores; handling them here keeps the walk
            # finite and avoids indexing `guards[0]` of an empty path.
            for value, guards in [(v, g) for v, g in entries if not g]:
                print(f"{'  ' * depth}{args.result} := {value};")
            entries = [(v, g) for v, g in entries if g]
            if not entries:
                return
            # Drop a run of leading `SEL <> u` guards when the path later tests `SEL = w`: D1 emits
            # case arms as `cmp al, v ; jne <next arm>` keeping the register, so `B1 <> 0 ; B1 <> 1 ;
            # B1 = 4` is the fourth arm of one case, not nested. A single `SEL <> v` then `SEL = w`
            # (round 690: an `al` reload, 27 bytes) is the one-step case; a run nested the later
            # arms, a `mov al` reload and 15 bytes in all (round 695). Round 692 guarded arms also
            # taking `SEL = v`; round 693 removed the guard: the real fault was numeric arm order
            # ($10, 3, 4), not the collapse.
            merged = []
            for value, guards in entries:
                trimmed = guards
                while trimmed and split(trimmed[0])[1] == " <> ":
                    name = split(trimmed[0])[0]
                    if any(split(g)[0] == name and split(g)[1] == " = " for g in trimmed[1:]):
                        trimmed = trimmed[1:]
                        continue
                    break
                merged.append((value, trimmed))
            entries = merged
            selector, _operator, _value = split(entries[0][1][0])
            # Keep guards intact here; the arm below strips exactly one.
            inside = [(value, guards) for value, guards in entries
                      if guards and split(guards[0])[0] == selector]
            other = [(value, guards) for value, guards in entries
                     if not guards or split(guards[0])[0] != selector]
            # entries whose whole path is consumed go to the else side, not to an arm
            other.extend((value, []) for value, guards in entries if not guards)
            # arms that share a value belong to one `case` label
            arms: dict[str, list[tuple[str, list[str]]]] = {}
            for value, guards in [e for e in inside if e[1]]:
                _sel, operator, constant = split(guards[0])
                if operator == " <> ":
                    # a negated guard is the else side, not an arm
                    other.append((value, guards))
                    continue
                # `inside` already stripped the selector's guard; this is the next level's first
                # (round 689: stripping it skipped `22:0x424f` from `P6` to `B2`).
                arms.setdefault(constant, []).append((value, guards[1:]))
            if not arms:
                # No `=` for this selector: the `<>` guard is the else side. Consume it, or the
                # recursion never ends.
                emit_case([(v, g[1:] if g and split(g[0])[0] == selector else g)
                           for v, g in entries], depth)
                return
            print(f"{'  ' * depth}case {selector} of")
            # Arms in body order, not numeric: D1 compares in source order (`$10` before `3`).
            for constant in arms:
                label = literal(constant) if not constant.lower().startswith("0x") else f"${constant[2:]}"
                print(f"{'  ' * depth}  {label}:")
                print(f"{'  ' * depth}    begin")
                emit_case(arms[constant], depth + 3)
                print(f"{'  ' * depth}    end;")
            if other:
                print(f"{'  ' * depth}else")
                print(f"{'  ' * depth}  begin")
                emit_case([(v, g[1:] if g and split(g[0])[0] == selector else g)
                           for v, g in other], depth + 2)
                print(f"{'  ' * depth}  end;")
            print(f"{'  ' * depth}end;")

        if args.case:
            emit_case(out, 1)
            counts = Counter(value for value, _ in out)
            print(f"{{ {len(out)} leaves, {len(counts)} distinct values }}")
            return 0
        emit(out, 1)
        counts = Counter(value for value, _ in out)
        print(f"{{ {len(out)} leaves, {len(counts)} distinct values }}")
        return 0
    for value, guards in out:
        # `--chars` also spells `Char` leaf values as `#N`, like the guards.
        shown_value = char_code(value) if args.chars else value
        print(f"  {shown_value:>6}  <-  " + " ; ".join(guards))
    counts = Counter(value for value, _ in out)
    print(f"  distinct values: {len(counts)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
