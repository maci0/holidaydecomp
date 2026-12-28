"""Check the nested preview blitter in its original captured stack slots."""

import re
import shutil
import tomllib
import unittest
from pathlib import Path

import decompile
from rebrew.compiler.delphi16 import compile_ne
from rebrew.formats import ne_loader

ROOT = Path(__file__).resolve().parent.parent
ORIGINAL = ROOT / "original/holiday.exe"
TIMEOUT = tomllib.loads((ROOT / "rebrew-project.toml").read_text())["compiler"]["timeout"]


@unittest.skipUnless(ORIGINAL.is_file() and shutil.which("docker"), "native image and Docker required")
class BaumenuPreviewTest(unittest.TestCase):
    def test_nested_clipper_and_storage_views(self):
        source = (ROOT / "src/main/BAUMENU.PAS").read_text()
        form_start = source.index("  TBaumenue = class(TForm)")
        types = source[source.index("\ntype\n") + 1:form_start]
        start = source.index("procedure TBaumenue.DrawBuildingPreview;", source.index("\nimplementation\n"))
        end = source.index("\n{ ADDRESS: MAIN 0x000310a9 }", start)
        parent = source[start:end].rstrip()
        form_end = source.index("    function HitTestBuildMenuControl(", form_start)
        form = source[form_start:form_end] + "    procedure DrawBuildingPreview;\n  end;\n"
        build_consts = source[source.index("\nconst\n") + 1:source.index("\ntype\n")]
        work = ROOT / ".scratch/baumenu-preview-test"
        work.mkdir(parents=True, exist_ok=True)
        (work / "BMATCHU.PAS").write_text(
            "unit BMATCHU;{$F+}\ninterface\nuses Forms,Graphics,ExtCtrls;\n"
            + build_consts + "\n" + types + form
            + "\nprocedure InspectViews(var A,B,C,D,E,F,G,H,I);\n"
            + "var ProbeForm:TBaumenue;\nimplementation\nuses MAP,GFX,WinProcs,WinTypes,DARSTELL;\n"
            + "procedure InspectViews(var A,B,C,D,E,F,G,H,I);begin end;\n" + parent + "\nend.\n")
        map_source = (ROOT / "src/main/MAP.PAS").read_text()
        names = ("PalmAtlasDC", "HouseAtlasDC", "CanvasHandlesBeforeGround", "GroundAtlasDC", "CanvasHandlesBeforeMain", "MainMapCanvasHandle", "BuildingPositionsPtr", "TileRenderDefinitionsPtr", "SelectedConstructionKindWord", "SelectedConstructionKindByte")
        declarations = [next(line for line in map_source.splitlines() if line.startswith("  " + name + ":")) for name in names]
        canvases = re.search(r"(?ms)^  TBitmapCanvasHandles = packed record.*?^  end;", map_source)[0]
        declarations.append(next(line for line in map_source.splitlines() if line.startswith("  BitmapCanvases:")))
        uibase = (ROOT / "src/main/UIBASE.PAS").read_text()
        footprints = uibase[uibase.index("  TMultiTileFootprintView = "):uibase.index("  TPlacementBaseScore = ")]
        sprites = uibase[uibase.index("  TBuildingSpritePosition = "):uibase.index("  TGroundSpritePosition = ")]
        (work / "MAP.PAS").write_text("unit MAP;interface\nuses WinTypes;\ntype\n" + canvases + "\n" + footprints + sprites + "var\n" + "\n".join(declarations) + "\nimplementation\nend.\n")
        gfx = (ROOT / "src/main/GFX.PAS").read_text()
        start = gfx.index("function ClampNonNegative(", gfx.index("\nimplementation\n"))
        clamp = gfx[start:gfx.index("\nend;", start) + 5]
        (work / "GFX.PAS").write_text("unit GFX;{$F+}interface\nuses MAP;\ntype\n  PFootprintViews = MAP.PFootprintViews;\n"
                                      "  TBuildingSpritePosition = MAP.TBuildingSpritePosition;\n"
                                      "  TAllocatedBuildingSpritePositions = MAP.TAllocatedBuildingSpritePositions;\n"
                                      "  PAllocatedBuildingSpritePositions = MAP.PAllocatedBuildingSpritePositions;\n" + clamp.splitlines()[0]
                                      + "\nprocedure CacheBitmapCanvasHandles;\nimplementation\nprocedure CacheBitmapCanvasHandles;begin end;\n" + clamp + "\nend.\n")
        draw = (ROOT / "src/main/DARSTELL.PAS").read_text()
        record_start = draw.index("  TTileKindView = packed record")
        record_end = draw.index("\n", draw.index("  PTileKindView =", record_start))
        normalize = next(line for line in draw.splitlines() if line.startswith("function RotateTileKindAndFrame("))
        (work / "DARSTELL.PAS").write_text("unit DARSTELL;{$F+}interface\ntype\n"
                                          + draw[record_start:record_end] + "\n" + normalize
                                          + "\nimplementation\n" + normalize + "begin RotateTileKindAndFrame:=0;end;\nend.\n")
        program = work / "PROBE.DPR"
        program.write_text("program PROBE;uses BMATCHU,MAP;begin\n"
                           "InspectViews(PalmAtlasDC,HouseAtlasDC,CanvasHandlesBeforeGround,GroundAtlasDC,CanvasHandlesBeforeMain,MainMapCanvasHandle,\n"
                           "  BuildingPositionsPtr,TileRenderDefinitionsPtr,SelectedConstructionKindWord);\n"
                           "ProbeForm.DrawBuildingPreview;\nend.\n")
        result = compile_ne(program, workdir=work / "compiler", timeout=TIMEOUT, extra_args=("-$S-",))
        image, original = decompile.Image(result.exe_path), decompile.Image(ORIGINAL)
        segment = image.segments[0]
        functions = decompile.discover(segment, [])
        targets = decompile.internal_call_address_targets(image)
        native_targets = decompile.internal_call_address_targets(original)
        sites = [site for (seg, site), target in targets.items() if seg == 0
                 and image.segments[target[0]].data[target[1]:target[1] + 7] == bytes.fromhex("5589e5c9ca2400")]
        self.assertEqual(len(sites), 1)
        caller = next(f for f in functions if f.offset <= sites[0] < f.offset + f.size)
        instructions = list(decompile.engine().disasm(segment.data[caller.offset:sites[0]], caller.offset))
        addresses = [i.operands[1].imm for i in instructions if i.mnemonic == "mov" and i.op_str.startswith("di, 0x")][-9:]
        self.assertEqual(len(addresses), 9)
        self.assertEqual([address - addresses[0] for address in addresses[:6]], [0, 2, 4, 14, 16, 34])
        self.assertLessEqual(32, addresses[5] - addresses[0])
        native = original.segments[3].data[0xB9A:0xE4D]
        calls = [i for i in decompile.engine().disasm(native, 0) if i.mnemonic == "lcall"]
        globals_ = [i for i in decompile.engine().disasm(native, 0) if i.disp in (0x54F6, 0x5FC0)]
        masked = {j for i in calls for j in range(i.address + 1, i.address + 5)}
        masked |= {j for i in globals_ for j in range(i.address + i.disp_offset, i.address + i.disp_offset + i.disp_size)}
        self.assertEqual(len(native), 691)
        self.assertEqual(len(calls), 10)
        self.assertEqual(len(masked), 80)
        matches = []
        for function in functions:
            if function.size != 691:
                continue
            actual = segment.data[function.offset:function.offset + 691]
            if all(a == b for j, (a, b) in enumerate(zip(actual, native)) if j not in masked):
                matches.append(function)
        self.assertEqual(len(matches), 1)
        entry = matches[0].offset
        for instruction in globals_:
            site = entry + instruction.address + instruction.disp_offset
            self.assertEqual(int.from_bytes(segment.data[site:site + 2], "little"),
                             addresses[6 if instruction.disp == 0x54F6 else 0])
        for call in calls[:4]:
            self.assertEqual(native_targets[(3, 0xB9A + call.address)], (6, 0xEE7))
            target = targets[(0, entry + call.address)]
            self.assertEqual(image.segments[target[0]].data[target[1]:target[1] + 50],
                             original.segments[6].data[0xEE7:0xF19])
        for candidate, seg, base in ((image, 0, entry), (original, 3, 0xB9A)):
            ne_offset, header = ne_loader.read_ne_header(candidate.data)
            modules = ne_loader.parse_imports(candidate.data, ne_offset, header)
            wanted = {base + call.address + 1: ("GDI", 34) for call in calls[4:]}
            imports = {}
            for segment_index, address_type, relocation_type, site, module, ordinal in decompile.relocation_records(candidate):
                if segment_index != seg or (address_type, relocation_type) != (3, 1):
                    continue
                seen = set()
                while site != 0xFFFF and site not in seen:
                    seen.add(site)
                    if site in wanted:
                        imports[site] = (modules[module - 1].module, ordinal)
                    site = int.from_bytes(candidate.segments[seg].data[site:site + 2], "little")
            self.assertEqual(imports, wanted)

        native_parent = original.segments[3].data[0xE4D:0x10A9]
        parent_calls = [i for i in decompile.engine().disasm(native_parent, 0) if i.mnemonic in ("lcall", "call")]
        parent_globals = [i for i in decompile.engine().disasm(native_parent, 0) if i.disp in (0x54F2, 0x54F6, 0x6058)]
        excluded = {j for i in parent_calls if i.mnemonic == "lcall" for j in range(i.address + 1, i.address + i.size)}
        excluded |= {j for i in parent_globals for j in range(i.address + i.disp_offset, i.address + i.disp_offset + i.disp_size)}
        self.assertEqual(len(native_parent), 604)
        self.assertEqual(len(parent_calls), 5)
        self.assertEqual(len(excluded), 36)
        parent_matches = []
        for function in functions:
            if function.size != 604:
                continue
            actual = segment.data[function.offset:function.offset + 604]
            if all(a == b for j, (a, b) in enumerate(zip(actual, native_parent)) if j not in excluded):
                parent_matches.append(function)
        self.assertEqual(len(parent_matches), 1)
        parent_entry = parent_matches[0].offset
        self.assertEqual(parent_entry, entry + 691)
        for instruction in parent_globals:
            site = parent_entry + instruction.address + instruction.disp_offset
            self.assertEqual(int.from_bytes(segment.data[site:site + 2], "little"),
                             addresses[{0x54F2: 7, 0x54F6: 6, 0x6058: 8}[instruction.disp]])
        self.assertEqual([native_targets[(3, 0xE4D + call.address)] for call in parent_calls[:4]],
                         [(6, 0x1418), (27, 0xE60), (28, 0x1F2E), (10, 0x997)])
        bootstrap = targets[(0, parent_entry + parent_calls[0].address)]
        self.assertEqual(image.segments[bootstrap[0]].data[bootstrap[1]:bootstrap[1] + 5], bytes.fromhex("5589e5c9cb"))
        normalize = targets[(0, parent_entry + parent_calls[3].address)]
        self.assertEqual(image.segments[normalize[0]].data[normalize[1]:normalize[1] + 4], bytes.fromhex("c8020000"))
        normalizer_body = next(f for f in decompile.discover(image.segments[normalize[0]], []) if f.offset == normalize[1])
        self.assertEqual(image.segments[normalize[0]].data[normalize[1] + normalizer_body.size - 3:normalize[1] + normalizer_body.size],
                         bytes.fromhex("ca0600"))
        handle = targets[(0, parent_entry + parent_calls[2].address)]
        native_handle = original.segments[28].data[0x1F2E:0x1F2E + 45]
        actual_handle = image.segments[handle[0]].data[handle[1]:handle[1] + 45]
        relative = {j for i in decompile.engine().disasm(native_handle, 0) if i.mnemonic == "lcall" and i.bytes[0] == 0x9A
                    for j in range(i.address + 1, i.address + 5)}
        self.assertEqual(len(relative), 4)
        self.assertTrue(all(a == b for j, (a, b) in enumerate(zip(actual_handle, native_handle)) if j not in relative))
        call = parent_calls[-1]
        actual_relative = int.from_bytes(segment.data[parent_entry + call.address + 1:parent_entry + call.address + 3], "little", signed=True)
        native_relative = int.from_bytes(native_parent[call.address + 1:call.address + 3], "little", signed=True)
        self.assertEqual(actual_relative, native_relative)
        self.assertEqual((parent_entry + call.address + 3 + actual_relative) & 0xFFFF, entry)
        self.assertEqual((0xE4D + call.address + 3 + native_relative) & 0xFFFF, 0xB9A)
