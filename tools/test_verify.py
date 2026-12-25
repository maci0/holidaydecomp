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
                "uv": r'''set -eu
case "$*" in
    *prepare_feature_inputs.py\ win16*) touch "$6/HOLIDAY.DPR" ;;
    *prepare_feature_inputs.py\ win32*) mkdir -p "$6"; touch win32-prepared ;;
    *--dcc-args=*FREE_DATA*)
        test -f "$6"
        test "$6" != src/main/HOLIDAY.DPR
        status=${DCC_STATUS:-0}
        if [ "$status" -ne 0 ]; then exit "$status"; fi
        printf '%s\n' "$@" > compiler-options
        while [ "$1" != --output ]; do shift; done
        mkdir -p "$(dirname "$2")"
        mv compiler-options "$2"
        ;;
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
            for checker in ("tools/lan/LANREAD.DPR", "src/probes/lan/LANSTATECHECK.DPR"):
                (root / checker).parent.mkdir(parents=True)
                (root / checker).touch()
            env = os.environ | {"PATH": f"{root}:{os.environ['PATH']}", "DELPHI32": str(root / "sdk")}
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

            for target, args, marker, defines in (
                ("english", ["hd"], "dist/HOLIDAYHD.EXE", "-DENGLISH;FREE_DATA;BILINGUAL;HD"),
                ("main", ["main", "--free-data"], "dist/free-data/main/HOLIDAY.EXE", "-DFREE_DATA"),
                ("english", ["english", "--free-data"], "dist/free-data/english/HOLIDAYE.EXE", "-DFREE_DATA"),
            ):
                with self.subTest(args=args):
                    output = root / marker
                    failed = subprocess.run([build, *args], env=env | {"DCC_STATUS": "19"}, check=False)
                    self.assertEqual(failed.returncode, 19)
                    self.assertFalse(output.exists())
                    subprocess.run([build, *args], env=env, check=True)
                    options = output.read_text().splitlines()
                    self.assertEqual(options[6:9], ["--target", target, f"--dcc-args={defines}"])
                    self.assertIn(marker.replace(".EXE", ".MAP"), options)

            subprocess.run([build, "win32"], env=env, check=True)
            self.assertTrue((root / "win32-prepared").exists())
            for name, defines in (("HOLIDAY32", "HD_WIN32"), ("HOLIDAY32E", "ENGLISH;HD_WIN32"),
                                  ("HOLIDAYPLUS", "ENGLISH;HD_WIN32;FREE_DATA;BILINGUAL;HD;MULTIPLAYER")):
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
            for name, defines in (("HOLIDAY32", "HD_WIN32"), ("HOLIDAY32E", "ENGLISH;HD_WIN32"),
                                  ("HOLIDAYPLUS", "ENGLISH;HD_WIN32;FREE_DATA;BILINGUAL;HD;MULTIPLAYER")):
                options = (root / f"dist/{name}.EXE").read_text().splitlines()
                self.assertIn(f"-D{defines}", options)
                self.assertIn(r"-UZ:\opt\bcc56\LIB\Obj", options)
                self.assertEqual(options[-5:], ["-$H-", "-$J+", "-$A-", "-$Z1", "HOLIDAY.DPR"])
                self.assertTrue((root / f"dist/{name}.MAP").is_file())
