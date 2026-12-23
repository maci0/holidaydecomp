"""Rewrite a Borland C++ 3.1 object toward Delphi 1 register and encoding choices.

    delphify.py IN.OBJ OUT.OBJ

Every edit keeps instruction length, so code offsets, jumps and FIXUPP
records stay valid; only LEDATA bytes and their checksums change.

- BX -> DI in a function that never touches DI, BL or BH and uses BX only
  through a ModRM byte as a word register or as the sole memory base `[bx+d]`.
  Delphi treats DI as scratch; Borland's ABI preserves it. The renamed code is
  sound only when no caller keeps a value in DI across a call, so compile
  every unit with `-r-` (no register variables).
- `mov bp, sp` 8B EC -> 89 E5, the other encoding of the same instruction.
- `pop bp` before a return -> `leave` in a `push bp; mov bp, sp` frame with
  no locals, where SP already equals BP.
- `or al, al` and the other same-register or/and/sub/xor forms -> the
  opposite direction bit, the same operation.
- `mov bx, ax` 8B D8 -> 89 C3, as in Delphi's `case` dispatch; other
  register moves keep 8B, which Delphi also emits.
- `add`/`and`/`sub`/`cmp ax, imm8` (83 /0 /4 /5 /7) -> the accumulator form with a
  sign-extended imm16 (05/25/2D/3D), the same length.
- A function dispatching through `jmp word ptr cs:[bx+table]` keeps BX:
  Delphi's `case` indexes its jump table through BX.
- `mov ah, 0` -> `xor ah, ah` where the flags are dead: the next flag access
  on every straight-line path rewrites them all, before any jump or label.
"""

import struct
import sys
from pathlib import Path

import capstone
from capstone import x86

LEDATA, PUBDEF = 0xA0, 0x90
RETURNS = {0xC3, 0xC2, 0xCB, 0xCA}
MOD_REGISTER, RM_BX_DIRECT, RM_BX_BASE, RM_DI_BASE = 3, 3, 7, 5
REG_BX, REG_DI = 3, 7
FORBIDDEN = {x86.X86_REG_DI, x86.X86_REG_BL, x86.X86_REG_BH}
TWO_BYTE_ESCAPE = 0x0F
# Opcodes whose ModRM reg field is not a general register (opcode extension or segment register).
REG_FIELD_NOT_GPR = {0x8C, 0x8E, 0x80, 0x81, 0x82, 0x83, 0x8F, 0xC0, 0xC1, 0xC6, 0xC7, 0xD0, 0xD1, 0xD2, 0xD3, 0xF6, 0xF7, 0xFE, 0xFF}
# `op r, r/m` with the same register twice -> the `op r/m, r` encoding Delphi emits (or, and, sub, xor).
SAME_REGISTER_DIRECTION = {0x0A: 0x08, 0x0B: 0x09, 0x22: 0x20, 0x23: 0x21, 0x2A: 0x28, 0x2B: 0x29, 0x32: 0x30, 0x33: 0x31}
# `case` dispatch: Delphi encodes `mov bx, ax` as 89 C3 (other register moves keep 8B).
MOV_BX_AX_8B, MOV_BX_AX_89 = b"\x8b\xd8", b"\x89\xc3"
# 83 /n ib on AX -> accumulator opcode with imm16 (add, and, sub, cmp).
AX_IMM8 = {0xC0: 0x05, 0xE0: 0x25, 0xE8: 0x2D, 0xF8: 0x3D}
JMP_CS_TABLE = b"\x2e\xff\xa7"  # jmp word ptr cs:[bx+disp16]
MOV_AH_ZERO, XOR_AH_AH = b"\xb4\x00", b"\x30\xe4"
FLAG_WRITERS = {"add", "sub", "and", "or", "xor", "cmp", "test", "neg"}
FLAG_SHIFTS = {"shl", "sal", "shr", "sar"}
FLAG_READERS = {"adc", "sbb", "lahf", "pushf", "rcl", "rcr", "cmc", "into"}


