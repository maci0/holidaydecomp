"""Checks for reconstructed form and free-routine bodies in the committed Pascal sources."""

import re
import unittest
from pathlib import Path

import pascal_source
import unit_names

SOURCE = Path(__file__).resolve().parent.parent / "src/main"


def _unit(unit: str) -> str:
    return (SOURCE / f"{unit}.PAS").read_text(encoding="latin-1")


def _find(rows: list[tuple[str, str]], header: str) -> str | None:
    """Full text of the routine whose header is *header*, searching nested routines too."""
    for found, text in rows:
        if found == header:
            return text
        nested = _find(pascal_source.routines("implementation\n" + text[len(found):]), header)
        if nested is not None:
            return nested
    return None


def _free(segment: int, header: str) -> str:
    text = _find(pascal_source.segment_routines(segment), header)
    if text is None:
        raise AssertionError(f"segment {segment} has no routine {header!r}")
    return text


def _defined(unit: str, name: str) -> str:
    """Full text of routine *name* (e.g. `procedure TCls.Method`) defined in *unit*."""
    text = _unit(unit)
    found = next((body for header, body in pascal_source.routines(text)
                  if header == name + ";" or header.startswith(name + "(")), None)
    if found is None:
        raise AssertionError(f"{unit} defines no {name!r}")
    return found


def _method(cls: str, method: str) -> str:
    return _defined(unit_names.form_unit(cls)[1], f"procedure {cls}.{method}")


def _class(cls: str) -> str:
    _, unit = unit_names.form_unit(cls)
    text = _unit(unit)
    start = text.index(f"  {cls} = class(")
    return text[start:text.index("\n  end;", start)]


