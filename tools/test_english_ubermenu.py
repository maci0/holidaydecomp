"""Check complete English menu callbacks and their existing case tables.

Actual owning source is compiled with independent captures and SDK probes.
Unchanged helper bodies and transitive runtime providers are outside this proof.
No executable is run and no final image identity is claimed.
"""
from pathlib import Path
import functools
import re
import shutil
import tempfile
import unittest

from capstone.x86 import X86_OP_IMM, X86_OP_MEM
from rebrew.formats.ne_analysis import internal_far_calls

ROOT = Path(__file__).resolve().parent.parent
REFERENCE = ROOT / "original/holiday_en.exe"


@functools.cache
def _fixture():
    import decompile
    from proj_lock import locked
    from rebrew.compiler.delphi16 import compile_ne

    (ROOT / ".scratch").mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=ROOT / ".scratch") as temporary:
        work = Path(temporary)
        with locked(ROOT, quiet=True):
            for path in (ROOT / "src/main").iterdir():
                if path.suffix.upper() in {".PAS", ".INC", ".RES"} and path.name.upper() != "DATAVAL.PAS":
                    shutil.copyfile(path, work / path.name)
        source = (work / "UBERMENU.PAS").read_text()
        (work / "MENUPROB.DPR").write_text("""program MenuProbe;
uses Forms,Controls,ExtCtrls,Graphics,SysUtils,WinProcs,WinTypes,UBERMENU,MAP,DATEN,UIBASE;
var Window:Tumenuform;Key:Word;Slots:array[0..8]of Word;
 Control:TControl;Form:TForm;LastX,LastY:Byte;NewlyOwnedTileCount:LongInt;
procedure CaptureBindings;
begin
 Slots[0]:=Ofs(MAP.MenuWindowOffset);
 Slots[1]:=Ofs(MAP.MenuMode);
 Slots[2]:=Ofs(MAP.MenuSelectedIndex);
 Slots[3]:=Ofs(MAP.MenuLastEntryIndex);
 Slots[4]:=Ofs(MAP.DisplayWidth);
 Slots[5]:=Ofs(MAP.DisplayHeight);
 Slots[6]:=Ofs(MAP.MenuWindowSelector);
 Slots[7]:=SizeOf(MAP.MenuWindowOffset);
 Slots[8]:=SizeOf(MAP.MenuWindowSelector);
end;
procedure ProbeWindowOperations;
var I:Integer;
begin
 Control.Refresh;I:=Form.Width;I:=Form.Height;Form.Height:=16;
 I:=Form.Left;I:=Form.Top;Form.Left:=0;Form.Top:=0;
end;
begin
 Application.CreateForm(Tumenuform,Window);
 CaptureBindings;ProbeWindowOperations;
 Window.InitializeMenu;
 if TryPlaceOwnedTileLine(1,0,0,0,0,LastX,LastY,NewlyOwnedTileCount) then;
 Window.BildMouseDown(nil,mbLeft,[],0,0);
 Window.BildMouseMove(nil,[],0,0);
 Window.BildMouseUp(nil,mbLeft,[],0,0);
 Window.FormKeyDown(nil,Key,[]);
end.
""")
        result = compile_ne(work / "MENUPROB.DPR", workdir=work / "compiler",
                            extra_args=["-$S-", "-$D+", "-$L+", "-DEXPANDED", "-DENGLISH", "-GS", "-GD"],
                            map_file=True)
        return decompile.Image(result.exe_path), result.map_path.read_text(), source


