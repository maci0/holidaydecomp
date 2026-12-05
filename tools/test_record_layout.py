"""Compile the current control, form and main-state layouts.

The probe checks slider LongInt fields, the toggle selection byte, the
published options image pointer and the complete DATWIN state record.
Native form size and published offsets are checked separately in native recovery.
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
EXPECTED_SIZES = ("0x3e", "0x118", "0x51c")
# Field base offsets observed as [di+disp] displacements in the probe.
EXPECTED_OFFSETS = {0x2C, 0x2E, 0x10F, 0x17C, 0x1C8, 0x1D2, 0x1D4, 0x408, 0x40A, 0x51B}


def _extract(text: str, start: str) -> str:
    """Verbatim record text from the exact record name to its first `end;`."""
    i = text.find(start)
    assert i >= 0, f"record declaration not found: {start}"
    return text[i:text.find("end;", i) + len("end;")]


def probe_source(root: Path) -> str:
    """Use the real control and options types, plus the current main-state view."""
    datwin = (root / 'src/main/SCHIRM.PAS').read_text(encoding="utf-8")
    inners = "".join(
        _extract(datwin, name) + "\n"
        for name in (
            "TVerticalScrollbarImageView = packed record",
            "THorizontalScrollbarImageView = packed record",
            "TAnimationTimerIntervalView = packed record",
            "TMapPanAnchor = packed record",
        )
    )
    aliases = "  PVerticalScrollbarImageView = ^TVerticalScrollbarImageView;\n  PHorizontalScrollbarImageView = ^THorizontalScrollbarImageView;\n  PAnimationTimerIntervalView = ^TAnimationTimerIntervalView;\n"
    state = _extract(datwin, "TMainWindowStateView = packed record")
    return (
        'program ProbeFull;\n{$F+}\nuses Graphics,UIBASE,OPTIONEN,DATEN,DATMENU,MAP;\ntype\n'
        + inners + aliases + state + "\n"
        "const PanAnchorSizeCheck=1 div Ord(SizeOf(TMapPanAnchor)=4);\n"
        "  ActorOptionsSizeCheck=1 div Ord(SizeOf(DATEN.ActorProcessingOptions)=2);\n"
        "  GameSpeedSizeCheck=1 div Ord(SizeOf(DATEN.GameSpeedPeriod)=4);\n"
        "  ConstructionCostsSizeCheck=1 div Ord(SizeOf(MAP.ConstructionCosts)=8);\n"
        "  MapDimensionsSizeCheck=1 div Ord(SizeOf(DATEN.PackedMapImageDimensions)=4);\n"
        "  EndingScoreSizeCheck=1 div Ord(SizeOf(DATEN.TEndingScoreStateView)=6);\n  SessionLabelSizeCheck=1 div Ord(SizeOf(DATEN.TSessionLabelView)=258);\n"
        "  FileMenuInputSizeCheck=1 div Ord(SizeOf(DATMENU.TFileMenuControlView)=$4E0);\n"
        "var Slider:TBitmapSlider;Toggle:TBitmapToggle;State:TMainWindowStateView;\n"
        "  EndingScore:DATEN.TEndingScoreStateView;SessionLabel:DATEN.TSessionLabelView;\n"
        "  FileMenuInput:DATMENU.TFileMenuControlView;\n"
        "  SliderSize,ToggleSize,StateSize:Word;\n"
        "procedure CheckSlider(var Control:TBitmapSlider);\nbegin\n"
        "  Control.Value:=100-Control.Value;\nend;\n"
        "procedure CheckToggle(var Control:TBitmapToggle);\nbegin\n"
        "  Control.Selected:=$EE;\nend;\n"
        "procedure CheckEndingScore(var Score:DATEN.TEndingScoreStateView);\nbegin\n"
        "  Score.RatingScore:=$12345678;Score.HasRecordedHighScore:=$AB;Score.UnresolvedTailByte:=$CD;\nend;\n"
        "procedure CheckSessionLabel(var LabelState:DATEN.TSessionLabelView);\nbegin\n"
        "  LabelState.Text[0]:=#$A5;\nend;\n"
        "procedure CheckFileMenuInput(var Window:DATMENU.TFileMenuControlView);\nbegin\n"
        "  Window.NameInput.Enabled:=$A1;Window.NameInput.Focused:=$A2;\n"
        "  Window.NameInput.Text[0]:=#$A4;Window.NameInput.MaxLength:=$A3;\n  Window.UpButton.Pressed:=$B1;Window.DownButton.Pressed:=$B2;\nend;\n"
        "procedure CheckForm(Form:TOptionenform);\nbegin\n"
        "  if Form<>nil then Form.bild:=nil;\nend;\n"
        "procedure CheckState(var View:TMainWindowStateView);\nbegin\n"
        "  View.MapPanAnchor.Bits:=$12345678;View.MapPanAnchor.X:=$1234;View.MapPanAnchor.Y:=$5678;\n"
        "  View.ScrollCoordinateX:=$1234;View.ScrollCoordinateY:=$5678;\n  View.PreviousThumbOffset:=9;View.UnresolvedSavedTailByte:=$DD;\nend;\n"
        "begin\n"
        "  SliderSize:=SizeOf(TBitmapSlider);ToggleSize:=SizeOf(TBitmapToggle);\n"
        "  StateSize:=SizeOf(TMainWindowStateView);\n"
        "  CheckSlider(Slider);CheckToggle(Toggle);CheckForm(nil);CheckState(State);\n"
        "  CheckEndingScore(EndingScore);CheckSessionLabel(SessionLabel);\n"
        "  CheckFileMenuInput(FileMenuInput);\n"
        "end.\n"
    )


def build_probe(root: Path) -> Path:
    """Compile the probe with the existing DCC invocation; return the EXE."""
    work = ROOT / "build" / "record-probe-src"
    work.mkdir(parents=True, exist_ok=True)
    for unit in (root / "src/main").iterdir():
        if unit.suffix.upper() in {".PAS", ".RES", ".INC"}:
            shutil.copyfile(unit, work / unit.name)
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


def measured_layout(exe: Path) -> tuple[set[int], set[str], list[tuple[int, str, int, int, str]]]:
    """(displacements, operand strings, records) over the probe's procedures.

    records: (offset, mnemonic, size, disp, operands) per instruction, for byte-width
    checks (a byte store is 1 wide at its displacement; a word store is 2).
    """
    from rebrew.formats.ne_loader import read_ne_header
    image = decompile.Image(exe)
    _, header = read_ne_header(exe.read_bytes())
    displacements: set[int] = set()
    operands: set[str] = set()
    records: list[tuple[int, str, int, int, str]] = []
    for segment in (image.segments[header.entry_segment - 1],):
        for function in decompile.discover(segment):
            for ins in decompile.procedure_body(segment, function):
                operands.add(ins.op_str)
                if ins.disp:
                    displacements.add(ins.disp)
                displacements |= _hex_operands(ins.op_str)
                records.append((function.offset, ins.mnemonic, ins.size, ins.disp or 0, ins.op_str))
    return displacements, operands, records


def check(root: Path) -> None:
    """Measure parameter-based field accesses independently of global placement."""
    displacements, operands, records = measured_layout(build_probe(root))
    _assert_layout(displacements, operands, records)


def _assert_layout(displacements: set[int], operands: set[str], records: list) -> None:
    # SizeOf immediates.
    for size in EXPECTED_SIZES:
        assert any(size in op_str for op_str in operands), f"SizeOf {size} not observed"
    # Direct [di+disp] offsets, including the slider value high word.
    for offset in EXPECTED_OFFSETS:
        assert offset in displacements, f"field offset {hex(offset)} not observed"
    # The selection field must remain a byte at +0x10F, even if padding changes.
    selected = [r for r in records if r[3] == 0x10F and r[1] == "mov"]
    assert selected, "selection byte access at +0x10F not observed"
    assert all(r[2] == 6 for r in selected), f"selection access not byte-wide (instr sizes {[r[2] for r in selected]})"
    for offset, value, label in ((4, 0xAB, "ending-score recorded flag"),
                                 (5, 0xCD, "ending-score tail"),
                                 (2, 0xA5, "session-label text length"),
                                 (0x188, 0xA1, "file-name input enabled flag"),
                                 (0x18F, 0xA2, "file-name input focus"),
                                 (0x191, 0xA4, "file-name text length"),
                                 (0x292, 0xA3, "file-name maximum length"),
                                 (0x2BF, 0xB1, "file-list up-button pressed flag"),
                                 (0x3D5, 0xB2, "file-list down-button pressed flag")):
        assert any(r[1] == "mov" and r[3] == offset and "byte ptr" in r[4]
                   and r[4].endswith(f", {value:#x}") for r in records), (
            f"{label} byte store {value:#x} missing at +{offset:#x}")


@unittest.skipUnless(ORIGINAL.is_file(), "original binary absent")
class RecordLayoutTest(unittest.TestCase):
    def test_full_record_layout(self) -> None:
        check(ROOT)


if __name__ == "__main__":
    unittest.main()
