import json
import hashlib
import contextlib
import io
from pathlib import Path
import re
import struct
import tempfile
import unittest
from types import SimpleNamespace
from unittest.mock import patch

from rebrew.formats import dfm
from rebrew.formats.win16_res import encode_resource

import gen_forms
import pascal_source
import unit_names

ROOT = Path(__file__).resolve().parent.parent


class FormSourcesTest(unittest.TestCase):
    def test_resource_headers_distinguish_rcdata_and_numeric_icon_ids(self):
        self.assertEqual(encode_resource("FORM", b"data"),
                         b"\xff\x0a\x00FORM\x00" + struct.pack("<HI", 0x1030, 4) + b"data")
        self.assertEqual(encode_resource(1, b"icon", 3, 0x1010),
                         b"\xff\x03\x00\xff\x01\x00" + struct.pack("<HI", 0x1010, 4) + b"icon")
        self.assertTrue(encode_resource("MAINICON", b"group", 14, 0x1010).startswith(b"\xff\x0e\x00MAINICON\x00"))

    @unittest.skipUnless((ROOT / "original/holiday.exe").is_file(), "native resources required")
    def test_local_resources_restore_assets_without_changing_tracked_layouts(self):
        reference = (ROOT / "original/holiday.exe").read_bytes()
        forms = gen_forms.load_forms()
        before = [dfm.encode(form) for form in forms]
        packed = gen_forms.resource(forms, reference)
        native = {form.cls: dfm.encode(form) for _, form, _ in dfm.parse_forms(reference)}
        rebuilt = {form.cls: dfm.encode(form) for _, form, _ in dfm.parse_forms(packed)}
        self.assertEqual(rebuilt, native)
        self.assertEqual([dfm.encode(form) for form in forms], before)
        self.assertFalse(any(isinstance(value, dfm.Binary) for form in forms
                             for node in form.walk() for _, value in node.props))
        self.assertTrue(packed.startswith(b"\xff\x03\x00\xff\x01\x00"))
        self.assertIn(b"\xff\x0e\x00MAINICON\x00", packed)
        for form in forms:
            self.assertIn(b"\xff\x0a\x00" + form.cls.upper().encode("ascii") + b"\x00", packed)

    def test_invalid_reference_import_preserves_existing_model(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            directory = root / "src/forms"
            directory.mkdir(parents=True)
            model = directory / "layouts.json"
            model.write_text("existing source\n")
            (root / "original").mkdir()
            (root / "original/holiday.exe").write_bytes(b"invalid reference")
            with patch.object(gen_forms, "ROOT", root), patch.object(gen_forms, "DIRECTORY", directory), \
                    patch.object(gen_forms, "MODEL", model), patch.object(dfm, "parse_forms", return_value=[]), \
                    patch.object(gen_forms, "load_config", return_value=SimpleNamespace(
                        target_binary=root / "original/holiday.exe", module="MAIN")), \
                    patch("sys.argv", ["gen_forms.py", "--import-reference", "--force"]):
                with self.assertRaises(ValueError):
                    gen_forms.main()
            self.assertEqual(model.read_text(), "existing source\n")

    def test_target_index_uses_selected_module_and_shared_source_paths(self):
        form = dfm.Component("TDateimenue", "Dateimenue", [("OnShow", dfm.Identifier("FormShow"))])
        metadata = {("MAIN", 0x812BE): {"name": "TDateimenue.FormShow", "file": "src/main/DATMENU.PAS"},
                    ("ENGLISH", 0x8159E): {"name": "TDateimenue.FormShow", "file": "src/main/DATMENU.PAS"}}
        with patch.object(gen_forms, "load_metadata", return_value=metadata):
            ordinary = gen_forms.render_index([form])
            english = gen_forms.render_index([form], target="english")
            files = gen_forms.snapshots([form], target="english")
        self.assertIn("MAIN.0x000812be", ordinary)
        self.assertNotIn("ENGLISH.0x", ordinary)
        self.assertIn("ENGLISH.0x0008159e", english)
        self.assertNotIn("MAIN.0x", english)
        self.assertIn("[DATMENU.PAS](../../main/DATMENU.PAS)", english)
        self.assertIn("[FormShow](../../main/DATMENU.PAS)", english)
        self.assertIn("`HOLIDAYE.RES`", english)
        self.assertEqual(set(files), {ROOT / "src/forms/english/TDateimenue.DFM",
                                      ROOT / "src/forms/english/README.md"})

    @unittest.skipUnless((ROOT / "original/holiday_en.exe").is_file(), "English native resources required")
    def test_english_asset_free_model_restores_exact_complete_resource_pack(self):
        reference = (ROOT / "original/holiday_en.exe").read_bytes()
        native = dfm.parse_forms(reference)
        omitted = []
        rows = [gen_forms.import_node(form, omitted, form.cls) for _, form, _ in native]
        forms = gen_forms.load_forms(target="english")
        self.assertEqual([dfm.encode(form) for form in forms],
                         [dfm.encode(gen_forms.component(row)) for row in rows])
        before = [dfm.encode(form) for form in forms]
        packed = gen_forms.resource(forms, reference)
        self.assertEqual(len(forms), 23)
        self.assertEqual(len(packed), 14774)
        self.assertEqual(hashlib.sha256(packed).hexdigest(),
                         "171ed28d98005b7105c6d6de8967e4302a7b91e62bb29eb2e9aef18d2853cf65")
        self.assertEqual(omitted, [{"form": "THauptschirm", "component": "Hauptschirm",
                                    "property": "Icon.Data", "bytes": 766}])
        rebuilt = dfm.parse_forms(packed)
        self.assertEqual(len(rebuilt), 23)
        for (offset, original, end), (_, restored, _) in zip(native, rebuilt, strict=True):
            self.assertEqual(restored.cls, original.cls)
            self.assertEqual(b"TPF0" + dfm.encode(restored), reference[offset:end])
        self.assertEqual([dfm.encode(form) for form in forms], before)
        self.assertFalse(any(isinstance(value, dfm.Binary) for form in forms
                             for node in form.walk() for _, value in node.props))
    @unittest.skipUnless(all((ROOT / "original" / name).is_file()
                             for name in ("holiday.exe", "holiday_en.exe", "holiday_erw.exe", "holiday_jp.exe")), "native resources required")
    def test_cli_import_combines_all_references_and_keeps_english_resource(self):
        with tempfile.TemporaryDirectory(dir=ROOT / ".scratch") as temporary:
            root = Path(temporary)
            directory = root / "src/forms"
            model = directory / "layouts.json"
            resource = root / "HOLIDAYE.RES"

            def config(*, root, target):
                binary = {"main": "holiday.exe", "english": "holiday_en.exe", "erweitert": "holiday_erw.exe",
                      "japan": "holiday_jp.exe"}[target]
                return SimpleNamespace(target_binary=ROOT / "original" / binary, module=target.upper())

            with patch.object(gen_forms, "ROOT", root), \
                    patch.object(gen_forms, "DIRECTORY", directory), \
                    patch.object(gen_forms, "MODEL", model), \
                    patch.object(gen_forms, "load_config", side_effect=config), \
                    patch.object(gen_forms, "load_metadata", return_value={}), \
                    patch("sys.argv", ["gen_forms.py", "--target", "english", "--import-reference"]), \
                    contextlib.redirect_stdout(io.StringIO()):
                self.assertEqual(gen_forms.main(), 0)
                imported = model.read_bytes()
                with patch("sys.argv", ["gen_forms.py", "--target", "english", "--resource", str(resource)]):
                    self.assertEqual(gen_forms.main(), 0)
                self.assertEqual(model.read_bytes(), imported)
            self.assertEqual(json.loads(imported), json.loads(gen_forms.MODEL.read_text()))
            self.assertEqual(len(list((directory / "english").glob("*.DFM"))), 23)
            self.assertEqual(hashlib.sha256(resource.read_bytes()).hexdigest(),
                             "171ed28d98005b7105c6d6de8967e4302a7b91e62bb29eb2e9aef18d2853cf65")

    def test_english_override_changes_exact_native_property_packets(self):
        main = gen_forms.load_forms()
        english = gen_forms.load_forms(target="english")
        changes = []
        for main_form, english_form in zip(main, english, strict=True):
            for i, (base, alternate) in enumerate(zip(main_form.walk(), english_form.walk(), strict=True)):
                self.assertEqual((base.cls, base.name, len(base.kids)),
                                 (alternate.cls, alternate.name, len(alternate.kids)))
                for (name, value), (other_name, other) in zip(base.props, alternate.props, strict=True):
                    self.assertEqual(name, other_name)
                    left = value.items if isinstance(value, dfm.SetOfIdentifiers) else value.value
                    right = other.items if isinstance(other, dfm.SetOfIdentifiers) else other.value
                    if (value.type_byte, left) != (other.type_byte, right):
                        changes.append((main_form.cls, i, name, value.type_byte, left, other.type_byte, right))
        self.assertEqual(sum(left != right for _, _, _, _, left, _, right in changes), 92)
        self.assertEqual(sum(a != b for _, _, _, a, _, b, _ in changes), 4)
        digest = hashlib.sha256(json.dumps(changes, separators=(",", ":")).encode()).hexdigest()
        self.assertEqual(digest, "daac3af0f7692fc20b8eb7e6028e2114ac9c0696b8bd83b212ea867eef3b22b6")

    def test_expanded_editions_share_values_and_keep_their_own(self):
        def values(target):
            return {(form.cls, i, name): (value.type_byte, value.items if isinstance(value, dfm.SetOfIdentifiers) else value.value)
                    for form in gen_forms.load_forms(target=target)
                    for i, node in enumerate(form.walk()) for name, value in node.props}

        main, english, erweitert, japan = map(values, gen_forms.OVERRIDES)
        shared = {key for key in main if main[key] != erweitert[key]}
        self.assertEqual(len(shared), 32)
        for key in shared:
            self.assertEqual((english[key], japan[key]), (erweitert[key], erweitert[key]))
        self.assertEqual(sum(english[key] != erweitert[key] for key in main), 60)
        self.assertEqual(sum(japan[key] != erweitert[key] for key in main), 50)

    def test_expanded_forms_encode_the_native_streams(self):
        for target, name in (("erweitert", "holiday_erw.exe"), ("japan", "holiday_jp.exe")):
            reference = ROOT / "original" / name
            with self.subTest(target=target):
                if not reference.is_file():
                    self.skipTest("native resources required")
                native = {form.cls: form for _, form, _ in dfm.parse_forms(reference.read_bytes())}
                for form in gen_forms.load_forms(target=target):
                    for node in native[form.cls].walk():
                        node.props = [(name, value) for name, value in node.props if not isinstance(value, dfm.Binary)]
                    self.assertEqual(dfm.encode(form), dfm.encode(native[form.cls]), form.cls)

    def test_malformed_english_overrides_are_rejected(self):
        row = {"class": "TForm", "name": "Example", "children": [],
               "properties": [{"name": "Visible", "wire_type": 9, "value": True}]}
        for override in (None, [], {}, {"name": "Left"}, {"type": 9}, {"value": False},
                         {"wire_type": True}, {"wire_type": 2, "value": 128}, {"wire_type": 3, "value": "42"},
                         {"wire_type": 11, "value": [3]}):
            with self.subTest(override=override), self.assertRaises(ValueError):
                row["properties"][0]["english"] = override
                gen_forms.component(row, target="english")

    def test_binary_property_is_omitted_without_mutating_reference(self):
        reference = dfm.Component("TForm", "Example", [("Left", dfm.Int8(1)), ("Icon.Data", dfm.Binary(b"image"))])
        omitted = []
        model = gen_forms.import_node(reference, omitted, "TForm")
        rebuilt = gen_forms.component(model)
        self.assertEqual([name for name, _ in rebuilt.props], ["Left"])
        self.assertEqual(omitted, [{"form": "TForm", "component": "Example", "property": "Icon.Data", "bytes": 5}])
        self.assertIsInstance(reference.props[1][1], dfm.Binary)
        with self.assertRaises(ValueError):
            gen_forms.component({"class": "TForm", "name": "Example", "children": [],
                                 "properties": [{"name": "Icon.Data", "wire_type": 10, "value": "payload"}]})

    def test_every_tracked_layout_roundtrips_and_matches_text(self):
        forms = gen_forms.load_forms()
        self.assertEqual({form.cls for form in forms}, set(unit_names.FORM_ORDER))
        self.assertEqual(len(forms), 23)
        for form in forms:
            with self.subTest(form=form.cls):
                encoded = b"TPF0" + dfm.encode(form)
                parsed, end = dfm.parse_form(encoded)
                self.assertEqual(end, len(encoded))
                self.assertEqual(b"TPF0" + dfm.encode(parsed), encoded)
                self.assertEqual((gen_forms.form_directory() / f"{form.cls}.DFM").read_text(), dfm.render(parsed))
                self.assertFalse(any(isinstance(value, dfm.Binary) for node in parsed.walk() for _, value in node.props))
        self.assertNotIn(b"MAINICON", gen_forms.resource(forms))
        self.assertEqual(gen_forms.resource(forms).count(b"TPF0"), 23)

    def test_segment_zero_routines_have_one_source_owner(self):
        owners = {"STATEIO": ("WriteTerrainSnapshot", "WriteCoreGameState", "ReadCoreGameState",
                              "LoadAndValidateInstallationPaths", "GameResourceShutdownHook",
                              "InitializeGameOptions"),
                  "DUMMY": ("TDummyForm.InitializeDummyCloseImage", "TDummyForm.ReleaseDummyCloseImage",
                            "ReadBoundedActorTileState",
                            "RandomRollBelowThreshold", "ReadBoundedStructureTileKind", "ReadBoundedTerrainBaseKind",
                            "ReadBoundedMaxCellHeight", "ReadBoundedTerrainSlopeKind",
                            "ReadBoundedTileVisualVariant", "ReadBoundedTileOwnerId")}
        defined = {unit: [re.match(r"\w+\s+([\w.]+)", header)[1] for header, _ in
                          pascal_source.routines((ROOT / "src/main" / f"{unit}.PAS").read_text(encoding="latin-1"))]
                   for unit in ("STATEIO", "BACKGROU", "DUMMY")}
        for unit, names in owners.items():
            for name in names:
                with self.subTest(name=name):
                    self.assertEqual([owner for owner, found in defined.items() if name in found], [unit])
        dummy = (ROOT / "src/main/DUMMY.PAS").read_text(encoding="latin-1")
        self.assertIn("BACKGROU.THintergrund(MAP.BackgroundFormPtr).FormKeyDown(Sender, Key, Shift);", dummy)
        implementation = dummy.index("\nimplementation\n")
        self.assertLess(dummy.index("procedure TDummyForm.InitializeDummyCloseImage", implementation),
                        dummy.index("procedure TDummyForm.FormKeyDown", implementation))

    def test_every_form_callback_has_a_pascal_implementation(self):
        for root in gen_forms.load_forms():
            file = ROOT / "src/main" / f"{gen_forms.unit_for_form(root.cls)}.PAS"
            text = file.read_text()
            for node in root.walk():
                for _, method in node.events():
                    with self.subTest(form=root.cls, method=method):
                        pattern = r"(?mi)^procedure\s+" + re.escape(f"{root.cls}.{method}") + r"\b"
                        self.assertTrue(re.search(pattern, text), f"Missing callback {root.cls}.{method} in {file.name}")
        index = gen_forms.render_index(gen_forms.load_forms())
        self.assertEqual(index, (gen_forms.form_directory() / "README.md").read_text())
        self.assertIn("MAIN.0x", index)
        data = json.loads(gen_forms.MODEL.read_text())
        self.assertEqual([(row["form"], row["property"]) for row in data["omitted_binary_properties"]], [("THauptschirm", "Icon.Data")])


class AddressCommentTest(unittest.TestCase):
    def test_reconstructed_pascal_has_no_assembly_implementations(self):
        sources = sorted((ROOT / 'src/main').glob('*.PAS'))
        self.assertTrue(sources)
        for source in sources:
            with self.subTest(source=source.name):
                self.assertNotRegex(source.read_text(encoding='cp1252'),
                                    r'(?im)^\s*asm\b|\binline\s*\(')


if __name__ == "__main__":
    unittest.main()
