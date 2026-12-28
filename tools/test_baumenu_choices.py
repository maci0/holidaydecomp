"""Verify build-menu choice updates and their existing logical mode-map owner."""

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
class BaumenuChoicesTest(unittest.TestCase):
    def test_complete_insert_and_mode_map(self):
        source = flat_data_references((ROOT / "src/main/BAUMENU.PAS").read_text())
        form_start = source.index("  TBaumenue = class(TForm)")
        types = source[source.index("\ntype\n") + 1:form_start]
        declaration = next(line.strip() for line in source.splitlines() if line.strip().startswith("procedure AddBuildMenuChoice("))
        start = source.index("procedure TBaumenue.AddBuildMenuChoice(", source.index("\nimplementation\n"))
        body = source[start:source.index("\nend;", start) + 5]
        remove_decl = next(line.strip() for line in source.splitlines() if line.strip().startswith("procedure RemoveBuildMenuChoice("))
        start = source.index("procedure TBaumenue.RemoveBuildMenuChoice(", source.index("\nimplementation\n"))
        remove = source[start:source.index("\nend;", start) + 5]
        form_end = source.index("    function HitTestBuildMenuControl(", form_start)
        form = source[form_start:form_end] + "    " + declaration + "\n    " + remove_decl + "\n  end;\n"
        work = ROOT / ".scratch/baumenu-choices-test"
        work.mkdir(parents=True, exist_ok=True)
        (work / "BMATCHU.PAS").write_text("unit BMATCHU;{$F+}interface\nuses Forms,Graphics,ExtCtrls,Classes;\n" + types + form
                                          + "\nprocedure Inspect(var A,B,C,D);\nvar ProbeForm:TBaumenue;\n"
                                          "implementation\nuses MAP,DataVal,GFX;\nprocedure Inspect(var A,B,C,D);begin end;\n"
                                          + body + "\n" + remove + "\nend.\n")
        daten = (ROOT / "src/data/DATEN.INC").read_text()
        constant = re.search(r"^  ClassToBuildMenuMode:.*?\);", daten, re.M | re.S)[0]
        (work / "DATAVAL.PAS").write_text("unit DataVal;interface\nconst\n" + constant + "\nimplementation\nend.\n")
        maps = (ROOT / "src/main/MAP.PAS").read_text()
        globals_ = [next(line for line in maps.splitlines() if line.startswith("  " + name + ":"))
                    for name in ("BuildingAttributesPtr", "TileRenderDefinitionsPtr")]
        uibase = (ROOT / "src/main/UIBASE.PAS").read_text()
        rules = uibase[uibase.index("  TMultiTileFootprintView = "):uibase.index("  TBuildingPriceView = ")]
        (work / "MAP.PAS").write_text("unit MAP;interface\ntype\n" + rules + "var\n" + "\n".join(globals_) + "\nimplementation\nend.\n")
        (work / "GFX.PAS").write_text("unit GFX;interface\nuses MAP;\ntype\n"
                                      "  PFootprintViews = MAP.PFootprintViews;\n"
                                      "  PPlacementTileRuleTable = MAP.PPlacementTileRuleTable;\n"
                                      "implementation\nend.\n")
        program = work / "PROBE.DPR"
        program.write_text("program PROBE;uses BMATCHU,MAP,DataVal;begin\n"
                           "Inspect(DataVal.ClassToBuildMenuMode,MAP.BuildingAttributesPtr,\n  MAP.TileRenderDefinitionsPtr,DataVal.ClassToBuildMenuMode[11]);\n"
                           "ProbeForm.AddBuildMenuChoice(1);ProbeForm.RemoveBuildMenuChoice(1);end.\n")
        result = compile_ne(program, workdir=work / "compiler", timeout=TIMEOUT, extra_args=("-$S-",))
        image, original = decompile.Image(result.exe_path), decompile.Image(ORIGINAL)
        segment = image.segments[0]
        functions = decompile.discover(segment, [])
        targets = decompile.internal_call_address_targets(image)
        sites = [site for (seg, site), target in targets.items() if seg == 0
                 and image.segments[target[0]].data[target[1]:target[1] + 7] == bytes.fromhex("5589e5c9ca1000")]
        self.assertEqual(len(sites), 1)
        caller = next(f for f in functions if f.offset <= sites[0] < f.offset + f.size)
        ins = list(decompile.engine().disasm(segment.data[caller.offset:sites[0]], caller.offset))
        owners = [i.operands[1].imm for i in ins if i.mnemonic == "mov" and i.op_str.startswith("di, 0x")][-4:]
        self.assertEqual(len(owners), 4)
        self.assertEqual(owners[3] - owners[0], 22)
        native = original.segments[3].data[0x23F8:0x26B9]
        references = [i for i in decompile.engine().disasm(native, 0) if i.disp in (0x7372, 0xEA, 0x54F2)]
        excluded = {j for i in references for j in range(i.address + i.disp_offset, i.address + i.disp_offset + i.disp_size)}
        self.assertEqual(len(excluded), 10)
        matches = []
        for f in functions:
            if f.size == 705:
                actual = segment.data[f.offset:f.offset + 705]
                if all(a == b for j, (a, b) in enumerate(zip(actual, native)) if j not in excluded):
                    matches.append(actual)
        self.assertEqual(len(matches), 1)
        expected = {0x7372: owners[1], 0xEA: owners[0], 0x54F2: owners[2]}
        for i in references:
            site = i.address + i.disp_offset
            self.assertEqual(int.from_bytes(matches[0][site:site + 2], "little"), expected[i.disp])
        self.assertEqual(image.segments[-1].data[owners[0]:owners[0] + 24], original.segments[34].data[0xEA:0x102])
        allocation = list(decompile.engine().disasm(original.segments[6].data[0x2D80:0x2E48], 0x2D80))
        found = {}
        for n, i in enumerate(allocation):
            if i.mnemonic == "mov" and i.disp in (0x54F2, 0x7372) and i.op_str.endswith(", ax"):
                found[i.disp] = allocation[n - 2].operands[0].imm
        self.assertEqual(found, {0x54F2: 127 * 16, 0x7372: 127 * 20})

        native = original.segments[3].data[0x26B9:0x29F7]
        references = [i for i in decompile.engine().disasm(native, 0) if i.disp in (0x7372, 0xEA)]
        excluded = {j for i in references for j in range(i.address + i.disp_offset, i.address + i.disp_offset + i.disp_size)}
        self.assertEqual(len(excluded), 4)
        matches = []
        for f in functions:
            if f.size == 830:
                actual = segment.data[f.offset:f.offset + 830]
                if all(a == b for j, (a, b) in enumerate(zip(actual, native)) if j not in excluded):
                    matches.append(actual)
        self.assertEqual(len(matches), 1)
        for i in references:
            site = i.address + i.disp_offset
            self.assertEqual(int.from_bytes(matches[0][site:site + 2], "little"), expected[i.disp])
        self.assertTrue(remove_decl.endswith("(BuildingKind: Byte);"))
        callers = (ROOT / "src/main/BACKGROU.PAS").read_text()
        start = callers.index("procedure RemoveScenarioBuildingChoices;")
        callers = callers[start:callers.index("\nend;", start) + 5]
        map_consts = dict(re.findall(r"^\s+(\w+)\s*=\s*(\d+);", (ROOT / "src/main/MAP.PAS").read_text(), re.M))
        self.assertEqual(
            [map_consts.get(arg.removeprefix("MAP."), arg)
             for arg in re.findall(r"BuildMenuForm\.RemoveBuildMenuChoice\(([^)]+)\);", callers)],
            ["111", "113", "121", "126", "37", "60", "30", "29", "125", "35", "108", "110"],
        )
        self.assertNotIn("RemoveBuildMenuChoice(", (ROOT / "src/main/DUMMY.PAS").read_text())
