"""Rewrite Borland C++ 3.1 `-S` assembly toward Delphi 1 code shape.

    asmopt.py IN.ASM OUT.ASM SOURCE.C [--splice]

`--splice` keeps near calls into the same file as fixups (`SPLICE_<name>`),
for code that c_build.py writes over the Pascal-built EXE.

A `/* FRAME n */` comment directly before a C definition sets its `enter`
size to n: Delphi reserves unused locals that a C compiler drops. It may only
grow the frame, so every compiled local keeps its offset.

A `/* STRING RESULT */` comment before a definition or an `extern` marks a
Delphi `string` function: its first parameter is the hidden result pointer,
which the caller pushes first and pops itself, so the definition returns 4
bytes fewer and, after a call, the result pointer still on the stack serves
as the next argument (Borland's re-push of that local is dropped).
A `/* REF ARGS */` comment before an `extern` marks a routine whose far pointer
parameters are `var` or `string` references: a far pointer local passed to it
is Delphi's address of `P^`, pushed as `les di, P; push es; push di`, while a
plain Pointer value still goes as two word pushes.
`Byte S[256]; StrParam(S, Arg);` is Delphi's copy of a value `string`
parameter, expanded inline.

A C name `Type__Method` becomes `TYPE@METHOD`, the Turbo Pascal object-file
name of a method, so C can define and call Delphi methods.

SOURCE.C supplies each function's return type, which decides the AX/DX byte
halves still live at `ret` (none for `void`, AL for a byte, AX for a word,
all of AX and DX otherwise). Liveness tracks byte halves.

Runs before the assembler (Open Watcom `wasm`, which reproduces Borland's own
objects byte for byte), so a rewrite may change code length: the assembler
lays out jumps and relocations again. Each rule keeps behaviour and checks
the registers it touches:

- reload: drop `les r, P` / `mov r, P` when r (and ES) already hold P and
  nothing on the straight-line path since wrote r, ES or memory that may
  alias P (see `_may_alias`); a label or call forgets everything, except a `case` arm label reached only by a `je` after a compare of AL/AX, which keeps the `les` pointers known at that `je`. `push es; les si, P; <op es:[si…]>; pop es` with
  P already in ES:BX becomes the op through BX, and an unused `push si` /
  `pop si` pair goes.
- long order: two adjacent `mov`s touching words d+2 then d of the same
  operand are swapped (Delphi handles the low word first). A copy through
  AX/DX also swaps the registers, only if AX and DX are dead afterwards.
- arm duplication: `L: jmp L2` followed by an unreachable `jmp L3` gets the
  body of block L2 (which must fall through to L3) in place of the first jump;
  a `jmp L3` right before `L:` is retargeted to the kept `jmp L3`, since
  Delphi does not thread jumps.
- index: `shl ax, n; mov bx, ax` -> `mov bx, ax; shl bx, n` when AX is dead.
- store order: `mov bx, A; mov al, B; mov [..bx..], al` loads B first.
- division: `mov cx, imm; cwd` -> `cwd; mov cx, imm`; `idiv; mov m, dl` ->
  `idiv; xchg dx, ax; mov m, al` when AX and DX are dead after.
- BX -> DI throughout a procedure that never uses DI, BL, BH, XLAT or a
  BX+index address (Delphi indexes through DI; see delphify.py for the
  `-r-` requirement); a BX write that only feeds a call stays BX (System's LongInt divide takes BX:CX).
- far arguments: forward a far pointer through ES:DI, push a global's
  address as `mov di, offset; push ds; push di` and nil as `xor ax, ax;
  push ax; push ax` (see `far_args`).
- idioms: fold `mov ax, m; [mov r, n;] imul ax, ax, k` into `[mov r, n;] imul ax, m, k` (the fold for any word register); `mov ah, 0`
  -> `xor ah, ah` where `flags_dead` (which follows jumps) holds; `jg a; jl b` -> `jl b; jg a`;
  `push ss; lea ax, m; push ax` -> `lea di, m; push ss; push di` when AX is dead;
  `imul ax, ax, k; mov bx, ax` (or `di`) -> `imul bx, ax, k` when AX is dead;
  `or al, al` -> `cmp al, 0` before a compare chain on AL; a one-label `switch` on a byte (`mov ah, 0; or ax, ax`) -> `cmp al, 0`; Borland's LongInt
  negate (high word in AX) -> `not dx; neg ax; sbb dx, -1` (low word in AX).
- far pointer fields passed as arguments (`far_field_args`), typed by the
  callee's prototype in SOURCE.C.
- Delphi never threads jumps. Where `-O` threads one into another, compile
  the function under `#pragma option -O-` (Borland then keeps each `jmp` to
  the construct's own end) and restore `-O` after it.
- Pascal `for` loops: C writes `for (;;) { S; if (I == E) break; I++; }`; `rotate_loops`
  moves the increment before the body, with Delphi's entry jump and bottom `jne`.
- a `case` written as `if (V == a) ... else if (V == b)`: `case_register` loads V into AL/AX once, as Delphi does.
- a `for` entry `I = K; if (I > E) goto out;`: `for_entry` tests K in AX and stores I after the jump.
- `A * B` on LongInts: `long_mul_args` loads the operands for System's multiply in Delphi's order.
- LongInt compares and `F + K`: `long_compare_order` and `long_add_const` use Delphi's branch order and register roles.
- `Map[X][Y]` on a 251 x 251 map: `map_index_dx` loads Y into DX first, as Delphi does.
- `F += K` on a word field through ES: `field_add` loads, adds and stores through AX, as Delphi does.
- `X = 0` on a word: `zero_word_store` emits Delphi's `xor ax, ax; mov X, ax` where AX is dead.
- cross-jumps: Borland merges identical arm tails; `uncross` copies the tail
  back into each forward `jmp` (see `uncross`).
- empty `case 0`: `zero_arm_switch` restores its table entry and Delphi's AX selector
  (see `zero_arm_switch`).
- code-segment string literals: C writes `((unsigned long)_CS << 16) | K` (K copied from the
  original); `code_literal` turns Borland's `xor ax, ax; or ax, K; push cs; push ax` into
  `mov di, K; push cs; push di`.
- class references: a constructor's far VMT pointer, `mov di, offset X; mov ax, seg X; push ax;
  push di`, becomes Delphi's `mov ax, offset X; mov dx, seg X; push dx; push ax` (see `class_reference`; the VMT symbol must end `_VMT`).
- far pointer locals: `local_pointer_slots` reads `far *` fields of a `/* FRAME n */` function's
  `struct { ... } L;`; `frame_pointer_args` fills them through `les di` and pushes them as ES:DI;
  `virtual_self` loads a field object once for a virtual call.
- `/* ARM CALLS */` before a definition: `uncross` treats each if/else arm as ending with its own call, so a
  cross-jumped tail is cut after the arm's call (before the next test, or before the next shared call).
- `G^ + AX` (a far global plus an index) is formed in ES:DI, pushed or stored to a pointer local (`far_global_index`).
- a `with G^[k]` pointer local is formed in ES:DI with an imm16 add and not stored when never read (`unread_with`).
- a pointer local stored from ES:DI is not reloaded right after the store (`stored_pointer_reload`).
- `T^[i, j]` through a far global pointer is formed in ES:DI with Delphi's register roles (`far_table_2d`).
- a string function's result passed on as the last argument keeps Delphi's single far push (`nested_string_result`), also through `T := T + S` concatenations on the same temp and calls that compute its argument.
- under `/* ARM CALLS */`, `back_tail` copies a tail reached by a backward `jmp` into an earlier arm back over the jump.
- `/* WIDE SUB */` before a definition: `wide_sub` restores Delphi's 32-bit `Word(F - L())` after a LongInt call.
- `/* DI UNSAVED */` before a definition: `unsaved_di` drops Borland's `push di` / `pop di`, for a
  routine that writes `_DI` where Delphi does not save it.
- embedded objects: `embedded_self_call` forms the Self of a virtual call on an object embedded
  in a far global's target in ES:DI, as Delphi does.
- store tails: a `jmp` to frame stores of registers set before the label gets its own
  copy of the stores (see `store_tail`).
- LongInt register names: Borland's DX:low, AX:high pair is renamed to AX:low,
  DX:high where the code only moves, compares and jumps (see `long_pair_names`).
- LongInt read-modify-write: `mov dx, lo; mov ax, hi; add; adc; push dx;
  push ax; ... pop ax; mov hi, ax; pop ax; mov lo, ax` becomes Delphi's
  AX = low, DX = high, held in CX:BX, when BX and CX are unused in between
  and AX/DX are dead after.
"""

import itertools
import re
import sys
from pathlib import Path

LABEL = re.compile(r"^([@\w]+):\s*$")
INSTR = re.compile(r"^\t(\w+)\t?(.*)$")
BYTE_PARTS = {"ax": {"ax", "al", "ah"}, "bx": {"bx", "bl", "bh"}, "cx": {"cx", "cl", "ch"},
              "dx": {"dx", "dl", "dh"}, "si": {"si"}, "di": {"di"}}
WORD_REGS = ("ax", "bx", "cx", "dx", "si", "di")
IMPLICIT = {"cwd", "cbw", "mul", "div", "idiv", "imul", "xchg", "lods", "stos", "movs", "rep",
            "int", "in", "out", "lodsb", "stosb", "movsb", "lodsw", "stosw", "movsw", "pusha", "popa"}
STATEMENT_LABELS: set[str] = set()  # Borland labels followed by a C source line: a real join, not a cross-jump
UNCROSS_LABELS = itertools.count()  # labels must be unique across the whole .asm file
LIVENESS_LIMIT = 64
IDENT = 32  # Borland C++ keeps 32 significant characters of an identifier
# src/c spells types the C way; this module's tables key on the Delphi-shaped names
CANONICAL_TYPES = {"uint8_t": "Byte", "int8_t": "ShortInt", "uint16_t": "Word", "int16_t": "int",
                   "uint32_t": "unsigned long", "int32_t": "long"}
C_TYPE_WORDS = {"void", "char", "short", "int", "long", "unsigned", "signed"}
QUOTED = re.compile(r"/\*.*?\*/|//[^\n]*|'(?:\\.|[^'\\])*'|\"(?:\\.|[^\"\\])*\"", re.S)


def struct_typedefs(text: str) -> list[str]:
    """The names `typedef struct [TAG] { ... } NAME;` declares (braces nest)."""
    names = []
    for m in re.finditer(r"\btypedef\s+struct\b[^{;]*\{", text):
        depth, i = 1, m.end()
        while depth and i < len(text):
            depth += {"{": 1, "}": -1}.get(text[i], 0)
            i += 1
        name = re.match(r"\s*(\w+)", text[i:])
        if name:
            names.append(name.group(1))
    return names


def canonical(source: str) -> str:
    """source as this module's patterns read it, spelling out what `-ml -p` leaves implicit: a file-level
    function or a function pointer typedef with no calling convention is `far pascal` (`near` alone is
    `near pascal`), a pointer to a known type that is not `near` is `far`, and fixed-width type names
    are the Delphi-shaped ones. Comments and literals are kept. Idempotent."""
    kept: list[str] = []
    def hide(m: re.Match[str]) -> str:
        kept.append(m.group(0))
        return f"\0{len(kept) - 1}\0"
    text = QUOTED.sub(hide, source)
    text = re.sub(r"\b(" + "|".join(CANONICAL_TYPES) + r")\b", lambda m: CANONICAL_TYPES[m.group(1)], text)
    text = re.sub(r"\b(NEAR|FAR|CDECL)\b", lambda m: m.group(1).lower(), text)  # src/c/include/platform.h
    # under -p a near routine or near data is pascal: `near X` -> `near pascal X` (a `near *` pointer stays)
    text = re.sub(r"\bnear\b(?!\s*\*)(?!\s+(?:pascal|cdecl)\b)", "near pascal", text)
    types = C_TYPE_WORDS | set(re.findall(r"\btypedef\b[^;{]*?\b(\w+)\s*(?:\[[^\]]*\]\s*)*;", text)) \
        | set(struct_typedefs(text)) | {"Byte", "Word", "ShortInt", "TObject"}
    text = re.sub(r"\b(" + "|".join(sorted(types)) + r")(\s*)\*", lambda m: f"{m.group(1)} far *", text)
    text = re.sub(r"\b(struct\s+\w+)(\s*)\*", r"\1 far *", text)  # `struct TAG *`
    while re.search(r"far \*\s*\*", text):  # every level of a pointer to pointer is far too
        text = re.sub(r"far \*\s*\*", "far * far *", text)
    def declarator(m: re.Match[str]) -> str:
        head, name = m.group(1), m.group(2)
        if re.search(r"\b(?:pascal|cdecl|interrupt)\b", head) or name in types:
            return m.group(0)
        if re.search(r"\b(?:near|far)\s*$", head):
            return f"{head.rstrip()} pascal {name}("
        return f"{head.rstrip()} far pascal {name}("
    # a definition or prototype: `[extern] TYPE NAME(` at the start of a line
    text = re.sub(r"^(?!(?:return|else|case|goto|do|if|while|for|switch|typedef|sizeof)\b)((?:\0\d+\0\s*)*(?:extern\s+)?(?:const\s+|volatile\s+|unsigned\s+|signed\s+|struct\s+)*\w+[\w\s*]*?[\s*])(\w+)\s*\(",
                  declarator, text, flags=re.M)
    # `typedef R (*NAME)(...)`: the convention goes inside the parentheses
    text = re.sub(r"(\btypedef\b[^;(]*\()\s*((?:far\s+|near\s+)?)(?!pascal\b|cdecl\b|far\s+pascal\b|near\s+pascal\b)\*",
                  lambda m: f"{m.group(1)}{m.group(2) or 'far '}pascal *", text)
    return re.sub(r"\0(\d+)\0", lambda m: kept[int(m.group(1))], text)
LONG_REGS = ("ax", "dx")


def split_ops(text: str) -> list[str]:
    depth, cut = 0, None
    for i, ch in enumerate(text):
        depth += ch == "["
        depth -= ch == "]"
        if ch == "," and depth == 0:
            cut = i
            break
    return [text.strip()] if cut is None else [text[:cut].strip(), text[cut + 1:].strip()]


DB_ADD_DI = re.compile(r"\s*db\s+81h,0C7h,(\d+),(\d+)\s*$")


def parse(line: str) -> tuple[str, list[str]] | None:
    d = DB_ADD_DI.match(line)
    if d:  # Delphi's `add di, imm16` emitted as bytes; analysis must still see DI change
        return ("add", ["di", str(int(d.group(1)) | int(d.group(2)) << 8)])
    if re.match(r"\s*db\s+89h,0C7h\s*$", line):
        return ("mov", ["di", "ax"])
    m = INSTR.match(line)
    return (m.group(1), split_ops(m.group(2)) if m.group(2).strip() else []) if m else None


def regs_in(text: str) -> set[str]:
    words = set(re.findall(r"\b[a-z]{2}\b", text))
    return {r for r, parts in BYTE_PARTS.items() if parts & words} | ({"es"} & words)


def split_disp(op: str) -> tuple[str, int] | None:
    """`word ptr es:[bx+11]` -> ("es:[bx]", 11); `word ptr DGROUP:_X+2` -> ("DGROUP:_X", 2)."""
    op = re.sub(r"^(byte|word|dword) ptr ", "", op)
    m = re.fullmatch(r"(.*?)\[(\w+)([+-]\d+)?\]", op)
    if m:
        return f"{m.group(1)}[{m.group(2)}]", int(m.group(3) or 0)
    m = re.fullmatch(r"([A-Za-z_@:][\w:@]*)([+-]\d+)?", op)
    if m and not re.fullmatch(r"[a-z]{2}", m.group(1)):
        return m.group(1), int(m.group(2) or 0)
    return None


def is_mem(op: str) -> bool:
    return "[" in op or "ptr" in op or ":" in op


def label_index(lines: list[str], name: str) -> int | None:
    for i, line in enumerate(lines):
        m = LABEL.match(line)
        if m and m.group(1) == name:
            return i
    return None


HALVES = {"ax": {"al", "ah"}, "bx": {"bl", "bh"}, "cx": {"cl", "ch"}, "dx": {"dl", "dh"}}
# Halves live at `ret`, by C return type; anything else counts as AX and DX.
RESULT_HALVES = {"void": set(), "Byte": {"al"}, "ShortInt": {"al"}, "char": {"al"},
                 "Word": {"al", "ah"}, "int": {"al", "ah"}, "short": {"al", "ah"}, "unsigned": {"al", "ah"}}
ALL_RESULT = {"al", "ah", "dl", "dh"}


def halves_in(text: str) -> set[str]:
    """Registers named in text, 16-bit general registers split into byte halves."""
    out: set[str] = set()
    for word in re.findall(r"\b[a-z]{2}\b", text):
        if word in HALVES:
            out |= HALVES[word]
        elif any(word in v for v in HALVES.values()) or word in ("si", "di", "es"):
            out.add(word)
    return out


def dead(lines: list[str], start: int, regs: set[str], seen: frozenset[int] = frozenset()) -> bool:
    """True when every path from `start` overwrites each of regs before reading it."""
    live = halves_in(" ".join(regs))
    i, steps = start, 0
    while live and i < len(lines) and steps < LIVENESS_LIMIT:
        if i in seen:
            return True  # loop back to a point already shown safe on this path
        seen = seen | {i}
        steps += 1
        p = parse(lines[i])
        if p is None:
            i += 1
            continue
        mnem, ops = p
        if mnem == "call":
            return True  # neither convention passes values in AX or DX
        if mnem in ("ret", "retf"):
            return not live & RESULT
        if mnem == "cbw":  # reads AL, writes AH
            if "al" in live:
                return False
            live -= {"ah"}
            i += 1
            continue
        if mnem in ("cwd", "div", "idiv"):  # cwd: AX -> DX; div: DX:AX and the operand -> AX, DX
            reads = {"al", "ah"} | (set() if mnem == "cwd" else {"dl", "dh"} | halves_in(ops[0]))
            if live & reads:
                return False
            live -= {"dl", "dh"} | (set() if mnem == "cwd" else {"al", "ah"})
            i += 1
            continue
        if mnem in IMPLICIT and not (mnem == "imul" and len(ops) == 2 and "," in ops[1]):  # `imul r, m, k` writes only r
            return False
        if mnem == "jmp":
            target = label_index(lines, ops[0].split()[-1])
            return target is not None and dead(lines, target, live, seen)
        if mnem.startswith("j") or mnem.startswith("loop"):
            target = label_index(lines, ops[0].split()[-1])
            if target is None or not dead(lines, target, live, seen):
                return False
            i += 1
            continue
        if mnem == "mov" and ops[0] == "al" and i + 1 < len(lines) and parse(lines[i + 1]) == ("push", ["ax"]) \
                and "al" not in halves_in(ops[1]):
            live -= {"al", "ah"}  # a byte argument: the callee ignores the AH it pushes
            i += 2
            continue
        reads = set().union(*(halves_in(o) for o in ops[1:])) if len(ops) > 1 else set()
        dest = ops[0] if ops else ""
        pure_write = mnem in ("mov", "les", "lds", "lea", "pop") and not is_mem(dest) or mnem == "imul" and len(ops) == 2 and "," in ops[1] \
            or mnem in ("xor", "sub") and len(ops) == 2 and ops[0] == ops[1] and not is_mem(dest)  # zeroing idiom
        if pure_write and mnem in ("xor", "sub"):
            reads = set()
        if not pure_write:
            reads |= halves_in(dest)
        if reads & live:
            return False
        if pure_write:
            live -= halves_in(dest) | ({"es"} if mnem == "les" else {"ds"} if mnem == "lds" else set())
        i += 1
    return not live


def code_literal(lines: list[str]) -> list[str]:
    """A far pointer to a string constant in the code segment, written in C as
    `((unsigned long)_CS << 16) | K`: Borland's `xor ax, ax; or ax, K; push cs; push ax` -> Delphi's
    `mov di, K; push cs; push di` where AX and DI are dead."""
    out = list(lines)
    i = 0
    while i + 4 <= len(out):
        q = [parse(x) for x in out[i:i + 4]]
        if all(q) and q[0] == ("xor", ["ax", "ax"]) and q[1][0] == "or" and q[1][1][0] == "ax" \
                and re.fullmatch(r"\d+", q[1][1][1]) and q[2] == ("push", ["cs"]) and q[3] == ("push", ["ax"]) \
                and dead(out, i + 4, {"ax", "di"}):
            out[i:i + 4] = [f"\tmov\tdi,{q[1][1][1]}", "\tpush\tcs", "\tpush\tdi"]
        i += 1
    return out


