"""Proposed native compiler checks for the English START text loader.

Run only after the loader/view patch is applied. The separate class test also
requires the coherent English START class/control integration.
"""
from pathlib import Path
from collections import Counter
import functools
import re
import shutil
import tempfile
import unittest

from rebrew.formats.ne_analysis import NeImage, internal_far_calls

ROOT = next(path for path in Path(__file__).resolve().parents if (path / "rebrew-project.toml").is_file())
REFERENCE = ROOT / "original/holiday_en.exe"
ALL_START_VMTS = tuple(sorted(set(re.findall(
    r"^\s*(\w+): UIBASE\.TControlVMT\d+ absolute", (ROOT / "src/main/START.INC").read_text(), re.M)))) \
    if (ROOT / "src/main/START.INC").is_file() else ()

RECEIVER_FIELDS = {'FullWidthText': 1867, 'CreditHeaderText': 2138, 'StartGameButtonText': 764, 'ColorRowLeftText': 6745, 'OpponentCountRowMiddleText': 3493, 'TerrainGeneratorModeText': 6474, 'ClosedPathModeToggleText': 8100, 'ScatteredModeToggleText': 8664, 'CentralModeToggleText': 8382, 'TerrainPresetRowLeftText': 4035, 'TerrainPresetRowCenterText': 4306, 'TerrainPresetRowRightText': 4577, 'TerrainPresetColumnLeftText': 4848, 'TerrainPresetColumnCenterText': 5119, 'TerrainPresetColumnRightText': 5390, 'RiverCountLeftText': 5661, 'RiverCountCenterText': 5932, 'RiverCountRightText': 6203, 'PlayerNameText': 7016, 'AuxiliaryButtonText': 14850, 'LoadGameButtonText': 1320, 'EconomyLevelCaptionText': 7287, 'EconomyLevelCenterText': 7558, 'EconomyLevelRightText': 7829, 'Scenario1ToggleText': 11457, 'Scenario2ToggleText': 11739, 'Scenario3ToggleText': 12021, 'Scenario4ToggleText': 12303, 'Scenario5ToggleText': 12585, 'Scenario6ToggleText': 12867, 'Scenario8ToggleText': 13149, 'Scenario9ToggleText': 13431, 'Scenario10ToggleText': 13713, 'Scenario11ToggleText': 13995, 'Scenario12ToggleText': 14277, 'Scenario13ToggleText': 14559}
DESTINATION_ORDER = [('receiver', 'FullWidthText'), ('receiver', 'CreditHeaderText'), ('receiver', 'StartGameButtonText'), ('receiver', 'ColorRowLeftText'), ('receiver', 'OpponentCountRowMiddleText'), ('receiver', 'TerrainGeneratorModeText'), ('receiver', 'ClosedPathModeToggleText'), ('receiver', 'ScatteredModeToggleText'), ('receiver', 'CentralModeToggleText'), ('receiver', 'TerrainPresetRowLeftText'), ('receiver', 'TerrainPresetRowCenterText'), ('receiver', 'TerrainPresetRowRightText'), ('receiver', 'TerrainPresetColumnLeftText'), ('receiver', 'TerrainPresetColumnCenterText'), ('receiver', 'TerrainPresetColumnRightText'), ('receiver', 'RiverCountLeftText'), ('receiver', 'RiverCountCenterText'), ('receiver', 'RiverCountRightText'), ('receiver', 'PlayerNameText'), ('receiver', 'AuxiliaryButtonText'), ('receiver', 'LoadGameButtonText'), ('data', 'StartNormalModeCaption'), ('receiver', 'EconomyLevelCaptionText'), ('receiver', 'EconomyLevelCenterText'), ('receiver', 'EconomyLevelRightText'), ('receiver', 'Scenario1ToggleText'), ('data', 'StartScenarioDescriptions[0]'), ('receiver', 'Scenario2ToggleText'), ('data', 'StartScenarioDescriptions[1]'), ('receiver', 'Scenario3ToggleText'), ('data', 'StartScenarioDescriptions[2]'), ('receiver', 'Scenario4ToggleText'), ('data', 'StartScenarioDescriptions[3]'), ('receiver', 'Scenario5ToggleText'), ('data', 'StartScenarioDescriptions[4]'), ('receiver', 'Scenario6ToggleText'), ('data', 'StartScenarioDescriptions[5]'), ('data', 'StartScenarioModeCaption'), ('receiver', 'Scenario8ToggleText'), ('data', 'StartScenarioDescriptions[6]'), ('receiver', 'Scenario9ToggleText'), ('data', 'StartScenarioDescriptions[7]'), ('receiver', 'Scenario10ToggleText'), ('data', 'StartScenarioDescriptions[8]'), ('receiver', 'Scenario11ToggleText'), ('data', 'StartScenarioDescriptions[9]'), ('receiver', 'Scenario12ToggleText'), ('data', 'StartScenarioDescriptions[10]'), ('receiver', 'Scenario13ToggleText'), ('data', 'StartScenarioDescriptions[11]')]


