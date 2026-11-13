"""Full native-body checks; addresses and call fixups remain separate evidence."""
from copy import copy
from pathlib import Path
import re
import unittest
from unittest.mock import patch

import gen_rebrew_functions

import decompile
import byte_match
import gen_tree

ROOT = Path(__file__).resolve().parent.parent

LIST_GLOBALS = """type TGrid22=array[0..0,0..250] of Byte;PGrid22=^TGrid22;
var G4C7E,G4C80,G4C82,G4C84,G4C86,G4C88:Word;
 G4C8A,G4C8C,G4C8E,G4C90:Word;Pad0DF4:array[0..3]of Byte;G4C96,G4C98:Word;
 Gap4C9A:array[0..$879]of Byte;G5514:PGrid22;
 Gap5518:array[0..$19EF]of Byte;
 W6F08,W6F0A,W6F0C,W6F0E,W6F10,W6F12,W6F14,W6F16:Word;
 Gap6F18:array[0..$455]of Byte;G736E,G7372:Pointer;Anchor:Word;
"""


@unittest.skipUnless((ROOT / 'original/holiday.exe').is_file() and
                     (ROOT / 'bin/main/HOLIDAY.EXE').is_file(),
                     'local reference and rebuilt images required')
class LaneBodiesTest(unittest.TestCase):
    def test_generated_interfaces_follow_native_return_conventions(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        cases = {1: (0x2, 0xA2, 0x134, 0x1D2, 0x297, 0x42B, 0x512, 0x5D9, 0x62C, 0x660, 0x709, 0x829, 0x907, 0x97F, 0xA56, 0xB0B, 0xC6E, 0xD10, 0xDE9, 0xEA1, 0xF37, 0x15DD, 0x16BE, 0x179F, 0x1848, 0x19EA, 0x1A52, 0x1A81, 0x1AEA, 0x1B4B, 0x1BF7, 0x4F64, 0x5212, 0x5307, 0x539F, 0x54C0, 0x55EE, 0x57DC, 0x582F),
                 10: (0x2, 0x74, 0x144, 0x75E, 0xE68, 0x21F9, 0x245B, 0x264D, 0x2697, 0x26AE, 0x26C8, 0x2700, 0x271B, 0x2D4C, 0x2DF8, 0x2EAA, 0x313A),
                 16: (0x123, 0x14C, 0x17F, 0x1B2, 0x235, 0x2BC, 0x2D9, 0xBE9, 0xBFB, 0xE8B, 0xE92, 0xEA8, 0x1141, 0x145F, 0x1B24, 0x2831, 0x3195, 0x31ED, 0x3216, 0x3C3C, 0x3C6D)}
        for segment, offsets in cases.items():
            unit = {1: 'ABRECHNE', 10: 'DARSTELL', 16: 'MENU'}[segment]
            interface = (ROOT / f'src/main/{unit}.PAS').read_text().split('\nimplementation', 1)[0]
            functions = {f.offset: f for f in decompile.discover(native.segments[segment])}
            for offset in offsets:
                with self.subTest(segment=segment, offset=hex(offset)):
                    function = functions[offset]
                    if (segment,offset)==(10,0xE68):
                        function = copy(function)
                        function.end = 0x21B7  # The false prologue starts inside a far-call operand.
                    body = decompile.procedure_body(native.segments[segment], function)
                    self.assertIn(body[-1].mnemonic, ('ret', 'retf'))
                    symbol = f'Proc{segment}_{offset:04X}'
                    exposed = bool(re.search(r'\b(?:procedure|function)\s+' + symbol + r'\b', interface))
                    self.assertEqual(exposed, body[-1].mnemonic == 'retf')

    def test_near_vmt_slot_is_never_masked_as_a_global_address(self):
        native = decompile.Image(ROOT/'original/holiday.exe')
        altered = copy(native)
        altered.segments = list(native.segments)
        altered.segments[16] = copy(native.segments[16])
        data = bytearray(native.segments[16].data)
        self.assertEqual(data[0xEA8+125:0xEA8+128],bytes.fromhex('ff5d0c'))
        data[0xEA8+127] = 0x14
        altered.segments[16].data = bytes(data)
        self.assertNotIn((16,0xEA8),self.body_matches(native,altered,16,0xEA8,655))

    def test_anchor_checks_reject_an_uncovered_native_data_operand(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        with self.assertRaises(AssertionError):
            self.assert_anchor_fields(native, [], 0x62C, 52, (), 0x70)

    def compile_widget_probe(self, source, tag, call, dcc_args):
        implementations = [body for decl,body,_ in gen_tree._RECOVERED_FREE_BODIES[16]
                           if 'TWidgetCalls16.' in decl]
        self.assertEqual(len(implementations),7)
        text = source.read_text()
        self.assertTrue(text.endswith('end.\n'))
        source.write_text(text[:-5]+'\n'+'\n'.join(implementations)+'\nend.\n')
        return byte_match.compile_probe(source,tag,call,dcc_args)

    def test_menu_initialization_preserves_bitmap_arguments_and_vmt_bindings(self):
        import hashlib
        from rebrew.formats.ne_relocations import read_segment_fixups

        native = decompile.Image(ROOT/'original/holiday.exe')
        # Frozen contracts reviewed from expanded DGROUP, not encoded offsets.
        self.assertEqual(hashlib.sha256(native.data).hexdigest(),
                         'dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07')
        scroll = ((16,0xBE9),(24,0xBA),(24,0xE4),(24,0xAEC),(24,0x11D),(2,0x17F0),(2,0x1808),(2,0x1820))
        tail = ((24,0xBA),(24,0xE4),(2,0x1432),(24,0x11D),(2,0x14C1),(2,0x14F7))
        rows = [(0x32A0,62,scroll)]+[(base,278,((16,action),)+tail) for base,action in
                ((0x32C8,0x14C),(0x32EC,0x17F),(0x3310,0x1B2),(0x3334,0x235),(0x3358,0x2BC))]
        targets = sorted({pair for _,_,values in rows for pair in values}|{(24,0x9EB),(24,0x83B),(16,0x1141),(16,0xE8B)})
        native_pops = {}
        for segment,offset in targets:
            function = next(f for f in decompile.discover(native.segments[segment]) if f.offset==offset)
            result = decompile.procedure_body(native.segments[segment],function)[-1]
            self.assertEqual(result.mnemonic,'retf')
            native_pops[(segment,offset)] = result.operands[0].imm if result.operands else 0
        # SEG24 exposes these entries as object methods; the probe stubs them under their native offsets.
        methods24 = {0xBA:'TControl24.Slot0C',0xE4:'TControl24.Slot10',0x11D:'TControl24.Slot18',
                     0xAEC:'TSlider24.Slot14',0x9EB:'TSlider24.Proc24_09EB',0x83B:'TButton24.Proc24_083B'}
        def stub_declaration(segment, offset):
            if segment == 24:
                words = native_pops[(segment,offset)]//2
                params = '('+','.join(f'A{i}' for i in range(words))+':Word)' if words else ''
                return f'procedure Proc24_{offset:04X}{params};'
            return next(decl for decl,_,_ in gen_tree._RECOVERED_FREE_BODIES[segment]
                        if f'Proc{segment}_{offset:04X}' in decl)
        declarations = [stub_declaration(segment,offset) for segment,offset in targets]
        stubs = [decl+f'\nbegin Marker:=${offset:04X};end;' for (_,offset),decl in zip(targets,declarations)]
        declaration = 'procedure Proc16_145F(var A0:TOuter16);'
        body = next(body for decl,body,_ in gen_tree._RECOVERED_FREE_BODIES[16] if decl==declaration)
        for offset,method in methods24.items():
            body = body.replace(f'SEG24.{method}',f'Proc24_{offset:04X}')
        source = ROOT/'.scratch/g10-menu-initialization-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nuses Classes,Controls,Forms,Graphics,ExtCtrls;\n'+
                          gen_tree._MEASURED_TYPES[16]+'\nprocedure Run;\n'+declaration+'\n'+'\n'.join(declarations)+
                          '\nimplementation\nvar G4F98:array[0..3]of Char;Gap4F9C:array[0..$51B]of Byte;\n'
                          'ShutdownObjects:array[0..8]of TObject;Gap54DC:array[0..31]of Byte;W54FC,W54FE:Word;\n'
                          'Gap5500:array[0..$1AB7]of Byte;G6FB8:Word;Pad1826:array[0..3]of Byte;\n'
                          'G6FBE,G6FC0,G6FC2,Anchor,Marker:Word;\n'+'\n'.join(stubs)+'\n'+
                          body.replace('DATEN.','').replace('SEG24.','')+
                          '\nprocedure Run;var State:TOuter16;begin Proc16_145F(State);Anchor:=Ofs(G6FB8);end;\nend.\n')
        probes = self.compile_widget_probe(source,'g10-menu-initialization-test','Run;','-$S-')
        self.assertTrue(probes)
        literal = native.segments[16].data[0x139B:0x145F]
        self.assertEqual(len(literal),196)
        raw = native.segments[16].data[0x145F:0x1B24]
        instructions = list(decompile.engine().disasm(raw,0))
        vmt_args = {1270:0,1351:1,1408:2,1461:3,1514:4,1557:5}
        ctor_calls = {1283:0x9EB,1364:0x83B,1421:0x83B,1474:0x83B,1527:0x83B,1570:0x83B}
        data_addresses = {0x4F98,0x54B8,0x54BC}
        bitmap_movs = [i for i in instructions if i.mnemonic=='mov' and i.op_str=='ax, 0x83f']
        self.assertEqual(len(bitmap_movs),16)
        bitmap_selectors = {i.address+i.size for i in bitmap_movs}
        checked = 0
        for path in probes:
            built = decompile.Image(path)
            groups = [i for i,r in enumerate(built.native.segment_records) if r.flags&1]
            self.assertEqual(len(groups),1)
            data_segment = groups[0]
            data = built.segments[data_segment].data
            data_records = read_segment_fixups(built.data,built.native.segment_records[data_segment],data)
            segment = built.segments[0]
            records = read_segment_fixups(built.data,built.native.segment_records[0],segment.data)
            functions = list(decompile.discover(segment))
            for function in functions:
                if function.size!=1727:
                    continue
                entry = function.offset
                actual = segment.data[entry:entry+1727]
                self.assertEqual(segment.data[entry-196:entry],literal)
                positions,position = {},0
                for ins in instructions:
                    positions[ins.address] = position
                    position += 4 if ins.address in ctor_calls else ins.size
                self.assertEqual(position,1727)
                actual_ins = {i.address:i for i in decompile.engine().disasm(actual,0)}
                run = min((f for f in functions if f.offset>entry),key=lambda f:f.offset)
                anchors = [i.operands[-1].imm for i in decompile.procedure_body(segment,run)
                           if i.mnemonic=='mov' and i.op_str.startswith('ax, 0x')]
                self.assertEqual(len(anchors),1)
                anchor = anchors[0]
                for ins in instructions:
                    other = actual_ins[positions[ins.address]]
                    if ins.disp_size and '[' in ins.op_str and all(part not in ins.op_str for part in ('bp','es:','cs:','ss:')):
                        self.assertEqual(other.disp-anchor,ins.disp-0x6FB8)
                    if ins.mnemonic=='mov' and ins.op_str.split(',')[0]=='di' and ins.operands[-1].imm in data_addresses:
                        self.assertEqual(other.operands[-1].imm-anchor,ins.operands[-1].imm-0x6FB8)
                selector_target = records[entry+61]
                self.assertEqual((selector_target.source,selector_target.flags&3),(2,0))
                class_segment = selector_target.target1-1
                class_data = built.segments[class_segment].data
                name = int.from_bytes(class_data[0x83F-24:0x83F-22],'little')
                self.assertEqual(class_data[name:name+8],b'\x07TBitmap')
                self.assertEqual(int.from_bytes(class_data[0x83F-22:0x83F-20],'little'),22)
                class_records = read_segment_fixups(built.data,built.native.segment_records[class_segment],class_data)
                bitmap_ctor = self.ne_pointer_target(class_data,class_records,0x83F+12)
                blocks = {}
                globals_ = []
                seen_rows = set()
                for ins in instructions:
                    at = positions[ins.address]
                    other = actual_ins[at]
                    if ins.address in vmt_args:
                        row_index = vmt_args[ins.address]
                        base,size,values = rows[row_index]
                        self.assertEqual(ins.bytes,b'\xb8'+base.to_bytes(2,'little'))
                        self.assertEqual(other.mnemonic,'mov')
                        self.assertEqual(other.op_str.split(',')[0],'di')
                        row_address = other.operands[-1].imm
                        self.assertGreater(row_address,1)
                        self.assertEqual(data[row_address:row_address+8],
                                         size.to_bytes(2,'little')+((-size)&0xFFFF).to_bytes(2,'little')+b'\x00'*4)
                        for index,(callee_segment,callee) in enumerate(values):
                            target = self.ne_pointer_target(data,data_records,row_address+8+4*index)
                            self.assert_marker_target(built,target,callee,native_pops[(callee_segment,callee)])
                        seen_rows.add(row_index)
                        block = b'\xbf'+row_address.to_bytes(2,'little')
                    elif ins.address-3 in vmt_args:
                        self.assertEqual(ins.bytes,b'\x50')
                        block = b'\x57'
                    elif ins.address in ctor_calls:
                        self.assertEqual(other.bytes[:2],bytes.fromhex('ff1e'))
                        bridge = other.disp
                        target = self.ne_pointer_target(data,data_records,bridge)
                        self.assert_marker_target(built,target,ctor_calls[ins.address],native_pops[(24,ctor_calls[ins.address])])
                        block = bytes.fromhex('ff1e')+bridge.to_bytes(2,'little')
                    elif ins.address in bitmap_selectors:
                        record = records[entry+at+1]
                        self.assertEqual((record.source,record.flags&3,record.target1),(2,0,class_segment+1))
                        self.assertEqual(ins.bytes[0],0xBA)
                        block = b'\xba'+other.bytes[1:3]
                    elif ins.mnemonic=='mov' and ins.op_str.split(',')[0]=='di' and 0x139B<=ins.operands[-1].imm<0x145F:
                        block = b'\xbf'+(entry-(0x145F-ins.operands[-1].imm)).to_bytes(2,'little')
                    else:
                        block = ins.bytes
                    if ins.mnemonic=='mov' and ins.op_str.split(',')[0]=='di' and ins.operands[-1].imm in data_addresses:
                        globals_.append(at)
                    if ins.mnemonic=='lcall' and len(ins.operands)==2 and ins.operands[1].imm==0x535A:
                        self.assertEqual(self.ne_pointer_target(segment.data,records,entry+at+1),bitmap_ctor)
                    blocks[ins.address] = block
                self.assertEqual(seen_rows,set(range(6)))
                self.assertEqual(len(globals_),18)
                expected = b''.join(blocks[i.address] for i in instructions)
                self.assertEqual(len(expected),1727)
                adapted = copy(native)
                adapted.segments = list(native.segments)
                adapted.segments[16] = copy(native.segments[16])
                adapted.segments[16].data = native.segments[16].data[:0x145F]+expected+native.segments[16].data[0x1B24:]
                self.assertIn((0,entry),self.body_matches(adapted,built,16,0x145F,1727,tuple(globals_)))
                checked += 1
        self.assertGreaterEqual(checked,2)

    def ne_pointer_target(self, data, records, offset):
        if offset in records:
            record = records[offset]
            self.assertEqual(record.source,3)
            target = record.target2
        else:
            record = records[offset+2]
            self.assertEqual(record.source,2)
            target = int.from_bytes(data[offset:offset+2],'little')
        self.assertEqual(record.flags&3,0)
        self.assertFalse(record.additive)
        return record.target1-1,target

    def assert_marker_target(self, built, target, marker, pop):
        segment,offset = target
        functions = [f for f in decompile.discover(built.segments[segment]) if f.offset==offset]
        self.assertEqual(len(functions),1)
        body = decompile.procedure_body(built.segments[segment],functions[0])
        values = [i.operands[-1].imm for i in body if i.mnemonic=='mov' and i.operands[-1].type==decompile.capstone.CS_OP_IMM]
        self.assertIn(marker,values)
        self.assertEqual(body[-1].mnemonic,'retf')
        self.assertEqual(body[-1].operands[0].imm if body[-1].operands else 0,pop)

    def test_menu_presentation_preserves_dispatch_text_background_and_show(self):
        from rebrew.formats.ne_relocations import read_segment_fixups

        native = decompile.Image(ROOT/'original/holiday.exe')
        declaration = 'procedure Proc16_0EA8(var A0:TOuter16);'
        body = next(body for decl,body,_ in gen_tree._RECOVERED_FREE_BODIES[16] if decl==declaration)
        painter = next(decl for decl,_,_ in gen_tree._RECOVERED_FREE_BODIES[6] if decl.startswith('procedure Proc6_23D3('))
        source = ROOT/'.scratch/g10-menu-presentation-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nuses Classes,Controls,Forms,Graphics,ExtCtrls;\n'+
                          gen_tree._MEASURED_TYPES[16]+'\nprocedure Run;\n'+declaration+'\n'+painter+'\n'
                          'procedure Proc16_145F(var A0:TOuter16);\nprocedure Proc16_02D9(A0:Word);\nimplementation\n'
                          'var W54FC,W54FE:Word;Gap5500:array[0..$1AB3]of Byte;G6FB4:Pointer;G6FB8:Word;\n'
                          'Pad1826:array[0..3]of Byte;Gap6FBE:array[0..$38F]of Byte;Pad734E:array[0..19]of Byte;Anchor:Word;\n'+
                          painter+'begin end;\nprocedure Proc16_145F(var A0:TOuter16);begin end;\n'
                          'procedure Proc16_02D9(A0:Word);begin end;\n{$F-}\n'
                          'procedure Proc16_0BFB(A0:Integer);begin end;\n{$F+}\n'+body+
                          '\nprocedure Run;var State:TOuter16;begin Proc16_0EA8(State);Anchor:=Ofs(W54FC);end;\nend.\n')
        probes = self.compile_widget_probe(source,'g10-menu-presentation-test','Run;','-$S-')
        self.assertTrue(probes)
        checked = 0
        for path in probes:
            built = decompile.Image(path)
            segment = built.segments[0]
            records = read_segment_fixups(built.data,built.native.segment_records[0],segment.data)
            for function in decompile.discover(segment):
                if function.size!=655:
                    continue
                entry = function.offset
                actual = segment.data[entry:entry+655]
                near = [i for i in decompile.engine().disasm(actual,entry) if i.mnemonic=='call']
                self.assertEqual(len(near),1)
                command = near[0].operands[0].imm&0xFFFF
                self.assertEqual(segment.data[command:command+7],bytes.fromhex('5589e5c9c20200'))
                self.assertEqual(segment.data[entry-5:entry],b'\x02_%\x01_')
                expected = self.menu_presentation_expected(native.segments[16].data[0xEA8:0x1137],entry,command)
                adapted = copy(native)
                adapted.segments = list(native.segments)
                adapted.segments[16] = copy(native.segments[16])
                adapted.segments[16].data = native.segments[16].data[:0xEA8]+expected+native.segments[16].data[0x1137:]
                self.assertIn((0,entry),self.body_matches(adapted,built,16,0xEA8,655))
                self.assert_anchor_fields(adapted,[path],0xEA8,655,(0x54FC,0x54FE,0x6FB4,0x6FB8,0x6FBA,0x7352),0x54FC,16)
                calls = [i for i in decompile.engine().disasm(actual,0) if i.mnemonic=='lcall' and len(i.operands)==2]
                self.assertEqual(len(calls),24)
                for position,native_segment,native_offset,size in ((4,28,0x1B39,203),(23,30,0x56E1,29)):
                    target = records[entry+calls[position].address+1]
                    self.assertIn((target.target1-1,target.target2),self.body_matches(native,built,native_segment,native_offset,size))
                for position,native_offset in ((1,0x179D),(2,0x177B)):
                    target = records[entry+calls[position].address+1]
                    self.assertEqual(built.segments[target.target1-1].data[target.target2:target.target2+34],native.segments[29].data[native_offset:native_offset+34])
                canvas = records[entry+calls[3].address+1]
                canvas_code = built.segments[canvas.target1-1].data[canvas.target2:canvas.target2+247]
                self.assertEqual(canvas_code[:22],native.segments[27].data[0xE60:0xE60+22])
                self.assertEqual(canvas_code[-4:],bytes.fromhex('c9ca0400'))
                checked += 1
        self.assertGreaterEqual(checked,2)

    def menu_presentation_expected(self, raw, entry, command):
        self.assertEqual(len(raw),655)
        expected = bytearray(raw)
        strings = {388:(0xEA3,entry-5),450:(0xEA3,entry-5),512:(0xEA6,entry-2),586:(0xEA6,entry-2)}
        for address,(old,new) in strings.items():
            self.assertEqual(raw[address:address+3],b'\xbf'+old.to_bytes(2,'little'))
            expected[address+1:address+3] = new.to_bytes(2,'little')
        near = [i for i in decompile.engine().disasm(raw,0) if i.mnemonic=='call']
        self.assertEqual(len(near),1)
        ins = near[0]
        self.assertEqual((0xEA8+ins.operands[0].imm)&0xFFFF,0xBFB)
        delta = command-entry-ins.address-ins.size
        expected[ins.address+ins.imm_offset:ins.address+ins.imm_offset+2] = delta.to_bytes(2,'little',signed=True)
        return bytes(expected)

    def test_render_stream_read_preserves_all_thirty_transfers_and_dos_mode(self):
        self.render_stream_probe(0x313A,0xCB7,104,b'\xb3\x3f')

    def test_render_stream_write_preserves_all_thirty_transfers_and_dos_mode(self):
        self.render_stream_probe(0x2EAA,0xCBE,97,b'\xb3\x40')

    def render_stream_probe(self, offset, provider, provider_size, opcode):
        from rebrew.formats.ne_relocations import read_segment_fixups

        native = decompile.Image(ROOT/'original/holiday.exe')
        declaration = f'procedure Proc10_{offset:04X}(var A0:File);'
        body = next(body for decl,body,_ in gen_tree._RECOVERED_FREE_BODIES[10] if decl==declaration)
        source = ROOT/f'.scratch/g10-render-stream-{offset:04x}.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n'+declaration+'\nimplementation\n'
                          'var G667E,G6682,G6686,G668A,G668E,G6692,G6696,G669A,G669E:Pointer;\n'
                          'W66A2,W66A4,W66A6,W66A8,W66AA,W66AC,W66AE,W66B0,W66B2,W66B4,W66B6,W66B8,W66BA:Word;\n'
                          'B66BC,B66BD,B66BE,B66BF,B66C0,B66C1:Byte;G66C2,G66C6:Pointer;Anchor:Word;\n'+body+
                          f'\nprocedure Run;var F:File;begin Proc10_{offset:04X}(F);Anchor:=Ofs(G667E);end;\nend.\n')
        probes = byte_match.compile_probe(source,f'g10-render-stream-{offset:04x}','Run;','-$S-')
        self.assertTrue(probes)
        original = native.segments[10].data[offset:offset+656]
        instructions = list(decompile.engine().disasm(original,0))
        addresses = tuple(i.address for i in instructions if i.mnemonic=='mov' and i.op_str.split(',')[0]=='di')
        self.assertEqual(len(addresses),19)
        self.assertEqual({i.operands[-1].imm for i in instructions if i.address in addresses},
                         set(range(0x66A2,0x66BC,2))|set(range(0x66BC,0x66C2)))
        self.assert_anchor_fields(native,probes,offset,656,
                                  (0x667E,0x6682,0x6686,0x668A,0x668E,0x6692,0x6696,0x669A,0x669E,0x66C2,0x66C6),
                                  0x667E,10,addresses)
        calls = [i for i in instructions if i.mnemonic=='lcall']
        self.assertEqual(len(calls),30)
        for path in probes:
            built = decompile.Image(path)
            matches = [(s,o) for s,o in self.body_matches(native,built,10,offset,656,addresses) if s==0]
            self.assertEqual(len(matches),1)
            segment,entry = matches[0]
            records = read_segment_fixups(built.data,built.native.segment_records[segment],built.segments[segment].data)
            targets = {(records[entry+i.address+1].target1-1,records[entry+i.address+1].target2) for i in calls}
            self.assertEqual(len(targets),1)
            target_segment,target_entry = targets.pop()
            self.assertEqual(built.segments[target_segment].data[target_entry:target_entry+2],opcode)
            self.assertIn((target_segment,target_entry),self.body_matches(native,built,33,provider,provider_size))

    def test_menu_text_loader_preserves_lines_filename_slots_and_addresses(self):
        native = decompile.Image(ROOT/'original/holiday.exe')
        declaration = 'procedure Proc16_1141(A0:Pointer);'
        body = next(body for decl,body,_ in gen_tree._RECOVERED_FREE_BODIES[16] if decl==declaration)
        source = ROOT/'.scratch/g10-menu-text-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n'+declaration+'\nimplementation\n'
                          'var AuktionTxt:array[0..22]of Char;Gap4E8B:array[0..$212C]of Byte;Pad1826:array[0..3]of Byte;Anchor:Word;\n'+body+
                          '\nprocedure Run;begin Proc16_1141(nil);Anchor:=Ofs(AuktionTxt);end;\nend.\n')
        probes = byte_match.compile_probe(source,'g10-menu-text-test','Run;','-$S-')
        self.assertTrue(probes)
        literal = native.segments[16].data[0x1137:0x1141]
        self.assertEqual(literal,b'\x09umenu.txt')
        checked = 0
        for path in probes:
            built = decompile.Image(path)
            for segment in built.segments:
                if segment.index!=0:
                    continue
                for function in decompile.discover(segment):
                    if function.size!=602:
                        continue
                    entry = function.offset
                    self.assertEqual(segment.data[entry-10:entry],literal)
                    expected = bytearray(native.segments[16].data[0x1141:0x139B])
                    self.assertEqual(expected[26:29],bytes.fromhex('bf3711'))
                    expected[27:29] = (entry-10).to_bytes(2,'little')
                    adapted = copy(native)
                    adapted.segments = list(native.segments)
                    adapted.segments[16] = copy(native.segments[16])
                    adapted.segments[16].data = native.segments[16].data[:0x1141]+expected+native.segments[16].data[0x139B:]
                    self.assertIn((segment.index,entry),self.body_matches(adapted,built,16,0x1141,602,(16,)))
                    self.assert_anchor_fields(adapted,[path],0x1141,602,(0x6FBA,),0x4E74,16,(16,))
                    checked += 1
        self.assertGreaterEqual(checked,2)

    def test_calendar_dispatch_preserves_tick_gates_and_actual_near_providers(self):
        native = decompile.Image(ROOT/'original/holiday.exe')
        declaration = 'procedure Proc1_5307;'
        body = next(body for decl,body,_ in gen_tree._RECOVERED_FREE_BODIES[1] if decl==declaration)
        expiry = next(body for decl,body,_ in gen_tree._RECOVERED_FREE_BODIES[1] if 'Proc1_5212' in decl)
        getters = [row for row in gen_tree._RECOVERED_FREE_BODIES[6] if row[0].startswith(('function Proc6_0382(', 'function Proc6_0397('))]
        self.assertEqual(len(getters),2)
        source = ROOT/'.scratch/g10-calendar-dispatch-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n'+declaration+'\n'
                          'type TCur6=packed record Pad:array[0..3]of Byte;B4,B5:Byte;end;PCur6=^TCur6;\n'+
                          '\n'.join(row[0] for row in getters)+'\n'
                          'procedure Proc7_1EE0(A0:Pointer);\nprocedure Proc15_203D(P:Pointer);\nimplementation\n'
                          'var MapShift22:array[0..3155]of Byte;Gap4AEE:array[0..$A03]of Byte;Sel10Board:Pointer;\n'
                          'Gap54F6:array[0..$10DF]of Byte;G65D6:Pointer;Gap65DA:array[0..$21]of Byte;P65FC:Pointer;\n'
                          'Gap6600:array[0..$907]of Byte;W6F08,W6F0A,Anchor:Word;\n'+
                          '\n'.join(row[1] for row in getters)+'\n'
                          'procedure Proc7_1EE0(A0:Pointer);begin end;\nprocedure Proc15_203D(P:Pointer);begin end;\n'
                          '{$F-}\nprocedure Proc1_1BF7(A0:Word);begin end;\n'
                          'procedure Proc1_4F64;begin end;\nprocedure Proc1_0512;begin end;\n'+
                          expiry.replace('KOMPASS.','').replace('SEG15.','')+'\n{$F+}\n'+body+
                          '\nprocedure Run;begin Proc1_5307;Anchor:=Ofs(MapShift22);end;\nend.\n')
        probes = byte_match.compile_probe(source,'g10-calendar-dispatch-test','Run;','-$S-')
        self.assertTrue(probes)
        checked = 0
        for path in probes:
            built = decompile.Image(path)
            expiring = self.body_matches(native,built,1,0x5212,245)
            self.assertEqual(len(expiring),1)
            segment,offset = expiring[0]
            functions = list(decompile.discover(built.segments[segment]))
            prefix = sorted((f for f in functions if f.offset<offset),key=lambda f:f.offset)[-3:]
            self.assertEqual([f.size for f in prefix],[7,5,5])
            targets = {0x1BF7:prefix[0].offset,0x4F64:prefix[1].offset,0x512:prefix[2].offset,0x5212:offset}
            for function in functions:
                if function.size!=153:
                    continue
                entry = function.offset
                raw = native.segments[1].data[0x5307:0x539F]
                instructions = list(decompile.engine().disasm(raw,0))
                blocks,positions = {},{}
                position = 0
                for ins in instructions:
                    block = bytes.fromhex('6a00') if ins.address==22 else ins.bytes
                    if ins.address==22:
                        self.assertEqual(ins.bytes,b'\x55')
                    positions[ins.address] = position
                    blocks[ins.address] = bytearray(block)
                    position += len(block)
                self.assertEqual(position,153)
                seen = set()
                for ins in instructions:
                    if ins.mnemonic=='call':
                        target = (0x5307+ins.operands[0].imm)&0xFFFF
                        self.assertIn(target,targets)
                        delta = targets[target]-entry-positions[ins.address]-ins.size
                        seen.add(target)
                    elif ins.mnemonic.startswith('j'):
                        delta = positions[ins.operands[0].imm]-positions[ins.address]-ins.size
                    else:
                        continue
                    blocks[ins.address][ins.imm_offset:ins.imm_offset+ins.imm_size] = delta.to_bytes(ins.imm_size,'little',signed=True)
                self.assertEqual(seen,set(targets))
                expected = b''.join(blocks[ins.address] for ins in instructions)
                adapted = copy(native)
                adapted.segments = list(native.segments)
                adapted.segments[1] = copy(native.segments[1])
                adapted.segments[1].data = native.segments[1].data[:0x5307]+expected+native.segments[1].data[0x539F:]
                self.assertIn((segment,entry),self.body_matches(adapted,built,1,0x5307,153))
                self.assert_anchor_fields(adapted,[path],0x5307,153,(0x4A84,0x4A86,0x4A88,0x65D6),0x3E9A)
                checked += 1
        self.assertGreaterEqual(checked,2)

    def test_score_submission_preserves_logical_title_flags_stack_and_all_operands(self):
        from rebrew.formats.ne_relocations import read_segment_fixups
        native = decompile.Image(ROOT/'original/holiday.exe')
        raw = native.segments[1].data[0x512:0x5D9]
        original = list(decompile.engine().disasm(raw,0x512))
        self.assertEqual((len(original),len(raw)),(70,199))
        self.assertEqual(native.segments[34].data[0xA02:0xA0A],b'\x07Holiday')
        self.assertEqual(native.segments[34].data[0x71],0)
        data = (ROOT/'src/main/DATAVAL.PAS').read_text()
        def initialized(name):
            # Typed logical views split one pool constant into ordered NAME_Lxxxx pieces.
            pieces = re.findall(r'\b'+name+r'(?:_L[0-9A-F]{4})?: array\[[^\]]+\] of Byte = \(\s*(.*?)\);',data,re.S)
            self.assertTrue(pieces)
            return bytes(int(x,16) for piece in pieces for x in re.findall(r'\$([0-9A-Fa-f]{2})',piece))
        self.assertEqual(initialized('Data0A00')[2:10],b'\x07Holiday')
        self.assertEqual(initialized('Pair0070')[1],0)
        body = next(b for d,b,_ in gen_tree._RECOVERED_FREE_BODIES[1] if d=='procedure Proc1_0512;')
        fixture = body
        for prefix in ('DataVal.','MAP.','DATEN.','GFX.','HIGHSCOR.','SCHLUSS.'):
            fixture = fixture.replace(prefix,'')
        source = ROOT/'.scratch/g10-score-submission-test.pas'
        source.write_text("unit BMATCHU;\n{$F+}\ninterface\nuses SysUtils;\nprocedure Run;\nimplementation\nvar Pair0068:array[0..5]of Byte;\nPair006E:array[0..1]of Byte;Pair0070:array[0..11]of Byte;\nGap007C:array[0..$983]of Byte;\nData0A00:array[0..511]of Byte;\nGap0C00:array[0..$62DF]of Byte;\nG6EE0:Pointer;Gap6EE4:array[0..3]of Byte;G6EE8:Byte;\nPad1751:array[0..25]of Byte;\nAnchor,Marker,FormatAnchor:Word;\nfunction Proc2_0FAA(A:Byte):LongInt;begin Marker:=$FAA;Proc2_0FAA:=0;end;\nfunction Proc6_11A0(N:LongInt):string;begin Marker:=$11A0;Proc6_11A0:='';end;\nprocedure Proc8_1BDF(A,B,C:string;N:LongInt;P:Pointer);begin Marker:=$1BDF;end;\nprocedure Proc13_1016(P:Pointer);begin Marker:=$1016;end;\nfunction Proc1_0C6E(A:Byte):LongInt;begin Marker:=$C6E;Proc1_0C6E:=0;end;\n{$F-}\nfunction Proc1_0297:Boolean;begin Marker:=$297;Proc1_0297:=False;end;\nfunction Proc1_042B:Boolean;begin Marker:=$42B;Proc1_042B:=False;end;\n"+fixture+'\n{$F+}\nprocedure Run;begin Proc1_0512;Anchor:=Ofs(G6EE0);FormatAnchor:=Ofs(SysUtils.ShortDateFormat);end;\nend.\n')
        probes = byte_match.compile_probe(source,'g10-score-submission-test','Run;','-$S-')
        self.assertEqual(len(probes),2)
        native_records = read_segment_fixups(native.data,native.native.segment_records[1],native.segments[1].data)
        native_indices = {i.address:n for n,i in enumerate(original)}
        contracts = {(2,0xFAA):2,(6,0x11A0):4,(8,0x1BDF):20,(13,0x1016):4,(1,0xC6E):2}
        fields = {0x68,0x6A,0x6C,0x6F,0x70,0x71,0x6EE0,0x6EEE}
        for path in probes:
            built = decompile.Image(path)
            code = built.segments[0]
            functions = list(decompile.discover(code))
            candidates = [f for f in functions if f.size==194]
            self.assertEqual(len(candidates),1)
            function = candidates[0]
            actual = list(decompile.procedure_body(code,function))
            self.assertEqual(len(actual),70)
            indices = {i.address:n for n,i in enumerate(actual)}
            records = read_segment_fixups(built.data,built.native.segment_records[0],code.data)
            group = next(s for s in built.segments if built.native.segment_records[s.index].flags&1)
            data_records = read_segment_fixups(built.data,built.native.segment_records[group.index],group.data)
            run = min((f for f in functions if f.offset>function.offset),key=lambda f:f.offset)
            anchors = [i.operands[-1].imm for i in decompile.procedure_body(code,run)
                       if i.mnemonic=='mov' and i.op_str.startswith('ax, 0x')]
            self.assertEqual(len(anchors),2)
            anchor,format_anchor = anchors
            delta = anchor-0x6EE0
            checked,bridges,providers = set(),0,{}
            for left,right in zip(original,actual):
                expected,got = bytearray(left.bytes),bytearray(right.bytes)
                if left.mnemonic=='lcall':
                    identity = self.ne_pointer_target(native.segments[1].data,native_records,left.address+1)
                    if len(right.operands)==2:
                        target = self.ne_pointer_target(code.data,records,right.address+1)
                    else:
                        self.assertEqual(right.bytes[:2],bytes.fromhex('ff1e'))
                        target = self.ne_pointer_target(group.data,data_records,right.disp)
                        self.assertIn(identity,contracts)
                        bridges += 1
                    if identity in contracts:
                        native_function = next(f for f in decompile.discover(native.segments[identity[0]]) if f.offset==identity[1])
                        ret = decompile.procedure_body(native.segments[identity[0]],native_function)[-1]
                        self.assertEqual((ret.mnemonic,ret.operands[0].imm),('retf',contracts[identity]))
                        self.assert_marker_target(built,target,identity[1],contracts[identity])
                    else:
                        self.assertIn(identity,((32,0x1142),(32,0x1808)))
                        native_function = next(f for f in decompile.discover(native.segments[32]) if f.offset==identity[1])
                        if identity[1]==0x1808:
                            self.assertEqual(native_function.size,37)
                            self.assertIn(target,self.body_matches(native,built,32,0x1808,37,(0xB,)))
                            provider = built.segments[target[0]].data
                            format_address = int.from_bytes(provider[target[1]+12:target[1]+14],'little')
                            self.assertEqual(format_address,format_anchor)
                        else:
                            self.assertIn(target,self.body_matches(native,built,32,identity[1],native_function.size))
                    providers[identity] = providers.get(identity,0)+1
                    continue
                if left.mnemonic=='call':
                    self.assertEqual(right.mnemonic,'call')
                    self.assertIn(left.operands[-1].imm,(0x297,0x42B))
                    called = next(f for f in functions if f.offset==right.operands[-1].imm)
                    instructions = decompile.procedure_body(code,called)
                    self.assertTrue(any(i.mnemonic=='mov' and i.operands[-1].type==decompile.capstone.CS_OP_IMM
                                        and i.operands[-1].imm==left.operands[-1].imm for i in instructions))
                    self.assertEqual(instructions[-1].mnemonic,'ret')
                    expected[left.imm_offset:left.imm_offset+left.imm_size]=got[right.imm_offset:right.imm_offset+right.imm_size]
                elif left.mnemonic.startswith('j'):
                    self.assertEqual(native_indices[left.operands[-1].imm],indices[right.operands[-1].imm])
                    expected[left.imm_offset:left.imm_offset+left.imm_size]=got[right.imm_offset:right.imm_offset+right.imm_size]
                elif self.is_ds_address(left):
                    self.assertTrue(self.is_ds_address(right))
                    self.assertEqual(right.disp-left.disp,delta,(left.op_str,right.op_str))
                    checked.add(left.disp)
                    expected[left.disp_offset:left.disp_offset+left.disp_size]=got[right.disp_offset:right.disp_offset+right.disp_size]
                elif left.address==0x54B:
                    self.assertEqual((left.mnemonic,left.op_str),('mov','di, 0xa02'))
                    self.assertEqual(right.operands[-1].imm-left.operands[-1].imm,delta)
                    expected[left.imm_offset:left.imm_offset+left.imm_size]=got[right.imm_offset:right.imm_offset+right.imm_size]
                self.assertEqual(expected,got,(left.op_str,right.op_str))
            self.assertEqual(checked,fields)
            self.assertEqual(bridges,5)
            self.assertEqual(providers,{(2,0xFAA):1,(32,0x1142):1,(32,0x1808):1,(1,0xC6E):1,
                                        (6,0x11A0):1,(8,0x1BDF):1,(13,0x1016):2})
        self.assertIn(body,(ROOT/'src/main/ABRECHNE.PAS').read_text())

    def test_button_press_blit_preserves_logical_coordinates_and_real_providers(self):
        self.assert_logical_button_blit(0x2,114,0x6006,1)

    def test_button_release_blit_preserves_toolbar_special_case_and_real_providers(self):
        self.assert_logical_button_blit(0x74,208,0x600A,2)

    def assert_logical_button_blit(self, offset, size, bitmap, blits):
        import struct
        from rebrew.formats.ne_relocations import read_segment_fixups
        from rebrew.formats.import_table import parse_imports
        native = decompile.Image(ROOT/'original/holiday.exe')
        logical = native.segments[34].data
        starts = (0,25,50,88,113,138,176,201,226,264,289,314,339,364,389,414,439,464,489,514,539,577,615)
        self.assertEqual([struct.unpack_from('<hh',logical,0x12C0+i*4) for i in range(23)],
                         [(x,x+24) for x in starts])
        declarations = (ROOT/'src/main/DATAVAL.PAS').read_text()
        def data_bytes(name):
            # Typed logical views split one pool constant into ordered NAME_Lxxxx pieces.
            pieces = re.findall(r'\b'+name+r'(?:_L[0-9A-F]{4})?: array\[[^\]]+\] of Byte = \(\s*(.*?)\);',declarations,re.S)
            self.assertTrue(pieces)
            return bytes(int(x,16) for piece in pieces for x in re.findall(r'\$([0-9A-Fa-f]{2})',piece))
        self.assertEqual((data_bytes('Pair12AA')+data_bytes('PadData1200_00CA'))[22:114],logical[0x12C0:0x131C])
        declaration = f'procedure Proc10_{offset:04X}(A0: ShortInt);'
        body = next(b for d,b,_ in gen_tree._RECOVERED_FREE_BODIES[10] if d==declaration)
        source = ROOT/f'.scratch/g10-button-{offset:04x}-test.pas'
        source.write_text('unit BMATCHU;\n{$F+}\ninterface\nuses ExtCtrls,Graphics,WinProcs;\nprocedure Run;\nimplementation\nvar Pair12AA:array[0..31]of Byte;\nGap12CA:array[0..$4D17]of Byte;\nW5FE2:Word;\nPad5FE4:array[0..69]of Byte;\nGap602A:array[0..31]of Byte;\nPad604A:array[0..1]of Byte;\nGap604C:array[0..$4E5]of Byte;\nP6532:Pointer;\nAnchor:Word;\n'+body.replace('MAP.','').replace('DataVal.','')+
                          f'\nprocedure Run;begin Proc10_{offset:04X}(0);Anchor:=Ofs(W5FE2);end;\nend.\n')
        probes = byte_match.compile_probe(source,f'g10-button-{offset:04x}-test','Run;','-$S-')
        self.assertEqual(len(probes),2)
        self.assert_anchor_fields(native,probes,offset,size,(0x12C0,0x5FE2,bitmap,0x604A,0x6532),0x5FE2,10)
        raw = native.segments[10].data[offset:offset+size]
        instructions = list(decompile.engine().disasm(raw,0))
        original_records = read_segment_fixups(native.data,native.native.segment_records[10],native.segments[10].data)
        for path in probes:
            built = decompile.Image(path)
            matches = self.body_matches(native,built,10,offset,size)
            self.assertEqual(len(matches),1)
            segment,entry = matches[0]
            code = built.segments[segment]
            records = read_segment_fixups(built.data,built.native.segment_records[segment],code.data)
            imported = parse_imports(path)
            providers = {}
            for ins in instructions:
                if ins.mnemonic!='lcall':
                    continue
                at = ins.address
                record = original_records.get(offset+at+1) or original_records[offset+at+3]
                other = records.get(entry+at+1) or records[entry+at+3]
                if record.flags&3==1:
                    self.assertEqual((record.target2,other.flags&3,other.target2),(34,1,34))
                    self.assertEqual(imported[other.target1-1]['dll'],'GDI')
                    identity = 'BitBlt'
                else:
                    identity = self.ne_pointer_target(native.segments[10].data,original_records,offset+at+1)
                    self.assertIn(identity,((28,0x56AC),(28,0x1F2E),(27,0xE60)))
                    target = self.ne_pointer_target(code.data,records,entry+at+1)
                    if identity==(27,0xE60):
                        provider = built.segments[target[0]].data[target[1]:target[1]+247]
                        self.assertEqual(provider[:22],native.segments[27].data[0xE60:0xE60+22])
                        self.assertEqual(provider[-4:],bytes.fromhex('c9ca0400'))
                    elif identity==(28,0x56AC):
                        expected = bytearray(native.segments[28].data[0x56AC:0x573B])
                        provider = built.segments[target[0]].data[target[1]:target[1]+143]
                        provider_records = read_segment_fixups(built.data,built.native.segment_records[target[0]],
                                                              built.segments[target[0]].data)
                        native_provider_records = read_segment_fixups(native.data,native.native.segment_records[28],
                                                                     native.segments[28].data)
                        for at,callee in ((0x21,0x4D2B),(0x3B,0x3DBE),(0x5A,0x554B)):
                            self.assertEqual(expected[at:at+1],b'\xb8')
                            selector = provider_records[target[1]+at+4]
                            self.assertEqual((selector.source,selector.flags&3),(2,0))
                            pointer = selector.target1-1,int.from_bytes(provider[at+1:at+3],'little')
                            if callee==0x4D2B:
                                # The first pointer is TBitmapCanvas's VMT, not a callback.
                                vmt = built.segments[pointer[0]].data
                                self.assertEqual(vmt[pointer[1]+24:pointer[1]+38],b'\x0dTBitmapCanvas')
                                self.assertEqual(vmt[pointer[1]-22:pointer[1]-20],b'\x33\x00')
                            else:
                                callback = next(f for f in decompile.discover(native.segments[28]) if f.offset==callee)
                                self.assertIn(pointer,self.body_matches(native,built,28,callee,callback.size))
                            expected[at+1:at+3] = provider[at+1:at+3]
                            expected[at+4:at+6] = provider[at+4:at+6]
                        for at,callee in ((0x13,0x5861),(0x29,0x4DFF)):
                            self.assertEqual(self.ne_pointer_target(native.segments[28].data,native_provider_records,
                                                                   0x56AC+at+1),(28,callee))
                            pointer = self.ne_pointer_target(built.segments[target[0]].data,provider_records,target[1]+at+1)
                            called = next(f for f in decompile.discover(built.segments[pointer[0]]) if f.offset==pointer[1])
                            original_called = next(f for f in decompile.discover(native.segments[28]) if f.offset==callee)
                            self.assertEqual(called.size,original_called.size)
                            expected[at+1:at+5] = provider[at+1:at+5]
                        self.assertEqual(expected,provider)
                    else:
                        function = next(f for f in decompile.discover(native.segments[identity[0]]) if f.offset==identity[1])
                        self.assertIn(target,self.body_matches(native,built,identity[0],identity[1],function.size))
                providers[identity] = providers.get(identity,0)+1
            self.assertEqual(providers,{(28,0x56AC):blits,(28,0x1F2E):2*blits,(27,0xE60):blits,'BitBlt':blits})

    def test_accounting_phases_preserve_full_body_branches_storage_and_providers(self):
        from rebrew.formats.ne_relocations import read_segment_fixups
        native = decompile.Image(ROOT/'original/holiday.exe')
        original = list(decompile.engine().disasm(native.segments[1].data[0x1BF7:0x4F64],0x1BF7))
        self.assertEqual((len(original),sum(i.size for i in original)),(4368,13165))
        native_records = read_segment_fixups(native.data,native.native.segment_records[1],native.segments[1].data)
        body = next(b for d,b,_ in gen_tree._RECOVERED_FREE_BODIES[1] if d=='procedure Proc1_1BF7(A0: Word);')
        fixture = body
        for prefix in ('DataVal.','DATEN.','SEG15.','GELD.','UEBERMAP.','DARSTELL.','MENU.','BAUEN.'):
            fixture = fixture.replace(prefix,'')
        source = ROOT/'.scratch/g10-accounting-phases-test.pas'
        source.write_text('unit BMATCHU;\n{$F+}\ninterface\ntype\n  TRow1 = packed record\n    Pair: LongInt;\n    Cells: array[0..9] of LongInt;\n  end;\n  TBoard1 = packed record\n    Head: LongInt;\n    Mid: array[0..9] of LongInt;\n    Rows: array[0..2] of TRow1;\n    Tail: array[3..9] of LongInt;\n  end;\n  PBoard1 = ^TBoard1;\nprocedure Run;\nimplementation\ntype TGrid22=array[0..0,0..250]of Byte;PGrid22=^TGrid22;\nTFar14L=packed record Value:LongInt;end;PFar14L=^TFar14L;\nvar\nGap0000:array[0..75]of Byte;\nPair004C:array[0..1]of Byte;\nGap004E:array[0..7]of Byte;\nPair0056:array[0..1]of Byte;\nPair0058:array[0..3]of Byte;\nGap005C:array[0..17]of Byte;\nPair006E:array[0..1]of Byte;\nPair0070:array[0..11]of Byte;\nGap007C:array[0..4685]of Byte;\nPadData1200_00CA:array[0..127]of Byte;\nGap134A:array[0..181]of Byte;\nData1400:array[0..511]of Byte;\nGap1600:array[0..10393]of Byte;\nMapShift22:array[0..3765]of Byte;\nGap4D50:array[0..1953]of Byte;\nSel10Board:Pointer;\nGap54F6:array[0..29]of Byte;\nG5514:PGrid22;\nG5518:PGrid22;\nGap551C:array[0..19]of Byte;\nW5530:Word;\nW5532:Word;\nGap5534:array[0..4033]of Byte;\nPad64F6:array[0..31]of Byte;\nGap6516:array[0..31]of Byte;\nPad6536:array[0..3]of Byte;\nGap653A:array[0..2505]of Byte;\nG6F04:PFar14L;\nGap6F08:array[0..3]of Byte;\nW6F0C:array[0..3]of Byte;\nW6F10:array[0..3]of Byte;\nW6F14:array[0..3]of Byte;\nGap6F18:array[0..5]of Byte;\nPad1786:array[0..5]of Byte;\nG6F24:Pointer;\nGap6F28:array[0..785]of Byte;\nG723A:Pointer;\nGap723E:array[0..303]of Byte;\nG736E:Pointer;\nG7372:Pointer;\nAnchor,Marker:Word;G004C:ShortInt absolute Pair004C;\nfunction Proc1_05D9(A0: Byte): LongInt;\nbegin Marker:=$05D9;Proc1_05D9:=0;end;\nfunction Proc1_062C: LongInt;\nbegin Marker:=$062C;Proc1_062C:=0;end;\nprocedure Proc15_05A0(A0: Word);\nbegin Marker:=$05A0;end;\nprocedure Proc15_01E7(A0, A1, A2: Word);\nbegin Marker:=$01E7;end;\nprocedure Proc14_1419(I: ShortInt; N: LongInt; G: PFar14L);\nbegin Marker:=$1419;end;\nprocedure Proc14_2617(var P: TFar14L);\nbegin Marker:=$2617;end;\nfunction Proc6_180D(Row, Col: Integer): Byte;\nbegin Marker:=$180D;Proc6_180D:=0;end;\nfunction Proc6_0F53(A, B: LongInt): LongInt;\nbegin Marker:=$0F53;Proc6_0F53:=0;end;\nprocedure Proc16_0123;\nbegin Marker:=$0123;end;\nprocedure Proc23_1534(A0, A1, A2, A3: Word; A4: Pointer);\nbegin Marker:=$1534;end;\nprocedure Proc10_264D(A0, A1, A2, A3: Integer);\nbegin Marker:=$264D;end;\nprocedure Proc15_0172(A0, A1, A2: Word);\nbegin Marker:=$0172;end;\nprocedure Proc15_014C(A0: Word);\nbegin Marker:=$014C;end;\nprocedure Proc15_0780(A0: Pointer);\nbegin Marker:=$0780;end;\nprocedure Proc2_2493(A0: Word);\nbegin Marker:=$2493;end;\nfunction Proc6_0F19(A, B: LongInt): LongInt;\nbegin Marker:=$0F19;Proc6_0F19:=0;end;\nfunction Proc1_0B0B(A0: Byte): LongInt;\nbegin Marker:=$0B0B;Proc1_0B0B:=0;end;\nprocedure Proc2_3006(A0: Word; A1, A2, A3, A4: LongInt; A5, A6: Word);\nbegin Marker:=$3006;end;\nfunction Proc1_0C6E(A0: Byte): LongInt;\nbegin Marker:=$0C6E;Proc1_0C6E:=0;end;\nfunction Proc2_1D62(N: LongInt): LongInt;\nbegin Marker:=$1D62;Proc2_1D62:=0;end;\nfunction Proc2_1E05(N: LongInt): LongInt;\nbegin Marker:=$1E05;Proc2_1E05:=0;end;\nprocedure Proc2_1AE2(A0, A1, A2: Word);\nbegin Marker:=$1AE2;end;\nfunction Proc2_1C86(A0: LongInt): LongInt;\nbegin Marker:=$1C86;Proc2_1C86:=0;end;\nprocedure Proc14_210A(A0: Pointer);\nbegin Marker:=$210A;end;\nprocedure Proc21_302E;\nbegin Marker:=$302E;end;\n{$F-}\nfunction Proc1_097F(A0: LongInt): Byte;\nbegin Marker:=$097F;Proc1_097F:=0;end;\nprocedure Proc1_0F37(A0:Pointer);\nbegin Marker:=$0F37;end;\nfunction Proc1_0D10(A0: LongInt; A1: ShortInt): LongInt;\nbegin Marker:=$0D10;Proc1_0D10:=0;end;\nfunction Proc1_0DE9(A0, A1: LongInt; A2: ShortInt): LongInt;\nbegin Marker:=$0DE9;Proc1_0DE9:=0;end;\nfunction Proc1_0863(N: LongInt; B: Byte): Byte;\nbegin Marker:=$0863;Proc1_0863:=0;end;\nfunction Proc1_0776(N: LongInt; A0, A1: Byte): Byte;\nbegin Marker:=$0776;Proc1_0776:=0;end;\nfunction Proc1_0907(A0: LongInt; A1: ShortInt): Byte;\nbegin Marker:=$0907;Proc1_0907:=0;end;\nprocedure Proc1_09C8(P: PBoard1);\nbegin Marker:=$09C8;end;\nfunction Proc1_06B6(A0, A1: LongInt): Byte;\nbegin Marker:=$06B6;Proc1_06B6:=0;end;\nfunction Proc1_0EA1(A0, A1: LongInt; A2: ShortInt): LongInt;\nbegin Marker:=$0EA1;Proc1_0EA1:=0;end;\nfunction Proc1_0002(A0: Byte): Boolean;\nbegin Marker:=$0002;Proc1_0002:=False;end;\nprocedure Proc1_15DD(A0: Word);\nbegin Marker:=$15DD;end;\nprocedure Proc1_16BE(A0: Word);\nbegin Marker:=$16BE;end;\n'+fixture+'\n{$F+}\nprocedure Run;begin Proc1_1BF7(2);Anchor:=Ofs(G5514);end;\nend.\n')
        probes = byte_match.compile_probe(source,'g10-accounting-phases-test','Run;','-$S-')
        self.assertEqual(len(probes),2)
        bridge_targets = {(15,0x5A0),(15,0x14C),(15,0x172),(15,0x1E7),(2,0x2493),(2,0x1AE2)}
        fields = {i.disp for i in original if self.is_ds_address(i)}
        self.assertEqual(len(fields),105)
        native_indices = {i.address:n for n,i in enumerate(original)}
        for path in probes:
            built = decompile.Image(path)
            code = built.segments[0]
            functions = list(decompile.discover(code))
            candidates = [f for f in functions if f.size==13145]
            self.assertEqual(len(candidates),1)
            function = candidates[0]
            actual = list(decompile.procedure_body(code,function))
            self.assertEqual(len(actual),len(original))
            indices = {i.address:n for n,i in enumerate(actual)}
            records = read_segment_fixups(built.data,built.native.segment_records[0],code.data)
            groups = [s for s in built.segments if built.native.segment_records[s.index].flags&1]
            self.assertEqual(len(groups),1)
            data = groups[0]
            data_records = read_segment_fixups(built.data,built.native.segment_records[data.index],data.data)
            run = min((f for f in functions if f.offset>function.offset),key=lambda f:f.offset)
            anchors = [i.operands[-1].imm for i in decompile.procedure_body(code,run)
                       if i.mnemonic=='mov' and i.op_str.startswith('ax, 0x')]
            self.assertEqual(len(anchors),1)
            delta = anchors[0]-0x5514
            bridge_count = 0
            checked_far,checked_near,checked_fields = set(),set(),set()
            for left,right in zip(original,actual):
                expected,got = bytearray(left.bytes),bytearray(right.bytes)
                if left.mnemonic=='lcall':
                    identity = self.ne_pointer_target(native.segments[1].data,native_records,left.address+1)
                    if right.mnemonic=='lcall' and len(right.operands)==2:
                        target = self.ne_pointer_target(code.data,records,right.address+1)
                    else:
                        self.assertEqual((right.mnemonic,right.bytes[:2]),('lcall',bytes.fromhex('ff1e')))
                        self.assertIn(identity,bridge_targets)
                        target = self.ne_pointer_target(data.data,data_records,right.disp)
                        bridge_count += 1
                    segment,callee = identity
                    if segment==33:
                        if callee in (0x148C,0x14A4,0x14E1):
                            self.assert_stock_arithmetic_target(native,built,target,callee)
                        elif callee==0x1899:
                            self.assertEqual(built.segments[target[0]].data[target[1]:target[1]+32],
                                             native.segments[33].data[callee:callee+32])
                        else:
                            self.assertEqual(callee,0x1D8C)
                            provider = built.segments[target[0]].data[target[1]:target[1]+29]
                            self.assertEqual(provider[3:],native.segments[33].data[callee+3:callee+29])
                            seed = next(decompile.engine().disasm(provider,target[1])).operands[-1].imm
                            seed_body = list(decompile.engine().disasm(built.segments[target[0]].data[seed:seed+54],seed))
                            seed_native = list(decompile.engine().disasm(native.segments[33].data[0x1DE9:0x1E1F],0x1DE9))
                            self.assertEqual(len(seed_body),len(seed_native))
                            seed_delta = seed_body[0].disp-0x4A06
                            for a,b in zip(seed_native,seed_body):
                                e,g = bytearray(a.bytes),bytearray(b.bytes)
                                if self.is_ds_address(a):
                                    self.assertEqual(b.disp-a.disp,seed_delta)
                                    e[a.disp_offset:a.disp_offset+a.disp_size]=g[b.disp_offset:b.disp_offset+b.disp_size]
                                elif a.mnemonic=='mul':
                                    self.assertEqual(b.disp,seed+54)
                                    e[a.disp_offset:a.disp_offset+a.disp_size]=g[b.disp_offset:b.disp_offset+b.disp_size]
                                self.assertEqual(e,g)
                            self.assertEqual(built.segments[target[0]].data[seed+54:seed+56],
                                             native.segments[33].data[0x1E1F:0x1E21])
                    else:
                        callee_function = next(f for f in decompile.discover(native.segments[segment]) if f.offset==callee)
                        ret = decompile.procedure_body(native.segments[segment],callee_function)[-1]
                        self.assertEqual(ret.mnemonic,'retf')
                        self.assert_marker_target(built,target,callee,ret.operands[0].imm if ret.operands else 0)
                    checked_far.add(identity)
                    continue
                if left.mnemonic=='call':
                    self.assertEqual(right.mnemonic,'call')
                    callee = left.operands[-1].imm
                    provider = next(f for f in functions if f.offset==right.operands[-1].imm)
                    called = decompile.procedure_body(code,provider)
                    self.assertTrue(any(i.mnemonic=='mov' and i.operands[-1].type==decompile.capstone.CS_OP_IMM
                                        and i.operands[-1].imm==callee for i in called))
                    original_function = next(f for f in decompile.discover(native.segments[1]) if f.offset==callee)
                    ret = decompile.procedure_body(native.segments[1],original_function)[-1]
                    self.assertEqual((called[-1].mnemonic,called[-1].op_str),(ret.mnemonic,ret.op_str))
                    checked_near.add(callee)
                    expected[left.imm_offset:left.imm_offset+left.imm_size]=got[right.imm_offset:right.imm_offset+right.imm_size]
                elif left.mnemonic.startswith('j'):
                    self.assertEqual(native_indices[left.operands[-1].imm],indices[right.operands[-1].imm])
                    expected[left.imm_offset:left.imm_offset+left.imm_size]=got[right.imm_offset:right.imm_offset+right.imm_size]
                elif self.is_ds_address(left):
                    self.assertTrue(self.is_ds_address(right))
                    self.assertEqual(right.disp-left.disp,delta)
                    checked_fields.add(left.disp)
                    expected[left.disp_offset:left.disp_offset+left.disp_size]=got[right.disp_offset:right.disp_offset+right.disp_size]
                self.assertEqual(expected,got,(hex(left.address),left.op_str,right.op_str))
            self.assertEqual((bridge_count,len(checked_far),len(checked_near)),(20,30,13))
            self.assertEqual(checked_fields,fields)
        self.assertIn(body,(ROOT/'src/main/ABRECHNE.PAS').read_text())

    def test_layered_tile_renderer_preserves_full_extent_tables_and_all_operands(self):
        from rebrew.formats.ne_relocations import read_segment_fixups
        from rebrew.formats.import_table import parse_imports
        native = decompile.Image(ROOT/'original/holiday.exe')
        raw = native.segments[10].data[0xE68:0x21B7]
        self.assertEqual(len(raw),4943)
        self.assertEqual(raw[-3:],bytes.fromhex('c20600'))
        self.assertEqual(raw[0x1E9D-0xE68],0x9A)
        instructions = list(decompile.engine().disasm(raw,0))
        self.assertEqual(sum(i.size for i in instructions),4943)
        native_records = read_segment_fixups(native.data,native.native.segment_records[10],native.segments[10].data)
        split = native_records[0x1E9E]
        self.assertEqual((split.source,split.flags&3,split.target2),(3,1,34))
        body = next(b for d,b,_ in gen_tree._RECOVERED_FREE_BODIES[10] if d=='procedure Proc10_0E68(First,Last,Shift:Integer);')
        source = ROOT/'.scratch/g10-layered-renderer-test.pas'
        source.write_text('unit BMATCHU;\n{$F+}\ninterface\nuses ExtCtrls,Graphics,WinProcs;\ntype\n  PPChar10 = ^PChar;\n  TRec10 = packed record\n    K: Byte;\n    P1: array[1..5] of Byte;\n    F6: Byte;\n    F7: Byte;\n    F8: Byte;\n    F9: Byte;\n    FA: Byte;\n    FB: Byte;\n    W0C: Integer;\n    Rest: array[0..7] of Byte;\n  end;\n  PRec10 = ^TRec10;\n  TRow16 = packed record\n    F0, F1, F2, F3, F4, F5: Byte;\n    F6, F7, F8, F9: Byte;\n    FA, FB: Byte;\n    W0C: Integer;\n    Rest: array[0..1] of Byte;\n  end;\n  TArr16 = array[0..255] of TRow16;\n  PSel16 = ^TArr16;\nprocedure Run;\nimplementation\ntype TGrid22=array[0..0,0..250]of Byte;PGrid22=^TGrid22;\nvar\nGap0000:array[0..85]of Byte;\nPair0056:array[0..1]of Byte;\nPair0058:array[0..3]of Byte;\nGap005C:array[0..19]of Byte;\nPair0070:array[0..11]of Byte;\nPredPair:array[0..1]of Byte;\nGap007E:array[0..7]of Byte;\nPair0086:array[0..1]of Byte;\nGap0088:array[0..27]of Byte;\nPair00A4:array[0..93]of Byte;\nGap0102:array[0..4349]of Byte;\nPadData1200_0000:array[0..137]of Byte;\nGap128A:array[0..31]of Byte;\nPair12AA:array[0..31]of Byte;\nGap12CA:array[0..1845]of Byte;\nData1A00_0000:array[0..141]of Byte;\nGap1A8E:array[0..14925]of Byte;\nPad54DC:array[0..9]of Byte;\nTbl54E6:Pointer;\nPad54EA:array[0..7]of Byte;\nSel10Board:Pointer;\nPad54F6:array[0..3]of Byte;\nGap54FA:array[0..5]of Byte;\nMap0:PGrid22;\nMapTileA:PGrid22;\nMapTileMid:PGrid22;\nMapTileC:PGrid22;\nG5510:PGrid22;\nG5514:PGrid22;\nG5518:PGrid22;\nGap551C:array[0..19]of Byte;\nW5530:Word;\nW5532:Word;\nW5534:Word;\nGap5536:array[0..2697]of Byte;\nW5FC0:Word;\nW5FC2:Word;\nGap5FC4:array[0..9]of Byte;\nW5FCE:Word;\nGap5FD0:array[0..17]of Byte;\nW5FE2:Word;\nGap5FE4:array[0..145]of Byte;\nW6076:Word;\nGap6078:array[0..11]of Byte;\nW6084:Word;\nW6086:Word;\nW6088:Word;\nW608A:Word;\nGap608C:array[0..1189]of Byte;\nP6532:Pointer;\nGap6536:array[0..327]of Byte;\nG667E:array[0..75]of Byte;\nAnchor,Marker:Word;\nG0056:ShortInt absolute Pair0056;\nG0058:ShortInt absolute Pair0058;\nG0086:ShortInt absolute Pair0086;\nPred7c:ShortInt absolute PredPair;\nI5530:Integer absolute W5530;I5532:Integer absolute W5532;\nprocedure Proc6_1418;begin Marker:=$1418;end;\nfunction Proc10_075E(A,B:Integer):Byte;begin Marker:=$75E;Proc10_075E:=0;end;\nfunction Proc6_208D(A,B:Integer):Byte;begin Marker:=$208D;Proc6_208D:=0;end;\nfunction Proc6_1FDB(A,B:Integer):Byte;begin Marker:=$1FDB;Proc6_1FDB:=0;end;\nfunction Proc6_0F53(A,B:LongInt):LongInt;begin Marker:=$F53;Proc6_0F53:=0;end;\nfunction Proc10_0997(P:PRec10;X:Byte):Byte;begin Marker:=$997;Proc10_0997:=0;end;\n{$F-}\n'+body.replace('DataVal.','')+
                          '\n{$F+}\nprocedure Run;begin Proc10_0E68(0,19,0);Anchor:=Ofs(G667E);end;\nend.\n')
        probes = byte_match.compile_probe(source,'g10-layered-renderer-test','Run;','-$S-')
        self.assertTrue(probes)
        fields = (86, 88, 89, 115, 124, 134, 172, 4610, 4620, 4624, 4626, 4628, 4630, 4632, 4798, 6794, 21726, 21730, 21734, 21738, 21742, 21746, 21750, 21760, 21764, 21768, 21772, 21776, 21780, 21784, 21808, 21810, 21812, 24512, 24514, 24526, 24546, 24694, 24708, 24710, 24712, 24714, 25906, 26238, 26242, 26246, 26250, 26254, 26258, 26262, 26266, 26270, 26274, 26276, 26278, 26280, 26282, 26284, 26286, 26288, 26290, 26292, 26294, 26296, 26298, 26300, 26301, 26302, 26303, 26304, 26305, 26306, 26310)
        immediates = (971,4424)
        contracts = {0x1418:(6,0),0x75E:(10,4),0x208D:(6,4),0xF53:(6,8),0x1FDB:(6,4),0x997:(10,6)}
        checked = 0
        for path in probes:
            built = decompile.Image(path)
            matches = self.body_matches(native,built,10,0xE68,4943,immediates)
            self.assertEqual(len(matches),1)
            self.assert_anchor_fields(native,[path],0xE68,4943,fields,0x667E,10,immediates)
            segment,entry = matches[0]
            code = built.segments[segment]
            records = read_segment_fixups(built.data,built.native.segment_records[segment],code.data)
            imports = parse_imports(path)
            counted = {}
            for ins in instructions:
                if ins.mnemonic!='lcall':
                    continue
                at = ins.address
                record = native_records.get(0xE68+at+1) or native_records[0xE68+at+3]
                other = records.get(entry+at+1) or records[entry+at+3]
                if record.flags&3==1:
                    self.assertEqual((record.target2,other.source,other.flags&3,other.target2),(34,3,1,34))
                    self.assertEqual(imports[other.target1-1]['dll'],'GDI')
                    callee = 'BitBlt'
                else:
                    callee = ins.operands[-1].imm
                    target = self.ne_pointer_target(code.data,records,entry+at+1)
                    if callee in contracts:
                        self.assertEqual(record.target1-1,contracts[callee][0])
                        self.assert_marker_target(built,target,callee,contracts[callee][1])
                    elif callee==0x1F2E:
                        self.assertEqual(record.target1-1,28)
                        self.assertIn(target,self.body_matches(native,built,28,0x1F2E,45))
                    else:
                        self.assertEqual((record.target1-1,callee),(27,0xE60))
                        provider = built.segments[target[0]].data[target[1]:target[1]+247]
                        self.assertEqual(provider[:22],native.segments[27].data[0xE60:0xE60+22])
                        self.assertEqual(provider[-4:],bytes.fromhex('c9ca0400'))
                counted[callee] = counted.get(callee,0)+1
            self.assertEqual(counted,{'BitBlt':20,0x1418:1,0xE60:1,0x1F2E:1,0x75E:1,0x208D:1,0x997:2,0xF53:16,0x1FDB:2})
            checked += 1
        self.assertEqual(checked,2)
        whole = decompile.Image(ROOT/'bin/main/HOLIDAY.EXE')
        self.assertEqual(len(self.body_matches(native,whole,10,0xE68,4943,immediates)),1)

    def test_owner_line_preserves_boolean_outputs_directions_and_callee_bindings(self):
        from rebrew.formats.ne_relocations import read_segment_fixups
        native = decompile.Image(ROOT/'original/holiday.exe')
        raw = native.segments[16].data[0x3216:0x3C3C]
        instructions = list(decompile.engine().disasm(raw,0))
        native_records = read_segment_fixups(native.data,native.native.segment_records[16],native.segments[16].data)
        body = next(b for d,b,_ in gen_tree._RECOVERED_FREE_BODIES[16] if d.startswith('function Proc16_3216('))
        source = ROOT/'.scratch/g10-owner-line-test.pas'
        source.write_text('unit BMATCHU;\n{$F+}\ninterface\nprocedure Run;\nimplementation\ntype TGrid22=array[0..0,0..250]of Byte;PGrid22=^TGrid22;\nvar Pair0056:array[0..1]of Byte;Gap0058:array[0..$54BB]of Byte;G5514:PGrid22;\n Gap5518:array[0..$E2B]of Byte;G6344,G6346:Word;Pad6348:array[0..3]of Byte;\n Pair634C:array[0..1]of Byte;Gap634E:array[0..$CF5]of Byte;Pad7044:array[0..11]of Byte;\n Anchor,Marker:Word;G0056:ShortInt absolute Pair0056;G634C:Byte absolute Pair634C;\nfunction Proc16_2831(A,B:Word):Boolean;begin Marker:=$2831;Proc16_2831:=False;end;\nfunction Proc16_2A82(A,B:Word):Boolean;begin Marker:=$2A82;Proc16_2A82:=False;end;\nprocedure Proc16_2B0C(A,B:Word);begin Marker:=$2B0C;end;\nfunction Proc0_3E0D(A,B:Integer):Integer;begin Marker:=$3E0D;Proc0_3E0D:=0;end;\nfunction Proc0_3E8D(A,B:Integer):Integer;begin Marker:=$3E8D;Proc0_3E8D:=0;end;\nfunction Proc0_3F15(A,B:Integer):Integer;begin Marker:=$3F15;Proc0_3F15:=0;end;\nprocedure Proc20_30B6(A:Word);begin Marker:=$30B6;end;\n{$F-}\nprocedure Proc16_2E6A(A,B:Word);begin Marker:=$2E6A;end;\n{$F+}\n'+body.replace('DataVal.','').replace('SOUND.','')+
                          '\nprocedure Run;var X,Y:Byte;N:LongInt;B:Boolean;begin B:=Proc16_3216(1,2,3,4,5,X,Y,N);Anchor:=Ofs(G5514);end;\nend.\n')
        probes = byte_match.compile_probe(source,'g10-owner-line-test','Run;','-$S-')
        self.assertTrue(probes)
        identities = {0x2831:(16,4),0x2A82:(16,4),0x2B0C:(16,4),
                      0x3E0D:(0,4),0x3E8D:(0,4),0x3F15:(0,4),0x30B6:(20,2)}
        checked = 0
        for path in probes:
            built = decompile.Image(path)
            code = built.segments[0]
            records = read_segment_fixups(built.data,built.native.segment_records[0],code.data)
            functions = list(decompile.discover(code))
            for function in functions:
                if function.size!=2598:
                    continue
                entry = function.offset
                actual = code.data[entry:entry+2598]
                others = {i.address:i for i in decompile.engine().disasm(actual,entry)}
                expected = bytearray(raw)
                near_count,far_count = 0,0
                for ins in instructions:
                    if ins.mnemonic=='call':
                        self.assertEqual((0x3216+ins.operands[0].imm)&0xFFFF,0x2E6A)
                        other = others[entry+ins.address]
                        target = other.operands[0].imm&0xFFFF
                        helper, = [f for f in functions if f.offset==target]
                        code_ins = decompile.procedure_body(code,helper)
                        self.assertTrue(any(i.mnemonic=='mov' and i.operands[-1].type==decompile.capstone.CS_OP_IMM
                                            and i.operands[-1].imm==0x2E6A for i in code_ins))
                        self.assertEqual((code_ins[-1].mnemonic,code_ins[-1].operands[0].imm),('ret',4))
                        expected[ins.address+1:ins.address+3] = other.bytes[1:3]
                        near_count += 1
                    elif ins.mnemonic=='lcall':
                        callee = ins.operands[-1].imm
                        record = native_records[0x3216+ins.address+3]
                        self.assertEqual((record.source,record.flags&3,record.target1-1),(2,0,identities[callee][0]))
                        target = self.ne_pointer_target(code.data,records,entry+ins.address+1)
                        self.assert_marker_target(built,target,callee,identities[callee][1])
                        far_count += 1
                self.assertEqual((near_count,far_count),(4,53))
                adapted = copy(native)
                adapted.segments = list(native.segments)
                adapted.segments[16] = copy(native.segments[16])
                adapted.segments[16].data = native.segments[16].data[:0x3216]+expected+native.segments[16].data[0x3C3C:]
                self.assertIn((0,entry),self.body_matches(adapted,built,16,0x3216,2598))
                self.assert_anchor_fields(adapted,[path],0x3216,2598,(0x56,0x5514,0x6344,0x6346,0x634C,0x704E),0x5514,16)
                self.assertEqual(actual[-3:],bytes.fromhex('ca1600'))
                self.assertEqual(actual[:4],bytes.fromhex('c8080000'))
                checked += 1
        self.assertEqual(checked,2)

    def test_menu_rows_preserve_filters_colors_bars_and_selected_cost(self):
        from rebrew.formats.ne_relocations import read_segment_fixups
        from rebrew.formats.import_table import parse_imports
        native = decompile.Image(ROOT/'original/holiday.exe')
        raw = native.segments[16].data[0x2D9:0xBE9]
        instructions = list(decompile.engine().disasm(raw,0))
        native_records = read_segment_fixups(native.data,native.native.segment_records[16],native.segments[16].data)
        body = next(b for d,b,_ in gen_tree._RECOVERED_FREE_BODIES[16] if d=='procedure Proc16_02D9(A0:Word);')
        source = ROOT/'.scratch/g10-menu-rows-test.pas'
        source.write_text('unit BMATCHU;\n{$F+}\ninterface\nuses Classes,Controls,Forms,Graphics,ExtCtrls,SysUtils,WinProcs;\n'+gen_tree._MEASURED_TYPES[16]+'\nprocedure Run;\nimplementation\ntype TGrid22=array[0..0,0..250]of Byte;PGrid22=^TGrid22;\nvar G5514:PGrid22;Gap5518:array[0..$19F7]of Byte;W6F10,W6F12,W6F14,W6F16:Word;\n Gap6F18:array[0..$9B]of Byte;G6FB4,G6FB6,G6FB8:Word;\n Gap6FBA:array[0..3]of Byte;G6FBE,G6FC0,G6FC2,G6FC4:Word;\n Gap6FC6:array[0..$39F]of Byte;G7366:Pointer;Gap736A:array[0..3]of Byte;\n G736E,G7372:Pointer;Anchor,Marker:Word;\nprocedure Proc6_13DA(A,B:Word);begin Marker:=$13DA;end;\nfunction Proc6_0F19(A,B:LongInt):LongInt;begin Marker:=$F19;Proc6_0F19:=0;end;\nprocedure Proc6_11A0(A,B:Word);begin Marker:=$11A0;end;\nprocedure Proc6_23D3(A0:Pointer;A1:Word;A2,A3,A4:Integer;A5:Byte;A6:Word;A7:String);begin Marker:=$23D3;end;\n'+body.replace('GFX.','')+
                          '\nprocedure Run;begin Proc16_02D9(0);Anchor:=Ofs(G5514);end;\nend.\n')
        probes = self.compile_widget_probe(source,'g10-menu-rows-test','Run;','-$S-')
        self.assertTrue(probes)
        checked = 0
        for path in probes:
            built = decompile.Image(path)
            code = built.segments[0]
            records = read_segment_fixups(built.data,built.native.segment_records[0],code.data)
            data_segment, = [i for i,r in enumerate(built.native.segment_records) if r.flags&1]
            data = built.segments[data_segment].data
            data_records = read_segment_fixups(built.data,built.native.segment_records[data_segment],data)
            imports = parse_imports(path)
            functions = list(decompile.discover(code))
            for function in functions:
                if function.size!=2316:
                    continue
                entry = function.offset
                actual = code.data[entry:entry+2316]
                others = {i.address:i for i in decompile.engine().disasm(actual,0)}
                positions,position = {},0
                for ins in instructions:
                    positions[ins.address] = position
                    position += 4 if ins.mnemonic=='lcall' and len(ins.operands)==2 and ins.operands[-1].imm in (0x11A0,0x13DA) else ins.size
                self.assertEqual(position,2316)
                run = min((f for f in functions if f.offset>entry),key=lambda f:f.offset)
                anchors = [i.operands[-1].imm for i in decompile.procedure_body(code,run)
                           if i.mnemonic=='mov' and i.op_str.startswith('ax, 0x')]
                self.assertEqual(len(anchors),1)
                anchor = anchors[0]
                blocks = []
                color_sites,bridge_sites,far_sites,globals_ = [],[],0,set()
                for ins in instructions:
                    at = positions[ins.address]
                    other = others[at]
                    block = bytearray(ins.bytes)
                    if ins.mnemonic=='lcall' and len(ins.operands)==2:
                        record = native_records.get(0x2D9+ins.address+1) or native_records[0x2D9+ins.address+3]
                        if record.flags&3==1:
                            target = records[entry+at+1]
                            self.assertEqual((record.target2,target.source,target.flags&3,target.target2),(34,3,1,34))
                            self.assertEqual(imports[target.target1-1]['dll'],'GDI')
                        else:
                            callee = ins.operands[-1].imm
                            if callee in (0x11A0,0x13DA):
                                self.assertEqual(record.target1-1,6)
                                self.assertEqual(other.bytes[:2],bytes.fromhex('ff1e'))
                                target = self.ne_pointer_target(data,data_records,other.disp)
                                self.assert_marker_target(built,target,callee,4)
                                bridge_sites.append(callee)
                                block = bytearray(other.bytes)
                            else:
                                target = self.ne_pointer_target(code.data,records,entry+at+1)
                                if callee in (0xF19,0x23D3):
                                    self.assertEqual(record.target1-1,6)
                                    self.assert_marker_target(built,target,callee,8 if callee==0xF19 else 20)
                                elif callee==0x1F2E:
                                    self.assertEqual(record.target1-1,28)
                                    self.assertIn(target,self.body_matches(native,built,28,0x1F2E,45))
                                elif callee==0xE60:
                                    self.assertEqual(record.target1-1,27)
                                    provider = built.segments[target[0]].data[target[1]:target[1]+247]
                                    self.assertEqual(provider[:22],native.segments[27].data[0xE60:0xE60+22])
                                    self.assertEqual(provider[-4:],bytes.fromhex('c9ca0400'))
                                elif callee==0x56AC:
                                    self.assertEqual(record.target1-1,28)
                                    self.assertEqual(built.segments[target[0]].data[target[1]:target[1]+19],native.segments[28].data[0x56AC:0x56AC+19])
                                else:
                                    self.assertIn((record.target1-1,callee),((32,0x764),(33,0x14A4),(33,0x14E1)))
                                    if record.target1-1==33:
                                        self.assert_stock_arithmetic_target(native,built,target,callee)
                                    else:
                                        self.assertEqual(built.segments[target[0]].data[target[1]-3:target[1]],b'\x02%d')
                                        expected_formatter = bytearray(native.segments[32].data[0x764:0x795])
                                        expected_formatter[13:15] = (target[1]-3).to_bytes(2,'little')
                                        formatter = copy(native)
                                        formatter.segments = list(native.segments)
                                        formatter.segments[32] = copy(native.segments[32])
                                        formatter.segments[32].data = native.segments[32].data[:0x764]+expected_formatter+native.segments[32].data[0x795:]
                                        self.assertIn(target,self.body_matches(formatter,built,32,0x764,49))
                        far_sites += 1
                    elif self.is_ds_address(ins):
                        if ins.disp==0x337C:
                            self.assertEqual(data[other.disp:other.disp+4],bytes.fromhex('09000700'))
                            color_sites.append(other.disp)
                        else:
                            self.assertEqual(other.disp-anchor,ins.disp-0x5514)
                            globals_.add(ins.disp)
                    if ins.mnemonic.startswith('j'):
                        self.assertEqual(other.size,ins.size)
                        delta = positions[ins.operands[0].imm]-at-ins.size
                        block[ins.imm_offset:ins.imm_offset+ins.imm_size] = delta.to_bytes(ins.imm_size,'little',signed=True)
                    blocks.append(bytes(block))
                self.assertEqual((len(color_sites),len(set(color_sites))),(8,1))
                self.assertEqual(bridge_sites,[0x11A0,0x11A0,0x11A0,0x13DA])
                self.assertEqual(far_sites,74)
                self.assertEqual(globals_,{0x5514,0x6F10,0x6F12,0x6F14,0x6F16,0x6FB4,0x6FB8,0x6FBE,0x6FC0,0x6FC4,0x7366,0x736E,0x7372})
                expected = b''.join(blocks)
                adapted = copy(native)
                adapted.segments = list(native.segments)
                adapted.segments[16] = copy(native.segments[16])
                adapted.segments[16].data = native.segments[16].data[:0x2D9]+expected+native.segments[16].data[0xBE9:]
                self.assertIn((0,entry),self.body_matches(adapted,built,16,0x2D9,2316))
                checked += 1
        self.assertEqual(checked,2)

    def test_rotated_viewport_scroll_preserves_blits_and_redraw_contracts(self):
        from rebrew.formats.ne_relocations import read_segment_fixups
        from rebrew.formats.import_table import parse_imports
        native = decompile.Image(ROOT/'original/holiday.exe')
        raw = native.segments[10].data[0x144:0x75E]
        instructions = list(decompile.engine().disasm(raw,0))
        native_records = read_segment_fixups(native.data,native.native.segment_records[10],native.segments[10].data)
        native_imports = parse_imports(native.native.path)
        body = next(b for d,b,_ in gen_tree._RECOVERED_FREE_BODIES[10] if d=='procedure Proc10_0144(X,Y:Integer);')
        source = ROOT/'.scratch/g10-scroll-view-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nuses ExtCtrls,Graphics,WinProcs;\nprocedure Run;\nimplementation\nvar Prefix:array[0..$7B]of Byte;PredPair:array[0..1]of Byte;\n Gap007E:array[0..$122B]of Byte;Pair12AA:array[0..31]of Byte;\n PadData1200_00CA:array[0..127]of Byte;\n Gap134A:array[0..$4C97]of Byte;W5FE2:Word;\n Gap5FE4:array[0..$54D]of Byte;P6532:Pointer;Anchor,Marker:Word;Pred7c:ShortInt absolute PredPair;\n{$F+}\nprocedure Proc10_2700;begin Marker:=$2700;end;\nprocedure Proc10_26C8(A,B:Integer);begin Marker:=$26C8;end;\nprocedure Proc10_2697(A:Integer);begin Marker:=$2697;end;\nprocedure Proc10_26AE(A:Integer);begin Marker:=$26AE;end;\n'+body.replace('DataVal.','')+
                          '\nprocedure Run;begin Proc10_0144(1,0);Anchor:=Ofs(W5FE2);end;\nend.\n')
        probes = byte_match.compile_probe(source,'g10-scroll-view-test','Run;','-$S-')
        self.assertTrue(probes)
        checked = 0
        for path in probes:
            built = decompile.Image(path)
            self.assertEqual(len(self.body_matches(native,built,10,0x144,1562)),1)
            self.assert_anchor_fields(native,[path],0x144,1562,(0x7C,0x12BC,0x12BE,0x133E,0x5FE2,0x6532),0x5FE2,10)
            segment,entry = self.body_matches(native,built,10,0x144,1562)[0]
            code = built.segments[segment]
            records = read_segment_fixups(built.data,built.native.segment_records[segment],code.data)
            imports = parse_imports(path)
            counters = {}
            for ins in instructions:
                if ins.mnemonic!='lcall':
                    continue
                at = ins.address
                record = native_records.get(0x144+at+1) or native_records[0x144+at+3]
                other = records.get(entry+at+1) or records[entry+at+3]
                if record.flags&3==1:
                    self.assertEqual((record.target2,other.source,other.flags&3,other.target2),(34,3,1,34))
                    self.assertEqual(native_imports[record.target1-1]['dll'],'GDI')
                    self.assertEqual(imports[other.target1-1]['dll'],'GDI')
                    callee = 'BitBlt'
                else:
                    callee = ins.operands[-1].imm
                    target = self.ne_pointer_target(code.data,records,entry+at+1)
                    if callee in (0x2697,0x26AE,0x26C8,0x2700):
                        self.assertEqual(record.target1-1,10)
                        self.assert_marker_target(built,target,callee,0 if callee==0x2700 else 4 if callee==0x26C8 else 2)
                    elif callee==0x1F2E:
                        self.assertEqual(record.target1-1,28)
                        self.assertIn(target,self.body_matches(native,built,28,0x1F2E,45))
                    else:
                        self.assertEqual((record.target1-1,callee),(27,0xE60))
                        provider = built.segments[target[0]].data[target[1]:target[1]+247]
                        self.assertEqual(provider[:22],native.segments[27].data[0xE60:0xE60+22])
                        self.assertEqual(provider[-4:],bytes.fromhex('c9ca0400'))
                counters[callee] = counters.get(callee,0)+1
            self.assertEqual(counters,{'BitBlt':15,0xE60:8,0x1F2E:8,0x2697:3,0x26AE:4,0x26C8:8,0x2700:6})
            checked += 1
        self.assertEqual(checked,2)

    def test_positive_row_shift_uses_signed_guard_and_actual_near_redraw(self):
        self.assert_redraw_helper(0x2697,23)

    def test_negative_row_shift_uses_signed_guard_and_actual_near_redraw(self):
        self.assert_redraw_helper(0x26AE,26)

    def test_full_row_redraw_binds_actual_near_provider(self):
        self.assert_redraw_helper(0x2700,14)

    def assert_redraw_helper(self, offset, size):
        native = decompile.Image(ROOT/'original/holiday.exe')
        body = next(b for d,b,_ in gen_tree._RECOVERED_FREE_BODIES[10] if d.startswith(f'procedure Proc10_{offset:04X}'))
        source = ROOT/f'.scratch/g10-redraw-helper-{offset:04x}.pas'
        argument = '' if offset==0x2700 else '(1)'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\nimplementation\nvar Marker:Word;\n'
                          '{$F-}\nprocedure Proc10_0E68(A,B,C:Word);begin Marker:=$E68;end;\n{$F+}\n'+body+
                          f'\nprocedure Run;begin Proc10_{offset:04X}{argument};end;\nend.\n')
        probes = byte_match.compile_probe(source,f'g10-redraw-helper-{offset:04x}','Run;','-$S-')
        self.assertTrue(probes)
        raw = native.segments[10].data[offset:offset+size]
        original, = [i for i in decompile.engine().disasm(raw,0) if i.mnemonic=='call']
        self.assertEqual((offset+original.operands[0].imm)&0xFFFF,0xE68)
        checked = 0
        for path in probes:
            built = decompile.Image(path)
            functions = list(decompile.discover(built.segments[0]))
            for function in functions:
                if function.size!=size:
                    continue
                entry = function.offset
                actual = built.segments[0].data[entry:entry+size]
                calls = [i for i in decompile.engine().disasm(actual,entry) if i.mnemonic=='call']
                if len(calls)!=1:
                    continue
                call = calls[0]
                target = call.operands[0].imm&0xFFFF
                helpers = [f for f in functions if f.offset==target]
                self.assertEqual(len(helpers),1)
                instructions = decompile.procedure_body(built.segments[0],helpers[0])
                self.assertTrue(any(i.mnemonic=='mov' and i.operands[-1].type==decompile.capstone.CS_OP_IMM
                                    and i.operands[-1].imm==0xE68 for i in instructions))
                self.assertEqual((instructions[-1].mnemonic,instructions[-1].operands[0].imm),('ret',6))
                expected = bytearray(raw)
                expected[original.address+1:original.address+3] = call.bytes[1:3]
                self.assertEqual(actual,expected)
                checked += 1
        self.assertEqual(checked,2)

    def assert_stock_arithmetic_target(self, native, built, target, callee):
        size = {0x148C:24,0x14A4:61,0x14E1:166}[callee]
        provider = bytearray(built.segments[target[0]].data[target[1]:target[1]+size])
        original = bytearray(native.segments[33].data[callee:callee+size])
        if callee!=0x148C:
            self.assertEqual(original[:2],bytes.fromhex('803e'))
            self.assertEqual(provider[:2],original[:2])
            original[2:4] = provider[2:4]
        if callee==0x14E1:
            jump = next(decompile.engine().disasm(provider[124:127],target[1]+124))
            self.assertEqual(jump.mnemonic,'jmp')
            error_at = jump.operands[0].imm
            original[125:127] = provider[125:127]
            error_bytes = bytearray(native.segments[33].data[0x60:0x85])
            error_bytes[31:33] = (error_at+36).to_bytes(2,'little')
            adapted_error = copy(native)
            adapted_error.segments = list(native.segments)
            adapted_error.segments[33] = copy(native.segments[33])
            adapted_error.segments[33].data = native.segments[33].data[:0x60]+error_bytes+native.segments[33].data[0x85:]
            self.assertIn((target[0],error_at),self.body_matches(adapted_error,built,33,0x60,37))
            error = list(decompile.engine().disasm(built.segments[target[0]].data[error_at:error_at+37],error_at))
            self.assertEqual([i.disp-int.from_bytes(provider[2:4],'little')
                              for i in error if self.is_ds_address(i)],
                             [0x49EC-0x4A14,0x49EE-0x4A14,0x49EC-0x4A14,0x4A04-0x4A14])
        self.assertEqual(provider,original)

    def test_weighted_state_update_preserves_native_locals_and_percent_composition(self):
        from rebrew.formats.ne_relocations import read_segment_fixups
        native = decompile.Image(ROOT/'original/holiday.exe')
        raw = native.segments[1].data[0xF37:0x15DD]
        instructions = list(decompile.engine().disasm(raw,0))
        body = next(b for d,b,_ in gen_tree._RECOVERED_FREE_BODIES[1] if d=='procedure Proc1_0F37(A0:Pointer);')
        source = ROOT/'.scratch/g10-weighted-state-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\nimplementation\ntype\n  TRow1 = packed record\n    Pair: LongInt;\n    Cells: array[0..9] of LongInt;\n  end;\n  TBoard1 = packed record\n    Head: LongInt;\n    Mid: array[0..9] of LongInt;\n    Rows: array[0..2] of TRow1;\n    Tail: array[3..9] of LongInt;\n  end;\n  PBoard1 = ^TBoard1;\nvar PadData1200_00CA:array[0..127]of Byte;\n Gap134A:array[0..$393B]of Byte;G4C86,G4C88:Word;\n Gap4C8A:array[0..$26E7]of Byte;G7372:Pointer;Anchor,Marker:Word;\n{$F+}\nprocedure Proc15_0780(A:Pointer);begin Marker:=$780;end;\nfunction Proc6_0F19(A,B:LongInt):LongInt;begin Marker:=$F19;Proc6_0F19:=0;end;\nfunction Proc6_0F53(A,B:LongInt):LongInt;begin Marker:=$F53;Proc6_0F53:=0;end;\n{$F-}\nfunction Proc1_0DE9(A,B:LongInt;C:ShortInt):LongInt;begin Marker:=$DE9;Proc1_0DE9:=0;end;\nfunction Proc1_0D10(A:LongInt;B:ShortInt):LongInt;begin Marker:=$D10;Proc1_0D10:=0;end;\n'+body.replace('DataVal.','').replace('SEG15.','')+
                          '\n{$F+}\nprocedure Run;begin Proc1_0F37(nil);Anchor:=Ofs(G4C86);end;\nend.\n')
        probes = byte_match.compile_probe(source,'g10-weighted-state-test','Run;','-$S-')
        self.assertTrue(probes)
        native_records = read_segment_fixups(native.data,native.native.segment_records[1],native.segments[1].data)
        checked = 0
        for path in probes:
            built = decompile.Image(path)
            code = built.segments[0]
            records = read_segment_fixups(built.data,built.native.segment_records[0],code.data)
            for function in decompile.discover(code):
                if function.size!=1702:
                    continue
                entry = function.offset
                actual = code.data[entry:entry+1702]
                others = {i.address:i for i in decompile.engine().disasm(actual,0)}
                expected = bytearray(raw)
                near_count,far_count = 0,0
                for ins in instructions:
                    at = ins.address
                    other = others[at]
                    if ins.mnemonic=='call':
                        callee = (0xF37+ins.operands[-1].imm)&0xFFFF
                        self.assertIn(callee,(0xD10,0xDE9))
                        target = (other.operands[-1].imm+entry)&0xFFFF
                        funcs = [f for f in decompile.discover(code) if f.offset==target]
                        self.assertEqual(len(funcs),1)
                        called = decompile.procedure_body(code,funcs[0])
                        self.assertTrue(any(i.mnemonic=='mov' and i.operands[-1].type==decompile.capstone.CS_OP_IMM
                                            and i.operands[-1].imm==callee for i in called))
                        self.assertEqual(called[-1].mnemonic,'ret')
                        self.assertEqual(called[-1].operands[0].imm,6 if callee==0xD10 else 10)
                        expected[at+1:at+3] = other.bytes[1:3]
                        near_count += 1
                    elif ins.mnemonic=='lcall':
                        record = native_records[0xF37+at+3]
                        self.assertEqual((record.source,record.flags&3),(2,0))
                        callee = ins.operands[-1].imm
                        target = self.ne_pointer_target(code.data,records,entry+at+1)
                        if callee in (0xF19,0xF53,0x780):
                            self.assertEqual(record.target1-1,15 if callee==0x780 else 6)
                            self.assert_marker_target(built,target,callee,4 if callee==0x780 else 8)
                        else:
                            self.assertEqual(record.target1-1,33)
                            self.assertIn(callee,(0x148C,0x14A4,0x14E1))
                            self.assert_stock_arithmetic_target(native,built,target,callee)
                        far_count += 1
                self.assertEqual((near_count,far_count),(23,28))
                adapted = copy(native)
                adapted.segments = list(native.segments)
                adapted.segments[1] = copy(native.segments[1])
                adapted.segments[1].data = native.segments[1].data[:0xF37]+expected+native.segments[1].data[0x15DD:]
                self.assertIn((0,entry),self.body_matches(adapted,built,1,0xF37,1702))
                self.assert_anchor_fields(adapted,[path],0xF37,1702,(0x1341,0x4C86,0x4C88,0x7372),0x4C86)
                checked += 1
        self.assertEqual(checked,2)

    def test_accounting_expiry_preserves_periods_cursors_and_actual_callees(self):
        from rebrew.formats.ne_relocations import read_segment_fixups
        native = decompile.Image(ROOT/'original/holiday.exe')
        raw = native.segments[1].data[0x4F64:0x5212]
        instructions = list(decompile.engine().disasm(raw,0))
        native_records = read_segment_fixups(native.data,native.native.segment_records[1],native.segments[1].data)
        contracts = {0x269D:(14,112,4),0x2B11:(14,41,6),0x3AC:(6,21,4),
                     0x660:(1,86,4),0x1E7:(15,639,6),0x1419:(14,57,10)}
        calls = [i for i in instructions if i.mnemonic=='lcall']
        self.assertEqual(len(calls),12)
        for ins in calls:
            callee = ins.operands[-1].imm
            segment,size,pop = contracts[callee]
            record = native_records[0x4F64+ins.address+3]
            self.assertEqual((record.source,record.flags&3,record.target1),(2,0,segment+1))
            self.assertEqual(native.segments[segment].data[callee+size-3:callee+size],b'\xca'+pop.to_bytes(2,'little'))
        body = next(b for d,b,_ in gen_tree._RECOVERED_FREE_BODIES[1] if d=='procedure Proc1_4F64;')
        source = ROOT/'.scratch/g10-accounting-expiry-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\nimplementation\ntype TRec300=packed record B:Byte;end;\n TFar14L=packed record B:Byte;end; PFar14L=^TFar14L;\n TGrid22=array[0..0,0..250]of Byte;PGrid22=^TGrid22;\n TCur6=record B:Byte;end;PCur6=^TCur6;\nvar Pair0060:array[0..5]of Byte;\n Gap0066:array[0..$25]of Byte;Data0000_008C:Word;\n Gap008E:array[0..$123B]of Byte;PadData1200_00CA:array[0..127]of Byte;\n Gap134A:array[0..$393F]of Byte;G4C8A,G4C8C,G4C8E,G4C90:Word;\n Gap4C92:array[0..$881]of Byte;G5514:PGrid22;\n Gap5518:array[0..$FA9]of Byte;Pad64C2:array[0..23]of Byte;\n Gap64DA:array[0..$FB]of Byte;G65D6:PCur6;\n Gap65DA:array[0..$929]of Byte;G6F04:Pointer;\n Gap6F08:array[0..7]of Byte;W6F10,W6F12,W6F14,W6F16,Anchor,Marker:Word;\n{$F+}\nprocedure Proc14_269D(P:PFar14L);begin Marker:=9885;end;\nprocedure Proc14_2B11(A:Byte;var P:TRec300);begin Marker:=11025;end;\nprocedure Proc14_1419(I:ShortInt;N:LongInt;P:PFar14L);begin Marker:=5145;end;\nprocedure Proc15_01E7(A,B,C:Word);begin Marker:=487;end;\nfunction Proc6_03AC(P:Pointer):Word;begin Marker:=$3AC;Proc6_03AC:=0;end;\nfunction Proc1_0660(A,B:Byte):LongInt;begin Marker:=$660;Proc1_0660:=0;end;\n{$F-}\n'+body.replace('GELD.','').replace('SEG15.','').replace('DataVal.','')+
                          '\n{$F+}\nprocedure Run;begin Proc1_4F64;Anchor:=Ofs(Pair0060);end;\nend.\n')
        probes = byte_match.compile_probe(source,'g10-accounting-expiry-test','Run;','-$S-')
        self.assertTrue(probes)
        checked = 0
        for path in probes:
            built = decompile.Image(path)
            data_segment, = [i for i,r in enumerate(built.native.segment_records) if r.flags&1]
            data = built.segments[data_segment].data
            data_records = read_segment_fixups(built.data,built.native.segment_records[data_segment],data)
            code = built.segments[0]
            records = read_segment_fixups(built.data,built.native.segment_records[0],code.data)
            functions = list(decompile.discover(code))
            for function in functions:
                if function.size!=684:
                    continue
                entry = function.offset
                actual = code.data[entry:entry+684]
                others = {i.address:i for i in decompile.engine().disasm(actual,0)}
                positions,position = {},0
                for ins in instructions:
                    positions[ins.address] = position
                    position += 4 if ins.mnemonic=='lcall' and ins.operands[-1].imm==0x1E7 else ins.size
                self.assertEqual(position,684)
                run = min((f for f in functions if f.offset>entry),key=lambda f:f.offset)
                anchors = [i.operands[-1].imm for i in decompile.procedure_body(code,run)
                           if i.mnemonic=='mov' and i.op_str.startswith('ax, 0x')]
                self.assertEqual(len(anchors),1)
                anchor = anchors[0]
                blocks = []
                seen = 0
                for ins in instructions:
                    at = positions[ins.address]
                    other = others[at]
                    block = bytearray(ins.bytes)
                    if ins.mnemonic=='lcall':
                        callee = ins.operands[-1].imm
                        if callee==0x1E7:
                            self.assertEqual(other.bytes[:2],bytes.fromhex('ff1e'))
                            target = self.ne_pointer_target(data,data_records,other.disp)
                            block = bytearray(other.bytes)
                        else:
                            target = self.ne_pointer_target(code.data,records,entry+at+1)
                        self.assert_marker_target(built,target,callee,contracts[callee][2])
                    elif self.is_ds_address(ins):
                        self.assertEqual(other.disp-anchor,ins.disp-0x60)
                        seen += 1
                    if ins.mnemonic.startswith('j'):
                        self.assertEqual(other.size,ins.size)
                        delta = positions[ins.operands[0].imm]-at-ins.size
                        block[ins.imm_offset:ins.imm_offset+ins.imm_size] = delta.to_bytes(ins.imm_size,'little',signed=True)
                    blocks.append(bytes(block))
                self.assertEqual(seen,51)
                expected = b''.join(blocks)
                adapted = copy(native)
                adapted.segments = list(native.segments)
                adapted.segments[1] = copy(native.segments[1])
                adapted.segments[1].data = native.segments[1].data[:0x4F64]+expected+native.segments[1].data[0x5212:]
                self.assertIn((0,entry),self.body_matches(adapted,built,1,0x4F64,684))
                checked += 1
        self.assertEqual(checked,2)

    def test_expiry_loop_preserves_nodes_viewport_and_resolved_far_identities(self):
        from rebrew.formats.ne_relocations import read_segment_fixups

        native = decompile.Image(ROOT/'original/holiday.exe')
        records = read_segment_fixups(native.data,native.native.segment_records[1],native.segments[1].data)
        for site,segment in ((0x52E7,8),(0x52F2,16)):
            self.assertEqual((records[site].source,records[site].flags&3,records[site].target1),(2,0,segment))
        self.assertEqual(native.segments[7].data[0x1EE0+48:0x1EE0+51],bytes.fromhex('ca0400'))
        self.assertEqual(native.segments[15].data[0x203D+312:0x203D+315],bytes.fromhex('ca0400'))
        declaration = 'procedure Proc1_5212(A0:Word);'
        body = next(body for decl,body,_ in gen_tree._RECOVERED_FREE_BODIES[1] if decl==declaration)
        source = ROOT/'.scratch/g10-expiry-loop-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n'
                          'procedure Proc7_1EE0(A0:Pointer);\nprocedure Proc15_203D(P:Pointer);\nimplementation\n'
                          'var Sel10Board:Pointer;Gap54F6:array[0..$1105]of Byte;P65FC:Pointer;\n'
                          'Gap6600:array[0..$907]of Byte;W6F08,W6F0A,Anchor:Word;\n'
                          'procedure Proc7_1EE0(A0:Pointer);begin end;\n'
                          'procedure Proc15_203D(P:Pointer);begin end;\n{$F-}\n'+
                          body.replace('KOMPASS.','').replace('SEG15.','')+'\n{$F+}\n'
                          'procedure Run;begin Proc1_5212(0);Anchor:=Ofs(W6F08);end;\nend.\n')
        probes = byte_match.compile_probe(source,'g10-expiry-loop-test','Run;','-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native,probes,0x5212,245,(0x54F2,0x65FC,0x6F08,0x6F0A),0x6F08)
        for path in probes:
            self.assertEqual(len(self.body_matches(native,decompile.Image(path),1,0x5212,245)),1)

    def test_menu_axis_gate_preserves_boolean_cases_and_all_global_operands(self):
        native = decompile.Image(ROOT/'original/holiday.exe')
        declaration = 'function Proc16_2831(A0,A1:Word):Boolean;'
        body = next(body for decl,body,_ in gen_tree._RECOVERED_FREE_BODIES[16] if decl==declaration)
        source = ROOT/'.scratch/g10-menu-axis-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n'+declaration+'\n'+'function Proc0_3DC9(A0,A1:Integer):Integer;\nfunction Proc0_3E0D(A0,A1:Integer):Integer;\nfunction Proc0_3E8D(A0,A1:Integer):Integer;\nimplementation\nvar G6344,G6346:Word;Gap6348:array[0..$CFB]of Byte;Pad7044:array[0..11]of Byte;Anchor:Word;\nfunction Proc0_3DC9(A0,A1:Integer):Integer;begin Proc0_3DC9:=0;end;\nfunction Proc0_3E0D(A0,A1:Integer):Integer;begin Proc0_3E0D:=0;end;\nfunction Proc0_3E8D(A0,A1:Integer):Integer;begin Proc0_3E8D:=0;end;\n'+body+'\n'+'procedure Run;var B:Boolean;begin B:=Proc16_2831(1,2);Anchor:=Ofs(G6344);end;\nend.\n')
        probes = byte_match.compile_probe(source,'g10-menu-axis-test','Run;','-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native,probes,0x2831,423,(0x6344,0x6346,0x704E),0x6344,16)
        for path in probes:
            matches = [(s,o) for s,o in self.body_matches(native,decompile.Image(path),16,0x2831,423) if s==0]
            self.assertEqual(len(matches),1)

    def test_published_keyboard_preserves_keys_dispatch_globals_and_repaint(self):
        from rebrew.formats.ne_relocations import read_segment_fixups

        native = decompile.Image(ROOT/'original/holiday.exe')
        key = ('Tumenuform','FormKeyDown')
        self.assertFalse(any('Proc16_202B' in decl for decl,_,_ in gen_tree._RECOVERED_FREE_BODIES[16]))
        source = ROOT/'.scratch/g10-published-keyboard-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nuses Classes,Controls,Forms,Graphics;\n'+
                          gen_tree._MEASURED_TYPES[16]+'type Tumenuform=class(TForm)public\nprocedure FormKeyDown(Sender:TObject;var Key:Word;Shift:TShiftState);end;\nprocedure Run;\nprocedure Proc16_0E92(A0:Pointer);\nprocedure Proc16_02D9(A0:Word);\nfunction Proc6_0F53(A,B:LongInt):LongInt;\nimplementation\nvar G6FB4:Pointer;G6FB8:Word;Gap6FBA:array[0..3]of Byte;G6FBE:Word;Gap6FC0:array[0..3]of Byte;G6FC4,Anchor:Word;\nprocedure Proc16_0E92(A0:Pointer);begin end;\nprocedure Proc16_02D9(A0:Word);begin end;\nfunction Proc6_0F53(A,B:LongInt):LongInt;begin if A<B then Proc6_0F53:=A else Proc6_0F53:=B;end;\n{$F-}\nprocedure Proc16_0BFB(A0:Integer);begin end;\n{$F+}\n'+
                          'procedure Tumenuform.FormKeyDown(Sender:TObject;var Key:Word;Shift:TShiftState);\n'+
                          gen_tree._RECOVERED_METHOD_LOCALS[key]+'begin\n'+
                          gen_tree._RECOVERED_METHOD_BODIES[key]+'\nend;\n'+'procedure Run;var F:Tumenuform;K:Word;begin F:=nil;F.FormKeyDown(nil,K,[]);Anchor:=Ofs(G6FB4);end;\nend.\n')
        probes = self.compile_widget_probe(source,'g10-published-keyboard-test','Run;','-$S-')
        self.assertTrue(probes)
        checked = 0
        for path,whole in [(p,False) for p in probes]+[(ROOT/'bin/main/HOLIDAY.EXE',True)]:
            built = decompile.Image(path)
            published = {(s.index,o) for s in built.segments for name,o in
                         decompile.published_methods(s,'Tumenuform') if name=='FormKeyDown'} if whole else set()
            if whole:
                self.assertEqual(len(published),1)
            matches = 0
            for segment in built.segments:
                if not whole and segment.index!=0:
                    continue
                fixups = read_segment_fixups(built.data,built.native.segment_records[segment.index],segment.data)
                for function in decompile.discover(segment):
                    entry = function.offset
                    if function.size!=730 or (whole and (segment.index,entry) not in published):
                        continue
                    actual = segment.data[entry:entry+730]
                    near = [i for i in decompile.engine().disasm(actual,entry) if i.mnemonic=='call']
                    self.assertEqual(len(near),6)
                    command = near[0].operands[0].imm&0xFFFF
                    self.assertEqual({i.operands[0].imm&0xFFFF for i in near},{command})
                    provider = next(f for f in decompile.discover(segment) if f.offset==command)
                    self.assertEqual(provider.size,666 if whole else 7)
                    expected = self.keyboard_expected(native.segments[16].data[0x202B:0x22B2],entry,command)
                    adapted = copy(native)
                    adapted.segments = list(native.segments)
                    adapted.segments[16] = copy(native.segments[16])
                    adapted.segments[16].data = native.segments[16].data[:0x202B]+expected+native.segments[16].data[0x22B2:]
                    self.assertIn((segment.index,entry),self.body_matches(adapted,built,16,0x202B,730))
                    refins = list(decompile.engine().disasm(expected,0))
                    actualins = list(decompile.engine().disasm(actual,0))
                    cells = [(left.disp,right.disp) for left,right in zip(refins,actualins) if left.disp_size and '[' in left.op_str
                             and all(part not in left.op_str for part in ('bp','es:','cs:','ss:'))]
                    self.assertEqual({left for left,_ in cells},{0x6FB4,0x6FB8,0x6FBE,0x6FC4})
                    base = next(right for left,right in cells if left==0x6FB4)
                    for left,right in cells:
                        self.assertEqual((right-base)&0xFFFF,(left-0x6FB4)&0xFFFF)
                    calls = [i for i in actualins if i.mnemonic=='lcall' and len(i.operands)==2]
                    self.assertEqual(len(calls),14)
                    if whole:
                        for position in (0,13):
                            target = fixups[entry+calls[position].address+1]
                            self.assertIn((target.target1-1,target.target2),self.body_matches(native,built,16,0xE92,17))
                        for position in (4,7):
                            target = fixups[entry+calls[position].address+1]
                            self.assertIn((target.target1-1,target.target2),self.body_matches(native,built,6,0xF53,58))
                    else:
                        self.assert_anchor_fields(adapted,[path],0x202B,730,(0x6FB4,0x6FB8,0x6FBE,0x6FC4),0x6FB4,16)
                    matches += 1
            self.assertEqual(matches,1)
            checked += matches
        self.assertGreaterEqual(checked,3)

    def keyboard_expected(self, raw, entry, command):
        self.assertEqual(len(raw),647)
        instructions = list(decompile.engine().disasm(raw,0))
        members = {61:0x1C5,494:0x507,544:0x3F1,589:0x2DB}
        globals_ = {317,441}
        indirect = {65,321,445,498,548,593}
        blocks,positions = {},{}
        position = 0
        for ins in instructions:
            if ins.address in members or ins.address in globals_:
                self.assertEqual(ins.bytes,bytes.fromhex('268b7d09'))
                load = bytes.fromhex('c43eb46f') if ins.address in globals_ else bytes.fromhex('c47e06')
                field = 0x743 if ins.address in globals_ else members[ins.address]
                block = bytes.fromhex('8cd88bd0')+load+bytes.fromhex('268b85')+field.to_bytes(2,'little')+bytes.fromhex('89c78ec2')
            elif ins.address in indirect:
                self.assertEqual(ins.bytes[:2],bytes.fromhex('ff5d'))
                block = b'\x26'+ins.bytes
            elif ins.address==354:
                self.assertEqual(ins.mnemonic,'jne')
                block = bytes.fromhex('7403e90000')
            else:
                block = ins.bytes
            positions[ins.address] = position
            blocks[ins.address] = bytearray(block)
            position += len(block)
        self.assertEqual(position,730)
        for ins in instructions:
            if ins.mnemonic.startswith('j'):
                delta = positions[ins.operands[0].imm]-positions[ins.address]-len(blocks[ins.address])
                start,width = (3,2) if ins.address==354 else (ins.imm_offset,ins.imm_size)
                blocks[ins.address][start:start+width] = delta.to_bytes(width,'little',signed=True)
            if ins.mnemonic=='call':
                self.assertEqual((0x202B+ins.operands[0].imm)&0xFFFF,0xBFB)
                delta = command-entry-positions[ins.address]-ins.size
                blocks[ins.address][ins.imm_offset:ins.imm_offset+2] = delta.to_bytes(2,'little',signed=True)
        return b''.join(blocks[ins.address] for ins in instructions)

    def test_menu_hide_binds_actual_form_provider(self):
        from rebrew.formats.ne_relocations import read_segment_fixups

        native = decompile.Image(ROOT/'original/holiday.exe')
        declaration = 'procedure Proc16_0E92(A0: Pointer);'
        body = next(body for decl,body,_ in gen_tree._RECOVERED_FREE_BODIES[16] if decl==declaration)
        source = ROOT/'.scratch/g10-menu-hide-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nuses Forms;\nprocedure Run;\n'+declaration+
                          '\nimplementation\n'+body+'\nprocedure Run;begin Proc16_0E92(nil);end;\nend.\n')
        probes = byte_match.compile_probe(source,'g10-menu-hide-test','Run;','-$S-')
        self.assertTrue(probes)
        checked = 0
        for path in probes:
            built = decompile.Image(path)
            wrappers = [(s,o) for s,o in self.body_matches(native,built,16,0xE92,17) if s==0]
            self.assertEqual(len(wrappers),1)
            segment,entry = wrappers[0]
            fixups = read_segment_fixups(built.data,built.native.segment_records[segment],built.segments[segment].data)
            target = fixups[entry+9]
            self.assertEqual((target.source,target.flags&3),(3,0))
            self.assertIn((target.target1-1,target.target2),self.body_matches(native,built,30,0x56CE,19))
            self.assertEqual(built.segments[target.target1-1].data[target.target2+3:target.target2+5],bytes.fromhex('6a00'))
            checked += 1
        self.assertGreaterEqual(checked,2)

    def test_published_mouse_down_preserves_selection_drag_and_actual_repaint_target(self):
        from rebrew.formats.import_table import parse_imports
        from rebrew.formats.ne_relocations import read_segment_fixups

        native = decompile.Image(ROOT/'original/holiday.exe')
        key = ('Tumenuform','BildMouseDown')
        self.assertFalse(any('Proc16_1C3B' in declaration for declaration,_,_
                             in gen_tree._RECOVERED_FREE_BODIES[16]))
        source = ROOT/'.scratch/g10-published-mouse-down-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nuses Classes,Controls,Forms,Graphics,WinTypes,WinProcs;\n' +
                          gen_tree._MEASURED_TYPES[16] + '\ntype Tumenuform=class(TForm) public\n'
                          'procedure BildMouseDown(Sender:TObject;Button:TMouseButton;Shift:TShiftState;X,Y:Integer);end;\n'
                          'procedure Run;\nprocedure Proc24_0FE3(A0,A1,A2,A3,A4,A5:Word);\n'
                          'procedure Proc16_02D9(A0:Word);\nimplementation\n'
                          'var G6FB8:Word;Gap6FBA:array[0..3]of Byte;G6FBE,Anchor:Word;\n'
                          'procedure Proc24_0FE3(A0,A1,A2,A3,A4,A5:Word);begin end;\n'
                          'procedure Proc16_02D9(A0:Word);begin end;\n{$F-}\n'
                          'procedure Proc16_0BFB(A0:Integer);begin end;\n{$F+}\n'
                          'procedure Tumenuform.BildMouseDown(Sender:TObject;Button:TMouseButton;Shift:TShiftState;X,Y:Integer);\n' +
                          gen_tree._RECOVERED_METHOD_LOCALS[key] + 'begin\n' +
                          gen_tree._RECOVERED_METHOD_BODIES[key] + '\nend;\n'
                          'procedure Run;var F:Tumenuform;begin F:=nil;\n'
                          'F.BildMouseDown(nil,mbLeft,[],0,0);Anchor:=Ofs(G6FB8);end;\nend.\n')
        probes = self.compile_widget_probe(source,'g10-published-mouse-down-test','Run;','-$S-')
        self.assertTrue(probes)
        checked = 0
        for path,whole in [(p,False) for p in probes]+[(ROOT/'bin/main/HOLIDAY.EXE',True)]:
            built = decompile.Image(path)
            imports = parse_imports(path)
            published = {(s.index,offset) for s in built.segments
                         for method,offset in decompile.published_methods(s,'Tumenuform')
                         if method=='BildMouseDown'} if whole else set()
            if whole:
                self.assertEqual(len(published),1)
            matches = 0
            for segment in built.segments:
                if not whole and segment.index!=0:
                    continue
                fixups = read_segment_fixups(built.data,built.native.segment_records[segment.index],segment.data)
                for function in decompile.discover(segment):
                    entry = function.offset
                    if function.size!=616 or (whole and (segment.index,entry) not in published):
                        continue
                    actual = segment.data[entry:entry+616]
                    near = [i for i in decompile.engine().disasm(actual,entry) if i.mnemonic=='call']
                    self.assertEqual(len(near),1)
                    command = near[0].operands[0].imm&0xFFFF
                    target = next(f for f in decompile.discover(segment) if f.offset==command)
                    self.assertEqual(target.size,666 if whole else 7)
                    callback = fixups[entry+8]
                    self.assertEqual((callback.source,callback.flags&3),(2,0))
                    offset = int.from_bytes(actual[5:7],'little')
                    selector = int.from_bytes(actual[8:10],'little')
                    self.assertEqual(offset,callback.target2)
                    self.assertEqual(built.segments[callback.target1-1].data[offset:offset+7],
                                     (native.segments[24].data[0x0FE3:0x0FE3+7] if whole else bytes.fromhex('5589e5c9ca0c00')))
                    reference = self.mouse_down_expected(native.segments[16].data[0x1C3B:0x1E54],entry,offset,selector,command)
                    adapted = copy(native)
                    adapted.segments = list(native.segments)
                    adapted.segments[16] = copy(native.segments[16])
                    adapted.segments[16].data = (native.segments[16].data[:0x1C3B]+reference+
                                                native.segments[16].data[0x1E54:])
                    self.assertIn((segment.index,entry),self.body_matches(adapted,built,16,0x1C3B,616))
                    calls = [i for i in decompile.engine().disasm(reference,0)
                             if i.mnemonic=='lcall' and len(i.operands)==2]
                    self.assertEqual(len(calls),6)
                    cursor = fixups[entry+calls[4].address+1]
                    self.assertEqual((cursor.source,cursor.flags&3,cursor.target2),(3,1,17))
                    self.assertEqual(imports[cursor.target1-1]['dll'],'USER')
                    setter = fixups[entry+calls[5].address+1]
                    self.assertEqual(built.segments[setter.target1-1].data[setter.target2:setter.target2+34],
                                     native.segments[29].data[0x17E1:0x1803])
                    if whole:
                        fields = [i.disp&0xFFFF for i in decompile.engine().disasm(actual,0)
                                  if i.disp_size and '[' in i.op_str and all(p not in i.op_str for p in ('bp','es:','cs:','ss:'))]
                        self.assertEqual(len(fields),6)
                        self.assertEqual(sorted(set(fields)),sorted({fields[0],(fields[0]+6)&0xFFFF}))
                        self.assertEqual(segment.data[command-2:command],b'\x01_')
                        code = segment.data[command:command+666]
                        pointer = fixups[command+8]
                        low = int.from_bytes(code[5:7],'little')
                        self.assertEqual(low,pointer.target2)
                        high = int.from_bytes(code[8:10],'little')
                        repaint = self.menu_repaint_expected(native.segments[16].data[0xBFB:0xE8B],command,low,high)
                        adapted.segments[16].data = (native.segments[16].data[:0xBFB]+repaint+
                                                    native.segments[16].data[0xE8B:])
                        self.assertIn((segment.index,command),self.body_matches(adapted,built,16,0xBFB,666))
                    else:
                        self.assert_anchor_fields(adapted,[path],0x1C3B,616,(0x6FB8,0x6FBE),0x6FB8,16)
                    matches += 1
            self.assertEqual(matches,1)
            checked += matches
        self.assertGreaterEqual(checked,3)

    def mouse_down_expected(self, raw, entry, offset, selector, command):
        self.assertEqual(len(raw),537)
        instructions = list(decompile.engine().disasm(raw,0))
        fields = {237:0x1C5,276:0x2DB,312:0x3F1,348:0x507,384:0x61D}
        calls = {241,280,316,352,388}
        init = (b'\xb8'+offset.to_bytes(2,'little')+b'\xba'+selector.to_bytes(2,'little')+
                bytes.fromhex('8946fc8956fe'))
        blocks,positions = {},{}
        position = 0
        for ins in instructions:
            if ins.address==0:
                block = bytes.fromhex('c8040000')+init
            elif ins.address==1:
                block = b''
            elif ins.address==200:
                self.assertEqual(ins.mnemonic,'lcall')
                block = bytes.fromhex('ff5efc')
            elif ins.address in fields:
                self.assertEqual(ins.bytes,bytes.fromhex('268b7d09'))
                block = (bytes.fromhex('8cd88bd0c47e06268b85')+fields[ins.address].to_bytes(2,'little')+
                         bytes.fromhex('89c78ec2'))
            elif ins.address in calls:
                self.assertEqual(ins.bytes,bytes.fromhex('ff5d1c'))
                block = b'\x26'+ins.bytes
            elif ins.address==285:
                self.assertEqual(ins.mnemonic,'jne')
                block = bytes.fromhex('7403e90000')
            else:
                block = ins.bytes
            positions[ins.address] = position
            blocks[ins.address] = bytearray(block)
            position += len(block)
        self.assertEqual(position,616)
        for ins in instructions:
            if ins.mnemonic.startswith('j'):
                delta = positions[ins.operands[0].imm]-positions[ins.address]-len(blocks[ins.address])
                if ins.address==285:
                    blocks[ins.address][3:5] = delta.to_bytes(2,'little',signed=True)
                else:
                    blocks[ins.address][ins.imm_offset:ins.imm_offset+ins.imm_size] = delta.to_bytes(ins.imm_size,'little',signed=True)
            if ins.mnemonic=='call':
                self.assertEqual((0x1C3B+ins.operands[0].imm)&0xFFFF,0xBFB)
                delta = command-entry-positions[ins.address]-ins.size
                blocks[ins.address][ins.imm_offset:ins.imm_offset+ins.imm_size] = delta.to_bytes(2,'little',signed=True)
        return b''.join(blocks[ins.address] for ins in instructions)

    def test_menu_repaint_preserves_payloads_globals_string_result_and_near_contract(self):
        from rebrew.formats.ne_relocations import read_segment_fixups

        native = decompile.Image(ROOT/'original/holiday.exe')
        declaration = 'procedure Proc16_0BFB(A0: Integer);'
        body = next(body for decl,body,_ in gen_tree._RECOVERED_FREE_BODIES[16] if decl==declaration)
        painter = next(decl for decl,_,_ in gen_tree._RECOVERED_FREE_BODIES[6]
                       if decl.startswith('procedure Proc6_23D3('))
        source = ROOT/'.scratch/g10-menu-repaint-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nuses Graphics,ExtCtrls,WinTypes,WinProcs;\n'
                          'procedure Run;\nprocedure Proc6_0465(A0:Word);\n'+painter+
                          '\nprocedure Proc16_02D9(A0:Word);\nimplementation\n'
                          'var Pad5FE4:array[0..$FCF]of Byte;\n'
                          'G6FB4:Word;Pad6FB6:array[0..3]of Byte;Pad1826:array[0..3]of Byte;\n'
                          'Gap6FBE:array[0..$38F]of Byte;Pad734E:array[0..19]of Byte;Anchor:Word;\n'
                          'procedure Proc6_0465(A0:Word);begin end;\n'+painter+'begin end;\n'
                          'procedure Proc16_02D9(A0:Word);begin end;\n{$F-}\n'+body+
                          '\n{$F+}\nprocedure Run;begin Proc16_0BFB(0);Anchor:=Ofs(G6FB4);end;\nend.\n')
        probes = byte_match.compile_probe(source,'g10-menu-repaint-test','Run;','-$S-')
        self.assertTrue(probes)
        checked = 0
        for path in probes:
            built = decompile.Image(path)
            segment = built.segments[0]
            fixups = read_segment_fixups(built.data,built.native.segment_records[0],segment.data)
            for function in decompile.discover(segment):
                if function.size!=666:
                    continue
                entry = function.offset
                record = fixups[entry+8]
                self.assertEqual((record.source,record.flags&3),(2,0))
                offset = int.from_bytes(segment.data[entry+5:entry+7],'little')
                selector = int.from_bytes(segment.data[entry+8:entry+10],'little')
                self.assertEqual(offset,record.target2)
                self.assertEqual(built.segments[record.target1-1].data[offset:offset+7],
                                 bytes.fromhex('5589e5c9ca0200'))
                self.assertEqual(segment.data[entry-2:entry],b'\x01_')
                reference = self.menu_repaint_expected(native.segments[16].data[0xBFB:0xE8B],entry,offset,selector)
                adapted = copy(native)
                adapted.segments = list(native.segments)
                adapted.segments[16] = copy(native.segments[16])
                adapted.segments[16].data = (native.segments[16].data[:0xBFB]+reference+
                                            native.segments[16].data[0xE8B:])
                self.assert_anchor_fields(adapted,[path],0xBFB,666,
                                          (0x6006,0x600A,0x6FB4,0x6FBA,0x7352),0x6FB4,16)
                checked += 1
        self.assertGreaterEqual(checked,2)

    def menu_repaint_expected(self, raw, entry, offset, selector):
        self.assertEqual(len(raw),656)
        instructions = list(decompile.engine().disasm(raw,0))
        init = (b'\xb8'+offset.to_bytes(2,'little')+b'\xba'+selector.to_bytes(2,'little')+
                bytes.fromhex('8946f88956fa'))
        blocks,positions = {},{}
        position = temps = literals = 0
        for ins in instructions:
            block = bytearray(ins.bytes)
            if ins.address==0:
                self.assertEqual(ins.bytes,bytes.fromhex('c8040100'))
                block = bytearray(bytes.fromhex('c8080100')+init)
            elif ins.address==430:
                self.assertEqual(ins.mnemonic,'lcall')
                block = bytearray(bytes.fromhex('ff5ef8'))
            elif ins.mnemonic=='lea' and ins.disp==-260:
                block[ins.disp_offset:ins.disp_offset+ins.disp_size] = (-264).to_bytes(2,'little',signed=True)
                temps += 1
            elif ins.mnemonic=='mov' and ins.op_str.startswith('di,') and ins.operands[-1].imm==0xBF9:
                block[ins.imm_offset:ins.imm_offset+ins.imm_size] = (entry-2).to_bytes(2,'little')
                literals += 1
            positions[ins.address] = position
            blocks[ins.address] = block
            position += len(block)
        self.assertEqual((position,temps,literals),(666,2,2))
        for ins in instructions:
            if ins.mnemonic.startswith('j'):
                delta = positions[ins.operands[0].imm]-positions[ins.address]-len(blocks[ins.address])
                blocks[ins.address][ins.imm_offset:ins.imm_offset+ins.imm_size] = delta.to_bytes(ins.imm_size,'little',signed=True)
        return b''.join(blocks[ins.address] for ins in instructions)

    def test_published_mouse_up_preserves_word_dispatch_offsets_and_real_setter(self):
        from rebrew.formats.ne_relocations import read_segment_fixups

        native = decompile.Image(ROOT/'original/holiday.exe')
        key = ('Tumenuform','BildMouseUp')
        self.assertFalse(any('Proc16_1F18' in declaration for declaration,_,_
                             in gen_tree._RECOVERED_FREE_BODIES[16]))
        self.assertIn('Disp: Word;',gen_tree._MEASURED_TYPES[16])
        self.assertIn('Rest: array[0..266] of Byte;',gen_tree._MEASURED_TYPES[16])
        self.assertEqual(9+2+267,278)
        source = ROOT/'.scratch/g10-published-mouse-up-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nuses Classes,Controls,Forms,Graphics,WinTypes;\n' +
                          gen_tree._MEASURED_TYPES[16] + '\ntype Tumenuform=class(TForm) public\n'
                          'procedure BildMouseUp(Sender:TObject;Button:TMouseButton;Shift:TShiftState;X,Y:Integer);end;\n'
                          'procedure Run;\nprocedure Proc24_15F7(A0,A1,A2,A3,A4,A5:Word);\n'
                          'implementation\nprocedure Proc24_15F7(A0,A1,A2,A3,A4,A5:Word);begin end;\n'
                          'procedure Tumenuform.BildMouseUp(Sender:TObject;Button:TMouseButton;Shift:TShiftState;X,Y:Integer);\n' +
                          gen_tree._RECOVERED_METHOD_LOCALS[key] + 'begin\n' +
                          gen_tree._RECOVERED_METHOD_BODIES[key] + '\nend;\n'
                          'procedure Run;var F:Tumenuform;begin F:=nil;F.BildMouseUp(nil,mbLeft,[],0,0);end;\nend.\n')
        probes = self.compile_widget_probe(source,'g10-published-mouse-up-test','Run;','-$S-')
        self.assertTrue(probes)
        checked = 0
        for path,whole in [(p,False) for p in probes]+[(ROOT/'bin/main/HOLIDAY.EXE',True)]:
            built = decompile.Image(path)
            published = {(s.index,offset) for s in built.segments
                         for method,offset in decompile.published_methods(s,'Tumenuform')
                         if method=='BildMouseUp'} if whole else set()
            if whole:
                self.assertEqual(len(published),1)
            matches = 0
            for segment in built.segments:
                if not whole and segment.index!=0:
                    continue
                fixups = read_segment_fixups(built.data,built.native.segment_records[segment.index],segment.data)
                for function in decompile.discover(segment):
                    entry = function.offset
                    if function.size!=354 or (whole and (segment.index,entry) not in published):
                        continue
                    callback = fixups[entry+8]
                    self.assertEqual((callback.source,callback.flags&3),(2,0))
                    offset = int.from_bytes(segment.data[entry+5:entry+7],'little')
                    selector = int.from_bytes(segment.data[entry+8:entry+10],'little')
                    self.assertEqual(offset,callback.target2)
                    self.assertEqual(built.segments[callback.target1-1].data[offset:offset+7],
                                     (native.segments[24].data[0x15F7:0x15F7+7] if whole else bytes.fromhex('5589e5c9ca0c00')))
                    reference = self.mouse_up_expected(native.segments[16].data[0x1F18:0x202B],offset,selector)
                    adapted = copy(native)
                    adapted.segments = list(native.segments)
                    adapted.segments[16] = copy(native.segments[16])
                    adapted.segments[16].data = (native.segments[16].data[:0x1F18]+reference+
                                                native.segments[16].data[0x202B:])
                    self.assertIn((segment.index,entry),self.body_matches(adapted,built,16,0x1F18,354))
                    calls = [i for i in decompile.engine().disasm(reference,0)
                             if i.mnemonic=='lcall' and len(i.operands)==2]
                    self.assertEqual(len(calls),2)
                    target = fixups[entry+calls[1].address+1]
                    self.assertEqual(built.segments[target.target1-1].data[target.target2:target.target2+34],
                                     native.segments[29].data[0x17E1:0x1803])
                    matches += 1
            self.assertEqual(matches,1)
            checked += matches
        self.assertGreaterEqual(checked,3)

    def mouse_up_expected(self, raw, offset, selector):
        self.assertEqual(len(raw),275)
        instructions = list(decompile.engine().disasm(raw,0))
        init = (b'\xb8'+offset.to_bytes(2,'little')+b'\xba'+selector.to_bytes(2,'little')+
                bytes.fromhex('8946fc8956fe'))
        fields = {0x41:0x1C5,0x68:0x2DB,0x8C:0x3F1,0xB0:0x507,0xD4:0x61D}
        calls = {0x45,0x6C,0x90,0xB4,0xD8}
        blocks,positions = {},{}
        position = 0
        for ins in instructions:
            if ins.address==0:
                block = bytes.fromhex('c8040000')+init
            elif ins.address==1:
                block = b''
            elif ins.address==28:
                self.assertEqual(ins.mnemonic,'lcall')
                block = bytes.fromhex('ff5efc')
            elif ins.address in fields:
                self.assertEqual(ins.bytes,bytes.fromhex('268b7d09'))
                block = (bytes.fromhex('8cd88bd0c47e06268b85')+fields[ins.address].to_bytes(2,'little')+
                         bytes.fromhex('89c78ec2'))
            elif ins.address in calls:
                self.assertEqual(ins.bytes,bytes.fromhex('ff5d20'))
                block = b'\x26'+ins.bytes
            elif ins.address==113:
                self.assertEqual(ins.mnemonic,'jne')
                block = bytes.fromhex('7403e90000')
            else:
                block = ins.bytes
            positions[ins.address] = position
            blocks[ins.address] = bytearray(block)
            position += len(block)
        self.assertEqual(position,354)
        for ins in instructions:
            if ins.mnemonic.startswith('j'):
                delta = positions[ins.operands[0].imm]-positions[ins.address]-len(blocks[ins.address])
                if ins.address==113:
                    blocks[ins.address][3:5] = delta.to_bytes(2,'little',signed=True)
                else:
                    blocks[ins.address][ins.imm_offset:ins.imm_offset+ins.imm_size] = delta.to_bytes(ins.imm_size,'little',signed=True)
        return b''.join(blocks[ins.address] for ins in instructions)

    def test_published_mouse_move_preserves_receiver_fields_and_actual_import(self):
        from rebrew.formats.import_table import parse_imports
        from rebrew.formats.ne_relocations import read_segment_fixups

        native = decompile.Image(ROOT / 'original/holiday.exe')
        key = ('Tumenuform','BildMouseMove')
        self.assertFalse(any('Proc16_1E54' in declaration for declaration,_,_
                             in gen_tree._RECOVERED_FREE_BODIES[16]))
        locals_decl = gen_tree._RECOVERED_METHOD_LOCALS[key]
        statements = gen_tree._RECOVERED_METHOD_BODIES[key]
        math = [row for row in gen_tree._RECOVERED_FREE_BODIES[6]
                if row[0].startswith(('function Proc6_0F19(', 'function Proc6_0F53('))]
        source = ROOT / '.scratch/g10-published-mouse-move-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nuses Classes,Controls,Forms,WinTypes,WinProcs;\n'
                          'type TOuter16=packed record Pad:array[0..$17B]of Byte;F17C:Pointer;\n'
                          'Pad180:array[0..$5A9]of Byte;B72A:Byte;\n'
                          'Pad72B:array[0..14]of Byte;Obj73A:Byte;end;POuter16=^TOuter16;\n'
                          'Tumenuform=class(TForm) public\n'
                          'procedure BildMouseMove(Sender:TObject;Shift:TShiftState;X,Y:Integer);end;\n'
                          'procedure Run;\nprocedure Proc24_13B0(A0,A1,A2,A3,A4,A5:Word);\n' +
                          '\n'.join(row[0] for row in math) + '\nimplementation\n'
                          'var W54FC,W54FE,Anchor:Word;\n'
                          'procedure Proc24_13B0(A0,A1,A2,A3,A4,A5:Word);begin end;\n' +
                          '\n'.join(row[1] for row in math) +
                          '\nprocedure Tumenuform.BildMouseMove(Sender:TObject;Shift:TShiftState;X,Y:Integer);\n' +
                          locals_decl + 'begin\n' + statements + '\nend;\n'
                          'procedure Run;var F:Tumenuform;begin F:=nil;\n'
                          'F.BildMouseMove(nil,[],0,0);Anchor:=Ofs(W54FC);end;\nend.\n')
        probes = byte_match.compile_probe(source,'g10-published-mouse-move-test','Run;','-$S-')
        self.assertTrue(probes)
        native_imports = parse_imports(native.native.path)
        native_fixups = read_segment_fixups(native.data,native.native.segment_records[16],native.segments[16].data)
        cursor = native_fixups[0x1EA6]
        self.assertEqual((cursor.source,cursor.flags&3,cursor.target2),(3,1,17))
        self.assertEqual(native_imports[cursor.target1-1]['dll'],'USER')
        checked = 0
        images = [(probe,False) for probe in probes] + [(ROOT/'bin/main/HOLIDAY.EXE',True)]
        for path, whole in images:
            built = decompile.Image(path)
            imports = parse_imports(path)
            published = {(segment.index,offset) for segment in built.segments
                         for method,offset in decompile.published_methods(segment,'Tumenuform')
                         if method == 'BildMouseMove'} if whole else set()
            if whole:
                self.assertEqual(len(published),1)
            matches = 0
            for segment in built.segments:
                if not whole and segment.index != 0:
                    continue
                fixups = read_segment_fixups(built.data,built.native.segment_records[segment.index],segment.data)
                for function in decompile.discover(segment):
                    if function.size != 207 or (whole and (segment.index,function.offset) not in published):
                        continue
                    entry = function.offset
                    callback = fixups[entry+8]
                    self.assertEqual((callback.source,callback.flags&3),(2,0))
                    offset = int.from_bytes(segment.data[entry+5:entry+7],'little')
                    selector = int.from_bytes(segment.data[entry+8:entry+10],'little')
                    self.assertEqual(offset,callback.target2)
                    target = built.segments[callback.target1-1].data[offset:offset+7]
                    self.assertEqual(target,(native.segments[24].data[0x13B0:0x13B0+7] if whole else bytes.fromhex('5589e5c9ca0c00')))
                    expected = self.mouse_move_expected(native.segments[16].data[0x1E54:0x1F18],offset,selector)
                    adapted = copy(native)
                    adapted.segments = list(native.segments)
                    adapted.segments[16] = copy(native.segments[16])
                    adapted.segments[16].data = (native.segments[16].data[:0x1E54] + expected +
                                                native.segments[16].data[0x1F18:])
                    self.assertIn((segment.index,entry),self.body_matches(adapted,built,16,0x1E54,207))
                    calls = [i for i in decompile.engine().disasm(expected,0)
                             if i.mnemonic == 'lcall' and len(i.operands) == 2]
                    self.assertEqual(len(calls),8)
                    cursor = fixups[entry+calls[1].address+1]
                    self.assertEqual((cursor.source,cursor.flags&3,cursor.target2),(3,1,17))
                    self.assertEqual(imports[cursor.target1-1]['dll'],'USER')
                    for position,native_offset in ((4,0x177B),(7,0x179D)):
                        target = fixups[entry+calls[position].address+1]
                        self.assertEqual(built.segments[target.target1-1].data[target.target2:target.target2+34],
                                         native.segments[29].data[native_offset:native_offset+34])
                    if whole:
                        ds = [i.disp for i in decompile.engine().disasm(segment.data[entry:entry+207],0)
                              if i.disp_size and '[' in i.op_str and all(part not in i.op_str for part in ('bp','es:','cs:','ss:'))]
                        self.assertEqual(len(ds),2)
                        self.assertEqual(ds[1]-ds[0],2)
                    else:
                        self.assert_anchor_fields(adapted,[path],0x1E54,207,(0x54FC,0x54FE),0x54FC,16)
                    matches += 1
            self.assertEqual(matches,1)
            checked += matches
        self.assertGreaterEqual(checked,3)

    def mouse_move_expected(self, raw, offset, selector):
        self.assertEqual(len(raw),196)
        self.assertEqual(raw[:3],bytes.fromhex('5589e5'))
        instructions = list(decompile.engine().disasm(raw,0))
        init = (b'\xb8' + offset.to_bytes(2,'little') + b'\xba' + selector.to_bytes(2,'little') +
                bytes.fromhex('8946fc8956fe'))
        blocks,positions = {},{}
        position = 0
        for ins in instructions:
            if ins.address == 0:
                block = bytes.fromhex('c8040000')+init
            elif ins.address == 1:
                block = b''
            elif ins.address == 34:
                self.assertEqual(ins.mnemonic,'lcall')
                block = bytes.fromhex('ff5efc')
            else:
                block = ins.bytes
            positions[ins.address] = position
            blocks[ins.address] = bytearray(block)
            position += len(block)
        self.assertEqual(position,207)
        for ins in instructions:
            if ins.mnemonic.startswith('j'):
                delta = positions[ins.operands[0].imm]-positions[ins.address]-len(blocks[ins.address])
                blocks[ins.address][ins.imm_offset:ins.imm_offset+ins.imm_size] = delta.to_bytes(ins.imm_size,'little',signed=True)
        return b''.join(blocks[ins.address] for ins in instructions)

    def test_tile_visibility_preserves_orientations_result_and_actual_providers(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'function Proc10_245B(A0,A1:Integer):Boolean;'
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[10]
                    if decl == declaration)
        math = [row for row in gen_tree._RECOVERED_FREE_BODIES[6]
                if row[0].startswith(('function Proc6_0F19(', 'function Proc6_0F53('))]
        height = next(row for row in gen_tree._RECOVERED_FREE_BODIES[6] if 'Proc6_1FDB' in row[0])
        gate = next(row for row in gen_tree._RECOVERED_FREE_BODIES[10] if 'Proc10_21B7' in row[0])
        source = ROOT / '.scratch/g10-tile-visibility-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration + '\n' +
                          height[0] + '\n' + '\n'.join(row[0] for row in math) +
                          '\nimplementation\ntype TGrid22=array[0..0,0..250]of Byte;PGrid22=^TGrid22;\n'
                          'var PredPair:array[0..1]of Byte;Gap007E:array[0..$5481]of Byte;\n'
                          'Map0:PGrid22;Gap5504:array[0..43]of Byte;W5530,W5532,W5534,Anchor:Word;\n' +
                          '\n'.join(row[1] for row in math) + '\n' + height[1] +
                          '\n{$F-}\nprocedure Proc10_0E68(A0,A1,A2:Word);begin end;\n' + gate[1] +
                          '\n{$F+}\n' + body.replace('DataVal.','') +
                          '\nprocedure Run;var B:Boolean;begin B:=Proc10_245B(0,0);Anchor:=Ofs(W5530);end;\nend.\n')
        probes = byte_match.compile_probe(source,'g10-tile-visibility-test','Run;','-$S-')
        self.assertTrue(probes)
        checked = 0
        for probe in probes:
            built = decompile.Image(probe)
            gates = self.body_matches(native,built,10,0x21B7,66)
            heights = self.body_matches(native,built,6,0x1FDB,178)
            self.assertEqual(len(gates),1)
            self.assertEqual(len(heights),1)
            self.assertEqual(gates[0][0],heights[0][0])
            segment = built.segments[gates[0][0]]
            for function in decompile.discover(segment):
                if function.size != 498:
                    continue
                entry = function.offset
                reference = bytearray(native.segments[10].data[0x245B:0x264D])
                calls = 0
                for ins in decompile.engine().disasm(bytes(reference),0):
                    if ins.mnemonic == 'call':
                        self.assertEqual((0x245B+ins.operands[0].imm)&0xFFFF,0x21B7)
                        delta = gates[0][1]-entry-ins.address-ins.size
                        reference[ins.address+ins.imm_offset:ins.address+ins.imm_offset+ins.imm_size] = delta.to_bytes(2,'little',signed=True)
                        calls += 1
                self.assertEqual(calls,1)
                records = {r[3]:r for r in decompile.relocation_records(built) if r[0] == segment.index}
                far_calls = [i for i in decompile.engine().disasm(bytes(reference),0) if i.mnemonic == 'lcall']
                self.assertEqual(len(far_calls),8)
                targets = [records[entry+i.address+1][4:6] for i in far_calls]
                self.assertTrue(all(target == (heights[0][0]+1,heights[0][1]) for target in targets))
                run = min((f for f in decompile.discover(segment) if f.offset > entry),key=lambda f:f.offset)
                writes = [i for i in decompile.procedure_body(segment,run)
                          if i.mnemonic == 'mov' and i.op_str.startswith('ax, 0x')]
                self.assertEqual(len(writes),1)
                anchor = writes[0].operands[-1].imm
                original = native.segments[6].data[0x1FDB:0x208D]
                actual = segment.data[heights[0][1]:heights[0][1]+178]
                fields = 0
                for left,right in zip(decompile.engine().disasm(original,0),decompile.engine().disasm(actual,0)):
                    if left.disp == 0x5500:
                        self.assertEqual(left.disp-0x5530,right.disp-anchor)
                        fields += 1
                self.assertEqual(fields,4)
                adapted = copy(native)
                adapted.segments = list(native.segments)
                adapted.segments[10] = copy(native.segments[10])
                adapted.segments[10].data = (native.segments[10].data[:0x245B] + reference +
                                            native.segments[10].data[0x264D:])
                self.assert_anchor_fields(adapted,[probe],0x245B,498,
                                          (0x7C,0x5530,0x5532,0x5534),0x5530,10)
                checked += 1
        self.assertGreaterEqual(checked,1)

    def test_rectangle_redraw_preserves_orientations_slots_and_provider_bindings(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure Proc10_21F9(A0, A1, A2, A3: Integer);'
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[10]
                    if decl == declaration)
        math = [row for row in gen_tree._RECOVERED_FREE_BODIES[6]
                if row[0].startswith(('function Proc6_0F19(', 'function Proc6_0F53('))]
        height = next(row for row in gen_tree._RECOVERED_FREE_BODIES[6] if 'Proc6_1FDB' in row[0])
        gate = next(row for row in gen_tree._RECOVERED_FREE_BODIES[10] if 'Proc10_21B7' in row[0])
        span = next(row for row in gen_tree._RECOVERED_FREE_BODIES[10] if 'Proc10_26C8' in row[0])
        source = ROOT / '.scratch/g10-rectangle-redraw-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration + '\n' +
                          height[0] + '\n' + span[0] + '\n' + '\n'.join(row[0] for row in math) +
                          '\nimplementation\ntype TGrid22=array[0..0,0..250]of Byte;PGrid22=^TGrid22;\n'
                          'var PredPair:array[0..1]of Byte;Gap007E:array[0..$5481]of Byte;\n'
                          'Map0:PGrid22;Gap5504:array[0..43]of Byte;W5530,W5532,W5534,Anchor:Word;\n' +
                          '\n'.join(row[1] for row in math) + '\n' + height[1] +
                          '\n{$F-}\nprocedure Proc10_0E68(A0,A1,A2:Word);begin end;\n' + gate[1] +
                          '\n{$F+}\n' + span[1] + '\n' + body.replace('DataVal.','') +
                          '\nprocedure Run;begin Proc10_21F9(0,0,1,1);Anchor:=Ofs(W5530);end;\nend.\n')
        probes = byte_match.compile_probe(source,'g10-rectangle-redraw-test','Run;','-$S-')
        self.assertTrue(probes)
        checked = 0
        for probe in probes:
            built = decompile.Image(probe)
            gates = self.body_matches(native,built,10,0x21B7,66)
            heights = self.body_matches(native,built,6,0x1FDB,178)
            self.assertEqual(len(gates),1)
            self.assertEqual(len(heights),1)
            self.assertEqual(gates[0][0],heights[0][0])
            segment = built.segments[gates[0][0]]
            for function in decompile.discover(segment):
                if function.size != 610:
                    continue
                entry = function.offset
                reference = bytearray(native.segments[10].data[0x21F9:0x245B])
                calls = 0
                for ins in decompile.engine().disasm(bytes(reference),0):
                    if ins.mnemonic == 'call':
                        self.assertEqual((0x21F9+ins.operands[0].imm)&0xFFFF,0x21B7)
                        delta = gates[0][1]-entry-ins.address-ins.size
                        reference[ins.address+ins.imm_offset:ins.address+ins.imm_offset+ins.imm_size] = delta.to_bytes(2,'little',signed=True)
                        calls += 1
                self.assertEqual(calls,1)
                records = {r[3]:r for r in decompile.relocation_records(built) if r[0] == segment.index}
                far_calls = [i for i in decompile.engine().disasm(bytes(reference),0) if i.mnemonic == 'lcall']
                self.assertEqual(len(far_calls),9)
                targets = [records[entry+i.address+1][4:6] for i in far_calls]
                self.assertTrue(all(target == (heights[0][0]+1,heights[0][1]) for target in targets[:8]))
                span_segment,span_entry = targets[-1]
                actual_span = next(f for f in decompile.discover(built.segments[span_segment-1])
                                   if f.offset == span_entry)
                self.assertEqual(actual_span.size,56)
                self.assertEqual(built.segments[span_segment-1].data[span_entry+53:span_entry+56],bytes.fromhex('ca0400'))
                run = min((f for f in decompile.discover(segment) if f.offset > entry),key=lambda f:f.offset)
                writes = [i for i in decompile.procedure_body(segment,run)
                          if i.mnemonic == 'mov' and i.op_str.startswith('ax, 0x')]
                self.assertEqual(len(writes),1)
                anchor = writes[0].operands[-1].imm
                original = native.segments[6].data[0x1FDB:0x208D]
                actual = segment.data[heights[0][1]:heights[0][1]+178]
                fields = 0
                for left,right in zip(decompile.engine().disasm(original,0),decompile.engine().disasm(actual,0)):
                    if left.disp == 0x5500:
                        self.assertEqual(left.disp-0x5530,right.disp-anchor)
                        fields += 1
                self.assertEqual(fields,4)
                adapted = copy(native)
                adapted.segments = list(native.segments)
                adapted.segments[10] = copy(native.segments[10])
                adapted.segments[10].data = (native.segments[10].data[:0x21F9] + reference +
                                            native.segments[10].data[0x245B:])
                self.assert_anchor_fields(adapted,[probe],0x21F9,610,
                                          (0x7C,0x5530,0x5532,0x5534),0x5530,10)
                checked += 1
        self.assertGreaterEqual(checked,1)

    def test_redraw_span_preserves_clamps_and_native_near_contract(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure Proc10_26C8(A0, A1: Integer);'
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[10]
                    if decl == declaration)
        helpers = [row for row in gen_tree._RECOVERED_FREE_BODIES[6]
                   if row[0].startswith(('function Proc6_0F19(', 'function Proc6_0F53('))]
        self.assertEqual(len(helpers),2)
        source = ROOT / '.scratch/g10-redraw-span-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration + '\n' +
                          '\n'.join(row[0] for row in helpers) + '\nimplementation\n' +
                          '\n'.join(row[1] for row in helpers) +
                          '\n{$F-}\nprocedure Proc10_0E68(A0,A1,A2:Word);begin end;\n{$F+}\n' +
                          body + '\nprocedure Run;begin Proc10_26C8(0,19);end;\nend.\n')
        probes = byte_match.compile_probe(source,'g10-redraw-span-test','Run;','-$S-')
        self.assertTrue(probes)
        interface = (ROOT/'src/main/DARSTELL.PAS').read_text().split('\nimplementation',1)[0]
        self.assertNotIn('procedure Proc10_0E68',interface)
        self.assertEqual(native.segments[10].data[0x21B4:0x21B7],bytes.fromhex('c20600'))
        checked = 0
        for probe in probes:
            built = decompile.Image(probe)
            for segment in built.segments:
                targets = [f for f in decompile.discover(segment)
                           if segment.data[f.offset:f.offset+7] == bytes.fromhex('5589e5c9c20600')]
                if not targets:
                    continue
                self.assertEqual(len(targets),1)
                for function in decompile.discover(segment):
                    if function.size != 56:
                        continue
                    entry = function.offset
                    reference = bytearray(native.segments[10].data[0x26C8:0x2700])
                    calls = 0
                    for ins in decompile.engine().disasm(bytes(reference),0):
                        if ins.mnemonic == 'call':
                            self.assertEqual((0x26C8+ins.operands[0].imm)&0xFFFF,0xE68)
                            delta = targets[0].offset-entry-ins.address-ins.size
                            reference[ins.address+ins.imm_offset:ins.address+ins.imm_offset+ins.imm_size] = delta.to_bytes(2,'little',signed=True)
                            calls += 1
                    self.assertEqual(calls,1)
                    adapted = copy(native)
                    adapted.segments = list(native.segments)
                    adapted.segments[10] = copy(native.segments[10])
                    adapted.segments[10].data = (native.segments[10].data[:0x26C8] + reference +
                                                native.segments[10].data[0x2700:])
                    self.assertIn((segment.index,entry),self.body_matches(adapted,built,10,0x26C8,56))
                    checked += 1
        self.assertGreaterEqual(checked,1)

    def test_completion_predicate_preserves_tables_thresholds_and_near_providers(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'function Proc1_0297: Boolean;'
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                    if decl == declaration)
        offsets = {0xA2:146,0x134:158,0x1D2:181}
        helpers = [body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                   if re.search(r'Proc1_([0-9A-F]{4})',decl)
                   and int(re.search(r'Proc1_([0-9A-F]{4})',decl)[1],16) in offsets]
        self.assertEqual(len(helpers), 3)
        source = ROOT / '.scratch/g10-completion-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\ntype TCur6=packed record Pad:array[0..5]of Byte;W6:Word;end;PCur6=^TCur6;\n TRec1345=packed record Pad1:array[0..$24A]of Byte;Ptr24B:PChar;end;\n TAny1=packed record X:Byte;end;PAny1=^TAny1;\nfunction Proc1_0C6E(A0:Byte):LongInt;\nfunction Proc6_03AC(P:PCur6):Word;\nfunction Proc14_1345(A0:Byte;var A1:TRec1345):LongInt;\nimplementation\n type TGrid22=array[0..0,0..250]of Byte;PGrid22=^TGrid22;\nvar Pair006E:array[0..1]of Byte;Gap0070:array[0..$4C0D]of Byte;\n G4C7E,G4C80,G4C82,G4C84,G4C86,G4C88:Word;\n G4C8A,G4C8C,G4C8E,G4C90:Word;Pad0DF4:array[0..3]of Byte;G4C96,G4C98:Word;\n Gap4C9A:array[0..$879]of Byte;G5514:PGrid22;\n Gap5518:array[0..$10BD]of Byte;G65D6:Pointer;\n Gap65DA:array[0..$929]of Byte;G6F04:PAny1;\n W6F08,W6F0A,W6F0C,W6F0E,W6F10,W6F12,W6F14,W6F16:Word;\n Gap6F18:array[0..11]of Byte;G6F24:Pointer;Anchor:Word;\nfunction Proc1_0C6E(A0:Byte):LongInt;begin Proc1_0C6E:=0;end;\nfunction Proc6_03AC(P:PCur6):Word;begin Proc6_03AC:=P^.W6;end;\nfunction Proc14_1345(A0:Byte;var A1:TRec1345):LongInt;begin Proc14_1345:=0;end;\n' + '{$F-}\n' + '\n'.join(helpers) + '\n' +
                          body.replace('DataVal.','') + '\n{$F+}\nprocedure Run;var B:Boolean;\n'
                          'begin B:=Proc1_0297;Anchor:=Ofs(G6F24);end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-completion-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        helper_fields = {0xA2:(0x4C8E,0x4C90,0x4C96,0x4C98,0x5514,0x6F14,0x6F16),
                         0x134:(0x4C8A,0x4C8C,0x4C96,0x4C98,0x5514,0x6F10,0x6F12),
                         0x1D2:(0x4C7E,0x4C80,0x6F0C,0x6F0E)}
        # The catalog tail is the next procedure's table, not executable0297.
        tail = native.segments[1].data[0x41B:0x42B]
        self.assertEqual(len(tail),16)
        self.assertTrue(all(0x42B <= int.from_bytes(tail[i:i+2],'little') < 0x512
                            for i in range(0,16,2)))
        checked = 0
        for probe in probes:
            built = decompile.Image(probe)
            targets = {}
            for offset, size in offsets.items():
                matches = self.body_matches(native, built, 1, offset, size)
                self.assertEqual(len(matches),1)
                targets[offset] = matches[0]
            segments = {value[0] for value in targets.values()}
            self.assertEqual(len(segments),1)
            segment = built.segments[segments.pop()]
            for function in decompile.discover(segment):
                if function.size != 388:
                    continue
                entry = function.offset
                run = min((f for f in decompile.discover(segment) if f.offset > entry),
                          key=lambda f:f.offset)
                writes = [i for i in decompile.procedure_body(segment,run)
                          if i.mnemonic == 'mov' and i.op_str.startswith('ax, 0x')]
                self.assertEqual(len(writes),1)
                anchor = writes[0].operands[-1].imm
                for offset, size in offsets.items():
                    original = native.segments[1].data[offset:offset+size]
                    actual_entry = targets[offset][1]
                    actual = segment.data[actual_entry:actual_entry+size]
                    seen = set()
                    for left,right in zip(decompile.engine().disasm(original,0),
                                          decompile.engine().disasm(actual,0)):
                        if left.disp in helper_fields[offset]:
                            self.assertEqual(left.disp-0x6F24,right.disp-anchor)
                            seen.add(left.disp)
                    self.assertEqual(seen,set(helper_fields[offset]))
                reference = bytearray(native.segments[1].data[0x297:0x41B])
                calls = 0
                for ins in decompile.engine().disasm(bytes(reference),0):
                    if ins.mnemonic == 'call':
                        target = (0x297+ins.operands[0].imm)&0xFFFF
                        self.assertIn(target, offsets)
                        delta = targets[target][1] - entry - ins.address - ins.size
                        reference[ins.address+ins.imm_offset:ins.address+ins.imm_offset+ins.imm_size] = delta.to_bytes(2,'little',signed=True)
                        calls += 1
                    if ins.mnemonic == 'jmp' and 'cs:' in ins.op_str:
                        self.assertEqual(ins.disp,0x287)
                        reference[ins.address+ins.disp_offset:ins.address+ins.disp_offset+ins.disp_size] = (entry-16).to_bytes(2,'little')
                self.assertEqual(calls,3)
                table = native.segments[1].data[0x287:0x297]
                expected = b''.join((int.from_bytes(table[i:i+2],'little')-0x297+entry).to_bytes(2,'little')
                                    for i in range(0,16,2))
                self.assertEqual(segment.data[entry-16:entry], expected)
                adapted = copy(native)
                adapted.segments = list(native.segments)
                adapted.segments[1] = copy(native.segments[1])
                adapted.segments[1].data = (native.segments[1].data[:0x297] + reference +
                                            native.segments[1].data[0x41B:])
                self.assert_anchor_fields(adapted,[probe],0x297,388,
                                          (0x6E,0x65D6,0x6F04,0x6F24),0x6F24)
                checked += 1
        self.assertGreaterEqual(checked,1)

    def test_cancellation_predicate_preserves_dispatch_table_and_callees(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                    if decl == 'function Proc1_042B: Boolean;')
        helper = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                      if decl == 'function Proc1_0002(A0: Byte): Boolean;')
        getter = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[14]
                      if decl.startswith('function Proc14_13F1('))
        source = ROOT / '.scratch/g10-cancellation-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\ntype TFar14L=packed record Head:array[0..$23]of Byte;\n W24:SmallInt;Tail:array[0..34]of Byte;Items:array[0..255]of LongInt;end;\n PFar14L=^TFar14L;\n TCur6=packed record Pad:array[0..5]of Byte;W6:Word;end;PCur6=^TCur6;\nfunction Proc1_0C6E(A0:Byte):LongInt;\nfunction Proc14_13F1(X:ShortInt;P:PFar14L):LongInt;\nfunction Proc6_03AC(P:PCur6):Word;\nimplementation\nvar Pair006E:array[0..1]of Byte;Gap0070:array[0..$6451]of Byte;\n Pad64C2:array[0..23]of Byte;Gap64DA:array[0..$FB]of Byte;G65D6:Pointer;\n Gap65DA:array[0..$929]of Byte;G6F04:PFar14L;\n Gap6F08:array[0..$1B]of Byte;G6F24:Pointer;Anchor:Word;\nfunction Proc1_0C6E(A0:Byte):LongInt;begin Proc1_0C6E:=0;end;\nfunction Proc6_03AC(P:PCur6):Word;begin Proc6_03AC:=P^.W6;end;\n' + getter + '\n{$F-}\n' + helper + '\n' +
                          body.replace('DataVal.','') + '\n{$F+}\nprocedure Run;var B:Boolean;\n'
                          'begin B:=Proc1_042B;Anchor:=Ofs(G6F24);end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-cancellation-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        checked = 0
        for probe in probes:
            built = decompile.Image(probe)
            helpers = self.body_matches(native, built, 1, 2, 160)
            self.assertEqual(len(helpers), 1)
            helper_segment, helper_entry = helpers[0]
            for function in decompile.discover(built.segments[helper_segment]):
                if function.size != 231:
                    continue
                entry = function.offset
                segment = built.segments[helper_segment]
                reference = bytearray(native.segments[1].data[0x42B:0x512])
                calls = 0
                for ins in decompile.engine().disasm(bytes(reference), 0):
                    if ins.mnemonic == 'call':
                        self.assertEqual((0x42B+ins.operands[0].imm)&0xFFFF, 2)
                        delta = helper_entry - entry - ins.address - ins.size
                        reference[ins.address+ins.imm_offset:ins.address+ins.imm_offset+ins.imm_size] = delta.to_bytes(2,'little',signed=True)
                        calls += 1
                    if ins.mnemonic == 'jmp' and 'cs:' in ins.op_str:
                        self.assertEqual(ins.disp, 0x41B)
                        reference[ins.address+ins.disp_offset:ins.address+ins.disp_offset+ins.disp_size] = (entry-16).to_bytes(2,'little')
                self.assertEqual(calls, 2)
                records = {r[3]:r for r in decompile.relocation_records(built) if r[0] == helper_segment}
                far_calls = [i for i in decompile.engine().disasm(bytes(reference),0)
                             if i.mnemonic == 'lcall']
                self.assertEqual(len(far_calls), 6)
                for ins in far_calls:
                    target = records[entry+ins.address+1]
                    self.assertEqual(built.segments[target[4]-1].data[target[5]:target[5]+21],
                                     native.segments[6].data[0x3AC:0x3C1])
                table = native.segments[1].data[0x41B:0x42B]
                expected = b''.join((int.from_bytes(table[i:i+2],'little')-0x42B+entry).to_bytes(2,'little')
                                    for i in range(0,16,2))
                self.assertEqual(segment.data[entry-16:entry], expected)
                adapted = copy(native)
                adapted.segments = list(native.segments)
                adapted.segments[1] = copy(native.segments[1])
                adapted.segments[1].data = (native.segments[1].data[:0x42B] + reference +
                                            native.segments[1].data[0x512:])
                self.assert_anchor_fields(adapted, [probe], 0x42B, 231,
                                          (0x6E,0x65D6,0x6F24), 0x6F24)
                checked += 1
        self.assertGreaterEqual(checked, 1)

    def test_accounting_stream_write_preserves_payload_and_all_addresses(self):
        self.accounting_stream_probe(0x54C0)

    def test_accounting_stream_read_preserves_payload_and_all_addresses(self):
        self.accounting_stream_probe(0x539F)

    def accounting_stream_probe(self, offset):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = f'procedure Proc1_{offset:04X}(var A0: File);'
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                    if decl == declaration)
        source = ROOT / f'.scratch/g10-stream-{offset:04x}-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nimplementation\nvar Pair004C:array[0..1]of Byte;\n'
                          'Gap004E:array[0..$3E4B]of Byte;\n'
                          'MapShift22:array[0..3155]of Byte;\n'
                          'G4AEE:Word;Gap4AF0:array[0..321]of Byte;\n'
                          'Pad0D94:array[0..75]of Byte;Anchor:Word;\n' + body.replace('DataVal.','') +
                          f'\nprocedure Run;var F:File;begin Proc1_{offset:04X}(F);Anchor:=Ofs(MapShift22);end;\nend.\n')
        probes = byte_match.compile_probe(source, f'g10-stream-{offset:04x}-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, offset, 289,
                                  (0x4C6E,0x4C72,0x4C76,0x4C7A), 0x3E9A, 1,
                                  (8,29,50,71,92,113,134,155,176))

    def test_render_text_loader_preserves_full_body_literals_and_table_extents(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[10]
                    if decl == 'procedure Proc10_271B;')
        source = ROOT / '.scratch/g10-render-text-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\nprocedure Proc10_271B;\n'
                          'implementation\nvar G4DE2:array[0..0]of Char;\n'
                          'Gap4DE3:array[0..$1898]of Byte;\n'
                          'G667E,G6682,G6686,G668A,G668E,G6692,G6696,G669A,G669E:Pointer;\n'
                          'Gap66A2:array[0..31]of Byte;G66C2,G66C6:Pointer;Anchor:Word;\n' + body +
                          '\nprocedure Run;begin Proc10_271B;Anchor:=Ofs(G667E);end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-render-text-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        literal = b'\x0cdarstell.dat'
        self.assertEqual(native.segments[10].data[0x270E:0x271B], literal)
        checked = 0
        for probe in probes:
            built = decompile.Image(probe)
            for segment in built.segments:
                for function in decompile.discover(segment):
                    if function.size != 1585:
                        continue
                    entry = function.offset
                    if segment.data[entry:entry+4] != bytes.fromhex('c80c0200'):
                        continue
                    self.assertEqual(segment.data[entry-13:entry], literal)
                    reference = bytearray(native.segments[10].data[0x271B:0x2D4C])
                    self.assertEqual(reference[26], 0xBF)
                    self.assertEqual(reference[29], 0x0E)
                    reference[27:29] = (entry-13).to_bytes(2, 'little')
                    adapted = copy(native)
                    adapted.segments = list(native.segments)
                    adapted.segments[10] = copy(native.segments[10])
                    adapted.segments[10].data = (native.segments[10].data[:0x271B] + reference +
                                                native.segments[10].data[0x2D4C:])
                    self.assert_anchor_fields(adapted, [probe], 0x271B, 1585,
                                              (0x667E,0x6682,0x6686,0x668A,0x668E,0x6692,
                                               0x6696,0x669A,0x669E,0x66C2,0x66C6), 0x667E, 10, (16,))
                    checked += 1
        self.assertGreaterEqual(checked, 1)

    def test_terrain_reader_preserves_signed_bounds_and_byte_return(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'function Proc10_075E(A0, A1: Integer): Byte;'
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[10]
                    if decl == declaration)
        source = ROOT / '.scratch/g10-terrain-reader-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nimplementation\ntype TGrid22=array[0..0,0..250]of Byte;PGrid22=^TGrid22;\n'
                          'var PredPair:array[0..1]of Byte;Gap007e:array[0..$5481]of Byte;\n'
                          'Map0:PGrid22;Anchor:Word;\n' + body.replace('DataVal.','') +
                          '\nprocedure Run;var B:Byte;begin B:=Proc10_075E(1,2);Anchor:=Ofs(PredPair);end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-terrain-reader-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x75E, 179, (0x7C,0x5500), 0x7C, 10)

    def test_render_tables_release_preserves_complete_body(self):
        self.render_memory_probe(0x2DF8, 178, False)

    def test_render_tables_allocation_preserves_complete_body(self):
        self.render_memory_probe(0x2D4C, 172, True)

    def render_memory_probe(self, offset, size, allocate):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = f'procedure Proc10_{offset:04X};'
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[10]
                    if decl == declaration)
        source = ROOT / f'.scratch/g10-render-memory-{offset:04x}-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nprocedure Proc10_271B;\nimplementation\nvar '
                          'G667E,G6682,G6686,G668A,G668E,G6692,G6696,G669A,G669E:Pointer;'
                          'Gap66A2:array[0..31]of Byte;G66C2,G66C6:Pointer;Anchor:Word;\n'
                          'procedure Proc10_271B;begin end;\n' + body +
                          f'\nprocedure Run;begin Proc10_{offset:04X};Anchor:=Ofs(G667E);end;\nend.\n')
        probes = byte_match.compile_probe(source, f'g10-render-memory-{offset:04x}-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        roots = (0x667E,0x6682,0x6686,0x668A,0x668E,0x6692,0x6696,0x669A,0x669E,0x66C2,0x66C6)
        fields = tuple(address+d for address in roots for d in (0,2))
        self.assert_anchor_fields(native, probes, offset, size, fields, 0x667E, 10)

    def test_menu_adjustment_preserves_native_slots_and_return_contract(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure Proc16_0235(A0, A1: Word);'
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[16]
                    if decl == declaration)
        source = ROOT / '.scratch/g10-menu-adjustment-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nprocedure Proc16_02D9(A0:Word);\nprocedure Proc2_1AE2(A0,A1,A2:Word);\n'
                          'function Proc2_1D62(N:LongInt):LongInt;\nimplementation\n'
                          'var G6FB8:Word;Gap6FBA:array[0..3]of Byte;'
                          'G6FBE,G6FC0,Gap6FC2,G6FC4,Anchor:Word;\n'
                          'procedure Proc16_02D9(A0:Word);begin end;\n'
                          'procedure Proc2_1AE2(A0,A1,A2:Word);begin end;\n'
                          'function Proc2_1D62(N:LongInt):LongInt;begin Proc2_1D62:=N;end;\n' + body +
                          '\nprocedure Run;begin Proc16_0235(0,0);Anchor:=Ofs(G6FB8);end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-menu-adjustment-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        checked = 0
        for probe in probes:
            built = decompile.Image(probe)
            for segment in built.segments:
                for function in decompile.discover(segment):
                    if function.size != 165:
                        continue
                    entry = function.offset
                    record = next(r for r in decompile.relocation_records(built)
                                  if r[0] == segment.index and r[3] == entry + 8)
                    self.assertEqual(record[1:3], (2,0))
                    target = int.from_bytes(segment.data[entry+5:entry+7], 'little')
                    selector = int.from_bytes(segment.data[entry+8:entry+10], 'little')
                    self.assertEqual(target, record[5])
                    self.assertEqual(built.segments[record[4]-1].data[target:target+7],
                                     bytes.fromhex('5589e5c9ca0600'))
                    raw = native.segments[16].data[0x235:0x2BC]
                    instructions = list(decompile.engine().disasm(raw, 0))
                    blocks, positions = {}, {}
                    position = 0
                    for ins in instructions:
                        if ins.address == 0:
                            block = (bytes.fromhex('c8080000b8') + target.to_bytes(2,'little') + b'\xba' +
                                     selector.to_bytes(2,'little') + bytes.fromhex('8946f88956fa'))
                        elif ins.address == 0xB:
                            block = bytes.fromhex('7e03e90000')
                        elif ins.address in (0x26,0x55):
                            block = bytes.fromhex('268b05268b55028946fc8956fe')
                        elif ins.address in (0x29,0x2C,0x58,0x5B):
                            block = b''
                        elif ins.address == 0x6A:
                            block = bytes.fromhex('ff5ef8')
                        else:
                            block = (bytes.fromhex('c47efc') if ins.address in (0x2F,0x5E,0x66) else b'') + ins.bytes
                        positions[ins.address] = position
                        blocks[ins.address] = bytearray(block)
                        position += len(block)
                    self.assertEqual(position, 165)
                    for ins in instructions:
                        if ins.mnemonic.startswith('j'):
                            destination = positions[ins.operands[0].imm]
                            if ins.address == 0xB:
                                blocks[ins.address][3:5] = (destination-positions[ins.address]-5).to_bytes(2,'little',signed=True)
                            else:
                                delta = destination - positions[ins.address] - len(blocks[ins.address])
                                blocks[ins.address][ins.imm_offset:ins.imm_offset+ins.imm_size] = delta.to_bytes(ins.imm_size,'little',signed=True)
                    expected = b''.join(blocks[ins.address] for ins in instructions)
                    adapted = copy(native)
                    adapted.segments = list(native.segments)
                    adapted.segments[16] = copy(native.segments[16])
                    adapted.segments[16].data = (native.segments[16].data[:0x235] + expected +
                                                native.segments[16].data[0x2BC:])
                    self.assert_anchor_fields(adapted, [probe], 0x235, 165,
                                              (0x6FB8,0x6FBE,0x6FC0,0x6FC4), 0x6FB8, 16)
                    checked += 1
        self.assertGreaterEqual(checked, 1)

    def test_menu_gate_preserves_complete_body(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[16]
                    if decl == 'procedure Proc16_0123;')
        source = ROOT / '.scratch/g10-menu-gate-test.pas'
        source.parent.mkdir(exist_ok=True)
        source.write_text('unit BMATCHU;\ninterface\nuses Controls;\nprocedure Run;\n'
                          'implementation\nvar G6FB4: Pointer; G6FB8: Word;\n'
                          'procedure Proc16_02D9(A0: Word); far;\nbegin end;\n' +
                          body.replace('procedure Proc16_0123;', 'procedure Run;') +
                          '\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-menu-gate-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assertTrue(any(self.body_matches(native, decompile.Image(p), 16, 0x123, 41)
                            for p in probes))

    def test_accounting_calculation_preserves_complete_body(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                    if decl == 'function Proc1_0829(A0: Byte): LongInt;')
        source = ROOT / '.scratch/g10-accounting-test.pas'
        source.parent.mkdir(exist_ok=True)
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\nimplementation\n'
                          'var MapShift22: array[0..3155] of Byte; G4AEE, Anchor: Word;\n{$F-}\n' + body +
                          '\n{$F+}\nprocedure Run;\nvar N: LongInt;\n'
                          'begin N := Proc1_0829(1); Anchor := Ofs(G4AEE); end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-accounting-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x829, 58,
                                  (0x4A8A, 0x4A8C, 0x4A92, 0x4A94))

    def test_interpolation_preserves_signed_index_and_table_offsets(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                    if decl == 'function Proc1_0709(A0: Byte; A1: ShortInt): LongInt;')
        source = ROOT / '.scratch/g10-interpolation-test.pas'
        source.parent.mkdir(exist_ok=True)
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\nimplementation\n'
                          'var MapShift22: array[0..3155] of Byte; G4AEE, Anchor: Word;\n{$F-}\n' + body +
                          '\n{$F+}\nprocedure Run;\nvar N: LongInt;\n'
                          'begin N := Proc1_0709(1, 0); Anchor := Ofs(G4AEE); end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-interpolation-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x709, 109,
                                  (0x4A96, 0x4A98, 0x4AC2, 0x4AC4))

    def test_accounting_clamp_preserves_complete_body_and_fields(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        probes = self.clamp_probes('function Proc1_097F(A0: LongInt): Byte;',
                                   'Proc1_097F(1)', 'g10-clamp-test')
        self.assert_anchor_fields(native, probes, 0x97F, 73,
                                  (0x4A8A, 0x4A8C, 0x4A92, 0x4A94))

    def test_table_clamp_preserves_subtraction_order_and_fields(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        probes = self.clamp_probes('function Proc1_0907(A0: LongInt; A1: ShortInt): Byte;',
                                   'Proc1_0907(1, 0)', 'g10-table-clamp-test')
        self.assert_anchor_fields(native, probes, 0x907, 120,
                                  (0x4A96, 0x4A98, 0x4AC2, 0x4AC4))

    def test_record_accounting_preserves_signed_divisor_branch(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                    if decl == 'function Proc1_0A56(A0: Pointer): LongInt;')
        source = ROOT / '.scratch/g10-record-accounting-test.pas'
        source.parent.mkdir(exist_ok=True)
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\nimplementation\n'
                          'var G736E, G7372: Pointer; Anchor: Word;\n{$F-}\n' + body +
                          '\n{$F+}\nprocedure Run;\nvar N: LongInt; R: array[0..7] of Byte;\n'
                          'begin N := Proc1_0A56(@R); Anchor := Ofs(G736E); end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-record-accounting-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0xA56, 181, (0x736E, 0x7372), 0x736E)

    def test_indexed_long_product_preserves_fields_and_global_offsets(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'function Proc1_05D9(A0: Byte): LongInt;'
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                    if decl == declaration)
        source = ROOT / '.scratch/g10-indexed-product-test.pas'
        source.parent.mkdir(exist_ok=True)
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nimplementation\nvar Pad64C2: array[0..23] of Byte;\n'
                          'Gap64DA: array[0..$A49] of Byte; G6F24: Pointer; Anchor: Word;\n' + body +
                          '\nprocedure Run;\nvar N: LongInt;\n'
                          'begin N := Proc1_05D9(1); Anchor := Ofs(G6F24); end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-indexed-product-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x5D9, 83, (0x64C6, 0x64C8, 0x6F24), 0x6F24)

    def test_accounting_list_total_preserves_traversal_and_globals(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                    if decl == 'function Proc1_0B0B(A0: Byte): LongInt;')
        helper = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                      if decl == 'function Proc1_0A56(A0: Pointer): LongInt;')
        source = ROOT / '.scratch/g10-list-total-test.pas'
        source.parent.mkdir(exist_ok=True)
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n'
                          'function Proc1_0B0B(A0: Byte): LongInt;\nimplementation\n'
                          + LIST_GLOBALS +
                          '{$F-}\n' + helper + '\n{$F+}\n' + body +
                          '\nprocedure Run;\nvar N: LongInt;\n'
                          'begin N := Proc1_0B0B(1); Anchor := Ofs(G4C96); end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-list-total-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        fields = (0x4C8A, 0x4C8C, 0x4C8E, 0x4C90, 0x4C92, 0x4C94, 0x4C96, 0x4C98,
                  0x5514, 0x6F08, 0x6F0A, 0x6F10, 0x6F12, 0x6F14, 0x6F16, 0x736E)
        self.assert_anchor_fields(native, probes, 0xB0B, 355, fields, 0x4C96)

    def test_signed_byte_difference_product_preserves_operands(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'function Proc1_0660(A0, A1: Byte): LongInt;'
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                    if decl == declaration)
        source = ROOT / '.scratch/g10-byte-difference-test.pas'
        source.parent.mkdir(exist_ok=True)
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nimplementation\nvar Pad64C2: array[0..23] of Byte;\n'
                          'Gap64DA: array[0..$E93] of Byte; G736E: Pointer; Anchor: Word;\n' + body +
                          '\nprocedure Run;\nvar N: LongInt;\n'
                          'begin N := Proc1_0660(1, 2); Anchor := Ofs(G736E); end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-byte-difference-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x660, 86, (0x64C2, 0x64C4, 0x736E), 0x736E)

    def test_selected_kind_sum_preserves_all_node_fields(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        probes = self.near_list_probes('function Proc1_00A2(A0: Byte): LongInt;',
                                       'Proc1_00A2(1)', 'g10-selected-kind-test')
        self.assert_anchor_fields(native, probes, 0xA2, 146,
                                  (0x4C8E, 0x4C90, 0x4C96, 0x4C98, 0x5514, 0x6F14, 0x6F16),
                                  0x4C96)

    def test_thresholded_sum_preserves_signed_fields_and_globals(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        probes = self.near_list_probes('function Proc1_0134(A0: Byte): LongInt;',
                                       'Proc1_0134(1)', 'g10-thresholded-sum-test')
        self.assert_anchor_fields(native, probes, 0x134, 158,
                                  (0x4C8A, 0x4C8C, 0x4C96, 0x4C98, 0x5514, 0x6F10, 0x6F12),
                                  0x4C96)

    def test_weighted_mean_preserves_list_fields_and_executable_extent(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        probes = self.near_list_probes('function Proc1_01D2: LongInt;',
                                       'Proc1_01D2', 'g10-weighted-mean-test')
        self.assert_anchor_fields(native, probes, 0x1D2, 181,
                                  (0x4C7E,0x4C80,0x6F0C,0x6F0E), 0x4C96)
        segment = native.segments[1]
        catalog = next(f for f in decompile.discover(segment) if f.offset == 0x1D2)
        self.assertEqual(catalog.size, 197)
        self.assertEqual(0x1D2 + 181, 0x287)
        self.assertEqual(segment.data[0x286], 0xC3)
        table = segment.data[0x287:0x297]
        targets = [int.from_bytes(table[i:i+2], 'little') for i in range(0,16,2)]
        following = list(decompile.engine().disasm(segment.data[0x297:0x42B], 0x297))
        self.assertTrue(any(i.mnemonic == 'jmp' and 'cs:[bx + 0x287]' in i.op_str
                            for i in following))
        self.assertEqual(len(set(targets)), 8)
        self.assertTrue(set(targets) <= {i.address for i in following})

    def near_list_probes(self, declaration, call, tag):
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                    if decl == declaration)
        source = ROOT / f'.scratch/{tag}.pas'
        source.parent.mkdir(exist_ok=True)
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\nimplementation\n' +
                          LIST_GLOBALS + '{$F-}\n' + body +
                          '\n{$F+}\nprocedure Run;\nvar N: LongInt;\n' +
                          f'begin N := {call}; Anchor := Ofs(G4C96); end;\nend.\n')
        probes = byte_match.compile_probe(source, tag, 'Run;', '-$S-')
        self.assertTrue(probes)
        return probes

    def test_menu_entry_adjustment_preserves_modes_and_fields(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure Proc16_01B2(A0, A1: Word);'
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[16]
                    if decl == declaration)
        helpers = [r for r in gen_tree._RECOVERED_FREE_BODIES[2]
                   if r[0].startswith(('function Proc2_1E05(', 'function Proc2_1C86('))]
        helpers += [r for r in gen_tree._RECOVERED_FREE_BODIES[6]
                    if r[0].startswith('function Proc6_0F19(')]
        source = ROOT / '.scratch/g10-menu-entry-adjustment-test.pas'
        source.parent.mkdir(exist_ok=True)
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nprocedure Proc16_02D9(A0: Word);\n' + '\n'.join(r[0] for r in helpers) +
                          '\nimplementation\nvar G6FB8: Word; Gap6FBA: array[0..3] of Byte;\n'
                          'G6FBE,G6FC0,Gap6FC2,G6FC4,Anchor: Word;\n'
                          'procedure Proc16_02D9(A0: Word); begin end;\n' +
                          '\n'.join(r[1] for r in helpers) + '\n' + body +
                          '\nprocedure Run;\nbegin Proc16_01B2(0, 0); Anchor := Ofs(G6FB8); end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-menu-entry-adjustment-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x1B2, 131,
                                  (0x6FB8, 0x6FBE, 0x6FC0, 0x6FC4), 0x6FB8, 16)

    def test_accounting_text_loader_preserves_full_body_literals_and_storage_views(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure Proc1_55EE;'
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                    if decl == declaration)
        source = ROOT / '.scratch/g10-accounting-text-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nimplementation\nvar MapShift22:array[0..3155]of Byte;\n'
                          'Gap4AEE:array[0..$143]of Byte;Pad0D94:array[0..75]of Byte;\n'
                          'Gap4C7E:array[0..$2F]of Byte;G4CAE:Byte;Gap4CB0:array[0..$131]of Byte;\n'
                          'G4DE2:array[0..0]of Char;Pad4DE3:array[0..143]of Byte;Anchor:Word;\n' +
                          body + '\nprocedure Run;begin Proc1_55EE;Anchor:=Ofs(G4CAE);end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-accounting-text-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        literal = b'\x0cabrechne.dat'
        self.assertEqual(native.segments[1].data[0x55E1:0x55EE], literal)
        checked = 0
        for probe in probes:
            built = decompile.Image(probe)
            for segment in built.segments:
                for function in decompile.discover(segment):
                    if function.size != 494:
                        continue
                    entry = function.offset
                    if segment.data[entry:entry+4] != bytes.fromhex('c8020200'):
                        continue
                    self.assertEqual(segment.data[entry-13:entry], literal)
                    reference = bytearray(native.segments[1].data[0x55EE:0x57DC])
                    self.assertEqual(reference[26], 0xBF)
                    self.assertEqual(reference[29], 0x0E)
                    reference[27:29] = (entry-13).to_bytes(2, 'little')
                    adapted = copy(native)
                    adapted.segments = list(native.segments)
                    adapted.segments[1] = copy(native.segments[1])
                    adapted.segments[1].data = (native.segments[1].data[:0x55EE] + reference +
                                                native.segments[1].data[0x57DC:])
                    self.assert_anchor_fields(adapted, [probe], 0x55EE, 494,
                                              (0x4A8A,0x4A8C,0x4A8E,0x4A90,0x4A92,0x4A94,
                                               0x4A96,0x4A98,0x4AC2,0x4AC4,0x4C6E,0x4C72,
                                               0x4C76,0x4C7A,0x4CAE), 0x4CAE, 1, (16,))
                    checked += 1
        self.assertGreaterEqual(checked, 1)

    def test_first_copy_handler_preserves_local_slots_and_callback_contract(self):
        self.copy_handler_probes(0x15DD, '1F8F', 'first')

    def test_second_copy_handler_preserves_local_slots_and_distinct_search(self):
        self.copy_handler_probes(0x16BE, '20E0', 'second')

    def copy_handler_probes(self, offset, search, tag):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = f'procedure Proc1_{offset:04X}(A0: Word);'
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                    if decl == declaration)
        source = ROOT / f'.scratch/g10-copy-{tag}-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\ntype PWord2=^Word;\n' +
                          f'function Proc2_{search}(A0,A1,A2,A3,A4:SmallInt;P1,P2:PWord2):Word;\n' +
                          'procedure Proc17_2C04(A0,A1,A2,A3,A4:Word);\n'
                          'function Proc17_2C3B(A0,A1:Word):Boolean;\nimplementation\n'
                          'type TGrid22=array[0..0,0..250]of Byte;PGrid22=^TGrid22;\n'
                          'var G4C8E,G4C90:Word;Gap4C92:array[0..$889]of Byte;MapTile1:PGrid22;Anchor:Word;\n' +
                          f'function Proc2_{search}(A0,A1,A2,A3,A4:SmallInt;P1,P2:PWord2):Word;'
                          f'begin Proc2_{search}:=0;end;\n' +
                          'procedure Proc17_2C04(A0,A1,A2,A3,A4:Word);begin end;\n'
                          'function Proc17_2C3B(A0,A1:Word):Boolean;begin Proc17_2C3B:=False;end;\n{$F-}\n' +
                          body + f'\n{{$F+}}\nprocedure Run;begin Proc1_{offset:04X}(1);'
                          'Anchor:=Ofs(G4C8E);end;\nend.\n')
        probes = byte_match.compile_probe(source, f'g10-copy-{tag}-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        checked = 0
        for probe in probes:
            built = decompile.Image(probe)
            for segment in built.segments:
                for function in decompile.discover(segment):
                    if function.size != 268:
                        continue
                    entry = function.offset
                    data = segment.data
                    if data[entry:entry+4] != bytes.fromhex('c80e0000'):
                        continue
                    record = next(r for r in decompile.relocation_records(built)
                                  if r[0] == segment.index and r[3] == entry + 8)
                    self.assertEqual(record[1:3], (2,0))
                    target = int.from_bytes(data[entry+5:entry+7], 'little')
                    selector = int.from_bytes(data[entry+8:entry+10], 'little')
                    self.assertEqual(target, record[5])
                    self.assertEqual(built.segments[record[4]-1].data[target:target+7],
                                     bytes.fromhex('5589e5c9ca0a00'))
                    expected = self.copy_handler_expected(
                        native.segments[1].data[offset:offset+225], target, selector)
                    adapted = copy(native)
                    adapted.segments = list(native.segments)
                    adapted.segments[1] = copy(native.segments[1])
                    adapted.segments[1].data = (native.segments[1].data[:offset] + expected +
                                                native.segments[1].data[offset+225:])
                    self.assert_anchor_fields(adapted, [probe], offset, 268,
                                              (0x4C8E,0x4C90,0x551C), 0x4C8E)
                    checked += 1
        self.assertGreaterEqual(checked, 1)

    def copy_handler_expected(self, raw, offset, selector):
        instructions = list(decompile.engine().disasm(raw, 0))
        extra = {0xE,0x12,0x4B,0x4F,0x53,0x59,0x7A,0x9D,0xD0,0xD4}
        self.assertEqual(len(raw), 225)
        self.assertEqual(raw[4:14], bytes.fromhex('c43e8e4c897ef68c46f8'))
        init = (b'\xb8' + offset.to_bytes(2,'little') + b'\xba' + selector.to_bytes(2,'little') +
                bytes.fromhex('8946f28956f4'))
        capture = bytes.fromhex('a18e4c8b16904c8946f68956f8')
        blocks, positions = {}, {}
        position = 0
        for ins in instructions:
            if ins.address == 0:
                block = bytes.fromhex('c80e0000') + init
            elif ins.address == 4:
                block = capture
            elif ins.address in (8,11):
                block = b''
            elif ins.address == 0x87:
                self.assertEqual(ins.mnemonic, 'lcall')
                block = bytes.fromhex('ff5ef2')
            else:
                block = (bytes.fromhex('c47ef6') if ins.address in extra else b'') + ins.bytes
            positions[ins.address] = position
            blocks[ins.address] = bytearray(block)
            position += len(block)
        self.assertEqual(position, 268)
        for ins in instructions:
            if ins.mnemonic.startswith('j'):
                self.assertEqual(ins.operands[0].type, decompile.capstone.CS_OP_IMM)
                target = ins.operands[0].imm
                self.assertNotIn(target, (8,11))
                delta = positions[target] - (positions[ins.address] + len(blocks[ins.address]))
                blocks[ins.address][ins.imm_offset:ins.imm_offset+ins.imm_size] = delta.to_bytes(
                    ins.imm_size, 'little', signed=True)
        return b''.join(blocks[ins.address] for ins in instructions)

    def test_balance_predicate_preserves_signed_comparisons_and_field_bindings(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                    if decl == 'function Proc1_0002(A0: Byte): Boolean;')
        getter = next(r for r in gen_tree._RECOVERED_FREE_BODIES[14]
                      if r[0].startswith('function Proc14_13F1('))
        source = ROOT / '.scratch/g10-balance-predicate-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n'
                          'type TFar14L=packed record Head:array[0..$23]of Byte;\n'
                          'W24:SmallInt;Tail:array[0..34]of Byte;\n'
                          'Items:array[0..255]of LongInt;end;PFar14L=^TFar14L;\n'
                          'function Proc1_0C6E(A0:Byte):LongInt;\n' + getter[0] +
                          '\nimplementation\nvar Pad64C2:array[0..23]of Byte;\n'
                          'Gap64DA:array[0..$A29]of Byte;G6F04:PFar14L;\n'
                          'Gap6F08:array[0..$1B]of Byte;G6F24:Pointer;Anchor:Word;\n'
                          'function Proc1_0C6E(A0:Byte):LongInt;begin Proc1_0C6E:=0;end;\n' +
                          getter[1] + '\n{$F-}\n' + body +
                          '\n{$F+}\nprocedure Run;var B:Boolean;\n'
                          'begin B:=Proc1_0002(1);Anchor:=Ofs(G6F24);end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-balance-predicate-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x2, 160,
                                  (0x64CE,0x64D0,0x6F04,0x6F24), 0x6F24)
        reference = native.segments[14].data[0x13F1:0x1419]
        for probe in probes:
            built = decompile.Image(probe)
            for segment, entry in self.body_matches(native, built, 1, 0x2, 160):
                calls = [i for i in decompile.engine().disasm(
                    native.segments[1].data[2:162], 0) if i.mnemonic == 'lcall']
                self.assertEqual(len(calls), 3)
                records = {r[3]:r for r in decompile.relocation_records(built) if r[0] == segment}
                destinations = [records[entry+i.address+1][4:6] for i in calls]
                self.assertEqual(destinations[0], destinations[2])
                target_segment, target_offset = destinations[1]
                self.assertEqual(built.segments[target_segment-1].data[target_offset:target_offset+40],
                                 reference)

    def test_capped_total_preserves_used_slots_and_verifies_callback_provider(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'function Proc1_0C6E(A0: Byte): LongInt;'
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                    if decl == declaration)
        helper = next(r for r in gen_tree._RECOVERED_FREE_BODIES[6]
                      if r[0].startswith('function Proc6_0EE7('))
        source = ROOT / '.scratch/g10-capped-total-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nprocedure Proc15_057A(A0:Word);\n'
                          'function Proc15_0191(A0:Byte):LongInt;\n'
                          'function Proc1_0B0B(A0:Byte):LongInt;\n' + helper[0] +
                          '\nimplementation\nprocedure Proc15_057A(A0:Word);begin end;\n'
                          'function Proc15_0191(A0:Byte):LongInt;begin Proc15_0191:=0;end;\n'
                          'function Proc1_0B0B(A0:Byte):LongInt;begin Proc1_0B0B:=0;end;\n' +
                          helper[1] + '\n' + body +
                          '\nprocedure Run;var N:LongInt;begin N:=Proc1_0C6E(1);end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-capped-total-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        checked = 0
        for probe in probes:
            built = decompile.Image(probe)
            prefixes = set(self.body_matches(native, built, 1, 0xC72, 26))
            for segment, suffix in self.body_matches(native, built, 1, 0xC91, 127):
                entry = suffix - 45
                data = built.segments[segment].data
                self.assertEqual(data[entry:entry+4], bytes.fromhex('c8100000'))
                self.assertEqual(data[entry+4], 0xB8)
                self.assertEqual(data[entry+7], 0xBA)
                self.assertEqual(data[entry+10:entry+16], bytes.fromhex('8946f08956f2'))
                self.assertIn((segment,entry+16), prefixes)
                self.assertEqual(data[entry+42:entry+45], bytes.fromhex('ff5ef0'))
                function = next(f for f in decompile.discover(built.segments[segment]) if f.offset == entry)
                self.assertEqual(function.size, 172)
                record = next(r for r in decompile.relocation_records(built)
                              if r[0] == segment and r[3] == entry + 8)
                self.assertEqual(record[1:3], (2,0))
                target = int.from_bytes(data[entry+5:entry+7], 'little')
                self.assertEqual(target, record[5])
                self.assertEqual(built.segments[record[4]-1].data[target:target+7],
                                 bytes.fromhex('5589e5c9ca0200'))
                checked += 1
        self.assertGreaterEqual(checked, 1)
        clamp = native.segments[6].data[0xEE7:0xF19]
        self.assertTrue(any(clamp in s.data for p in probes for s in decompile.Image(p).segments))

    def test_pair_insertion_preserves_search_output_and_known_conversion_gap(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                    if decl == 'procedure Proc1_19EA;')
        probes = self.pair_chain_probes(body, 'Proc1_19EA', 'g10-pair-insertion-test', 0x19EA)
        raw = native.segments[1].data[0x19EA:0x1A52]
        self.assertEqual(raw[0x20:0x22], bytes.fromhex('7444'))
        self.assertEqual(raw[0x40], 0x50)
        expected = bytearray(raw[:0x40] + bytes.fromhex('30e4') + raw[0x40:])
        expected[0x21] += 2
        self.assertEqual(len(expected), 106)
        adapted = copy(native)
        adapted.segments = list(native.segments)
        adapted.segments[1] = copy(native.segments[1])
        adapted.segments[1].data = (native.segments[1].data[:0x19EA] + expected +
                                    native.segments[1].data[0x1A52:])
        self.assert_anchor_fields(adapted, probes, 0x19EA, 106, (0x4C8A,0x5514), 0x5500)

    def test_pair_count_reconciliation_preserves_actions_and_near_targets(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                    if decl == 'procedure Proc1_1AEA(A0: Byte);')
        probes = self.pair_chain_probes(body, 'Proc1_1AEA(1)', 'g10-pair-count-test', 0x1AEA)
        raw = native.segments[1].data[0x1AEA:0x1B4B]
        expected = bytearray(raw)
        calls = [i for i in decompile.engine().disasm(raw, 0x1AEA) if i.mnemonic == 'call']
        self.assertEqual([i.operands[0].imm for i in calls],
                         [0x19EA,0x1A52,0x19EA,0x1A52,0x1A81])
        shifts = {0x19EA: -5, 0x1A52: -3, 0x1A81: 0}
        for ins in calls:
            at = ins.address - 0x1AEA + 1
            displacement = int.from_bytes(raw[at:at+2], 'little', signed=True)
            expected[at:at+2] = (displacement + shifts[ins.operands[0].imm]).to_bytes(
                2, 'little', signed=True)
        adapted = copy(native)
        adapted.segments = list(native.segments)
        adapted.segments[1] = copy(native.segments[1])
        adapted.segments[1].data = (native.segments[1].data[:0x1AEA] + expected +
                                    native.segments[1].data[0x1B4B:])
        self.assert_anchor_fields(adapted, probes, 0x1AEA, 97, (0x4C8A,), 0x5500)

    def test_pair_list_maintenance_preserves_signed_ranges_and_callback_targets(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                    if decl == 'procedure Proc1_1B4B;')
        probes = self.pair_chain_probes(body, 'Proc1_1B4B', 'g10-pair-list-test', 0x1B4B)
        self.assert_anchor_fields(native, probes, 0x1B4B, 172,
                                  (0x4C8A,0x4C8C,0x6F10,0x6F12), 0x5500)

    def pair_chain_probes(self, body, call, tag, offset):
        helpers = [r[1] for r in gen_tree._RECOVERED_FREE_BODIES[1]
                   if (match := re.search(r'Proc1_([0-9A-F]{4})', r[0]))
                   and int(match[1],16) in {0x179F,0x1848,0x19EA,0x1A52,0x1A81,0x1AEA}
                   and int(match[1],16) < offset]
        source = ROOT / f'.scratch/{tag}.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' +
                          (body.splitlines()[0] + '\n' if offset == 0x1B4B else '') +
                          'procedure Proc2_11CD(A0,A1,A2:Word);\n'
                          'procedure Proc2_122F(A0,A1:Word);\n'
                          'procedure Proc10_21F9(A0,A1,A2,A3:Word);\n'
                          'function Proc6_1F93(A,B:Integer):Boolean;\n'
                          'function Proc6_1E62(A,B:Integer):Word;\nimplementation\n'
                          'type TGrid22=array[0..0,0..250]of Byte;PGrid22=^TGrid22;\n'
                          'var G4C8A,G4C8C:Word;Gap4C8E:array[0..$863]of Byte;\n'
                          'Sel10Board:Pointer;Gap54F6:array[0..9]of Byte;\n'
                          'Map0,MapTileA,MapTileMid,MapTileC,G5510,G5514:PGrid22;\n'
                          'Gap5518:array[0..$19EF]of Byte;\n'
                          'W6F08,W6F0A,W6F0C,W6F0E,W6F10,W6F12,W6F14,W6F16,Anchor:Word;\n'
                          'procedure Proc2_11CD(A0,A1,A2:Word);begin end;\n'
                          'procedure Proc2_122F(A0,A1:Word);begin end;\n'
                          'procedure Proc10_21F9(A0,A1,A2,A3:Word);begin end;\n'
                          'function Proc6_1F93(A,B:Integer):Boolean;begin Proc6_1F93:=True;end;\n'
                          'function Proc6_1E62(A,B:Integer):Word;begin Proc6_1E62:=0;end;\n{$F-}\n' +
                          '\n'.join(helpers) + ('\n{$F+}\n' if offset == 0x1B4B else '\n') + body +
                          f'\n{{$F+}}\nprocedure Run;begin {call};Anchor:=Ofs(Map0);end;\nend.\n')
        probes = byte_match.compile_probe(source, tag, 'Run;', '-$S-')
        self.assertTrue(probes)
        return probes

    def test_random_pair_update_preserves_selection_board_and_redraw(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                    if decl == 'procedure Proc1_1A81;')
        source = ROOT / '.scratch/g10-random-pair-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n'
                          'procedure Proc10_21F9(A0,A1,A2,A3:Word);\nimplementation\n'
                          'type TGrid22=array[0..0,0..250]of Byte;PGrid22=^TGrid22;\n'
                          'var G4C8A,G4C8C:Word;Gap4C8E:array[0..$863]of Byte;\n'
                          'Sel10Board:Pointer;Gap54F6:array[0..$19]of Byte;G5510:PGrid22;Anchor:Word;\n'
                          'procedure Proc10_21F9(A0,A1,A2,A3:Word);begin end;\n{$F-}\n' + body +
                          '\n{$F+}\nprocedure Run;begin Proc1_1A81;Anchor:=Ofs(G4C8A);end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-random-pair-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x1A81, 105,
                                  (0x4C8A,0x54F2,0x5510), 0x4C8A)

    def test_bounds_allocation_preserves_sizes_pointer_stores_and_scalar_resets(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure Proc1_57DC;'
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                    if decl == declaration)
        source = ROOT / '.scratch/g10-bounds-allocation-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nprocedure Proc1_55EE;\nimplementation\n'
                          'var MapShift22:array[0..3155]of Byte;Gap4AEE:array[0..$143]of Byte;\n'
                          'Pad0D94:array[0..75]of Byte;G4C7E,Anchor:Word;\n'
                          'procedure Proc1_55EE;begin end;\n' + body +
                          '\nprocedure Run;begin Proc1_57DC;Anchor:=Ofs(G4C7E);end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-bounds-allocation-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x57DC, 83,
                                  (0x4A84,0x4A86,0x4A88) + tuple(range(0x4C6E,0x4C7E,2)), 0x4C7E)

    def test_bounds_release_preserves_allocation_sizes_and_root_order(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure Proc1_582F;'
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                    if decl == declaration)
        source = ROOT / '.scratch/g10-bounds-release-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nimplementation\nvar Pad0D94:array[0..75]of Byte;G4C7E,Anchor:Word;\n' +
                          body + '\nprocedure Run;begin Proc1_582F;Anchor:=Ofs(G4C7E);end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-bounds-release-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x582F, 69,
                                  tuple(range(0x4C6E,0x4C7E,2)), 0x4C7E)

    def test_rounded_bounds_preserve_arithmetic_and_pointer_cells(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        probes = self.bounds_probes('function Proc1_0EA1(A0, A1: LongInt; A2: ShortInt): LongInt;',
                                    'Proc1_0EA1(1,2,0)', 'g10-rounded-bounds-test')
        self.assert_anchor_fields(native, probes, 0xEA1, 150, (0x4C6E,0x4C72), 0x4C7E)

    def test_weighted_bounds_preserve_products_divisions_and_pointer_cells(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        probes = self.bounds_probes('function Proc1_0DE9(A0, A1: LongInt; A2: ShortInt): LongInt;',
                                    'Proc1_0DE9(1,2,0)', 'g10-weighted-bounds-test')
        self.assert_anchor_fields(native, probes, 0xDE9, 184, (0x4C6E,0x4C72), 0x4C7E)

    def test_percentage_bounds_preserve_shortcut_and_pointer_cells(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        probes = self.bounds_probes('function Proc1_0D10(A0: LongInt; A1: ShortInt): LongInt;',
                                    'Proc1_0D10(1,0)', 'g10-percentage-bounds-test')
        self.assert_anchor_fields(native, probes, 0xD10, 217, (0x4C76,0x4C7A), 0x4C7E)

    def bounds_probes(self, declaration, call, tag):
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                    if decl == declaration)
        helpers = [r for r in gen_tree._RECOVERED_FREE_BODIES[6]
                   if r[0].startswith(('function Proc6_0F19(', 'function Proc6_0F53('))]
        source = ROOT / f'.scratch/{tag}.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' +
                          '\n'.join(r[0] for r in helpers) +
                          '\nimplementation\nvar Pad0D94: array[0..75]of Byte; G4C7E,Anchor:Word;\n' +
                          '\n'.join(r[1] for r in helpers) + '\n{$F-}\n' + body +
                          '\n{$F+}\nprocedure Run; var N:LongInt;\n' +
                          f'begin N:={call}; Anchor:=Ofs(G4C7E); end;\nend.\n')
        probes = byte_match.compile_probe(source, tag, 'Run;', '-$S-')
        self.assertTrue(probes)
        return probes

    def test_rectangle_wrapper_preserves_signed_minima_and_inclusive_spans(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure Proc10_264D(A0, A1, A2, A3: Integer);'
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[10]
                    if decl == declaration)
        helper = next(row for row in gen_tree._RECOVERED_FREE_BODIES[6]
                      if row[0].startswith('function Proc6_0F53('))
        source = ROOT / '.scratch/g10-rectangle-wrapper-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nprocedure Proc10_21F9(A0,A1,A2,A3: Word);\n' + helper[0] +
                          '\nimplementation\nprocedure Proc10_21F9(A0,A1,A2,A3: Word); begin end;\n' +
                          helper[1] + '\n' + body +
                          '\nprocedure Run; begin Proc10_264D(-1,2,3,-4); end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-rectangle-wrapper-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assertTrue(any(self.body_matches(native, decompile.Image(p), 10, 0x264D, 74)
                            for p in probes))

    def test_menu_flag_write_preserves_file_buffer_and_io_arguments(self):
        self.menu_flag_stream_probes(0x3C3C, 'write')

    def test_menu_flag_read_preserves_logical_tail_and_io_arguments(self):
        self.menu_flag_stream_probes(0x3C6D, 'read')

    def menu_flag_stream_probes(self, offset, tag):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = f'procedure Proc16_{offset:04X}(var A0: File);'
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[16]
                    if decl == declaration)
        source = ROOT / f'.scratch/g10-menu-flag-{tag}-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nimplementation\nvar Pad7044: array[0..11]of Byte; Anchor: Word;\n' +
                          body + '\nprocedure Run; var F: File;\n'
                          f'begin Proc16_{offset:04X}(F); Anchor:=Ofs(Pad7044); end;\nend.\n')
        probes = byte_match.compile_probe(source, f'g10-menu-flag-{tag}-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        if offset == 0x3C6D:
            segment = native.segments[16]
            self.assertEqual(segment.alloc, len(segment.data) + 1)
            self.assertEqual(len(segment.data) - offset, 48)
            self.assertEqual(segment.data[-2:], bytes.fromhex('ca04'))
            native = copy(native)
            native.segments = list(native.segments)
            native.segments[16] = copy(segment)
            native.segments[16].data += b'\x00'
        raw = native.segments[16].data[offset:offset+49]
        immediate_sites = tuple(i.address for i in decompile.engine().disasm(raw, 0)
                                if i.mnemonic == 'mov' and i.op_str.startswith('di, 0x'))
        self.assertEqual([i.operands[-1].imm for i in decompile.engine().disasm(raw, 0)
                          if i.address in immediate_sites], [0x704E, 0x704F])
        self.assert_anchor_fields(native, probes, offset, 49, (), 0x7044, 16, immediate_sites)

    def test_menu_close_forwards_same_receiver_in_native_order(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure Proc16_02BC(A0, A1: Word);'
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[16]
                    if decl == declaration)
        source = ROOT / '.scratch/g10-menu-close-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nprocedure Proc16_0E92(A0: Pointer);\n'
                          'procedure Proc16_1B24(A0: Pointer);\nimplementation\n'
                          'var G6FB4,G6FB6,Anchor: Word;\n'
                          'procedure Proc16_0E92(A0: Pointer); begin end;\n'
                          'procedure Proc16_1B24(A0: Pointer); begin end;\n' + body +
                          '\nprocedure Run; begin Proc16_02BC(0,0); Anchor:=Ofs(G6FB4); end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-menu-close-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x2BC, 29, (0x6FB4,), 0x6FB4, 16)

    def test_menu_release_preserves_sizes_fields_and_free_order(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure Proc16_1B24(A0: Pointer);'
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[16]
                    if decl == declaration)
        source = ROOT / '.scratch/g10-menu-release-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nimplementation\nvar Pad1826: array[0..3]of Byte; G6FBE: Word;\n'
                          'G6FC0: Word; Anchor: Word;\n' + body +
                          '\nprocedure Run; begin Proc16_1B24(nil); Anchor:=Ofs(Pad1826); end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-menu-release-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x1B24, 279,
                                  (0x6FBA, 0x6FBC, 0x6FC0, 0x6FC2), 0x6FBA, 16)
        free_body = native.segments[33].data[0x20C4:0x20DF]
        self.assertTrue(any(free_body in s.data for p in probes for s in decompile.Image(p).segments))

    def test_native_noop_keeps_literal_body_and_far_cleanup(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure Proc16_0E8B(A0:Pointer);'
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[16]
                    if decl == declaration)
        source = ROOT / '.scratch/g10-noop-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nimplementation\n' + body +
                          '\nprocedure Run; begin Proc16_0E8B(nil); end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-noop-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        raw = native.segments[16].data[0xE8B:0xE92]
        self.assertEqual(raw, bytes.fromhex('5589e5c9ca0400'))
        self.assertTrue(any(raw in s.data for p in probes for s in decompile.Image(p).segments))

    def test_gated_total_preserves_flag_and_signed_division(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'function Proc1_062C: LongInt;'
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                    if decl == declaration).replace('DataVal.', '')
        source = ROOT / '.scratch/g10-gated-total-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nfunction Proc1_0B0B(A0: Byte): LongInt;\nimplementation\n'
                          'var Pair0070: array[0..11]of Byte; Anchor: Word;\n'
                          'function Proc1_0B0B(A0: Byte): LongInt; begin Proc1_0B0B:=0; end;\n' +
                          body + '\nprocedure Run;\nvar N:LongInt;\n'
                          'begin N:=Proc1_062C; Anchor:=Ofs(Pair0070); end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-gated-total-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x62C, 52, (0x72,), 0x70)

    def test_selection_snapshot_preserves_word_order_flags_and_callees(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure Proc16_3195;'
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[16]
                    if decl == declaration)
        source = ROOT / '.scratch/g10-selection-snapshot-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nprocedure Proc3_39B3;\nfunction Proc6_1FC2(A0,A1:Word):Boolean;\n'
                          'function Proc0_3E0D(A0,A1:Integer):Integer;\n'
                          'function Proc0_3E8D(A0,A1:Integer):Integer;\nimplementation\n'
                          'var W605A,W605C:Word;Gap605E:array[0..$2E5]of Byte;\n'
                          'G6344,G6346:Word;P6348:Pointer;G634C:Byte;Gap634E:array[0..$67A]of Word;\n'
                          'Pad7044:array[0..11]of Byte;Anchor:Word;\n'
                          'procedure Proc3_39B3;begin end;\n'
                          'function Proc6_1FC2(A0,A1:Word):Boolean;begin Proc6_1FC2:=True;end;\n'
                          'function Proc0_3E0D(A0,A1:Integer):Integer;begin Proc0_3E0D:=0;end;\n'
                          'function Proc0_3E8D(A0,A1:Integer):Integer;begin Proc0_3E8D:=0;end;\n' +
                          body + '\nprocedure Run;begin Proc16_3195;Anchor:=Ofs(W605A);end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-selection-snapshot-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x3195, 88,
                                  (0x605A,0x605C,0x6344,0x6346,0x6348,0x634A,0x634C,0x704E,0x704F),
                                  0x605A,16)

    def test_active_selection_preserves_var_output_with_known_instruction_order(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure Proc16_31ED;'
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[16]
                    if decl == declaration)
        source = ROOT / '.scratch/g10-active-selection-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\ntype TLinePoint15=packed record X,Y:SmallInt;end;\n'
                          'function Proc15_2396(C1,R1,C2,R2:SmallInt;var Point:TLinePoint15;Actor:Byte):Boolean;\nimplementation\n'
                          'var G6344,G6346:Word;P6348:Pointer;G634C:Byte;Anchor:Word;\n'
                          'function Proc15_2396(C1,R1,C2,R2:SmallInt;var Point:TLinePoint15;Actor:Byte):Boolean;begin end;\n' +
                          body.replace('SEG15.', '') +
                          '\nprocedure Run;begin Proc16_31ED;Anchor:=Ofs(G6344);end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-active-selection-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        raw = native.segments[16].data[0x31ED:0x3216]
        # The typed var output keeps native LEA-before-PUSH order.
        self.assertEqual(raw[27:31], bytes.fromhex('8d7efc16'))
        self.assert_anchor_fields(native, probes, 0x31ED, 41,
                                  (0x6344,0x6346,0x6348,0x634A,0x634C), 0x6344,16)

    def test_menu_navigation_preserves_coordinates_and_known_receiver_reload(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure Proc16_017F(A0, A1: Word);'
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[16]
                    if decl == declaration)
        source = ROOT / '.scratch/g10-menu-navigation-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nprocedure Proc4_0787(A0,A1:Integer;A2:Pointer);\nimplementation\n'
                          'var P6532:Pointer;Gap6536:array[0..$A87]of Byte;\n'
                          'G6FBE,G6FC0,Gap6FC2,G6FC4,Anchor:Word;\n'
                          'procedure Proc4_0787(A0,A1:Integer;A2:Pointer);begin end;\n' + body.replace('DATWIN.TState4', 'Byte') +
                          '\nprocedure Run;begin Proc16_017F(0,0);Anchor:=Ofs(P6532);end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-menu-navigation-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        raw = native.segments[16].data[0x17F:0x1B2]
        self.assertEqual(raw[0xB], 0x7F)
        self.assertEqual(raw[0x24:0x28], bytes.fromhex('c43e3265'))
        self.assertEqual(raw[0x28:0x2A], bytes.fromhex('0657'))
        # The typed pointer argument keeps native's single LES before PUSH ES/DI.
        self.assert_anchor_fields(native, probes, 0x17F, 51,
                                  (0x6532,0x6FBE,0x6FC0,0x6FC4), 0x6532,16)

    def test_menu_selection_preserves_gate_and_pointer_payload(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure Proc16_014C(A0, A1: Word);'
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[16]
                    if decl == declaration)
        source = ROOT / '.scratch/g10-menu-selection-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nprocedure Proc16_02D9(A0: Word);\n'
                          'procedure Proc2_1931(A0: Pointer; A1: Byte);\nimplementation\n'
                          'var G6FB8: Word; Gap6FBA: array[0..3] of Byte;\n'
                          'G6FBE,G6FC0,Gap6FC2,G6FC4,Anchor: Word;\n'
                          'procedure Proc16_02D9(A0: Word); begin end;\n'
                          'procedure Proc2_1931(A0: Pointer; A1: Byte); begin end;\n' + body +
                          '\nprocedure Run;\nbegin Proc16_014C(0,0); Anchor:=Ofs(G6FB8); end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-menu-selection-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assertEqual(native.segments[16].data[0x14C:0x14F], bytes.fromhex('5589e5'))
        for probe in probes:
            built = decompile.Image(probe)
            # A direct pointer-value argument needs no WITH temporary, so the native frame remains.
            for segment, offset in self.body_matches(native, built, 16, 0x14F, 48):
                self.assertEqual(built.segments[segment].data[offset-3:offset],
                                 bytes.fromhex('5589e5'))
        self.assert_anchor_fields(native, probes, 0x14F, 48,
                                  (0x6FB8, 0x6FBE, 0x6FC0, 0x6FC4), 0x6FB8, 16)

    def test_pair_forwarding_preserves_index_and_byte_decrement(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                    if decl == 'procedure Proc1_1A52;')
        source = ROOT / '.scratch/g10-pair-forward-test.pas'
        source.parent.mkdir(exist_ok=True)
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n'
                          'procedure Proc2_122F(A0,A1: Word);\nimplementation\n'
                          'var G4C8A,G4C8C,Anchor: Word;\n'
                          'procedure Proc2_122F(A0,A1: Word); begin end;\n{$F-}\n' + body +
                          '\n{$F+}\nprocedure Run;\n'
                          'begin Proc1_1A52; Anchor := Ofs(G4C8A); end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-pair-forward-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        reference = list(decompile.engine().disasm(native.segments[1].data[0x1A52:0x1A81], 0))

        def operations(instructions):
            return [(i.mnemonic, '<callee>' if i.mnemonic == 'lcall' and len(i.operands) == 2
                     and all(op.type == decompile.capstone.CS_OP_IMM for op in i.operands) else
                     'di, ptr [<root>]' if i.mnemonic == 'les'
                     and re.fullmatch(r'di, ptr \[0x[0-9a-f]+\]', i.op_str) else i.op_str)
                    for i in instructions]

        expected = operations(reference)
        self.assertEqual(expected[0], ('enter', '4, 0'))
        expected[0] = ('enter', '8, 0')
        at = expected.index(('add', 'di, ax')) + 1
        self.assertEqual(expected[at:at + 2],
                         [('push', 'word ptr es:[di + 0x15]'), ('push', 'word ptr es:[di + 0x13]')])
        expected[at:at + 2] = [('add', 'di, 0x13'), ('push', 'word ptr es:[di + 2]'),
                               ('push', 'word ptr es:[di]')]
        checked = 0
        for p in probes:
            built = decompile.Image(p)
            for segment in built.segments:
                functions = list(decompile.discover(segment))
                for f in functions:
                    if f.size != 50:
                        continue
                    instructions = decompile.procedure_body(segment, f)
                    if operations(instructions) != expected:
                        continue
                    self.assertEqual(sum(i.size for i in instructions), 50)
                    run = min((g for g in functions if g.offset > f.offset), key=lambda g: g.offset)
                    anchors = [i.operands[1].imm for i in decompile.procedure_body(segment, run)
                               if i.mnemonic == 'mov' and len(i.operands) == 2
                               and i.operands[0].type == decompile.capstone.CS_OP_REG
                               and i.reg_name(i.operands[0].reg) == 'ax'
                               and i.operands[1].type == decompile.capstone.CS_OP_IMM]
                    self.assertEqual(anchors, [instructions[1].disp])
                    checked += 1
        self.assertGreaterEqual(checked, 1)

    def test_board_predicate_preserves_signed_gates_and_all_board_values(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'function Proc1_179F(A0: Word; A1, A2: Integer): Boolean;'
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                    if decl == declaration)
        source = ROOT / '.scratch/g10-board-predicate-test.pas'
        source.parent.mkdir(exist_ok=True)
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n'
                          'function Proc6_1F93(A,B: Integer): Boolean;\n'
                          'function Proc6_1E62(A,B: Integer): Word;\nimplementation\n'
                          'type TGrid22=array[0..0,0..250] of Byte; PGrid22=^TGrid22;\n'
                          'var Map0,MapTileA,MapTileMid,MapTileC,G5510,G5514: PGrid22; Anchor: Word;\n'
                          'function Proc6_1F93(A,B: Integer): Boolean; begin Proc6_1F93:=True; end;\n'
                          'function Proc6_1E62(A,B: Integer): Word; begin Proc6_1E62:=0; end;\n'
                          '{$F-}\n' + body + '\n{$F+}\nprocedure Run;\nvar B: Boolean;\n'
                          'begin B:=Proc1_179F(1,2,3); Anchor:=Ofs(Map0); end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-board-predicate-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x179F, 169,
                                  (0x5500, 0x5504, 0x5508, 0x550C, 0x5514), 0x5500)

    def test_perimeter_search_preserves_frame_and_output_protocol(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                    if decl == 'function Proc1_1848(A0, A1: Integer; var A2: LongInt): Boolean;')
        helper = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                      if decl == 'function Proc1_179F(A0: Word; A1, A2: Integer): Boolean;')
        source = ROOT / '.scratch/g10-perimeter-test.pas'
        source.parent.mkdir(exist_ok=True)
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n'
                          'function Proc6_1F93(A,B: Integer): Boolean;\n'
                          'function Proc6_1E62(A,B: Integer): Word;\nimplementation\n'
                          'type TGrid22=array[0..0,0..250] of Byte; PGrid22=^TGrid22;\n'
                          'var Sel10Board: Pointer; Gap54F6: array[0..9] of Byte;\n'
                          'Map0,MapTileA,MapTileMid,MapTileC,G5510,G5514: PGrid22; Anchor: Word;\n'
                          'function Proc6_1F93(A,B: Integer): Boolean; begin Proc6_1F93:=True; end;\n'
                          'function Proc6_1E62(A,B: Integer): Word; begin Proc6_1E62:=0; end;\n'
                          '{$F-}\n' + helper + '\n' + body +
                          '\n{$F+}\nprocedure Run;\nvar B: Boolean; P: LongInt;\n'
                          'begin B:=Proc1_1848(1,2,P); Anchor:=Ofs(Map0); end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-perimeter-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x1848, 418, (0x54F2, 0x5508), 0x5500)

    def clamp_probes(self, declaration, call, tag):
        body = next(body for decl, body, _ in gen_tree._RECOVERED_FREE_BODIES[1]
                    if decl == declaration)
        helpers = [r for r in gen_tree._RECOVERED_FREE_BODIES[6]
                   if r[0].startswith(('function Proc6_0F19(', 'function Proc6_0F53('))]
        source = ROOT / f'.scratch/{tag}.pas'
        source.parent.mkdir(exist_ok=True)
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' +
                          '\n'.join(r[0] for r in helpers) +
                          '\nimplementation\nvar MapShift22: array[0..3155] of Byte; G4AEE, Anchor: Word;\n' +
                          '\n'.join(r[1] for r in helpers) + '\n{$F-}\n' + body +
                          '\n{$F+}\nprocedure Run;\nvar N: Byte;\n'
                          f'begin N := {call}; Anchor := Ofs(G4AEE); end;\nend.\n')
        probes = byte_match.compile_probe(source, tag, 'Run;', '-$S-')
        self.assertTrue(probes)
        return probes

    def is_ds_address(self, ins):
        return (ins.disp_size and '[' in ins.op_str and
                all(part not in ins.op_str for part in ('bp','es:','cs:','ss:')) and
                not (ins.mnemonic=='lcall' and any(op.type==decompile.capstone.CS_OP_MEM and
                     (op.mem.base or op.mem.index) for op in ins.operands)))

    def assert_anchor_fields(self, native, probes, native_offset, size, fields, native_anchor=0x4AEE, native_segment=1, address_immediates=()):
        checked = 0
        reference = list(decompile.engine().disasm(
            native.segments[native_segment].data[native_offset:native_offset+size], 0))
        ds_fields = {i.disp for i in reference if self.is_ds_address(i)}
        self.assertEqual(set(fields), ds_fields)
        self.assertLessEqual(set(address_immediates), {i.address for i in reference})
        for p in probes:
            built = decompile.Image(p)
            for segment, offset in self.body_matches(native, built, native_segment, native_offset, size, address_immediates):
                functions = list(decompile.discover(built.segments[segment]))
                run = min((f for f in functions if f.offset > offset), key=lambda f: f.offset)
                writes = [i for i in decompile.procedure_body(built.segments[segment], run)
                          if i.mnemonic == 'mov' and len(i.operands) == 2
                          and i.operands[0].type == decompile.capstone.CS_OP_REG
                          and i.reg_name(i.operands[0].reg) == 'ax'
                          and i.operands[1].type == decompile.capstone.CS_OP_IMM]
                self.assertEqual(len(writes), 1)
                anchor = writes[0].operands[1].imm
                original = native.segments[native_segment].data[native_offset:native_offset + size]
                candidate = built.segments[segment].data[offset:offset + size]
                for left, right in zip(decompile.engine().disasm(original, 0),
                                       decompile.engine().disasm(candidate, 0)):
                    if left.disp in fields:
                        self.assertEqual(left.disp - native_anchor, right.disp - anchor)
                        checked += 1
                    if left.address in address_immediates:
                        self.assertEqual(left.operands[-1].imm - native_anchor,
                                         right.operands[-1].imm - anchor)
                        checked += 1
        self.assertGreaterEqual(checked, len(fields) + len(address_immediates))

    def body_matches(self, native, rebuilt, segment, offset, size, address_immediates=()):
        raw = native.segments[segment].data[offset:offset + size]
        body = list(decompile.engine().disasm(raw, 0))
        self.assertEqual(sum(i.size for i in body), size)
        excluded = set()
        for ins in body:
            if ins.address in address_immediates:
                self.assertEqual(ins.mnemonic, 'mov')
                self.assertEqual(ins.op_str.split(',')[0], 'di')
                self.assertEqual(ins.operands[-1].type, decompile.capstone.CS_OP_IMM)
                excluded.update(range(ins.address + ins.imm_offset,
                                      ins.address + ins.imm_offset + ins.imm_size))
            if (ins.mnemonic == 'lcall' and len(ins.operands) == 2
                    and all(op.type == decompile.capstone.CS_OP_IMM for op in ins.operands)):
                excluded.update(range(ins.address + 1, ins.address + 5))
            elif self.is_ds_address(ins):
                excluded.update(range(ins.address + ins.disp_offset,
                                      ins.address + ins.disp_offset + ins.disp_size))
        pattern = b''.join(b'.' if i in excluded else re.escape(bytes([b]))
                           for i, b in enumerate(raw))
        matches = [(s.index, m.start()) for s in rebuilt.segments
                   for m in re.finditer(pattern, s.data, re.DOTALL)]
        return matches


class LibraryMetadataTest(unittest.TestCase):
    def test_regeneration_preserves_reviewed_library_origin(self):
        current = gen_rebrew_functions.load_metadata(ROOT)
        current[("MAIN", 0xA3644)] = current[("MAIN", 0xA3644)] | {"kind": "LIBRARY"}
        with patch.object(gen_rebrew_functions, "load_metadata", return_value=current):
            row = next(r for r in gen_rebrew_functions.rows() if r["va"] == 0xA3644)
        self.assertEqual(row["identity"]["kind"], "LIBRARY")
