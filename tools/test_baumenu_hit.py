"""Check complete build-menu helpers and their native field, heap and call bindings."""

import re
import shutil
import tomllib
import unittest
from pathlib import Path

import decompile
from native_test_data import flat_data_references, flat_data_source
import gen_data
from rebrew.compiler.delphi16 import compile_ne
from rebrew.formats import ne_loader

ROOT = Path(__file__).resolve().parent.parent
ORIGINAL = ROOT / "original/holiday.exe"
COMPILER_TIMEOUT = tomllib.loads((ROOT / "rebrew-project.toml").read_text())["compiler"]["timeout"]


@unittest.skipUnless(ORIGINAL.is_file() and shutil.which("docker"), "native image and Docker required")
class BaumenuHitTest(unittest.TestCase):
    def test_complete_hit_gate_and_table_extent(self):
        source = flat_data_references((ROOT / "src/main/BAUMENU.PAS").read_text())
        midi_source = flat_data_references((ROOT / "src/main/MIDIPLAY.PAS").read_text())
        curs_source = flat_data_references((ROOT / "src/main/MAPCURS.PAS").read_text())
        start = source.index("  TBaumenue = class(TForm)")
        types = source[source.index("\ntype\n") + 1:start]
        impl = source.index("\nimplementation\n")
        midi_impl = midi_source.index("\nimplementation\n")
        curs_impl = curs_source.index("\nimplementation\n")
        start = source.index("function TBaumenue.HitTestBuildMenuControl(", impl)
        body = source[start:source.index("\nend;", start) + 5]
        start = curs_source.index("procedure ClearMouseHistoryHold;", curs_impl)
        reset = curs_source[start:curs_source.index("\nend;", start) + 5]
        start = midi_source.index("procedure ResetMidiPlaylist;", midi_impl)
        state_reset = midi_source[start:midi_source.index("\nend;", start) + 5]
        start = source.index("procedure TBaumenue.SelectBuildChoiceAtListY", impl)
        selection = source[start:source.index("\nend;", start) + 5]
        start = source.index("procedure TBaumenue.ReleaseBuildMenuTables", impl)
        release = source[start:source.index("\nend;", start) + 5]
        start = midi_source.index("procedure SetMidiOutputVolume", midi_impl)
        volume = midi_source[start:midi_source.index("\nend;", start) + 5]
        start = source.index("procedure TBaumenue.BaumenuebildMouseMove", impl)
        drag = source[start:source.index("\nend;", start) + 5]
        click_methods = []
        for name in ("BaumenuebildMouseDown", "BaumenuebildMouseUp", "CollapseBuildMenu"):
            start = source.index("procedure TBaumenue." + name, impl)
            click_methods.append(source[start:source.index("\nend;", start) + 5])
        start = source.index("procedure TBaumenue.FormDestroy", impl)
        destroy = source[start:source.index("\nend;", start) + 5]
        start = source.index("procedure TBaumenue.RestoreBuildMenuRect", impl)
        rectangle = source[start:source.index("\nend;", start) + 5]
        mode_rect_bodies = []
        for name in ("RestoreBuildMenuControlBitmap", "DrawBuildingPreviewBackground", "DrawBuildMenuModeLabels", "RefreshBuildMenuForActiveTool", "ShowBuildMenuForActiveTool", "InitializeBuildMenu", "DrawBuildMenuControlText", "DrawBuildChoiceRow", "DrawPressedBuildMenuCloseButton", "RestoreBuildRotationButton", "DrawPressedBuildRotationButton", "DrawPressedBuildScrollUpButton", "DrawPressedBuildScrollDownButton", "DrawPressedBuildMenuKeepToolButton", "DrawPressedBuildMenuCancelButton", "ReleaseBuildRotationButton", "RestoreBuildMenuCloseButton", "RestoreBuildScrollUpButton", "RestoreBuildScrollDownButton", "DrawBuildMenuChoiceList"):
            start = source.index("procedure TBaumenue." + name, impl)
            mode_rect_bodies.append(source[start:source.index("\nend;", start) + 5])
        cursor_file_bodies = []
        cursor_file_decls = []
        for name in ("WriteCursorState", "ReadCursorState"):
            cursor_file_decls.append(next(line for line in curs_source.splitlines() if line.startswith("procedure " + name + "(")))
            start = curs_source.index("procedure " + name, curs_impl)
            cursor_file_bodies.append(curs_source[start:curs_source.index("\nend;", start) + 5])
        menu_file_bodies = []
        for name in ("WriteBuildMenuState", "ReadBuildMenuState"):
            start = source.index("procedure TBaumenue." + name, impl)
            menu_file_bodies.append(source[start:source.index("\nend;", start) + 5])
        music_bodies = []
        for name in ("CloseMidiPlayer", "StopMusicPlayback"):
            start = midi_source.index("procedure " + name + ";", midi_impl)
            music_bodies.append(midi_source[start:midi_source.index("\nend;", start) + 5])
        text_forwards = []
        for name in ("RestoreBuildMenuKeepToolButton", "RestoreBuildMenuCancelButton"):
            start = source.index("procedure TBaumenue." + name, impl)
            text_forwards.append(source[start:source.index("\nend;", start) + 5])
        start = source.index("procedure TBaumenue.DrawBuildMenuButtonLabel", impl)
        text_draw = source[start:source.index("\nend;", start) + 5]
        start = source.index("procedure TBaumenue.RefreshSelectedBuildingPreview", impl)
        refresh = source[start:source.index("\nend;", start) + 5]
        cursors = []
        for name in ("ReadCursorMapCell", "ReadCursorMapCellAbovePointer"):
            start = curs_source.index("procedure " + name, curs_impl)
            cursors.append(curs_source[start:curs_source.index("\nend;", start) + 5])
        near_decl = next(line for line in curs_source.splitlines() if line.startswith("procedure ScreenPointToMapCell("))
        form_start = source.index("  TBaumenue = class(TForm)")
        form_end = source.index("\n  published\n", form_start)
        # Expose all fields publicly in the probe so PROBE.DPR can inspect and populate them.
        form = source[form_start:form_end].replace("\n  private\n", "\n  public\n")
        form = "\n".join(line for line in form.splitlines()
                         if not any(skip in line for skip in (
                             "ResetBuildMode14Scroll", "RotateSelectedBuildingChoice",
                             "AddBuildMenuChoice", "RemoveBuildMenuChoice", "DrawBuildingPreview;",
                             "{$IFDEF", "{$ENDIF}")))
        declarations = [next(line.strip() for line in source.splitlines() if line.strip().startswith("procedure " + name + "("))
                        for name in ("BaumenuebildMouseMove", "FormDestroy", "BaumenuebildMouseDown", "BaumenuebildMouseUp")]
        form += "\n    " + "\n    ".join(declarations) + "\n  end;\n"
        graphics = (ROOT / "src/main/GFX.PAS").read_text()
        start = graphics.index("function PointWithinBounds(", graphics.index("\nimplementation\n"))
        predicate = graphics[start:graphics.index("\nend;", start) + 5]
        draw_decl = re.search(r"(?m)^procedure DrawBitmapText\([^)]*\);", graphics)[0]
        math = []
        for name in ("MaxInt32", "MinInt32"):
            start = graphics.index("function " + name + "(", graphics.index("\nimplementation\n"))
            math.append(graphics[start:graphics.index("\nend;", start) + 5])
        build_consts = source[source.index("\nconst\n") + 1:source.index("\ntype\n")]
        work = ROOT / ".scratch/baumenu-hit-test"
        work.mkdir(parents=True, exist_ok=True)
        (work / "BMATCHU.PAS").write_text(
            "unit BMATCHU;\n{$F+}\ninterface\nuses Forms,Graphics,ExtCtrls,Classes,Controls;\n"
            + build_consts + "\n" + types + form
            + "\nprocedure ClearMouseHistoryHold;\nprocedure ResetMidiPlaylist;\nprocedure StopMusicPlayback;\nprocedure CloseMidiPlayer;\n"
            + volume.splitlines()[0] + "\n" + "\n".join(cursor_file_decls)
            + "\n" + "\n".join(cursor.splitlines()[0] for cursor in cursors)
            + "\nprocedure InspectLayout(var A,B,C);\nprocedure InspectBitmapStorage(var A,B,C,D,E,F);\nprocedure InspectBank(var A,B);\nprocedure InspectControl(var A,B,C,D,E,F,G);\nprocedure InspectForms(var A,B,C,D);\nprocedure InspectListOwners(var A,B,C,D,E,F,G,H,I,J);\n"
            + "var ProbeForm:TBaumenue;\n"
            + "implementation\nuses GFX,MAP,DataVal,WinProcs,WinTypes,BACKGROU,MMSystem,SOUND,WAVEFX,DATEN,MODEBAR;\n"
            + "const ChoiceRowHeight=15; InitialSavedMusicPosition=12345;\n"
            + "var BackgroundForm: BACKGROU.THintergrund absolute MAP.BackgroundFormPtr;\n"
            + "procedure TBaumenue.DrawSelectedBuildingDetails;begin end;\n"
            + "procedure TBaumenue.LoadBuildMenuCaptionsAndBounds;begin end;\n"
            + "procedure InspectLayout(var A,B,C);begin end;\n"
            + "procedure InspectBitmapStorage(var A,B,C,D,E,F);begin end;\n"
            + "procedure InspectBank(var A,B);begin end;\nprocedure InspectControl(var A,B,C,D,E,F,G);begin end;\nprocedure InspectForms(var A,B,C,D);begin end;\nprocedure InspectListOwners(var A,B,C,D,E,F,G,H,I,J);begin end;\n"
            + "{$F-}\n" + near_decl + "begin end;\n{$F+}\n"
            + body + "\n" + reset + "\n" + state_reset + "\n" + refresh + "\n"
            + "\n".join(music_bodies + text_forwards + cursors + cursor_file_bodies + menu_file_bodies + mode_rect_bodies + click_methods + [text_draw, selection, drag, release, destroy, volume, rectangle]) + "\nend.\n")
        map_source = (ROOT / "src/main/MAP.PAS").read_text()
        declarations = [next(line for line in map_source.splitlines() if line.startswith("  " + name + ":"))
                        for name in ("HoldMouseHistory", "ActiveMapToolMode", "SelectedConstructionKindWord", "PointerInput", "BackgroundFormPtr",
                                     "WindowDragCursor", "WindowDragOffset", "DisplayWidth", "DisplayHeight", "MidiVolumePercent", "BuildingAttributesPtr", "SharedTextPointers", "MainMenuItemWord", "MainMenuItemIndex", "BuildMenuFormPtr", "MainScreenFormPtr", "BuildingShortNamesPtr")]
        start = map_source.index("  HighscoreFormPtr:")
        end = map_source.index("\n", map_source.index("  FinanceMenuFormPtr:", start))
        declarations.append(map_source[start:end])
        start = map_source.index("  MapDirectory:")
        end = map_source.index("\n", map_source.index("  GraphicResources:", start))
        declarations.append(map_source[start:end])
        graphic_type = "  PGraphicPositionTable = Pointer;\n  PGroundPositionTable = Pointer;\n" + re.search(r"(?ms)^  TGraphicResourceStateView = packed record.*?^  end;", map_source)[0]
        state_start = map_source.index("  TPointerInputState = packed record")
        state_end = map_source.index("\n  end;", state_start) + len("\n  end;")
        state = graphic_type + "\n" + map_source[state_start:state_end]
        text_start = map_source.index("  PShortString = ^string;")
        text_end = map_source.index("\n  end;", map_source.index("  TSharedTextPointerView = packed record")) + len("\n  end;")
        state += "\n" + map_source[text_start:text_end]
        name_types = re.search(r"(?ms)^  TBuildingNameRows =.*?^  PBuildingNameRows = \^TBuildingNameRows;", map_source)
        self.assertIsNotNone(name_types)
        state += "\n" + name_types[0]
        sound_consts = "\n".join(line for line in map_source.splitlines()
                                 if re.match(r"  (?:Sound\w+|StereoVolumeHighWordScale|VolumePercentToWordScale|LastMidiTrack|ModeButton\w+|MapTool\w+|SharedBitmap(?:Close|Button|List|Scroll)\w*|Locale\w+|CommonMenuCaptionCount|CommonCaption\w+) = ", line))
        uibase_source = (ROOT / "src/main/UIBASE.PAS").read_text()
        rule_types = re.search(r"(?ms)^  TPlacementBaseScore = packed record\n.*?^  PByteIndexedPlacementRules = \^TByteIndexedPlacementRules;", uibase_source)
        self.assertIsNotNone(rule_types)
        (work / "MAP.PAS").write_text("unit MAP;interface\nuses WinTypes,Graphics,Forms;\nconst\n" + sound_consts
                                      + "\ntype PByteValue=^Byte;PHighScoreTable=Pointer;PLegacyHighScoreTable=Pointer;\n"
                                      + "  PScoreCaptionRows=Pointer;PAdditionalHighScoreCaptions=Pointer;\n"
                                      + rule_types[0] + "\n"
                                      + state + "\nvar\n" + "\n".join(declarations)
                                      + "\nimplementation\nend.\n")
        data = flat_data_source()
        music_type = re.search(r"TMusicOptionsState = packed record.*?end;",
                               (ROOT / "src/main/DATEN.PAS").read_text(), re.S)[0]
        music_view = re.search(r"^  MusicOptionsView: [^\n]*;", data, re.M)[0].replace(
            "DATEN.TMusicOptionsState", "TMusicOptionsState")
        data_names = ("MusicOptionBytes",)
        # Split into _Lxxxx pieces. The full name aliases the first via var.
        constants = [p for name in data_names for p in re.findall(r"^  " + name + r"(?:_L[0-9A-F]{4})?: [^=\n]*= \(.*?\);", data, re.M | re.S)]
        aliases = [a for name in data_names for a in re.findall(r"^  " + name + r": [^\n]* absolute " + name + "_L0000;", data, re.M)]
        # This isolated probe reads byte views only; it never uses the VMT slots.
        logical = decompile.Image(ORIGINAL).data_segment()
        for name, start, size in (("BuildMenuCycleLeadSpacer", 0x1400, 202),
                                  ("BuildMenuCycleStorage", 0x14CA, 28),
                                  ("BuildMenuCycleTailSpacer", 0x14E6, 282)):
            constants.append(gen_data._decl(name, logical.at(start, size)))
        cycle_type = re.search(r"TBuildMenuCycleKeys = packed record.*?end;",
                               (ROOT / "src/data/UIBASE.INC").read_text(), re.S).group(0)
        aliases.extend(("  BuildMenuDataSpan:array[0..511]of Byte absolute BuildMenuCycleLeadSpacer;",
                        "  BuildMenuCycleKeys:TBuildMenuCycleKeys absolute BuildMenuCycleStorage;"))
        (work / "DATAVAL.PAS").write_text("unit DataVal;interface\ntype\n" + cycle_type + "\n" + music_type
                                          + "\nconst\n" + "\n".join(constants)
                                          + "\nvar\n" + "\n".join([*aliases, music_view])
                                          + "\nimplementation\nend.\n")
        background = (ROOT / "src/main/BACKGROU.PAS").read_text()
        start = background.index("  THintergrund = class(TForm)")
        form = background[start:background.index("\n  public", start)] + "\n  end;\n"
        (work / "BACKGROU.PAS").write_text("unit BACKGROU;interface\nuses Forms,ExtCtrls,MPlayer;\ntype\n"
                                          + form + "implementation\nend.\n")
        (work / "GFX.PAS").write_text(
            "unit GFX;\n{$F+}\ninterface\nuses ExtCtrls,MAP;\nconst TextAlignLeft=0;TextAlignCenter=1;TextAlignRight=2;FontTitle=1;FontPrompt=7;FontBody=9;FontHighlight=10;FontAlert=11;\ntype\n  PPlacementTileRuleTable=MAP.PPlacementTileRuleTable;\n" + predicate.splitlines()[0] + "\n" + draw_decl
            + "\n" + "\n".join(body.splitlines()[0] for body in math)
            + "\nimplementation\n" + predicate + "\n" + draw_decl + "begin end;\n"
            + "\n".join(math) + "\nend.\n")
        wavefx = (ROOT / "src/main/WAVEFX.PAS").read_text()
        sound_decl = next(line for line in wavefx.splitlines() if line.startswith("procedure PlaySoundEffect("))
        (work / "SOUND.PAS").write_text("unit SOUND;{$F+}interface\nconst StereoVolumeHighWordScale=$10000; VolumePercentToWordScale=655;\nimplementation\nend.\n")
        (work / "WAVEFX.PAS").write_text("unit WAVEFX;{$F+}interface\n" + sound_decl
                                        + "\nimplementation\n" + sound_decl + "begin end;end.\n")
        modes = (ROOT / "src/main/MODEBAR.PAS").read_text()
        mode_decl = next(line for line in modes.splitlines() if line.startswith("procedure DeactivateModeAndSelectDefault("))
        (work / "MODEBAR.PAS").write_text("unit MODEBAR;{$F+}interface\n" + mode_decl
                                          + "\nimplementation\n" + mode_decl + "begin end;end.\n")
        (work / "DATEN.PAS").write_text("unit DATEN;{$F+}interface\nimplementation\nend.\n")
        program = work / "PROBE.DPR"
        program.write_text("program PROBE;uses BMATCHU,MAP,Controls,DataVal;var P:Pointer;F:file;begin\n"
                           "InspectLayout(MAP.SelectedHighScoreCategory,MAP.HighScoreCaptionsPtr,MAP.FinanceMenuFormPtr);\n"
                           "InspectBitmapStorage(MAP.MapDirectory,MAP.SharedButtonBitmaps[0],\n"
                           "  MAP.SharedButtonBitmaps[1],MAP.GraphicResources,MAP.SharedTextPointers,MAP.SharedTextPointers.CurrencyTextPtr);\n"
                           "InspectListOwners(DataVal.BuildMenuDataSpan,DataVal.BuildMenuDataSpan[$CA],DataVal.BuildMenuDataSpan[$CC],\nMAP.BuildingShortNamesPtr,MAP.SharedTextPointers,MAP.SharedTextPointers.CurrencyTextPtr,\nMAP.MainMenuItemWord,MAP.ActiveMapToolMode,\nMAP.BuildMenuFormPtr,MAP.MainScreenFormPtr);\n"
                           "InspectBank(MAP.BuildingAttributesPtr,MAP.SelectedConstructionKindWord);\nInspectForms(MAP.BuildMenuFormPtr,MAP.MainScreenFormPtr,MAP.WindowDragOffset,MAP.WindowDragCursor);\nInspectControl(MAP.MainMenuItemWord,MAP.MainMenuItemIndex,MAP.ActiveMapToolMode,MAP.HoldMouseHistory,\n"
                           "  MAP.SelectedConstructionKindWord,MAP.DisplayWidth,MAP.DisplayHeight);\n"
                           "GetMem(P,SizeOf(TBuildMenuHitTable));\nProbeForm.ControlBounds:=P;\nProbeForm.LayoutIndex:=2;\n"
                           "ProbeForm.HitTestBuildMenuControl(0,0,1);\nFreeMem(P,SizeOf(TBuildMenuHitTable));\n"
                           "GetMem(P,SizeOf(TBuildMenuStrings));\nProbeForm.ControlCaptions:=P;\nProbeForm.RestoreBuildMenuKeepToolButton;\n"
                           "ProbeForm.RestoreBuildMenuCancelButton;\n"
                           "FreeMem(P,SizeOf(TBuildMenuStrings));\n"
                           "GetMem(P,SizeOf(TBuildMenuModeWords));\nProbeForm.FirstVisibleChoice:=P;\nProbeForm.BuildMode:=9;\n"
                           "ProbeForm.SelectBuildChoiceAtListY(0);\nFreeMem(P,SizeOf(TBuildMenuModeWords));\n"
                           "ProbeForm.RestoreBuildMenuRect(0,0,1,1);\n"
                           "ProbeForm.RestoreBuildMenuCloseButton;ProbeForm.RestoreBuildScrollUpButton;ProbeForm.RestoreBuildScrollDownButton;\n"
                           "ProbeForm.DrawBuildMenuControlText(1,0,9,'x');\nProbeForm.DrawBuildChoiceRow(0,1,'x');\nProbeForm.DrawPressedBuildMenuCloseButton;\nProbeForm.ReleaseBuildRotationButton;\nProbeForm.DrawPressedBuildRotationButton;\nProbeForm.DrawPressedBuildScrollUpButton;\nProbeForm.DrawPressedBuildScrollDownButton;\nProbeForm.DrawPressedBuildMenuKeepToolButton;\nProbeForm.DrawPressedBuildMenuCancelButton;\nProbeForm.DrawBuildingPreviewBackground;\nProbeForm.DrawBuildMenuModeLabels;\nProbeForm.RefreshBuildMenuForActiveTool;\nProbeForm.ShowBuildMenuForActiveTool;\nProbeForm.InitializeBuildMenu;\n"
                           "GetMem(P,SizeOf(TBuildMenuModeBytes));\nProbeForm.ChoiceCounts:=P;\nFreeMem(P,SizeOf(TBuildMenuModeBytes));\n"
                           "ClearMouseHistoryHold;\nProbeForm.RefreshSelectedBuildingPreview;\nReadCursorMapCell(P);\n"
                           "ReadCursorMapCellAbovePointer(P);\nResetMidiPlaylist;\nStopMusicPlayback;\nCloseMidiPlayer;\n"
                           "WriteCursorState(F);\nReadCursorState(F);\nProbeForm.WriteBuildMenuState(F);\nProbeForm.ReadBuildMenuState(F);\nProbeForm.BaumenuebildMouseMove(nil,[],0,0);\nProbeForm.BaumenuebildMouseDown(nil,mbLeft,[],0,0);\n"
                           "ProbeForm.BaumenuebildMouseUp(nil,mbLeft,[],0,0);\nProbeForm.ReleaseBuildMenuTables;\nProbeForm.FormDestroy(nil);\nSetMidiOutputVolume(50);\nend.\n")
        result = compile_ne(program, workdir=work / "compiler", timeout=COMPILER_TIMEOUT, extra_args=("-$S-",))
        image, original = decompile.Image(result.exe_path), decompile.Image(ORIGINAL)
        segment = image.segments[0]
        functions = decompile.discover(segment, [])
        native = original.segments[3].data[0x15F:0x208]
        call = next(i for i in decompile.engine().disasm(native, 0) if i.mnemonic == "lcall")
        excluded = set(range(call.address + 1, call.address + 5))
        matches = []
        for function in functions:
            if function.size != 169:
                continue
            actual = segment.data[function.offset:function.offset + 169]
            if all(a == b for i, (a, b) in enumerate(zip(actual, native)) if i not in excluded):
                matches.append(function)
        self.assertEqual(len(matches), 1)
        hit_entry = matches[0].offset
        targets = decompile.internal_call_address_targets(image)
        endpoint_sites = [site for (seg, site), target in targets.items() if seg == 0 and site < matches[0].offset
                          and image.segments[target[0]].data[target[1]:target[1] + 7] == bytes.fromhex("5589e5c9ca0c00")]
        self.assertEqual(len(endpoint_sites), 1)
        endpoint_site = endpoint_sites[0]
        caller = next(f for f in functions if f.offset <= endpoint_site < f.offset + f.size)
        instructions = list(decompile.engine().disasm(segment.data[caller.offset:endpoint_site], caller.offset))
        layout_addresses = [i.operands[1].imm for i in instructions if i.mnemonic == "mov" and i.op_str.startswith("di, 0x")][-3:]
        self.assertEqual(len(layout_addresses), 3)
        self.assertEqual(layout_addresses[1] - layout_addresses[0], 2)
        self.assertEqual(layout_addresses[2] - layout_addresses[0], 28)
        target = targets[(0, matches[0].offset + call.address)]
        self.assertEqual(image.segments[target[0]].data[target[1]:target[1] + 53],
                         original.segments[6].data[0x1517:0x154C])
        predecessors = {}
        for function in functions:
            instructions = list(decompile.engine().disasm(segment.data[function.offset:function.offset + function.size],
                                                          function.offset))
            predecessors.update({current.address: previous for previous, current in zip(instructions, instructions[1:])})
        heap = set()
        for (segment_index, site), target in targets.items():
            if segment_index != 0 or site >= matches[0].offset:
                continue
            preceding = predecessors.get(site)
            if preceding is None or preceding.mnemonic != "push" or preceding.op_str not in ("0x200", "0xa00", "0x18", "0xc"):
                continue
            for offset, size in ((0x182, 26), (0x19C, 32)):
                native_heap = original.segments[33].data[offset:offset + size]
                actual_heap = image.segments[target[0]].data[target[1]:target[1] + size]
                relative = {j for i in decompile.engine().disasm(native_heap, 0)
                            if i.mnemonic in ("call", "jmp") for j in range(i.address + 1, i.address + i.size)}
                self.assertEqual(len(relative), 4)
                if all(a == b for j, (a, b) in enumerate(zip(native_heap, actual_heap)) if j not in relative):
                    heap.add((offset, preceding.op_str))
        self.assertEqual(heap, {(offset, size) for offset in (0x182, 0x19C) for size in ("0x200", "0xa00", "0x18", "0xc")})
        native_reset = original.segments[3].data[0x399A:0x39B3]
        globals_ = [i for i in decompile.engine().disasm(native_reset, 0) if i.disp_size]
        excluded = {j for i in globals_ for j in range(i.address + i.disp_offset,
                                                      i.address + i.disp_offset + i.disp_size)}
        self.assertEqual(len(excluded), 6)
        reset_matches = []
        for function in functions:
            if function.size != len(native_reset):
                continue
            actual = segment.data[function.offset:function.offset + function.size]
            if all(a == b for i, (a, b) in enumerate(zip(actual, native_reset)) if i not in excluded):
                reset_matches.append(actual)
        self.assertEqual(len(reset_matches), 1)
        bindings = [int.from_bytes(reset_matches[0][i.address + i.disp_offset:
                                                   i.address + i.disp_offset + i.disp_size], "little")
                    for i in globals_]
        self.assertEqual((bindings[2] - bindings[0]) & 0xFFFF, 2)
        control_word_address = bindings[2]
        native_refresh = original.segments[3].data[0x29F7:0x2A17]
        calls = [i for i in decompile.engine().disasm(native_refresh, 0) if i.mnemonic == "lcall"]
        excluded = {j for i in calls for j in range(i.address + 1, i.address + 5)}
        self.assertEqual(len(excluded), 8)
        refresh_matches = []
        for function in functions:
            if function.size != len(native_refresh):
                continue
            actual = segment.data[function.offset:function.offset + function.size]
            if all(a == b for i, (a, b) in enumerate(zip(actual, native_refresh)) if i not in excluded):
                refresh_matches.append(function)
        self.assertEqual(len(refresh_matches), 1)
        target = targets[(0, refresh_matches[0].offset + calls[-1].address)]
        self.assertEqual(image.segments[target[0]].data[target[1]:target[1] + 19],
                         original.segments[29].data[0x22C6:0x22D9])
        ne_offset, header = ne_loader.read_ne_header(image.data)
        modules = ne_loader.parse_imports(image.data, ne_offset, header)
        for offset, size in ((0x3D8D, 32), (0x3DAD, 41)):
            with self.subTest(offset=hex(offset)):
                native_cursor = original.segments[3].data[offset:offset + size]
                calls = [i for i in decompile.engine().disasm(native_cursor, 0) if i.mnemonic in ("lcall", "call")]
                excluded = {j for i in calls for j in range(i.address + 1, i.address + i.size)}
                self.assertEqual(len(excluded), 6)
                cursor_matches = []
                for function in functions:
                    if function.size != len(native_cursor):
                        continue
                    actual = segment.data[function.offset:function.offset + function.size]
                    if all(a == b for i, (a, b) in enumerate(zip(actual, native_cursor)) if i not in excluded):
                        cursor_matches.append(function)
                self.assertEqual(len(cursor_matches), 1)
                imports = []
                for seg, address_type, relocation_type, site, module, ordinal in decompile.relocation_records(image):
                    if seg != 0 or (address_type, relocation_type) != (3, 1):
                        continue
                    seen = set()
                    while site != 0xFFFF and site not in seen:
                        seen.add(site)
                        if site == cursor_matches[0].offset + calls[0].address + 1:
                            imports.append((modules[module - 1].module, ordinal))
                        site = int.from_bytes(segment.data[site:site + 2], "little")
                self.assertEqual(imports, [("USER", 17)])
        native_state = original.segments[3].data[0x37DE:0x3814]
        globals_ = [i for i in decompile.engine().disasm(native_state, 0)
                    if i.disp >= 0x5B and "bp" not in i.op_str]
        excluded = {j for i in globals_ for j in range(i.address + i.disp_offset,
                                                      i.address + i.disp_offset + i.disp_size)}
        self.assertEqual(len(excluded), 10)
        state_matches = []
        for function in functions:
            if function.size != len(native_state):
                continue
            actual = segment.data[function.offset:function.offset + function.size]
            if all(a == b for i, (a, b) in enumerate(zip(actual, native_state)) if i not in excluded):
                state_matches.append(actual)
        self.assertEqual(len(state_matches), 1)
        deltas = {(int.from_bytes(state_matches[0][i.address + i.disp_offset:
                                                 i.address + i.disp_offset + i.disp_size], "little")
                   - i.disp) & 0xFFFF for i in globals_[:4]}
        self.assertEqual(len(deltas), 1)
        for instruction in globals_[:4]:
            site = instruction.address + instruction.disp_offset
            actual_address = int.from_bytes(state_matches[0][site:site + instruction.disp_size], "little")
            self.assertEqual(actual_address, (layout_addresses[0] + instruction.disp - 0x6EE8) & 0xFFFF)
        text_entries = {}
        for offset in (0x1D23, 0x1D50):
            with self.subTest(offset=hex(offset)):
                native_text = original.segments[3].data[offset:offset + 45]
                excluded = {j for i in decompile.engine().disasm(native_text, 0) if i.mnemonic == "lcall"
                            for j in range(i.address + 1, i.address + 5)}
                self.assertEqual(len(excluded), 8)
                text_matches = []
                for function in functions:
                    if function.size != len(native_text):
                        continue
                    actual = segment.data[function.offset:function.offset + function.size]
                    if all(a == b for i, (a, b) in enumerate(zip(actual, native_text)) if i not in excluded):
                        text_matches.append(function)
                self.assertEqual(len(text_matches), 1)
                text_entries[offset] = text_matches[0].offset
        for offset, size, excluded_size, callees in (
                (0x3814, 60, 20, ((0x1EE2, 208), (0x28B5, 246), (0x1B18, 248))),
                (0x38C5, 49, 16, ((0x1EE2, 208), (0x1B18, 248)))):
            with self.subTest(offset=hex(offset)):
                native_music = original.segments[3].data[offset:offset + size]
                calls = [i for i in decompile.engine().disasm(native_music, 0) if i.mnemonic == "lcall"]
                globals_ = [i for i in decompile.engine().disasm(native_music, 0) if i.disp in (0x5B, 0x6456)]
                excluded = {j for i in globals_ for j in range(i.address + i.disp_offset,
                                                              i.address + i.disp_offset + i.disp_size)}
                excluded |= {j for i in calls for j in range(i.address + 1, i.address + 5)}
                self.assertEqual(len(excluded), excluded_size)
                music_matches = []
                for function in functions:
                    if function.size != len(native_music):
                        continue
                    actual = segment.data[function.offset:function.offset + function.size]
                    if all(a == b for i, (a, b) in enumerate(zip(actual, native_music)) if i not in excluded):
                        music_matches.append(function)
                self.assertEqual(len(music_matches), 1)
                actual = segment.data[music_matches[0].offset:music_matches[0].offset + len(native_music)]
                for displacement in (0x5B, 0x6456):
                    self.assertEqual(len({actual[i.address + i.disp_offset:i.address + i.disp_offset + i.disp_size]
                                          for i in globals_ if i.disp == displacement}), 1)
                for call, (offset, size) in zip(calls, callees, strict=True):
                    target = targets[(0, music_matches[0].offset + call.address)]
                    native_callee = original.segments[25].data[offset:offset + size]
                    actual_callee = image.segments[target[0]].data[target[1]:target[1] + size]
                    excluded = {j for i in decompile.engine().disasm(native_callee, 0) if i.mnemonic == "lcall"
                                for j in range(i.address + 1, i.address + 5)}
                    self.assertEqual(len(excluded), 12)
                    self.assertTrue(all(a == b for j, (a, b) in enumerate(zip(actual_callee, native_callee)) if j not in excluded))
        runtime_entries = {}
        for offset, runtime_offset in ((0x3DD6, 0xCBE), (0x3E46, 0xCB7)):
            with self.subTest(offset=hex(offset)):
                native_save = original.segments[3].data[offset:offset + 112]
                if offset == 0x3E46:
                    self.assertEqual(len(native_save), 111)
                    self.assertEqual(original.native.segment_records[3].min_allocation - len(original.segments[3].data), 1)
                    native_save += b"\0"
                native_callee = original.segments[33].data[runtime_offset:0xD1F]
                calls = [i for i in decompile.engine().disasm(native_save, 0) if i.mnemonic == "lcall"]
                addresses = [i for i in decompile.engine().disasm(native_save, 0)
                             if i.mnemonic == "mov" and i.op_str.startswith("di, 0x704")]
                excluded = {j for i in calls + addresses for j in range(i.address + 1, i.address + i.size)}
                self.assertEqual(len(excluded), 30)
                save_matches = []
                for function in functions:
                    if function.size != len(native_save):
                        continue
                    actual = segment.data[function.offset:function.offset + function.size]
                    if all(a == b for i, (a, b) in enumerate(zip(actual, native_save)) if i not in excluded):
                        target = targets[(0, function.offset + calls[0].address)]
                        if image.segments[target[0]].data[target[1]:target[1] + 2] == native_callee[:2]:
                            save_matches.append(function)
                self.assertEqual(len(save_matches), 1)
                function = save_matches[0]
                actual = segment.data[function.offset:function.offset + len(native_save)]
                deltas = {(int.from_bytes(actual[i.address + 1:i.address + 3], "little") - i.operands[1].imm) & 0xFFFF
                          for i in addresses}
                self.assertEqual(len(deltas), 1)
                callees = {targets[(0, function.offset + call.address)] for call in calls}
                self.assertEqual(len(callees), 1)
                target = callees.pop()
                runtime_entries[runtime_offset] = target
                actual_callee = image.segments[target[0]].data[target[1]:target[1] + len(native_callee)]
                excluded = {j for i in decompile.engine().disasm(native_callee, 0) if i.mnemonic == "call"
                            for j in range(i.address + 1, i.address + i.size)}
                excluded |= {j for i in decompile.engine().disasm(native_callee, 0) if i.disp == 0x4A04
                             for j in range(i.address + i.disp_offset, i.address + i.disp_offset + i.disp_size)}
                self.assertEqual(len(excluded), 6)
                self.assertTrue(all(a == b for j, (a, b) in enumerate(zip(actual_callee, native_callee)) if j not in excluded))
        native_draw = original.segments[3].data[0x15E1:0x16B0]
        excluded = {j for i in decompile.engine().disasm(native_draw, 0) if i.mnemonic == "lcall"
                    for j in range(i.address + 1, i.address + 5)}
        self.assertEqual(len(excluded), 4)
        draw_matches = []
        for function in functions:
            if function.size != len(native_draw):
                continue
            actual = segment.data[function.offset:function.offset + function.size]
            if all(a == b for i, (a, b) in enumerate(zip(actual, native_draw)) if i not in excluded):
                draw_matches.append(function)
        self.assertEqual(len(draw_matches), 1)
        native_selection = original.segments[3].data[0x237F:0x23F8]
        calls = [i for i in decompile.engine().disasm(native_selection, 0) if i.mnemonic == "lcall"]
        excluded = {j for i in calls for j in range(i.address + 1, i.address + 5)}
        self.assertEqual(len(excluded), 8)
        selection_matches = []
        for function in functions:
            if function.size != len(native_selection):
                continue
            actual = segment.data[function.offset:function.offset + function.size]
            if all(a == b for i, (a, b) in enumerate(zip(actual, native_selection)) if i not in excluded):
                selection_matches.append(function)
        self.assertEqual(len(selection_matches), 1)
        native_targets = decompile.internal_call_address_targets(original)
        self.assertEqual([native_targets[(3, 0x237F + call.address)] for call in calls],
                         [(3, 0x1A43), (3, 0x16C8)])
        native_drag = original.segments[3].data[0x461:0x4E7]
        calls = [i for i in decompile.engine().disasm(native_drag, 0) if i.mnemonic == "lcall"]
        globals_ = [i for i in decompile.engine().disasm(native_drag, 0)
                    if i.disp in (0x54FC, 0x54FE, 0x6042, 0x6044, 0x6046, 0x6048)]
        address = next(i for i in decompile.engine().disasm(native_drag, 0) if i.op_str == "di, 0x6042")
        excluded = {j for i in calls for j in range(i.address + 1, i.address + 5)}
        excluded |= {j for i in globals_ for j in range(i.address + i.disp_offset,
                                                       i.address + i.disp_offset + i.disp_size)}
        excluded.update(range(address.address + 1, address.address + 3))
        self.assertEqual(len(excluded), 42)
        drag_matches = []
        for function in functions:
            if function.size != len(native_drag):
                continue
            actual = segment.data[function.offset:function.offset + function.size]
            if all(a == b for i, (a, b) in enumerate(zip(actual, native_drag)) if i not in excluded):
                drag_matches.append(function)
        self.assertEqual(len(drag_matches), 1)
        function = drag_matches[0]
        actual = segment.data[function.offset:function.offset + len(native_drag)]
        for group in ((0x54FC, 0x54FE), (0x6042, 0x6044, 0x6046, 0x6048)):
            deltas = {(int.from_bytes(actual[i.address + i.disp_offset:
                                             i.address + i.disp_offset + i.disp_size], "little") - i.disp) & 0xFFFF
                      for i in globals_ if i.disp in group}
            self.assertEqual(len(deltas), 1)
        self.assertEqual(int.from_bytes(actual[address.address + 1:address.address + 3], "little"),
                         int.from_bytes(actual[globals_[1].address + globals_[1].disp_offset:
                                               globals_[1].address + globals_[1].disp_offset + 2], "little"))
        expected = ((6, 0xF19, 58), (6, 0xF53, 58), (29, 0x177B, 34),
                    (6, 0xF19, 58), (6, 0xF53, 58), (29, 0x179D, 34))
        for call, (seg, entry, length) in zip(calls[1:], expected, strict=True):
            target = targets[(0, function.offset + call.address)]
            self.assertEqual(image.segments[target[0]].data[target[1]:target[1] + length],
                             original.segments[seg].data[entry:entry + length])
        ne_offset, header = ne_loader.read_ne_header(image.data)
        modules = ne_loader.parse_imports(image.data, ne_offset, header)
        imports = []
        for seg, address_type, relocation_type, site, module, ordinal in decompile.relocation_records(image):
            if seg != 0 or (address_type, relocation_type) != (3, 1):
                continue
            seen = set()
            while site != 0xFFFF and site not in seen:
                seen.add(site)
                if site == function.offset + calls[0].address + 1:
                    imports.append((modules[module - 1].module, ordinal))
                site = int.from_bytes(segment.data[site:site + 2], "little")
        self.assertEqual(imports, [("USER", 17)])
        native_release = original.segments[3].data[0x3203:0x3290]
        calls = [i for i in decompile.engine().disasm(native_release, 0) if i.mnemonic == "lcall"]
        excluded = {j for i in calls for j in range(i.address + 1, i.address + 5)}
        self.assertEqual(len(excluded), 28)
        release_matches = []
        for function in functions:
            if function.size != len(native_release):
                continue
            actual = segment.data[function.offset:function.offset + function.size]
            if all(a == b for i, (a, b) in enumerate(zip(actual, native_release)) if i not in excluded):
                release_matches.append(function)
        self.assertEqual(len(release_matches), 1)
        function = release_matches[0]
        self.assertEqual([native_targets[(3, 0x3203 + call.address)] for call in calls],
                         [(33, 0x19C)] * 6 + [(30, 0x56CE)])
        free_targets = {targets[(0, function.offset + call.address)] for call in calls[:6]}
        self.assertEqual(len(free_targets), 1)
        target = free_targets.pop()
        native_free = original.segments[33].data[0x19C:0x1BC]
        actual_free = image.segments[target[0]].data[target[1]:target[1] + len(native_free)]
        relative = {j for i in decompile.engine().disasm(native_free, 0) if i.mnemonic in ("call", "jmp")
                    for j in range(i.address + 1, i.address + i.size)}
        self.assertEqual(len(relative), 4)
        self.assertEqual(len(actual_free), 32)
        self.assertTrue(all(a == b for j, (a, b) in enumerate(zip(actual_free, native_free)) if j not in relative))
        hide = targets[(0, function.offset + calls[-1].address)]
        native_hide = original.segments[30].data[0x56CE:0x56E1]
        actual_hide = image.segments[hide[0]].data[hide[1]:hide[1] + 19]
        self.assertEqual(len(actual_hide), 19)
        self.assertEqual(actual_hide[:11] + actual_hide[15:], native_hide[:11] + native_hide[15:])
        setter = targets[(hide[0], hide[1] + 10)]
        native_setter = original.segments[30].data[0x2E80:0x2EB9]
        actual_setter = image.segments[setter[0]].data[setter[1]:setter[1] + 57]
        self.assertEqual(len(actual_setter), 57)
        self.assertEqual(actual_setter[:49] + actual_setter[53:], native_setter[:49] + native_setter[53:])
        native_destroy = original.segments[3].data[0x3175:0x3203]
        calls = [i for i in decompile.engine().disasm(native_destroy, 0) if i.mnemonic == "lcall"]
        excluded = {j for i in calls for j in range(i.address + 1, i.address + 5)}
        self.assertEqual(len(excluded), 36)
        destroy_matches = []
        for function in functions:
            if function.size != len(native_destroy):
                continue
            actual = segment.data[function.offset:function.offset + function.size]
            if all(a == b for i, (a, b) in enumerate(zip(actual, native_destroy)) if i not in excluded):
                destroy_matches.append(function)
        self.assertEqual(len(destroy_matches), 1)
        self.assertEqual([native_targets[(3, 0x3175 + call.address)] for call in calls], [(33, 0x20C4)] * 9)
        free_targets = {targets[(0, destroy_matches[0].offset + call.address)] for call in calls}
        self.assertEqual(len(free_targets), 1)
        target = free_targets.pop()
        self.assertEqual(image.segments[target[0]].data[target[1]:target[1] + 27],
                         original.segments[33].data[0x20C4:0x20DF])
        native_volume = original.segments[3].data[0x35F0:0x367E]
        calls = [i for i in decompile.engine().disasm(native_volume, 0) if i.mnemonic == "lcall"]
        globals_ = [i for i in decompile.engine().disasm(native_volume, 0) if i.disp >= 0x4000]
        excluded = {j for i in calls for j in range(i.address + 1, i.address + 5)}
        excluded |= {j for i in globals_ for j in range(i.address + i.disp_offset,
                                                       i.address + i.disp_offset + i.disp_size)}
        self.assertEqual(len(excluded), 48)
        volume_matches = []
        for function in functions:
            if function.size != len(native_volume):
                continue
            actual = segment.data[function.offset:function.offset + function.size]
            if all(a == b for i, (a, b) in enumerate(zip(actual, native_volume)) if i not in excluded):
                volume_matches.append(function)
        self.assertEqual(len(volume_matches), 1)
        function = volume_matches[0]
        actual = segment.data[function.offset:function.offset + len(native_volume)]
        for group in ((0x6330, 0x6332), (0x6F00, 0x6F02), (0x6456,)):
            deltas = {(int.from_bytes(actual[i.address + i.disp_offset:
                                             i.address + i.disp_offset + i.disp_size], "little") - i.disp) & 0xFFFF
                      for i in globals_ if i.disp in group}
            self.assertEqual(len(deltas), 1)
        for instruction in globals_:
            if instruction.disp in (0x6F00, 0x6F02):
                site = instruction.address + instruction.disp_offset
                self.assertEqual(int.from_bytes(actual[site:site + 2], "little"),
                                 layout_addresses[2] - 4 + instruction.disp - 0x6F00)
        self.assertEqual([native_targets[(3, 0x35F0 + call.address)] for call in calls[:3]], [(33, 0x14A4)] * 3)
        mul_targets = {targets[(0, function.offset + call.address)] for call in calls[:3]}
        self.assertEqual(len(mul_targets), 1)
        target = mul_targets.pop()
        native_mul = original.segments[33].data[0x14A4:0x14E1]
        actual_mul = image.segments[target[0]].data[target[1]:target[1] + 61]
        self.assertEqual(len(actual_mul), 61)
        self.assertEqual(actual_mul[:2] + actual_mul[4:], native_mul[:2] + native_mul[4:])
        for candidate, source_segment, base in ((image, 0, function.offset), (original, 3, 0x35F0)):
            ne_offset, header = ne_loader.read_ne_header(candidate.data)
            modules = ne_loader.parse_imports(candidate.data, ne_offset, header)
            imports = []
            for seg, address_type, relocation_type, site, module, ordinal in decompile.relocation_records(candidate):
                if seg != source_segment or (address_type, relocation_type) != (3, 1):
                    continue
                seen = set()
                while site != 0xFFFF and site not in seen:
                    seen.add(site)
                    if site - 1 in {base + call.address for call in calls[3:]}:
                        imports.append((modules[module - 1].module, ordinal))
                    site = int.from_bytes(candidate.segments[seg].data[site:site + 2], "little")
            self.assertEqual(imports, [("MMSYSTEM", 212)] * 2)

        native_rectangle = original.segments[3].data[0x1468:0x1502]
        calls = [i for i in decompile.engine().disasm(native_rectangle, 0) if i.mnemonic == "lcall"]
        excluded = {j for i in calls for j in range(i.address + 1, i.address + 5)}
        self.assertEqual(len(excluded), 28)
        matches = []
        for function in functions:
            if function.size != 154:
                continue
            actual = segment.data[function.offset:function.offset + 154]
            if all(a == b for j, (a, b) in enumerate(zip(actual, native_rectangle)) if j not in excluded):
                matches.append(function)
        self.assertEqual(len(matches), 1)
        rectangle_entry = matches[0].offset
        expected = ((28, 0x56AC), (28, 0x1F2E), (28, 0x56AC),
                    (28, 0x1F2E), (27, 0xE60), (28, 0x1F2E))
        self.assertEqual([native_targets[(3, 0x1468 + call.address)] for call in calls[:6]], list(expected))
        for call in (calls[1], calls[3], calls[5]):
            target = targets[(0, matches[0].offset + call.address)]
            actual = image.segments[target[0]].data[target[1]:target[1] + 45]
            native = original.segments[28].data[0x1F2E:0x1F2E + 45]
            masked = {j for i in decompile.engine().disasm(native, 0) if i.mnemonic == "lcall" and i.bytes[0] == 0x9A
                      for j in range(i.address + 1, i.address + 5)}
            self.assertEqual(len(masked), 4)
            self.assertTrue(all(a == b for j, (a, b) in enumerate(zip(actual, native)) if j not in masked))
        for candidate, source_segment, base in ((image, 0, matches[0].offset), (original, 3, 0x1468)):
            ne_offset, header = ne_loader.read_ne_header(candidate.data)
            modules = ne_loader.parse_imports(candidate.data, ne_offset, header)
            imports = []
            for seg, address_type, relocation_type, site, module, ordinal in decompile.relocation_records(candidate):
                if seg != source_segment or (address_type, relocation_type) != (3, 1):
                    continue
                seen = set()
                while site != 0xFFFF and site not in seen:
                    seen.add(site)
                    if site == base + calls[-1].address + 1:
                        imports.append((modules[module - 1].module, ordinal))
                    site = int.from_bytes(candidate.segments[seg].data[site:site + 2], "little")
            self.assertEqual(imports, [("GDI", 34)])

        for offset, runtime_offset in ((0x3350, 0xCBE), (0x34A0, 0xCB7)):
            with self.subTest(serializer=hex(offset)):
                native = original.segments[3].data[offset:offset + 336]
                calls = [i for i in decompile.engine().disasm(native, 0) if i.mnemonic == "lcall"]
                self.assertEqual(len(calls), 13)
                self.assertEqual([native_targets[(3, offset + call.address)] for call in calls], [(33, runtime_offset)] * 13)
                masked = {j for i in calls for j in range(i.address + 1, i.address + 5)}
                self.assertEqual(len(masked), 52)
                matches = []
                for function in functions:
                    if function.size != 336:
                        continue
                    actual = segment.data[function.offset:function.offset + 336]
                    if (all(a == b for j, (a, b) in enumerate(zip(actual, native)) if j not in masked)
                            and targets[(0, function.offset + calls[0].address)] == runtime_entries[runtime_offset]):
                        matches.append(function)
                self.assertEqual(len(matches), 1)
                self.assertEqual([targets[(0, matches[0].offset + call.address)] for call in calls],
                                 [runtime_entries[runtime_offset]] * 13)

        bitmap_probe_sites = [site for (seg, site), target in targets.items() if seg == 0
                              and image.segments[target[0]].data[target[1]:target[1] + 7] == bytes.fromhex("5589e5c9ca1800")]
        self.assertEqual(len(bitmap_probe_sites), 1)
        site = bitmap_probe_sites[0]
        caller = next(f for f in functions if f.offset <= site < f.offset + f.size)
        instructions = list(decompile.engine().disasm(segment.data[caller.offset:site], caller.offset))
        bitmap_addresses = [i.operands[1].imm for i in instructions if i.mnemonic == "mov" and i.op_str.startswith("di, 0x")][-6:]
        self.assertEqual(len(bitmap_addresses), 6)
        self.assertEqual(bitmap_addresses[1] - bitmap_addresses[0], 1020)
        self.assertEqual(bitmap_addresses[2] - bitmap_addresses[1], 4)
        self.assertEqual(bitmap_addresses[3] - bitmap_addresses[1], 36)
        self.assertEqual(bitmap_addresses[5] - bitmap_addresses[4], 4)
        bank_probe_sites = [site for (seg, site), target in targets.items() if seg == 0
                            and image.segments[target[0]].data[target[1]:target[1] + 7] == bytes.fromhex("5589e5c9ca0800")]
        self.assertEqual(len(bank_probe_sites), 1)
        site = bank_probe_sites[0]
        caller = next(f for f in functions if f.offset <= site < f.offset + f.size)
        instructions = list(decompile.engine().disasm(segment.data[caller.offset:site], caller.offset))
        bank_addresses = [i.operands[1].imm for i in instructions if i.mnemonic == "mov" and i.op_str.startswith("di, 0x")][-2:]
        self.assertEqual(len(bank_addresses), 2)
        self.assertEqual(bank_addresses[1] - control_word_address, 2)
        control_sites = [site for (seg, site), target in targets.items() if seg == 0
                         and image.segments[target[0]].data[target[1]:target[1] + 7] == bytes.fromhex("5589e5c9ca1c00")]
        self.assertEqual(len(control_sites), 1)
        site = control_sites[0]
        caller = next(f for f in functions if f.offset <= site < f.offset + f.size)
        instructions = list(decompile.engine().disasm(segment.data[caller.offset:site], caller.offset))
        control_addresses = [i.operands[1].imm for i in instructions if i.mnemonic == "mov" and i.op_str.startswith("di, 0x")][-7:]
        self.assertEqual(len(control_addresses), 7)
        self.assertEqual(control_addresses[0], control_addresses[1])
        self.assertEqual(control_addresses[2], control_word_address)
        self.assertEqual(control_addresses[2] - control_addresses[3], 2)
        self.assertEqual(control_addresses[6] - control_addresses[5], 2)
        static_entry = None
        mode_entries = {}
        mode_entry = None
        text_row_entry = None
        local_entry = None
        for offset, size in ((0x11CE, 422), (0x10A9, 293), (0x1502, 223), (0x1917, 276), (0x1D7D, 240), (0x1374, 244), (0x1E6D, 244), (0x2171, 244), (0x2278, 244), (0x1F61, 264), (0x2069, 264), (0x1D12, 17), (0x1CFF, 19), (0x2265, 19), (0x236C, 19), (0x1B5E, 417), (0x2A17, 234), (0x2B01, 368), (0x2FA2, 467)):
            with self.subTest(mode_rectangle=hex(offset)):
                native = original.segments[3].data[offset:offset + size]
                calls = [i for i in decompile.engine().disasm(native, 0) if i.mnemonic == "lcall"]
                masked = {j for i in calls for j in range(i.address + 1, i.address + 5)}
                globals_ = [i for i in decompile.engine().disasm(native, 0) if i.disp in (0x54BC, 0x6058, 0x7372, 0x7352, 0x6056, 0x5FBE, 0x54FC, 0x54FE)]
                masked |= {j for i in globals_ for j in range(i.address + i.disp_offset,
                                                             i.address + i.disp_offset + i.disp_size)}
                self.assertEqual(len(masked), {0x11CE: 28, 0x10A9: 32, 0x1B5E: 58, 0x2A17: 36, 0x2B01: 62, 0x2FA2: 68, 0x1502: 8, 0x1917: 12, 0x1D7D: 22, 0x1374: 20, 0x1E6D: 20, 0x2171: 20, 0x2278: 20, 0x1F61: 24, 0x2069: 24}.get(offset, 4))
                matches = []
                for function in functions:
                    if function.size != size:
                        continue
                    actual = segment.data[function.offset:function.offset + size]
                    if all(a == b for j, (a, b) in enumerate(zip(actual, native)) if j not in masked):
                        matches.append(function)
                self.assertEqual(len(matches), 1)
                mode_entries[offset] = matches[0].offset
                if offset == 0x11CE:
                    mode_entry = matches[0].offset
                    self.assertEqual([native_targets[(3, offset + call.address)] for call in calls[:6]], list(expected))
                elif offset == 0x10A9:
                    self.assertEqual([native_targets[(3, offset + call.address)] for call in calls[:6]], list(expected))
                    self.assertEqual(len(globals_), 2)
                    for instruction in globals_:
                        site = matches[0].offset + instruction.address + instruction.disp_offset
                        self.assertEqual(int.from_bytes(segment.data[site:site + 2], "little"),
                                         bank_addresses[1 if instruction.disp == 0x6058 else 0])
                elif offset in (0x1F61, 0x2069):
                    self.assertEqual([native_targets[(3, offset + call.address)] for call in calls[:4]],
                                     [(28, 0x56AC), (28, 0x1F2E), (27, 0xE60), (28, 0x1F2E)])
                    self.assertEqual(native_targets[(3, offset + calls[-1].address)], (3, 0x15E1))
                    self.assertEqual(targets[(0, matches[0].offset + calls[-1].address)], (0, draw_matches[0].offset))
                elif offset in (0x1374, 0x1E6D, 0x2171, 0x2278):
                    if offset == 0x1374:
                        local_entry = matches[0].offset
                    self.assertEqual([native_targets[(3, offset + call.address)] for call in calls[:4]],
                                     [(28, 0x56AC), (28, 0x1F2E), (27, 0xE60), (28, 0x1F2E)])
                elif offset == 0x1D12:
                    self.assertEqual(native_targets[(3, offset + calls[0].address)], (3, 0x1374))
                    self.assertEqual(targets[(0, matches[0].offset + calls[0].address)], (0, local_entry))
                elif offset == 0x1D7D:
                    self.assertEqual([native_targets[(3, offset + call.address)] for call in calls[:4]],
                                     [(28, 0x56AC), (28, 0x1F2E), (27, 0xE60), (28, 0x1F2E)])
                    self.assertEqual(len(globals_), 1)
                    instruction = globals_[0]
                    site = matches[0].offset + instruction.address + instruction.disp_offset
                    self.assertEqual(int.from_bytes(segment.data[site:site + 2], "little"), bitmap_addresses[2])
                elif offset == 0x1917:
                    self.assertEqual([native_targets[(3, offset + call.address)] for call in calls],
                                     [(3, 0x1468), (6, 0x23D3), (6, 0x23D3)])
                    self.assertEqual(targets[(0, matches[0].offset + calls[0].address)], (0, rectangle_entry))
                elif offset == 0x2FA2:
                    expected_targets = [(33, 0x182)] * 5 + [(3, 0x080F), (33, 0x182), (29, 0x17E1), (30, 0x56E1),
                                        (29, 0x17BF), (29, 0x17E1), (29, 0x177B), (29, 0x179D), (3, 0x11CE), (29, 0x179D), (29, 0x177B)]
                    self.assertEqual([native_targets[(3, offset + call.address)] for call in calls], expected_targets)
                    self.assertEqual(targets[(0, matches[0].offset + calls[13].address)], (0, mode_entry))
                    for n in (0, 1, 2, 3, 4, 6):
                        target = targets[(0, matches[0].offset + calls[n].address)]
                        native_alloc = original.segments[33].data[0x182:0x19C]
                        actual_alloc = image.segments[target[0]].data[target[1]:target[1] + 26]
                        relative = {j for i in decompile.engine().disasm(native_alloc, 0) if i.mnemonic in ("call", "jmp")
                                    for j in range(i.address + 1, i.address + i.size)}
                        self.assertEqual(len(relative), 4)
                        self.assertTrue(all(a == b for j, (a, b) in enumerate(zip(actual_alloc, native_alloc)) if j not in relative))
                    for n in (7, 9, 10, 11, 12, 14, 15):
                        target = targets[(0, matches[0].offset + calls[n].address)]
                        entry = expected_targets[n][1]
                        self.assertEqual(image.segments[target[0]].data[target[1]:target[1] + 34],
                                         original.segments[29].data[entry:entry + 34])
                    target = targets[(0, matches[0].offset + calls[5].address)]
                    self.assertEqual(image.segments[target[0]].data[target[1]:target[1] + 7], bytes.fromhex("5589e5c9ca0400"))
                    target = targets[(0, matches[0].offset + calls[8].address)]
                    native_show = original.segments[30].data[0x56E1:0x56E1 + 29]
                    actual_show = image.segments[target[0]].data[target[1]:target[1] + 29]
                    show_calls = [i for i in decompile.engine().disasm(native_show, 0) if i.mnemonic == "lcall"]
                    self.assertEqual(len(show_calls), 2)
                    masked_show = {j for i in show_calls for j in range(i.address + 1, i.address + 5)}
                    self.assertTrue(all(a == b for j, (a, b) in enumerate(zip(actual_show, native_show)) if j not in masked_show))
                    self.assertEqual([native_targets[(30, 0x56E1 + call.address)] for call in show_calls],
                                     [(30, 0x2E80), (29, 0x201C)])
                    for call, native_seg, entry, length in zip(show_calls, (30, 29), (0x2E80, 0x201C), (57, 22), strict=True):
                        actual_target = targets[(target[0], target[1] + call.address)]
                        native_provider = original.segments[native_seg].data[entry:entry + length]
                        actual_provider = image.segments[actual_target[0]].data[actual_target[1]:actual_target[1] + length]
                        masked_provider = {j for i in decompile.engine().disasm(native_provider, 0) if i.mnemonic == "lcall" and i.bytes[0] == 0x9A
                                           for j in range(i.address + 1, i.address + 5)}
                        self.assertEqual(len(masked_provider), 4)
                        self.assertTrue(all(a == b for j, (a, b) in enumerate(zip(actual_provider, native_provider)) if j not in masked_provider))
                    self.assertEqual(len(globals_), 2)
                    for instruction in globals_:
                        site = matches[0].offset + instruction.address + instruction.disp_offset
                        self.assertEqual(int.from_bytes(segment.data[site:site + 2], "little"),
                                         control_addresses[5 if instruction.disp == 0x54FC else 6])
                elif offset == 0x2B01:
                    expected_targets = [(29, 0x17BF), (29, 0x17BF), (29, 0x17E1), (29, 0x177B), (29, 0x179D),
                                        (3, 0x11CE), (3, 0x1B5E), (3, 0x16C8), (29, 0x22C6), (29, 0x201C),
                                        (6, 0xF53), (29, 0x177B), (29, 0x17E1), (20, 0x30B6)]
                    self.assertEqual([native_targets[(3, offset + call.address)] for call in calls], expected_targets)
                    self.assertEqual(targets[(0, matches[0].offset + calls[5].address)], (0, mode_entry))
                    self.assertEqual(targets[(0, matches[0].offset + calls[6].address)], (0, static_entry))
                    for n in (0, 1, 2, 3, 4, 8, 10, 11, 12):
                        seg, entry = expected_targets[n]
                        length = 58 if n == 10 else 19 if n == 8 else 34
                        actual_target = targets[(0, matches[0].offset + calls[n].address)]
                        self.assertEqual(image.segments[actual_target[0]].data[actual_target[1]:actual_target[1] + length],
                                         original.segments[seg].data[entry:entry + length])
                    front = targets[(0, matches[0].offset + calls[9].address)]
                    native_front = original.segments[29].data[0x201C:0x201C + 22]
                    actual_front = image.segments[front[0]].data[front[1]:front[1] + 22]
                    front_calls = [i for i in decompile.engine().disasm(native_front, 0) if i.mnemonic == "lcall"]
                    self.assertEqual(len(front_calls), 1)
                    front_masked = set(range(front_calls[0].address + 1, front_calls[0].address + 5))
                    self.assertTrue(all(a == b for j, (a, b) in enumerate(zip(actual_front, native_front)) if j not in front_masked))
                    self.assertEqual(len(globals_), 3)
                    for instruction in globals_:
                        site = matches[0].offset + instruction.address + instruction.disp_offset
                        self.assertEqual(int.from_bytes(segment.data[site:site + 2], "little"),
                                         control_addresses[{0x6056: 2, 0x5FBE: 1, 0x54FC: 5}[instruction.disp]])
                elif offset == 0x2A17:
                    self.assertEqual([native_targets[(3, offset + call.address)] for call in calls],
                                     [(29, 0x17BF), (29, 0x17E1), (29, 0x177B), (29, 0x179D),
                                      (3, 0x11CE), (3, 0x1B5E), (3, 0x16C8), (29, 0x22C6)])
                    self.assertEqual(targets[(0, matches[0].offset + calls[4].address)], (0, mode_entry))
                    self.assertEqual(targets[(0, matches[0].offset + calls[5].address)], (0, static_entry))
                    for call, entry, length in [(calls[i], entry, 34) for i, entry in enumerate((0x17BF, 0x17E1, 0x177B, 0x179D))] + [(calls[-1], 0x22C6, 19)]:
                        actual_target = targets[(0, matches[0].offset + call.address)]
                        self.assertEqual(image.segments[actual_target[0]].data[actual_target[1]:actual_target[1] + length],
                                         original.segments[29].data[entry:entry + length])
                    dynamic_target = targets[(0, matches[0].offset + calls[6].address)]
                    self.assertEqual(image.segments[dynamic_target[0]].data[dynamic_target[1]:dynamic_target[1] + 7],
                                     bytes.fromhex("5589e5c9ca0400"))
                    self.assertEqual(len(globals_), 2)
                    for instruction in globals_:
                        site = matches[0].offset + instruction.address + instruction.disp_offset
                        self.assertEqual(int.from_bytes(segment.data[site:site + 2], "little"),
                                         control_addresses[2 if instruction.disp == 0x6056 else 1])
                elif offset == 0x1B5E:
                    static_entry = matches[0].offset
                    self.assertEqual([native_targets[(3, offset + call.address)] for call in calls],
                                     [(3, 0x1502)] * 11 + [(3, 0x15E1)] * 2 + [(3, 0x1A43)])
                    self.assertEqual([targets[(0, matches[0].offset + call.address)] for call in calls[:11]],
                                     [(0, text_row_entry)] * 11)
                    self.assertEqual([targets[(0, matches[0].offset + call.address)] for call in calls[11:13]],
                                     [(0, draw_matches[0].offset)] * 2)
                    population_target = targets[(0, matches[0].offset + calls[-1].address)]
                    self.assertEqual(len(globals_), 1)
                    instruction = globals_[0]
                    site = matches[0].offset + instruction.address + instruction.disp_offset
                    self.assertEqual(int.from_bytes(segment.data[site:site + 2], "little"), bitmap_addresses[5])
                elif offset == 0x1502:
                    text_row_entry = matches[0].offset
                    self.assertEqual([native_targets[(3, offset + call.address)] for call in calls], [(3, 0x11CE), (6, 0x23D3)])
                    self.assertEqual(targets[(0, matches[0].offset + calls[0].address)], (0, mode_entry))
                else:
                    self.assertEqual(native_targets[(3, offset + calls[0].address)], (3, 0x11CE))
                    self.assertEqual(targets[(0, matches[0].offset + calls[0].address)], (0, mode_entry))

        form_probe_sites = [site for (seg, site), target in targets.items() if seg == 0
                            and image.segments[target[0]].data[target[1]:target[1] + 7] == bytes.fromhex("5589e5c9ca1000")]
        self.assertEqual(len(form_probe_sites), 1)
        site = form_probe_sites[0]
        caller = next(f for f in functions if f.offset <= site < f.offset + f.size)
        instructions = list(decompile.engine().disasm(segment.data[caller.offset:site], caller.offset))
        form_addresses = [i.operands[1].imm for i in instructions if i.mnemonic == "mov" and i.op_str.startswith("di, 0x")][-4:]
        self.assertEqual(len(form_addresses), 4)
        self.assertEqual(form_addresses[2] - form_addresses[3], 4)

        native_close = original.segments[3].data[0x2C71:0x2C9F]
        close_calls = [i for i in decompile.engine().disasm(native_close, 0) if i.mnemonic == "lcall"]
        close_globals = [i for i in decompile.engine().disasm(native_close, 0) if i.disp == 0x6532]
        masked = {j for i in close_calls for j in range(i.address + 1, i.address + 5)}
        masked |= {j for i in close_globals for j in range(i.address + i.disp_offset, i.address + i.disp_offset + i.disp_size)}
        self.assertEqual(len(masked), 14)
        close_matches = []
        for function in functions:
            if function.size != 46:
                continue
            actual = segment.data[function.offset:function.offset + 46]
            if all(a == b for j, (a, b) in enumerate(zip(actual, native_close)) if j not in masked):
                close_matches.append(function)
        self.assertEqual(len(close_matches), 1)
        self.assertEqual([native_targets[(3, 0x2C71 + call.address)] for call in close_calls],
                         [(20, 0x30B6), (29, 0x17E1), (29, 0x201C)])
        self.assertEqual(len(close_globals), 1)
        site = close_matches[0].offset + close_globals[0].address + close_globals[0].disp_offset
        self.assertEqual(int.from_bytes(segment.data[site:site + 2], "little"), form_addresses[1])

        native_click = original.segments[3].data[0x208:0x461]
        click_calls = [i for i in decompile.engine().disasm(native_click, 0) if i.mnemonic == "lcall"]
        click_globals = [i for i in decompile.engine().disasm(native_click, 0) if i.disp in (0x6046, 0x6048, 0x6516)]
        click_addresses = [i for i in decompile.engine().disasm(native_click, 0) if i.mnemonic == "mov" and i.op_str == "di, 0x6046"]
        masked = {j for i in click_calls for j in range(i.address + 1, i.address + 5)}
        masked |= {j for i in click_globals for j in range(i.address + i.disp_offset, i.address + i.disp_offset + i.disp_size)}
        masked |= {j for i in click_addresses for j in range(i.address + 1, i.address + 3)}
        self.assertEqual(len(click_calls), 32)
        self.assertEqual(len(click_globals), 8)
        self.assertEqual(len(click_addresses), 1)
        self.assertEqual(len(masked), 146)
        click_matches = []
        for function in functions:
            if function.size != 601:
                continue
            actual = segment.data[function.offset:function.offset + 601]
            if all(a == b for j, (a, b) in enumerate(zip(actual, native_click)) if j not in masked):
                click_matches.append(function)
        self.assertEqual(len(click_matches), 1)
        click_entry = click_matches[0].offset
        expected_click = []
        for helper in (0x1D7D, 0x1E6D, 0x2171, 0x2278, 0x237F, 0x1F61, 0x2069):
            expected_click.extend(((3, 0x15F), (3, helper), (29, 0x22C6), (20, 0x30B6)))
            if helper == 0x237F:
                expected_click.append((3, 0x2C71))
        expected_click.extend(((3, 0x15F), None, (30, 0x2E58)))
        for call, target in zip(click_calls, expected_click, strict=True):
            if target:
                self.assertEqual(native_targets[(3, 0x208 + call.address)], target)
                actual_target = targets[(0, click_entry + call.address)]
                if target[0] == 3:
                    wanted = {0x15F: hit_entry, 0x237F: selection_matches[0].offset, 0x2C71: close_matches[0].offset}
                    wanted.update(mode_entries)
                    self.assertEqual(actual_target, (0, wanted[target[1]]))
                elif target == (29, 0x22C6):
                    self.assertEqual(image.segments[actual_target[0]].data[actual_target[1]:actual_target[1] + 19],
                                     original.segments[29].data[0x22C6:0x22C6 + 19])
        for instruction in click_globals:
            site = click_entry + instruction.address + instruction.disp_offset
            wanted = form_addresses[0] if instruction.disp == 0x6516 else form_addresses[2] + instruction.disp - 0x6046
            self.assertEqual(int.from_bytes(segment.data[site:site + 2], "little"), wanted)
        site = click_entry + click_addresses[0].address + 1
        self.assertEqual(int.from_bytes(segment.data[site:site + 2], "little"), form_addresses[2])
        client = targets[(0, click_entry + click_calls[-1].address)]
        native_client = original.segments[30].data[0x2E58:0x2E80]
        actual_client = image.segments[client[0]].data[client[1]:client[1] + 40]
        masked = {j for i in decompile.engine().disasm(native_client, 0) if i.mnemonic == "lcall"
                  for j in range(i.address + 1, i.address + 5)}
        self.assertEqual(len(masked), 4)
        self.assertTrue(all(a == b for j, (a, b) in enumerate(zip(actual_client, native_client)) if j not in masked))
        for candidate, source_segment, base in ((image, 0, click_entry), (original, 3, 0x208)):
            ne_offset, header = ne_loader.read_ne_header(candidate.data)
            modules = ne_loader.parse_imports(candidate.data, ne_offset, header)
            imports = []
            for seg, address_type, relocation_type, site, module, ordinal in decompile.relocation_records(candidate):
                if seg != source_segment or (address_type, relocation_type) != (3, 1):
                    continue
                seen = set()
                while site != 0xFFFF and site not in seen:
                    seen.add(site)
                    if site == base + click_calls[-2].address + 1:
                        imports.append((modules[module - 1].module, ordinal))
                    site = int.from_bytes(candidate.segments[seg].data[site:site + 2], "little")
            self.assertEqual(imports, [("USER", 17)])

        list_probes = [site for (seg, site), target in targets.items() if seg == 0
                       and image.segments[target[0]].data[target[1]:target[1] + 7] == bytes.fromhex("5589e5c9ca2800")]
        self.assertEqual(len(list_probes), 1)
        caller = next(f for f in functions if f.offset <= list_probes[0] < f.offset + f.size)
        probe_ins = list(decompile.engine().disasm(segment.data[caller.offset:list_probes[0]], caller.offset))
        owners = [i.operands[1].imm for i in probe_ins if i.mnemonic == "mov" and i.op_str.startswith("di, 0x")][-10:]
        self.assertEqual(len(owners), 10)
        self.assertEqual((owners[1] - owners[0], owners[2] - owners[0]), (0xCA, 0xCC))
        native_list = original.segments[3].data[0x1A43:0x1B5E]
        instructions = list(decompile.engine().disasm(native_list, 0))
        calls = [i for i in instructions if i.mnemonic == "lcall"]
        references = [i for i in instructions if i.disp in (0x14C8, 0x7366)]
        switch = next(i for i in instructions if i.mnemonic == "jmp" and "cs:" in i.op_str)
        excluded = {j for i in calls for j in range(i.address + 1, i.address + 5)}
        excluded |= {j for i in references + [switch] for j in range(i.address + i.disp_offset, i.address + i.disp_offset + i.disp_size)}
        self.assertEqual(len(excluded), 16)
        matches = []
        for function in functions:
            if function.size == 283:
                actual = segment.data[function.offset:function.offset + 283]
                if all(a == b for j, (a, b) in enumerate(zip(actual, native_list)) if j not in excluded):
                    matches.append(function)
        self.assertEqual(len(matches), 1)
        entry = matches[0].offset
        self.assertEqual(population_target, (0, entry))
        actual = segment.data[entry:entry + 283]
        for instruction in references:
            site = instruction.address + instruction.disp_offset
            self.assertEqual(int.from_bytes(actual[site:site + 2], "little"),
                             owners[0] + 0xC8 if instruction.disp == 0x14C8 else owners[3])
        table_site = switch.address + switch.disp_offset
        table = int.from_bytes(actual[table_site:table_site + 2], "little")
        for mode in range(12):
            expected = 0x117 if mode == 7 else 0x20
            self.assertEqual(int.from_bytes(original.segments[3].data[0x1A2B + mode * 2:0x1A2D + mode * 2], "little") - 0x1A43,
                             expected)
            self.assertEqual(int.from_bytes(segment.data[table + mode * 2:table + mode * 2 + 2], "little") - entry, expected)
        self.assertEqual([native_targets[(3, 0x1A43 + i.address)] for i in calls], [(3, 0x1917)] * 2)
        destinations = {targets[(0, entry + i.address)] for i in calls}
        self.assertEqual(len(destinations), 1)
        seg, offset = destinations.pop()
        row_body = original.segments[3].data[0x1917:0x1A2B]
        masked = {j for i in decompile.engine().disasm(row_body, 0) if i.mnemonic == "lcall"
                  for j in range(i.address + 1, i.address + 5)}
        self.assertEqual(len(masked), 12)
        self.assertTrue(all(a == b for j, (a, b) in enumerate(zip(image.segments[seg].data[offset:offset + 276], row_body))
                            if j not in masked))
        self.assertEqual(image.segments[-1].data[owners[0]:owners[0] + 512], original.segments[34].data[0x1400:0x1600])
        allocation = list(decompile.engine().disasm(original.segments[6].data[0x2E19:0x2E28], 0x2E19))
        self.assertEqual(allocation[0].op_str, "0x7f00")
        self.assertEqual([i.disp for i in allocation if i.mnemonic == "mov"], [0x7366, 0x7368])

        native_up = original.segments[3].data[0x4E7:0x7F7]
        instructions = list(decompile.engine().disasm(native_up, 0))
        calls = [i for i in instructions if i.mnemonic == "lcall"]
        references = [i for i in instructions if i.disp in (0x6516, 0x14C8)]
        excluded = {j for i in calls for j in range(i.address + 1, i.address + 5)}
        excluded |= {j for i in references for j in range(i.address + i.disp_offset, i.address + i.disp_offset + i.disp_size)}
        matches = []
        for function in functions:
            if function.size == 784:
                actual = segment.data[function.offset:function.offset + 784]
                if all(a == b for j, (a, b) in enumerate(zip(actual, native_up)) if j not in excluded):
                    matches.append(function)
        self.assertEqual(len(matches), 1)
        up_entry = matches[0].offset
        expected = []
        for action, helper in ((1, 0x1CFF), (29, 0x1D50), (31, 0x1D23), (10, 0x1D12), (5, 0x2265), (7, 0x236C)):
            expected.append((3, helper))
            if action in (1, 29, 31):
                expected.append((29, 0x22C6))
            expected.extend(((20, 0x30B6), (3, 0x15F)))
            if action in (1, 29):
                expected.append((2, 0x2BC4))
            if action in (1, 29, 31):
                expected.append((3, 0x2C71))
            elif action == 10:
                expected.extend(((3, 0x16C8), (29, 0x22C6)))
            else:
                expected.append((6, 0xF19))
                if action == 7:
                    expected.append((6, 0xF53))
                expected.extend(((3, 0x1A43), (29, 0x22C6)))
        expected.append((30, 0x2E58))
        self.assertEqual([native_targets[(3, 0x4E7 + i.address)] for i in calls], expected)
        self.assertEqual(len(calls), 36)
        self.assertEqual(len(excluded), 154)
        native_to_actual = {(3, k): (0, v) for k, v in mode_entries.items()}
        native_to_actual.update({(3, k): (0, v) for k, v in text_entries.items()})
        native_to_actual.update({(3, 0x15F): (0, hit_entry), (3, 0x2C71): (0, close_matches[0].offset),
                                 (3, 0x1A43): (0, entry), (30, 0x2E58): client})
        for call, identity in zip(calls, expected, strict=True):
            actual_target = targets[(0, up_entry + call.address)]
            if identity in native_to_actual:
                self.assertEqual(actual_target, native_to_actual[identity])
            elif identity[0] in (6, 29):
                length = 50 if identity == (6, 0xF19) else 58 if identity == (6, 0xF53) else 19
                self.assertEqual(image.segments[actual_target[0]].data[actual_target[1]:actual_target[1] + length],
                                 original.segments[identity[0]].data[identity[1]:identity[1] + length])
            else:
                self.assertEqual(image.segments[actual_target[0]].data[actual_target[1]:actual_target[1] + 7],
                                 bytes.fromhex("5589e5c9ca0200" if identity[0] in (2, 20) else "5589e5c9ca0400"))
        for i in references:
            site = up_entry + i.address + i.disp_offset
            self.assertEqual(int.from_bytes(segment.data[site:site + 2], "little"),
                             form_addresses[0] if i.disp == 0x6516 else owners[0] + 0xC8)
