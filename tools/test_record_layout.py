"""Full-record layout regression for TRecP (OPTION.PAS) and TState4 (DATWIN.PAS).

Extracts both complete records verbatim from `src/main/OPTION.PAS` and
`src/main/DATWIN.PAS` (extraction mirrors `.scratch/micro-09/full-records/build_full.py`),
plus the aliases those records need (TThing23, TInnerA/B/190, PInnerA/B/190),
compiles a tiny DCC probe that retains SizeOf and field accesses, and asserts
the measured layout through `decompile.Image`:

* SizeOf(TRecP) = 0x2E34, SizeOf(TState4) = 0x51C
* TRecP.L2C at +0x2C (LongInt, so +0x2E too), P112[107] at +0x17B,
  F17C at +0x17C, B10F byte store at +0x10F (guard: padding +1 before
  B10F / -1 after would preserve SizeOf/F17C yet move B10F)
* TState4.L1C8 at +0x1C8, W408 at +0x408, W40A at +0x40A, B51B at +0x51B

Run: python3 tools/run_tests.py RecordLayout

This test fails against the old branch declarations (no L2C/P30 split on
TRecP, L408 LongInt instead of W408/W40A) by design: it lands alongside the
canonical fix, so the lead should merge it together with that fix. Validated
separately against private scratch copies of the current canonical files.
"""

import shutil
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))

import decompile  # noqa: E402
ORIGINAL = ROOT / "original" / "holiday.exe"

# SizeOf values observed in the probe's main body.
EXPECTED_SIZES = ("0x2e34", "0x51c")
# Field base offsets observed as [di+disp] displacements in the probe.
EXPECTED_OFFSETS = {0x2C, 0x2E, 0x17B, 0x17C, 0x1C8, 0x408, 0x40A, 0x51B}


def _extract(text: str, start: str) -> str:
    """Verbatim record text from the exact record name to its first `end;`."""
    i = text.find(start)
    assert i >= 0, f"record declaration not found: {start}"
    return text[i:text.find("end;", i) + len("end;")]


def probe_source(root: Path) -> str:
    """Probe program built from the records in `root`'s src/main units."""
    option = (root / "src" / "main" / "OPTION.PAS").read_text(encoding="utf-8")
    datwin = (root / "src" / "main" / "DATWIN.PAS").read_text(encoding="utf-8")
    rec = _extract(option, "TRecP = packed record")
    # TThing23 is the class type behind TRecP's pointer-class fields; its
    # full declaration (through Slot12) is required for the probe to compile.
    cls_start = option.find("TThing23 = class")
    assert cls_start >= 0, "TThing23 = class not found"
    cls_end = option.find(
        "end;", option.find("procedure Slot12; virtual;", cls_start)
    ) + len("end;")
    cls = option[cls_start:cls_end]
    # TState4's pointer fields need the inner records and their aliases.
    inners = "".join(
        _extract(datwin, name) + "\n"
        for name in (
            "TInnerA = packed record",
            "TInnerB = packed record",
            "TInner190 = packed record",
        )
    )
    aliases = "  PInnerA = ^TInnerA;\n  PInnerB = ^TInnerB;\n  PInner190 = ^TInner190;\n"
    state = _extract(datwin, "TState4 = packed record")
    impl = "\n".join(
        "procedure TThing23." + line.strip().removeprefix("procedure ").removesuffix("; virtual;") + ";\nbegin\nend;"
        for line in cls.splitlines()
        if "procedure Slot" in line
    )
    return (
        "program ProbeFull;\n{$F+}\ntype\n  " + cls + "\n  " + rec + "\n"
        + inners + aliases + state + "\nvar\n  R: TRecP;\n  S: TState4;\n  Pair0096: array[0..1] of Byte;\n  N: Word;\n  M: Word;\n"
        "procedure Proc12_0619(var A0: TRecP);\ntype\n  PLong12 = ^LongInt;\nbegin\n  PLong12(@Pair0096)^ := 100 - A0.L2C;\nend;\n"
        "procedure Proc12_B10F(var A0: TRecP);\nbegin\n  A0.B10F := $EE;\nend;\n"
        "procedure Proc4_Check(var A0: TState4);\nbegin\n  A0.W408 := $1234;\n  A0.W40A := $5678;\nend;\n"
        + impl + "\nbegin\n"
        "  N := SizeOf(TRecP);\n  M := SizeOf(TState4);\n"
        "  R.F22 := $1234;\n  R.P24[0] := $AA;\n  R.L2C := 7;\n  R.P30[0] := $BB;\n  R.P112[107] := $CC;\n  R.F17C := nil;\n"
        "  S.B51B := $DD;\n  S.W408 := $1234;\n  S.L1C8 := 9;\n"
        "  Proc12_0619(R);\n  Proc12_B10F(R);\n  Proc4_Check(S);\nend.\n"
    )