class RecoveredBackgroundMethodsTest(unittest.TestCase):
    def test_emits_callback_signature_and_three_original_bodies(self) -> None:
        self.assertIn("procedure AppOnActivate(Sender: TObject);", _class("THintergrund"))
        self.assertIn("Application.OnActivate := AppOnActivate;", _method("THintergrund", "FormCreate"))
        self.assertIn("  AppOnActivate(Sender);", _method("THintergrund", "FormActivate"))
        self.assertIn("  FilmPanelClick(Sender);", _method("THintergrund", "backgroundimageClick"))

    def test_background_close_releases_nine_owned_references(self) -> None:
        source = _unit("BACKGROU")
        owner = _unit("MAP")
        self.assertNotIn("SharedButtonBitmaps: array", source)
        self.assertEqual(owner.count("SharedButtonBitmaps: array[0..8] of TObject;"), 1)
        self.assertIn("SharedButtonBitmapCount = 9;", source)
        body = _method("THintergrund", "FormClose")
        for index in range(9):
            self.assertIn(f"  SharedButtonBitmaps[{index}].Free;", body)
        self.assertIn("  Action := caFree;", body)

    def test_four_minimal_close_handlers_set_free_action(self) -> None:
        for cls in ("TCreditform", "TLadenForm", "TPauseform", "TOptionenform"):
            with self.subTest(cls=cls):
                self.assertIn("procedure FormClose(Sender: TObject; var Action: TCloseAction);", _class(cls))
                self.assertIn("  Action := caFree;", _method(cls, "FormClose"))

    def test_main_form_close_has_four_private_references(self) -> None:
        declarations = _class("THauptschirm")
        bodies = _method("THauptschirm", "FormClose")
        names = ("CompassBitmap", "PressedCompassBitmap", "MinimizeBitmap", "PressedMinimizeBitmap")
        self.assertEqual(declarations.count(", ".join(names) + ": TObject;"), 1)
        self.assertLess(declarations.index("AnimationsTimer: TTimer;"), declarations.index("CompassBitmap,"))
        self.assertLess(declarations.index("CompassBitmap,"), declarations.index("published"))
        positions = [bodies.index(f"  {name}.Free;") for name in names]
        self.assertEqual(positions, sorted(positions))
        self.assertIn("  Action := caFree;", bodies)

    def test_main_form_minimize_uses_application_with_sender(self) -> None:
        self.assertIn("procedure MinimizeButtonClick(Sender: TObject);", _class("THauptschirm"))
        self.assertIn("  Application.Minimize;", _method("THauptschirm", "MinimizeButtonClick"))

    def test_form_restore_enables_timer_before_restoring_height(self) -> None:
        body = _free(4, "procedure ActivateMainWindowAfterStartup(Window: Pointer);")
        self.assertIn("DATEN.RestoreGameWindowsOnActivate := 1;", body)
        self.assertIn("THauptschirm(Window).AnimationsTimer.Enabled := True;", body)
        self.assertIn("TControl(Window).Height := MainControlLayoutRows[WindowRow].Height;", body)
        self.assertLess(body.index(".Enabled := True"), body.index(".Height :="))

    def test_main_form_show_restores_field_then_redraws(self) -> None:
        body = _method("THauptschirm", "FormShow")
        self.assertIn("^.Tag := nil;", body)
        self.assertIn("Application.ProcessMessages;", body)
        self.assertLess(body.index("^.Tag := SavedTag;"), body.index("DARSTELL.RenderFullMapView;"))
        self.assertNotIn("MainMenuItemIndex", body)

    def test_heading_mouse_down_records_double_click_and_relative_cursor(self) -> None:
        body = _method("THauptschirm", "UeberschriftbildMouseDown")
        self.assertIn("TitleDoubleClick := Byte(ssDouble in Shift);", body)
        self.assertIn("WinProcs.GetCursorPos(PPoint(@MAP.WindowDragOffset)^);", body)
        normalized = " ".join(body.split())
        self.assertIn("^.X - TControl(MAP.MainScreenFormPtr).Left;", normalized)
        self.assertIn("^.Y - TControl(MAP.MainScreenFormPtr).Top;", normalized)
        self.assertIn("TForm(MAP.MainScreenFormPtr).ClientHeight := 16;", body)

    def test_heading_mouse_move_keeps_signed_subtraction_before_clamping(self) -> None:
        body = _method("THauptschirm", "UeberschriftbildMouseMove")
        self.assertIn("if ssLeft in Shift then", body)
        self.assertIn("LongInt(Integer(MAP.DisplayWidth) - TControl(MAP.MainScreenFormPtr).Width)", body)
        self.assertIn("LongInt(Integer(MAP.DisplayHeight) - TControl(MAP.MainScreenFormPtr).Height)", body)
        self.assertEqual(body.count("GFX.MaxInt32(0, LongInt("), 2)
        self.assertEqual(body.count("Integer(GFX.MinInt32("), 2)

    def test_four_buffer_release_uses_single_pointer_owners_and_native_sizes(self) -> None:
        body = _free(4, "procedure ReleaseCommonTextResources;")
        calls = ["FreeMem(UnusedTextBuffer, SizeOf(TUnusedTextBuffer));", "FreeMem(MAP.SharedTextPointers.CommonCaptionsPtr, SizeOf(DATEN.TCommonMenuCaptions));",
                 "FreeMem(MAP.SharedTextPointers.CurrencyTextPtr, SizeOf(string));", "FreeMem(ContextHints, SizeOf(DATEN.TContextHintRows));"]
        self.assertEqual([line.strip() for line in body.splitlines() if "FreeMem(" in line], calls)
        self.assertIn("  TUnusedTextBuffer = array[0..1223] of Byte;", _unit("ENDE"))
        types = _unit("DATEN")
        self.assertIn("ContextHintCount = 35;", types)
        self.assertIn("TContextHintRows = array[0..ContextHintCount - 1] of string[30];", types)
        owners = "\n".join(_unit(path.stem) for path in sorted(SOURCE.glob("*.PAS")))
        self.assertEqual(owners.count("UnusedTextBuffer: Pointer;"), 1)
        self.assertEqual(owners.count("ContextHints: Pointer;"), 1)

    def test_buffer_initialization_selects_sixth_pascal_string(self) -> None:
        body = _free(4, "procedure InitializeCommonTextResources;")
        types = _unit("DATEN")
        self.assertIn("GetMem(UnusedTextBuffer, SizeOf(TUnusedTextBuffer));", body)
        self.assertIn("GetMem(ContextHints, SizeOf(DATEN.TContextHintRows));", body)
        self.assertIn("TCommonMenuCaptions = array[0..CommonMenuCaptionCount - 1] of string;", types)
        self.assertIn("PCommonMenuCaptions = ^TCommonMenuCaptions;", types)
        self.assertIn("GetMem(MAP.SharedTextPointers.CommonCaptionsPtr, SizeOf(DATEN.TCommonMenuCaptions));", body)
        self.assertIn("DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[5];", body)
        self.assertLess(body.index("LoadCommonTextResources;"), body.index("PCurrencyText(MAP.SharedTextPointers.CurrencyTextPtr)^ :="))
        self.assertNotIn("Move(", body)

    def test_text_loader_preserves_blank_lines_capacities_and_stack_gap(self) -> None:
        types = _unit("DATEN")
        self.assertIn("PContextHintRows = ^TContextHintRows;", types)
        self.assertIn("ContextHintCount = 35;", types)
        self.assertIn("TContextHintRows = array[0..ContextHintCount - 1] of string[30];", types)
        german = "  Assign(CaptionFile, PCommonTextPath(@MAP.TextFilesDirectory[0])^ + 'Sonstige.txt');\n"
        english = "  Assign(CaptionFile, MAP.UpgradeDirectoryPath + 'Sonstige.txt');\n"
        # MAIN copy in ENDE (segment 4); the ENGLISH copy moved to COMMONTX.
        for unit, assign in (("ENDE", german),
                             ("COMMONTX", "{$IFDEF ENGLISH}\n" + english + "{$ELSE}\n" + german + "{$ENDIF}\n")):
            with self.subTest(unit=unit):
                source = _unit(unit)
                body = _find(pascal_source.routines(source), "procedure LoadCommonTextResources;")
                self.assertIsNotNone(body)
                self.assertIn("begin\n  {$I-}\n" + assign + "  Reset(CaptionFile);", body)
                self.assertIn("ReadLn(CaptionFile, DATEN.PContextHintRows(ContextHints)^[HintIndex]);", body)
                self.assertIn("ReadLn(CaptionFile, MAP.CurrencyDisplayState.Factor);", body)
                self.assertIn("for CaptionIndex := 0 to DATEN.CommonMenuCaptionCount - 1 do", body)
                self.assertIn("for HintIndex := 0 to DATEN.ContextHintCount - 1 do", body)
                self.assertEqual(body.count("ReadLn(CaptionFile);"), 3)
                self.assertIn("UnusedFrameByte: Byte;", body)
                self.assertIn("{$I-}", body)
                self.assertIn("  {$I+}\nend;", body)

    def test_common_menu_caption_views_share_target_counts_without_storage(self) -> None:
        types = _unit("DATEN")
        self.assertIn("{$IFDEF ENGLISH}\n  CommonMenuCaptionCount = 25;\n  FileMenuBoundsCount = 23;\n"
                      "{$ELSE}\n  CommonMenuCaptionCount = 24;\n  FileMenuBoundsCount = 21;\n{$ENDIF}", types)
        self.assertIn("EndMenuBoundsOffset = FileMenuBoundsCount * 8;", types)
        self.assertIn("TCommonMenuCaptions = array[0..CommonMenuCaptionCount - 1] of string;", types)
        self.assertIn("PCommonMenuCaptions = ^TCommonMenuCaptions;", types)
        file_menu = _unit("DATMENU")
        self.assertIn("DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[24]", file_menu)
        self.assertNotIn("PFileMenuText", file_menu)
        self.assertIn("TFileMenuBoundsRows = array[0..DATEN.FileMenuBoundsCount - 1] of TFileMenuBounds;", file_menu)

    def test_english_file_menu_consumers_use_coherent_native_regions(self) -> None:
        def variants(text: str) -> tuple[str, str]:
            def eval_for(defined: set[str]) -> str:
                stack, out = [], []
                for line in text.splitlines():
                    s = line.strip().upper()
                    if s.startswith("{$IFDEF ") and s.endswith("}"):
                        if s.count("{$IFDEF ") == 2:
                            syms = re.findall(r"\{\$IFDEF\s+(\w+)\}", s)
                            stack.append((all(a for a, _ in stack), all(sym in defined for sym in syms)))
                        else:
                            sym = s[8:-1].strip()
                            stack.append((all(a for a, _ in stack), sym in defined))
                    elif s.startswith("{$IFNDEF ") and s.endswith("}"):
                        sym = s[9:-1].strip()
                        stack.append((all(a for a, _ in stack), sym not in defined))
                    elif s == "{$ELSE}" and stack:
                        parent, active = stack[-1]
                        stack[-1] = (parent, not active)
                    elif s.startswith("{$ENDIF}") and stack:
                        stack.pop()
                    elif all(parent and active for parent, active in stack):
                        out.append(line)
                return "\n".join(out)
            return eval_for({"ENGLISH"}), eval_for(set())

        def number(value: str) -> int:
            return int(value[1:], 16) if value.startswith("$") else int(value)

        def hits(text: str) -> list[int]:
            return [number(v) for v in re.findall(r"IsFileMenuRegionHit\(X, Y, (\$[0-9A-F]+|\d+)\)", text)]

        def regions(text: str) -> list[int]:
            return [number(v) for v in re.findall(r"MAP\.FileMenuState\.PressedRegion = (\$[0-9A-F]+|\d+)", text)]

        def redraws(text: str) -> list[int]:
            return [number(v) for v in re.findall(r"RestoreFileMenuButton\((\$[0-9A-F]+|\d+),", text)]

        down, main_down = variants(_method("TDateimenue", "DateimenuebildMouseDown"))
        self.assertEqual(hits(down), [1, 20, 22, 18, 9, 11, 14, 16, 2])
        self.assertEqual(hits(main_down), [1, 18, 20, 16, 9, 11, 14, 2])
        up, main_up = variants(_method("TDateimenue", "DateimenuebildMouseUp"))
        self.assertEqual(regions(up), [1, 20, 22, 18, 9, 11, 14, 16, 2])
        self.assertEqual(regions(main_up), [1, 18, 20, 16, 9, 11, 14, 2])
        self.assertEqual(redraws(up), [1, 19, 21, 17, 8, 10, 13, 15])
        self.assertEqual(redraws(main_up), [1, 17, 19, 15, 8, 10, 13])
        self.assertIn("if IsFileMenuRegionHit(X, Y, 14) then DeleteSelectedMapFile(PFileMenuControlView(Self)^);", up)
        delete = up[up.index("else if MAP.FileMenuState.PressedRegion = 14"):up.index("else if MAP.FileMenuState.PressedRegion = 16")]
        self.assertNotIn("MAP.FileMenuState.NameEntryAction", delete)
        self.assertNotIn("DeleteSelectedMapFile", main_up)
        self.assertIn("if IsFileMenuRegionHit(X, Y, 16) then DATEN.ReturnToStartMenu;", up)
        key_body = _method("TDateimenue", "FormKeyDown")
        guarded_delete = "{$IFDEF ENGLISH}\n      Ord('D'): DeleteSelectedMapFile(PFileMenuControlView(Self)^);\n{$ENDIF}"
        self.assertEqual(key_body.count(guarded_delete), 1)
        key = key_body.replace(guarded_delete, "      Ord('D'): DeleteSelectedMapFile(PFileMenuControlView(Self)^);")
        main_key = key_body.replace(guarded_delete, "")
        self.assertIn("Ord('D'): DeleteSelectedMapFile(PFileMenuControlView(Self)^);", key)
        self.assertLess(key.index("Ord('Q'):"), key.index("Ord('D'):"))
        self.assertLess(key.index("Ord('D'):"), key.index("Ord('N'):"))
        self.assertNotIn("DeleteSelectedMapFile", main_key)
        expected = [(8, 7), (10, 8), (13, 24), (15, 9), (17, 10), (21, 3), (19, 4)]
        def build(text: str, arm: int) -> str:
            return re.sub(r"\{\$IFDEF ENGLISH\}\n(.*?)\n\{\$ELSE\}\n(.*?)\n\{\$ENDIF\}", lambda m: m[arm], text, flags=re.S)

        for symbol, call in (("RestoreFileMenuButton", "DrawFileMenuButtonCaption"),
                             ("DrawPressedFileMenuButton", "DrawPressedFileMenuButtonCaption")):
            body = _defined("DATMENU", "procedure " + symbol)
            english, main = build(body, 1), build(body, 2)
            cases = re.findall(r"(?m)^\s*(\d+):\s*" + call + r"\(RegionIndex,[^;]*?\^\[(\d+)\]", english)
            self.assertEqual([(int(a), int(b)) for a, b in cases], expected)
            self.assertNotIn("^[24]", main)
        body = _defined("DATMENU", "procedure DrawFileMenuCaptions")
        english, main = build(body, 1), build(body, 2)
        calls = re.findall(r"DrawFileMenuButtonCaption\((\d+),[^;]*?\^\[(\d+)\]", english)
        self.assertEqual([(int(a), int(b)) for a, b in calls], expected)
        self.assertNotIn("^[24]", main)

    def test_cursor_compass_wrapper_initializes_four_slots_before_dispatch(self) -> None:
        body = _free(4, "procedure ShowInfoBoxAtCursor(UnusedWindow: Pointer);")
        self.assertIn("BAUMENU.ReadCursorMapCell(CellAndAnchor);", body)
        self.assertIn("CellAndAnchor[3] := CursorPos.X - TControl(MAP.MainScreenFormPtr).Left;", body)
        self.assertIn("CellAndAnchor[2] := CursorPos.Y - TControl(MAP.MainScreenFormPtr).Top;", body)
        self.assertIn("PackedTile: LongInt absolute CellAndAnchor;", body)
        self.assertIn("INFOBOXU.ShowInfoBoxByCursor(CellAndAnchor[3], CellAndAnchor[2], PackedTile, INFOBOXU.TInfoBoxState(MAP.InfoBoxFormPtr^));", body)

    def test_ending_drag_requires_mode_two_and_uses_its_own_geometry(self) -> None:
        body = _method("TEndeform", "EndeImageMouseMove")
        self.assertIn("if (MAP.EndMenuResources.PressedControlId = 2) and (ssLeft in Shift) then", body)
        self.assertIn("Left := Integer(GFX.MinInt32(LongInt(Integer(MAP.DisplayWidth) - Width),", body)
        self.assertIn("Top := Integer(GFX.MinInt32(LongInt(Integer(MAP.DisplayHeight) - Height),", body)
        self.assertNotIn("MAP.MainScreenFormPtr", body)
        self.assertEqual(body.count("GFX.MaxInt32(0, LongInt("), 2)

    def test_private_bounds_test_returns_boolean_with_signed_byte_index(self) -> None:
        body = _free(4, "function PointInEndMenuRegion(X, Y: Integer; RegionIndex: ShortInt): Boolean;")
        implementation = _unit("ENDE").split("\nimplementation\n", 1)[1]
        self.assertIn("TEndMenuBoundsRows = array[0..7] of TEndMenuBounds;", implementation)
        self.assertEqual(body.count("PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[RegionIndex]."), 4)
        self.assertIn("PointInEndMenuRegion := GFX.PointWithinBounds(X, Y,", body)

    def test_button_restore_draws_only_the_two_native_text_rows(self) -> None:
        body = _free(4, "procedure RestoreReleasedEndMenuButton(ButtonIndex: ShortInt; Window: Pointer);")
        self.assertIn("RestoreEndMenuButtonBackground(ButtonIndex, @Window^);", body)
        self.assertIn("case ButtonIndex of", body)
        self.assertIn("^[3], @Window^);", body)
        self.assertIn("^[4], @Window^);", body)
        self.assertIn("  6:", body)
        self.assertIn("  4:", body)
        self.assertIn("procedure DrawReleasedEndMenuButtonCaption(ButtonIndex: ShortInt; Caption: string; Window: Pointer);",
                      [header for header, _ in pascal_source.segment_routines(4)])

    def test_heading_text_uses_main_image_and_borrowed_first_string(self) -> None:
        body = _free(4, "procedure DrawMainWindowHeading(UnusedWindow: Pointer);")
        self.assertIn("GFX.DrawBitmapText(THauptschirm(MAP.MainScreenFormPtr).Ueberschriftbild, 1, 0, 1,", body)
        self.assertIn("MainControlLayoutRows[HeadingImageRow].Width, 1, TextAlignCenter,\n    DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[0]);", body)
        self.assertNotIn("THauptschirm(Window)", body)

    def test_heading_reload_keeps_compiler_managed_string_expression(self) -> None:
        body = _free(4, "procedure RestoreMainWindowImageStrips(Window: Pointer);")
        self.assertIn("GFX.RestoreInfoImageStrip(0, THauptschirm(Window).InfoImage.Width);", body)
        self.assertIn("GFX.RestoreStatusImageStrip(0, THauptschirm(Window).Statusimage.Width);", body)
        self.assertIn(".Ueberschriftbild.Picture.LoadFromFile(MAP.BitmapDirectory + 'menulei3.bmp');", body)
        self.assertNotIn("Far15CD", body)
        self.assertNotIn("Far164C", body)

    def test_message_helper_restores_only_the_saved_pointer_field(self) -> None:
        body = _free(4, "procedure ToggleModeButtonFromKeyboard(ModeIndex: Byte);")
        self.assertIn("MAP.MainMenuItemIndex := ModeIndex;", body)
        self.assertIn("  var\n    SavedTag: Pointer;", body)
        self.assertLess(body.index("^.Tag := nil;"), body.index("Application.ProcessMessages;"))
        self.assertLess(body.index("Application.ProcessMessages;"), body.index("^.Tag := SavedTag;"))
        self.assertLess(body.index("^.Tag := SavedTag;"), body.index("{$ELSE}DATEN{$ENDIF}.ToggleSelectedModeButton"))

    def test_keyboard_helper_uses_compiler_static_link(self) -> None:
        declaration = "procedure ScrollMapFromKeyboard(DeltaX, DeltaY: Integer);"
        body = _free(4, declaration)
        self.assertIn("if HasPointerShiftState = 0 then", body)
        self.assertIn("ScrollMainMapViewport(DeltaX, DeltaY, PMainWindowStateView(Self)^);", body)
        self.assertNotIn("SSeg", body)
        self.assertNotIn("MAP.MainScreenFormPtr", body)
        self.assertIn(declaration, _method("THauptschirm", "FormKeyDown"))
        interface, implementation = _unit("SCHIRM").split("\nimplementation\n", 1)
        self.assertNotIn(declaration, interface)
        self.assertEqual(implementation.count(declaration), 1)
        self.assertLess(implementation.index("procedure THauptschirm.FormKeyDown"),
                        implementation.index(declaration))

    def test_sorted_animation_dispatch_has_byte_flag_and_native_frame(self) -> None:
        body = _free(17, "procedure RenderSortedVisibleActors;")
        self.assertIn("if VisibleActorCount > 0 then", body)
        self.assertIn("for SortedIndex := 1 to VisibleActorCount do", body)
        self.assertIn(".Visible <> 0 then", body)
        self.assertIn("Byte(Slots^[VisibleActorsPtr^[SortedIndex].ActorIndex].SkipOcclusionAndTileCleanup = 0), 5, 2, 1)",
                      "".join(body.splitlines()).replace("    ^", "^"))
        self.assertIn("UnusedFrameWord: Word;", body)
        self.assertIn("procedure DrawSceneSprite(SpriteOrActorIndex: Word; TileX, TileY: Integer; "
                      "DrawTerrainOcclusion: Byte;\n  UnusedSpriteWord: Word; "
                      "SpriteSourceMode, FirstOcclusionIndex: Byte);",
                      [header for header, _ in pascal_source.segment_routines(17)])

    def test_player_update_preserves_pointer_word_order(self) -> None:
        body = _free(4, "procedure RotateMapAndRefreshCompass(Orientation: Byte);")
        self.assertIn("DATEN.SetMapOrientation(Orientation);", body)
        self.assertIn("KOMPASS.RefreshCompassModeSelection(INFOBOXU.TCompassStateView(MAP.CompassFormPtr^));", body)

    def test_main_move_uses_same_history_and_shift_presence_flag(self) -> None:
        body = _method("THauptschirm", "HauptbildMouseMove")
        self.assertIn("if Shift = [] then", body)
        self.assertIn("HasPointerShiftState := 0", body)
        self.assertIn("HasPointerShiftState := 1", body)
        self.assertIn("MAP.PointerInput.ShiftBits := Byte(Shift);", body)
        self.assertIn("BAUMENU.ClearMouseHistoryHold;", body)

    def test_button_move_keeps_history_gate_and_full_shift_byte(self) -> None:
        body = _method("THauptschirm", "ButtonImageMouseMove")
        self.assertIn(".ShiftBits := Byte(Shift);", body)
        self.assertIn("if MAP.HoldMouseHistory = 0 then", body)
        self.assertLess(body.index(".PreviousMouseY :="), body.index(".MouseY := Y;"))
        self.assertIn("BAUMENU.ClearMouseHistoryHold;", body)

    def test_corner_press_uses_compass_toggle_and_image(self) -> None:
        body = _method("THauptschirm", "eckimageMouseDown")
        expression = "ToggleSelectionAtPoint(X, Y, eckimage, MainCompassToggle) <> 0"
        self.assertIn("".join(expression.split()), "".join(body.split()))
        self.assertIn("eckimage.Refresh;", body)

    def test_main_window_save_and_load_include_compass_selection(self) -> None:
        for operation in ("Write", "Read"):
            body = _free(4, f"procedure {operation}MainWindowState(var Stream: file; var Window: TMainWindowStateView);")
            self.assertIn(f"Block{operation}(Stream, THauptschirm(@Window).MainCompassToggle.Selected, 1);", body)

    def test_close_button_release_reuses_press_receiver(self) -> None:
        body = _method("THauptschirm", "CloseBildMouseUp")
        self.assertIn("MainCloseButton.HandleMouseUp(X, Y, CloseBild)", body)
        self.assertIn("CloseBild.Refresh;", body)

    def test_close_button_press_uses_its_inline_receiver(self) -> None:
        body = _method("THauptschirm", "CloseBildMouseDown")
        self.assertIn("MainCloseButton.HandleMouseDown(X, Y, CloseBild)", body)
        self.assertIn("CloseBild.Refresh;", body)

    def test_small_image_release_uses_paired_dispatch_slot(self) -> None:
        body = _method("THauptschirm", "KleinbildMouseUp")
        self.assertIn("MainMinimizeButton.HandleMouseUp(X, Y, Kleinbild)", body)
        self.assertIn("Kleinbild.Refresh;", body)

    def test_animation_lookup_uses_integer_grid_reader_and_byte_result(self) -> None:
        body = _free(17, "function GetRotatedSlopeKind(TileX, TileY: Word): Byte;")
        self.assertIn("array[0..0, 0..18] of Byte", body)
        self.assertIn("PRotatedSlopeKindRows(SlopeRotationTablePtr)^[MapFacing, DUMMY.ReadBoundedTerrainSlopeKind(TileX, TileY)]",
                      " ".join(body.split()))

    def test_heading_release_restores_client_height_from_existing_span(self) -> None:
        body = _method("THauptschirm", "UeberschriftbildMouseUp")
        self.assertIn("if TitleDoubleClick = 0 then", body)
        self.assertIn("TForm(MAP.MainScreenFormPtr).ClientHeight := MainControlLayoutRows[WindowRow].Height;", body)

    def test_animation_sound_dispatch_keeps_removal_before_kind_read(self) -> None:
        body = _free(17, "procedure PlayActorSoundWithRemovalChance(ActorIndex: Word);")
        self.assertIn("if Random(100) = 1 then", body)
        self.assertLess(body.index("RemoveActorSlot(ActorIndex);"), body.index("case Slots^[ActorIndex].Kind of"))
        for arm in ("21, 22:", "17: PlaySoundEffect(SoundHorn3);", "18: PlaySoundEffect(SoundEffect3Alias);", "19, 20: PlaySoundEffect(SoundHorn);"):
            self.assertIn(arm, body)
        self.assertIn("2: PlaySoundEffect(SoundEffect2Alias);", body)
        self.assertIn("  SoundEffect3Alias = 43;\n  SoundEffect2Alias = 44;", _unit("MAP"))

    def test_animation_allocator_keeps_native_bounds_and_reserved_entries(self) -> None:
        body = _free(17, "procedure InitializeAnimationSubsystem;")
        self.assertEqual(body.count("GetMem("), 9)
        self.assertIn("  LastMapTileIndex = 250;", _unit("MAP"))
        self.assertIn("for Index := 0 to MAP.LastMapTileIndex do\n    for GridRow := 0 to MAP.LastMapTileIndex do", body)
        self.assertIn("  LastActorSlotIndex = 1600;", _unit("MAP"))
        self.assertIn("for Index := 1 to LastActorSlotIndex do", body)
        self.assertIn("  LastReservedActorSlot = 35;", _unit("MAP"))
        self.assertIn("for Index := 1 to LastReservedActorSlot do\n    Slots^[Index].Kind := 6;", body)
        self.assertIn("for Index := 0 to LastActorSlotIndex do", body)
        self.assertIn("ActorSlotHighWater := ActorSlotHighWaterStart;", body)
        self.assertIn("  ActorSlotHighWaterStart = 47;", _unit("MAP"))
        self.assertLess(body.index("SpawnedWhaleCount := 0;"), body.index("LoadAnimationDataTables;"))

    def test_animation_release_preserves_all_sizes_and_order(self) -> None:
        body = _free(17, "procedure ReleaseAnimationSubsystem;")
        expected = ["FreeMem(Slots, SizeOf(MAP.TActorStates));",
                    "FreeMem(ActorSpriteMetricsTablePtr, SizeOf(TAnimationSpriteMetricsTable));",
                    "FreeMem(ActorFrameTable, SizeOf(MAP.TByteAnimationFrameTable));",
                    "FreeMem(PrimaryActorTileStateMap, TileGridBytes);",
                    "FreeMem(SecondaryActorTileStateMap, TileGridBytes);",
                    "FreeMem(MAP.TerrainTransitionsPtr, SizeOf(MAP.TTerrainTransitions));",
                    "FreeMem(ActorCoordinateFrameTablePtr, SizeOf(TCoordinateFrameBanks));",
                    "FreeMem(VisibleActorsPtr, SizeOf(MAP.TActorSortEntries));",
                    "FreeMem(CompactActorFrameTablePtr, SizeOf(TAnimationFrames));"]
        self.assertEqual([line.strip() for line in body.splitlines() if "FreeMem(" in line], expected)

    def test_end_window_hide_releases_both_existing_references(self) -> None:
        body = _method("TEndeform", "FormHide")
        self.assertIn("TObject(MAP.EndMenuResources.BackgroundBitmapPtr).Free;", body)
        self.assertIn("TObject(MAP.EndMenuResources.PressedButtonsBitmapPtr).Free;", body)
        self.assertIn("DATEN.RestoreWindowEnabledStates;", body)
        self.assertNotIn("var\n", body)

    def test_data_window_minimize_wrapper_uses_application(self) -> None:
        self.assertIn("Application.Minimize;", _free(4, "procedure TMainMinimizeButton.Activate;"))

    def test_data_window_guard_uses_existing_receiver_and_form_show(self) -> None:
        body = _free(4, "procedure TMainCloseButton.Activate;")
        self.assertIn("if PEndMenuQuitStateView(MAP.EndFormPtr)^.QuitInProgress = 0 then", body)


if __name__ == "__main__":
    unittest.main()
