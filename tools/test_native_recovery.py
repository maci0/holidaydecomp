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
        for classes in decompile.form_classes_by_segment(native).values():
            for name in classes:
                with self.subTest(form=name):
                    self.assertEqual(layout(native, name), layout(rebuilt, name))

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
