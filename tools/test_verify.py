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
