"""Code-segment case tables with decimal and hexadecimal displacements."""

import struct
from types import SimpleNamespace
import unittest
from unittest import mock

import decompile


class CaseTableTest(unittest.TestCase):
    def test_small_table_displacements_keep_complete_entries(self):
        for table in (2, 0x20):
            with self.subTest(table=table):
                entry = table + 4
                code = bytes.fromhex('5589e53c01770a89c3d1e32effa7') + struct.pack('<H', table) + bytes.fromhex('c9cb')
                destinations = [entry + 16, entry + 16]
                data = bytes(table) + struct.pack('<2H', *destinations) + code
                segment = decompile.Segment(0, data, alloc=len(data))
                image = SimpleNamespace(program_segments=lambda seg=segment: [seg])
                with mock.patch.object(decompile, 'form_classes_by_segment', return_value={}):
                    rows = decompile.jump_tables(image)
                self.assertEqual(len(rows), 1)
                self.assertEqual((rows[0]['table'], rows[0]['count'], rows[0]['entries']),
                                 (table, 2, destinations))
