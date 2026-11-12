"""Mocked checks for the shared internal call-address map.

Covers record(0,3,0,0x41,5,0x54C8) with call at 0x40 and FFFF payload
-> (4, 0x54C8), plus non-head and import/additive negatives.
"""
import unittest
from unittest.mock import patch

import decompile


def _image(segment_data):
    image = decompile.Image.__new__(decompile.Image)
    segments = [decompile.Segment(i, d) for i, d in enumerate(segment_data)]
    segments += [decompile.Segment(i, b"") for i in range(len(segment_data), 6)]
    image.segments = segments
    return image


def _run(image, records, fn):
    with patch.object(decompile, "relocation_records", return_value=records):
        return fn(image)


class InternalCallMapTest(unittest.TestCase):
    def test_type3_direct_ffff_payload_uses_addend(self) -> None:
        data = bytearray(128)
        data[0x40] = 0x9A
        data[0x41:0x43] = (0xFFFF).to_bytes(2, "little")
        data[0x43:0x45] = (0xFFFF).to_bytes(2, "little")
        image = _image([bytes(data)])
        records = [(0, 3, 0, 0x41, 5, 0x54C8)]
        out = _run(image, records, decompile.internal_call_address_targets)
        self.assertEqual(out, {(0, 0x40): (4, 0x54C8)})
        seg_map = _run(image, records, decompile.fixup_call_targets)
        self.assertEqual(seg_map, {(0, 0x40): 4})

    def test_type3_non_head_chain_uses_addend(self) -> None:
        # Head at 0x50 (not 9A at 0x4F) -> stored word points at field of
        # call at 0x40 (field 0x43). Walk must pass through non-call head.
        data = bytearray(128)
        data[0x40] = 0x9A
        data[0x41:0x43] = (0xFFFF).to_bytes(2, "little")
        data[0x43:0x45] = (0xFFFF).to_bytes(2, "little")
        data[0x50:0x52] = (0x43).to_bytes(2, "little")
        image = _image([bytes(data)])
        records = [(0, 3, 0, 0x50, 5, 0x54C8)]
        out = _run(image, records, decompile.internal_call_address_targets)
        self.assertEqual(out, {(0, 0x40): (4, 0x54C8)})

    def test_type2_direct_uses_stored_offset(self) -> None:
        data = bytearray(128)
        data[0x40] = 0x9A
        data[0x41:0x43] = (0x54C8).to_bytes(2, "little")
        data[0x43:0x45] = (0xFFFF).to_bytes(2, "little")
        image = _image([bytes(data)])
        records = [(0, 2, 0, 0x43, 5, 0)]
        out = _run(image, records, decompile.internal_call_address_targets)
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
                    out = _run(_image([bytes(data)]), records, decompile.internal_call_address_targets)
                    self.assertEqual(out, {(0, 0x40): (4, 0x54C8), (0, 0x60): (4, 0x3456),
                                           (0, 0x70): (2 if direct else 4, 0x789A)})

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
            out = _run(image, records, decompile.internal_call_address_targets)
            self.assertEqual(out, {})


if __name__ == "__main__":
    unittest.main()
