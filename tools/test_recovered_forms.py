"""Checks for reconstructed background-form source emitted by the tree generator."""

import unittest
from pathlib import Path

import gen_tree


class RecoveredBackgroundMethodsTest(unittest.TestCase):
    def test_emits_callback_signature_and_three_original_bodies(self) -> None:
        methods = {"THintergrund": ("AppOnActivate", "FormCreate", "FormActivate", "backgroundimageClick")}
        handlers = {"THintergrund": {"FormCreate": "OnCreate", "FormActivate": "OnActivate", "backgroundimageClick": "OnClick"}}
        declarations, bodies = gen_tree.class_block(("THintergrund",), {}, methods, handlers)
        self.assertIn("procedure AppOnActivate(Sender: TObject);", declarations)
        self.assertIn("Application.OnActivate := AppOnActivate;", bodies)
        self.assertIn("  AppOnActivate(Sender);", bodies)
        self.assertIn("  FilmPanelClick(Sender);", bodies)
        self.assertEqual(handlers["THintergrund"]["FormActivate"], "OnActivate")

    def test_onclose_has_reference_action_for_every_wired_class(self) -> None:
        declarations, _ = gen_tree.class_block(("TOther",), {}, {"TOther": ("FormClose",)},
                                               {"TOther": {"FormClose": "OnClose"}})
        self.assertIn("procedure FormClose(Sender: TObject; var Action: TCloseAction);", declarations)

    def test_background_close_releases_nine_owned_references(self) -> None:
        source = gen_tree.unit_source("BACKGROU", 0, 16333, ("THintergrund",), "verified methods", ["Forms", "Classes"], ["MAP"],
                                      fields={}, methods={"THintergrund": ("FormClose",)},
                                      handlers={"THintergrund": {"FormClose": "OnClose"}})
        owner = gen_tree.unit_source("MAP", 22, 0, (), "shutdown reference owner", ["Classes"], [],
                                     fields={}, methods={}, handlers={})
        self.assertNotIn("ShutdownObjects: array", source)
        self.assertEqual(owner.count("ShutdownObjects: array[0..8] of TObject;"), 1)
        self.assertIn("ShutdownObjectCount = 9;", source)
        for index in range(9):
            self.assertIn(f"  ShutdownObjects[{index}].Free;", source)
        self.assertIn("  Action := caFree;", source)

    def test_four_minimal_close_handlers_set_free_action(self) -> None:
        for cls in ("TCreditform", "TLadenForm", "TPauseform", "TOptionenform"):
            with self.subTest(cls=cls):
                declarations, bodies = gen_tree.class_block((cls,), {}, {cls: ("FormClose",)},
                                                            {cls: {"FormClose": "OnClose"}})
                self.assertIn("var Action: TCloseAction", declarations)
                self.assertIn("  Action := caFree;", bodies)

    def test_main_form_close_has_four_private_references(self) -> None:
        fields = {"THauptschirm": (("Hauptbild", "TImage"), ("AnimationsTimer", "TTimer"))}
        declarations, bodies = gen_tree.class_block(("THauptschirm",), fields,
                                                   {"THauptschirm": ("FormClose",)},
                                                   {"THauptschirm": {"FormClose": "OnClose"}})
        names = ("CompassBitmap", "PressedCompassBitmap", "MinimizeBitmap", "PressedMinimizeBitmap")
        self.assertEqual(declarations.count(", ".join(names) + ": TObject;"), 1)
        self.assertLess(declarations.index("AnimationsTimer: TTimer;"), declarations.index("CompassBitmap,"))
        self.assertLess(declarations.index("CompassBitmap,"), declarations.index("published"))
        positions = [bodies.index(f"  {name}.Free;") for name in names]
        self.assertEqual(positions, sorted(positions))
        self.assertIn("  Action := caFree;", bodies)

    def test_main_form_minimize_uses_application_with_sender(self) -> None:
        declarations, bodies = gen_tree.class_block(("THauptschirm",), {},
                                                   {"THauptschirm": ("MinimizeButtonClick",)}, {})
        self.assertIn("procedure MinimizeButtonClick(Sender: TObject);", declarations)
        self.assertIn("  Application.Minimize;", bodies)

    def test_form_restore_enables_timer_before_restoring_height(self) -> None:
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[4]
                    if decl == "procedure ActivateMainWindowAfterStartup(Window: Pointer);")
        self.assertIn("DataVal.RestoreGameWindowsOnActivate := 1;", body)
        self.assertIn("TTimer(PMainWindowTimerView(Window)^.AnimationTimer).Enabled := True;", body)
        self.assertIn("TControl(Window).Height := MainControlLayoutRows[0].Height;", body)
        self.assertLess(body.index(".Enabled := True"), body.index(".Height :="))

    def test_main_form_show_restores_field_then_redraws(self) -> None:
        body = gen_tree._RECOVERED_METHOD_BODIES[("THauptschirm", "FormShow")]
        self.assertIn("^.TagBits := nil;", body)
        self.assertIn("Application.ProcessMessages;", body)
        self.assertLess(body.index("^.TagBits := SavedTagBits;"), body.index("DARSTELL.RenderFullMapView;"))
        self.assertNotIn("MainMenuItemIndex", body)

    def test_heading_mouse_down_records_double_click_and_relative_cursor(self) -> None:
        body = gen_tree._RECOVERED_METHOD_BODIES[("THauptschirm", "UeberschriftbildMouseDown")]
        self.assertIn("TitleDoubleClick := Byte(ssDouble in Shift);", body)
        self.assertIn("WinProcs.GetCursorPos(PDragOffsetPoint(@MAP.WindowDragOffset)^);", body)
        normalized = " ".join(body.split())
        self.assertIn("^.X - TControl(MAP.MainScreenFormPtr).Left;", normalized)
        self.assertIn("^.Y - TControl(MAP.MainScreenFormPtr).Top;", normalized)
        self.assertIn("TForm(MAP.MainScreenFormPtr).ClientHeight := 16;", body)

    def test_heading_mouse_move_keeps_signed_subtraction_before_clamping(self) -> None:
        body = gen_tree._RECOVERED_METHOD_BODIES[("THauptschirm", "UeberschriftbildMouseMove")]
        self.assertIn("if ssLeft in Shift then", body)
        self.assertIn("LongInt(Integer(MAP.DisplayWidth) - TControl(MAP.MainScreenFormPtr).Width)", body)
        self.assertIn("LongInt(Integer(MAP.DisplayHeight) - TControl(MAP.MainScreenFormPtr).Height)", body)
        self.assertEqual(body.count("GFX.MaxInt32(0, LongInt("), 2)
        self.assertEqual(body.count("Integer(GFX.MinInt32("), 2)

    def test_four_buffer_release_uses_single_pointer_owners_and_native_sizes(self) -> None:
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[4]
                    if decl == "procedure ReleaseCommonTextResources;")
        calls = ["FreeMem(UnresolvedBuffer, SizeOf(TUnresolvedCommonTextBuffer));", "FreeMem(MAP.SharedTextPointers.CommonCaptionsPtr, SizeOf(DATEN.TCommonMenuCaptions));",
                 "FreeMem(MAP.SharedTextPointers.CurrencyTextPtr, SizeOf(String));", "FreeMem(ContextHints, SizeOf(DATEN.TContextHintRows));"]
        self.assertEqual([line.strip() for line in body.splitlines() if "FreeMem(" in line], calls)
        self.assertIn("TUnresolvedCommonTextBuffer = array[0..1223] of Byte;", body)
        self.assertIn("ContextHintCount = 35;", gen_tree._MEASURED_TYPES[2])
        self.assertIn("TContextHintRows = array[0..ContextHintCount - 1] of string[30];", gen_tree._MEASURED_TYPES[2])
        owners = "\n".join(gen_tree._MEASURED_VARS.values())
        self.assertEqual(owners.count("UnresolvedBuffer: Pointer;"), 1)
        self.assertEqual(owners.count("ContextHints: Pointer;"), 1)

    def test_buffer_initialization_selects_sixth_pascal_string(self) -> None:
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[4]
                    if decl == "procedure InitializeCommonTextResources;")
        self.assertIn("GetMem(UnresolvedBuffer, SizeOf(TUnresolvedCommonTextBuffer));", body)
        self.assertIn("GetMem(ContextHints, SizeOf(DATEN.TContextHintRows));", body)
        self.assertIn("TCommonMenuCaptions = array[0..CommonMenuCaptionCount - 1] of string;", gen_tree._MEASURED_TYPES[2])
        self.assertIn("PCommonMenuCaptions = ^TCommonMenuCaptions;", gen_tree._MEASURED_TYPES[2])
        self.assertIn("GetMem(MAP.SharedTextPointers.CommonCaptionsPtr, SizeOf(DATEN.TCommonMenuCaptions));", body)
        self.assertIn("DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[5];", body)
        self.assertLess(body.index("LoadCommonTextResources;"), body.index("PCurrentCaption(MAP.SharedTextPointers.CurrencyTextPtr)^ :="))
        self.assertNotIn("Move(", body)

    def test_text_loader_preserves_blank_lines_capacities_and_stack_gap(self) -> None:
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[4]
                    if decl == "procedure LoadCommonTextResources;")
        self.assertIn("PContextHintRows = ^TContextHintRows;", gen_tree._MEASURED_TYPES[2])
        self.assertIn("ReadLn(TextFile, DATEN.PContextHintRows(ContextHints)^[HintIndex]);", body)
        self.assertIn("{$IFDEF ENGLISH}\n"
                      "  Assign(TextFile, PCommonTextPath(@MAP.UpgradeDirectoryPath)^ + 'Sonstige.txt');\n"
                      "{$ELSE}\n"
                      "  Assign(TextFile, PCommonTextPath(@MAP.TextFilesDirectory[0])^ + 'Sonstige.txt');\n"
                      "{$ENDIF}", body)
        self.assertIn("ContextHintCount = 35;", gen_tree._MEASURED_TYPES[2])
        self.assertIn("TContextHintRows = array[0..ContextHintCount - 1] of string[30];", gen_tree._MEASURED_TYPES[2])
        self.assertIn("ReadLn(TextFile, MAP.CurrencyDisplayState.Factor);", body)
        self.assertIn("for CaptionIndex := 0 to DATEN.CommonMenuCaptionCount - 1 do", body)
        self.assertIn("for HintIndex := 0 to DATEN.ContextHintCount - 1 do", body)
        self.assertEqual(body.count("ReadLn(TextFile);"), 3)
        self.assertIn("Reserved: Byte;", body)
        self.assertIn("{$I-}", body)
        self.assertTrue(body.endswith("{$I+}"))

    def test_common_menu_caption_views_share_target_counts_without_storage(self) -> None:
        types = gen_tree._MEASURED_TYPES[2]
        self.assertIn("{$IFDEF ENGLISH}\n  CommonMenuCaptionCount = 25;\n  FileMenuBoundsCount = 23;\n"
                           "{$ELSE}\n  CommonMenuCaptionCount = 24;\n  FileMenuBoundsCount = 21;\n{$ENDIF}", types)
        self.assertIn("EndMenuBoundsOffset = FileMenuBoundsCount * 8;", types)
        self.assertIn("TCommonMenuCaptions = array[0..CommonMenuCaptionCount - 1] of string;", types)
        self.assertIn("PCommonMenuCaptions = ^TCommonMenuCaptions;", types)
        file_menu = (Path(__file__).resolve().parent.parent / "src/main/DATMENU.PAS").read_text()
        self.assertIn("DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[24]", file_menu)
        self.assertNotIn("PFileMenuText", file_menu)
        self.assertIn("TFileMenuBoundsRows = array[0..DATEN.FileMenuBoundsCount - 1] of TFileMenuBounds;",
                      gen_tree._MEASURED_TYPES[8])

    def test_english_file_menu_consumers_use_coherent_native_regions(self) -> None:
        import re
        def variants(text):
            match = re.search(r"\{\$IFDEF ENGLISH\}\n(.*?)\n\{\$ELSE\}\n(.*?)\n\{\$ENDIF\}", text, re.S)
            self.assertIsNotNone(match)
            return match[1], match[2]
        def number(value):
            return int(value[1:], 16) if value.startswith("$") else int(value)
        down, main_down = variants(gen_tree._RECOVERED_METHOD_BODIES[("TDateimenue", "DateimenuebildMouseDown")])
        def hits(text):
            return [number(v) for v in re.findall(r"IsFileMenuRegionHit\(X, Y, (\$[0-9A-F]+|\d+)\)", text)]
        self.assertEqual(hits(down), [1, 20, 22, 18, 9, 11, 14, 16, 2])
        self.assertEqual(hits(main_down), [1, 18, 20, 16, 9, 11, 14, 2])
        up, main_up = variants(gen_tree._RECOVERED_METHOD_BODIES[("TDateimenue", "DateimenuebildMouseUp")])
        def regions(text):
            return [number(v) for v in re.findall(r"MAP\.FileMenuState\.PressedRegion = (\$[0-9A-F]+|\d+)", text)]
        self.assertEqual(regions(up), [1, 20, 22, 18, 9, 11, 14, 16, 2])
        self.assertEqual(regions(main_up), [1, 18, 20, 16, 9, 11, 14, 2])
        def redraws(text):
            return [number(v) for v in re.findall(r"RestoreFileMenuButton\((\$[0-9A-F]+|\d+),", text)]
        self.assertEqual(redraws(up), [1, 19, 21, 17, 8, 10, 13, 15])
        self.assertEqual(redraws(main_up), [1, 17, 19, 15, 8, 10, 13])
        self.assertIn("if IsFileMenuRegionHit(X, Y, 14) then DeleteSelectedMapFile(PFileMenuControlView(Pointer(Self))^);", up)
        delete = up[up.index("else if MAP.FileMenuState.PressedRegion = 14"):up.index("else if MAP.FileMenuState.PressedRegion = 16")]
        self.assertNotIn("MAP.FileMenuState.NameEntryAction", delete)
        self.assertNotIn("DeleteSelectedMapFile", main_up)
        self.assertIn("if IsFileMenuRegionHit(X, Y, 16) then DATEN.ReturnToStartMenu;", up)
        key_body = gen_tree._RECOVERED_METHOD_BODIES[("TDateimenue", "FormKeyDown")]
        guarded_delete = "{$IFDEF ENGLISH}\n      68: DeleteSelectedMapFile(PFileMenuControlView(Pointer(Self))^);\n{$ENDIF}"
        self.assertEqual(key_body.count(guarded_delete), 1)
        key = key_body.replace(guarded_delete, "      68: DeleteSelectedMapFile(PFileMenuControlView(Pointer(Self))^);")
        main_key = key_body.replace(guarded_delete, "")
        self.assertIn("68: DeleteSelectedMapFile(PFileMenuControlView(Pointer(Self))^);", key)
        self.assertLess(key.index("81:"), key.index("68:"))
        self.assertLess(key.index("68:"), key.index("78:"))
        self.assertNotIn("DeleteSelectedMapFile", main_key)
        expected = [(8, 7), (10, 8), (13, 24), (15, 9), (17, 10), (21, 3), (19, 4)]
        for symbol, call in (("RestoreFileMenuButton", "DrawFileMenuButtonCaption"), ("DrawPressedFileMenuButton", "DrawPressedFileMenuButtonCaption")):
            body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[8]
                        if decl.startswith("procedure " + symbol + "("))
            english, main = variants(body)
            cases = re.findall(r"(?m)^\s*(\d+):\s*" + call + r"\(RegionIndex,[^;]*?\^\[(\d+)\]", english)
            self.assertEqual([(int(a), int(b)) for a, b in cases], expected)
            self.assertNotIn("^[24]", main)
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[8]
                    if decl.startswith("procedure DrawFileMenuCaptions("))
        english, main = variants(body)
        calls = re.findall(r"DrawFileMenuButtonCaption\((\d+),[^;]*?\^\[(\d+)\]", english)
        self.assertEqual([(int(a), int(b)) for a, b in calls], expected)
        self.assertNotIn("^[24]", main)

    def test_cursor_compass_wrapper_initializes_four_slots_before_dispatch(self) -> None:
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[4]
                    if decl == "procedure ShowInfoBoxAtCursor(Window: Pointer);")
        self.assertIn("BAUMENU.ReadCursorMapCell(R);", body)
        self.assertIn("R[3] := Cursor.X - TControl(MAP.MainScreenFormPtr).Left;", body)
        self.assertIn("R[2] := Cursor.Y - TControl(MAP.MainScreenFormPtr).Top;", body)
        self.assertIn("PackedTile: LongInt absolute R;", body)
        self.assertIn("INFOBOXU.ShowInfoBoxByCursor(R[3], R[2], PackedTile, INFOBOXU.TInfoBoxState(MAP.InfoBoxFormPtr^));", body)

    def test_ending_drag_requires_mode_two_and_uses_its_own_geometry(self) -> None:
        body = gen_tree._RECOVERED_METHOD_BODIES[("TEndeform", "EndeImageMouseMove")]
        self.assertIn("if (MAP.EndMenuResources.PressedControlId = 2) and (ssLeft in Shift) then", body)
        self.assertIn("TControl(Self).Left :=", body)
        self.assertIn("TControl(Self).Top :=", body)
        self.assertNotIn("MAP.MainScreenFormPtr", body)
        self.assertEqual(body.count("GFX.MaxInt32(0, LongInt("), 2)

    def test_private_bounds_test_returns_boolean_with_signed_byte_index(self) -> None:
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[4]
                    if decl == "function PointInEndMenuRegion(X, Y: Integer; RegionIndex: ShortInt): Boolean;")
        source = (Path(__file__).resolve().parent.parent / "src/main/ENDE.PAS").read_text()
        implementation = source.split("\nimplementation\n", 1)[1]
        self.assertIn("TEndMenuBoundsRows = array[0..7] of TEndMenuBounds;", implementation)
        self.assertEqual(body.count("PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[RegionIndex]."), 4)
        self.assertIn("PointInEndMenuRegion := GFX.PointWithinBounds(X, Y,", body)

    def test_button_restore_draws_only_the_two_native_text_rows(self) -> None:
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[4]
                    if decl == "procedure RestoreReleasedEndMenuButton(ButtonIndex: ShortInt; Window: Pointer);")
        self.assertIn("RestoreEndMenuButtonBackground(ButtonIndex, @Window^);", body)
        self.assertIn("case ButtonIndex of", body)
        self.assertIn("^[3], @Window^);", body)
        self.assertIn("^[4], @Window^);", body)
        self.assertIn("  6:", body)
        self.assertIn("  4:", body)
        self.assertIn("procedure DrawReleasedEndMenuButtonCaption(ButtonIndex: ShortInt; Caption: string; Window: Pointer);",
                      [decl for decl, _, _ in gen_tree._RECOVERED_FREE_BODIES[4]])

    def test_heading_text_uses_main_image_and_borrowed_first_string(self) -> None:
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[4]
                    if decl == "procedure DrawMainWindowHeading(Window: Pointer);")
        self.assertIn("GFX.DrawBitmapText(PMainHeadingImageView(MAP.MainScreenFormPtr)^.Image, 1, 0, 1,", body)
        self.assertIn("MainControlLayoutRows[2].Width, 1, 1, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[0]);", body)
        self.assertNotIn("PMainHeadingImageView(Window)", body)

    def test_heading_reload_keeps_compiler_managed_string_expression(self) -> None:
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[4]
                    if decl == "procedure RestoreMainWindowImageStrips(Window: Pointer);")
        self.assertIn("GFX.RestoreInfoImageStrip(0, PMainImageStripView(Window)^.InfoStripControl.Width);", body)
        self.assertIn("GFX.RestoreStatusImageStrip(0, PMainImageStripView(Window)^.StatusStripControl.Width);", body)
        self.assertIn(".Heading.Picture.LoadFromFile(MAP.BitmapDirectory + 'menulei3.bmp');", body)
        self.assertNotIn("Far15CD", body)
        self.assertNotIn("Far164C", body)

    def test_message_helper_restores_only_the_saved_pointer_field(self) -> None:
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[4]
                    if decl == "procedure ToggleModeButtonFromKeyboard(ModeIndex: Byte);")
        self.assertIn("MAP.MainMenuItemIndex := Byte(ModeIndex);", body)
        self.assertIn("var SavedTagBits: Pointer;", body)
        self.assertLess(body.index("^.TagBits := nil;"), body.index("Application.ProcessMessages;"))
        self.assertLess(body.index("Application.ProcessMessages;"), body.index("^.TagBits := SavedTagBits;"))
        self.assertLess(body.index("^.TagBits := SavedTagBits;"), body.index("DATEN.ToggleSelectedModeButton;"))

    def test_keyboard_helper_uses_compiler_static_link(self) -> None:
        declaration = "procedure ScrollMapFromKeyboard(DeltaX, DeltaY: Integer);"
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[4]
                    if decl == declaration)
        self.assertIn(declaration, gen_tree._NESTED_FREE_DECLARATIONS[("THauptschirm", "FormKeyDown")])
        self.assertIn("Self.HasPointerShiftState = 0", body)
        self.assertIn("ScrollMainMapViewport(DeltaX, DeltaY, PMainWindowStateView(Self)^);", body)
        self.assertNotIn("SSeg", body)
        self.assertNotIn("MAP.MainScreenFormPtr", body)
        source = gen_tree.unit_source('SCHIRM', 4, 16212, ("THauptschirm",), "static-link ownership",
                                      ["Forms", "Classes", "Controls", "ExtCtrls", "Graphics"], ["MAP"],
                                      fields={}, methods={"THauptschirm": ("FormKeyDown",)},
                                      handlers={"THauptschirm": {"FormKeyDown": "OnKeyDown"}})
        interface, implementation = source.split("\nimplementation\n", 1)
        self.assertNotIn(declaration, interface)
        self.assertEqual(implementation.count(declaration), 1)
        self.assertLess(implementation.index("procedure THauptschirm.FormKeyDown"),
                        implementation.index(declaration))

    def test_sorted_animation_dispatch_has_byte_flag_and_native_frame(self) -> None:
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[17]
                    if decl == "procedure RenderSortedVisibleActors;")
        self.assertIn("if VisibleActorCount > 0 then", body)
        self.assertIn("for SortedIndex := 1 to VisibleActorCount do", body)
        self.assertIn(".Visible <> 0 then", body)
        self.assertIn("Byte(Slots^[VisibleActorsPtr^[SortedIndex].ActorIndex].SkipOcclusionAndTileCleanup = 0), 5, 2, 1)", "".join(body.splitlines()).replace("    ^", "^"))
        self.assertIn("Reserved: Word;", body)
        self.assertTrue(any(decl == ("procedure DrawSceneSprite(SpriteOrActorIndex: Word; TileX, TileY: Integer; "
                                     "DrawTerrainOcclusion: Byte;\n  UnusedSpriteWord: Word; "
                                     "SpriteSourceMode, FirstOcclusionIndex: Byte);")
                            for decl, _, _ in gen_tree._RECOVERED_FREE_BODIES[17]))

    def test_player_update_preserves_pointer_word_order(self) -> None:
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[4]
                    if decl == "procedure RotateMapAndRefreshCompass(Orientation: Byte);")
        self.assertIn("DATEN.SetMapOrientation(Byte(Orientation));", body)
        self.assertIn("KOMPASS.RefreshCompassModeSelection(INFOBOXU.TCompassStateView(MAP.CompassFormPtr^));", body)

    def test_main_move_uses_same_history_and_shift_presence_flag(self) -> None:
        _, body = gen_tree.class_block(("THauptschirm",), {},
                                     {"THauptschirm": ("HauptbildMouseMove",)}, {})
        self.assertIn("if Byte(Shift) = 0 then", body)
        self.assertIn("HasPointerShiftState := 0", body)
        self.assertIn("HasPointerShiftState := 1", body)
        self.assertIn("MAP.PointerInput.ShiftBits := Byte(Shift);", body)
        self.assertIn("BAUMENU.ClearMouseHistoryHold;", body)

    def test_button_move_keeps_history_gate_and_full_shift_byte(self) -> None:
        _, body = gen_tree.class_block(("THauptschirm",), {},
                                     {"THauptschirm": ("ButtonImageMouseMove",)}, {})
        self.assertIn(".ShiftBits := Byte(Shift);", body)
        self.assertIn("if MAP.HoldMouseHistory = 0 then", body)
        self.assertLess(body.index(".PreviousMouseY :="), body.index(".MouseY := Y;"))
        self.assertIn("BAUMENU.ClearMouseHistoryHold;", body)

    def test_corner_press_uses_compass_toggle_and_image(self) -> None:
        _, body = gen_tree.class_block(("THauptschirm",), {},
                                     {"THauptschirm": ("eckimageMouseDown",)}, {})
        expression = "ToggleSelectionAtPoint(X, Y, Pointer(eckimage), MainCompassToggle) <> 0"
        self.assertIn("".join(expression.split()), "".join(body.split()))
        self.assertIn("eckimage.Refresh;", body)

    def test_main_window_save_and_load_include_compass_selection(self) -> None:
        for operation in ("Write", "Read"):
            declaration = f"procedure {operation}MainWindowState(var Stream: File; var Window: TMainWindowStateView);"
            body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[4] if decl == declaration)
            self.assertIn(f"Block{operation}(Stream, THauptschirm(@Window).MainCompassToggle.Selected, 1);", body)

    def test_close_button_release_reuses_press_receiver(self) -> None:
        _, body = gen_tree.class_block(("THauptschirm",), {},
                                     {"THauptschirm": ("CloseBildMouseUp",)}, {})
        self.assertIn("MainCloseButton.HandleMouseUp(X, Y, Pointer(CloseBild))", body)
        self.assertIn("CloseBild.Refresh;", body)

    def test_close_button_press_uses_its_inline_receiver(self) -> None:
        _, body = gen_tree.class_block(("THauptschirm",), {},
                                     {"THauptschirm": ("CloseBildMouseDown",)}, {})
        self.assertIn("MainCloseButton.HandleMouseDown(X, Y, Pointer(CloseBild))", body)
        self.assertIn("CloseBild.Refresh;", body)

    def test_small_image_release_uses_paired_dispatch_slot(self) -> None:
        _, body = gen_tree.class_block(("THauptschirm",), {},
                                     {"THauptschirm": ("KleinbildMouseUp",)}, {})
        self.assertIn("MainMinimizeButton.HandleMouseUp(X, Y, Pointer(Kleinbild))", body)
        self.assertIn("Kleinbild.Refresh;", body)

    def test_animation_lookup_uses_integer_grid_reader_and_byte_result(self) -> None:
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[17]
                    if decl == "function GetRotatedTileVariant(TileX, TileY: Word): Byte;")
        self.assertIn("array[0..0, 0..18] of Byte", body)
        self.assertIn("PRotatedSlopeKindRows(SlopeRotationTablePtr)^[MapFacing, DUMMY.ReadBoundedTerrainSlopeKind(TileX, TileY)]",
                      " ".join(body.split()))

    def test_heading_release_restores_client_height_from_existing_span(self) -> None:
        _, body = gen_tree.class_block(("THauptschirm",), {},
                                     {"THauptschirm": ("UeberschriftbildMouseUp",)}, {})
        self.assertIn("if TitleDoubleClick = 0 then", body)
        self.assertIn("TForm(MAP.MainScreenFormPtr).ClientHeight := MainControlLayoutRows[0].Height;", body)

    def test_animation_sound_dispatch_keeps_removal_before_kind_read(self) -> None:
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[17]
                    if decl == "procedure PlayActorSoundWithRemovalChance(ActorIndex: Word);")
        self.assertIn("if Random(100) = 1 then", body)
        self.assertLess(body.index("RemoveActorSlot(ActorIndex);"), body.index("case Slots^[ActorIndex].Kind of"))
        for arm in ("21, 22:", "17: PlaySoundEffect(4);", "18: PlaySoundEffect(43);", "19, 20: PlaySoundEffect(3);"):
            self.assertIn(arm, body)

    def test_animation_allocator_keeps_native_bounds_and_reserved_entries(self) -> None:
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[17]
                    if decl == "procedure InitializeAnimationSubsystem;")
        self.assertEqual(body.count("GetMem("), 9)
        self.assertIn("LastMapTileIndex = 250;", body)
        self.assertIn("for Index := 0 to LastMapTileIndex do\n    for GridColumn := 0 to LastMapTileIndex do", body)
        self.assertIn("LastActorSlotIndex = 1600;", body)
        self.assertIn("for Index := 1 to LastActorSlotIndex do", body)
        self.assertIn("LastReservedActorSlot = 35;", body)
        self.assertIn("for Index := 1 to LastReservedActorSlot do\n    Slots^[Index].Kind := 6;", body)
        self.assertIn("for Index := 0 to LastActorSlotIndex do", body)
        self.assertIn("ActorSlotHighWater := 47;", body)
        self.assertLess(body.index("SpawnedKind2Count := 0;"), body.index("LoadAnimationDataTables;"))

    def test_animation_release_preserves_all_sizes_and_order(self) -> None:
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[17]
                    if decl == "procedure ReleaseAnimationSubsystem;")
        expected = ["FreeMem(Slots, SizeOf(MAP.TActorStates));",
                    "FreeMem(ActorSpriteMetricsTablePtr, SizeOf(TAnimationSpriteMetricsTable));",
                    "FreeMem(ActorFrameTable, SizeOf(MAP.TByteAnimationFrameTable));",
                    "FreeMem(PrimaryActorTileStateMap, TerrainGridBytes);",
                    "FreeMem(SecondaryActorTileStateMap, TerrainGridBytes);",
                    "FreeMem(MAP.TerrainTransitionsPtr, SizeOf(MAP.TTerrainTransitions));",
                    "FreeMem(ActorCoordinateFrameTablePtr, SizeOf(TCoordinateFrameBanks));",
                    "FreeMem(VisibleActorsPtr, SizeOf(MAP.TActorSortEntries));",
                    "FreeMem(CompactActorFrameTablePtr, SizeOf(TAnimationFrames));"]
        self.assertEqual([line.strip() for line in body.splitlines() if "FreeMem(" in line], expected)

    def test_end_window_hide_releases_both_existing_references(self) -> None:
        _, bodies = gen_tree.class_block(("TEndeform",), {},
                                        {"TEndeform": ("FormHide",)}, {})
        self.assertIn("PEndMenuBitmapObjectSlot(@MAP.EndMenuResources.BackgroundBitmapPtr)^.Free;", bodies)
        self.assertIn("PEndMenuBitmapObjectSlot(@MAP.EndMenuResources.PressedButtonsBitmapPtr)^.Free;", bodies)
        self.assertIn("DATEN.RestoreWindowEnabledStates;", bodies)
        self.assertNotIn("var\n", bodies)

    def test_data_window_minimize_wrapper_uses_application(self) -> None:
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[4]
                    if decl == "procedure TMainMinimizeButton.Activate;")
        self.assertIn("Application.Minimize;", body)

    def test_data_window_guard_uses_existing_receiver_and_form_show(self) -> None:
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[4]
                    if decl == "procedure TMainCloseButton.Activate;")
        self.assertIn("if PEndMenuQuitStateView(MAP.EndFormPtr)^.QuitInProgress = 0 then", body)
        self.assertIn("TForm(MAP.EndFormPtr).Show;", body)

    def test_animation_dispatch_wrapper_preserves_state_pair_and_result(self) -> None:
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[17]
                    if decl == "function TrySpawnOriginLinkedActor(OriginPosition: LongInt; SpawnY, SpawnX, ActorKind: Word): Boolean;")
        self.assertIn("SpawnOriginPosition: LongInt absolute SpawnOriginLowWord;", (gen_tree.REPO / "src/main/MAP.PAS").read_text())
        self.assertIn("MAP.SpawnOriginPosition := OriginPosition;", body)
        self.assertIn("SpawnActorAtPosition(MAP.PLongIntValue(@SpawnX)^, ActorKind);", body)
        self.assertIn("if SpawnOriginLowWord = UnassignedSpawnOrigin then", body)
        self.assertIn("UnassignedSpawnOrigin = $FFFF;", (gen_tree.REPO / "src/main/MAP.PAS").read_text())
        self.assertIn("TrySpawnOriginLinkedActor := True", body)
        self.assertIn("TrySpawnOriginLinkedActor := False", body)

    def test_animation_initializer_has_native_extent_and_exit(self) -> None:
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[17]
                    if decl == "procedure SpawnFloatingValueIndicator(Position, Value: LongInt);")
        self.assertIn("for ActorIndex := 36 to 46 do", body)
        self.assertIn("if Slots^[ActorIndex].Kind = 0 then", body)
        self.assertIn("PActorStates(Slots)^[ActorIndex].Position := Position;", body)
        self.assertIn("PActorStates(Slots)^[ActorIndex].KindSpecificValue := Value;", body)
        self.assertIn("ActorIndex := 46;", body)

    def test_animation_sort_writer_preserves_key_span(self) -> None:
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[17]
                    if decl == "procedure RecordActorSortEntry(ActorIndex: Word);")
        self.assertIn("VisibleActorsPtr^[VisibleActorCount].ActorIndex := ActorIndex;", body)
        self.assertIn("VisibleActorsPtr^[VisibleActorCount].Key := MAP.SpriteBackgroundScratch.ScreenY;", body)

    def test_main_button_click_forwards_to_data_handler(self) -> None:
        _, bodies = gen_tree.class_block(("THauptschirm",), {},
                                        {"THauptschirm": ("ButtonImageClick",)}, {})
        self.assertIn("  HandleModeButtonClick;", bodies)

    def test_original_empty_callbacks_are_recorded_as_recovered(self) -> None:
        callbacks = [("THauptschirm", "InselboxOkbuttonClick"), ("THauptschirm", "GlobalboxOkbuttonClick"),
                     ("TFernseher", "FormShow"), ("TStartform", "SprachButtonClick"),
                     ("TOptionenform", "FormShow"), ("TOptionenform", "FormHide")]
        for cls, method in callbacks:
            with self.subTest(cls=cls, method=method):
                self.assertEqual(gen_tree._RECOVERED_METHOD_BODIES[(cls, method)], "")
                declarations, bodies = gen_tree.class_block((cls,), {}, {cls: (method,)}, {})
                self.assertIn(f"procedure {method}(Sender: TObject);", declarations)
                self.assertNotIn("  Action :=", bodies)

    def test_fernseher_mouse_forwards_xy_to_callees(self) -> None:
        self.assertEqual(gen_tree._RECOVERED_METHOD_BODIES[("TFernseher", "tvimageMouseDown")], "  HandleMonitorImageMouseDown(X, Y);")
        self.assertEqual(gen_tree._RECOVERED_METHOD_BODIES[("TFernseher", "tvimageMouseUp")], "  HandleMonitorImageMouseUp(X, Y);")
        _, bodies = gen_tree.class_block(("TFernseher",), {}, {"TFernseher": ("tvimageMouseDown", "tvimageMouseUp")}, {})
        self.assertIn("  HandleMonitorImageMouseDown(X, Y);", bodies)
        self.assertIn("  HandleMonitorImageMouseUp(X, Y);", bodies)

    def test_tvleiimage_mouse_up_outer_else_truth_table(self) -> None:
        # Native 9:2922: cmp Self+0x190, je XY; cmp Self+0x19B, jne done; SetHeight(saved word); jmp done; XY. OUTER false => XY, OUTER true + INNER false => Height restore, OUTER true + INNER true => nothing. else must bind outer, so generator emits outer begin/end. Height:= is TControl.SetHeight proven lane03 (34B13, virtual, retf 6), replacing old Far17E1 proxy.
        _, bodies = gen_tree.class_block(("TFernseher",), {}, {"TFernseher": ("tvleiimageMouseUp",)}, {})
        self.assertIn("if PTVDragStateView(Self)^.Dragging <> 0 then\n  begin", bodies)
        self.assertIn("if PTVDragStateView(Self)^.Collapsed = 0 then", bodies)
        self.assertIn("Height := PTVDragStateView(Self)^.ExpandedHeight;", bodies)
        self.assertNotIn("Far17E1", bodies)
        self.assertIn("end\n  else\n    HandleMonitorTitleMouseUp(X, Y);", bodies)

    def test_tvleiimage_mouse_down_getcursorpos_and_bounds(self) -> None:
        # Native 9:288F: Self+190:=0; signed X>=16, X<=Self+22, Y>=0, Y<$10 then Self+190:=1, GetCursorPos(Self+191), subtract Self+1E/+20, guarded save Self+24 to Self+199 then Height:=16, Shift 0x40 (ssDouble) sets Self+19B; else HandleMonitorTitleMouseDown(X,Y). USER ordinal 17 proven GetCursorPos via Wine user.exe16.spec + winuser.h.
        _, bodies = gen_tree.class_block(("TFernseher",), {}, {"TFernseher": ("tvleiimageMouseDown",)}, {})
        self.assertIn("if (X >= 16) and (X <= PTVDragStateView(Self)^.WindowWidth) and (Y >= 0) and (Y < 16) then", bodies)
        self.assertIn("WinProcs.GetCursorPos(PTVDragStateView(Self)^.Anchor);", bodies)
        self.assertIn("PTVDragStateView(Self)^.Collapsed := Byte(ssDouble in Shift);", bodies)
        self.assertIn("end\n  else\n    HandleMonitorTitleMouseDown(X, Y);", bodies)
        self.assertIn("Height := 16;", bodies)
        self.assertIn("PTVDragStateView(Self)^.ExpandedHeight := PTVDragStateView(Self)^.WindowHeight;", bodies)

    def test_global_info_click_calls_native_far_noop(self) -> None:
        declarations, bodies = gen_tree.class_block(("THauptschirm",), {},
                                                   {"THauptschirm": ("InfoboxGlobalbuttonClick",)}, {})
        self.assertNotIn("procedure GlobalInfo;", declarations)
        self.assertIn("procedure InfoboxGlobalbuttonClick(Sender: TObject);", declarations)
        self.assertIn("  GlobalInfoButtonHook(Pointer(Self)^);", bodies)
        self.assertNotIn("procedure THauptschirm.GlobalInfo;", bodies)

    def test_money_mousemove_preserves_unused_two_byte_frame(self) -> None:
        cls, method = "TGeldmenuform", "MenuImageMouseMove"
        declarations, bodies = gen_tree.class_block((cls,), {}, {cls: (method,)},
                                                   {cls: {method: "OnMouseMove"}})
        self.assertEqual(gen_tree._RECOVERED_METHOD_BODIES[(cls, method)], "")
        self.assertIn("Shift: TShiftState; X, Y: Integer", declarations)
        self.assertIn("var Reserved: Integer;\nbegin\nend;", bodies)

    def test_information_form_is_created_with_the_reconstructed_name(self) -> None:
        self.assertIn("TInfobox2", gen_tree.FORM_ORDER)
        self.assertEqual(gen_tree.segment_of_class("TInfobox2"), 7)
        self.assertEqual(gen_tree.form_variable("TInfobox2"), "FInfobox2")
        self.assertIn("Application.CreateForm(TInfobox2, MAP.InfoBoxFormPtr);", gen_tree.program_source())

    def test_information_box_mouse_down_keeps_event_signature(self) -> None:
        cls, method = "TInfobox2", "InfoimageMouseDown"
        declarations, bodies = gen_tree.class_block((cls,), {}, {cls: (method,)}, {})
        self.assertIn("    Infoimage: TImage;", declarations)
        self.assertIn("procedure InfoimageMouseDown(Sender: TObject;", declarations)
        self.assertIn("Button: TMouseButton; Shift: TShiftState; X, Y: Integer);", declarations)
        self.assertIn("procedure TInfobox2.InfoimageMouseDown(Sender: TObject;", bodies)

    def test_grid_readers_emit_integer_guards(self) -> None:
        source = gen_tree.unit_source("BACKGROU", 0, 16333, ("THintergrund",), "verified methods", ["Forms", "Classes"], ["MAP"],
                                      fields={}, methods={"THintergrund": ("FormCreate",)},
                                      handlers={"THintergrund": {"FormCreate": "OnCreate"}})
        self.assertIn("function ReadBoundedTileVisualVariant(TileX, TileY: Integer): Integer;", source)
        self.assertIn("ReadBoundedTileVisualVariant := TileVisualVariantMap^[TileX, TileY]", source)
        self.assertIn("function ReadBoundedTileOwnerId(TileX, TileY: Integer): Integer;", source)
        self.assertIn("ReadBoundedTileOwnerId := TileOwnerIdMap^[TileX, TileY]", source)

    def test_unrecovered_body_stays_a_stub(self) -> None:
        _, bodies = gen_tree.class_block(("TOther",), {}, {"TOther": ("FormCreate",)}, {})
        self.assertEqual(bodies, "\nprocedure TOther.FormCreate;\nbegin\nend;\n")


if __name__ == "__main__":
    unittest.main()