@functools.cache
def _fixture():
    import decompile
    from proj_lock import locked
    from rebrew.compiler.delphi16 import compile_ne
    from rebrew.config import load_config

    expressions = ["Ofs(MAP.TextDirectory)", "Ofs(MAP.StartNormalModeCaption)",
                   "Ofs(MAP.StartScenarioModeCaption)"]
    expressions += [f"Ofs(MAP.StartScenarioDescriptions[{index}])" for index in range(12)]
    expressions += ["SizeOf(MAP.StartNormalModeCaption)",
                    "SizeOf(MAP.StartScenarioModeCaption)", "SizeOf(MAP.StartScenarioDescriptions)"]
    expressions += ["Ofs(MAP.UpgradeDirectoryPath)"]
    control_expressions = [f"Ofs(START.StartScenario{index}ToggleVMT)" for index in (1,2,3,4,5,6,8,9,10,11,12,13)]
    control_expressions += ["Ofs(DATEN.ScenarioStateFlags)", "Ofs(MAP.StartFormPtr)", "Ofs(MAP.StartScenarioDescriptions)",
                            "Ofs(MAP.StartScenarioModeActive)", "Ofs(MAP.DisplayWidth)", "Ofs(MAP.DisplayHeight)",
                            "Ofs(MAP.BitmapDirectory)", "Ofs(MAP.UpgradeDirectoryPath)", "Ofs(MAP.StartNormalModeCaption)",
                            "Ofs(MAP.StartScenarioModeCaption)"]
    init_expressions = ["Ofs(DATEN.EconomyDifficulty)", "Ofs(DATEN.GeneratedRiverCount)", "Ofs(DATEN.TerrainPresetColumn)",
                        "Ofs(DATEN.TerrainPresetRow)", "Ofs(DATEN.ActorCountState)", "Ofs(DATEN.TerrainGeneratorMode)",
                        "Ofs(MAP.SharedButtonBitmaps[0])", "Ofs(MAP.SharedButtonBitmaps[1])", "Ofs(Application)",
                        "Ofs(DATEN.TileOwnerDisplayNames[1])"]
    init_captures = "\n".join(f" InitCaptured[{index}]:={expression};" for index, expression in enumerate(init_expressions))
    vmt_captures = "\n".join(f" VmtCaptured[{index}]:=Ofs(START.{name});" for index, name in enumerate(ALL_START_VMTS))
    control_captures = "\n".join(f" ControlCaptured[{index}]:={expression};"
                                   for index, expression in enumerate(control_expressions))
    captures = "\n".join(f" Captured[{index}]:={expression};" for index, expression in enumerate(expressions))
    (ROOT / ".scratch").mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=ROOT / ".scratch") as temporary:
        work = Path(temporary)
        with locked(ROOT, quiet=True):
            for source in (ROOT / "src/main").iterdir():
                if source.suffix.upper() in {".PAS", ".INC", ".RES"}:
                    shutil.copyfile(source, work / source.name)
        copied_names = tuple(sorted(set(re.findall(r"^\s*(\w+): UIBASE\.TControlVMT\d+ absolute",
                                                  (work / "START.INC").read_text(), re.M))))
        assert copied_names == ALL_START_VMTS, "START VMT declarations changed after test import"
        program = work / "STARTIO.DPR"
        program.write_text("program StartIO; {$F+}\nuses Forms,START,MAP,DATEN,UIBASE,Graphics,ExtCtrls,SysUtils;\n"
                           "type TStartControlParentProbe=object(UIBASE.TBitmapControl)\n"
                           " procedure CallBaseEnable(C:Pointer); procedure CallBaseDisable(C:Pointer;var Back:TBitmap);\n"
                           " procedure CallBaseRestoreBackground(C:Pointer;var Back:TBitmap); end;\n"
                           " TStartCallbackParentProbe=object(DATEN.TScenarioToggleCallbacks)\n"
                           " procedure CallAncestorDraw; procedure CallAncestorStateChange; end;\n"
                           f"var Captured:array[0..{len(expressions)-1}]of Word;\n"
                           " ControlCaptured:array[0..21]of Word; InitCaptured:array[0..9]of Word;\n"
                           f" VmtCaptured:array[0..{len(ALL_START_VMTS)-1}]of Word; WordValue:Word;\n"
                           " WindowBytes:array[0..$3C58]of Byte;\n"
                           " F:Text; S,Other:string; Toggle:UIBASE.TBitmapToggle absolute WindowBytes;\n"
                           " Parent:TStartControlParentProbe absolute WindowBytes;\n"
                           " CallbackParent:TStartCallbackParentProbe absolute WindowBytes;\n"
                           " LabelControl:UIBASE.TTextLabel absolute WindowBytes;\n"
                           " Extended:UIBASE.TExtendedBitmapToggle absolute WindowBytes;\n"
                           " Button:UIBASE.TBitmapButton absolute WindowBytes;\n"
                           " Slider:UIBASE.TBitmapSlider absolute WindowBytes;\n"
                           " InputControl:UIBASE.TTextInput absolute WindowBytes;\n"
                           " Bitmap:TBitmap; Image:TImage; FormRef:TForm;\n"
                           "procedure CaptureBindings;\nbegin\n" + captures + "\nend;\n"
                           "procedure CaptureControlBindings;\nbegin\n" + control_captures + "\nend;\n"
                           "procedure CaptureInitBindings;\nbegin\n" + init_captures + "\nend;\n"
                           "procedure CaptureAllStartVMTs;\nbegin\n" + vmt_captures + "\nend;\n" + """
procedure TStartControlParentProbe.CallBaseEnable(C:Pointer);
begin inherited Enable(C); end;
procedure TStartControlParentProbe.CallBaseDisable(C:Pointer;var Back:TBitmap);
begin inherited Disable(C,Back); end;
procedure TStartControlParentProbe.CallBaseRestoreBackground(C:Pointer;var Back:TBitmap);
begin inherited RestoreBackground(C,Back); end;
procedure TStartCallbackParentProbe.CallAncestorDraw;
begin inherited Draw(nil); end;
procedure TStartCallbackParentProbe.CallAncestorStateChange;
begin inherited OnStateChange; end;
procedure ProbeControlParents;
begin
 Parent.CallBaseEnable(nil); Parent.CallBaseDisable(nil,Bitmap);
 Parent.CallBaseRestoreBackground(nil,Bitmap);
end;
procedure ProbeCallbackParents;
begin CallbackParent.CallAncestorDraw; CallbackParent.CallAncestorStateChange; end;
procedure ProbeStartConstructors;
begin
 LabelControl.Initialize(S,0,9,0,0,1,1);
 Toggle.Initialize(nil,nil,S,0,9,0,0,1,1);
 Extended.Initialize(nil,nil,S,0,9,10,0,0,1,1);
 Button.Initialize(nil,nil,S,9,0,0,1,1);
 Slider.Initialize(nil,nil,nil,nil,nil,nil,0,0,1,1);
 InputControl.Initialize(50,S,9,10,0,0,1,1);
end;
procedure ProbeTextRead;
{$I-}
begin Assign(F,S+'x'); Reset(F); ReadLn(F,S); Close(F); end;
{$I+}
procedure ProbeStringCopy;
begin Other:=S; end;
procedure ProbeClearSelection;
begin Toggle.ClearSelection(nil); end;
procedure ProbeStartUIRuntime;
begin
 Bitmap:=TBitmap.Create; Bitmap.Free; Image.Canvas.Draw(0,0,Bitmap);
 FormRef.Top:=0; FormRef.Left:=0; FormRef.Width:=0; FormRef.Height:=0;
 Image.Refresh; FormRef.Show;
end;
procedure ProbeStartIntToStr;
begin Other:=IntToStr(WordValue); end;
procedure ProbeApplicationTerminate;
begin Application.Terminate; end;
begin
 Application.CreateForm(TStartform,MAP.StartFormPtr);
 CaptureBindings; CaptureControlBindings; CaptureInitBindings; CaptureAllStartVMTs;
 TStartform(@WindowBytes).LoadStartWindowText;
 TStartform(@WindowBytes).InitializeStartWindow;
 TStartform(@WindowBytes).ShowStartWindow;
 TStartform(@WindowBytes).ReleaseStartWindowBitmaps;
 ProbeTextRead; ProbeStringCopy; ProbeClearSelection; ProbeStartUIRuntime; ProbeStartIntToStr;
 ProbeApplicationTerminate; ProbeControlParents; ProbeCallbackParents; ProbeStartConstructors;
end.
""")
        assert max(map(len, program.read_text().splitlines())) <= 126
        config = load_config(root=ROOT, target="english")
        assert config.compiler_profile == "delphi-1.0" and "-DENGLISH" in config.cflags.split()
        result = compile_ne(program, workdir=work / "compiler", timeout=config.compile_timeout,
                            extra_args=[*config.cflags.split(), "-GS", "-GD"], map_file=True)
        image, mapping = decompile.Image(result.exe_path), result.map_path.read_text()
        start_source = (work / "START.PAS").read_text(encoding="latin1")
    symbols = {}
    for segment, offset, name in re.findall(
            r"^\s*([\dA-Fa-f]{4}):([\dA-Fa-f]{4})\s+(\S+)\s*$", mapping, re.M):
        symbols.setdefault(name, set()).add((int(segment, 16), int(offset, 16)))
    scopes = [(int(segment, 16), int(offset, 16), int(length, 16), unit.upper())
              for segment, offset, length, unit in re.findall(
                  r"^\s*([\dA-Fa-f]{4}):([\dA-Fa-f]{4})\s+([\dA-Fa-f]+)H\s+(\S+)\s+CODE\s*$", mapping, re.M)]
    section = re.split(r"Line numbers for START\(", mapping, flags=re.I)[1].split("Line numbers for")[0]
    points = [(int(line), int(segment, 16), int(offset, 16))
              for line, segment, offset in re.findall(r"(\d+) ([0-9A-F]{4}):([0-9A-F]{4})", section)]
    impl = start_source.index("\nimplementation")
    for method in ("TStartform.ShowStartWindow", "TStartform.LoadStartWindowText",
                   "TStartform.InitializeStartWindow", "TStartform.ReleaseStartWindowBitmaps"):
        declaration = start_source.index("procedure " + method + ";", impl)
        begin = start_source.index("\nbegin\n", declaration) + 1
        line = start_source[:begin].count("\n") + 1
        _, segment, offset = min(point for point in points if point[0] >= line)
        symbols[method] = {(segment, offset)}
        symbols["START." + method] = {(segment, offset)}
    uibase_source = (ROOT / "src/main/UIBASE.PAS").read_text(encoding="latin1")
    uibase_impl = uibase_source.index("\nimplementation")
    uibase_sec = re.split(r"Line numbers for UIBASE\(", mapping, flags=re.I)[1].split("Line numbers for")[0]
    uibase_pts = [(int(line), int(segment, 16), int(offset, 16))
                  for line, segment, offset in re.findall(r"(\d+) ([0-9A-F]{4}):([0-9A-F]{4})", uibase_sec)]
    for method in ("TBitmapSlider.HandleMouseDown", "TBitmapSlider.HandleMouseMove",
                   "TBitmapSlider.HandleMouseUp", "TBitmapToggle.SelectAtPoint",
                   "TTextInput.HandlePointer", "TTextInput.HandleKeyDown"):
        declaration = uibase_source.index("function " + method, uibase_impl)
        begin = uibase_source.index("\nbegin\n", declaration) + 1
        line = uibase_source[:begin].count("\n") + 1
        _, segment, offset = min(point for point in uibase_pts if point[0] >= line)
        symbols[method] = {(segment, offset)}
        symbols["UIBASE." + method] = {(segment, offset)}
    return image, symbols, scopes


