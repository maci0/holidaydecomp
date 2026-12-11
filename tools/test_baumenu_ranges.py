"""Verify signed range scans against logical initialized storage and compiled operands."""

import re
import shutil
import tomllib
import unittest
from pathlib import Path

import decompile
from native_test_data import flat_data_references, flat_data_source
from rebrew.compiler.delphi16 import compile_ne

ROOT = Path(__file__).resolve().parent.parent
ORIGINAL = ROOT / "original/holiday.exe"
TIMEOUT = tomllib.loads((ROOT / "rebrew-project.toml").read_text())["compiler"]["timeout"]


@unittest.skipUnless(ORIGINAL.is_file() and shutil.which("docker"), "native image and Docker required")
class BaumenuRangesTest(unittest.TestCase):
    def test_signed_selector_and_existing_backing(self):
        source = flat_data_references((ROOT / "src/main/BAUMENU.PAS").read_text())
        start = source.index("procedure UpdateHoveredMainMenuItem;", source.index("\nimplementation\n"))
        body = source[start:source.index("\nend;", start) + 5]
        start = source.index("function GetMainMenuItemUnderCursor: ShortInt;", source.index("\nimplementation\n"))
        body += "\n" + source[start:source.index("\nend;", start) + 5]
        work = ROOT / ".scratch/baumenu-ranges-test"
        work.mkdir(parents=True, exist_ok=True)
        data = flat_data_source()
        data_names = ("SlopeCornerDeltaTailBytes", "MapImageWidthBytes",
                      "MapImageHeightAndMenuBytes", "PadData1200_00CA", "DeferBackgroundShowToTimerBytes",
                      "SelectedMapFileNameBytes", "StartMenuEconomyLevelSnapshotBytes", "RenovationPeriodBytes",
                      "PlayerRatingPenaltyFlagBytes", "MapOrientationSetFlagBytes", "ClassCategoryHeadBytes")
        # Split into _Lxxxx pieces. The full name aliases the first via var.
        pieces = [p for name in data_names for p in re.findall(r"^  " + name + r"(?:_L[0-9A-F]{4})?: [^=\n]*= \(.*?\);", data, re.M | re.S)]
        aliases = re.findall(r"^  (?:SlopeAndDisplayStorage|PadData1200_00CA): [^\n]* absolute \w+;", data, re.M)
        mode_types = re.search(r'TModeButtonBounds = packed record.*?TModeBarGeometry = packed record.*?end;',
                               (ROOT / 'src/data/UIBASE.INC').read_text(), re.S).group()
        (work / "DATAVAL.PAS").write_text("unit DataVal;interface\ntype\n" + mode_types + "\nconst\n" + "\n".join(pieces)
                                          + "\nvar\n" + "\n".join(aliases)
                                          + "\n  ModeBarGeometry: TModeBarGeometry absolute MapImageHeightAndMenuBytes;\n"
                                          + "implementation\nend.\n")
        (work / "MAP.PAS").write_text("unit MAP;interface\nvar MainMenuItemWord:Word;MainMenuItemIndex:Byte absolute MainMenuItemWord;\n"
                                     "PointerInput: packed record\n    MouseX, MouseY, PreviousMouseX, PreviousMouseY: Integer;\n    ShiftBits, UnusedAfterShiftBits: Byte;\n    DragStartTerrainKind, DragStartSlopeKind: Byte;\n  end;\n\nimplementation\nend.\n")
        no_item = re.search(r"^  NoMainMenuItem = \d+;$", source, re.M).group()
        (work / "BMATCHU.PAS").write_text("unit BMATCHU;{$F+}interface\nconst\n" + no_item + "\n"
                                          "procedure UpdateHoveredMainMenuItem;function GetMainMenuItemUnderCursor:ShortInt;\n"
                                          "procedure Inspect(var A,B,C,D);\nimplementation\nuses DataVal,MAP;\n"
                                          "procedure Inspect(var A,B,C,D);begin end;\n" + body + "\nend.\n")
        program = work / "PROBE.DPR"
        program.write_text("program PROBE;uses BMATCHU,DataVal,MAP;begin\n"
                           "Inspect(DataVal.SlopeAndDisplayStorage,DataVal.PadData1200_00CA,MAP.MainMenuItemIndex,MAP.PointerInput);\n"
                           "UpdateHoveredMainMenuItem;if GetMainMenuItemUnderCursor<>23 then UpdateHoveredMainMenuItem;end.\n")
        result = compile_ne(program, workdir=work / "compiler", timeout=TIMEOUT, extra_args=("-$S-",))
        image, original = decompile.Image(result.exe_path), decompile.Image(ORIGINAL)
        segment = image.segments[0]
        functions = decompile.discover(segment, [])
        targets = decompile.internal_call_address_targets(image)
        sites = [site for (seg, site), target in targets.items() if seg == 0
                 and image.segments[target[0]].data[target[1]:target[1] + 7] == bytes.fromhex("5589e5c9ca1000")]
        self.assertEqual(len(sites), 1)
        caller = next(f for f in functions if f.offset <= sites[0] < f.offset + f.size)
        instructions = list(decompile.engine().disasm(segment.data[caller.offset:sites[0]], caller.offset))
        addresses = [i.operands[1].imm for i in instructions if i.mnemonic == "mov" and i.op_str.startswith("di, 0x")][-4:]
        self.assertEqual(len(addresses), 4)
        self.assertEqual(addresses[1] - addresses[0], 32)
        for native_offset, size, mask_size in ((0x3904, 74, 12), (0x394E, 76, 8)):
            with self.subTest(offset=hex(native_offset)):
                native = original.segments[3].data[native_offset:native_offset + size]
                references = [i for i in decompile.engine().disasm(native, 0)
                              if i.disp in (0x5FBE, 0x7044, 0x12C0, 0x12C2)]
                excluded = {j for i in references for j in range(i.address + i.disp_offset, i.address + i.disp_offset + i.disp_size)}
                self.assertEqual(len(excluded), mask_size)
                matches = []
                for function in functions:
                    if function.size == size:
                        actual = segment.data[function.offset:function.offset + size]
                        if all(a == b for j, (a, b) in enumerate(zip(actual, native)) if j not in excluded):
                            matches.append(actual)
                self.assertEqual(len(matches), 1)
                expected = {0x5FBE: addresses[2], 0x7044: addresses[3],
                            0x12C0: addresses[0] + 22, 0x12C2: addresses[0] + 24}
                for i in references:
                    position = i.address + i.disp_offset
                    self.assertEqual(int.from_bytes(matches[0][position:position + 2], "little"), expected[i.disp])
        built_data = image.segments[-1].data
        self.assertEqual(built_data[addresses[0]:addresses[0] + 160], original.segments[34].data[0x12AA:0x134A])
