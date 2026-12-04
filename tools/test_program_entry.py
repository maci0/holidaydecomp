from pathlib import Path
import unittest

import decompile
import gen_tree

ROOT = Path(__file__).resolve().parent.parent


class ProgramEntryTest(unittest.TestCase):
    @unittest.skipUnless((ROOT / 'original/holiday.exe').is_file(), 'local reference required')
    def test_startup_slots_follow_the_native_createform_calls(self):
        image = decompile.Image(ROOT / 'original/holiday.exe')
        calls = decompile.internal_call_address_targets(image)
        code = image.segments[0].data
        slots = []
        for ins in decompile.engine().disasm(code[0x43:0x243], 0x43):
            if calls.get((0, ins.address)) == (30, 0x6E7B):
                self.assertEqual(code[ins.address - 11], 0xBF)
                slots.append(int.from_bytes(code[ins.address - 10:ins.address - 8], 'little'))
        self.assertEqual([address for _, address, _ in gen_tree.DPR_STARTUP_FORMS], slots)
        self.assertEqual(len(slots), 18)
        source = gen_tree.program_source()
        self.assertEqual(source.count('Application.CreateForm('), len(slots))
        self.assertLess(source.index('Application.CreateForm(THintergrund,'), source.index('STATEIO.LoadAndValidateInstallationPaths;'))
        self.assertLess(source.index('STATEIO.LoadAndValidateInstallationPaths;'), source.index('Application.CreateForm(TAuktionsform,'))
        self.assertIn('GetModuleUsage(ModuleState.Module)<=1', source)
        self.assertIn('absolute MAP.ProgramAndAccountingStorage;', source)
        self.assertIn('{ ADDRESS: MAIN 0x00000043 }\nprogram HOLIDAY;', source)


if __name__ == '__main__':
    unittest.main()