def _index(data: bytes, pos: int) -> tuple[int, int]:
    if data[pos] & 0x80:
        return ((data[pos] & 0x7F) << 8) | data[pos + 1], pos + 2
    return data[pos], pos + 1


def _records(raw: bytes) -> list[list]:
    out, pos = [], 0
    while pos < len(raw):
        length = struct.unpack_from("<H", raw, pos + 1)[0]
        out.append([raw[pos], bytearray(raw[pos + 3:pos + 2 + length])])
        pos += 3 + length
    return out


def _rename_bx(code: bytearray, start: int, end: int, md: capstone.Cs) -> bool:
    if JMP_CS_TABLE in code[start:end]:
        return False
    edits: list[tuple[int, int]] = []
    indexes = False  # Delphi keeps a mere value in BX too
    bx_argument = False  # BX written by the instruction before: a register argument when a call follows
    for ins in md.disasm(bytes(code[start:end]), start):
        read, written = ins.regs_access()
        regs = set(read) | set(written)
        if regs & FORBIDDEN:
            return False
        if ins.mnemonic in ("call", "lcall") and bx_argument:
            return False  # System's LongInt helpers take an operand in BX:CX
        bx_argument = x86.X86_REG_BX in written
        if x86.X86_REG_BX not in regs:
            continue
        if not ins.modrm_offset:
            return False  # short form such as `mov bx, imm` or `push bx`
        modrm = ins.modrm
        mod, reg, rm = modrm >> 6, (modrm >> 3) & 7, modrm & 7
        mem_ops = [op.mem for op in ins.operands if op.type == x86.X86_OP_MEM]
        if any(m.index == x86.X86_REG_BX or (m.base == x86.X86_REG_BX and m.index) for m in mem_ops):
            return False
        if ins.opcode[0] == TWO_BYTE_ESCAPE:
            return False
        if mod == MOD_REGISTER and rm == RM_BX_DIRECT:
            rm = REG_DI
        elif mod != MOD_REGISTER and rm == RM_BX_BASE and any(m.base == x86.X86_REG_BX for m in mem_ops):
            rm = RM_DI_BASE
            indexes = True
        if reg == REG_BX and ins.opcode[0] not in REG_FIELD_NOT_GPR:
            reg = REG_DI
        new = (mod << 6) | (reg << 3) | rm
        if new == modrm:
            return False  # BX reached some other way; leave the function alone
        edits.append((ins.address + ins.modrm_offset, new))
    if not indexes:
        return False
    for at, value in edits:
        code[at] = value
    return True


def _frame_fixes(code: bytearray, start: int, end: int, md: capstone.Cs) -> None:
    if code[start:start + 3] != b"\x55\x8b\xec":
        return
    code[start + 1:start + 3] = b"\x89\xe5"
    instructions = list(md.disasm(bytes(code[start:end]), start))
    if any(i.mnemonic == "sub" and i.op_str.startswith("sp") for i in instructions):
        return
    for ins, nxt in zip(instructions, instructions[1:]):
        if ins.bytes == b"\x5d" and nxt.bytes[0] in RETURNS:
            code[ins.address] = 0xC9


def _flags_dead_after(instructions: list, i: int, targets: set[int]) -> bool:
    """True when no path from instruction i reads the flags before something rewrites them all."""
    for ins in instructions[i + 1:]:
        name = ins.mnemonic
        if ins.address in targets or name == "jmp":
            return False
        if (name.startswith("j") or name.startswith("set") or name.startswith("cmov")) or name in FLAG_READERS:
            return False
        if name in ("ret", "retf", "call", "lcall"):
            return True  # flags are not part of either calling convention
        if name in FLAG_WRITERS or (name in FLAG_SHIFTS and ins.op_str.split(", ")[-1].isdigit()
                                    and ins.op_str.split(", ")[-1] != "0"):
            return True
    return False


