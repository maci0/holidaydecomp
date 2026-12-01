"""Mocked checks for the shared internal call-address map.

Covers record(0,3,0,0x41,5,0x54C8) with call at 0x40 and FFFF payload
-> (4, 0x54C8), plus non-head and import/additive negatives.
"""
from pathlib import Path
from types import SimpleNamespace
import unittest
from rebrew.formats.ne_analysis import NeFixup

import decompile


def _image(segment_data):
    image = decompile.Image.__new__(decompile.Image)
    segments = [decompile.Segment(i, d) for i, d in enumerate(segment_data)]
    segments += [decompile.Segment(i, b"") for i in range(len(segment_data), 6)]
    image.segments = segments
    return image


def run_with_fixups(image, records, fn):
    native = SimpleNamespace(
        seg_count=len(image.segments),
        segment_records=[
            SimpleNamespace(index=row.index + 1, on_disk=bool(row.data), is_iterated=False)
            for row in image.segments
        ],
        seg_bytes=lambda i: image.segments[i].data,
        fixup_records=lambda i: [
            (site, NeFixup(kind, flags, target, addend))
            for segment, kind, flags, site, target, addend in records if segment == i
        ],
    )
    image.native = native
    return fn(image)


class InternalCallMapTest(unittest.TestCase):
    def test_type2_call_head_walks_tail_with_each_landing_offset(self) -> None:
        data = bytearray(128)
        data[0x20:0x25] = b"\x9a\x17\x15\x50\x00"
        data[0x50:0x52] = (0x73).to_bytes(2, "little")
        data[0x70:0x75] = b"\x9a\xac\x56\xff\xff"
        image = _image([bytes(data)])
        records = [(0, 2, 0, 0x23, 5, 0)]
        self.assertEqual(run_with_fixups(image, records, decompile.internal_call_address_targets),
                         {(0, 0x20): (4, 0x1517), (0, 0x70): (4, 0x56AC)})

    @unittest.skipUnless((Path(__file__).resolve().parent.parent / "original/holiday.exe").is_file(),
                         "local reference required")
    def test_real_call_head_chain_resolves_bitmap_and_flag_callees(self) -> None:
        image = decompile.Image(Path(__file__).resolve().parent.parent / "original/holiday.exe")
        targets = decompile.internal_call_address_targets(image)
        self.assertEqual(targets[(24, 0x141)], (28, 0x56AC))
        self.assertEqual(targets[(24, 0x10D)], (24, 0x005C))

    def test_type3_direct_ffff_payload_uses_addend(self) -> None:
        data = bytearray(128)
        data[0x40] = 0x9A
        data[0x41:0x43] = (0xFFFF).to_bytes(2, "little")
        data[0x43:0x45] = (0xFFFF).to_bytes(2, "little")
        image = _image([bytes(data)])
        records = [(0, 3, 0, 0x41, 5, 0x54C8)]
        out = run_with_fixups(image, records, decompile.internal_call_address_targets)
        self.assertEqual(out, {(0, 0x40): (4, 0x54C8)})
        seg_map = run_with_fixups(image, records, decompile.fixup_call_targets)
        self.assertEqual(seg_map, {(0, 0x40): 4})

    def test_type3_non_head_chain_uses_addend(self) -> None:
        # The far-pointer chain links offset words, including the one at 0x41.
        data = bytearray(128)
        data[0x40] = 0x9A
        data[0x41:0x43] = (0xFFFF).to_bytes(2, "little")
        data[0x43:0x45] = (0xFFFF).to_bytes(2, "little")
        data[0x50:0x52] = (0x41).to_bytes(2, "little")
        image = _image([bytes(data)])
        records = [(0, 3, 0, 0x50, 5, 0x54C8)]
        out = run_with_fixups(image, records, decompile.internal_call_address_targets)
        self.assertEqual(out, {(0, 0x40): (4, 0x54C8)})

    def test_type2_direct_uses_stored_offset(self) -> None:
        data = bytearray(128)
        data[0x40] = 0x9A
        data[0x41:0x43] = (0x54C8).to_bytes(2, "little")
        data[0x43:0x45] = (0xFFFF).to_bytes(2, "little")
        image = _image([bytes(data)])
        records = [(0, 2, 0, 0x43, 5, 0)]
        out = run_with_fixups(image, records, decompile.internal_call_address_targets)
        self.assertEqual(out, {(0, 0x40): (4, 0x54C8)})

    def test_type2_call_head_keeps_later_calls_and_direct_precedence(self) -> None:
        for terminal in (0xFFFF, 0x43):
            for direct in (False, True):
                with self.subTest(terminal=terminal, direct=direct):
                    data = bytearray(128)
                    for site, target in ((0x40, 0x54C8), (0x60, 0x3456), (0x70, 0x789A)):
                        data[site] = 0x9A
                        data[site + 1:site + 3] = target.to_bytes(2, "little")
                    for site, following in ((0x43, 0x50), (0x50, 0x63), (0x63, 0x73), (0x73, terminal)):
                        data[site:site + 2] = following.to_bytes(2, "little")
                    records = [(0, 2, 0, 0x43, 5, 0)]
                    if direct:
                        records.append((0, 2, 0, 0x73, 3, 0))
                    out = run_with_fixups(_image([bytes(data)]), records, decompile.internal_call_address_targets)
                    expected = {(0, 0x40): (4, 0x54C8), (0, 0x70): (2 if direct else 4, 0x789A)}
                    # With both heads on one cycle, neither claims the middle call directly.
                    if not (terminal == 0x43 and direct):
                        expected[(0, 0x60)] = (4, 0x3456)
                    self.assertEqual(out, expected)

    def test_import_and_additive_excluded(self) -> None:
        data = bytearray(128)
        data[0x40] = 0x9A
        data[0x41:0x43] = (0xFFFF).to_bytes(2, "little")
        data[0x43:0x45] = (0xFFFF).to_bytes(2, "little")
        image = _image([bytes(data)])
        for records in (
            [(0, 3, 1, 0x41, 5, 0x54C8)],  # import
            [(0, 3, 4, 0x41, 5, 0x54C8)],  # additive
            [(0, 2, 1, 0x43, 5, 0)],        # import type2
            [(0, 2, 4, 0x43, 5, 0)],        # additive type2
        ):
            out = run_with_fixups(image, records, decompile.internal_call_address_targets)
            self.assertEqual(out, {})


if __name__ == "__main__":
    unittest.main()
