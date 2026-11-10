"""Regression checks for chained-head atype-2 call targets (see decompile).

A chain head whose record offset is not preceded by 9A can still head a
far-call chain: the raw word stored at the record offset points at the
first call's segment word, and that call inherits the record's target.
The 9A test belongs on the landing site, after walking the raw word.
"""
import unittest
from unittest.mock import patch

import decompile


def _image(segment_data, records):
    image = decompile.Image.__new__(decompile.Image)
    segments = [decompile.Segment(i, d) for i, d in enumerate(segment_data)]
    # fixup targets are 1-based and must name a real segment.
    segments += [decompile.Segment(i, b"") for i in range(len(segment_data), 6)]
    image.segments = segments
    with patch.object(decompile, "relocation_records", return_value=records):
        return decompile.fixup_call_targets(image)


class ChainedHeadTest(unittest.TestCase):
    def test_non_call_head_points_to_call(self) -> None:
        # Call at 20 (9A, offset 0x100, seg word field at 23), terminal FFFF.
        # Head record at 40 (not 9A at 37), stored word 23 -> call segment field.
        data = bytearray(64)
        data[20] = 0x9A
        data[21:23] = (0x100).to_bytes(2, "little")
        data[23:25] = (0xFFFF).to_bytes(2, "little")
        data[40:42] = (23).to_bytes(2, "little")
        out = _image([bytes(data)], [(0, 2, 0, 40, 6, 0)])
        self.assertEqual(out, {(0, 20): 5})

    def test_head_filter_is_after_walk_not_at_head(self) -> None:
        # Same layout, but the landing word is not a call: no target.
        data = bytearray(64)
        data[40:42] = (23).to_bytes(2, "little")  # byte at 20 is 0x00
        out = _image([bytes(data)], [(0, 2, 0, 40, 6, 0)])
        self.assertEqual(out, {})

    def test_import_record_ignored(self) -> None:
        data = bytearray(64)
        data[20] = 0x9A
        data[40:42] = (23).to_bytes(2, "little")
        out = _image([bytes(data)], [(0, 2, 1, 40, 6, 153)])  # rtype=1 import
        self.assertEqual(out, {})

    def test_out_of_bounds_and_terminal_ignored(self) -> None:
        data = bytearray(64)
        data[40:42] = (0xFFFF).to_bytes(2, "little")
        self.assertEqual(_image([bytes(data)], [(0, 2, 0, 40, 6, 0)]), {})
        self.assertEqual(_image([bytes(data)], [(0, 2, 0, 63, 6, 0)]), {})
        self.assertEqual(_image([bytes(data)], [(0, 2, 0, 40, 99, 0)]), {})

    def test_direct_9a_head_unchanged(self) -> None:
        data = bytearray(64)
        data[20] = 0x9A
        out = _image([bytes(data)], [(0, 2, 0, 23, 6, 0)])
        self.assertEqual(out, {(0, 20): 5})

    def test_every_call_landing_mapped_through_non_call(self) -> None:
        # nonCALL head -> CALL -> nonCALL word -> CALL: both calls inherit the
        # head target. The loader patches every word in the chain, so stopping
        # at the first call would leave the second call unmapped.
        # Call A at 20, seg field 23; word at 30 (non-call link) -> 53;
        # Call B at 50, seg field 53, terminal FFFF. Head at 40 -> 23.
        data = bytearray(80)
        data[20] = 0x9A
        data[23:25] = (30).to_bytes(2, "little")
        data[30:32] = (53).to_bytes(2, "little")
        data[50] = 0x9A
        data[51:53] = (0x200).to_bytes(2, "little")
        data[53:55] = (0xFFFF).to_bytes(2, "little")
        data[40:42] = (23).to_bytes(2, "little")
        out = _image([bytes(data)], [(0, 2, 0, 40, 6, 0)])
        self.assertEqual(out, {(0, 20): 5, (0, 50): 5})

    def test_direct_record_not_overwritten_by_chain_walk(self) -> None:
        # The walk from the chained head reaches call B, but a direct record
        # already claimed B for a different target: the direct target stays.
        data = bytearray(80)
        data[20] = 0x9A
        data[23:25] = (30).to_bytes(2, "little")
        data[30:32] = (53).to_bytes(2, "little")
        data[50] = 0x9A
        data[53:55] = (0xFFFF).to_bytes(2, "little")
        data[40:42] = (23).to_bytes(2, "little")
        out = _image([bytes(data)], [(0, 2, 0, 40, 6, 0), (0, 2, 0, 53, 4, 0)])
        self.assertEqual(out, {(0, 20): 5, (0, 50): 3})

    def test_zero_word_is_valid_offset_followed(self) -> None:
        # No assumed 0 terminal: 0x0000 is a valid offset. The walk
        # follows it to offset zero, reads the word there (23 -> call),
        # and maps the call. Only 0xFFFF terminates.
        data = bytearray(64)
        data[20] = 0x9A
        data[23:25] = (0xFFFF).to_bytes(2, "little")
        data[0:2] = (23).to_bytes(2, "little")  # link stored at offset zero
        data[40:42] = (0).to_bytes(2, "little")  # head word -> offset zero
        out = _image([bytes(data)], [(0, 2, 0, 40, 6, 0)])
        self.assertEqual(out, {(0, 20): 5})

    def test_cycle_ends_walk(self) -> None:
        data = bytearray(64)
        data[40:42] = (44).to_bytes(2, "little")
        data[44:46] = (40).to_bytes(2, "little")
        self.assertEqual(_image([bytes(data)], [(0, 2, 0, 40, 6, 0)]), {})

    def test_additive_rtype_not_followed_as_chain(self) -> None:
        # rtype & 3 == 0 includes additive (bit 2), but an additive
        # payload is not proven as a loader chain head. Even when its
        # chain resembles a CALL field (9A at the landing), an additive
        # chained head must not be followed without primary loader
        # proof. Imports (bits 0/1) stay excluded; a direct additive
        # head that is itself a CALL is likewise not trusted here.
        data = bytearray(64)
        data[20] = 0x9A
        data[23:25] = (0xFFFF).to_bytes(2, "little")
        data[40:42] = (23).to_bytes(2, "little")
        out = _image([bytes(data)], [(0, 2, 4, 40, 6, 0)])  # additive chaining
        self.assertEqual(out, {})
        out = _image([bytes(data)], [(0, 2, 4, 23, 6, 0)])  # additive direct CALL
        self.assertEqual(out, {})
        out = _image([bytes(data)], [(0, 2, 5, 40, 6, 0)])  # additive + import
        self.assertEqual(out, {})
        out = _image([bytes(data)], [(0, 2, 0, 40, 6, 0)])  # plain internal
        self.assertEqual(out, {(0, 20): 5})

    def test_out_of_bounds_hop_ignored(self) -> None:
        # A hop past the end of the segment ends the walk with no further sites.
        data = bytearray(64)
        data[20] = 0x9A
        data[40:42] = (60).to_bytes(2, "little")  # word at 60 points beyond
        data[60:62] = (0x7FFE).to_bytes(2, "little")
        out = _image([bytes(data)], [(0, 2, 0, 40, 6, 0)])
        self.assertEqual(out, {})

    def test_multi_hop_through_data_table(self) -> None:
        # Original shape 5:0x1c -> 0x18 -> 0x2b2 (call at 0x2af): the head
        # word points at a data word, which points at the call's segment
        # field. The loader's chain walk follows typed words, so the call
        # inherits the head target even though the first landing is not 9A.
        data = bytearray(80)
        data[20] = 0x9A
        data[21:23] = (0x1899).to_bytes(2, "little")
        data[23:25] = (0xFFFF).to_bytes(2, "little")
        data[30:32] = (23).to_bytes(2, "little")  # data word: next link
        data[40:42] = (30).to_bytes(2, "little")  # head word: into data word
        out = _image([bytes(data)], [(0, 2, 0, 40, 6, 0)])
        self.assertEqual(out, {(0, 20): 5})


if __name__ == "__main__":
    unittest.main()
