"""Check the native evidence behind shared English control source bindings."""
from pathlib import Path
import unittest

from rebrew.formats.ne_analysis import NeImage
from rebrew.metadata.functions import load_metadata

ROOT = Path(__file__).resolve().parent.parent
REFERENCES = [ROOT / "original/holiday.exe", ROOT / "original/holiday_en.exe"]


class AddressAnnotationTest(unittest.TestCase):
    def test_shared_namespaces_are_idempotent_and_stale_addresses_still_fail(self):
        import gen_tree
        source = "unit Shared;\ninterface\nimplementation\nprocedure Draw;\nbegin\nend;\nend.\n"
        rows = {("MAIN", 1): {"file": "shared.pas", "symbol": "Draw"},
                ("ENGLISH", 2): {"file": "shared.pas", "symbol": "Draw"}}
        annotated = gen_tree.annotate_addresses(source, "shared.pas", rows)
        self.assertIn("{ ADDRESS: ENGLISH 0x00000002 }\n{ ADDRESS: MAIN 0x00000001 }\nprocedure Draw;", annotated)
        self.assertEqual(gen_tree.annotate_addresses(annotated, "shared.pas", rows), annotated)
        rows[("MAIN", 3)] = rows.pop(("MAIN", 1))
        with self.assertRaisesRegex(ValueError, "Conflicting ADDRESS binding"):
            gen_tree.annotate_addresses(annotated, "shared.pas", rows)


@unittest.skipUnless(all(path.is_file() for path in REFERENCES), "local references required")
class EnglishControlBindingTest(unittest.TestCase):
    def test_shared_control_bindings_preserve_native_spans_and_fixups(self):
        german, english = [NeImage.from_bytes(path, path.read_bytes()) for path in REFERENCES]
        metadata = load_metadata(ROOT)
        originals = {va & 0xFFFF: row for (module, va), row in metadata.items()
                     if module == "MAIN" and va >> 16 == 24}
        shared = {va & 0xFFFF: row for (module, va), row in metadata.items()
                  if module == "ENGLISH" and va >> 16 == 25}
        self.assertEqual(shared.keys(), originals.keys())
        self.assertEqual(len(shared), 49)
        for offset, row in shared.items():
            with self.subTest(symbol=row["symbol"]):
                original = originals[offset]
                for field in ("file", "symbol", "size"):
                    self.assertEqual(row[field], original[field])
                self.assertEqual(row["file"], "src/main/SEG24.PAS")
                end = offset + row["size"]
                self.assertGreater(row["size"], 0)
                self.assertLessEqual(end, len(english.seg_bytes(25)))
                self.assertEqual(german.seg_bytes(24)[offset:end], english.seg_bytes(25)[offset:end])
        native_fixups, variant_fixups = german.fixup_records(24), english.fixup_records(25)
        self.assertEqual(len(native_fixups), 5)
        self.assertEqual(len(native_fixups), len(variant_fixups))
        for (site, native), (variant_site, variant) in zip(native_fixups, variant_fixups):
            self.assertEqual(site, variant_site)
            for field in ("address_type", "relocation_type", "addend"):
                self.assertEqual(getattr(native, field), getattr(variant, field))
            self.assertEqual(variant.target, native.target + (1 if native.relocation_type & 3 == 0 else 0))
