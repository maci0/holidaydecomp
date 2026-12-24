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
A `/* ADD NEGATIVE n */` comment before a definition keeps `add r,-n`: the Pascal adds a negative constant
(`X + (-n)`), where Delphi compiles `X - n` as `sub r,n`.
A `/* REF ARGS */` comment before an `extern` marks a routine whose far pointer
parameters are `var` or `string` references: a far pointer local passed to it
is Delphi's address of `P^`, pushed as `les di, P; push es; push di`, while a
plain Pointer value still goes as two word pushes. `/* REF ARGS 1 3 */` names
the reference parameters by position when others are plain pointers;
`/* VALUE ARGS */` says all are plain pointers.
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
  back into each forward `jmp` (see `uncross`). `_shared_store` handles tails merged even under `-O-`: a store of the
  AL just loaded, or of an ES:BX address half formed.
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
- `ARM_ENDS()` (rtl.h) at the end of an if/else arm keeps Borland from merging its tail with another arm's: it loads
  CX with a number of its source line, which is dropped, so two on one line (in one macro call) do merge. Alone before a `goto`, it keeps Delphi's jump over a jump (`arm_ends`).
- `G^ + AX` (a far global plus an index) is formed in ES:DI, pushed or stored to a pointer local (`far_global_index`).
- a `with G^[k]` pointer local is formed in ES:DI with an imm16 add and not stored when never read (`unread_with`).
- a pointer local stored from ES:DI is not reloaded right after the store (`stored_pointer_reload`).
- `T^[i, j]` through a far global pointer is formed in ES:DI with Delphi's register roles (`far_table_2d`).
- a string function's result passed on as the last argument keeps Delphi's single far push (`nested_string_result`), also through `T := T + S` concatenations on the same temp and calls that compute its argument.
- `/* IF CHAIN */` before a definition turns `case_register` off in it.
- `/* TYPECASTS */` before a definition keeps every far pointer load in it (`reload_pass`).
- `/* NEGATED COMPARE */` before a definition: its LongInt `>=` is Pascal's `not (X < Y)`, whose jumps keep the order of `<`
  (`long_compare_order`).
- under `/* ARM CALLS */`, `back_tail` copies a tail reached by a backward `jmp` into an earlier arm back over the jump.
- `/* WITH CALL */` before a definition: its `with F()^` pointer goes from DX:AX to ES:DI and stays there; `with P^.F`
  and `with G^[Index]` pointers are formed in ES:DI without a tag (`with_field_pointer`).
- arrays: `T[X mod N]` scales the remainder in AX (`remainder_row`), an array in the frame is indexed as `[bp+di-n]`
  (`frame_array_index`), and an element passed by address is formed in ES:DI (`indexed_field_arg`).
  `A[P^.I] := A[P^.I] + X` with a Byte index holds the sum in BX:CX (`byte_indexed_sum`).
- `INT_REMAINDER(Right, Left)` and `INT_QUOTIENT` (rtl.h): Left is a call's result, Right waits on the stack (`word_right_first`).
- `REFERENCE(Object)` (types.h) passes a TObject parameter as an address (`pointer_slots`); `F() > G()` on bytes compares AL with
  the popped DL (`popped_compare`), and `B < 0` on a Byte tests memory (`byte_below_zero`).
- `P^[I, J] := V` for a computed LongInt V, J's offset pinned to CX: V waits in BX:CX (`long_value_first`).
- a value C keeps in `_SI` is Delphi's BX, `[bx+si+k]` becoming `add di,bx; [di+k]` (`value_in_si`).
- a `switch` arm whose last statements Borland merged into another arm gets them back (`switch_tail_copies`).
- `/* WIDE SUB */` before a definition: `wide_sub` restores Delphi's 32-bit `Word(F - L())` after a LongInt call.
- `/* DI UNSAVED */` before a definition: `unsaved_di` drops Borland's `push di` / `pop di`, for a
  routine that writes `_DI` where Delphi does not save it.
- embedded objects: `embedded_self_call` forms the Self of a virtual call on an object embedded
  in a far global's target in ES:DI, as Delphi does.
- store tails: a `jmp` to frame stores of registers set before the label gets its own
  copy of the stores (see `store_tail`).
- `LONG_SUM(Right, Left)` and its kin: LongInt operators whose right operand Delphi evaluates first (`long_right_first`);
  `LONG_GREATER` (Left > Right), `LONG_AT_LEAST`, `LONG_LESS`, `LONG_AT_MOST` and `LONG_EQUAL` are conditions, compared
  high word first; `LONG_PRODUCT` keeps a computed factor in DX:AX and loads the one in memory into BX:CX;
  on arrays in the frame, `frame_array_sum` indexes them through `[bp+di-n]`.
- `P^.Table^[I]` loads I before it follows the pointers (`field_index_first`), and a four-byte element copied between
  tables travels in BX:CX with both addresses in ES:DI (`element_copy`); a word field waits in DX (`word_element_copy`).
- `T[X mod n]^[Y div m][K]`, a character of a string in a table of pointers, is indexed by K last (`pointer_table_character`).
- a LongInt `for` loop: `I = K; if (I <= E) { for (;; I++) { ...; if (I == E) break; } }` (`long_loops`).
- a `with` pointer beyond `/* FRAME n */` stays in ES:DI alone (`unstored_with`).
- `P^.Table^[P^.Index]` by reference scales the index first (`spilled_element`); a frame string passed before a field
  of a parameter's object takes the index register (`local_reference`).
- LongInts: `V := V + A[I]` loads V before the index (`long_add_element`); a sum of fields behind two pointers
  (`long_add_fields`) and a compare (`long_compare_pair`) hold the low word in AX; a value kept on the stack is pushed
  high word first (`stacked_long_store`); a computed Word is widened in DX before the store (`widened_store`).
- `With = P;`, a `with P^` temporary named `With...` in the C source, is copied through ES (`with_copy`) and stays in
  ES:DI over a `LONG_SUM` or `LONG_DIFFERENCE`.
- a frame pointer two or more levels out stays in DI until a call or a join (`enclosing_frame_kept`).
- nested routines (last parameter `Enclosing`): the frame pointer is handed on through DI (`enclosing_frame_passed`) and
  loaded after a left operand in the frame (`enclosing_operand_last`, `enclosing_compare_order`); a LongInt behind an
  enclosing pointer is added to through one load (`enclosing_long_add`). `With = ENCLOSING_VALUE(...);` is a `with` pointer.
- an index times six is shifted through SI (`scale_by_six`), and a call's result dereferenced at once goes to ES:DI in
  Delphi's encoding (`result_pointer`).
- `WORD_DIFFERENCE(Right, Left)`, `WORD_SUM` and `WORD_EQUAL` (conditions only): the right side waits on the stack while the left, a call's result, is
  computed (`word_right_first`).
- `LONG_ABS(Value)` is Delphi's inline `Abs` of a LongInt (`long_abs`), `LONG_NEGATED(Value)` its minus on a Word
  (`long_negated`), `LONG_LOW_WORD(Value)` its `and $FFFF`
  (`long_low_word`), and a one-byte set's mask is rotated (`set_mask`).
- Doubles: an argument is stored through BX = SP (`pushed_double`), integer operands pass through a temporary at the
  bottom of FRAME (`double_temporary`), and `/` by an integer calls System's division (`double_division`);
  System's Real and Double routines take registers (`system_reals`).
- `METHOD_STORE(Dest, Code, Self)` is Pascal's `Event := Method` (`method_store`).
- `LONG_STORE(Value, Dest)`: a LongInt computed before its destination's address waits on the stack (`long_store`), or
  in BX:CX when it is read from memory (`stacked_field_value`).
- `if (C) S; else S;` with equal arms, and `case` arms merged into a whole other arm, are compiled in full (`equal_arms`,
  `switch_tail_copies`).
- reloads: Delphi loads a far global or `with` pointer again after a compare or at a label where Borland still
  holds it (`global_les_reload`, `label_les_reload`).
- a nested `if` chain or `case` that ends a `case` arm reaches the arm's own `jmp` (`unthread_arm`), and a function
  whose result Borland loads on two paths loads it once at the end (`single_exit`).
- LongInt `mod` comes back from System's divide in BX:CX (`long_div_args`, `LONG_REMAINDER`).
- `RecordParam(Copy, Arg, Size)`: Delphi's prologue copy of value record parameters (`record_param`).
- a virtual call on an object embedded in a parameter's target keeps its Self in ES:DI (`embedded_param_call`).
- LongInt register names: Borland's DX:low, AX:high pair is renamed to AX:low,
  DX:high where the code only moves, compares and jumps (see `long_pair_names`).
- LongInt read-modify-write: `mov dx, lo; mov ax, hi; add; adc; push dx;
  push ax; ... pop ax; mov hi, ax; pop ax; mov lo, ax` becomes Delphi's
  AX = low, DX = high, held in CX:BX, when BX and CX are unused in between
  and AX/DX are dead after.
- a `static` routine is a part of the routine that calls it, for one too long for Borland to compile whole. Its body
  replaces each call, on the caller's frame; arguments are words of that frame or constants (`inline_parts`). A value it
  keeps in `_SI` becomes BX (`part_value`).
  A part with locals is rewritten as a procedure of its own, PARTn_NAME, and put in place of its call afterwards
  (`splice_parts`): its locals are the caller's stack slots at the same offsets.
- `for (P = Head; P != 0; P = P->Next)` and C's `while` get the test at the top, as Delphi's `while` (`pretested_loops`).
- `P^.Rows[I].Items[J]` and `Table[I][J]` form J first (`record_elements`, `table_elements`).
- LongInts changed only in memory operations go in DX:AX (`swapped_long`); a product of fields behind two pointers
  (`far_factors`), `G div P^.F` (`left_before_pointer`) and `G >= P^.F` (`global_compared_first`) load the left operand
  first; the divisor of `INT_QUOTIENT` waits in CX (`held_divisor`).
"""

import collections
import itertools
import functools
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


LONG_REMAINDER = ("\tdb\t89h,0C8h", "\tdb\t89h,0DAh")  # mov ax,cx; mov dx,bx in Delphi's encoding
DB_ADD_DI = re.compile(r"\s*db\s+81h,0C7h,(\d+),(\d+)\s*$")


@functools.lru_cache(maxsize=None)
def parsed(line: str) -> tuple[str, tuple[str, ...]] | None:
    d = DB_ADD_DI.match(line)
    if d:  # Delphi's `add di, imm16` emitted as bytes; analysis must still see DI change
        return ("add", ("di", str(int(d.group(1)) | int(d.group(2)) << 8)))
    if re.match(r"\s*db\s+89h,0C7h\s*$", line):
        return ("mov", ("di", "ax"))
    if line in LONG_REMAINDER:
        return ("mov", ("ax", "cx") if line == LONG_REMAINDER[0] else ("dx", "bx"))
    m = INSTR.match(line)
    return (m.group(1), tuple(split_ops(m.group(2))) if m.group(2).strip() else ()) if m else None


def parse(line: str) -> tuple[str, list[str]] | None:
    q = parsed(line)  # rules read the same lines many times
    return (q[0], list(q[1])) if q else None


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


def dead(lines: list[str], start: int, regs: set[str]) -> bool:
    """True when every path from `start` overwrites each of regs before reading it."""
    paths: list[tuple[int, set[str]]] = [(start, halves_in(" ".join(regs)))]
    walked: dict[int, set[str]] = {}  # line -> registers some path already carried past it
    while paths:
        i, live = paths.pop()
        if not _path_dead(lines, i, live, paths, walked):
            return False
    return True


def _path_dead(lines: list[str], i: int, live: set[str], paths: list[tuple[int, set[str]]], walked: dict[int, set[str]]) -> bool:
    """dead() along the fall-through path from line i; jump targets are appended to paths."""
    while live and i < len(lines):
        if live <= walked.get(i, set()):
            return True
        walked[i] = walked.get(i, set()) | live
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
        if mnem in ("mul", "imul") and len(ops) == 1:  # AX and the operand -> DX:AX, or a byte operand and AL -> AX
            word = "byte ptr" not in ops[0] and ops[0] not in ("al", "ah", "bl", "bh", "cl", "ch", "dl", "dh")
            if live & ({"al"} | ({"ah"} if word else set()) | halves_in(ops[0])):
                return False
            live -= {"al", "ah"} | ({"dl", "dh"} if word else set())
            i += 1
            continue
        if mnem == "xchg" and all(o in WORD_REGS for o in ops):  # each register's fate becomes the other's
            a, b = (sorted(halves_in(o)) for o in ops)
            swap = {**dict(zip(a, b)), **dict(zip(b, a))}
            live = {swap.get(r, r) for r in live}
            i += 1
            continue
        if mnem in IMPLICIT and not (mnem == "imul" and len(ops) == 2 and "," in ops[1]):  # `imul r, m, k` writes only r
            return False
        if mnem == "jmp" and (m := re.match(r"word ptr cs:.*\[(bx|di)\]", ops[0])) and not halves_in(m[1]) & live:  # a jump table: any later label
            paths += [(k, set(live)) for k in range(i + 1, len(lines)) if LABEL.match(lines[k])]
            return True
        if mnem == "jmp":
            target = label_index(lines, ops[0].split()[-1])
            if target is None:
                return False
            i = target
            continue
        if mnem.startswith("j") or mnem.startswith("loop"):
            target = label_index(lines, ops[0].split()[-1])
            if target is None:
                return False
            paths.append((target, set(live)))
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
                and re.fullmatch(r"-?\d+", q[1][1][1]) and q[2] == ("push", ["cs"]) and q[3] == ("push", ["ax"]) \
                and dead(out, i + 4, {"ax", "di"}):
            out[i:i + 4] = [f"\tmov\tdi,{int(q[1][1][1]) & 0xFFFF}", "\tpush\tcs", "\tpush\tdi"]
        q = [parse(x) for x in out[i:i + 6]]  # without -O nothing is folded
        if len(q) == 6 and all(q) and q[0] == ("mov", ["ax", "cs"]) and q[1] == ("xor", ["dx", "dx"]) and q[2][0] == "or" \
                and q[2][1][0] == "dx" and re.fullmatch(r"-?\d+", q[2][1][1]) and q[3] == ("or", ["ax", "0"]) \
                and q[4:] == [("push", ["ax"]), ("push", ["dx"])] and dead(out, i + 6, {"ax", "dx", "di"}):
            out[i:i + 6] = [f"\tmov\tdi,{int(q[2][1][1]) & 0xFFFF}", "\tpush\tcs", "\tpush\tdi"]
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


def long_and_constant(lines: list[str]) -> list[str]:
    """`V and K` on a LongInt: Delphi clears the high word with a word operand, `and dx,0`."""
    out = list(lines)
    for i in range(1, len(out)):
        low = parse(out[i - 1])
        if parse(out[i]) == ("and", ["dx", "0"]) and low and low[0] == "and" and low[1][0] == "ax":
            out[i] = "\tdb\t81h,0E2h,0,0"
    return out


def long_negate(lines: list[str]) -> list[str]:
    """`-L`: Borland's `neg dx; neg ax; sbb dx,0`, Delphi's `not dx; neg ax; sbb dx,-1`."""
    out = list(lines)
    for i in range(len(out) - 2):
        if [parse(x) for x in out[i:i + 3]] == [("neg", ["dx"]), ("neg", ["ax"]), ("sbb", ["dx", "0"])]:
            out[i], out[i + 2] = "\tnot\tdx", "\tsbb\tdx,-1"
    return out


def long_abs(lines: list[str]) -> list[str]:
    """rtl.h's LONG_ABS(Value): Delphi's inline Abs of a LongInt in DX:AX."""
    out: list[str] = []
    for x in lines:
        q = parse(x)
        if q and q[0] == "call" and q[1][0].split()[-1] == "LONG_ABS":
            high, low = parse(out[-2]), parse(out[-1])
            if not (high and low and high[0] == low[0] == "push"):
                raise ValueError("LONG_ABS: operand pushes not found")
            del out[-2:]
            if (high[1][0], low[1][0]) == ("ax", "dx"):  # Borland's other pair
                if (swapped := low_word_in_ax(out)) is None:
                    raise ValueError("LONG_ABS: operand in AX:DX")
                out = swapped
            elif (high[1][0], low[1][0]) != ("dx", "ax"):
                out += [f"\tmov\tax,{low[1][0]}", f"\tmov\tdx,{high[1][0]}"]
            here = f"@abs@{next(UNCROSS_LABELS)}"
            out += ["\tor\tdx,dx", f"\tjns\t{here}", "\tnot\tdx", "\tneg\tax", "\tsbb\tdx,-1", f"{here}:"]
        else:
            out.append(x)
    return out


def long_negated(lines: list[str]) -> list[str]:
    """rtl.h's LONG_NEGATED(Value) on a Word: Delphi negates all 32 bits, where Borland drops the high half of a result
    stored in an Integer."""
    out: list[str] = []
    for x in lines:
        q = parse(x)
        if q and q[0] == "call" and q[1][0].split()[-1] == "LONG_NEGATED":
            if [parse(y) for y in out[-2:]] != [("push", ["0"]), ("push", ["ax"])]:
                raise ValueError("LONG_NEGATED: operand not a computed Word")
            out[-2:] = ["\txor\tdx,dx", "\tnot\tdx", "\tneg\tax", "\tsbb\tdx,-1"]
        else:
            out.append(x)
    return out


def double_memory_operands(lines: list[str]) -> list[str]:
    """Delphi loads an integer in memory straight onto the coprocessor's stack; Borland copies it to a temporary first."""
    out: list[str] = []
    for x in lines:
        out.append(x)
        q = [parse(y) for y in out[-5:]]
        if x == "\tfild\tdword ptr [bp-4]" and len(q) == 5 and all(q) and [y[0] for y in q] == ["mov"] * 4 + ["fild"] \
                and [y[1] for y in q[2:4]] == [["word ptr [bp-4]", "dx"], ["word ptr [bp-2]", "ax"]] and [y[1][0] for y in q[:2]] == ["ax", "dx"] \
                and (low := split_disp(q[1][1][1])) and split_disp(q[0][1][1]) == (low[0], low[1] + 2) and is_mem(q[1][1][1]):
            out[-5:] = [f"\tfild\td{q[1][1][1]}"]
        elif x == "\tfild\tword ptr [bp-4]" and len(q) > 2 and q[-3] and q[-2] == ("mov", ["word ptr [bp-4]", "ax"]) and q[-3][0] == "mov" \
                and q[-3][1][0] == "ax" and is_mem(q[-3][1][1]):
            out[-3:] = [f"\tfild\t{q[-3][1][1]}"]
    return out


def double_table_element(lines: list[str]) -> list[str]:
    """`Table[Row][Column]` where Row is `% N` in a Double's operand, or a rounded Double: Delphi scales Column and saves
    it before it computes Row."""
    out = list(lines)
    for i in range(8, len(out)):
        q = [parse(x) for x in out[i - 8:i + 1]]
        if not all(q) or [x[0] for x in q] != ["call", "shl", "les", "add", "mov", "shl", "add", "fild", "fmul"] or not q[0][1][0].endswith("F_LMOD@") \
                or q[3] != ("add", ["bx", "ax"]) or q[6] != q[3] or q[4][1][0] != "ax" or not q[4][1][1].startswith("word ptr [bp"):
            continue
        words, k = 4, i - 8  # back to the first push of the divisor
        while words and k and (r := parse(out[k - 1])) and r[0][0] != "j":
            k -= 1
            words += {"push": -1, "pop": 1, "call": 4}.get(r[0], 0)
            if r[0] == "call" and r[1][0].split()[-1] not in LONG_RIGHT_FIRST:
                break
        if not words:
            out[k:i - 1] = [*out[i - 4:i - 2], "\tpush\tax", *out[k:i - 4], "\tpop\tax", out[i - 2]]
    for i in range(7, len(out)):  # Row is a rounded Double
        q = [parse(x) for x in out[i - 7:i + 1]]
        if all(q) and [x[0] for x in q] == ["fld", "call", "imul", "les", "add", "mov", "shl", "add"] and q[1][1][0].endswith("F_FTOL@") \
                and q[4] == q[7] == ("add", ["bx", "ax"]) and q[5][1][0] == "ax" and q[5][1][1].startswith("word ptr [bp"):
            out[i - 7:i + 1] = [*out[i - 2:i], "\tpush\tax", *out[i - 7:i - 2], "\tpop\tax", out[i]]
    return out


def double_statements(lines: list[str], frame: int | None) -> list[str]:
    """Double expressions as Delphi compiles them: a wait after every stored variable, a divisor in memory loaded for
    System's division, and a comparison whose status word lies in the high half of the LongInt temporary loaded before."""
    out: list[str] = []
    temporary = 0
    for k, x in enumerate(lines):
        q, last = parse(x), parse(out[-1]) if out else None
        if last and last[0] == "fstp" and last[1][0].startswith("qword ptr [bp") and q != ("fwait", []):
            out.append("\tfwait\t")
        if m := re.fullmatch(r"\tfild\tdword ptr \[bp-(\d+)\]", x):
            temporary = int(m[1])
        if q == ("fdivr", []) and (at := next((j for j in reversed(range(len(out))) if out[j].startswith("\tfld\tdword ptr cs:")), None)) is not None:
            constant = parse(out.pop(at))[1][0]  # Borland loads a constant divisor before the dividend
            out += [f"\tfld\t{constant}", "\tcall\tfar ptr SYSDIVIDEBYDOUBLE"]
        elif q and q[0] == "fdiv" and len(q[1]) == 1:
            out += [f"\tfld\t{q[1][0]}", "\tcall\tfar ptr SYSDIVIDEBYDOUBLE"]
        elif q and q[0] == "fcomp" and last and last[0] == "fld" and "ptr cs:" in last[1][0] and re.match(r"\tj(n?e)\t", next(
                (y for y in lines[k + 1:] if y.startswith("\tj")), "")):
            out[-1:] = [f"\tfld\t{q[1][0]}", f"\tfcomp\t{last[1][0]}"]
        elif x == "\tfstsw\tword ptr [bp-4]" and temporary:
            out.append(f"\tfstsw\tword ptr [bp-{temporary - 2}]")
        elif x == "\tmov\tax,word ptr [bp-4]" and temporary and (parse(lines[k + 1]) or [""])[0] == "sahf":
            out.append(f"\tmov\tah,byte ptr [bp-{temporary - 3}]")
        else:
            out.append(x)
    if temporary and f"\tenter\t{(frame or 0) + 4},0" in out and not any(parse(x) and re.search(r"\[bp-[1-4]\]", x) for x in out):  # its own temporary is gone
        out = [re.sub(r"\[bp-(\d+)\]", lambda m: f"[bp-{int(m[1]) - 4}]", x) if parse(x) else x for x in out]
        out = [f"\tenter\t{int(parse(x)[1][0]) - 4},0" if (parse(x) or [""])[0] == "enter" else x for x in out]
    return out


def double_temporary(lines: list[str], frame: int | None) -> list[str]:
    """Integer operands of a Double expression pass through a LongInt temporary: Borland's lies above the locals, Delphi's
    below them, at the bottom of FRAME."""
    loads = {x for x in lines if re.fullmatch(r"\t(fild|fiadd|fisub|fisubr|fimul|fidiv|fidivr)\td?word ptr \[bp-4\]", x)}
    uses = [x for x in lines if parse(x) and re.search(r"\[bp-[24]\]", x)]
    at = next((k for k, x in enumerate(lines) if (q := parse(x)) and q[0] == "enter"), None)
    if not loads or frame is None or at is None or any(x not in loads and not re.fullmatch(r"\tmov\tword ptr \[bp-[24]\],\w+", x) for x in uses):
        return lines

    def moved(m: re.Match[str]) -> str:
        slot = int(m[1])
        return f"[bp-{slot - 4 if slot > 4 else frame - 4 + slot}]"
    size = int(parse(lines[at])[1][0])
    out = [re.sub(r"\[bp-(\d+)\]", moved, x) if parse(x) else x for x in lines]
    out[at] = f"\tenter\t{min(size, frame)},0"
    k = 0
    while k < len(out) - 2:  # a word already in memory needs no copy
        a, b, c = (parse(x) for x in out[k:k + 3])
        if a and b and c and a[0] == b[0] == "mov" and a[1][0] == b[1][1] == "ax" and is_mem(a[1][1]) and c == ("fild", [b[1][0]]) \
                and b[1][0] == f"word ptr [bp-{frame}]":
            out[k:k + 3] = [f"\tfild\t{a[1][1]}"]
        k += 1
    return out


def double_division(lines: list[str]) -> list[str]:
    """`A / I` on a Double and an integer: Delphi loads the divisor, then the dividend, and calls System's division."""
    out: list[str] = []
    for x in lines:
        q = parse(x)
        if q and q[0] == "fdivr" and out and (parse(out[-1]) or [""])[0] == "fild":
            out += [f"\tfld\t{q[1][0]}", "\tcall\tfar ptr SYSDOUBLEDIVIDE"]
        else:
            out.append(x)
    return out


def system_reals(lines: list[str]) -> list[str]:
    """System's routines for Real and Double take their operands in registers: a LongInt in DX:AX, Doubles on the
    coprocessor's stack. Delphi does not wait after storing an intermediate result."""
    out: list[str] = []
    for x in lines:
        q = parse(x)
        callee = q[1][0].split()[-1] if q and q[0] == "call" else ""
        if callee == "SYSLONGTOREAL":
            (_, (high,)), (_, (low,)) = parse(out[-2]), parse(out[-1])
            out[-2:] = [] if (high, low) == ("dx", "ax") else [f"\tmov\tax,{low}", f"\tmov\tdx,{high}"]
        elif callee == "SYSSIN":
            if not (parse(out[-3]) == ("sub", ["sp", "8"]) and out[-2].startswith("\tfstp\tqword") and parse(out[-1]) == ("fwait", [])):
                raise ValueError("SYSSIN: operand not on the coprocessor's stack")
            del out[-3:]
        elif q == ("fwait", []) and out[-1].startswith("\tfstp\ttbyte"):
            continue
        elif q == ("fdivr", []) and out[-1].startswith("\tfld\ttbyte"):
            x = "\tcall\tfar ptr SYSDOUBLEDIVIDE"
        out.append(x)
    return out


def pushed_double(lines: list[str]) -> list[str]:
    """A Double argument: Borland stores it at the slot's distance from BP, Delphi through BX = SP (`mov bx,sp` in its encoding)."""
    out: list[str] = []
    for x in lines:
        if out and parse(out[-1]) == ("sub", ["sp", "8"]) and re.fullmatch(r"\tfstp\tqword ptr \[bp-\d+\]", x):
            out += ["\tdb\t89h,0E3h", "\tfstp\tqword ptr ss:[bx]"]
        else:
            out.append(x)
    return out


def long_low_word(lines: list[str]) -> list[str]:
    """rtl.h's LONG_LOW_WORD(Value): Delphi masks both halves of a LongInt variable, where Borland drops the high one."""
    out: list[str] = []
    for x in lines:
        q = parse(x)
        if q and q[0] == "call" and q[1][0].split()[-1] == "LONG_LOW_WORD":
            high, low = parse(out[-2]), parse(out[-1])
            if not (high and low and high[0] == low[0] == "push" and is_mem(high[1][0]) and is_mem(low[1][0])):
                raise ValueError("LONG_LOW_WORD: operand not a variable")
            out[-2:] = [f"\tmov\tax,{low[1][0]}", f"\tmov\tdx,{high[1][0]}", "\tand\tax,0FFFFh", "\tdb\t81h,0E2h,0,0"]
        else:
            out.append(x)
    return out


def set_mask(lines: list[str]) -> list[str]:
    """`E in S` on a one-byte set: Borland shifts the mask, `mov al,1; shl al,cl`, Delphi rotates it."""
    out = list(lines)
    for i in range(1, len(out)):
        if parse(out[i]) == ("shl", ["al", "cl"]) and parse(out[i - 1]) == ("mov", ["al", "1"]):
            out[i] = "\trol\tal,cl"
    return out


def byte_index(lines: list[str]) -> list[str]:
    """`P^.Bytes[I]`: Borland's `les di, P; add di, I`, Delphi's `mov ax, I; les di, P; add di, ax`."""
    out = list(lines)
    for i in reversed(range(len(out) - 1)):
        a, b = parse(out[i]), parse(out[i + 1])
        if a and b and a[0] == "les" and a[1][0] == "di" and b[0] == "add" and b[1][0] == "di" \
                and re.fullmatch(r"word ptr (\[bp[+-]\d+\]|DGROUP:\w+)", b[1][1]) and dead(out, i + 2, {"ax"}):
            out[i:i + 2] = [f"\tmov\tax,{b[1][1]}", out[i], "\tadd\tdi,ax"]
        elif a and b and a[0] == "les" and a[1][0] == "di" and b[0] == "add" and b[1][0] == "di" and i + 2 < len(out) \
                and re.fullmatch(r"word ptr (\[bp[+-]\d+\]|DGROUP:\w+)", b[1][1]) and (c := parse(out[i + 2])) and c[0] == "mov" \
                and re.match(r"byte ptr es:\[di", c[1][0]) and c[1][1] == "al" and dead(out, i + 3, {"ax", "dx"}):
            out[i:i + 3] = ["\tmov\tdl,al", f"\tmov\tax,{b[1][1]}", out[i], "\tadd\tdi,ax", f"\tmov\t{c[1][0]},dl"]  # a call's result
    return out


def set_test(lines: list[str]) -> list[str]:
    """`S[_BX] & _AL` after SysSetMask, inside a larger expression: Borland loads the set's byte over the mask in AL
    (`mov al,S[bx]; and al,al; or al,al`); the mask is meant, and Delphi tests the byte in place."""
    out = list(lines)
    i = 0
    while i + 2 < len(out):
        q = parse(out[i])
        if q and q[0] == "mov" and q[1][0] == "al" and is_mem(q[1][1]) and parse(out[i + 1]) == ("and", ["al", "al"]) \
                and parse(out[i + 2]) == ("or", ["al", "al"]):
            out[i:i + 3] = [f"\ttest\t{q[1][1]},al"]
        i += 1
    return out


def bool_store(lines: list[str]) -> list[str]:
    """`V := A = B` in several arms: Borland jumps from each `0 or 1` conversion to one shared store of AL,
    Delphi stores in every arm. The store and the `jmp` behind it are copied over the jump to them."""
    out = list(lines)
    def converted(k: int) -> bool:
        """out[k] follows `inc ax; L:`, the end of a conversion"""
        return k > 1 and bool(LABEL.match(out[k - 1])) and parse(out[k - 2]) == ("inc", ["ax"])
    for i in range(len(out)):
        q = parse(out[i])
        if not (q and q[0] == "jmp" and converted(i)):
            continue
        k = label_index(out, q[1][0].split()[-1])
        if k is None or k < i or k + 2 >= len(out) or not converted(k) and not converted(k + 1):
            continue
        store, leave = parse(out[k + 1]), parse(out[k + 2])
        if store and store[0] == "mov" and store[1][1] == "al" and leave and leave[0] == "jmp":
            out[i] = f"{out[k + 1]}\n{out[k + 2]}"
    return "\n".join(out).split("\n")


def with_reload(lines: list[str]) -> list[str]:
    """ES:DI still holds a `with` temporary (a frame pointer stored only from ES:DI) up to the next label or call,
    across a conditional jump too: Delphi does not load it again."""
    stores = [q[1] for x in lines if (q := parse(x)) and q[0] == "mov"]
    temporaries = {to for to, *value in stores if value == ["di"]} - {to for to, *value in stores if value != ["di"]}
    out: list[str] = []
    held = None  # the frame slot ES:DI was loaded from or stored to
    for line in lines:
        q = parse(line)
        if q is None:
            held = None if LABEL.match(line) else held
        elif q[0] == "les" and q[1][0] == "di":
            slot = q[1][1].removeprefix("dword ptr ")
            if slot == held:
                continue
            held = slot if slot.startswith("[bp-") and f"word ptr {slot}" in temporaries else None
        elif q[0] == "mov" and q[1][1:] == ["es"] and out and (r := parse(out[-1])) and r[0] == "mov" and r[1][1] == "di" \
                and (m := re.fullmatch(r"word ptr (\[bp-\d+\])", r[1][0])) and r[1][0] in temporaries:
            held = m.group(1)
        elif q[0] in ("call", "ret", "retf", "jmp", "pop") or q[0] in IMPLICIT - {"cwd", "cbw", "idiv", "div", "mul"} \
                or q[1] and q[0] not in ("push", "cmp", "test") and q[1][0] in ("di", "es"):
            held = None
        out.append(line)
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


KEPT_ADDS: set[str] = set()  # `/* ADD NEGATIVE n */` on the routine being rewritten: `add r,-n` stays


def delphi_arith(lines: list[str]) -> list[str]:
    """`add r, -k` -> `sub r, k`; Integer `div 2` as `cwd; sub ax, dx; sar ax, 1` -> `cwd; mov cx, 2; idiv cx`
    (Delphi divides with idiv) where CX is dead."""
    out = list(lines)
    i = 0
    while i < len(out):
        a = parse(out[i])
        if a and a[0] == "add" and len(a[1]) == 2 and re.fullmatch(r"-\d+", a[1][1]) and a[1][1][1:] not in KEPT_ADDS:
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


def frame_array_index(lines: list[str]) -> list[str]:
    """`A[I]` on an array in the frame: Borland forms the address, `lea ax,[bp-n]; add di,ax; ss:[di]`; Delphi `[bp+di-n]`,
    for both halves of a LongInt too."""
    out = list(lines)
    for i in range(len(out) - 2):
        lea = parse(out[i])
        m = re.fullmatch(r"word ptr \[bp-(\d+)\]", lea[1][1]) if lea and lea[0] == "lea" and lea[1][0] in ("ax", "cx", "dx") else None
        if not m:
            continue
        base, k = lea[1][0], i + 1
        while k < len(out) and (q := parse(out[k])) and q[0] in ("mov", "shl") and q[1][0] == "di" and base not in regs_in(q[1][1]):
            k += 1  # the index, loaded between the two
        end = k + 1
        while end < len(out) and ("ss:[di" in out[end] or end > k + 1 and re.match(r"\tj[gl]\t", out[end]) and "ss:[di" in out[end + 1] + out[end + 2] or end == k + 1 and parse(out[end]) == ("xor", ["ax", "ax"])
                                  or end < k + 3 and re.fullmatch(r"\tmov\t[ad]x,word ptr \[bp-\d+\]", out[end])):
            end += 1
        if k < len(out) and parse(out[k]) == ("add", ["di", base]) and (later := _value_first(out, i, k, int(m.group(1)))):
            return frame_array_index(later)
        if k >= len(out) or parse(out[k]) != ("add", ["di", base]) or not any("ss:[di" in x for x in out[k + 1:end]) or not dead(out, end, {"di"}) \
                or not dead(out, k + 1, {base}):
            continue
        n = int(m.group(1))
        if parse(out[k + 1]) and re.fullmatch(r"\tmov\tword ptr ss:\[di(\+\d+)?\],0", out[k + 1]) and end == k + 2 and dead(out, end, {"ax"}):
            out[k + 1:k + 2] = ["\txor\tax,ax", out[k + 1][:-1] + "ax"]
            end += 1
        out[k:end] = [re.sub(r"ss:\[di(?:\+(\d+))?\]", lambda g: f"[bp+di-{n - int(g[1] or 0)}]", x) for x in out[k + 1:end]]
        del out[i]
        return frame_array_index(out)
    return out


def _value_first(out: list[str], lea: int, add: int, depth: int) -> list[str] | None:
    """`A[I] := X` or `V + A[I]` on Words, A at [bp-depth], its address formed at lines lea and add: Delphi has X or V in
    AX before the index."""
    first = lea
    while first > 0 and (q := parse(out[first - 1])) and q[0] in ("mov", "shl", "add", "inc", "dec") and q[1][0] == "di":
        first -= 1
        if q[0] == "mov":
            break
    use = next((e for e in range(add + 1, len(out)) if re.search(r"\bdi\b", out[e]) or not (q := parse(out[e]))
                or q[0] in ("call", "push", "pop", "les") or q[0].startswith("j")), len(out))
    if use == len(out) or use == add + 1 or not re.fullmatch(r"\tmov\tdi,word ptr \[bp-\d+\]", out[first]) \
            or not re.fullmatch(r"\t(mov\tword ptr ss:\[di(\+\d+)?\],ax|(add|sub)\tax,word ptr ss:\[di(\+\d+)?\])", out[use]) \
            or not dead(out, use + 1, {"di"}):
        return None
    element = re.sub(r"ss:\[di(?:\+(\d+))?\]", lambda g: f"[bp+di-{depth - int(g[1] or 0)}]", out[use])
    return [*out[:first], *out[add + 1:use], *out[first:lea], *out[lea + 1:add], element, *out[use + 1:]]