@unittest.skipUnless(
    REFERENCE.is_file() and shutil.which("docker"),
    "local English reference and Docker required",
)
class EnglishUbermenuTest(unittest.TestCase):
    def test_complete_callbacks_shared_helper_tables_and_operand_bindings(self):
        import decompile
        from test_native_recovery import _far_ordinal_import_sites

        image, mapping, source = _fixture()
        native = decompile.Image(REFERENCE)
        scopes = [(int(s, 16), int(o, 16), int(z, 16), unit.upper())
                  for s, o, z, unit in re.findall(
                      r"^\s*([0-9A-F]{4}):([0-9A-F]{4})\s+([0-9A-F]+)H"
                      r"\s+(\S+)\s+CODE\s*$", mapping, re.M)]
        symbols = {}
        for seg, offset, name in re.findall(
                r"^\s*([0-9A-F]{4}):([0-9A-F]{4})\s+(\S+)\s*$", mapping, re.M):
            point = int(seg, 16), int(offset, 16)
            symbols.setdefault(name, set()).add(point)
            for owner, start, size, unit in scopes:
                if owner == point[0] and start <= point[1] < start + size:
                    symbols.setdefault(unit + "." + name, set()).add(point)

        def unique(name):
            self.assertEqual(len(symbols[name]), 1, name)
            return next(iter(symbols[name]))

        sections = re.findall(r"Line numbers for ubermenu\(UBERMENU\.PAS\) segment ubermenu\s*\n"
                              r"(.*?)(?=\nLine numbers for |\Z)", mapping, re.S | re.I)
        points = {(int(ln), int(seg, 16), int(at, 16)) for section in sections
                  for ln, seg, at in re.findall(r"(\d+) ([0-9A-F]{4}):([0-9A-F]{4})", section)}

        def source_method(name):
            matches = list(re.finditer(r"(?m)^(?:procedure|function) " + re.escape(name) + r"(?!\w)", source))
            self.assertTrue(matches, name)
            begin = source.index("\nbegin", matches[-1].start()) + 1
            line = source[:begin].count("\n") + 1
            entries = {(seg, at) for ln, seg, at in points if ln == line}
            self.assertEqual(len(entries), 1, (name, line))
            owner, entry = next(iter(entries))
            functions = [f for f in decompile.discover(image.segments[owner - 1]) if f.offset == entry]
            self.assertEqual(len(functions), 1, name)
            return owner, entry, functions[0]

        def instructions(name):
            owner, entry = unique(name)
            function = next(f for f in decompile.discover(image.segments[owner - 1]) if f.offset == entry)
            return owner, list(decompile.procedure_body(image.segments[owner - 1], function))

        calls, native_calls = internal_far_calls(image.native), internal_far_calls(native.native)
        owner, capture = instructions("CaptureBindings")
        values = [i.operands[-1].imm for i in capture
                  if i.mnemonic == "mov" and i.operands[-1].type == X86_OP_IMM]
        self.assertEqual(len(values), 9)
        self.assertEqual(values[6], values[0] + 2)
        self.assertEqual(values[7:], [2, 2])
        bindings = dict(zip((0x77E0, 0x77E4, 0x77EA, 0x77F0, 0x5720, 0x5722), values[:6], strict=True))
        owner, operations = instructions("ProbeWindowOperations")
        probe_calls = [calls[owner, i.address] for i in operations if i.mnemonic == "lcall"]
        self.assertEqual(len(probe_calls), 4)
        sdk = dict(zip(((31, 0x22C6), (31, 0x17E1), (31, 0x177B), (31, 0x179D)), probe_calls, strict=True))
        for seg, entry in probe_calls:
            self.assertEqual([unit for owner, start, size, unit in scopes
                              if seg == owner and start <= entry < start + size], ["CONTROLS"])
        providers = {(18, 0x2D9): "UBERMENU.DrawMenuRows", (18, 0xE92): "UBERMENU.Tumenuform.HideMenu",
                     (26, 0xFE3): "UIBASE.TBitmapSlider.HandleMouseDown",
                     (26, 0x13B0): "UIBASE.TBitmapSlider.HandleMouseMove",
                     (26, 0x15F7): "UIBASE.TBitmapSlider.HandleMouseUp", (7, 0x2081): "GFX.MaxInt32",
                     (7, 0x20BB): "GFX.MinInt32", (1, 0x3BD6): "DUMMY.ReadBoundedTerrainBaseKind"}
        uibase_src = (ROOT / "src/main/UIBASE.PAS").read_text()
        uibase_impl = uibase_src.index("\nimplementation")
        uibase_secs = re.findall(r"Line numbers for uibase\(UIBASE\.PAS\) segment uibase\s*\n"
                                 r"(.*?)(?=\nLine numbers for |\Z)", mapping, re.S | re.I)
        uibase_pts = [(int(ln), int(seg, 16), int(at, 16)) for sec in uibase_secs
                      for ln, seg, at in re.findall(r"(\d+) ([0-9A-F]{4}):([0-9A-F]{4})", sec)]
        for method in ("TBitmapSlider.HandleMouseDown", "TBitmapSlider.HandleMouseMove", "TBitmapSlider.HandleMouseUp"):
            m = re.search(r"function " + re.escape(method) + r"\b", uibase_src[uibase_impl:])
            self.assertIsNotNone(m, method)
            begin = uibase_src.index("\nbegin\n", uibase_impl + m.start()) + 1
            line = uibase_src[:begin].count("\n") + 1
            _, seg, entry = min(p for p in uibase_pts if p[0] >= line)
            symbols.setdefault("UIBASE." + method, set()).add((seg, entry))
        for method in ("Tumenuform.HideMenu",):
            seg, entry, _ = source_method(method)
            symbols.setdefault("UBERMENU." + method, set()).add((seg, entry))
        sdk.update({identity: unique(name) for identity, name in providers.items()})
        native_imports, actual_imports = _far_ordinal_import_sites(native), _far_ordinal_import_sites(image)
        cases = (("Tumenuform.BildMouseDown", 0x1C3B, 558), ("Tumenuform.BildMouseMove", 0x1E69, 196),
                 ("Tumenuform.BildMouseUp", 0x1F2D, 275), ("Tumenuform.FormKeyDown", 0x2040, 714),
                 ("GetConstructionBankOffset", 0x2316, 76))
        published_native = dict(decompile.published_methods(native.segments[17], "Tumenuform"))
        menu_owner, _, _ = source_method(cases[0][0])
        published_actual = dict(decompile.published_methods(image.segments[menu_owner - 1], "Tumenuform"))
        self.assertEqual(set(published_native), set(published_actual))
        self.assertEqual(set(published_native), {"BildMouseDown", "BildMouseMove", "BildMouseUp", "FormKeyDown"})
        native_tables, actual_tables = decompile.jump_tables(native), decompile.jump_tables(image)
        tables, table_bytes = {}, 0
        for name, native_start, count in (("GetConstructionBankOffset", 0x2316, 6), ("SelectConnectedConstructionTile", 0x2382, 16)):
            seg, entry, function = source_method(name)
            nr = [r for r in native_tables if r["segment"] == 17 and r["procedure"] == native_start]
            ar = [r for r in actual_tables if r["segment"] == seg - 1 and r["procedure"] == entry]
            self.assertEqual((len(nr), len(ar)), (1, 1))
            nr, ar = nr[0], ar[0]
            self.assertEqual((nr["count"], ar["count"], nr["bound"], ar["bound"]), (count, count, count - 1, count - 1))
            self.assertEqual([x - native_start for x in nr["entries"]], [x - entry for x in ar["entries"]])
            self.assertEqual((nr["table"] - native_start, ar["table"] - entry), (-2 * count, -2 * count))
            valid = {i.address for i in decompile.engine().disasm(
                image.segments[seg - 1].data[entry:entry + function.size], entry)}
            self.assertTrue(all(target in valid for target in ar["entries"]))
            tables[native_start] = nr, ar
            table_bytes += 2 * count
        total = 0
        for name, start, size in cases:
            seg, entry, function = source_method(name)
            self.assertEqual(function.size, size, name)
            if "." in name:
                short = name.split(".")[-1]
                self.assertEqual((published_native[short], published_actual[short]), (start, entry))
            old = native.segments[17].data[start:start + size]
            new = image.segments[seg - 1].data[entry:entry + size]
            ni, ai = list(decompile.engine().disasm(old, 0)), list(decompile.engine().disasm(new, 0))
            self.assertEqual([(i.address, i.size, i.mnemonic) for i in ni],
                             [(i.address, i.size, i.mnemonic) for i in ai], name)
            self.assertEqual(sum(i.size for i in ai), size)
            self.assertTrue(ai[-1].mnemonic.startswith("ret"))
            excluded = set()
            for x, y in zip(ni, ai, strict=True):
                at = x.address
                if x.mnemonic.startswith("j") and x.operands[0].type == X86_OP_IMM:
                    self.assertTrue(0 <= x.operands[0].imm < size)
                if x.mnemonic == "lcall" and len(x.operands) == 2:
                    native_key, actual_key = (17, start + at + 1), (seg - 1, entry + at + 1)
                    if native_key in native_imports:
                        self.assertEqual(native_imports[native_key], actual_imports[actual_key])
                    else:
                        self.assertEqual(calls[seg, entry + at], sdk[native_calls[18, start + at]])
                    excluded.update(range(at + 1, at + 5))
                elif x.mnemonic == "lcall":
                    self.assertEqual(x.bytes, y.bytes, (name, at, "virtual slot"))
                if x.mnemonic == "call":
                    self.assertEqual((start + x.operands[0].imm) & 65535, 0xBFB)
                    near_owner, near_entry, _ = source_method("DrawMenuModeHeader")
                    self.assertEqual((seg, (entry + y.operands[0].imm) & 65535), (near_owner, near_entry))
                    excluded.update(range(at + 1, at + 3))
                for operand in x.operands:
                    if operand.type == X86_OP_MEM and not operand.mem.base and not operand.mem.index and not operand.mem.segment:
                        self.assertIn(operand.mem.disp, bindings)
                        self.assertEqual(y.disp, bindings[operand.mem.disp])
                        self.assertEqual((x.disp_offset, x.disp_size), (y.disp_offset, y.disp_size))
                        excluded.update(range(at + x.disp_offset, at + x.disp_offset + x.disp_size))
                if x.mnemonic == "jmp" and x.operands[0].type == X86_OP_MEM:
                    nr, ar = tables[start]
                    self.assertEqual((x.disp, y.disp), (nr["table"], ar["table"]))
                    excluded.update(range(at + x.disp_offset, at + x.disp_offset + x.disp_size))
            self.assertEqual(bytes(v for at, v in enumerate(old) if at not in excluded),
                             bytes(v for at, v in enumerate(new) if at not in excluded), name)
            total += size
        self.assertEqual((total, table_bytes), (1819, 44))


if __name__ == "__main__":
    unittest.main()
