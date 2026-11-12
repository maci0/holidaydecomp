"""Compare the generated selector's complete body with only its data base rebased."""

import shutil
import subprocess
import sys
import unittest
from pathlib import Path

import decompile

ROOT = Path(__file__).resolve().parent.parent
ORIGINAL = ROOT / "original/holiday.exe"


@unittest.skipUnless(ORIGINAL.is_file() and shutil.which("docker"), "native image and Docker required")
class ObjektSelectorTest(unittest.TestCase):
    def test_complete_selector_preserves_operands_and_control_flow(self):
        source = (ROOT / "src/main/OBJEKT.PAS").read_text()
        start = source.index("function Proc19_00EF(", source.index("\nimplementation\n"))
        body = source[start:source.index("\nend;", start) + 5]
        work = ROOT / ".scratch/objekt-selector-test"
        work.mkdir(parents=True, exist_ok=True)
        (work / "SELECTOR.PAS").write_text(
            "unit SELECTOR;\n{$F+}\ninterface\n"
            "function Proc19_00EF(A0,A1:Word):LongInt;\n"
            "var W3CE4,W3CE6,W3CE8,W3CEA,W3CEC,W3CEE,W3CF0,W3CF2:Word;\n"
            "implementation\n" + body + "\nend.\n")
        program = work / "PROBE.DPR"
        program.write_text("program PROBE; uses SELECTOR; begin Proc19_00EF(1,2); end.\n")
        output = work / "PROBE.EXE"
        output.unlink(missing_ok=True)
        result = subprocess.run(
            [sys.executable, "-m", "rebrew.app.main", "build", "delphi", str(program),
             "--output", str(output), "--dcc-args=-$S-"],
            cwd=ROOT, capture_output=True, text=True, timeout=180)
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        built = decompile.Image(output).segments[0]
        candidates = [f for f in decompile.discover(built, []) if f.size == 209]
        self.assertEqual(len(candidates), 1)
        actual = bytearray(built.data[candidates[0].offset:candidates[0].offset + 209])
        native = decompile.Image(ORIGINAL).segments[19].data[0xEF:0xEF + 209]
        instructions = list(decompile.engine().disasm(native, 0))
        deltas = set()
        sites = []
        for instruction in instructions:
            if 0x3CE4 <= instruction.disp <= 0x3CF2:
                site = instruction.address + instruction.disp_offset
                self.assertEqual(instruction.disp_size, 2)
                deltas.add(instruction.disp - int.from_bytes(actual[site:site + 2], "little"))
                actual[site:site + 2] = native[site:site + 2]
                sites.append(site)
        self.assertEqual(len(sites), 10)
        self.assertEqual(len(deltas), 1, "coordinate pairs must retain one contiguous data base")
        self.assertEqual(bytes(actual), native)
