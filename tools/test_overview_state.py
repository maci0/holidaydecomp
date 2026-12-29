"""Keep the ordered overview state reader and its real runtime provider bound."""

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
class OverviewStateTest(unittest.TestCase):
    def test_complete_reader_and_runtime(self):
        source = (ROOT / "src/main/UEMAP2.PAS").read_text()
        start = source.index("  TUebersichtsmap2 = class(TForm)")
        form = source[start:source.index("    function HitTestOverviewControl(", start)]
        form += "    procedure ReadOverviewWindowState(var Stream: file);\n  end;\n"
        start = source.index("procedure TUebersichtsmap2.ReadOverviewWindowState(", source.index("\nimplementation\n"))
        body = source[start:source.index("\nend;", start) + 5]
        work = ROOT / ".scratch/overview-state-test"
        work.mkdir(parents=True, exist_ok=True)
        unit = ("unit BMATCHU;{$F+}interface\nuses Forms,WinTypes,ExtCtrls,Graphics;\ntype\n"
                "POverviewLayerAtlasBounds=Pointer;POverviewLayoutBounds=Pointer;PHeadingCaptionLines=Pointer;\n" + form
                + "\nvar ProbeFile:file;ProbeObj:TUebersichtsmap2;\nimplementation\n" + body + "\nend.\n")
        (work / "BMATCHU.PAS").write_text(unit)
        program = work / "PROBE.DPR"
        program.write_text("program PROBE;uses BMATCHU;begin ProbeObj.ReadOverviewWindowState(ProbeFile);end.\n")
        result = compile_ne(program, workdir=work / "compiler", timeout=TIMEOUT, extra_args=("-$S-",))
        image, original = decompile.Image(result.exe_path), decompile.Image(ORIGINAL)
        segment = image.segments[0]
        native = original.segments[23].data[0x50DE:0x50DE + 681]
        self.assertEqual(len(native), 681)
        self.assertEqual(original.native.segment_records[23].min_allocation - len(original.segments[23].data), 1)
        function = decompile.Function(23, 0x50DE, end=len(original.segments[23].data))
        mapped = b''.join(bytes(ins.bytes) for ins in decompile.procedure_body(original.segments[23], function))
        self.assertEqual((len(mapped), mapped[:len(native)], mapped[-3:]),
                         (682, native, bytes.fromhex('ca0800')))
        native = mapped
        calls = [i for i in decompile.engine().disasm(native, 0) if i.mnemonic == "lcall"]
        self.assertEqual(len(calls), 27)
        excluded = {j for i in calls for j in range(i.address + 1, i.address + 5)}
        self.assertEqual(len(excluded), 108)
        native_targets = decompile.internal_call_address_targets(original)
        self.assertEqual([native_targets[(23, 0x50DE + i.address)] for i in calls], [(33, 0xCB7)] * 27)
        matches = []
        for function in decompile.discover(segment, []):
            if function.size == 682:
                actual = segment.data[function.offset:function.offset + 682]
                if all(a == b for j, (a, b) in enumerate(zip(actual, native)) if j not in excluded):
                    matches.append(function)
        self.assertEqual(len(matches), 1)
        targets = decompile.internal_call_address_targets(image)
        destinations = {targets[(0, matches[0].offset + i.address)] for i in calls}
        self.assertEqual(len(destinations), 1)
        seg, offset = destinations.pop()
        native_runtime = original.segments[33].data[0xCB7:0xD1F]
        actual_runtime = image.segments[seg].data[offset:offset + len(native_runtime)]
        excluded = set()
        for i in decompile.engine().disasm(native_runtime, 0):
            if i.mnemonic == "call":
                excluded.update(range(i.address + 1, i.address + i.size))
            elif i.disp == 0x4A04:
                excluded.update(range(i.address + i.disp_offset, i.address + i.disp_offset + i.disp_size))
        self.assertEqual(len(excluded), 6)
        self.assertTrue(all(a == b for j, (a, b) in enumerate(zip(actual_runtime, native_runtime)) if j not in excluded))
