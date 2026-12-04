"""Install from the native manifest without running the game."""
import hashlib
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

import install_game as game


class InstallGameTest(unittest.TestCase):
    def setUp(self):
        scratch = game.ROOT / ".scratch"
        scratch.mkdir(exist_ok=True)
        temporary = self.enterContext(tempfile.TemporaryDirectory(dir=scratch))
        self.root = Path(temporary)
        self.assets = self.root / "assets"
        self.assets.mkdir()
        self.exe = self.root / "rebuilt.exe"
        self.exe.write_bytes(b"rebuilt")
        self.dll = self.root / "vendor.dll"
        self.dll.write_bytes(b"vendor")
        self.output = self.root / "installed"
        self.manifest = self.assets / "manifest.json"
        self.entries = []
        for name in sorted(game.REQUIRED_FILES):
            self.asset(name.upper())
        for sample in (
            "MAPS/SAMPLE.MAP", "MUSIK/SAMPLE.MID", "SOUND/SAMPLE.WAV",
            "SPRADEU1/SAMPLE.WAV", "SPRADEU2/SAMPLE.WAV", "SPRADEU3/SAMPLE.WAV",
            "SZENARIO/SAMPLE.HIS",
        ):
            self.asset(sample)
        self.manifest_data = {"version": 1, "counts": {"failed": 0}, "errors": [], "entries": self.entries}
        self.enterContext(patch.object(game, "GERMAN_SHA256", game.sha256(self.exe)))
        self.enterContext(patch.object(game, "WAVEMIX_SHA256", game.sha256(self.dll)))

    def asset(self, path):
        data = path.encode("ascii")
        source = self.assets / path
        source.parent.mkdir(parents=True, exist_ok=True)
        source.write_bytes(data)
        digest = hashlib.sha256(data).hexdigest()
        entry = {"status": "copied", "path": path, "bytes": len(data),
                 "source_sha256": digest, "output_sha256": digest}
        self.entries.append(entry)
        return entry

    def install(self):
        self.manifest_data["counts"]["copied"] = sum(e["status"] == "copied" for e in self.entries)
        self.manifest.write_text(json.dumps(self.manifest_data), encoding="utf-8")
        return game.install_game(self.exe, self.manifest, self.dll, self.output)

    def test_native_assets_only_and_exact_setup(self):
        self.output.mkdir()
        self.entries[0]["companion"] = {"status": "failed", "path": "DATA/decoded.jsonl"}
        (self.assets / "DATA/decoded.jsonl").write_text("report", encoding="utf-8")
        (self.assets / "TEXTE/START.TXT.utf8.txt").write_text("decoded", encoding="utf-8")
        self.entries.append({"status": "skipped", "path": "SETUP.EXE"})
        self.assertEqual(self.install(), len(self.entries) - 1)
        expected = {e["path"]: (self.assets / e["path"]).read_bytes()
                    for e in self.entries if e["status"] == "copied"}
        expected.update({"HOLIDAY.EXE": b"rebuilt", "WAVEMIX.DLL": b"vendor",
                         "setup.dat": bytes.fromhex("2e5c0d0a300d0a300d0a480d0a480d0a")})
        actual = {p.relative_to(self.output).as_posix(): p.read_bytes()
                  for p in self.output.rglob("*") if p.is_file()}
        self.assertEqual(actual, expected)

    def test_missing_media_or_dll_leaves_destination_untouched(self):
        self.dll.unlink()
        with self.assertRaisesRegex(ValueError, "Required file"):
            self.install()
        self.dll.write_bytes(b"vendor")
        self.entries[:] = [e for e in self.entries if e["path"] != "FILMHI/ABRENTE.AVI"]
        with self.assertRaisesRegex(ValueError, "filmhi/abrente.avi"):
            self.install()
        self.assertFalse(self.output.exists())

    def test_rejects_mismatched_hashes_and_english_build(self):
        self.entries[0]["output_sha256"] = "0" * 64
        with self.assertRaisesRegex(ValueError, "hashes"):
            self.install()
        self.entries[0]["output_sha256"] = self.entries[0]["source_sha256"]
        (self.assets / self.entries[0]["path"]).write_bytes(b"corrupt")
        with self.assertRaisesRegex(ValueError, "SHA-256 mismatch"):
            self.install()
        (self.assets / self.entries[0]["path"]).write_bytes(self.entries[0]["path"].encode("ascii"))
        self.dll.write_bytes(b"modified vendor")
        with self.assertRaisesRegex(ValueError, "verified vendor"):
            self.install()
        self.exe.write_bytes(b"english")
        with patch.object(game, "ENGLISH_SHA256", game.sha256(self.exe)):
            with self.assertRaisesRegex(ValueError, "matching English assets"):
                self.install()
        self.assertFalse(self.output.exists())

    def test_rejects_traversal_and_case_collisions(self):
        row = self.entries[0].copy()
        for bad_path in ("DATA/../escape.dat", "/DATA/escape.dat", "C:/DATA/escape.dat",
                         "DATA\\escape.dat", row["path"].lower()):
            with self.subTest(path=bad_path):
                self.entries.append(dict(row, path=bad_path))
                with self.assertRaises(ValueError):
                    self.install()
                self.entries.pop()
        self.assertFalse(self.output.exists())

    def test_rejects_copied_companion_and_failed_native_entry(self):
        self.asset("TEXTE/START.TXT.utf8.txt")
        with self.assertRaisesRegex(ValueError, "Not a German native asset"):
            self.install()
        self.entries[-1]["status"] = "failed"
        with self.assertRaisesRegex(ValueError, "failed native entry"):
            self.install()
        self.assertFalse(self.output.exists())

    def test_rejects_symlinks_overlap_and_nonempty_destinations(self):
        item = self.assets / self.entries[0]["path"]
        contents = item.read_bytes()
        item.unlink()
        item.symlink_to(self.exe)
        with self.assertRaisesRegex(ValueError, "Symlinks are not allowed"):
            self.install()
        item.unlink()
        item.write_bytes(contents)
        self.output = self.assets / "nested"
        with self.assertRaisesRegex(ValueError, "overlap"):
            self.install()
        self.output = self.root / "linked"
        self.output.symlink_to(self.assets, target_is_directory=True)
        with self.assertRaisesRegex(ValueError, "Symlinks are not allowed"):
            self.install()
        self.output = self.root / "used"
        self.output.mkdir()
        original = self.output / "previous"
        original.write_bytes(b"old")
        with self.assertRaisesRegex(ValueError, "empty directory"):
            self.install()
        self.assertEqual(original.read_bytes(), b"old")

    def test_copy_failure_leaves_destination_empty(self):
        self.output.mkdir()
        with patch.object(game.shutil, "copyfile", side_effect=OSError("copy failed")):
            with self.assertRaisesRegex(OSError, "copy failed"):
                self.install()
        self.assertEqual(list(self.output.iterdir()), [])
        self.assertEqual(list(self.root.glob(".holiday-install-*")), [])

    def test_bundled_runtime_and_missing_runtime_detection(self):
        original = self.dll
        self.dll = None
        with self.assertRaisesRegex(ValueError, "WAVEMIX.DLL is required"):
            self.install()
        bundled = self.assets / "runtime/WAVEMIX.DLL"
        bundled.parent.mkdir()
        bundled.write_bytes(original.read_bytes().ljust(26112, b"\0"))
        digest = game.sha256(bundled)
        self.manifest_data["runtime"] = [{
            "module": "WAVEMIX", "path": "runtime/WAVEMIX.DLL", "bytes": 26112,
            "status": "copied", "source_sha256": digest, "output_sha256": digest,
        }]
        with patch.object(game, "WAVEMIX_SHA256", digest):
            self.install()
        self.assertEqual((self.output / "WAVEMIX.DLL").read_bytes(), bundled.read_bytes())
        self.assertFalse((self.output / "runtime").exists())
