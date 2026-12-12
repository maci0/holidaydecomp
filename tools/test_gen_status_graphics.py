import json
import unittest

import gen_status_graphics


class TestStatusGraphics(unittest.TestCase):
    def test_graphs_show_packaged_image_equality_from_status_json(self):
        measurements = json.loads(gen_status_graphics.STATUS_JSON.read_text())
        report = gen_status_graphics.status_report(measurements)
        self.assertEqual(sorted(report["targets"]), ["english", "main"])
        summary, function_map = gen_status_graphics.graphs(report).values()
        for key in ("measurement", "english_measurement"):
            total = measurements[key]["reference_bytes"]
            self.assertIn(f"{measurements[key]['same_offset_bytes']:,} / {total:,} bytes", summary)
        self.assertNotIn("Raw file differs", summary)
        self.assertIn("Raw file equals reference", summary)
        self.assertIn("1,304 blocks", function_map)

    def test_code_accounting_comes_from_status_json_not_the_original_binary(self):
        # CI has no original/ executables; the graph must not depend on them.
        measurements = json.loads(gen_status_graphics.STATUS_JSON.read_text())
        measurements["measurement"] = {**measurements["measurement"],
                                       "accounted_text_bytes": 3, "total_text_bytes": 7}
        summary = gen_status_graphics.graphs(gen_status_graphics.status_report(measurements))
        self.assertIn("main: Code accounting: 3 / 7 bytes", next(iter(summary.values())))

    def test_missing_measurement_fails_loud(self):
        with self.assertRaisesRegex(SystemExit, "no measurement; run make status-measure"):
            gen_status_graphics.status_report({})


if __name__ == "__main__":
    unittest.main()
