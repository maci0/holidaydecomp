"""Check table views against the native index domain and their storage backing."""
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


class Seg15ViewTest(unittest.TestCase):
    def test_player_eight_fits_the_existing_storage(self):
        text = (ROOT / "src/main/SEG15.PAS").read_text()
        owner = (ROOT / "src/main/MAP.PAS").read_text()
        backing = int(re.search(r"Pad6F30: array\[0\.\.(\d+)\]", owner)[1]) + 1
        for name, address in (("014C", 0x6F8C), ("0172", 0x6F8C),
                              ("057A", 0x6F4C), ("05A0", 0x6F6C)):
            with self.subTest(name=name):
                pattern = (rf"(?:function|procedure) Proc15_{name}[^\n]+;\ntype\s+"
                           r"TValues = packed record\s+"
                           r"Opaque: array\[0\.\.\$([0-9A-F]+)\] of Byte;\s+"
                           r"Values: array\[(\d+)\.\.(\d+)\] of LongInt;")
                match = re.search(pattern, text)
                self.assertIsNotNone(match)
                prefix, lower, upper = int(match[1], 16) + 1, int(match[2]), int(match[3])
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
