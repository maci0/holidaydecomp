"""Check the complete near map picker with its direct foreign Byte result."""

import re
import shutil
import tomllib
import unittest
from pathlib import Path

import decompile
from native_test_data import flat_data_references
from rebrew.compiler.delphi16 import compile_ne

ROOT = Path(__file__).resolve().parent.parent
ORIGINAL = ROOT / "original/holiday.exe"
TIMEOUT = tomllib.loads((ROOT / "rebrew-project.toml").read_text())["compiler"]["timeout"]


@unittest.skipUnless(ORIGINAL.is_file() and shutil.which("docker"), "native image and Docker required")
class BaumenuPickerTest(unittest.TestCase):
    def test_complete_picker_with_direct_byte_result(self):
        source = flat_data_references((ROOT / "src/main/MAPCURS.PAS").read_text())
        start = source.index("procedure ScreenPointToMapCell(", source.index("\nimplementation\n"))
        body = source[start:source.index("\nend;", start) + 5]
        work = ROOT / ".scratch/baumenu-picker-test"
        work.mkdir(parents=True, exist_ok=True)
        (work / "BMATCHU.PAS").write_text(
            "unit BMATCHU;interface\nprocedure KeepPicker;\nimplementation\n"
            "uses Controls,ExtCtrls,WinProcs,WinTypes,MAP,DataVal,GFX,DARSTELL,DATEN,SCHIRM;\n{$F-}\n" + body
            + "\n{$F+}\nprocedure KeepPicker;var P:TPoint;begin ScreenPointToMapCell(0,0,P);end;\nend.\n")
        (work / "SCHIRM.PAS").write_text(
            "unit SCHIRM;interface\nuses Forms,ExtCtrls;\ntype THauptschirm = class(TForm)\n"
            "  Ueberschriftbild: TImage;\n  ButtonImage: TImage;\n  Hauptbild: TImage;\n"
            "end;\nimplementation\nend.\n")
        maps = (ROOT / "src/main/MAP.PAS").read_text()
        names = ("MainScreenFormPtr", "ViewportOriginX", "ViewportOriginY", "ViewportParityBias", "RowTileXOffsetsPtr", "ColumnTileXOffsetsPtr", "RowTileYOffsetsPtr", "ColumnTileYOffsetsPtr",
                 "TerrainSlopeKindMap", "SlopeRotationTablePtr", "RowStepXTablePtr", "RowStepYTablePtr", "GroundAtlasDC", "GraphicResources")
        variables = [next(line for line in maps.splitlines() if line.startswith("  " + name + ":")) for name in names]
        resource_type = re.search(r"(?ms)^  TGraphicResourceStateView = packed record\n.*?^  end;", maps)
        assert resource_type is not None
        positions = re.search(r"(?m)^  TViewportColumnOffsets = (?:.*\n)*?  PViewportSteps = .*$", maps)
        assert positions is not None
        uibase = (ROOT / "src/main/UIBASE.PAS").read_text()
        slope_map_types = "\n".join(line for line in uibase.splitlines()
                                    if line.strip().startswith(("TSlopeRotationRows =", "PSlopeRotationRows =")))
        ground_sprite_types = uibase[uibase.index("  TGroundSpritePosition = "):uibase.index("  TRoadSpritePositions = ")]
        (work / "MAP.PAS").write_text("unit MAP;interface\nuses Forms;\ntype TTileByteGrid=array[0..0,0..250]of Byte;PTileByteGrid=^TTileByteGrid;\n"
                                      + slope_map_types + "\n" + ground_sprite_types
                                      + "  TGroundPositionTable = TGroundSpritePositions;\n  PGroundPositionTable = PGroundSpritePositions;\n"
                                      + "  TGraphicPositionTable = TGraphicSpritePositions;\n  PGraphicPositionTable = PGraphicSpritePositions;\n"
                                      + positions[0] + "\n" + resource_type[0] + "\nvar\n" + "\n".join(variables) + '\n'
            'ViewportOriginXSigned:Integer absolute ViewportOriginX;\n'
            'ViewportOriginYSigned:Integer absolute ViewportOriginY;\n'
            'implementation\n'
            'end.\n')
        daten = (ROOT / "src/data/DATEN.INC").read_text()
        constants = []
        for name in ("TerrainSlopeHeights",):
            declaration_match = re.search(r"^  " + name + r":.*?\);", daten, re.M | re.S)
            assert declaration_match is not None
            constants.append(declaration_match[0])
        (work / "DATAVAL.PAS").write_text("unit DataVal;interface\nconst\n" + "\n".join(constants)
                                          + "\n  MapFacing: ShortInt = 0;\nimplementation\nend.\n")
        (work / "DATEN.PAS").write_text("unit DATEN;interface\nuses DataVal;\nimplementation\nend.\n")
        uibase = (ROOT / "src/main/UIBASE.PAS").read_text()
        gfx = (ROOT / "src/main/GFX.PAS").read_text()
        signed_map_point = re.search(r"(?ms)^  TBuildCoordinate = packed record\n.*?^  end;", uibase)
        assert signed_map_point is not None
        math = []
        for name in ("MaxInt32", "MinInt32"):
            start = gfx.index("function " + name + "(", gfx.index("\nimplementation\n"))
            math.append(gfx[start:gfx.index("\nend;", start) + 5])
        (work / "GFX.PAS").write_text("unit GFX;{$F+}interface\ntype\n" + signed_map_point[0].replace("TBuildCoordinate", "TSignedMapPoint")
                                      + "\nprocedure CacheBitmapCanvasHandles;\n"
                                      + "\n".join(b.splitlines()[0] for b in math)
                                      + "\nimplementation\nprocedure CacheBitmapCanvasHandles;begin end;\n" + "\n".join(math) + "\nend.\n")
        renderer = (ROOT / "src/main/DARSTELL.PAS").read_text()
        declaration = next(line for line in renderer.splitlines() if line.startswith(("procedure GetViewCornerHeight(", "function GetViewCornerHeight(")))
        slope_types = "type\n" + "\n".join(line for line in uibase.splitlines()
                                           if line.strip().startswith(("TSlopeRotationRows =", "PSlopeRotationRows ="))) + "\n" + ground_sprite_types
        (work / "DARSTELL.PAS").write_text("unit DARSTELL;{$F+}interface\n" + slope_types + declaration
                                           + "\nprocedure KeepQuery;\nimplementation\n" + declaration + "begin end;\n"
                                           "procedure KeepQuery;begin GetViewCornerHeight($1234,$5678);end;\nend.\n")
        arguments = ["MAP." + name for name in names] + ["DataVal.MapFacing", "DataVal.TerrainSlopeHeights", "MAP.GraphicResources.GraphicPositionsPtr"]
        program = work / "PROBE.DPR"
        program.write_text("program PROBE;uses BMATCHU,MAP,DataVal,DARSTELL;\n"
                           "procedure Inspect(var " + ",".join("A" + str(i) for i in range(17)) + ");far;begin end;\n"
                           "begin Inspect(\n" + ",\n".join(arguments) + ");KeepPicker;KeepQuery;end.\n")
        result = compile_ne(program, workdir=work / "compiler", timeout=TIMEOUT, extra_args=("-$S-",))
        image, original = decompile.Image(result.exe_path), decompile.Image(ORIGINAL)
        segment = image.segments[0]
        functions = decompile.discover(segment, [])
        targets = decompile.internal_call_address_targets(image)
        sites = [site for (seg, site), target in targets.items() if seg == 0
                 and image.segments[target[0]].data[target[1]:target[1] + 7] == bytes.fromhex("5589e5c9ca4400")]
        self.assertEqual(len(sites), 1)
        caller = next(f for f in functions if f.offset <= sites[0] < f.offset + f.size)
        ins = list(decompile.engine().disasm(segment.data[caller.offset:sites[0]], caller.offset))
        owners = [i.operands[1].imm for i in ins if i.mnemonic == "mov" and i.op_str.startswith("di, 0x")][-17:]
        self.assertEqual(len(owners), 17)
        self.assertEqual(owners[-1] - owners[13], 2)
        starts = [i for i in range(len(segment.data)) if segment.data[i:i + 4] == bytes.fromhex("c81c0000")]
        candidates = []
        for start in starts:
            instructions = list(decompile.engine().disasm(segment.data[start:start + 1100], 0))
            end = next((n for n, i in enumerate(instructions) if i.mnemonic == "ret" and i.op_str == "8"), None)
            if end is not None:
                candidates.append((start, instructions[:end + 1]))
        self.assertEqual(len(candidates), 1)
        entry, actual_ins = candidates[0]
        self.assertEqual(sum(i.size for i in actual_ins), 971)
        normalized = bytearray(b"".join(i.bytes for i in actual_ins))
        mapping = {i.address: i.address for i in actual_ins}
        native = original.segments[3].data[0x39C2:0x3D8D]
        self.assertEqual(len(normalized), len(native))
        instructions = list(decompile.engine().disasm(native, 0))
        calls = [i for i in instructions if i.mnemonic == "lcall"]
        addresses = (0x6532, 0x5530, 0x5532, 0x5534, 0x6696, 0x6692, 0x669E, 0x669A,
                     0x550C, 0x667E, 0x668A, 0x668E, 0x5FCE, 0x54DE, 0x7C, 0xAC)
        references = [i for i in instructions if i.disp in addresses]
        excluded = {j for i in calls for j in range(i.address + 1, i.address + 5)}
        excluded |= {j for i in references for j in range(i.address + i.disp_offset, i.address + i.disp_offset + i.disp_size)}
        self.assertEqual([(j, a, b) for j, (a, b) in enumerate(zip(normalized, native)) if j not in excluded and a != b], [])
        expected = dict(zip(addresses[:13], owners[:13], strict=True))
        expected.update({0x54DE: owners[16], 0x7C: owners[14], 0xAC: owners[15]})
        for i in references:
            site = i.address + i.disp_offset
            self.assertEqual(int.from_bytes(normalized[site:site + 2], "little"), expected[i.disp])
        self.assertEqual(image.segments[-1].data[owners[15]:owners[15] + 38], original.segments[34].data[0xAC:0xD2])
        self.assertEqual((len(calls), len(references), len(excluded)), (8, 40, 112))
        wrappers = [f for f in functions if segment.data[f.offset:f.offset + 9] == bytes.fromhex("5589e5683412687856")]
        self.assertEqual(len(wrappers), 1)
        wrapper_call = next(i for i in decompile.engine().disasm(segment.data[wrappers[0].offset:wrappers[0].offset + wrappers[0].size], 0)
                            if i.mnemonic == "lcall")
        height_target = targets[(0, wrappers[0].offset + wrapper_call.address)]
        native_targets = decompile.internal_call_address_targets(original)
        expected_calls = [(6, 0xF19), (6, 0xF53), (6, 0xF19), (6, 0xF53),
                          (6, 0x1418), (10, 0x75E), (10, 0x75E), None]
        self.assertEqual([native_targets.get((3, 0x39C2 + i.address)) for i in calls], expected_calls)
        for i, identity in zip(calls, expected_calls, strict=True):
            if identity == (10, 0x75E):
                self.assertEqual(targets[(0, entry + i.address)], height_target)
                continue
            if identity is None:
                continue
            target = targets[(0, entry + mapping[i.address])]
            length = 50 if identity == (6, 0xF19) else 58 if identity == (6, 0xF53) else 7
            expected_body = original.segments[6].data[identity[1]:identity[1] + length]
            if identity == (6, 0x1418):
                expected_body = bytes.fromhex("5589e5c9cb")
                length = 5
            self.assertEqual(image.segments[target[0]].data[target[1]:target[1] + length], expected_body)
        from rebrew.formats import ne_loader
        for candidate, code_segment, base, site in ((image, 0, entry, mapping[calls[-1].address]),
                                                     (original, 3, 0x39C2, calls[-1].address)):
            ne_offset, header = ne_loader.read_ne_header(candidate.data)
            modules = ne_loader.parse_imports(candidate.data, ne_offset, header)
            imports = []
            for seg, address_type, relocation_type, address, module, ordinal in decompile.relocation_records(candidate):
                if seg != code_segment or (address_type, relocation_type) != (3, 1):
                    continue
                seen = set()
                while address != 0xFFFF and address not in seen:
                    seen.add(address)
                    if address == base + site + 1:
                        imports.append((modules[module - 1].module, ordinal))
                    address = int.from_bytes(candidate.segments[seg].data[address:address + 2], "little")
            self.assertEqual(imports, [("GDI", 83)])
