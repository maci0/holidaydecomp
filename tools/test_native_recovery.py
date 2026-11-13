import functools
import unittest
import re
import struct
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent
ORIGINAL = ROOT / 'original/holiday.exe'
REBUILT = ROOT / 'bin/main/HOLIDAY.EXE'

def _image():
    import decompile
    return decompile.Image(ORIGINAL)

@functools.cache
def _credit_image():
    """Credit is created by an unrecovered dynamic caller, not native startup.

    Compile its current declaration separately without creating it in the game.
    """
    import decompile
    import shutil
    import tempfile
    from rebrew.compiler.delphi16 import compile_ne
    with tempfile.TemporaryDirectory(dir=ROOT / '.scratch') as temporary:
        work = Path(temporary)
        for source in (ROOT / 'src/main').iterdir():
            if source.suffix.upper() in {'.PAS', '.RES'}:
                shutil.copyfile(source, work / source.name)
        probe = work / 'LAYOUT.DPR'
        probe.write_text('program LAYOUT;\nuses Forms,GFX;\n'
                         'var Credit:TCreditform;\nbegin\n'
                         ' Application.CreateForm(TCreditform,Credit);\nend.\n')
        return decompile.Image(compile_ne(probe, workdir=work / 'build', extra_args=['-$S-']).exe_path)