def _idiom_fixes(code: bytearray, start: int, end: int, md: capstone.Cs) -> None:
    instructions = list(md.disasm(bytes(code[start:end]), start))
    targets = {op.imm for ins in instructions if ins.group(capstone.CS_GRP_JUMP)
               for op in ins.operands if op.type == x86.X86_OP_IMM}
    for i, ins in enumerate(instructions):
        if len(ins.bytes) == 2 and ins.bytes[0] in SAME_REGISTER_DIRECTION:
            modrm = ins.bytes[1]
            if modrm >> 6 == MOD_REGISTER and (modrm >> 3) & 7 == modrm & 7:
                code[ins.address] = SAME_REGISTER_DIRECTION[ins.bytes[0]]
        elif bytes(ins.bytes) == MOV_BX_AX_8B and instructions[i + 1].mnemonic == "shl":
            code[ins.address:ins.address + 2] = MOV_BX_AX_89
        elif len(ins.bytes) == 3 and ins.bytes[0] == 0x83 and ins.bytes[1] in AX_IMM8:
            code[ins.address:ins.address + 3] = bytes([AX_IMM8[ins.bytes[1]]]) + struct.pack("<h", struct.unpack("b", ins.bytes[2:3])[0])
        elif bytes(ins.bytes) == MOV_AH_ZERO and _flags_dead_after(instructions, i, targets):
            code[ins.address:ins.address + 2] = XOR_AH_AH


def _tables(code: bytes) -> set[int]:
    """Offsets of the jump tables the code dispatches through."""
    out, at = set(), code.find(JMP_CS_TABLE)
    while at >= 0:
        out.add(struct.unpack_from("<H", code, at + len(JMP_CS_TABLE))[0])
        at = code.find(JMP_CS_TABLE, at + 1)
    return out


def main() -> int:
    src, dst = Path(sys.argv[1]), Path(sys.argv[2])
    records = _records(src.read_bytes())
    code: dict[int, bytearray] = {}
    publics: list[tuple[int, int]] = []
    for kind, body in records:
        if kind == LEDATA:
            seg, p = _index(body, 0)
            offset = struct.unpack_from("<H", body, p)[0]
            buf = code.setdefault(seg, bytearray())
            data = body[p + 2:]
            buf.extend(bytes(max(0, offset + len(data) - len(buf))))
            buf[offset:offset + len(data)] = data
        elif kind == PUBDEF:
            _, p = _index(body, 0)
            seg, p = _index(body, p)
            if seg == 0:
                p += 2
            while p < len(body):
                p += 1 + body[p]
                publics.append((seg, struct.unpack_from("<H", body, p)[0]))
                _, p = _index(body, p + 2)
    md = capstone.Cs(capstone.CS_ARCH_X86, capstone.CS_MODE_16)
    md.detail = True
    publics.sort()
    tables = {seg: _tables(bytes(data)) for seg, data in code.items()}
    for i, (seg, start) in enumerate(publics):
        end = publics[i + 1][1] if i + 1 < len(publics) and publics[i + 1][0] == seg else len(code[seg])
        end = min([end, *(t for t in tables[seg] if start < t < end)])  # the next routine's jump tables are data
        _rename_bx(code[seg], start, end, md)
        _frame_fixes(code[seg], start, end, md)
        _idiom_fixes(code[seg], start, end, md)
    out = bytearray()
    for kind, body in records:
        if kind == LEDATA:
            seg, p = _index(body, 0)
            offset = struct.unpack_from("<H", body, p)[0]
            body[p + 2:] = code[seg][offset:offset + len(body) - p - 2]
        record = bytes([kind]) + struct.pack("<H", len(body) + 1) + bytes(body)
        out += record + bytes([-sum(record) & 0xFF])
    dst.write_bytes(bytes(out))
    return 0


if __name__ == "__main__":
    sys.exit(main())
