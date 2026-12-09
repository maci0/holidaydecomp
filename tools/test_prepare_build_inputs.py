"""Verify deterministic edition resources can be prepared without game binaries."""
from pathlib import Path
import hashlib
import json
import shutil
import tempfile
import unittest

from prepare_build_inputs import ROOT, icon_resources, prepare


class SourceBuildInputsTest(unittest.TestCase):
    def test_resources_and_data_without_original_executables(self):
        with tempfile.TemporaryDirectory(dir=ROOT / '.scratch') as temporary:
            root = Path(temporary)
            source = root / 'src/main'
            source.mkdir(parents=True)
            shutil.copytree(ROOT / 'src/data', root / 'src/data')
            shutil.copytree(ROOT / 'src/forms', root / 'src/forms')
            (root / 'src/runtime').mkdir()
            for name in ('GRAPHICS.PAS', 'SDKPRIM.INC'):
                shutil.copyfile(ROOT / 'src/runtime' / name, root / 'src/runtime' / name)
            for include in (root / 'src/data').glob('*.INC'):
                (source / (include.stem + '.PAS')).write_text('')
            self.assertFalse((root / 'original').exists())
            prepare(root)
            self.assertEqual(hashlib.sha256((source / 'HOLIDAY.RES').read_bytes()).hexdigest(),
                             'a95826c40a851402e0cca116a71ed41f12ba2a169d4c836e0e9f43fe1c3e4b72')
            prepare(root, target='english')
            self.assertEqual(hashlib.sha256((source / 'HOLIDAYE.RES').read_bytes()).hexdigest(),
                             '171ed28d98005b7105c6d6de8967e4302a7b91e62bb29eb2e9aef18d2853cf65')
            replacement = json.loads((root / 'src/data/free-data-icon.json').read_text())
            replacement_icon, replacement_prefix = icon_resources(replacement)
            for target, name in (('main', 'HOLIDAY.RES'), ('english', 'HOLIDAYE.RES')):
                normal = (source / name).read_bytes()
                prepare(root, target=target, free_data=True)
                free = (source / name).read_bytes()
                self.assertNotEqual(free, normal)
                self.assertTrue(free.startswith(replacement_prefix))
                self.assertIn(replacement_icon, free)
            for include in (root / 'src/data').glob('*.INC'):
                self.assertEqual((source / include.name).read_bytes(), include.read_bytes())
            for name in ('GRAPHICS.PAS', 'SDKPRIM.INC'):
                self.assertEqual((source / name).read_bytes(), (root / 'src/runtime' / name).read_bytes())
            self.assertFalse(list(root.rglob('*.EXE')))

    def test_malformed_icon_is_rejected(self):
        model = json.loads((ROOT / 'src/data/icon.json').read_text())
        model['color_index_rows'][0] = 'not a scanline'
        with self.assertRaises(ValueError):
            icon_resources(model)


if __name__ == '__main__':
    unittest.main()