@unittest.skipUnless(ORIGINAL.is_file() and REBUILT.is_file(), 'local original and rebuilt images required')
class NativeRecoveryTest(unittest.TestCase):

    def test_finance_mouse_handlers_preserve_native_bytes(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        for name, offset, size in (('BildimageMouseDown', 0x0300, 465),
                                   ('UeberschriftImageMouseUp', 0x096D, 138),
                                   ('MenuImageMouseUp', 0x0ADD, 153),
                                   ('UeberschriftImageMouseMove', 0x08E0, 141),
                                   ('UeberschriftImageMouseDown', 0x0820, 192),
                                   ('MenuImageMouseDown', 0x09F7, 222),
                                   ('FormKeyDown', 0x39BF, 360)):
            with self.subTest(method=name):
                matches = [(section, address) for section in rebuilt.segments
                           for method, address in decompile.published_methods(section, 'TGeldmenuform')
                           if method == name]
                self.assertEqual(len(matches), 1)
                section, start = matches[0]
                reference = native.segments[14].at(offset, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(sum(i.size for i in instructions), size)
                calls = [i for i in instructions if i.mnemonic == 'lcall' and i.bytes[0] == 0x9A]
                excluded = {b for i in calls for b in range(i.address + 1, i.address + 5)}
                actual = section.at(start, size)
                for i in instructions:
                    if i.disp in (0x6F04, 0x54FC, 0x54FE) and i.disp_size == 2:
                        pos = i.address + i.disp_offset
                        excluded.update((pos, pos + 1))
                if offset in (0x09F7, 0x39BF):
                    from rebrew.formats import ne_loader
                    _, header = ne_loader.read_ne_header(rebuilt.data)
                    data = rebuilt.segments[header.autodata_segment - 1].data
                    if offset == 0x09F7:
                        tables = {0x3235: (9, bytes.fromhex('000102030405'))}
                    else:
                        tables = {0x3232: (0, bytes.fromhex('050001020304')),
                                  0x3238: (0, bytes.fromhex('010203040500'))}
                    seen = {}
                    for i in instructions:
                        if i.disp in tables and i.disp_size == 2:
                            pos = i.address + i.disp_offset
                            address = int.from_bytes(actual[pos:pos + 2], 'little')
                            if i.disp in seen:
                                self.assertEqual(address, seen[i.disp])
                            seen[i.disp] = address
                            bias, expected = tables[i.disp]
                            self.assertEqual(data[address + bias:address + bias + 6], expected)
                            excluded.update((pos, pos + 1))
                        if offset == 0x39BF and i.disp == 0x6532 and i.disp_size == 2:
                            excluded.update((i.address + i.disp_offset, i.address + i.disp_offset + 1))
                    self.assertEqual(set(seen), set(tables))
                self.assertEqual([(i, b) for i, b in enumerate(reference) if i not in excluded],
                                 [(i, b) for i, b in enumerate(actual) if i not in excluded])
                records = {r[3]: r for r in decompile.relocation_records(rebuilt)
                           if r[0] == section.index}
                for i in calls:
                    target = int.from_bytes(i.bytes[1:3], 'little')
                    if target in (0x22C6, 0x17E1, 0x177B, 0x179D):
                        row = records[start + i.address + 1]
                        extent = 19 if target == 0x22C6 else 34
                        expected = native.segments[29].at(target, extent)
                        built = rebuilt.segments[row[4] - 1].at(row[5], extent)
                        self.assertEqual(built, expected)
                if offset in (0x08E0, 0x0820):
                    from rebrew.formats import ne_loader
                    ne_offset, header = ne_loader.read_ne_header(rebuilt.data)
                    modules = ne_loader.parse_imports(rebuilt.data, ne_offset, header)
                    imported = records[start + (27 if offset == 0x08E0 else 109)]
                    self.assertEqual(imported[1:3], (3, 1))
                    self.assertEqual((modules[imported[4] - 1].module, imported[5]), ('USER', 17))
                if offset == 0x0820:
                    row = records[start + 45]
                    pressed = rebuilt.segments[row[4] - 1].at(row[5], 461)
                    expected = native.segments[14].at(0x1178, 461)
                    code = list(decompile.engine().disasm(expected, 0))
                    excluded = {b for i in code if i.mnemonic == 'lcall'
                                for b in range(i.address + 1, i.address + i.size)}
                    for i in code:
                        if i.disp == 0x54BC and i.disp_size == 2:
                            excluded.update((i.address + i.disp_offset, i.address + i.disp_offset + 1))
                    self.assertEqual([(i, b) for i, b in enumerate(expected) if i not in excluded],
                                     [(i, b) for i, b in enumerate(pressed) if i not in excluded])

    def test_finance_selection_preserves_native_painting(self) -> None:
        import decompile
        from rebrew.formats import ne_loader
        native, rebuilt = _image(), decompile.Image(REBUILT)
        methods = [(section, address) for section in rebuilt.segments
                   for method, address in decompile.published_methods(section, 'TGeldmenuform')
                   if method == 'FormKeyDown']
        self.assertEqual(len(methods), 1)
        section, start = methods[0]
        targets = decompile.internal_call_address_targets(rebuilt)
        mode_seg, mode_off = targets[section.index, start + 92]
        mode_code = list(decompile.engine().disasm(rebuilt.segments[mode_seg].at(mode_off, 35), mode_off))
        calls = [i for i in mode_code if i.mnemonic == 'lcall']
        self.assertEqual(len(calls), 2)
        seg, off = targets[mode_seg, calls[-1].address]
        actual = rebuilt.segments[seg].at(off, 366)
        expected = native.segments[14].at(0x1F79, 366)
        code = list(decompile.engine().disasm(expected, 0))
        excluded = {b for i in code if i.mnemonic == 'lcall' and i.bytes[0] == 0x9A
                    for b in range(i.address + 1, i.address + 5)}
        _, header = ne_loader.read_ne_header(rebuilt.data)
        data = rebuilt.segments[header.autodata_segment - 1].data
        lookup = [i for i in code if i.disp == 0x3244 and i.disp_size == 2]
        self.assertEqual(len(lookup), 1)
        pos = lookup[0].address + lookup[0].disp_offset
        address = int.from_bytes(actual[pos:pos + 2], 'little')
        self.assertEqual(data[address:address + 6], bytes(range(9, 15)))
        excluded.update((pos, pos + 1))
        self.assertEqual([(i, b) for i, b in enumerate(expected) if i not in excluded],
                         [(i, b) for i, b in enumerate(actual) if i not in excluded])

    def test_long_formatter_preserves_native_string_result(self) -> None:
        import decompile
        body = list(decompile.engine().disasm(_image().segments[6].at(0x11A0, 570), 0))
        self.assertEqual((body[0].mnemonic, body[0].op_str), ('enter', '0x406, 0'))
        self.assertEqual((body[-1].mnemonic, body[-1].op_str), ('retf', '4'))
        self.assertEqual(sum(i.op_str == 'di, ptr [bp + 0xa]' for i in body), 4)
        source = (ROOT / 'src/main/GFX.PAS').read_text()
        interface, implementation = source.split('\nimplementation\n', 1)
        signature = 'function Proc6_11A0(Value: LongInt): string;'
        self.assertIn(signature, interface)
        self.assertEqual(implementation.count(signature), 1)
        self.assertNotIn(signature + '\nbegin\nend;', implementation)

    def test_event_preview_reads_complete_logical_sets(self) -> None:
        import decompile
        from rebrew.formats import ne_loader
        native, rebuilt = _image(), decompile.Image(REBUILT)
        _, header = ne_loader.read_ne_header(rebuilt.data)
        data = rebuilt.segments[header.autodata_segment - 1].data
        # These set views cross adjacent generated DATAVAL chunks.
        for base, size, offset in ((0x134A, 64, 14), (0x138A, 142, 110)):
            backing = native.segments[34].at(base, size)
            self.assertEqual(data.count(backing), 1)
            start = data.index(backing)
            self.assertEqual(data[start + offset:start + offset + 32],
                             native.segments[34].at(base + offset, 32))

    def test_worker_events_read_complete_logical_tables(self) -> None:
        import decompile
        from rebrew.formats import ne_loader
        native, rebuilt = _image(), decompile.Image(REBUILT)
        _, header = ne_loader.read_ne_header(rebuilt.data)
        data = rebuilt.segments[header.autodata_segment - 1].data
        for base, size in ((0x3200, 1024), (0x3600, 512), (0xA4, 94)):
            backing = native.segments[34].at(base, size)
            self.assertEqual(data.count(backing), 1, hex(base))
        body = list(decompile.engine().disasm(native.segments[18].at(0x2CE5, 9498), 0))
        self.assertEqual((body[0].mnemonic, body[0].op_str), ('enter', '0xa, 0'))
        self.assertEqual((body[-1].mnemonic, body[-1].op_str), ('retf', '2'))
        source = (ROOT / 'src/main/EREIGN.PAS').read_text()
        self.assertIn('GridSize18 = 1 div Ord(SizeOf(TGrid18) = $F619);', source)
        self.assertIn('PGrid18(MAP.MapTile1)', source)

    def test_event_spawn_preserves_native_packed_coordinate(self) -> None:
        import decompile
        body = list(decompile.engine().disasm(_image().segments[18].at(0x1A25, 2358), 0))
        self.assertEqual((body[0].mnemonic, body[0].op_str), ('enter', '0x12, 0'))
        self.assertEqual([(i.mnemonic, i.op_str) for i in body[1:5]],
                         [('mov', 'ax, word ptr [bp + 6]'),
                          ('mov', 'dx, word ptr [bp + 8]'),
                          ('mov', 'word ptr [bp - 8], ax'),
                          ('mov', 'word ptr [bp - 6], dx')])
        self.assertEqual((body[-1].mnemonic, body[-1].op_str), ('retf', '4'))
        source = (ROOT / 'src/main/EREIGN.PAS').read_text()
        self.assertIn('procedure Proc18_1A25(Coord: LongInt);', source.split('\nimplementation\n', 1)[0])

    def test_event_site_check_preserves_native_near_abi(self) -> None:
        import decompile
        body = list(decompile.engine().disasm(_image().segments[18].at(0x2C1F, 198), 0))
        self.assertEqual((body[0].mnemonic, body[0].op_str), ('enter', '0xc, 0'))
        self.assertEqual((body[-1].mnemonic, body[-1].op_str), ('ret', '2'))
        self.assertEqual((body[-3].mnemonic, body[-3].op_str), ('mov', 'al, byte ptr [bp - 1]'))
        source = (ROOT / 'src/main/EREIGN.PAS').read_text()
        interface, implementation = source.split('\nimplementation\n', 1)
        self.assertNotIn('Proc18_2C1F', interface)
        signature = 'function Proc18_2C1F(N: Word): Boolean;'
        self.assertEqual(implementation.count(signature), 1)
        pos = implementation.index(signature)
        directive = implementation.rfind('{$F', 0, pos)
        self.assertEqual(implementation[directive:directive + 5], '{$F-}')

    def test_name_lookup_preserves_native_string_result(self) -> None:
        import decompile
        native = _image()
        body = list(decompile.engine().disasm(native.segments[6].at(0x0465, 92), 0))
        self.assertEqual((body[2].mnemonic, body[2].op_str), ('cmp', 'byte ptr [bp + 6], 2'))
        self.assertEqual((body[-1].mnemonic, body[-1].op_str), ('retf', '2'))
        self.assertEqual(sum(i.op_str == 'di, ptr [bp + 8]' for i in body), 2)
        source = (ROOT / 'src/main/GFX.PAS').read_text()
        self.assertIn('function Proc6_0465(N: Byte): String;', source.split('\nimplementation\n', 1)[0])
        self.assertNotIn('procedure Proc6_0465', source)

    def test_bitmap_handle_cache_preserves_native_far_return(self) -> None:
        import decompile
        native = _image()
        function = next(f for f in decompile.discover(native.segments[6], [])
                        if f.offset == 0x1418)
        tail = decompile.procedure_body(native.segments[6], function)[-1]
        self.assertEqual((tail.mnemonic, tail.op_str), ('retf', ''))
        interface = (ROOT / 'src/main/GFX.PAS').read_text().split('implementation', 1)[0]
        self.assertIn('procedure Proc6_1418;', interface)

    def test_calendar_constructor_matches_native_protocol(self) -> None:
        import decompile
        import gen_rebrew_functions
        from rebrew.metadata.functions import load_metadata
        native = _image()
        function = next(f for f in decompile.discover(native.segments[6], [])
                        if f.offset == 0xD)
        instructions = decompile.procedure_body(native.segments[6], function)
        self.assertEqual((instructions[1].mnemonic, instructions[1].op_str), ('mov', 'di, 8'))
        self.assertEqual((instructions[-1].mnemonic, instructions[-1].op_str), ('retf', '6'))
        symbol = 'TCell6G.Proc6_000D'
        self.assertEqual(load_metadata(ROOT)[('MAIN', 0x6000D)]['symbol'], symbol)
        generated = next(row for row in gen_rebrew_functions.rows() if row['va'] == 0x6000D)
        self.assertEqual(generated['identity']['name'], 'Proc6_000D')
        self.assertEqual(generated['identity']['symbol'], symbol)
        source = (ROOT / 'src/main/GFX.PAS').read_text()
        interface, implementation = source.split('\nimplementation\n', 1)
        self.assertNotIn('procedure Proc6_000D', interface)
        self.assertRegex(interface, r'TCell6G = object\s+Grid: PStrings15_6;')
        self.assertEqual(implementation.count('constructor ' + symbol + ';'), 1)

    def test_credit_mouse_dispatch_preserves_native_slots(self) -> None:
        import decompile
        native, rebuilt = _image(), _credit_image()
        for method, offset in (('BildMouseDown', 0x3EC4), ('BildMouseUp', 0x3F22)):
            with self.subTest(method=method):
                matches = [(section, address) for section in rebuilt.segments
                           for name, address in decompile.published_methods(section, 'TCreditform')
                           if name == method]
                self.assertEqual(len(matches), 1)
                section, start = matches[0]
                reference = native.segments[6].at(offset, 94)
                instructions = list(decompile.engine().disasm(reference, 0))
                direct = [ins for ins in instructions if ins.mnemonic == 'lcall'
                          and ins.bytes[0] == 0x9A]
                self.assertEqual(len(direct), 1)
                excluded = {byte for ins in direct
                            for byte in range(ins.address + 1, ins.address + 5)}
                actual = section.at(start, len(reference))
                self.assertEqual([(i, b) for i, b in enumerate(reference) if i not in excluded],
                                 [(i, b) for i, b in enumerate(actual) if i not in excluded])
                records = {row[3]: row for row in decompile.relocation_records(rebuilt)
                           if row[0] == section.index}
                call = records[start + direct[0].address + 1]
                self.assertEqual(call[1:3], (3, 0))
                self.assertEqual(rebuilt.segments[call[4] - 1].at(call[5], 19),
                                 native.segments[29].at(0x22C6, 19))

    def test_grouped_formatter_matches_bound_string_protocol(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native = _image()
        metadata = load_metadata(ROOT)
        source = (ROOT / 'src/main/GFX.PAS').read_text().split('implementation', 1)[1]
        functions = {f.offset: f for f in decompile.discover(native.segments[6], [])}
        for offset, return_kind, result_slot in ((0x108B, 'ret', '8'), (0xFDD, 'retf', '0xa')):
            with self.subTest(offset=hex(offset)):
                body = decompile.procedure_body(native.segments[6], functions[offset])
                self.assertEqual((body[-1].mnemonic, body[-1].op_str), (return_kind, '4'))
                self.assertTrue(any(i.mnemonic == 'les' and i.op_str == f'di, ptr [bp + {result_slot}]'
                                    for i in body))
                symbol = metadata[('MAIN', 0x60000 + offset)]['symbol']
                definitions = re.findall(r'(?m)^(procedure|function) (Proc6_0*' + f'{offset:X}' + r')\b', source)
                self.assertEqual(definitions, [('function', symbol)])
                header = re.search(r'(?mi)^function ' + re.escape(symbol)
                                   + r'\(([^)]*)\):\s*String;', source)
                self.assertIsNotNone(header)
                self.assertRegex(header[1], r'(?i)^\w+:\s*String$')

    def test_screen_setup_wrapper_preserves_native_near_return(self) -> None:
        import decompile
        from rebrew.metadata.functions import load_metadata
        native = _image()
        functions = {f.offset: f for f in decompile.discover(native.segments[6], [])}
        metadata = load_metadata(ROOT)
        source = (ROOT / 'src/main/GFX.PAS').read_text()
        interface, implementation = source.split('\nimplementation\n', 1)
        for offset in (0x108B, 0x1AE9, 0x2972, 0x2BDC, 0x2C5F, 0x2CEB, 0x2D80, 0x2E48, 0x2E89, 0x307A, 0x36E5):
            with self.subTest(offset=hex(offset)):
                tail = decompile.procedure_body(native.segments[6], functions[offset])[-1]
                self.assertEqual((tail.mnemonic, tail.op_str), ('ret', {0x108B: '4', 0x1AE9: '0xe'}.get(offset, '')))
                symbol = metadata[('MAIN', 0x60000 + offset)]['symbol']
                declaration = r'(?mi)^(?:procedure|function) ' + re.escape(symbol) + r'\b'
                self.assertNotRegex(interface, declaration)
                definition = re.search(declaration, implementation)
                self.assertIsNotNone(definition)
                directive = implementation.rfind('{$F', 0, definition.start())
                self.assertEqual(implementation[directive:directive + 5], '{$F-}')

    def test_dateimenue_edit_key_preserves_non_operand_bytes(self) -> None:
        import decompile
        native, rebuilt = (_image(), decompile.Image(REBUILT))
        reference = native.segments[8].at(0x0CD3, 60)
        matches = [(section, offset) for section in rebuilt.segments
                   for method, offset in decompile.published_methods(section, 'TDateimenue')
                   if method == 'EditierfensterKeyDown']
        self.assertEqual(len(matches), 1)
        section, offset = matches[0]
        instructions = list(decompile.engine().disasm(reference, 0))
        self.assertEqual(sum(ins.size for ins in instructions), 60)
        excluded = {byte for ins in instructions if ins.mnemonic == 'lcall'
                    for byte in range(ins.address + 1, ins.address + ins.size)}
        for ins in instructions:
            if ins.disp == 0x6608:
                self.assertEqual(ins.disp_size, 2)
                excluded.update(range(ins.address + ins.disp_offset,
                                      ins.address + ins.disp_offset + 2))
        self.assertEqual(len(excluded), 12)
        actual = section.at(offset, 60)
        self.assertEqual([(i, b) for i, b in enumerate(reference) if i not in excluded],
                         [(i, b) for i, b in enumerate(actual) if i not in excluded])

    @unittest.skipUnless(ORIGINAL.is_file() and REBUILT.is_file(), 'native and rebuilt binaries required')
    def test_build_menu_keyboard_binds_its_native_receiver_helper(self) -> None:
        import decompile
        from rebrew.formats import ne_loader
        native, rebuilt = (_image(), decompile.Image(REBUILT))
        matches = [(section, offset) for section in rebuilt.segments for name, offset in decompile.published_methods(section, 'TBaumenue') if name == 'FormKeyDown']
        self.assertEqual(len(matches), 1)
        section, start = matches[0]
        _, native_header = ne_loader.read_ne_header(native.data)
        _, built_header = ne_loader.read_ne_header(rebuilt.data)
        original_data = native.segments[native_header.autodata_segment - 1]
        rebuilt_data = rebuilt.segments[built_header.autodata_segment - 1]
        helper = None
        for offset, size in ((12944, 192), (11377, 46)):
            reference = native.segments[3].at(offset, size)
            instructions = list(decompile.engine().disasm(reference, 0))
            self.assertEqual(sum((ins.size for ins in instructions)), size)
            addresses = {byte for ins in instructions if ins.mnemonic == 'lcall' for byte in range(ins.address + 1, ins.address + 5)}
            for ins in instructions:
                if ins.disp in (5317, 5329):
                    self.assertEqual(ins.disp_size, 2)
                    addresses.update(range(ins.address + ins.disp_offset, ins.address + ins.disp_offset + 2))
            if offset == 11377:
                self.assertIsNotNone(helper)
                section, start = (rebuilt.segments[helper[0]], helper[1])
            actual = section.at(start, size)
            self.assertEqual([(byte, value) for byte, value in enumerate(reference) if byte not in addresses], [(byte, value) for byte, value in enumerate(actual) if byte not in addresses])
            records = {row[3]: row for row in decompile.relocation_records(rebuilt) if row[0] == section.index}
            for ins in instructions:
                if offset == 12944 and ins.mnemonic == 'lcall' and (ins.operands[1].imm == 11377):
                    record = records[start + ins.address + 1]
                    self.assertEqual(record[1:3], (3, 0))
                    destination = (record[4] - 1, record[5])
                    if helper is None:
                        helper = destination
                    self.assertEqual(destination, helper)
                if ins.disp in (5317, 5329):
                    operand = ins.address + ins.disp_offset
                    address = int.from_bytes(actual[operand:operand + 2], 'little')
                    self.assertEqual(address - ins.disp, 206)
                    self.assertEqual(original_data.at(ins.disp, 12), rebuilt_data.at(address, 12))

    @unittest.skipUnless(ORIGINAL.is_file() and REBUILT.is_file(), 'native and rebuilt binaries required')
    def test_key_and_hide_handlers_preserve_argument_bytes(self) -> None:
        import decompile
        native, rebuilt = (_image(), decompile.Image(REBUILT))
        for owner, name, segment, size in (('TKompassform', 'FormKeyDown', 7, 33), ('TFernseher', 'FormHide', 9, 35)):
            with self.subTest(method=f'{owner}.{name}'):
                start = dict(decompile.published_methods(native.segments[segment], owner))[name]
                reference = native.segments[segment].at(start, size)
                matches = [(section, offset) for section in rebuilt.segments for method, offset in decompile.published_methods(section, owner) if method == name]
                self.assertEqual(len(matches), 1)
                section, offset = matches[0]
                actual = section.at(offset, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(sum((ins.size for ins in instructions)), size)
                addresses = {byte for ins in instructions if ins.mnemonic in ('call', 'lcall') for byte in range(ins.address + 1, ins.address + ins.size)}
                self.assertEqual([(byte, value) for byte, value in enumerate(reference) if byte not in addresses], [(byte, value) for byte, value in enumerate(actual) if byte not in addresses])

    @unittest.skipUnless(ORIGINAL.is_file() and REBUILT.is_file(), 'native and rebuilt binaries required')
    def test_native_instance_sizes_and_published_field_offsets(self) -> None:
        import decompile

        def layout(image, name):
            marker = bytes([len(name)]) + name.encode('latin1')
            candidates = [(segment, match.start()) for segment in image.segments for match in re.finditer(re.escape(marker), segment.data) if match.start() >= 148 and struct.unpack_from('<H', segment.data, match.start() - 148)[0] == match.start()]
            self.assertEqual(len(candidates), 1, name)
            segment, at = candidates[0]
            size = struct.unpack_from('<H', segment.data, at - 146)[0]
            table = struct.unpack_from('<H', segment.data, at - 154)[0]
            count = struct.unpack_from('<H', segment.data, table)[0]
            self.assertLess(count, 200)
            fields = {}
            pos = table + 4
            for _ in range(count):
                offset = struct.unpack_from('<H', segment.data, pos)[0]
                length = segment.data[pos + 4]
                field = segment.data[pos + 5:pos + 5 + length].decode('latin1')
                self.assertTrue(field.isidentifier())
                self.assertNotIn(field, fields)
                self.assertLessEqual(offset + 4, size)
                fields[field] = offset
                pos += 5 + length
            return (size, fields)
        native, rebuilt = (_image(), decompile.Image(REBUILT))
        credit = _credit_image()
        for classes in decompile.form_classes_by_segment(native).values():
            for name in classes:
                with self.subTest(form=name):
                    self.assertEqual(layout(native, name), layout(credit if name == "TCreditform" else rebuilt, name))

    @unittest.skipUnless(REBUILT.is_file(), 'rebuilt binary missing')
    def test_volume_and_activation_keep_native_code_and_imports(self) -> None:
        import decompile
        from rebrew.formats import ne_loader
        native, rebuilt = (_image(), decompile.Image(REBUILT))
        ne_offset, header = ne_loader.read_ne_header(rebuilt.data)
        modules = ne_loader.parse_imports(rebuilt.data, ne_offset, header)
        data = rebuilt.segments[header.autodata_segment - 1]
        for offset, size, gate, expected in ((9299, 105, 6, ('MMSYSTEM', 416)), (9551, 40, 5, ('WAVEMIX', 4))):
            with self.subTest(offset=hex(offset)):
                reference = native.segments[20].at(offset, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(sum((ins.size for ins in instructions)), size)
                calls = [ins for ins in instructions if ins.mnemonic == 'lcall']
                addresses = {gate, gate + 1} | {byte for ins in calls for byte in range(ins.address + 1, ins.address + 5)}
                pattern = b''.join((b'.' if byte in addresses else re.escape(bytes([value])) for byte, value in enumerate(reference)))
                matches = [(section, match.start()) for section in rebuilt.segments for match in re.finditer(pattern, section.data, re.DOTALL)]
                self.assertEqual(len(matches), 1)
                section, start = matches[0]
                actual = section.at(start, size)
                flag = int.from_bytes(actual[gate:gate + 2], 'little')
                self.assertEqual(data.at(flag - 2, 6), bytes.fromhex('010000010028'))
                records = {row[3]: row for row in decompile.relocation_records(rebuilt) if row[0] == section.index}
                imported = records[start + calls[-1].address + 1]
                self.assertEqual(imported[1:3], (3, 1))
                self.assertEqual((modules[imported[4] - 1].module, imported[5]), expected)
                if offset == 9299:
                    multiplies = [records[start + ins.address + 1] for ins in calls[:-1]]
                    self.assertEqual(len({(row[4], row[5]) for row in multiplies}), 1)
                    self.assertTrue(all((row[1:3] == (3, 0) for row in multiplies)))
                    target = multiplies[0]
                    original_mul = native.segments[33].at(5284, 61)
                    built_mul = rebuilt.segments[target[4] - 1].at(target[5], 61)
                    self.assertEqual(original_mul[:2] + original_mul[4:], built_mul[:2] + built_mul[4:])

    @unittest.skipUnless(REBUILT.is_file(), 'rebuilt binary missing')
    def test_rebuilt_flag_refresh_preserves_non_call_bytes(self) -> None:
        import decompile
        rebuilt = decompile.Image(REBUILT)
        for offset, size in ((10974, 23), (10997, 70)):
            with self.subTest(offset=hex(offset)):
                native = _image().segments[2].at(offset, size)
                instructions = list(decompile.engine().disasm(native, 0))
                self.assertEqual(sum((ins.size for ins in instructions)), size)
                call_operands = {byte for ins in instructions if ins.mnemonic == 'lcall' for byte in range(ins.address + 1, ins.address + 5)}
                pattern = b''.join((b'.' if byte in call_operands else re.escape(bytes([value])) for byte, value in enumerate(native)))
                matches = [(segment.index, match.start()) for segment in rebuilt.segments for match in re.finditer(pattern, segment.data, re.DOTALL)]
                self.assertEqual(len(matches), 1, matches)

    def test_background_input_timer_transitions(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        targets = decompile.internal_call_address_targets(rebuilt)
        setter_targets = set()
        for method, offset in (("FormKeyDown", 0x3938), ("FilmPanelClick", 0x39B7)):
            with self.subTest(method=method):
                methods = [(section, at) for section in rebuilt.segments
                           for name, at in decompile.published_methods(section, "THintergrund")
                           if name == method]
                self.assertEqual(len(methods), 1)
                section, at = methods[0]
                reference = native.segments[0].at(offset, 127)
                body = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(sum(ins.size for ins in body), 127)
                calls = [ins for ins in body if ins.mnemonic == "lcall"]
                operands = {byte for ins in calls for byte in range(ins.address + 1, ins.address + 5)}
                actual = section.at(at, 127)
                self.assertEqual(bytes(v for i, v in enumerate(reference) if i not in operands),
                                 bytes(v for i, v in enumerate(actual) if i not in operands))
                for call in calls:
                    target = targets.get((section.index, at + call.address))
                    self.assertIsNotNone(target)
                    setter_targets.add(target)
                    original_setter = native.segments[27].at(0x125E, 33)
                    actual_setter = rebuilt.segments[target[0]].at(target[1], 33)
                    self.assertEqual(original_setter[:25] + original_setter[29:],
                                     actual_setter[:25] + actual_setter[29:])
        self.assertEqual(len(setter_targets), 1)
