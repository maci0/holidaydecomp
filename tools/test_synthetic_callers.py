"""Historical reachability probes must never return to generated initialization."""

import unittest

from pathlib import Path

import unit_names

ROOT = Path(__file__).resolve().parent.parent

class SyntheticCallersNotExecutedTest(unittest.TestCase):
    def test_generated_units_have_no_synthetic_initializers(self) -> None:
        units = {name for _, name, _, _ in unit_names.SOURCE_UNITS} | {"STATEIO", "DUMMY"}
        for unit in sorted(units):
            with self.subTest(unit=unit):
                text = (ROOT / "src/main" / (unit + ".PAS")).read_text()
                self.assertNotRegex(text, r"\bCallersInit[0-9]+\b")

    def test_genuine_program_startup_preserved(self) -> None:
        dpr = (ROOT / "src" / "main" / "HOLIDAY.DPR").read_text(encoding="utf-8")
        for step in ("Application.CreateForm(THintergrund, MAP.BackgroundFormPtr);", "STATEIO.LoadAndValidateInstallationPaths;",
                     "Application.Run;"):
            self.assertIn(step, dpr)
        for loader in ("LoadPools;", "LoadTables;", "LoadData;"):
            self.assertNotIn(loader, dpr)
        # ReachMore was a synthetic reachability probe and must never return to program startup.
        self.assertNotIn("ReachMore;", dpr)
        self.assertFalse((ROOT / "src" / "main" / "REACH.PAS").exists())


if __name__ == "__main__":
    unittest.main()
