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

    def test_variant_builds_require_both_retail_matches(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            build = root / "build.sh"
            build.write_bytes((Path(__file__).resolve().parent.parent / "build.sh").read_bytes())
            build.chmod(0o755)
            tools = {
                "uv": 'case "$*" in *HOLIDAYHD.EXE*) touch dist/HOLIDAYHD.EXE;; '
                      '*--win32-dir*) touch win32-prepared;; esac\n',
                "winepath": 'printf "%s\\n" "$2"\n',
                "i686-w64-mingw32-windres": "exit 0\n",
                "wine": 'printf "%s\\n" "$@" > HOLIDAY.exe\ntouch HOLIDAY.map\n',
            }
            for name, body in tools.items():
                tool = root / name
                tool.write_text("#!/bin/sh\n" + body)
                tool.chmod(0o755)
            (root / "sdk/BIN").mkdir(parents=True)
            (root / "sdk/BIN/DCC32.EXE").touch()
            env = os.environ | {"PATH": f"{root}:{os.environ['PATH']}", "DELPHI32": str(root / "sdk")}
            (root / "src/main").mkdir(parents=True)
            (root / "src/data").mkdir()
            for filename in ("src/main/HOLIDAY.DPR", "src/main/STATEIO.PAS", "src/data/MAP.INC"):
                (root / filename).touch()
            (root / "original").mkdir()
            (root / "dist").mkdir()
            editions = [("holiday.exe", "HOLIDAY.EXE"), ("holiday_en.exe", "HOLIDAYE.EXE")]
            for original, packaged in editions:
                (root / "original" / original).write_bytes(b"retail")
                (root / "dist" / packaged).write_bytes(b"retail")
            for variant, marker in (("hd", "dist/HOLIDAYHD.EXE"), ("win32", "win32-prepared")):
                for original, packaged in editions:
                    output = root / "dist" / packaged
                    output.write_bytes(b"changed")
                    with self.subTest(variant=variant, original=original):
                        result = subprocess.run([build, variant], env=env, check=False)
                        self.assertEqual(result.returncode, 1)
                        self.assertFalse((root / marker).exists())
                    output.write_bytes(b"retail")
                subprocess.run([build, variant], env=env, check=True)
                self.assertTrue((root / marker).exists())

            for name, extra_define in (("HOLIDAY32", ""), ("HOLIDAY32HD", ";HD")):
                options = (root / f"dist/{name}.EXE").read_text().splitlines()
                self.assertIn(f"-DENGLISH;FREE_DATA;BILINGUAL;HD_WIN32{extra_define}", options)
                self.assertTrue((root / f"dist/{name}.MAP").is_file())
