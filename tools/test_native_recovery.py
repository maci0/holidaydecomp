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

def _rebuilt_data():
    import decompile
    from rebrew.formats import ne_loader
    image = decompile.Image(REBUILT)
    _, header = ne_loader.read_ne_header(image.data)
    return image.segments[header.autodata_segment - 1].data

@unittest.skipUnless(ORIGINAL.is_file() and REBUILT.is_file(), 'local original and rebuilt images required')
class NativeRecoveryTest(unittest.TestCase):

    def test_compass_drag_preserves_signed_bounds_and_setters(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        matches = [(section, offset) for section in rebuilt.segments
                   for name, offset in decompile.published_methods(section, 'TKompassform')
                   if name == 'BildMouseMove']
        self.assertEqual(len(matches), 1)
        section, start = matches[0]
        reference = native.segments[7].at(0x346F, 141)
        actual = section.at(start, 141)
        addresses = set()
        for ins in decompile.engine().disasm(reference, 0):
            if ins.mnemonic == 'lcall':
                addresses.update(range(ins.address + 1, ins.address + ins.size))
            if ins.disp in (0x54FC, 0x54FE):
                addresses.update(range(ins.address + ins.disp_offset,
                                       ins.address + ins.disp_offset + ins.disp_size))
        self.assertEqual(bytes(v for at, v in enumerate(reference) if at not in addresses),
                         bytes(v for at, v in enumerate(actual) if at not in addresses))
        calls = [ins for ins in decompile.engine().disasm(actual, start) if ins.mnemonic == 'lcall']
        targets = decompile.internal_call_address_targets(rebuilt)
        for index, segment, offset, size in (
            (1, 6, 0x0F19, 58), (2, 6, 0x0F53, 58), (3, 29, 0x177B, 34),
            (4, 6, 0x0F19, 58), (5, 6, 0x0F53, 58), (6, 29, 0x179D, 34),
        ):
            target_segment, target_offset = targets[section.index, calls[index].address]
            left = native.segments[segment].at(offset, size)
            right = rebuilt.segments[target_segment].at(target_offset, size)
            operands = {at for ins in decompile.engine().disasm(left, 0)
                        if ins.mnemonic in ('call', 'lcall')
                        for at in range(ins.address + 1, ins.address + ins.size)}
            self.assertEqual(bytes(v for at, v in enumerate(left) if at not in operands),
                             bytes(v for at, v in enumerate(right) if at not in operands))

    def test_mouse_callbacks_preserve_near_vmt_dispatch(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        for form, method, offset, size, providers in (
            ('TKompassform', 'BildMouseUp', 0x34FC, 91, ((0x22C6, 19), (0x17E1, 34))),
            ('TKompassform', 'BildMouseDown', 0x3329, 326,
             ((None, None),) * 4 + ((0x22C6, 19), (None, None), (0x17E1, 34))),
            ('TLadenForm', 'BildMouseUp', 0x3EF5, 166, ((0x22C6, 19),)),
            ('TLadenForm', 'BildMouseDown', 0x3E24, 209, ((0x22C6, 19),)),
        ):
            matches = [(section, entry) for section in rebuilt.segments
                       for name, entry in decompile.published_methods(section, form)
                       if name == method]
            self.assertEqual(len(matches), 1, form)
            section, start = matches[0]
            reference = native.segments[7].at(offset, size)
            actual = section.at(start, size)
            instructions = list(decompile.engine().disasm(reference, 0))
            direct = [ins for ins in instructions if ins.bytes[0] == 0x9A]
            self.assertEqual(len(direct), len(providers))
            addresses = {at for ins in direct for at in range(ins.address + 1, ins.address + ins.size)}
            self.assertEqual(bytes(v for at, v in enumerate(reference) if at not in addresses),
                             bytes(v for at, v in enumerate(actual) if at not in addresses))
            # Keep the indirect call's DS addressing, VMT word load and slot bytes unmasked.
            targets = decompile.internal_call_address_targets(rebuilt)
            if form == 'TKompassform' and method == 'BildMouseDown':
                button_targets = {targets[section.index, start + call.address] for call in direct[:4]}
                self.assertEqual(len(button_targets), 1)
            for call, (offset, size) in zip(direct, providers):
                if offset is None:
                    continue
                segment, entry = targets[section.index, start + call.address]
                left = native.segments[29].at(offset, size)
                right = rebuilt.segments[segment].at(entry, size)
                operands = {at for ins in decompile.engine().disasm(left, 0)
                            if ins.bytes[0] == 0x9A
                            for at in range(ins.address + 1, ins.address + ins.size)}
                self.assertEqual(bytes(v for at, v in enumerate(left) if at not in operands),
                                 bytes(v for at, v in enumerate(right) if at not in operands))


    def test_infobox_mouse_callbacks_preserve_native_bodies_and_refresh(self) -> None:
        import decompile
        native, rebuilt = _image(), decompile.Image(REBUILT)
        for method, expected_start, size, renderer_offset, renderer_size, table_uses in (
            ('InfoimageMouseDown', 0x2742, 114, 0x0A44, 186, 2),
            ('InfoimageMouseUp', 0x27B4, 151, 0x098D, 183, 3),
        ):
            with self.subTest(method=method):
                original_start = dict(decompile.published_methods(native.segments[7], 'TInfobox2'))[method]
                self.assertEqual(original_start, expected_start)
                matches = [(section, offset) for section in rebuilt.segments
                           for name, offset in decompile.published_methods(section, 'TInfobox2')
                           if name == method]
                self.assertEqual(len(matches), 1)
                section, start = matches[0]
                reference = native.segments[7].at(original_start, size)
                actual = section.at(start, size)
                instructions = list(decompile.engine().disasm(reference, 0))
                self.assertEqual(sum(ins.size for ins in instructions), size)
                addresses = {byte for ins in instructions if ins.mnemonic in ('call', 'lcall')
                             for byte in range(ins.address + 1, ins.address + ins.size)}
                table_addresses = []
                for ins in instructions:
                    if ins.disp == 0x65EC:
                        self.assertEqual(ins.disp_size, 2)
                        operand = ins.address + ins.disp_offset
                        addresses.update(range(operand, operand + 2))
                        table_addresses.append(actual[operand:operand + 2])
                self.assertEqual(len(table_addresses), table_uses)
                self.assertEqual(len(set(table_addresses)), 1)
                self.assertEqual(bytes(value for byte, value in enumerate(reference) if byte not in addresses),
                                 bytes(value for byte, value in enumerate(actual) if byte not in addresses))
                calls = [ins for ins in instructions if ins.mnemonic == 'lcall']
                targets = decompile.internal_call_address_targets(rebuilt)
                drawing = targets[section.index, start + calls[0].address]
                drawing_reference = native.segments[7].at(renderer_offset, renderer_size)
                drawing_actual = rebuilt.segments[drawing[0]].at(drawing[1], renderer_size)
                drawing_addresses = set()
                for ins in decompile.engine().disasm(drawing_reference, 0):
                    if ins.mnemonic == 'lcall':
                        drawing_addresses.update(range(ins.address + 1, ins.address + ins.size))
                    if ins.disp == 0x65EC:
                        operand = ins.address + ins.disp_offset
                        drawing_addresses.update(range(operand, operand + 2))
                        self.assertEqual(drawing_actual[operand:operand + 2], table_addresses[0])
                self.assertEqual(bytes(value for byte, value in enumerate(drawing_reference) if byte not in drawing_addresses),
                                 bytes(value for byte, value in enumerate(drawing_actual) if byte not in drawing_addresses))
                refresh = calls[1]
                destination = targets[section.index, start + refresh.address]
                self.assertEqual(rebuilt.segments[destination[0]].at(destination[1], 19),
                                 native.segments[29].at(0x22C6, 19))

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

    def test_track_selection_keeps_deselection_media_order_and_name_extent(self) -> None:
        import gen_tree
        body = next(b for d, b, _ in gen_tree._RECOVERED_FREE_BODIES[12] if d.startswith('procedure Proc12_02B7('))
        choices = re.findall(r'if N <> ([1-7]) then SEG24.Proc24_06FE\(Canvas, @Radios\[([0-6])\]\);', body)
        self.assertEqual(choices, [(str(i), str(i - 1)) for i in range(1, 8)])
        self.assertIn('TTrackName12 = string[12];', body)
        self.assertIn('TTrackNames12 = array[0..6] of TTrackName12;', body)
        self.assertIn('TrackData: TTrackData12 absolute DataVal.Data3000;', body)
        self.assertTrue(body.endswith('  else\n    Flag := 0;\nend;'))
        operations = ['Music^.Player.Stop;', 'Music^.Player.Rewind;', 'Music^.Player.Close;',
                      'Tracks.Selected := N - 1;', 'Music^.Player.FileName :=',
                      'Music^.Player.Open;', 'Music^.Player.Play;']
        self.assertEqual([body.index(x) for x in operations], sorted(body.index(x) for x in operations))
        original = _image().data_segment().data
        table = original[0x31D6:0x3231]
        self.assertEqual(len(table), 7 * 13)
        self.assertTrue(all(table[i * 13] <= 12 for i in range(7)))
        self.assertEqual(_rebuilt_data().count(original[0x3000:0x3231]), 1)
        self.assertTrue(all(len(line) <= 126 for line in body.splitlines()))

    def test_house_map_writer_keeps_header_extents_and_file_order(self) -> None:
        import gen_tree
        body = next(b for d, b, _ in gen_tree._RECOVERED_FREE_BODIES[9] if d.startswith('procedure Proc9_2D72('))
        self.assertIn('TMapHeader9 = packed array[0..$FF] of Byte;', body)
        self.assertIn('Headers: TMapHeaders9 absolute DataVal.Data2E00;', body)
        self.assertEqual(0x2E00 + 0x1D6, 0x2FD6)
        self.assertEqual(0x2FD6 + 256, 0x30D6)
        operations = ['Assign(F, FileName);', 'Rewrite(F, 1);',
                      'BlockWrite(F, Headers.BeforeMap, SizeOf(TMapHeader9));',
                      'THINTERG.Proc0_0243(F);',
                      'BlockWrite(F, Headers.AfterMap, SizeOf(TMapHeader9));', 'Close(F);']
        self.assertEqual([body.index(x) for x in operations], sorted(body.index(x) for x in operations))
        self.assertIn('{$I-}', body)
        original = _image().data_segment().data
        built = _rebuilt_data()
        span = original[0x2E00:0x31D6]
        self.assertEqual(built.count(span), 1, 'complete header span must survive DATAVAL chunk seams')

    def test_options_setup_preserves_native_draw_order_and_state_widths(self) -> None:
        import decompile
        import gen_tree
        body = next(b for d, b, _ in gen_tree._RECOVERED_FREE_BODIES[12] if d.startswith('procedure Proc12_0789('))
        native = list(decompile.engine().disasm(_image().segments[12].at(0x789, 1776), 0x789))
        expected = []
        for i, ins in enumerate(native):
            if ins.mnemonic == 'lcall' and ins.op_str == '[di + 0xc]':
                add = native[i - 4]
                self.assertEqual(add.mnemonic, 'add')
                expected.append(int(add.op_str.split(', ')[1], 0))
        actual = [int(x, 16) for x in re.findall(r'PDispatch\(@A0.F([0-9A-F]+)\)\^\.Slot2\(A0.F17C\);', body)]
        self.assertEqual(len(expected), 45)
        self.assertEqual(actual, expected)
        self.assertIn('State: TState12 absolute A0;', body)
        for i in range(7):
            self.assertIn(f'State.B{0xFEF + i * 0x118:04X} := Tracks.Selected = {i};', body)
        self.assertIn('State.L225E := 100 - Speed;', body)
        self.assertIn('State.L180A := State.L1802;', body)
        self.assertLess(body.index('Proc12_14F1(A0);'), body.index('State.B072F :='))
        self.assertTrue(body.endswith('  TForm(@A0).Show;\nend;'))

    def test_house_queue_insert_keeps_shift_fields_and_category_gates(self) -> None:
        import gen_tree
        body = next(b for d, b, _ in gen_tree._RECOVERED_FREE_BODIES[9] if d.startswith('procedure Proc9_0A54('))
        self.assertIn('(Queue^[I].Stamp = -1) or (I = 25)', body)
        self.assertIn('for J := 0 to 24 do', body)
        self.assertIn('Move(Queue^[J + 1].Text, Queue^[J].Text, $FF);', body)
        for field in ('Stamp', 'N0', 'N1', 'V0', 'V1', 'Code', 'Kind', 'CoordA', 'CoordB'):
            self.assertIn(f'Queue^[J].{field} := Queue^[J + 1].{field};', body)
        self.assertIn('Integer(A0 * 3) + LongInt(Random(3))', body)
        self.assertTrue(all(len(line) <= 126 for line in body.splitlines()))
        self.assertIn('Getter: TGetter9 absolute J;', body)
        self.assertIn('GetterAddress := @GFX.Proc6_0148;', body)
        self.assertEqual(body.count('if Flag then'), 4)
        self.assertEqual(body.count(".Sound <> 'kein'"), 5)
        self.assertEqual(body.count('TV.MediaPlayer2.Open;'), 5)
        self.assertEqual(body.count('Ticks := WinProcs.GetTickCount;'), 5)
        self.assertEqual(628 + 3 * 145 + 1, 1064)
        self.assertIn('Categories: TCategories9 absolute DataVal.Data1800_0184;', body)
        self.assertIn('case Categories.Kind[A0] of', body)
        self.assertNotIn('DataVal.G199E', body)
        original = _image().data_segment().data
        table = original[0x199E:0x1A52]
        self.assertEqual(len(table), 90 * 2)
        self.assertNotEqual(table, original[0x18D0:0x1984])
        self.assertEqual(0x1984 + 26, 0x199E)
        self.assertEqual(_rebuilt_data().count(original[0x1984:0x1A52]), 1)


    def test_house_media_timer_preserves_deadlines_and_video_sound_fields(self) -> None:
        import gen_tree
        body = next(b for d, b, _ in gen_tree._RECOVERED_FREE_BODIES[9] if d == 'procedure Proc9_1B3E;')
        self.assertIn('Image, Video, Sound: string[12]', body)
        self.assertIn('WinProcs.GetTickCount - Ticks >= 3000', body)
        self.assertIn('WinProcs.GetTickCount - Ticks >= 6000', body)
        self.assertEqual(body.count(".Video <> 'kein'"), 2)
        self.assertEqual(body.count(".Sound <> 'kein'"), 1)
        self.assertEqual(body.count('WinProcs.BitBlt('), 9)
        self.assertEqual(body.count('Proc9_01BD(Names^[Queue^[MAP.W6638].Kind].Video);'), 2)
        self.assertEqual(body.count('(Words.Value <> 2) and (Words.Value <> 3) and (MAP.B662C = 1)'), 2)
        self.assertEqual(body.count('(TV.MediaPlayer1.Position = TV.MediaPlayer1.Length) and (MAP.B662C = 1)'), 2)

    def test_house_video_start_restores_timer_and_enabled_state(self) -> None:
        import gen_tree
        body = next(b for d, b, _ in gen_tree._RECOVERED_FREE_BODIES[9] if d.startswith('procedure Proc9_01BD('))
        self.assertIn('if TV.Visible then', body)
        self.assertLess(body.index('SavedTimer := Main.AnimationsTimer.Enabled;'), body.index('Main.AnimationsTimer.Enabled := False;'))
        self.assertLess(body.index('Main.SetFocus;'), body.index('Main.Enabled := SavedEnabled;'))
        self.assertEqual(body.count('App.ProcessMessages;'), 2)
        self.assertIn('PPath9(@MAP.Pad4F9C[$8E])^ + FileName', body)
        self.assertLess(body.index('TV.MediaPlayer1.Open;'), body.index('TV.MediaPlayer1.Play;'))
        self.assertTrue(body.endswith('    Main.AnimationsTimer.Enabled := SavedTimer;\n  end;\nend;'))

    def test_house_queue_open_preserves_footprint_and_window_gate(self) -> None:
        import gen_tree
        body = next(b for d, b, _ in gen_tree._RECOVERED_FREE_BODIES[9] if d.startswith('procedure Proc9_12E9('))
        self.assertIn('if MAP.B667C = 0 then', body)
        self.assertIn('GFX.Proc6_154C(Integer(Queue^[Index].AY), Integer(Queue^[Index].AX), Base);', body)
        self.assertIn('GFX.PSel6(MAP.Sel10Board)^[Kind].W6 - 1', body)
        self.assertIn('PIntegerTile9(@GFX.PSel6(MAP.Sel10Board)^[Kind].B8)^ - 1', body)
        self.assertIn('ANIM.Proc17_0324(Pos.Y, Pos.X, $46);', body)
        self.assertLess(body.index('TV.Show;'), body.index('Ticks := WinProcs.GetTickCount;'))
        self.assertTrue(body.endswith('  else\n    DATEN.Proc2_2ADE(3);\nend;'))

    def test_house_button_release_keeps_signed_bounds_and_post_close_recheck(self) -> None:
        import gen_tree
        body = next(b for d, b, _ in gen_tree._RECOVERED_FREE_BODIES[9] if d.startswith('procedure Proc9_1794('))
        self.assertEqual(re.findall(r'if Proc9_1599\(X, Y, ([0-9]+)\)', body), ['2', '3', '1', '4'])
        self.assertEqual(body.count('(MAP.B6663 = 0)'), 4)
        self.assertEqual(body.count('SOUND.Proc20_30B6($A);'), 5)
        self.assertIn('Integer(MAP.W6638) > 0', body)
        self.assertIn('Integer(MAP.W6638) < Integer(MAP.W6664)', body)
        self.assertIn('Queue^[MAP.W6638].BX, Queue^[MAP.W6638].BY', body)
        self.assertIn('Queue^[MAP.W6638].AX, Queue^[MAP.W6638].AY', body)
        self.assertIn('MAP.B6663 := 1;\n  if MAP.B6662 = 1 then\n    Proc9_077A;\n  if MAP.B6662 = 0 then', body)

    def test_house_button_press_keeps_independent_regions_and_sprite_columns(self) -> None:
        import gen_tree
        body = next(b for d, b, _ in gen_tree._RECOVERED_FREE_BODIES[9] if d.startswith('procedure Proc9_15E6('))
        self.assertEqual(re.findall(r'if Proc9_1599\(X, Y, ([0-9]+)\)', body), ['2', '3', '1', '4'])
        self.assertEqual(body.count('(MAP.B6663 = 1)'), 4)
        self.assertEqual(body.count('WinProcs.BitBlt('), 3)
        self.assertEqual(body.count('SOUND.Proc20_30B6(8);'), 4)
        for column in ('$24', '$48', '$6C'):
            self.assertIn(f'MarkerHandle, {column}, 0, $00CC0020', body)
        self.assertNotIn('else if', body)
        self.assertTrue(body.endswith('  MAP.B6663 := 0;\nend;'))

    def test_house_title_release_keeps_close_gate_and_latch(self) -> None:
        import gen_tree
        body = next(b for d, b, _ in gen_tree._RECOVERED_FREE_BODIES[9] if d.startswith('procedure Proc9_1A4B('))
        self.assertIn('Proc9_1599(X, Y, 5) and (MAP.B6663 = 0) and (Region = 5)', body)
        self.assertIn('if Region = 6 then\n    TV.ClientHeight := $14F;', body)
        self.assertIn('Bounds.Right - Bounds.Left,', body)
        self.assertIn('TLabelText9 = string[30];', body)
        self.assertIn('PLabelText9(MAP.G6634)^', body)
        self.assertIn('if MAP.B6662 = 0 then\n    Proc9_087F(MAP.W6638);', body)
        self.assertTrue(body.endswith('  MAP.B6663 := 1;\nend;'))

    def test_house_queue_renderer_keeps_bitmap_lifetime_and_text_calls(self) -> None:
        import gen_tree
        body = next(b for d, b, _ in gen_tree._RECOVERED_FREE_BODIES[9] if d.startswith('procedure Proc9_087F('))
        self.assertIn('Photo := Graphics.TBitmap.Create;', body)
        self.assertLess(body.index('Photo.LoadFromFile('), body.index('Photo.Free;'))
        self.assertLess(body.index('Photo.Free;'), body.index('if MAP.B662E = 1 then'))
        self.assertIn('array[0..89] of TMediaName9;', body)
        self.assertIn('Image, Video, Sound: string[12];', body)
        self.assertEqual(body.count('WinProcs.BitBlt('), 3)
        self.assertEqual(body.count('GFX.Proc6_23D3('), 2)
        self.assertIn('Queue^[Index].Text);', body)
        self.assertIn('Proc9_03C5(Index));', body)
        self.assertIn('$36, $48, $7D, $7D', body)
        self.assertIn('TV.tvimage.Refresh;', body)

    def test_house_template_uses_verified_value_formatter_and_marker_consumption(self) -> None:
        import decompile
        import gen_tree
        image = _image()
        code = image.segments[9].data
        targets = {}
        for segment, atype, rtype, head, target, _ in decompile.relocation_records(image):
            if segment != 9 or atype != 2 or rtype & 7:
                continue
            sites = decompile.chained_head_call_sites(code, head)
            if head >= 3 and code[head - 3] == 0x9a:
                sites = [head - 3] + sites
            for site in sites:
                if site in (0x5ae, 0x5fa):
                    targets[site] = (target - 1, int.from_bytes(code[site + 1:site + 3], 'little'))
        self.assertEqual(targets, {0x5ae: (6, 0x11a0), 0x5fa: (6, 0x11a0)})
        body = next(b for d, b, _ in gen_tree._RECOVERED_FREE_BODIES[9] if d.startswith('function Proc9_03C5('))
        self.assertIn('ValueTextAddress := @GFX.Proc6_11A0;', body)
        self.assertIn('ValueText: TValueText9 absolute Unused;', body)
        self.assertNotIn('IntToStr(', body)
        self.assertEqual(body.count('Inc(I);'), 8)
        self.assertEqual(body.count("S := S + ' ';"), 3)
        self.assertIn('until Texts[Queue^[Index].Code mod 3]^[Queue^[Index].Code div 3, I] =', body)
        self.assertIn('array[0..8] of string;', body)
        self.assertIn('array[0..89, 0..255] of Char;', body)
        self.assertIn('Proc9_03C5 := S;', body)

    def test_house_keyboard_keeps_static_links_and_alt_f4_key_value(self) -> None:
        import decompile
        import gen_tree
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[9])}
        instructions = decompile.procedure_body(image.segments[9], functions[0x26f6])
        links = [instructions[n - 1].mnemonic + ' ' + instructions[n - 1].op_str
                 for n, ins in enumerate(instructions) if ins.mnemonic == 'call' and ins.op_str == '0x26b7']
        self.assertEqual(links, ['push bp'] * 4)
        self.assertEqual((instructions[-1].mnemonic, instructions[-1].op_str), ('retf', '0xe'))
        locals_ = gen_tree._RECOVERED_METHOD_LOCALS[('TFernseher', 'FormKeyDown')]
        body = gen_tree._RECOVERED_METHOD_BODIES[('TFernseher', 'FormKeyDown')]
        self.assertIn('{$F-}\nprocedure StopTV;', locals_)
        self.assertEqual(body.count('StopTV;'), 4)
        self.assertIn('if (Shift = []) or (Shift = [ssShift]) then', body)
        self.assertIn('else if Shift = [ssAlt] then', body)
        self.assertIn('Key := $FF;', body)
        self.assertIn('Queue^[MAP.W6638].BX, Queue^[MAP.W6638].BY', body)
        self.assertIn('Queue^[MAP.W6638].AX, Queue^[MAP.W6638].AY', body)

    def test_house_save_sequence_keeps_reopen_append_and_header_bytes(self) -> None:
        import gen_tree
        body = next(b for d, b, _ in gen_tree._RECOVERED_FREE_BODIES[9] if d.startswith('procedure Proc9_2BAE('))
        self.assertIn('Rewrite(F, 1);\n  BlockWrite(F, DataVal.Data0000_004E[0], 6);', body)
        self.assertIn('THINTERG.Proc0_032E(F);', body)
        self.assertIn('SCHLUSS.Proc13_32DF(@F);', body)
        self.assertIn('Close(F);\n  Reset(F, 1);\n  Seek(F, FileSize(F));', body)
        self.assertIn('HAUS.Proc9_2524(F);', body)
        self.assertIn('DATWIN.Proc4_2909(F, PStateFile9(MAP.P6532)^);', body)
        self.assertEqual(body.count('Close(F);'), 2)
        self.assertLess(body.index('Seek(F, FileSize(F));'), body.index('HAUS.Proc9_2524(F);'))
        self.assertNotIn('BlockRead', body)

    def test_house_load_sequence_keeps_header_and_file_receiver_order(self) -> None:
        import gen_tree
        body = next(b for d, b, _ in gen_tree._RECOVERED_FREE_BODIES[9] if d.startswith('procedure Proc9_2A19('))
        self.assertIn('FileName: string', body)
        self.assertIn('Assign(F, FileName);\n  Reset(F, 1);\n  BlockRead(F, Header, 6);', body)
        self.assertIn('THINTERG.Proc0_0C6A(F);', body)
        self.assertIn('SCHLUSS.Proc13_32B5(@F);', body)
        self.assertIn('HAUS.Proc9_25EA(F);', body)
        self.assertIn('DATWIN.Proc4_2B1D(F, PStateFile9(MAP.P6532)^);', body)
        self.assertEqual(body.count('Close(F);'), 1)
        self.assertLess(body.index('HAUS.Proc9_25EA(F);'), body.index('DATWIN.Proc4_2B1D'))
        self.assertNotIn('Rewrite', body)

    def test_option_text_loader_preserves_all_native_destinations_and_copy_width(self) -> None:
        import decompile
        import gen_tree
        image = _image()
        f = next(f for f in decompile.discover(image.segments[12]) if f.offset == 0xed0)
        instructions = decompile.procedure_body(image.segments[12], f)
        native = [i.operands[1].imm for i in instructions if i.mnemonic == 'add' and i.op_str.startswith('di, ')]
        body = next(b for d, b, _ in gen_tree._RECOVERED_FREE_BODIES[12] if d.startswith('procedure Proc12_0ED0('))
        copied = [int(o, 16) for o in re.findall(r'Move\(S, PChar\(@A0\)\[\$([0-9A-F]+)\], \$FF\);', body)]
        self.assertEqual(copied, native)
        self.assertEqual(len(copied), 26)
        self.assertEqual(body.count('ReadLn(F, S);'), 26)
        self.assertIn("PPath12(@MAP.AuktionTxt)^ + 'Optionen.txt'", body)
        self.assertIn('{$I-}', body)
        self.assertIn('Close(F);', body)
        self.assertNotIn('Eof', body)
        self.assertNotIn('$100)', body)

    def test_house_image_button_keeps_shared_latch_and_relative_cursor(self) -> None:
        import gen_tree
        body = next(b for d, b, _ in gen_tree._RECOVERED_FREE_BODIES[9] if d.startswith('procedure Proc9_1939('))
        self.assertIn('if MAP.B662C = 1 then', body)
        self.assertIn('Proc9_1599(X, Y, 5) and (MAP.B6663 = 1)', body)
        self.assertIn('Proc9_1599(X, Y, 6) and (MAP.B6663 = 1)', body)
        self.assertIn('Pictures[1].Canvas.Handle;', body)
        self.assertIn('TV.tvleiimage.Canvas.Handle;', body)
        self.assertIn('WinProcs.GetCursorPos(Cursor);', body)
        self.assertIn('Cursor.X := Cursor.X - TV.Left;', body)
        self.assertIn('Cursor.Y := Cursor.Y - TV.Top;', body)
        self.assertIn('TV.ClientHeight := $10;', body)
        self.assertTrue(body.endswith('  MAP.B6663 := 0;\nend;'))

    def test_stock_typinfo_source_claims_stay_retired(self) -> None:
        import gen_rebrew_functions
        from rebrew.metadata.functions import load_metadata
        from rebrew.metadata.binding_history import retired_binding
        metadata = load_metadata(ROOT)
        rows = {row['va']: row for row in gen_rebrew_functions.rows()}
        for offset in (0x392d, 0x3a96, 0x3ae1, 0x3b71, 0x3bf1, 0x3c4b,
                       0x3cba, 0x3d32, 0x3dca, 0x3e2a):
            va = 9 * 65536 + offset
            stored = metadata[('MAIN', va)]
            if retired_binding(stored):
                self.assertEqual(rows[va]['identity'], {})
                self.assertTrue(stored['note'].startswith('Stock Delphi 1 TypInfo.'))
                self.assertEqual(rows[va]['fields']['note'], stored['note'])
                self.assertNotIn('file', stored)

    def test_credit_launcher_uses_the_code_vmt_and_existing_pointer_slot(self) -> None:
        import decompile
        import gen_tree
        image = _image()
        self.assertIn(b'TCreditform', image.segments[6].data[0x3b22:0x3c42])
        record = next(r for r in decompile.relocation_records(image) if r[:4] == (12, 2, 0, 0x1bd))
        self.assertEqual(record[4] - 1, 6)
        body = next(b for d, b, _ in gen_tree._RECOVERED_FREE_BODIES[12] if d.startswith('procedure Proc12_01AB('))
        # DS:74CA is Forms.Application, the library's own variable.
        self.assertIn('Credits[16] := TCreditform.Create(Application);', body)
        self.assertIn('absolute MAP.G71F2;', body)
        self.assertEqual(0x71f2 + 16 * 4, 0x7232)
        self.assertIn('GFX.Proc6_3C42(@Byte(MAP.G71F2[16]^));', body)

    def test_house_close_keeps_visibility_gate_and_unconditional_sound_tail(self) -> None:
        import gen_tree
        body = next(b for d, b, _ in gen_tree._RECOVERED_FREE_BODIES[9] if d == 'procedure Proc9_077A;')
        self.assertIn('if TV.Visible then', body)
        for field in ('tvimage', 'tvleiimage'):
            for dimension in ('Height', 'Width'):
                self.assertIn(f'TV.{field}.{dimension} := 0;', body)
        self.assertIn('TV.ClientWidth := 0;\n    TV.ClientHeight := 0;', body)
        self.assertIn('if MAP.B662C <> 0 then', body)
        self.assertIn('SOUND.Proc20_30B6($E);', body)
        self.assertIn('end;\n  DataVal.Pair0066[1] := 0;\n  if DataVal.Pair0060[1] <> 0 then', body)
        self.assertEqual(body.count('SOUND.Proc20_2453(MAP.P6334);'), 2)

    def test_option_close_keeps_native_sequence_and_both_pointer_callers(self) -> None:
        import gen_tree
        body = next(b for d, b, _ in gen_tree._RECOVERED_FREE_BODIES[12] if d.startswith('procedure Proc12_0E80('))
        expected = ['TForm(@A0).Hide;', 'DATEN.Proc2_29CC;', 'DATEN.Proc2_2ADE(2);',
                    'Proc12_231C(A0);', 'DATWIN.Proc4_24B7;',
                    'TForm(MAP.P6532).SetFocus;', 'TForm(@A0).Close;']
        self.assertEqual([line.strip() for line in body.splitlines()[2:-1]], expected)
        for offset in (0x151, 0x163):
            body = next(b for d, b, _ in gen_tree._RECOVERED_FREE_BODIES[12] if f'Proc12_{offset:04X}' in d)
            self.assertIn('absolute MAP.Pad6ED4;', body)
            self.assertIn('Proc12_0E80(Options.Value^);', body)
            self.assertNotIn('Pad66CA', body)

    def test_option_release_order_keeps_all_fifteen_fields(self) -> None:
        import decompile
        import gen_tree
        image = _image()
        f = next(f for f in decompile.discover(image.segments[12]) if f.offset == 0x231c)
        instructions = decompile.procedure_body(image.segments[12], f)
        offsets = [i.disp for i in instructions if i.mnemonic == 'les' and i.op_str.startswith('di, ptr es:')]
        expected = [0x18c, 0x1a0, 0x1a4, 0x190, 0x194, 0x198, 0x19c,
                    0x1a8, 0x1ac, 0x1b0, 0x1b4, 0x1b8, 0x1bc, 0x1c0, 0x1c4]
        self.assertEqual(offsets, expected)
        decl, body, _ = next(row for row in gen_tree._RECOVERED_FREE_BODIES[12] if 'Proc12_231C' in row[0])
        self.assertIn('var A0: TRecP', decl)
        self.assertEqual(re.findall(r'A0.F([0-9A-F]+).Free;', body), [f'{o:03X}' for o in expected])
        self.assertEqual((instructions[-1].mnemonic, instructions[-1].op_str), ('retf', '4'))

    def test_option_animation_controls_keep_flags_and_peer_offsets(self) -> None:
        import decompile
        import gen_tree
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[12])}
        for offset, flags, peers in ((0x656, (1, 0), (0x2d18, 0x2e30)),
                                     (0x6ba, (0, 1), (0x2c00, 0x2e30)),
                                     (0x71e, (0, 0), (0x2c00, 0x2d18))):
            instructions = decompile.procedure_body(image.segments[12], functions[offset])
            self.assertEqual([i.op_str for i in instructions if i.mnemonic == 'mov' and i.op_str.startswith('byte ptr [0x5')],
                             [f'byte ptr [0x58], {flags[0]}', f'byte ptr [0x59], {flags[1]}'])
            self.assertEqual([i.op_str for i in instructions if i.mnemonic == 'add'],
                             [f'di, {peer:#x}' for peer in peers])
            self.assertEqual((instructions[-1].mnemonic, instructions[-1].op_str), ('retf', '4'))
        instructions = decompile.procedure_body(image.segments[12], functions[0x5cb])
        self.assertEqual(sum(i.mnemonic == 'cmp' and i.op_str == 'byte ptr [0x55], 0' for i in instructions), 2)
        body = next(b for d, b, _ in gen_tree._RECOVERED_FREE_BODIES[12] if 'Proc12_05CB' in d)
        if 'ANIM.Proc17_7F4A' in body:
            self.assertIn('DataVal.Data0000_004E[7] := A0.B10F;', body)
            self.assertIn('ANIM.Proc17_7EE3;', body)
            self.assertIn('ANIM.Proc17_7FB1', body)
            self.assertIn('Image.Refresh;', body)

    def test_option_music_selector_preserves_receiver_and_literal(self) -> None:
        import decompile
        import gen_tree
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[12])}
        for ordinal, offset in enumerate((0x44f, 0x464, 0x479, 0x48e, 0x4a3, 0x4b8, 0x4cd), 1):
            instructions = decompile.procedure_body(image.segments[12], functions[offset])
            self.assertEqual((instructions[2].mnemonic, instructions[2].op_str), ('push', str(ordinal)))
            self.assertEqual((instructions[4].mnemonic, instructions[4].op_str), ('add', 'di, 0x10f'))
            self.assertEqual((instructions[7].mnemonic, instructions[7].op_str), ('call', '0x2b7'))
            self.assertEqual((instructions[-1].mnemonic, instructions[-1].op_str), ('retf', '4'))
            name = f'Proc12_{offset:04X}'
            decl, body, _ = next(row for row in gen_tree._RECOVERED_FREE_BODIES[12]
                                if name in row[0])
            # Later selectors are recovered in separate commits.
            if f'Proc12_02B7({ordinal}, A0.B10F);' in body:
                self.assertIn('var A0: TRecP', decl)
        helper = decompile.procedure_body(image.segments[12], functions[0x2b7])
        self.assertEqual((helper[-1].mnemonic, helper[-1].op_str), ('ret', '6'))
        self.assertIn('byte ptr es:[di], 0', [i.op_str for i in helper])

    def test_house_reset_sequence_uses_verified_chain_targets(self) -> None:
        import decompile
        import gen_tree
        image = _image()
        targets = {}
        code = image.segments[9].data
        for segment, atype, rtype, head, target, _ in decompile.relocation_records(image):
            if segment != 9 or atype != 2 or rtype & 7:
                continue
            sites = decompile.chained_head_call_sites(code, head)
            if head >= 3 and code[head - 3] == 0x9a:
                sites = [head - 3] + sites
            for site in sites:
                if site in (0x2a08, 0x2a0d, 0x2a12):
                    targets[site] = (target - 1, int.from_bytes(code[site + 1:site + 3], 'little'))
        self.assertEqual(targets, {0x2a08: (0, 0x1ea0), 0x2a0d: (2, 0xf96), 0x2a12: (17, 2)})
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[9]
                    if decl == 'procedure Proc9_2A05;')
        self.assertIn('THINTERG.Proc0_1EA0;\n  DATEN.Proc2_0F96;\n  ANIM.Proc17_0002;', body)


    def test_house_event_signature_preserves_native_twenty_byte_frame(self) -> None:
        import decompile
        import gen_tree
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[9])}
        instructions = decompile.procedure_body(image.segments[9], functions[0xa54])
        reads = set()
        for ins in instructions:
            match = re.search(r'(byte|word) ptr \[bp \+ (0x[0-9a-f]+|[0-9]+)\]', ins.op_str)
            if match:
                reads.add((int(match[2], 0), match[1]))
        self.assertEqual(reads, {(24, 'word'), (22, 'word'), (20, 'word'),
                                (16, 'word'), (18, 'word'), (12, 'word'),
                                (14, 'word'), (8, 'word'), (10, 'word'), (6, 'byte')})
        self.assertEqual((instructions[-1].mnemonic, instructions[-1].op_str), ('retf', '0x14'))
        decl, body, _ = next(row for row in gen_tree._RECOVERED_FREE_BODIES[9]
                            if row[0].startswith('procedure Proc9_0A54('))
        self.assertIn('A0, A1, A2: Word; A3, A4, A5: LongInt; Flag: Boolean', decl)
        self.assertEqual(body.splitlines()[0], decl)
        for field, parameter in (('N0', 'A1'), ('N1', 'A2'), ('V0', 'A3'),
                                 ('V1', 'A4'), ('CoordA', 'A5'), ('Kind', 'A0')):
            self.assertIn(f'Queue^[MAP.W6638].{field} := {parameter};', body)
        self.assertIn('MAP.B662E := Ord(Flag);', body)


    def test_house_drag_keeps_cursor_fields_and_longint_clamps(self) -> None:
        import decompile
        import gen_tree
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[9])}
        instructions = decompile.procedure_body(image.segments[9], functions[0x2955])
        self.assertIn('byte ptr [bp + 0xe], 8', [ins.op_str for ins in instructions])
        self.assertEqual((instructions[-1].mnemonic, instructions[-1].op_str), ('retf', '0xe'))
        body = gen_tree._RECOVERED_METHOD_BODIES[('TFernseher', 'tvleiimageMouseMove')]
        self.assertIn('ssLeft in Shift', body)
        self.assertIn('WinProcs.GetCursorPos(PDrag9(Self)^.Cursor);', body)
        self.assertEqual(body.count('Proc6_0F19(0, LongInt('), 2)
        self.assertEqual(body.count('Integer(Proc6_0F53(LongInt(Integer(MAP.W54F'), 2)
        self.assertNotIn('FarF19', body)
        self.assertNotIn('FarF53', body)
        locals_ = gen_tree._RECOVERED_METHOD_LOCALS[('TFernseher', 'tvleiimageMouseMove')]
        self.assertIn('Pad: array[0..$18F] of Byte;', locals_)
        self.assertIn('Anchor, Cursor: TPoint;', locals_)
        gfx = {f.offset: f for f in decompile.discover(image.segments[6])}
        for offset in (0xf19, 0xf53):
            callee = decompile.procedure_body(image.segments[6], gfx[offset])
            self.assertEqual((callee[-1].mnemonic, callee[-1].op_str), ('retf', '8'))


    def test_house_hit_test_keeps_signed_index_and_native_bounds_words(self) -> None:
        import decompile
        import gen_tree
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[9])}
        instructions = decompile.procedure_body(image.segments[9], functions[0x1599])
        self.assertIn('al, byte ptr [bp + 4]', [ins.op_str for ins in instructions])
        addresses = [ins.disp for ins in instructions if ins.mnemonic == 'push' and ins.disp >= 0x1a00]
        self.assertEqual(addresses, [0x1a52, 0x1a54, 0x1a56, 0x1a58])
        self.assertEqual((instructions[-1].mnemonic, instructions[-1].op_str), ('ret', '6'))
        decl, body, _ = next(row for row in gen_tree._RECOVERED_FREE_BODIES[9]
                            if row[0].startswith('function Proc9_1599('))
        self.assertIn('Region: ShortInt): Boolean;', decl)
        self.assertIn('Pad: array[0..81] of Byte;', body)
        self.assertIn('Rows: array[0..6] of TBounds9;', body)
        self.assertIn('AMin, BMin, AMax, BMax: Integer;', body)
        self.assertIn('absolute DataVal.Data1A00_0000;', body)
        self.assertLessEqual(82 + 7 * 8, 142)


    def test_option_flag_update_keeps_native_byte_cells(self) -> None:
        import decompile
        import gen_tree
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[12])}
        instructions = decompile.procedure_body(image.segments[12], functions[0x637])
        operands = [ins.op_str for ins in instructions]
        self.assertIn('byte ptr [0x65], al', operands)
        self.assertIn('byte ptr [0x133c], 1', operands)
        self.assertIn('byte ptr es:[di + 0x10f], 0', operands)
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[12]
                    if decl.startswith('procedure Proc12_0637('))
        self.assertIn('Pair0060[5] := A0.B10F;', body)
        self.assertIn('if A0.B10F = 0 then', body)
        self.assertIn('PadData1200_00CA[$72] := 1;', body)
        self.assertEqual(0x12ca + 0x72, 0x133c)


    def test_option_control_handoff_keeps_native_byte_and_enabled_calls(self) -> None:
        import decompile
        import gen_tree
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[12])}
        instructions = decompile.procedure_body(image.segments[12], functions[0x175])
        self.assertIn('byte ptr es:[di + 0xc8c], 1', [ins.op_str for ins in instructions])
        targets = decompile.internal_call_address_targets(image)
        self.assertEqual(targets[(12, 0x17e)], (8, 0x2579))
        self.assertEqual(targets[(12, 0x195)], (29, 0x1cb8))
        self.assertEqual(targets[(12, 0x1a2)], (29, 0x1cb8))
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[12]
                    if decl.startswith('procedure Proc12_0175('))
        self.assertIn('Proc8_2579(@Byte(MAP.G6EE0^));', body)
        self.assertIn('PChar(SourceControl)[$C8C] := #1;', body)
        self.assertIn('SourceControl.Enabled := True;', body)
        self.assertIn('Options.Root.Enabled := False;', body)


    def test_option_pointer_forwarder_keeps_native_stack_contract(self) -> None:
        import decompile
        import gen_tree
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[12])}
        caller = decompile.procedure_body(image.segments[12], functions[0x163])
        callee = decompile.procedure_body(image.segments[12], functions[0xe80])
        self.assertIn('di, ptr [0x6edc]', [ins.op_str for ins in caller])
        self.assertIn('di, ptr [bp + 6]', [ins.op_str for ins in callee])
        self.assertEqual((callee[-1].mnemonic, callee[-1].op_str), ('retf', '4'))
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[12]
                    if decl.startswith('procedure Proc12_0163('))
        self.assertIn('Pad: array[0..7] of Byte;', body)
        self.assertIn('Value: POptions12;', body)
        self.assertIn('absolute MAP.Pad6ED4;', body)
        self.assertIn('Proc12_0E80(Options.Value^);', body)
        self.assertEqual(0x6ed4 + 8, 0x6edc)


    def test_house_conditional_stop_preserves_recheck_and_word_cleanup(self) -> None:
        import decompile
        import gen_tree
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[9])}
        instructions = decompile.procedure_body(image.segments[9], functions[0x26b7])
        self.assertEqual((instructions[-1].mnemonic, instructions[-1].op_str), ('ret', '2'))
        body = gen_tree._RECOVERED_METHOD_LOCALS[('TFernseher', 'FormKeyDown')]
        self.assertIn('if MAP.B662C = 1 then\n  begin\n    Proc9_034F;\n    if MAP.B662D = 1 then', body)
        self.assertIn('TV.MediaPlayer2.Close;', body)
        self.assertIn('MAP.B662D := 0;', body)


    def test_house_tv_close_keeps_native_component_calls(self) -> None:
        import decompile
        import gen_tree
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[9])}
        instructions = decompile.procedure_body(image.segments[9], functions[0x34f])
        fields = [ins.disp for ins in instructions if ins.mnemonic == 'les' and 'es:[' in ins.op_str]
        self.assertEqual(fields, [0x188, 0x184, 0x184, 0x18c])
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[9]
                    if decl == 'procedure Proc9_034F;')
        self.assertEqual(re.findall(r'TV\.([A-Za-z0-9]+\.[A-Za-z0-9]+);', body),
                         ['Panel1.Hide', 'MediaPlayer1.Eject', 'MediaPlayer1.Close', 'MediaPlayer2.Close'])
        self.assertIn('Words.Value := 2;', body)
        self.assertIn('if MAP.B662D = 1 then', body)
        self.assertIn('Proc20_2453(MAP.P6334);', body)


    def test_house_text_loaders_keep_native_copy_and_eof_contracts(self) -> None:
        import decompile
        import gen_tree
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[9])}
        for offset in (0x358f, 0x36b2, 0x375e, 0x387c):
            body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[9]
                        if decl == f'procedure Proc9_{offset:04X};')
            if 'Move(S,' not in body:
                continue
            instructions = decompile.procedure_body(image.segments[9], functions[offset])
            copies = [index for index, ins in enumerate(instructions)
                      if ins.mnemonic == 'lcall' and ins.op_str.endswith(', 0x15e7')]
            self.assertEqual(body.count('Move(S,'), len(copies))
            self.assertEqual(body.count(', $FF);'), len(copies))
            for index in copies:
                self.assertEqual(instructions[index - 1].op_str, '0xff')
            if offset == 0x387c:
                self.assertIn('for I := 1 to 31 do', body)
                self.assertIn('Halt(0);', body)
                self.assertIn('Delete(S, 1, 3);', body)
            if offset == 0x358f:
                self.assertIn('else if I <= 126 then', body)
                self.assertIn('or (I > 126) then', body)
                for index in (1, 2, 3):
                    self.assertEqual(body.count(f"S[{index}] = '*'"), 2)


    def test_house_numeric_tables_keep_native_value_widths(self) -> None:
        import gen_tree
        for offset, width, last in ((0x341c, 'LongInt', 2), (0x34ee, 'Word', 9)):
            body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[9]
                        if decl == f'procedure Proc9_{offset:04X};')
            if 'Read(F, Rows^[I, J])' not in body:
                continue
            self.assertIn(f'of {width};', body)
            self.assertIn('for I := 0 to 126 do', body)
            self.assertIn(f'for J := 0 to {last} do', body)
            self.assertIn('UnusedLine: string;', body)
            if offset == 0x341c:
                self.assertIn('Rows^[I, 3] := Rows^[I, 2];', body)
        data = _image().segments[33].data
        self.assertEqual(data[0xadb], 0xcb)
        self.assertEqual(data[0x977:0x97a], bytes.fromhex('ca0400'))


    def test_house_text_tables_keep_native_loop_limits(self) -> None:
        import decompile
        import gen_tree
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[9])}
        offsets = (0x2dff, 0x2ed8, 0x2fbd, 0x3098, 0x3172, 0x3256, 0x3339)
        for offset in offsets:
            body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[9]
                        if decl == f'procedure Proc9_{offset:04X};')
            if 'ReadLn(F, S)' not in body:
                continue
            instructions = decompile.procedure_body(image.segments[9], functions[offset])
            comparisons = [ins.op_str for ins in instructions if ins.mnemonic == 'cmp']
            row = next(int(op.split(', ')[-1], 0) for op in comparisons if op.startswith('word ptr [bp - 2],'))
            column = next(int(op.split(', ')[-1], 0) for op in comparisons
                          if op.startswith(('byte ptr [bp - 3],', 'word ptr [bp - 4],')))
            self.assertIn(f'for I := 0 to {row} do', body)
            self.assertIn(f'for J := 0 to {column} do', body)
            self.assertIn('if not Eof(F) then\n      ReadLn(F, S)', body)
            native_halt = any(ins.mnemonic == 'lcall' and ins.op_str.endswith(', 0x93') for ins in instructions)
            self.assertEqual('Halt(0);' in body, native_halt)
            self.assertIn('StrToInt(Copy(S, 1, 5))', body)
            self.assertIn('Delete(S, 1, 5);', body)

            for index, ins in enumerate(instructions[:-1]):
                if ins.mnemonic == 'mov' and ins.op_str.startswith('di, 0x') and instructions[index + 1].op_str == 'cs':
                    start = int(ins.op_str.split(', ')[1], 16)
                    data = image.segments[9].data
                    filename = data[start + 1:start + 1 + data[start]].decode('ascii')
                    self.assertIn("'" + filename + "'", body)
                    break
            else:
                self.fail('native filename literal not found')


    def test_house_file_transfers_keep_native_schema(self) -> None:
        import decompile
        import gen_tree
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[9])}
        for offset, operation, target in ((0x2524, 'BlockWrite', '0xcbe'),
                                          (0x25ea, 'BlockRead', '0xcb7')):
            decl, body, _ = next(row for row in gen_tree._RECOVERED_FREE_BODIES[9]
                                if row[0].startswith(f'procedure Proc9_{offset:04X}('))
            if operation not in body:
                continue
            instructions = decompile.procedure_body(image.segments[9], functions[offset])
            counts = [int(ins.op_str, 0) for ins in instructions
                      if ins.mnemonic == 'push' and (ins.op_str.isdigit() or ins.op_str.startswith('0x'))]
            self.assertEqual(counts, [2, 1, 2, 0x1cd8, 4, 1, 1, 1, 1])
            self.assertEqual([ins.op_str.split(', ')[-1] for ins in instructions if ins.mnemonic == 'lcall'], [target] * 9)
            self.assertIn('(var F: file);', decl)
            self.assertEqual([int(n, 16) for n in re.findall(operation + r'\(F, .*, \$([0-9A-F]+)\);', body)], counts)
        self.assertEqual(image.segments[33].data[0xcb7:0xcb9], bytes.fromhex('b33f'))
        self.assertEqual(image.segments[33].data[0xcbe:0xcc0], bytes.fromhex('b340'))


    def test_house_release_keeps_native_sizes_and_object_order(self) -> None:
        import decompile
        import gen_tree
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[9])}
        instructions = decompile.procedure_body(image.segments[9], functions[0x249d])
        sizes = [int(ins.op_str, 0) for ins in instructions
                 if ins.mnemonic == 'push' and ins.op_str.startswith('0x')]
        self.assertEqual(sizes, [0x5a00, 0xdb6, 0x1cd8, 0x1f])
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[9]
                    if decl == 'procedure Proc9_249D;')
        self.assertIn('for I := 0 to 2 do', body)
        self.assertEqual([int(n, 16) for n in re.findall(r'FreeMem\([^;]+, \$([0-9A-F]+)\)', body)], sizes)
        self.assertEqual(re.findall(r'TObject\(MAP\.(G[0-9A-F]+)\)\.Free', body),
                         ['G6650', 'G6658', 'G6666', 'G666C'])


    def test_option_track_wrappers_preserve_native_ordinal_and_flag(self) -> None:
        import decompile
        import gen_tree
        image = _image()
        functions = {f.offset: f for f in decompile.discover(image.segments[12])}
        bodies = {decl.split('(')[0].split()[-1]: body
                  for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[12]}
        for offset in (0x224, 0x239, 0x24e, 0x263, 0x278, 0x28d, 0x2a2):
            body = bodies[f'Proc12_{offset:04X}']
            if 'Proc12_01FA(' not in body:
                continue
            instructions = decompile.procedure_body(image.segments[12], functions[offset])
            ordinal = next(ins.op_str for ins in instructions if ins.mnemonic == 'push' and ins.op_str.isdigit())
            self.assertIn(f'Proc12_01FA({ordinal}, A0.B10F);', body)
            self.assertIn('di, 0x10f', [ins.op_str for ins in instructions])
            self.assertIn('0x1fa', [ins.op_str for ins in instructions if ins.mnemonic == 'call'])

    def test_option_track_flag_view_matches_native_operands(self) -> None:
        import decompile
        import gen_tree
        functions = {f.offset: f for f in decompile.discover(_image().segments[12])}
        instructions = decompile.procedure_body(_image().segments[12], functions[0x1fa])
        operands = [ins.op_str for ins in instructions]
        self.assertIn('ax, word ptr [0x6efa]', operands)
        self.assertIn('byte ptr [di + 0x6ef2], dl', operands)
        self.assertEqual(instructions[-1].mnemonic, 'ret')
        self.assertEqual(instructions[-1].op_str, '6')
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[12]
                    if decl.startswith('procedure Proc12_01FA('))
        self.assertIn('TTrackFlags12 absolute MAP.Pad1751', body)
        self.assertIn('Pad: array[0..8] of Byte;', body)
        self.assertIn('Enabled: array[0..6] of Byte;', body)
        self.assertIn('Gap: Byte;\n    Selected: Word;', body)
        self.assertEqual(0x6ee9 + 9, 0x6ef2)
        self.assertEqual(0x6ee9 + 9 + 7 + 1, 0x6efa)

    def test_option_flag_callback_uses_building_call_chain(self) -> None:
        import gen_tree
        data = _image().segments[12].data
        self.assertEqual(data[0x1df:0x1ea], bytes.fromhex('c47e062680bd0f01007407'))
        # Segment-fixup chain: both branches join the existing BAUFEN volume callback.
        self.assertEqual(struct.unpack_from('<H', data, 0x1ed)[0], 0x1f4)
        self.assertEqual(struct.unpack_from('<H', data, 0x1f4)[0], 0x4f3)
        self.assertEqual(struct.unpack_from('<H', data, 0x4f1)[0], 0x35f0)
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[12]
                    if decl.startswith('procedure Proc12_01DC('))
        self.assertIn('if A0.B10F <> 0 then\n    Proc3_3850\n  else\n    Proc3_38C5;', body)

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
