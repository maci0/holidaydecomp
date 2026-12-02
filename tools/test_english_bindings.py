"""Check the native evidence behind shared English control source bindings."""
from pathlib import Path
import functools
import json
import re
import shutil
import tempfile
import unittest

from rebrew.formats.ne_analysis import NeImage, internal_far_calls, walk_fixup_chain
from rebrew.metadata.functions import load_metadata

ROOT = Path(__file__).resolve().parent.parent
REFERENCES = [ROOT / "original/holiday.exe", ROOT / "original/holiday_en.exe"]


@functools.cache
def _english_datmenu_fixture():
    """Compile the actual units, with a separate address-capture program."""
    import decompile
    from proj_lock import locked
    from rebrew.compiler.delphi16 import compile_ne
    from rebrew.config import load_config

    with tempfile.TemporaryDirectory(dir=ROOT / ".scratch") as temporary:
        work = Path(temporary)
        with locked(ROOT, quiet=True):
            for source in (ROOT / "src/main").iterdir():
                if source.suffix.upper() in {".PAS", ".INC", ".RES"}:
                    shutil.copyfile(source, work / source.name)
        program = work / "ENGLISH.DPR"
        program.write_text(
            "program English; {$F+}\nuses Forms, DATMENU, MAP;\n"
            "var Menu: TDate8; Captured: array[0..3] of Word;\n"
            "procedure CaptureBindings;\nbegin\n"
            " Captured[0] := Ofs(MAP.Pad64BE);\n"
            " Captured[1] := Ofs(MAP.TileAnchorA[$2C]);\n"
            " Captured[2] := Ofs(MAP.Pad6600);\n"
            " Captured[3] := Ofs(Forms.Screen);\nend;\n"
            "begin CaptureBindings; DeleteSelectedMapFile(Menu); end.\n")
        config = load_config(root=ROOT, target="english")
        assert config.compiler_profile == "delphi-1.0"
        result = compile_ne(program, workdir=work / "compiler", timeout=config.compile_timeout,
                            extra_args=[*config.cflags.split(), "-GS", "-GD"], map_file=True)
        image = decompile.Image(result.exe_path)
        mapping = result.map_path.read_text()
    # Use the same detailed-map lookup convention as test_native_recovery.
    scopes = [(int(segment, 16), int(offset, 16), int(length, 16), unit.upper())
              for segment, offset, length, unit in re.findall(
                  r"^\s*([\dA-Fa-f]{4}):([\dA-Fa-f]{4})\s+([\dA-Fa-f]+)H\s+(\S+)\s+CODE\s*$",
                  mapping, re.M)]
    symbols = {}
    for segment, offset, name in re.findall(
            r"^\s*([\dA-Fa-f]{4}):([\dA-Fa-f]{4})\s+(\S+)\s*$", mapping, re.M):
        symbols.setdefault(name, set()).add((int(segment, 16), int(offset, 16)))
    return image, symbols, scopes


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
class EnglishBindingTest(unittest.TestCase):
    def test_file_menu_cache_bindings_keep_complete_native_bodies(self):
        metadata = load_metadata(ROOT)
        inventory = {row["va"]: row for row in json.loads(
            (ROOT / "src/english/function_structure.json").read_text())}
        cases = ((0x81287, 66, "ClearFileMenuMapCache"),
                 (0x812C9, 103, "PrependFileMenuMapName"),
                 (0x81339, 112, "GetFileMenuMapNameAt"),
                 (0x813AF, 144, "ScanFileMenuMaps"),
                 (0x8143F, 125, "PopulateFileMenuMapList"))
        english = NeImage(REFERENCES[1])
        german = NeImage(REFERENCES[0])
        words = {
            0x81287: [(i, 0x660A, 0x682E) for i in (5, 15, 39, 56)] +
                     [(i, 0x660C, 0x6830) for i in (9, 35, 60)],
            0x812C9: [(i, 0x660A, 0x682E) for i in (44, 93)] +
                     [(i, 0x660C, 0x6830) for i in (48, 97)],
            0x81339: [(10, 0x660A, 0x682E), (14, 0x660C, 0x6830), (91, 0x1066, 0x1330)],
            0x813AF: [(19, 0x50BC, 0x524E), (29, 0x10DF, 0x13A9), (140, 0x660E, 0x6832)],
            0x8143F: [(6, 0x6610, 0x6834), (16, 0x6610, 0x6834),
                     (33, 0x660E, 0x6832), (106, 0x660E, 0x6832)],
        }
        import decompile
        segment = decompile.Image(REFERENCES[1]).segments[8]
        bodies = {f.offset: f for f in decompile.discover(segment, ["TDateimenue"])}
        for va, size, symbol in cases:
            with self.subTest(symbol=symbol):
                row = metadata["ENGLISH", va]
                self.assertEqual((row["file"], row["symbol"], row["size"]),
                                 ("src/main/DATMENU.PAS", symbol, size))
                self.assertEqual(inventory[va]["size"], size)
                self.assertEqual(bodies[va & 0xFFFF].size, size)
                self.assertEqual(len(english.seg_bytes(8)[va & 0xFFFF:(va & 0xFFFF) + size]), size)
                original = va - 0x2CA
                for field in ("file", "symbol", "size"):
                    self.assertEqual(row[field], metadata["MAIN", original][field])
                starts = (original & 0xFFFF, va & 0xFFFF)
                raw = [image.seg_bytes(8)[start:start + size]
                       for image, start in zip((german, english), starts)]
                excluded = set()
                fixups = []
                for image, start in zip((german, english), starts):
                    records = []
                    for head, fixup in image.fixup_records(8):
                        for site in walk_fixup_chain(image.seg_bytes(8), head):
                            if start <= site < start + size:
                                self.assertEqual((fixup.address_type, fixup.relocation_type & 3), (2, 0))
                                records.append((site - start, fixup.target, fixup.addend))
                                excluded.update((site - start, site - start + 1))
                    fixups.append(sorted(records))
                self.assertEqual(fixups[1], [(site, target + 1, addend)
                                            for site, target, addend in fixups[0]])
                for site, before, after in words[va]:
                    self.assertEqual(int.from_bytes(raw[0][site:site + 2], "little"), before)
                    self.assertEqual(int.from_bytes(raw[1][site:site + 2], "little"), after)
                    excluded.update((site, site + 1))
                self.assertEqual(bytes(value for i, value in enumerate(raw[0]) if i not in excluded),
                                 bytes(value for i, value in enumerate(raw[1]) if i not in excluded))
        for before, after, size in ((0x1066, 0x1330, 9), (0x10DF, 0x13A9, 6)):
            self.assertEqual(german.seg_bytes(8)[before:before + size],
                             english.seg_bytes(8)[after:after + size])

    @unittest.skipUnless(shutil.which("docker"), "Docker required for isolated native compilation")
    def test_english_delete_uses_actual_source_and_independent_global_bindings(self):
        import decompile
        from capstone.x86 import X86_OP_IMM

        image, symbols, scopes = _english_datmenu_fixture()

        def unique(name):
            self.assertEqual(len(symbols.get(name, ())), 1, name)
            return next(iter(symbols[name]))

        def owner(target):
            matches = [unit for segment, first, length, unit in scopes
                       if target[0] == segment and first <= target[1] < first + length]
            self.assertEqual(len(matches), 1, target)
            return matches[0]

        capture_segment, capture_entry = unique("CaptureBindings")
        capture = next(f for f in decompile.discover(image.segments[capture_segment - 1])
                       if f.offset == capture_entry)
        captured = [i.operands[-1].imm for i in decompile.procedure_body(
            image.segments[capture_segment - 1], capture)
            if i.mnemonic == "mov" and len(i.operands) == 2 and i.operands[-1].type == X86_OP_IMM]
        self.assertEqual(len(captured), 4)
        language, directory, menu, screen = captured

        segment, entry = unique("DeleteSelectedMapFile")
        self.assertEqual(owner((segment, entry)), "DATMENU")
        actual = image.segments[segment - 1].data[entry:entry + 366]
        native_image = NeImage(REFERENCES[1])
        native = native_image.seg_bytes(8)[0x110C:0x127A]
        capacity = next(decompile.engine().disasm(native_image.seg_bytes(0)[0x1AAA:0x1AAD], 0x1AAA))
        self.assertEqual(capacity.mnemonic, "push")
        path_type = re.search(r"TMapDirectoryPath\s*=\s*string\[(\d+)\]", (ROOT / "src/main/DATMENU.PAS").read_text())
        self.assertIsNotNone(path_type)
        self.assertEqual(int(path_type[1]), capacity.operands[0].imm)
        self.assertEqual(len(actual), 366)
        self.assertEqual(actual[:4], bytes.fromhex("c8000200"))
        self.assertEqual(actual[-4:], bytes.fromhex("c9ca0400"))
        instructions = list(decompile.engine().disasm(actual, 0))
        self.assertEqual(len(instructions), 132)
        self.assertEqual(sum(i.size for i in instructions), 366)
        self.assertEqual(instructions[0].op_str, "0x200, 0")
        # CaptureBindings is compiled from direct canonical expressions. These
        # expected slots do not come from the procedure being checked.
        slots = {33: (1, 0x66E2, language), 142: (2, 0x7CFA, screen),
                 159: (1, 0x524E, directory), 213: (2, 0x6834, menu + 16),
                 231: (1, 0x6828, menu + 4), 290: (2, 0x7CFA, screen),
                 301: (2, 0x6824, menu), 311: (2, 0x6824, menu),
                 325: (1, 0x6828, menu + 4), 330: (2, 0x6824, menu)}
        excluded = set()
        for site, (operand, original, rebuilt) in slots.items():
            self.assertEqual(int.from_bytes(native[site + operand:site + operand + 2], "little"), original)
            self.assertEqual(int.from_bytes(actual[site + operand:site + operand + 2], "little"), rebuilt)
            excluded.update(range(site + operand, site + operand + 2))
        for site, native_offset in ((40, 0x10D7), (65, 0x10EA), (94, 0x10F9), (198, 0x1107)):
            rebuilt_offset = int.from_bytes(actual[site + 1:site + 3], "little")
            expected = native_image.seg_bytes(8)
            literal = expected[native_offset:native_offset + expected[native_offset] + 1]
            self.assertEqual(image.segments[segment - 1].data[rebuilt_offset:rebuilt_offset + len(literal)], literal)
            excluded.update(range(site + 1, site + 3))
        # SDK private edges retain source-operation/unit provenance here, not
        # independently proved complete provider bodies or a whole-file verdict.
        edges = {54: ((35, 0x15E7), "SYSTEM"), 79: ((35, 0x15E7), "SYSTEM"),
                 108: ((35, 0x15E7), "SYSTEM"), 127: ((28, 0x07BF), "DIALOGS"),
                 148: ((32, 0x5DBE), "FORMS"), 164: ((35, 0x15CD), "SYSTEM"),
                 193: ((35, 0x164C), "SYSTEM"), 203: ((35, 0x164C), "SYSTEM"),
                 208: ((34, 0x09AD), "SYSUTILS"), 257: ((9, 0x143F), "DATMENU"),
                 296: ((32, 0x5DBE), "FORMS"), 357: ((31, 0x22C6), "CONTROLS")}
        original_calls = internal_far_calls(native_image)
        candidate_calls = internal_far_calls(image.native)
        actual_edges = {site - entry: target for (seg, site), target in candidate_calls.items()
                        if seg == segment and entry <= site < entry + 366}
        self.assertEqual(actual_edges.keys(), edges.keys())
        for site, (target, unit) in edges.items():
            self.assertEqual(original_calls[9, 0x110C + site], target)
            self.assertEqual(owner(actual_edges[site]), unit)
            excluded.update(range(site + 1, site + 5))
        for site, name in ((127, "MessageDlg"), (208, "DeleteFile"), (257, "PopulateFileMenuMapList")):
            self.assertEqual(actual_edges[site], unique(name))
        self.assertEqual(actual_edges[54], actual_edges[79])
        self.assertEqual(actual_edges[79], actual_edges[108])
        self.assertEqual(actual_edges[193], actual_edges[203])
        self.assertEqual(actual_edges[148], actual_edges[296])
        self.assertEqual(len(excluded), 76)
        self.assertEqual(bytes(b for i, b in enumerate(native) if i not in excluded),
                         bytes(b for i, b in enumerate(actual) if i not in excluded))

    def test_shared_numeric_bindings_cover_complete_bodies_and_resolved_calls(self):
        german, english = [NeImage.from_bytes(path, path.read_bytes()) for path in REFERENCES]
        call_maps = [internal_far_calls(image) for image in (german, english)]
        metadata = load_metadata(ROOT)
        inventory = {row["va"]: row for row in json.loads(
            (ROOT / "src/english/function_structure.json").read_text())}
        cases = ((0x60EE7, 0x6204F, 50), (0x60F19, 0x62081, 58),
                 (0x60F53, 0x620BB, 58), (0x60F8D, 0x620F5, 37),
                 (0x60FB2, 0x6211A, 43), (0x61517, 0x6267F, 53),
                 (0x61F93, 0x630FB, 47), (0x61FC2, 0x6312A, 25))
        for original, variant, size in cases:
            row = metadata["ENGLISH", variant]
            with self.subTest(symbol=row["symbol"]):
                self.assertEqual(row["size"], size)
                self.assertEqual(inventory[variant]["size"], size)
                for field in ("file", "symbol", "size"):
                    self.assertEqual(row[field], metadata["MAIN", original][field])
                expected, linker_operands = [[], []], set()
                if original == 0x60F8D:
                    expected = [[(16, (34, 0x14A4))], [(16, (35, 0x14A4))]]
                    linker_operands = {19, 20}  # Selector-chain links; both calls use System:14A4.
                elif original == 0x61FC2:
                    expected = [[(10, (7, 0x1F93))], [(10, (7, 0x30FB))]]
                    linker_operands = {11, 12, 13, 14}  # Both calls resolve to IsValidMapPoint.
                bodies = []
                for index, (image, va) in enumerate(((german, original), (english, variant))):
                    start = va & 0xFFFF
                    edges = sorted((site - start, target) for (segment, site), target in call_maps[index].items()
                                   if segment == 7 and start <= site < start + size)
                    self.assertEqual(edges, expected[index])
                    body = image.seg_bytes(6)[start:start + size]
                    self.assertEqual(len(body), size)
                    bodies.append(bytes(value for offset, value in enumerate(body) if offset not in linker_operands))
                self.assertEqual(*bodies)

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