def remainder_row(lines: list[str]) -> list[str]:
    """`T[X mod N]`: Borland scales the remainder in DX, Delphi in AX after `xchg dx,ax`. Its divisor is loaded last."""
    out = list(lines)
    for i in range(len(out) - 3):
        q = [parse(x) for x in out[i:i + 4]]
        if all(q) and q[0][0] == "mov" and q[0][1][0] == "cx" and re.fullmatch(r"\d+", q[0][1][1]) and q[1][0] == "mov" and q[1][1][0] == "ax" \
                and "cx" not in regs_in(q[1][1][1]) and q[2] in (("xor", ["dx", "dx"]), ("cwd", [])) and q[3][0] in ("div", "idiv"):
            out[i:i + 3] = [out[i + 1], out[i + 2], out[i]]
    for i in range(len(out) - 2):  # Delphi's divisor is always in CX
        q = [parse(x) for x in out[i:i + 3]]
        if all(q) and q[0][0] == "mov" and q[0][1][0] in ("bx", "di") and re.fullmatch(r"\d+", q[0][1][1]) \
                and q[1] in (("xor", ["dx", "dx"]), ("cwd", [])) and q[2][0] in ("div", "idiv") and q[2][1] == [q[0][1][0]] \
                and "sub\tax,cx" in out[i - 1] and dead(out, i + 3, {"cx", q[0][1][0]}):
            out[i:i + 3] = [out[i + 1], f"\tmov\tcx,{q[0][1][1]}", f"\t{q[2][0]}\tcx"]
    for i in range(1, len(out) - 2):
        q = [parse(x) for x in out[i - 1:i + 4]]
        if not all(q[:3]) or q[0][0] not in ("div", "idiv"):
            continue
        if len(q) == 5 and all(q) and q[1][0] == "imul" and q[1][1][0] == "dx" and q[1][1][1].startswith("dx,") and q[2][0] == "add" \
                and q[2][1][0] == "dx" and q[2][1][1].startswith("offset ") and q[3:] == [("push", ["ds"]), ("push", ["dx"])] \
                and dead(out, i + 4, {"ax", "dx", "di"}):  # passed by address
            out[i:i + 4] = ["\txchg\tdx,ax", f"\timul\tdi,ax,{q[1][1][1][3:]}", f"\tadd\tdi,{q[2][1][1]}", "\tpush\tds", "\tpush\tdi"]
            continue
        m = re.fullmatch(r"dx,(\d+)", q[1][1][1]) if q[1][0] == "imul" and q[1][1][0] == "dx" and len(q[1][1]) == 2 else None
        if m and q[2][0] == "mov" and q[2][1][1] == "dx" and q[2][1][0] in ("bx", "di") and dead(out, i + 2, {"ax", "dx"}):
            out[i:i + 2] = ["\txchg\tdx,ax", f"\timul\t{q[2][1][0]},ax,{m.group(1)}"]
        elif q[1][0] == "shl" and q[1][1][0] == "dx" and q[2] in (("add", ["bx", "dx"]), ("add", ["di", "dx"])) and dead(out, i + 2, {"ax", "dx"}):
            out[i:i + 2] = ["\txchg\tdx,ax", f"\tshl\tax,{q[1][1][1]}", f"\tadd\t{q[2][1][0]},ax"]
        elif len(q) == 5 and all(q) and q[1][0] == "shl" and q[1][1][0] == "dx" and q[2][0] == "les" and q[3] == ("add", [q[2][1][0], "dx"]) \
                and dead(out, i + 3, {"ax", "dx"}):
            held = next((r for y in reversed(out[:i]) if (r := parse(y)) is None and LABEL.match(y) or r and (
                r[0] in ("les", "call") or r[1] and {"di", "es"} & regs_in(r[1][0]) and not is_mem(r[1][0]))), None)
            out[i:i + 3] = ["\txchg\tdx,ax", f"\tshl\tax,{q[1][1][1]}", *([] if held == q[2] else [out[i + 1]]), f"\tadd\t{q[2][1][0]},ax"]
    return out


def indexed_field_arg(lines: list[str]) -> list[str]:
    """`P^.Rows^[Index]` of power-of-two rows passed by address: Borland adds the scaled index to the pointer's low word,
    Delphi scales it first and forms the address in ES:DI."""
    out = list(lines)
    for i in range(len(out) - 7):
        q = [parse(x) for x in out[i:i + 8]]
        held = bool(q[0]) and q[0][0] == "mov"  # ES:DI points to P^ already
        if held:
            q = [("les", ["di", ""]), *q[:7]]
        if not all(q) or [x[0] for x in q] != ["les", "mov", "mov", "shl", "add", "sub", "push", "push"]:
            continue
        m = re.fullmatch(r"word ptr es:\[di\+(\d+)\]", q[1][1][1]) if q[0][1][0] == "di" and q[1][1][0] == "ax" else None
        if m and q[2][1][0] == q[3][1][0] == "dx" and q[4][1] == ["ax", "dx"] and q[5][1][0] == "ax" and re.fullmatch(r"\d+", q[5][1][1]) \
                and q[6][1] == [f"word ptr es:[di+{int(m.group(1)) + 2}]"] and q[7][1] == ["ax"] and dead(out, i + 8 - held, {"ax", "dx", "di", "es"}):
            k = -int(q[5][1][1]) & 0xFFFF
            out[i:i + 8 - held] = [f"\tmov\tax,{q[2][1][1]}", f"\tshl\tax,{q[3][1][1]}", *([] if held else [out[i]]), f"\tles\tdi,dword ptr es:[di+{m.group(1)}]", "\tadd\tdi,ax",
                            f"\tdb\t81h,0C7h,{k & 0xFF},{k >> 8}", "\tpush\tes", "\tpush\tdi"]
            return indexed_field_arg(out)
    return out


def divisor_in_cx(lines: list[str]) -> list[str]:
    """Delphi divides by a constant through CX."""
    out = list(lines)
    for i in range(len(out) - 2):
        a, b, c = (parse(x) for x in out[i:i + 3])
        if a and b and c and a[0] == "mov" and a[1][0] in ("bx", "si", "di") and re.fullmatch(r"-?\d+", a[1][1]) \
                and b[0] == "cwd" and c == ("idiv", [a[1][0]]) and dead(out, i + 3, {"cx", a[1][0]}):
            out[i], out[i + 2] = f"\tmov\tcx,{a[1][1]}", "\tidiv\tcx"
    return out


def divide_order(lines: list[str]) -> list[str]:
    """`mov cx, imm; cwd` -> `cwd; mov cx, imm`; after `idiv`, take the remainder through `xchg dx, ax`."""
    out = divisor_in_cx(lines)
    for i in range(len(out) - 1):
        a, b = parse(out[i]), parse(out[i + 1])
        if a and b and a[0] == "mov" and a[1][0] == "cx" and re.fullmatch(r"-?\d+", a[1][1]) and b[0] == "cwd":
            out[i], out[i + 1] = out[i + 1], out[i]
    for i in reversed(range(len(out) - 1)):
        a, b = parse(out[i]), parse(out[i + 1])
        if a and b and a[0] in ("idiv", "div") and b[0] == "mov" and b[1][1:] in (["dl"], ["dx"]) and is_mem(b[1][0]):
            trial = out[:i + 1] + ["\txchg\tdx,ax", f"\tmov\t{b[1][0]},{'al' if b[1][1] == 'dl' else 'ax'}"] + out[i + 2:]
            if dead(trial, i + 3, {"al", "ah", "dl", "dh"}):
                out = trial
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


def _compared_al(out: list[str]) -> bool:
    """The last instruction written compares AL."""
    q = parse(out[-1]) if out else None
    return bool(q) and (q[0] == "cmp" and q[1][0] == "al" or q == ("or", ["al", "al"]))


def reload_pass(lines: list[str], frame_only: bool = False) -> list[str]:
    """Drop a load whose value is still in the register; `frame_only` limits that to `[bp+n]` loads."""
    known: dict[str, tuple[str, str]] = {}  # reg -> (mnemonic, source operand)
    out: list[str] = []
    refs: dict[str, int] = {}  # label -> number of jumps naming it
    # a far pointer local tested for nil is a variable, not a `with` temporary: Delphi loads it at each use
    variables = {f"d{q[1][1]}" for x, y in zip(lines, lines[1:]) if (q := parse(x)) and q[0] == "mov" and q[1][0] == "ax"
                 and (m := re.fullmatch(r"word ptr \[bp-(\d+)\]", q[1][1]))
                 and parse(y) == ("or", ["ax", f"word ptr [bp-{int(m.group(1)) - 2}]"])}
    for x, y, z in zip(lines, lines[1:], lines[4:]):  # so is one that steps along its list
        if (m := re.fullmatch(r"\tles\t\w+,(dword ptr \[bp-\d+\])", x)) and "ptr es:[" in y and re.fullmatch(rf"\tmov\t{re.escape(m[1][1:])},[ad]x", z):
            variables.add(m[1])
    for line in lines:
        q = parse(line)
        if q and q[0].startswith("j") and q[1]:
            refs[q[1][0].split()[-1]] = refs.get(q[1][0].split()[-1], 0) + 1
    seen: dict[str, list[dict[str, tuple[str, str]]]] = {}  # label -> known at each earlier jump to it
    falls = True  # control reaches the current line from the one before
    since_jump = 99  # instructions since the last jump
    case_arms: dict[str, dict[str, tuple[str, str]]] = {}  # label -> known at a `je` that tests AL/AX
    prev = None
    prev_load = None
    tested = False  # a `je` on AL led off to an empty `case` arm, and no label has come since
    for line in lines:
        p = parse(line)
        if p and p[0] == "je" and prev in (("or", ["ax", "ax"]), ("or", ["al", "al"])) or \
                (p and p[0] == "je" and prev and prev[0] == "cmp" and prev[1][0] in ("al", "ax")):
            case_arms[p[1][0].split()[-1]] = {r: v for r, v in known.items() if v[0] == "les"}
        if p:
            prev = p
        m = LABEL.match(line)
        leaves_empty = tested and p and p[0] == "jne" and _compared_al(out)
        tested = not m and (tested or bool(p) and p[0] == "je" and _compared_al(out))
        if m and falls and not refs.get(m.group(1), 0) and not m.group(1).startswith("@storetail@"):
            out.append(line)  # no jump comes here
            continue
        if m:
            arrivals = seen.get(m.group(1), [])
            if falls and refs.get(m.group(1), 0) == 1 and len(arrivals) == 1 and since_jump == 1:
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
                if leaves_empty:
                    known.clear()  # the second `case` arm: Delphi reloads, as after the first arm's own code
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
            if known.get(ops[0]) == (mnem, ops[1]) and not (TYPECASTS and mnem == "les") and not (frame_only and "[bp+" not in ops[1]) and ops[1] not in variables:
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
        if mnem == "mov" and ops[1] == "ax" and re.fullmatch(r"word ptr \[bp-\d+\]", dest) and prev_load == ("mov", ["ax", known.get("ax", ("", ""))[1]]):
            known.pop("ax", None)  # `B := A` ends a statement: Delphi loads A again in the next
        q = parse(out[-1]) if out else None
        if mnem == "mov" and q and q[0] == "mov" and {ops[1], q[1][1]} == {"ax", "dx"} and is_mem(dest) \
                and (a := split_disp(dest)) and (b := split_disp(q[1][0])) and a[0] == b[0] and abs(a[1] - b[1]) == 2 \
                and (x := known.get("ax")) and (y := known.get("dx")) and (a := split_disp(x[1])) and (b := split_disp(y[1])) \
                and a[0] == b[0] and abs(a[1] - b[1]) == 2:
            known.pop("ax"), known.pop("dx")  # the same for a pointer or LongInt
        prev_load = p
        out.append(line)
    return _collapse_es_alias(out)


def typecast_reload(lines: list[str]) -> list[str]:
    """Under `/* TYPECASTS */` two fields of one object pushed in turn: Delphi follows the pointers again for the second."""
    out: list[str] = []
    for x in lines:
        now, last = parse(x), parse(out[-1]) if out else None
        if TYPECASTS and now and last and now[0] == last[0] == "push" and (a := split_disp(now[1][0])) and (b := split_disp(last[1][0])) \
                and a[0] == b[0] and "es:[di" in a[0] and a[1] != b[1] - 2:
            chain = len(out) - 1
            while chain and parse(out[chain - 1])[0] == "les":
                chain -= 1
            out += out[chain:-1]
        out.append(x)
    return out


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
            mixed = (re.fullmatch(r"-?\d+", other_a) is None) != (re.fullmatch(r"-?\d+", other_b) is None) \
                or re.fullmatch(r"[1-9]\d{,3}", other_a) is not None and other_b in (other_a, "0")  # so are equal counts, or N and 0
            if ma and mb and ma[0] == mb[0] and ma[1] == mb[1] + 2 and is_mem(b[1][side]) \
                    and not is_mem(other_a) and not is_mem(other_b) and independent and not byte and not mixed \
                    and not (side == 1 and (c := parse(out[i + 2]) if i + 2 < len(out) else None)
                             and c[0] in ("inc", "dec", "imul") and c[1][0] == other_b):  # two Word parameters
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


def _held_index(lines: list[str], start: int) -> bool:
    """BX keeps a value: a column's offset added to a row's address in DI, or a term of a sum."""
    for x in lines[start:]:
        if (q := parse(x)) and "bx" in regs_in(" ".join(q[1])):
            return q[1][1:] == ["bx"]
    return False


def index_order(lines: list[str]) -> list[str]:
    out = list(lines)
    for i in range(len(out) - 1):
        a, b = parse(out[i]), parse(out[i + 1])
        if a and b and a[0] == "shl" and a[1][0] == "ax" and b and b[0] == "mov" and b[1][1] == "ax" \
                and b[1][0] in ("bx", "di") and dead(out, i + 2, {"ax"}) \
                and not (b[1][0] == "bx" and _held_index(out, i + 2)):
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
                and j[1][0].split()[-1] == la.group(1) and zero == ("xor", ["ax", "ax"]) and i + 5 < len(out) \
                and not (i > 1 and re.search(r"\bLONG_(GREATER|AT_LEAST)$", out[i - 2])):
            lb = LABEL.match(out[i + 5])
            target = skip[1][0].split()[-1]
            others = [x for k, x in enumerate(out) if k not in (i, i + 2) and parse(x)
                      and re.search(rf"(?<![\w@])({re.escape(la.group(1))}|{re.escape(target)})(?![\w@])", x)]
            if lb and lb.group(1) == target and not others and (dead(out, i + 6, {"ah"})
                    or i + 6 < len(out) and parse(out[i + 6]) == ("push", ["ax"])):  # a Boolean argument is a byte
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
        if len(q) < 5:
            break
        x = parse(out[i + 5]) if i + 5 < len(out) else None  # the first field's value may be loaded before the pointer
        value = q[4] if q[4] and q[4][0] == "mov" and len(q[4][1]) == 2 and q[4][1][0] == "ax" and "es:" not in q[4][1][1] and x and x[0] == "les" else None
        if value:
            q[4] = x
        if not all(q) or [x[0] for x in q] != ["mov", "mov", "mov", "mov", "les"]:
            continue
        g, lhs = q[0][1][1], q[2][1][0]
        if q[0][1][0] == "ax" and q[1][1] == ["dx", re.sub(r"(\w+)$", r"\1+2", g)] \
                and q[2][1][1] == "ax" and q[3][1] == [re.sub(r"\[bp-(\d+)\]", lambda m: f"[bp-{int(m.group(1)) - 2}]", lhs), "dx"] \
                and re.fullmatch(r"word ptr \[bp-\d+\]", lhs) and q[4][1][1] == lhs.replace("word ptr", "dword ptr") \
                and dead(out, i + 5, {"dx"} if value else {"ax", "dx"}):
            r = q[4][1][0]
            out[i:i + 5 + bool(value)] = [f"\tles\t{r},{g.replace('word ptr', 'dword ptr')}", f"\tmov\t{lhs},{r}",
                                          f"\tmov\t{q[3][1][0]},es"] + ([out[i + 4]] if value else [])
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
    # `with Table[i]^ do`: `mov ax, Table[r]; mov dx, Table[r+2]; mov L, ax; mov L+2, dx` -> through `les di, Table[r]`
    pointers = {q[1][1] for x in out if (q := parse(x)) and q[0] == "les"}
    for i in range(len(out) - 3):
        q = [parse(x) for x in out[i:i + 4]]
        if not all(q) or [x[0] for x in q] != ["mov"] * 4 or not all(len(x[1]) == 2 for x in q):
            continue
        g, lhs = split_disp(q[0][1][1]), q[2][1][0]
        if g and re.search(r"DGROUP:\w+\[(bx|si|di)", q[0][1][1]) and split_disp(q[1][1][1]) == (g[0], g[1] + 2) \
                and [q[0][1][0], q[1][1][0], q[2][1][1], q[3][1][1]] == ["ax", "dx", "ax", "dx"] and re.fullmatch(r"word ptr \[bp-\d+\]", lhs) \
                and f"d{lhs}" in pointers and dead(out, i + 4, {"ax", "dx"}):
            r = "bx" if "[bx" in q[0][1][1] else "di"
            out[i:i + 4] = [f"\tles\t{r},d{q[0][1][1]}", f"\tmov\t{lhs},{r}", f"\tmov\t{q[3][1][0]},es"]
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
    # the same with a word: `les di, P; les di, es:[di+k]; mov ax, [bp+n]; mov es:[di], ax`
    for i in range(len(out) - 3):
        q = [parse(x) for x in out[i:i + 4]]
        if all(q) and [x[0] for x in q] == ["les", "les", "mov", "mov"] and q[1][1][1].startswith(f"dword ptr es:[{q[1][1][0]}") \
                and q[2][1][0] == "ax" and re.match(r"word ptr (?:DGROUP:|\[bp)", q[2][1][1]) \
                and q[3][1][0].startswith(f"word ptr es:[{q[1][1][0]}") and q[3][1][1:] == ["ax"]:
            out[i:i + 3] = [out[i + 2]] + out[i:i + 2]
    # `les r, [bp-n]; mov ax, G; mov dx, G+2; mov es:[r+k], ax; mov es:[r+k+2], dx` (G a global or frame slot): the value first
    for i in range(len(out) - 4):
        q = [parse(x) for x in out[i:i + 5]]
        r = q[0][1][0] if q[0] and q[0][1] else ""
        if all(q) and q[0][0] == "les" and r in ("bx", "di") and re.fullmatch(r"dword ptr (?:\[bp-\d+\]|DGROUP:.*)", q[0][1][1]) \
                and [x[0] for x in q[1:]] == ["mov"] * 4 and [q[1][1][0], q[2][1][0]] == ["ax", "dx"] \
                and all(re.match(r"word ptr (?:DGROUP:|\[bp[+-])", x[1][1]) for x in q[1:3]) \
                and not (i and "[bp+" in q[1][1][1] and re.match(r"\tmov\tword ptr \[bp-", out[i - 1])) \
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
        if LABEL.match(line) or (q and q[0] in ({"call", "ret", "retf"} | IMPLICIT) - {"cwd", "cbw", "mul", "imul", "div", "idiv"}):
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
        m = re.match(r"\s*call\s+(?:(?:far|near) ptr\s+)?(\w+)", line)
        if m:
            return m.group(1).upper()[:IDENT]
    return ""


def _pushed_kinds(lines: list[str], start: int) -> list[str]:
    """What the two words pushed right before start are to the callee that pops them, calls in later arguments skipped."""
    depth = 0  # words pushed since
    for line in lines[start:]:
        q = parse(line)
        if not q:
            continue
        if q[0] == "push":
            depth += q[1] != ["cs"]
        elif q[0] == "call":
            callee = q[1][0].split()[-1].upper()[:IDENT]
            kinds = [] if re.fullmatch(r"[NF]_LX\w+@", callee) else CALLEE_PUSHES.get(callee)  # Borland's LongInt multiply takes registers
            if kinds is None:
                return []
            if len(kinds) > depth:
                return kinds[len(kinds) - depth - 2:len(kinds) - depth] if len(kinds) >= depth + 2 else []
            depth -= len(kinds)
    return []


def _named_value(lines: list[str], start: int) -> bool:
    """The far pointer pushed right before start goes to a parameter `/* REF ARGS n */` leaves out, or to
    a TObject one of a routine so tagged: a value."""
    callee = _next_callee(lines, start)
    kinds, refs = CALLEE_PUSHES.get(callee, []), REF_CALLEES.get(callee, {0})
    later = 0
    for line in lines[start:]:
        q = parse(line)
        if q and q[0] == "call":
            break
        later += bool(q) and q[0] == "push" and q[1] != ["cs"]  # a far return address is no argument
    at = len(kinds) - later - 2
    return at >= 0 and 0 not in refs and (kinds[at] == "L" or kinds[at] == "P" and kinds[:at + 1].count("P") not in refs)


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
        if q and q[0] in ("lea", "mov") and q[1][0] == "di" and not ({"es", "di"} - free) & regs_in(q[1][1]):
            free |= {"di"}
            continue
        if q and (({"es", "di"} - free) & regs_in(" ".join(q[1]))):
            return False
    return False


def pointer_slots(source: str) -> dict[str, set[int]]:
    """{FUNCTION: frame offsets [bp+N] of its far pointer parameters}, from the C prototypes.

    Pascal convention: arguments are pushed left to right, so the last one sits
    just above the return address (bp+6 far, bp+4 near). A far pointer or long
    takes 4 bytes, anything else 2. A TObject the body names as REFERENCE(Name) (types.h) is a pointer.
    """
    out: dict[str, set[int]] = {}
    for m in re.finditer(r"^\w+\s+(?:far\s*\*\s*)?(far|near)\s+pascal\s+(\w+)\s*\(([^)]*)\)", source, re.M):
        dist, name, params = m.groups()
        cast = set(re.findall(r"\bREFERENCE\((\w+)\)", source[m.end():source.find("\n}", m.end())])) \
            if source[m.end():].lstrip().startswith("{") else set()
        offset = 6 if dist == "far" else 4
        slots: set[int] = set()
        for param in reversed([x.strip() for x in params.split(",") if x.strip() not in ("", "void")]):
            if "far *" in param or "far*" in param or param.split()[-1] in cast:
                slots.add(offset)
                offset += 4
            else:
                offset += 4 if re.match(r"(unsigned\s+)?long\b", param) else 2
        out[name.upper()[:IDENT]] = slots
    return out


FIELD_SIZES = {"Byte": 1, "ShortInt": 1, "char": 1, "Word": 2, "int": 2, "long": 4, "TObject": 4, "TPoint": 4, "TSearchRec": 44, "TFile": 128, "TText": 256}


