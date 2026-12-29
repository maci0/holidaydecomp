"""Check complete timer bodies, their field offsets and the actual Enabled callee."""

import shutil
import tomllib
import unittest
from pathlib import Path

import decompile
from rebrew.compiler.delphi16 import compile_ne

ROOT = Path(__file__).resolve().parent.parent
ORIGINAL = ROOT / "original/holiday.exe"
COMPILER_TIMEOUT = tomllib.loads((ROOT / "rebrew-project.toml").read_text())["compiler"]["timeout"]


@unittest.skipUnless(ORIGINAL.is_file() and shutil.which("docker"), "native image and Docker required")
class OverviewTimerTest(unittest.TestCase):
    def test_complete_timer_family(self):
        source = (ROOT / "src/main/UEMAP2.PAS").read_text()
        start = source.index("  TUebersichtsmap2 = class(TForm)")
        form = source[start:source.index("\n  private", start)]
        original = decompile.Image(ORIGINAL)
        cases = (
            ("StartOverviewVerticalScroll", 0x21C7, 51, "(1)"),
            ("StopOverviewVerticalScroll", 0x21FA, 49, ""),
            ("StartOverviewHorizontalScroll", 0x293E, 51, "(1)"),
            ("StopOverviewHorizontalScroll", 0x2971, 49, ""),
        )
        declarations, bodies = [], []
        for name, _, _, _ in cases:
            decl = next(line.strip() for line in source.splitlines()
                        if line.strip().startswith(("procedure " + name + "(", "procedure " + name + ";")))
            declarations.append(decl)
            start = source.index("procedure TUebersichtsmap2." + name, source.index("\nimplementation\n"))
            bodies.append(source[start:source.index("\nend;", start) + 5])
        work = ROOT / ".scratch/overview-timer-test"
        work.mkdir(parents=True, exist_ok=True)
        (work / "BMATCHU.PAS").write_text(
            "unit BMATCHU;\n{$F+}\ninterface\nuses ExtCtrls,Forms;\ntype\n"
            + form + "\n  public\n    " + "\n    ".join(declarations) + "\n  end;\n"
            + "var OverviewMapFormPtr:Pointer;ProbeForm:TUebersichtsmap2;\n"
            + "  ActorUpdateFlags:packed record ActorFrameEnabled:ShortInt;RivalTaskUpdatesEnabled:Byte;end;\n"
            + "implementation\n" + "\n".join(bodies) + "\nend.\n")
        program = work / "PROBE.DPR"
        calls = "\n".join("ProbeForm." + name + args + ";" for name, _, _, args in cases)
        program.write_text("program PROBE; uses BMATCHU; begin\n" + calls + "\nend.\n")
        result = compile_ne(program, workdir=work / "compiler", timeout=COMPILER_TIMEOUT, extra_args=("-$S-",))
        image = decompile.Image(result.exe_path)
        segment = image.segments[0]
        functions = decompile.discover(segment, [])
        for name, offset, size, _ in cases:
            with self.subTest(name=name):
                native = original.segments[23].data[offset:offset + size]
                instructions = list(decompile.engine().disasm(native, 0))
                calls = [i for i in instructions if i.mnemonic == "lcall"]
                self.assertEqual(len(calls), 1)
                excluded = {j for i in calls for j in range(i.address + 1, i.address + 5)}
                sites = [(i.disp, i.address + i.disp_offset) for i in instructions if i.disp in (0x723A, 0x56)]
                for _, site in sites:
                    excluded.update((site, site + 1))
                self.assertEqual(len(excluded), 10)
                matches = []
                for function in functions:
                    if function.size != size:
                        continue
                    actual = segment.data[function.offset:function.offset + size]
                    if all(a == b for i, (a, b) in enumerate(zip(actual, native)) if i not in excluded):
                        matches.append((function, actual))
                self.assertEqual(len(matches), 1)
                function, actual = matches[0]
                deltas = {}
                for address, site in sites:
                    deltas.setdefault(address, set()).add(address - int.from_bytes(actual[site:site + 2], "little"))
                self.assertTrue(all(len(values) == 1 for values in deltas.values()))
                target = decompile.internal_call_address_targets(image)[(0, function.offset + calls[0].address)]
                setter = image.segments[target[0]].data[target[1]:target[1] + 33]
                native_setter = original.segments[27].data[0x123D:0x123D + 33]
                call_bytes = {j for i in decompile.engine().disasm(native_setter, 0)
                              if i.mnemonic == "lcall" for j in range(i.address + 1, i.address + 5)}
                self.assertEqual(len(call_bytes), 4)
                self.assertEqual([(i, b) for i, b in enumerate(setter) if i not in call_bytes],
                                 [(i, b) for i, b in enumerate(native_setter) if i not in call_bytes])
