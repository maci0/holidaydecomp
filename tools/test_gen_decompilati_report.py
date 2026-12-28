import json
import tempfile
import unittest
from pathlib import Path

import gen_decompilati_report


class TestDecompilatiReport(unittest.TestCase):
    def setUp(self):
        self.status = json.loads(gen_decompilati_report.STATUS_JSON.read_text())

    def test_committed_status_reports_complete_file_and_game_function_matches(self):
        payload = gen_decompilati_report.report(self.status)
        gen_decompilati_report.validate(payload)
        self.assertEqual(payload["unit"], "bytes")
        self.assertEqual(payload["code"]["matching"], payload["code"]["total"])
        self.assertEqual(payload["code"]["linked"], payload["code"]["total"])
        self.assertEqual(payload["code"]["non_matching"], 0)
        self.assertEqual(payload["functions"]["matching"], payload["functions"]["total"])
        names = [area["name"] for area in payload["areas"]]
        self.assertEqual(names, ["HOLIDAY.EXE", "HOLIDAYE.EXE"])
        german, english = payload["areas"]
        self.assertEqual(german["code"]["total"], self.status["measurement"]["reference_bytes"])
        self.assertEqual(english["code"]["total"], self.status["english_measurement"]["reference_bytes"])
        german_functions = sum(self.status["procedures"].get(key, 0)
                               for key in ("candidate", "empty_stub", "unbound"))
        english_functions = (self.status["english_procedures"].get("exact", 0)
                             + self.status["english_procedures"].get("other", 0))
        self.assertEqual(german["functions"], {"total": german_functions, "matching": german_functions})
        self.assertEqual(english["functions"], {"total": english_functions, "matching": english_functions})
        self.assertEqual(payload["code"]["total"],
                         self.status["measurement"]["reference_bytes"]
                         + self.status["english_measurement"]["reference_bytes"])
        self.assertEqual(payload["functions"]["total"], german_functions + english_functions)

    def test_schema_rejects_matching_bytes_above_total(self):
        payload = gen_decompilati_report.report(self.status)
        payload["code"]["matching"] = payload["code"]["total"] + 1
        with self.assertRaisesRegex(SystemExit, "matching \\+ non_matching exceeds total"):
            gen_decompilati_report.validate(payload)

    def test_written_report_round_trips_through_check(self):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "report.json"
            path.write_text(json.dumps(gen_decompilati_report.report(self.status)))
            gen_decompilati_report.validate(json.loads(path.read_text()))


if __name__ == "__main__":
    unittest.main()
