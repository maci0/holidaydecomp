#!/usr/bin/env python3
"""Checks for tools/patch_gen_tree.py.  Run: python3 -m unittest tools.test_patch_gen_tree"""

from __future__ import annotations

import json
import os
import py_compile
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))

import patch_gen_tree  # noqa: E402


def spec_for(anchor: str, replacement: str, why: str = "a test patch") -> dict:
    return {"why": why, "replacements": [{"anchor": anchor, "replacement": replacement}]}


class TestApply(unittest.TestCase):
    TARGET_TEXT = "def f():\n    return 1\n"

    def test_one_replacement_applies(self) -> None:
        patched = patch_gen_tree.apply(
            self.TARGET_TEXT, spec_for("return 1", "return 2"))
        self.assertEqual(patched, "def f():\n    return 2\n")

    def test_several_replacements_apply_in_order(self) -> None:
        spec = {"why": "two", "replacements": [
            {"anchor": "return 1", "replacement": "return 2"},
            {"anchor": "def f()", "replacement": "def g()"},
        ]}
        self.assertEqual(patch_gen_tree.apply(self.TARGET_TEXT, spec),
                         "def g():\n    return 2\n")

    def test_an_anchor_that_is_absent_refuses(self) -> None:
        with self.assertRaises(patch_gen_tree.PatchRefused) as caught:
            patch_gen_tree.apply(self.TARGET_TEXT, spec_for("return 9", "return 2"))
        self.assertIn("occurs 0 times", str(caught.exception))

    def test_an_ambiguous_anchor_refuses(self) -> None:
        text = "def f():\n    return 1\n    return 1\n"
        with self.assertRaises(patch_gen_tree.PatchRefused) as caught:
            patch_gen_tree.apply(text, spec_for("return 1", "return 2"))
        self.assertIn("expected exactly once", str(caught.exception))

    def test_a_patch_that_does_not_parse_refuses(self) -> None:
        with self.assertRaises(patch_gen_tree.PatchRefused) as caught:
            patch_gen_tree.apply(
                self.TARGET_TEXT, spec_for("return 1", "return ("))
        self.assertIn("does not parse", str(caught.exception))

    def test_a_patch_that_changes_nothing_refuses(self) -> None:
        with self.assertRaises(patch_gen_tree.PatchRefused) as caught:
            patch_gen_tree.apply(self.TARGET_TEXT, spec_for("return 1", "return 1"))
        self.assertIn("change nothing", str(caught.exception))


class TestTemplateOwners(unittest.TestCase):
    def setUp(self) -> None:
        (ROOT / ".scratch").mkdir(exist_ok=True)

    def test_anchor_selects_its_only_owner(self) -> None:
        with tempfile.TemporaryDirectory(dir=ROOT / ".scratch") as temporary:
            files = [Path(temporary) / name for name in ("gen_tree.py", "routines.py")]
            for path, text in zip(files, ("ENGINE = 1\n", "BODY = 2\n")):
                path.write_text(text)
            self.assertEqual(patch_gen_tree.select_target(spec_for("BODY = 2", "BODY = 3"), files), files[1])

    def test_anchor_shared_between_owners_is_refused(self) -> None:
        with tempfile.TemporaryDirectory(dir=ROOT / ".scratch") as temporary:
            files = [Path(temporary) / name for name in ("gen_tree.py", "routines.py")]
            for path in files:
                path.write_text("VALUE = 1\n")
            with self.assertRaisesRegex(patch_gen_tree.PatchRefused, "occurs 2 times"):
                patch_gen_tree.select_target(spec_for("VALUE = 1", "VALUE = 2"), files)

    def test_spec_spanning_owners_leaves_both_untouched(self) -> None:
        with tempfile.TemporaryDirectory(dir=ROOT / ".scratch") as temporary:
            files = [Path(temporary) / name for name in ("gen_tree.py", "routines.py")]
            before = ["ENGINE = 1\n", "BODY = 2\n"]
            for path, text in zip(files, before):
                path.write_text(text)
            spec = {"why": "crosses owners", "replacements": [
                {"anchor": "ENGINE = 1", "replacement": "ENGINE = 3"},
                {"anchor": "BODY = 2", "replacement": "BODY = 4"},
            ]}
            target = patch_gen_tree.select_target(spec, files)
            with self.assertRaises(patch_gen_tree.PatchRefused):
                patch_gen_tree.patch(target, spec)
            self.assertEqual([path.read_text() for path in files], before)

    def test_write_invalidates_cached_template_code(self) -> None:
        with tempfile.TemporaryDirectory(dir=ROOT / ".scratch") as temporary:
            path = Path(temporary) / "routines.py"
            path.write_text("VALUE = 1\n")
            cache = Path(py_compile.compile(str(path), doraise=True))
            self.assertTrue(cache.is_file())
            patch_gen_tree.write(path, "VALUE = 2\n")
            self.assertFalse(cache.exists())

    def test_template_check_imports_the_generator_and_ignores_stale_bytecode(self) -> None:
        (ROOT / ".scratch").mkdir(exist_ok=True)
        with tempfile.TemporaryDirectory(dir=ROOT / ".scratch") as temporary:
            project = Path(temporary)
            tools = project / "tools"
            package = tools / "pascal_templates"
            package.mkdir(parents=True)
            (project / "rebrew-project.toml").write_text("")
            (package / "__init__.py").write_text("")
            (package / "routines.py").write_text("ROWS = {5: 0}\n")
            (tools / "gen_tree.py").write_text(
                "from pascal_templates.routines import ROWS\nVALUE = ROWS[5]\n")
            for name in ("patch_gen_tree.py", "proj_lock.py"):
                shutil.copyfile(ROOT / "tools" / name, tools / name)
            candidate = project / "candidate.py"
            candidate.write_text("ROWS = {5: 0}\n")
            command = [sys.executable, str(tools / "patch_gen_tree.py"), "--import-check",
                       str(candidate), "pascal_templates.routines"]
            good = subprocess.run(command, capture_output=True, text=True, cwd=project)
            self.assertEqual(good.returncode, 0, good.stderr)
            py_compile.compile(str(candidate), doraise=True)
            stamp = candidate.stat().st_mtime_ns
            candidate.write_text("ROWS = {6: 0}\n")
            os.utime(candidate, ns=(stamp, stamp))
            bad = subprocess.run(command, capture_output=True, text=True, cwd=project)
            self.assertEqual(bad.returncode, 1)
            self.assertIn("KeyError", bad.stderr)


