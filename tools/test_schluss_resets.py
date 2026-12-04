"""Source/storage contracts for the small SCHLUSS list resets."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


class SchlussResetTest(unittest.TestCase):
    def test_reset_reuses_map_storage(self):
        text = (ROOT / "src/main/SCHLUSS.PAS").read_text()
        for name, head, count in (
            ("ResetFirstRegionChildList", "FirstRegionChildHeadOffset", "FirstRegionChildCount"),
            ("ResetSecondRegionChildList", "SecondRegionChildHeadOffset", "SecondRegionChildCount"),
            ("ResetPlacementList", "PlacementHeadOffset", "PlacementNodeCount"),
        ):
            with self.subTest(name=name):
                self.assertIn(
                    f"procedure {name};\nvar\n"
                    f"  Head: Pointer absolute MAP.{head};\nbegin\n"
                    f"  Head := nil;\n  MAP.{count} := 0;\nend;", text)

    def test_key_handler_forwards_self(self):
        text = (ROOT / "src/main/SCHLUSS.PAS").read_text()
        self.assertIn(
            "procedure TSchlussform.FormKeyDown(Sender: TObject; var Key: Word; "
            "Shift: TShiftState);\nbegin\n  FinishEndingMovie(PEndingWindowView(Self)^);\nend;", text)

    @unittest.skipUnless((ROOT / "original/holiday.exe").is_file()
                         and (ROOT / "bin/main/HOLIDAY.EXE").is_file(),
                         "local native images required")
    def test_key_handler_complete_non_call_bytes(self):
        import decompile
        native = decompile.Image(ROOT / "original/holiday.exe")
        built = decompile.Image(ROOT / "bin/main/HOLIDAY.EXE")
        for method, start in (("FormKeyDown", 0x198A), ("Panel1Click", 0x199B)):
            with self.subTest(method=method):
                matches = [(segment, offset) for segment in built.segments
                           for name, offset in decompile.published_methods(segment, "TSchlussform")
                           if name == method]
                self.assertEqual(len(matches), 1)
                segment, offset = matches[0]
                expected = native.segments[13].at(start, 17)
                actual = segment.at(offset, 17)
                self.assertEqual(bytes(v for i, v in enumerate(expected) if i not in range(9, 13)),
                                 bytes(v for i, v in enumerate(actual) if i not in range(9, 13)))
                self.assertEqual(decompile.internal_call_address_targets(native)[(13, start + 8)],
                                 (13, 0x17AD))

    @unittest.skipUnless((ROOT / "original/holiday.exe").is_file(),
                         "local reference required")
    def test_disposal_uses_native_allocator_contract(self):
        import decompile
        native = decompile.Image(ROOT / "original/holiday.exe")
        fixups = decompile.internal_call_address_targets(native)
        for start, size, call, allocation, next_field in ((0x2435, 68, 0x245E, 44, 8), (0x2479, 68, 0x24A2, 27, 8), (0x24BD, 68, 0x24E6, 13, 9), (0x2CE9, 96, 0x2D33, 868, 864), (0x2501, 72, 0x252E, 8, 4), (0x2549, 72, 0x2576, 8, 4)):
            with self.subTest(start=start):
                self.assertEqual(fixups[(13, call)], (33, 0x19C))
                body = list(decompile.engine().disasm(native.segments[13].at(start, size), start))
                self.assertTrue(any(i.mnemonic == "push" and i.operands[0].type == 2
                                    and i.operands[0].imm == allocation for i in body))
                self.assertTrue(any(i.mnemonic == "mov" and i.disp == next_field for i in body))

    @unittest.skipUnless((ROOT / "original/holiday.exe").is_file(), "local reference required")
    def test_line_skip_preserves_the_native_near_frame(self):
        import decompile
        import gen_tree
        from capstone.x86_const import X86_OP_MEM, X86_REG_BP
        native = decompile.Image(ROOT / "original/holiday.exe")
        body = list(decompile.engine().disasm(native.segments[13].at(0x023A, 48), 0x023A))
        self.assertEqual(body[-1].mnemonic, "ret")
        self.assertEqual(body[-1].operands[0].imm, 8)
        self.assertFalse(any(o.type == X86_OP_MEM and o.mem.base == X86_REG_BP and o.mem.disp == 4
                             for i in body for o in i.operands))
        row = next(r for r in gen_tree._RECOVERED_FREE_BODIES[13] if "SkipEndingTextLines(" in r[0])
        self.assertTrue(gen_tree._near(row[2]))
        source = (ROOT / "src/main/SCHLUSS.PAS").read_text()
        interface, implementation = source.split("\nimplementation\n", 1)
        self.assertNotIn("procedure SkipEndingTextLines(", interface)
        declaration = "procedure SkipEndingTextLines(Stream:Pointer;LineCount:Word);"
        self.assertIn(declaration, implementation)
        self.assertGreater(implementation.index(declaration),
                           implementation.index("procedure LoadEndingText(var Window:TEndingWindowView);"))
        prefix = implementation[:implementation.index(declaration)]
        self.assertEqual(prefix.rsplit("{$F", 1)[-1][:1], "-")
        caller = list(decompile.engine().disasm(native.segments[13].at(0x0288, 1783), 0x0288))
        calls = [k for k, i in enumerate(caller)
                 if i.mnemonic == "call" and i.operands[0].imm == 0x023A]
        self.assertTrue(calls)
        self.assertTrue(all(caller[k - 1].mnemonic == "push" and caller[k - 1].op_str == "bp"
                            for k in calls))
        self.assertNotIn("Far2A0", source)

    @unittest.skipUnless((ROOT / "original/holiday.exe").is_file(), "local reference required")
    def test_stored_slots_use_the_native_coordinate_pair(self):
        import decompile
        native = decompile.Image(ROOT / "original/holiday.exe")
        source = (ROOT / "src/main/SCHLUSS.PAS").read_text()
        self.assertIn("AuxiliaryTilePositions: array[1..5] of GFX.TMapPoint;", source)
        first = next(decompile.engine().disasm(native.segments[15].at(0x2704, 4), 0x2704))
        second = next(decompile.engine().disasm(native.segments[15].at(0x2708, 4), 0x2708))
        self.assertEqual((first.mnemonic, second.mnemonic), ("push", "push"))
        self.assertEqual((first.disp, second.disp), (0x15, 0x13))
        self.assertEqual((first.operands[0].size, second.operands[0].size), (2, 2))
        callee = list(decompile.engine().disasm(native.segments[2].at(0x122F, 111), 0x122F))
        self.assertEqual(callee[2].mnemonic, "mov")
        self.assertEqual(callee[2].disp, 8)
        self.assertEqual(callee[3].mnemonic, "imul")
        self.assertEqual(callee[3].disp, 6)
        self.assertEqual(callee[3].operands[-1].imm, 251)
        self.assertEqual(callee[-1].mnemonic, "retf")
        self.assertEqual(callee[-1].operands[0].imm, 4)

    @unittest.skipUnless((ROOT / "original/holiday.exe").is_file()
                         and (ROOT / "bin/main/HOLIDAY.EXE").is_file(),
                         "local native images required")
    def test_mouse_dispatch_complete_operands(self):
        import decompile
        native = decompile.Image(ROOT / "original/holiday.exe")
        built = decompile.Image(ROOT / "bin/main/HOLIDAY.EXE")
        targets = decompile.internal_call_address_targets(built)
        for method, start in (("BildMouseDown", 0x1613), ("BildMouseUp", 0x16E0)):
            with self.subTest(method=method):
                matches = [(seg, off) for seg in built.segments
                           for name, off in decompile.published_methods(seg, "TSchlussform")
                           if name == method]
                self.assertEqual(len(matches), 1)
                seg, off = matches[0]
                expected = native.segments[13].at(start, 205)
                actual = seg.at(off, 205)
                mask = set(range(197, 201))
                self.assertEqual(bytes(v for k, v in enumerate(expected) if k not in mask),
                                 bytes(v for k, v in enumerate(actual) if k not in mask))
                # Keep virtual slot/field operands exact; resolve the one direct call too.
                target_seg, target_off = targets[(seg.index, off + 196)]
                self.assertEqual(built.segments[target_seg].at(target_off, 19),
                                 native.segments[29].at(0x22C6, 19))

    @unittest.skipUnless((ROOT / "original/holiday.exe").is_file()
                         and (ROOT / "bin/main/HOLIDAY.EXE").is_file(),
                         "local native images required")
    def test_timer_preserves_full_media_control_and_literals(self):
        import decompile
        from capstone.x86_const import X86_OP_IMM
        native = decompile.Image(ROOT / "original/holiday.exe")
        built = decompile.Image(ROOT / "bin/main/HOLIDAY.EXE")
        matches = [(seg, off) for seg in built.segments
                   for name, off in decompile.published_methods(seg, "TSchlussform")
                   if name == "Timer1Timer"]
        self.assertEqual(len(matches), 1)
        seg, off = matches[0]
        expected = native.segments[13].at(0x187F, 267)
        actual = seg.at(off, 267)
        mask = {144, 145, 154, 155, 192, 193, 202, 203}
        for ins in decompile.engine().disasm(expected, 0x187F):
            if ins.mnemonic == "lcall" and all(o.type == X86_OP_IMM for o in ins.operands):
                mask.update(range(ins.address - 0x187F + 1, ins.address - 0x187F + ins.size))
        self.assertEqual(len(expected) - len(mask), 203)
        self.assertEqual(bytes(v for k, v in enumerate(expected) if k not in mask),
                         bytes(v for k, v in enumerate(actual) if k not in mask))
        for relative in (153, 201):
            ins = next(decompile.engine().disasm(seg.at(off + relative, 3), off + relative))
            self.assertEqual(ins.mnemonic, "mov")
            self.assertEqual(seg.at(ins.operands[1].imm, 13),
                             native.segments[13].at(0x1872, 13))
