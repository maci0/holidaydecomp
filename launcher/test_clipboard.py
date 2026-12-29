import os
import shutil
import subprocess
import sys
import tempfile
import unittest
from ctypes.util import find_library
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TEXT = b"tcInviteCode_1-2"

# Claims the clipboard as Wine 11.0 does: the claim waits in a buffer until a clipboard event arrives.
LATE_OWNER = """
import ctypes, select
from launcher.clipboard import Clipboard
clipboard = Clipboard()
x11, display = clipboard.x11, ctypes.c_void_p(clipboard.display)
fixes = ctypes.CDLL("libXfixes.so.3")
fixes.XFixesQueryExtension(display, ctypes.byref(ctypes.c_int()), ctypes.byref(ctypes.c_int()))
fixes.XFixesSelectSelectionInput(display, ctypes.c_ulong(clipboard.window), ctypes.c_ulong(clipboard.clipboard), 1)
x11.XSync(display, False)
x11.XSetSelectionOwner(clipboard.display, clipboard.clipboard, clipboard.window, 0)
print("claimed", flush=True)
select.select([x11.XConnectionNumber(display)], [], [], 20)
clipboard.share(b"%s")
""" % TEXT.decode()
OWNER = (
    "from launcher.clipboard import Clipboard; c = Clipboard(); "
    "print('claimed', flush=True); c.share(b'%s')"
) % TEXT.decode()
READER = "import sys; from launcher.clipboard import Clipboard; sys.stdout.buffer.write(Clipboard().read())"


@unittest.skipUnless(
    shutil.which("Xvfb") and find_library("X11") and find_library("Xfixes"),
    "needs Xvfb, libX11 and libXfixes",
)
class ClipboardTest(unittest.TestCase):
    def setUp(self):
        read, write = os.pipe()
        server = subprocess.Popen(["Xvfb", "-displayfd", str(write), "-screen", "0", "64x64x24", "-nolisten", "tcp"],
                                  pass_fds=[write], stderr=subprocess.DEVNULL)
        self.addCleanup(server.wait, 20)
        self.addCleanup(server.terminate)
        os.close(write)
        with open(read) as display:
            self.environment = os.environ | {"DISPLAY": ":" + display.readline().strip(), "PYTHONPATH": str(ROOT)}

    def start(self, code):
        process = subprocess.Popen([sys.executable, "-c", code], env=self.environment, stdout=subprocess.PIPE)
        assert process.stdout
        self.addCleanup(process.stdout.close)
        self.addCleanup(process.wait, 20)
        self.addCleanup(process.kill)
        self.assertEqual(process.stdout.readline(), b"claimed\n")
        return process

    def read(self):
        return subprocess.run(
            [sys.executable, "-c", READER], env=self.environment, stdout=subprocess.PIPE, timeout=20
        ).stdout

    def share(self):
        with tempfile.TemporaryDirectory() as folder:
            file = Path(folder, "code")
            file.write_bytes(TEXT)
            subprocess.run(
                [sys.executable, ROOT / "launcher/clipboard.py", file],
                env=self.environment,
                check=True,
                timeout=20,
            )
            self.assertFalse(file.exists())

    def test_a_late_owner_is_made_to_claim_the_clipboard(self):
        owner = self.start(LATE_OWNER)
        self.assertEqual(self.read(), b"")
        self.share()
        self.assertEqual(self.read(), TEXT)
        self.assertIsNone(owner.poll())

    def test_a_working_owner_keeps_the_clipboard(self):
        owner = self.start(OWNER)
        self.share()
        self.assertEqual(self.read(), TEXT)
        self.assertIsNone(owner.poll())

    def test_share_times_out_without_another_owner(self):
        code = "from launcher.clipboard import Clipboard; Clipboard().share(b'abc', timeout=0.3)"
        result = subprocess.run([sys.executable, "-c", code], env=self.environment, timeout=5)
        self.assertEqual(result.returncode, 0)


if __name__ == "__main__":
    unittest.main()
