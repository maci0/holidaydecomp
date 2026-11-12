"""Keep complete vertical scroll bodies equal outside runtime call operands."""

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
    def test_complete_vertical_scroll_bodies(self):
        source = (ROOT / "src/main/UEBERMAP.PAS").read_text()
        cases = (("Proc23_1E96", 0x1E96, 188), ("Proc23_1F52", 0x1F52, 188),
                 ("TUebersichtsmap2.NSScrollbildMouseMove", 0x2421, 128))
        bodies = []
        for name, _, _ in cases:
            prefix = "procedure " if "." in name else "function "
            start = source.index(prefix + name + "(", source.index("\nimplementation\n"))
            bodies.append(source[start:source.index("\nend;", start) + 5])
        records = []
        for name in ("TOverState23", "TOver23"):
            start = source.index("  " + name + " = packed record")
            records.append(source[start:source.index("\n  end;", start) + 7])
        start = source.index("  TUebersichtsmap2 = class(TForm)")
        form = source[start:source.index("\n  private", start)]
        declaration = bodies[-1].splitlines()[0].replace("TUebersichtsmap2.", "")
        work = ROOT / ".scratch/overview-interpolation-test"
        work.mkdir(parents=True, exist_ok=True)
        (work / "BMATCHU.PAS").write_text(
            "unit BMATCHU;\n{$F+}\ninterface\nuses ExtCtrls,Controls,Forms,Classes;\ntype\n"
            "TThing23=Pointer; PRec18C=Pointer; PTab8=Pointer; PGrid8=Pointer;\n"
            + "\n".join(records) + "\nPOver23=^TOver23;\n" + form
            + "\n  private State:TOverState23;\n  public " + declaration + "\n  end;\n"
            + "\n".join(body.splitlines()[0] for body in bodies[:2])
            + "\nprocedure Proc23_20F2(A0:Integer;var Obj:TOver23);\n"
            + "var ProbeObj:TOver23;ProbeForm:TUebersichtsmap2;\nimplementation\n"
            + "procedure Proc23_20F2;begin end;\n" + "\n".join(bodies) + "\nend.\n")
        program = work / "PROBE.DPR"
        program.write_text("program PROBE; uses BMATCHU; begin\nProc23_1E96(ProbeObj);\n"
                           "Proc23_1F52(0,ProbeObj);\nProbeForm.NSScrollbildMouseMove(nil,[],0,0);\nend.\n")
        result = compile_ne(program, workdir=work / "compiler", timeout=COMPILER_TIMEOUT, extra_args=("-$S-",))
        built = decompile.Image(result.exe_path).segments[0]
        functions = decompile.discover(built, [])
        original = decompile.Image(ORIGINAL)
        for name, offset, size in cases:
            with self.subTest(name=name):
                native = original.segments[23].data[offset:offset + size]
                calls = [i for i in decompile.engine().disasm(native, 0) if i.mnemonic == "lcall"]
                self.assertEqual(len(calls), 2 if offset == 0x2421 else 3)
                excluded = {j for i in calls for j in range(i.address + 1, i.address + 5)}
                matches = []
                for function in functions:
                    if function.size != size:
                        continue
                    actual = built.data[function.offset:function.offset + size]
                    if all(a == b for i, (a, b) in enumerate(zip(actual, native)) if i not in excluded):
                        matches.append(function)
                self.assertEqual(len(matches), 1)