def far_global_index(lines: list[str]) -> list[str]:
    """`G^ + AX` for a far pointer global G, formed in ES:DI as Delphi does: pushed as an argument
    (`mov dx, G; add dx, ax; push G+2; push dx`) or stored to a pointer local (`mov di, G; mov dx, G+2;
    add di, ax; mov [bp-n], di; mov [bp-n+2], dx`) -> `les di, G; add di, ax; ...` with ES:DI free."""
    out = list(lines)
    for i in range(len(out) - 3):
        q = [parse(x) for x in out[i:i + 5]] + [None] * 5
        if all(q[:4]) and q[0][0] == "mov" and q[0][1][0] == "dx" and (g := q[0][1][1]).startswith("word ptr DGROUP:") \
                and q[1] == ("add", ["dx", "ax"]) and q[2] == ("push", [f"{g}+2"]) and q[3] == ("push", ["dx"]) \
                and dead(out, i + 4, {"dx", "ax"}) and _es_di_free(out, i + 4):
            out[i:i + 4] = [f"\tles\tdi,d{g}", "\tadd\tdi,ax", "\tpush\tes", "\tpush\tdi"]
        elif all(q[:5]) and q[0][0] == "mov" and q[0][1][0] == "di" and (g := q[0][1][1]).startswith("word ptr DGROUP:") \
                and q[1] == ("mov", ["dx", f"{g}+2"]) and q[2] == ("add", ["di", "ax"]) \
                and (s := re.fullmatch(r"word ptr \[bp-(\d+)\]", q[3][1][0])) and q[3] == ("mov", [q[3][1][0], "di"]) \
                and q[4] == ("mov", [f"word ptr [bp-{int(s.group(1)) - 2}]", "dx"]) and dead(out, i + 5, {"dx"}):
            out[i:i + 5] = [f"\tles\tdi,d{g}", "\tadd\tdi,ax", out[i + 3], f"\tmov\t{q[4][1][0]},es"]
    return out


def unread_with(lines: list[str]) -> list[str]:
    """A `with G^[k]` pointer local: Borland forms `G + K` in DX:AX, stores it and reloads it
    (`mov dx, G; mov ax, G+2; add dx, K; mov [bp-n], dx; mov [bp-n+2], ax; les di, [bp-n]`); Delphi
    forms it in ES:DI with an imm16 add. Such a local the routine never reads is not stored at all."""
    out = list(lines)
    formed: set[int] = set()
    i = 0
    while i + 5 < len(out):
        q = [parse(x) for x in out[i:i + 6]]
        i += 1
        if all(q) and q[0][0] == q[1][0] == "mov" and q[0][1][0] == "dx" and (g := q[0][1][1]).startswith("word ptr DGROUP:") \
                and q[1][1] == ["ax", f"{g}+2"] and q[2][0] == "add" and q[2][1][0] == "dx" and re.fullmatch(r"\d+", q[2][1][1]) \
                and (s := re.fullmatch(r"word ptr \[bp-(\d+)\]", q[3][1][0])) and -int(s.group(1)) in POINTERS \
                and q[3] == ("mov", [q[3][1][0], "dx"]) and q[4] == ("mov", [f"word ptr [bp-{int(s.group(1)) - 2}]", "ax"]) \
                and q[5] == ("les", ["di", f"dword ptr [bp-{s.group(1)}]"]) and dead(out, i + 5, {"ax", "dx"}):
            k = int(q[2][1][1])
            formed.add(-int(s.group(1)))
            out[i - 1:i + 5] = [f"\tles\tdi,d{g}", f"\tdb\t81h,0C7h,{k & 0xFF},{k >> 8}",  # Delphi's imm16 `add di, k`
                            f"\tmov\t{q[3][1][0]},di", f"\tmov\t{q[4][1][0]},es"]
    for slot in formed:
        lo, hi = f"[bp{slot:+d}]", f"[bp{slot + 2:+d}]"
        reads = [x for x in out if parse(x) and any(lo in op or hi in op for op in parse(x)[1][1:])
                 or (parse(x) and parse(x)[0] in ("push", "les", "cmp") and any(lo in op or hi in op for op in parse(x)[1]))]
        if not reads:
            out = [x for x in out if parse(x) not in (("mov", [f"word ptr {lo}", "di"]), ("mov", [f"word ptr {hi}", "es"]))]
    return out


def stored_pointer_reload(lines: list[str]) -> list[str]:
    """`mov [bp-n], di; mov [bp-n+2], es; les di, [bp-n]`: ES:DI already holds the value just stored, and
    Delphi does not reload it."""
    out = list(lines)
    i = 0
    while i + 2 < len(out):
        a, b, c = (parse(x) for x in out[i:i + 3])
        m = a and a[0] == "mov" and a[1][1] == "di" and re.fullmatch(r"word ptr \[bp-(\d+)\]", a[1][0])
        if m and b == ("mov", [f"word ptr [bp-{int(m.group(1)) - 2}]", "es"]) \
                and c == ("les", ["di", f"dword ptr [bp-{m.group(1)}]"]):
            del out[i + 2]
        i += 1
    return out


def unsaved_di(lines: list[str]) -> list[str]:
    """Drop the `push di` / `pop di` pair Borland wraps around a routine that writes DI, when
    those are the only pushes and pops of DI."""
    pairs = [i for i, x in enumerate(lines) if parse(x) in (("push", ["di"]), ("pop", ["di"]))]
    if len(pairs) != 2 or parse(lines[pairs[0]])[0] != "push":
        return lines
    return [x for i, x in enumerate(lines) if i not in pairs]


def wide_sub(lines: list[str]) -> list[str]:
    """`Word(F - L())` with L a LongInt function: Borland keeps only the low word (`mov dx, F; sub dx, ax;
    push dx`); Delphi subtracts all 32 bits: `mov cx, ax; mov bx, dx; mov ax, F; cwd; sub ax, cx; sbb dx, bx;
    push ax`. Applied after each call under `/* WIDE SUB */`."""
    out = list(lines)
    for i in range(len(out) - 3):
        q = [parse(x) for x in out[i:i + 4]]
        if not all(q) or q[0][0] != "call":
            continue
        j = i + 2 if q[1][0] == "les" else i + 1
        a, b, c = (parse(x) for x in out[j:j + 3])
        if a and b and c and a[0] == "mov" and a[1][0] == "dx" and b == ("sub", ["dx", "ax"]) and c == ("push", ["dx"]):
            return wide_sub(out[:i + 1] + ["\tmov\tcx,ax", "\tmov\tbx,dx"] + out[i + 1:j]
                            + [f"\tmov\tax,{a[1][1]}", "\tcwd\t", "\tsub\tax,cx", "\tdb\t1Bh,0D3h", "\tpush\tax"] + out[j + 3:])  # Delphi's `sbb dx, bx` encoding
    return out


def class_reference(lines: list[str]) -> list[str]:
    """A far pointer to a VMT (a class reference passed to a constructor): Borland's
    `mov di, offset X; mov ax, seg X; push ax; push di` -> Delphi's `mov ax, offset X; mov dx, seg X;
    push dx; push ax` where AX, DX and DI are dead. Only names ending `_VMT`: a procedure value pushed the same
    way keeps Delphi's DI, AX form."""
    out = list(lines)
    for i in range(len(out) - 3):
        q = [parse(x) for x in out[i:i + 4]]
        if all(q) and q[0][0] == "mov" and q[0][1][0] == "di" and (m := re.fullmatch(r"offset (\w+_VMT)", q[0][1][1])) \
                and q[1] == ("mov", ["ax", f"seg {m.group(1)}"]) and q[2] == ("push", ["ax"]) \
                and q[3] == ("push", ["di"]) and dead(out, i + 4, {"ax", "dx", "di"}):
            out[i:i + 4] = [f"\tmov\tax,offset {m.group(1)}", f"\tmov\tdx,seg {m.group(1)}", "\tpush\tdx", "\tpush\tax"]
    return out


def delphi_arith(lines: list[str]) -> list[str]:
    """`add r, -k` -> `sub r, k`; Integer `div 2` as `cwd; sub ax, dx; sar ax, 1` -> `cwd; mov cx, 2; idiv cx`
    (Delphi divides with idiv) where CX is dead."""
    out = list(lines)
    i = 0
    while i < len(out):
        a = parse(out[i])
        if a and a[0] == "add" and len(a[1]) == 2 and re.fullmatch(r"-\d+", a[1][1]):
            out[i] = f"\tsub\t{a[1][0]},{a[1][1][1:]}"
        b = parse(out[i + 1]) if i + 1 < len(out) else None
        if a and b and a[0] == b[0] == "mov" and a[1][1] == b[1][1] == "0" and a[1][0].startswith("word ptr") \
                and b[1][0].startswith("word ptr") and split_disp(a[1][0]) and split_disp(b[1][0]) \
                and abs(split_disp(b[1][0])[1] - split_disp(a[1][0])[1]) == 2 \
                and split_disp(b[1][0])[0] == split_disp(a[1][0])[0] \
                and "ax" not in regs_in(a[1][0] + b[1][0]) and dead(out, i + 2, {"ax"}):
            # LongInt := 0 through AX, low word first
            lo, hi = sorted((a[1][0], b[1][0]), key=lambda x: split_disp(x)[1])
            out[i:i + 2] = ["\txor\tax,ax", f"\tmov\t{lo},ax", f"\tmov\t{hi},ax"]
            i += 3
            continue
        if a == ("cwd", []) and [parse(x) for x in out[i + 1:i + 3]] == [("sub", ["ax", "dx"]), ("sar", ["ax", "1"])] \
                and dead(out, i + 3, {"cx", "dx"}):
            out[i + 1:i + 3] = ["\tmov\tcx,2", "\tidiv\tcx"]
        i += 1
    return out


def divide_order(lines: list[str]) -> list[str]:
    """`mov cx, imm; cwd` -> `cwd; mov cx, imm`; after `idiv`, take the remainder through `xchg dx, ax`."""
    out = list(lines)
    for i in range(len(out) - 2):
        a, b, c = (parse(x) for x in out[i:i + 3])
        if a and b and c and a[0] == "mov" and a[1][0] in ("bx", "si", "di") and re.fullmatch(r"-?\d+", a[1][1]) \
                and b[0] == "cwd" and c == ("idiv", [a[1][0]]) and dead(out, i + 3, {"cx", a[1][0]}):
            # Delphi divides by a constant through CX
            out[i], out[i + 2] = f"\tmov\tcx,{a[1][1]}", "\tidiv\tcx"
    for i in range(len(out) - 1):
        a, b = parse(out[i]), parse(out[i + 1])
        if a and b and a[0] == "mov" and a[1][0] == "cx" and re.fullmatch(r"-?\d+", a[1][1]) and b[0] == "cwd":
            out[i], out[i + 1] = out[i + 1], out[i]
    for i in range(len(out) - 1):
        a, b = parse(out[i]), parse(out[i + 1])
        if a and b and a[0] in ("idiv", "div") and b[0] == "mov" and b[1][1:] == ["dl"] and is_mem(b[1][0]):
            trial = out[:i + 1] + ["\txchg\tdx,ax", f"\tmov\t{b[1][0]},al"] + out[i + 2:]
            if dead(trial, i + 3, {"al", "ah", "dl", "dh"}):
                return trial
    return out


def _may_alias(dest: str, src: str) -> bool:
    """Can a store to dest change the memory a register was loaded from?

    A direct frame slot `[bp±n]` aliases the frame slots its bytes overlap. A store to the parent's
    locals, `ss:[r-n]` through the frame link, cannot reach this call's
    parameters `[bp+n]`. Delphi assumes no store reaches a parameter slot
    `[bp+n]`: it keeps a pointer loaded from one across stores through it.
    Any other store (through ES, a global, an index) may reach anything.
    """
    if dest == src:
        return True
    if d := re.search(r"(?:(byte|word|dword) ptr )?\[bp([+-]\d+)\]$", dest):
        # a frame slot aliases the frame slots its bytes overlap (`word ptr [bp-4]` is half of `dword ptr [bp-4]`)
        s = re.search(r"(?:(byte|word|dword) ptr )?\[bp([+-]\d+)\]$", src)
        if s is None:
            return False
        size = {"byte": 1, "word": 2, "dword": 4, None: 2}
        d0, s0 = int(d.group(2)), int(s.group(2))
        return d0 < s0 + size[s.group(1)] and s0 < d0 + size[d.group(1)]
    if re.search(r"(^|ptr )\[bp\+\d+\]$", src):
        return False
    return True


def reload_pass(lines: list[str], frame_only: bool = False) -> list[str]:
    """Drop a load whose value is still in the register; `frame_only` limits that to `[bp+n]` loads."""
    known: dict[str, tuple[str, str]] = {}  # reg -> (mnemonic, source operand)
    out: list[str] = []
    refs: dict[str, int] = {}  # label -> number of jumps naming it
    for line in lines:
        q = parse(line)
        if q and q[0].startswith("j") and q[1]:
            refs[q[1][0].split()[-1]] = refs.get(q[1][0].split()[-1], 0) + 1
    seen: dict[str, list[dict[str, tuple[str, str]]]] = {}  # label -> known at each earlier jump to it
    falls = True  # control reaches the current line from the one before
    since_jump = 99  # instructions since the last jump
    case_arms: dict[str, dict[str, tuple[str, str]]] = {}  # label -> known at a `je` that tests AL/AX
    prev = None
    for line in lines:
        p = parse(line)
        if p and p[0] == "je" and prev in (("or", ["ax", "ax"]), ("or", ["al", "al"])) or \
                (p and p[0] == "je" and prev and prev[0] == "cmp" and prev[1][0] in ("al", "ax")):
            case_arms[p[1][0].split()[-1]] = {r: v for r, v in known.items() if v[0] == "les"}
        if p:
            prev = p
        m = LABEL.match(line)
        if m:
            arrivals = seen.get(m.group(1), [])
            if falls and refs.get(m.group(1), 0) == 1 and len(arrivals) == 1 and since_jump <= 1:
                # `jcc L; <one instruction>; L:` inside an expression (a Boolean's `inc ax`): Delphi keeps
                # what holds on both paths; at statement joins it reloads
                known = {r: v for r, v in known.items() if all(a.get(r) == v for a in arrivals)}
            elif not falls and refs.get(m.group(1), 0) == 1 and m.group(1) in case_arms:
                known = dict(case_arms[m.group(1)])  # a `case` arm reached only by its compare: Delphi keeps ES:DI
            else:
                known.clear()
            out.append(line)
            continue
        if p:
            falls = p[0] not in ("jmp", "ret", "retf")
            since_jump += 1
            if p[0].startswith("j") and p[1] and not p[1][0].startswith(("word ptr", "dword ptr")):
                seen.setdefault(p[1][0].split()[-1], []).append(dict(known))
                since_jump = 0
        if p and (p[0] in ("cwd", "cbw", "idiv", "div", "mul") or (p[0] == "imul" and len(p[1]) == 1)):
            for reg, (_, src) in list(known.items()):  # these write only AX and DX
                if regs_in(reg + " " + src) & {"ax", "al", "ah", "dx", "dl", "dh"}:
                    del known[reg]
            out.append(line)
            continue
        if p and p[0] == "imul" and len(p[1]) == 2 and "," in p[1][1]:
            # `imul r, m, k` writes only r; Delphi still reloads plain values after it, but keeps ES:DI
            known = {r: v for r, v in known.items() if v[0] == "les" and r not in regs_in(p[1][0])}
            out.append(line)
            continue
        if p and p[0] in {"call", "ret", "retf"} | IMPLICIT:
            known.clear()
            out.append(line)
            continue
        if p is None:
            out.append(line)
            continue
        mnem, ops = p
        if mnem in ("les", "mov") and len(ops) == 2 and ops[0] in BYTE_PARTS and is_mem(ops[1]) \
                and ops[0] not in regs_in(ops[1]):
            if known.get(ops[0]) == (mnem, ops[1]) and not (frame_only and "[bp+" not in ops[1]):
                continue  # value already in the register
        dest = ops[0] if ops else ""
        written = set() if is_mem(dest) or mnem == "push" else regs_in(dest)
        if mnem == "les":
            written.add("es")
        if mnem == "pop":
            written |= regs_in(dest)
        for reg, (kind, src) in list(known.items()):
            hit = reg in written or ("es" in written and (kind == "les" or "es:" in src)) \
                or bool(written & regs_in(src)) or (reg in regs_in(src) and written)
            if is_mem(dest) and mnem not in ("cmp", "test", "push") and _may_alias(dest, src) \
                    and not (kind == "les" and "[bp-" in src and re.search(rf"es:\[{reg}\b", dest)):
                hit = True  # a store through the loaded pointer does not change the pointer
            if hit:
                del known[reg]
        if mnem in ("les", "mov") and len(ops) == 2 and ops[0] in BYTE_PARTS and is_mem(ops[1]) \
                and ops[0] not in regs_in(ops[1]):
            known[ops[0]] = (mnem, ops[1])
        out.append(line)
    return _collapse_es_alias(out)


def _collapse_es_alias(lines: list[str]) -> list[str]:
    out = list(lines)
    i = 0
    while i + 3 < len(out):
        a, b, c, d = (parse(x) for x in out[i:i + 4])
        if a == ("push", ["es"]) and d == ("pop", ["es"]) and b and b[0] == "les" and c:
            alias, src = b[1]
            holder = next((parse(x)[1][0] for x in reversed(out[:i]) if parse(x) and parse(x)[0] == "les"
                           and parse(x)[1][1] == src), None)
            later = [x for x in out[i + 4:] if parse(x) not in (("push", [alias]), ("pop", [alias]))]
            if holder and not any(alias in regs_in(x) for x in later if parse(x)):
                out[i:i + 4] = [out[i + 2].replace(f"[{alias}", f"[{holder}")]
                continue
        i += 1
    if not any("si" in regs_in(x) for x in out if parse(x) and parse(x) not in (("push", ["si"]), ("pop", ["si"]))):
        out = [x for x in out if parse(x) not in (("push", ["si"]), ("pop", ["si"]))]
    return out


def arm_duplication(lines: list[str]) -> list[str]:
    out = list(lines)
    for i in range(len(out) - 2):
        jump, unreachable = parse(out[i + 1]), parse(out[i + 2])
        if not (LABEL.match(out[i]) and jump and jump[0] == "jmp" and unreachable and unreachable[0] == "jmp"):
            continue
        start = label_index(out, jump[1][0].split()[-1])
        if start is None:
            continue
        end = start + 1
        while end < len(out) and not LABEL.match(out[end]):
            end += 1
        follow = LABEL.match(out[end]) if end < len(out) else None
        if follow and follow.group(1) == unreachable[1][0].split()[-1]:
            exit_jump = parse(out[i - 1]) if i else None
            out[i + 1:i + 2] = out[start + 1:end]
            if exit_jump and exit_jump[0] == "jmp" and exit_jump[1] == unreachable[1]:
                # Delphi does not thread jumps: the then-arm exits to the inner if's own `jmp L3`.
                inner_end = f"{out[i].split(':')[0]}@end"
                at = i + 1 + (end - start - 1)
                out.insert(at, f"{inner_end}:")
                out[i - 1] = f"\tjmp\tshort {inner_end}"
            break
    return out


def long_order(lines: list[str]) -> list[str]:
    out = list(lines)
    i = 0
    while i + 1 < len(out):
        if i + 3 < len(out) and _long_copy(out, i):
            i += 4
            continue
        if _swapped_long_copy(out, i):
            continue
        a, b = parse(out[i]), parse(out[i + 1])
        if a and b and a[0] == b[0] == "mov" and len(a[1]) == len(b[1]) == 2:
            side = 0 if is_mem(a[1][0]) else 1
            ma, mb = split_disp(a[1][side]), split_disp(b[1][side])
            other_a, other_b = a[1][1 - side], b[1][1 - side]
            independent = not (regs_in(other_a) & regs_in(b[1][side])) and not (regs_in(other_b) & regs_in(a[1][side])) \
                and (side == 0 or other_a != other_b)
            byte = re.fullmatch(r"[a-d][lh]", other_a) or re.fullmatch(r"[a-d][lh]", other_b) \
                or "byte ptr" in a[1][side] + b[1][side]  # a LongInt's halves are words
            # a LongInt's halves come both from registers or both as constants; one of each is two Word fields
            mixed = (re.fullmatch(r"-?\d+", other_a) is None) != (re.fullmatch(r"-?\d+", other_b) is None)
            if ma and mb and ma[0] == mb[0] and ma[1] == mb[1] + 2 and is_mem(b[1][side]) \
                    and not is_mem(other_a) and not is_mem(other_b) and independent and not byte and not mixed:
                out[i], out[i + 1] = out[i + 1], out[i]
        i += 1
    return out


