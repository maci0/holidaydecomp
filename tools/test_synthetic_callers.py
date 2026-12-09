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
        # ReachMore is synthetic: it rewrites x.txt, touches nil VCL objects,
        # calls Randomize/Halt and a nested Application.Run, so it must never
        # execute at program startup.  The helper itself stays in REACH.PAS.
        self.assertNotIn("ReachMore;", dpr)
        reach = (ROOT / "src" / "main" / "REACH.PAS").read_text(encoding="utf-8")
        self.assertIn("procedure ReachMore;", reach)


if __name__ == "__main__":
    unittest.main()
