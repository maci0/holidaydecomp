from pathlib import Path
import os
import subprocess
import sys
import unittest


class TestSourceRunner(unittest.TestCase):
    def test_keyword_runs_a_shipped_source_test(self):
        root = Path(__file__).resolve().parent.parent
        # Under `make coverage` the nested run's workers would reuse the outer
        # gwN names and overwrite the outer run's per-worker coverage files.
        env = {key: value for key, value in os.environ.items() if not key.startswith("SLIPCOVER_")}
        result = subprocess.run(
            [sys.executable, "tools/run_tests.py", "test_cleanup_preserves_reconstructed_source"],
            cwd=root, capture_output=True, text=True, timeout=120, env=env,
        )
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertRegex(result.stdout, r"\b1 passed\b")


if __name__ == "__main__":
    unittest.main()
