"""Check that verification rejects an unequal packaged executable."""

import os
import subprocess
import tempfile
import unittest
from pathlib import Path


class VerifyTest(unittest.TestCase):
    def test_comparison_status_is_preserved(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "verify.sh").write_text((Path(__file__).resolve().parent.parent / "verify.sh").read_text())
            build = root / "build.sh"
            build.write_text("#!/bin/sh\nexit 0\n")
            build.chmod(0o755)
            uv = root / "uv"
            uv.write_text('#!/bin/sh\ncase "$*" in *ne-compare*) exit "$COMPARE_STATUS";; esac\n')
            uv.chmod(0o755)
            for status in (0, 1, 2):
                with self.subTest(status=status):
                    env = os.environ | {"PATH": f"{root}:{os.environ['PATH']}", "COMPARE_STATUS": str(status)}
                    result = subprocess.run(["sh", str(root / "verify.sh")], env=env, check=False)
                    self.assertEqual(result.returncode, status)

    def test_hd_requires_both_retail_matches(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            build = root / "build.sh"
            build.write_bytes((Path(__file__).resolve().parent.parent / "build.sh").read_bytes())
            build.chmod(0o755)
            uv = root / "uv"
            uv.write_text('#!/bin/sh\ncase "$*" in *HOLIDAYHD.EXE*) touch hd-compiled;; esac\n')
            uv.chmod(0o755)
            env = os.environ | {"PATH": f"{root}:{os.environ['PATH']}"}
            (root / "original").mkdir()
            (root / "dist").mkdir()
            editions = [("holiday.exe", "HOLIDAY.EXE"), ("holiday_en.exe", "HOLIDAYE.EXE")]
            for original, packaged in editions:
                (root / "original" / original).write_bytes(b"retail")
                (root / "dist" / packaged).write_bytes(b"retail")
            for original, packaged in editions:
                output = root / "dist" / packaged
                output.write_bytes(b"changed")
                with self.subTest(original=original):
                    result = subprocess.run([build, "hd"], env=env, check=False)
                    self.assertNotEqual(result.returncode, 0)
                    self.assertFalse((root / "hd-compiled").exists())
                output.write_bytes(b"retail")
            subprocess.run([build, "hd"], env=env, check=True)
            self.assertTrue((root / "hd-compiled").exists())