def _swapped_long_copy(out: list[str], i: int) -> bool:
    """`mov dx,M; mov ax,M+2; <no AX/DX use>; mov N,dx; mov N+2,ax` with AX/DX dead after:
    Delphi holds the low word in AX. Swaps the two registers over the span."""
    p = [parse(x) for x in out[i:i + 2]]
    if not (all(p) and p[0][0] == p[1][0] == "mov" and {p[0][1][0], p[1][1][0]} == {"ax", "dx"}):
        return False
    if p[0][1][0] == "ax":
        p.reverse()
    lo, hi = split_disp(p[0][1][1]), split_disp(p[1][1][1])
    if not (lo and hi and lo[0] == hi[0] and hi[1] == lo[1] + 2) or regs_in(p[0][1][1]) & {"ax", "dx"}:
        return False
    for j in range(i + 2, min(i + 5, len(out) - 1)):
        s, t = parse(out[j]), parse(out[j + 1])
        if s and t and s[0] == t[0] == "mov" and {s[1][1], t[1][1]} == {"ax", "dx"}:
            if s[1][1] == "ax":
                s, t = t, s
            ls, hs = split_disp(s[1][0]), split_disp(t[1][0])
            if ls and hs and ls[0] == hs[0] and hs[1] == ls[1] + 2 and dead(out, j + 2, {"ax", "dx"}):
                swap = {"ax": "dx", "dx": "ax"}
                for k in (i, i + 1, j, j + 1):
                    out[k] = re.sub(r"\b(ax|dx)\b", lambda m: swap[m.group(1)], out[k])
                return True
        if s is None or LABEL.match(out[j]) or regs_in(out[j]) & {"ax", "al", "ah", "dx", "dl", "dh"}:
            return False
    return False


def _long_copy(out: list[str], i: int) -> bool:
    p = [parse(x) for x in out[i:i + 4]]
    if not all(x and x[0] == "mov" and len(x[1]) == 2 for x in p):
        return False
    (_, (r1, h)), (_, (r2, lo)), (_, (dh, s1)), (_, (dl, s2)) = p
    hs, ls, dhs, dls = (split_disp(x) for x in (h, lo, dh, dl))
    if not ((r1, r2, s1, s2) == LONG_REGS + LONG_REGS and all((hs, ls, dhs, dls))
            and hs[0] == ls[0] and hs[1] == ls[1] + 2 and dhs[0] == dls[0] and dhs[1] == dls[1] + 2
            and not regs_in(h + lo) & set(LONG_REGS) and dead(out, i + 4, set(LONG_REGS))):
        return False
    out[i:i + 4] = [f"\tmov\tax,{lo}", f"\tmov\tdx,{h}", f"\tmov\t{dl},ax", f"\tmov\t{dh},dx"]
    return True


def index_order(lines: list[str]) -> list[str]:
    out = list(lines)
    for i in range(len(out) - 1):
        a, b = parse(out[i]), parse(out[i + 1])
        if a and b and a[0] == "shl" and a[1][0] == "ax" and b and b[0] == "mov" and b[1][1] == "ax" \
                and b[1][0] in ("bx", "di") and dead(out, i + 2, {"ax"}):
            out[i], out[i + 1] = f"\tmov\t{b[1][0]},ax", f"\tshl\t{b[1][0]},{a[1][1]}"
    return out


def boolean_increment(lines: list[str]) -> list[str]:
    """`jcc A; mov ax, 1; jmp B; A: xor ax, ax; B:` -> `mov al, 0; jcc B; inc ax; B:` (Delphi's `B := x op y`).

    Only when AH is dead after B and both labels have no other users: the result is a Boolean in AL.
    """
    out = list(lines)
    i = 0
    while i + 4 < len(out):
        j, one, skip, a, zero = (parse(x) for x in out[i:i + 5])
        la = LABEL.match(out[i + 3])
        if j and j[0] in INVERSE and one == ("mov", ["ax", "1"]) and skip and skip[0] == "jmp" and la \
                and j[1][0].split()[-1] == la.group(1) and zero == ("xor", ["ax", "ax"]) and i + 5 < len(out):
            lb = LABEL.match(out[i + 5])
            target = skip[1][0].split()[-1]
            others = [x for k, x in enumerate(out) if k not in (i, i + 2) and parse(x)
                      and re.search(rf"\b({re.escape(la.group(1))}|{re.escape(target)})\b", x)]
            if lb and lb.group(1) == target and not others and dead(out, i + 6, {"ah"}):
                out[i:i + 5] = ["\tmov\tal,0", f"\t{j[0]}\t{target}", "\tinc\tax"]
                continue
        i += 1
    return out


def sink_les(lines: list[str]) -> list[str]:
    """Move `les r, [bp+n]` down past straight-line register arithmetic that does not touch ES or r.

    Delphi computes the value first and loads the pointer right before the instruction that uses it.
    """
    out = list(lines)
    i = 0
    while i < len(out):
        q = parse(out[i])
        if q and q[0] == "les" and re.fullmatch(r"dword ptr \[bp\+\d+\]", q[1][1]):
            k = i + 1
            while k < len(out):
                r = parse(out[k])
                if r is None or LABEL.match(out[k]) or r[0] in ("call", "ret", "retf", "push", "pop") \
                        or r[0].startswith("j") or {"es", q[1][0]} & regs_in(" ".join(r[1])) or "es:" in " ".join(r[1]):
                    break
                k += 1
            if k > i + 1 and k < len(out) and parse(out[k]) and "es:" in " ".join(parse(out[k])[1]):
                out.insert(k - 1, out.pop(i))
                i = k
                continue
        i += 1
    return out


def with_temporary(lines: list[str]) -> list[str]:
    """`mov ax, G; mov dx, G+2; mov L, ax; mov L+2, dx; les r, L` -> `les r, G; mov L, r; mov L+2, es`.

    Delphi's `with P^ do` keeps the pointer in a frame temporary it fills from ES:DI. AX and DX must be dead after.
    """
    out = list(lines)
    for i in range(len(out) - 4):
        q = [parse(x) for x in out[i:i + 5]]
        if not all(q) or [x[0] for x in q] != ["mov", "mov", "mov", "mov", "les"]:
            continue
        g, lhs = q[0][1][1], q[2][1][0]
        if q[0][1][0] == "ax" and q[1][1] == ["dx", re.sub(r"(\w+)$", r"\1+2", g)] \
                and q[2][1][1] == "ax" and q[3][1] == [re.sub(r"\[bp-(\d+)\]", lambda m: f"[bp-{int(m.group(1)) - 2}]", lhs), "dx"] \
                and re.fullmatch(r"word ptr \[bp-\d+\]", lhs) and q[4][1][1] == lhs.replace("word ptr", "dword ptr") \
                and dead(out, i + 5, {"ax", "dx"}):
            r = q[4][1][0]
            out[i:i + 5] = [f"\tles\t{r},{g.replace('word ptr', 'dword ptr')}", f"\tmov\t{lhs},{r}",
                            f"\tmov\t{q[3][1][0]},es"]
    # `with G^[i] do`: `mov di, G; mov dx, G+2; add di, ax; mov L, di; mov L+2, dx` -> through `les di, G`
    for i in range(len(out) - 4):
        q = [parse(x) for x in out[i:i + 5]]
        if not all(q) or [x[0] for x in q] != ["mov", "mov", "add", "mov", "mov"]:
            continue
        g, lhs = q[0][1][1], q[3][1][0]
        r = q[0][1][0]
        if r in ("bx", "di") and g.startswith("word ptr DGROUP:") and q[1][1] == ["dx", g + "+2"] \
                and q[2][1][0] == r and q[3][1][1] == r and re.fullmatch(r"word ptr \[bp-\d+\]", lhs) \
                and q[4][1] == [re.sub(r"\[bp-(\d+)\]", lambda m: f"[bp-{int(m.group(1)) - 2}]", lhs), "dx"] \
                and dead(out, i + 5, {"dx"}):
            out[i:i + 5] = [f"\tles\t{r},{g.replace('word ptr', 'dword ptr')}", out[i + 2], out[i + 3],
                            f"\tmov\t{q[4][1][0]},es"]
            break
    # `with G^.Field do`: `mov ax, G+2; mov dx, G; add dx, k; mov L+2, ax; mov L, dx; push L+2; push L`
    for i in range(len(out) - 6):
        q = [parse(x) for x in out[i:i + 7]]
        if not all(q) or [x[0] for x in q] != ["mov", "mov", "add", "mov", "mov", "push", "push"]:
            continue
        loads = {q[0][1][0]: q[0][1][1], q[1][1][0]: q[1][1][1]}
        stores = {q[3][1][1]: q[3][1][0], q[4][1][1]: q[4][1][0]}
        g, lhs = loads.get("dx", ""), stores.get("dx", "")
        hi = re.sub(r"\[bp-(\d+)\]", lambda m: f"[bp-{int(m.group(1)) - 2}]", lhs)
        if loads.get("ax") == re.sub(r"(\w+)$", r"\1+2", g) and q[2][1][0] == "dx" \
                and re.fullmatch(r"\d+", q[2][1][1]) and stores.get("ax") == hi \
                and re.fullmatch(r"word ptr \[bp-\d+\]", lhs) and q[5][1] == [hi] and q[6][1] == [lhs] \
                and dead(out, i + 7, {"ax", "dx", "es", "bx"}):
            k = int(q[2][1][1])
            # BX, not DI: rename_bx turns it into DI later (and gives up if DI is already used)
            # shortcut: wasm encodes `add di, k` for k < 128 as 83 C7 where Delphi writes 81 C7; force the
            # long form once a field offset below 128 shows up
            out[i:i + 7] = [f"\tles\tbx,{g.replace('word ptr', 'dword ptr')}", f"\tadd\tbx,{k}",
                            f"\tmov\t{lhs},bx", f"\tmov\t{hi},es", "\tpush\tes", "\tpush\tbx"]
    # a local far pointer pushed as words right before it is loaded: Delphi loads first and pushes ES:DI
    for i in range(len(out) - 2):
        a, b, c = (parse(x) for x in out[i:i + 3])
        m = re.fullmatch(r"word ptr \[bp-(\d+)\]", b[1][0]) if b and b[0] == "push" else None
        if m and a == ("push", [f"word ptr [bp-{int(m.group(1)) - 2}]"]) and c and c[0] == "les" \
                and c[1][1] == f"dword ptr [bp-{m.group(1)}]":
            out[i:i + 3] = [out[i + 2], "\tpush\tes", f"\tpush\t{c[1][0]}"]
    return out


def store_order(lines: list[str]) -> list[str]:
    """Load the stored value before the address register (`mov`, or `les` for a far pointer)."""
    out = list(lines)
    # `les r, P; mov ax, M; op ax, es:[r+k]`: Delphi loads the left operand first
    for i in range(len(out) - 2):
        q = [parse(x) for x in out[i:i + 3]]
        if all(q) and q[0][0] == "les" and q[0][1][0] in ("bx", "di") and q[1][0] == "mov" and q[1][1][0] == "ax" \
                and is_mem(q[1][1][1]) and not ({"es", q[0][1][0]} & regs_in(q[1][1][1])) \
                and q[2][0] in ("add", "sub", "cmp", "and", "or", "xor") and q[2][1][0] == "ax" \
                and q[2][1][1].startswith(f"word ptr es:[{q[0][1][0]}"):
            out[i], out[i + 1] = out[i + 1], out[i]
    # a `les di, G; les di, es:[di+k]` chain, then the value from frame slots, then the store
    for i in range(len(out) - 4):
        q = [parse(x) for x in out[i:i + 5]]
        r = q[0][1][0] if q[0] and q[0][1] else ""
        if all(q) and r in ("bx", "di") and q[0][0] == q[1][0] == "les" and q[1][1][0] == r \
                and q[1][1][1].startswith(f"dword ptr es:[{r}") and q[2][0] == q[3][0] == "mov" \
                and all(re.fullmatch(r"word ptr \[bp[+-]\d+\]", x[1][1]) and x[1][0] in ("ax", "dx") for x in q[2:4]) \
                and q[4][0] == "mov" and q[4][1][0].startswith(f"word ptr es:[{r}"):
            out[i:i + 4] = out[i + 2:i + 4] + out[i:i + 2]
    # `les r, [bp-n]; mov ax, G; mov dx, G+2; mov es:[r+k], ax; mov es:[r+k+2], dx` (G a global): the value first
    for i in range(len(out) - 4):
        q = [parse(x) for x in out[i:i + 5]]
        r = q[0][1][0] if q[0] and q[0][1] else ""
        if all(q) and q[0][0] == "les" and r in ("bx", "di") and re.fullmatch(r"dword ptr \[bp-\d+\]", q[0][1][1]) \
                and [x[0] for x in q[1:]] == ["mov"] * 4 and [q[1][1][0], q[2][1][0]] == ["ax", "dx"] \
                and all(x[1][1].startswith("word ptr DGROUP:") for x in q[1:3]) \
                and [q[3][1][1], q[4][1][1]] == ["ax", "dx"] and all(x[1][0].startswith(f"word ptr es:[{r}") for x in q[3:]):
            out[i:i + 3] = out[i + 1:i + 3] + [out[i]]
    for i in range(len(out) - 2):
        a, b, c = parse(out[i]), parse(out[i + 1]), parse(out[i + 2])
        if a and b and c and a[0] in ("mov", "les") and b[0] == c[0] == "mov" and len(c[1]) == 2 \
                and not (a[0] == "les" and "es" in regs_in(" ".join(b[1]))) and a[1][0] in BYTE_PARTS \
                and a[1][0] in regs_in(c[1][0]) and is_mem(c[1][0]) and regs_in(b[1][0]) == regs_in(c[1][1]) \
                and not (regs_in(b[1][1]) & regs_in(a[1][0])) and not (regs_in(a[1][1]) & regs_in(b[1][0])):
            out[i], out[i + 1] = out[i + 1], out[i]
    return out


def _boolean_join(lines: list[str], k: int) -> bool:
    """Label k is `jcc L; <one instruction>; L:` with no other jump to L (a Boolean's `inc ax`)."""
    name = LABEL.match(lines[k]).group(1)
    code = [x for x in range(k - 1, -1, -1) if parse(lines[x])][:2]
    jumps = [x for x in lines if (q := parse(x)) and q[0].startswith("j") and q[1] and q[1][0].split()[-1] == name]
    return len(code) == 2 and len(jumps) == 1 and (q := parse(lines[code[1]])) is not None \
        and q[0].startswith("j") and q[0] != "jmp" and q[1][0].split()[-1] == name \
        and parse(lines[code[0]])[0] not in ("jmp", "ret", "retf", "call")


def _es_di_holds(lines: list[str], at: int, slot: int) -> bool:
    """ES:DI still holds the far pointer in frame slot `[bp+slot]` (slot may be negative) at `at`,
    in straight-line code back to its `les`."""
    for k in range(at - 1, -1, -1):
        line = lines[k]
        q = parse(line)
        if LABEL.match(line) and _boolean_join(lines, k):
            continue
        if LABEL.match(line) or (q and q[0] in {"call", "ret", "retf"} | IMPLICIT):
            return False
        if q is None:
            continue
        if q[0] == "db":
            return False  # raw bytes (an encoded `add di, k`): their effect on ES:DI is not parsed
        if q == ("les", ["di", f"dword ptr [bp{slot:+d}]"]):
            return True
        if q == ("mov", [f"word ptr [bp{slot:+d}]", "di"]) and k + 1 < at \
                and parse(lines[k + 1]) == ("mov", [f"word ptr [bp{slot + 2:+d}]", "es"]):
            return True  # the slot was filled from ES:DI
        if q[0] in ("les", "pop") or (q[1] and not is_mem(q[1][0]) and {"es", "di"} & regs_in(q[1][0])):
            return False
    return False


def _next_callee(lines: list[str], start: int) -> str:
    for line in lines[start:]:
        m = re.match(r"\s*call\s+(?:far ptr\s+)?(\w+)", line)
        if m:
            return m.group(1).upper()[:IDENT]
    return ""


def _es_di_free(lines: list[str], start: int) -> bool:
    """No instruction from start up to the next call reads or writes ES or DI (a reload of either
    before any read of it frees that register)."""
    free: set[str] = set()
    for line in lines[start:]:
        q = parse(line)
        if LABEL.match(line) or (q and q[0] in ("ret", "retf")):
            return False
        if q and q[0] == "call":
            return True
        if q and q[0] == "les" and not ({"es", "di"} - free) & regs_in(q[1][1]):
            free |= {"es"} | ({"di"} if q[1][0] == "di" else set())  # reloaded before any read
            if free == {"es", "di"}:
                return True
            continue
        if q and (({"es", "di"} - free) & regs_in(" ".join(q[1]))):
            return False
    return False


def pointer_slots(source: str) -> dict[str, set[int]]:
    """{FUNCTION: frame offsets [bp+N] of its far pointer parameters}, from the C prototypes.

    Pascal convention: arguments are pushed left to right, so the last one sits
    just above the return address (bp+6 far, bp+4 near). A far pointer or long
    takes 4 bytes, anything else 2.
    """
    out: dict[str, set[int]] = {}
    for dist, name, params in re.findall(r"^\w+\s+(far|near)\s+pascal\s+(\w+)\s*\(([^)]*)\)", source, re.M):
        offset = 6 if dist == "far" else 4
        slots: set[int] = set()
        for param in reversed([x.strip() for x in params.split(",") if x.strip() not in ("", "void")]):
            if "far *" in param or "far*" in param:
                slots.add(offset)
                offset += 4
            else:
                offset += 4 if re.match(r"(unsigned\s+)?long\b", param) else 2
        out[name.upper()[:IDENT]] = slots
    return out


FIELD_SIZES = {"Byte": 1, "ShortInt": 1, "char": 1, "Word": 2, "int": 2, "long": 4, "TObject": 4}


def local_pointer_slots(source: str) -> dict[str, set[int]]:
    """{FUNCTION: frame offsets [bp-N] of far pointer fields in its `struct { ... } L;` frame layout}.

    Only definitions with `/* FRAME n */` whose body opens with that struct: the struct
    fills the frame from [bp-n] upward, first field lowest.
    """
    out: dict[str, set[int]] = {}
    for frame, name, fields in re.findall(
            r"/\* FRAME (\d+) \*/\s*\n(?:/\* [A-Z ]+ \*/\s*\n)*\w+\s+(?:far\s+|near\s+)?pascal\s+(\w+)\s*\([^)]*\)\s*\n\{\s*struct\s*\{([^}]*)\}\s*L;",
            source):
        offset, slots = -int(frame), set()
        for field in (x.strip() for x in fields.split(";") if x.strip()):
            m = re.fullmatch(r"(\w+)\s+(far\s*\*\s*)?(\w+)(?:\[(\d+)\])?", field)
            if m is None:
                break  # an unparsed field: later offsets would be guesses
            if m.group(2):
                slots.add(offset)
                offset += 4
            else:
                offset += FIELD_SIZES[m.group(1)] * int(m.group(4) or 1)
        out[name.upper()[:IDENT]] = slots
    return out


