"""Historical reachability probes must never return to generated initialization."""

import unittest

import gen_tree

class SyntheticCallersNotExecutedTest(unittest.TestCase):
    def test_generated_units_have_no_synthetic_initializers(self) -> None:
        units = {name for _, name, _, _ in gen_tree.generated_units()} | {"STATEIO", "DUMMY"}
        for unit in sorted(units):
            with self.subTest(unit=unit):
                text = (gen_tree.SRC / (unit + ".PAS")).read_text()
                self.assertNotRegex(text, r"\bCallersInit[0-9]+\b")

    def test_unit_source_has_no_callers_init_and_keeps_bodies(self) -> None:
        src = gen_tree.unit_source("UEMAP2", 23, 0, (), "evidence", ["Classes"], [])
        self.assertNotIn("CallersInit23;", src)
        self.assertNotIn("procedure CallersInit23", src)
        # recovered free bodies still present (declarations, not the init tail)
        self.assertIn("end.\n", src)

    def test_genuine_program_startup_preserved(self) -> None:
        dpr = (gen_tree.REPO / "src" / "main" / "HOLIDAY.DPR").read_text(encoding="utf-8")
        for step in ("Application.CreateForm(THintergrund, MAP.BackgroundFormPtr);", "STATEIO.LoadAndValidateInstallationPaths;",
                     "Application.Run;"):
            self.assertIn(step, dpr)
        for loader in ("LoadPools;", "LoadTables;", "LoadData;"):
            self.assertNotIn(loader, dpr)
            self.assertNotIn(loader, gen_tree.DPR_TEMPLATE)
        # ReachMore is synthetic: it rewrites x.txt, touches nil VCL objects,
        # calls Randomize/Halt and a nested Application.Run, so it must never
        # execute at program startup.  The helper itself stays in REACH.PAS.
        self.assertNotIn("ReachMore;", dpr)
        reach = (gen_tree.REPO / "src" / "main" / "REACH.PAS").read_text(encoding="utf-8")
        self.assertIn("procedure ReachMore;", reach)
        # DPR template must not re-emit the call either
        self.assertNotIn("ReachMore;\n", gen_tree.DPR_TEMPLATE)


if __name__ == "__main__":
    unittest.main()
