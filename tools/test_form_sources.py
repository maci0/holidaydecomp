import json
from pathlib import Path
import re
import struct
import tempfile
import unittest
from unittest.mock import patch

from rebrew.formats import dfm
from rebrew.formats.win16_res import encode_resource

import gen_forms
import gen_tree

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
            directory = root / "src/main/forms"
            directory.mkdir(parents=True)
            model = directory / "layouts.json"
            model.write_text("existing source\n")
            (root / "original").mkdir()
            (root / "original/holiday.exe").write_bytes(b"invalid reference")
            with patch.object(gen_forms, "ROOT", root), patch.object(gen_forms, "DIRECTORY", directory), \
                    patch.object(gen_forms, "MODEL", model), patch.object(dfm, "parse_forms", return_value=[]), \
                    patch("sys.argv", ["gen_forms.py", "--import-reference", "--force"]):
                with self.assertRaises(ValueError):
                    gen_forms.main()
            self.assertEqual(model.read_text(), "existing source\n")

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
        self.assertEqual({form.cls for form in forms}, set(gen_tree.FORM_ORDER))
        self.assertEqual(len(forms), 23)
        for form in forms:
            with self.subTest(form=form.cls):
                encoded = b"TPF0" + dfm.encode(form)
                parsed, end = dfm.parse_form(encoded)
                self.assertEqual(end, len(encoded))
                self.assertEqual(b"TPF0" + dfm.encode(parsed), encoded)
                self.assertEqual((gen_forms.DIRECTORY / f"{form.cls}.DFM").read_text(), dfm.render(parsed))
                self.assertFalse(any(isinstance(value, dfm.Binary) for node in parsed.walk() for _, value in node.props))
        self.assertNotIn(b"MAINICON", gen_forms.resource(forms))
        self.assertEqual(gen_forms.resource(forms).count(b"TPF0"), 23)

    def test_segment_zero_routines_have_one_source_owner(self):
        dummy = gen_tree.unit_source(
            "DUMMY", 0, 0, ("TDummyForm",), "test", ["Forms", "Controls"], ["BACKGROU"],
            fields={}, methods={"TDummyForm": ("FormKeyDown",)},
            handlers={"TDummyForm": {"FormKeyDown": "OnKeyDown"}})
        methods = tuple(method for cls, method in gen_tree._RECOVERED_METHOD_BODIES if cls == "THintergrund")
        owner = gen_tree.unit_source("BACKGROU", 0, 0, ("THintergrund",), "test",
                                     ["Classes"], ["MAP"], fields={},
                                     methods={"THintergrund": methods})
        files = {"BACKGROU.PAS": owner, "DUMMY.PAS": dummy}
        gen_tree.split_startup_units(files)
        for unit, names in (("STATEIO", gen_tree.STATE_IO_PROCEDURES),
                            ("DUMMY", gen_tree.DUMMY_PROCEDURES)):
            for name in names:
                definitions = [file for file, text in files.items()
                               if re.search(r"(?mi)^(?:procedure|function) " + name + r"\b",
                                            text.partition("\nimplementation\n")[2])]
                self.assertEqual(definitions, [unit + ".PAS"])
        self.assertIn("procedure TDummyForm.FormKeyDown(", files["DUMMY.PAS"])
        self.assertIn("BACKGROU.THintergrund(MAP.BackgroundFormPtr).FormKeyDown(Sender, Key, Shift);", files["DUMMY.PAS"])
        self.assertLess(files["DUMMY.PAS"].index("procedure Proc0_3C01", files["DUMMY.PAS"].index("implementation")),
                        files["DUMMY.PAS"].index("procedure TDummyForm.FormKeyDown"))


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
        self.assertEqual(index, (gen_forms.DIRECTORY / "README.md").read_text())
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

    def test_annotations_use_delphi1_syntax_and_only_bind_implementations(self):
        source = "unit U;\ninterface\nprocedure P;\nimplementation\nprocedure P;\nbegin end;\nend.\n"
        rows = {("MAIN", 0x40010): {"file": "src/main/U.PAS", "symbol": "P"}}
        annotated = gen_tree.annotate_addresses(source, "src/main/U.PAS", rows)
        self.assertEqual(annotated.count("{ ADDRESS: MAIN 0x00040010 }"), 1)
        self.assertNotIn("ADDRESS", annotated.partition("\nimplementation\n")[0])
        self.assertNotIn("//", annotated)
        self.assertEqual(source, gen_tree.annotate_addresses(source, "src/main/OTHER.PAS", rows))
        with self.assertRaises(ValueError):
            gen_tree.annotate_addresses(source.replace("implementation\nprocedure P;", "implementation\nprocedure Q;"), "src/main/U.PAS", rows)

    def test_annotations_are_idempotent_and_reject_conflicts(self):
        source = "unit U;\ninterface\nprocedure P;\nimplementation\nprocedure P;\nbegin end;\nend.\n"
        rows = {("MAIN", 0x40010): {"file": "src/main/U.PAS", "symbol": "P"}}
        once = gen_tree.annotate_addresses(source, "src/main/U.PAS", rows)
        twice = gen_tree.annotate_addresses(once, "src/main/U.PAS", rows)
        self.assertEqual(once, twice)
        self.assertEqual(twice.count("{ ADDRESS: MAIN 0x00040010 }"), 1)
        conflicting = {("MAIN", 0x40011): {"file": "src/main/U.PAS", "symbol": "P"}}
        with self.assertRaises(ValueError):
            gen_tree.annotate_addresses(once, "src/main/U.PAS", conflicting)


if __name__ == "__main__":
    unittest.main()
