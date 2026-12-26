"""Verify near object direction helpers and the existing logical delta storage."""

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
class ObjektDirectionsTest(unittest.TestCase):
    def test_complete_near_predicate_and_delta_owner(self):
        source = flat_data_references((ROOT / "src/main/OBJEKT.PAS").read_text())
        start = source.index("function CanActorStepToClearTile(", source.index("\nimplementation\n"))
        body = source[start:source.index("\nend;", start) + 5]
        start = source.index("function IsActorDirectionTerrainBlocked(", source.index("\nimplementation\n"))
        body += "\n" + source[start:source.index("\nend;", start) + 5]
        start = source.index("function IsActorDirectionBlocked(", source.index("\nimplementation\n"))
        body += "\n" + source[start:source.index("\nend;", start) + 5]
        start = source.index("function ResolveAdjacentHarborHeading(", source.index("\nimplementation\n"))
        body = source[start:source.index("\nend;", start) + 5] + "\n" + body
        for prefix in ("function AdjustOctantDirectionOnce(", "function IsOutsideInnerMapBounds(", "procedure ChooseActorDetourOrRemove("):
            start = source.index(prefix, source.index("\nimplementation\n"))
            body += "\n" + source[start:source.index("\nend;", start) + 5]
        maps = (ROOT / "src/main/MAP.PAS").read_text()
        start = maps.index("  TActorRuntimeStateView = packed record")
        record = maps[start:maps.index("\n  end;", start) + 7]
        animation = (ROOT / "src/main/ANIM.PAS").read_text()
        views = re.search(r"(?ms)^  TMapImageReceiver = .*?^  TAnimationMovementData = packed record.*?^  end;", animation)[0]
        data = flat_data_source()
        # Keep vector data through 3D5B; the following credit VMT is unrelated.
        declaration = aliases = ""
        for chunk, following in (("Data3600", "Data3800"), ("Data3C00", "CreditCloseButtonVMTAnchor")):
            start = re.search(rf"^  {chunk}(?:_L0000)?: array.*= \($", data, re.M).start()
            declaration += data[start:data.index(f"\n  {following}", start)] + "\n"
            alias = re.search(rf"^  {chunk}: array.* absolute .*;$", data, re.M)
            if alias:
                view = alias[0]
                if chunk == "Data3C00":
                    view = view.replace("array[0..511]", "array[0..347]")
                aliases += view + "\n"
        work = ROOT / ".scratch/objekt-directions-test"
        work.mkdir(parents=True, exist_ok=True)
        (work / "DATAVAL.PAS").write_text("unit DataVal;interface\nconst\n" + declaration
                                          + ("var\n" + aliases if aliases else "") + "implementation\nend.\n")
        (work / "ANIM.PAS").write_text("unit ANIM;interface\nconst VclFormBytes = 380;\ntype\n" + views + "\nimplementation\nend.\n")
        (work / "BMATCHU.PAS").write_text(
            "unit BMATCHU;{$F+}interface\n" + maps[maps.index("\nconst\n") + 1:maps.index("\ntype\n", maps.index("\nconst\n")) + 1] + "type\n" + record
            + "\nTActorStates=array[0..0]of TActorRuntimeStateView;PActorStates=^TActorStates;\n"
            "function Invoke(A0,A1:Word):Byte;function InvokeOther(A0:Integer;A1:Word):Byte;function InvokeFull(A0:Integer;A1:Word):Byte;\nprocedure Inspect(var A,B,C);\nvar Slots:PActorStates;\n"
            "procedure InvokeSearch(A0:Word);function InvokeNeighbor(A0:Word):Word;\nimplementation\nuses DataVal,ANIM;\n"
            "var Directions: ANIM.TAnimationMovementData absolute DataVal.Data3600;\n"
            "function IsActorNavigationTileClear(A1,A2,A3:Word):Boolean;begin Result:=True;end;\n"
            "function ReadBoundedTerrainBaseKind(TileX,TileY:Word):Word;begin Result:=2;end;\n"
            "function ReadBoundedTerrainSlopeKind(TileX,TileY:Word):Word;begin Result:=16;end;\n"
            "function ReadBoundedStructureTileKind(TileX,TileY:Integer):Integer;begin Result:=255;end;\n"
            "function ReadBoundedActorTileState(LayerIndex,TileY,TileX:Word):Word;begin Result:=255;end;\n"
            "procedure RemoveActorSlot(A0:Word);begin end;\n"
            "procedure Inspect(var A,B,C);begin end;\n{$F-}\n" + body + "\n{$F+}\n"
            "function Invoke;begin Result:=CanActorStepToClearTile(A0,A1);end;\n"
            "function InvokeOther;begin Result:=IsActorDirectionTerrainBlocked(A0,A1);end;\n"
            "function InvokeFull;begin Result:=IsActorDirectionBlocked(A0,A1);end;\n"
            "procedure InvokeSearch;begin ChooseActorDetourOrRemove(A0);end;\nfunction InvokeNeighbor;begin Result:=ResolveAdjacentHarborHeading(A0);end;\nend.\n")
        program = work / "PROBE.DPR"
        program.write_text("program PROBE;uses BMATCHU,DataVal;begin\nInspect(DataVal.Data3600,Slots,DataVal.Data3C00);\nInvoke(0,0);InvokeOther(-1,0);\nInvokeFull(-1,0);InvokeSearch(0);InvokeNeighbor(0);end.\n")
        result = compile_ne(program, workdir=work / "compiler", timeout=TIMEOUT, extra_args=("-$S-",))
        image, original = decompile.Image(result.exe_path), decompile.Image(ORIGINAL)
        segment = image.segments[0]
        functions = decompile.discover(segment, [])
        targets = decompile.internal_call_address_targets(image)
        sites = [site for (seg, site), target in targets.items() if seg == 0
                 and image.segments[target[0]].data[target[1]:target[1] + 7] == bytes.fromhex("5589e5c9ca0c00")]
        self.assertEqual(len(sites), 1)
        caller = next(f for f in functions if f.offset <= sites[0] < f.offset + f.size)
        instructions = list(decompile.engine().disasm(segment.data[caller.offset:sites[0]], caller.offset))
        addresses = [i.operands[1].imm for i in instructions if i.mnemonic == "mov" and i.op_str.startswith("di, 0x")][-3:]
        self.assertEqual(len(addresses), 3)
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

        native_search = original.segments[19].data[0x4F9:0x745]
        instructions = list(decompile.engine().disasm(native_search, 0))
        calls = [i for i in instructions if i.mnemonic == "lcall"]
        near_calls = [i for i in instructions if i.mnemonic == "call"]
        references = [i for i in instructions if i.disp in (0x6FD6, 0x3660, 0x3662, 0x3C74)]
        excluded = {j for i in calls for j in range(i.address + 1, i.address + 5)}
        excluded |= {j for i in references for j in range(i.address + i.disp_offset, i.address + i.disp_offset + i.disp_size)}
        self.assertEqual((len(calls), len(near_calls), len(excluded)), (9, 6, 70))
        matches = []
        for f in functions:
            if f.size == 588:
                actual = segment.data[f.offset:f.offset + 588]
                if all(a == b for j, (a, b) in enumerate(zip(actual, native_search)) if j not in excluded):
                    matches.append(f)
        self.assertEqual(len(matches), 1)
        entry = matches[0].offset
        actual = segment.data[entry:entry + 588]
        for i in references:
            expected = (addresses[1] if i.disp == 0x6FD6 else addresses[2] + 0x74 if i.disp == 0x3C74
                        else addresses[0] + i.disp - 0x3600)
            site = i.address + i.disp_offset
            self.assertEqual(int.from_bytes(actual[site:site + 2], "little"), expected)
        self.assertEqual(segment.data[entry - 98:entry], original.segments[19].data[0x497:0x4F9])
        for i in near_calls:
            native_target = 0x4F9 + i.address + 3 + int.from_bytes(i.bytes[1:3], "little", signed=True)
            actual_target = entry + i.address + 3 + int.from_bytes(actual[i.address + 1:i.address + 3], "little", signed=True)
            self.assertEqual(actual_target - entry, native_target - 0x4F9)
            self.assertIn(actual_target, (entry - 98, entry - 47))
        expected_calls = [(33, 0x1D8C), (0, 0x3E0D), (0, 0x3E8D), (33, 0x1D8C),
                          (0, 0x3E0D), (0, 0x3E8D), (17, 0x2DF2), (33, 0x1D8C), (17, 0x2DF2)]
        self.assertEqual([decompile.internal_call_address_targets(original)[(19, 0x4F9 + i.address)] for i in calls], expected_calls)
        bound = {}
        for i, native_target in zip(calls, expected_calls, strict=True):
            actual_target = targets[(0, entry + i.address)]
            bound.setdefault(native_target, actual_target)
            self.assertEqual(bound[native_target], actual_target)
        seg, offset = bound[(33, 0x1D8C)]
        random = image.segments[seg].data[offset:offset + 29]
        self.assertEqual(random[0], 0xE8)
        self.assertEqual(random[3:], original.segments[33].data[0x1D8F:0x1DA9])
        self.assertEqual(image.segments[-1].data[addresses[2]:addresses[2] + 348], original.segments[34].data[0x3C00:0x3D5C])

        native = original.segments[19].data[2:0xEF]
        instructions = list(decompile.engine().disasm(native, 0))
        calls = [i for i in instructions if i.mnemonic == "lcall"]
        references = [i for i in instructions if i.disp == 0x6FD6]
        excluded = {j for i in calls for j in range(i.address + 1, i.address + 5)}
        excluded |= {j for i in references for j in range(i.address + i.disp_offset, i.address + i.disp_offset + i.disp_size)}
        self.assertEqual((len(calls), len(references), len(excluded)), (9, 1, 38))
        matches = []
        for f in functions:
            if f.size == 237:
                actual = segment.data[f.offset:f.offset + f.size]
                if all(a == b for j, (a, b) in enumerate(zip(actual, native)) if j not in excluded):
                    matches.append(actual)
        self.assertEqual(len(matches), 1)
        i = references[0]
        self.assertEqual(int.from_bytes(matches[0][i.address + i.disp_offset:i.address + i.disp_offset + 2], "little"), addresses[1])
        self.assertEqual([decompile.internal_call_address_targets(original)[(19, 2 + i.address)] for i in calls],
                         [(0, 0x3DC9)] * 8 + [(17, 0x2DF2)])
        entry = segment.data.find(matches[0])
        destinations = [targets[(0, entry + i.address)] for i in calls]
        self.assertEqual(len(set(destinations[:8])), 1)
        self.assertNotEqual(destinations[0], destinations[-1])
        self.assertEqual(destinations[-1], bound[(17, 0x2DF2)])
        seg, offset = destinations[0]
        expected = bytes.fromhex("c8020000c746feff008b46fec9ca0400")
        self.assertEqual(image.segments[seg].data[offset:offset + len(expected)], expected)
