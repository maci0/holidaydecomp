"""Check the native evidence behind shared English control source bindings."""
from pathlib import Path
import functools
import hashlib
import json
import re
import shutil
import struct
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
    from gen_data import distributed_data
    from proj_lock import locked
    from rebrew.compiler.delphi16 import compile_ne
    from rebrew.config import load_config

    (ROOT / ".scratch").mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=ROOT / ".scratch") as temporary:
        work = Path(temporary)
        with locked(ROOT, quiet=True):
            for source in (ROOT / "src/main").iterdir():
                if source.suffix.upper() in {".PAS", ".INC", ".RES"} and source.name.upper() != "DATAVAL.PAS":
                    shutil.copyfile(source, work / source.name)
        compatibility = distributed_data(decompile.Image(REFERENCES[0]))[5]
        (work / "DATAVAL.PAS").write_text(compatibility, encoding="cp1252")
        program = work / "ENGLISH.DPR"
        program.write_text(
            "program English; {$F+}\nuses Forms, Controls, ExtCtrls, Graphics, DATMENU, MAP, DATEN, ENDE, COMMONTX, DataVal;\n"
            "var Captured: array[0..3] of Word;\n"
            " CommonSlots: array[0..8] of Word;\n"
            " BoundsSlots: array[0..8] of Word;\n"
            " ConsumerSlots: array[0..7] of Word; MenuForm: TDateimenue; Key: Word;\n"
            " ConsumerImage: TImage; ConsumerBitmap: TBitmap; ConsumerForm: TForm; ConsumerDC: Word;\n"
            "procedure CaptureBindings;\nbegin\n"
            " Captured[0] := Ofs(MAP.LocaleModeStorage);\n"
            " Captured[1] := Ofs(MAP.MapScenarioSoundPathStorage[$2C]);\n"
            " Captured[2] := Ofs(MAP.FileMenuStorage);\n"
            " Captured[3] := Ofs(Forms.Screen);\nend;\n"
            "procedure CaptureCommonTextBindings;\nbegin\n"
            " CommonSlots[0] := Ofs(MAP.UpgradeDirectoryPath);\n"
            " CommonSlots[1] := Ofs(MAP.WaveMixerHintAndCurrencyStorage[$100]);\n"
            " CommonSlots[2] := Ofs(MAP.SharedTextPointers.CommonCaptionsPtr);\n"
            " CommonSlots[3] := Ofs(MAP.SharedTextPointers.CurrencyTextPtr);\n"
            " CommonSlots[4] := Ofs(MAP.UnusedTextBuffer);\n"
            " CommonSlots[5] := Ofs(MAP.ContextHints);\n"
            " CommonSlots[6] := Ofs(MAP.TextFilesDirectory[0]);\n"
            " CommonSlots[7] := DATEN.CommonMenuCaptionCount;\n"
            " CommonSlots[8] := SizeOf(MAP.TCommonMenuCaptions);\nend;\n"
            "procedure CaptureBoundsBindings;\nbegin\n"
            " BoundsSlots[0] := Ofs(DATMENU.FileEndMenuBoundsBytes);\n"
            " BoundsSlots[1] := Ofs(DATMENU.EndMenuBoundsContinuationBytes);\n"
            " BoundsSlots[2] := SizeOf(DATMENU.FileEndMenuBoundsBytes);\n"
            " BoundsSlots[3] := SizeOf(DATMENU.EndMenuBoundsContinuationBytes);\n"
            " BoundsSlots[4] := Ofs(DataVal.FileEndMenuBoundsBytes);\n"
            " BoundsSlots[5] := Ofs(DataVal.EndMenuBoundsContinuation);\n"
            " BoundsSlots[6] := Ofs(DATMENU.FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset]);\n"
            " BoundsSlots[7] := DATEN.FileMenuBoundsCount;\n"
            " BoundsSlots[8] := SizeOf(DATMENU.TFileMenuBoundsRows);\nend;\n"
            "procedure CaptureConsumerBindings;\nbegin\n"
            " ConsumerSlots[0] := Ofs(MAP.SharedTextPointerStorage);\n"
            " ConsumerSlots[1] := Ofs(MAP.SharedButtonBitmaps[1]);\n"
            " ConsumerSlots[2] := Ofs(MAP.SharedButtonBitmaps[3]);\n"
            " ConsumerSlots[3] := Ofs(MAP.WindowDragOffset);\n"
            " ConsumerSlots[4] := Ofs(MAP.FileMenuStorage);\n"
            " ConsumerSlots[5] := Ofs(MAP.EndFormPtr);\n"
            " ConsumerSlots[6] := Ofs(DATMENU.FileEndMenuBoundsBytes);\n"
            " ConsumerSlots[7] := Ofs(MAP.WindowDragOffset) + 2;\nend;\n"
            "procedure CaptureConsumerSdkCalls;\nbegin\n"
            " ConsumerDC := ConsumerImage.Canvas.Handle;\n"
            " ConsumerDC := ConsumerBitmap.Canvas.Handle;\n"
            " ConsumerImage.Refresh; ConsumerForm.Hide; ConsumerForm.Show;\n"
            " ConsumerForm.ClientHeight := 16;\nend;\n"
            "procedure RetainFileMenuConsumers;\nbegin\n"
            " MenuForm.RestoreFileMenuButton(1); MenuForm.DrawPressedFileMenuButton(1); MenuForm.DrawFileMenuCaptions;\n"
            " MenuForm.DateimenuebildMouseDown(nil, mbLeft, [], 0, 0);\n"
            " MenuForm.DateimenuebildMouseUp(nil, mbLeft, [], 0, 0);\n"
            " MenuForm.FormKeyDown(nil, Key, []);\nend;\n"
            "begin CaptureBindings; CaptureCommonTextBindings; CaptureBoundsBindings; CaptureConsumerBindings;\n"
            " RetainFileMenuConsumers; CaptureConsumerSdkCalls;\n"
            " MenuForm.DeleteSelectedMapFile; InitializeCommonTextResources;\n"
            " ReleaseCommonTextResources; end.\n")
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
    datmenu_src = (ROOT / "src/main/DATMENU.PAS").read_text()
    impl = datmenu_src.index("\nimplementation")
    sections = re.findall(r"Line numbers for Datmenu\(DATMENU\.PAS\) segment Datmenu\s*\n"
                          r"(.*?)(?=\nLine numbers for |\Z)", mapping, re.S | re.I)
    points = [(int(ln), int(s, 16), int(o, 16)) for section in sections
              for ln, s, o in re.findall(r"(\d+) ([0-9A-F]{4}):([0-9A-F]{4})", section)]
    for method in ("TDateimenue.RestoreFileMenuRegionBackground", "TDateimenue.DrawPressedFileMenuButtonCaption",
                   "TDateimenue.DrawFileMenuButtonCaption", "TDateimenue.RestoreFileMenuButton",
                   "TDateimenue.DrawPressedFileMenuButton", "TDateimenue.ActivateFileMenuSave",
                   "TDateimenue.LoadSelectedFileMenuGame", "TDateimenue.DeleteSelectedMapFile",
                   "TDateimenue.PopulateFileMenuMapList", "TDateimenue.DrawFileMenuCaptions"):
        m = re.search(r"procedure " + re.escape(method) + r"\b", datmenu_src[impl:])
        assert m is not None, method
        begin = datmenu_src.index("\nbegin\n", impl + m.start()) + 1
        line = datmenu_src[:begin].count("\n") + 1
        _, seg, off = min(point for point in points if point[0] >= line)
        symbols.setdefault(method, set()).add((seg, off))
    uibase_src = (ROOT / "src/main/UIBASE.PAS").read_text()
    uibase_impl = uibase_src.index("\nimplementation")
    uibase_sections = re.findall(r"Line numbers for UIBASE\(UIBASE\.PAS\) segment UIBASE\s*\n"
                                 r"(.*?)(?=\nLine numbers for |\Z)", mapping, re.S | re.I)
    uibase_points = [(int(ln), int(s, 16), int(o, 16)) for section in uibase_sections
                     for ln, s, o in re.findall(r"(\d+) ([0-9A-F]{4}):([0-9A-F]{4})", section)]
    for method in ("TTextInput.HandlePointer", "TTextInput.HandleKeyDown"):
        m = re.search(r"function " + re.escape(method) + r"\b", uibase_src[uibase_impl:])
        assert m is not None, method
        begin = uibase_src.index("\nbegin\n", uibase_impl + m.start()) + 1
        line = uibase_src[:begin].count("\n") + 1
        _, seg, off = min(point for point in uibase_points if point[0] >= line)
        symbols.setdefault(method, set()).add((seg, off))
    return image, symbols, scopes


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
                 (0x8143F, 125, "TDateimenue.PopulateFileMenuMapList"))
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

        segment, entry = unique("TDateimenue.DeleteSelectedMapFile")
        self.assertEqual(owner((segment, entry)), "DATMENU")
        actual = image.segments[segment - 1].data[entry:entry + 366]
        native_image = NeImage(REFERENCES[1])
        native = native_image.seg_bytes(8)[0x110C:0x127A]
        capacity = next(decompile.engine().disasm(native_image.seg_bytes(0)[0x1AAA:0x1AAD], 0x1AAA))
        self.assertEqual(capacity.mnemonic, "push")
        map_source = (ROOT / "src/main/MAP.PAS").read_text()
        self.assertIn("MapDirectory: TGameDirectoryPath;", map_source)
        path_type = re.search(r"TGameDirectoryPath\s*=\s*string\[(\d+)\]", map_source)
        self.assertIsNotNone(path_type)
        self.assertEqual(int(path_type[1]), capacity.operands[0].imm)
        self.assertEqual(len(actual), 366)
        self.assertEqual(actual[:4], bytes.fromhex("c8000200"))
        self.assertEqual(actual[-4:], bytes.fromhex("c9ca0400"))
        instructions = list(decompile.engine().disasm(actual, 0))
        self.assertEqual(len(instructions), 132)
        self.assertEqual(sum(i.size for i in instructions), 366)
        self.assertEqual(instructions[0].op_str, "0x200, 0")
        # CaptureBindings compiles direct canonical expressions, so expected
        # slots are independent of the procedure being checked.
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
        for site, name in ((127, "MessageDlg"), (208, "DeleteFile"), (257, "TDateimenue.PopulateFileMenuMapList")):
            self.assertEqual(actual_edges[site], unique(name))
        self.assertEqual(actual_edges[54], actual_edges[79])
        self.assertEqual(actual_edges[79], actual_edges[108])
        self.assertEqual(actual_edges[193], actual_edges[203])
        self.assertEqual(actual_edges[148], actual_edges[296])
        self.assertEqual(len(excluded), 76)
        self.assertEqual(bytes(b for i, b in enumerate(native) if i not in excluded),
                         bytes(b for i, b in enumerate(actual) if i not in excluded))

    @unittest.skipUnless(shutil.which("docker"), "Docker required for isolated native compilation")
    def test_common_text_lifecycle_compiles_with_independent_english_slots(self):
        import decompile
        from capstone.x86 import X86_OP_IMM, X86_OP_MEM

        image, symbols, scopes = _english_datmenu_fixture()

        def unique(name):
            if name == "LoadCommonTextResources":
                # Delphi's detailed map omits this private near procedure.
                # Its only initializer near edge binds the complete loader.
                segment, entry = unique("InitializeCommonTextResources")
                body = image.segments[segment - 1].data[entry:entry + 92]
                calls = [i for i in decompile.engine().disasm(body, entry) if i.mnemonic == "call"]
                self.assertEqual(len(calls), 1)
                self.assertEqual(calls[0].address, entry + 63)
                self.assertEqual(calls[0].operands[0].imm, entry - 226)
                return segment, calls[0].operands[0].imm
            self.assertEqual(len(symbols.get(name, ())), 1, name)
            return next(iter(symbols[name]))

        segment, entry = unique("CaptureCommonTextBindings")
        capture = next(f for f in decompile.discover(image.segments[segment - 1]) if f.offset == entry)
        captured = [i.operands[-1].imm for i in decompile.procedure_body(image.segments[segment - 1], capture)
                    if i.mnemonic == "mov" and len(i.operands) == 2 and i.operands[-1].type == X86_OP_IMM]
        self.assertEqual(len(captured), 9)
        upgrade, header, captions, current, unresolved, hints, main_directory, count, bank_size = captured
        self.assertEqual((count, bank_size), (25, 6400))
        self.assertNotEqual(upgrade, main_directory)
        slots = {0x7B72: header, 0x7B74: header + 2, 0x7B7A: captions, 0x7B7C: captions + 2,
                 0x7B7E: current, 0x7B80: current + 2, 0x7BA2: unresolved, 0x7BA4: unresolved + 2,
                 0x7BA6: hints, 0x7BA8: hints + 2}
        native_image = NeImage(REFERENCES[1])
        # The independent startup writer identifies the Upgrade directory, not
        # the loader operand under comparison.
        startup = list(decompile.engine().disasm(native_image.seg_bytes(0)[0x1AB2:0x1ABF], 0x1AB2))
        self.assertEqual([(i.mnemonic, i.operands[-1].imm) for i in startup if i.mnemonic == "mov"],
                         [("mov", 0x1693), ("mov", 0x5404)])
        self.assertEqual(native_image.seg_bytes(0)[0x1693:0x169C], b"\x08Upgrade\\")
        self.assertEqual(startup[-1].operands[0].imm, 144)
        native_calls, actual_calls = internal_far_calls(native_image), internal_far_calls(image.native)
        cases = (("LoadCommonTextResources", 0x3E42, 226, 81,
                  {21: 0x15CD, 31: 0x164C, 36: 0x625, 47: 0x6AC, 58: 0x8EF, 69: 0xAA2,
                   81: 0x8EF, 103: 0x8EF, 133: 0xA31, 138: 0x8EF, 156: 0x8EF,
                   196: 0xA31, 201: 0x8EF, 219: 0x70B}),
                 ("InitializeCommonTextResources", 0x3F24, 92, 30,
                  {6: 0x182, 21: 0x182, 36: 0x182, 51: 0x182, 85: 0x15E7}),
                 ("ReleaseCommonTextResources", 0x3F80, 69, 20,
                  {14: 0x19C, 30: 0x19C, 46: 0x19C, 62: 0x19C}))
        metadata = load_metadata(ROOT)
        inventory = {row["va"]: row for row in json.loads(
            (ROOT / "src/english/function_structure.json").read_text())}
        for name, start, size, instruction_count, expected_calls in cases:
            with self.subTest(procedure=name):
                row = metadata["ENGLISH", 0x20000 + start]
                self.assertEqual((row["file"], row["symbol"], row["size"]), ("src/main/COMMONTX.PAS", name, size))
                self.assertEqual(inventory[0x20000 + start]["size"], size)
                segment, entry = unique(name)
                self.assertEqual([unit for seg, first, length, unit in scopes
                                  if seg == segment and first <= entry < first + length], ["COMMONTX"])
                native = native_image.seg_bytes(2)[start:start + size]
                actual = image.segments[segment - 1].data[entry:entry + size]
                instructions = list(decompile.engine().disasm(native, 0))
                rebuilt = list(decompile.engine().disasm(actual, 0))
                self.assertEqual(len(rebuilt), instruction_count)
                self.assertEqual(sum(i.size for i in rebuilt), size)
                self.assertEqual(actual[-2:], native[-2:])
                excluded = set()
                # Canonical slots captured by a separate procedure, not inferred
                # from the compared operands.
                for before, after in zip(instructions, rebuilt):
                    self.assertEqual((before.address, before.size), (after.address, after.size))
                    for operand in before.operands:
                        if operand.type == X86_OP_MEM and not operand.mem.base and not operand.mem.index:
                            self.assertIn(operand.mem.disp, slots)
                            at = before.address + before.disp_offset
                            self.assertEqual(before.disp_size, 2)
                            self.assertEqual(int.from_bytes(actual[at:at + 2], "little"), slots[operand.mem.disp])
                            excluded.update(range(at, at + 2))
                edges = {site - entry: target for (seg, site), target in actual_calls.items()
                         if seg == segment and entry <= site < entry + size}
                self.assertEqual(edges.keys(), expected_calls.keys())
                # Unit ownership and repeated target identity do not establish
                # complete SDK provider-body equality or a production verdict.
                providers = {}
                for site, offset in expected_calls.items():
                    self.assertEqual(native_calls[3, start + site], (35, offset))
                    self.assertEqual([unit for seg, first, length, unit in scopes
                                      if seg == edges[site][0] and first <= edges[site][1] < first + length], ["SYSTEM"])
                    if offset in providers:
                        self.assertEqual(edges[site], providers[offset])
                    providers[offset] = edges[site]
                    excluded.update(range(site + 1, site + 5))
                if name == "LoadCommonTextResources":
                    self.assertEqual(int.from_bytes(native[17:19], "little"), 0x5404)
                    self.assertEqual(int.from_bytes(actual[17:19], "little"), upgrade)
                    excluded.update((17, 18))
                    literal = int.from_bytes(actual[27:29], "little")
                    self.assertEqual(image.segments[segment - 1].data[literal:literal + 13], b"\x0cSonstige.txt")
                    self.assertEqual(native_image.seg_bytes(2)[0x3E35:0x3E42], b"\x0cSonstige.txt")
                    excluded.update((27, 28))
                    self.assertEqual(native[147], 24)
                    self.assertEqual(NeImage(REFERENCES[0]).seg_bytes(4)[0x3DC4 + 147], 23)
                else:
                    pushes = [i.operands[0].imm for i in rebuilt if i.mnemonic == "push"
                              and i.operands[0].type == X86_OP_IMM]
                    self.assertEqual(pushes, [6400, 256, 1224, 1085, 255] if size == 92
                                     else [1224, 6400, 256, 1085])
                    if size == 92:
                        call = next(i for i in decompile.engine().disasm(actual, entry) if i.mnemonic == "call")
                        self.assertEqual((segment, call.operands[0].imm), unique("LoadCommonTextResources"))
                self.assertEqual(bytes(b for i, b in enumerate(native) if i not in excluded),
                                 bytes(b for i, b in enumerate(actual) if i not in excluded))

    @unittest.skipUnless(shutil.which("docker"), "Docker required for isolated native compilation")
    def test_english_bounds_compile_as_one_owner_with_compatible_views(self):
        import decompile
        from capstone.x86 import X86_OP_IMM

        image, symbols, _ = _english_datmenu_fixture()
        self.assertEqual(len(symbols.get("CaptureBoundsBindings", ())), 1)
        segment, entry = next(iter(symbols["CaptureBoundsBindings"]))
        capture = next(f for f in decompile.discover(image.segments[segment - 1]) if f.offset == entry)
        captured = [i.operands[-1].imm for i in decompile.procedure_body(image.segments[segment - 1], capture)
                    if i.mnemonic == "mov" and len(i.operands) == 2 and i.operands[-1].type == X86_OP_IMM]
        self.assertEqual(len(captured), 9)
        base, following, size, tail_size, facade, table_view, end_menu, count, row_bytes = captured
        self.assertEqual((size, tail_size, count, row_bytes), (206, 42, 23, 184))
        # The compatibility facade allocates nothing, and the next owner starts
        # immediately after the enlarged producer, with no gap or overlap.
        self.assertEqual((facade, table_view, following, end_menu),
                         (base, following, base + size, base + row_bytes))
        def data_bytes(compiled):
            segments = [segment.data for segment, record in zip(compiled.segments, compiled.native.segment_records)
                        if record.flags & 1]
            self.assertEqual(len(segments), 1)
            return segments[0]

        actual = data_bytes(image)
        main, english = [data_bytes(decompile.Image(path)) for path in REFERENCES]
        self.assertEqual(actual[base:base + size], english[0x1812:0x18E0])
        self.assertEqual(actual[following:following + tail_size], english[0x18E0:0x190A])
        rectangle = struct.pack("<4h", 8, 158, 85, 176)
        self.assertEqual(actual[base:base + size],
                         main[0x1812:0x189A] + rectangle * 2 + main[0x189A:0x18D0])
        self.assertEqual(actual[base + 17 * 8:base + 19 * 8], rectangle * 2)
        self.assertEqual(actual[base:base + row_bytes], english[0x1812:0x18CA])
        # This 64-byte view deliberately spans the producer's final 22 bytes
        # and the following 42-byte owner. It is not another allocation.
        self.assertEqual((base + size - end_menu, tail_size), (22, 42))
        self.assertEqual(actual[end_menu:end_menu + 64], english[0x18CA:0x190A])
        self.assertEqual(actual[end_menu:end_menu + 64], main[0x18BA:0x18FA])

    @unittest.skipUnless(shutil.which("docker"), "Docker required for isolated native compilation")
    def test_english_file_menu_consumers_compile_with_bound_operands(self):
        import decompile
        from capstone.x86 import X86_OP_IMM, X86_OP_MEM
        from test_native_recovery import _far_ordinal_import_sites

        image, symbols, _scopes = _english_datmenu_fixture()
        reference = decompile.Image(REFERENCES[1])
        native_calls, actual_calls = internal_far_calls(reference.native), internal_far_calls(image.native)

        def unique(name):
            self.assertEqual(len(symbols.get(name, ())), 1, name)
            return next(iter(symbols[name]))

        def procedure_calls(name):
            segment, entry = unique(name)
            procedure = next(f for f in decompile.discover(image.segments[segment - 1]) if f.offset == entry)
            return [target for (seg, site), target in sorted(actual_calls.items())
                    if seg == segment and entry <= site < entry + procedure.size]

        segment, entry = unique("CaptureConsumerBindings")
        procedure = next(f for f in decompile.discover(image.segments[segment - 1]) if f.offset == entry)
        captured = [i.operands[-1].imm for i in decompile.procedure_body(image.segments[segment - 1], procedure)
                    if i.mnemonic == "mov" and len(i.operands) == 2 and i.operands[-1].type == X86_OP_IMM]
        self.assertEqual(len(captured), 8)
        captions, bitmap1, bitmap3, point, menu, end_form, bounds, point_y = captured
        self.assertEqual(point_y, point + 2)
        slots = {0x7B7A: captions, 0x56E0: bitmap1, 0x56E8: bitmap3,
                 0x626A: point, 0x626C: point_y, 0x6824: menu, 0x682C: menu + 8,
                 0x682D: menu + 9, 0x6836: end_form, 0x1812: bounds,
                 0x1814: bounds + 2, 0x1816: bounds + 4, 0x1818: bounds + 6, 0x1822: bounds + 16, 0x1824: bounds + 18, 0x1826: bounds + 20}
        # Identify private SDK targets with separate actual source operations.
        # This establishes operation/target identity, not SDK body equality.
        probes = procedure_calls("CaptureConsumerSdkCalls")
        self.assertEqual(len(probes), 8)
        self.assertEqual(probes[1], probes[3])
        sdk_targets = dict(zip(((29, 0xE60), (30, 0x1F2E), (30, 0x56AC),
                                (31, 0x22C6), (32, 0x56CE), (32, 0x56E1), (32, 0x2E58)),
                               (probes[0], probes[1], probes[2], *probes[4:]), strict=True))
        game_names = {(9, 0x327): "TDateimenue.RestoreFileMenuRegionBackground",
                      (9, 0x3E5): "TDateimenue.DrawPressedFileMenuButtonCaption",
                      (9, 0x460): "TDateimenue.DrawFileMenuButtonCaption",
                      (9, 0x4D9): "TDateimenue.RestoreFileMenuButton",
                      (9, 0x5C3): "TDateimenue.DrawPressedFileMenuButton", (9, 0x3D8B): "PlaySoundEffect",
                      (7, 0x353B): "DrawBitmapText", (26, 0x1C1B): "TTextInput.HandlePointer",
                      (26, 0x19D7): "TTextInput.HandleKeyDown", (5, 0x24B7): "ResumeMainAnimationTimer",
                      (3, 0x3582): "ReturnToStartMenu", (9, 0xEEF): "TDateimenue.ActivateFileMenuSave",
                      (9, 0x104E): "TDateimenue.LoadSelectedFileMenuGame", (9, 0x110C): "TDateimenue.DeleteSelectedMapFile"}
        game_targets = {target: unique(name) for target, name in game_names.items()}
        background_segment, background_entry = unique("TDateimenue.RestoreFileMenuRegionBackground")
        hit_target = (background_segment, background_entry - 77)
        # The private near helper has no detailed-map symbol. Its complete
        # 77-byte body precedes the named background routine, and its only
        # direct callee is independently named PointWithinBounds.
        native_hit = reference.segments[8].data[0x2DA:0x327]
        actual_hit = image.segments[hit_target[0] - 1].data[hit_target[1]:background_entry]
        hit_excluded = set()
        for instruction in decompile.engine().disasm(native_hit, 0):
            for operand in instruction.operands:
                if operand.type == X86_OP_MEM and operand.mem.disp in slots:
                    at = instruction.address + instruction.disp_offset
                    self.assertEqual(int.from_bytes(actual_hit[at:at + 2], "little"), slots[operand.mem.disp])
                    hit_excluded.update(range(at, at + 2))
            if instruction.mnemonic == "lcall":
                site = instruction.address
                self.assertEqual(native_calls[9, 0x2DA + site], (7, 0x267F))
                self.assertEqual(actual_calls[hit_target[0], hit_target[1] + site], unique("PointWithinBounds"))
                hit_excluded.update(range(site + 1, site + 5))
        self.assertEqual(bytes(b for i, b in enumerate(native_hit) if i not in hit_excluded),
                         bytes(b for i, b in enumerate(actual_hit) if i not in hit_excluded))
        retained = procedure_calls("RetainFileMenuConsumers")
        self.assertEqual(len(retained), 6)
        self.assertEqual(retained[:3], [unique(name) for name in ("TDateimenue.RestoreFileMenuButton", "TDateimenue.DrawPressedFileMenuButton", "TDateimenue.DrawFileMenuCaptions")])
        imports = [_far_ordinal_import_sites(item) for item in (reference, image)]
        cases = ((0x4D9, 234, 101, 6, "TDateimenue.RestoreFileMenuButton"), (0x5C3, 443, 186, 6, "TDateimenue.DrawPressedFileMenuButton"),
                 (0x14BC, 212, 85, 4, "TDateimenue.DrawFileMenuCaptions"),
                 (0x77E, 711, 249, 16, "TDateimenue.DateimenuebildMouseDown"),
                 (0xAC7, 716, 252, 16, "TDateimenue.DateimenuebildMouseUp"),
                 (0x1852, 492, 165, 14, "TDateimenue.FormKeyDown"))
        metadata = load_metadata(ROOT)
        inventory = {row["va"]: row for row in json.loads((ROOT / "src/english/function_structure.json").read_text())}
        for (start, size, count, cleanup, name), (segment, entry) in zip(cases, retained, strict=True):
            with self.subTest(procedure=name):
                row = metadata["ENGLISH", 0x80000 + start]
                self.assertEqual((row["file"], row["symbol"], row["size"]), ("src/main/DATMENU.PAS", name, size))
                self.assertEqual(inventory[0x80000 + start]["size"], size)
                native = reference.segments[8].data[start:start + size]
                actual = image.segments[segment - 1].data[entry:entry + size]
                before = list(decompile.engine().disasm(native, 0))
                after = list(decompile.engine().disasm(actual, 0))
                self.assertEqual(len(after), count)
                self.assertEqual(sum(i.size for i in after), size)
                self.assertEqual(actual[-4:], bytes((0xC9, 0xCA, cleanup, 0)))
                self.assertEqual(actual[:4], native[:4])
                excluded = set()
                for original, rebuilt in zip(before, after, strict=True):
                    self.assertEqual((original.address, original.size), (rebuilt.address, rebuilt.size))
                    for operand in original.operands:
                        if operand.type == X86_OP_MEM and (operand.mem.disp in slots or
                                                          not operand.mem.base and not operand.mem.index):
                            self.assertIn(operand.mem.disp, slots)
                            at = original.address + original.disp_offset
                            self.assertEqual(original.disp_size, 2)
                            self.assertEqual(int.from_bytes(actual[at:at + 2], "little"), slots[operand.mem.disp])
                            excluded.update(range(at, at + 2))
                    if original.mnemonic == "mov" and original.op_str in {"di, 0x626a", "di, 0x6828"}:
                        at = original.address + original.imm_offset
                        expected = point if original.op_str == "di, 0x626a" else menu + 4
                        self.assertEqual(int.from_bytes(actual[at:at + 2], "little"), expected)
                        excluded.update(range(at, at + 2))
                    if original.mnemonic == "call":
                        self.assertEqual((start + original.operands[0].imm) & 0xFFFF, 0x2DA)
                        self.assertEqual((segment, (entry + rebuilt.operands[0].imm) & 0xFFFF), hit_target)
                        excluded.update(range(original.address + 1, original.address + 3))
                    if original.mnemonic == "lcall" and len(original.operands) == 2:
                        site = original.address
                        native_target = native_calls.get((9, start + site))
                        if native_target is not None:
                            self.assertIn(native_target, game_targets | sdk_targets)
                            expected = (game_targets | sdk_targets)[native_target]
                            self.assertEqual(actual_calls[segment, entry + site], expected)
                        else:
                            expected = ("GDI", 34) if start == 0x5C3 else ("USER", 17)
                            self.assertEqual(imports[0][8, start + site + 1], expected)
                            self.assertEqual(imports[1][segment - 1, entry + site + 1], expected)
                        excluded.update(range(site + 1, site + 5))
                # Indirect dispatch operands and every receiver/field operation
                # remain literal bytes. No virtual target or SDK verdict is inferred.
                self.assertEqual([(i.address, i.bytes) for i in before if i.mnemonic == "lcall" and len(i.operands) == 1],
                                 [(i.address, i.bytes) for i in after if i.mnemonic == "lcall" and len(i.operands) == 1])
                self.assertEqual(bytes(b for i, b in enumerate(native) if i not in excluded),
                                 bytes(b for i, b in enumerate(actual) if i not in excluded))

    @unittest.skipUnless(shutil.which("docker"), "Docker required for isolated native compilation")
    def test_actual_english_program_links_complete_native_form_streams(self):
        from rebrew.compiler.delphi16 import compile_ne
        from rebrew.config import load_config
        from rebrew.formats import dfm
        import decompile
        from capstone.x86 import X86_OP_IMM
        from test_native_recovery import _far_ordinal_import_sites
        from proj_lock import locked
        import gen_forms

        reference = REFERENCES[1].read_bytes()
        expected = dfm.parse_forms(reference)
        self.assertEqual(len(expected), 23)
        (ROOT / ".scratch").mkdir(exist_ok=True)
        with tempfile.TemporaryDirectory(dir=ROOT / ".scratch") as temporary:
            work = Path(temporary)
            with locked(ROOT, quiet=True):
                sources = [source for source in (ROOT / "src/main").iterdir()
                           if source.suffix.upper() in {".PAS", ".INC", ".DPR", ".RES"}]
                protected = [ROOT / "src/forms/layouts.json", *sources]
                before = {source: hashlib.sha256(source.read_bytes()).hexdigest() for source in protected}
                for source in sources:
                    shutil.copyfile(source, work / source.name)
                forms = gen_forms.load_forms(target="english")
                config = load_config(root=ROOT, target="english")
            self.assertEqual(config.compiler_profile, "delphi-1.0")
            self.assertIn("-DENGLISH", config.cflags.split())
            # The shared production DPR selects this temporary English resource.
            # The shared form model and every source-owned RES remain untouched.
            (work / "HOLIDAYE.RES").write_bytes(gen_forms.resource(forms, reference))
            result = compile_ne(work / "HOLIDAY.DPR", workdir=work / "compiler", timeout=config.compile_timeout,
                                extra_args=[*config.cflags.split(), "-GS", "-GD"], map_file=True)
            compiled = result.exe_path.read_bytes()
            image = decompile.Image(result.exe_path)
            mapping = result.map_path.read_text()
            native_image = decompile.Image(REFERENCES[1])
            native_data, actual_data = native_image.data_segment(), image.data_segment()
            native_extent = (len(native_data.data), native_image.native.segment_records[native_data.index].min_allocation)
            actual_extent = (len(actual_data.data), image.native.segment_records[actual_data.index].min_allocation)
            self.assertEqual(native_extent, (19474, 32690))
            self.assertEqual(actual_extent, native_extent)
            with locked(ROOT, quiet=True):
                self.assertEqual({source: hashlib.sha256(source.read_bytes()).hexdigest() for source in protected}, before)
        def mapped(name):
            matches = {(int(segment, 16), int(offset, 16)) for segment, offset, symbol in re.findall(
                r"^\s*([\dA-Fa-f]{4}):([\dA-Fa-f]{4})\s+(\S+)\s*$", mapping, re.M)
                if symbol.casefold() == name.casefold()}
            self.assertEqual(len(matches), 1, name)
            return next(iter(matches))

        module_owner, module_word = mapped("ModuleHandleWord")
        saved_owner, saved_word = mapped("ProgramAndAccountingStorage")
        self.assertEqual((module_owner, module_word + 2), (saved_owner, saved_word))
        program_scopes = [(int(segment, 16) - 1, int(offset, 16), int(length, 16))
                          for segment, offset, length, unit in re.findall(
                              r"^\s*([\dA-Fa-f]{4}):([\dA-Fa-f]{4})\s+([\dA-Fa-f]+)H\s+(\S+)\s+CODE\s*$",
                              mapping, re.M) if unit.upper() == "HOLIDAY"]
        self.assertEqual(len(program_scopes), 1)
        program_owner, program_start, program_length = program_scopes[0]
        # Other linked SDK scopes can use this API independently of startup.
        mode_sites = sorted((owner, site - 1) for (owner, site), identity in _far_ordinal_import_sites(image).items()
                            if identity == ("KERNEL", 107) and owner == program_owner
                            and program_start <= site - 1 < program_start + program_length)
        self.assertEqual(len(mode_sites), 2)
        (owner, save_call), (restore_owner, restore_call) = mode_sites
        self.assertEqual(owner, restore_owner)
        code = image.segments[owner].data
        save_start, restore_start = save_call - 3, restore_call - 4
        native_imports = _far_ordinal_import_sites(decompile.Image(REFERENCES[1]))
        self.assertEqual(native_imports[0, 0x4A], ("KERNEL", 107))
        self.assertEqual(native_imports[0, 0x24B], ("KERNEL", 107))
        original_code = NeImage(REFERENCES[1]).seg_bytes(0)
        native_save, actual_save = original_code[0x46:0x51], code[save_start:save_start + 11]
        native_restore, actual_restore = original_code[0x246:0x24F], code[restore_start:restore_start + 9]
        self.assertEqual((len(actual_save), len(actual_restore)), (11, 9))
        self.assertEqual(int.from_bytes(native_save[9:11], "little"), 0x4C14)
        self.assertEqual(int.from_bytes(actual_save[9:11], "little"), saved_word)
        self.assertEqual(int.from_bytes(native_restore[2:4], "little"), 0x4C14)
        self.assertEqual(int.from_bytes(actual_restore[2:4], "little"), saved_word)
        # Exclude only the verified import operands and mapped DS word addresses.
        for native, actual_fragment, operands in ((native_save, actual_save, {4, 5, 6, 7, 9, 10}),
                                                  (native_restore, actual_restore, {2, 3, 5, 6, 7, 8})):
            self.assertEqual(bytes(value for offset, value in enumerate(native) if offset not in operands),
                             bytes(value for offset, value in enumerate(actual_fragment) if offset not in operands))
        restore_end = restore_start + 9
        guard = list(decompile.engine().disasm(code[save_start + 11:restore_start], save_start + 11))
        rejected = [index for index, instruction in enumerate(guard)
                    if instruction.mnemonic == "jmp" and instruction.operands[0].type == X86_OP_IMM
                    and instruction.operands[0].imm == restore_end]
        self.assertEqual(len(rejected), 1)
        index = rejected[0]
        jump, accepted, comparison = guard[index], guard[index - 1], guard[index - 2]
        self.assertEqual((comparison.mnemonic, comparison.op_str), ("cmp", "ax, 1"))
        self.assertEqual((accepted.mnemonic, accepted.operands[0].imm), ("jle", jump.address + jump.size))
        module_tests = [instruction for instruction in guard[:index] if instruction.mnemonic == "cmp"
                        and instruction.disp == module_word]
        self.assertEqual(len(module_tests), 1)
        self.assertEqual(module_tests[0].operands[-1].imm, 0)
        self.assertEqual(code[restore_end], 0xC9)
        # This bounded prefix/guard check does not verify the entire startup body
        # or its production unit grouping, class bindings and provider layout.
        actual = dfm.parse_forms(compiled)
        self.assertEqual(len(actual), 23)
        self.assertEqual([(form.cls, form.name) for _, form, _ in actual],
                         [(form.cls, form.name) for _, form, _ in expected])
        for (native_start, native_form, native_end), (start, form, end) in zip(expected, actual, strict=True):
            with self.subTest(form=form.cls):
                self.assertEqual(compiled[start:end], reference[native_start:native_end])
                self.assertEqual(compiled[start:end], b"TPF0" + dfm.encode(form))
                self.assertEqual(dfm.encode(form), dfm.encode(native_form))
        expected_icon = gen_forms.recover_icon(reference, expected[0][0])
        self.assertIsNotNone(expected_icon)
        self.assertEqual(gen_forms.recover_icon(compiled, actual[0][0]), expected_icon)
        # These checks cover whole linked form streams and the application icon,
        # not the complete NE resource table, SDK resources or whole executable.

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
                self.assertEqual(row["file"], "src/main/UIBASE.PAS")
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
