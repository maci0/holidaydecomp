"""Keep the complete vertical mapper body equal outside runtime call operands."""

import shutil
import unittest
from pathlib import Path

import byte_match
import decompile

ROOT = Path(__file__).resolve().parent.parent
ORIGINAL = ROOT / "original/holiday.exe"


@unittest.skipUnless(ORIGINAL.is_file() and shutil.which("docker"), "native image and Docker required")
class OverviewInterpolationTest(unittest.TestCase):
    def test_complete_vertical_mapper(self):
        self._compare("Proc23_1E96", 0x1E96, "Proc23_1E96(ProbeObj);")

    def test_complete_vertical_inverse_mapper(self):
        self._compare("Proc23_1F52", 0x1F52, "Proc23_1F52(0,ProbeObj);")

    def _compare(self, name, offset, call):
        source = (ROOT / "src/main/UEBERMAP.PAS").read_text()
        start = source.index("function " + name + "(", source.index("\nimplementation\n"))
        body = source[start:source.index("\nend;", start) + 5]
        record_start = source.index("  TOver23 = packed record")
        record = source[record_start:source.index("\n  end;", record_start) + 7]
        work = ROOT / ".scratch/overview-interpolation-test"
        work.mkdir(parents=True, exist_ok=True)
        unit = work / "MAPPER.PAS"
        unit.write_text(
            "unit BMATCHU;\n{$F+}\ninterface\nuses ExtCtrls;\ntype\n"
            "TThing23=Pointer; PRec18C=Pointer; PTab8=Pointer; PGrid8=Pointer;\n"
            + record + "\n" + body.splitlines()[0] + "\nvar ProbeObj:TOver23;\n"
            "implementation\n" + body + "\nend.\n")
        images = byte_match.compile_probe(unit, "overview-vertical-test", call, "-$S-")
        self.assertTrue(images, "mapper probe must compile")
        built = decompile.Image(images[0]).segments[0]
        functions = [f for f in decompile.discover(built, []) if f.size == 188]
        self.assertEqual(len(functions), 1)
        actual = built.data[functions[0].offset:functions[0].offset + 188]
        native = decompile.Image(ORIGINAL).segments[23].data[offset:offset + 188]
        calls = [i for i in decompile.engine().disasm(native, 0) if i.mnemonic == "lcall"]
        self.assertEqual(len(calls), 3)
        excluded = {j for i in calls for j in range(i.address + 1, i.address + 5)}
        self.assertEqual(
            [(i, b) for i, b in enumerate(actual) if i not in excluded],
            [(i, b) for i, b in enumerate(native) if i not in excluded])
