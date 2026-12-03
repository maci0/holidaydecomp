"""Synthetic CallersInit callers fragments must never execute at unit init."""

import unittest

import gen_tree

EXPECTED = [0, 1, 2, 4, 5, 6, 7, 8, 9, 10, 12, 13, 14, 15, 16, 17, 19, 20, 21, 22, 23, 24]
RAW = [5, 15, 16, 19]


class SyntheticCallersNotExecutedTest(unittest.TestCase):
    def test_all_22_indices_emit_no_executable_synthetic_init(self) -> None:
        self.assertEqual(sorted(gen_tree._MEASURED_CALLERS), EXPECTED)
        for index in EXPECTED:
            with self.subTest(index=index):
                out = gen_tree.wrap_callers(index, gen_tree._MEASURED_CALLERS[index])
                self.assertNotIn(f"CallersInit{index};", out)
                self.assertNotIn(f"procedure CallersInit{index}", out)
                # every statement of the fragment must be gone, not just the wrapper
                for line in gen_tree._MEASURED_CALLERS[index].splitlines():
                    stmt = line.strip()
                    if stmt and stmt not in ("var", "begin") and not stmt.startswith("var"):
                        # statements are Proc* calls / assignments; declarations may share names
                        if stmt.startswith(("Proc", "if ", "Call", "Hit", "Wrap", "InMap",
                                            "Equal", "Div", "Loop", "Lookup", "Init22",
                                            "Guarded", "Reset", "Past", "HitTest", "Span",
                                            "HasRoom", "Field", "State")) or ":=" in stmt or stmt.endswith(";"):
                            # only check call/assignment lines, not type/var decl lines containing ';'
                            if ":=" in stmt or stmt.split("(")[0].split(" ")[0].startswith(
                                    ("Proc", "Call", "Hit", "Wrap", "Equal", "Guarded", "Reset",
                                     "Past", "Span", "HasRoom", "State", "Const")):
                                self.assertNotIn(stmt, out)

    def test_raw_bypass_segments_have_no_executable_init(self) -> None:
        for index in RAW:
            with self.subTest(index=index):
                fragment = gen_tree._MEASURED_CALLERS[index]
                self.assertTrue(fragment.lstrip("\n").startswith("begin\n"))
                out = gen_tree.wrap_callers(index, fragment)
                self.assertNotIn("begin\n  Proc", out)
                self.assertNotIn("CallersInit", out.replace("Synthetic CallersInit" + str(index), ""))

    def test_segment_23_nil_deref_calls_removed(self) -> None:
        out = gen_tree.wrap_callers(23, gen_tree._MEASURED_CALLERS[23])
        for call in ("ActivateOverviewWindow(OverviewMapFormPtr^)", "InitializeOverviewWindow(nil)", "CopyOverviewImageBackground(nil",
                     "Proc23_39B1(nil"):
            self.assertNotIn(call, out)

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
