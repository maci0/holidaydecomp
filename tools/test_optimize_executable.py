import hashlib
from pathlib import Path
import tempfile
import unittest
from unittest import mock

import optimize_executable as optimizer


class OptimizerFailureTest(unittest.TestCase):
    def test_bad_cached_tool_is_preserved_and_never_executed(self):
        with tempfile.TemporaryDirectory() as temporary:
            tool = Path(temporary) / 'W8LOSS.EXE'
            tool.write_bytes(b'wrong tool')
            with mock.patch.object(optimizer, 'urlopen') as fetch:
                with self.assertRaisesRegex(ValueError, 'checksum mismatch'):
                    optimizer.tool_bytes(tool)
                fetch.assert_not_called()
            self.assertEqual(tool.read_bytes(), b'wrong tool')

    def test_bad_download_is_not_cached(self):
        with tempfile.TemporaryDirectory() as temporary:
            tool = Path(temporary) / 'W8LOSS.EXE'
            with mock.patch.object(optimizer, 'urlopen') as fetch:
                fetch.return_value.__enter__.return_value.read.return_value = b'wrong download'
                with self.assertRaisesRegex(ValueError, 'checksum mismatch'):
                    optimizer.tool_bytes(tool)
            self.assertFalse(tool.exists())

    def test_failure_or_invalid_output_preserves_previous_package_and_raw_input(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            raw, packaged = root / 'RAW.EXE', root / 'PACK.EXE'
            raw.write_bytes(b'raw input')
            packaged.write_bytes(b'previous package')
            for code in (1, 0):
                with self.subTest(returncode=code), \
                        mock.patch.object(optimizer, 'NeImage', side_effect=[None, ValueError('invalid NE')]), \
                        mock.patch.object(optimizer, 'tool_bytes', return_value=b'checked tool'), \
                        mock.patch.object(optimizer, 'run_toolchain', return_value=mock.Mock(
                            returncode=code, stdout='log', stderr='')):
                    with self.assertRaises((RuntimeError, ValueError)):
                        optimizer.optimize(raw, packaged, root / 'tool', root / 'build')
                self.assertEqual(raw.read_bytes(), b'raw input')
                self.assertEqual(packaged.read_bytes(), b'previous package')
            with self.assertRaisesRegex(ValueError, 'must differ'):
                optimizer.optimize(raw, raw, root / 'tool', root / 'build')


ROOT = optimizer.ROOT
RAW = ROOT / 'bin/main/HOLIDAY.EXE'
PACKAGED = ROOT / 'dist/HOLIDAY.EXE'
TOOL = ROOT / 'toolchain/W8LOSS.EXE'


@unittest.skipUnless(RAW.is_file() and PACKAGED.is_file() and TOOL.is_file(),
                     'local raw and packaged images plus W8LOSS required')
class OptimizerIntegrationTest(unittest.TestCase):
    def test_fresh_packaging_preserves_declared_memory_and_link_targets(self):
        import struct
        import decompile
        from rebrew.formats.ne_analysis import NeImage, walk_fixup_chain
        from rebrew.formats.ne_loader import parse_exports, parse_imports, read_ne_header

        raw_hash = hashlib.sha256(RAW.read_bytes()).hexdigest()
        with tempfile.TemporaryDirectory(dir=ROOT / 'build') as temporary:
            root = Path(temporary)
            optimizer.optimize(RAW, root / 'FRESH.EXE', TOOL, root)
            self.assertEqual((root / 'FRESH.EXE').read_bytes(), PACKAGED.read_bytes(),
                             'packaged image is stale')
        self.assertEqual(hashlib.sha256(RAW.read_bytes()).hexdigest(), raw_hash)
        images = [NeImage(path) for path in (RAW, PACKAGED)]
        models, operating_system_fixups = [], []
        for image in images:
            segments, os_fixups = [], []
            for segment, record in enumerate(image.segment_records):
                data = decompile.logical_segment_bytes(image, segment)
                allocation = record.min_allocation or 65536
                self.assertLessEqual(len(data), allocation)
                initial = data + bytes(allocation - len(data))
                model, written = list(initial), set()
                for first, fixup in image.fixup_records(segment):
                    if fixup.relocation_type == 7:
                        os_fixups.append((segment, first, fixup.address_type, fixup.target, fixup.addend))
                        continue
                    self.assertIn(fixup.relocation_type, (0, 1))
                    self.assertIn(fixup.address_type, (2, 3, 5))
                    selector = [('segment', fixup.target, byte) for byte in range(2)]
                    offset = list(struct.pack('<H', fixup.addend))
                    if fixup.relocation_type == 1:
                        selector = [('import', fixup.target, fixup.addend, 'selector', byte) for byte in range(2)]
                        offset = [('import', fixup.target, fixup.addend, 'offset', byte) for byte in range(2)]
                    values = {2: selector, 3: offset + selector, 5: offset}[fixup.address_type]
                    for site in walk_fixup_chain(initial, first):
                        fields = set(range(site, site + len(values)))
                        self.assertLessEqual(site + len(values), allocation)
                        self.assertFalse(fields & written)
                        written.update(fields)
                        model[site:site + len(values)] = values
                segments.append((record.min_allocation, record.flags & ~8, model))
            models.append(segments)
            operating_system_fixups.append(sorted(os_fixups))
        self.assertEqual(models[0], models[1])
        self.assertEqual(operating_system_fixups[0], operating_system_fixups[1])
        for parse in (parse_imports, parse_exports):
            self.assertEqual(*(parse(image.data, *read_ne_header(image.data)) for image in images))
        from rebrew.formats import dfm
        self.assertEqual(*([image.data[start:end] for start, _, end in dfm.parse_forms(image.data)]
                           for image in images))
        self.assertEqual(*(decompile.internal_call_address_targets(decompile.Image(path))
                           for path in (RAW, PACKAGED)))