def frame_pointer_args(lines: list[str]) -> list[str]:
    """A far pointer local (a `with` temporary) pushed by value: `push [bp-n+2]; push [bp-n]` ->
    Delphi's `push es; push di` while ES:DI still hold it, else `les di, [bp-n]; push es; push di`
    where ES and DI are dead. Filling it from a field, `mov ax, es:[di+k]; mov dx, es:[di+k+2];
    mov [bp-n], ax; mov [bp-n+2], dx` -> `les di, es:[di+k]; mov [bp-n], di; mov [bp-n+2], es`."""
    out = list(lines)
    i = 0
    while i < len(out):
        w = [parse(x) for x in out[i:i + 4]] + [None] * 4
        if all(w[:4]) and w[0][0] == w[1][0] == w[2][0] == w[3][0] == "mov" and w[0][1][0] == "ax" \
                and w[1][1][0] == "dx" and (m := re.fullmatch(r"word ptr es:\[di(?:\+(\d+))?\]", w[0][1][1])) \
                and w[1][1][1] == f"word ptr es:[di+{int(m.group(1) or 0) + 2}]" \
                and (s := re.fullmatch(r"word ptr \[bp-(\d+)\]", w[2][1][0])) and -int(s.group(1)) in POINTERS \
                and w[2][1][1] == "ax" and w[3][1] == [f"word ptr [bp{-int(s.group(1)) + 2:+d}]", "dx"] \
                and dead(out, i + 4, {"ax", "dx"}):
            source = f"es:[di+{m.group(1)}]" if m.group(1) else "es:[di]"
            out[i:i + 4] = [f"\tles\tdi,dword ptr {source}", f"\tmov\t{w[2][1][0]},di", f"\tmov\t{w[3][1][0]},es"]
            if i + 3 < len(out) and parse(out[i + 3]) == ("les", ["di", f"dword ptr [bp-{s.group(1)}]"]):
                del out[i + 3]  # ES:DI already hold it
            else:
                # the `les` now overwrites ES:DI; a later use that counted on the old pointer gets its load back
                nxt = next((parse(x) for x in out[i + 3:] if parse(x) and ({"es", "di"} & regs_in(" ".join(parse(x)[1]))
                                                                            or parse(x)[0] in ("call", "ret", "retf"))), None)
                held = next((parse(x)[1][1] for x in reversed(out[:i]) if parse(x) and parse(x)[0] == "les"
                             and parse(x)[1][0] == "di"), None)
                if nxt and nxt[0] not in ("call", "ret", "retf") and held and "es:" not in held \
                        and not (nxt[0] in ("les", "mov") and nxt[1][0] == "di" and "di" not in regs_in(nxt[1][1])):
                    out.insert(i + 3, f"\tles\tdi,{held}")
            i += 3
            continue
        if all(w[:4]) and [x[0] for x in w[:4]] == ["mov", "add", "push", "push"] and w[0][1][0] == w[1][1][0] == "ax" \
                and (s := re.fullmatch(r"word ptr \[bp-(\d+)\]", w[0][1][1])) and -int(s.group(1)) in POINTERS \
                and re.fullmatch(r"\d+", w[1][1][1]) and w[3][1] == ["ax"] \
                and w[2][1] == [f"word ptr [bp{-int(s.group(1)) + 2:+d}]"] and dead(out, i + 4, {"ax"}):
            slot, k = -int(s.group(1)), int(w[1][1][1])
            add = [f"\tdb\t81h,0C7h,{k & 0xFF},{k >> 8}", "\tpush\tes", "\tpush\tdi"]  # Delphi's imm16 `add di, k`
            if _es_di_holds(out, i, slot):
                out[i:i + 4] = add
                nxt = next((parse(x) for x in out[i + 3:] if parse(x) and ({"es", "di"} & regs_in(" ".join(parse(x)[1]))
                                                                            or parse(x)[0] in ("call", "ret", "retf"))), None)
                if nxt and nxt[0] not in ("call", "ret", "retf") \
                        and not (nxt[0] in ("les", "mov") and nxt[1][0] == "di" and "di" not in regs_in(nxt[1][1])):
                    out.insert(i + 3, f"\tles\tdi,dword ptr [bp{slot:+d}]")  # a later use counted on ES:DI holding the slot
                i += 3
                continue
            if _es_di_free(out, i + 4):
                out[i:i + 4] = [f"\tles\tdi,dword ptr [bp{slot:+d}]"] + add
                i += 4
                continue
        if w[0] and w[1] and w[0][0] == w[1][0] == "push" \
                and (s := re.fullmatch(r"word ptr \[bp-(\d+)\]", w[1][1][0])) and -int(s.group(1)) in POINTERS \
                and w[0][1][0] == f"word ptr [bp{-int(s.group(1)) + 2:+d}]":
            slot = -int(s.group(1))
            if _es_di_holds(out, i, slot):
                out[i:i + 2] = ["\tpush\tes", "\tpush\tdi"]
                i += 2
                continue
            if dead(out, i + 2, {"es", "di"}):
                out[i:i + 2] = [f"\tles\tdi,dword ptr [bp{slot:+d}]", "\tpush\tes", "\tpush\tdi"]
                i += 3
                continue
        i += 1
    return out


def virtual_self(lines: list[str]) -> list[str]:
    """A virtual call on an object held in a field: Borland pushes Self word by word, then reloads it
    to reach the VMT (`push es:[di+k+2]; push es:[di+k]; les di, es:[di+k]; les di, es:[di]`); Delphi
    loads it once: `les di, es:[di+k]; push es; push di; les di, es:[di]`."""
    out = list(lines)
    for i in range(len(out) - 3):
        w = [parse(x) for x in out[i:i + 4]]
        if all(w) and w[0][0] == w[1][0] == "push" and (m := re.fullmatch(r"word ptr es:\[di\+(\d+)\]", w[1][1][0])) \
                and w[0][1][0] == f"word ptr es:[di+{int(m.group(1)) + 2}]" \
                and w[2] == ("les", ["di", f"dword ptr es:[di+{m.group(1)}]"]) \
                and w[3] == ("les", ["di", "dword ptr es:[di]"]):
            out[i:i + 3] = [out[i + 2], "\tpush\tes", "\tpush\tdi"]
    return out


def embedded_self_call(lines: list[str]) -> list[str]:
    """A virtual call on an object embedded at offset K in the object a far global G points to, with
    ES:DI already holding G: Borland builds Self in AX and folds K into the VMT load (`mov ax, G;
    add ax, K; push G+2; push ax; mov di, es:[di+K+9]`); Delphi forms Self in ES:DI
    (`les di, G; add di, K; push es; push di; mov di, es:[di+9]`)."""
    out = list(lines)
    for i in range(len(out) - 4):
        w = [parse(x) for x in out[i:i + 5]]
        if all(w) and w[0][0] == "mov" and w[0][1][0] == "ax" and w[0][1][1].startswith("word ptr DGROUP:") \
                and w[1][0] == "add" and w[1][1][0] == "ax" and re.fullmatch(r"\d+", w[1][1][1]) \
                and w[2] == ("push", [w[0][1][1] + "+2"]) and w[3] == ("push", ["ax"]) \
                and w[4] == ("mov", ["di", f"word ptr es:[di+{int(w[1][1][1]) + 9}]"]) and dead(out, i + 5, {"ax"}):
            out[i:i + 5] = [f"\tles\tdi,dword ptr {w[0][1][1][len('word ptr '):]}", f"\tadd\tdi,{w[1][1][1]}",
                            "\tpush\tes", "\tpush\tdi", "\tmov\tdi,word ptr es:[di+9]"]
    return out


POINTERS: set[int] = set()
CALLEE_PUSHES: dict[str, list[str]] = {}  # NAME -> its argument pushes in order: "P"/"p" far pointer halves


def callee_pushes(source: str) -> dict[str, list[str]]:
    """{NAME: push kinds in push order} from every pascal prototype or definition in the C source.

    Pascal pushes arguments left to right, a 4-byte one high word first:
    a far pointer gives "P", "p", a long "L", "l", anything else "w".
    """
    out: dict[str, list[str]] = {}
    for name, params in re.findall(r"\bpascal\s+(\w+)\s*\(([^)]*)\)", source):
        kinds: list[str] = []
        for param in (x.strip() for x in params.split(",")):
            if param in ("", "void"):
                continue
            if re.search(r"\bfar\s*\*", param):
                kinds += ["P", "p"]
            elif re.match(r"(unsigned\s+)?long\b", param):
                kinds += ["L", "l"]
            else:
                kinds.append("w")
        out[name.upper()[:IDENT]] = kinds
    return out


def far_field_args(lines: list[str]) -> list[str]:
    """`push es:[di+N+2]; push es:[di+N]` for a far pointer argument -> `les di, es:[di+N]; push es; push di`.

    The callee's prototype says which pushes are far pointers; LongInt fields push the same way.
    """
    out = list(lines)
    for c, line in enumerate(out):
        q = parse(line)
        if not (q and q[0] == "call"):
            continue
        callee = q[1][0].split()[-1]
        kinds = CALLEE_PUSHES.get(callee, [])
        pushes = []
        for k in range(c - 1, -1, -1):
            r = parse(out[k])
            if LABEL.match(out[k]) or (r and (r[0] == "call" or r[0].startswith("j"))):
                break
            if r and r[0] == "push":
                pushes.insert(0, k)
        pushes = pushes[-len(kinds):] if kinds else []
        for n, kind in enumerate(kinds[-len(pushes):] if pushes else []):
            if kind != "P" or n + 1 >= len(pushes) or pushes[n + 1] != pushes[n] + 1:
                continue
            hi, lo = parse(out[pushes[n]]), parse(out[pushes[n] + 1])
            mh = re.fullmatch(r"word ptr es:\[di(?:\+(\d+))?\]", hi[1][0])
            ml = re.fullmatch(r"word ptr es:\[di(?:\+(\d+))?\]", lo[1][0])
            disp = int(ml.group(1) or 0) if ml else 0
            fh = re.fullmatch(r"word ptr \[bp-(\d+)\]", hi[1][0])
            fl = re.fullmatch(r"word ptr \[bp-(\d+)\]", lo[1][0])
            if callee in REF_CALLEES and fh and fl and int(fh.group(1)) == int(fl.group(1)) - 2 and dead(out, pushes[n] + 2, {"es", "di"}):
                at = pushes[n]  # the address of a far pointer local's target (a `var` or string argument)
                out[at:at + 2] = [f"\tles\tdi,dword ptr [bp-{fl.group(1)}]", "\tpush\tes", "\tpush\tdi"]
                return far_field_args(out)
            if mh and ml and int(mh.group(1) or 0) == disp + 2 and dead(out, pushes[n] + 2, {"es", "di"}):
                at = pushes[n]
                field = f"es:[di+{disp}]" if disp else "es:[di]"
                out[at:at + 2] = [f"\tles\tdi,dword ptr {field}", "\tpush\tes", "\tpush\tdi"]
                return far_field_args(out)
    return out
FAR_GLOBALS: set[str] = set()  # globals declared `T far * near pascal NAME`, upper case
FAR_ARRAYS: set[str] = set()  # arrays declared `T far * near pascal NAME[]`, upper case
VALUE_CALLEES: set[str] = set()  # routines taking TObject and no far pointer: a pointer goes by value
FAR_RESULTS: set[str] = set()  # functions declared `T far * far pascal NAME(...)`, upper case


def far_args(lines: list[str]) -> list[str]:
    """Pass far pointer arguments the way Delphi does.

    `push [bp+N+2]; push [bp+N]` -> `les di, [bp+N]; push es; push di`;
    `mov ax, [bp+N]; add ax, K; push [bp+N+2]; push ax` -> the same with
    `add di, K` in its imm16 encoding (81 C7), when AX is dead after;
    `push ds; push offset X` -> `mov di, offset X; push ds; push di`;
    `push 0; push 0` right before a call -> `xor ax, ax; push ax; push ax` (nil, not a LongInt 0);
    `push [G+2]; push [G]` -> `les di, [G]; push es; push di` for a global
    the C source declares as a far pointer.
    The frame forms apply only to slots `pointer_slots` marks as far
    pointers: a LongInt or two Word arguments are pushed the same way.
    Each needs ES and DI unused up to the call (Borland treats both as scratch
    under `-r-`).
    """
    out = list(lines)
    i = 0
    while i < len(out):
        w = [parse(x) for x in out[i:i + 4]] + [None] * 4
        def frame(op: str) -> int | None:
            m = re.fullmatch(r"word ptr \[bp\+(\d+)\]", op)
            return int(m.group(1)) if m else None
        if w[0] and w[1] and w[0][0] == w[1][0] == "push" and frame(w[1][1][0]) in POINTERS \
                and frame(w[0][1][0]) == frame(w[1][1][0]) + 2 and _es_di_holds(out, i, frame(w[1][1][0])):
            out[i:i + 2] = ["\tpush\tes", "\tpush\tdi"]
            i += 2
            continue
        if w[0] and w[1] and w[0][0] == w[1][0] == "push" and frame(w[1][1][0]) in POINTERS \
                and frame(w[0][1][0]) == frame(w[1][1][0]) + 2 and w[2] and w[3] and w[2][0] == w[3][0] == "push":
            held = next((n for n in sorted(POINTERS) if _es_di_holds(out, i, n)
                         and (w[2][1], w[3][1]) in ((["es"], ["di"]), ([f"word ptr [bp+{n + 2}]"], [f"word ptr [bp+{n}]"]))), None)
            if held is not None:  # Delphi loads this pointer, then reloads the one ES:DI held
                out[i:i + 4] = [f"\tles\tdi,dword ptr [bp+{frame(w[1][1][0])}]", "\tpush\tes", "\tpush\tdi",
                                f"\tles\tdi,dword ptr [bp+{held}]", "\tpush\tes", "\tpush\tdi"]
                i += 6
                continue
        if w[0] and w[1] and w[0][0] == w[1][0] == "push" and frame(w[1][1][0]) in POINTERS \
                and frame(w[0][1][0]) == frame(w[1][1][0]) + 2 and dead(out, i + 2, {"es", "di"}):
            out[i:i + 2] = [f"\tles\tdi,dword ptr [bp+{frame(w[1][1][0])}]", "\tpush\tes", "\tpush\tdi"]
            i += 3
            continue
        def slot(op: str) -> int | None:
            m = re.fullmatch(r"word ptr \[bp([+-]\d+)\]", op)
            return int(m.group(1)) if m else None
        if all(w[:4]) and [x[0] for x in w[:4]] == ["mov", "add", "push", "push"] and w[0][1][0] == "ax" \
                and w[1][1][0] == "ax" and re.fullmatch(r"\d+", w[1][1][1]) and w[3][1] == ["ax"] \
                and slot(w[0][1][1]) is not None and slot(w[2][1][0]) == slot(w[0][1][1]) + 2 \
                and _es_di_holds(out, i, slot(w[0][1][1])) and dead(out, i + 4, {"ax"}):
            # ES:DI already holds the pointer: advance DI, then rebase the later `es:[di+n]` reads on it
            k = int(w[1][1][1])
            new = out[:i] + [f"\tdb\t81h,0C7h,{k & 0xFF},{k >> 8}", "\tpush\tes", "\tpush\tdi"] + out[i + 4:]
            for m in range(i + 3, len(new)):
                q = parse(new[m])
                if LABEL.match(new[m]) or q is None or q[0] in ("call", "ret", "retf"):
                    break
                if re.search(r"es:\[di\]", new[m]):
                    new = None  # a read below the offset has no `es:[di+n]` form
                    break
                n = re.search(r"es:\[di\+(\d+)\]", new[m])
                if n:
                    d = int(n.group(1)) - k
                    if d < 0:
                        new = None
                        break
                    new[m] = new[m].replace(n.group(0), f"es:[di+{d}]" if d else "es:[di]")
                if q[1] and not is_mem(q[1][0]) and {"es", "di"} & regs_in(q[1][0]) or q[0] in ("les", "pop"):
                    break
            if new is not None:
                out = new
                i += 3
                continue
        if all(w[:4]) and [x[0] for x in w[:4]] == ["mov", "add", "push", "push"] and w[0][1][0] == "ax" \
                and w[1][1][0] == "ax" and re.fullmatch(r"\d+", w[1][1][1]) and w[3][1] == ["ax"] \
                and frame(w[0][1][1]) in POINTERS and frame(w[2][1][0]) == frame(w[0][1][1]) + 2 \
                and _es_di_free(out, i + 4) and dead(out, i + 4, {"ax"}):
            k = int(w[1][1][1])
            out[i:i + 4] = [f"\tles\tdi,dword ptr [bp+{frame(w[0][1][1])}]",
                            f"\tdb\t81h,0C7h,{k & 0xFF},{k >> 8}", "\tpush\tes", "\tpush\tdi"]
            i += 4
            continue
        g = re.fullmatch(r"word ptr DGROUP:(\w+)", w[0][1][1]) if all(w[:4]) and len(w[0][1]) == 2 else None
        if g and g.group(1) in FAR_GLOBALS and [x[0] for x in w[:4]] == ["mov", "add", "push", "push"] \
                and w[0][1][0] == w[1][1][0] == "ax" and re.fullmatch(r"\d+", w[1][1][1]) and w[3][1] == ["ax"] \
                and w[2][1] == [f"word ptr DGROUP:{g.group(1)}+2"] and _es_di_free(out, i + 4) and dead(out, i + 4, {"ax"}):
            k = int(w[1][1][1])  # `les di, G; add di, k` (Delphi's 81 C7 imm16 form)
            out[i:i + 4] = [f"\tles\tdi,dword ptr DGROUP:{g.group(1)}",
                            f"\tdb\t81h,0C7h,{k & 0xFF},{k >> 8}", "\tpush\tes", "\tpush\tdi"]
            i += 4
            continue
        if w[0] == ("push", ["0"]) and w[1] == ("push", ["ax"]) and i > 0 \
                and parse(out[i - 1]) in (("mov", ["ah", "0"]), ("xor", ["ah", "ah"])) and dead(out, i + 2, {"dx"}):
            callee = _next_callee(out, i + 2)
            kinds = CALLEE_PUSHES.get(callee, [])
            later = sum(1 for k in range(i + 2, next((k for k in range(i + 2, len(out)) if parse(out[k])
                                                      and parse(out[k])[0] == "call"), len(out)))
                        if parse(out[k]) and parse(out[k])[0] == "push")
            if len(kinds) >= later + 2 and kinds[len(kinds) - later - 2:len(kinds) - later] == ["L", "l"]:
                # a zero-extended Byte widened to a LongInt argument: Delphi zero-extends in DX:AX
                out[i:i + 2] = ["\txor\tdx,dx", "\tpush\tdx", "\tpush\tax"]
                i += 3
                continue
        if w[0] == ("push", ["0"]) and w[1] and w[1][0] == "push" and is_mem(w[1][1][0]) \
                and w[1][1][0].startswith("word ptr") and dead(out, i + 2, {"ax", "dx"}):
            callee = _next_callee(out, i + 2)
            kinds = CALLEE_PUSHES.get(callee, [])
            later = sum(1 for y in out[i + 2:] if parse(y) and parse(y)[0] == "push"
                        and out.index(y, i + 2) < next((k for k in range(i + 2, len(out)) if parse(out[k])
                                                        and parse(out[k])[0] == "call"), len(out)))
            if len(kinds) >= later + 2 and kinds[len(kinds) - later - 2:len(kinds) - later] == ["L", "l"]:
                # a Word widened to a LongInt argument: Delphi zero-extends in DX:AX
                out[i:i + 2] = [f"\tmov\tax,{w[1][1][0]}", "\txor\tdx,dx", "\tpush\tdx", "\tpush\tax"]
                i += 4
                continue
        src = w[0][1][1] if w[0] and w[0][0] == "mov" and len(w[0][1]) == 2 and w[0][1][0] == "dx" else ""
        g = re.fullmatch(r"word ptr DGROUP:(\w+)", src)
        f = re.fullmatch(r"word ptr es:\[di(?:\+(\d+))?\]", src)
        hi = (f"word ptr DGROUP:{g.group(1)}+2" if g and g.group(1) in FAR_GLOBALS else
              f"word ptr es:[di+{int(f.group(1) or 0) + 2}]" if f and "P" in CALLEE_PUSHES.get(_next_callee(out, i), []) else None)
        x = [parse(y) for y in out[i + 1:i + 5]]
        if hi and len(x) == 4 and all(x) and x[0] == ("add", ["dx", "ax"]) \
                and x[1][0] in ("add", "sub") and x[1][1][0] == "dx" and re.fullmatch(r"\d+", x[1][1][1]) \
                and x[2] == ("push", [hi]) and x[3] == ("push", ["dx"]) \
                and _es_di_free(out, i + 5) and dead(out, i + 5, {"dx", "ax"}):
            # `P^[Index]` of a far-pointer table (global or field) with a constant bias: Delphi indexes in DI
            k = (int(x[1][1][1]) if x[1][0] == "add" else -int(x[1][1][1])) & 0xFFFF
            out[i:i + 5] = [f"\tles\tdi,dword ptr {src.removeprefix('word ptr ')}", "\tadd\tdi,ax",
                            f"\tdb\t81h,0C7h,{k & 0xFF},{k >> 8}", "\tpush\tes", "\tpush\tdi"]
            i += 5
            continue
        g = re.fullmatch(r"word ptr DGROUP:(\w+)\[di\+2\]", w[0][1][0]) if w[0] and w[0][0] == "push" else None
        if g and g.group(1) in FAR_ARRAYS and w[1] == ("push", [f"word ptr DGROUP:{g.group(1)}[di]"]) \
                and _next_callee(out, i + 2) not in VALUE_CALLEES and dead(out, i + 2, {"di", "es"}):
            # element of a far-pointer array passed on: Delphi loads it with `les di, A[di]`
            out[i:i + 2] = [f"\tles\tdi,dword ptr DGROUP:{g.group(1)}[di]", "\tpush\tes", "\tpush\tdi"]
            i += 3
            continue
        g = re.fullmatch(r"word ptr DGROUP:(\w+)\+(\d+)", w[0][1][0]) if w[0] and w[0][0] == "push" else None
        k = int(g.group(2)) - 2 if g else -1
        if g and g.group(1) in FAR_ARRAYS and k >= 0 \
                and w[1] == ("push", [f"word ptr DGROUP:{g.group(1)}" + (f"+{k}" if k else "")]) \
                and _next_callee(out, i + 2) not in VALUE_CALLEES and _es_di_free(out, i + 2):
            # a far-pointer array element at a constant index: `les di, A+k`
            out[i:i + 2] = [f"\tles\tdi,dword ptr DGROUP:{g.group(1)}" + (f"+{k}" if k else ""), "\tpush\tes", "\tpush\tdi"]
            i += 3
            continue
        g = re.fullmatch(r"word ptr DGROUP:(\w+)\+2", w[0][1][0]) if w[0] and w[0][0] == "push" else None
        if g and g.group(1) in FAR_GLOBALS and w[1] == ("push", [f"word ptr DGROUP:{g.group(1)}"]) \
                and _next_callee(out, i + 2) not in VALUE_CALLEES:
            # `P^` to an untyped var parameter: Delphi loads it with les (a value argument stays two words)
            load = f"\tles\tdi,dword ptr DGROUP:{g.group(1)}"
            reload = i + 2 < len(out) and out[i + 2] == load  # a virtual call through the same pointer
            if reload or _es_di_free(out, i + 2):
                out[i:i + 2 + reload] = [load, "\tpush\tes", "\tpush\tdi"]
                i += 3
                continue
        callee = re.search(r"(\w+)$", w[0][1][0]) if w[0] and w[0][0] == "call" else None
        if callee and callee.group(1).upper()[:IDENT] in FAR_RESULTS and w[1] == ("push", ["dx"]) \
                and w[2] == ("push", ["ax"]) and dead(out, i + 3, {"es", "di"}):
            # a returned far pointer passed straight on: Delphi moves it into ES:DI (`89 C7` form)
            out[i + 1:i + 3] = ["\tdb\t89h,0C7h", "\tmov\tes,dx", "\tpush\tes", "\tpush\tdi"]
            i += 5
            continue
        seg = re.fullmatch(r"seg (\w+)", w[0][1][0]) if w[0] and w[0][0] == "push" else None
        if seg and w[1] == ("push", [f"offset {seg.group(1)}"]) and dead(out, i + 2, {"ax", "di"}):
            # a procedure value: Delphi loads its far address through DI and AX
            out[i:i + 2] = [f"\tmov\tdi,offset {seg.group(1)}", f"\tmov\tax,seg {seg.group(1)}", "\tpush\tax", "\tpush\tdi"]
            i += 4
            continue
        if w[0] == ("push", ["ds"]) and w[1] and w[1][0] == "push" and w[1][1][0].startswith("offset ") \
                and _es_di_free(out, i + 2):
            out[i:i + 2] = [f"\tmov\tdi,{w[1][1][0]}", "\tpush\tds", "\tpush\tdi"]
            i += 3
            continue
        if w[0] == w[1] == ("push", ["0"]) and w[2] and w[2][0] == "call" and dead(out, i + 2, {"ax"}) \
                and CALLEE_PUSHES.get(w[2][1][0].split()[-1], ["p"])[-1:] != ["l"]:  # a LongInt 0 stays `push 0`
            out[i:i + 2] = ["\txor\tax,ax", "\tpush\tax", "\tpush\tax"]
            i += 3
            continue
        i += 1
    return out




