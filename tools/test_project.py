from pathlib import Path
import json
import re
import shutil
import subprocess
import tempfile
import tomllib
import unittest
from unittest import mock

import gen_rebrew_functions
import pascal_source
import gen_status
from rebrew.config import load_config
from rebrew.metadata.data import load_data_metadata
from rebrew.metadata.functions import load_metadata

ROOT = Path(__file__).resolve().parent.parent


class TestProject(unittest.TestCase):
    def test_metadata_refresh_preserves_library_origin(self):
        inventory = [{"va": va, "size": 5, "name": f"func_{va}"} for va in (1, 2)]
        with mock.patch.object(gen_rebrew_functions, "load_metadata", return_value={
            ("MAIN", 1): {"kind": "LIBRARY", "name": "StockHelper"}
        }), mock.patch.object(gen_rebrew_functions.pascal_source, "bindings", return_value={}), \
                mock.patch.object(Path, "read_text", return_value=json.dumps(inventory)):
            rows = gen_rebrew_functions.rows()
        self.assertEqual([row["identity"]["kind"] for row in rows], ["LIBRARY", "FUNCTION"])
        self.assertEqual(rows[0]["identity"]["name"], "StockHelper")

    def test_metadata_refresh_preserves_a_named_nonpublished_method(self):
        symbol = "TBaumenue.CollapseBuildMenu"
        inventory = [{"va": 0x32C71, "size": 46, "name": "func_32c71"}]
        with mock.patch.object(gen_rebrew_functions, "load_metadata", return_value={
                ("MAIN", 0x32C71): {"file": "src/main/BAUMENU.PAS", "symbol": symbol, "name": symbol}}), \
                mock.patch.object(gen_rebrew_functions.pascal_source, "bindings",
                                  return_value={0x32C71: ("src/main/BAUMENU.PAS", symbol, False)}), \
                mock.patch.object(Path, "read_text", return_value=json.dumps(inventory)):
            row, = gen_rebrew_functions.rows()
        self.assertEqual(row["identity"]["symbol"], symbol)
        self.assertEqual(row["identity"]["file"], "src/main/BAUMENU.PAS")
        self.assertEqual(row["fields"]["note"], "Source body: candidate; not a byte-match verdict.")

    def test_status_accounts_library_rows_separately(self):
        with mock.patch.object(gen_status, "source_hash", return_value="receipt"), \
                mock.patch.object(gen_status.unit_names, "SOURCE_UNITS", [(0, "UNIT", (), "")]), \
                mock.patch.object(gen_status, "JSON_PATH") as status_path, \
                mock.patch.object(gen_status, "load_metadata", return_value={
                    ("MAIN", 1): {"kind": "FUNCTION", "file": "src/main/UNIT.PAS"},
                    ("MAIN", 2): {"kind": "LIBRARY", "file": "src/main/library/WINPROCS.INC",
                                  "note": "Source body: candidate; not a byte-match verdict."},
                }):
            status_path.exists.return_value = False
            data = gen_status.report()
        self.assertEqual(data["procedures"], {"empty_stub": 1, "library": 1})
        self.assertEqual(data["units"], [{"file": "src/main/UNIT.PAS", "candidate": 0, "empty_stub": 1}])
        text = gen_status.render(data)
        self.assertIn("2 native procedures", text)
        self.assertIn("| Library-derived procedures | 1 |", text)
        self.assertIn("not a percentage decompiled", text)

    def test_status_accepts_the_program_block_owner(self):
        with mock.patch.object(gen_status, "source_hash", return_value="receipt"), \
                mock.patch.object(gen_status.unit_names, "SOURCE_UNITS", []), \
                mock.patch.object(gen_status, "JSON_PATH") as status_path, \
                mock.patch.object(gen_status, "load_metadata", return_value={
                    ("MAIN", 0x43): {"kind": "FUNCTION", "file": "src/main/HOLIDAY.DPR",
                                    "note": "Source body: candidate; not a byte-match verdict."}}):
            status_path.exists.return_value = False
            data = gen_status.report()
        self.assertEqual(data["procedures"], {"candidate": 1})
        self.assertEqual(data["units"], [{"file": "src/main/HOLIDAY.DPR", "candidate": 1, "empty_stub": 0}])

    def test_status_invalidates_both_edition_measurements_after_source_changes(self):
        with tempfile.TemporaryDirectory(dir=ROOT / ".scratch") as tmp:
            status_path = Path(tmp) / "status.json"
            status_path.write_text(json.dumps({"source_sha256": "receipt",
                                               "measurement": {"artifact": "dist/HOLIDAY.EXE"},
                                               "english_measurement": {"artifact": "dist/HOLIDAYE.EXE"}}))
            with mock.patch.object(gen_status, "JSON_PATH", status_path), \
                    mock.patch.object(gen_status, "load_metadata", return_value={}):
                for fingerprint, valid in (("receipt", True), ("changed", False)):
                    with self.subTest(fingerprint=fingerprint), \
                            mock.patch.object(gen_status, "source_hash", return_value=fingerprint):
                        data = gen_status.report()
                        for key in ("measurement", "english_measurement"):
                            self.assertEqual(data[key] is not None, valid)

    def test_status_fingerprint_covers_pascal_sources(self):
        baseline = gen_status.source_hash()
        read_bytes = Path.read_bytes
        for name in ("src/main/UIBASE.PAS", "src/main/HOLIDAY.DPR", "src/data/DATEN.INC"):
            template = ROOT / name
            def modified(path, template=template):
                content = read_bytes(path)
                return content + b"changed" if path == template else content
            with self.subTest(template=name), mock.patch.object(Path, "read_bytes", modified):
                self.assertNotEqual(gen_status.source_hash(), baseline)

    def test_cleanup_preserves_reconstructed_source(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            shutil.copy(ROOT / "Makefile", root / "Makefile")
            (root / "tools").mkdir()
            names = ("src/main/START.PAS", "src/main/HOLIDAY.DPR", "src/forms/main/TStartform.DFM",
                     "src/forms/layouts.json", "src/forms/english/TStartform.DFM",
                     "rebrew-functions.toml", "STATUS.md")
            for name in (*names, "src/main/DATAVAL.PAS", "src/main/HOLIDAY.RES", "src/main/HOLIDAYE.RES",
                         "build/cache.bin", ".scratch/probe.pas"):
                path = root / name
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text("fixture\n")
            result = subprocess.run(["make", "clean"], cwd=root, capture_output=True, text=True)
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            for name in names:
                self.assertEqual((root / name).read_text(), "fixture\n")
            self.assertFalse((root / "src/main/DATAVAL.PAS").exists())
            self.assertFalse((root / "src/main/HOLIDAY.RES").exists())
            self.assertFalse((root / "src/main/HOLIDAYE.RES").exists())
            self.assertFalse((root / "build").exists())
            self.assertFalse((root / ".scratch").exists())

    def test_native_bindings_resolve_to_committed_pascal_definitions(self):
        config = load_config(root=ROOT)
        self.assertEqual(config.metadata_dir, ROOT)
        self.assertEqual(config.arch, "x86_16")
        metadata = load_metadata(ROOT)
        close = metadata[("MAIN", 0x32C71)]
        self.assertEqual(close["symbol"], "TBaumenue.CollapseBuildMenu")
        self.assertEqual(close["note"], "Source body: candidate; not a byte-match verdict.")
        # Bound event methods own these VAs (23:2dd3 lies inside 23:29a2); no placeholder copy remains.
        duplicates = {"BAUMENU": "0208 0461 2C71 2D12 3175 3290",
                      "UEMAP2": "1C74 222B 2421 29A2 2DD3 2E01 37F5 3AAB 3AC3 3C9B 3D2B 4C95"}
        for unit, offsets in duplicates.items():
            source = (ROOT / f"src/main/{unit}.PAS").read_text()
            segment = 3 if unit == "BAUMENU" else 23
            for offset in offsets.split():
                self.assertNotIn(f"Proc{segment}_{offset}", source)
        inventory = json.loads((ROOT / "src/main/function_structure.json").read_text())
        self.assertEqual({va for module, va in metadata if module == "MAIN"}, {row["va"] for row in inventory})
        for (module, va), row in metadata.items():
            if module != "MAIN" or not row.get("file"):
                continue
            with self.subTest(va=hex(va)):
                path = ROOT / row["file"]
                if row["file"] in ("library_delphi16_typinfo.h", "library_delphi16_printers.h"):
                    self.assertEqual(row["kind"], "LIBRARY")
                    self.assertEqual(row["binding_history"][-1]["action"], "rebind")
                    # The replaced stand-in sits on the rebind itself or on an earlier retire.
                    self.assertTrue(any(event["previous"].get("file", "").endswith(".PAS")
                                        for event in row["binding_history"]))
                    self.assertGreater(row["size"], 0)
                    continue
                self.assertTrue(path.is_file())
                self.assertIn(f"{{ ADDRESS: {module} 0x{va:08x} }}", path.read_text())
                if path.suffix == ".DPR":
                    self.assertEqual((va, row["symbol"]), (0x43, "HOLIDAY"))
                    self.assertRegex(path.read_text(), r"(?im)^program HOLIDAY;")
                else:
                    self.assertRegex(path.read_text(), r"(?im)^\s*(?:procedure|function|constructor|destructor)\s+" + re.escape(row["symbol"]) + r"\b")
        self.assertEqual(tomllib.loads((ROOT / "rebrew-functions.toml").read_text())["format"], 3)
        self.assertEqual(tomllib.loads((ROOT / "rebrew-data.toml").read_text())["format"], 2)
        load_data_metadata(ROOT)
        segments = json.loads((ROOT / "layout/main/segments.json").read_text())
        self.assertEqual(segments["index_base"], 0)
        self.assertEqual([s["index"] for s in segments["segments"]], list(range(35)))
        self.assertEqual([s["number"] for s in segments["segments"]], list(range(1, 36)))

    def test_status_matches_sources_and_does_not_claim_candidates_are_exact(self):
        data = gen_status.report()
        sources = gen_status.source_paths()
        self.assertEqual(len(sources), len(set(sources)))
        self.assertTrue({"SESSION.PAS", "TIMEEVNT.PAS", "COMMONTX.PAS",
                         "GAMELOAD.PAS", "MAPTOOLS.PAS", "WAVEFX.PAS"}
                        <= {path.name for path in sources})
        self.assertEqual(data, json.loads((ROOT / "status.json").read_text()))
        text = gen_status.render(data)
        self.assertEqual(text, (ROOT / "STATUS.md").read_text())
        self.assertIn("not a percentage decompiled", text)
        self.assertGreater(data["procedures"]["empty_stub"], 0)
        self.assertGreater(data["procedures"]["candidate"], 0)
        for body, empty in (("procedure P; begin { pending } end;", True),
                            ("procedure P; begin Value := 1; end;", False)):
            self.assertEqual(pascal_source.skip_routine(pascal_source.tokens(body)[0], 0)[1], empty)

    def test_named_finance_picker_keeps_its_native_binding(self):
        row = next(row for row in gen_rebrew_functions.rows() if row['va'] == 0xE0BE5)
        self.assertEqual(row['identity']['file'], 'src/main/GELDMENU.PAS')
        self.assertEqual(row['identity']['symbol'], 'TGeldmenuform.SelectBitmap')
        self.assertEqual(row['fields']['size'], 166)
        self.assertEqual(row['fields']['note'], 'Source body: candidate; not a byte-match verdict.')

    def test_git_keeps_code_but_ignores_extracted_inputs(self):
        tracked = set(subprocess.check_output(["git", "ls-files"], cwd=ROOT, text=True).splitlines())
        for path in gen_status.source_paths():
            self.assertIn(path.relative_to(ROOT).as_posix(), tracked)
        self.assertEqual({path for path in tracked if path.endswith("/layouts.json")}, {"src/forms/layouts.json"})
        for target in ("main", "english", "erweitert", "japan"):
            for path in (ROOT / f"src/forms/{target}").glob("*.DFM"):
                self.assertIn(path.relative_to(ROOT).as_posix(), tracked)
        forbidden = {"src/main/DATAVAL.PAS", "src/main/POOLS.PAS", "src/main/TABLES.PAS",
                     "src/main/HOLIDAY.RES", "src/main/HOLIDAYE.RES", "src/main/HOLIDAYX.RES",
                     "original/holiday.exe", "original/holiday_en.exe", "original/holiday_erw.exe", "original/holiday_jp.exe"}
        self.assertFalse(tracked & forbidden)
        result = subprocess.run(["git", "check-ignore", *sorted(forbidden)], cwd=ROOT, capture_output=True, text=True, check=True)
        self.assertEqual(set(result.stdout.splitlines()), forbidden)


if __name__ == "__main__":
    unittest.main()
