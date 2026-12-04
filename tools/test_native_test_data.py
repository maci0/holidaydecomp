"""Flat probes rebind data views while preserving real procedure providers."""
import unittest
from unittest.mock import patch

import native_test_data


class NativeTestDataTest(unittest.TestCase):
    def test_only_verified_data_owners_are_rebound(self):
        with patch.object(native_test_data, '_fixture', return_value=(
                'fixture', {'MapFacing': 'DATEN', 'Data3C00': 'UBERMENU'})):
            self.assertEqual(native_test_data.flat_data_source(), 'fixture')
            self.assertEqual(native_test_data.flat_data_references(
                'DATEN.MapFacing; UBERMENU.Data3C00; DATEN.DeactivateModeButton; '
                'GFX.MapFacing; MapFacing;'),
                'DataVal.MapFacing; DataVal.Data3C00; DATEN.DeactivateModeButton; '
                'GFX.MapFacing; MapFacing;')