def flags_dead(lines: list[str], start: int, seen: frozenset[int] = frozenset()) -> bool:
    """True when every path from start rewrites the flags before reading them.

    `inc`/`dec` leave CF unchanged and a shift by zero leaves all flags, so
    only full writers end the search; anything that reads flags, or an
    unknown jump target, keeps them live.
    """
    i = start
    while i < len(lines):
        if i in seen:
            return True
        seen = seen | {i}
        q = parse(lines[i])
        if q is None:
            i += 1
            continue
        mnem, ops = q
        if mnem in ("call", "ret", "retf"):
            return True  # flags are not part of either calling convention
        if mnem == "jmp":
            target = label_index(lines, ops[0].split()[-1])
            return target is not None and flags_dead(lines, target, seen)
        if mnem.startswith("j") or mnem in ("adc", "sbb", "pushf", "lahf", "rcl", "rcr", "cmc", "loop") \
                or mnem.startswith("set"):
            return False
        if mnem in ("add", "sub", "and", "or", "xor", "cmp", "test", "neg"):
            return True
        if mnem in ("shl", "sar", "shr") and ops[-1].isdigit() and ops[-1] != "0":
            return True
        i += 1
    return False


def idioms(lines: list[str]) -> list[str]:
    """`mov r, m; imul r, r, k` -> `imul r, m, k`; `mov ah, 0` -> `xor ah, ah` where flags are dead;
    `xor ax, ax; les r, m` -> `les r, m; xor ax, ax` (Delphi loads the address before the nil it stores)."""
    out = list(lines)
    for k in range(len(out) - 1):
        a, b = parse(out[k]), parse(out[k + 1])
        if a == ("xor", ["ax", "ax"]) and b and b[0] == "les" and "ax" not in regs_in(" ".join(b[1])):
            out[k], out[k + 1] = out[k + 1], out[k]
    i = 0
    while i < len(out):
        a = parse(out[i])
        b = parse(out[i + 1]) if i + 1 < len(out) else None
        c = parse(out[i + 2]) if i + 2 < len(out) else None
        if a and a[0] == "mov" and a[1][0] == "ax" and b and b[0] == "mov" and b[1][0] not in BYTE_PARTS["ax"] \
                and not re.search(r"\bax\b", b[1][1]) and c and c[0] == "imul" and c[1][0] == "ax" \
                and c[1][1].startswith("ax,"):
            # one independent load between them (Borland hoists it): Delphi multiplies first
            out[i:i + 3] = [out[i + 1], out[i], out[i + 2]]
            continue
        if a and b and a[0] == "mov" and a[1][0] in WORD_REGS and is_mem(a[1][1]) and b[0] == "imul" \
                and b[1][0] == a[1][0] and b[1][1].startswith(a[1][0] + ","):
            out[i:i + 2] = [f"\timul\t{a[1][0]},{a[1][1]},{b[1][1].split(',', 1)[1]}"]
            continue
        if a and b and a[0] == "imul" and a[1][0] == "ax" and a[1][1].startswith("ax,") and b and b[0] == "mov" \
                and b[1] in (["bx", "ax"], ["di", "ax"]) and dead(out, i + 2, {"ax"}):
            out[i:i + 2] = [f"\timul\t{b[1][0]},{a[1][1]}"]  # a row index multiplied straight into the index register
            continue
        if a == ("push", ["ss"]) and b and b[0] == "lea" and b[1][0] == "ax" and i + 2 < len(out) \
                and parse(out[i + 2]) == ("push", ["ax"]) and dead(out, i + 3, {"ax"}) and dead(out, i, {"di"}):
            # far address of a local: Delphi forms the offset in DI
            out[i:i + 3] = [f"\tlea\tdi,{b[1][1]}", "\tpush\tss", "\tpush\tdi"]
            continue
        if a in (("xor", ["ah", "ah"]), ("mov", ["ah", "0"])) and b == ("or", ["ax", "ax"]) and i + 2 < len(out) \
                and (parse(out[i + 2]) or ("",))[0] in ("je", "jne") and i and (parse(out[i - 1]) or ("", [""]))[1][0] == "al" \
                and dead(out, i + 3, {"ah"}):
            out[i:i + 2] = ["\tcmp\tal,0"]  # a one-label `case` on a Byte: Delphi compares AL, flags identical
            continue
        if a in (("or", ["al", "al"]), ("or", ["ax", "ax"])) and b and b[0] in ("jne", "je"):
            reg = a[1][0]
            at = label_index(out, b[1][0].split()[-1])
            nxt = parse(out[at + 1]) if at is not None and at + 1 < len(out) else None
            after = parse(out[i + 2]) if i + 2 < len(out) else None
            if any(x and x[0] == "cmp" and x[1][0] == reg for x in (nxt, after)):
                out[i] = f"\tcmp\t{reg},0"  # a `case` compare chain; flags identical
        w = [parse(x) for x in out[i:i + 7]]
        if len(w) == 7 and all(w) and [x[0] for x in w] == ["mov", "mov", "neg", "neg", "sbb", "push", "push"] \
                and {w[0][1][0], w[1][1][0]} == {"ax", "dx"} and w[2][1] == ["ax"] and w[3][1] == ["dx"] \
                and w[4][1] == ["ax", "0"] and w[5][1] == ["ax"] and w[6][1] == ["dx"] and dead(out, i + 7, {"al", "dx"}):
            # AH is checked no further: after `mov al, Byte; push ax` its value is a don't-care pad
            src = {w[0][1][0]: w[0][1][1], w[1][1][0]: w[1][1][1]}  # Borland: AX = high, DX = low
            hi, lo = split_disp(src["ax"]), split_disp(src["dx"])
            if hi and lo and hi[0] == lo[0] and hi[1] == lo[1] + 2:
                # LongInt negate: Delphi keeps the low word in AX
                out[i:i + 7] = [f"\tmov\tax,{src['dx']}", f"\tmov\tdx,{src['ax']}", "\tnot\tdx", "\tneg\tax",
                                "\tsbb\tdx,-1", "\tpush\tdx", "\tpush\tax"]
                i += 7
                continue
        if a and b and a[0] == "jg" and b[0] == "jl":
            # disjoint conditions, so order is free: Delphi tests `jl` first in LongInt compares
            out[i:i + 2] = [out[i + 1], out[i]]
        elif a and b and a[0] in ("jg", "jl") and b[0] == "jne":
            # after `jg` (`jl`) falls through, `jne` branches exactly as `jl` (`jg`): Delphi writes the latter
            out[i + 1] = out[i + 1].replace("jne", "jl" if a[0] == "jg" else "jg", 1)
            i += 2
            continue
        if a and b and a[0] == "mov" and a[1][0] == "al" and is_mem(a[1][1]) and b == ("inc", ["al"]) \
                and dead(out, i + 2, {"ah"}):
            # Byte + 1: Pascal widens to Integer, so Delphi zero-extends and increments AX
            out[i + 1:i + 2] = ["\txor\tah,ah", "\tinc\tax"]
            i += 3
            continue
        if a == ("mov", ["ah", "0"]) and flags_dead(out, i + 1):
            out[i] = "\txor\tah,ah"
        q = [parse(x) for x in out[i:i + 4]] if i + 4 <= len(out) else []
        if q and all(q) and q[0][0] == "imul" and len(q[0][1]) == 2 and q[0][1][0] in WORD_REGS \
                and q[1][0] == "mov" and q[1][1][0] == "ax" and q[0][1][0] not in regs_in(q[1][1][1]) \
                and "ax" not in regs_in(q[0][1][1]) and q[2][0] == "shl" and q[2][1][0] == "ax" \
                and q[3] == ("add", [q[0][1][0], "ax"]):
            # scaled row index: Delphi forms the AX term before the `imul`
            out[i:i + 3] = [out[i + 1], out[i + 2], out[i]]
            i += 3
            continue
        i += 1
    return out


RESULT: set[str] = set()


def long_mul_args(lines: list[str]) -> list[str]:
    """Before `call far ptr F_LXMUL@` Borland loads the right operand into CX:BX and the left into DX:AX, in any
    order; Delphi's System multiply takes the right one in BX:CX and loads AX, DX, CX, BX in that order."""
    out = list(lines)
    for i in range(4, len(out)):
        q = parse(out[i])
        if not (q and q[0] == "call" and q[1][0].endswith("F_LXMUL@")):
            continue
        loads = {r[1][0]: x.replace("\tdi,", "\tbx,") for x in out[i - 4:i] if (r := parse(x)) and r[0] == "mov"}
        loads = {("bx" if k == "di" else k): v for k, v in loads.items()}  # undo rename_bx's BX -> DI
        if set(loads) == {"ax", "dx", "cx", "bx"}:  # Borland's right operand is CX:BX, Delphi's BX:CX
            out[i - 4:i] = [loads["ax"], loads["dx"], loads["bx"].replace("\tbx,", "\tcx,"),
                            loads["cx"].replace("\tcx,", "\tbx,")]
    return out


def jump_to_next(lines: list[str]) -> list[str]:
    """`jmp L` right before `L:`: left by `#pragma option -O-` (no jump optimization); Delphi emits none
    except after the last arm of a jump-table `case`."""
    if any(re.search(r"\bjmp\tword ptr cs:", x) for x in lines):
        return lines
    return [x for k, x in enumerate(lines)
            if not ((q := parse(x)) and q[0] == "jmp" and k + 1 < len(lines)
                    and (m := LABEL.match(lines[k + 1])) and q[1][0].split()[-1] == m.group(1))]


def long_compare_order(lines: list[str]) -> list[str]:
    """A LongInt compare with a constant tests the high word with two jumps, then the low word (`cmp; jcc`).
    Delphi puts first the jump to the label right after that low-word test, e.g. `jg T; jl F` for `> K`.
    Elsewhere `idioms` orders `jl` first (a compare with a variable keeps that order)."""
    out = list(lines)
    for i in range(1, len(out) - 4):
        h, a, b, c, d = (parse(x) for x in out[i - 1:i + 4])
        m = LABEL.match(out[i + 4])
        if not (h and a and b and c and d and m and h[0] == "cmp" and c[0] == "cmp" and d[0].startswith("j")
                and {a[0], b[0]} == {"jl", "jg"} and re.fullmatch(r"-?\d+", c[1][1])):
            continue
        if b[1][0].split()[-1] == m.group(1):
            out[i:i + 2] = [out[i + 1], out[i]]
    return out


def long_add_const(lines: list[str]) -> list[str]:
    """`F + K` or `F - K` on a LongInt: Borland loads the high word into AX and the low word into DX, adds
    (`add dx,k; adc ax,c`, K = Word(k) + c * 65536) and stores or pushes AX and DX; Delphi has
    the low word in AX: `mov ax,lo; mov dx,hi; add|sub ax,K lo; adc|sbb dx,K hi`, the same stores or pushes
    with the registers swapped."""
    out = list(lines)
    for i in range(len(out) - 5):
        q = [parse(x) for x in out[i:i + 6]]
        if not (all(q) and [x[0] for x in q[:2]] == ["mov", "mov"] and q[2][0] == "add"
                and q[3][0] == "adc" and q[0][1][0] == "ax" and q[1][1][0] == "dx" and q[2][1][0] == "dx"
                and q[3][1][0] == "ax" and re.fullmatch(r"-?\d+", q[2][1][1]) and re.fullmatch(r"-?\d+", q[3][1][1])):
            continue
        tail = q[4:6]
        if all(x[0] == "mov" and len(x[1]) == 2 for x in tail) and {x[1][1] for x in tail} == {"ax", "dx"}:
            after = [f"\tmov\t{x[1][0]},{'dx' if x[1][1] == 'ax' else 'ax'}" for x in tail]
        elif [x[0] for x in tail] == ["push", "push"] and [x[1][0] for x in tail] == ["ax", "dx"]:
            after = ["\tpush\tdx", "\tpush\tax"]
        else:
            continue
        delta = (int(q[2][1][1]) & 0xFFFF) + int(q[3][1][1]) * 65536
        op, carry, v = ("add", "adc", delta) if delta >= 0 else ("sub", "sbb", -delta)
        out[i:i + 6] = [f"\tmov\tax,{q[1][1][1]}", f"\tmov\tdx,{q[0][1][1]}", f"\t{op}\tax,{v & 0xFFFF}",
                        f"\t{carry}\tdx,{v >> 16}"] + after
    return out


def rename_bx(lines: list[str]) -> list[str]:
    """BX -> DI when the procedure never uses DI, BL, BH, XLAT or a BX+index address."""
    text = "\n".join(x for x in lines if parse(x))
    if re.search(r"\b(di|bl|bh|xlat)\b|\[bx\+(si|di)", text):
        return lines
    keep = set()  # BX as a register argument (System's LongInt divide takes BX:CX) stays BX
    for k, x in enumerate(lines):
        q = parse(x)
        if q and q[0] in ("mov", "xor") and q[1][0] == "bx":
            nxt = next((r for r in map(parse, lines[k + 1:]) if r and (r[0] == "call" or "bx" in regs_in(" ".join(r[1])))), None)
            if nxt and nxt[0] == "call" and "bx" not in regs_in(" ".join(nxt[1])):
                keep.add(k)
    return [re.sub(r"\bbx\b", "di", x) if parse(x) and k not in keep else x for k, x in enumerate(lines)]


def long_spill(lines: list[str]) -> list[str]:
    """LongInt read-modify-write: Borland holds the sum on the stack, Delphi in CX:BX."""
    out = list(lines)
    for i in range(len(out) - 5):
        head = [parse(x) for x in out[i:i + 6]]
        if not all(head) or [h[0] for h in head] != ["mov", "mov", "add", "adc", "push", "push"]:
            continue
        (_, (r1, lo)), (_, (r2, hi)), (_, (r3, a)), (_, (r4, b)), (_, (p1,)), (_, (p2,)) = head
        if (r1, r2, r3, r4, p1, p2) != ("dx", "ax", "dx", "ax", "dx", "ax"):
            continue
        for j in range(i + 6, len(out) - 3):
            tail = [parse(x) for x in out[j:j + 4]]
            if tail[0] == ("pop", ["ax"]) and tail[2] == ("pop", ["ax"]) and tail[1] and tail[3] \
                    and tail[1] == ("mov", [hi, "ax"]) and tail[3] == ("mov", [lo, "ax"]):
                between = out[i + 6:j]
                if any({"bx", "cx"} & regs_in(x) for x in between if parse(x)) or not dead(out, j + 4, set(LONG_REGS)):
                    break
                out[j:j + 4] = [f"\tmov\t{lo},cx", f"\tmov\t{hi},bx"]
                out[i:i + 6] = [f"\tmov\tax,{lo}", f"\tmov\tdx,{hi}", f"\tadd\tax,{a}", f"\tadc\tdx,{b}",
                                "\tmov\tcx,ax", "\tmov\tbx,dx"]
                return out
            if parse(out[j]) and parse(out[j])[0] in ("call", "pop", "push", "ret"):
                break
    return out


def assembler_forms(lines: list[str], frame: int | None) -> list[str]:
    """`push -n` -> the unsigned 16-bit hex wasm accepts (and Delphi encodes); `enter` raised to FRAME,
    or `push bp; mov bp, sp` replaced by `enter FRAME, 0` when Borland built no frame."""
    out: list[str] = []
    for line in lines:
        q = parse(line)
        if frame is not None and q == ("mov", ["bp", "sp"]) and out and parse(out[-1]) == ("push", ["bp"]):
            out[-1] = f"\tenter\t{frame},0"
            continue
        if frame is not None and q == ("pop", ["bp"]) and any(parse(x) and parse(x)[0] == "enter" for x in out):
            line = "\tleave"  # the new frame moved SP below BP
        if q and q[0] == "push" and re.fullmatch(r"-\d+", q[1][0]):
            line = f"\tpush\t0{int(q[1][0]) & 0xFFFF:X}h"
        elif q and q[0] == "enter" and frame is not None:
            size = int(q[1][0])
            if frame < size:
                raise SystemExit(f"FRAME {frame} is below the compiled frame {size}")
            line = f"\tenter\t{frame},{q[1][1]}"
        out.append(line)
    return out


UNCROSS_LIMIT = 40
INVERSE = {"je": "jne", "jne": "je", "jl": "jge", "jge": "jl", "jg": "jle", "jle": "jg", "jb": "jae", "jae": "jb",
           "ja": "jbe", "jbe": "ja", "jz": "jnz", "jnz": "jz", "jc": "jnc", "jnc": "jc", "js": "jns", "jns": "js"}


def collapse_branches(lines: list[str]) -> list[str]:
    """`jcc @@n; jmp L; @@n:` -> `j!cc L`, and `jmp short L` -> `jmp L`.

    Borland expands branches it laid out of range; the Delphi-shaped code
    is laid out differently, so wasm sizes every jump again and expands an
    out-of-range conditional the same way (`j!cc $+5; jmp near L`).
    """
    out: list[str] = []
    i = 0
    while i < len(lines):
        a = parse(lines[i])
        b = parse(lines[i + 1]) if i + 1 < len(lines) else None
        m = LABEL.match(lines[i + 2]) if i + 2 < len(lines) else None
        if a and a[0] in INVERSE and b and b[0] == "jmp" and m and a[1][0].split()[-1] == m.group(1) \
                and m.group(1).startswith("@@"):
            out.append(f"\t{INVERSE[a[0]]}\t{b[1][0].split()[-1]}")
            i += 3
            continue
        if a and a[0] == "jmp" and a[1][0].startswith("short "):
            out.append(f"\tjmp\t{a[1][0].split()[-1]}")
        else:
            out.append(lines[i])
        i += 1
    return out