@unittest.skipUnless(REFERENCE.is_file() and shutil.which("docker"), "local English reference and Docker required")
class EnglishStartLoaderTest(unittest.TestCase):
    def test_complete_loader_preserves_all_calls_destinations_and_receiver_fields(self):
        import decompile
        from capstone.x86 import X86_OP_IMM

        image, symbols, scopes = _fixture()
        reference = NeImage(REFERENCE)
        native_calls, actual_calls = internal_far_calls(reference), internal_far_calls(image.native)

        def unique(name):
            self.assertEqual(len(symbols.get(name, ())), 1, name)
            return next(iter(symbols[name]))

        def procedure(name):
            segment, entry = unique(name)
            function = next(item for item in decompile.discover(image.segments[segment - 1]) if item.offset == entry)
            return segment, entry, function

        def calls(name):
            segment, entry, function = procedure(name)
            return [target for (owner, site), target in sorted(actual_calls.items())
                    if owner == segment and entry <= site < entry + function.size]

        segment, _, capture = procedure("CaptureBindings")
        captured = [item.operands[-1].imm for item in decompile.procedure_body(image.segments[segment - 1], capture)
                    if item.mnemonic == "mov" and len(item.operands) == 2 and item.operands[-1].type == X86_OP_IMM]
        self.assertEqual(len(captured), 19)
        directory, normal, mode = captured[:3]
        directory_bindings = {0x5006: directory, 0x5404: captured[-1]}
        self.assertNotEqual(*directory_bindings.values())
        descriptions = captured[3:15]
        self.assertEqual(captured[15:18], [256, 256, 3072])
        self.assertEqual(descriptions, [descriptions[0] + index * 256 for index in range(12)])
        self.assertEqual((normal + 256, mode + 256), (mode, descriptions[0]))
        data_names = {0x68F2: "StartNormalModeCaption", 0x69F2: "StartScenarioModeCaption"}
        data_names.update({0x6AF2 + 256 * index: f"StartScenarioDescriptions[{index}]" for index in range(12)})
        data_bindings = dict(zip(data_names, [normal, mode, *descriptions], strict=True))
        actual_names = {data_bindings[address]: name for address, name in data_names.items()}
        self.assertEqual(len(actual_names), 14)
        providers = {}
        for name, offsets in (("ProbeTextRead", (0x15CD, 0x164C, 0x625, 0x6AC, 0xA31, 0x8EF, 0x70B)),
                              ("ProbeStringCopy", (0x15E7,))):
            targets = calls(name)
            self.assertEqual(len(targets), len(offsets), name)
            for offset, target in zip(offsets, targets, strict=True):
                self.assertEqual([unit for owner, first, length, unit in scopes
                                  if owner == target[0] and first <= target[1] < first + length], ["SYSTEM"])
                self.assertEqual(providers.setdefault((35, offset), target), target)
        segment, entry = unique("TStartform.LoadStartWindowText")
        self.assertEqual([unit for owner, first, length, unit in scopes
                          if owner == segment and first <= entry < first + length], ["START"])
        start, size = 0x2C38, 2520
        native = reference.seg_bytes(11)[start:start + size]
        actual = image.segments[segment - 1].data[entry:entry + size]
        before, after = [list(decompile.engine().disasm(raw, 0)) for raw in (native, actual)]
        self.assertEqual((len(before), len(after), sum(item.size for item in after)), (953, 953, size))
        self.assertEqual(actual[:4], bytes.fromhex("c8000300"))
        self.assertEqual(actual[-4:], bytes.fromhex("c9ca0400"))
        expected_sites = {site - start: target for (owner, site), target in native_calls.items()
                          if owner == 12 and start <= site < start + size}
        actual_sites = {site - entry: target for (owner, site), target in actual_calls.items()
                        if owner == segment and entry <= site < entry + size}
        self.assertEqual(actual_sites.keys(), expected_sites.keys())
        self.assertEqual(len(expected_sites), 164)
        self.assertEqual(Counter(target for target in expected_sites.values()),
                         Counter({(35, 0x15CD): 2, (35, 0x164C): 2, (35, 0x625): 2, (35, 0x6AC): 2,
                                  (35, 0xA31): 52, (35, 0x8EF): 52, (35, 0x15E7): 50, (35, 0x70B): 2}))
        excluded = set()
        global_destinations, literals, directory_uses = [], [], []
        for original, rebuilt in zip(before, after, strict=True):
            self.assertEqual((original.address, original.size), (rebuilt.address, rebuilt.size))
            at = original.address
            if original.mnemonic == "lcall":
                self.assertEqual(len(original.operands), 2)
                self.assertEqual(actual_sites[at], providers[expected_sites[at]])
                excluded.update(range(at + 1, at + 5))
            if original.mnemonic == "mov" and original.op_str.startswith("di, 0x"):
                value = original.operands[-1].imm
                rebuilt_value = rebuilt.operands[-1].imm
                if value in directory_bindings:
                    self.assertEqual(rebuilt_value, directory_bindings[value])
                    directory_uses.append(value)
                elif value in data_bindings:
                    self.assertEqual(rebuilt_value, data_bindings[value])
                    global_destinations.append(data_names[value])
                else:
                    raw = reference.seg_bytes(11)
                    literal = raw[value:value + 1 + raw[value]]
                    self.assertIn(literal, (b"\x09Start.txt", b"\x0cszenario.txt"))
                    self.assertEqual(image.segments[segment - 1].data[rebuilt_value:rebuilt_value + len(literal)], literal)
                    literals.append(literal)
                excluded.update(range(at + original.imm_offset, at + original.imm_offset + 2))
        self.assertEqual(directory_uses, [0x5006, 0x5404])
        self.assertEqual(literals, [b"\x09Start.txt", b"\x0cszenario.txt"])
        self.assertEqual(global_destinations, [name for kind, name in DESTINATION_ORDER if kind == "data"])
        self.assertEqual(len(excluded), 692)
        # No receiver field, stack slot, capacity, branch or scalar is masked.
        self.assertEqual(bytes(value for offset, value in enumerate(native) if offset not in excluded),
                         bytes(value for offset, value in enumerate(actual) if offset not in excluded))
        by_offset = {offset: name for name, offset in RECEIVER_FIELDS.items()}
        for instructions, targets, names in ((before, expected_sites, data_names), (after, actual_sites, actual_names)):
            observed = []
            copy_target = (35, 0x15E7) if instructions is before else providers[35, 0x15E7]
            for index, item in enumerate(instructions):
                if targets.get(item.address) != copy_target:
                    continue
                recent = instructions[index - 8:index]
                receivers = [value.operands[-1].imm for value in recent
                             if value.mnemonic == "add" and value.op_str.startswith("di,")]
                if receivers:
                    observed.append(("receiver", by_offset[receivers[-1]]))
                else:
                    destinations = [value.operands[-1].imm for value in recent
                                    if value.mnemonic == "mov" and value.op_str.startswith("di,")]
                    self.assertEqual(len(destinations), 1)
                    observed.append(("data", names[destinations[0]]))
            self.assertEqual(observed, DESTINATION_ORDER)
        # Runtime providers have source-operation and unit provenance here.
        # Their bodies, production unit grouping and a whole English EXE verdict
        # are outside this comparison.

    def test_coherent_class_allocation_is_a_separate_integration_gate(self):
        import decompile
        from native_test_data import form_layout

        expected = form_layout(decompile.Image(REFERENCE), "TStartform")
        self.assertEqual(expected, (0x3C59, {"Bild": 0x17C}))
        image, _, _ = _fixture()
        self.assertEqual(form_layout(image, "TStartform"), expected)
        self.assertLess(0x3B02, expected[0])


if __name__ == "__main__":
    unittest.main()
