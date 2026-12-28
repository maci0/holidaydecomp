"""Check dynamic labels, including direct foreign formatter calls."""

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
class BaumenuDetailsTest(unittest.TestCase):
    def test_complete_labels_with_direct_formatter(self):
        source = (ROOT / "src/main/BAUMENU.PAS").read_text()
        form_start = source.index("  TBaumenue = class(TForm)")
        types = source[source.index("\ntype\n") + 1:form_start]
        start = source.index("procedure TBaumenue.DrawSelectedBuildingDetails;", source.index("\nimplementation\n"))
        body = source[start:source.index("\nend;", start) + 5]
        names = ("DrawBuildMenuControlText", "DrawBuildingPreviewBackground", "DrawBuildingPreview", "RestoreBuildRotationButton")
        helpers = [next(line.strip() for line in source.splitlines()
                        if line.strip().startswith(("procedure " + name + "(", "procedure " + name + ";"))) for name in names]
        form_end = source.index("    function HitTestBuildMenuControl(", form_start)
        form = (source[form_start:form_end]
                + "    procedure DrawSelectedBuildingDetails;\n    " + "\n    ".join(helpers) + "\n  end;\n")
        build_consts = source[source.index("\nconst\n") + 1:source.index("\ntype\n")]
        work = ROOT / ".scratch/baumenu-details-test"
        work.mkdir(parents=True, exist_ok=True)
        (work / "BMATCHU.PAS").write_text(
            "unit BMATCHU;{$F+}interface\nuses Forms,Graphics,ExtCtrls,Classes,SysUtils;\n"
            + build_consts + "\n" + types + form
            + "\nprocedure Inspect(var A,B,C,D,E,F);\nvar ProbeForm:TBaumenue;\nimplementation\nuses MAP,GFX;\n"
            "procedure Inspect(var A,B,C,D,E,F);begin end;\n"
            + "\n".join(h.replace("procedure ", "procedure TBaumenue.", 1) + "\nbegin end;" for h in helpers)
            + "\n" + body + "\nend.\n")
        maps = (ROOT / "src/main/MAP.PAS").read_text()
        uibase = (ROOT / "src/main/UIBASE.PAS").read_text()
        globals_ = [next(line for line in maps.splitlines() if line.startswith("  " + name + ":"))
                    for name in ("SelectedConstructionKindWord", "SelectedConstructionKindByte", "BuildingLongNamesPtr", "BuildingPricesPtr", "BuildingAttributesPtr", "BuildingCategoryNamesPtr")]
        name_types = re.search(r"(?ms)^  TBuildingNameRows =.*?^  PBuildingCategoryNameRows = \^TBuildingCategoryNameRows;", maps)
        self.assertIsNotNone(name_types)
        rule_and_price_types = re.search(r"(?ms)^  TPlacementBaseScore = packed record\n.*?^  PByteIndexedBuildingPrices = \^TByteIndexedBuildingPrices;", uibase)
        self.assertIsNotNone(rule_and_price_types)
        (work / "MAP.PAS").write_text("unit MAP;interface\ntype\n" + name_types[0] + "\n" + rule_and_price_types[0] +
                                      "\nvar\n" + "\n".join(globals_) + "\nimplementation\nend.\n")
        gfx = (ROOT / "src/main/GFX.PAS").read_text()
        self.assertIn("\nfunction FormatScaledInteger(Value: LongInt): string;\n", gfx)
        formatter = "function FormatScaledInteger(Value:LongInt):string;"
        (work / "GFX.PAS").write_text("unit GFX;{$F+}interface\nuses MAP;\nconst TextAlignLeft=0;TextAlignCenter=1;TextAlignRight=2;FontTitle=1;FontPrompt=7;FontBody=9;FontHighlight=10;FontAlert=11;\ntype\n  PPlacementTileRuleTable=MAP.PPlacementTileRuleTable;\n  PBuildingPriceTable=MAP.PBuildingPriceTable;\n" + formatter + "\nprocedure KeepFormat;\nimplementation\n"
                                      + formatter + "begin FormatScaledInteger:='';end;\n"
                                      "procedure KeepFormat;begin FormatScaledInteger($12345678);end;\nend.\n")
        program = work / "PROBE.DPR"
        program.write_text("program PROBE;uses BMATCHU,MAP,GFX;begin\n"
                           "Inspect(MAP.SelectedConstructionKindWord,MAP.SelectedConstructionKindByte,\n"
                           "  MAP.BuildingLongNamesPtr,MAP.BuildingPricesPtr,MAP.BuildingAttributesPtr,MAP.BuildingCategoryNamesPtr);\n"
                           "ProbeForm.DrawSelectedBuildingDetails;KeepFormat;end.\n")
        result = compile_ne(program, workdir=work / "compiler", timeout=TIMEOUT, extra_args=("-$S-",))
        image, original = decompile.Image(result.exe_path), decompile.Image(ORIGINAL)
        segment = image.segments[0]
        functions = decompile.discover(segment, [])
        targets = decompile.internal_call_address_targets(image)
        sites = [site for (seg, site), target in targets.items() if seg == 0
                 and image.segments[target[0]].data[target[1]:target[1] + 7] == bytes.fromhex("5589e5c9ca1800")]
        self.assertEqual(len(sites), 1)
        caller = next(f for f in functions if f.offset <= sites[0] < f.offset + f.size)
        ins = list(decompile.engine().disasm(segment.data[caller.offset:sites[0]], caller.offset))
        owners = [i.operands[1].imm for i in ins if i.mnemonic == "mov" and i.op_str.startswith("di, 0x")][-6:]
        self.assertEqual(len(owners), 6)
        self.assertEqual(owners[1] - owners[0], 0)
        candidates = []
        for f in functions:
            code = segment.data[f.offset:f.offset + f.size]
            instructions = list(decompile.engine().disasm(code, 0))
            if code[:4] == bytes.fromhex("c8000100") and f.size == 591:
                candidates.append((f, instructions))
        self.assertEqual(len(candidates), 1)
        function, actual_ins = candidates[0]
        self.assertEqual(function.size, 591)
        normalized = bytearray(b"".join(i.bytes for i in actual_ins))
        mapping = {i.address: i.address for i in actual_ins}
        native = original.segments[3].data[0x16C8:0x1917]
        instructions = list(decompile.engine().disasm(native, 0))
        calls = [i for i in instructions if i.mnemonic == "lcall"]
        references = [i for i in instructions if i.disp in (0x6058, 0x736A, 0x736E, 0x7372, 0x7362)]
        switch = next(i for i in instructions if i.mnemonic == "jmp" and "cs:" in i.op_str)
        excluded = {j for i in calls for j in range(i.address + 1, i.address + 5)}
        excluded |= {j for i in references + [switch] for j in range(i.address + i.disp_offset, i.address + i.disp_offset + i.disp_size)}
        self.assertEqual(len(calls), 15)
        self.assertEqual(len(excluded), 96)
        self.assertEqual([(j, a, b) for j, (a, b) in enumerate(zip(normalized, native)) if j not in excluded and a != b], [])
        expected = {0x6058: owners[0], 0x736A: owners[2], 0x736E: owners[3], 0x7372: owners[4], 0x7362: owners[5]}
        for i in references:
            site = i.address + i.disp_offset
            self.assertEqual(int.from_bytes(normalized[site:site + 2], "little"), expected[i.disp])
        table_site = switch.address + switch.disp_offset
        table = int.from_bytes(normalized[table_site:table_site + 2], "little")
        for mode in range(12):
            offset = 0xF7 if mode == 7 else 0x26
            self.assertEqual(int.from_bytes(original.segments[3].data[0x16B0 + 2 * mode:0x16B2 + 2 * mode], "little") - 0x16C8, offset)
            self.assertEqual(int.from_bytes(segment.data[table + 2 * mode:table + 2 * mode + 2], "little") - function.offset, offset)
        formatter_targets = {target for (owner, site), target in targets.items()
                             if owner == 0 and segment.data[site-6:site] == bytes.fromhex("683412687856")}
        self.assertEqual(len(formatter_targets), 1)
        formatter_target, = formatter_targets
        native_targets = decompile.internal_call_address_targets(original)
        bindings = {}
        for call in calls:
            native_target = native_targets[(3, 0x16C8 + call.address)]
            actual_target = targets[(0, function.offset + mapping[call.address])]
            if native_target == (6, 0x11A0):
                self.assertEqual(actual_target, formatter_target)
            bindings.setdefault(native_target, actual_target)
            self.assertEqual(bindings[native_target], actual_target)
        self.assertEqual(set(bindings), {(3, 0x1502), (6, 0x11A0), (32, 0x764),
                                         (3, 0x10A9), (3, 0xE4D), (3, 0x1374)})
        self.assertEqual(591 - len(excluded), 495)
        self.assertEqual(len(bindings), 6)
        self.assertEqual(len(set(bindings.values())), 6)
        allocation = list(decompile.engine().disasm(original.segments[6].data[0x2D80:0x2E48], 0x2D80))
        found = {}
        for n, i in enumerate(allocation):
            if i.mnemonic == "mov" and i.disp in (0x736A, 0x736E, 0x7372, 0x7362) and i.op_str.endswith(", ax"):
                found[i.disp] = allocation[n - 2].operands[0].imm
        self.assertEqual(found, {0x736A: 127 * 256, 0x736E: 127 * 16, 0x7372: 127 * 20, 0x7362: 8 * 256})
