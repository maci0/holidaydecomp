"""Hand text that was just copied under Wine to the other programs. Usage: python3 clipboard.py FILE

Wine 10.17 to 11.13 leaves its claim to the X11 clipboard in a buffer until another program copies something; Wine
commit a33000a6a0 fixes that. If others cannot read the text, this script copies it, and Wine takes over again. FILE has
the text; it is deleted.
"""

import ctypes
import select
import sys
import time
from ctypes import byref, c_char_p, c_int, c_long, c_ulong, c_void_p
from pathlib import Path

READS = 3
READ_TIME = 1.0  # seconds
PAUSE = 0.1
SHARE_TIMEOUT = 20.0  # seconds; avoids orphan processes if no X11 owner claims selection
SELECTION_CLEAR, SELECTION_REQUEST, SELECTION_NOTIFY = 29, 30, 31
ATOM = 4
Event = c_long * 24  # an XEvent; all members of the selection events are as wide as a long or padded to it


class Clipboard:
    def __init__(self) -> None:
        self.x11 = x11 = ctypes.CDLL("libX11.so.6")
        x11.XOpenDisplay.restype = c_void_p
        x11.XDefaultRootWindow.restype = x11.XCreateSimpleWindow.restype = x11.XInternAtom.restype = c_ulong
        x11.XGetSelectionOwner.restype = c_ulong
        x11.XConnectionNumber.restype = c_int
        self.display = x11.XOpenDisplay(None)
        if not self.display:
            raise OSError("no X11 display")
        x11.XDefaultRootWindow.argtypes = [c_void_p]
        x11.XConnectionNumber.argtypes = [c_void_p]
        x11.XInternAtom.argtypes = [c_void_p, c_char_p, c_int]
        x11.XCreateSimpleWindow.argtypes = [c_void_p, c_ulong, *[c_int] * 5, c_ulong, c_ulong]
        x11.XConvertSelection.argtypes = [c_void_p, *[c_ulong] * 5]
        x11.XSetSelectionOwner.argtypes = [c_void_p, *[c_ulong] * 3]
        x11.XGetSelectionOwner.argtypes = [c_void_p, c_ulong]
        x11.XGetWindowProperty.argtypes = [c_void_p, c_ulong, c_ulong, c_long, c_long, c_int, c_ulong, *[c_void_p] * 5]
        x11.XChangeProperty.argtypes = [c_void_p, *[c_ulong] * 3, c_int, c_int, c_void_p, c_int]
        x11.XSendEvent.argtypes = [c_void_p, c_ulong, c_int, c_long, c_void_p]
        x11.XFlush.argtypes = [c_void_p]
        x11.XPending.argtypes = [c_void_p]
        x11.XNextEvent.argtypes = [c_void_p, c_void_p]
        x11.XFree.argtypes = [c_void_p]
        self.window = x11.XCreateSimpleWindow(self.display, x11.XDefaultRootWindow(self.display), 0, 0, 1, 1, 0, 0, 0)
        self.clipboard, self.targets, self.utf8, self.string_atom, self.text_plain, self.property = (
            x11.XInternAtom(self.display, name, False) for name in
            (b"CLIPBOARD", b"TARGETS", b"UTF8_STRING", b"STRING", b"text/plain;charset=utf-8", b"HOLIDAY_COPY"))
        # A program that asks for the text and closes its window must not end this script.
        self.ignore = ctypes.CFUNCTYPE(c_int, c_void_p, c_void_p)(lambda display, error: 0)
        x11.XSetErrorHandler(self.ignore)

    def read(self) -> bytes:
        """The text other programs get now, or b""."""
        event = Event()
        while self.x11.XPending(self.display):
            self.x11.XNextEvent(self.display, event)
        self.x11.XConvertSelection(self.display, self.clipboard, self.utf8, self.property, self.window, 0)
        self.x11.XFlush(self.display)
        end = time.monotonic() + READ_TIME
        fd = self.x11.XConnectionNumber(self.display)
        got_notify = False
        while time.monotonic() < end:
            if not self.x11.XPending(self.display):
                wait = max(0.0, min(0.05, end - time.monotonic()))
                select.select([fd], [], [], wait)
                continue
            self.x11.XNextEvent(self.display, event)
            if event[0] & 0xFF == SELECTION_NOTIFY:
                got_notify = event[7] != 0
                break
        if not got_notify:
            return b""
        kind, size, rest, data, form = c_ulong(), c_ulong(), c_ulong(), c_void_p(), c_int()
        status = self.x11.XGetWindowProperty(self.display, self.window, self.property, 0, 1 << 16, True, 0,
                                             byref(kind), byref(form), byref(size), byref(rest), byref(data))
        try:
            if status != 0 or form.value != 8 or not data.value:
                return b""
            return ctypes.string_at(data, size.value)
        finally:
            if data.value:
                self.x11.XFree(data)

    def share(self, text: bytes, timeout: float = SHARE_TIMEOUT) -> None:
        """Own the clipboard until another program does or timeout elapses."""
        self.x11.XSetSelectionOwner(self.display, self.clipboard, self.window, 0)
        self.x11.XFlush(self.display)
        if self.x11.XGetSelectionOwner(self.display, self.clipboard) != self.window:
            return
        event = Event()
        fd = self.x11.XConnectionNumber(self.display)
        deadline = time.monotonic() + timeout
        while True:
            if not self.x11.XPending(self.display):
                remaining = deadline - time.monotonic()
                if remaining <= 0:
                    return
                select.select([fd], [], [], min(0.5, remaining))
                continue
            self.x11.XNextEvent(self.display, event)
            if event[0] & 0xFF == SELECTION_CLEAR:
                return
            if event[0] & 0xFF == SELECTION_REQUEST:
                requestor, selection, target, prop, stamp = event[5:10]
                prop = prop or target
                if target == self.targets:
                    known = (c_ulong * 4)(self.targets, self.utf8, self.text_plain, self.string_atom)
                    self.x11.XChangeProperty(self.display, requestor, prop, ATOM, 32, 0, known, 4)
                elif target in (self.utf8, self.text_plain, self.string_atom):
                    self.x11.XChangeProperty(self.display, requestor, prop, target, 8, 0, text, len(text))
                else:
                    prop = 0
                answer = Event(SELECTION_NOTIFY, 0, 0, 0, requestor, selection, target, prop, stamp)
                self.x11.XSendEvent(self.display, requestor, False, 0, answer)
                self.x11.XFlush(self.display)


def main() -> None:
    file = Path(sys.argv[1])
    text = file.read_bytes()
    file.unlink()
    clipboard = Clipboard()
    for _ in range(READS):
        if clipboard.read() == text:
            return
        time.sleep(PAUSE)
    clipboard.share(text)


if __name__ == "__main__":
    main()
