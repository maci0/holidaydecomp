"""Check the nested preview blitter in its original captured stack slots."""

import shutil
import tomllib
import unittest
from pathlib import Path

import decompile
from rebrew.compiler.delphi16 import compile_ne
from rebrew.formats import ne_loader

ROOT = Path(__file__).resolve().parent.parent
ORIGINAL = ROOT / "original/holiday.exe"
TIMEOUT = tomllib.loads((ROOT / "rebrew-project.toml").read_text())["compiler"]["timeout"]


@unittest.skipUnless(ORIGINAL.is_file() and shutil.which("docker"), "native image and Docker required")
class BaufenPreviewTest(unittest.TestCase):
    def test_nested_clipper_and_storage_views(self):
        source = (ROOT / "src/main/BAUFEN.PAS").read_text()
        types = source[source.index("\ntype\n") + 1:source.index("function Proc3_015F(")]
        start = source.index("procedure Proc3_0E4D;", source.index("\nimplementation\n"))
        end = source.index("\n{ ADDRESS: MAIN 0x000310a9 }", start)
        parent = source[start:end].rstrip()
        self.assertTrue(parent.endswith("begin\nend;"))
        # Only this isolated fixture calls the unfinished parent to retain its helper.
        parent = parent[:-len("begin\nend;")] + "begin\n  Proc3_0B9A(0,0,0,0);\nend;"
        declaration = next(line for line in source.splitlines() if line.startswith("procedure Proc3_0E4D("))
        work = ROOT / ".scratch/baufen-preview-test"
        work.mkdir(parents=True, exist_ok=True)
        (work / "BMATCHU.PAS").write_text(
            "unit BMATCHU;{$F+}\ninterface\nuses Graphics,ExtCtrls;\n" + types + declaration
            + "\nprocedure InspectViews(var A,B,C,D,E,F,G,H,I);\n"
            + "var ProbeObj:TBuildHit3;\nimplementation\nuses MAP,GFX,WinProcs;\n"
            + "procedure InspectViews(var A,B,C,D,E,F,G,H,I);begin end;\n" + parent + "\nend.\n")
        map_source = (ROOT / "src/main/MAP.PAS").read_text()
        names = ("W5FC0", "W5FC2", "Pad5FC4", "W5FCE", "Pad5FD0", "W5FE2", "Pad54F6", "Sel10Board", "Pad6058")
        declarations = [next(line for line in map_source.splitlines() if line.startswith("  " + name + ":")) for name in names]
        (work / "MAP.PAS").write_text("unit MAP;interface\nvar\n" + "\n".join(declarations) + "\nimplementation\nend.\n")
        gfx = (ROOT / "src/main/GFX.PAS").read_text()
        start = gfx.index("function Proc6_0EE7(", gfx.index("\nimplementation\n"))
        clamp = gfx[start:gfx.index("\nend;", start) + 5]
        (work / "GFX.PAS").write_text("unit GFX;{$F+}interface\n" + clamp.splitlines()[0]
                                      + "\nimplementation\n" + clamp + "\nend.\n")
        program = work / "PROBE.DPR"
        program.write_text("program PROBE;uses BMATCHU,MAP;begin\n"
                           "InspectViews(W5FC0,W5FC2,Pad5FC4,W5FCE,Pad5FD0,W5FE2,Pad54F6,Sel10Board,Pad6058);\n"
                           "Proc3_0E4D(ProbeObj);\nend.\n")
        result = compile_ne(program, workdir=work / "compiler", timeout=TIMEOUT, extra_args=("-$S-",))
        image, original = decompile.Image(result.exe_path), decompile.Image(ORIGINAL)
        segment = image.segments[0]
        functions = decompile.discover(segment, [])
        targets = decompile.internal_call_address_targets(image)
        native_targets = decompile.internal_call_address_targets(original)
        sites = [site for (seg, site), target in targets.items() if seg == 0
                 and image.segments[target[0]].data[target[1]:target[1] + 7] == bytes.fromhex("5589e5c9ca2400")]
        self.assertEqual(len(sites), 1)
        caller = next(f for f in functions if f.offset <= sites[0] < f.offset + f.size)
        instructions = list(decompile.engine().disasm(segment.data[caller.offset:sites[0]], caller.offset))
        addresses = [i.operands[1].imm for i in instructions if i.mnemonic == "mov" and i.op_str.startswith("di, 0x")][-9:]
        self.assertEqual(len(addresses), 9)
        self.assertEqual([address - addresses[0] for address in addresses[:6]], [0, 2, 4, 14, 16, 34])
        self.assertLessEqual(32, addresses[5] - addresses[0])
        native = original.segments[3].data[0xB9A:0xE4D]
        calls = [i for i in decompile.engine().disasm(native, 0) if i.mnemonic == "lcall"]
        globals_ = [i for i in decompile.engine().disasm(native, 0) if i.disp in (0x54F6, 0x5FC0)]
        masked = {j for i in calls for j in range(i.address + 1, i.address + 5)}
        masked |= {j for i in globals_ for j in range(i.address + i.disp_offset, i.address + i.disp_offset + i.disp_size)}
        self.assertEqual(len(native), 691)
        self.assertEqual(len(calls), 10)
        self.assertEqual(len(masked), 80)
        matches = []
        for function in functions:
            if function.size != 691:
                continue
            actual = segment.data[function.offset:function.offset + 691]
            if all(a == b for j, (a, b) in enumerate(zip(actual, native)) if j not in masked):
                matches.append(function)
        self.assertEqual(len(matches), 1)
        entry = matches[0].offset
        for instruction in globals_:
            site = entry + instruction.address + instruction.disp_offset
            self.assertEqual(int.from_bytes(segment.data[site:site + 2], "little"),
                             addresses[6 if instruction.disp == 0x54F6 else 0])
        for call in calls[:4]:
            self.assertEqual(native_targets[(3, 0xB9A + call.address)], (6, 0xEE7))
            target = targets[(0, entry + call.address)]
            self.assertEqual(image.segments[target[0]].data[target[1]:target[1] + 50],
                             original.segments[6].data[0xEE7:0xF19])
        for candidate, seg, base in ((image, 0, entry), (original, 3, 0xB9A)):
            ne_offset, header = ne_loader.read_ne_header(candidate.data)
            modules = ne_loader.parse_imports(candidate.data, ne_offset, header)
            wanted = {base + call.address + 1: ("GDI", 34) for call in calls[4:]}
            imports = {}
            for segment_index, address_type, relocation_type, site, module, ordinal in decompile.relocation_records(candidate):
                if segment_index != seg or (address_type, relocation_type) != (3, 1):
                    continue
                seen = set()
                while site != 0xFFFF and site not in seen:
                    seen.add(site)
                    if site in wanted:
                        imports[site] = (modules[module - 1].module, ordinal)
                    site = int.from_bytes(candidate.segments[seg].data[site:site + 2], "little")
            self.assertEqual(imports, wanted)
