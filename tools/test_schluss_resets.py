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
