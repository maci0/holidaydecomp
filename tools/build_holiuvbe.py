"""Rebuild original/game/holiuvbe.exe byte-identically from src/holiuvbe.

Pipeline: Watcom C 10.5 compiles main.c and uvbelib.c; uvbelib.obj is
disassembled with WDISASM, UV_install's register allocation is patched to the
original's (no tested source or switch reproduces it), WASM reassembles, and
WLINK links against the CD's CLIBL and a WLIB import library for PMPRO61.

The Watcom tools are Win32 binaries from the 10.5 CD, run with wibo inside a
docker image. Both locations are deployment-specific and must be given:
  --watcom-cd  extracted Watcom C/C++ 10.5 CD (holds BINNT, BINW, H, LIB286)
  --image      docker image providing `wibo` on PATH
"""

import argparse
import hashlib
import re
import shutil
import subprocess
import sys
from pathlib import Path

ORIGINAL_SHA256 = "0c193447355141d7f0cb5c5c4ca60acb5eac3c4403109b4539246b62a75847b7"
BASE_CFLAGS = ["-zq", "-bt=windows", "-ml", "-zW", "-s"]
MAIN_CFLAGS = BASE_CFLAGS + ["-d2", "-0"]
UVBELIB_CFLAGS = BASE_CFLAGS + ["-5", "-oaxt"]

# PMPRO61 entries by ordinal; the two vector calls import by name.
PMPRO61_ORDINALS = {
    "PM_GETLONG": 5, "PM_MEMCPYNF": 9, "PM_MEMCPYFN": 10, "PM_MAPREALPOINTER": 19,
    "PM_ALLOCREALSEG": 23, "PM_FREEREALSEG": 24, "PM_CALLREALMODE": 25,
    "PM_INT86": 26, "PM_INT86X": 27,
}
PMPRO61_NAMES = ["_PM_GETRMVECT", "_PM_SETRMVECT"]

# Imports must come from a library searched after windows.lib: the NE module
# reference order (KERNEL, USER, PMPRO61) follows symbol definition order.
LINK_SCRIPT = """\
option osname='Windows 16-bit'
format windows
option stack=8k, heapsize=1k
libpath Z:\\cd\\LIB286
libpath Z:\\cd\\LIB286\\WIN
library windows
library pm.lib
name holliday.exe
file main.obj
file uvbelib.obj
"""

OMF_EXTDEF = 0x8C
OMF_COMENT = 0x88
OMF_LEDATA = (0xA0, 0xA1)
# Watcom C emits COMENT class 0xFE 'O' to let WLINK rewrite far calls to
# same-segment targets as push cs; call near. WASM does not emit it.
FARCALL_COMENT = bytes([0x80, 0xFE]) + b"O\x01"

ACCUMULATOR_OPCODES = {
    "add": 0x05, "or": 0x0D, "adc": 0x15, "sbb": 0x1D,
    "and": 0x25, "sub": 0x2D, "xor": 0x35, "cmp": 0x3D,
}
SIGN_EXTENDED_MIN = 0xFF80

INDENT = " " * 16


def _block(*lines: str) -> str:
    return "".join(INDENT + line + "\n" for line in lines)


