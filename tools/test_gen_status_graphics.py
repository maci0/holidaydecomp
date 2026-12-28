import json
import re
import tempfile
import unittest
from collections import Counter
from pathlib import Path

import gen_status
import gen_status_graphics


class TestStatusGraphics(unittest.TestCase):
    def setUp(self):
        self.measurements = json.loads(gen_status_graphics.STATUS_JSON.read_text())

    def test_graphs_lead_with_the_packaged_file_and_count_only_game_functions(self):
        summary, function_map = gen_status_graphics.graphs(self.measurements).values()
        for key in ("measurement", "english_measurement", "erweitert_measurement", "japan_measurement"):
            total = self.measurements[key]["reference_bytes"]
            self.assertIn(f"File match: {total:,} / {total:,} bytes (100%). Identical to the original file.", summary)
        self.assertLess(summary.index("File match"), summary.index("Function matches"))
        self.assertEqual(re.findall(r">([\d,]+ / [\d,]+) game functions<", summary), ["1,268 / 1,268", "1,290 / 1,290", "1,290 / 1,290"])
        for count in ("1,268", "1,290"):
            self.assertIn(f"{count} game functions · 36 library functions", function_map)
        # Each dash is one function; dashes without a verdict would be inset by one unit at both ends.
        drawn = Counter()
        for path, color in re.findall(r'<path d="([^"]+)" stroke="(#\w+)"[^>]*stroke-dasharray', function_map):
            drawn[color] += sum((int(width) + 1) // 6 for width in re.findall(r"h(\d+)", path))
        self.assertEqual(drawn, {gen_status_graphics.STATES["EXACT"][0]: 1268 + 2 * 1290, gen_status_graphics.STATES["LIBRARY"][0]: 108})

    def test_a_function_without_a_match_is_shown_and_never_rounded_away(self):
        rows = {name: [(va, "EXACT") for va in range(1999)] + [(1999, "PENDING"), (2000, "LIBRARY")] for name in gen_status_graphics.TARGETS}
        summary = gen_status_graphics.status_graph(self.measurements, rows)
        self.assertIn("Function matches: 1,999 / 2,000 game functions (99.9%).", summary)
        self.assertIn(">No verdict<", gen_status_graphics.function_map(rows))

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
