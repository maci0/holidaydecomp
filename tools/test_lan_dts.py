"""Check src/probes/lan/LANDTS.DPR conventions and coverage without Docker."""
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
DTS_SOURCE = ROOT / "src" / "probes" / "lan" / "LANDTS.DPR"
LANCODE_SOURCE = ROOT / "src" / "plus" / "lan" / "LANCODE.PAS"
LANSTATE_SOURCE = ROOT / "src" / "plus" / "lan" / "LANSTATE.PAS"


def _strip_brace_comments_and_strings(source: str) -> str:
    """Strip Delphi { ... } comments and single-quoted string literals."""
    out: list[str] = []
    i = 0
    n = len(source)
    while i < n:
        ch = source[i]
        if ch == "{":
            end = source.find("}", i + 1)
            if end == -1:
                break
            out.append(" ")
            i = end + 1
        elif ch == "'":
            i += 1
            while i < n:
                if source[i] == "'":
                    if i + 1 < n and source[i + 1] == "'":
                        i += 2
                        continue
                    i += 1
                    break
                i += 1
            out.append("''")
        else:
            out.append(ch)
            i += 1
    return "".join(out)


def test_landts_exists_and_uses_console_mode_and_brace_comments() -> None:
    text = DTS_SOURCE.read_text("latin-1")
    assert text.startswith("program LANDTS;")
    assert "{$APPTYPE CONSOLE}" in text
    assert "uses Windows, SysUtils, LANCODE, LANSTATE;" in text
    code_only = _strip_brace_comments_and_strings(text)
    assert "//" not in code_only, "Use { ... } brace-only comments in LANDTS.DPR"
    assert "(*" not in code_only, "Use { ... } brace-only comments in LANDTS.DPR"


def test_landts_has_no_nondeterministic_or_io_side_effect_apis() -> None:
    code_only = _strip_brace_comments_and_strings(DTS_SOURCE.read_text("latin-1"))
    forbidden = (
        "GetTickCount",
        "QueryPerformanceCounter",
        "Randomize",
        "GetSystemTime",
        "GetLocalTime",
        "WinSock",
        "WSAStartup",
        "TThread",
        "CreateThread",
        "BeginThread",
        "timeGetTime",
    )
    for name in forbidden:
        assert not re.search(rf"\b{name}\b", code_only), f"Forbidden nondeterministic API: {name}"
    assert not re.search(r"\bRandom\s*\(", code_only), "Use explicit TRng instead of Delphi Random()"
    assert not re.search(r"\bNow\b", code_only), "Do not use wall-clock Now()"


def test_landts_cli_flags_prng_and_repro_output() -> None:
    text = DTS_SOURCE.read_text("latin-1")
    for flag in ("--seed", "--seeds", "--steps", "--verbose", "--verify-determinism"):
        assert f"'{flag}'" in text, f"Missing CLI flag {flag}"
    assert "shl 13" in text and "shr 17" in text and "shl 5" in text, "Expected xorshift32 PRNG"
    assert "$811C9DC5" in text and "$01000193" in text, "Expected FNV-1a replay digest"
    assert "Replay determinism violated" in text
    assert "LANDTS.exe --seed " in text and "--steps " in text
    assert "Halt(1)" in text


def test_landts_exercises_required_lancode_and_lanstate_invariants() -> None:
    text = DTS_SOURCE.read_text("latin-1")
    lancode = LANCODE_SOURCE.read_text("latin-1")
    lanstate = LANSTATE_SOURCE.read_text("latin-1")

    for symbol in (
        "CopyForesightFrom",
        "Expects",
        "Foresee",
        "KnowStart",
        "ForgetStart",
        "CopyWorld",
        "Differs",
        "SameLanFigures",
        "NoteChange",
        "NoteManyChanges",
        "WorldIn",
        "ELanData",
        "IslandSeed",
        "LastLanSlot",
        "MaxTickSounds",
        "LanHeaderDayAt",
        "LanHeaderMonthAt",
        "LanHeaderYearAt",
    ):
        assert symbol in text, f"LANDTS.DPR missing {symbol}"
        assert symbol in lancode, f"LANCODE.PAS no longer defines {symbol}"
    assert "LastLanSlot + 1" in text, "LANDTS.DPR must bound figure count by LastLanSlot + 1"

    for symbol in (
        "DecideLanOutcome",
        "DecideCoopOutcome",
        "FinishLanSave",
        "CheckLanSave",
        "LanSaveTag",
        "SavedVersus",
        "SavedCoop",
    ):
        assert symbol in text, f"LANDTS.DPR missing {symbol}"
        assert symbol in lanstate, f"LANSTATE.PAS no longer defines {symbol}"

    assert "Windows.DeleteFile(TempFile)" in text, "Temp save file must be cleaned up"
    assert "15000" in text, "Expected late-game palm growth seed > 10,000"
    for marker in ("CalYear := 1996", "CalYear := 1997", "CalYear := 1998", "CalYear := 1999"):
        assert marker in text, f"Missing calendar rollover check for {marker}"
    for mode in ("1:", "2:", "3:"):
        assert mode in text, f"Missing seeded island mode {mode}"


def test_landts_constants_match_lancode() -> None:
    dts = DTS_SOURCE.read_text("latin-1")
    lancode = LANCODE_SOURCE.read_text("latin-1")

    dts_widths = re.search(r"ListRecordBytes:\s*array\[TLanList\]\s*of\s*Integer\s*=\s*\(([^)]+)\);", dts)
    lan_widths = re.search(r"LanRecordBytes:\s*array\[TLanList\]\s*of\s*Integer\s*=\s*\(([^)]+)\);", lancode)
    assert dts_widths and lan_widths
    assert dts_widths.group(1) == lan_widths.group(1)

    dts_months = re.search(r"MonthDays:\s*array\[0\.\.3,\s*1\.\.12\]\s*of\s*Byte\s*=\s*\((.*?)\);", dts, re.S)
    lan_months = re.search(r"MonthLengths:\s*array\[0\.\.3,\s*1\.\.12\]\s*of\s*Byte\s*=\s*\((.*?)\);", lancode, re.S)
    assert dts_months and lan_months
    assert re.sub(r"\s+", "", dts_months.group(1)) == re.sub(r"\s+", "", lan_months.group(1))