class TestTheFileIsNeverLeftBroken(unittest.TestCase):
    def write_target(self, text: str) -> tuple[Path, tempfile.TemporaryDirectory]:
        holder = tempfile.TemporaryDirectory()
        target = Path(holder.name) / "gen_tree.py"
        target.write_text(text, encoding="utf-8")
        return target, holder

    def test_a_refused_patch_leaves_the_original_bytes(self) -> None:
        target, holder = self.write_target("def f():\n    return 1\n")
        try:
            before = target.read_bytes()
            with self.assertRaises(patch_gen_tree.PatchRefused):
                patch_gen_tree.patch(target, spec_for("absent", "return 2"))
            self.assertEqual(target.read_bytes(), before)
            self.assertEqual(list(Path(holder.name).glob(".*tmp")), [])
        finally:
            holder.cleanup()

    def test_a_writing_patch_leaves_no_temporary_behind(self) -> None:
        target, holder = self.write_target("def f():\n    return 1\n")
        try:
            patch_gen_tree.patch(target, spec_for("return 1", "return 2"))
            self.assertEqual(target.read_text(encoding="utf-8"),
                             "def f():\n    return 2\n")
            self.assertEqual(list(Path(holder.name).glob(".*tmp")), [])
        finally:
            holder.cleanup()

    def test_a_dry_run_validates_and_writes_nothing(self) -> None:
        target, holder = self.write_target("def f():\n    return 1\n")
        try:
            before = target.read_bytes()
            patched = patch_gen_tree.patch(
                target, spec_for("return 1", "return 2"), dry_run=True)
            self.assertEqual(patched, "def f():\n    return 2\n")
            self.assertEqual(target.read_bytes(), before)
        finally:
            holder.cleanup()


class TestSpecLoading(unittest.TestCase):
    def load(self, spec: dict) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "spec.json"
            path.write_text(json.dumps(spec), encoding="utf-8")
            patch_gen_tree.load_spec(path)

    def test_a_spec_without_a_reason_is_rejected(self) -> None:
        with self.assertRaises(SystemExit):
            self.load({"replacements": [{"anchor": "a", "replacement": "b"}]})

    def test_a_spec_without_replacements_is_rejected(self) -> None:
        with self.assertRaises(SystemExit):
            self.load({"why": "because", "replacements": []})

    def test_an_anchor_that_is_not_text_is_rejected(self) -> None:
        with self.assertRaises(SystemExit):
            self.load({"why": "because",
                       "replacements": [{"anchor": 1, "replacement": "b"}]})

    def test_malformed_json_is_rejected_with_the_parser_s_message(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "spec.json"
            path.write_text("{not json", encoding="utf-8")
            with self.assertRaises(SystemExit) as caught:
                patch_gen_tree.load_spec(path)
        self.assertIn("not valid JSON", str(caught.exception))


class TestAnImportFailureRefusesTheWrite(unittest.TestCase):
    """`ast.parse` accepts a bare name; the generator does not (seg16-20).

    Their note's quote closed before `, near`, so the rest of the line became a
    name: valid syntax, `NameError` at module level, and a generator that died
    after the tool had approved the patch.
    """

    def test_a_quote_that_closes_early_is_refused_with_the_symbol_named(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            target = Path(tmp) / "gen_tree.py"
            target.write_text("VALUE = 1\n", encoding="utf-8")
            before = target.read_bytes()
            spec = spec_for("VALUE = 1", 'VALUE = note.endswith(", near")')
            with self.assertRaises(patch_gen_tree.PatchRefused) as caught:
                patch_gen_tree.patch(target, spec)
            message = str(caught.exception)
            self.assertIn("NameError", message)
            self.assertIn("note", message)
            self.assertEqual(target.read_bytes(), before)

    def test_the_check_runs_even_for_a_dry_run(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            target = Path(tmp) / "gen_tree.py"
            target.write_text("VALUE = 1\n", encoding="utf-8")
            spec = spec_for("VALUE = 1", "VALUE = missing_name")
            with self.assertRaises(patch_gen_tree.PatchRefused) as caught:
                patch_gen_tree.patch(target, spec, dry_run=True)
            self.assertIn("missing_name", str(caught.exception))
            self.assertEqual(target.read_text(encoding="utf-8"), "VALUE = 1\n")


if __name__ == "__main__":
    unittest.main()
