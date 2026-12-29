"""Verify the complete overview file loader and its bounded storage views."""

import shutil
import tomllib
import unittest
from pathlib import Path

import decompile
from rebrew.compiler.delphi16 import compile_ne

ROOT = Path(__file__).resolve().parent.parent
ORIGINAL = ROOT / "original/holiday.exe"
TIMEOUT = tomllib.loads((ROOT / "rebrew-project.toml").read_text())["compiler"]["timeout"]


@unittest.skipUnless(ORIGINAL.is_file() and shutil.which("docker"), "native image and Docker required")
class OverviewFilesTest(unittest.TestCase):
    def test_complete_loader_and_paths(self):
        self._check_loader("UEMAP2", "LoadOverviewCaptionsAndBounds", "TUebersichtsmap2", 23, 0x41AD, 715, 41, 13, b"Uebermap")

    def test_build_menu_loader_and_paths(self):
        self._check_loader("BAUMENU", "LoadBuildMenuCaptionsAndBounds", "TBaumenue", 3, 0x080F, 907, 46, 15, b"Baumenu")

    def _check_loader(self, unit, procedure, record_name, native_segment, native_entry, size, call_count, provider_count, stem):
        source = (ROOT / "src/main" / (unit + ".PAS")).read_text()
        if unit == "BAUMENU":
            form_start = source.index("  TBaumenue = class(TForm)")
            record = source[source.index("\ntype\n") + 6:form_start]
            form_end = source.index("    function HitTestBuildMenuControl(", form_start)
            record += source[form_start:form_end] + "    procedure " + procedure + ";\n  end;\n"
            start = source.index("procedure TBaumenue." + procedure + ";", source.index("\nimplementation\n"))
            body = source[start:source.index("\nend;", start) + 5]
            declaration = ""
            call = "ProbeObj." + procedure + ";"
        else:
            consts = source[source.index("\nconst\n") + 1:source.index("\ntype\n")]
            form_start = source.index("  TUebersichtsmap2 = class(TForm)")
            form_end = source.index("    function HitTestOverviewControl(", form_start)
            record = source[form_start:form_end] + "    procedure " + procedure + ";\n  end;\n"
            start = source.index("procedure TUebersichtsmap2." + procedure + ";", source.index("\nimplementation\n"))
            body = source[start:source.index("\nend;", start) + 5]
            declaration = ""
            call = "ProbeObj." + procedure + ";"
        work = ROOT / (".scratch/files-test-" + unit.lower())
        work.mkdir(parents=True, exist_ok=True)
        unit_consts = "" if unit == "BAUMENU" else consts + "\n"
        (work / "BMATCHU.PAS").write_text(
            "unit BMATCHU;{$F+}interface\nuses Forms,WinTypes,ExtCtrls,SysUtils,Classes,Graphics;\n"
            + unit_consts + "type\n"
            "TThing23=Pointer;POverviewMapImageBounds=Pointer;\n"
            "TOverviewControlBounds=packed record case Byte of 0:(Left,Top,Right,Bottom:Word); 1:(Values:array[0..3] of SmallInt); end;\n"
            "TOverviewLayerAtlasBounds=array[16..21] of TOverviewControlBounds;POverviewLayerAtlasBounds=^TOverviewLayerAtlasBounds;\n"
            "TOverviewLayoutBounds=array[0..1,0..21] of TOverviewControlBounds;POverviewLayoutBounds=^TOverviewLayoutBounds;\n"
            "THeadingCaptionLines=array[1..1] of string[255];PHeadingCaptionLines=^THeadingCaptionLines;\n" + record + "\n" + declaration
            + "\nprocedure InspectPaths(var A,B,C,D);\nvar ProbeObj:" + record_name + ";\nimplementation\nuses MAP;\n"
            + "procedure InspectPaths(var A,B,C,D);begin end;\n" + body + "\nend.\n")
        map_source = (ROOT / "src/main/MAP.PAS").read_text()
        names = ("GameDataDirectory", "TextDirectory", "MusicDirectory", "BitmapDirectory")
        declarations = [next(line for line in map_source.splitlines() if line.startswith("  " + name + ":")) for name in names]
        map_consts = [next(line for line in map_source.splitlines() if line.startswith("  " + name + " =")) for name in ("MapToolFirstBuild", "MapToolLastBuild")]
        (work / "MAP.PAS").write_text("unit MAP;interface\nconst\n" + "\n".join(map_consts) + "\nvar\n" + "\n".join(declarations) + "\nimplementation\nend.\n")
        program = work / "PROBE.DPR"
        program.write_text("program PROBE;uses BMATCHU,MAP;begin\n"
                           "InspectPaths(GameDataDirectory,TextDirectory,MusicDirectory,BitmapDirectory);\n"
                           + call + "end.\n")
        result = compile_ne(program, workdir=work / "compiler", timeout=TIMEOUT, extra_args=("-$S-",))
        image, original = decompile.Image(result.exe_path), decompile.Image(ORIGINAL)
        segment = image.segments[0]
        functions = decompile.discover(segment, [])
        targets = decompile.internal_call_address_targets(image)
        native_targets = decompile.internal_call_address_targets(original)
        probe_sites = [site for (seg, site), target in targets.items() if seg == 0
                       and image.segments[target[0]].data[target[1]:target[1] + 7] == bytes.fromhex("5589e5c9ca1000")]
        self.assertEqual(len(probe_sites), 1)
        caller = next(f for f in functions if f.offset <= probe_sites[0] < f.offset + f.size)
        instructions = list(decompile.engine().disasm(segment.data[caller.offset:probe_sites[0]], caller.offset))
        addresses = [i.operands[1].imm for i in instructions if i.mnemonic == "mov" and i.op_str.startswith("di, 0x")][-4:]
        self.assertEqual([a - addresses[0] for a in addresses], [0, 146, 292, 438])
        self.assertLessEqual(145, addresses[1] - addresses[0])
        self.assertLessEqual(145, addresses[3] - addresses[1])
        native = original.segments[native_segment].data[native_entry:native_entry + size]
        instructions = list(decompile.engine().disasm(native, 0))
        calls = [i for i in instructions if i.mnemonic == "lcall"]
        references = [i for i in instructions if i.mnemonic == "mov" and i.op_str.startswith("di, 0x")]
        self.assertEqual((len(calls), len(references)), (call_count, 4))
        excluded = {j for i in calls for j in range(i.address + 1, i.address + 5)}
        excluded |= {j for i in references for j in range(i.address + 1, i.address + 3)}
        self.assertEqual(len(excluded), call_count * 4 + 8)
        matches = []
        for function in functions:
            if function.size == size:
                actual = segment.data[function.offset:function.offset + size]
                if all(a == b for j, (a, b) in enumerate(zip(actual, native)) if j not in excluded):
                    matches.append(function)
        self.assertEqual(len(matches), 1)
        entry = matches[0].offset
        for instruction, address in zip((references[0], references[2]), (addresses[1], addresses[0]), strict=True):
            site = entry + instruction.address + 1
            self.assertEqual(int.from_bytes(segment.data[site:site + 2], "little"), address)
        for instruction, text in zip((references[1], references[3]), (stem + b".txt", stem + b".dat"), strict=True):
            offset = int.from_bytes(segment.data[entry + instruction.address + 1:entry + instruction.address + 3], "little")
            self.assertEqual(segment.data[offset:offset + len(text) + 1], bytes([len(text)]) + text)
            native_offset = instruction.operands[1].imm
            self.assertEqual(original.segments[native_segment].data[native_offset:native_offset + len(text) + 1], bytes([len(text)]) + text)
        bindings = {}
        for call in calls:
            original_target = native_targets[(native_segment, native_entry + call.address)]
            target = targets[(0, entry + call.address)]
            bindings.setdefault(original_target, target)
            self.assertEqual(bindings[original_target], target)
        self.assertEqual(len(bindings), provider_count)
        self.assertEqual(len(set(bindings.values())), provider_count)
        if unit == "BAUMENU":
            for native_offset, length, mask_size in ((0xAA2, 58, 8), (0x95A, 32, 4)):
                seg, offset = bindings[(33, native_offset)]
                runtime = original.segments[33].data[native_offset:native_offset + length]
                actual = image.segments[seg].data[offset:offset + length]
                excluded = set()
                for i in decompile.engine().disasm(runtime, 0):
                    if i.mnemonic == "call":
                        excluded.update(range(i.address + 1, i.address + i.size))
                    elif i.disp == 0x4A04:
                        excluded.update(range(i.address + i.disp_offset, i.address + i.disp_offset + i.disp_size))
                    elif i.mnemonic == "mov" and i.op_str == "ax, 0xadc":
                        excluded.update(range(i.address + 1, i.address + 3))
                self.assertEqual(len(excluded), mask_size)
                self.assertTrue(all(a == b for j, (a, b) in enumerate(zip(actual, runtime)) if j not in excluded))
        seg, offset = bindings[(32, 0x795)]
        native_convert = original.segments[32].data[0x795:0x7E6]
        actual_convert = image.segments[seg].data[offset:offset + 81]
        excluded = set()
        for i in decompile.engine().disasm(native_convert, 0):
            if i.mnemonic in ("lcall", "call"):
                excluded.update(range(i.address + 1, i.address + i.size))
        self.assertEqual(len(excluded), 10)
        self.assertTrue(all(a == b for j, (a, b) in enumerate(zip(actual_convert, native_convert)) if j not in excluded))
