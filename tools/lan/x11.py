"""Clicks and pictures over one connection to an X server, which takes a fraction of a millisecond."""

from __future__ import annotations

import ctypes
from ctypes import POINTER, Structure, byref, c_char_p, c_int, c_uint, c_ulong, c_void_p

ALL_PLANES = c_ulong(-1).value
Z_PIXMAP = 2


class XImage(Structure):
    _fields_ = [("width", c_int), ("height", c_int), ("xoffset", c_int), ("format", c_int), ("data", c_void_p),
                ("byte_order", c_int), ("bitmap_unit", c_int), ("bitmap_bit_order", c_int), ("bitmap_pad", c_int),
                ("depth", c_int), ("bytes_per_line", c_int)]


class Screen:
    def __init__(self, name: str) -> None:
        self.x11, self.test = ctypes.CDLL("libX11.so.6"), ctypes.CDLL("libXtst.so.6")
        self.x11.XOpenDisplay.argtypes, self.x11.XOpenDisplay.restype = [c_char_p], c_void_p
        self.x11.XDefaultRootWindow.argtypes, self.x11.XDefaultRootWindow.restype = [c_void_p], c_ulong
        self.x11.XGetImage.argtypes = [c_void_p, c_ulong, c_int, c_int, c_uint, c_uint, c_ulong, c_int]
        self.x11.XGetImage.restype = POINTER(XImage)
        self.x11.XDestroyImage.argtypes = [POINTER(XImage)]
        self.x11.XTranslateCoordinates.argtypes = [c_void_p, c_ulong, c_ulong, c_int, c_int, POINTER(c_int), POINTER(c_int), POINTER(c_ulong)]
        self.x11.XFlush.argtypes = self.x11.XCloseDisplay.argtypes = [c_void_p]
        self.test.XTestFakeButtonEvent.argtypes = [c_void_p, c_uint, c_int, c_ulong]
        self.display = self.x11.XOpenDisplay(name.encode())
        if not self.display:
            raise OSError(f"no X server at {name}")
        self.root = self.x11.XDefaultRootWindow(self.display)

    def __enter__(self) -> Screen:
        return self

    def __exit__(self, *_: object) -> None:
        self.x11.XCloseDisplay(self.display)

    def place(self, window: int) -> tuple[int, int]:
        """Of the window's upper left corner."""
        x, y, child = c_int(), c_int(), c_ulong()
        self.x11.XTranslateCoordinates(self.display, window, self.root, 0, 0, byref(x), byref(y), byref(child))
        return x.value, y.value

    def picture(self, x: int, y: int, width: int, height: int) -> bytes:
        image = self.x11.XGetImage(self.display, self.root, x, y, width, height, ALL_PLANES, Z_PIXMAP)
        if not image:
            raise OSError(f"no picture of {width}x{height}+{x}+{y}")
        result = ctypes.string_at(image.contents.data, image.contents.bytes_per_line * height)
        self.x11.XDestroyImage(image)
        return result

    def button(self, down: bool) -> None:
        self.test.XTestFakeButtonEvent(self.display, 1, int(down), 0)
        self.x11.XFlush(self.display)
