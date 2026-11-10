from pathlib import Path
import subprocess
import sys
import unittest


class TestSourceRunner(unittest.TestCase):
    def test_keyword_runs_a_shipped_source_test(self):
        root = Path(__file__).resolve().parent.parent
        # The child is a subprocess of the suite, which holds .scratch/proj.lock.
        # The inner run_tests.py takes that lock itself; without letting it
        # inherit the lock descriptor (Python subprocess closes fds by default
        # via subprocess.run(close_fds=True)), the inner runner deadlocks
        # against the parent held lock for the full 60s timeout. Smallest fix
        # to the pre-existing infra bug: pass the descriptor through.
        import os
        lock_path = root / ".scratch" / "proj.lock"
        fd = None
        try:
            fd = os.open(str(lock_path), os.O_RDWR | os.O_CREAT)
            os.set_inheritable(fd, True)
            pass_fds = (fd,)
        except OSError:
            pass_fds = ()
        result = subprocess.run(
            [sys.executable, "tools/run_tests.py", "test_cleanup_preserves_reconstructed_source"],
            cwd=root, capture_output=True, text=True, timeout=60,
            pass_fds=pass_fds,
        )
        if fd is not None:
            try:
                os.close(fd)
            except OSError:
                pass
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertIn("Ran 1 test", result.stdout + result.stderr)


if __name__ == "__main__":
    unittest.main()
