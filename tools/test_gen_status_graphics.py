import json
import re
import tempfile
import unittest
from pathlib import Path

import gen_status
import gen_status_graphics


class TestStatusGraphics(unittest.TestCase):
    def setUp(self):
        self.measurements = json.loads(gen_status_graphics.STATUS_JSON.read_text())

    def test_graphs_lead_with_the_packaged_file_and_count_only_reviewed_game_functions(self):
        summary, function_map = gen_status_graphics.graphs(self.measurements).values()
        for key in ("measurement", "english_measurement"):
            total = self.measurements[key]["reference_bytes"]
            self.assertIn(f"File match: {total:,} / {total:,} bytes (100%). Identical to the original file.", summary)
        self.assertLess(summary.index("File match"), summary.index("Function matches"))
        # The English inventory is an unreviewed scan, so only the German one is counted.
        self.assertEqual(re.findall(r">([\d,]+ / [\d,]+) game functions<", summary), ["1,267 / 1,268"])
        self.assertIn("1,268 game functions · 36 library functions", function_map)
        # Each dash is one function; dashes without a verdict are inset by one unit at both ends.
        lines = re.findall(r'<path d="([^"]+)" stroke="(#\w+)"[^>]*stroke-dasharray', function_map)
        drawn = {color: sum((int(width) + (3 if color == gen_status_graphics.STATES["PENDING"][0] else 1)) // 6
                            for width in re.findall(r"h(\d+)", path)) for path, color in lines}
        self.assertEqual(drawn, {gen_status_graphics.STATES[state][0]: count
                                 for state, count in (("EXACT", 1267), ("LIBRARY", 36), ("PENDING", 1))})

    def test_bytes_come_from_status_json_not_the_original_binary(self):
        # CI has no original/ executables; the graph must not depend on them.
        self.measurements["measurement"] |= {
            "same_offset_bytes": 9_999, "reference_bytes": 10_000, "raw_exact": False,
            "total_text_bytes": 7, "matched_text_bytes": 3, "library_text_bytes": 2}
        summary = next(iter(gen_status_graphics.graphs(self.measurements).values()))
        # Rounded down: a file that differs in one byte must not read 100%.
        self.assertIn("File match: 9,999 / 10,000 bytes (99.9%). Differs from the original file.", summary)
        self.assertIn("Code by origin: 7 bytes. Matched game functions: 3. Delphi library, linked in: 2. "
                      "Class tables, text and the rest: 2.", summary)

    def test_missing_or_contradictory_measurement_fails_loud(self):
        with self.assertRaisesRegex(SystemExit, "no measurement; run make status-measure"):
            gen_status_graphics.graphs({})
        self.measurements["measurement"]["library_text_bytes"] = self.measurements["measurement"]["total_text_bytes"]
        with self.assertRaisesRegex(SystemExit, "do not add up"):
            gen_status_graphics.graphs(self.measurements)

    def test_library_code_is_every_unit_without_source_here(self):
        lines = [f" 0001:{i:04X}    0010H   {path.stem}            CODE" for i, path in enumerate(gen_status.source_paths())]
        with tempfile.TemporaryDirectory() as folder:
            link_map = Path(folder) / "HOLIDAY.MAP"
            link_map.write_text("\n".join([*lines, " 0021:0002    2EF1H   SysUtils           CODE",
                                           " 0022:0002    24BAH   System             CODE", " 0023:0000    7786H   DATA               DATA"]))
            self.assertEqual(gen_status.library_text_bytes(link_map), 0x2EF1 + 0x24BA)
            link_map.write_text("\n".join(lines[1:]))
            with self.assertRaisesRegex(SystemExit, "lacks some source units"):
                gen_status.library_text_bytes(link_map)


if __name__ == "__main__":
    unittest.main()