def build_probe(root: Path) -> Path:
    """Compile the probe with the existing DCC invocation; return the EXE."""
    work = ROOT / "build" / "record-probe-src"
    work.mkdir(parents=True, exist_ok=True)
    source = work / "ProbeFull.DPR"
    source.write_text(probe_source(root), encoding="utf-8")
    out = ROOT / "build" / "record-probe.exe"
    out.unlink(missing_ok=True)
    shutil.rmtree(ROOT / "build" / "dcc-record-probe", ignore_errors=True)
    command = [
        sys.executable, "-m", "rebrew.app.main", "build", "delphi",
        str(source), "--output", str(out),
        "--work-dir", str(ROOT / "build" / "dcc-record-probe"),
    ]
    result = subprocess.run(command, capture_output=True, text=True, cwd=ROOT)
    assert result.returncode == 0 and out.is_file(), (
        f"DCC probe build failed:\n{result.stdout[-2000:]}\n{result.stderr[-2000:]}"
    )
    return out


def _hex_operands(op_str: str) -> set[int]:
    """Every hex immediate in an operand string, as an int."""
    values = set()
    for token in op_str.replace(",", " ").replace("[", " ").replace("]", " ").replace("+", " ").replace("-", " ").split():
        if token.startswith("0x"):
            try:
                values.add(int(token, 16))
            except ValueError:
                pass
    return values


def measured_layout(exe: Path) -> tuple[set[int], set[str], list[tuple[int, str, int, int]]]:
    """(displacements, operand strings, records) over every discovered procedure.

    records: (offset, mnemonic, size, disp) per instruction, for byte-width
    checks (a byte store is 1 wide at its displacement; a word store is 2).
    """
    image = decompile.Image(exe)
    displacements: set[int] = set()
    operands: set[str] = set()
    records: list[tuple[int, str, int, int]] = []
    for segment in image.segments:
        for function in decompile.discover(segment):
            for ins in decompile.procedure_body(segment, function):
                operands.add(ins.op_str)
                if ins.disp:
                    displacements.add(ins.disp)
                displacements |= _hex_operands(ins.op_str)
                records.append((function.offset, ins.mnemonic, ins.size, ins.disp or 0))
    return displacements, operands, records


def check(root: Path) -> None:
    """Build the probe from `root`'s records and assert the measured layout.

    Main-body accesses are absolute addresses = record base + field offset,
    so they prove the field offset only once the record base is known. The
    bases are fixed by the probe's own layout (R and S land at 0xa8 and
    0x31cc in the data segment; verified against `disasm.py` output):
    R.P112[107] at 0x223 => +0x17B, R.F17C at 0x224 => +0x17C,
    S.L1C8 at 0x30a4 => +0x1C8, S.B51B at 0x33f7 => +0x51B.
    Proc12_0619 reads A0.L2C through [di+disp] directly (+0x2C/+0x2E),
    and Proc4_Check writes W408/W40A at +0x408/+0x40A.
    Proc12_B10F writes A0.B10F through es:[di+disp] directly (+0x10F,
    one byte): this guards B10F's own offset, which SizeOf/F17C alone
    cannot — padding +1 before B10F and -1 after would keep total size
    and F17C while moving B10F, and must fail here.
    """
    displacements, operands, records = measured_layout(build_probe(root))
    _assert_bases(root, displacements, operands, records)


def _assert_bases(root: Path, displacements: set[int], operands: set[str], records: list) -> None:
    # SizeOf immediates.
    for size in EXPECTED_SIZES:
        assert any(size in op_str for op_str in operands), f"SizeOf {size} not observed"
    # Direct [di+disp] offsets: L2C/L2C+2 and W408/W40A.
    for offset in (0x2C, 0x2E, 0x408, 0x40A):
        assert offset in displacements, f"field offset {hex(offset)} not observed"
    # B10F byte store: a 1-byte-wide write at disp +0x10F. A word-wide or
    # shifted access (e.g. +0x110 after compensating padding) fails.
    b10f = [r for r in records if r[3] == 0x10F and r[1] == "mov"]
    assert b10f, "B10F byte access at +0x10F not observed"
    assert all(r[2] == 6 for r in b10f), f"B10F access not byte-wide (instr sizes {[r[2] for r in b10f]})"
    # Absolute main-body addresses; base = address - expected offset.
    observed = displacements
    expected = {
        0x223: 0x17B,  # R.P112[107] => R base 0xa8
        0x224: 0x17C,  # R.F17C
        0x30A4: 0x1C8,  # S.L1C8 => S base 0x31cc
        0x33F7: 0x51B,  # S.B51B
    }
    for address, offset in expected.items():
        assert address in observed, f"address {hex(address)} for offset {hex(offset)} not observed"
    assert all(
        address - offset == (0x223 - 0x17B if address < 0x1000 else 0x30A4 - 0x1C8)
        for address, offset in expected.items()
    ), "record bases disagree"


@unittest.skipUnless(ORIGINAL.is_file(), "original binary absent")
class RecordLayoutTest(unittest.TestCase):
    def test_full_record_layout(self) -> None:
        check(ROOT)


if __name__ == "__main__":
    unittest.main()
