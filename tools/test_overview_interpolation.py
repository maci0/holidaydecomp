"""Keep both complete vertical mapper bodies equal outside runtime call operands."""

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
class OverviewInterpolationTest(unittest.TestCase):
    def test_complete_vertical_mappers(self):
        source = (ROOT / "src/main/UEBERMAP.PAS").read_text()
        cases = (("Proc23_1E96", 0x1E96, "ProbeObj"), ("Proc23_1F52", 0x1F52, "0,ProbeObj"))
        bodies = []
        for name, _, _ in cases:
            start = source.index("function " + name + "(", source.index("\nimplementation\n"))
            bodies.append(source[start:source.index("\nend;", start) + 5])
        record_start = source.index("  TOver23 = packed record")
        record = source[record_start:source.index("\n  end;", record_start) + 7]
        work = ROOT / ".scratch/overview-interpolation-test"
        work.mkdir(parents=True, exist_ok=True)
        (work / "BMATCHU.PAS").write_text(
            "unit BMATCHU;\n{$F+}\ninterface\nuses ExtCtrls;\ntype\n"
            "TThing23=Pointer; PRec18C=Pointer; PTab8=Pointer; PGrid8=Pointer;\n"
            + record + "\n" + "\n".join(body.splitlines()[0] for body in bodies)
            + "\nvar ProbeObj:TOver23;\nimplementation\n" + "\n".join(bodies) + "\nend.\n")
        program = work / "PROBE.DPR"
        calls = "\n".join(name + "(" + args + ");" for name, _, args in cases)
        program.write_text("program PROBE; uses BMATCHU; begin\n" + calls + "\nend.\n")
        result = compile_ne(program, workdir=work / "compiler", timeout=COMPILER_TIMEOUT, extra_args=("-$S-",))
        built = decompile.Image(result.exe_path).segments[0]
        functions = [f for f in decompile.discover(built, []) if f.size == 188]
        self.assertEqual(len(functions), 2)
        original = decompile.Image(ORIGINAL)
        for name, offset, _ in cases:
            with self.subTest(name=name):
                native = original.segments[23].data[offset:offset + 188]
                calls = [i for i in decompile.engine().disasm(native, 0) if i.mnemonic == "lcall"]
                self.assertEqual(len(calls), 3)
                excluded = {j for i in calls for j in range(i.address + 1, i.address + 5)}
                matches = []
                for function in functions:
                    actual = built.data[function.offset:function.offset + 188]
                    if all(a == b for i, (a, b) in enumerate(zip(actual, native)) if i not in excluded):
                        matches.append(function)
                self.assertEqual(len(matches), 1)
