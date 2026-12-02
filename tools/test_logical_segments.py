"""Logical NE data must be expanded before applying DS offsets."""

from pathlib import Path
from types import SimpleNamespace
import struct
import re
import unittest
from unittest import mock

import decompile
import gen_data
from rebrew.formats.ne_analysis import NeImage
from rebrew.formats.ne_loader import NeParseError


ORIGINAL = Path(__file__).resolve().parent.parent / "original/holiday.exe"


class LogicalSegmentsTest(unittest.TestCase):
    def test_pool_chunks_preserve_bytes_and_complete_control_tables(self):
        logical = (bytes(range(256)) * 75)[:gen_data.GAME_DATA_END]
        image = SimpleNamespace(data_segment=lambda: SimpleNamespace(data=logical))
        chunks = gen_data.chunks(image)
        self.assertEqual(b"".join(blob for _, blob in chunks), logical)
        for address, (_, _, slots) in gen_data.CONTROL_VMTS.items():
            with self.subTest(table=hex(address)):
                self.assertTrue(any(start <= address and address + 8 + 4 * len(slots) <= start + len(blob)
                                    for start, blob in chunks))

    @mock.patch.object(gen_data, "CONTROL_VMTS", {})
    def test_typed_views_preserve_the_single_constant_pool(self):
        logical = (bytes(range(256)) * 75)[:19074]
        image = SimpleNamespace(data_segment=lambda: SimpleNamespace(data=logical))
        source, size = gen_data.unit_source(image)
        self.assertNotRegex(source, r'(?im)^\s*asm\b|\binline\s*\(')
        with mock.patch.object(gen_data, "LOGICAL_VIEWS", {}):
            untyped, untyped_size = gen_data.unit_source(image)
        self.assertEqual(size, untyped_size)
        def pool(text):
            constants = text.split("const\n", 1)[1].split("\nvar\n", 1)[0]
            return bytes(int(value, 16) for value in re.findall(r"\$([0-9A-F]{2})", constants))
        # Only the game's range is copied; DCC and the stock units emit the rest.
        game = logical[gen_data.GAME_DATA_START:gen_data.GAME_DATA_END]
        self.assertEqual(pool(source), game)
        self.assertEqual(pool(untyped), game)
        self.assertIn("D00A0: Byte absolute Data0000_00A0;", source)
        self.assertIn("PadData1200_00CA: array[0..127] of Byte absolute PadData1200_00CA_L0000;", source)
        self.assertIn("D1334: array[0..7] of Byte absolute PadData1200_00CA_L006A;", source)
        with mock.patch.object(gen_data, "LOGICAL_VIEWS", {19074: ("Bad", "Word", 2)}):
            with self.assertRaises(AssertionError):
                gen_data.unit_source(image)

    @unittest.skipUnless(ORIGINAL.is_file(), "local reference required")
    def test_real_loader_expands_dgroup_before_vmt_lookup(self):
        physical = NeImage(ORIGINAL)
        self.assertTrue(physical.segment_records[34].is_iterated)
        self.assertEqual(len(physical.seg_bytes(34)), 11641)
        image = decompile.Image(ORIGINAL)
        logical = image.data_segment().data
        self.assertEqual(len(logical), 19074)
        self.assertEqual(logical[0x1492:0x1496], struct.pack("<HH", 0x10F, 0xFEF1))
        self.assertEqual(logical[0x149A:0x149C], struct.pack("<H", 0x00B3))
        self.assertNotEqual(physical.seg_bytes(34)[0x149A:0x149C], logical[0x149A:0x149C])
        self.assertEqual(image.segments[24].data, physical.seg_bytes(24))

    @unittest.skipUnless(ORIGINAL.is_file(), "local reference required")
    def test_distributed_data_keeps_one_local_allocation_per_backing(self):
        blocks, mapping, support, aliases, _, compatibility, _ = gen_data.distributed_data(
            decompile.Image(ORIGINAL))
        includes = gen_data.data_includes(blocks, support, aliases)
        self.assertNotRegex(compatibility, r'(?im)^const\b')
        definitions = []
        for filename, source in includes.items():
            self.assertEqual(source.count('TByteSet = set of'), int(filename == 'SEG24.INC'))
            definitions.extend(re.findall(r'^  (\w+): (?:array|packed record)', source, re.M))
        for _, _, name in gen_data._data_layout(decompile.Image(ORIGINAL))[2]:
            self.assertEqual(definitions.count(name), 1, name)
            self.assertIn(name + ':', includes[mapping[name] + '.INC'])
        self.assertEqual(mapping['D0040'], 'DATEN')
        self.assertEqual(mapping['ClassSlotIndices'], 'GFX')
        self.assertEqual(mapping['TByteSet'], 'SEG24')

    def test_invalid_iteration_records_are_rejected(self):
        for stored in (b"\x01", struct.pack("<HH", 1, 2) + b"x",
                       struct.pack("<HH", 0, 1) + b"x",
                       struct.pack("<HH", 1, 0),
                       struct.pack("<HH", 0xFFFF, 2) + b"xx"):
            with self.subTest(stored=stored):
                image = SimpleNamespace(seg_bytes=lambda _: stored,
                                        segment_records=[SimpleNamespace(is_iterated=True)])
                with self.assertRaises(NeParseError):
                    decompile.logical_segment_bytes(image, 0)