def local_pointer_slots(source: str) -> dict[str, set[int]]:
    """{FUNCTION: frame offsets [bp-N] of far pointer fields in its `struct { ... } L;` frame layout}.

    Only definitions with `/* FRAME n */` whose body opens with that struct: the struct
    fills the frame from [bp-n] upward, first field lowest.
    """
    out: dict[str, set[int]] = {}
    for frame, name, fields in re.findall(
            r"/\* FRAME (\d+) \*/\s*\n(?:/\* [A-Z ]+ \*/\s*\n)*\w+\s+(?:far\s*\*\s*)?(?:far\s+|near\s+)?pascal\s+(\w+)\s*\([^)]*\)\s*\n\{\s*struct\s*\{([^}]*)\}\s*L;",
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
                and (s := re.fullmatch(r"word ptr \[bp-(\d+)\]", w[0][1][1])) \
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
ENCLOSED_CALLEES: set[str] = set()  # nested routines, whose last parameter is `Enclosing`
CALLEE_PUSHES: dict[str, list[str]] = {}  # NAME -> its argument pushes in order: "P"/"p" far pointer halves


def callee_pushes(source: str) -> dict[str, list[str]]:
    """{NAME: push kinds in push order} from every pascal prototype or definition in the C source.

    Pascal pushes arguments left to right, a 4-byte one high word first:
    a far pointer gives "P", "p", a long or a TObject "L", "l", anything else "w".
    """
    out: dict[str, list[str]] = {}
    for name, params in re.findall(r"\bpascal\s+(\w+)\s*\(([^)]*)\)", source):
        kinds: list[str] = []
        for param in (x.strip() for x in params.split(",")):
            if param in ("", "void"):
                continue
            if re.search(r"\bfar\s*\*", param):
                kinds += ["P", "p"]
            elif re.match(r"(?:(?:unsigned\s+)?long|TObject)\b", param):
                kinds += ["L", "l"]
            else:
                kinds.append("w")
        out[name.upper()[:IDENT]] = kinds
    return out


def embedded_param_call(lines: list[str]) -> list[str]:
    """The same call on an object embedded at offset K in the one a pointer parameter or global P names: Borland reloads P
    for the VMT (`les di, P; add di, K; push es; push di; les di, P; mov di, es:[di+K+9]`), Delphi keeps ES:DI."""
    out = list(lines)
    i = 0
    while i < len(out) - 5:
        w = [parse(x) for x in out[i:i + 6]]
        if all(w) and w[0][0] == "les" and w[0][1][0] == "di" and w[1][0] == "add" and w[1][1][0] == "di" \
                and re.fullmatch(r"\d+", w[1][1][1]) and w[2] == ("push", ["es"]) and w[3] == ("push", ["di"]) \
                and w[4] == w[0] and w[5] == ("mov", ["di", f"word ptr es:[di+{int(w[1][1][1]) + 9}]"]):
            out[i + 4:i + 6] = ["\tmov\tdi,word ptr es:[di+9]"]
        elif all(w[:5]) and w[0][0] == "mov" and w[0][1][0] == "ax" and (p := re.fullmatch(r"word ptr \[bp\+(\d+)\]", w[0][1][1])) \
                and w[1][0] == "add" and w[1][1][0] == "ax" and re.fullmatch(r"\d+", w[1][1][1]) \
                and w[2] == ("push", [f"word ptr [bp+{int(p[1]) + 2}]"]) and w[3] == ("push", ["ax"]) \
                and w[4] == ("mov", ["di", f"word ptr es:[di+{int(w[1][1][1]) + 9}]"]) and dead(out, i + 5, {"ax"}):
            out[i:i + 5] = [f"\tadd\tdi,{w[1][1][1]}", "\tpush\tes", "\tpush\tdi", "\tmov\tdi,word ptr es:[di+9]"]  # DI holds P
        i += 1
    return out


def local_reference(lines: list[str]) -> list[str]:
    """A frame string passed by reference before a field of a parameter's object (`push ss; lea ax, T; push ax;
    mov ax, P; add ax, K; push P+2; push ax`): Delphi forms T's offset in the index register, so P is loaded again."""
    out = list(lines)
    for i in range(len(out) - 6):
        q = [parse(x) for x in out[i:i + 7]]
        if all(q) and [x[0] for x in q[3:]] == ["mov", "add", "push", "push"] and q[4][1][0] == "ax" and q[6][1] == ["ax"] \
                and q[3][1][0] == "ax" and q[3][1][1].startswith("word ptr [bp+") and q[0] == ("push", ["ss"]) and q[1] and q[1][0] == "lea" and q[1][1][0] == "ax" and q[2] == ("push", ["ax"]) \
                and dead(out, i + 3, {"ax"}) and dead(out, i, {"bx"}):
            out[i:i + 3] = [f"\tlea\tbx,{q[1][1][1]}", "\tpush\tss", "\tpush\tbx"]
    return out


def spilled_element(lines: list[str]) -> list[str]:
    """`P^.Table^[P^.Index]` passed by reference: Borland loads the table's address first and saves P around the index;
    Delphi scales the index in AX, then follows the pointers in ES:BX."""
    out = list(lines)
    i = 0
    while i < len(out) - 11:
        w = [parse(x) for x in out[i:i + 12]]
        if all(w) and [x[0] for x in w] == ["mov", "push", "push", "les", "mov", "shl", "add", "add", "pop", "pop", "push", "push"] \
                and w[0][1][0] == "ax" and (table := re.fullmatch(r"word ptr es:\[bx\+(\d+)\]", w[0][1][1])) \
                and w[1][1] == ["bx"] and w[2][1] == ["es"] and w[4][1][0] == w[5][1][0] == "dx" and w[6][1] == ["ax", "dx"] \
                and w[7][1][0] == "ax" and w[10][1] == [f"word ptr es:[bx+{int(table[1]) + 2}]"] and w[11][1] == ["ax"] \
                and parse(out[i - 1]) == w[3] and dead(out, i + 12, {"ax", "bx", "dx"}):
            out[i - 1:i + 12] = [out[i + 3], f"\tmov\tax,{w[4][1][1]}", f"\tshl\tax,{w[5][1][1]}",
                                 f"\tles\tbx,dword ptr es:[bx+{table[1]}]", "\tadd\tbx,ax", f"\tadd\tbx,{int(w[7][1][1]) & 0xFFFF}",
                                 "\tpush\tes", "\tpush\tbx"]
        i += 1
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
        if pushes and pushes[-1] == c - 1 and parse(out[c - 1])[1] == ["cs"]:
            pushes.pop()  # a far return address is no argument
        pushes = pushes[-len(kinds):] if kinds else []
        for n, kind in enumerate(kinds[-len(pushes):] if pushes else []):
            if kind != "P" or n + 1 >= len(pushes) or pushes[n + 1] != pushes[n] + 1:
                continue
            # which of the callee's pointer parameters this is, from 1
            by_ref = REF_CALLEES.get(callee, set()) & {0, kinds[:len(kinds) - len(pushes) + n + 1].count("P")}
            if callee in REF_CALLEES and not by_ref:
                continue  # `/* REF ARGS n */` says this one is a value
            hi, lo = parse(out[pushes[n]]), parse(out[pushes[n] + 1])
            seg = "ss" if "ss:" in lo[1][0] else "es"  # SS: a field of the enclosing routine's frame
            mh = re.fullmatch(rf"word ptr {seg}:\[di(?:\+(\d+))?\]", hi[1][0])
            ml = re.fullmatch(rf"word ptr {seg}:\[di(?:\+(\d+))?\]", lo[1][0])
            disp = int(ml.group(1) or 0) if ml else 0
            fh = re.fullmatch(r"word ptr \[bp-(\d+)\]", hi[1][0])
            fl = re.fullmatch(r"word ptr \[bp-(\d+)\]", lo[1][0])
            if by_ref and fh and fl and int(fh.group(1)) == int(fl.group(1)) - 2 and dead(out, pushes[n] + 2, {"es", "di"}):
                at = pushes[n]  # the address of a far pointer local's target (a `var` or string argument)
                out[at:at + 2] = [f"\tles\tdi,dword ptr [bp-{fl.group(1)}]", "\tpush\tes", "\tpush\tdi"]
                return far_field_args(out)
            gh = re.fullmatch(r"word ptr DGROUP:([\w@]+?)(?:\+(\d+))?", hi[1][0])
            gl = re.fullmatch(r"word ptr DGROUP:([\w@]+?)(?:\+(\d+))?", lo[1][0])
            if by_ref and gh and gl and gh.group(1) == gl.group(1) \
                    and int(gh.group(2) or 0) == int(gl.group(2) or 0) + 2 and dead(out, pushes[n] + 2, {"es", "di"}):
                at = pushes[n]
                out[at:at + 2] = [f"\tles\tdi,dword ptr {lo[1][0].removeprefix('word ptr ')}", "\tpush\tes", "\tpush\tdi"]
                return far_field_args(out)
            at = pushes[n]
            field = f"{seg}:[di+{disp}]" if disp else f"{seg}:[di]"
            holder = parse(out[at - 1])
            if mh and ml and int(mh.group(1) or 0) == disp + 2 and [parse(x) for x in out[at + 2:at + 4]] == [("push", ["es"]), ("push", ["di"])] \
                    and holder[0] == "les" and "di" not in regs_in(holder[1][1]):  # its object is the next argument
                out[at:at + 2] = [f"\tles\tdi,dword ptr {field}", "\tpush\tes", "\tpush\tdi", out[at - 1]]
                return far_field_args(out)
            if mh and ml and int(mh.group(1) or 0) == disp + 2 and dead(out, pushes[n] + 2, {"es", "di"}):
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
    pointers = POINTERS | {  # and the `with` temporaries, stored from ES:DI
        int(m[1]) for x, y in zip(out, out[1:]) if (m := re.fullmatch(r"\tmov\tword ptr \[bp(-\d+)\],di", x))
        and y == f"\tmov\tword ptr [bp{int(m[1]) + 2:+d}],es"}
    i = 0
    while i < len(out):
        w = [parse(x) for x in out[i:i + 4]] + [None] * 4
        def frame(op: str) -> int | None:
            m = re.fullmatch(r"word ptr \[bp([+-]\d+)\]", op)
            return int(m.group(1)) if m else None
        if w[0] and w[1] and w[0][0] == w[1][0] == "push" and frame(w[1][1][0]) in pointers \
                and frame(w[0][1][0]) == frame(w[1][1][0]) + 2 and _named_value(out, i + 2):
            i += 2
            continue
        if w[0] and w[1] and w[0][0] == w[1][0] == "push" and frame(w[1][1][0]) in pointers \
                and frame(w[0][1][0]) == frame(w[1][1][0]) + 2 and _es_di_holds(out, i, frame(w[1][1][0])):
            out[i:i + 2] = ["\tpush\tes", "\tpush\tdi"]
            i += 2
            continue
        if w[0] and w[1] and w[0][0] == w[1][0] == "push" and frame(w[1][1][0]) in pointers \
                and frame(w[0][1][0]) == frame(w[1][1][0]) + 2 and w[2] and w[3] and w[2][0] == w[3][0] == "push":
            held = next((n for n in sorted(pointers) if _es_di_holds(out, i, n)
                         and (w[2][1], w[3][1]) in ((["es"], ["di"]), ([f"word ptr [bp{n + 2:+d}]"], [f"word ptr [bp{n:+d}]"]))), None)
            if held is not None:  # Delphi loads this pointer, then reloads the one ES:DI held
                out[i:i + 4] = [f"\tles\tdi,dword ptr [bp{frame(w[1][1][0]):+d}]", "\tpush\tes", "\tpush\tdi",
                                f"\tles\tdi,dword ptr [bp{held:+d}]", "\tpush\tes", "\tpush\tdi"]
                i += 6
                continue
        if w[0] and w[1] and w[0][0] == w[1][0] == "push" and frame(w[1][1][0]) in pointers \
                and frame(w[0][1][0]) == frame(w[1][1][0]) + 2 and dead(out, i + 2, {"es", "di"}):
            out[i:i + 2] = [f"\tles\tdi,dword ptr [bp{frame(w[1][1][0]):+d}]", "\tpush\tes", "\tpush\tdi"]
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
            if len(new) > i + 4 and (parse(new[i + 3]), (parse(new[i + 4]) or ("",))[0]) == (w[0], "add"):
                # then another field's address in the same record: Delphi reloads the pointer the advance lost
                new.insert(i + 3, f"\tles\tdi,d{w[0][1][1]}")
            elif len(new) > i + 4 and re.search(r"byte ptr es:\[di\+\d+\]", new[i + 3]) and (parse(new[i + 4]) or ("",))[0] in ("mov", "xor"):
                new.insert(i + 3, f"\tles\tdi,d{w[0][1][1]}")  # or a Byte field passed next, widened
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
                and frame(w[0][1][1]) in pointers and frame(w[2][1][0]) == frame(w[0][1][1]) + 2 \
                and _es_di_free(out, i + 4) and dead(out, i + 4, {"ax"}):
            k = int(w[1][1][1])
            out[i:i + 4] = [f"\tles\tdi,dword ptr [bp{frame(w[0][1][1]):+d}]",
                            f"\tdb\t81h,0C7h,{k & 0xFF},{k >> 8}", "\tpush\tes", "\tpush\tdi"]
            i += 4
            continue
        g = re.fullmatch(r"word ptr DGROUP:(\w+)", w[0][1][1]) if all(w[:4]) and len(w[0][1]) == 2 else None
        if g and [x[0] for x in w[:4]] == ["mov", "add", "push", "push"] \
                and w[0][1][0] == w[1][1][0] == "ax" and re.fullmatch(r"\d+", w[1][1][1]) and w[3][1] == ["ax"] \
                and w[2][1] == [f"word ptr DGROUP:{g.group(1)}+2"] and _es_di_free(out, i + 4) and dead(out, i + 4, {"ax"}):
            k = int(w[1][1][1])  # `les di, G; add di, k` (Delphi's 81 C7 imm16 form)
            out[i:i + 4] = [f"\tles\tdi,dword ptr DGROUP:{g.group(1)}",
                            f"\tdb\t81h,0C7h,{k & 0xFF},{k >> 8}", "\tpush\tes", "\tpush\tdi"]
            i += 4
            continue
        if w[0] == ("push", ["0"]) and w[1] == ("push", ["ax"]) and i > 0 \
                and (parse(out[i - 1]) in (("mov", ["ah", "0"]), ("xor", ["ah", "ah"]))
                     or (parse(out[i - 1]) or ("", [""]))[0] in ("add", "sub") and parse(out[i - 1])[1][0] == "ax") \
                and dead(out, i + 2, {"dx"}):
            if _pushed_kinds(out, i + 2) == ["L", "l"]:
                # a zero-extended Byte or a Word sum widened to a LongInt argument: Delphi zero-extends in DX:AX
                out[i:i + 2] = ["\txor\tdx,dx", "\tpush\tdx", "\tpush\tax"]
                i += 3
                continue
        if w[0] == ("push", ["0"]) and w[1] and w[1][0] == "push" and is_mem(w[1][1][0]) \
                and w[1][1][0].startswith("word ptr") and dead(out, i + 2, {"ax", "dx"}):
            if _pushed_kinds(out, i + 2) == ["L", "l"]:
                # a Word widened to a LongInt argument: Delphi zero-extends in DX:AX
                out[i:i + 2] = [f"\tmov\tax,{w[1][1][0]}", "\txor\tdx,dx", "\tpush\tdx", "\tpush\tax"]
                i += 4
                continue
        src = w[0][1][1] if w[0] and w[0][0] == "mov" and len(w[0][1]) == 2 and w[0][1][0] == "dx" else ""
        g = re.fullmatch(r"word ptr DGROUP:(\w+)", src)
        f = re.fullmatch(r"word ptr es:\[di(?:\+(\d+))?\]", src)
        hi = (f"word ptr [bp{frame(src) + 2:+d}]" if frame(src) in pointers else f"word ptr DGROUP:{g.group(1)}+2" if g and g.group(1) in FAR_GLOBALS else
              f"word ptr es:[di+{int(f.group(1) or 0) + 2}]" if f and "P" in CALLEE_PUSHES.get(_next_callee(out, i), []) else None)
        x = [parse(y) for y in out[i + 1:i + 5]]
        if hi and len(x) == 4 and all(x) and x[0] == ("add", ["dx", "ax"]) \
                and x[1][0] in ("add", "sub") and x[1][1][0] == "dx" and re.fullmatch(r"\d+", x[1][1][1]) \
                and x[2] == ("push", [hi]) and x[3] == ("push", ["dx"]) \
                and _es_di_free(out, i + 5) and dead(out, i + 5, {"dx", "ax"}):
            # `P^[Index]` of a far-pointer table (global, local or field) with a constant bias: Delphi indexes in DI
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
            load = f"\tles\tdi,dword ptr DGROUP:{g.group(1)}" + (f"+{k}" if k else "")
            reload = i + 2 < len(out) and out[i + 2] == load  # a virtual call on the element
            out[i:i + 2 + reload] = [load, "\tpush\tes", "\tpush\tdi"]
            i += 3
            continue
        g = re.fullmatch(r"word ptr DGROUP:(\w+)\+2", w[0][1][0]) if w[0] and w[0][0] == "push" else None
        if g and g.group(1) in FAR_GLOBALS and w[1] == ("push", [f"word ptr DGROUP:{g.group(1)}"]) \
                and _next_callee(out, i + 2) not in VALUE_CALLEES and not _named_value(out, i + 2):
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
                and w[2] and w[3] and w[2][0] == "mov" and w[2][1][0] == "ax" and w[3][:1] == ("add",) \
                and frame(w[2][1][1]) in pointers and _es_di_holds(out, i, frame(w[2][1][1])):
            # then a field's address in the record ES:DI held: Delphi reloads the pointer
            out[i:i + 2] = [f"\tmov\tdi,{w[1][1][0]}", "\tpush\tds", "\tpush\tdi", f"\tles\tdi,d{w[2][1][1]}"]
            i += 4
            continue
        if w[0] == ("push", ["ds"]) and w[1] and w[1][0] == "push" and w[1][1][0].startswith("offset ") \
                and _es_di_free(out, i + 2):
            out[i:i + 2] = [f"\tmov\tdi,{w[1][1][0]}", "\tpush\tds", "\tpush\tdi"]
            i += 3
            continue
        nil_call = w[3] if w[2] == ("push", ["cs"]) else w[2]  # a far routine of the same unit
        if w[0] == w[1] == ("push", ["0"]) and nil_call and nil_call[0] == "call" and dead(out, i + 2, {"ax"}) \
                and CALLEE_PUSHES.get(nil_call[1][0].split()[-1], ["p"])[-1:] == ["p"]:  # a LongInt 0 stays `push 0`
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


def object_lifetime(lines: list[str]) -> list[str]:
    """`push K; call OBJECTINIT; or al, al` -> `mov di, K; call OBJECTINIT`: System's object constructor entry takes
    the VMT field's offset in DI and answers in the flags. OBJECTDONE, a destructor's exit, takes it the same way."""
    out = "\n".join(lines)
    out = re.sub(r"\tpush\t(\d+)\n(\tcall\tfar ptr OBJECTINIT)\n\tor\tal,al\n", r"\tmov\tdi,\1\n\2\n", out)
    out = re.sub(r"(\tcall\tfar ptr PSTRDIFFER\n)\tor\tal,al\n", r"\1", out)  # System's string compare: ZF
    return re.sub(r"\tpush\t(\d+)\n(\tcall\tfar ptr OBJECTDONE)$", r"\tmov\tdi,\1\n\2", out, flags=re.M).split("\n")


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
        if a and a[0] == "mov" and a[1][0] == "ax" and is_mem(a[1][1]) and b and b[0] == "mov" and b[1][1] == "ax" \
                and is_mem(b[1][0]) and c and c[0] == "imul" and c[1][0] == "ax" and c[1][1].startswith("ax,"):
            # the value is stored, then scaled: Delphi reads it again
            out[i:i + 3] = [out[i], out[i + 1], f"\timul\tax,{a[1][1]},{c[1][1].split(',', 1)[1]}"]
            i += 2
            continue
        if a and b and a[0] == "mov" and a[1][0] in WORD_REGS and b[0] == "imul" \
                and b[1][0] == a[1][0] and b[1][1].startswith(a[1][0] + ",") \
                and (is_mem(a[1][1]) or a[1][1] == "ax" and dead(out, i + 2, {"ax"})):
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
        if a == ("or", ["ax", "ax"]) and b and b[0] == "jl" and i + 3 < len(out) and (c := parse(out[i + 2])) and c[0] == "cmp" \
                and c[1][0] == "ax" and ((d := parse(out[i + 3])) == ("jg", b[1]) or d and d[0] == "jle"):
            out[i] = "\tcmp\tax,0"  # `case` range 0..N, `jle` before another label
            continue
        if a in (("or", ["al", "al"]), ("or", ["ax", "ax"])) and b and b[0] in ("jne", "je"):
            reg = a[1][0]
            at = label_index(out, b[1][0].split()[-1])
            nxt = parse(out[at + 1]) if at is not None and at + 1 < len(out) else None
            after = parse(out[i + 2]) if i + 2 < len(out) else None
            here = LABEL.match(out[i - 1]) if i else None
            arm = [parse(out[k - 1]) for k, x in enumerate(out) if here and k and (q := parse(x)) and q[0] == "jne"
                   and q[1][0].split()[-1] == here.group(1)]  # the test of the arm before
            if any(x and x[0] == "cmp" and x[1][0] == reg for x in (nxt, after, *arm)):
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
        if a and b and a[0] == "jg" and b[0] == "jl" and not b[1][0].endswith("@for"):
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
        if a and b and a[0] == "mov" and a[1][0] == "al" and is_mem(a[1][1]) and b[0] == "add" and b[1][0] == "al" \
                and b[1][1].isdigit() and dead(out, i + 2, {"ah"}):  # Byte + K, likewise
            out[i + 1:i + 2] = ["\txor\tah,ah", f"\tadd\tax,{b[1][1]}"]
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


LONG_CALL = re.compile(r"far ptr F_L(DIV|MOD|XMUL)@")


def long_div_args(lines: list[str]) -> list[str]:
    """LongInt `/` and `%`: Borland pushes the divisor, then the dividend, and calls F_LDIV@ (F_LMOD@), which pops
    them; Delphi's System divide takes the dividend in AX (low), DX and the divisor in CX (low), BX. The divisor must
    be constants or memory that nothing between its pushes and the call writes."""
    out = list(lines)
    i = 0
    while i < len(out):
        q = parse(out[i])
        m = q and q[0] == "call" and LONG_CALL.fullmatch(q[1][0])
        if not m or m.group(1) == "XMUL" or i < 4:
            i += 1
            continue
        dividend = [parse(x) for x in out[i - 2:i]]
        depth, k = 0, i - 3  # back over what computes the dividend, to the divisor's own two pushes
        while k > 0 and (r := parse(out[k])) and not (depth == 0 and r[0] == "push"):
            if r[0].startswith("j"):
                break
            if r[0] == "call" and not LONG_CALL.fullmatch(r[1][0]):  # a Pascal callee pops its arguments
                args = CALLEE_PUSHES.get(r[1][0].split()[-1])
                if args is None:
                    break
                depth += len(args)
            depth += (r[0] == "pop") - (r[0] == "push")
            k -= 1
        divisor = [parse(x) for x in out[k - 1:k + 1]]
        if all(dividend) and k == i - 3 and divisor == [("push", ["dx"]), ("push", ["ax"])] and all(x[0] == "push" for x in dividend) \
                and all(x[1][0].startswith("word ptr DGROUP") for x in dividend) and k > 2 and parse(out[k - 2]) == ("cwd", []) \
                and parse(out[k - 3]) in (("mov", ["ah", "0"]), ("xor", ["ah", "ah"])):  # an unsigned Byte divisor
            tail = [out[i].replace("F_LMOD@", "F_LDIV@"), *LONG_REMAINDER] if m.group(1) == "MOD" else [out[i]]
            out[k - 2:i + 1] = ["\txor\tdx,dx", "\tmov\tcx,ax", "\tmov\tbx,dx", f"\tmov\tax,{dividend[1][1][0]}",
                                f"\tmov\tdx,{dividend[0][1][0]}", *tail]
            continue
        if not (all(dividend) and all(divisor) and all(x[0] == "push" for x in dividend + divisor)
                and all(re.fullmatch(r"-?\d+|word ptr .*", x[1][0]) for x in divisor)):
            i += 1
            continue
        high, low = dividend[0][1][0], dividend[1][1][0]
        total = [n for n in range(max(i - 7, k + 1), i - 2) if (r := parse(out[n])) and r[0] != "les"]  # the sum of two variables
        if (high, low) == ("ax", "dx") and [((r := parse(out[n]))[0], r[1][0]) for n in total[-4:]] == [("mov", "ax"), ("mov", "dx"), ("add", "dx"), ("adc", "ax")] \
                and all(is_mem(parse(out[n])[1][1]) for n in total[-4:]):
            for n in total[-4:]:
                out[n] = re.sub(r"\t(ax|dx),", lambda m: "\tdx," if m[1] == "ax" else "\tax,", out[n])
            out[total[-4]], out[total[-3]] = out[total[-3]], out[total[-4]]
            high, low = "dx", "ax"
        load = [] if (high, low) == ("dx", "ax") else [f"\tmov\tax,{low}", f"\tmov\tdx,{high}"]
        load += [f"\txor\t{r},{r}" if v == "0" else f"\tmov\t{r},{v}"
                 for r, v in (("cx", divisor[1][1][0]), ("bx", divisor[0][1][0]))]
        if m.group(1) == "MOD":  # System's divide leaves the remainder in BX:CX
            out[i:i + 1] = [out[i].replace("F_LMOD@", "F_LDIV@"), *LONG_REMAINDER]
        between, first = out[k + 1:i - 2], k - 1
        if all("[bx" in x[1][0] for x in divisor) and any((r := parse(x)) and (r[0] == "call" or r[1] and "bx" in regs_in(r[1][0]) and not is_mem(r[1][0]))
                                                          for x in between):
            # the dividend's code takes BX: the divisor's address is formed after it
            while first > 0 and (r := parse(out[first - 1])) and (r[0] in ("les", "mov", "shl", "add") and r[1][0] == "bx" or r[0] == "lea"):
                first -= 1
                if r[0] in ("les", "mov"):
                    break
            address = [re.sub(r"\bax\b", "cx", x) for x in out[first:k - 1]]
            load[-2:-2] = address
        out[first:i] = between + load
        i = first + 1
    return out


LONG_RIGHT_FIRST = {"LONG_SUM": ("add", "adc"), "LONG_DIFFERENCE": ("sub", "sbb"), "LONG_PRODUCT": "F_LXMUL@",
                    "LONG_QUOTIENT": "F_LDIV@", **dict.fromkeys(("LONG_GREATER", "LONG_AT_LEAST", "LONG_LESS", "LONG_AT_MOST", "LONG_EQUAL"), ("cmp", "cmp"))}
# condition -> the high words' jump where it holds, where it fails; the low words' jumps
LONG_CONDITIONS = {"LONG_GREATER": ("jg", "jl", "ja", "jbe"), "LONG_AT_LEAST": ("jg", "jl", "jae", "jb"),
                   "LONG_LESS": ("jl", "jg", "jb", "jae"), "LONG_AT_MOST": ("jl", "jg", "jbe", "ja")}
# rtl.h's pseudo-routines (Right, Left)


def low_word_in_ax(lines: list[str]) -> list[str] | None:
    """lines ending in a LongInt computed in Borland's other pair, DX:low AX:high, with the names swapped over the code
    that set it, or None where other code reads the two."""
    at = len(lines)
    while at and (r := parse(lines[at - 1])) and r[0] in ("mov", "add", "adc", "sub", "sbb", "neg") \
            and r[1][0] in ("ax", "dx") and not regs_in(" ".join(r[1][1:])) & {"ax", "dx"}:
        at -= 1
    if at > len(lines) - 2:
        return None
    swap = {"ax": "dx", "dx": "ax"}
    return lines[:at] + [re.sub(r"\b(ax|dx)\b", lambda g: swap[g[1]], x) for x in lines[at:]]


def long_argument_names(lines: list[str]) -> list[str]:
    """A LongInt sum of variables passed by value: Borland's low word is in DX, Delphi's in AX."""
    out = list(lines)
    for i in range(1, len(out) - 1):
        if parse(out[i]) == ("push", ["ax"]) and parse(out[i + 1]) == ("push", ["dx"]) and (q := parse(out[i - 1])) \
                and q[0] in ("adc", "sbb") and q[1][0] == "ax" and dead(out, i + 2, {"ax", "dx"}) and (swapped := low_word_in_ax(out[:i])):
            out[:i + 2] = [*swapped, "\tpush\tdx", "\tpush\tax"]
    return out


def long_right_first(lines: list[str]) -> list[str]:
    """rtl.h's LONG_SUM and its kin, calls that push the right LongInt operand, then the left. Delphi evaluates the right
    one first and keeps it in BX:CX when the left leaves those free, else on the stack; a constant, or memory no register
    addresses, it reads after the left operand. A variable plus a computed right operand is added to it."""
    out = list(lines)
    i = 0
    while i < len(out):
        q = parse(out[i])
        name = q[1][0].split()[-1] if q and q[0] == "call" else ""
        if name not in LONG_RIGHT_FIRST or i < 4:
            i += 1
            continue
        depth, k = 0, i - 3
        while k > 0 and (r := parse(out[k])) and not (depth == 0 and r[0] == "push") and not r[0].startswith("j"):
            callee = r[1][0].split()[-1] if r[0] == "call" else ""
            if callee in CALLEE_PUSHES:  # a Pascal callee pops its arguments
                depth += len(CALLEE_PUSHES[callee]) + (parse(out[k - 1]) == ("push", ["cs"]))  # and a far return pops CS
            depth += (r[0] == "pop") - (r[0] == "push")
            k -= 1
        pushes = [parse(x) for x in (out[k - 1], out[k], out[i - 2], out[i - 1])]
        if not all(x and x[0] == "push" for x in pushes):
            raise ValueError(f"{name}: operand pushes not found")
        high, low, left_high, left_low = (x[1][0] for x in pushes)
        between = out[k + 1:i - 2]
        if (left_high, left_low) == ("ax", "dx"):  # Borland's other pair: swap the names over the code that set it
            if (between := low_word_in_ax(between)) is None:
                raise ValueError(f"{name}: left operand in AX:DX")
        elif (left_high, left_low) == ("0", "ax"):
            between.append("\txor\tdx,dx")
        elif (left_high, left_low) != ("dx", "ax"):
            between += ["\txor\tax,ax" if left_low == "0" else f"\tmov\tax,{left_low}",
                        "\txor\tdx,dx" if left_high == "0" else f"\tmov\tdx,{left_high}"]
        op = LONG_RIGHT_FIRST[name]
        if (high, low) == ("ax", "dx") and (swapped := low_word_in_ax(out[:k - 1])):
            out[:k + 1] = [*swapped, "\tpush\tdx", "\tpush\tax"]
            high, low = "dx", "ax"
        if name == "LONG_PRODUCT" and high in ("dx", "0") and low == "ax" and left_low.startswith("word ptr") \
                and all(parse(x)[0] == "les" for x in between[:-2]) \
                and parse(out[k - 2]) and (parse(out[k - 2])[0] in ("call", "cwd") or parse(out[k - 2]) == ("xor", ["dx", "dx"]) or high == "0"):
            # memory times a computed value: the factors change places
            out[k - 1:i + 1] = [*(["\txor\tdx,dx"] if high == "0" else []), *between[:-2], f"\tmov\tcx,{left_low}", f"\tmov\tbx,{left_high}", f"\tcall\tfar ptr {op}"]
            i = k - 1
            continue
        if name == "LONG_SUM" and (high, low) in (("dx", "ax"), ("0", "ax")) and (left_high, left_low) != ("dx", "ax") \
                and (not regs_in(left_low) - {"bp"} or all(
                    (r := parse(x)) and r[1][0] in ("di", "bx") and r[0] in ("les", "mov", "shl", "add")
                    and not regs_in(r[1][1]) - {"bp"} for x in between[:-2])):
            again = len(between) == 3 and i + 1 < len(out) and out[i + 1] == between[0]  # the pointer, still in ES:DI
            out[k - 1:i + 1 + again] = [*(["\txor\tdx,dx"] if high == "0" else []), *between[:-2], f"\tadd\tax,{left_low}", f"\tadc\tdx,{left_high}"]
            i = k - 1
            continue
        late = all(re.fullmatch(r"-?\d+", x) or not regs_in(x) - {"bp"} for x in (high, low))
        pointer = parse(out[k - 2])
        if op == ("cmp", "cmp") and not late and "es:[" in high and "es:[" in low and pointer[0] == "les" and len(between) == 2 \
                and re.fullmatch(r"word ptr \[bp[+-]\d+\]", left_low):
            late, between = True, [*between, out[k - 2]]  # a frame variable against a field: the pointer is loaded between
            k -= 1
            del out[k - 1]
            i -= 1
        used = {"cx", "bx"}
        if late and isinstance(op, tuple):
            load, right = [], (low, high)
        elif late:
            load = [f"\txor\t{r},{r}" if v == "0" else f"\tmov\t{r},{v}" for r, v in (("cx", low), ("bx", high))]
        else:
            right = ("cx", "bx")
            free = not any((r := parse(x)) and (r[0] == "call" and r[1][0].split()[-1] != "LONG_ABS" or any(regs_in(o) & used for o in r[1])) for x in between)
            if free:
                between = (["\txor\tdx,dx", "\tmov\tcx,ax", "\tmov\tbx,dx"] if (high, low) == ("0", "ax") else
                           [f"\tmov\tcx,{low}", f"\tmov\tbx,{high}"]) + between
                load = []
            else:
                between = (["\txor\tdx,dx", "\tpush\tdx", out[k]] if (high, low) == ("0", "ax") else out[k - 1:k + 1]) + between
                load = ["\tpop\tcx", "\tpop\tbx"]
        if op == ("cmp", "cmp"):
            test, jump = parse(out[i + 1]), parse(out[i + 2])
            if test not in (("or", ["al", "al"]), ("cmp", ["al", "0"])) or jump[0] not in ("je", "jne"):
                raise ValueError(f"{name}: not a condition: {out[i + 1:i + 4]}")
            target, here = jump[1][0].split()[-1], f"@compare@{next(UNCROSS_LABELS)}"
            true, false = (here, target) if jump[0] == "je" else (target, here)
            if name == "LONG_EQUAL":
                high, low = [f"\tjne\t{false}"], "je" if jump[0] == "jne" else "jne"
            else:
                holds, fails, *lows = LONG_CONDITIONS[name]
                high, low = [f"\t{holds}\t{true}", f"\t{fails}\t{false}"], lows[jump[0] == "je"]
            out[k - 1:i + 3] = [*between, *load, f"\tcmp\tdx,{right[1]}", *high, f"\tcmp\tax,{right[0]}", f"\t{low}\t{target}", f"{here}:"]
            i = k - 1
            continue
        action = [f"\t{op[0]}\tax,{right[0]}", "\tdb\t1Bh,0D3h" if (op[1], right[1]) == ("sbb", "bx") else f"\t{op[1]}\tdx,{right[1]}"] if isinstance(op, tuple) else [f"\tcall\tfar ptr {op}"]
        held = re.fullmatch(r"\tles\tdi,dword ptr (\[bp-\d+\])", out[i + 1]) if i + 1 < len(out) else None
        if held and isinstance(op, tuple) and f"\tmov\tword ptr {held[1]},di" in out \
                and out[i + 1] == next((x for x in reversed(between) if (r := parse(x)) and (r[0] == "call" or r[1][:1] == ["di"])), ""):
            del out[i + 1]  # a With pointer, still in ES:DI
        out[k - 1:i + 1] = between + load + action  # db: Delphi's `sbb dx,bx` encoding
        i = k - 1
    return out


WORD_RIGHT_FIRST = {"WORD_DIFFERENCE": ["\tpop\tdx", "\tsub\tax,dx"], "WORD_SUM": ["\tpop\tdx", "\tadd\tax,dx"],
                    "WORD_EQUAL": ["\tpop\tdx", "\tcmp\tax,dx"],
                    "INT_REMAINDER": ["\tpop\tcx", "\tcwd", "\tidiv\tcx", "\txchg\tdx,ax"],
                    "INT_QUOTIENT": ["\tpop\tcx", "\tcwd", "\tidiv\tcx"]}


def long_store(lines: list[str]) -> list[str]:
    """rtl.h's LONG_STORE(Value, Dest): the value waits on the stack while the destination is formed, in ES:BX here. The
    column pinned to CX in C is Delphi's DX, which Borland uses for the address."""
    out = list(lines)
    for i, x in enumerate(lines):
        q = parse(x)
        if not (q and q[0] == "call" and q[1][0].split()[-1] == "LONG_STORE"):
            continue
        code = [k for k in range(i) if parse(out[k])]
        high, low = parse(out[code[-2]]), parse(out[code[-1]])
        field = re.fullmatch(r"add\tax,offset (DGROUP:\w+)([+-]\d+)?", out[code[-3]].strip())
        if high == ("push", ["ds"]) and low == ("push", ["ax"]) and field:  # an element of a table in DGROUP
            at = int(field[2] or 0)
            out[code[-3]:i + 1] = ["\tmov\tbx,ax", "\tpop\tax", "\tpop\tdx", f"\tmov\tword ptr {field[1]}[bx{at:+d}],ax",
                                   f"\tmov\tword ptr {field[1]}[bx{at + 2:+d}],dx"]
            return long_store(out)
        reg, k, adds, disp = low[1][0], len(code) - 3, [], 0
        while (r := parse(out[code[k]])) and r[0] in ("add", "sub") and r[1][0] == reg:
            if re.fullmatch(r"-?\d+", r[1][1]):
                disp += int(r[1][1]) * (1 if r[0] == "add" else -1)
            else:
                adds.append(r[1][1])
            k -= 1
        base = parse(out[code[k]])
        if high[0] != "push" or low[0] != "push" or base[0] != "mov" or base[1][0] != reg or (h := split_disp(high[1][0])) is None \
                or (b := split_disp(base[1][1])) is None or h != (b[0], b[1] + 2):
            raise ValueError("LONG_STORE: destination neither a far pointer in memory nor a table element in DGROUP")
        start = code[k]
        if reg == "dx" and "cx" in adds:
            pin = next(n for n in reversed(code[:k]) if parse(out[n])[1][:1] == ["cx"])
            out[pin] = re.sub(r"\bcx\b", "dx", out[pin])
            adds = ["dx" if a == "cx" else a for a in adds]
        value = next(n for n in reversed(range(k)) if parse(out[code[n]])[0] == "push")  # its low word
        widened = [parse(out[n]) for n in code[value - 2:value + 1]] == [("mov", ["ah", "0"]), ("push", ["0"]), ("push", ["ax"])]
        out[start:i + 1] = [f"\tles\tbx,d{base[1][1]}", *(f"\tadd\tbx,{a}" for a in reversed(adds)), "\tpop\tax", "\tpop\tdx",
                            f"\tmov\tword ptr es:[bx{disp:+d}],ax", f"\tmov\tword ptr es:[bx{disp + 2:+d}],dx"]
        if widened:  # a Byte
            out[code[value - 1]] = "\txor\tdx,dx\n\tpush\tdx"
            out = "\n".join(out).split("\n")
        return long_store(out)
    return out


def method_store(lines: list[str]) -> list[str]:
    """rtl.h's METHOD_STORE(Dest, Code, Self), Pascal's `Event := Method`: Self waits on the stack while Code is stored."""
    out = list(lines)
    for i, x in enumerate(lines):
        q = parse(x)
        if not (q and q[0] == "call" and q[1][0].split()[-1] == "METHOD_STORE"):
            continue
        code = [k for k in range(i) if parse(out[k])][-8:]
        m = re.fullmatch(r"\tmov\tax,(?P<dest>.+)\n\tadd\tax,(?P<field>\d+)\n\tpush\t(?P<high>.+)\n\tpush\tax\n\tpush\tseg (?P<code>\w+)\n"
                         r"\tpush\toffset (?P=code)\n\tpush\t(?P<top>.+)\n\tpush\t(?P<self>.+)", "\n".join(out[k] for k in code))
        pairs = [(split_disp(m[low]), split_disp(m[high])) for low, high in (("dest", "high"), ("self", "top"))] if m else []
        if not m or any(not low or high != (low[0], low[1] + 2) for low, high in pairs):
            raise ValueError("METHOD_STORE: takes a field behind a pointer, a routine and an object in memory")
        fields = [f"word ptr es:[bx+{int(m['field']) + k}]" for k in (0, 2, 4, 6)]
        out[code[0]:i + 1] = [f"\tles\tbx,d{m['self']}", "\tpush\tes", "\tpush\tbx", f"\tmov\tax,offset {m['code']}", f"\tmov\tdx,seg {m['code']}",
                              f"\tles\tbx,d{m['dest']}", f"\tmov\t{fields[0]},ax", f"\tmov\t{fields[1]},dx",
                              f"\tpop\t{fields[2]}", f"\tpop\t{fields[3]}"]
        return method_store(out)
    return out


def _scaled_index(lines: list[str], end: int) -> int | None:
    """Where the code before `end` that leaves a scaled index in AX starts: a variable, or a function of one argument."""
    k = end - 1
    while k > 0 and (q := parse(lines[k])) and (q[0] in ("cbw", "imul", "shl") or q in (("mov", ["ah", "0"]), ("xor", ["ah", "ah"]))):
        k -= 1
    if k > 1 and parse(lines[k]) and parse(lines[k])[0] == "call" and parse(lines[k - 1]) == ("push", ["ax"]):
        k -= 2
    q = parse(lines[k]) if k >= 0 else None
    if k == end - 1 or not (q and q[0] == "mov" and q[1][0] in ("ax", "al") and is_mem(q[1][1])):
        return None
    if re.search(r"\[[bs][xi]", q[1][1]):
        k -= 1
        if k < 0 or not (parse(lines[k]) and parse(lines[k])[0] == "les"):
            return None
    return k


def record_elements(lines: list[str]) -> list[str]:
    """`P^.Rows[I].Items[J]`: Borland adds the scaled I to P, then J, read through ES:SI around `push es; ..; pop es`;
    Delphi forms J first and keeps it in DX, or on the stack over a call in I."""
    out = list(lines)
    i = 0
    while i < len(out) - 6:
        i += 1
        q = [parse(x) for x in out[i:i + 3]]
        far = all(q) and q[0][0] == "les" and q[0][1][0] == "bx" and q[1:] == [("add", ["bx", "ax"]), ("push", ["es"])]
        stored = all(q) and q[0][0] == "mov" and q[0][1][0] == "dx" and is_mem(q[0][1][1]) and q[1] == ("add", ["dx", "ax"]) and q[2][0] == "les"
        if not (far or stored) or (start := _scaled_index(out, i)) is None:
            continue
        at, last = i + 2 + far, ("add", ["bx" if far else "dx", "ax"])
        end = next((k for k in range(at + 1, min(at + 8, len(out) - 1)) if parse(out[k]) == last), None)
        if end is None or far and parse(out[end + 1]) != ("pop", ["es"]) or _scaled_index(out, end) != at:
            continue
        row, base, item = out[start:i], out[i:i + 2], [re.sub(r"\bsi\b", "bx", x) for x in out[at:end]]
        called = any(parse(x)[0] == "call" for x in row)
        if stored and called:
            continue
        if far:
            held, add = ("push\tax", ["\tpop\tax", "\tadd\tbx,ax"]) if called else ("mov\tdx,ax", ["\tadd\tbx,dx"])
        else:
            held, add = "mov\tcx,ax", ["\tadd\tdx,cx"]  # DX in long_store
        out[start:end + 1 + far] = [*item, f"\t{held}", *row, *base, *add]
    return out


def table_elements(lines: list[str]) -> list[str]:
    """`Table[I][J]` on a LongInt table in DGROUP: as `record_elements`, with J in Borland's DX."""
    out = list(lines)
    for i in range(1, len(out) - 5):
        q = parse(out[i])
        if not (q and q[0] == "imul" and q[1][0] == "ax" and (start := _scaled_index(out, i + 1)) is not None):
            continue
        end = next((k for k in range(i + 1, min(i + 6, len(out) - 1)) if parse(out[k]) == ("add", ["ax", "dx"])), None)
        if end is None or parse(out[end + 1]) != ("mov", ["bx", "ax"]) or not (parse(out[end - 1]) or [""])[0] == "shl":
            continue
        item = [re.sub(r"\bd([xlh])\b", r"a\1", x) for x in out[i + 1:end]]
        out[start:end + 2] = [*item, "\tmov\tdx,ax", *out[start:i], f"\timul\tbx,ax,{q[1][1].split(',')[-1]}", "\tadd\tbx,dx"]
    return out


def swapped_long(lines: list[str]) -> list[str]:
    """A LongInt Borland loads into AX:DX and changes only in memory operations up to its store: Delphi's DX:AX."""
    out = list(lines)
    swap = {"ax": "dx", "dx": "ax"}
    i = 0
    while i < len(out) - 3:
        i += 1
        a, b = parse(out[i - 1]), parse(out[i])
        if not (a and b and a[0] == b[0] == "mov" and a[1][0] == "dx" and b[1][0] == "ax" and (m := split_disp(a[1][1]))
                and split_disp(b[1][1]) == (m[0], m[1] + 2) and is_mem(a[1][1])):
            continue
        k, changed = i + 1, False
        while k < len(out) and (r := parse(out[k])) and not dead(out, k, {"ax", "dx"}):
            regs = regs_in(" ".join(r[1])) & {"ax", "dx"}
            if regs and (r[0] not in ("mov", "add", "adc", "sub", "sbb", "push", "neg") or len(regs) > 1 or r[0] == "mov" and r[1][0] in regs):
                break
            if not regs and r[0] not in ("mov", "shl", "les", "add", "push"):
                break
            if "ss:" in out[k]:
                break  # an enclosing routine's variable: the `enclosing_` rules
            changed |= r[0] in ("adc", "sbb")  # not a pointer's offset
            k += 1
        else:
            if k < len(out) and changed and parse(out[k]):
                out[i - 1:k] = [re.sub(r"\b(ax|dx)\b", lambda g: swap[g[1]], x) for x in out[i - 1:k]]
                i = k
    return out


def far_factors(lines: list[str]) -> list[str]:
    """A LongInt product of two fields of different pointers: Borland loads the left one into CX:BX and the right one through
    ES:SI into DX:AX. Delphi has the left one in DX:AX, the right one in BX:CX and needs no SI."""
    out = list(lines)
    for i in range(len(out) - 5):
        q = [parse(x) for x in out[i:i + 6]]
        if all(q) and [x[0] for x in q] == ["mov", "mov", "les", "mov", "mov", "call"] and q[5][1][0].endswith("F_LXMUL@") and q[2][1][0] == "si" \
                and [x[1][0] for x in q[:2]] == ["cx", "bx"] and [x[1][0] for x in q[3:5]] == ["dx", "ax"] \
                and all("es:[bx" in x[1][1] for x in q[:2]) and all("es:[si" in x[1][1] for x in q[3:5]):
            right = [x[1][1].replace("[si", "[di") for x in q[3:5]]
            out[i:i + 5] = [f"\tmov\tax,{q[1][1][1]}", f"\tmov\tdx,{q[0][1][1]}", f"\tles\tbx,{q[2][1][1]}",
                            f"\tmov\tcx,{right[1].replace('[di', '[bx')}", f"\tmov\tbx,{right[0].replace('[di', '[bx')}"]
    return out


def left_before_pointer(lines: list[str]) -> list[str]:
    """`G div P^.F` on LongInts: Borland loads P, then G into DX:AX, then the divisor; Delphi loads G first,
    unless P is indexed."""
    out = list(lines)
    for i in range(len(out) - 4):
        q = [parse(x) for x in out[i:i + 5]]
        if all(q) and [x[0] for x in q] == ["les", "mov", "mov", "mov", "mov"] and q[0][1][0] == "di" and "di" not in regs_in(q[0][1][1]) \
                and [x[1][0] for x in q[1:]] in (["ax", "dx", "cx", "bx"], ["ax", "dx", "bx", "cx"]) \
                and all(x[1][1].startswith("word ptr DGROUP:") and not regs_in(x[1][1]) for x in q[1:3]) and all("es:[di" in x[1][1] for x in q[3:]):
            out[i:i + 3] = [out[i + 1], out[i + 2], out[i]]
        elif all(q) and q[0][0] == "add" and q[0][1][0] == "di" and q[0][1][1] in ("ax", "dx") and [x[0] for x in q[1:]] == ["mov"] * 4 \
                and [x[1][0] for x in q[1:]] in (["ax", "dx", "cx", "bx"], ["ax", "dx", "bx", "cx"]) \
                and all(x[1][1].startswith("word ptr DGROUP:") and not regs_in(x[1][1]) for x in q[1:3]) and all("es:[di" in x[1][1] for x in q[3:]):
            out[i + 1:i + 5] = [*out[i + 3:i + 5], *out[i + 1:i + 3]]  # the index took AX
        elif all(q) and [x[0] for x in q] == ["mov", "mov", "mov", "xor", "xor"] and [x[1][0] for x in q] == ["cx", "bx", "al", "ah", "dx"] \
                and all("es:[di" in x[1][1] for x in q[:3]) and i + 5 < len(out) and (parse(out[i + 5]) or [""])[0] == "call":  # a Byte times a LongInt
            out[i:i + 5] = [*out[i + 2:i + 5], *out[i:i + 2]]
    return out


def held_divisor(lines: list[str]) -> list[str]:
    """INT_QUOTIENT of a product: Borland keeps the divisor on the stack, Delphi in CX,
    and ES:DI keeps the dividend's pointer."""
    out = list(lines)
    for i in range(len(out) - 3):
        q = [parse(x) for x in out[i:i + 6]]
        k = next((k for k in (2, 3, 4) if k < len(q) and q[k] == ("pop", ["cx"])), None)
        if k and q[0] and q[0][0] == "push" and q[0][1][0].startswith("word ptr") and all(q[1:k]) \
                and all(x[0] in ("les", "imul", "cwd", "mov") and "cx" not in regs_in(" ".join(x[1])) for x in q[1:k]):
            out[i], out[i + k] = f"\tmov\tcx,{q[0][1][0]}", ""
            at = i + k + 1 + (parse(out[i + k + 1]) == ("cwd", []))
            rest = [parse(x) for x in out[at:at + 3]]
            if q[1][0] == "les" and len(rest) == 3 and rest[2] == q[1] and rest[0] == ("idiv", ["cx"]) and rest[1] and rest[1][0] == "mov" \
                    and "DGROUP:" in rest[1][1][0]:
                out[at + 2] = ""  # the pop hid that ES:DI still holds the pointer
    return [x for x in out if x]


def global_compared_first(lines: list[str]) -> list[str]:
    """`G >= P^.F` on LongInts: Borland loads the field and compares it with G; Delphi loads G, then compares it with the field."""
    out = list(lines)
    turned = {"jl": "jg", "jg": "jl", "ja": "jb", "jb": "ja", "jae": "jbe", "jbe": "jae"}
    for i in range(len(out) - 7):
        q = [parse(x) for x in out[i:i + 8]]
        if not (all(q) and [x[0] for x in q[:4]] == ["les", "mov", "mov", "cmp"] and q[6][0] == "cmp"
                and all(x[0] in turned for x in (q[4], q[5], q[7])) and [x[1][0] for x in q[1:4]] == ["ax", "dx", "dx"] and q[6][1][0] == "ax"
                and all("es:[di" in x[1][1] for x in q[1:3]) and all(x[1][1].startswith("word ptr DGROUP:") for x in (q[3], q[6]))):
            continue
        out[i:i + 8] = [f"\tmov\tax,{q[6][1][1]}", f"\tmov\tdx,{q[3][1][1]}", out[i], f"\tcmp\tdx,{q[2][1][1]}",
                        *(f"\t{turned[x[0]]}\t{x[1][0]}" for x in q[4:6]), f"\tcmp\tax,{q[1][1][1]}", f"\t{turned[q[7][0]]}\t{q[7][1][0]}"]
    return out


def stacked_field_value(lines: list[str]) -> list[str]:
    """A LongInt read from memory or just computed and stored in a table (`push hi; push lo; ..; pop ax; pop dx; mov lo, ax;
    mov hi, dx`) travels in BX:CX in Delphi when the destination leaves both free."""
    out = list(lines)
    for i in range(len(out) - 1):
        a, b = parse(out[i]), parse(out[i + 1])
        computed = (a, b) in ((("push", ["dx"]), ("push", ["ax"])), (("push", ["ax"]), ("push", ["dx"])))
        if not (computed or a and b and a[0] == b[0] == "push" and (low := split_disp(b[1][0])) and split_disp(a[1][0]) == (low[0], low[1] + 2)):
            continue
        k = i + 2
        while k < len(out) and (r := parse(out[k])) and r[0] in ("mov", "xor", "shl", "cbw", "imul", "inc", "dec", "les", "add") \
                and not any(regs_in(o) & {"bx", "cx"} for o in r[1]):
            k += 1
        w = [parse(x) for x in out[k:k + 4]]
        if len(w) == 4 and w[:2] == [("pop", ["ax"]), ("pop", ["dx"])] and w[2] and w[3] and w[2][0] == w[3][0] == "mov" \
                and w[2][1][1] == "ax" and w[3][1][1] == "dx" and dead(out, k + 4, {"ax", "bx", "cx", "dx"}):
            before = out[:i]
            if computed and w[2][1][0].startswith("word ptr es:") and parse(out[i - 1])[0] not in ("call", "cwd"):
                continue  # a far destination takes it from the stack
            if a[1] == ["ax"]:  # Borland's other pair: swap the names over the code that set it
                at = i
                while at and (r := parse(before[at - 1])) and r[0] in ("mov", "add", "adc", "sub", "sbb") and r[1][0] in ("ax", "dx") \
                        and not regs_in(" ".join(r[1][1:])) & {"ax", "dx"}:
                    at -= 1
                swap = {"ax": "dx", "dx": "ax"}
                before[at:] = [re.sub(r"\b(ax|dx)\b", lambda g: swap[g[1]], x) for x in before[at:]]
                if [parse(x)[:1] + (parse(x)[1][0],) for x in before[at:at + 2]] == [("mov", "dx"), ("mov", "ax")]:
                    before[at:at + 2] = before[at + 1], before[at]
                a, b = b, a
            return stacked_field_value(before + [f"\tmov\tcx,{b[1][0]}", f"\tmov\tbx,{a[1][0]}", *out[i + 2:k],
                                                  f"\tmov\t{w[2][1][0]},cx", f"\tmov\t{w[3][1][0]},bx"] + out[k + 4:])
    return out


def word_right_first(lines: list[str]) -> list[str]:
    """rtl.h's WORD_DIFFERENCE(Right, Left), WORD_SUM, WORD_EQUAL, INT_REMAINDER and INT_QUOTIENT: Delphi keeps the right word on the
    stack over the left. A constant added by WORD_SUM is not folded, not even 0."""
    out = []
    for x in lines:
        q = parse(x)
        if q == ("or", ["ax", "ax"]) and out[-2:] == WORD_RIGHT_FIRST["WORD_EQUAL"]:  # a condition, true on ZF
            out.append("\tturned")
            continue
        if out and out[-1] == "\tturned":
            if not q or q[0] not in ("je", "jne"):
                raise ValueError(f"WORD_EQUAL: not a condition: {x}")
            out[-1] = x.replace(q[0], INVERSE[q[0]])
            continue
        op = WORD_RIGHT_FIRST.get(q[1][0].split()[-1]) if q and q[0] == "call" else None
        if op:
            left = parse(out[-1]) if out else None
            if not left or left[0] != "push" or left[1] != ["ax"] and not is_mem(left[1][0]):
                raise ValueError(f"{q[1][0].split()[-1]}: left operand not in AX")
            right = next((k for k in range(len(out) - 2, -1, -1) if not (r := parse(out[k])) or r[0] in ("push", "call")), 0)
            if "WORD_SUM" in q[1][0] and left[1] == ["ax"] and re.fullmatch(r"\tpush\t\d+", out[right]):
                out[right:] = [*out[right + 1:-1], f"\tadd\tax,{out[right].split()[1]}"]
                continue
            out[-1:] = op if left[1] == ["ax"] else [f"\tmov\tax,{left[1][0]}", *op]
        else:
            out.append(x)
    return out


def long_mul_operands(lines: list[str]) -> list[str]:
    """LongInt `*` operands where Borland's choice differs from Delphi's. `(A / B) * C`: Borland saves the left operand
    on the stack while it loads C, Delphi keeps it in DX:AX. `V * K`: Borland puts K in DX:AX, Delphi in BX:CX.
    `(V + K) * 2`: Borland shifts, Delphi multiplies."""
    out = list(lines)
    i = 0
    while i < len(out):
        w = [parse(x) for x in out[i:i + 7]]
        k = 6 if len(w) == 7 else 0
        if len(w) >= 7 and all(w) and w[k][0] == "call" and w[k][1][0].endswith("F_LXMUL@") and w[0] == ("push", ["ax"]) \
                and w[1] == ("push", ["dx"]) and w[4] == ("pop", ["cx"]) and w[5] == ("pop", ["bx"]) \
                and w[2][0] == w[3][0] == "mov" and [w[2][1][0], w[3][1][0]] == ["dx", "ax"]:
            out[i:i + 6] = [f"\tmov\tcx,{w[3][1][1]}", f"\tmov\tbx,{w[2][1][1]}"]
        elif len(w) >= 5 and all(w[:5]) and w[4][0] == "call" and w[4][1][0].endswith("F_LXMUL@") \
                and w[0][0] == w[1][0] == "mov" and [w[0][1][0], w[1][1][0]] == ["cx", "bx"] \
                and w[2] == ("xor", ["dx", "dx"]) and w[3][0] == "mov" and w[3][1][0] == "ax" and w[3][1][1].isdigit():
            out[i:i + 4] = [f"\tmov\tax,{w[1][1][1]}", f"\tmov\tdx,{w[0][1][1]}", f"\tmov\tcx,{w[3][1][1]}", "\txor\tbx,bx"]
        elif len(w) >= 6 and all(w[:6]) and [x[0] for x in w[:6]] == ["mov", "mov", "add", "adc", "shl", "rcl"] \
                and [x[1][0] for x in w[:6]] == ["ax", "dx", "dx", "ax", "dx", "ax"] and w[4][1][1] == w[5][1][1] == "1" \
                and re.fullmatch(r"-\d+", w[2][1][1]) and w[3][1][1] == "-1" and k and w[6] == ("push", ["ax"]) \
                and parse(out[i + 7]) == ("push", ["dx"]):
            out[i:i + 8] = [f"\tmov\tax,{w[1][1][1]}", f"\tmov\tdx,{w[0][1][1]}", f"\tsub\tax,{-int(w[2][1][1])}", "\tsbb\tdx,0",
                            "\tmov\tcx,2", "\txor\tbx,bx", "\tcall\tfar ptr F_LXMUL@", "\tpush\tdx", "\tpush\tax"]
        i += 1
    return out


def index_through_di(lines: list[str]) -> list[str]:
    """`mov bx,ax` read only as an address goes to DI: for a procedure where a rule put a LongInt in CX:BX."""
    out = list(lines)
    for i, x in enumerate(out):
        if parse(x) != ("mov", ["bx", "ax"]):
            continue
        k = i + 1
        while k < len(out) and (LABEL.match(out[k]) or (q := parse(out[k])) and q[0] not in ("call", "jmp", "ret")
                                and not (q[1] and q[1][0] in BYTE_PARTS["bx"])):
            k += 1
        uses = [j for j in range(i + 1, k) if "bx" in regs_in(out[j])]
        if all("[bx" in out[j] for j in uses):
            for j in [i, *uses]:
                out[j] = re.sub(r"\bbx\b", "di", out[j])
    return out


def near_long_store(lines: list[str]) -> list[str]:
    """`A[i] = V` on a near array of LongInts with a byte index. Delphi holds V in CX (low), BX and indexes through DI:
    `mov cx,lo; mov bx,hi; mov al,i; mov ah,0; mov di,ax; shl di,n; mov A[di],cx; mov A[di+2],bx`.
    Borland indexes through BX with V in DX:AX, or through SI with V in memory."""
    out, hit, i = list(lines), False, -1
    while (i := i + 1) < len(out) - 4:
        w = [parse(x) for x in out[i:i + 8]]
        if not all(w[:5]) or w[0][0] != "mov" or w[0][1][0] not in ("al", "bl") or not is_mem(w[0][1][1]):
            continue
        index = w[0][1][1]
        if w[0][1][0] == "bl" and w[1] == ("mov", ["bh", "0"]) and w[2][0] == "shl" and w[2][1][0] == "bx":
            stores, base, n, count = w[3:5], "bx", w[2][1][1], 5
        elif len(w) == 8 and all(w) and w[1] == ("mov", ["ah", "0"]) and w[2][0] == "shl" and w[2][1][0] == "ax" \
                and w[5] == ("mov", ["si", "ax"]) and w[3][0] == w[4][0] == "mov" and is_mem(w[3][1][1]):
            stores, base, n, count = w[6:8], "si", w[2][1][1], 8
        else:
            continue
        at = [re.fullmatch(rf"word ptr (DGROUP:\w+)\[{base}([+-]\d+)?\]", x[1][0]) for x in stores]
        if not all(at) or any(x[0] != "mov" for x in stores) or at[0].group(1) != at[1].group(1) \
                or int(at[0].group(2) or 0) != int(at[1].group(2) or 0) + 2:
            continue
        high, low = stores[0][1][1], stores[1][1][1]
        before = []
        if base == "bx":
            if {high, low} != {"ax", "dx"} or not dead(out, i + count, {"ax", "bx", "cx", "dx"}):
                continue
            q = [parse(x) for x in out[i - 4:i]] if i >= 4 else []
            if low == "dx":  # an add in DX (low), AX: Delphi's roles are the reverse
                if not (len(q) == 4 and all(q) and [x[0] for x in q] in (["mov", "mov", "add", "adc"], ["mov", "mov", "sub", "sbb"])
                        and [x[1][0] for x in q] == ["ax", "dx", "dx", "ax"]):
                    continue
                before = [f"\tmov\tax,{q[1][1][1]}", f"\tmov\tdx,{q[0][1][1]}", f"\t{q[2][0]}\tax,{q[2][1][1]}",
                          f"\t{q[3][0]}\tdx,{q[3][1][1]}"]
            value = ["\tmov\tcx,ax", "\tmov\tbx,dx"]
        else:
            loads = {x[1][0]: x[1][1] for x in w[3:5]}
            if set(loads) != {high, low}:
                continue
            value = [f"\tmov\tcx,{loads[low]}", f"\tmov\tbx,{loads[high]}"]
        out[i - len(before):i + count] = before + value + [
            f"\tmov\tal,{index}", "\tmov\tah,0", "\tmov\tdi,ax", f"\tshl\tdi,{n}",
            f"\tmov\t{stores[1][1][0].replace('[' + base, '[di')},cx", f"\tmov\t{stores[0][1][0].replace('[' + base, '[di')},bx"]
        hit = True
    if not hit:
        return out
    if len(re.findall(r"\bsi\b", "\n".join(out))) == 2:
        out = [x for x in out if parse(x) not in (("push", ["si"]), ("pop", ["si"]))]
    return index_through_di(out)


def long_result_compare(lines: list[str]) -> list[str]:
    """`A - B >= F()` on LongInts: Borland keeps F's result in DX:AX and computes the left side in BX:CX; Delphi moves
    the result to CX (low), BX and computes the left side in AX, DX, so the compare reads the other way."""
    mirror = {"jg": "jl", "jl": "jg", "ja": "jb", "jb": "ja", "jae": "jbe", "jbe": "jae", "jge": "jle", "jle": "jge"}
    out = list(lines)
    for i in range(1, len(out) - 9):
        w = [parse(x) for x in out[i - 1:i + 10]]
        if not (all(w[:10]) and w[0][0] == "call" and [x[0] for x in w[1:3]] == ["mov", "mov"]
                and [x[1][0] for x in w[1:3]] == ["bx", "cx"] and (w[3][0], w[4][0]) in (("add", "adc"), ("sub", "sbb"))
                and [w[3][1][0], w[4][1][0]] == ["cx", "bx"] and w[5] == ("cmp", ["dx", "bx"])
                and w[6][0] in ("jl", "jg") and w[7][0] in ("jl", "jg", "jne") and w[8] == ("cmp", ["ax", "cx"])
                and w[9][0] in mirror):
            continue
        first = mirror[w[6][0]]
        second = mirror[first]  # `jne` after `jg` branches as `jl`
        out[i:i + 9] = ["\tmov\tcx,ax", "\tmov\tbx,dx", f"\tmov\tax,{w[2][1][1]}", f"\tmov\tdx,{w[1][1][1]}",
                        f"\t{w[3][0]}\tax,{w[3][1][1]}", f"\t{w[4][0]}\tdx,{w[4][1][1]}", "\tcmp\tdx,bx",
                        f"\t{first}\t{w[6][1][0]}", f"\t{second}\t{w[7][1][0]}", "\tcmp\tax,cx",
                        f"\t{mirror[w[9][0]]}\t{w[9][1][0]}"]
        return index_through_di(out)
    return out


def _index_start(lines: list[str], end: int) -> int | None:
    """Where the computation of an indexed ES:DI address ending at line `end` starts: `add di,ax`, back to its
    `imul ax,I,k` or the load of the index it scales in AX; or `add di,dx`, back to the load of the map column."""
    def ax_start(k: int) -> int | None:
        while k >= 0 and (p := parse(lines[k])) and p[0] in ("imul", "shl", "xor", "dec", "inc", "add", "sub") and p[1][0] in ("ax", "ah"):
            if p[0] == "imul" and not p[1][1].startswith("ax,"):
                return k
            k -= 1
        p = parse(lines[k]) if k >= 0 else None
        return k if p and p[0] == "mov" and p[1][0] in ("al", "ax") and is_mem(p[1][1]) else None

    last = parse(lines[end])
    column = last == ("add", ["di", "dx"])
    if column:
        end -= 1
        last = parse(lines[end])
    les = parse(lines[end - 1])
    if last != ("add", ["di", "ax"]) or not les or les[0] != "les" or les[1][0] != "di" or "di" in regs_in(les[1][1]):
        return None
    start = ax_start(end - 2)
    if start is None or not column:
        return start
    load = parse(lines[start - 1])
    if not load or load[0] != "mov" or load[1][0] != "dx":
        return None
    return ax_start(start - 2) if load[1][1] == "ax" else start - 1


def stored_value_first(lines: list[str]) -> list[str]:
    """`P^[i].F = V` for a variable V: Borland computes the address through AX, then loads V into AX (DX:AX); Delphi
    loads V first, into DL or DX (CL or CX for a map element), or CX (low), BX for four bytes, and stores that."""
    simple = r"(?:byte|word) ptr (?:\[bp[+-]\d+\]|DGROUP:\w+(?:[+-]\d+)?)"
    out = list(lines)
    for i in range(3, len(out) - 1):
        start = _index_start(out, i - 1)
        w = [parse(x) for x in out[i:i + 4]]
        if start is None or not all(w[:2]) or w[0][0] != "mov" or not re.fullmatch(simple, w[0][1][-1]):
            continue
        reg, value = w[0][1]
        field = r"(?:byte|word) ptr es:\[di([+-]\d+)?\]"
        if reg in ("al", "ax") and w[1][0] == "mov" and w[1][1][1] == reg and re.fullmatch(field, w[1][1][0]) \
                and dead(out, i + 2, {"ax", "cx", "dx"}):
            to = ("c" if parse(out[i - 1])[1][1] == "dx" else "d") + reg[1]  # DX holds a map's column
            out[start:i + 2] = [f"\tmov\t{to},{value}"] + out[start:i] + [f"\tmov\t{w[1][1][0]},{to}"]
        elif len(w) == 4 and all(w) and [x[0] for x in w] == ["mov"] * 4 and reg == "ax" and w[1][1][0] == "dx" \
                and re.fullmatch(simple, w[1][1][1]) and [w[2][1][1], w[3][1][1]] == ["ax", "dx"] \
                and re.fullmatch(field, w[2][1][0]) and re.fullmatch(field, w[3][1][0]) \
                and dead(out, i + 4, {"ax", "bx", "cx", "dx"}):
            out[start:i + 4] = [f"\tmov\tcx,{value}", f"\tmov\tbx,{w[1][1][1]}"] + out[start:i] \
                + [f"\tmov\t{w[2][1][0]},cx", f"\tmov\t{w[3][1][0]},bx"]
    return out


def popped_compare(lines: list[str]) -> list[str]:
    """`F() > G()` on bytes: Borland compares `cmp dl,al` after `pop dx`, Delphi `cmp al,dl` with the jump turned."""
    turned = {"je": "je", "jne": "jne", "jb": "ja", "jae": "jbe", "ja": "jb", "jbe": "jae"}
    out = list(lines)
    for i in range(1, len(out) - 1):
        jump = parse(out[i + 1])
        if parse(out[i]) == ("cmp", ["dl", "al"]) and parse(out[i - 1]) == ("pop", ["dx"]) and jump and jump[0] in turned:
            out[i:i + 2] = ["\tcmp\tal,dl", f"\t{turned[jump[0]]}\t{jump[1][0]}"]
    return out


def byte_below_zero(lines: list[str]) -> list[str]:
    """`B < 0` on a Byte, never true: Borland widens and tests it, Delphi compares it in memory."""
    out: list[str] = []
    for x in lines:
        out.append(x)
        w = [parse(y) for y in out[-4:]]
        if len(w) == 4 and all(w) and w[3][0] in ("jb", "jae") and w[2] == ("or", ["ax", "ax"]) \
                and w[1] in (("mov", ["ah", "0"]), ("xor", ["ah", "ah"])) and w[0][0] == "mov" and w[0][1][0] == "al" and is_mem(w[0][1][1]):
            out[-4:-1] = [f"\tcmp\t{w[0][1][1]},0"]
    return out


def unsigned_product(lines: list[str]) -> list[str]:
    """A 16-bit product: Borland's one-operand `imul`, Delphi's `mul`; the low word is the same."""
    out = list(lines)
    for i, x in enumerate(out):
        code = parse(x)
        if code and code[0] == "imul" and len(code[1]) == 1 and (code[1][0] in WORD_REGS or code[1][0].startswith("word ptr")) \
                and (code[1][0].startswith("word ptr es:[") or dead(out, i + 1, {"dx"})):
            out[i] = x.replace("imul", "mul", 1)
    return out


def zero_extended_arg(lines: list[str]) -> list[str]:
    """A Byte passed as a LongInt: Borland pushes 0 for the high word, Delphi clears DX and pushes it."""
    out = list(lines)
    for i in range(len(out) - 3):
        w = [parse(x) for x in out[i:i + 4]]
        if all(w) and w[1] in (("mov", ["ah", "0"]), ("xor", ["ah", "ah"])) and w[2:] == [("push", ["0"]), ("push", ["ax"])] \
                and (w[0][0] == "call" or w[0][0] == "mov" and w[0][1][0] == "al" and "L" in CALLEE_PUSHES.get(_next_callee(out, i), [])) \
                and dead(out, i + 4, {"dx"}):
            out[i + 2:i + 3] = ["\txor\tdx,dx", "\tpush\tdx"]
            return zero_extended_arg(out)
    return out


def field_zero(lines: list[str]) -> list[str]:
    """`P^[i].F = 0` on a word: Delphi zeroes AX and stores it. A LongInt constant's halves stay immediates; two zeros
    side by side are two Word fields, as a LongInt zero is stored through AX before this rule."""
    constant = [bool((q := parse(x)) and q[0] == "mov" and q[1][0].startswith("word ptr es:") and q[1][1].isdigit()) for x in lines]
    k = 0
    while k < len(lines):  # LongInt constants take two stores, zeros after them are fields of their own
        zeros = constant[k] and k + 1 < len(lines) and constant[k + 1] and parse(lines[k])[1][1] == parse(lines[k + 1])[1][1] == "0"
        if zeros:
            constant[k] = constant[k + 1] = False
        k += 2 if constant[k] else 1
    out = []
    for k, x in enumerate(lines):
        q = parse(x)
        if q and q[0] == "mov" and q[1][1:] == ["0"] and re.fullmatch(r"word ptr es:\[di([+-]\d+)?\]", q[1][0]) \
                and not constant[k - 1] and not any(constant[k + 1:k + 2]) and dead(lines, k + 1, {"ax"}):
            out += ["\txor\tax,ax", f"\tmov\t{q[1][0]},ax"]
        else:
            out.append(x)
    return out


def variable_minus_ax(lines: list[str]) -> list[str]:
    """`V - X` with X in AX: Borland loads V into DX and subtracts there; Delphi moves X to DX and subtracts in AX."""
    out = list(lines)
    for i in range(len(out) - 2):
        a, b = parse(out[i]), parse(out[i + 1])
        if not (a and b and a[0] == "mov" and a[1][0] == "dx" and not regs_in(a[1][1]) & {"ax", "dx"} and b == ("sub", ["dx", "ax"])):
            continue
        c = next((parse(x) for x in out[i + 2:] if parse(x) and parse(x)[0] != "les"), None)
        at = next(k for k in range(i + 2, len(out)) if parse(out[k]) == c) if c else 0
        if c and (c[0] == "cmp" and c[1][0] == "dx" or c[0] == "mov" and c[1][1:] == ["dx"]) and dead(out, at + 1, {"ax", "dx"}):
            out[i:i + 2] = ["\tmov\tdx,ax", f"\tmov\tax,{a[1][1]}", "\tsub\tax,dx"]
            out[at + 1] = f"\tcmp\tax,{c[1][1]}" if c[0] == "cmp" else f"\tmov\t{c[1][0]},ax"
            return variable_minus_ax(out)
    return out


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
    """`jmp L` right before `L:`: left by `#pragma option -O-` (no jump optimization); Delphi emits none.
    An empty arm of a jump-table `case` is a second `jmp` after a `jmp`, which the table still names (see main): such a
    procedure is left alone."""
    if any(re.search(r"\bjmp\tword ptr cs:", x) for x in lines) and any(
            (a := parse(x)) and (b := parse(y)) and a[0] == b[0] == "jmp" for x, y in zip(lines, lines[1:])):
        return lines
    lines = [x for k, x in enumerate(lines)  # a second `jmp` after a `jmp` is unreachable
             if not ((q := parse(x)) and q[0] == "jmp" and k and (b := parse(lines[k - 1])) and b[0] == "jmp")]
    lines = [x for k, x in enumerate(lines)
             if not ((q := parse(x)) and q[0] == "jmp" and k + 1 < len(lines)
                     and (m := LABEL.match(lines[k + 1])) and q[1][0].split()[-1] == m.group(1))]
    out: list[str] = []
    for k, x in enumerate(lines):  # `jcc A; jmp B; A:` -> `j!cc B`: wasm expands it again when B is out of range
        a, b = parse(x), parse(lines[k - 1]) if k else None
        m = LABEL.match(lines[k + 1]) if k + 1 < len(lines) else None
        if a and a[0] == "jmp" and b and b[0] in INVERSE and m and b[1][0].split()[-1] == m.group(1) \
                and not m.group(1).startswith("OVER"):  # see arm_ends
            out[-1] = f"\t{INVERSE[b[0]]}\t{a[1][0].split()[-1]}"
        else:
            out.append(x)
    return out


def repeated_long_copy(lines: list[str]) -> list[str]:
    """`A = P; B = P` on LongInts: Borland loads P once (`mov ax,P+2; mov dx,P`), Delphi for each store, low word in AX."""
    out = list(lines)
    for i in range(len(out) - 5):
        w = [parse(x) for x in out[i:i + 6]]
        if not (all(w) and all(x[0] == "mov" and len(x[1]) == 2 for x in w) and {w[0][1][0], w[1][1][0]} == {"ax", "dx"}):
            continue
        src = {x[1][0]: x[1][1] for x in w[:2]}
        stores = [{x[1][1]: x[1][0] for x in pair} for pair in (w[2:4], w[4:6])]
        low = next((r for r in ("ax", "dx") if (a := split_disp(src[r])) and (b := split_disp(src["dx" if r == "ax" else "ax"]))
                    and a[0] == b[0] and b[1] == a[1] + 2), None)
        if low is None or any(set(x) != {"ax", "dx"} for x in stores) or regs_in(" ".join(src.values())) & {"ax", "dx"} \
                or not dead(out, i + 6, {"ax", "dx"}):
            continue
        high = "dx" if low == "ax" else "ax"
        out[i:i + 6] = [y for x in stores for y in (f"\tmov\tax,{src[low]}", f"\tmov\tdx,{src[high]}",
                                                    f"\tmov\t{x[low]},ax", f"\tmov\t{x[high]},dx")]
    return out


def last_if_in_loop(lines: list[str]) -> list[str]:
    """`if (C) S;` ending a loop body: Borland jumps from the test straight to the loop's top (`jcc T; S; jmp T`),
    Delphi to the `jmp` (`jcc E; S; E: jmp T`)."""
    out = list(lines)
    for i in range(1, len(out)):
        q = parse(out[i])
        if not (q and q[0] == "jmp"):
            continue
        top = q[1][0].split()[-1]
        k = i - 1
        while k > 0 and (p := parse(out[k])) and not p[0].startswith("j") and p[0] != "call":
            k -= 1
        p = parse(out[k])
        if k < i - 1 and p and p[0] in INVERSE and p[1][0].split()[-1] == top and (at := label_index(out, top)) is not None and at < k:
            name = f"{top}e{next(UNCROSS_LABELS)}"
            out[i:i] = [f"{name}:"]
            out[k] = f"\t{p[0]}\t{name}"
            return last_if_in_loop(out)
    return out


def remainder_operand(lines: list[str]) -> list[str]:
    """A remainder used as an operand (`A - X % Y`, `H * (F % W)`): Borland leaves it in DX, Delphi moves it to AX and
    back (`xchg dx,ax; mov dx,ax`). Compared with zero it is tested in AX."""
    out = []
    stores: set[int] = set()
    for k, x in enumerate(lines):
        out.append(x)
        q, n = parse(x), parse(lines[k + 1]) if k + 1 < len(lines) else None
        if q and q[0] in ("idiv", "div") and n and n[0] == "mov" and n[1][0] in ("ax", "al") \
                and not dead(lines, k + 1, {"dx"}):
            out += ["\txchg\tdx,ax", "\tmov\tdx,ax"]
        if q == ("or", ["dx", "dx"]) and k and (parse(lines[k - 1]) or ("",))[0] in ("idiv", "div") and dead(lines, k + 1, {"ax", "dx"}):
            out[-1:] = ["\txchg\tdx,ax", "\tor\tax,ax"]  # `X mod Y = 0`
        if q == ("push", ["dx"]) and k and (parse(lines[k - 1]) or ("",))[0] in ("idiv", "div") and dead(lines, k + 1, {"ax", "dx"}):
            out[-1:] = ["\txchg\tdx,ax", "\tpush\tax"]
        if q and q[0] in ("idiv", "div") and n and n[0] == "les" and k + 2 < len(lines) \
                and (s := parse(lines[k + 2])) and s[0] == "mov" and s[1][0].startswith("word ptr es:") and s[1][1] == "dx" \
                and dead(lines, k + 3, {"ax", "dx"}):  # `P^ := X mod Y`
            out.append("\txchg\tdx,ax")
            stores.add(k + 2)
        if k in stores:
            out[-1] = re.sub(r"dx$", "ax", x)
        if len(out) > 2 and x == "\tmov\tax,dx" and (a := parse(out[-2])) and a[0] == "add" and a[1][0] == "dx" \
                and (parse(out[-3]) or ("",))[0] in ("idiv", "div") and n and n[0] == "cwd":  # `(X mod Y + A) div Z`
            out[-2:] = ["\txchg\tdx,ax", f"\tadd\tax,{a[1][1]}"]
        if len(out) > 2 and q and q[0] == "mov" and q[1][1:] == ["dx"] and is_mem(q[1][0]) and (a := parse(out[-2])) \
                and a[0] == "add" and a[1][0] == "dx" and (parse(out[-3]) or ("",))[0] in ("idiv", "div") \
                and dead(lines, k + 1, {"ax", "dx"}):  # `V := X mod Y + A`
            out[-2:] = ["\txchg\tdx,ax", f"\tadd\tax,{a[1][1]}", f"\tmov\t{q[1][0]},ax"]
        if out[-2:] == ["\tmov\tdx,ax", "\tmov\tax,dx"]:  # the remainder itself, as a `case` selector
            del out[-1 if not dead(lines, k + 1, {"dx"}) else -2:]
    return out


def result_pointer(lines: list[str]) -> list[str]:
    """`F()^.Field`: the result goes straight to ES:DI, which Delphi encodes `89 C7`."""
    out = list(lines)
    for i in range(1, len(out) - 1):
        if (q := parse(out[i - 1])) and q[0] == "call" and parse(out[i]) == ("mov", ["di", "ax"]) and parse(out[i + 1]) == ("mov", ["es", "dx"]):
            out[i] = "\tdb\t89h,0C7h"
    return out


def near_table_2d(lines: list[str]) -> list[str]:
    """`Table[Row][Column]` on a byte table in the data segment, the column in DX: Borland scales the row in AX and moves
    the sum to the index register, Delphi moves the row there first. A row of six is scaled by shifts through SI."""
    out = list(lines)
    for i in range(len(out) - 3):
        w = [parse(x) for x in out[i:i + 4]]
        if not (all(w) and w[1] == ("add", ["ax", "dx"]) and w[2] == ("mov", ["di", "ax"]) and re.search(r"DGROUP:\w+(\+\d+)?\[di([+-]\d+)?\]", out[i + 3])
                and dead(out, i + 3, {"ax", "dx"})):
            continue
        if w[0][0] == "shl" and w[0][1][0] == "ax":
            scale = [f"\tshl\tdi,{w[0][1][1]}"]
        elif w[0] == ("imul", ["ax", "ax,6"]) and dead(out, i + 3, {"si"}):
            scale = ["\tshl\tdi,1", "\tmov\tsi,di", "\tshl\tdi,1", "\tdb\t01h,0F7h"]  # Delphi's `add di,si` encoding
        elif w[0][0] == "imul" and w[0][1][0] == "ax" and re.fullmatch(r"ax,\d+", w[0][1][1]):
            out[i:i + 3] = [f"\timul\tdi,{w[0][1][1]}", "\tadd\tdi,dx"]
            return near_table_2d(out)
        else:
            continue
        out[i:i + 3] = ["\tmov\tdi,ax", *scale, "\tadd\tdi,dx"]
        return near_table_2d(out)
    return out


LONG_PROCEDURE = 1000  # bytes


def unshort_jumps(lines: list[str]) -> list[str]:
    """Drop `short` from a conditional jump whose target the rewritten code may have moved out of short range: wasm then
    picks the form. In a long procedure every one goes: wasm's early passes see other distances."""
    at, offsets = 0, []
    for x in lines:
        offsets.append(at)
        at += approximate_size(x)
    labels = {m.group(1): offsets[k] for k, x in enumerate(lines) if (m := LABEL.match(x))}
    out = []
    for k, x in enumerate(lines):
        q = parse(x)
        if q and q[0] in INVERSE and q[1][0].startswith("short ") and at > LONG_PROCEDURE:
            x = x.replace("short ", "")
        elif q and q[0] in INVERSE and q[1][0].startswith("short ") \
                and abs(labels.get(q[1][0].split()[-1], offsets[k]) - offsets[k]) > SHORT_REACH:
            x = x.replace("short ", "")
        out.append(x)
    return out


def long_call_compare(lines: list[str]) -> list[str]:
    """A function's LongInt result against a constant with zero halves: Borland tests `or dx,dx`, `or ax,ax`;
    Delphi compares `cmp dx,0`, `cmp ax,0`."""
    out = list(lines)
    for i in range(1, len(out) - 4):
        w = [parse(x) for x in out[i - 1:i + 5]]
        if all(w) and (w[0][0] == "call" or w[0][0] == "sbb" and w[0][1][0] == "dx") and w[1] in (("or", ["dx", "dx"]), ("cmp", ["dx", "0"])) \
                and {w[2][0], w[3][0]} <= {"jl", "jg", "jne"} and w[4] in (("or", ["ax", "ax"]), ("cmp", ["ax", "0"])) \
                and w[5][0] in ("ja", "jb", "jae", "jbe"):
            out[i], out[i + 3] = "\tcmp\tdx,0", "\tcmp\tax,0"
    return out


def widened_store(lines: list[str]) -> list[str]:
    """A Word stored in a LongInt (`mov hi, 0; mov lo, ax`): Delphi widens it in DX first."""
    out = list(lines)
    for i in range(1, len(out) - 1):
        a, b = parse(out[i]), parse(out[i + 1])
        if not (a and b and a[0] == b[0] == "mov" and a[1][1] == "0" and b[1][1] == "ax" and is_mem(a[1][0])
                and a[1][0].startswith("word ptr")):
            continue
        high, low = split_disp(a[1][0]), split_disp(b[1][0])
        if high and low and high == (low[0], low[1] + 2) and dead(out, i + 2, {"dx"}):
            out[i:i + 2] = ["\txor\tdx,dx", out[i + 1], f"\tmov\t{a[1][0]},dx"]
            return widened_store(out)
    return out


def long_compare_pair(lines: list[str]) -> list[str]:
    """A LongInt compare whose left value Borland holds with the low word in DX (`mov dx, lo; mov ax, hi; cmp ax, ..`):
    the names change places."""
    out = list(lines)
    swap = {"ax": "dx", "dx": "ax"}
    for i in range(len(out) - 6):
        w = [parse(x) for x in out[i:i + 7]]
        if not (all(w) and [x[0] for x in w[:3]] == ["mov", "mov", "cmp"] and w[5][0] == "cmp"
                and all(x[0] in INVERSE for x in (w[3], w[4], w[6]))):
            continue
        low, high = sorted((w[0], w[1]), key=lambda x: x[1][0] == "ax")
        a, b, c, d = (split_disp(x) for x in (low[1][1], high[1][1], w[5][1][1], w[2][1][1]))
        if [low[1][0], high[1][0], w[2][1][0], w[5][1][0]] == ["dx", "ax", "ax", "dx"] and a and b and c and d \
                and b == (a[0], a[1] + 2) and d == (c[0], c[1] + 2) and dead(out, i + 6, {"ax", "dx"}):
            pair = [re.sub(r"\b(ax|dx)\b", lambda g: swap[g[1]], x) for x in out[i:i + 6]]
            out[i:i + 6] = sorted(pair[:2], key=lambda x: parse(x)[1][0] == "dx") + pair[2:]
    return out


def long_compare_order(lines: list[str]) -> list[str]:
    """A LongInt compare tests the high word with two jumps, then the low word (`cmp; jcc`). Delphi puts first the
    jump taken when the compare is true: to the label right after the low-word test (`jg T; jl F` for `> K`),
    except where that label starts the 0 of a Boolean result or a `for` loop. `@compare@` labels are long_right_first's,
    whose jumps are in order. It compares the high word with 0 as with any constant."""
    out = list(lines)
    for i in range(len(out) - 1):
        if parse(out[i]) == ("or", ["dx", "dx"]) and (parse(out[i + 1]) or ("",))[0] in ("jl", "jg"):
            out[i] = "\tcmp\tdx,0"
    for i in range(1, len(out) - 4):
        h, a, b, c, d = (parse(x) for x in out[i - 1:i + 4])
        m = LABEL.match(out[i + 4])
        if not (h and a and b and c and d and m and h[0] == "cmp" and c[0] == "cmp" and d[0].startswith("j")
                and {a[0], b[0]} == {"jl", "jg"}):
            continue
        after = parse(out[i + 5]) if i + 5 < len(out) else None
        if after == ("xor", ["ax", "ax"]) and (n := parse(out[i + 6])) and n[0] == "mov" and is_mem(n[1][0]):
            after = None  # `X := 0`, a statement
        if b[0] == "jg" and NEGATED_COMPARE and d[0] == "jb":
            continue
        if b[1][0].split()[-1] == m.group(1) and not m.group(1).endswith("@for") and not m.group(1).startswith("@compare@") and after not in (("xor", ["ax", "ax"]), ("mov", ["al", "0"])):
            out[i:i + 2] = [out[i + 1], out[i]]
    for i in range(1, len(out) - 5):  # a false exit out of short range: `jge N; jmp F; N: jg T`
        h, a, leave, b, c = (parse(out[k]) for k in (i - 1, i, i + 1, i + 3, i + 4))
        near = LABEL.match(out[i + 2])
        if h and a and leave and b and c and near and h[0] == c[0] == "cmp" and leave[0] == "jmp" and b[0] in ("jl", "jg") \
                and a[0] == {"jg": "jge", "jl": "jle"}[b[0]] and a[1][0].split()[-1] == near.group(1):
            out[i:i + 4] = [out[i + 3], *out[i:i + 3]]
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


def _add_si(lines: list[str]) -> list[str] | None:
    """`[bx+si+k]` -> `add bx,si; [bx+k]`: Delphi never uses two index registers on a far pointer. None where BX is read again."""
    out: list[str] = []
    added = False  # BX includes SI
    for i, x in enumerate(lines):
        q = parse(x)
        if q and "[bx+si" in x:
            if not added:
                out.append("\tadd\tbx,si")
            added = True
            x = x.replace("[bx+si", "[bx")
        elif added and q and "bx" in regs_in(" ".join(q[1] if q[0] not in ("mov", "les") or q[1][0] != "bx" else q[1][1:])):
            return None
        if q and q[0] in ("mov", "les") and q[1][0] == "bx" or added and dead(lines, i + 1, {"bx"}):
            added = False
        if added and (LABEL.match(x) or q and q[0].startswith("j")):
            return None
        out.append(x)
    return out


def value_in_si(lines: list[str]) -> list[str] | None:
    """A value C keeps in `_SI` across address computations (`_SI = B, A + _SI`): Borland saves SI and indexes through BX;
    Delphi keeps the value in BX and indexes through DI. None unless SI only holds values."""
    kept = set()  # the constant factor or divisor of System's LongInt routines stays in BX:CX
    for i, x in enumerate(lines):
        if (q := parse(x)) and q[0] == "call" and q[1][0].split()[-1].startswith("F_L"):
            k = i - 1
            while k >= 0 and (r := parse(lines[k])) and (r == ("xor", ["bx", "bx"]) or r[0] == "mov" and r[1][0] in ("bx", "cx")
                                                         and re.fullmatch(r"-?\d+", r[1][1])):
                k -= 1
            if any((parse(y) or ("", [""]))[1][0] == "bx" for y in lines[k + 1:i]):
                kept.update(lines[k + 1:i + 1])
    code = "\n".join(x for x in lines if parse(x) and x not in kept)
    if lines.count("\tpush\tsi") != 1 or lines.count("\tpop\tsi") != 1 or not any(re.match(r"\tmov\tsi,", x) for x in lines) \
            or re.search(r"\b(di|bl|bh|xlat)\b|\[(?!bx\+si)[^\]]*si|F_L", code):
        return None
    if "[bx+si" in code:
        if (split := _add_si(lines)) is None:
            return None
        lines = split
    if any(a == "\tmov\tsi,ax" and b.startswith("\tshl\tax,") for a, b in zip(lines, lines[1:])):
        return None  # scratch of a multiplication by shifts
    out = [x for x in lines if x not in ("\tpush\tsi", "\tpop\tsi")]
    out = [re.sub(r"\bsi\b", "bx", re.sub(r"\bbx\b", "di", x)) if parse(x) and x not in kept else x for x in out]
    for i, x in enumerate(out):  # a byte: BL. Borland's listing names SI's low half as a backquote and byte 16
        at = max((k for k in range(i) if out[k] == "\tmov\tbx,ax"), default=None)
        if x.endswith(",`\x10") and at is not None and not any(re.search(r"\bb[xlh]\b", y) for y in out[at + 1:i]):
            out[at], out[i] = "\tmov\tbl,al", x[:-2] + "bl"
    return out


def kept_bx(lines: list[str]) -> set[int]:
    """The lines where BX is no address, which Delphi keeps in BX."""
    keep = set()  # BX as a register argument (System's LongInt divide takes BX:CX) stays BX
    for k, x in enumerate(lines):
        q = parse(x)
        if q and q[0] in ("mov", "xor") and q[1][0] == "bx":
            nxt = next((r for r in map(parse, lines[k + 1:]) if r and (r[0] == "call" or "bx" in regs_in(" ".join(r[1])))), None)
            if nxt and nxt[0] == "call" and "bx" not in regs_in(" ".join(nxt[1])):
                keep.add(k)
        if q and q[0] == "mov" and q[1][0] == "bx" and (q[1][1] == "ax" or "[bx" in q[1][1]):  # a value, not an address
            use = next((j for j in range(k + 1, len(lines)) if (r := parse(lines[j])) and "bx" in regs_in(" ".join(r[1]))), None)
            if use and parse(lines[use])[1][1:] == ["bx"]:
                keep |= {k, use}
    return keep


def rename_bx(lines: list[str]) -> list[str]:
    """BX -> DI when the procedure never uses DI, BL, BH, XLAT or a BX+index address."""
    if (renamed := value_in_si(lines)) is not None:
        return renamed
    text = "\n".join(x for x in lines if parse(x))
    text = re.sub(r"\tmov\tdi,word ptr \[bp\+\d+\]\n\tadd\tdi,\d+\n\tpush\tss\n\tpush\tdi", "", text)  # enclosing_local
    if re.search(r"\b(di|bl|bh|xlat)\b|\[bx\+(si|di)", text):
        return lines
    if "\tmov\tcx,ax\n\tmov\tbx,dx" in text:
        return lines  # a LongInt held in CX:BX
    if "SYSLONGTOREAL" in text:
        return lines  # a Real's middle word
    keep = kept_bx(lines)
    return [x if not parse(x) else re.sub(r"\[bx\b", "[di", x) if k in keep else re.sub(r"\bbx\b", "di", x)
            for k, x in enumerate(lines)]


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
            line = f"\tenter\t{max(frame, size)},{q[1][1]}"
        out.append(line)
    return out


def unstored_with(lines: list[str], frame: int | None) -> list[str]:
    """A compiled frame larger than FRAME: Delphi keeps the `with` pointers in it in ES:DI alone. Drop the stores of
    those nothing reads any more, close the gaps, and lower `enter` to FRAME."""
    at = next((k for k, x in enumerate(lines) if (q := parse(x)) and q[0] == "enter"), None)
    if frame is None or at is None or (size := int(parse(lines[at])[1][0])) <= frame:
        return lines
    out = list(lines)
    left = size
    for slot in sorted({int(m[1]) for x in lines if (m := re.fullmatch(r"\tmov\tword ptr \[bp-(\d+)\],di", x))}, reverse=True):
        stores = [("mov", [f"word ptr [bp-{slot}]", "di"]), ("mov", [f"word ptr [bp-{slot - 2}]", "es"])]
        uses = {k for k, x in enumerate(out) if parse(x) and re.search(rf"\bbp\b[^\]]*-({slot}|{slot - 2})\]", x)}
        if left == frame or any(parse(out[k]) not in stores for k in uses):
            continue
        out = [re.sub(r"(\bbp\b[^\]]*-)(\d+)\]", lambda m: f"{m[1]}{int(m[2]) - 4 * (int(m[2]) > slot)}]", x)
               for k, x in enumerate(out) if k not in uses]
        left -= 4
    if left != frame:
        raise ValueError(f"FRAME {frame} is below the compiled frame {size}")
    at = next(k for k, x in enumerate(out) if (q := parse(x)) and q[0] == "enter")
    out[at] = f"\tenter\t{frame},{parse(out[at])[1][1]}"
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


def _shared_store(out: list[str], i: int, k: int) -> int | None:
    """The end of the store at label line k that Borland shares with the arm jumping there from line i, although the arm
    has only loaded AL or half the address in ES:BX; Delphi joins its arms between statements, never inside one."""
    before, first = parse(out[i - 1]) if i else None, parse(out[k + 1])
    if not before or not first:
        return None
    if before[0] == "mov" and before[1][0] == "al" and is_mem(before[1][1]) and first[0] == "mov" and first[1][1] == "al" \
            and first[1][0].startswith("byte ptr [bp-"):
        return k + 2
    if before[0] == "les" and first == ("add", ["bx", "ax"]):
        for j in range(k + 2, min(k + 2 + UNCROSS_LIMIT, len(out))):
            r = parse(out[j])
            if not r or r[0].startswith("j") or r[0] == "call":
                return None
            if r[0] == "mov" and "es:[bx" in r[1][0]:
                return j + 1
    if before[0] == "add" and before[1][0] in ("bx", "di") and first[0] == "mov" and first[1][0] in ("al", "ax") \
            and f"es:[{before[1][0]}" in first[1][1]:
        then = parse(out[k + 2])
        if then and then[0] == "mov" and then[1][1] == first[1][0] and is_mem(then[1][0]) and not regs_in(then[1][0]) - {"bp"}:
            return k + 3  # the value at the address just formed
    return None


def _own_calls(copy: list[str]) -> list[int]:
    """The calls in copy, less each string function whose result is the next argument of a later one."""
    q = [parse(x) for x in copy]
    return [n for n, r in enumerate(q) if r[0] == "call" and not (
        r[1][0].split()[-1] in STRING_CALLEES and n + 2 < len(q) and q[n + 1][0] == "lea" and q[n + 2] == ("push", ["ax"]))]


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
        skip, after = parse(out[i - 1]) if i else None, LABEL.match(out[i + 1]) if i + 1 < len(out) else None
        if skip == ("mov", ["ax", "1"]) and after and k == i + 3 and parse(out[i + 2]) == ("xor", ["ax", "ax"]):
            continue  # a comparison's `1 or 0`
        if skip == ("mov", ["al", "0"]) and after and k == i + 3 and parse(out[i + 2]) == ("mov", ["al", "1"]):
            continue  # `? 0 : 1`
        whole_arm = skip and skip[0] in INVERSE and after and skip[1][0].split()[-1] == after.group(1)  # merged entirely
        if whole_arm and i > 2 and parse(out[i - 3]) in (("mov", ["ah", "0"]), ("cbw", [])):
            whole_arm = None  # a one-label `switch` leaves for the statement after it
        if prev is None or prev[0] in ("jmp", "ret", "retf") or q[1][0].split()[-1] in STATEMENT_LABELS and not whole_arm:
            continue
        if end := _shared_store(out, i, k):
            label = f"@uncross@{next(UNCROSS_LABELS)}"
            STATEMENT_LABELS.add(label)
            following = next((r for x in out[i + 1:] if (r := parse(x))), None)
            joins = {LABEL.match(x).group(1) for x in itertools.takewhile(LABEL.match, out[end:])}
            same = following and following[0] == "jmp" and (following == parse(out[end]) or following[1][0].split()[-1] in joins)
            leave = [] if same else [f"\tjmp\t{label}"]  # the arm runs into its own jump there
            return uncross(_drop_label(out[:i] + out[k + 1:end] + leave + out[i + 1:end] + [f"{label}:"] + out[end:],
                                       q[1][0].split()[-1]))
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
                    first = min(_own_calls(copy), default=None)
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
        if ARM_CALLS and copy and parse(copy[-1])[0] == "jmp" and not LABEL.match(out[j]) \
                and (first := min(_own_calls(copy), default=None)) is not None and first < UNCROSS_LIMIT:
            # a loop's next statements up to its jump back: the arm ends with its own call
            at = [n for n in range(k + 1, j) if parse(out[n])][first] + 1
            label = f"@uncross@{next(UNCROSS_LABELS)}"
            STATEMENT_LABELS.add(label)
            return uncross(_drop_label(out[:i] + copy[:first + 1] + [f"\tjmp\t{label}"] + out[i + 1:at] + [f"{label}:"] + out[at:],
                                       q[1][0].split()[-1]))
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
        calls = [n for n, x in enumerate(copy) if parse(x)[0] == "call"]
        if copy and (parse(copy[-1])[0] in ("ret", "retf") or j < len(out) and LABEL.match(out[j]) and len(calls) > 1):
            # a longer merged tail: the arm's own statement ends at its first frame store after a call
            # (`x := F(...)`), or under `/* ARM CALLS */` at that first call; copy up to there and jump past
            # the fall-through copy
            # before a label the statements after the arm's call show as a store ahead of the next call
            stores = len(calls) > 1 and any((r := parse(x))[0] == "mov" and is_mem(r[1][0]) for x in copy[calls[0]:calls[1]])
            store = next((n for n in range(calls[0] + 1, len(copy)) if calls and parse(copy[n])[0] == "mov"
                          and re.fullmatch(r"(byte|word) ptr \[bp-\d+\]", parse(copy[n])[1][0])),
                         calls[0] if ARM_CALLS and (parse(copy[-1])[0] != "jmp" or stores) else None) if calls else None
            if store is not None and parse(copy[store])[1][1:] == ["dx"] and parse(copy[store + 1])[0] == "mov" \
                    and parse(copy[store + 1])[1][1:] == ["ax"]:
                store += 1  # both halves of a LongInt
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


def _only_arm_ends_reach(lines: list[str], k: int) -> bool:
    """Is the label at k reached only by a `jmp` that ends a statement, so by no test?"""
    name = LABEL.match(lines[k]).group(1)
    for i, x in enumerate(lines):
        if (q := parse(x)) and q[1] and q[1][0].split()[-1] == name:
            before = next((r for y in reversed(lines[:i]) if (r := parse(y)) or LABEL.match(y)), None)
            if q[0] != "jmp" or before is None or before[0].startswith("j"):
                return False
    return True


def equal_arms(lines: list[str]) -> list[str]:
    """`if (C) S; else S;`: Borland leaves `jcc L; jmp L; L:` before a single S, Delphi compiles both. The C source in
    the listing's comments shows where the else arm closes."""
    out = list(lines)
    for i in range(len(out) - 2):
        a, b, label = parse(out[i]), parse(out[i + 1]), LABEL.match(out[i + 2])
        if not (a and b and label and a[0] in INVERSE and b[0] == "jmp" and a[1][0].split()[-1] == b[1][0].split()[-1] == label.group(1)):
            continue
        depth, end = 0, None
        for k in range(i + 3, len(out)):
            text = out[k].split(";", 1)[1].split("/*")[0] if out[k].lstrip().startswith(";") else ""
            if "{" in text or "}" in text:
                for c in re.sub(r"\}\s*else\s*\{", "", text):
                    depth += (c == "{") - (c == "}")
                if depth < 0:
                    end = k
                    break
        if end is None or any(LABEL.match(x) for x in out[i + 3:end]):
            continue
        body = [x for x in out[i + 3:end] if parse(x)]
        after = f"@arms@{next(UNCROSS_LABELS)}"
        STATEMENT_LABELS.add(after)
        return equal_arms(out[:i + 1] + body + [f"\tjmp\t{after}"] + out[i + 2:end] + [f"{after}:"] + out[end:])
    return out


def passes_arm(lines: list[str], start: int, end: int) -> bool:
    """Whether an arm of a `switch` lies between the lines, apart from the arms of a `switch` that itself starts there."""
    nested = {x.split("cs:")[1].split("[")[0] for x in lines[start:end] if "\tjmp\tword ptr cs:" in x}
    arms, table = set(), ""
    for x in lines:
        if m := re.match(r"(\S+)\tlabel\tword", x):
            table = m[1]
        elif x.startswith("\tdw\t") and table not in nested:
            arms.add(x.split("\t")[2])
    return any(x.rstrip(":") in arms for x in lines[start:end])


OVER_LABEL = re.compile(r"OVER\d+_\d+:")  # `arm_ends` moved the test before it from the label that follows


def switch_tail_copies(lines: list[str]) -> list[str]:
    """A `switch` arm that ends in a `jmp` into another arm: Borland merged their equal last statements; Delphi compiles
    each arm in full."""
    out = list(lines)
    used = {r[1][0].split()[-1] for x in out if (r := parse(x)) and r[1]}
    dispatch = next((i for i, x in enumerate(out) if "\tjmp\tword ptr cs:" in x), len(out))
    entries = [i for i, x in enumerate(out) if i > dispatch and (m := LABEL.match(x)) and m.group(1) not in used
               and not OVER_LABEL.match(out[i - 1])]
    for i, x in enumerate(out):
        q = parse(x)
        if not (entries and i > entries[0] and q and q[0] == "jmp" and not q[1][0].startswith("word ptr")):
            continue
        k = label_index(out, q[1][0].split()[-1])
        if k is None or k in entries or not entries[0] < k or sum(e < i for e in entries) == sum(e < k for e in entries):
            continue
        if any("\tjmp\tword ptr cs:" in y for y in out[i:k]) and (parse(out[k + 1]) or ("",))[0] == "jmp" and not passes_arm(out, i, k):
            # an inner statement's jump, over a `switch` of its own, to its arm's end
            continue
        before = next((r for y in reversed(out[:k]) if (r := parse(y)) or LABEL.match(y)), None)
        body = []
        for y in out[k + 1:]:
            if m := LABEL.match(y):
                body.append(f"\tjmp\t{m.group(1)}")
                break
            body.append(y)
            if (r := parse(y)) and r[0].startswith(("j", "ret")):
                break
        if before and (not before[0].startswith(("j", "ret")) or _only_arm_ends_reach(out, k)) and body and (r := parse(body[-1])) and r[0] == "jmp" and len(body) <= UNCROSS_LIMIT:
            copied = out[:i] + body + out[i + 1:]
            if before[0].startswith(("j", "ret")):  # an arm's own label, in the jump table
                return switch_tail_copies(copied)
            return switch_tail_copies(_drop_label(copied, q[1][0].split()[-1]))
    return out


def pair_copy_names(lines: list[str]) -> list[str]:
    """A LongInt or pointer copied and compared with its low word in DX (`mov dx, [m]; mov ax, [m+2]; mov [t], dx;
    mov [t+2], ax; cmp ax, ..`): Delphi's low word is AX. Swaps the names up to where neither is read again."""
    out, swap = list(lines), {"ax": "dx", "dx": "ax"}
    for i in range(len(out) - 3):
        a, b = parse(out[i]), parse(out[i + 1])
        if not (a and b and a[0] == b[0] == "mov" and len(a[1]) == len(b[1]) == 2 and a[1][0] == "dx" and b[1][0] == "ax"
                and is_mem(a[1][1]) and (low := split_disp(a[1][1])) and split_disp(b[1][1]) == (low[0], low[1] + 2)):
            continue
        k = i + 2
        while k < len(out) and not dead(out, k, {"ax", "dx"}):
            q = parse(out[k])
            if q is None and not LABEL.match(out[k]):
                k += 1  # a comment
                continue
            jump = q[1][0].split()[-1] if q and q[0] in ("je", "jne", "jz", "jnz") else None
            if LABEL.match(out[k]) or q is None or not (
                    jump and (at := label_index(out, jump)) is not None and dead(out, at, {"ax", "dx"})
                    or q[0] == "mov" and is_mem(q[1][0])
                    or q[0] == "cmp" and q[1][0] in swap and is_mem(q[1][1])):
                k = 0
                break
            k += 1
        if k:
            out[i:k] = [re.sub(r"\b(ax|dx)\b", lambda g: swap[g.group(1)], x) for x in out[i:k]]
    return out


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


def long_field_names(lines: list[str]) -> list[str]:
    """`P^.F := P^.F - P^.G` on LongInts, or on globals: Borland may compute it in DX:low and AX:high, Delphi in AX:low and DX:high."""
    out = list(lines)
    for i in range(len(out) - 5):
        w = [parse(x) for x in out[i:i + 6]]
        if all(w) and [x[0] for x in w] in (["mov", "mov", "sub", "sbb", "mov", "mov"], ["mov", "mov", "add", "adc", "mov", "mov"]) \
                and [x[1][0] for x in w[:4]] == ["dx", "ax"] * 2 and [x[1][1] for x in w[4:]] == ["dx", "ax"] \
                and any(all(kind in o for o in operands) for kind, operands in (
                    ("es:[", (w[0][1][1], w[4][1][0])), ("DGROUP:", (w[0][1][1], w[2][1][1], w[4][1][0])))) \
                and not any(regs_in(o) & {"ax", "dx"} for x in w for o in x[1] if is_mem(o)) and dead(out, i + 6, {"ax", "dx"}):
            swap = {"ax": "dx", "dx": "ax"}
            out[i:i + 6] = [re.sub(r"\b(ax|dx)\b", lambda g: swap[g[1]], x) for x in out[i:i + 6]]
    return out


def store_tail(lines: list[str]) -> list[str]:
    """A forward `jmp L` where L opens with frame stores of registers (`mov [bp-n], r`) set before
    the label: Pascal cannot carry a register across a join, so this is Borland merging each arm's
    `Result := ...` store. Delphi stores in every arm and jumps past the stores. A store through ES the arms loaded
    is the same."""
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
        if not stores and j < len(out):  # `P^.F := X` whose pointer was loaded before the label
            tail = out[j:j + 2]
            if (r := parse(tail[0])) and r[0] == "mov" and r[1][0] == "ax" and is_mem(r[1][1]) and "es:" not in r[1][1] and len(tail) == 2 \
                    and (w := parse(tail[1])) and w[0] == "mov" and re.match(r"word ptr es:\[(?:bx|di)", w[1][0]) and w[1][1:] == ["ax"]:
                stores, j = tail, j + 2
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


def first_field(lines: list[str]) -> list[str]:
    """The first field of a record whose pointer BX already holds: Borland saves ES and reloads the pointer in SI, the
    offset being 0; Delphi reads it through the held pointer."""
    out = list(lines)
    i = 0
    while i + 4 < len(out):
        i += 1
        held = parse(out[i - 1])
        if parse(out[i]) != ("push", ["es"]) or not held or held[0] != "les" or held[1][0] not in ("bx", "di"):
            continue
        end = next((k for k in range(i + 1, min(i + 6, len(out))) if parse(out[k]) == ("pop", ["es"])), None)
        load = out[i - 1].replace(f"\t{held[1][0]},", "\tsi,")
        if end is None or load not in out[i + 1:end] or any(
                (r := parse(x)) is None or r[0] in ("call", "push") or held[1][0] in regs_in(" ".join(r[1])) for x in out[i + 1:end]):
            continue
        out[i:end + 1] = [x.replace("es:[si]", f"es:[{held[1][0]}]") for x in out[i + 1:end] if x != load]
    if len(out) < len(lines) and not any("si" in regs_in(x) for x in out if parse(x) and parse(x) not in (("push", ["si"]), ("pop", ["si"]))):
        out = [x for x in out if parse(x) not in (("push", ["si"]), ("pop", ["si"]))]
    return out


def long_test(lines: list[str]) -> list[str]:
    """`A - B != 0` on LongInt fields: Borland forms the difference in AX:DX, Delphi in DX:AX.

    A LongInt function result tested against 0 differs only in the encoding of `or ax,dx`."""
    out = list(lines)
    for i in range(1, len(out)):
        if parse(out[i]) == ("or", ["ax", "dx"]) and (q := parse(out[i - 1])) and q[0] == "call":
            out[i] = "\tdb\t09h,0D0h"
    for i in range(len(out) - 5):
        w = [parse(x) for x in out[i:i + 6]]
        if all(w) and w[4] == ("or", ["dx", "ax"]) and w[5][0] in ("je", "jne") and {w[0][0], w[1][0]} == {"mov"} \
                and {w[0][1][0], w[1][1][0]} == {"ax", "dx"} and w[2][0] == "sub" and w[3][0] == "sbb" \
                and w[2][1][0] == "dx" and w[3][1][0] == "ax" and not {"ax", "dx"} & regs_in(" ".join(q[1][1] for q in w[:4])) \
                and dead(out, i + 6, {"ax", "dx"}):
            low, high = (next(q[1][1] for q in w[:2] if q[1][0] == r) for r in ("dx", "ax"))
            out[i:i + 5] = [f"\tmov\tax,{low}", f"\tmov\tdx,{high}", f"\tsub\tax,{w[2][1][1]}", f"\tsbb\tdx,{w[3][1][1]}", "\tdb\t09h,0D0h"]  # or ax,dx
    return out


def scale_by_six(lines: list[str]) -> list[str]:
    """A value times six or three, `imul ax, X, 6` in Borland's code; Delphi always shifts, through SI (see times_six)."""
    out = list(lines)
    for i, x in enumerate(lines):
        q = parse(x)
        if q and q[0] == "imul" and q[1][0] == "ax" and len(q[1]) == 2 and (m := re.fullmatch(r"(.+),([36])", q[1][1])) \
                and dead(lines, i + 1, {"si"}):
            load = [] if m[1] == "ax" else [f"\tmov\tax,{m[1]}"]
            double = ["\tshl\tax,1"] if m[2] == "6" else []
            out[i] = "\n".join([*load, *double, "\tmov\tsi,ax", "\tshl\tax,1", "\tdb\t01h,0F0h"])
    return "\n".join(out).split("\n")


def part_value(lines: list[str]) -> list[str]:
    """`value_in_si` for a value kept in C's `_SI` by a static routine that `inline_parts` put in its caller."""
    out = list(lines)
    if "\tpush\tsi" in out:
        return out
    for i, x in enumerate(out):
        if not re.match(r"\tmov\tsi,word ptr", x):
            continue
        use = next((k for k in range(i + 1, len(out)) if (q := parse(out[k])) and "si" in regs_in(" ".join(q[1]))), None)
        if use and parse(out[use])[1][1:] == ["si"] and not any("bx" in regs_in(y) for y in out[i:use] if parse(y)):
            out[i], out[use] = (re.sub(r"\bsi\b", "bx", out[k]) for k in (i, use))
    for i, x in enumerate(out):  # computed in AX
        if x == "\tmov\tsi,ax" and (use := next((k for k in range(i + 1, len(out)) if (q := parse(out[k])) and "si" in regs_in(" ".join(q[1]))), None)) \
                and parse(out[use]) == ("cmp", ["ax", "si"]) and not any("bx" in regs_in(y) for y in out[i:use] if parse(y)):
            out[i], out[use] = "\tmov\tbx,ax", "\tcmp\tax,bx"
    for i, x in enumerate(out):  # a byte: BL
        at = max((k for k in range(i) if out[k] == "\tmov\tsi,ax"), default=0)
        if x.endswith(",`\x10") and at > 1 and out[at - 1] in ("\txor\tah,ah", "\tmov\tah,0") and out[at - 2].startswith("\tmov\tal,") \
                and not any(re.search(r"\bb[xlh]\b", y) for y in out[at + 1:i]):
            out[at - 2:at + 1], out[i] = [out[at - 2].replace("al,", "bl,", 1), "", ""], x[:-2] + "bl"
    return [x for x in out if x]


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
        plain = i > 0 and re.fullmatch(r"\tles\tdi,dword ptr DGROUP:\w+", out[i - 1]) is not None
        if plain and not uses:
            return unspilled_with([x for k, x in enumerate(out) if k not in (i, i + 1)])
        if not uses or any(parse(out[k]) != reload for k in uses):
            continue
        span = range(i + 2, uses[-1])
        if any(not (q := parse(out[k])) or q[0] == "call"  # a label parses as None
               or (q != reload and q[1] and q[1][0] in ("di", "es")) for k in span if out[k].strip()
               and not out[k].lstrip().startswith(";")):
            continue
        body = [parse(x) for x in out[i + 2:] if x.strip() and not x.lstrip().startswith(";")]
        body = body[:next((k for k, q in enumerate(body) if not q or q[0] in ("call", "ret", "retf")), len(body))]
        if not plain and not any(q[0].startswith("j") and q[0] != "jmp" for q in body):
            continue  # a straight-line with body keeps the spill (test_with_temporary_from_indexed_global)
        return [x for k, x in enumerate(out) if k not in (i, i + 1, *uses)]
    return out


def indexed_long_store(lines: list[str]) -> list[str]:
    """`P^[i] := V` for a LongInt V: Borland computes the index in AX, then loads V into AX:DX;
    Delphi loads V into CX:BX first (`mov cx, V; mov bx, V+2`) and stores CX:BX.
    Matches `<I into AX>; les di, P; add di, ax; mov ax, V; mov dx, V+2; mov es:[di+a], ax; mov es:[di+a+2], dx`
    with AX, DX, CX and BX dead after."""
    out = list(lines)
    for i in range(1, len(out) - 5):
        q = [parse(x) for x in out[i:i + 6]]
        if not all(q) or [x[0] for x in q] != ["les", "add", "mov", "mov", "mov", "mov"]:
            continue
        v = re.fullmatch(r"word ptr \[bp([+-]\d+)\]", q[2][1][1])
        s = re.fullmatch(r"word ptr es:\[di([+-]\d+)?\]", q[4][1][0])
        if not (v and s and q[0][1][0] == "di" and q[1][1] == ["di", "ax"] and q[2][1][0] == "ax"
                and q[3][1] == ["dx", f"word ptr [bp{int(v.group(1)) + 2:+d}]"] and q[4][1][1] == "ax"
                and q[5][1] == [f"word ptr es:[di{int(s.group(1) or 0) + 2:+d}]", "dx"]
                and dead(out, i + 6, {"ax", "dx", "cx", "bx"})):
            continue
        k = i
        while k and (r := parse(out[k - 1])) and r[0] in ("xor", "shl", "cbw", "imul", "dec", "inc") \
                and not any(regs_in(o) & {"cx", "bx", "dx"} for o in r[1]):
            k -= 1
        first = parse(out[k - 1]) if k else None
        if k < i and first and first[0] == "mov" and first[1][0] in ("al", "ax") and not regs_in(first[1][1]) - {"bp"}:
            out[k - 1:i + 6] = [f"\tmov\tcx,{q[2][1][1]}", f"\tmov\tbx,{q[3][1][1]}", *out[k - 1:i + 2],
                                f"\tmov\t{q[4][1][0]},cx", f"\tmov\t{q[5][1][0]},bx"]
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
        elif all(q) and q[0][0] == "shl" and q[0][1][0] == "ax" and q[1][0] == "add" and q[1][1][0] == "ax" \
                and q[1][1][1].startswith("offset DGROUP") and q[2:] == [("push", ["ds"]), ("push", ["ax"])] \
                and (load := parse(out[i - 1])) and dead(out, i + 4, {"ax", "di"}):  # rows of a power of two
            if load[0] == "mov" and load[1][0] == "ax" and is_mem(load[1][1]):
                out[i - 1] = f"\tmov\tdi,{load[1][1]}"
                move = []
            elif load[0] in ("inc", "dec") or load == ("xor", ["ah", "ah"]):
                move = ["\tmov\tdi,ax"]
            else:
                continue
            out[i:i + 4] = [*move, f"\tshl\tdi,{q[0][1][1]}", f"\tadd\tdi,{q[1][1][1]}", "\tpush\tds", "\tpush\tdi"]
            return near_element_arg(out)
        elif i > 2 and all(q) and q[0][0] == "imul" and q[0][1][0] == "ax" and "," in q[0][1][1] and q[1][0] == "lea" \
                and q[1][1][0] == "dx" and q[2:] == [("add", ["ax", "dx"]), ("push", ["ax"])] \
                and (seg := i - 3 if parse(out[i - 1])[0] == "cbw" else i - 2) >= 0 and parse(out[seg]) == ("push", ["ss"]) \
                and parse(out[seg + 1])[0] == "mov" and dead(out, i + 4, {"ax", "dx", "di"}):  # the segment pushed first
            out[seg:i + 4] = [*out[seg + 1:i], f"\timul\tdi,{q[0][1][1]}", "\tlea\tdi," + q[1][1][1].replace("[bp", "[bp+di"), "\tpush\tss", "\tpush\tdi"]
            return near_element_arg(out)
        elif i + 4 < len(out) and all(q) and q[0][0] == "imul" and q[0][1][0] == "ax" and "," in q[0][1][1] and q[1][0] == "lea" \
                and q[1][1][0] == "dx" and q[2] == ("add", ["ax", "dx"]) and q[3] == ("push", ["ss"]) \
                and parse(out[i + 4]) == ("push", ["ax"]) and dead(out, i + 5, {"ax", "dx", "di"}):  # rows in the frame
            out[i:i + 5] = [f"\timul\tdi,{q[0][1][1]}", "\tlea\tdi," + q[1][1][1].replace("[bp", "[bp+di"), "\tpush\tss", "\tpush\tdi"]
    return out


def indexed_far_arg(lines: list[str]) -> list[str]:
    """A far-pointer field plus an offset (AX or a constant) pushed as an argument, built in a
    temporary t (`mov t,es:[r+k]; add t,x; push es:[r+k+2]; push t`) -> Delphi's
    `les r,es:[r+k]; add r,x; push es; push r` when t is dead. Only follows a
    `les r,[bp±n]` or `les r,G` (a global), so a later use of the pointer reloads it. With two indexes, `&P^.T[i][j]`,
    Delphi computes j's offset first, into DX, then i's."""
    out = list(lines)

    def index_from(i: int) -> int:  # past `mov al|ax,cell; [cbw|cwde;] [shl|imul ax,n]`, or i
        w = [parse(x) or ("", [""]) for x in out[i:i + 3]] + [("", [""])] * 3
        if w[0][0] != "mov" or w[0][1][0] not in ("al", "ax") or not re.fullmatch(r"(byte|word) ptr \[bp[+-]\d+\]", w[0][1][1]):
            return i
        n = 1 + (w[1][0] == "cbw")
        return i + n + (w[n][0] in ("shl", "imul") and w[n][1][0] == "ax")

    for i in range(len(out) - 8):
        les = index_from(i)
        q = [parse(x) for x in out[les:les + 3]]
        if les == i or len(q) < 3 or not all(q) or [x[0] for x in q] != ["les", "mov", "add"] or q[2][1] != ["dx", "ax"]:
            continue
        r, end = q[0][1][0], index_from(les + 3)
        m = re.fullmatch(rf"word ptr es:\[{r}\+(\d+)\]", q[1][1][1]) if r in ("bx", "di") and q[1][1][0] == "dx" else None
        if m and end > les + 3 and [parse(x) for x in out[end:end + 3]] == [
                ("add", ["dx", "ax"]), ("push", [f"word ptr es:[{r}+{int(m[1]) + 2}]"]), ("push", ["dx"])] \
                and dead(out, end + 3, {"ax", "dx", r, "es"}):
            out[i:end + 3] = [*out[les + 3:end], "\tmov\tdx,ax", *out[i:les + 1], f"\tles\t{r},dword ptr es:[{r}+{m[1]}]",
                              f"\tadd\t{r},ax", f"\tadd\t{r},dx", "\tpush\tes", f"\tpush\t{r}"]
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
    # `&(G - 2)[i]` or `G[i].F`, a global pointer: `mov t,G; add t,ax; add|sub t,k; push G+2; push t`
    for i in range(len(out) - 4):
        q = [parse(x) for x in out[i:i + 5]]
        if not all(q) or [x[0] for x in q] != ["mov", "add", q[2] and q[2][0], "push", "push"] \
                or q[2][0] not in ("add", "sub") or q[0][1][1].removeprefix("word ptr DGROUP:") not in FAR_GLOBALS:
            continue
        t, g = q[0][1][0], split_disp(q[0][1][1])
        if t in ("dx", "bx") and q[1][1] == [t, "ax"] and q[2][1][0] == t and re.fullmatch(r"\d+", q[2][1][1]) \
                and g and split_disp(q[3][1][0]) == (g[0], g[1] + 2) and q[4][1] == [t] and dead(out, i + 5, {"ax", "dx", "bx", "di", "es"}):
            k = int(q[2][1][1]) * (1 if q[2][0] == "add" else -1) & 0xFFFF
            out[i:i + 5] = [f"\tles\tdi,d{q[0][1][1]}", "\tadd\tdi,ax", f"\tdb\t81h,0C7h,{k & 0xFF},{k >> 8}", "\tpush\tes",
                            "\tpush\tdi"]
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
    return out


def with_copy(body: list[str], part: bool = False) -> list[str]:
    """`With = P;` in the C source, a `with P^` temporary: Delphi copies P through ES:DI where an assignment goes
    through DX:AX. body ends with Borland's code for the statement."""
    q = [parse(y) for y in body[-5:]]
    if part and len(q) == 5 and all(q) and [y[0] for y in q] == ["mov", "mov", "add", "mov", "mov"] and re.fullmatch(r"\d{3,}", q[2][1][1]):  # `with P^.F`
        low = q[2][1][0]
        load, store = {y[1][0]: y[1][1] for y in q[:2]}, {y[1][1]: y[1][0] for y in q[3:]}
        high = next((x for x in load if x != low), "")
        ends = [split_disp(x) for x in (load.get(low, ""), load.get(high, ""), store.get(low, ""), store.get(high, ""))]
        if all(ends) and ends[1] == (ends[0][0], ends[0][1] + 2) and ends[3] == (ends[2][0], ends[2][1] + 2):
            return body[:-5] + [f"\tles\tbx,d{load[low]}", f"\tadd\tbx,{q[2][1][1]}", f"\tmov\t{store[low]},bx", f"\tmov\t{store[high]},es"]
    q = q[-4:]
    if len(q) < 4 or not all(q) or [y[0] for y in q] != ["mov"] * 4 or [y[1][0] for y in q[:2]] != ["ax", "dx"] \
            or [y[1][1] for y in q[2:]] != ["ax", "dx"]:
        return body
    high, low, to_high, to = (split_disp(y) for y in (q[0][1][1], q[1][1][1], q[2][1][0], q[3][1][0]))
    if not (high and low and to and to_high and high == (low[0], low[1] + 2) and to_high == (to[0], to[1] + 2)):
        return body
    return body[:-4] + [f"\tles\tbx,d{q[1][1][1]}", f"\tmov\t{q[3][1][0]},bx", f"\tmov\t{q[2][1][0]},es"]


def long_add_element(lines: list[str]) -> list[str]:
    """`V := V + A[I]` on frame LongInts: Borland computes the index first and holds V's low word in DX; Delphi loads V
    into DX:AX, then the index."""
    out = list(lines)
    swap = {"ax": "dx", "dx": "ax"}
    for i in range(len(out) - 6):
        k = i
        while k < len(out) and (q := parse(out[k])) and q[0] in ("mov", "shl") and q[1][0] == "di" and not regs_in(q[1][1]) - {"bp"}:
            k += 1
        w = [parse(x) for x in out[k:k + 6]]
        if k == i or len(w) < 6 or not all(w) or [x[0] for x in w] not in (["mov", "mov", "add", "adc", "mov", "mov"],
                                                                            ["mov", "mov", "sub", "sbb", "mov", "mov"]):
            continue
        if [w[0][1][0], w[1][1][0], w[2][1][0], w[3][1][0], w[4][1][1], w[5][1][1]] == ["dx", "ax", "dx", "ax", "dx", "ax"] \
                and all(re.fullmatch(r"word ptr \[bp-\d+\]", x[1][1]) for x in w[:2]) and "bp+di" in w[2][1][1] \
                and dead(out, k + 6, {"ax", "dx"}):
            code = [re.sub(r"\b(ax|dx)\b", lambda g: swap[g[1]], x) for x in out[k:k + 6]]
            out[i:k + 6] = code[:2] + out[i:k] + code[2:]
    return out


def field_index_first(lines: list[str]) -> list[str]:
    """`P^.Table^[I]`: Borland loads I after P or after the table's address; Delphi loads it before it follows the pointers."""
    out = list(lines)
    for i in range(len(out) - 3):
        w = [parse(x) for x in out[i:i + 4]]
        if not all(w) or w[0][0] != "les" or w[0][1][0] != "di" or w[3] != ("add", ["di", "ax"]):
            continue
        table, index = (1, 2) if w[1][0] == "les" else (2, 1)
        if w[table][0] == "les" and w[table][1][0] == "di" and "es:[di" in w[table][1][1] and w[index][0] in ("mov", "imul") \
                and w[index][1][0] == "ax" and not regs_in(" ".join([w[0][1][1], *w[index][1][1:]])) - {"bp"}:
            out[i:i + 3] = [out[i + index], out[i], out[i + table]]
    return out


def element_copy(lines: list[str]) -> list[str]:
    """`A^[I] := B^[I]` on four-byte elements: Borland loads the element into DX:AX and forms the store's address in SI;
    Delphi holds the element in BX:CX and forms both addresses in ES:DI."""
    out, copies = [], []
    i = 0
    while i < len(lines):
        byte = i + 5 < len(lines) and parse(lines[i + 5]) == ("mov", ["bh", "0"])  # a byte index, zero-extended
        w = [parse(x) for x in lines[i:i + 10 + byte]]
        i += 1
        scale = "imul" if len(w) == 10 + byte and w[-5] and w[-5][0] == "imul" else "shl"
        if len(w) == 10 + byte and all(w) and [x[0] for x in w] == ["les", "add", "mov", "mov", "mov", *["mov"] * byte, scale, "les", "add", "mov", "mov"] \
                and w[1][1] == ["bx", "ax"] and w[4][1][0] == ("bl" if byte else "bx") and w[-5][1][0] == "bx" and w[-3][1] == ["si", "bx"]:
            loads = {x[1][0]: x[1][1] for x in w[2:4]}
            stores = {x[1][1]: x[1][0] for x in w[-2:]}
            if set(loads) == set(stores) == {"ax", "dx"} and all("es:[bx" in x for x in loads.values()) and all("es:[si" in x for x in stores.values()):
                copies.append([f"\tles\tdi,{w[0][1][1]}", "\tadd\tdi,ax", f"\tmov\tcx,{loads['dx']}".replace("[bx", "[di"),
                               f"\tmov\tbx,{loads['ax']}".replace("[bx", "[di"), f"\tmov\ta{'l' if byte else 'x'},{w[4][1][1]}",
                               *["\txor\tah,ah"] * byte, f"\t{scale}\tax,{w[-5][1][1].replace('bx', 'ax')}", f"\tles\tdi,{w[-4][1][1]}", "\tadd\tdi,ax", f"\tmov\t{stores['dx']},cx".replace("[si", "[di"),
                               f"\tmov\t{stores['ax']},bx".replace("[si", "[di")])
                out.append(f"@element@{len(copies) - 1}:")
                i += 9 + byte
                continue
        out.append(lines[i - 1])
    saves = (("push", ["si"]), ("pop", ["si"]))
    if not copies or any("si" in regs_in(x) for x in out if parse(x) and parse(x) not in saves):
        return lines
    rename = switch_dispatch if any("\tjmp\tword ptr cs:" in x for x in out) else rename_bx
    out = rename([x for x in out if parse(x) not in saves])  # the copies use DI and BX, so rename around them
    return [y for x in out for y in (copies[int(x.split("@")[2][:-1])] if x.startswith("@element@") else [x])]


def word_element_copy(lines: list[str]) -> list[str]:
    """`P^[I].F := P^[J].F` on words: Borland keeps the value in AX and I's offset in DX, Delphi the other way round.
    The low word of a LongInt sum moves to DX first."""
    out, swap = list(lines), {"ax": "dx", "dx": "ax"}
    for i in range(len(out) - 4):
        w = [parse(x) for x in out[i:i + 5]]
        summed = w[0] and w[0][0] in ("adc", "sbb") and w[0][1][0] == "dx"
        if all(w) and [x[0] for x in w[1:]] == ["imul", "les", "add", "mov"] \
                and (summed or w[0][0] == "mov" and w[0][1][0] == "ax" and "es:[di" in w[0][1][1]) and w[1][1][0] == "dx" \
                and w[3][1] == ["di", "dx"] and "es:[di" in w[4][1][0] and w[4][1][1] == "ax" \
                and not {"ax", "dx"} & regs_in(w[1][1][1]) and dead(out, i + 5, {"ax", "dx"}):
            start = i + bool(summed)
            out[start:i + 5] = ["\tmov\tdx,ax"] * bool(summed) + [re.sub(r"\b(ax|dx)\b", lambda g: swap[g.group(1)], x) for x in out[start:i + 5]]
    return out


def long_add_fields(lines: list[str]) -> list[str]:
    """`Q^.A := Q^.A + P^.B` on LongInts: Borland holds the sum's low word in DX, Delphi in AX. Where P is Q, its pointer
    is still in ES:DI for the store."""
    out = list(lines)
    swap = {"ax": "dx", "dx": "ax"}
    for i in range(len(out) - 6):
        w = [parse(x) for x in out[i:i + 8]]
        size = 8 if len(w) == 8 and w[5] and w[5][0] == "les" else 7
        w = w[:size]
        if all(w) and [x[0] for x in w] in (["mov", "mov", "les", op, carry, *["les"] * (size - 7), "mov", "mov"] for op, carry in (("add", "adc"), ("sub", "sbb"))) \
                and [w[k][1][0] for k in range(size - 2)] == ["dx", "ax", "di", "dx", "ax", "di"][:size - 2] and [x[1][1] for x in w[-2:]] == ["dx", "ax"] \
                and all("es:[di" in x for x in (w[0][1][1], w[1][1][1], w[3][1][1], w[4][1][1], w[-2][1][0], w[-1][1][0])) \
                and dead(out, i + size, {"ax", "dx"}):
            out[i:i + size] = [re.sub(r"\b(ax|dx)\b", lambda g: swap[g[1]], x) for x in out[i:i + size]]
    return out


def stacked_long_store(lines: list[str]) -> list[str]:
    """A LongInt kept on the stack while its destination's index is computed: Borland pushes and pops the low word
    first (`push ax; push dx; ..; pop ax; mov hi, ax; pop ax; mov lo, ax`), Delphi the high word."""
    out = list(lines)
    for i in range(len(out) - 1):
        if parse(out[i]) != ("push", ["ax"]) or parse(out[i + 1]) != ("push", ["dx"]):
            continue
        depth = 0
        for k in range(i + 2, len(out) - 3):
            q = parse(out[k])
            if q is None and LABEL.match(out[k]) or q and q[0].startswith(("j", "ret")):
                break
            if q and q[0] == "pop" and not depth:
                a, b, c = (parse(x) for x in out[k + 1:k + 4])
                if a and b and c and q[1] == b[1] == ["ax"] and a[0] == c[0] == "mov" and b[0] == "pop" and a[1][1] == c[1][1] == "ax" \
                        and (high := split_disp(a[1][0])) and (low := split_disp(c[1][0])) and high == (low[0], low[1] + 2) \
                        and dead(out, k + 4, {"ax", "dx"}):
                    out[k:k + 4] = ["\tpop\tax", "\tpop\tdx", out[k + 3], f"\tmov\t{a[1][0]},dx"]
                    out[i], out[i + 1] = out[i + 1], out[i]
                break
            if q:
                callee = q[1][0].split()[-1] if q[0] == "call" else ""
                depth += (q[0] == "push") - (q[0] == "pop") - len(CALLEE_PUSHES.get(callee, ()))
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


def unthread_arm(lines: list[str]) -> list[str]:
    """A `case` arm that ends in a nested `if` chain or `case`: Borland points the inner jumps at the outer exit X and
    leaves an unreachable `jmp X` behind the last of them. Delphi's inner jumps reach that `jmp`."""
    out = list(lines)
    used = {r[1][0].split()[-1] for x in out if (r := parse(x)) and r[1]}
    # `if A then case .. end else ..`: the second `jmp X` ends the then-part, the first one its nested `case`
    for i in range(len(out) - 2):
        q, r, m = parse(out[i]), parse(out[i + 1]), LABEL.match(out[i + 2])
        if not (q and r and m and q[0] == r[0] == "jmp" and q[1][0].split()[-1] == r[1][0].split()[-1] and m.group(1) in used):
            continue
        table = next((k for k in range(i, -1, -1) if re.search(r"\bjmp\tword ptr cs:", out[k])), None)
        test = next((k for k in range(table, -1, -1) if (t := parse(out[k])) and t[0] == "ja"), None) if table is not None else None
        if test is None or parse(out[test])[1][0].split()[-1] != q[1][0].split()[-1]:
            continue
        label = f"@unthread@{next(UNCROSS_LABELS)}"
        for k in range(test, i):
            if (t := parse(out[k])) and t[0].startswith("j") and t[1][0].split()[-1] == q[1][0].split()[-1]:
                out[k] = f"\t{t[0]}\t{label}"
        out[i] = f"{label}:"
    arm = None  # the last label only the jump table names
    i = 0
    while i + 1 < len(out):
        m, q = LABEL.match(out[i]), parse(out[i])
        if m and m.group(1) not in used:
            arm = i
        if arm is not None and q and q[0] == "jmp" and not q[1][0].startswith("word ptr") and (b := parse(out[i + 1])) \
                and b[0] == "jmp" and b[1][0].split()[-1] == q[1][0].split()[-1]:
            inner = [k for k in range(arm + 1, i) if (r := parse(out[k])) and r[0].startswith("j")
                     and r[1][0].split()[-1] == q[1][0].split()[-1]]
            if any(parse(out[k])[0] == "jmp" for k in inner) and any(parse(out[k])[0] != "jmp" for k in inner):
                label = f"@unthread@{next(UNCROSS_LABELS)}"
                for k in inner:
                    out[k] = f"\t{parse(out[k])[0]}\t{label}"
                out[i] = f"{label}:"
        i += 1
    return out


def long_value_first(lines: list[str]) -> list[str]:
    """`P^[I, J] := V` for a computed LongInt V, J's offset pinned to CX in C: Borland keeps V on the stack and in DX,
    Delphi in BX:CX and J's offset in DX. LONG_STORE leaves both halves on the stack."""
    out = list(lines)
    for i in range(1, len(out) - 6):
        if [parse(x) for x in out[i:i + 2]] != [("push", ["dx"]), ("push", ["ax"])] \
                or (parse(out[i - 1]) or ("", [""]))[0] not in ("adc", "sbb") and "\tdb\t1Bh,0D3h" not in out[i - 1]:
            continue
        k = i + 2
        while k < len(out) and (r := parse(out[k])) and r[0] in ("mov", "xor", "shl", "cbw", "imul", "les", "add") \
                and not any(regs_in(o) & {"bx", "cx"} for o in r[1]):
            k += 1
        if [parse(x) for x in out[k:k + 2]] != [("pop", ["ax"]), ("pop", ["dx"])]:
            continue
        low, high = (parse(x) for x in out[k + 2:k + 4])
        if low and high and low[0] == high[0] == "mov" and low[1][1] == "ax" and high[1][1] == "dx" and "es:[di" in low[1][0] \
                and dead(out, k + 4, {"ax", "bx", "cx", "dx"}):
            out[i:k + 4] = ["\tmov\tcx,ax", "\tmov\tbx,dx", *out[i + 2:k], f"\tmov\t{low[1][0]},cx", f"\tmov\t{high[1][0]},bx"]
            return long_value_first(out)
    for i in range(1, len(out) - 4):
        if parse(out[i]) != ("push", ["ax"]) or (parse(out[i - 1]) or ("", [""]))[0] not in ("adc", "sbb", "call"):
            continue
        k = i + 1
        while k < len(out) and (r := parse(out[k])) and r[0] in ("mov", "xor", "shl", "cbw", "imul", "les", "add") \
                and not any(regs_in(o) & {"bx", "dx"} or is_mem(o) and n == 0 for n, o in enumerate(r[1])):
            k += 1
        high, pop, low = (parse(x) for x in out[k:k + 3])
        if high and low and pop == ("pop", ["ax"]) and high[0] == low[0] == "mov" and high[1][1] == "dx" and low[1][1] == "ax" \
                and "es:[di" in low[1][0] and (a := split_disp(low[1][0])) and split_disp(high[1][0]) == (a[0], a[1] + 2) \
                and dead(out, k + 3, {"ax", "bx", "cx", "dx"}):
            out[i:k + 3] = ["\tmov\tcx,ax", "\tmov\tbx,dx", *(re.sub(r"\bcx\b", "dx", x) for x in out[i + 1:k]),
                            f"\tmov\t{low[1][0]},cx", f"\tmov\t{high[1][0]},bx"]
    return out


def long_copy_names(lines: list[str]) -> list[str]:
    """`P^[I] := P^[J]` on LongInts: Borland keeps the value in DX and, over the second index, on the stack; Delphi in
    BX:CX."""
    out = list(lines)
    for i in range(len(out) - 3):
        q = [parse(x) for x in out[i:i + 3]]
        if not all(q) or q[0][0] != "mov" or q[1][0] != "mov" or q[0][1][0] != "dx" or q[1][1][0] != "ax" \
                or q[2] != ("push", ["ax"]) or "es:[di" not in q[0][1][1] or "es:[di" not in q[1][1][1]:
            continue
        k = i + 3
        while k < len(out) and (r := parse(out[k])) and r[0] in ("mov", "xor", "shl", "cbw", "imul", "dec", "inc", "les", "add") \
                and not any(regs_in(o) & {"cx", "bx", "dx"} for o in r[1]):
            k += 1
        w = [parse(x) for x in out[k:k + 3]]
        if len(w) == 3 and all(w) and w[0] == ("pop", ["ax"]) and w[1][0] == w[2][0] == "mov" and w[1][1][1] == "dx" \
                and w[2][1][1] == "ax" and "es:[di" in w[1][1][0] and dead(out, k + 3, {"ax", "dx", "cx", "bx"}):
            out[i:k + 3] = [f"\tmov\tcx,{q[0][1][1]}", f"\tmov\tbx,{q[1][1][1]}", *out[i + 3:k],
                            f"\tmov\t{w[1][1][0]},cx", f"\tmov\t{w[2][1][0]},bx"]
            return long_copy_names(out)
    return out


def bool_or_value(lines: list[str]) -> list[str]:
    """`V := A and (B or C)`: true is reached by a jump from B, so Delphi ends in `jcc T; mov al,0; jmp E; T: mov al,1`,
    where Borland falls into `mov ax,1`. After `V := A and B` the 0 is reached by both jumps, and Delphi ends the same way."""
    out = list(lines)
    for i in range(len(out) - 7):
        q = [parse(x) for x in out[i:i + 7]]
        t, f, e = (LABEL.match(out[i + k]) for k in (1, 4, 6))
        if t and f and e and q[0] and q[0][0] in INVERSE and q[0][1][0].split()[-1] == f.group(1) \
                and q[2] == ("mov", ["ax", "1"]) and q[3] and q[3][0] == "jmp" and q[3][1][0].split()[-1] == e.group(1) \
                and q[5] == ("xor", ["ax", "ax"]) and (r := parse(out[i + 7])) and r[0] == "mov" and r[1][1] == "al":
            out[i:i + 7] = [f"\t{INVERSE[q[0][0]]}\t{t.group(1)}", out[i + 4], "\tmov\tal,0", out[i + 3], out[i + 1],
                            "\tmov\tal,1", out[i + 6]]
            continue
        # `A and B`: L is reached by A's jump too, and B's jump now goes to a label of its own
        q, f, e = [parse(x) for x in out[i:i + 5]], LABEL.match(out[i + 3]), LABEL.match(out[i + 5])
        if f and e and q[0] and q[0][0] in INVERSE and q[0][1][0].split()[-1] == f.group(1) and q[1] == ("mov", ["ax", "1"]) \
                and q[2] and q[2][0] == "jmp" and q[2][1][0].split()[-1] == e.group(1) and q[4] == ("xor", ["ax", "ax"]) \
                and (r := parse(out[i + 6])) and r[0] == "mov" and r[1][1] == "al" \
                and sum(bool(p := parse(x)) and p[0].startswith("j") and p[1][0].split()[-1] == f.group(1) for x in out) > 1:
            true = f"@true@{next(UNCROSS_LABELS)}"
            out[i:i + 6] = [f"\t{INVERSE[q[0][0]]}\t{true}", out[i + 3], "\tmov\tal,0", out[i + 2], f"{true}:", "\tmov\tal,1", out[i + 5]]
    return out


def _drop_label(lines: list[str], name: str) -> list[str]:
    """Delete label `name` once no instruction references it; it would split the arm for later rules."""
    if any(re.search(rf"(?<![\w@]){re.escape(name)}(?![\w@])", x) for x in lines if not LABEL.match(x)):
        return lines
    k = label_index(lines, name)
    return lines if k is None else lines[:k] + lines[k + 1:]


def switch_arm_copies(lines: list[str]) -> list[str]:
    """A `switch` arm whose body equals a later arm's (or the default's): Borland leaves the table entry on a
    lone `jmp X` (a label no jump in the procedure names); Delphi compiles each `case` arm in full. The stub becomes a
    copy of X's body, which must end in a `jmp` or fall into a label (then the copy jumps there); a body reaching `ret`
    is the switch's end, and so is an X the arm above jumps to: that stub is an empty arm."""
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
        above, before = next((k, r) for k in reversed(range(x)) if (r := parse(out[k])))
        if above != i + 1 and before[0] == "jmp" and before[1][0].split()[-1] == q[1][0].split()[-1]:
            continue  # the arm above jumps to X too, the end of the switch: an empty arm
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

    Delphi computes the index in AX (where a function result already is), in AL for a byte selector, and copies it
    to BX before `shl bx, 1`; other addresses go through DI. Every arm jumps straight to the end, where Borland
    chains arms through an earlier arm's `jmp`; jumps before the `case` stay.
    """
    out = list(lines)
    found = False
    i = 0
    while i < len(out) - 4:
        q = [parse(x) for x in out[i:i + 8]]
        empty_first = len(q) > 6 and q[6] and q[6][0] == "jmp"  # an empty 0 arm: zero_arm_switch's
        n = 3 if q[1] and (q[1][0] == "sub" and q[1][1][0] == "bx" or q[1] == ("dec", ["bx"]) and not empty_first) else 2  # selector, [sub], cmp
        if all(q[:n + 3]) and q[0][0] == "mov" and q[0][1][0] == "bx" and q[n - 1][0] == "cmp" \
                and q[n - 1][1][0] == "bx" and q[n][0] == "ja" and q[n + 1] == ("shl", ["bx", "1"]) \
                and q[n + 2][0] == "jmp" and "cs:" in q[n + 2][1][0]:
            head = ["\tsub\tax,1" if x == "\tdec\tbx" else x.replace("\tbx,", "\tax,") for x in out[i:i + n]]
            if q[0][1][1] == "ax":  # the selector is already in AX (a function result)
                head = head[1:]
            widened = [parse(x) for x in out[i - 2:i]] if i > 2 else []  # `mov ah,0; sub ax,K`
            if q[0][1][1] == "ax" and widened and all(widened) and widened[0] in (("mov", ["ah", "0"]), ("xor", ["ah", "ah"]), ("cbw", [])) \
                    and (widened[1][0] == "sub" and widened[1][1][0] == "ax" or widened[1] == ("dec", ["ax"])):
                first = widened[1][1][1] if widened[1][0] == "sub" else "1"
                head = [f"\tsub\tal,{first}", f"\tcmp\tal,{q[n - 1][1][1]}"]
                out[i - 2:i + n + 2] = head + [out[i + n], "\tcbw\t" if widened[0][0] == "cbw" else "\txor\tah,ah", "\tmov\tbx,ax", out[i + n + 1]]
            elif n == 2 and q[0][1][1] == "ax" and i and parse(out[i - 1]) in (("mov", ["ah", "0"]), ("xor", ["ah", "ah"])) \
                    and (parse(out[i - 2]) or ("", [""]))[1][0] == "al":  # a byte variable
                out[i - 1:i + n + 2] = [f"\tcmp\tal,{q[1][1][1]}", out[i + n], "\txor\tah,ah", "\tmov\tbx,ax", out[i + n + 1]]
            elif n == 2 and i and parse(out[i - 1]) == ("cbw", []) and not head[0].startswith("\tmov\tax,"):
                out[i - 1:i + n + 2] = [f"\tcmp\tal,{q[1][1][1]}", out[i + n], "\tcbw\t", "\tmov\tbx,ax", out[i + n + 1]]
            else:
                out[i:i + n + 2] = head + [out[i + n], "\tmov\tbx,ax", out[i + n + 1]]
            found = True
        i += 1
    if not found:
        return lines
    code = "\n".join(x for x in out if parse(x))
    if not re.search(r"\b(di|bl|bh|xlat)\b", code):
        keep = kept_bx(out)
        for k, line in enumerate(out):
            q = parse(line)
            index = k in keep or q and (q == ("mov", ["bx", "ax"]) and k + 1 < len(out) and parse(out[k + 1]) == ("shl", ["bx", "1"])
                           and "cs:" in out[k + 2] or q == ("shl", ["bx", "1"]) and "cs:" in out[k + 1] or "cs:" in line)
            if q and not index:
                out[k] = re.sub(r"\bbx\b", "di", line)
    dispatch = next(i for i, x in enumerate(out) if "cs:" in x)
    for i, line in enumerate(out):
        q = parse(line)
        if i > dispatch and q and q[0] == "jmp" and not q[1][0].startswith("word ptr"):
            at = label_index(out, q[1][0].split()[-1])
            nxt = parse(out[at + 1]) if at is not None and at + 1 < len(out) else None
            before = next((r for x in reversed(out[:at or 0]) if (r := parse(x))), None)
            falls = before and (before[0] not in ("jmp", "ret", "retf") or before[1] and before[1][0].split()[-1] == q[1][0].split()[-1])
            back = before and before[0] == "jmp" and label_index(out, before[1][0].split()[-1])
            falls = falls or back and back < i  # a loop's exit, behind its jump back
            inner = falls and at > i and not passes_arm(out, i, at)
            if nxt and nxt[0] == "jmp" and not inner:  # an inner statement's jump to its own arm's end stays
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
    t = 0
    while t < len(out):
        if not re.match(r"^@[@\w]+\tlabel\tword$", out[t]):
            t += 1
            continue
        end = t + 1
        while end < len(out) and out[end].startswith("\tdw\t"):
            end += 1
        targets = [x.split("\t")[2] for x in out[t + 1:end]]
        start = next((k for k in range(t, -1, -1) if re.search(r"\tproc\b", out[k])), 0)  # the arms' procedure
        arm, i = None, start
        while i < t:
            m = LABEL.match(out[i])
            if m and m.group(1) in targets:
                arm = m.group(1)
            q, prev = parse(out[i]), parse(out[i - 1]) if i else None
            if arm and q and q[0] == "jmp" and prev and prev[0] == "jmp":
                j = targets.index(arm) + 1
                if j < len(targets) and targets[j] == q[1][0].split()[-1]:
                    targets[j] = f"{arm}@empty"
                    out.insert(i, f"{targets[j]}:")
                    t += 1
                    out[t + 1 + j] = f"\tdw\t{targets[j]}"
                    arm = targets[j]
                    i += 1
            i += 1
        t += 1 + len(targets)
    return out


def _table_above(lines: list[str], k: int) -> int:
    """The label line of the jump table that ends right above line k, else the line above k."""
    k -= 1
    while k > 0 and lines[k].startswith("\tdw\t"):
        k -= 1
    return max(k, 0)


def table_first(lines: list[str]) -> list[str]:
    """Move each `switch` jump table from after its procedure to before it, where Delphi puts it. Borland lists a
    procedure's tables last `switch` first, Delphi in the order the `case` statements end: a nested one's table comes
    before the outer one's."""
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
        test = next((q for x in reversed(out[start:user]) if (q := parse(x)) and q[0] == "ja"), None)
        leaves = label_index(out, test[1][0].split()[-1]) if test else None  # behind the last arm
        behind = max(user, leaves or 0) + 1
        while start and (later := re.match(r"^(@[@\w]+)\tlabel\tword$", out[k := _table_above(out, start)])) \
                and any(later.group(1) in x for x in out[behind:i]):
            start = k  # that table's `switch` starts after this one ends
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
            after = next((k for k in range(i + 12, len(out)) if parse(out[k])), len(out))
            if out[after:after + 4] == out[i:i + 4]:  # several copies share one setup
                del out[after:after + 4], out[i + 11]
    return out


RECORD_PARAM = "RECORDPARAM"  # `RecordParam(Copy, Arg, Size)` in C: Delphi's copy of a value record parameter


def record_param(lines: list[str]) -> list[str]:
    """Consecutive `RecordParam` calls -> the inline prologue Delphi emits for value records: one DS save, then a
    `rep movsb` per parameter."""
    out = list(lines)
    copies, start, i = [], None, 0
    while i + 6 < len(out):
        m = [re.fullmatch(p, x) for p, x in zip(
            [r"\tlea\tax,word ptr \[bp-(\d+)\]", r"\tpush\tax", r"\tles\tdi,dword ptr \[bp\+(\d+)\]", r"\tpush\tes",
             r"\tpush\tdi", r"\tpush\t(\d+)", rf"\tcall\tfar ptr {RECORD_PARAM}"], out[i:i + 7], strict=True)]
        if all(m):
            start = i if start is None else start
            copies += [f"\tlea\tdi,word ptr [bp-{m[0].group(1)}]", f"\tlds\tsi,dword ptr [bp+{m[2].group(1)}]",
                       f"\tmov\tcx,{m[5].group(1)}", "\trep\tmovsb"]
            i += 7
        elif start is None:
            i += 1
        else:
            break
    if start is not None:
        out[start:i] = ["\tmov\tbx,ss", "\tmov\tes,bx", "\tmov\tbx,ds", "\tcld", *copies, "\tmov\tds,bx"]
    return out


def with_field_pointer(lines: list[str]) -> list[str]:
    """`with P^.F`, stored in a frame temporary: Borland adds F's offset in two word registers, Delphi in ES:DI."""
    out = list(lines)
    for i in range(1, len(out) - 3):  # `with F()^`
        q = [parse(x) for x in out[i - 1:i + 3]]
        if all(q) and [x[0] for x in q] == ["call", "mov", "mov", "les"] and q[1][1][1] == "ax" and q[2][1][1] == "dx" \
                and (a := split_disp(q[1][1][0])) and split_disp(q[2][1][0]) == (a[0], a[1] + 2) and q[1][1][0].startswith("word ptr [bp-") \
                and q[3][1] == ["di", f"d{q[1][1][0]}"] and WITH_CALL:
            out[i:i + 3] = ["\tdb\t89h,0C7h", "\tmov\tes,dx", f"\tmov\t{q[1][1][0]},di", f"\tmov\t{q[2][1][0]},es"]
    for i in range(len(out) - 6):  # `with G^[Index]`, `with P^.F^[Index]`: the scaled index is in AX
        q = [parse(x) for x in out[i:i + 7]]
        if all(q[:2]) and q[0][0] == q[1][0] == "mov" and q[0][1][0] == "dx" and q[1][1][0] == "di":
            q[:2] = q[1::-1]
        if not all(q) or [x[0] for x in q] != ["mov", "mov", "add", "sub", "mov", "mov", "les"] or not re.fullmatch(r"\d+", q[3][1][1]):
            continue
        low, high, ends = q[0][1][0], q[1][1][0], [split_disp(x) for x in (q[0][1][1], q[1][1][1], q[4][1][0], q[5][1][0])]
        if all(ends) and q[0][1][1].startswith(("word ptr DGROUP:", "word ptr es:[di")) and q[4][1][0].startswith("word ptr [bp") and high == "dx" \
                and [q[2][1], q[3][1][0], q[4][1][1], q[5][1][1]] == [[low, "ax"], low, low, high] and q[6][1] == [low, f"d{q[4][1][0]}"] \
                and low == "di" and ends[1] == (ends[0][0], ends[0][1] + 2) and ends[3] == (ends[2][0], ends[2][1] + 2) and dead(out, i + 7, {"ax", "dx"}):
            k = -int(q[3][1][1]) & 0xFFFF
            add = f"\tdb\t81h,0C7h,{k & 0xFF},{k >> 8}"
            out[i:i + 7] = [f"\tles\t{low},d{q[0][1][1]}", f"\tadd\t{low},ax", add, f"\tmov\t{q[4][1][0]},{low}", f"\tmov\t{q[5][1][0]},es"]
            return with_field_pointer(out)
    i = 0
    while i + 5 < len(out):
        q = [parse(x) for x in out[i:i + 5]]
        i += 1
        if not all(q) or [x[0] for x in q] != ["mov", "mov", "add", "mov", "mov"] or not re.fullmatch(r"\d+", q[2][1][1]):
            continue
        (low, source), (high, source2), (added, k), (slot, stored), (slot2, stored2) = (x[1] for x in q)
        ends = [split_disp(x) for x in (source, source2, slot, slot2)]
        if not all(ends) or not re.match(r"word ptr (es:\[di|\[bp)", source) or not slot.startswith("word ptr [bp") \
                or [added, stored, stored2] != [low, low, high] or {low, high} != {"ax", "dx"} \
                or any(b != (a[0], a[1] + 2) for a, b in (ends[:2], ends[2:])) \
                or parse(out[i + 4]) != ("les", ["di", f"d{slot}"]) and not dead(out, i + 4, {"es", "di"}) \
                or not dead(out, i + 4, {"ax", "dx"}):
            continue
        out[i - 1:i + 4] = [f"\tles\tdi,d{source}", f"\tdb\t81h,0C7h,{int(k) & 0xFF},{int(k) >> 8}", f"\tmov\t{slot},di",
                            f"\tmov\t{slot2},es"]
        if i + 3 < len(out) and parse(out[i + 3]) == ("les", ["di", f"d{slot}"]):
            del out[i + 3]
    return out


def _frame_element(out: list[str], i: int) -> tuple[int, list[str], int] | None:
    """The address of a frame array element, left in BX by Borland: (next line, Delphi's code for the index in DI, the
    array's offset below BP). The scaled byte index is alone or, in a two-dimensional array, added to a row of n bytes."""
    text = "\n".join(out[i:i + 11]) + "\n"
    byte = r"\tmov\t{0}l,(byte ptr \[bp-\d+\])\n(\tcbw\t?|\t(?:xor\t{0}h,{0}h|mov\t{0}h,0))\n"
    base = r"\tlea\t(\w\w),word ptr \[bp-(\d+)\]\n"
    in_ax = base + r"\tadd\tax,\{0}\n\tmov\tbx,ax\n"

    def load(cell: str, widen: str) -> list[str]:
        return [f"\tmov\tal,{cell}", "\tcbw" if "cbw" in widen else "\txor\tah,ah"]

    if m := re.match(byte.format("a") + r"\tshl\tax,(\d)\n" + in_ax.format(4), text):
        cell, widen, shift, _, offset = m.groups()
        code = [*load(cell, widen), "\tmov\tdi,ax", f"\tshl\tdi,{shift}"]
    elif m := re.match(byte.format("b") + r"\tshl\tbx,(\d)\n" + base + r"\tadd\tbx,\4\n", text):
        cell, widen, shift, _, offset = m.groups()
        code = [*load(cell, widen), "\tmov\tdi,ax", f"\tshl\tdi,{shift}"]
    elif m := re.match(byte.format("a") + r"\timul\tax,ax,(\d+)\n" + in_ax.format(4), text):
        cell, widen, size, _, offset = m.groups()
        code = [*load(cell, widen), f"\timul\tdi,ax,{size}"]
    elif m := re.match(byte.format("a") + r"\timul\tax,ax,(\d+)\n\tmov\t([bd])l,(byte ptr \[bp-\d+\])\n\tmov\t\4h,0\n"
                       r"\tshl\t\4x,(\d)\n\tadd\tax,\4x\n" + in_ax.format(7), text):
        cell, widen, size, _, column, shift, _, offset = m.groups()
        code = [f"\tmov\tal,{column}", "\txor\tah,ah", f"\tshl\tax,{shift}", "\tmov\tdx,ax",
                *load(cell, widen), f"\timul\tdi,ax,{size}", "\tadd\tdi,dx"]
    else:
        return None
    return i + m.group(0).count("\n"), code, int(offset)


def element_index_order(lines: list[str]) -> list[str]:
    """`P^.Rows[I].Items[J]` through ES:DI: Borland adds the scaled I, then the scaled J; Delphi computes J first, into DX."""
    out = list(lines)
    i = 0
    while i < len(out) - 5:
        q = [parse(out[i]), parse(out[i + 1])]
        if q == [q[0], ("add", ["di", "ax"])] and q[0] and q[0][0] == "les" and q[0][1][0] == "di":
            start = i
            while start and (r := parse(out[start - 1])) and r[0] in ("mov", "xor", "cbw", "imul", "shl", "sub", "dec", "inc") \
                    and all(regs_in(x) <= {"ax", "bp"} for x in r[1]):
                start -= 1
            while start < i and not ((r := parse(out[start])) and r[0] == "mov" and r[1][0] in ("ax", "al")):
                start += 1
            end = i + 2
            while (r := parse(out[end])) and r[0] in ("mov", "xor", "cbw", "imul", "shl", "sub", "dec", "inc") \
                    and all(regs_in(x) <= {"ax", "bp"} for x in r[1]) and not (r[0] == "mov" and is_mem(r[1][0])):
                end += 1
            first = parse(out[i + 2])
            outer = out[start:i]
            if start < i and end > i + 2 and parse(out[end]) == ("add", ["di", "ax"]) and first[0] == "mov" and first[1][0] in ("ax", "al") \
                    and any((r := parse(x)) and r[0] == "imul" for x in outer) and dead(out, end + 1, {"ax", "dx"}):
                out[start:end + 1] = out[i + 2:end] + ["\tmov\tdx,ax"] + outer + [out[i], out[i + 1], "\tadd\tdi,dx"]
                i = end
        i += 1
    return out


def frame_les_reload(lines: list[str]) -> list[str]:
    """A pointer parameter still in ES:DI since its last load, in straight-line code, is not loaded again."""
    out: list[str] = []
    for x in lines:
        q = parse(x)
        if q and q[0] == "les" and q[1][0] == "di" and q[1][1].startswith("dword ptr [bp+"):
            for y in reversed(out):
                r = parse(y)
                if r == q:
                    break
                if r is None or r[0] in ("call", "ret", "retf", "les", "lds", "rep") or r[0].startswith("j") \
                        or r[1] and r[1][0] in ("di", "es"):
                    out.append(x)
                    break
            else:
                out.append(x)
            continue
        out.append(x)
    return out


def global_les_reload(lines: list[str]) -> list[str]:
    """`if (G^.A = 1) and (G^.B = 2)`: Delphi loads a pointer variable outside the frame again after each conditional
    jump, pushed argument and right operand held in DX, except between the halves of one LongInt. A pointer parameter stays in ES:DI."""
    out: list[str] = []
    load, stale = None, False  # the `les di, G` ES:DI still come from; a jump was passed since
    compared = None
    for x in lines:
        q = parse(x)
        if LABEL.match(x) or q and q[0] in {"call", "ret", "retf", "jmp"} | IMPLICIT:
            load = None
        elif q and load:
            field = next((re.fullmatch(r"word ptr es:\[di([+-]\d+)?\]", o) for o in q[1] if "es:[di" in o), None)
            if stale and "es:[di" in x and q[0] != "les":
                half = field and compared == (q[0], int(field.group(1) or 0) + 2)
                if not half:
                    out.append(load)
                stale = False
            if q[0].startswith("j"):
                stale = True
            elif q[0] == "push" and field:  # the next argument, or the low half of this one
                stale, compared = True, ("push", int(field.group(1) or 0))
            elif q == ("push", ["ax"]):  # an argument computed from a field
                stale, compared = True, None
            elif q[0] == "cmp":
                compared = ("cmp", int(field.group(1) or 0)) if field else None
            elif q == ("mov", ["dx", "ax"]):  # the right operand, held while the left one is formed
                stale, compared = True, None
            if q[0] in ("les", "pop") or q[1] and not is_mem(q[1][0]) and {"es", "di"} & regs_in(q[1][0]) and q[0] != "push" \
                    or q[0] == "mov" and q[1][1] == "es" and q[1][0].startswith("word ptr [bp"):  # a `with` temporary
                load = None
        if q and q[0] == "les" and q[1][0] == "di" and q[1][1].startswith("dword ptr DGROUP:") and "[" not in q[1][1]:
            load, stale, compared = x, False, None
        out.append(x)
    return out


def label_les_reload(lines: list[str]) -> list[str]:
    """`with P^ do if .. and (Fee > 320) then .. Count`: Delphi forgets ES:DI at the label the LongInt comparison's
    `jg` reaches and loads the frame pointer again."""
    out: list[str] = []
    reached = {q[1][0].split()[-1] for x in lines if (q := parse(x)) and q[0] in ("jg", "ja")}
    load, stale = None, False
    for x in lines:
        q = parse(x)
        if m := LABEL.match(x):
            stale = load is not None and m.group(1) in reached
        elif q and load:
            if stale and "es:[di" in x and q[0] != "les":
                out.append(load)
                stale = False
            if q[0] in {"call", "ret", "retf", "jmp", "les", "pop"} | IMPLICIT - {"cwd", "cbw", "mul", "imul", "div", "idiv"} \
                    or q[1] and q[0] not in ("push", "cmp", "test") and q[1][0] in ("di", "es"):
                load = None
        if q and q[0] == "les" and q[1][0] == "di" and q[1][1].startswith("dword ptr [bp"):
            load, stale = x, False
        out.append(x)
    return out


def element_long_store(lines: list[str]) -> list[str]:
    """`A[I] := V` on a near LongInt array with a word index, V a variable: Delphi loads V before the index."""
    out = list(lines)
    for i in range(len(out) - 5):
        q = [parse(x) for x in out[i:i + 6]]
        if all(q) and [x[0] for x in q] == ["mov", "shl", "mov", "mov", "mov", "mov"] and q[0][1][0] == q[1][1][0] == "di" \
                and is_mem(q[0][1][1]) and q[2][1][0] == "ax" and q[3][1][0] == "dx" and q[4][1][1] == "ax" and q[5][1][1] == "dx" \
                and all(re.fullmatch(r"word ptr DGROUP:\w+([+]\d+)?", x[1][1]) for x in q[2:4]) \
                and all(re.match(r"word ptr DGROUP:\w+\[di", x[1][0]) for x in q[4:]):
            out[i:i + 4] = out[i + 2:i + 4] + out[i:i + 2]
    return out


def add_unsigned_low(lines: list[str]) -> list[str]:
    """`L + K` on a LongInt with bit 15 of K set: Borland subtracts the low word's complement, Delphi adds the word."""
    out = list(lines)
    for i in range(len(out) - 1):
        a, b = parse(out[i]), parse(out[i + 1])
        if a and b and a[0] == "sub" and a[1][0] == "ax" and re.fullmatch(r"\d+", a[1][1]) and b[0] == "adc" and b[1][0] == "dx":
            out[i] = f"\tadd\tax,{65536 - int(a[1][1])}"
    return out


def long_sum_order(lines: list[str]) -> list[str]:
    """`G := G + P^.F` (or -) on LongInts: Borland loads P, then G with its halves in DX and AX exchanged; Delphi loads G into
    DX:AX, then P."""
    out = list(lines)
    for i in range(len(out) - 6):
        q = [parse(x) for x in out[i:i + 7]]
        if not all(q) or [x[0] for x in q] not in (["les", "mov", "mov", "add", "adc", "mov", "mov"],
                                                               ["les", "mov", "mov", "sub", "sbb", "mov", "mov"]) or q[0][1][0] != "di":
            continue
        low, high = q[1][1][1], q[2][1][1]
        if q[1][1][0] == "dx" and q[2][1][0] == "ax" and is_mem(low) and is_mem(high) and "[di" not in low + high \
                and q[3][1][0] == "dx" and q[4][1][0] == "ax" and "es:[di" in q[3][1][1] and "es:[di" in q[4][1][1] \
                and q[5][1][1] == "dx" and q[6][1][1] == "ax" and dead(out, i + 7, {"ax", "dx"}):
            out[i:i + 7] = [f"\tmov\tax,{low}", f"\tmov\tdx,{high}", out[i], f"\t{q[3][0]}\tax,{q[3][1][1]}",
                            f"\t{q[4][0]}\tdx,{q[4][1][1]}", f"\tmov\t{q[5][1][0]},ax", f"\tmov\t{q[6][1][0]},dx"]
    swap = {"ax": "dx", "dx": "ax"}
    for i in range(len(out) - 5):  # `G := P^.F + G`: only the names differ
        q = [parse(x) for x in out[i:i + 6]]
        if all(q) and [x[0] for x in q] == ["mov", "mov", "add", "adc", "mov", "mov"] \
                and [q[0][1][0], q[1][1][0], q[2][1][0], q[3][1][0], q[4][1][1], q[5][1][1]] == ["dx", "ax", "dx", "ax", "dx", "ax"] \
                and all("es:[di" in x[1][1] for x in q[:2]) and all(is_mem(x[1][1]) for x in q[2:4]) and dead(out, i + 6, {"ax", "dx"}):
            out[i:i + 6] = [re.sub(r"\b(ax|dx)\b", lambda g: swap[g[1]], x) for x in out[i:i + 6]]
    return out


def single_exit(lines: list[str]) -> list[str]:
    """`return Result` twice under `#pragma option -O-`: Borland's later one jumps back to the first one's load of the
    result. Delphi's `Exit` jumps to the one load at the end."""
    out = list(lines)
    for i in range(1, len(out) - 1):
        m, load, leave = LABEL.match(out[i - 1]), parse(out[i]), parse(out[i + 1])
        if not (m and load and load[0] == "mov" and load[1][0] in ("ax", "al") and load[1][1].split()[-1].startswith("[bp-")
                and leave and leave[0] == "jmp"):
            continue
        end = label_index(out, leave[1][0].split()[-1])
        k = next((k for k in range(end - 1, i, -1) if parse(out[k])), None) if end is not None and end > i else None
        if k is None or parse(out[k])[0] != "jmp" or parse(out[k])[1][0].split()[-1] != m.group(1):
            continue
        last = f"@exit@{next(UNCROSS_LABELS)}"
        out[k:k + 1] = [f"{last}:", out[i]]
        out[i:i + 2] = [f"\tjmp\t{last}"]
        return [re.sub(rf"{re.escape(m.group(1))}(?![\w@:])", last, x) for x in out]
    return out


def compare_through_ax(lines: list[str]) -> list[str]:
    """A word behind a pointer compared with a value already in DX or CX: Delphi loads it into AX first."""
    out = []
    for i, x in enumerate(lines):
        q = parse(x)
        if q and q[0] == "cmp" and q[1][0].startswith("word ptr es:") and q[1][1] in ("dx", "cx") and dead(lines, i + 1, {"ax"}):
            out += [f"\tmov\tax,{q[1][0]}", f"\tcmp\tax,{q[1][1]}"]
        else:
            out.append(x)
    return out


def frame_array_sum(lines: list[str]) -> list[str]:
    """`A[I] := B[I] + C[I]` on LongInt arrays in the frame (`LONG_SUM`): Borland forms each address in BX and spills the
    right operand, Delphi indexes `[bp+di-n]` and holds the right operand, then the sum, in BX:CX."""
    out = list(lines)
    i = 0
    while i < len(out):
        right = _frame_element(out, i)
        if right and out[right[0]:right[0] + 2] == ["\tpush\tword ptr ss:[bx+2]", "\tpush\tword ptr ss:[bx]"] \
                and (left := _frame_element(out, right[0] + 2)):
            j = left[0]
            total = ["\tmov\tax,word ptr ss:[bx]", "\tmov\tdx,word ptr ss:[bx+2]", "\tpop\tcx", "\tpop\tbx",
                     "\tadd\tax,cx", "\tadc\tdx,bx"]
            if out[j:j + 6] == total:
                j += 6
                spilled = out[j] == "\tpush\tax"
                target = _frame_element(out, j + spilled)
                store = ["\tmov\tword ptr ss:[bx+2],dx", "\tpop\tax", "\tmov\tword ptr ss:[bx],ax"] if spilled else \
                    ["\tmov\tword ptr ss:[bx],ax", "\tmov\tword ptr ss:[bx+2],dx"]
                if target and out[target[0]:target[0] + len(store)] == store \
                        and dead(out, target[0] + len(store), {"ax", "bx", "cx", "dx", "di"}):
                    def at(n: int) -> list[str]:
                        return [f"word ptr [bp+di-{n}]", f"word ptr [bp+di-{n - 2}]"]
                    (r0, r1), (l0, l1), (t0, t1) = at(right[2]), at(left[2]), at(target[2])
                    code = [*right[1], f"\tmov\tcx,{r0}", f"\tmov\tbx,{r1}", *left[1], f"\tmov\tax,{l0}", f"\tmov\tdx,{l1}",
                            "\tadd\tax,cx", "\tadc\tdx,bx", "\tmov\tcx,ax", "\tmov\tbx,dx",
                            *target[1], f"\tmov\t{t0},cx", f"\tmov\t{t1},bx"]
                    out[i:target[0] + len(store)] = code
                    i += len(code)
                    continue
        i += 1
    return out


def byte_indexed_sum_marked(lines: list[str]) -> list[str]:
    """The byte index Borland loads into BL while a sum waits in DX:AX, written `mov bx,byte ptr M` (no real instruction)
    so that BX can become DI; `byte_indexed_sum` expands it."""
    out: list[str] = []
    for x in lines:
        out.append(x)
        w = [parse(y) for y in out[-2:]]
        if len(w) == 2 and all(w) and w[1] == ("mov", ["bh", "0"]) and w[0][0] == "mov" and w[0][1][0] == "bl" \
                and w[0][1][1].startswith("byte ptr es:["):
            out[-2:] = [f"\tmov\tbx,{w[0][1][1]}"]
    return out


BYTE_INDEXED_SUM = re.compile(
    r"\tpush\tdx\n\tpush\tax\n"
    r"(?P<node>\tles\tdi,dword ptr \[bp-\d+\]\n)\tmov\tal,(?P<index>byte ptr es:\[di(?:\+\d+)?\])\n\t(?:mov\tah,0|xor\tah,ah)\n"
    r"\tshl\tax,2\n\tlea\tdx,word ptr \[bp-(?P<array>\d+)\]\n\tadd\tax,dx\n\tmov\tdi,ax\n"
    r"\tpush\tword ptr ss:\[di\+2\]\n\tpush\tword ptr ss:\[di\]\n(?:\tpush\tcs\n)?\tcall\tfar ptr LONG_SUM\n"
    r"(?P=node)\tmov\tdi,(?P=index)\n\tshl\tdi,2\n\tlea\tcx,word ptr \[bp-(?P=array)\]\n\tadd\tdi,cx\n"
    r"\tmov\tword ptr ss:\[di\],ax\n\tmov\tword ptr ss:\[di\+2\],dx\n")


def byte_indexed_sum(lines: list[str]) -> list[str]:
    """`A[P^.I] := A[P^.I] + X` (`LONG_SUM(X, A[P^.I])`), a LongInt array in the frame indexed by a Byte field: Delphi holds
    X, then the sum, in BX:CX and loads the index through AX for each access."""
    def expand(m: re.Match[str]) -> str:
        n = int(m["array"])
        index = f"{m['node']}\tmov\tal,{m['index']}\n\txor\tah,ah\n\tmov\tdi,ax\n\tshl\tdi,2\n"
        held = "\tmov\tcx,ax\n\tmov\tbx,dx\n"
        low, high = f"word ptr [bp+di-{n}]", f"word ptr [bp+di-{n - 2}]"
        return (f"{held}{index}\tmov\tax,{low}\n\tmov\tdx,{high}\n\tadd\tax,cx\n\tadc\tdx,bx\n{held}{index}"
                f"\tmov\t{low},cx\n\tmov\t{high},bx\n")
    return BYTE_INDEXED_SUM.sub(expand, "\n".join(lines) + "\n").split("\n")[:-1]


def subtract_order(lines: list[str]) -> list[str]:
    """Delphi's `a - b` with both operands indexed by the same recomputed DI.

    Borland: `mov ax, A; push ax; <index>; pop ax; sub ax, B`, where <index> repeats the lines that formed
    DI for A. Delphi loads the subtrahend first: `mov dx, B; <index>; mov ax, A; sub ax, dx`.
    Also `add r, 2` -> `inc r; inc r` and `add r, -2` or `sub r, 2` -> `dec r; dec r`, DI excepted, when no
    conditional jump reads the flags; the index of a `case` jump table keeps its `sub ax, 2`."""
    out = list(lines)
    i = 0
    while i < len(out):
        a = parse(out[i])
        step = {("add", "2"): "inc", ("add", "-2"): "dec", ("sub", "2"): "dec"}.get((a[0], a[1][-1])) if a and a[1] else None
        if step and a[1][0] in ("ax", "bx", "cx", "dx", "si"):
            nxt = next((parse(x) for x in out[i + 1:] if parse(x)), None)
            case = nxt and nxt[0] == "cmp" and any("\tjmp\tword ptr cs:" in x for x in out[i + 2:i + 6])
            if not (nxt and nxt[0].startswith("j") and nxt[0] != "jmp") and nxt and nxt[0] not in ("adc", "sbb") and not case:
                out[i:i + 1] = [f"\t{step}\t{a[1][0]}"] * 2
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


WITH_CALL = False  # `/* WITH CALL */`: the routine's pointer to a call's result is Pascal's `with F()^`, kept in ES:DI
NEGATED_COMPARE = False  # `/* NEGATED COMPARE */`: the routine's LongInt `>=` is `not (X < Y)` in the Pascal
TYPECASTS = False  # `/* TYPECASTS */`: the routine reads its pointers through typecasts, and Delphi loads each anew
IF_CHAIN = False  # `/* IF CHAIN */`: the routine's if-chains are Pascal `if`s, not a `case`: compares stay in memory
ARM_CALLS = False  # `/* ARM CALLS */` on the routine being rewritten: each if/else arm ends with its own call statement
STRING_CALLEES: set[str] = set()  # routines with a hidden `string` result pointer (`/* STRING RESULT */`)
# routines with `var` or string reference parameters (`/* REF ARGS */`; `/* REF ARGS 1 3 */` names them by their position
# among the pointer parameters): NAME -> positions, 0 for all, none for `/* VALUE ARGS */`
REF_CALLEES: dict[str, set[int]] = {}


FILE_STAYS: set[str] = set()  # `/* FILE STAYS */`: routines that leave their file argument on the stack


def enclosing_local(lines: list[str]) -> list[str]:
    """rtl.h's ENCLOSING_LOCAL as an argument: Borland pushes SS and forms the offset in AX (`push ss; mov ax,[bp+4];
    sub ax,N; push ax`), Delphi forms it in DI first and adds the negative offset as a word."""
    out: list[str] = []
    for x in lines:
        out.append(x)
        w = [parse(y) for y in out[-4:]]
        if len(w) == 4 and w[3] == ("push", ["ax"]) and w[0] == ("push", ["ss"]) and w[2] and w[2][0] == "sub" and w[2][1][0] == "ax" \
                and w[1] and w[1][0] == "mov" and w[1][1][0] == "ax" and w[1][1][1].startswith("word ptr [bp+") and w[2][1][1].isdigit():
            out[-4:] = [f"\tmov\tdi,{w[1][1][1]}", f"\tadd\tdi,{0x10000 - int(w[2][1][1])}", "\tpush\tss", "\tpush\tdi"]
    return out


def enclosing_frame_kept(lines: list[str]) -> list[str]:
    """An enclosing routine's frame pointer (`mov di,[bp+4]`, then `mov di,ss:[di+4]` for each level) loaded again while
    DI holds it, past stores and jumps not taken: Delphi uses DI as it is. A chain it starts again from [bp+4], even
    where DI holds that."""
    out: list[str] = []
    held: list[str] = []
    first = "\tmov\tdi,word ptr [bp+4]"
    i = 0
    while i < len(lines):
        chain = []
        while (q := parse(lines[i + len(chain)]) if i + len(chain) < len(lines) else None) and q[0] == "mov" and q[1][0] == "di" \
                and (re.fullmatch(r"word ptr ss:\[di\+\d+\]", q[1][1]) if chain else q[1][1] == "word ptr [bp+4]"):
            chain.append(lines[i + len(chain)])
        if chain:
            if chain != held:
                out += chain
            held = chain if len(chain) > 1 else []
            i += len(chain)
            continue
        q = parse(lines[i])
        if q and q[0] == "mov" and q[1][0] == "di" and re.fullmatch(r"word ptr ss:\[di\+\d+\]", q[1][1]):
            before = next((r for x in reversed(out) if (r := parse(x)) and r[1] and r[1][0] == "di"), None)
            if before == ("mov", ["di", "word ptr [bp+4]"]):
                out.append(first)
        if (m := LABEL.match(lines[i])) and not any(re.search(re.escape(m.group(1)) + r"(?![\w@$])", x) for x in lines[:i] + lines[i + 1:]):
            out.append(lines[i])  # no jump comes here
            i += 1
            continue
        if not q or q[0] in {"call", "ret", "retf", "jmp"} | IMPLICIT or q[1] and q[0] not in ("push", "cmp", "test") and "di" in regs_in(q[1][0]) and not is_mem(q[1][0]):
            held = []
        out.append(lines[i])
        i += 1
    return out


def enclosing_frame_passed(lines: list[str]) -> list[str]:
    """A nested routine hands its own enclosing frame on (`push word ptr [bp+4]`, the last argument) to a routine beside
    it or to itself: Delphi pushes it from DI, loaded unless DI still holds it."""
    out: list[str] = []
    for i, x in enumerate(lines):
        call = parse(lines[i + 1]) if i + 1 < len(lines) else None
        if call == ("push", ["cs"]):
            call = parse(lines[i + 2])
        if parse(x) != ("push", ["word ptr [bp+4]"]) or not call or call[0] != "call" \
                or call[1][0].split()[-1].upper()[:IDENT] not in ENCLOSED_CALLEES:
            out.append(x)
            continue
        load = "\tmov\tdi,word ptr [bp+4]"
        for y in reversed(out):
            q = parse(y)
            if y == load:
                break
            if LABEL.match(y) or q and (q[0] in {"call", "jmp"} | IMPLICIT or q[1] and "di" in regs_in(q[1][0]) and not is_mem(q[1][0])):
                out.append(load)
                break
        else:
            out.append(load)
        out.append("\tpush\tdi")
    return out


def enclosing_operand_last(lines: list[str]) -> list[str]:
    """`X + V`, X in the frame and V in an enclosing one: Borland loads the frame pointer before X, Delphi before V."""
    out = list(lines)
    for i in range(1, len(out) - 1):
        load, add = parse(out[i]), parse(out[i + 1])
        if load and add and load[0] == "mov" and load[1][0] == "ax" and re.fullmatch(r"word ptr \[bp[+-]\d+\]", load[1][1]) \
                and add[0] == "add" and add[1][0] == "ax" and re.fullmatch(r"word ptr ss:\[di[+-]\d+\]", add[1][1]):
            k = i
            while re.fullmatch(r"\tmov\tdi,word ptr (ss:\[di\+\d+\]|\[bp\+4\])", out[k - 1]):
                k -= 1
                if "[bp" in out[k]:
                    out.insert(k, out.pop(i))
                    break
    return out


def enclosing_long_add(lines: list[str]) -> list[str]:
    """`P^ := P^ + V` on a LongInt through a pointer of an enclosing frame: Borland follows the frame pointers to P again
    before it stores the sum; Delphi keeps ES:DI and has the low word in AX, also for a LongInt in the enclosing frame."""
    cell = r"word ptr ss:\[di[+-]\d+\]"
    text = re.sub(rf"(\tmov\tdi,word ptr \[bp\+4\]\n)\tmov\tdx,({cell})\n\tmov\tax,({cell})\n\tadd\tdx,(.*)\n\tadc\tax,(.*)\n"
                  r"(?:\1)?\tmov\t\2,dx\n\tmov\t\3,ax(?=\n)",
                  r"\1\tmov\tax,\2\n\tmov\tdx,\3\n\tadd\tax,\4\n\tadc\tdx,\5\n\tmov\t\2,ax\n\tmov\t\3,dx", "\n".join(lines))
    out = text.split("\n")
    i = 0
    while i < len(out):
        if out[i] != "\tmov\tdi,word ptr [bp+4]":
            i += 1
            continue
        k = i + 1
        while k < len(out) and re.fullmatch(r"\tmov\tdi,word ptr ss:\[di\+\d+\]", out[k]):
            k += 1
        n = k + 1 - i
        w = [parse(x) for x in out[k:k + 5]]
        if k + 2 * n + 7 > len(out) + n or not all(w) or not re.fullmatch(r"\tles\tdi,dword ptr ss:\[di[+-]\d+\]", out[k]) \
                or [x[0] for x in w[1:]] != ["mov", "mov", "add", "adc"] or out[k + 5:k + 5 + n] != out[i:k + 1] \
                or out[k + 1:k + 3] != ["\tmov\tdx,word ptr es:[di]", "\tmov\tax,word ptr es:[di+2]"] \
                or out[k + 5 + n:k + 7 + n] != ["\tmov\tword ptr es:[di],dx", "\tmov\tword ptr es:[di+2],ax"]:
            i += 1
            continue
        out[k + 1:k + 7 + n] = ["\tmov\tax,word ptr es:[di]", "\tmov\tdx,word ptr es:[di+2]", f"\tadd\tax,{w[3][1][1]}",
                                f"\tadc\tdx,{w[4][1][1]}", "\tmov\tword ptr es:[di],ax", "\tmov\tword ptr es:[di+2],dx"]
        i = k + 7
    return out


def enclosing_compare_order(lines: list[str]) -> list[str]:
    """`N <= P^`, N in the frame and P in an enclosing one: Borland loads P^ and turns the comparison round, Delphi loads N."""
    text = "\n".join(lines)
    turned = {"jb": "ja", "jae": "jbe", "jl": "jg", "jge": "jle", "ja": "jb", "jbe": "jae", "jg": "jl", "jle": "jge"}
    return re.sub(r"(\tmov\tdi,word ptr \[bp\+4\]\n(?:\tmov\tdi,word ptr ss:\[di\+\d+\]\n)*\tles\tdi,dword ptr ss:\[di[+-]\d+\]\n)"
                  r"\tmov\tax,(word ptr es:\[di(?:\+\d+)?\])\n\tcmp\tax,(word ptr \[bp[+-]\d+\])\n\t(ja|jb|jae|jbe|jl|jge|jg|jle)\t",
                  lambda m: f"\tmov\tax,{m[3]}\n{m[1]}\tcmp\tax,{m[2]}\n\t{turned[m[4]]}\t", text).split("\n")


def enclosing_self_reload(lines: list[str]) -> list[str]:
    """The enclosing method's Self loaded again (`mov bx,[bp+4]; les bx,ss:[bx+6]`) while ES:BX still holds it."""
    out: list[str] = []
    for x in lines:
        out.append(x)
        pair = out[-2:]
        if not re.fullmatch(r"\tles\tbx,dword ptr ss:\[bx\+\d+\]", x) or len(pair) < 2 \
                or not re.fullmatch(r"\tmov\tbx,word ptr \[bp\+\d+\]", pair[0]):
            continue
        for k in range(len(out) - 3, 0, -1):
            if out[k - 1:k + 1] == pair:
                del out[-2:]
                break
            r = parse(out[k])
            if LABEL.match(out[k]) or r and (r[0] not in {"mov", "shl", "xor", "add"} or not r[1] or r[1][0] in {"bx", "es"} or r[1][0].endswith("]")):
                break
    return out


def row_pointer_element(lines: list[str]) -> list[str]:
    """`T[i][j]` of 256-byte strings as an argument, T an array of far pointers: Borland loads the pointer's halves
    apart (`mov bx,i; shl bx,2; mov ax,T[bx]; mov dx,j; shl dx,8; add ax,dx; push T[bx+2]; push ax`), Delphi forms the
    row's offset first and then the address."""
    out: list[str] = []
    for x in lines:
        out.append(x)
        w = [parse(y) for y in out[-8:]]
        if len(w) < 8 or not all(w) or [q[0] for q in w] != ["mov", "shl", "mov", "mov", "shl", "add", "push", "push"]:
            continue
        table = re.fullmatch(r"word ptr (DGROUP:\w+)\[bx\]", w[2][1][1])
        if table and w[0][1][0] == "bx" and w[1][1] == ["bx", "2"] and w[2][1][0] == "ax" and w[3][1][0] == "dx" and w[4][1] == ["dx", "8"] \
                and w[5][1] == ["ax", "dx"] and w[6][1] == [f"word ptr {table[1]}[bx+2]"] and w[7][1] == ["ax"]:
            out[-8:] = [f"\tmov\tax,{w[3][1][1]}", "\tshl\tax,8", f"\tmov\tbx,{w[0][1][1]}", "\tshl\tbx,2",
                        f"\tles\tbx,dword ptr {table[1]}[bx]", "\tadd\tbx,ax", "\tpush\tes", "\tpush\tbx"]  # DI by rename_bx
    return out


def pointer_table_character(lines: list[str]) -> list[str]:
    """`T[X mod n]^[Y div m][K]`, T an array of far pointers to tables of 256-byte strings: Borland loads the pointer
    first, Delphi pushes K, keeps the row's offset in BX and loads the pointer last."""
    for i, x in enumerate(lines):
        table = re.fullmatch(r"\tles\tbx,dword ptr (DGROUP:\w+)\[bx\]", x)
        head = [parse(y) for y in lines[max(i - 5, 0):i]]
        if not table or head[1:] != [("cwd", []), ("idiv", ["bx"]), ("shl", ["dx", "2"]), ("mov", ["bx", "dx"])] \
                or not (head[0] and head[0][0] == "mov" and head[0][1][0] == "bx"):
            continue
        start = next((k for k in range(i - 6, -1, -1) if lines[k].startswith("\tmov\tax,word ptr [bp")), None)
        end = next((k for k in range(i, len(lines)) if lines[k] == "\tpop\tes"), None)
        if start is None or end is None or [parse(y) for y in lines[end - 3:end - 1]] != [("shl", ["ax", "8"]), ("add", ["bx", "ax"])] \
                or not (inner := parse(lines[end - 1])) or inner[0] != "add" or not is_mem(inner[1][1]):
            continue
        row = [re.sub(r"\bsi\b", "bx", y) for y in lines[i + 1:end - 3] if y != "\tpush\tes"]
        if [parse(y)[0] for y in row[-3:]] != ["mov", "cwd", "idiv"]:
            continue
        row[-3:] = [row[-2], row[-3], row[-1]]
        out = [*lines[:start], f"\tpush\t{inner[1][1]}", *row, "\tshl\tax,8", "\tmov\tsi,ax", *lines[start:i - 5],  # BX by value_in_si
               "\tcwd\t", f"\tmov\tcx,{head[0][1][1]}", "\tidiv\tcx", "\txchg\tdx,ax", "\tmov\tbx,ax", "\tshl\tbx,2", x,
               "\tadd\tbx,si", "\tpop\tax", "\tadd\tbx,ax", *lines[end + 1:]]
        return pointer_table_character(out)
    return lines


def string_result_reuse(lines: list[str]) -> list[str]:
    """After a call to a string function its result pointer stays on the stack (the caller pushed it); Delphi
    passes it on as the next argument, so Borland's re-push of the same local `lea di, T; push ss; push di`
    right after the call goes. The one after it is the next argument."""
    out = list(lines)
    for i in reversed(range(len(out) - 3)):
        q = parse(out[i])
        if q and q[0] == "call" and q[1][0].split()[-1] in FILE_STAYS:  # `Read(F, V)`: F waits for ReadEnd while V is stored
            end = next(k for k in range(i + 1, len(out)) if (r := parse(out[k])) and r[0] == "call")
            file = 4 if parse(out[end - 3])[0] == "add" else 3  # an enclosing_local, or `lea di` of an own local
            if parse(out[end - file])[0] != ("mov" if file == 4 else "lea") or parse(out[end - 2]) != ("push", ["ss"]):
                raise ValueError(f"{q[1][0]}: ReadEnd does not follow")
            del out[end - file:end]
        elif q and q[0] == "call" and q[1][0].split()[-1] in STRING_CALLEES:
            a, b, c = (parse(x) for x in out[i + 1:i + 4])
            if a and a[0] == "lea" and a[1][0] == "di" and b == ("push", ["ss"]) and c == ("push", ["di"]):
                del out[i + 1:i + 4]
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
        if all(r) and [x[0] for x in r[:4]] in (["imul", "mov", s, "imul"] for s in ("inc", "dec")) and r[0][1][0] == "ax" \
                and r[1][1][0] == r[2][1][0] == r[3][1][0] == "dx" and r[3][1][1].startswith("dx,") and is_mem(r[1][1][1]) \
                and r[4][0] == "mov" and r[4][1][0] == "di" and [parse(x) for x in out[i + 5:i + 7]] == [("add", ["di", "dx"]), ("add", ["di", "ax"])]:
            seg = next(k for k in range(i + 7, len(out)) if (p := parse(out[k])) and p[0] != "add")
            if parse(out[seg]) == ("push", [r[4][1][1] + "+2"]) and parse(out[seg + 1]) == ("push", ["di"]) and dead(out, seg + 2, {"ax", "dx"}):
                k = "".join(parse(x)[1][1] for x in out[i + 7:seg])
                add = [f"\tdb\t81h,0C7h,{int(k) & 0xFF},{int(k) >> 8}"] if k else []
                return far_table_2d(out[:i + 1] + ["\tmov\tdx,ax", f"\tmov\tax,{r[1][1][1]}", f"\t{r[2][0]}\tax",
                                                   f"\timul\tax,{'ax' + r[3][1][1][2:]}", f"\tles\tdi,d{r[4][1][1]}", "\tadd\tdi,ax",
                                                   "\tadd\tdi,dx", *add, "\tpush\tes", "\tpush\tdi"] + out[seg + 2:])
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
    for i in range(len(out) - 3):  # `F(T, (G(T2), T2))` pushes T2 with its offset loaded first
        q = [parse(x) for x in out[i:i + 4]]
        if all(q) and q[0][0] == "call" and q[0][1][0].split()[-1] in STRING_CALLEES and q[1][0] == "lea" \
                and q[1][1][0] == "ax" and q[2:] == [("push", ["ss"]), ("push", ["ax"])]:
            out[i + 1:i + 3] = [out[i + 2], out[i + 1]]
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
                if q[1][0].split()[-1] not in STRING_CALLEES:
                    continue  # a call computing the string function's argument
                if parse(out[j + 1]) == lea \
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


def long_loops(body: list[str]) -> list[str]:
    """`for I := K to E` on LongInts, in C `I = K; if (I <= E) { for (;; I++) { S; if (I == E) break; } }`: Delphi tests K
    in DX:AX before it stores it, steps I at the loop's head and enters behind the step. `downto` steps by `I--`. K may be
    a constant or a Word, E a constant."""
    out = list(body)
    word = r"word ptr \[bp([+-]\d+)\]"
    for i in range(len(out) - 12):
        store = [re.fullmatch(rf"\tmov\t{word},(\w+)", x) for x in out[i:i + 2]]
        if not all(store) or int(store[0][1]) != int(store[1][1]) + 2:
            continue
        start = (store[0][2], store[1][2])
        if start == ("0", "ax") and out[i - 1] == "\tmov\tah,0":
            first = ["\txor\tdx,dx"]
        elif start[0] == "0" and start[1].isdigit():
            first = [f"\tmov\tax,{start[1]}", "\txor\tdx,dx"]
        elif start == ("dx", "ax"):
            first = []
        else:
            continue
        high, low = (f"word ptr [bp{m[1]}]" for m in store)
        loads = [f"\tmov\tax,{high}", f"\tmov\tdx,{low}"]
        loaded = out[i + 2:i + 4] == loads
        k = i + 4 if loaded else i + 2
        test = parse(out[k])
        if not test or test[0] != "cmp" or test[1][0] != ("ax" if loaded else high):
            continue
        last_high = test[1][1]
        k += 1
        names: list[str] = []  # the labels and jump targets from here to the loop's top
        shape, last_low = [], ""
        while k < len(out) and ((m := LABEL.match(out[k])) or (q := parse(out[k])) and (q[0].startswith("j") or q[0] == "cmp" and not last_low
                                                                                       and q[1][0] == ("dx" if loaded else low))):
            shape.append(":" if m else q[0])
            names.append(m[1] if m else q[1][0].split()[-1])
            if shape[-1] == "cmp":
                last_low = q[1][1]
            k += 1
        tests = [x for x in shape if x not in (":", "jmp")]
        m = re.fullmatch(word, last_high)
        if len(tests) != 4 or tests[1] != "jne" or tests[2] != "cmp" or shape[-1] != ":" \
                or (last_low != f"word ptr [bp{int(m[1]) - 2:+d}]" if m else not (last_high.isdigit() and last_low.isdigit())):
            continue
        top = names[-1]
        steps = {"add": [f"\tadd\t{low},1", f"\tadc\t{high},0"], "sub": [f"\tsub\t{low},1", f"\tsbb\t{high},0"]}
        end, way = next(((e, way) for e in range(k, len(out) - 3) for way, step in steps.items() if out[e:e + 2] == step
                         and (q := parse(out[e + 2])) and q[0] == "jmp" and q[1][0].split()[-1] == top), (0, ""))
        if not end or not (leave := LABEL.match(out[end + 3])) or not (again := LABEL.match(out[end - 1])):
            continue
        tail = [f"\tcmp\t{'ax' if loaded else high},{last_high}", f"\tjne\tshort {again[1]}", f"\tcmp\t{'dx' if loaded else low},{last_low}"]
        tail = [*loads, *tail] if loaded else tail
        at = next((end - 1 - len(x) for x in ([*tail, f"\tje\tshort {leave[1]}"], [*tail, f"\tjne\tshort {again[1]}", f"\tjmp\tshort {leave[1]}"])
                   if out[end - 1 - len(x):end - 1] == x), None)
        if at is None:
            continue
        body_label, next_label = f"{top}t", f"{top}n"
        STATEMENT_LABELS.update({body_label, next_label})
        past, before, beyond = ("jg", "jl", "ja") if way == "add" else ("jl", "jg", "jb")
        final = [f"\tmov\tax,{low}", f"\tmov\tdx,{high}"] if loaded else []
        out[i:end + 3] = [*first, f"\tcmp\tdx,{last_high}", f"\t{past}\t{leave[1]}", f"\t{before}\t{top}@for", f"\tcmp\tax,{last_low}",
                          f"\t{beyond}\t{leave[1]}", f"{top}@for:", f"\tmov\t{low},ax", f"\tmov\t{high},dx", f"\tjmp\t{body_label}",
                          f"{next_label}:", *steps[way], f"{body_label}:", *out[k:at], *final, f"\tcmp\t{'dx' if loaded else high},{last_high}",
                          f"\tjne\t{next_label}", f"\tcmp\t{'ax' if loaded else low},{last_low}", f"\tjne\t{next_label}"]
        return long_loops(out)
    return out


def rotate_loops(body: list[str]) -> list[str]:
    """A Pascal `for` loop written in C as `for (;;) { S; if (I == E) break; I++; }`: Borland emits
    `T: S; cmp I, E; je O; inc I; jmp T; O:`, Delphi `jmp T; N: inc I; T: S; cmp I, E; jne N; O:`.
    Only when T has no other jump and the increment writes the compared operand. -O- writes the exit as
    `jne K; jmp O; K:`."""
    out = list(body)
    i = 1
    while i < len(out) - 3:
        skip, leave, kept = parse(out[i - 1]), parse(out[i]), LABEL.match(out[i + 1])
        if skip and skip[0] == "jne" and leave and leave[0] == "jmp" and kept and skip[1][0].split()[-1] == kept.group(1):
            end = next((k for k in range(i + 2, min(i + 5, len(out) - 1)) if (q := parse(out[k])) and q[0] == "jmp"), None)
            o = leave[1][0].split()[-1]
            if end and (m := LABEL.match(out[end + 1])) and m.group(1) == o \
                    and sum(bool(re.search(rf"{re.escape(kept.group(1))}(?![\w@])", x)) for x in out) == 2:
                out[i - 1:i + 2] = [f"\tje\tshort {o}"]
        i += 1
    i = 0
    while i < len(out):
        top = LABEL.match(out[i])
        if not top:
            i += 1
            continue
        t = top.group(1)
        refs = [k for k, x in enumerate(out) if (q := parse(x)) and q[1] and q[1][0].split()[-1] == t]
        entry = i > 2 and refs[:1] == [i - 2] and (q := parse(out[i - 1])) and q[0] == "jmp"  # `jle T; jmp O; T:`
        refs = refs[entry:]
        # refs before the last: a `repeat` that starts the body
        if not refs or refs[0] < i or out[refs[-1]].split()[0] != "jmp" or refs[-1] + 1 >= len(out) \
                or not LABEL.match(out[refs[-1] + 1]):
            i += 1
            continue
        j, o = refs[-1], LABEL.match(out[refs[-1] + 1]).group(1)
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
        if entry:
            out[i - 2] = out[i - 2].replace(t, f"{t}e")
        out = out[:i] + [f"{t}e:"] * entry + [f"\tjmp\tshort {t}", f"{n}:"] + step + [f"{t}:"] + out[i + 1:c] + bottom + out[j + 1:]
        i += 1  # an inner loop may start inside this one
    return out


def _displacement(n: int) -> str:
    return f"{n:+d}" if n else ""


def zero_word_store(body: list[str]) -> list[str]:
    """`X := 0` on a Word local or global: Delphi zeroes AX and stores it (`xor ax, ax; mov X, ax`) where Borland
    stores the immediate. Not a half of a LongInt constant (Delphi stores both halves as immediates), and only
    where AX is dead after the store."""
    def zero(line: str) -> bool:
        q = parse(line)
        return bool(q) and q[0] == "mov" and len(q[1]) == 2 and re.match(r"word ptr (?:\[bp-|DGROUP:)", q[1][0]) and q[1][1] == "0"
    out: list[str] = []
    after_pair = False
    for k, line in enumerate(body):
        q = parse(line)
        def place(op: str) -> tuple[str, int] | None:  # (variable, byte offset) of a word store target
            m = re.fullmatch(r"word ptr (?:\[(\w+)([+-]\d+)?\]|(DGROUP:\w+)([+-]\d+)?|(DGROUP:\w+\[\w+)([+-]\d+)?\])", op)
            return (m[1] or m[3] or m[5], int(m[2] or m[4] or m[6] or 0)) if m else None
        def half(j: int) -> bool:  # the other half of a LongInt constant stored to the same variable
            if not 0 <= j < len(body) or not (r := parse(body[j])) or r[0] != "mov" or len(r[1]) != 2 \
                    or not re.fullmatch(r"-?\d+", r[1][1]) or not q or len(q[1]) != 2:
                return False
            here, there = place(q[1][0]), place(r[1][0])
            if here and there and there[1] == here[1] + 2 and 0 < int(r[1][1]) < 0x8000:
                return False  # a whole number of 65536ths is rarer than two Word fields
            return bool(here and there) and here[0] == there[0] and there[1] - here[1] == 2 * (k - j)  # Borland stores the high half first
        element = q and q[0] == "mov" and re.fullmatch(r"word ptr DGROUP:(\w+\[(?:bx|di))([+-]\d+)?\]", q[1][0])
        r = parse(body[k + 1]) if k + 1 < len(body) else None
        if element and zero(line) and r and r[0] == "mov" and r[1][1:] == ["0"] and dead(body, k + 2, {"ax"}) \
                and r[1][0] == f"word ptr DGROUP:{element.group(1)}{_displacement(int(element.group(2) or 0) - 2)}]":
            continue  # the pair is written with its low half
        r = parse(body[k - 1]) if k else None
        if element and zero(line) and r and r[0] == "mov" and r[1][1:] == ["0"] and dead(body, k + 1, {"ax"}) \
                and r[1][0] == f"word ptr DGROUP:{element.group(1)}{_displacement(int(element.group(2) or 0) + 2)}]":
            out += ["\txor\tax,ax", f"\tmov\t{q[1][0]},ax", f"\tmov\t{r[1][0]},ax"]  # a LongInt array element
            continue
        pair = half(k - 1) and not after_pair or half(k + 1)
        after_pair = bool(pair) and half(k - 1) and not after_pair  # this line ends one
        if zero(line) and not pair and dead(body, k + 1, {"ax"}):
            out += ["\txor\tax,ax", f"\tmov\t{q[1][0]},ax"]
        else:
            out.append(line)
    return out


def map_index_dx(body: list[str]) -> list[str]:
    """`Map[X][Y]` on a 251 x 251 map: Delphi loads Y into DX before the row multiply and adds DX;
    Borland's `mov ax, X; imul ax, ax, 251; les r, Map; add r, ax; add r, Y` adds Y from memory. For `Y - 1` or `Y + 1`
    Borland folds the constant into the displacement, Delphi computes it in AX."""
    out = list(body)
    k = 0
    while k + 4 < len(out):
        n = 1  # `inc ax`, `dec ax` or `add ax,n` between X's load and the multiply
        while k + n < len(out) and (p := parse(out[k + n])) and p[0] in ("inc", "dec", "add", "sub") and p[1][0] == "ax" and n < 3:
            n += 1
        w = [parse(x) for x in [out[k], *out[k + n:k + n + 5]]]
        if len(w) == 6 and all(w[:5]) and w[0][0] == "mov" and w[0][1][0] == "ax" and w[1] == ("imul", ["ax", "ax,251"]) \
                and w[2][0] == "les" and w[3] == ("add", [w[2][1][0], "ax"]) and w[4][0] == "add" \
                and w[4][1][0] == w[2][1][0] and "ptr" in w[4][1][1] and dead(out, k + n + 4, {"dx"}):
            r, use = w[2][1][0], out[k + n + 4]
            column = [f"\tmov\tdx,{w[4][1][1]}"]
            if m := re.search(rf"es:\[{r}([+-]1)\]", use):
                column = [f"\tmov\tax,{w[4][1][1]}", f"\t{'dec' if m.group(1) == '-1' else 'inc'}\tax", "\tmov\tdx,ax"]
                use = use.replace(m.group(0), f"es:[{r}]")
            new = column + out[k:k + n + 3] + [f"\tadd\t{r},dx", use]
            out[k:k + n + 5] = new
            k += len(new) - 1
        else:
            k += 1
    return out


def column_first(body: list[str]) -> list[str]:
    """`Map[X][Y]` with a computed Y: Borland forms the row address, then computes Y in AX and adds it; Delphi computes
    Y first and keeps it in DX, or in BX when the row's own computation divides."""
    out = list(body)
    for i in range(3, len(out)):
        q = parse(out[i])
        if not (q and q[0] == "add" and q[1][0] in ("bx", "di") and q[1][1] == "ax" and dead(out, i + 1, {"ax", "dx"})):
            continue
        r = q[1][0]
        k = i - 1
        while k > 1 and (p := parse(out[k])) and p != ("add", [r, "ax"]) and p[0] in COLUMN_OPS and not {r, "es"} & regs_in(out[k]):
            k -= 1
        les = parse(out[k - 1])
        if k == i - 1 or parse(out[k]) != ("add", [r, "ax"]) or not (les and les[0] == "les" and les[1][0] == r):
            continue
        start = k - 2
        while start >= 0 and (p := parse(out[start])) and p[0] in COLUMN_OPS and not {r, "es"} & regs_in(out[start]) \
                and not (p[0] in ("mov", "imul") and p[1][0] in ("ax", "al") and "ax" not in regs_in(p[1][1])):
            start -= 1
        first = parse(out[start]) if start >= 0 else None
        if not (first and first[0] in ("mov", "imul") and first[1][0] in ("ax", "al")):
            continue
        row, column = out[start:k], out[k + 1:i]
        if not any((p := parse(x)) and p[0] == "imul" for x in row):
            continue
        keep = "bx" if any(parse(x)[0] in ("cwd", "idiv") for x in row) else "dx"
        base = "di" if keep == "bx" else r
        after = [re.sub(rf"\b{r}\b", base, x) for x in out[i + 1:i + 2]] if base != r else out[i + 1:i + 2]
        out[start:i + 2] = column + [f"\tmov\t{keep},ax"] + [re.sub(rf"\b{r}\b", base, x) for x in row] \
            + [f"\tadd\t{base},ax", f"\tadd\t{base},{keep}"] + after
    return out


COLUMN_OPS = {"mov", "xor", "shl", "shr", "sar", "sub", "add", "inc", "dec", "cwd", "idiv", "imul"}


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
            around = parse(out[k + 2]) if k + 4 < len(out) else None  # out of range: `je L; jmp T; L:`
            far_jump = jump[0] == "je" and around and around[0] == "jmp" and (lm := LABEL.match(out[k + 3])) \
                and lm.group(1) == jump[1][0].split()[-1] \
                and not LABEL.match(out[k + 4])  # an `||` shares its arm: `L: T0:`
            if jump[0] == "jne" or far_jump:
                target = (around if far_jump else jump)[1][0].split()[-1]
                at = next((m for m, x in enumerate(out) if (lm := LABEL.match(x)) and lm.group(1) == target), None)
                refs = sum(1 for x in out if (r := parse(x)) and r[1] and r[1][0].split()[-1] == target)
                before = parse(out[at - 1]) if at else None
                if at is not None and refs == 1 and before and before[0] in ("jmp", "ret", "retf") \
                        and at + 1 < len(out) and (r := parse(out[at + 1])) and r[0] == "cmp" and r[1][0] == operand:
                    nxt = at + 1
            if nxt is None or nxt + 1 >= len(out) or not (r := parse(out[nxt + 1])) or r[0] not in ("je", "jne") \
                    or not re.fullmatch(r"-?\d+", parse(out[nxt])[1][1]) \
                    or parse(out[nxt])[1][1] in {parse(out[c])[1][1] for c in chain}:  # a `case` never repeats a label
                break
            chain.append(nxt)
            k = nxt
        if len(chain) < 2 or not dead(out, i, {"ax"}):
            i += 1
            continue
        for c in chain:
            out[c] = f"\tcmp\tal,{parse(out[c])[1][1]}"
        out.insert(i, f"\tmov\tal,{operand}")
        i += 2  # an arm may hold a chain of its own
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
        first = "\txor\tax,ax" if start == "0" else f"\tmov\tax,{start}"
        out[i:i + 4] = [first, out[i + 2], out[i + 3], f"\tmov\t{var},ax"]
    return out


def counted_loop_entry(lines: list[str]) -> list[str]:
    """for_entry for the C `I = K; if (I > E) goto out; goto body; next: I++; body:` with any start value and either
    jump form: `mov I,ax; mov ax,I; cmp ax,E; jg O` -> `cmp ax,E; jg O; mov I,ax`. The step after the test tells the
    loop from an assignment followed by an `if`."""
    out = list(lines)
    for i in range(len(out) - 8):
        store = parse(out[i])
        if not (store and store[0] == "mov" and re.fullmatch(r"(word|byte) ptr \[bp-\d+\]", store[1][0])
                and re.fullmatch(r"ax|al|-?\d+", store[1][1])):
            continue
        var, start = store[1]
        ax = "al" if var.startswith("byte") else "ax"
        test = parse(out[i + 2])
        if parse(out[i + 1]) != ("mov", [ax, var]) or not test or test[0] != "cmp" or test[1][0] != ax or var in test[1][1]:
            continue
        jump, end = parse(out[i + 3]), i + 4
        if not jump or jump[0] not in INVERSE:
            continue
        while end < len(out) and (LABEL.match(out[end]) or (parse(out[end]) or ("",))[0] == "jmp"):
            end += 1
        if end >= len(out) or parse(out[end]) not in (("inc", [var]), ("dec", [var])):
            continue
        near, after = out[i + 3:end], end + 1  # the jumps and labels between the test and the step
        while after < len(out) and LABEL.match(out[after]):
            after += 1
        inside = {LABEL.match(x).group(1) for x in out[end + 1:after] + near if LABEL.match(x)}
        targets = [(parse(x) or ("", [""]))[1][0].split()[-1] for x in near if parse(x)]
        leave = [t for t in targets if t not in inside]
        if len(set(leave)) != 1 or after == end + 1:
            continue
        exits = INVERSE[jump[0]] if targets[0] in inside else jump[0]
        labels = near[max(k for k, x in enumerate(near) if parse(x)) + 1:]
        body_label = LABEL.match(out[end + 1]).group(1)
        load = [] if start == ax else [f"\tmov\t{ax},{start}"]
        out[i:end] = load + [out[i + 2], f"\t{exits}\t{leave[0]}", f"\tmov\t{var},{ax}", f"\tjmp\t{body_label}"] + labels
    return out


def shared_exit(lines: list[str]) -> list[str]:
    """`jcc A; ...; jcc B; A: jmp X; B:`: Borland sends every failed term of a condition to one long jump; Delphi gives
    each its own (`jcc X`, which wasm expands when X is out of range)."""
    out = list(lines)
    for i in range(1, len(out) - 2):
        a, last, b = LABEL.match(out[i]), parse(out[i - 1]), LABEL.match(out[i + 2])
        q = parse(out[i + 1])
        if not (a and b and last and last[0] in INVERSE and last[1][0].split()[-1] == b.group(1)
                and q and q[0] == "jmp" and not q[1][0].startswith(("word ptr", "far ptr"))):
            continue
        if i > 2 and (r := parse(out[i - 3])) and r[0] in INVERSE and (r := parse(out[i - 2])) and r[1][0] in ("al", "ax"):
            continue  # the tests of a `case` with an empty arm
        uses = [k for k, x in enumerate(out) if k != i and re.search(rf"{re.escape(a.group(1))}(?![\w@])", x)]
        if uses and all(k < i and (r := parse(out[k])) and r[0] in INVERSE for k in uses):
            for k in uses:
                out[k] = f"\t{parse(out[k])[0]}\t{q[1][0].split()[-1]}"
            out[i - 1:i + 2] = [f"\t{INVERSE[last[0]]}\t{q[1][0].split()[-1]}"]
            return shared_exit(out)
    return out


def indexed_pointer_copy(lines: list[str]) -> list[str]:
    """`with P^.Items[I]` on a frame pointer: `mov di,P; mov dx,P+2; add di,..; mov T,di; mov T+2,dx` ->
    `les di,P; add di,..; mov T,di; mov T+2,es`."""
    out = list(lines)
    for i in range(len(out) - 5):
        a, b = parse(out[i]), parse(out[i + 1])
        m = re.fullmatch(r"word ptr \[bp-(\d+)\]", a[1][1]) if a and a[0] == "mov" and a[1][0] == "di" else None
        if not m or b != ("mov", ["dx", f"word ptr [bp-{int(m.group(1)) - 2}]"]):
            continue
        k = i + 2
        while (q := parse(out[k])) and q[0] == "add" and q[1][0] == "di":
            k += 1
        s, t = parse(out[k]), parse(out[k + 1])
        n = re.fullmatch(r"word ptr \[bp-(\d+)\]", s[1][0]) if s and s[0] == "mov" and s[1][1] == "di" else None
        if n and k > i + 2 and t == ("mov", [f"word ptr [bp-{int(n.group(1)) - 2}]", "dx"]) and dead(out, k + 2, {"dx"}):
            out[i:k + 2] = [f"\tles\tdi,dword ptr [bp-{m.group(1)}]",
                             *(f"\tdb\t81h,0C7h,{int(q[1][1])},0" if (q := parse(x)) and q[0] == "add" and re.fullmatch(r"\d+", q[1][1])
                               and int(q[1][1]) < 128 else x for x in out[i + 2:k + 1]), f"\tmov\t{t[1][0]},es"]  # Delphi's imm16
    return out


def zero_extended_compare(lines: list[str]) -> list[str]:
    """`Integer = Word` as LongInts: Delphi evaluates the right operand first, into BX:CX, zero extension included, where
    Borland folds the zero high word (`cwd; or dx,dx; jne F; cmp ax,W` or a pushed zero)."""
    out = list(lines)
    i = 1
    while i < len(out) - 4:
        q = [parse(x) for x in out[i:i + 5]]
        if parse(out[i]) == ("cwd", []) and all(q[1:4]):
            if q[1] == ("or", ["dx", "dx"]) and q[2][0] in INVERSE and q[3][0] == "cmp" and q[3][1][0] == "ax" \
                    and re.fullmatch(r"word ptr (\[bp[+-]\d+\]|DGROUP:\w+)", q[3][1][1]):
                k = i
                while k and (r := parse(out[k - 1])) and r[0] in ("les", "mov", "imul", "add", "xor", "cbw", "shl", "dec", "inc") \
                        and not (r[1] and is_mem(r[1][0])) and not any(regs_in(o) & {"cx", "bx", "dx"} for o in r[1]):
                    k -= 1
                if k < i:
                    out[i + 1], out[i + 3] = "\tcmp\tdx,bx", "\tcmp\tax,cx"
                    out[k:k] = [f"\tmov\tax,{q[3][1][1]}", "\txor\tdx,dx", "\tmov\tcx,ax", "\tmov\tbx,dx"]
                    i += 4
            elif q[1][0] == "pop" and q[2] == ("cmp", [q[1][1][0], "dx"]) and q[3][0] in ("jne", "je") and q[4] and q[4][0] == "cmp" \
                    and q[4][1][1] == "ax" and re.fullmatch(r"word ptr \[bp[+-]\d+\]", q[4][1][0]):
                k = next((k for k in range(i - 1, 0, -1) if parse(out[k]) == ("push", ["ax"])
                          and parse(out[k - 1]) == ("xor", ["ax", "ax"])), None)
                if k is not None and not any(LABEL.match(x) for x in out[k:i]):
                    out[i + 1:i + 5] = ["\tmov\tcx,ax", "\tmov\tbx,dx", f"\tmov\tax,{q[4][1][0]}", "\txor\tdx,dx",
                                        "\tcmp\tdx,bx", out[i + 3], "\tcmp\tax,cx"]
                    del out[k - 1:k + 1]
        i += 1
    return out


def pointer_compare(lines: list[str]) -> list[str]:
    """A far pointer behind ES:DI compared for equality: Borland has its offset in DX and segment in AX, Delphi the
    reverse. High words are compared first."""
    out = list(lines)
    for i in range(len(out) - 4):
        q = [parse(x) for x in out[i:i + 5]]
        if all(q) and [x[0] for x in q] in (["mov", "mov", "cmp", "jne", "cmp"], ["mov", "mov", "cmp", "je", "cmp"]) \
                and q[0][1][0] == "dx" and q[1][1][0] == "ax" and q[0][1][1].startswith("word ptr es:[di") \
                and q[1][1][1].startswith("word ptr es:[di") and q[2][1][0] == "ax" and q[4][1][0] == "dx" \
                and dead(out, i + 5, {"ax", "dx"}):
            out[i:i + 5] = [f"\tmov\tax,{q[0][1][1]}", f"\tmov\tdx,{q[1][1][1]}", f"\tcmp\tdx,{q[2][1][1]}", out[i + 3], f"\tcmp\tax,{q[4][1][1]}"]
    return out


def pointer_copy(lines: list[str]) -> list[str]:
    """A far pointer copied between frame slots through AX:DX: `les di,S; mov T,di; mov T+2,es`. A slot is a pointer
    when the procedure loads T with `les`, a `with` temporary when it sets T once; ES:DI then still holds it for the
    next load."""
    out = list(lines)
    stores = collections.Counter(q[1][0] for x in lines if (q := parse(x)) and q[0] == "mov")
    pointers = {q[1][1] for x in out if (q := parse(x)) and q[0] == "les" and q[1][1].startswith("dword ptr [bp")}
    slot = re.compile(r"word ptr \[bp([+-]\d+)\]")
    i = 0
    while i + 3 < len(out):
        q = [parse(x) for x in out[i:i + 4]]
        if all(q) and [x[0] for x in q] == ["mov"] * 4 and all(len(x[1]) == 2 for x in q):
            s, s2, t, t2 = (slot.fullmatch(x) for x in (q[0][1][1], q[1][1][1], q[2][1][0], q[3][1][0]))
            if all((s, s2, t, t2)) and [q[0][1][0], q[1][1][0], q[2][1][1], q[3][1][1]] == ["ax", "dx", "ax", "dx"] \
                    and int(s2.group(1)) == int(s.group(1)) + 2 and int(t2.group(1)) == int(t.group(1)) + 2 \
                    and f"dword ptr [bp{int(t.group(1)):+d}]" in pointers and stores[q[2][1][0]] == 1 \
                    and dead(out, i + 4, {"ax", "dx"}):
                out[i:i + 4] = [f"\tles\tdi,dword ptr [bp{int(s.group(1)):+d}]", f"\tmov\t{q[2][1][0]},di", f"\tmov\t{q[3][1][0]},es"]
        i += 1
    return out


def field_add(body: list[str]) -> list[str]:
    """`F := F + K` on a word field through ES: Borland adds in memory (`add word ptr es:[di+n],K`), Delphi
    loads, adds and stores through AX. Only where AX is dead after the add."""
    out = list(body)
    i = 0
    while i < len(out):
        q = parse(out[i])
        if q and q[0] in ("add", "sub") and len(q[1]) == 2 and q[1][0].startswith("word ptr es:") \
                and re.fullmatch(r"-?\d+", q[1][1]) and dead(out, i + 1, {"ax"}) \
                and (parse(out[i + 1]) or ("",))[0] not in ("adc", "sbb"):  # Inc on a LongInt adds in memory
            field, k = q[1]
            out[i:i + 1] = [f"\tmov\tax,{field}", f"\t{q[0]}\tax,{k}", f"\tmov\t{field},ax"]
            i += 3
            continue
        i += 1
    return out


def arm_ends(lines: list[str]) -> list[str]:
    """Drops rtl.h's ARM_ENDS() instructions. One that is all of an arm before its `goto` keeps Delphi's `jcc over; jmp L`:
    the label over the jump becomes a statement label, which `collapse_branches` and `jump_to_next` leave alone."""
    out: list[str] = []
    for i, x in enumerate(lines):
        if not re.fullmatch(r"\tmov\tcx,-?(2[89]|3[012])\d{3}", x):
            out.append(x)
            continue
        test, leave = parse(out[-1]) if out else None, parse(lines[i + 1]) if i + 1 < len(lines) else None
        if test and leave and test[0] in INVERSE and leave[0] == "jmp" and i + 2 < len(lines) \
                and lines[i + 2] == f"{test[1][0].split()[-1]}:":
            over = f"OVER{int(x.rsplit(',', 1)[1]) & 0xFFFF}_{len(lines) - i}"  # its source line and place: unique in the file
            out[-1] = f"\t{test[0]}\t{over}"
            lines = [*lines[:i + 2], f"{over}:", *lines[i + 2:]]
            return out + arm_ends(lines[i + 1:])
    return out


def rewrite_proc(body: list[str], result: set[str], pointers: set[int], frame: int | None = None) -> list[str]:
    global RESULT, POINTERS  # read by dead() and far_args(); one procedure is rewritten at a time
    RESULT, POINTERS = result, pointers
    body = arm_ends(body)
    body = system_reals(double_division(double_temporary(double_statements(double_table_element(double_memory_operands(body)), frame), frame)))
    body = assembler_forms(field_add((list if IF_CHAIN else case_register)(column_first(map_index_dx(zero_word_store(for_entry(rotate_loops(long_loops(near_long_store(long_result_compare(long_mul_operands(far_factors(long_div_args(divisor_in_cx(table_elements(long_store(record_elements(first_field(row_pointer_element(pointer_table_character(enclosing_self_reload(enclosing_local(byte_indexed_sum_marked(method_store(body)))))))))))))))))))))))), frame)
    rules = [spilled_element, local_reference, long_add_const, delphi_arith, collapse_branches, boolean_increment, reload_pass, uncross, back_tail, arm_duplication, nested_string_result, long_order, swapped_long, index_order, store_order, with_temporary, sink_les, element_copy, rename_bx, byte_indexed_sum, with_field_pointer, remainder_row, frame_array_index, indexed_field_arg, long_spill, constant_minus_long, indexed_far_arg, with_pointer_copy,
             divide_order, embedded_self_call, far_args, frame_pointer_args, with_temporary, virtual_self, far_field_args, lambda x: reload_pass(x, frame_only=True), unspilled_with, idioms, store_tail, store_order, long_pair_names, pair_copy_names, subtract_order, index_order, repeat_address, string_param, string_result_reuse, indexed_long_store, near_element_arg, unthread, unthread_arm, long_copy_names, empty_compare_arm, part_value, times_six, abs_encoding, code_literal, class_reference, far_global_index, stored_pointer_reload, unread_with, far_table_2d, stored_value_first, popped_compare, byte_below_zero, unsigned_product, zero_extended_arg, field_zero, variable_minus_ax, long_mul_args, long_right_first, long_abs, long_negated, pushed_double, long_argument_names, long_low_word, set_mask, long_add_fields, stacked_long_store, stacked_field_value, long_value_first, word_right_first, long_call_compare, widened_store, long_field_names, long_compare_pair, long_compare_order, repeated_long_copy, jump_to_next, last_if_in_loop, remainder_operand, frame_array_index, long_add_element, near_table_2d, scale_by_six, result_pointer, record_param, single_exit, frame_array_sum, embedded_param_call, element_index_order, compare_through_ax, long_sum_order, left_before_pointer, held_divisor, global_compared_first, element_long_store, add_unsigned_low, label_les_reload, frame_les_reload, counted_loop_entry, shared_exit, zero_extended_compare, pointer_compare, pointer_copy, indexed_pointer_copy, stored_pointer_reload, with_reload, typecast_reload, set_test, long_and_constant, long_negate, byte_index, field_index_first, bool_store, bool_or_value, global_les_reload, object_lifetime, word_element_copy, long_test, enclosing_compare_order, enclosing_long_add, enclosing_operand_last, enclosing_frame_passed, enclosing_frame_kept, unshort_jumps]
    if any(re.search(r"\bjmp\tword ptr cs:", x) for x in body):
        rules[rules.index(rename_bx)] = switch_dispatch  # Delphi's `case` dispatch keeps BX
        body = switch_tail_copies(switch_arm_copies(body))
    for rule in rules:
        body = rule(body)
    return unstored_with(body, frame)


def significant_names(lines: list[str]) -> list[str]:
    """A name that straddles Borland's input buffer keeps all its characters in the listing; cut it like the others."""
    return [x if ";" in x else re.sub(rf"\b([A-Z_]\w{{{IDENT - 1}}})\w+", r"\1", x) for x in lines]


def pretested_loops(lines: list[str]) -> list[str]:
    """`for (P = Head; P != 0; P = P->Next)`: Borland tests at the bottom, behind the store both ends of the loop share,
    `load Head; jmp T; B: S; load Next; T: store P; mov ax,P; or ax,P+2; jne B`. Delphi's `while` tests at the top:
    `load Head; store P; T: test; je O; S; load Next; store P; jmp T; O:`. A C `while` is the same, with or without such a store."""
    out = list(lines)
    i = 0
    while i < len(out) - 1:
        enter, top = parse(out[i]), LABEL.match(out[i + 1])
        if not (enter and enter[0] == "jmp" and top):
            i += 1
            continue
        test, body = enter[1][0].split()[-1], top.group(1)
        at = next((k for k in range(i + 2, len(out)) if out[k] == f"{test}:" or re.search(r"\bendp\b", out[k])), len(out) - 1)
        end, last = at + 1, None
        back = re.compile(rf"{re.escape(body)}(?![\w@])")
        while end < len(out) and ((q := parse(out[end])) or (label := LABEL.match(out[end]))):  # up to the last jump back to the body
            if not q and not label[1].startswith("@@"):  # a label of the condition itself: only the condition jumps there
                named = re.compile(rf"{re.escape(label[1])}(?![\w@])")
                if any(parse(x) and named.search(x) and not at < n < end for n, x in enumerate(out)):
                    break
            if q and q[0] in INVERSE:
                target = q[1][0].split()[-1]
                skips = end + 2 < len(out) and out[end + 2] == f"{target}:" and parse(out[end + 1])
                if body in (target, skips and skips[1][0].split()[-1]):
                    last = (end, skips, q[0])
                    if not any(parse(x) and back.search(x) for x in out[end + (2 if skips else 1):]):
                        break
            end += 1
        if last is None:
            i += 1
            continue
        end, far, jump = last
        condition = out[at + 1:end]
        store = list(itertools.takewhile(lambda x: (q := parse(x)) and q[0] == "mov" and is_mem(q[1][0]) and q[1][1] in ("ax", "dx"), condition))
        if not store and (q := parse(condition[0])) and q[0] in ("inc", "dec") and is_mem(q[1][0]):
            store = condition[:1]  # `for (X--; C; X--)`
        named = re.compile(rf"{re.escape(test)}(?![\w@])")
        others = [n for n, x in enumerate(out) if n != i and parse(x) and named.search(x)]
        early = [x for x in condition if parse(x) and back.search(x)]  # `Hi > A || Hi == A && Lo >= B`
        if out[at] != f"{test}:" or others and (store or not all(n < at for n in others)) \
                or early and (store or not all(parse(x)[0] in INVERSE for x in early)):
            i += 1
            continue
        leave, turn = f"{test}o", f"{test}e"  # an arm of the body ends at `turn`, Delphi's jump back
        STATEMENT_LABELS.update({test, leave, turn})
        statements = [f"{body}:"] * bool(early) + [named.sub(turn, x) if parse(x) else x for x in out[i + 2:at]] \
            + [f"{turn}:"] * any(n > i for n in others)
        out[i:end + (3 if far else 1)] = [*store, f"{test}:", *condition[len(store):], f"\t{jump if far else INVERSE[jump]}\t{leave}",
                                          *statements, *store, f"\tjmp\t{test}", f"{leave}:"]
        i += len(store) + 1
    return out


def inline_parts(lines: list[str], parts: set[str]) -> list[str]:
    """A `static` routine is a part of the Pascal routine that calls it: Borland cannot compile the longest ones whole.
    Its body replaces each call, on the caller's frame, with the arguments in place of the parameters: words in the
    caller's frame, or constants the part only stores. Its locals are the caller's stack slots at the same offsets, as
    in Delphi, where each `case` arm reuses them; `main` rewrites such a part by itself (PARTn_NAME) before `splice_parts`
    puts it in its caller. A part changes no parameter and may call earlier parts."""
    bodies: dict[str, tuple[list[str], int]] = {}
    frames: dict[str, str] = {}
    apart: list[str] = []
    copies = itertools.count(1)

    def expand(code: list[str], whole: bool = False) -> list[str]:
        done: list[str] = []
        for x in code:
            q = parse(x)
            part = bodies.get(q[1][0].split()[-1]) if q and q[0] == "call" else None
            if part is None:
                done.append(x)
                continue
            far = bool(done) and parse(done[-1]) == ("push", ["cs"])
            if far:
                done.pop()
            text, words = part
            arguments: list[str] = []
            while len(arguments) < words:
                y = parse(done[-1])
                if y is None or y[0] != "push" or not re.fullmatch(r"word ptr \[bp[+-]\d+\]|-?\d+", y[1][0]):
                    raise SystemExit(f"{q[1][0]}: an argument that is neither in the caller's frame nor a constant")
                arguments.append(y[1][0])
                done.pop()
            first, copy = 6 if far else 4, next(copies)

            def argument(m: re.Match[str], first: int = first, arguments: list[str] = arguments) -> str:
                at, value = int(m[2]) - first, arguments[(int(m[2]) - first) // 2]
                if not value.startswith("word"):
                    return value if m[1] == "word" and not at % 2 else m[0]
                return f"{m[1]} ptr [bp{int(value[12:-1]) + at % 2:+d}]"

            caller, name = done, q[1][0].split()[-1]
            if whole and name in frames:
                done = []
            for y in text:
                if y.lstrip().startswith(";"):
                    done.append(y)
                    continue
                y = re.sub(r"\b(word|byte|dword) ptr \[bp\+(\d+)\]", argument, y)
                y = re.sub(r"@(\d+)(?=:|$)", lambda m, copy=copy: f"@{copy}00{m[1]}", y)
                value, store = parse(done[-1]) if done else None, parse(y)
                if value and store and value[0] == store[0] == "mov" and re.fullmatch(r"-?\d+", value[1][1]) \
                        and value[1][0] == store[1][1] and "ptr" in store[1][0]:
                    done[-1] = f"\tmov\t{store[1][0]},{value[1][1]}"  # a constant, stored
                elif value and store and value[0] == store[0] == "mov" and len(done) > 1 and (high := parse(done[-2])) \
                        and high[0] == "mov" and all(re.fullmatch(r"-?\d+", z[1][1]) for z in (high, value)) \
                        and store[1][1] == high[1][0] != value[1][0] and "ptr" in store[1][0]:
                    done[-2:] = [f"\tmov\t{store[1][0]},{high[1][1]}", done[-1]]  # a LongInt's high word; the low one follows
                else:
                    done.append(y)
            if whole and name in frames:
                part_name = f"PART{copy}_{name}"
                apart.extend([f"{part_name}\tproc\tfar", frames[name], *done, "\tleave\t", "\tret\t", f"{part_name}\tendp"])
                done = [*caller, f"\tcall\tfar ptr {part_name}"]
        return done

    out: list[str] = []
    name = ""
    for x in lines:
        if re.search(r"\bproc\b", x) and x.split()[0] in parts:
            name = x.split()[0]
            body: list[str] = []
        elif not name:
            out.append(x)
        elif re.search(r"\bendp\b", x):
            body = [y for y in body if y not in ("\tpush\tsi", "\tpop\tsi")]  # a value (part_value) or an address, for DI
            code = [k for k, y in enumerate(body) if parse(y)]
            head, tail = [parse(body[k]) for k in code[:2]], [parse(body[k]) for k in code[-2:]]
            framed = head[0][0] == "enter"
            first = code[0 if framed else 1] + 1
            if not framed and head != [("push", ["bp"]), ("mov", ["bp", "sp"])] or tail[1][0] not in ("ret", "retf") \
                    or tail[0] != (("leave", []) if framed else ("pop", ["bp"])) \
                    or any(re.search(r"\b(di|sp)\b", y) for y in body[first:code[-2]] if parse(y)):
                raise SystemExit(f"{name}: a static routine with saved registers")
            if framed:
                frames[name] = body[code[0]]
            bodies[name] = expand(body[first:code[-2]]), int((tail[1][1] or ["0"])[0] or 0) // 2
            name = ""
        else:
            body.append(x)
    whole = expand([y for y in out if not (m := re.fullmatch(r"\w+\tequ\t(\w+)", y)) or m[1] not in bodies], whole=True)
    return apart + whole


def splice_parts(lines: list[str]) -> list[str]:
    """The rewritten PARTn_NAME procedures of `inline_parts`, without entry and exit, in place of their calls."""
    parts: dict[str, list[str]] = {}
    out: list[str] = []
    part: list[str] | None = None
    for x in lines:
        if m := re.fullmatch(r"(PART\d+_\w+)\t(proc\tfar|endp)", x):
            if m[2] == "endp":
                code = [k for k, y in enumerate(part or []) if parse(y)]
                part = (part or [])[code[0] + 1:code[-2]]
                parts[m[1]], part = part, None
            else:
                part = []
        elif part is not None:
            part.append(x)
        elif (m := re.fullmatch(r"\tcall\tfar ptr (PART\d+_\w+)", x)) and m[1] in parts:
            out.extend(parts[m[1]])
        else:
            out.append(x)
    return unshort_jumps(out) if parts else out


def main() -> int:
    lines = significant_names(Path(sys.argv[1]).read_text(encoding="latin-1").splitlines())
    source = canonical(Path(sys.argv[3]).read_text(encoding="latin-1"))
    lines = inline_parts(pretested_loops(lines), {name[:IDENT] for name in re.findall(r"^static\b[^;(=]*\b(\w+)\s*\(", source, re.M)})
    results = {name.upper()[:IDENT]: RESULT_HALVES.get(kind, ALL_RESULT) for kind, name in re.findall(
        r"^(\w+)\s+(?:far\s+|near\s+)?pascal\s+(\w+)\s*\(", source, re.M)}
    slots = pointer_slots(source)
    for fn, local in local_pointer_slots(source).items():
        slots[fn] = slots.get(fn, set()) | local
    # `/* FRAME n */` before a definition: the Pascal frame holds n bytes, unused locals included.
    frames = {name.upper()[:IDENT]: int(n) for n, name in re.findall(
        r"/\* FRAME (\d+) \*/\s*\n(?:/\* [A-Z ]+ \*/\s*\n)*\w+\s+(?:far\s*\*\s*)?(?:far\s+|near\s+)?pascal\s+(\w+)\s*\(",
        source)}
    # `/* STRING RESULT */` before a definition: the first parameter is Delphi's hidden `string` result pointer,
    # which the caller pushes first and also pops, so the callee returns 4 bytes fewer.
    string_results = {name.upper()[:IDENT] for name in re.findall(
        r"/\* STRING RESULT \*/\s*\n(?:/\* FRAME \d+ \*/\s*\n)?\w+\s+(?:far\s*\*\s*)?(?:far\s+|near\s+)?pascal\s+(\w+)\s*\(",
        source)}
    global REF_CALLEES
    REF_CALLEES = {name.upper()[:IDENT]: {int(x) for x in positions.split()} or {0} for positions, name in re.findall(
        r"/\* REF ARGS((?: \d)*) \*/\s*extern[^;(]*\bpascal\s+(\w+)\s*\(", source)}
    REF_CALLEES |= {name.upper()[:IDENT]: set() for name in re.findall(
        r"/\* VALUE ARGS \*/\s*extern[^;(]*\bpascal\s+(\w+)\s*\(", source)}
    global STRING_CALLEES
    STRING_CALLEES = string_results | {name.upper()[:IDENT] for name in re.findall(
        r"/\* STRING RESULT \*/\s*(?:/\* REF ARGS[ \d]* \*/\s*)?extern[^;(]*\bpascal\s+(\w+)\s*\(", source)}
    global FILE_STAYS
    FILE_STAYS = {name.upper()[:IDENT] for name in re.findall(r"/\* FILE STAYS \*/\s*extern[^;(]*\bpascal\s+(\w+)\s*\(", source)}
    global FAR_GLOBALS, CALLEE_PUSHES, ENCLOSED_CALLEES, FAR_RESULTS, VALUE_CALLEES, FAR_ARRAYS, ARM_CALLS, IF_CHAIN, TYPECASTS, WITH_CALL, NEGATED_COMPARE
    FAR_ARRAYS = {n.upper()[:IDENT] for n in re.findall(r"^extern[^;(]*\bfar\s*\*\s*near\s+pascal\s+(\w+)\s*\[\d*\]\s*;",
                                              source, re.M)}
    VALUE_CALLEES = {n.upper()[:IDENT] for n, params in re.findall(r"\bpascal\s+(\w+)\s*\(([^)]*)\)\s*;",
                                                   source)
                     if "TObject" in params and "*" not in params}
    FAR_RESULTS = {n.upper()[:IDENT] for n in re.findall(r"\bfar\s*\*\s*far\s+pascal\s+(\w+)\s*\(",
                                               source)}
    CALLEE_PUSHES = callee_pushes(source)
    ENCLOSED_CALLEES = {name.upper()[:IDENT] for name in re.findall(r"\bpascal\s+(\w+)\s*\([^)]*\bEnclosing\)", source)}
    FAR_GLOBALS = {n.upper()[:IDENT] for n in re.findall(r"^extern[^;(]*\bfar\s*\*\s*near\s+pascal\s+(\w+)\s*;",
                                               source, re.M)}
    arm_calls = {name.upper()[:IDENT] for name in re.findall(
        r"/\* ARM CALLS \*/\s*\n(?:/\* FRAME \d+ \*/\s*\n)?\w+\s+(?:far\s*\*\s*)?(?:far\s+|near\s+)?pascal\s+(\w+)\s*\(", source)}
    with_calls = {name.upper()[:IDENT] for name in re.findall(
        r"/\* WITH CALL \*/\s*\n(?:/\* FRAME \d+ \*/\s*\n)?\w+\s+(?:far\s*\*\s*)?(?:far\s+|near\s+)?pascal\s+(\w+)\s*\(", source)}
    if_chains = {name.upper()[:IDENT] for name in re.findall(
        r"/\* IF CHAIN \*/\s*\n(?:/\* FRAME \d+ \*/\s*\n)?\w+\s+(?:far\s*\*\s*)?(?:far\s+|near\s+)?pascal\s+(\w+)\s*\(", source)}
    typecasts = {name.upper()[:IDENT] for name in re.findall(
        r"/\* TYPECASTS \*/\s*\n(?:/\* FRAME \d+ \*/\s*\n)?\w+\s+(?:far\s*\*\s*)?(?:far\s+|near\s+)?pascal\s+(\w+)\s*\(", source)}
    negated = {name.upper()[:IDENT] for name in re.findall(
        r"/\* NEGATED COMPARE \*/\s*\n(?:/\*.*\*/\s*\n)*\w+\s+(?:far\s*\*\s*)?(?:far\s+|near\s+)?pascal\s+(\w+)\s*\(", source)}
    wide = {name.upper()[:IDENT] for name in re.findall(
        r"/\* WIDE SUB \*/\s*\n(?:/\* FRAME \d+ \*/\s*\n)?\w+\s+(?:far\s*\*\s*)?(?:far\s+|near\s+)?pascal\s+(\w+)\s*\(", source)}
    unsaved = {name.upper()[:IDENT] for name in re.findall(
        r"/\* DI UNSAVED \*/\s*\n(?:/\* FRAME \d+ \*/\s*\n)?\w+\s+(?:far\s*\*\s*)?(?:far\s+|near\s+)?pascal\s+(\w+)\s*\(", source)}
    global KEPT_ADDS
    negative_adds = {name.upper()[:IDENT]: set(values.split()) for values, name in re.findall(
        r"/\* ADD NEGATIVE ([\d ]+) \*/\s*\n\w+\s+(?:far\s*\*\s*)?(?:far\s+|near\s+)?pascal\s+(\w+)\s*\(", source)}
    small_frames: list[str] = []
    name = ""
    out: list[str] = []
    body: list[str] | None = None
    for line in equal_arms(lines):
        if re.search(r"\bproc\b", line):
            name = line.split()[0]
            out.append(line)
            body = []
            copies_with = False
        elif re.search(r"\bendp\b", line) and body is not None:
            ARM_CALLS = name in arm_calls
            IF_CHAIN = name in if_chains
            TYPECASTS = name in typecasts
            NEGATED_COMPARE = name in negated
            WITH_CALL = name in with_calls
            KEPT_ADDS = negative_adds.get(name, set())
            try:
                body = rewrite_proc(body, set() if name.startswith("PART") else results.get(name, ALL_RESULT), slots.get(name, set()) if not name.startswith("PART") else {
                    -int(m[1]) for x in body if (m := re.fullmatch(r"\tles\t\w+,dword ptr \[bp-(\d+)\]", x))}, frames.get(name))
            except ValueError as e:
                small_frames.append(f"{name}: {e}")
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
            if (text := line.strip(" \t;")) and line.lstrip().startswith(";"):  # the next line of C source
                body = with_copy(body, name.startswith("PART")) if copies_with else body
                text = re.sub(r"^(?:const )?\w+ (?:far )?\*(?=With\w* = )", "", text)  # a declaration with its first value
                copies_with = name.startswith("PART") and re.match(r"L\.With\w* = &?[A-Z]", text) is not None or bool(re.fullmatch(r"With\w* = ENCLOSING_VALUE\([\w *]+, \w+, -?\d+\)", text) or re.fullmatch(r"(?:(?:L\.(?:\w+\.)+)?With\w* = &?|(?:L\.(?:\w+\.)*)?With\w* = \([\w ]+\*\))\w[\w>.\[\] -]*;?", text))
            if not line.lstrip().startswith(";"):
                body.append(line)
            elif re.match(r"\s*;\t\s*\S", line) and body and LABEL.match(body[-1]):
                STATEMENT_LABELS.add(LABEL.match(body[-1]).group(1))  # a C statement starts at this label
        else:
            out.append(line)
    if small_frames:
        raise SystemExit("\n".join(small_frames))
    out = splice_parts(out)
    for divide in ("SYSDOUBLEDIVIDE", "SYSDIVIDEBYDOUBLE"):
        if any(x.endswith(f" {divide}") for x in out):
            end = next(k for k in reversed(range(len(out))) if parse(out[k]) == ("end", []))
            out.insert(end, f"\textrn\t{divide}:far")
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
    for helper in ("F_LXMUL@", "F_LDIV@"):
        if any(helper in x for x in out) and not any(re.match(rf"\s*extrn\s+{helper}", x, re.I) for x in out):
            out = [f"\textrn\t{helper}:far"] + out
    out = [x for x in out if not re.fullmatch(rf"\s*extrn\s+({STRING_PARAM}|{RECORD_PARAM}):far", x, re.I)]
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
