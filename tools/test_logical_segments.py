"""Logical NE data must be expanded before applying DS offsets."""

from pathlib import Path
from types import SimpleNamespace
import struct
import re
import unittest
from unittest import mock

import decompile
import gen_data
from rebrew.formats.ne_analysis import NeImage
from rebrew.formats.ne_loader import NeParseError


ORIGINAL = Path(__file__).resolve().parent.parent / "original/holiday.exe"
ENGLISH = ORIGINAL.with_name("holiday_en.exe")


def _select_english_blocks(source, english):
    def select(match):
        branches = re.split(r"(?m)^[ \t]*\{\$ELSE\}\n", match[1])
        return branches[0] if english else branches[1] if len(branches) == 2 else ""
    return re.sub(r"(?ms)^[ \t]*\{\$IFDEF ENGLISH\}\n(.*?)^[ \t]*\{\$ENDIF\}\n", select, source)


def _without_english_blocks(source):
    return _select_english_blocks(source, False)


def _constant_bytes(source, english=False):
    # Select only the generated line-level data branches; inline array bounds
    # contain no hexadecimal data and need no Pascal parser.
    source = _select_english_blocks(source, english)
    return bytes(int(value, 16) for value in re.findall(r"\$([0-9A-F]{2})", source))


class LogicalSegmentsTest(unittest.TestCase):
    @unittest.skipUnless(ORIGINAL.is_file() and ENGLISH.is_file(), "both local references required")
    def test_existing_save_header_variant_preserves_complete_string_and_owner(self):
        main = decompile.Image(ORIGINAL)
        english = decompile.Image(ENGLISH)
        blocks, mapping, _, _, _, _, _ = gen_data.distributed_data(main)
        owner = 'GameSaveVersionBytes'
        declaration = next(text for text in blocks['DATEN'] if text.startswith(owner + ':'))
        initializer = declaration.split('= (\n', 1)[1].rsplit(');', 1)[0]
        ordinary = _constant_bytes(initializer)
        variant = _constant_bytes(initializer, english=True)
        self.assertEqual(mapping[owner], 'DATEN')
        self.assertIn('array[0..5] of Byte', declaration)
        self.assertEqual(len(ordinary), 6)
        self.assertEqual(len(variant), 6)
        self.assertEqual(ordinary, b'\x051.000')
        self.assertEqual(variant, b'\x051.100')
        self.assertEqual(ordinary, decompile.logical_segment_bytes(main.native, 34)[0x4E:0x54])
        self.assertEqual(variant, decompile.logical_segment_bytes(english.native, 35)[0x4E:0x54])
        self.assertEqual([i for i, (a, b) in enumerate(zip(ordinary, variant)) if a != b], [3])

    def test_pool_chunks_preserve_bytes_and_complete_control_tables(self):
        logical = (bytes(range(256)) * 75)[:gen_data.GAME_DATA_END]
        image = SimpleNamespace(data_segment=lambda: SimpleNamespace(data=logical))
        chunks = gen_data.chunks(image)
        self.assertEqual(b"".join(blob for _, blob in chunks), logical)
        for address, (_, _, slots) in gen_data.CONTROL_VMTS.items():
            with self.subTest(table=hex(address)):
                self.assertTrue(any(start <= address and address + 8 + 4 * len(slots) <= start + len(blob)
                                    for start, blob in chunks))

    @mock.patch.object(gen_data, "CONTROL_VMTS", {})
    def test_typed_views_preserve_the_single_constant_pool(self):
        logical = (bytes(range(256)) * 75)[:19074]
        image = SimpleNamespace(data_segment=lambda: SimpleNamespace(data=logical))
        source, size = gen_data.unit_source(image)
        self.assertNotRegex(source, r'(?im)^\s*asm\b|\binline\s*\(')
        with mock.patch.object(gen_data, "LOGICAL_VIEWS", {}):
            untyped, untyped_size = gen_data.unit_source(image)
        self.assertEqual(size, untyped_size)
        self.assertIn("ScenarioKindSets:", source)
        self.assertNotIn("ScenarioKindSets:", untyped)
        def pool(text):
            constants = text.split("const\n", 1)[1].split("\nvar\n", 1)[0]
            return _constant_bytes(constants)
        # Only the game's range is copied; DCC and the stock units emit the rest.
        game = logical[gen_data.GAME_DATA_START:gen_data.GAME_DATA_END]
        self.assertEqual(pool(source), game)
        self.assertEqual(pool(untyped), game)
        self.assertIn("RestoreGameWindowsOnActivate: Byte absolute WindowActivationRestoreStorage;", source)
        self.assertIn("PadData1200_00CA: array[0..127] of Byte absolute PadData1200_00CA_L0000;", source)
        self.assertIn("UnresolvedEconomySaveBytes: array[0..7] of Byte absolute PadData1200_00CA_L006A;", source)
        with mock.patch.object(gen_data, "LOGICAL_VIEWS", {19074: ("Bad", "Word", 2)}):
            with self.assertRaises(AssertionError):
                gen_data.unit_source(image)

    @unittest.skipUnless(ORIGINAL.is_file(), "local reference required")
    def test_real_loader_expands_dgroup_before_vmt_lookup(self):
        physical = NeImage(ORIGINAL)
        self.assertTrue(physical.segment_records[34].is_iterated)
        self.assertEqual(len(physical.seg_bytes(34)), 11641)
        image = decompile.Image(ORIGINAL)
        logical = image.data_segment().data
        self.assertEqual(len(logical), 19074)
        self.assertEqual(logical[0x1492:0x1496], struct.pack("<HH", 0x10F, 0xFEF1))
        self.assertEqual(logical[0x149A:0x149C], struct.pack("<H", 0x00B3))
        self.assertNotEqual(physical.seg_bytes(34)[0x149A:0x149C], logical[0x149A:0x149C])
        self.assertEqual(image.segments[24].data, physical.seg_bytes(24))

    @unittest.skipUnless(ORIGINAL.is_file(), "local reference required")
    def test_distributed_data_keeps_one_local_allocation_per_backing(self):
        blocks, mapping, support, aliases, _, compatibility, _ = gen_data.distributed_data(
            decompile.Image(ORIGINAL))
        includes = gen_data.data_includes(blocks, support, aliases)
        self.assertNotRegex(compatibility, r'(?im)^const\b')
        definitions = []
        for filename, source in includes.items():
            self.assertEqual(source.count('TByteSet = set of'), int(filename == 'UIBASE.INC'))
            definitions.extend(re.findall(r'^  (\w+): (?:array|packed record)', source, re.M))
        for _, _, name in gen_data._data_layout(decompile.Image(ORIGINAL))[2]:
            self.assertEqual(definitions.count(name), 1, name)
            self.assertIn(name + ':', includes[mapping[name] + '.INC'])
        self.assertEqual(mapping['GameModuleNameChars'], 'DATEN')
        self.assertEqual(mapping['ClassSlotIndices'], 'GFX')
        self.assertEqual(mapping['TByteSet'], 'UIBASE')

    @unittest.skipUnless(ORIGINAL.is_file() and ENGLISH.is_file(), "both local references required")
    def test_conditional_file_menu_bounds_keep_one_owner_and_complete_adjacent_table(self):
        main = decompile.Image(ORIGINAL)
        english = decompile.Image(ENGLISH)
        blocks, mapping, _, _, _, compatibility, total = gen_data.distributed_data(main)
        declarations = "\n".join(blocks['DATMENU'])

        def declaration(name):
            matches = re.findall(r"\b" + name + r": array\[.*?\] of Byte = \((.*?)\);",
                                 declarations, re.S)
            self.assertEqual(len(matches), 1, name)
            return matches[0]

        initial = declaration('FileEndMenuBoundsBytes')
        following = _constant_bytes(declaration('EndMenuBoundsContinuationBytes'))
        expected = decompile.logical_segment_bytes(main.native, 34)
        variant = decompile.logical_segment_bytes(english.native, 35)
        ordinary, extended = _constant_bytes(initial), _constant_bytes(initial, english=True)
        self.assertEqual(ordinary, expected[0x1812:0x18D0])
        self.assertEqual(extended, variant[0x1812:0x18E0])
        self.assertEqual((len(ordinary), len(extended), len(following)), (190, 206, 42))
        # All eight ENDE rows cross the original allocation seam. Neither
        # table becomes a duplicate owner when the file-menu rows grow.
        self.assertEqual(ordinary[168:] + following, expected[0x18BA:0x18FA])
        self.assertEqual(extended[184:] + following, variant[0x18CA:0x190A])
        self.assertEqual(len(extended[184:] + following), 64)
        self.assertEqual(mapping['FileEndMenuBoundsBytes'], 'DATMENU')
        self.assertEqual(mapping['EndMenuBoundsContinuationBytes'], 'DATMENU')
        bound = '{$IFDEF ENGLISH}205{$ELSE}189{$ENDIF}'
        self.assertIn('FileEndMenuBoundsBytes: array[0..' + bound + '] of Byte absolute DATMENU.FileEndMenuBoundsBytes;', compatibility)
        self.assertIn('b := FileEndMenuBoundsBytes[' + bound + '];', compatibility)
        self.assertEqual(total, gen_data.GAME_DATA_END - gen_data.GAME_DATA_START)
        owners = gen_data._data_layout(main)[2]
        self.assertIn((0x1812, 190, 'FileEndMenuBoundsBytes'), owners)
        self.assertIn((0x18D0, 42, 'EndMenuBoundsContinuationBytes'), owners)

    @unittest.skipUnless(ORIGINAL.is_file(), "local reference required")
    def test_english_highscore_vmts_extend_local_types_without_main_owners(self):
        blocks, mapping, support, aliases, _, compatibility, _ = gen_data.distributed_data(
            decompile.Image(ORIGINAL))
        includes = gen_data.data_includes(blocks, support, aliases)
        source = includes['HIGHSCOR.INC']
        # The ordinary rendering is unchanged after the conditional declarations
        # are removed. Only the compiler can allocate the extra English VMTs.
        ordinary = ('{ Local generated data; do not commit. }\n\nconst\n  '
                    + '\n  '.join(blocks['HIGHSCOR']).removesuffix('\nconst') + '\n\nvar\n'
                    + '\n'.join(line for _, line in aliases['HIGHSCOR']) + '\n')
        self.assertEqual(_without_english_blocks(source), ordinary)
        previous = source.index('ScoreCategory6VMTAnchor:')
        for category in range(8, 14):
            anchor = f'ScoreCategory{category}VMTAnchor'
            native = f'TNativeHighScoreCategory{category}Toggle'
            position = source.index(anchor + ':')
            self.assertGreater(position, previous)
            self.assertLess(position, source.index('ScoreCategory0VMTAnchor:'))
            previous = position
            self.assertEqual(source.count(anchor + ': packed record end = ();'), 1)
            self.assertEqual(source.count(f'{native} = object(THighScoreCategory{category}Toggle) end;'), 1)
            self.assertEqual(source.count(
                f'ScoreCategory{category}VMT: UIBASE.TControlVMT6 absolute {anchor};'), 1)
            self.assertNotIn(anchor, compatibility)
            self.assertNotIn(anchor, mapping)
            self.assertFalse(any(parent.endswith(f'.THighScoreCategory{category}Toggle')
                                 for parent, _ in gen_data.COMPILER_CONTROL_TYPES.values()))
            self.assertNotIn(f'BytesScoreCategory{category}VMT', source)
        self.assertNotRegex(source, r'ScoreCategory(?:8|9|10|11|12|13)VMTAnchor: array')

    @unittest.skipUnless(ENGLISH.is_file(), "English local reference required")
    def test_english_extra_highscore_native_extents_have_six_slot_headers(self):
        from rebrew.formats.ne_relocations import read_segment_fixups

        image = NeImage(ENGLISH)
        data = decompile.logical_segment_bytes(image, 35)
        fixups = read_segment_fixups(image.data, image.segment_records[35], data)
        for category in range(8, 14):
            address = 0x25D2 + (category - 8) * 32
            with self.subTest(category=category):
                self.assertEqual(struct.unpack_from('<HHI', data, address), (282, 0xFEE6, 0))
                slots = [address + 8 + slot * 4 for slot in range(6)]
                # The packaged reference keeps offsets in place and chains the
                # selector words. These are resolved data pointers, not copied
                # VMT bytes or a claim about a compiled English provider.
                targets = []
                for site in slots:
                    fixup = fixups[site + 2]
                    self.assertEqual((fixup.source, fixup.flags), (2, 0))
                    targets.append((fixup.target1, int.from_bytes(data[site:site + 2], 'little')))
                self.assertEqual(targets, [
                    (14, 0x10A0 + (category - 8) * 371), (26, 0xBA),
                    (26, 0xE4), (3, 0x2446), (26, 0x11D), (3, 0x24F9)])
        # The next existing category-zero VMT follows the six 32-byte extents.
        self.assertEqual(struct.unpack_from('<HH', data, 0x2692), (282, 0xFEE6))

    def test_invalid_iteration_records_are_rejected(self):
        for stored in (b"\x01", struct.pack("<HH", 1, 2) + b"x",
                       struct.pack("<HH", 0, 1) + b"x",
                       struct.pack("<HH", 1, 0),
                       struct.pack("<HH", 0xFFFF, 2) + b"xx"):
            with self.subTest(stored=stored):
                image = SimpleNamespace(seg_bytes=lambda _: stored,
                                        segment_records=[SimpleNamespace(is_iterated=True)])
                with self.assertRaises(NeParseError):
                    decompile.logical_segment_bytes(image, 0)