# (old, new) WDISASM text in UV_install; each old block must occur exactly once.
UV_INSTALL_PATCHES: list[tuple[str, str]] = [
    (  # driver->oldInt2F = oldInt2F: high word first
        _block("mov     ax,word ptr _oldInt2F", "mov     dx,word ptr _oldInt2F+2H",
               "mov     word ptr es:+6bH[si],ax", "mov     ax,word ptr es:+99H[si]",
               "mov     word ptr es:+6dH[si],dx"),
        _block("mov     ax,word ptr _oldInt2F+2H", "mov     dx,word ptr _oldInt2F",
               "mov     word ptr es:+6dH[si],ax", "mov     ax,word ptr es:+99H[si]",
               "mov     word ptr es:+6bH[si],dx"),
    ),
    (  # checkInstall offset goes through AX
        _block("push    ax", "mov     dx,word ptr es:+5fH[si]", "push    dx"),
        _block("push    ax", "mov     ax,word ptr es:+5fH[si]", "push    ax"),
    ),
    (  # PM_freeRealSeg(driverSel, driverOff) through AX, DX
        _block("mov     dx,word ptr _driverSel", "push    dx", "mov     bx,word ptr _driverOff",
               "push    bx", "call    far ptr PM_FREEREALSEG", "cmp     word ptr -16H[bp],0000H"),
        _block("mov     ax,word ptr _driverSel", "push    ax", "mov     dx,word ptr _driverOff",
               "push    dx", "call    far ptr PM_FREEREALSEG", "cmp     word ptr -16H[bp],0000H"),
    ),
    (  # retry flag held in CX across unlink
        _block("mov     si,0001H", "call    far ptr unlink_", "mov     word ptr -16H[bp],si"),
        _block("mov     cx,0001H", "call    far ptr unlink_", "mov     word ptr -16H[bp],cx"),
    ),
    (  # success path: driver offset stays in SI, driverStart handle moves to SI
        _block("mov     ax,word ptr _driverSel", "push    ax", "mov     dx,word ptr _driverOff",
               "push    dx", "mov     bx,word ptr -8H[bp]", "push    bx", "push    si",
               "mov     si,word ptr -18H[bp]", "push    si", "call    far ptr PM_MEMCPYFN",
               "push    0010H", "mov     es,word ptr -8H[bp]", "mov     dx,word ptr _driverRSeg",
               "mov     si,word ptr -0aH[bp]", "push    dx", "mov     ax,word ptr es:+63H[si]",
               "push    ax", "call    far ptr _PM_SETRMVECT", "push    002fH",
               "mov     es,word ptr -8H[bp]", "mov     dx,word ptr _driverRSeg", "push    dx",
               "mov     ax,word ptr es:+65H[si]", "push    ax", "mov     di,word ptr -1aH[bp]",
               "call    far ptr _PM_SETRMVECT", "push    di", "call    far ptr GLOBALHANDLE",
               "push    ax", "call    far ptr GLOBALUNLOCK", "push    di"),
        _block("mov     di,word ptr _driverSel", "push    di", "mov     ax,word ptr _driverOff",
               "push    ax", "mov     dx,word ptr -8H[bp]", "push    dx", "push    si",
               "mov     cx,word ptr -18H[bp]", "push    cx", "call    far ptr PM_MEMCPYFN",
               "push    0010H", "mov     es,word ptr -8H[bp]", "mov     dx,word ptr _driverRSeg",
               "push    dx", "mov     ax,word ptr es:+63H[si]",
               "push    ax", "call    far ptr _PM_SETRMVECT", "push    002fH",
               "mov     es,word ptr -8H[bp]", "mov     dx,word ptr _driverRSeg", "push    dx",
               "mov     ax,word ptr es:+65H[si]", "push    ax", "mov     si,word ptr -1aH[bp]",
               "call    far ptr _PM_SETRMVECT", "push    si", "call    far ptr GLOBALHANDLE",
               "push    ax", "call    far ptr GLOBALUNLOCK", "push    si"),
    ),
    (  # DontInstall: driverStart handle in SI, zero through DX
        "L85:            mov     ax,word ptr -1aH[bp]\n",
        "L85:            mov     si,word ptr -1aH[bp]\n",
    ),
    (
        _block("push    ax", "call    far ptr GLOBALHANDLE", "push    ax",
               "call    far ptr GLOBALUNLOCK", "mov     dx,word ptr -1aH[bp]", "push    dx",
               "call    far ptr GLOBALHANDLE", "push    ax", "call    far ptr GLOBALFREE",
               "xor     bx,bx", "mov     ax,di", "mov     word ptr _oldInt10,bx",
               "mov     word ptr _oldInt10+2H,bx", "mov     word ptr _oldInt2F,bx",
               "mov     word ptr _oldInt2F+2H,bx"),
        _block("push    si", "call    far ptr GLOBALHANDLE", "push    ax",
               "call    far ptr GLOBALUNLOCK", "push    si",
               "call    far ptr GLOBALHANDLE", "push    ax", "call    far ptr GLOBALFREE",
               "xor     dx,dx", "mov     ax,di", "mov     word ptr _oldInt10,dx",
               "mov     word ptr _oldInt10+2H,dx", "mov     word ptr _oldInt2F,dx",
               "mov     word ptr _oldInt2F+2H,dx"),
    ),
    (  # the 5-byte-shorter function pads to UV_exit with one byte
        INDENT + "mov     ax,ax\n_UV_exit:",
        INDENT + "cld\n_UV_exit:",
    ),
]


def find_root() -> Path:
    for d in [Path.cwd(), *Path.cwd().parents]:
        if (d / "rebrew-project.toml").is_file():
            return d
    sys.exit("build_holiuvbe: rebrew-project.toml not found above the working directory")


def omf_records(data: bytes) -> list[tuple[int, int, bytes]]:
    """Return (offset, type, body without checksum) for each OMF record."""
    out = []
    o = 0
    while o < len(data):
        if o + 3 > len(data):
            raise ValueError(f"truncated OMF record header at {o:#x}")
        n = int.from_bytes(data[o + 1:o + 3], "little")
        if n == 0 or o + 3 + n > len(data):
            raise ValueError(f"bad OMF record length {n} at {o:#x}")
        out.append((o, data[o], data[o + 3:o + 2 + n]))
        o += 3 + n
    return out


def extdef_names(obj: bytes) -> list[str]:
    names = []
    for _, kind, body in omf_records(obj):
        if kind != OMF_EXTDEF:
            continue
        i = 0
        while i < len(body):
            n = body[i]
            names.append(body[i + 1:i + 1 + n].decode("ascii"))
            i += 1 + n + 1  # name, type index
    return names


def add_farcall_coment(obj: bytes) -> bytes:
    first = next(o for o, kind, _ in omf_records(obj) if kind in OMF_LEDATA)
    rec = bytes([OMF_COMENT]) + (len(FARCALL_COMENT) + 1).to_bytes(2, "little") + FARCALL_COMENT
    return obj[:first] + rec + bytes([-sum(rec) & 0xFF]) + obj[first:]


