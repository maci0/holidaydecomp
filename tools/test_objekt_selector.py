"""Check complete object helper bodies, keeping all non-binding operands exact."""

import shutil
import tomllib
import unittest
from pathlib import Path

import decompile
from native_test_data import flat_data_references
import gen_data
from rebrew.compiler.delphi16 import compile_ne

ROOT = Path(__file__).resolve().parent.parent
ORIGINAL = ROOT / "original/holiday.exe"
COMPILER_TIMEOUT = tomllib.loads((ROOT / "rebrew-project.toml").read_text())["compiler"]["timeout"]


@unittest.skipUnless(ORIGINAL.is_file() and shutil.which("docker"), "native image and Docker required")
class ObjektSelectorTest(unittest.TestCase):
    def test_complete_object_helpers(self):
        source = flat_data_references((ROOT / "src/main/OBJEKT.PAS").read_text())
        cases = (("function GetNearestMapCorner(", 0xEF, 209), ("procedure ChooseRandomActorTargetOrRemove(", 0x3B3, 228))
        bodies = []
        for prefix, _, _ in cases:
            start = source.index(prefix, source.index("\nimplementation\n"))
            bodies.append(source[start:source.index("\nend;", start) + 5])
        maps = (ROOT / "src/main/MAP.PAS").read_text()
        start = maps.index("  TActorRuntimeStateView = packed record")
        record = maps[start:maps.index("\n  end;", start) + 7]
        slot_views = maps[maps.index("  TObjectSlotView = packed record"):maps.index("  TCoarseMapValues =")]
        work = ROOT / ".scratch/objekt-selector-test"
        work.mkdir(parents=True, exist_ok=True)
        # Isolated probe reads only these byte views, never VMTs.
        native_data = decompile.Image(ORIGINAL).data_segment()
        constants = gen_data._decl("Data3C00", native_data.at(0x3C00, 512))
        (work / "DATAVAL.PAS").write_text("unit DataVal;interface\nconst\n" + constants
                                          + "\nimplementation\nend.\n")
        (work / "BMATCHU.PAS").write_text(
            "unit BMATCHU;\n{$F+}\ninterface\n" + maps[maps.index("\nconst\n") + 1:maps.index("\ntype\n", maps.index("\nconst\n")) + 1] + "type\n" + slot_views + record
            + "\nTActorStates=array[0..0]of TActorRuntimeStateView;PActorStates=^TActorStates;\n"
            + "\n".join(body.splitlines()[0] for body in bodies)
            + "\nfunction IsActorNavigationTileClear(A1,A2,A3:Word):Boolean;\nprocedure RemoveActorSlot(A0:Word);\n"
            + "procedure Inspect(var A,B);\nvar Slots:PObjectSlotViews;\nimplementation\nuses DataVal;\nprocedure Inspect(var A,B);begin end;\n"
            + "function IsActorNavigationTileClear;begin IsActorNavigationTileClear:=True;end;\nprocedure RemoveActorSlot;begin end;\n"
            + "\n".join(bodies) + "\nend.\n")
        program = work / "PROBE.DPR"
        program.write_text('program PROBE; uses BMATCHU,DataVal; begin\n'
            'Inspect(DataVal.Data3C00,Slots);\n'
            'GetNearestMapCorner($00010002);\n'
            'ChooseRandomActorTargetOrRemove(5,0,3);\n'
            'end.\n')
        result = compile_ne(program, workdir=work / "compiler", timeout=COMPILER_TIMEOUT, extra_args=("-$S-",))
        image = decompile.Image(result.exe_path)
        built = image.segments[0]
        functions = decompile.discover(built, [])
        original = decompile.Image(ORIGINAL)
        targets = decompile.internal_call_address_targets(image)
        probes = [site for (seg, site), target in targets.items() if seg == 0
                  and image.segments[target[0]].data[target[1]:target[1] + 7] == bytes.fromhex("5589e5c9ca0800")]
        self.assertEqual(len(probes), 1)
        caller = next(f for f in functions if f.offset <= probes[0] < f.offset + f.size)
        instructions = list(decompile.engine().disasm(built.data[caller.offset:probes[0]], caller.offset))
        owners = [i.operands[1].imm for i in instructions if i.mnemonic == "mov" and i.op_str.startswith("di, 0x")][-2:]
        self.assertEqual(len(owners), 2)
        self.assertEqual(image.segments[-1].data[owners[0]:owners[0] + 512], original.segments[34].data[0x3C00:0x3E00])
        for prefix, offset, size in cases:
            with self.subTest(name=prefix):
                native = original.segments[19].data[offset:offset + size]
                excluded, sites, calls = set(), [], []
                for instruction in decompile.engine().disasm(native, 0):
                    if instruction.mnemonic == "lcall":
                        calls.append(instruction)
                        excluded.update(range(instruction.address + 1, instruction.address + 5))
                    if ((offset == 0xEF and 0x3CE4 <= instruction.disp <= 0x3CF2)
                            or (offset == 0x3B3 and instruction.disp == 0x6FD6)):
                        site = instruction.address + instruction.disp_offset
                        self.assertEqual(instruction.disp_size, 2)
                        sites.append((instruction.disp, site))
                        excluded.update((site, site + 1))
                self.assertEqual((len(sites), len(calls)), (10, 0) if offset == 0xEF else (4, 4))
                matches = []
                for function in functions:
                    if function.size != size:
                        continue
                    actual = built.data[function.offset:function.offset + size]
                    if all(a == b for i, (a, b) in enumerate(zip(actual, native)) if i not in excluded):
                        matches.append((function, actual))
                self.assertEqual(len(matches), 1)
                function, actual = matches[0]
                self.assertEqual(len({address - int.from_bytes(actual[site:site + 2], "little")
                                      for address, site in sites}), 1)
                for address, site in sites:
                    expected = owners[0] + address - 0x3C00 if offset == 0xEF else owners[1]
                    self.assertEqual(int.from_bytes(actual[site:site + 2], "little"), expected)
                if offset == 0x3B3:
                    target = decompile.internal_call_address_targets(image)[(0, function.offset + calls[0].address)]
                    random = image.segments[target[0]].data[target[1]:target[1] + 29]
                    native_random = original.segments[33].data[0x1D8C:0x1DA9]
                    self.assertEqual(random[0], 0xE8)
                    self.assertEqual(random[3:], native_random[3:])
