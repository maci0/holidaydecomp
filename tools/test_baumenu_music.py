"""Verify music filenames and state views against existing logical storage."""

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
class BaumenuMusicTest(unittest.TestCase):
    def test_complete_start_and_existing_owners(self):
        source = flat_data_references((ROOT / "src/main/MIDIPLAY.PAS").read_text())
        start = source.index("procedure StartMusicPlayback;", source.index("\nimplementation\n"))
        body = source[start:source.index("\nend;", start) + 5]
        start = source.index("procedure UpdateMidiPlayback;", source.index("\nimplementation\n"))
        body += "\n" + source[start:source.index("\nend;", start) + 5]
        work = ROOT / ".scratch/baumenu-music-test"
        work.mkdir(parents=True, exist_ok=True)
        data = flat_data_source()
        music_type = re.search(r"TMusicOptionsState = packed record.*?end;",
                               (ROOT / "src/main/DATEN.PAS").read_text(), re.S)[0]
        music_view = re.search(r"^  MusicOptionsView: [^\n]*;", data, re.M)[0].replace(
            "DATEN.TMusicOptionsState", "TMusicOptionsState")
        pieces = [re.search(r"^  " + name + r":.*?\);", data, re.M | re.S)[0]
                  for name in ("MusicOptionBytes", "Data3000", "Data3200_L0000")]
        # Only the raw prefix holds the tail of the seven music filenames.
        pieces[-1] = pieces[-1].replace("Data3200_L0000:", "Data3200:")
        (work / "DATAVAL.PAS").write_text("unit DataVal;interface\ntype\n" + music_type
                                          + "\nconst\n" + "\n".join(pieces)
                                          + "\nvar\n" + music_view + "\nimplementation\nend.\n")
        maps = (ROOT / "src/main/MAP.PAS").read_text()
        names = ("HighScoreCaptionsPtr", "EndingFormPtr", "MusicTrackEnabledFlags", "SelectedMusicTrack",
                 "SavedMusicPosition", "ScaledMidiVolume", "MusicDirectoryStorage", "MusicDirectoryView", "BackgroundFormPtr")
        declarations = [next(line for line in maps.splitlines() if line.startswith("  " + name + ":")) for name in names]
        declarations.append(next(line for line in maps.splitlines()
                                 if line.startswith("  EndingMusicStateView:")
                                 and line.endswith("absolute HighScoreCaptionsPtr;")))
        path_type = next(line for line in maps.splitlines() if line.startswith("  TGameDirectoryPath ="))
        music_type = re.search(r"(?ms)^  TMusicDirectoryView = packed record.*?^  end;", maps)[0]
        (work / "MAP.PAS").write_text("unit MAP;interface\ntype\n" + path_type + "\n" + music_type
                                      + "\nvar\n" + "\n".join(declarations) + "\nimplementation\nend.\n")
        background = (ROOT / "src/main/BACKGROU.PAS").read_text()
        start = background.index("  THintergrund = class(TForm)")
        form = background[start:background.index("\n  private", start)] + "\nend;\n"
        (work / "BACKGROU.PAS").write_text("unit BACKGROU;interface\nuses Forms,ExtCtrls,MPlayer;\ntype\n"
                                           + form + "implementation\nend.\n")
        playlist = re.search(r"(?ms)^  TMidiPlaylistNamesView = packed record.*?^  end;",
                             (ROOT / "src/main/SCHLUSS.PAS").read_text())[0]
        (work / "SCHLUSS.PAS").write_text("unit SCHLUSS;interface\ntype\n" + playlist + "\nimplementation\nend.\n")
        (work / "BMATCHU.PAS").write_text("unit BMATCHU;{$F+}interface\nprocedure StartMusicPlayback;procedure UpdateMidiPlayback;\n"
                                          "procedure Inspect(var A,B,C,D,E,F);\nimplementation\nuses DataVal,MAP,BACKGROU,SCHLUSS;\n"
                                          "const InitialSavedMusicPosition = 12345;\n"
                                          "var BackgroundForm: BACKGROU.THintergrund absolute MAP.BackgroundFormPtr;\n"
                                          "  Playlist: SCHLUSS.TMidiPlaylistNamesView absolute DataVal.Data3000;\n"
                                          "procedure Inspect(var A,B,C,D,E,F);begin end;\n" + body + "\nend.\n")
        program = work / "PROBE.DPR"
        program.write_text("program PROBE;uses BMATCHU,DataVal,MAP;begin\n"
                           "Inspect(DataVal.Data3000,DataVal.Data3200,DataVal.MusicOptionBytes,MAP.EndingMusicStateView,\n  MAP.MusicDirectoryStorage,MAP.BackgroundFormPtr);\n"
                           "StartMusicPlayback;UpdateMidiPlayback;end.\n")
        result = compile_ne(program, workdir=work / "compiler", timeout=TIMEOUT, extra_args=("-$S-",))
        image, original = decompile.Image(result.exe_path), decompile.Image(ORIGINAL)
        segment = image.segments[0]
        functions = decompile.discover(segment, [])
        targets = decompile.internal_call_address_targets(image)
        sites = [site for (seg, site), target in targets.items() if seg == 0
                 and image.segments[target[0]].data[target[1]:target[1] + 7] == bytes.fromhex("5589e5c9ca1800")]
        self.assertEqual(len(sites), 1)
        caller = next(f for f in functions if f.offset <= sites[0] < f.offset + f.size)
        instructions = list(decompile.engine().disasm(segment.data[caller.offset:sites[0]], caller.offset))
        addresses = [i.operands[1].imm for i in instructions if i.mnemonic == "mov" and i.op_str.startswith("di, 0x")][-6:]
        self.assertEqual(len(addresses), 6)
        self.assertEqual(addresses[1] - addresses[0], 512)
        self.assertLessEqual(122 + 145, 268)
        bindings = {}
        for native_entry, size, mask_size, expected_calls in (
                (0x3850, 117, 40, [(33, 0x15CD), (33, 0x164C), (33, 0x15E7), (25, 0x1810), (25, 0x1C10)]),
                (0x367E, 352, 100, [(25, 0x2FD7), (25, 0x1EE2), (25, 0x28B5), (25, 0x1B18),
                                   (33, 0x15CD), (33, 0x164C), (33, 0x15E7), (25, 0x1810),
                                   (25, 0x1C10), (25, 0x2FD7)])):
            with self.subTest(offset=hex(native_entry)):
                native = original.segments[3].data[native_entry:native_entry + size]
                instructions = list(decompile.engine().disasm(native, 0))
                calls = [i for i in instructions if i.mnemonic == "lcall"]
                references = [i for i in instructions if i.disp in (0x5B, 0x6EFC, 0x6EFE, 0x6EFA, 0x6EF2, 0x6456)]
                path = next(i for i in instructions if i.op_str == "di, 0x4f06")
                names = next(i for i in instructions if i.op_str == "di, 0x31d6")
                excluded = {j for i in calls for j in range(i.address + 1, i.address + 5)}
                excluded |= {j for i in references for j in range(i.address + i.disp_offset, i.address + i.disp_offset + i.disp_size)}
                excluded |= {j for i in (path, names) for j in range(i.address + i.imm_offset, i.address + i.imm_offset + i.imm_size)}
                self.assertEqual((len(calls), len(excluded)), (len(expected_calls), mask_size))
                matches = []
                for f in functions:
                    if f.size == size:
                        actual = segment.data[f.offset:f.offset + size]
                        if all(a == b for j, (a, b) in enumerate(zip(actual, native)) if j not in excluded):
                            matches.append(f)
                self.assertEqual(len(matches), 1)
                actual = segment.data[matches[0].offset:matches[0].offset + size]
                expected = {0x5B: addresses[2] + 1, 0x6EFA: addresses[3] + 16,
                            0x6EF2: addresses[3] + 8, 0x6EFC: addresses[3] + 18, 0x6EFE: addresses[3] + 20, 0x6456: addresses[5]}
                for i in references:
                    position = i.address + i.disp_offset
                    self.assertEqual(int.from_bytes(actual[position:position + 2], "little"), expected[i.disp])
                for i, address in ((path, addresses[4] + 122), (names, addresses[0] + 0x1D6)):
                    self.assertEqual(int.from_bytes(actual[i.address + i.imm_offset:i.address + i.imm_offset + i.imm_size], "little"), address)
                native_targets = decompile.internal_call_address_targets(original)
                self.assertEqual([native_targets[(3, native_entry + i.address)] for i in calls],
                                 expected_calls)
                built_targets = [targets[(0, matches[0].offset + i.address)] for i in calls]
                self.assertEqual(len(set(built_targets)), len(set(expected_calls)))
                for native_target, actual_target in zip(expected_calls, built_targets, strict=True):
                    bindings.setdefault(native_target, actual_target)
                    self.assertEqual(bindings[native_target], actual_target)
        self.assertEqual(image.segments[-1].data[addresses[0]:addresses[0] + 470 + 7 * 13],
                         original.segments[34].data[0x3000:0x3000 + 470 + 7 * 13])