def to_wasm_source(asm: str, extdefs: list[str]) -> str:
    """Make WDISASM output reassemble to the compiler's bytes and record order."""
    lines = asm.split("\n")
    is_ext = [line.strip().startswith("EXTRN") for line in lines]
    ext = {line.split()[1]: line for line, e in zip(lines, is_ext) if e}
    first = is_ext.index(True)
    rest = [line for line, e in zip(lines, is_ext) if not e]
    ordered = [ext[n] for n in extdefs if n in ext] + [ext[n] for n in ext if n not in extdefs]
    out = []
    for line in rest[:first] + ordered + rest[first:]:
        line = re.sub(r"^(\w+\s+SEGMENT\s+\w+\s+\w+)\s+('\w+')", r"\1 USE16 \2", line)
        m = re.match(r"^(\S*:)?(\s+)(add|or|adc|sbb|and|sub|xor|cmp)\s+ax,(0?[0-9a-fA-F]+)H\s*$", line)
        if m:  # accumulator form with imm16, as the C compiler emits
            v = int(m.group(4), 16)
            out.append(f"{m.group(1) or ''}{m.group(2)}db 0{ACCUMULATOR_OPCODES[m.group(3)]:02x}H,"
                       f"0{v & 0xFF:02x}H,0{v >> 8:02x}H")
            continue

        def signed(mm: re.Match[str]) -> str:  # lets WASM pick the sign-extended imm8 form
            v = int(mm.group(2), 16)
            return mm.group(1) + (str(v - 0x10000) if v >= SIGN_EXTENDED_MIN else mm.group(2) + "H")

        out.append(re.sub(r"(,\s*|push\s+)(0?[0-9a-fA-F]{4})H\b", signed, line))
    return "\n".join(out)


def patch_uv_install(asm: str) -> str:
    for old, new in UV_INSTALL_PATCHES:
        n = asm.count(old)
        if n != 1:
            raise ValueError(f"UV_install patch matched {n} times:\n{old}")
        asm = asm.replace(old, new)
    return asm


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--watcom-cd", type=Path, required=True)
    ap.add_argument("--image", required=True)
    ap.add_argument("--output", type=Path, default=Path("bin/holiuvbe/HOLIUVBE.EXE"))
    args = ap.parse_args()
    root = find_root()
    cd = args.watcom_cd.resolve()
    if not (cd / "BINNT" / "WCC.EXE").is_file():
        sys.exit(f"build_holiuvbe: {cd} has no BINNT/WCC.EXE")
    work = root / "build" / "holiuvbe"
    shutil.rmtree(work, ignore_errors=True)
    work.mkdir(parents=True)
    for name in ("main.c", "uvbelib.c"):
        shutil.copy(root / "src" / "holiuvbe" / name, work / name)

    def tool(exe: str, *argv: str) -> None:
        # No in-process Watcom exists; the tools run under wibo in docker.
        cmd = ["docker", "run", "--rm", "-v", f"{work}:/w", "-v", f"{cd}:/cd:ro", "-w", "/w",
               "-e", "WATCOM=Z:\\cd", "-e", "INCLUDE=Z:\\cd\\H;Z:\\cd\\H\\WIN",
               "--entrypoint", "wibo", args.image, f"/cd/BINNT/{exe}", *argv]
        r = subprocess.run(cmd, capture_output=True, text=True)
        if r.returncode != 0:
            sys.exit(f"build_holiuvbe: {exe} failed ({r.returncode})\n{r.stdout}{r.stderr}")

    tool("WCC.EXE", *MAIN_CFLAGS, "main.c")
    tool("WCC.EXE", *UVBELIB_CFLAGS, "uvbelib.c")
    extdefs = extdef_names((work / "uvbelib.obj").read_bytes())
    tool("WDISASM.EXE", "-a", "-l=uvbelib.asm", "uvbelib.obj")
    asm = (work / "uvbelib.asm").read_text()
    (work / "uvbelib.asm").write_text(patch_uv_install(to_wasm_source(asm, extdefs)))
    (work / "uvbelib.obj").unlink()
    tool("WASM.EXE", "-q", "-5", "uvbelib.asm")
    obj = work / "uvbelib.obj"
    obj.write_bytes(add_farcall_coment(obj.read_bytes()))
    entries = [f"++{n}.PMPRO61.{o}" for n, o in PMPRO61_ORDINALS.items()]
    entries += [f"++{n}.PMPRO61" for n in PMPRO61_NAMES]
    tool("WLIB.EXE", "-q", "-n", "pm.lib", *entries)
    (work / "holiuvbe.lnk").write_text(LINK_SCRIPT)
    tool("WLINK.EXE", "@holiuvbe.lnk")

    exe = (work / "holliday.exe").read_bytes()
    out = root / args.output
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_bytes(exe)
    digest = hashlib.sha256(exe).hexdigest()
    print(f"{out.relative_to(root)} {len(exe)} bytes sha256 {digest}")
    if digest != ORIGINAL_SHA256:
        sys.exit("build_holiuvbe: output differs from original/game/holiuvbe.exe")


if __name__ == "__main__":
    main()
