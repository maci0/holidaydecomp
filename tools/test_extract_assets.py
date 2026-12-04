import hashlib
import json
from pathlib import Path
import shutil
import struct
import subprocess
import tarfile
import tempfile
import unittest
from unittest.mock import patch

import extract_assets as extract


class ExtractAssetsTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.source = self.root / "game"
        self.source.mkdir()
        self.output = self.root / "assets"

    def write(self, name, data):
        path = self.source / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)

    def test_raw_bytes_and_manifest(self):
        self.write("TeXTe/ReadMe.TXT", b"header\x00\r\n")
        self.write("DATA/UNKNOWN.DAT", b"text \x81\r\n")
        self.write("VfW1.1e/SETUP.EXE", b"sdk")
        report = extract.run(self.source, self.output)
        self.assertEqual(json.loads((self.output / "manifest.json").read_text()), report)
        self.assertEqual(report["counts"]["selected"], 2)
        self.assertEqual(report["counts"]["skipped"], 1)
        entries = {row["path"]: row for row in report["entries"]}
        for name in ("TeXTe/ReadMe.TXT", "DATA/UNKNOWN.DAT"):
            raw = (self.source / name).read_bytes()
            self.assertEqual((self.output / name).read_bytes(), raw)
            digest = hashlib.sha256(raw).hexdigest()
            self.assertEqual(entries[name]["source_sha256"], digest)
            self.assertEqual(entries[name]["output_sha256"], digest)
        self.assertEqual((self.output / "TeXTe/ReadMe.TXT.utf8.txt").read_bytes(), b"header\x00\r\n")
        self.assertEqual(entries["DATA/UNKNOWN.DAT"]["companion"]["status"], "skipped")
        self.assertFalse((self.output / "VfW1.1e").exists())

    def test_selects_english_speech_and_upgrade_media_without_german_directories(self):
        accepted = ("Sprache1/one.WAV", "SPRACHE2/two.wav", "sprache3/three.Wav",
                    "Upgrade/Hausprei.dat", "Upgrade/DATWIN1D.BMP", "Upgrade/Weltwund.his",
                    "Upgrade/Sonstige.txt", "Upgrade/highsco2.WAV")
        rejected = ("Sprache1/readme.txt", "Upgrade/setup.exe", "Upgrade/wavemix.dll")
        for name in accepted + rejected:
            self.write(name, b"fixture")
        report = extract.run(self.source, self.output)
        self.assertEqual({row["path"] for row in report["entries"] if row["status"] == "copied"},
                         set(accepted))
        self.assertEqual({row["path"] for row in report["entries"] if row["status"] == "skipped"},
                         set(rejected))

    def test_malformed_paths_and_archive_links(self):
        for name in ("../x", "/abs", "DATA/a/../../b", "DATA//a", "DATA/./a", "DATA/a\\b", "DATA/a\nb"):
            with self.subTest(name=name), self.assertRaises(ValueError):
                extract.inventory([extract.Entry(name, 1)])
        count = [extract.Entry("DATA/x.DAT", 1), extract.Entry("data/X.DAT", 1)]
        with self.assertRaisesRegex(ValueError, "Case-colliding"):
            extract.inventory(count)
        with self.assertRaisesRegex(ValueError, "Duplicate"):
            extract.inventory(count[:1] * 2)
        with self.assertRaisesRegex(ValueError, "also a directory"):
            extract.inventory([extract.Entry("DATA/x.DAT", 1), extract.Entry("DATA/x.DAT/y.DAT", 1)])
        for kind in (tarfile.SYMTYPE, tarfile.LNKTYPE, tarfile.FIFOTYPE):
            member = tarfile.TarInfo("DATA/unsafe.DAT")
            member.type = kind
            with self.assertRaisesRegex(ValueError, "Unsupported archive entry"):
                extract.archive_entry(member)

    def test_refuses_overlap_nonempty_and_links(self):
        self.write("DATA/A.DAT", b"1\r\n")
        for output in (self.source, self.source / "inside", self.root):
            with self.assertRaisesRegex(ValueError, "overlap"):
                extract.run(self.source, output)
        self.output.mkdir()
        marker = self.output / "keep"
        marker.write_bytes(b"keep")
        with self.assertRaisesRegex(ValueError, "not empty"):
            extract.run(self.source, self.output)
        self.assertEqual(list(self.output.iterdir()), [marker])
        self.assertEqual(marker.read_bytes(), b"keep")
        output_link = self.root / "output-link"
        output_link.symlink_to(self.output, target_is_directory=True)
        with self.assertRaises(OSError):
            extract.run(self.source, output_link / "nested")
        self.assertFalse((self.output / "nested").exists())
        (self.source / "DATA" / "alias.DAT").symlink_to(marker)
        with self.assertRaisesRegex(ValueError, "Unsupported folder entry"):
            extract.run(self.source, self.root / "unsafe-output")
        self.assertFalse((self.root / "unsafe-output").exists())

    @unittest.skipUnless(shutil.which("bsdtar"), "bsdtar required for ISO fixture")
    def test_iso_matches_directory(self):
        self.write("GRAFIK/ART.BMP", b"raw")
        self.write("TEXTE/Intro.TXT", b"preserve\r\n")
        self.write("SETUP.EXE", b"installer")
        image = self.root / "game.iso"
        subprocess.run(["bsdtar", "--format", "iso9660", "-cf", str(image),
                        "-C", str(self.source), "."], check=True)
        folder = extract.run(self.source, self.output)
        iso_output = self.root / "image-assets"
        iso = extract.run(image, iso_output)
        self.assertEqual(folder["entries"], iso["entries"])
        self.assertEqual(folder["counts"], iso["counts"])
        self.assertEqual(iso["source"]["sha256"], hashlib.sha256(image.read_bytes()).hexdigest())
        for entry in iso["entries"]:
            if entry["status"] == "copied":
                self.assertEqual((self.output / entry["path"]).read_bytes(), (iso_output / entry["path"]).read_bytes())

    @unittest.skipUnless(shutil.which("bsdtar"), "bsdtar required for ISO fixture")
    def test_iso_changed_during_copy_is_not_reported_as_a_verified_bundle(self):
        self.write("DATA/A.DAT", b"native\r\n")
        image = self.root / "mutable.iso"
        subprocess.run(["bsdtar", "--format", "iso9660", "-cf", str(image),
                        "-C", str(self.source), "."], check=True)
        original_copy = extract.copy_asset

        def copy_then_modify_image(*args, **kwargs):
            original_copy(*args, **kwargs)
            with image.open("r+b") as stream:
                stream.seek(-1, 2)
                value = stream.read(1)[0]
                stream.seek(-1, 2)
                stream.write(bytes([value ^ 1]))

        with patch.object(extract, "copy_asset", side_effect=copy_then_modify_image):
            report = extract.run(image, self.output)
        self.assertEqual(report["errors"], ["ISO changed while assets were copied"])
        self.assertEqual((self.output / "DATA/A.DAT").read_bytes(), b"native\r\n")

    @unittest.skipUnless(shutil.which("bsdtar"), "bsdtar required for ISO fixture")
    def test_iso_rejects_link_before_output_creation(self):
        self.write("DATA/A.DAT", b"safe\r\n")
        (self.source / "DATA/alias.DAT").symlink_to("../../outside")
        image = self.root / "links.iso"
        subprocess.run(["bsdtar", "--format", "iso9660", "-cf", str(image),
                        "-C", str(self.source), "."], check=True)
        with self.assertRaisesRegex(ValueError, "Unsupported archive entry"):
            extract.run(image, self.output)
        self.assertFalse(self.output.exists())

    def test_companion_cannot_take_an_input_path(self):
        self.write("TEXTE/A.TXT", b"original")
        self.write("TEXTE/A.TXT.UTF8.TXT", b"existing")
        report = extract.run(self.source, self.output)
        self.assertEqual(report["counts"]["copied"], 1)
        self.assertEqual(report["counts"]["skipped"], 1)
        self.assertEqual(report["counts"]["companion_skipped"], 1)
        self.assertFalse((self.output / "TEXTE/A.TXT.utf8.txt").exists())

    @unittest.skipUnless(shutil.which("ffmpeg"), "ffmpeg required for PNG fixture")
    def test_png_companion_and_decode_failure(self):
        bitmap = struct.pack("<2sIHHI", b"BM", 58, 0, 0, 54)
        bitmap += struct.pack("<IIIHHIIIIII", 40, 1, 1, 1, 24, 0, 4, 0, 0, 0, 0) + bytes(4)
        self.write("GRAFIK/GOOD.BMP", bitmap)
        self.write("GRAFIK/BAD.BMP", bitmap[:54])
        report = extract.run(self.source, self.output, png=True)
        self.assertEqual(report["counts"]["copied"], 2)
        self.assertEqual(report["counts"]["companion_failed"], 1)
        self.assertEqual((self.output / "GRAFIK/BAD.BMP").read_bytes(), bitmap[:54])
        bad = next(row for row in report["entries"] if row["path"] == "GRAFIK/BAD.BMP")
        self.assertEqual(bad["companion"]["reason"], "BMP declares 58 bytes but the source has 54 bytes")
        self.assertTrue((self.output / "GRAFIK/GOOD.BMP.png").read_bytes().startswith(b"\x89PNG\r\n\x1a\n"))

    def test_runtime_manifest_separates_reviewed_library_from_assets(self):
        self.write("TEXTE/A.TXT", b"text")
        runtime = self.root / "runtime"
        runtime.mkdir()
        library = runtime / "wavemix.dll"
        payload = b"fixture"
        library.write_bytes(payload)
        with self.assertRaisesRegex(ValueError, "unexpected type or size"):
            extract.run(self.source, self.output, runtime_dir=runtime)
        self.assertFalse(self.output.exists())
        digest = hashlib.sha256(payload).hexdigest()
        with patch.object(extract, "WAVEMIX_SIZE", len(payload)), patch.object(extract, "WAVEMIX_SHA256", digest):
            report = extract.run(self.source, self.output, runtime_dir=runtime)
        self.assertEqual(report["counts"]["copied"], 1)
        self.assertEqual(report["runtime"], [{"module": "WAVEMIX", "path": "runtime/WAVEMIX.DLL",
                                              "bytes": len(payload), "source_sha256": digest,
                                              "output_sha256": digest, "status": "copied"}])
        self.assertEqual((self.output / "runtime/WAVEMIX.DLL").read_bytes(), payload)

    def test_fixed_row_export_roundtrips_and_native_survives_bad_row(self):
        good = b"".join((b"  -12   22    3    4    5    6    7    8 note\x81\r\n",) * 32)
        self.write("DATA/FONTDAT1.DAT", good + b"tail\x00")
        self.write("DATA/FONTDAT2.DAT", b"bad\r\n")
        report = extract.run(self.source, self.output)
        self.assertEqual(report["counts"]["failed"], 0)
        self.assertEqual(report["counts"]["companion_failed"], 1)
        rows = [json.loads(line) for line in (self.output / "DATA/FONTDAT1.DAT.jsonl").read_text().splitlines()]
        self.assertEqual(rows[0]["values"], [-12, 22, 3, 4, 5, 6, 7, 8])
        self.assertEqual(bytes.fromhex(rows[0]["tail_hex"]), b" note\x81")
        self.assertEqual(b"".join(bytes.fromhex(row["raw_hex"]) for row in rows), good + b"tail\x00")
        self.assertEqual((self.output / "DATA/FONTDAT2.DAT").read_bytes(), b"bad\r\n")
        self.assertFalse((self.output / "DATA/FONTDAT2.DAT.jsonl").exists())


if __name__ == "__main__":
    unittest.main()
