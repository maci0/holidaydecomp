"""Full native-body checks; addresses and call fixups remain separate evidence."""
from pathlib import Path
import re
import unittest

import decompile
import byte_match
import gen_tree

ROOT = Path(__file__).resolve().parent.parent


@unittest.skipUnless((ROOT / 'original/holiday.exe').is_file() and
                     (ROOT / 'bin/main/HOLIDAY.EXE').is_file(),
                     'local reference and rebuilt images required')
class LaneBodiesTest(unittest.TestCase):
    def test_bitmap_blit_preserves_complete_instruction_body(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        rebuilt = decompile.Image(ROOT / 'bin/main/HOLIDAY.EXE')
        self.assertTrue(self.body_present(native, rebuilt, 10, 2, 114))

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
        self.assertTrue(any(self.body_present(native, decompile.Image(p), 16, 0x123, 41)
                            for p in probes))

    def body_present(self, native, rebuilt, segment, offset, size):
        raw = native.segments[segment].data[offset:offset + size]
        body = list(decompile.engine().disasm(raw, 0))
        self.assertEqual(sum(i.size for i in body), size)
        excluded = set()
        for ins in body:
            if ins.mnemonic == 'lcall':
                excluded.update(range(ins.address + 1, ins.address + 5))
            elif ins.disp_size and '[' in ins.op_str and 'bp' not in ins.op_str and 'es:' not in ins.op_str:
                excluded.update(range(ins.address + ins.disp_offset,
                                      ins.address + ins.disp_offset + ins.disp_size))
        pattern = b''.join(b'.' if i in excluded else re.escape(bytes([b]))
                           for i, b in enumerate(raw))
        matches = [(s.index, m.start()) for s in rebuilt.segments
                   for m in re.finditer(pattern, s.data, re.DOTALL)]
        return bool(matches)