def back_tail(lines: list[str]) -> list[str]:
    """Under `/* ARM CALLS */`: a backward `jmp L` into an earlier arm whose code falls through into L is
    Borland's tail merge too. The tail from L up to and including its closing `jmp` (no labels or conditional
    jumps on the way, at most UNCROSS_LIMIT instructions) is copied back over the jump."""
    if not ARM_CALLS:
        return lines
    out = list(lines)
    for i, line in enumerate(out):
        q = parse(line)
        if not (q and q[0] == "jmp" and not q[1][0].startswith(("word ptr", "dword ptr", "far ptr"))):
            continue
        name = q[1][0].split()[-1]
        k = label_index(out, name)
        if k is None or k > i:  # statement labels too: the marker says each arm ends with its own calls
            continue
        prev = next((parse(x) for x in reversed(out[:k]) if parse(x)), None)
        if prev is None or prev[0] in ("jmp", "ret", "retf"):
            continue
        copy = []
        for x in out[k + 1:]:
            r = parse(x)
            if LABEL.match(x) or (r and r[0].startswith("j") and r[0] != "jmp") or len(copy) > UNCROSS_LIMIT:
                copy = []
                break
            if r:
                copy.append(x)
                if r[0] in ("jmp", "ret", "retf"):
                    break
        if copy and parse(copy[-1])[0] in ("jmp", "ret", "retf"):
            return back_tail(out[:i] + copy + out[i + 1:])
    return out


def uncross(lines: list[str]) -> list[str]:
    """Copy a cross-jumped tail back into the arm that jumps to it.

    A forward `jmp L` where code falls through into L is Borland's tail
    merge; Delphi emits each arm whole. The copy runs to the next label and
    ends with a `jmp` there, itself uncrossed in turn. A tail that reaches a
    `jmp` or `ret` first is a real join (a shared Result store and exit, which
    Delphi keeps too), and tails holding a conditional jump (loop tests) or
    longer than UNCROSS_LIMIT instructions are left alone. A tail that runs
    to the epilogue through several calls is split after its first frame
    store following a call: the arm's own `x := F(...)` is copied back and
    the rest stays shared.
    """
    out = list(lines)
    for i, line in enumerate(out):
        q = parse(line)
        if not (q and q[0] == "jmp" and not q[1][0].startswith(("word ptr", "dword ptr", "far ptr"))):
            continue
        k = label_index(out, q[1][0].split()[-1])
        if k is None or k < i:
            continue
        prev = next((parse(x) for x in reversed(out[:k]) if parse(x)), None)
        if prev is None or prev[0] in ("jmp", "ret", "retf") or q[1][0].split()[-1] in STATEMENT_LABELS:
            continue
        copy, j = [], k + 1
        while j < len(out):
            m = LABEL.match(out[j])
            if m:
                copy.append(f"\tjmp\t{m.group(1)}")
                break
            r = parse(out[j])
            if r:
                if r[0].startswith("j") and r[0] != "jmp":
                    # the next statement's test: the arm's statement ended at its first call
                    first = min((n for n, x in enumerate(copy) if parse(x)[0] == "call"), default=None)
                    if ARM_CALLS and first is not None and first < UNCROSS_LIMIT:
                        at = [n for n in range(k + 1, j) if parse(out[n])][first] + 1
                        label = f"@uncross@{next(UNCROSS_LABELS)}"
                        STATEMENT_LABELS.add(label)
                        return uncross(_drop_label(out[:i] + copy[:first + 1] + [f"\tjmp\t{label}"] + out[i + 1:at]
                                                   + [f"{label}:"] + out[at:], q[1][0].split()[-1]))
                    copy = []
                    break
                copy.append(out[j])
                if r[0] in ("jmp", "ret", "retf"):
                    break
            j += 1
        if copy and parse(copy[-1])[0] in ("ret", "retf") and sum(parse(x)[0] == "call" for x in copy) == 1:
            # a merged call reaching the epilogue: Delphi's arm ends `jmp` to the shared epilogue
            # (one call only: a longer shared tail is a source-level join Delphi keeps too)
            end = j  # first epilogue instruction in out
            for x in reversed(out[k + 1:j]):
                r = parse(x)
                if r and not (r[0] in ("leave", "pop", "mov") and r[1] in ([], ["bp"], ["sp", "bp"])):
                    break
                end -= 1
            body = [x for x in out[k + 1:end] if parse(x)]
            label = f"@uncross@{next(UNCROSS_LABELS)}"
            if len(body) <= UNCROSS_LIMIT:
                return uncross(_drop_label(out[:i] + body + [f"\tjmp\t{label}"] + out[i + 1:end] + [f"{label}:"] + out[end:],
                                           q[1][0].split()[-1]))
        if copy and parse(copy[-1])[0] in ("ret", "retf"):
            # a longer merged tail: the arm's own statement ends at its first frame store after a call
            # (`x := F(...)`), or under `/* ARM CALLS */` at that first call; copy up to there and jump past
            # the fall-through copy
            calls = [n for n, x in enumerate(copy) if parse(x)[0] == "call"]
            store = next((n for n in range(calls[0] + 1, len(copy)) if calls and parse(copy[n])[0] == "mov"
                          and re.fullmatch(r"word ptr \[bp-\d+\]", parse(copy[n])[1][0])),
                         calls[0] if ARM_CALLS else None) if calls else None
            if store is not None and store < UNCROSS_LIMIT:
                at = [n for n in range(k + 1, j) if parse(out[n])][store] + 1
                label = f"@uncross@{next(UNCROSS_LABELS)}"
                STATEMENT_LABELS.add(label)  # the next statement: a join Delphi keeps
                return uncross(_drop_label(out[:i] + copy[:store + 1] + [f"\tjmp\t{label}"] + out[i + 1:at]
                                           + [f"{label}:"] + out[at:], q[1][0].split()[-1]))
        if not copy or len(copy) > UNCROSS_LIMIT or not LABEL.match(out[j]):
            continue
        return uncross(_drop_label(out[:i] + copy + out[i + 1:], q[1][0].split()[-1]))
    return out


PAIR_SAFE = {"mov", "cmp", "jmp", "je", "jne", "jg", "jl", "jge", "jle", "ja", "jb", "jae", "jbe"}


def long_pair_names(lines: list[str]) -> list[str]:
    """Borland may hold a LongInt's low word in DX and high word in AX (`mov dx, [m]; mov ax, [m+2]`);
    Delphi always uses AX:low, DX:high. Where every instruction before the Result reload
    (`mov ax, [bp-n]`) only moves, compares or jumps, swapping the two names is exact."""
    body = [i for i, x in enumerate(lines) if parse(x)]
    if len(body) < 3:
        return lines
    a, b = parse(lines[body[1]]), parse(lines[body[2]])  # body[0] is `enter`
    if not (a and b and a[0] == b[0] == "mov" and a[1][0] == "dx" and b[1][0] == "ax"
            and (m := re.fullmatch(r"word ptr \[bp\+(\d+)\]", a[1][1]))
            and b[1][1] == f"word ptr [bp+{int(m.group(1)) + 2}]"):
        return lines
    end = next((i for i in body if (r := parse(lines[i])) and r[0] == "mov" and r[1][0] == "ax"
                and r[1][1].startswith("word ptr [bp-")), None)
    if end is None or any(parse(lines[i])[0] not in PAIR_SAFE for i in body[1:] if i < end):
        return lines
    swap = {"ax": "dx", "dx": "ax"}
    return [re.sub(r"\b(ax|dx)\b", lambda g: swap[g.group(1)], x) if body[1] <= n < end and not LABEL.match(x) else x
            for n, x in enumerate(lines)]


def store_tail(lines: list[str]) -> list[str]:
    """A forward `jmp L` where L opens with frame stores of registers (`mov [bp-n], r`) set before
    the label: Pascal cannot carry a register across a join, so this is Borland merging each arm's
    `Result := ...` store. Delphi stores in every arm and jumps past the stores."""
    out = list(lines)
    for i, line in enumerate(out):
        q = parse(line)
        if not (q and q[0] == "jmp" and not q[1][0].startswith(("word ptr", "dword ptr", "far ptr"))):
            continue
        k = label_index(out, q[1][0].split()[-1])
        if k is None or k < i:
            continue
        stores, j = [], k + 1
        while j < len(out) and (r := parse(out[j])) and r[0] == "mov" and r[1][0].startswith("word ptr [bp-") \
                and r[1][1] in WORD_REGS:
            stores.append(out[j])
            j += 1
        prev = next((parse(x) for x in reversed(out[:k]) if parse(x)), None)
        after = LABEL.match(out[j]) if j < len(out) else None
        if not stores or prev is None or prev[0] in ("jmp", "ret", "retf") \
                or after and not after.group(1).startswith("@storetail@"):
            continue  # the label must also be reached by falling through, or its stores would go dead
        label = after.group(1) if after else f"@storetail@{next(UNCROSS_LABELS)}"
        out = out[:i] + stores + [f"\tjmp\t{label}"] + out[i + 1:j] + ([] if after else [f"{label}:"]) + out[j:]
        return store_tail(_drop_label(out, q[1][0].split()[-1]))
    return out


TIMES_SIX = ["shl ax,1", "mov si,ax", "shl ax,1", "add ax,si"]


def times_six(lines: list[str]) -> list[str]:
    """Delphi's index * 6 (`shl ax,1; mov si,ax; shl ax,1; add ax,si`) uses SI as scratch without
    saving it and encodes the add as 01 F0. When SI appears only in those sequences, drop
    Borland's `push si` / `pop si` and emit Delphi's encoding."""
    out = list(lines)
    flat = [" ".join([q[0], ",".join(q[1])]) if (q := parse(x)) else "" for x in out]
    starts = [i for i in range(len(out) - 3) if flat[i:i + 4] == TIMES_SIX]
    covered = {i + k for i in starts for k in (1, 3)}
    uses = {i for i, x in enumerate(out) if parse(x) and "si" in regs_in(x)
            and parse(x) not in (("push", ["si"]), ("pop", ["si"]))}
    if not starts or uses != covered:
        return out
    for i in starts:
        out[i + 3] = "\tdb\t01h,0F0h"  # add ax, si
    return [x for x in out if parse(x) not in (("push", ["si"]), ("pop", ["si"]))]


def unspilled_with(lines: list[str]) -> list[str]:
    """A `with P^[i]` pointer that Borland spills (`mov [bp-n],di; mov [bp-n+2],es`) and only
    reloads with `les di,[bp-n]`: Delphi keeps it in ES:DI. Drop the spill and every reload
    when a conditional jump (an `if` on the fields) and no label, call or other write to DI or ES
    lies between the spill and the last reload."""
    out = list(lines)
    for i in range(len(out) - 1):
        a, b = parse(out[i]), parse(out[i + 1])
        m = re.fullmatch(r"word ptr \[bp-(\d+)\]", a[1][0]) if a and a[0] == "mov" and a[1][1:] == ["di"] else None
        if not (m and b == ("mov", [f"word ptr [bp-{int(m.group(1)) - 2}]", "es"])):
            continue
        n = int(m.group(1))
        slot = re.compile(rf"\[bp-({n}|{n - 2})\]")
        reload = ("les", ["di", f"dword ptr [bp-{n}]"])
        uses = [k for k in range(len(out)) if k not in (i, i + 1) and slot.search(out[k])]
        if not uses or any(parse(out[k]) != reload for k in uses):
            continue
        span = range(i + 2, uses[-1])
        if any(not (q := parse(out[k])) or q[0] == "call"  # a label parses as None
               or (q != reload and q[1] and q[1][0] in ("di", "es")) for k in span if out[k].strip()
               and not out[k].lstrip().startswith(";")):
            continue
        body = [parse(x) for x in out[i + 2:] if x.strip() and not x.lstrip().startswith(";")]
        body = body[:next((k for k, q in enumerate(body) if not q or q[0] in ("call", "ret", "retf")), len(body))]
        if not any(q[0].startswith("j") and q[0] != "jmp" for q in body):
            continue  # a straight-line with body keeps the spill (test_with_temporary_from_indexed_global)
        return [x for k, x in enumerate(out) if k not in (i, i + 1, *uses)]
    return out


def indexed_long_store(lines: list[str]) -> list[str]:
    """`P^[i] := V` for a LongInt V: Borland computes the index in AX, then loads V into AX:DX;
    Delphi loads V into CX:BX first (`mov cx, V; mov bx, V+2`) and stores CX:BX.
    Matches `mov al, I; xor ah, ah; shl ax, k; les di, P; add di, ax; mov ax, V; mov dx, V+2;
    mov es:[di+a], ax; mov es:[di+a+2], dx` with AX, DX, CX and BX dead after."""
    out = list(lines)
    for i in range(len(out) - 8):
        q = [parse(x) for x in out[i:i + 9]]
        if not all(q) or [x[0] for x in q] != ["mov", "xor", "shl", "les", "add", "mov", "mov", "mov", "mov"]:
            continue
        v = re.fullmatch(r"word ptr \[bp([+-]\d+)\]", q[5][1][1])
        s = re.fullmatch(r"word ptr es:\[di([+-]\d+)?\]", q[7][1][0])
        if not (v and s and q[0][1][0] == "al" and q[1][1] == ["ah", "ah"] and q[2][1][0] == "ax"
                and q[3][1][0] == "di" and q[4][1] == ["di", "ax"] and q[5][1][0] == "ax"
                and q[6][1] == ["dx", f"word ptr [bp{int(v.group(1)) + 2:+d}]"] and q[7][1][1] == "ax"
                and q[8][1] == [f"word ptr es:[di{int(s.group(1) or 0) + 2:+d}]", "dx"]
                and dead(out, i + 9, {"ax", "dx", "cx", "bx"})):
            continue
        out[i:i + 9] = [f"\tmov\tcx,{q[5][1][1]}", f"\tmov\tbx,{q[6][1][1]}", *out[i:i + 5],
                        f"\tmov\t{q[7][1][0]},cx", f"\tmov\t{q[8][1][0]},bx"]
    return out


def abs_encoding(lines: list[str]) -> list[str]:
    """Delphi's inline Abs, `cwd; xor ax,dx; sub ax,dx`, encodes the two ALU ops as 31 D0 and 29 D0."""
    out = list(lines)
    for i in range(len(out) - 2):
        if [parse(x) for x in out[i:i + 3]] == [("cwd", []), ("xor", ["ax", "dx"]), ("sub", ["ax", "dx"])]:
            out[i + 1:i + 3] = ["\tdb\t31h,0D0h", "\tdb\t29h,0D0h"]  # xor ax, dx; sub ax, dx
    return out


def constant_minus_long(lines: list[str]) -> list[str]:
    """`G := K - P^.F` (LongInt): Borland builds K in DX:AX swapped (`xor ax,ax; mov dx,K; les;
    sub dx; sbb ax`, then stores DX low and AX high); Delphi loads `mov ax,K; xor dx,dx`,
    subtracts into AX:DX and stores AX low. Needs AX and DX dead."""
    out = list(lines)
    for i in range(len(out) - 6):
        q = [parse(x) for x in out[i:i + 7]]
        if not all(q) or [x[0] for x in q] != ["xor", "mov", "les", "sub", "sbb", "mov", "mov"]:
            continue
        k = q[1][1][1]
        stores = {q[5][1][1]: q[5][1][0], q[6][1][1]: q[6][1][0]}
        g = stores.get("dx", "")
        if q[0][1] == ["ax", "ax"] and q[1][1][0] == "dx" and re.fullmatch(r"\d+", k) and q[3][1][0] == "dx" \
                and q[4][1][0] == "ax" and g.startswith("word ptr ") and stores.get("ax") == f"{g}+2" \
                and dead(out, i + 7, {"ax", "dx"}):
            out[i:i + 7] = [f"\tmov\tax,{k}", "\txor\tdx,dx", out[i + 2], f"\tsub\tax,{q[3][1][1]}",
                            f"\tsbb\tdx,{q[4][1][1]}", f"\tmov\t{g},ax", f"\tmov\t{g}+2,dx"]
    return out


def near_element_arg(lines: list[str]) -> list[str]:
    """The address of a near array element passed as a far pointer: Borland builds it in AX
    (`imul ax, I, k; add ax, offset A; push ds; push ax`), Delphi in DI. Needs AX and DI dead."""
    out = list(lines)
    for i in range(len(out) - 3):
        q = [parse(x) for x in out[i:i + 4]]
        if all(q) and q[0][0] == "imul" and q[0][1][0] == "ax" and len(q[0][1]) == 2 and "," in q[0][1][1] \
                and q[1][0] == "add" and q[1][1][0] == "ax" and q[1][1][1].startswith("offset ") \
                and q[2] == ("push", ["ds"]) and q[3] == ("push", ["ax"]) and dead(out, i + 4, {"ax", "di"}):
            out[i:i + 4] = [f"\timul\tdi,{q[0][1][1]}", f"\tadd\tdi,{q[1][1][1]}", "\tpush\tds", "\tpush\tdi"]
    return out


def indexed_far_arg(lines: list[str]) -> list[str]:
    """A far-pointer field plus an offset (AX or a constant) pushed as an argument, built in a
    temporary t (`mov t,es:[r+k]; add t,x; push es:[r+k+2]; push t`) -> Delphi's
    `les r,es:[r+k]; add r,x; push es; push r` when t is dead. Only follows a
    `les r,[bp±n]` or `les r,G` (a global), so a later use of the pointer reloads it."""
    out = list(lines)
    for i in range(len(out) - 4):
        q = [parse(x) for x in out[i:i + 5]]
        if not all(q) or [x[0] for x in q] != ["les", "mov", "add", "push", "push"]:
            continue
        r, t = q[0][1][0], q[1][1][0]
        m = re.fullmatch(rf"word ptr es:\[{r}\+(\d+)\]", q[1][1][1]) if r in ("bx", "di") else None
        offset = q[2][1][1] if len(q[2][1]) == 2 else ""
        if m and t in ("ax", "dx") and re.fullmatch(r"dword ptr (\[bp[+-]\d+\]|DGROUP:\w+)", q[0][1][1]) \
                and q[2][1][0] == t and (offset == "ax" != t or re.fullmatch(r"\d+", offset)) \
                and q[3][1] == [f"word ptr es:[{r}+{int(m.group(1)) + 2}]"] \
                and q[4][1] == [t] and dead(out, i + 5, {t, r, "es"}):
            out[i + 1:i + 5] = [f"\tles\t{r},dword ptr es:[{r}+{m.group(1)}]", f"\tadd\t{r},{offset}",
                                "\tpush\tes", f"\tpush\t{r}"]
    return out


def with_pointer_copy(lines: list[str]) -> list[str]:
    """A `with P^` temporary copied from local P through AX:DX, then loaded into ES:DI ->
    Delphi's `les di, P; mov T, di; mov T+2, es` when AX and DX are dead."""
    out = list(lines)
    for i in range(len(out) - 4):
        q = [parse(x) for x in out[i:i + 5]]
        if not all(q) or [x[0] for x in q] != ["mov"] * 4 + ["les"]:
            continue
        s, s2, t, t2 = (re.fullmatch(r"word ptr \[bp([+-]\d+)\]", x) for x in (q[0][1][1], q[1][1][1], q[2][1][0], q[3][1][0]))
        if all((s, s2, t, t2)) and [q[0][1][0], q[1][1][0], q[2][1][1], q[3][1][1]] == ["ax", "dx", "ax", "dx"] \
                and int(s2.group(1)) == int(s.group(1)) + 2 and int(t2.group(1)) == int(t.group(1)) + 2 \
                and q[4][1] == ["di", f"dword ptr [bp{int(t.group(1)):+d}]"] and dead(out, i + 5, {"ax", "dx"}):
            out[i:i + 5] = [f"\tles\tdi,dword ptr [bp{int(s.group(1)):+d}]", f"\tmov\t{q[2][1][0]},di",
                            f"\tmov\t{q[3][1][0]},es"]
            break
    return out


def unthread(lines: list[str]) -> list[str]:
    """Delphi never threads jumps: inside the then-arm of a forward `jcc L` that ends `jmp E`, an
    earlier `jmp E` came from a nested statement whose own exit is that final `jmp`; point it there."""
    out = list(lines)
    for i, line in enumerate(out):
        q = parse(line)
        if not (q and q[0].startswith("j") and q[0] != "jmp" and q[1]):
            continue
        k = label_index(out, q[1][0].split()[-1])
        if k is None or k < i:
            continue
        m = next((x for x in range(k - 1, i, -1) if parse(out[x])), None)
        last = parse(out[m]) if m is not None else None
        if not (last and last[0] == "jmp" and not last[1][0].startswith(("word ptr", "far ptr"))):
            continue
        end = last[1][0].split()[-1]
        e = label_index(out, end)
        if e is None or e < k:
            continue
        inner = [x for x in range(i + 1, m) if (r := parse(out[x])) and r[0].startswith("j") and r[1]
                 and r[1][0].split()[-1] == end]
        if not inner or any(re.search(r"\bjmp\s+word ptr|^\s*dw\s", out[x]) for x in range(i + 1, m)):  # switch tables
            continue
        label = f"@unthread@{next(UNCROSS_LABELS)}"
        for x in inner:
            out[x] = f"\t{parse(out[x])[0]}\t{label}"
        out = out[:m] + [f"{label}:"] + out[m:]
        if inner[-1] == m - 1 and parse(out[m - 1])[0] == "jmp":
            del out[m - 1]  # Borland's duplicate `jmp`, now a jump to the next instruction
        return unthread(out)
    return out


