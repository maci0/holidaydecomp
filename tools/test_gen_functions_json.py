"""Reviewed corrections replayed on a discovered inventory."""
import tempfile
import unittest
from pathlib import Path

import gen_functions_json

MERGE = """[[merge]]
head = "0x10"
tail = "0x20"
old_size = 16
new_size = 20
changed_at = "2026-01-01T00:00:00+00:00"
reason = "one body"
"""
RETIRE = """[[retire]]
va = "0x40"
size = 8
"""
MISSING = """[[missing]]
va = "0x{va:x}"
size = 8
changed_at = "2026-01-01T00:00:00+00:00"
reason = "overlooked"
"""


class ReviewTest(unittest.TestCase):
    def replay(self, *entries: str) -> dict[int, int]:
        rows = [{"va": va, "size": size, "name": f"func_{va:08x}"} for va, size in ((0x10, 16), (0x20, 4), (0x40, 8))]
        with tempfile.TemporaryDirectory() as folder:
            store = Path(folder) / "function_merges.toml"
            store.write_text("\n".join(entries))
            result = gen_functions_json.apply_reviews(rows, store, "hash")
        return {int(str(row["va"])): int(str(row["size"])) for row in result}

    def test_merge_retire_and_missing_change_the_inventory(self):
        self.assertEqual(self.replay(MERGE, RETIRE, MISSING.format(va=0x30)), {0x10: 20, 0x30: 8})

    def test_a_correction_that_no_longer_fits_the_discovery_is_refused(self):
        for entry, message in ((MERGE.replace("16", "15"), "the store records old 15"),
                               (MERGE.replace("0x20", "0x24"), "not discovered"),
                               (RETIRE.replace("8", "9"), "the store records 9 bytes"),
                               (MISSING.format(va=0x1C), "overlap")):
            with self.subTest(message=message), self.assertRaisesRegex(SystemExit, message):
                self.replay(entry)


if __name__ == "__main__":
    unittest.main()
