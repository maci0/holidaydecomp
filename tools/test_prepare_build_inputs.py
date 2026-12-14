"""Verify deterministic edition resources can be prepared without game binaries."""
from pathlib import Path
import hashlib
import json
import shutil
import tempfile
import unittest

from rebrew.formats import dfm

from gen_forms import load_forms
from prepare_build_inputs import ROOT, icon_resources, prepare


class SourceBuildInputsTest(unittest.TestCase):
    def test_resources_and_data_without_original_executables(self):
        with tempfile.TemporaryDirectory(dir=ROOT / '.scratch') as temporary:
            root = Path(temporary)
            source = root / 'src/main'
            source.mkdir(parents=True)
            (source / 'HOLIDAY.DPR').write_text('program HOLIDAY;')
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
            retail_inputs = {path.name: path.read_bytes() for path in source.iterdir()}
            for target, name in (('main', 'HOLIDAY.RES'), ('english', 'HOLIDAYE.RES')):
                win16 = root / f'win16-{target}'
                prepare(root, target=target, free_data=True, win16_dir=win16)
                free = (win16 / name).read_bytes()
                self.assertNotEqual(free, retail_inputs[name])
                self.assertTrue(free.startswith(replacement_prefix))
                self.assertIn(replacement_icon, free)
                self.assertEqual((win16 / 'HOLIDAY.DPR').read_bytes(), retail_inputs['HOLIDAY.DPR'])
                for filename in ('GRAPHICS.PAS', 'SDKPRIM.INC', 'DATEN.INC'):
                    self.assertEqual((win16 / filename).read_bytes(), retail_inputs[filename])
            win32 = root / 'win32'
            prepare(root, target='english', free_data=True, win32_dir=win32)
            for filename in ('HOLIDAY.DPR', 'DATEN.PAS', 'DATEN.INC'):
                self.assertEqual((win32 / filename).read_bytes(), retail_inputs[filename])
            self.assertFalse((win32 / 'GRAPHICS.PAS').exists())
            self.assertEqual((win32 / 'HD.ico').read_bytes(), replacement_icon)
            rc = (win32 / 'HOLIDAYE.rc').read_text().splitlines()
            self.assertEqual(rc[:2], ['LANGUAGE 0, 0', 'MAINICON ICON "HD.ico"'])
            forms = load_forms(root / 'src/forms/layouts.json', target='english')
            self.assertEqual(rc[2:], [f'{form.cls.upper()} RCDATA "{form.cls.upper()}.dfm"' for form in forms])
            for form in forms:
                stream = (win32 / f'{form.cls.upper()}.dfm').read_bytes()
                self.assertTrue(stream.startswith(b'TPF0'))
                if form.cls == 'THauptschirm':
                    form.props.insert(10, ('Icon.Data', dfm.Binary(replacement_icon)))
                self.assertEqual(stream[4:], dfm.encode(form))
            self.assertEqual({path.name: path.read_bytes() for path in source.iterdir()}, retail_inputs)
            for include in (root / 'src/data').glob('*.INC'):
                self.assertEqual((source / include.name).read_bytes(), include.read_bytes())
            for name in ('GRAPHICS.PAS', 'SDKPRIM.INC'):
                self.assertEqual((source / name).read_bytes(), (root / 'src/runtime' / name).read_bytes())
            self.assertFalse(list(root.rglob('*.EXE')))

    def test_win32_requires_free_data_and_english_layout(self):
        for target, free_data in (('main', True), ('english', False)):
            with self.subTest(target=target, free_data=free_data), self.assertRaises(ValueError):
                prepare(Path('unused'), target=target, free_data=free_data, win32_dir=Path('unused'))

    def test_free_data_requires_a_separate_staging_directory(self):
        for directory in (None, Path('unused/src/main')):
            with self.subTest(directory=directory), self.assertRaisesRegex(ValueError, 'staging directory'):
                prepare(Path('unused'), free_data=True, win16_dir=directory)

    def test_malformed_icon_is_rejected(self):
        model = json.loads((ROOT / 'src/data/icon.json').read_text())
        model['color_index_rows'][0] = 'not a scanline'
        with self.assertRaises(ValueError):
            icon_resources(model)


if __name__ == '__main__':
    unittest.main()
