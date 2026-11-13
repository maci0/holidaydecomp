"""Check dynamic labels, including the explicit foreign formatter ABI adaptation."""

import shutil
import tomllib
import unittest
from pathlib import Path

import decompile
from rebrew.compiler.delphi16 import compile_ne

ROOT = Path(__file__).resolve().parent.parent
ORIGINAL = ROOT / "original/holiday.exe"
TIMEOUT = tomllib.loads((ROOT / "rebrew-project.toml").read_text())["compiler"]["timeout"]


@unittest.skipUnless(ORIGINAL.is_file() and shutil.which("docker"), "native image and Docker required")
class BaufenDetailsTest(unittest.TestCase):
    def test_complete_labels_with_explicit_formatter_adaptation(self):
        source = (ROOT / "src/main/BAUFEN.PAS").read_text()
        types = source[source.index("\ntype\n") + 1:source.index("function Proc3_015F(")]
        start = source.index("procedure Proc3_16C8;", source.index("\nimplementation\n"))
        body = source[start:source.index("\nend;", start) + 5]
        names = ("Proc3_1502", "Proc3_10A9", "Proc3_0E4D", "Proc3_1374")
        helpers = [next(line for line in source.splitlines() if line.startswith("procedure " + name + "(")) for name in names]
        declaration = next(line for line in source.splitlines() if line.startswith("procedure Proc3_16C8("))
        work = ROOT / ".scratch/baufen-details-test"
        work.mkdir(parents=True, exist_ok=True)
        (work / "BMATCHU.PAS").write_text(
            "unit BMATCHU;{$F+}interface\nuses Graphics,ExtCtrls,Classes,SysUtils;\n" + types
            + "\n" + declaration + "\n" + "\n".join(helpers)
            + "\nprocedure Inspect(var A,B,C,D,E,F);\nvar ProbeObj:TBuildHit3;\nimplementation\nuses MAP,GFX;\n"
            "procedure Inspect(var A,B,C,D,E,F);begin end;\n"
            + "\n".join(h + "begin end;" for h in helpers) + "\n" + body + "\nend.\n")
        maps = (ROOT / "src/main/MAP.PAS").read_text()
        globals_ = [next(line for line in maps.splitlines() if line.startswith("  " + name + ":"))
                    for name in ("Pad6058", "G736A", "G736E", "G7372", "G7362")]
        (work / "MAP.PAS").write_text("unit MAP;interface\nvar\n" + "\n".join(globals_) + "\nimplementation\nend.\n")
        gfx = (ROOT / "src/main/GFX.PAS").read_text()
        self.assertIn("\nfunction Proc6_11A0(Value: LongInt): string;\n", gfx)
        # BAUFEN only takes @GFX.Proc6_11A0, so the probe needs its address, not its string ABI.
        formatter = "procedure Proc6_11A0(A0, A1: Word);"
        (work / "GFX.PAS").write_text("unit GFX;{$F+}interface\n" + formatter + "\nprocedure KeepFormat;\nimplementation\n"
                                      + formatter + "begin end;\n"
                                      "procedure KeepFormat;begin Proc6_11A0($1234,$5678);end;\nend.\n")
        program = work / "PROBE.DPR"
        program.write_text("program PROBE;uses BMATCHU,MAP,GFX;begin\n"
                           "Inspect(MAP.Pad6058,MAP.Pad6058[1],MAP.G736A,MAP.G736E,MAP.G7372,MAP.G7362);\n"
                           "Proc3_16C8(ProbeObj);KeepFormat;end.\n")
        result = compile_ne(program, workdir=work / "compiler", timeout=TIMEOUT, extra_args=("-$S-",))
        image, original = decompile.Image(result.exe_path), decompile.Image(ORIGINAL)
        segment = image.segments[0]
        functions = decompile.discover(segment, [])
        targets = decompile.internal_call_address_targets(image)
        sites = [site for (seg, site), target in targets.items() if seg == 0
                 and image.segments[target[0]].data[target[1]:target[1] + 7] == bytes.fromhex("5589e5c9ca1800")]
        self.assertEqual(len(sites), 1)
        caller = next(f for f in functions if f.offset <= sites[0] < f.offset + f.size)
        ins = list(decompile.engine().disasm(segment.data[caller.offset:sites[0]], caller.offset))
        owners = [i.operands[1].imm for i in ins if i.mnemonic == "mov" and i.op_str.startswith("di, 0x")][-6:]
        self.assertEqual(len(owners), 6)
        self.assertEqual(owners[1] - owners[0], 1)
        candidates = []
        for f in functions:
            code = segment.data[f.offset:f.offset + f.size]
            instructions = list(decompile.engine().disasm(code, 0))
            if (code[:4] == bytes.fromhex("c8040100")
                    and sum(i.mnemonic == "lcall" and i.op_str == "[bp - 4]" for i in instructions) == 3):
                candidates.append((f, instructions))
        self.assertEqual(len(candidates), 1)
        function, actual_ins = candidates[0]
        self.assertEqual(function.size, 597)
        store = next(n for n, i in enumerate(actual_ins) if i.op_str == "word ptr [bp - 4], ax")
        setup = actual_ins[store - 2:store + 2]
        self.assertEqual([i.mnemonic for i in setup], ["mov"] * 4)
        self.assertEqual([i.op_str.split(",")[0] for i in setup], ["ax", "dx", "word ptr [bp - 4]", "word ptr [bp - 2]"])
        self.assertEqual(sum(i.size for i in setup), 12)
        self.assertEqual(setup[0].address, 0x115)
        normalized = bytearray()
        mapping = {}
        temporary_count = 0
        indirect_count = 0
        for i in actual_ins:
            if i in setup:
                continue
            mapping[len(normalized)] = i.address
            encoded = bytearray(i.bytes)
            if i.address == 0:
                encoded[1:3] = (0x100).to_bytes(2, "little")
            elif i.mnemonic == "lea" and i.disp == -0x104:
                encoded[i.disp_offset:i.disp_offset + i.disp_size] = (-0x100).to_bytes(2, "little", signed=True)
                temporary_count += 1
            elif i.mnemonic == "lcall" and i.op_str == "[bp - 4]":
                encoded = bytearray.fromhex("9a00000000")
                indirect_count += 1
            normalized.extend(encoded)
        self.assertEqual((len(normalized), temporary_count, indirect_count), (591, 5, 3))
        native = original.segments[3].data[0x16C8:0x1917]
        instructions = list(decompile.engine().disasm(native, 0))
        calls = [i for i in instructions if i.mnemonic == "lcall"]
        references = [i for i in instructions if i.disp in (0x6058, 0x736A, 0x736E, 0x7372, 0x7362)]
        switch = next(i for i in instructions if i.mnemonic == "jmp" and "cs:" in i.op_str)
        excluded = {j for i in calls for j in range(i.address + 1, i.address + 5)}
        excluded |= {j for i in references + [switch] for j in range(i.address + i.disp_offset, i.address + i.disp_offset + i.disp_size)}
        self.assertEqual(len(calls), 15)
        self.assertEqual(len(excluded), 96)
        self.assertEqual([(j, a, b) for j, (a, b) in enumerate(zip(normalized, native)) if j not in excluded and a != b], [])
        expected = {0x6058: owners[0], 0x736A: owners[2], 0x736E: owners[3], 0x7372: owners[4], 0x7362: owners[5]}
        for i in references:
            site = i.address + i.disp_offset
            self.assertEqual(int.from_bytes(normalized[site:site + 2], "little"), expected[i.disp])
        table_site = switch.address + switch.disp_offset
        table = int.from_bytes(normalized[table_site:table_site + 2], "little")
        for mode in range(12):
            offset = 0xF7 if mode == 7 else 0x26
            self.assertEqual(int.from_bytes(original.segments[3].data[0x16B0 + 2 * mode:0x16B2 + 2 * mode], "little") - 0x16C8, offset)
            self.assertEqual(int.from_bytes(segment.data[table + 2 * mode:table + 2 * mode + 2], "little") - function.offset, offset)
        wrappers = [f for f in functions if segment.data[f.offset:f.offset + 9] == bytes.fromhex("5589e5683412687856")]
        self.assertEqual(len(wrappers), 1)
        wrapper_call = next(i for i in decompile.engine().disasm(segment.data[wrappers[0].offset:wrappers[0].offset + wrappers[0].size], 0)
                            if i.mnemonic == "lcall")
        formatter_target = targets[(0, wrappers[0].offset + wrapper_call.address)]
        selector_site = function.offset + setup[1].address + 1
        selectors = []
        for seg, address_type, relocation_type, site, target, _ in decompile.relocation_records(image):
            if seg != 0 or (address_type, relocation_type) != (2, 0):
                continue
            seen = set()
            while site != 0xFFFF and site not in seen:
                seen.add(site)
                if site == selector_site:
                    selectors.append(target - 1)
                site = int.from_bytes(segment.data[site:site + 2], "little")
        self.assertEqual(selectors, [formatter_target[0]])
        self.assertEqual(setup[0].operands[1].imm, formatter_target[1])
        native_targets = decompile.internal_call_address_targets(original)
        bindings = {}
        for call in calls:
            native_target = native_targets[(3, 0x16C8 + call.address)]
            if native_target == (6, 0x11A0):
                actual_target = formatter_target
            else:
                actual_target = targets[(0, function.offset + mapping[call.address])]
            bindings.setdefault(native_target, actual_target)
            self.assertEqual(bindings[native_target], actual_target)
        self.assertEqual(set(bindings), {(3, 0x1502), (6, 0x11A0), (32, 0x764),
                                         (3, 0x10A9), (3, 0xE4D), (3, 0x1374)})
        adapted = {1, 2}
        for i in instructions:
            if i.mnemonic == "lea" and i.disp == -0x100:
                adapted.update(range(i.address + i.disp_offset, i.address + i.disp_offset + i.disp_size))
            elif i.mnemonic == "lcall" and native_targets[(3, 0x16C8 + i.address)] == (6, 0x11A0):
                adapted.add(i.address)
        self.assertEqual(591 - len(excluded | adapted), 480)
        self.assertEqual(len(bindings), 6)
        self.assertEqual(len(set(bindings.values())), 6)
        allocation = list(decompile.engine().disasm(original.segments[6].data[0x2D80:0x2E48], 0x2D80))
        found = {}
        for n, i in enumerate(allocation):
            if i.mnemonic == "mov" and i.disp in (0x736A, 0x736E, 0x7372, 0x7362) and i.op_str.endswith(", ax"):
                found[i.disp] = allocation[n - 2].operands[0].imm
        self.assertEqual(found, {0x736A: 127 * 256, 0x736E: 127 * 16, 0x7372: 127 * 20, 0x7362: 8 * 256})
