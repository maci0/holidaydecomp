"""Check table views against the native index domain and their storage backing."""
import re
import unittest
from pathlib import Path
from rebrew.metadata.functions import load_metadata

ROOT = Path(__file__).resolve().parent.parent


class Seg15ViewTest(unittest.TestCase):
    def test_player_eight_fits_the_existing_storage(self):
        text = (ROOT / "src/main/WORLDOBJ.PAS").read_text()
        implementation = text.split("\nimplementation\n", 1)[1]
        owner = (ROOT / "src/main/MAP.PAS").read_text()
        backing = int(re.search(r"ActorLedgerAndWaveStorage: array\[0\.\.(\d+)\]", owner)[1]) + 1
        for name, address, view, field in (
                ("014C", 0x6F8C, "TActorClassZeroCountView", "Counts"),
                ("0172", 0x6F8C, "TActorClassZeroCountView", "Counts"),
                ("057A", 0x6F4C, "TActorLoanBalanceView", "Balances"),
                ("05A0", 0x6F6C, "TActorLoanChargeView", "Charges")):
            with self.subTest(name=name):
                symbol = load_metadata(ROOT)["MAIN", 0xF0000 + int(name, 16)]["symbol"]
                routine = re.search(rf"(?:function|procedure) {re.escape(symbol)}[^\n]+;(.*?)\nbegin\b",
                                    implementation, re.DOTALL)
                self.assertIsNotNone(routine)
                self.assertRegex(routine[1], rf"\b{re.escape(view)} absolute MAP\.ActorLedgerAndWaveStorage")
                pattern = (rf"{re.escape(view)} = packed record\s+"
                           r"Opaque: array\[0\.\.(\$[0-9A-F]+|\d+)\] of Byte;\s+"
                           rf"{re.escape(field)}: array\[(\d+)\.\.(\d+)\] of LongInt;")
                match = re.search(pattern, text)
                self.assertIsNotNone(match)
                bound = match[1]
                prefix = int(bound[1:], 16) + 1 if bound.startswith("$") else int(bound) + 1
                lower, upper = int(match[2]), int(match[3])
                self.assertLessEqual(lower, 0)
                self.assertGreaterEqual(upper, 8)
                self.assertEqual(0x6F30 + prefix - lower * 4, address)
                self.assertLessEqual(prefix + (upper - lower + 1) * 4, backing)

    @unittest.skipUnless((ROOT / "original/holiday.exe").is_file(), "local reference required")
    def test_native_setter_caller_includes_player_eight(self):
        import decompile
        native = decompile.Image(ROOT / "original/holiday.exe")
        instruction = next(decompile.engine().disasm(native.segments[1].at(0x2E6D, 5), 0x2E6D))
        self.assertEqual(instruction.mnemonic, "cmp")
        self.assertEqual(instruction.operands[-1].imm, 8)

    @unittest.skipUnless((ROOT / "original/holiday.exe").is_file(), "local reference required")
    def test_tile_gate_uses_the_native_map_slot(self):
        import decompile
        source = (ROOT / "src/main/WORLDOBJ.PAS").read_text()
        start = source.index("procedure RemoveLinkedActorsForSelectedKinds(")
        used = re.search(r"case MAP\.(\w+)\^\[TileX, TileY\]", source[start:])[1]
        owner = (ROOT / "src/main/MAP.PAS").read_text()
        block = owner[owner.index("  TerrainHeightMap: PTileByteGrid;"):owner.index("  TileVisualVariantMap: PTileByteGrid;")]
        names = re.findall(r"(\w+): PTileByteGrid;", block)
        self.assertIn(used, names)
        native = decompile.Image(ROOT / "original/holiday.exe")
        anchor = next(decompile.engine().disasm(native.segments[6].at(0x1ED7, 4), 0x1ED7))
        self.assertEqual(anchor.mnemonic, "les")
        self.assertEqual(anchor.disp, 0x550C)
        self.assertIn("case TerrainSlopeKindMap^[TileX, TileY]", (ROOT / "src/main/GFX.PAS").read_text())
        gate = list(decompile.engine().disasm(native.segments[15].at(0x273A, 53), 0x273A))
        slot = next(i.disp for i in gate if i.mnemonic == "les")
        self.assertEqual(anchor.disp - 4 * (names.index("TerrainSlopeKindMap") - names.index(used)), slot)

    def test_generated_helpers_keep_the_native_near_scope(self):
        import gen_tree
        source = (ROOT / "src/main/WORLDOBJ.PAS").read_text()
        interface, implementation = source.split("\nimplementation\n", 1)
        for offset in (0x04CE, 0x075F, 0x08B2, 0x0903, 0x0918, 0x09E1, 0x15D9, 0x1A66, 0x1B5E, 0x267E, 0x273A, 0x276F):
            symbol = load_metadata(ROOT)["MAIN", 0xF0000 + offset]["symbol"]
            row = next(r for r in gen_tree._RECOVERED_FREE_BODIES[15] if symbol + "(" in r[0] or symbol + ";" in r[0])
            with self.subTest(symbol=symbol):
                self.assertTrue(gen_tree._near(row[2]))
                self.assertNotRegex(interface, rf"\bprocedure {symbol}\b")
                prefix = implementation[:implementation.index("procedure " + symbol)]
                self.assertEqual(re.findall(r"\{\$F([+-])\}", prefix)[-1], "-")

    @unittest.skipUnless((ROOT / "original/holiday.exe").is_file(), "local reference required")
    def test_scalar_signatures_keep_native_argument_widths(self):
        import decompile
        from capstone.x86_const import X86_OP_MEM, X86_REG_BP
        native = decompile.Image(ROOT / "original/holiday.exe")
        source = (ROOT / "src/main/WORLDOBJ.PAS").read_text()
        cases = ((0x01E7, 639, "procedure AdjustActorBalance(Amount: LongInt; Actor: Byte);",
                  {(6, 1), (8, 2), (10, 2)}, 6),
                 (0x1D21, 200,
                  "procedure PlaceConstruction(Position: LongInt; Kind, Actor, CategoryIndex: Byte; Amount: LongInt);",
                  {(6, 2), (8, 2), (10, 1), (12, 1), (14, 1), (16, 2), (18, 2)}, 14))
        for start, size, declaration, expected, cleanup in cases:
            with self.subTest(start=start):
                self.assertIn(declaration, source)
                body = list(decompile.engine().disasm(native.segments[15].at(start, size), start))
                slots = {(o.mem.disp, o.size) for i in body for o in i.operands
                         if o.type == X86_OP_MEM and o.mem.base == X86_REG_BP and o.mem.disp > 0}
                self.assertEqual(slots, expected)
                self.assertEqual(body[-1].mnemonic, "retf")
                self.assertEqual(body[-1].operands[0].imm, cleanup)

    @unittest.skipUnless((ROOT / "original/holiday.exe").is_file(), "local reference required")
    def test_balance_uses_code_typed_existing_data_cells(self):
        import decompile
        native = decompile.Image(ROOT / "original/holiday.exe")
        mode = next(decompile.engine().disasm(native.segments[15].at(0x0195, 5), 0x0195))
        count = next(decompile.engine().disasm(native.segments[15].at(0x01A5, 4), 0x01A5))
        for instruction, address in ((mode, 0x70), (count, 0x1479)):
            self.assertEqual(instruction.disp, address)
            self.assertEqual(instruction.operands[-1 if address == 0x1479 else 0].size, 1)
        source = (ROOT / "src/main/WORLDOBJ.PAS").read_text()
        start = source.index("function GetActorBalance(Actor: Byte): LongInt;", source.index("\nimplementation\n"))
        body = source[start:source.index("\nend;", start)]
        self.assertIn("DATEN.EndingFinanceColorState[0]", body)
        self.assertIn("DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex]", body)
        self.assertIn("array[1..8] of LongInt absolute MAP.ActorLedgerAndWaveStorage", body)
        balance = next(decompile.engine().disasm(native.segments[15].at(0x01B5, 4), 0x01B5))
        self.assertEqual(0x6F30 - 4, balance.disp)