def _drop_label(lines: list[str], name: str) -> list[str]:
    """Delete label `name` once no instruction references it; it would split the arm for later rules."""
    if any(re.search(rf"(?<![\w@]){re.escape(name)}(?![\w@])", x) for x in lines if not LABEL.match(x)):
        return lines
    k = label_index(lines, name)
    return lines if k is None else lines[:k] + lines[k + 1:]


def switch_arm_copies(lines: list[str]) -> list[str]:
    """A `switch` arm whose body equals a later arm's (or the default's): Borland leaves the table entry on a
    lone `jmp X` (a label no jump in the procedure names); Delphi compiles each `case` arm in full. The stub becomes a copy of X's body, which must end
    in a `jmp` or fall into a label (then the copy jumps there); a body reaching `ret` is the switch's end."""
    out = list(lines)
    used = {r[1][0].split()[-1] for x in out if (r := parse(x)) and r[1]}
    targets = {m.group(1) for x in out if (m := LABEL.match(x)) and m.group(1) not in used}  # reached by the table
    for i, line in enumerate(out[:-1]):
        m = LABEL.match(line)
        q = parse(out[i + 1])
        if not (m and m.group(1) in targets and q and q[0] == "jmp" and not q[1][0].startswith("word ptr")):
            continue
        x = label_index(out, q[1][0].split()[-1])
        if x is None or x == i:
            continue
        body, k = [], x + 1
        while k < len(out) and len(body) <= UNCROSS_LIMIT:
            r, lm = parse(out[k]), LABEL.match(out[k])
            if lm:
                body.append(f"\tjmp\t{lm.group(1)}")
                break
            if not r or r[0] in ("ret", "retf", "leave") or "proc" in out[k] or "endp" in out[k]:
                body = []
                break
            body.append(out[k])
            if r[0] == "jmp":
                break
            k += 1
        if body and parse(body[-1])[0] == "jmp":
            return switch_arm_copies(out[:i + 1] + body + out[i + 2:])
    return out


def switch_dispatch(lines: list[str]) -> list[str]:
    """Borland's `switch` through a jump table, reshaped to Delphi's `case`.

    Delphi computes the index in AX (where a function result already is) and copies it to BX before
    `shl bx, 1`, and every
    arm jumps straight to the end, where Borland chains arms through an earlier arm's `jmp`.
    """
    out = list(lines)
    for i in range(len(out) - 4):
        q = [parse(x) for x in out[i:i + 6]]
        n = 3 if q[1] and q[1][0] == "sub" and q[1][1][0] == "bx" else 2  # selector, [sub], cmp
        if all(q[:n + 3]) and q[0][0] == "mov" and q[0][1][0] == "bx" and q[n - 1][0] == "cmp" \
                and q[n - 1][1][0] == "bx" and q[n][0] == "ja" and q[n + 1] == ("shl", ["bx", "1"]) \
                and q[n + 2][0] == "jmp" and "cs:" in q[n + 2][1][0]:
            head = [x.replace("\tbx,", "\tax,") for x in out[i:i + n]]
            if q[0][1][1] == "ax":  # the selector is already in AX (a function result)
                head = head[1:]
            out[i:i + n + 2] = head + [out[i + n], "\tmov\tbx,ax", out[i + n + 1]]
            break
    else:
        return lines
    for i, line in enumerate(out):
        q = parse(line)
        if q and q[0] == "jmp" and not q[1][0].startswith("word ptr"):
            at = label_index(out, q[1][0].split()[-1])
            nxt = parse(out[at + 1]) if at is not None and at + 1 < len(out) else None
            if nxt and nxt[0] == "jmp":
                out[i] = out[at + 1]
    return out


def empty_compare_arm(lines: list[str]) -> list[str]:
    """An empty `case` arm reached by a `cmp; je` chain: Borland sends every `je` straight to the
    end T and leaves `jmp E; jmp T; E:`. Delphi ends the chain with `jne E` and lands the other
    matches on the arm's own `jmp T`."""
    out = list(lines)
    for i in range(1, len(out) - 3):
        a, b, c = (parse(x) for x in out[i:i + 3])
        if not (a and b and c and a[0] == "je" and b[0] == "jmp" and c[0] == "jmp"):
            continue
        t, e = a[1][0].split()[-1], b[1][0].split()[-1]
        if c[1][0].split()[-1] != t or not re.fullmatch(rf"{re.escape(e)}:", out[i + 3].strip()):
            continue
        chain = []
        k = i - 2
        while k >= 0 and parse(out[k]) == ("je", [f"short {t}"]) and (r := parse(out[k - 1])) and r[0] == "cmp":
            chain.append(k)
            k -= 2
        if not chain:
            continue
        own = f"@emptyarm@{next(UNCROSS_LABELS)}"
        for k in chain:
            out[k] = f"\tje\tshort {own}"
        out[i:i + 2] = [f"\tjne\tshort {e}", f"{own}:"]
        return empty_compare_arm(out)
    return out


def zero_arm_switch(lines: list[str]) -> list[str]:
    """An empty `case 0` arm: Borland drops it, bases the table at 1 (`dec bx`) and leaves the arm's
    `jmp end` unreachable after the dispatch. Delphi loads the selector through ES:DI into AX, keeps
    the 0 entry pointing at that `jmp`, then copies AX to BX. Only a selector loaded by `les bx`
    chains ending in `mov bx, es:[bx+k]` is reshaped."""
    out = list(lines)
    for i in range(len(out) - 5):
        q = [parse(x) for x in out[i:i + 6]]
        if not (all(q) and q[0] == ("dec", ["bx"]) and q[1][0] == "cmp" and q[1][1][0] == "bx"
                and q[2][0] == "ja" and q[3] == ("shl", ["bx", "1"]) and q[4][0] == "jmp" and "cs:" in q[4][1][0]
                and q[5][0] == "jmp" and (m := re.search(r"cs:(@[@\w]+)\[bx\]", q[4][1][0]))):
            continue
        k = i - 1
        if not ((p := parse(out[k])) and p[0] == "mov" and p[1][0] == "bx" and p[1][1].startswith("word ptr es:[bx")):
            continue
        j = k
        while (r := parse(out[j - 1])) and r[0] == "les" and r[1][0] == "bx":
            j -= 1
        if j == k:
            continue
        t = next((n for n, x in enumerate(out) if x == f"{m.group(1)}\tlabel\tword"), None)
        if t is None:
            continue
        zero = f"{m.group(1)}@zero"
        load = [x.replace("\tbx,", "\tdi,").replace("[bx", "[di") for x in out[j:k]]
        head = load + [out[k].replace("\tbx,", "\tax,").replace("[bx", "[di"),
                       f"\tcmp\tax,{int(q[1][1][1]) + 1}", out[i + 2], "\tmov\tbx,ax", out[i + 3], out[i + 4], f"{zero}:"]
        out = out[:j] + head + out[i + 5:]
        t = next((n for n, x in enumerate(out) if x == f"{m.group(1)}\tlabel\tword"), None)
        return zero_arm_switch(out[:t + 1] + [f"\tdw\t{zero}"] + out[t + 1:])
    return lines


def empty_arms(lines: list[str]) -> list[str]:
    """Point an empty `case` arm's table entry at its own `jmp`, as Delphi does.

    Borland leaves that `jmp end` unreachable between two arms and sends the
    entry straight to `end`; the entry is the one after the preceding arm's.
    """
    out = list(lines)
    tables = [i for i, x in enumerate(out) if re.match(r"^@[@\w]+\tlabel\tword$", x)]
    for t in tables:
        entries = []
        k = t + 1
        while k < len(out) and out[k].startswith("\tdw\t"):
            entries.append(k)
            k += 1
        targets = [out[e].split("\t")[2] for e in entries]
        arm = None
        for i, line in enumerate(out[:t]):
            m = LABEL.match(line)
            if m and m.group(1) in targets:
                arm = m.group(1)
            q, prev = parse(line), parse(out[i - 1]) if i else None
            if arm and q and q[0] == "jmp" and prev and prev[0] == "jmp":
                j = targets.index(arm) + 1
                if j < len(targets) and targets[j] == q[1][0].split()[-1]:
                    label = f"{arm}@empty"
                    out.insert(i, f"{label}:")
                    out[entries[j] + 1] = f"\tdw\t{label}"
                    return empty_arms(out)
    return out


def table_first(lines: list[str]) -> list[str]:
    """Move each `switch` jump table from after its procedure to before it, where Delphi puts it."""
    out = list(lines)
    i = 0
    while i < len(out):
        m = re.match(r"^(@[@\w]+)\tlabel\tword$", out[i])
        if not m:
            i += 1
            continue
        end = i + 1
        while end < len(out) and out[end].startswith("\tdw\t"):
            end += 1
        table = out[i:end]
        del out[i:end]
        user = next(k for k in range(i - 1, -1, -1) if m.group(1) in out[k])
        start = next(k for k in range(user, -1, -1) if re.search(r"\tproc\b", out[k]))
        out[start:start] = table
        i = end
    return out


STRING_PARAM = "STRPARAM"  # `StrParam(Copy, Arg)` in C: Delphi's copy of a value `string` parameter


def string_param(lines: list[str]) -> list[str]:
    """`lea ax, [bp-n]; push ax; les di, [bp+m]; push es; push di; call far ptr STRPARAM` -> the inline
    prologue Delphi emits for a value `string` parameter (copy of length byte plus text into the local)."""
    out = list(lines)
    for i in range(len(out) - 5, -1, -1):
        m = [re.fullmatch(p, x) for p, x in zip(
            [r"\tlea\tax,word ptr \[bp-(\d+)\]", r"\tpush\tax", r"\tles\tdi,dword ptr \[bp\+(\d+)\]", r"\tpush\tes",
             r"\tpush\tdi", rf"\tcall\tfar ptr {STRING_PARAM}"], out[i:i + 6])]
        if len(m) == 6 and all(m):
            n, k = m[0].group(1), m[2].group(1)
            out[i:i + 6] = ["\tmov\tbx,ss", "\tmov\tes,bx", "\tmov\tbx,ds", "\tcld", f"\tlea\tdi,word ptr [bp-{n}]",
                            f"\tlds\tsi,dword ptr [bp+{k}]", "\tlodsb", "\tstosb", "\tdb\t91h", "\tdb\t30h,0EDh",
                            "\trep\tmovsb", "\tmov\tds,bx"]  # 91 = xchg cx, ax; 30 ED = xor ch, ch (Delphi's encodings)
    return out


def subtract_order(lines: list[str]) -> list[str]:
    """Delphi's `a - b` with both operands indexed by the same recomputed DI.

    Borland: `mov ax, A; push ax; <index>; pop ax; sub ax, B`, where <index> repeats the lines that formed
    DI for A. Delphi loads the subtrahend first: `mov dx, B; <index>; mov ax, A; sub ax, dx`.
    Also `add r, 2` -> `inc r; inc r` when no conditional jump reads the flags."""
    out = list(lines)
    i = 0
    while i < len(out):
        a = parse(out[i])
        if a and a[0] == "add" and a[1] == [a[1][0], "2"] and a[1][0] in ("ax", "bx", "cx", "dx", "si", "di"):
            nxt = next((parse(x) for x in out[i + 1:] if parse(x)), None)
            if not (nxt and nxt[0].startswith("j") and nxt[0] != "jmp") and nxt and nxt[0] not in ("adc", "sbb"):
                out[i:i + 1] = [f"\tinc\t{a[1][0]}", f"\tinc\t{a[1][0]}"]
                i += 2
                continue
        if a and a[0] == "mov" and a[1][0] == "al" and is_mem(a[1][1]) and i + 1 < len(out) \
                and parse(out[i + 1]) == ("push", ["ax"]):
            # a byte stored through a recomputed index: Delphi holds it in DL, Borland spills AX
            j = next((k for k in range(i + 2, len(out)) if parse(out[k]) == ("pop", ["ax"])), None)
            s = parse(out[j + 1]) if j is not None and j + 1 < len(out) else None
            mid = out[i + 2:j] if j is not None else []
            if s and s[0] == "mov" and s[1][1] == "al" and is_mem(s[1][0]) and mid \
                    and all(parse(x) and "dx" not in regs_in(x) and "dl" not in x
                            and parse(x)[0] not in ("call", "push", "pop") for x in mid) \
                    and dead(out, j + 2, {"ax", "dx"}):
                out[i:j + 2] = [f"\tmov\tdl,{a[1][1]}"] + mid + [f"\tmov\t{s[1][0]},dl"]
                i += 1
                continue
        if a and a[0] == "mov" and a[1][0] == "ax" and is_mem(a[1][1]) and parse(out[i + 1]) == ("push", ["ax"]) \
                if i + 1 < len(out) else False:
            j = next((k for k in range(i + 2, len(out)) if parse(out[k]) == ("pop", ["ax"])), None)
            if j is not None and j + 1 < len(out):
                s = parse(out[j + 1])
                mid = out[i + 2:j]
                if s and s[0] == "sub" and s[1][0] == "ax" and is_mem(s[1][1]) and mid and i >= len(mid) \
                        and out[i - len(mid):i] == mid and all(parse(x) and "dx" not in regs_in(x) and
                                                             parse(x)[0] not in ("call", "push", "pop") for x in mid) \
                        and dead(out, j + 2, {"dx"}):
                    out[i:j + 2] = [f"\tmov\tdx,{s[1][1]}"] + mid + [f"\tmov\tax,{a[1][1]}", "\tsub\tax,dx"]
                    i = j + 2
                    continue
        i += 1
    return out


REPEAT_LIMIT = 8  # longest address computation `repeat_address` compares


def repeat_address(lines: list[str]) -> list[str]:
    """Drop a repeated ES:DI computation (`with` target) separated from its first copy only by pushes.

    Delphi evaluates a `with` record address once; Borland recomputes it per field. The run must end in a
    load of DI and read only registers it writes itself plus memory no push in between can change."""
    out = list(lines)
    for i in range(len(out)):
        for n in range(REPEAT_LIMIT, 1, -1):
            run = out[i:i + n]
            ps = [parse(x) for x in run]
            if len(run) < n or not all(ps) or ps[-1][0] not in ("les", "mov") or ps[-1][1][0] != "di" \
                    or any(p[0] in ("call", "push", "pop") or p[0].startswith("j") for p in ps):
                continue
            j = i + n
            while j < len(out) and parse(out[j]) and parse(out[j])[0] == "push":
                j += 1
            if j > i + n and out[j:j + n] == run:
                return repeat_address(out[:j] + out[j + n:])
    return out


ARM_CALLS = False  # `/* ARM CALLS */` on the routine being rewritten: each if/else arm ends with its own call statement
STRING_CALLEES: set[str] = set()  # routines with a hidden `string` result pointer (`/* STRING RESULT */`)
REF_CALLEES: set[str] = set()  # routines whose far pointer parameters are `var` or string references (`/* REF ARGS */`)


def string_result_reuse(lines: list[str]) -> list[str]:
    """After a call to a string function its result pointer stays on the stack (the caller pushed it); Delphi
    passes it on as the next argument, so Borland's re-push of the same local `lea di, T; push ss; push di`
    right after the call goes."""
    out = list(lines)
    for i in range(len(out) - 3):
        q = parse(out[i])
        if q and q[0] == "call" and q[1][0].split()[-1] in STRING_CALLEES:
            a, b, c = (parse(x) for x in out[i + 1:i + 4])
            if a and a[0] == "lea" and a[1][0] == "di" and b == ("push", ["ss"]) and c == ("push", ["di"]):
                return string_result_reuse(out[:i + 1] + out[i + 4:])
    return out


def far_table_2d(lines: list[str]) -> list[str]:
    """`T^[i, j]` through a far global pointer: Borland multiplies the inner index into AX and the outer into DX,
    then `mov di, G; add di, dx; add di, ax; [add di, k;] push G+2; push di`; Delphi keeps the inner product in
    DX (`mov dx, ax`), the outer in AX, and forms the pointer in ES:DI: `les di, G; add di, ax; add di, dx;
    [add di, k (imm16);] push es; push di`."""
    out = list(lines)
    for i in range(len(out) - 6):
        r = [parse(x) for x in out[i:i + 5]]
        if all(r) and [x[0] for x in r] == ["imul", "imul", "les", "add", "add"] and r[0][1][0] == "ax" \
                and r[0][1][1].startswith("ax,") and r[1][1][0] == "dx" and r[2][1][0] == "di" \
                and r[3][1] == ["di", "dx"] and r[4][1] == ["di", "ax"] and dead(out, i + 5, {"ax", "dx"}):
            # the same index already formed in ES:DI: only the register roles differ
            return far_table_2d(out[:i] + [out[i], "\tmov\tdx,ax", f"\timul\tax,{r[1][1][1]}", out[i + 2],
                                           "\tadd\tdi,ax", "\tadd\tdi,dx"] + out[i + 5:])
        q = [parse(x) for x in out[i:i + 8]]
        if len(q) < 7 or not all(q[:7]):
            continue
        k = None
        if q[5] and q[5][0] == "add" and q[5][1][0] == "di" and re.fullmatch(r"\d+", q[5][1][1]):
            k = int(q[5][1][1])
            q = q[:5] + q[6:]
        if not all(q[:7]) or [x[0] for x in q[:7]] != ["imul", "imul", "mov", "add", "add", "push", "push"]:
            continue
        inner, outer, load, a, b, seg, off = q[:7]
        g = load[1][1]
        n = 8 if k is not None else 7
        if inner[1][0] == "ax" and inner[1][1].startswith("ax,") and outer[1][0] == "dx" and load[1][0] == "di" \
                and a[1] == ["di", "dx"] and b[1] == ["di", "ax"] and off[1] == ["di"] and seg[1][0] == g + "+2" \
                and dead(out, i + n, {"ax", "dx"}):
            add = [f"\tdb\t81h,0C7h,{k & 0xFF},{k >> 8}"] if k is not None else []  # Delphi's imm16 `add di, k`
            return far_table_2d(out[:i] + [out[i], "\tmov\tdx,ax", f"\timul\tax,{outer[1][1]}",
                                           f"\tles\tdi,d{g}", "\tadd\tdi,ax", "\tadd\tdi,dx"] + add
                                + ["\tpush\tes", "\tpush\tdi"] + out[i + n:])
    return out


