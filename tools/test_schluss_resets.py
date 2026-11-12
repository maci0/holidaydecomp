"""Source/storage contracts for the small SCHLUSS list resets."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


class SchlussResetTest(unittest.TestCase):
    def test_reset_reuses_map_storage(self):
        text = (ROOT / "src/main/SCHLUSS.PAS").read_text()
        for offset, head, count in (("19AC", "6F10", "6F1A"), ("19BE", "6F14", "6F1C"), ("19D0", "6F08", "6F18")):
            with self.subTest(offset=offset):
                self.assertIn(
                    f"procedure Proc13_{offset};\nvar\n"
                    f"  Head: Pointer absolute MAP.W{head};\nbegin\n"
                    f"  Head := nil;\n  MAP.W{count} := 0;\nend;", text)

    def test_key_handler_forwards_self(self):
        text = (ROOT / "src/main/SCHLUSS.PAS").read_text()
        self.assertIn(
            "procedure TSchlussform.FormKeyDown(Sender: TObject; var Key: Word; "
            "Shift: TShiftState);\nbegin\n  Proc13_17AD(@PSlot13(Self)^);\nend;", text)

    @unittest.skipUnless((ROOT / "original/holiday.exe").is_file()
                         and (ROOT / "bin/main/HOLIDAY.EXE").is_file(),
                         "local native images required")
    def test_key_handler_complete_non_call_bytes(self):
        import decompile
        native = decompile.Image(ROOT / "original/holiday.exe")
        built = decompile.Image(ROOT / "bin/main/HOLIDAY.EXE")
        matches = [(segment, offset) for segment in built.segments
                   for name, offset in decompile.published_methods(segment, "TSchlussform")
                   if name == "FormKeyDown"]
        self.assertEqual(len(matches), 1)
        segment, offset = matches[0]
        expected = native.segments[13].at(0x198A, 17)
        actual = segment.at(offset, 17)
        self.assertEqual(bytes(v for i, v in enumerate(expected) if i not in range(9, 13)),
                         bytes(v for i, v in enumerate(actual) if i not in range(9, 13)))
        self.assertEqual(decompile.internal_call_address_targets(native)[(13, 0x1992)],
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
        row = next(r for r in gen_tree._RECOVERED_FREE_BODIES[13] if "Proc13_023A(" in r[0])
        self.assertTrue(gen_tree._near(row[2]))
        source = (ROOT / "src/main/SCHLUSS.PAS").read_text()
        interface, implementation = source.split("\nimplementation\n", 1)
        self.assertNotIn("procedure Proc13_023A(", interface)
        declaration = "procedure Proc13_023A(P: Pointer; N, ParentFrame: Word);"
        self.assertIn(declaration, implementation)
        prefix = implementation[:implementation.index(declaration)]
        self.assertEqual(prefix.rsplit("{$F", 1)[-1][:1], "-")
        self.assertNotIn("Far2A0", source)
