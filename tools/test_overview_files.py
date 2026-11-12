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
        source = (ROOT / "src/main/UEBERMAP.PAS").read_text()
        start = source.index("  TOver23 = packed record")
        record = source[start:source.index("\n  end;", start) + 7]
        start = source.index("procedure Proc23_41AD;", source.index("\nimplementation\n"))
        body = source[start:source.index("\nend;", start) + 5]
        declaration = next(line for line in source.splitlines() if line.startswith("procedure Proc23_41AD("))
        work = ROOT / ".scratch/overview-files-test"
        work.mkdir(parents=True, exist_ok=True)
        (work / "BMATCHU.PAS").write_text(
            "unit BMATCHU;{$F+}interface\nuses ExtCtrls,SysUtils;\ntype\n"
            "TThing23=Pointer;PRec18C=Pointer;PTab8=Pointer;PGrid8=Pointer;\n" + record + "\n" + declaration
            + "\nprocedure InspectPaths(var A,B,C,D,E,F);\nvar ProbeObj:TOver23;\nimplementation\nuses MAP;\n"
            + "procedure InspectPaths(var A,B,C,D,E,F);begin end;\n" + body + "\nend.\n")
        map_source = (ROOT / "src/main/MAP.PAS").read_text()
        names = ("G4DE2", "Pad4DE3", "AuktionTxt", "Pad4E8B", "Pad4E8C", "G4F98")
        declarations = [next(line for line in map_source.splitlines() if line.startswith("  " + name + ":")) for name in names]
        (work / "MAP.PAS").write_text("unit MAP;interface\nvar\n" + "\n".join(declarations) + "\nimplementation\nend.\n")
        program = work / "PROBE.DPR"
        program.write_text("program PROBE;uses BMATCHU,MAP;begin\n"
                           "InspectPaths(G4DE2,Pad4DE3,AuktionTxt,Pad4E8B,Pad4E8C,G4F98);\n"
                           "Proc23_41AD(ProbeObj);end.\n")
        result = compile_ne(program, workdir=work / "compiler", timeout=TIMEOUT, extra_args=("-$S-",))
        image, original = decompile.Image(result.exe_path), decompile.Image(ORIGINAL)
        segment = image.segments[0]
        functions = decompile.discover(segment, [])
        targets = decompile.internal_call_address_targets(image)
        native_targets = decompile.internal_call_address_targets(original)
        probe_sites = [site for (seg, site), target in targets.items() if seg == 0
                       and image.segments[target[0]].data[target[1]:target[1] + 7] == bytes.fromhex("5589e5c9ca1800")]
        self.assertEqual(len(probe_sites), 1)
        caller = next(f for f in functions if f.offset <= probe_sites[0] < f.offset + f.size)
        instructions = list(decompile.engine().disasm(segment.data[caller.offset:probe_sites[0]], caller.offset))
        addresses = [i.operands[1].imm for i in instructions if i.mnemonic == "mov" and i.op_str.startswith("di, 0x")][-6:]
        self.assertEqual([a - addresses[0] for a in addresses], [0, 2, 146, 169, 170, 438])
        self.assertLessEqual(145, addresses[2] - addresses[0])
        self.assertLessEqual(145, addresses[5] - addresses[2])
        native = original.segments[23].data[0x41AD:0x4478]
        instructions = list(decompile.engine().disasm(native, 0))
        calls = [i for i in instructions if i.mnemonic == "lcall"]
        references = [i for i in instructions if i.mnemonic == "mov" and i.op_str.startswith("di, 0x")]
        self.assertEqual((len(calls), len(references)), (41, 4))
        excluded = {j for i in calls for j in range(i.address + 1, i.address + 5)}
        excluded |= {j for i in references for j in range(i.address + 1, i.address + 3)}
        self.assertEqual(len(excluded), 172)
        matches = []
        for function in functions:
            if function.size == 715:
                actual = segment.data[function.offset:function.offset + 715]
                if all(a == b for j, (a, b) in enumerate(zip(actual, native)) if j not in excluded):
                    matches.append(function)
        self.assertEqual(len(matches), 1)
        entry = matches[0].offset
        for instruction, address in zip((references[0], references[2]), (addresses[2], addresses[0]), strict=True):
            site = entry + instruction.address + 1
            self.assertEqual(int.from_bytes(segment.data[site:site + 2], "little"), address)
        for instruction, text in zip((references[1], references[3]), (b"Uebermap.txt", b"Uebermap.dat"), strict=True):
            offset = int.from_bytes(segment.data[entry + instruction.address + 1:entry + instruction.address + 3], "little")
            self.assertEqual(segment.data[offset:offset + len(text) + 1], bytes([len(text)]) + text)
            native_offset = instruction.operands[1].imm
            self.assertEqual(original.segments[23].data[native_offset:native_offset + len(text) + 1], bytes([len(text)]) + text)
        bindings = {}
        for call in calls:
            original_target = native_targets[(23, 0x41AD + call.address)]
            target = targets[(0, entry + call.address)]
            bindings.setdefault(original_target, target)
            self.assertEqual(bindings[original_target], target)
        self.assertEqual(len(bindings), 13)
        self.assertEqual(len(set(bindings.values())), 13)
        seg, offset = bindings[(32, 0x795)]
        native_convert = original.segments[32].data[0x795:0x7E6]
        actual_convert = image.segments[seg].data[offset:offset + 81]
        excluded = set()
        for i in decompile.engine().disasm(native_convert, 0):
            if i.mnemonic in ("lcall", "call"):
                excluded.update(range(i.address + 1, i.address + i.size))
        self.assertEqual(len(excluded), 10)
        self.assertTrue(all(a == b for j, (a, b) in enumerate(zip(actual_convert, native_convert)) if j not in excluded))