def nested_string_result(lines: list[str]) -> list[str]:
    """A string function's result passed straight on as the last argument, `G(..., F(x))`: Borland pushes
    the result's segment early and its offset after the call (`push ss; push ss; lea ax, T; push ax; ...;
    call F; lea ax, T; push ax`); Delphi pushes the far address once, `lea di, T; push ss; push di`, and the
    caller-pushed result pointer stays on the stack after F returns."""
    out = list(lines)
    for i in range(len(out) - 3):
        if [parse(x) for x in out[i:i + 2]] != [("push", ["ss"])] * 2:
            continue
        lea = parse(out[i + 2])
        if not (lea and lea[0] == "lea" and lea[1][0] == "ax" and parse(out[i + 3]) == ("push", ["ax"])):
            continue
        chained = list(out)  # `T := T + S` chained on the same temp: Delphi leaves T's address on the stack
        for j in range(i + 4, len(out)):
            q = parse(chained[j]) if j < len(chained) - 3 else None
            if not q or q[0].startswith("j") or q[0] == "ret" or re.match(r"^@", chained[j]):
                break
            if q[0] == "call":
                if q[1][0].split()[-1] not in STRING_CALLEES:
                    if any((parse(x) or ("",))[0] == "call" and parse(x)[1][0].split()[-1] in STRING_CALLEES
                           for x in chained[i + 4:j]):
                        break
                    continue  # a call computing the string function's argument
                if [parse(x) for x in chained[j + 1:j + 4]] != [("push", ["ss"]), lea, ("push", ["ax"])]:
                    if parse(chained[j + 1]) == lea and parse(chained[j + 2]) == ("push", ["ax"]) and chained != out:
                        return nested_string_result(chained[:i] + [f"\tlea\tbx,{lea[1][1]}", "\tpush\tss", "\tpush\tbx"]
                                                    + chained[i + 4:j + 1] + chained[j + 3:])
                    break
                del chained[j + 1:j + 4]
        for j in range(i + 4, len(out) - 2):
            q = parse(out[j])
            if q and (q[0].startswith("j") or q[0] == "ret" or re.match(r"^@", out[j])):
                break
            if q and q[0] == "call":
                if q[1][0].split()[-1] in STRING_CALLEES and parse(out[j + 1]) == lea \
                        and parse(out[j + 2]) == ("push", ["ax"]):
                    return nested_string_result(out[:i] + [f"\tlea\tbx,{lea[1][1]}", "\tpush\tss", "\tpush\tbx"]  # BX: rename_bx makes it DI
                                                + out[i + 4:j + 1] + out[j + 3:])
                jmp = parse(out[j + 2])
                at = label_index(out, jmp[1][0].split()[-1]) if jmp and jmp[0] == "jmp" else None
                if q[1][0].split()[-1] in STRING_CALLEES and parse(out[j + 1]) == lea and at is not None and at > j \
                        and parse(out[at + 1]) == ("push", ["ax"]) and parse(out[at + 2])[0] == "call":
                    # the offset push and the outer call are a tail Borland shares with the other arm: this arm
                    # gets its own outer call and jumps past the shared one
                    label = f"@nsr@{sum(x.startswith('@nsr@') for x in out)}"
                    out = out[:at + 3] + [f"{label}:"] + out[at + 3:]
                    target = jmp[1][0].split()[-1]
                    if sum(bool(x.split()) and x.split()[-1] == target for x in out if not LABEL.match(x)) == 1:
                        del out[at]  # this arm was the only jump to the shared tail; the other arm falls through
                        at -= 1
                        j -= j > at
                    return nested_string_result(out[:i] + [f"\tlea\tbx,{lea[1][1]}", "\tpush\tss", "\tpush\tbx"]
                                                + out[i + 4:j + 1] + [out[at + 2], f"\tjmp\tshort {label}"] + out[j + 3:])
                break
    return out


SHORT_REACH = 128  # a short jump's backward reach in bytes, from the end of the jump
SHORT_JCC = 2


def approximate_size(line: str) -> int:
    """Upper estimate of an instruction's encoded size in bytes (labels 0), for choosing short or long jumps."""
    if LABEL.match(line) or not (q := parse(line)):
        return 0
    if q[0] == "db":
        return len(q[1])
    if q[0] == "call":
        return 5 if "far" in q[1][0] else 3
    text = " ".join(q[1])
    size = 1 + ("[" in text) + ("es:" in text)
    if "DGROUP:" in text or re.search(r"\[bp[+-]\d+\]", text):
        size += 2
    if re.search(r"(?:^|,)\s*-?\d+$", text):
        size += 2
    return size + (q[0] not in ("push", "pop", "inc", "dec", "ret", "retf", "leave"))


def rotate_loops(body: list[str]) -> list[str]:
    """A Pascal `for` loop written in C as `for (;;) { S; if (I == E) break; I++; }`: Borland emits
    `T: S; cmp I, E; je O; inc I; jmp T; O:`, Delphi `jmp T; N: inc I; T: S; cmp I, E; jne N; O:`.
    Only when T has no other jump and the increment writes the compared operand."""
    out = list(body)
    i = 0
    while i < len(out):
        top = LABEL.match(out[i])
        if not top:
            i += 1
            continue
        t = top.group(1)
        refs = [k for k, x in enumerate(out) if (q := parse(x)) and q[1] and q[1][0].split()[-1] == t]
        if len(refs) != 1 or refs[0] < i or out[refs[0]].split()[0] != "jmp" or refs[0] + 1 >= len(out) \
                or not LABEL.match(out[refs[0] + 1]):
            i += 1
            continue
        j, o = refs[0], LABEL.match(out[refs[0] + 1]).group(1)
        c = next((k for k in range(j - 1, i, -1) if (q := parse(out[k])) and q[0] == "je"
                  and q[1][0].split()[-1] == o), None)
        step = out[c + 1:j] if c else []
        cmp = parse(out[c - 1]) if c else None
        load = parse(out[c - 2]) if c and c - 2 > i else None
        # the counter: cmp's first operand, or the variable `mov ax, I` loaded for `cmp ax, Limit`
        counter = load[1][1] if cmp and load and load[0] == "mov" and load[1][0] == cmp[1][0] else cmp and cmp[1][0]
        if not (cmp and cmp[0] == "cmp" and 1 <= len(step) <= 2 and not any(LABEL.match(x) for x in step)
                and all((q := parse(x)) and q[0] in ("inc", "add", "dec", "sub") and q[1][0] == counter for x in step)
                and not any(LABEL.match(x) for x in out[c - 1:j])):
            i += 1
            continue
        n = f"{t}r"
        STATEMENT_LABELS.update({t, n})
        back = step + out[i + 1:c]
        if sum(map(approximate_size, back)) + SHORT_JCC < SHORT_REACH:
            bottom = [f"\tjne\tshort {n}"]
        else:  # out of short range: Borland's `je @@k; jmp N; @@k:`
            bottom = [f"\tje\t{n}x", f"\tjmp\t{n}", f"{n}x:"]
        out = out[:i] + [f"\tjmp\tshort {t}", f"{n}:"] + step + [f"{t}:"] + out[i + 1:c] + bottom + out[j + 1:]
        i += 1  # an inner loop may start inside this one
    return out


def zero_word_store(body: list[str]) -> list[str]:
    """`X := 0` on a Word local or global: Delphi zeroes AX and stores it (`xor ax, ax; mov X, ax`) where Borland
    stores the immediate. Not a half of a LongInt constant (Delphi stores both halves as immediates), and only
    where AX is dead after the store."""
    def zero(line: str) -> bool:
        q = parse(line)
        return bool(q) and q[0] == "mov" and len(q[1]) == 2 and re.match(r"word ptr (?:\[bp-|DGROUP:)", q[1][0]) and q[1][1] == "0"
    out: list[str] = []
    for k, line in enumerate(body):
        q = parse(line)
        def place(op: str) -> tuple[str, int] | None:  # (variable, byte offset) of a word store target
            m = re.fullmatch(r"word ptr (?:\[(\w+)([+-]\d+)?\]|(DGROUP:\w+)([+-]\d+)?)", op)
            return (m.group(1) or m.group(3), int(m.group(2) or m.group(4) or 0)) if m else None
        def half(j: int) -> bool:  # the other half of a LongInt constant stored to the same variable
            if not 0 <= j < len(body) or not (r := parse(body[j])) or r[0] != "mov" or len(r[1]) != 2 \
                    or not re.fullmatch(r"-?\d+", r[1][1]) or not q or len(q[1]) != 2:
                return False
            here, there = place(q[1][0]), place(r[1][0])
            return bool(here and there) and here[0] == there[0] and abs(here[1] - there[1]) == 2
        pair = half(k - 1) or half(k + 1)
        if zero(line) and not pair and dead(body, k + 1, {"ax"}):
            out += ["\txor\tax,ax", f"\tmov\t{q[1][0]},ax"]
        else:
            out.append(line)
    return out


def map_index_dx(body: list[str]) -> list[str]:
    """`Map[X][Y]` on a 251 x 251 map: Delphi loads Y into DX before the row multiply and adds DX;
    Borland's `mov ax, X; imul ax, ax, 251; les r, Map; add r, ax; add r, Y` adds Y from memory."""
    out = list(body)
    k = 0
    while k + 4 < len(out):
        w = [parse(x) for x in out[k:k + 5]]
        if all(w) and w[0][0] == "mov" and w[0][1][0] == "ax" and w[1] == ("imul", ["ax", "ax,251"]) \
                and w[2][0] == "les" and w[3] == ("add", [w[2][1][0], "ax"]) and w[4][0] == "add" \
                and w[4][1][0] == w[2][1][0] and "ptr" in w[4][1][1] and dead(out, k + 5, {"dx"}):
            out[k:k + 5] = [f"\tmov\tdx,{w[4][1][1]}"] + out[k:k + 4] + [f"\tadd\t{w[2][1][0]},dx"]
            k += 6
        else:
            k += 1
    return out


def case_register(body: list[str]) -> list[str]:
    """A Pascal `case` on a byte parameter or local, written in C as `if (V == a) ... else if (V == b)`: Borland
    compares memory each time (`cmp byte ptr V,a; jne L1; ... L1: cmp byte ptr V,b`), Delphi loads V once
    (`mov al,V; cmp al,a; ... L1: cmp al,b`). Each later compare must sit at a label only the previous compare's
    `jne` names, after an arm's `jmp` (an `||` or `&&` chain falls through and keeps Delphi's memory compares).
    AX must be dead where the chain starts. Globals and words keep memory compares, as Delphi does for if-chains."""
    out = list(body)
    i = 0
    while i < len(out):
        q = parse(out[i])
        if not (q and q[0] == "cmp" and len(q[1]) == 2 and re.fullmatch(r"byte ptr \[bp.+", q[1][0])
                and re.fullmatch(r"-?\d+", q[1][1]) and i + 1 < len(out)
                and (j := parse(out[i + 1])) and j[0] in ("je", "jne")):
            i += 1
            continue
        operand = q[1][0]
        chain, k = [i], i
        while True:
            jump = parse(out[k + 1])
            nxt = None
            if jump[0] == "jne":
                target = jump[1][0].split()[-1]
                at = next((m for m, x in enumerate(out) if (lm := LABEL.match(x)) and lm.group(1) == target), None)
                refs = sum(1 for x in out if (r := parse(x)) and r[1] and r[1][0].split()[-1] == target)
                before = parse(out[at - 1]) if at else None
                if at is not None and refs == 1 and before and before[0] in ("jmp", "ret", "retf") \
                        and at + 1 < len(out) and (r := parse(out[at + 1])) and r[0] == "cmp" and r[1][0] == operand:
                    nxt = at + 1
            if nxt is None or nxt + 1 >= len(out) or not (r := parse(out[nxt + 1])) or r[0] not in ("je", "jne") \
                    or not re.fullmatch(r"-?\d+", parse(out[nxt])[1][1]):
                break
            chain.append(nxt)
            k = nxt
        if len(chain) < 2 or not dead(out, i, {"ax"}):
            i += 1
            continue
        for c in chain:
            out[c] = f"\tcmp\tal,{parse(out[c])[1][1]}"
        out.insert(i, f"\tmov\tal,{operand}")
        i = max(chain) + 2
    return out


def for_entry(body: list[str]) -> list[str]:
    """A Pascal `for I := K to E` entry written in C as `I = K; if (I > E) goto out;`: Borland stores K and
    reloads it (`mov I,K; mov ax,I; cmp ax,E; jg O`), Delphi compares in AX and stores after the test
    (`mov ax,K; cmp ax,E; jg O; mov I,ax`).
    I must be a frame word, E must not name it, and the test must not be Borland's long `jle X; jmp O` form."""
    out = list(body)
    for i in range(len(out) - 3):
        a, b, c, d = (parse(x) for x in out[i:i + 4])
        if not (a and b and c and d and a[0] == "mov" and b[0] == "mov" and c[0] == "cmp" and len(a[1]) == 2):
            continue
        var, start = a[1]
        if not (re.fullmatch(r"word ptr \[bp[-+]\d+\]", var) and re.fullmatch(r"-?\d+", start)
                and b[1] == ["ax", var] and c[1][0] == "ax" and var not in c[1][1]
                and d[0] in ("jg", "jl", "ja", "jb", "jge", "jle", "jae", "jbe")
                and not (i + 5 < len(out) and (e := parse(out[i + 4])) and e[0] == "jmp"
                        and (m := LABEL.match(out[i + 5])) and m.group(1) == d[1][0].split()[-1])):
            continue
        out[i:i + 4] = [f"\tmov\tax,{start}", out[i + 2], out[i + 3], f"\tmov\t{var},ax"]
    return out


def field_add(body: list[str]) -> list[str]:
    """`F := F + K` on a word field through ES: Borland adds in memory (`add word ptr es:[di+n],K`), Delphi
    loads, adds and stores through AX. Only where AX is dead after the add."""
    out = list(body)
    i = 0
    while i < len(out):
        q = parse(out[i])
        if q and q[0] in ("add", "sub") and len(q[1]) == 2 and q[1][0].startswith("word ptr es:") \
                and re.fullmatch(r"-?\d+", q[1][1]) and dead(out, i + 1, {"ax"}):
            field, k = q[1]
            out[i:i + 1] = [f"\tmov\tax,{field}", f"\t{q[0]}\tax,{k}", f"\tmov\t{field},ax"]
            i += 3
            continue
        i += 1
    return out


def rewrite_proc(body: list[str], result: set[str], pointers: set[int], frame: int | None = None) -> list[str]:
    global RESULT, POINTERS  # read by dead() and far_args(); one procedure is rewritten at a time
    RESULT, POINTERS = result, pointers
    body = assembler_forms(field_add(case_register(map_index_dx(zero_word_store(for_entry(rotate_loops(body)))))), frame)
    rules = [long_add_const, delphi_arith, collapse_branches, boolean_increment, reload_pass, uncross, back_tail, arm_duplication, nested_string_result, long_order, index_order, store_order, with_temporary, sink_les, rename_bx, long_spill, constant_minus_long, indexed_far_arg, with_pointer_copy,
             divide_order, embedded_self_call, far_args, frame_pointer_args, virtual_self, far_field_args, lambda x: reload_pass(x, frame_only=True), unspilled_with, idioms, store_tail, long_pair_names, subtract_order, index_order, repeat_address, string_param, string_result_reuse, indexed_long_store, near_element_arg, unthread, empty_compare_arm, times_six, abs_encoding, code_literal, class_reference, far_global_index, stored_pointer_reload, unread_with, far_table_2d, long_mul_args, long_compare_order, jump_to_next]
    if any(re.search(r"\bjmp\tword ptr cs:", x) for x in body):
        rules[rules.index(rename_bx)] = switch_dispatch  # Delphi's `case` dispatch keeps BX
        body = switch_arm_copies(body)
    for rule in rules:
        body = rule(body)
    return body


def main() -> int:
    lines = Path(sys.argv[1]).read_text(encoding="latin-1").splitlines()
    source = canonical(Path(sys.argv[3]).read_text(encoding="latin-1"))
    results = {name.upper()[:IDENT]: RESULT_HALVES.get(kind, ALL_RESULT) for kind, name in re.findall(
        r"^(\w+)\s+(?:far\s+|near\s+)?pascal\s+(\w+)\s*\(", source, re.M)}
    slots = pointer_slots(source)
    for fn, local in local_pointer_slots(source).items():
        slots[fn] = slots.get(fn, set()) | local
    # `/* FRAME n */` before a definition: the Pascal frame holds n bytes, unused locals included.
    frames = {name.upper()[:IDENT]: int(n) for n, name in re.findall(
        r"/\* FRAME (\d+) \*/\s*\n(?:/\* [A-Z ]+ \*/\s*\n)*\w+\s+(?:far\s+|near\s+)?pascal\s+(\w+)\s*\(",
        source)}
    # `/* STRING RESULT */` before a definition: the first parameter is Delphi's hidden `string` result pointer,
    # which the caller pushes first and also pops, so the callee returns 4 bytes fewer.
    string_results = {name.upper()[:IDENT] for name in re.findall(
        r"/\* STRING RESULT \*/\s*\n(?:/\* FRAME \d+ \*/\s*\n)?\w+\s+(?:far\s+|near\s+)?pascal\s+(\w+)\s*\(",
        source)}
    global REF_CALLEES
    REF_CALLEES = {name.upper()[:IDENT] for name in re.findall(
        r"/\* REF ARGS \*/\s*extern[^;(]*\bpascal\s+(\w+)\s*\(", source)}
    global STRING_CALLEES
    STRING_CALLEES = string_results | {name.upper()[:IDENT] for name in re.findall(
        r"/\* STRING RESULT \*/\s*extern[^;(]*\bpascal\s+(\w+)\s*\(", source)}
    global FAR_GLOBALS, CALLEE_PUSHES, FAR_RESULTS, VALUE_CALLEES, FAR_ARRAYS, ARM_CALLS
    FAR_ARRAYS = {n.upper()[:IDENT] for n in re.findall(r"^extern[^;(]*\bfar\s*\*\s*near\s+pascal\s+(\w+)\s*\[\d*\]\s*;",
                                              source, re.M)}
    VALUE_CALLEES = {n.upper()[:IDENT] for n, params in re.findall(r"\bpascal\s+(\w+)\s*\(([^)]*)\)\s*;",
                                                   source)
                     if "TObject" in params and "*" not in params}
    FAR_RESULTS = {n.upper()[:IDENT] for n in re.findall(r"\bfar\s*\*\s*far\s+pascal\s+(\w+)\s*\(",
                                               source)}
    CALLEE_PUSHES = callee_pushes(source)
    FAR_GLOBALS = {n.upper()[:IDENT] for n in re.findall(r"^extern[^;(]*\bfar\s*\*\s*near\s+pascal\s+(\w+)\s*;",
                                               source, re.M)}
    arm_calls = {name.upper()[:IDENT] for name in re.findall(
        r"/\* ARM CALLS \*/\s*\n(?:/\* FRAME \d+ \*/\s*\n)?\w+\s+(?:far\s+|near\s+)?pascal\s+(\w+)\s*\(", source)}
    wide = {name.upper()[:IDENT] for name in re.findall(
        r"/\* WIDE SUB \*/\s*\n(?:/\* FRAME \d+ \*/\s*\n)?\w+\s+(?:far\s+|near\s+)?pascal\s+(\w+)\s*\(", source)}
    unsaved = {name.upper()[:IDENT] for name in re.findall(
        r"/\* DI UNSAVED \*/\s*\n(?:/\* FRAME \d+ \*/\s*\n)?\w+\s+(?:far\s+|near\s+)?pascal\s+(\w+)\s*\(", source)}
    name = ""
    out: list[str] = []
    body: list[str] | None = None
    for line in lines:
        if re.search(r"\bproc\b", line):
            name = line.split()[0]
            out.append(line)
            body = []
        elif re.search(r"\bendp\b", line) and body is not None:
            ARM_CALLS = name in arm_calls
            body = rewrite_proc(body, results.get(name, ALL_RESULT), slots.get(name, set()), frames.get(name))
            if name in unsaved:
                body = unsaved_di(body)
            if name in wide:
                body = wide_sub(body)
            if name in string_results:
                body = [re.sub(r"^(\tret\t)(\d+)$", lambda m: f"{m.group(1)}{int(m.group(2)) - 4}", x) for x in body]
            out.extend(body)
            out.append(line)
            body = None
        elif body is not None:
            if not line.lstrip().startswith(";"):
                body.append(line)
            elif re.match(r"\s*;\t\s*\S", line) and body and LABEL.match(body[-1]):
                STATEMENT_LABELS.add(LABEL.match(body[-1]).group(1))  # a C statement starts at this label
        else:
            out.append(line)
    # A far call to a procedure in this file: wasm would shorten it to `push cs; call near`, Delphi keeps the
    # relocated `call far` (9A, then a segment:offset fixup).
    local_far = {m.group(1) for x in out if (m := re.match(r"^(\w+)\tproc\tfar$", x))}
    if len(sys.argv) > 4 and sys.argv[4] == "--splice":
        # Spliced code lands at Pascal-built addresses: a near call into this file must stay a fixup
        # (kept from the build), not a displacement within this object's own layout.
        local_near = {m.group(1) for x in out if (m := re.match(r"^(\w+)\tproc\tnear$", x))}
        used = set()
        for k, x in enumerate(out):
            m = re.fullmatch(r"\tcall\tnear ptr (\w+)", x)
            if m and m.group(1) in local_near:
                out[k] = f"\tcall\tnear ptr SPLICE_{m.group(1)}"
                used.add(m.group(1))
        out = [f"\textrn\tSPLICE_{n}:near" for n in sorted(used)] + out
    out = [x for x in out if not re.fullmatch(rf"\s*extrn\s+{STRING_PARAM}:far", x, re.I)]
    calls: list[str] = []
    for x in out:
        m = re.fullmatch(r"\tcall\t(?:far|near) ptr (\w+)", x)
        if m and m.group(1) in local_far:
            if calls and calls[-1] == "\tpush\tcs":
                calls.pop()  # Borland's own short form of the same far call
            calls += ["\tdb\t9Ah", f"\tdd\t{m.group(1)}"]
        else:
            calls.append(x)
    out = calls
    text = re.sub(r"\b([A-Za-z]\w*?)__(\w+)", r"\1@\2", "\n".join(table_first(empty_arms(zero_arm_switch(out)))))
    Path(sys.argv[2]).write_text(text + "\n", encoding="latin-1")
    return 0


if __name__ == "__main__":
    sys.exit(main())
