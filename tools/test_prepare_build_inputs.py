"""Verify deterministic edition resources can be prepared without game binaries."""
from pathlib import Path
import hashlib
import json
import shutil
import tempfile
import unittest

from rebrew.formats import dfm

from gen_forms import load_forms
import prepare_feature_inputs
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
            shutil.copytree(ROOT / 'src/art', root / 'src/art')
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
                prepare_feature_inputs.prepare('win16', win16, target, root)
                free = (win16 / name).read_bytes()
                self.assertNotEqual(free, retail_inputs[name])
                self.assertTrue(free.startswith(replacement_prefix))
                self.assertIn(replacement_icon, free)
                self.assertEqual((win16 / 'HOLIDAY.DPR').read_bytes(), retail_inputs['HOLIDAY.DPR'])
                for filename in ('GRAPHICS.PAS', 'SDKPRIM.INC', 'DATEN.INC'):
                    self.assertEqual((win16 / filename).read_bytes(), retail_inputs[filename])
            prepare_feature_inputs.prepare('win16-hd', root / 'win16-hd', 'english', root)
            free = (root / 'win16-english/HOLIDAYE.RES').read_bytes()
            hd = (root / 'win16-hd/HOLIDAYE.RES').read_bytes()
            self.assertTrue(hd.startswith(free))
            for name in ('WOOD1', 'WOOD2'):
                self.assertIn((root / f'src/art/{name}.BMP').read_bytes()[14:], hd[len(free):])
            original_icon, _ = icon_resources(json.loads((root / 'src/data/icon.json').read_text()))
            for system, target, script, icon in (('win32', 'main', 'HOLIDAY.rc', original_icon),
                                                 ('win32', 'english', 'HOLIDAYE.rc', original_icon),
                                                 ('win32-hd', 'english', 'HOLIDAYE.rc', replacement_icon)):
                win32 = root / f'{system}-{target}'
                prepare_feature_inputs.prepare(system, win32, target, root)
                for filename in ('HOLIDAY.DPR', 'DATEN.PAS', 'DATEN.INC'):
                    self.assertEqual((win32 / filename).read_bytes(), retail_inputs[filename])
                self.assertFalse((win32 / 'GRAPHICS.PAS').exists())
                self.assertEqual((win32 / 'GAME.ico').read_bytes(), icon)
                rc = (win32 / script).read_text().splitlines()
                self.assertEqual(rc[:2], ['LANGUAGE 0, 0', 'MAINICON ICON "GAME.ico"'])
                forms = load_forms(root / 'src/forms/layouts.json', target=target)
                pictures = ['WOOD1', 'WOOD2', 'KEYS1', 'KEYS2'] if system == 'win32-hd' else []
                self.assertEqual(rc[2:], [f'{form.cls.upper()} RCDATA "{form.cls.upper()}.dfm"' for form in forms]
                                 + [f'{name} BITMAP "{name}.BMP"' for name in pictures])
                self.assertEqual([path.stem for path in sorted(win32.glob('*.BMP'))], sorted(pictures))
                for name in pictures:
                    self.assertEqual((win32 / f'{name}.BMP').read_bytes(), (root / f'src/art/{name}.BMP').read_bytes())
                for form in forms:
                    stream = (win32 / f'{form.cls.upper()}.dfm').read_bytes()
                    self.assertTrue(stream.startswith(b'TPF0'))
                    if form.cls == 'THauptschirm':
                        form.props.insert(10, ('Icon.Data', dfm.Binary(icon)))
                    self.assertEqual(stream[4:], dfm.encode(form))
            self.assertEqual({path.name: path.read_bytes() for path in source.iterdir()}, retail_inputs)
            for include in (root / 'src/data').glob('*.INC'):
                self.assertEqual((source / include.name).read_bytes(), include.read_bytes())
            for name in ('GRAPHICS.PAS', 'SDKPRIM.INC'):
                self.assertEqual((source / name).read_bytes(), (root / 'src/runtime' / name).read_bytes())
            self.assertFalse(list(root.rglob('*.EXE')))

    def test_win32_hd_requires_the_english_layout(self):
        with self.assertRaisesRegex(ValueError, 'English'):
            prepare_feature_inputs.prepare('win32-hd', Path('unused'), 'main', Path('unused'))

    def test_feature_builds_require_a_separate_staging_directory(self):
        with self.assertRaisesRegex(ValueError, 'staging directory'):
            prepare_feature_inputs.prepare('win16', Path('unused/src/main'), root=Path('unused'))

    def test_malformed_icon_is_rejected(self):
        model = json.loads((ROOT / 'src/data/icon.json').read_text())
        model['color_index_rows'][0] = 'not a scanline'
        with self.assertRaises(ValueError):
            icon_resources(model)


if __name__ == '__main__':
    unittest.main()
