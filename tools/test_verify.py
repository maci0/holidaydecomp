"""Check that verification rejects an unequal packaged executable."""

import os
import subprocess
import tempfile
import unittest
from pathlib import Path

WIN32_BUILDS = (("HOLIDAY32", "WIN32"), ("HOLIDAY32E", "EXPANDED;ENGLISH;WIN32"),
                ("HOLIDAY32X", "EXPANDED;ERWEITERT;WIN32"), ("HOLIDAYPLUS", "EXPANDED;ENGLISH;WIN32;PLUS"))


class VerifyTest(unittest.TestCase):
    def test_comparison_status_is_preserved(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "verify.sh").write_text((Path(__file__).resolve().parent.parent / "verify.sh").read_text())
            build = root / "build.sh"
            build.write_text('#!/bin/sh\n[ "$#" -eq 1 ] && [ "$1" = retail ]\n')
            build.chmod(0o755)
            make = root / "make"
            make.write_text('#!/bin/sh\nprintf "%s\\n" "$@" >> steps\n')
            make.chmod(0o755)
            reference = root / "original/game/holiuvbe.exe"
            launcher = root / "bin/holiuvbe/HOLIUVBE.EXE"
            reference.parent.mkdir(parents=True)
            launcher.parent.mkdir(parents=True)
            launcher.write_bytes(b"launcher")
            env = os.environ | {"PATH": f"{root}:{os.environ['PATH']}"}
            steps = root / "steps"
            for status, contents in ((0, b"launcher"), (1, b"different"), (2, None)):
                with self.subTest(status=status):
                    steps.unlink(missing_ok=True)
                    if contents is None:
                        reference.unlink()
                    else:
                        reference.write_bytes(contents)
                    result = subprocess.run(["sh", str(root / "verify.sh")], env=env, check=False)
                    self.assertEqual(result.returncode, status)
                    expected_steps = ["holiuvbe", "check"] if status == 0 else ["holiuvbe"]
                    self.assertEqual(steps.read_text().splitlines(), expected_steps)

    def test_variant_builds_require_all_retail_matches(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            build = root / "build.sh"
            build.write_bytes((Path(__file__).resolve().parent.parent / "build.sh").read_bytes())
            build.chmod(0o755)
            tools = {
                "uv": r'''set -eu
case "$*" in
    *prepare_feature_inputs.py\ win32*|*prepare_feature_inputs.py\ plus*) mkdir -p "$6"; touch win32-prepared ;;
esac
''',
                "winepath": 'printf "%s\\n" "$2"\n',
                "i686-w64-mingw32-windres": "exit 0\n",
                "wine": 'for name; do :; done\nname=${name%.*}\nprintf "%s\\n" "$@" > "$name.exe"\ntouch "$name.map"\n',
            }
            for name, body in tools.items():
                tool = root / name
                tool.write_text("#!/bin/sh\n" + body)
                tool.chmod(0o755)
            (root / "sdk/BIN").mkdir(parents=True)
            (root / "sdk/BIN/DCC32.EXE").touch()
            for checker in ("tools/lan/LANREAD.DPR", "src/probes/lan/LANSTATECHECK.DPR", "src/probes/lan/LANDTS.DPR",
                            "src/probes/ACHIEVECHECK.DPR"):
                (root / checker).parent.mkdir(parents=True, exist_ok=True)
                (root / checker).touch()
            env = os.environ | {"PATH": f"{root}:{os.environ['PATH']}", "DELPHI32": str(root / "sdk")}
            (root / "original").mkdir()
            (root / "dist").mkdir()
            editions = [("holiday.exe", "HOLIDAY.EXE"), ("holiday_en.exe", "HOLIDAYE.EXE"),
                        ("holiday_erw.exe", "HOLIDAYX.EXE"), ("holiday_jp.exe", "HOLIDAYJ.EXE")]
            for original, packaged in editions:
                (root / "original" / original).write_bytes(b"retail")
                (root / "dist" / packaged).write_bytes(b"retail")
            for original, packaged in editions:
                output = root / "dist" / packaged
                output.write_bytes(b"changed")
                with self.subTest(original=original):
                    result = subprocess.run([build, "win32"], env=env, check=False)
                    self.assertEqual(result.returncode, 1)
                    self.assertFalse((root / "win32-prepared").exists())
                output.write_bytes(b"retail")

            subprocess.run([build, "win32"], env=env, check=True)
            self.assertTrue((root / "win32-prepared").exists())
            for name, defines in WIN32_BUILDS:
                options = (root / f"dist/{name}.EXE").read_text().splitlines()
                self.assertIn(f"-D{defines}", options)

            docker = root / "docker"
            docker.write_text(
                "#!/bin/sh\n"
                "set -eu\n"
                "while [ \"$1\" != --entrypoint ]; do shift; done\n"
                "shift 3\n"
                "if [ \"$1\" = /opt/bcc56/BIN/DCC32.EXE ]; then\n"
                "    shift\n"
                "    for name; do :; done\n"
                "    name=${name%.*}\n"
                "    printf '%s\\n' \"$@\" > \"$name.exe\"\n"
                "    touch \"$name.map\"\n"
                "fi\n"
            )
            docker.chmod(0o755)
            docker_env = {k: v for k, v in env.items() if k != "DELPHI32"}
            subprocess.run([build, "win32"], env=docker_env, check=True)
            for name, defines in WIN32_BUILDS:
                options = (root / f"dist/{name}.EXE").read_text().splitlines()
                self.assertIn(f"-D{defines}", options)
                self.assertIn(r"-UZ:\opt\bcc56\LIB\Obj", options)
                self.assertEqual(options[-5:], ["-$H-", "-$J+", "-$A-", "-$Z1", "HOLIDAY.DPR"])
                self.assertTrue((root / f"dist/{name}.MAP").is_file())
