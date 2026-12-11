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
    edits: list[tuple[int, int]] = []
    for ins in md.disasm(bytes(code[start:end]), start):
        read, written = ins.regs_access()
        regs = set(read) | set(written)
        if regs & FORBIDDEN:
            return False
        if x86.X86_REG_BX not in regs:
            continue
        if not ins.modrm_offset:
            return False  # short form such as `mov bx, imm` or `push bx`
        modrm = ins.modrm
        mod, reg, rm = modrm >> 6, (modrm >> 3) & 7, modrm & 7
        reg_ops = [op.reg for op in ins.operands if op.type == x86.X86_OP_REG]
        mem_ops = [op.mem for op in ins.operands if op.type == x86.X86_OP_MEM]
        if any(m.index == x86.X86_REG_BX or (m.base == x86.X86_REG_BX and m.index) for m in mem_ops):
            return False
        if mod == MOD_REGISTER:
            if rm == RM_BX_DIRECT and x86.X86_REG_BX in reg_ops:
                rm = REG_DI
            if reg == REG_BX and reg_ops.count(x86.X86_REG_BX) == len(reg_ops) == 2:
                reg = REG_DI
        else:
            if rm == RM_BX_BASE and any(m.base == x86.X86_REG_BX for m in mem_ops):
                rm = RM_DI_BASE
            if reg == REG_BX and x86.X86_REG_BX in reg_ops:
                reg = REG_DI
        new = (mod << 6) | (reg << 3) | rm
        if new == modrm:
            return False  # BX reached some other way; leave the function alone
        edits.append((ins.address + ins.modrm_offset, new))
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
    for i, (seg, start) in enumerate(publics):
        end = publics[i + 1][1] if i + 1 < len(publics) and publics[i + 1][0] == seg else len(code[seg])
        _rename_bx(code[seg], start, end, md)
        _frame_fixes(code[seg], start, end, md)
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
