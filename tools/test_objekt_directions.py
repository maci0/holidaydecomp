"""Verify near object direction helpers and the existing logical delta storage."""

import re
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
class ObjektDirectionsTest(unittest.TestCase):
    def test_complete_near_predicate_and_delta_owner(self):
        source = (ROOT / "src/main/OBJEKT.PAS").read_text()
        start = source.index("function Proc19_0357(", source.index("\nimplementation\n"))
        body = source[start:source.index("\nend;", start) + 5]
        start = source.index("function Proc19_02C3(", source.index("\nimplementation\n"))
        body += "\n" + source[start:source.index("\nend;", start) + 5]
        start = source.index("function Proc19_0217(", source.index("\nimplementation\n"))
        body += "\n" + source[start:source.index("\nend;", start) + 5]
        maps = (ROOT / "src/main/MAP.PAS").read_text()
        start = maps.index("  TSlotF17 = packed record")
        record = maps[start:maps.index("\n  end;", start) + 7]
        data = (ROOT / "src/main/DATAVAL.PAS").read_text()
        declaration = re.search(r"^  Data3600:.*?\);", data, re.M | re.S)[0]
        work = ROOT / ".scratch/objekt-directions-test"
        work.mkdir(parents=True, exist_ok=True)
        (work / "DATAVAL.PAS").write_text("unit DataVal;interface\nconst\n" + declaration + "\nimplementation\nend.\n")
        (work / "BMATCHU.PAS").write_text(
            "unit BMATCHU;{$F+}interface\ntype\n" + record
            + "\nTSlotArrF17=array[0..0]of TSlotF17;PSlotArrF17=^TSlotArrF17;\n"
            "function Invoke(A0,A1:Word):Byte;function InvokeOther(A0:Integer;A1:Word):Byte;function InvokeFull(A0:Integer;A1:Word):Byte;\nprocedure Inspect(var A,B);\nvar Slots:Pointer;\n"
            "implementation\nuses DataVal;\nfunction Proc19_01C0(A1,A2,A3:Word):Boolean;begin Result:=True;end;\n"
            "function Proc0_3E0D(A0,A1:Word):Word;begin Result:=2;end;\n"
            "function Proc0_3E8D(A0,A1:Word):Word;begin Result:=16;end;\n"
            "function Proc0_3DC9(A0,A1:Word):Word;begin Result:=255;end;\n"
            "function Proc0_3D54(A0,A1,A2:Word):Word;begin Result:=255;end;\n"
            "procedure Proc17_2DF2(A0:Word);begin end;\n"
            "procedure Inspect(var A,B);begin end;\n{$F-}\n" + body + "\n{$F+}\n"
            "function Invoke;begin Result:=Proc19_0357(A0,A1);end;\n"
            "function InvokeOther;begin Result:=Proc19_02C3(A0,A1);end;\n"
            "function InvokeFull;begin Result:=Proc19_0217(A0,A1);end;\nend.\n")
        program = work / "PROBE.DPR"
        program.write_text("program PROBE;uses BMATCHU,DataVal;begin Inspect(DataVal.Data3600,Slots);Invoke(0,0);InvokeOther(-1,0);InvokeFull(-1,0);end.\n")
        result = compile_ne(program, workdir=work / "compiler", timeout=TIMEOUT, extra_args=("-$S-",))
        image, original = decompile.Image(result.exe_path), decompile.Image(ORIGINAL)
        segment = image.segments[0]
        functions = decompile.discover(segment, [])
        targets = decompile.internal_call_address_targets(image)
        sites = [site for (seg, site), target in targets.items() if seg == 0
                 and image.segments[target[0]].data[target[1]:target[1] + 7] == bytes.fromhex("5589e5c9ca0800")]
        self.assertEqual(len(sites), 1)
        caller = next(f for f in functions if f.offset <= sites[0] < f.offset + f.size)
        instructions = list(decompile.engine().disasm(segment.data[caller.offset:sites[0]], caller.offset))
        addresses = [i.operands[1].imm for i in instructions if i.mnemonic == "mov" and i.op_str.startswith("di, 0x")][-2:]
        self.assertEqual(len(addresses), 2)
        for native_entry, size, mask_size, expected_calls in (
                (0x357, 92, 12, [(19, 0x1C0)]),
                (0x2C3, 148, 24, [(0, 0x3E0D), (0, 0x3E8D), (0, 0x3DC9), (17, 0x2DF2)]),
                (0x217, 172, 28, [(0, 0x3E0D), (0, 0x3E8D), (0, 0x3DC9), (0, 0x3D54), (17, 0x2DF2)])):
            with self.subTest(offset=hex(native_entry)):
                native = original.segments[19].data[native_entry:native_entry + size]
                instructions = list(decompile.engine().disasm(native, 0))
                calls = [i for i in instructions if i.mnemonic == "lcall"]
                references = [i for i in instructions if i.disp in (0x6FD6, 0x3660, 0x3662)]
                self.assertEqual((len(calls), len(references)), (len(expected_calls), 4))
                excluded = {j for i in calls for j in range(i.address + 1, i.address + 5)}
                excluded |= {j for i in references for j in range(i.address + i.disp_offset, i.address + i.disp_offset + i.disp_size)}
                self.assertEqual(len(excluded), mask_size)
                matches = []
                for f in functions:
                    if f.size == size:
                        actual = segment.data[f.offset:f.offset + size]
                        if all(a == b for j, (a, b) in enumerate(zip(actual, native)) if j not in excluded):
                            matches.append(f)
                self.assertEqual(len(matches), 1)
                actual = segment.data[matches[0].offset:matches[0].offset + size]
                expected = {0x6FD6: addresses[1], 0x3660: addresses[0] + 0x60, 0x3662: addresses[0] + 0x62}
                for i in references:
                    site = i.address + i.disp_offset
                    self.assertEqual(int.from_bytes(actual[site:site + 2], "little"), expected[i.disp])
                self.assertEqual([decompile.internal_call_address_targets(original)[(19, native_entry + i.address)]
                                  for i in calls], expected_calls)
                destinations = [targets[(0, matches[0].offset + i.address)] for i in calls]
                self.assertEqual(len(set(destinations)), len(expected_calls))
                if native_entry == 0x357:
                    seg, offset = destinations[0]
                    self.assertEqual(image.segments[seg].data[offset:offset + 15], bytes.fromhex("c8020000c646ff018a46ffc9ca0600"))
                else:
                    for (seg, offset), value in zip(destinations[:3], (2, 16, 255), strict=True):
                        expected = bytes.fromhex("c8020000c746fe") + value.to_bytes(2, "little") + bytes.fromhex("8b46fec9ca0400")
                        self.assertEqual(image.segments[seg].data[offset:offset + len(expected)], expected)
                    if native_entry == 0x217:
                        seg, offset = destinations[3]
                        expected = bytes.fromhex("c8020000c746feff008b46fec9ca0600")
                        self.assertEqual(image.segments[seg].data[offset:offset + len(expected)], expected)
                    seg, offset = destinations[-1]
                    self.assertEqual(image.segments[seg].data[offset:offset + 7], bytes.fromhex("5589e5c9ca0200"))
        self.assertEqual(image.segments[-1].data[addresses[0]:addresses[0] + 512], original.segments[34].data[0x3600:0x3800])
