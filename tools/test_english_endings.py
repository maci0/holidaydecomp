"""Check complete English ending callers using the actual owning Pascal unit.

SDK operations establish callee identities, not fresh SDK body proofs. These
compile-only checks do not claim final image equality or runtime execution.
"""
from pathlib import Path
import functools
import re
import shutil
import tempfile
import unittest

from capstone.x86 import X86_OP_IMM, X86_OP_MEM
from rebrew.formats.ne_analysis import NeImage, internal_far_calls

ROOT = Path(__file__).resolve().parent.parent
REFERENCE = ROOT / "original/holiday_en.exe"
CAPTURES = (
    "MAP.UpgradeDirectoryPath", "DATEN.ScenarioStateFlags", "DATEN.EndingFinanceColorState", "DATEN.EndingScoreState",
    "MAP.FinanceMenuFormPtr", "DATEN.MusicOptionBytes", "MAP.ContextHintFormSlot.FormPointer",
    "Forms.Application", "MAP.DummyFormPtr", "MAP.MusicDirectoryStorage[$7A]", "MAP.BitmapPathTail[$8E]",
)


@functools.cache
def _fixture():
    from proj_lock import locked
    from rebrew.compiler.delphi16 import compile_ne

    (ROOT / ".scratch").mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=ROOT / ".scratch") as temporary:
        work = Path(temporary)
        with locked(ROOT, quiet=True):
            for path in (ROOT / "src/main").iterdir():
                if path.suffix.upper() in {".PAS", ".INC", ".RES"}:
                    shutil.copyfile(path, work / path.name)
        source = (work / "SCHLUSS.PAS").read_text()
        capture = "\n".join(f" Slots[{i}]:=Ofs({name});" for i, name in enumerate(CAPTURES))
        (work / "ENDPROBE.DPR").write_text("""program EndProbe;
uses Forms, Controls, MPlayer, Graphics, SysUtils, SCHLUSS, DATEN, MAP;
var Window:TSchlussform; Slots:array[0..10]of Word;
 Control:TControl; Form:TForm; Player:TMediaPlayer;
procedure CaptureBindings;
begin
""" + capture + """
end;
{$I-}
procedure ProbeAssign(var F:Text;const S:string);begin Assign(F,S);end;
procedure ProbeReset(var F:Text);begin Reset(F);end;
procedure ProbeClose(var F:Text);begin Close(F);end;
procedure ProbeReadString(var F:Text;var S:string);begin ReadLn(F,S);end;
procedure ProbeCopyString(var A:string;const B:string);begin A:=B;end;
procedure ProbeConcatString(var A:string;const B,C:string);begin A:=B+C;end;
procedure ProbeWindowOperations;
begin
 Control.Show; Control.Enabled:=True; Application.ProcessMessages;
 Form.Show; Player.Open; Player.Play; Control.BringToFront;
end;
procedure RetainSdkOperations;
var F:Text;A,B,C:string;
begin
 ProbeAssign(F,A);ProbeReset(F);ProbeClose(F);ProbeReadString(F,A);
 ProbeCopyString(A,B);ProbeConcatString(A,B,C);
end;
begin
 CaptureBindings;RetainSdkOperations;ProbeWindowOperations;
 Window.LoadEndingText;Window.ShowGameOutcomeMovie;
end.
""")
        result = compile_ne(work / "ENDPROBE.DPR", workdir=work / "compiler",
                            extra_args=["-$S-", "-$D+", "-$L+", "-DEXPANDED", "-DENGLISH", "-GS", "-GD"],
                            map_file=True)
        return NeImage(result.exe_path), result.map_path.read_text(), source


@unittest.skipUnless(
    REFERENCE.is_file() and (ROOT / "src/main/DATAVAL.PAS").is_file() and shutil.which("docker"),
    "local English reference, generated game data and Docker required",
)
class EnglishEndingsTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        import decompile

        cls.engine = staticmethod(decompile.engine)
        cls.image, cls.mapping, cls.source = _fixture()
        cls.native = NeImage(REFERENCE)
        cls.calls = internal_far_calls(cls.image)
        cls.native_calls = internal_far_calls(cls.native)
        cls.symbols = {}
        for seg, offset, name in re.findall(
                r"^\s*([\dA-Fa-f]{4}):([\dA-Fa-f]{4})\s+(\S+)\s*$", cls.mapping, re.M):
            cls.symbols.setdefault(name.casefold(), set()).add((int(seg, 16), int(offset, 16)))
        sections = re.findall(r"Line numbers for Schluss\(SCHLUSS\.PAS\) segment Schluss\s*\n"
                              r"(.*?)(?=\nLine numbers for |\Z)", cls.mapping, re.S | re.I)
        points = [(int(ln), int(s, 16), int(o, 16)) for section in sections
                  for ln, s, o in re.findall(r"(\d+) ([0-9A-F]{4}):([0-9A-F]{4})", section)]
        impl = cls.source.index("\nimplementation")
        for method, needle in (("TSchlussform.LoadEndingText", "\nbegin\n  System.Assign(CaptionFile,"),
                               ("TSchlussform.InitializeEndingWindow", "\nbegin\n"),
                               ("TSchlussform.ShowGameOutcomeMovie", "\nbegin\n  Image1.Show;")):
            start = cls.source.index("procedure " + method + ";", impl)
            begin = cls.source.index(needle, start) + 1
            line = cls.source[:begin].count("\n") + 1
            _, seg, off = min(point for point in points if point[0] >= line)
            cls.symbols[method.casefold()] = {(seg, off)}
        help_src = (ROOT / "src/main/HELP.PAS").read_text()
        help_sections = re.findall(r"Line numbers for Help\(HELP\.PAS\) segment Help\s*\n"
                                   r"(.*?)(?=\nLine numbers for |\Z)", cls.mapping, re.S | re.I)
        help_points = [(int(ln), int(s, 16), int(o, 16)) for section in help_sections
                       for ln, s, o in re.findall(r"(\d+) ([0-9A-F]{4}):([0-9A-F]{4})", section)]
        help_begin = help_src.index("\nbegin\n", help_src.index("procedure THelpform.CollapseControlHeight;")) + 1
        help_line = help_src[:help_begin].count("\n") + 1
        _, hseg, hoff = min(point for point in help_points if point[0] >= help_line)
        cls.symbols["thelpform.collapsecontrolheight"] = {(hseg, hoff)}
        geld_src = (ROOT / "src/main/GELDMENU.PAS").read_text()
        geld_sections = re.findall(r"Line numbers for Geldmenu\(GELDMENU\.PAS\) segment Geldmenu\s*\n"
                                   r"(.*?)(?=\nLine numbers for |\Z)", cls.mapping, re.S | re.I)
        geld_points = [(int(ln), int(s, 16), int(o, 16)) for section in geld_sections
                       for ln, s, o in re.findall(r"(\d+) ([0-9A-F]{4}):([0-9A-F]{4})", section)]
        geld_begin = geld_src.index("\nbegin\n", geld_src.index("function TGeldmenuform.SumRecentFinanceHistory(")) + 1
        geld_line = geld_src[:geld_begin].count("\n") + 1
        _, gseg, goff = min(point for point in geld_points if point[0] >= geld_line)
        cls.symbols["tgeldmenuform.sumrecentfinancehistory"] = {(gseg, goff)}
        cls.scopes = [(int(s, 16), int(o, 16), int(z, 16), name.upper())
                      for s, o, z, name in re.findall(
                          r"^\s*([\dA-Fa-f]{4}):([\dA-Fa-f]{4})\s+([\dA-Fa-f]+)H"
                          r"\s+(\S+)\s+CODE\s*$", cls.mapping, re.M)]

    def unique(self, name):
        values = self.symbols[name.casefold()]
        self.assertEqual(len(values), 1, name)
        return next(iter(values))

    def probe(self, name):
        owner, start = self.unique(name)
        result = []
        for ins in self.engine().disasm(self.image.seg_bytes(owner - 1)[start:start + 256], start):
            if ins.mnemonic in {"ret", "retf"}:
                return result
            if ins.mnemonic == "lcall":
                result.append(self.calls[owner, ins.address])
        self.fail("probe has no complete return: " + name)

    def bindings(self):
        owner, start = self.unique("CaptureBindings")
        values = []
        for ins in self.engine().disasm(self.image.seg_bytes(owner - 1)[start:start + 256], start):
            if ins.mnemonic in {"ret", "retf"}:
                break
            if ins.mnemonic == "mov" and ins.operands[1].type == X86_OP_IMM:
                values.append(ins.operands[1].imm)
        self.assertEqual(len(values), len(CAPTURES))
        return dict(zip(CAPTURES, values, strict=True))

    def sdk(self):
        specs = {"ProbeAssign": [0x625], "ProbeReset": [0x6AC], "ProbeClose": [0x70B],
                 "ProbeReadString": [0xA31, 0x8EF], "ProbeCopyString": [0x15E7],
                 "ProbeConcatString": [0x15CD, 0x164C, 0x15E7]}
        sdk = {}
        for name, entries in specs.items():
            calls = self.probe(name)
            self.assertEqual(len(calls), len(entries), name)
            for entry, target in zip(entries, calls, strict=True):
                if (35, entry) in sdk:
                    self.assertEqual(sdk[35, entry], target)
                sdk[35, entry] = target
        windows = self.probe("ProbeWindowOperations")
        self.assertEqual(len(windows), 7)
        for old, target in zip(((31, 0x226B), (31, 0x1CB8), (32, 0x6D18),
                                (32, 0x56E1), (27, 0x1810), (27, 0x1C10),
                                (31, 0x201C)), windows, strict=True):
            sdk[old] = target
        for old, (seg, entry) in sdk.items():
            owners = [name for owner, at, size, name in self.scopes
                      if owner == seg and at <= entry < at + size]
            self.assertEqual(owners, [{35: "SYSTEM", 31: "CONTROLS", 32: "FORMS", 27: "MPLAYER"}[old[0]]])
        return sdk

    def complete(self, name, native_entry, size, count, begin_needle):
        owner, entry = self.unique(name)
        start = self.source.index("procedure " + name, self.source.index("implementation"))
        begin = self.source.index(begin_needle, start) + 1
        line = self.source[:begin].count("\n") + 1
        sections = re.findall(r"Line numbers for Schluss\(SCHLUSS\.PAS\) segment Schluss\s*\n"
                              r"(.*?)(?=\nLine numbers for |\Z)", self.mapping, re.S | re.I)
        points = {(int(ln), int(s, 16), int(o, 16)) for section in sections
                  for ln, s, o in re.findall(r"(\d+) ([0-9A-F]{4}):([0-9A-F]{4})", section)}
        self.assertIn((line, owner, entry), points)
        old = self.native.seg_bytes(14)[native_entry:native_entry + size]
        new = self.image.seg_bytes(owner - 1)[entry:entry + size]
        ni, ai = list(self.engine().disasm(old, 0)), list(self.engine().disasm(new, 0))
        self.assertEqual(len(ni), count)
        self.assertEqual([(i.address, i.size, i.mnemonic) for i in ni],
                         [(i.address, i.size, i.mnemonic) for i in ai])
        self.assertEqual(sum(i.size for i in ai), size)
        self.assertEqual((ai[-1].mnemonic, ai[-1].op_str), ("retf", "4"))
        return owner, entry, old, new, ni, ai

    def test_complete_english_text_loader_nested_helper_and_prefix(self):
        owner, entry, old, new, ni, ai = self.complete(
            "TSchlussform.LoadEndingText", 0x294, 2233, 874, "\nbegin\n  System.Assign(CaptionFile,")
        self.assertEqual(ai[0].op_str, "0x400, 0")
        capture, sdk, excluded = self.bindings(), self.sdk(), set()
        code, native = self.image.seg_bytes(owner - 1), self.native.seg_bytes(14)
        delta = entry - 0x294

        def word(site, offset, expected, actual):
            self.assertEqual(int.from_bytes(old[site + offset:site + offset + 2], "little"), expected)
            self.assertEqual(int.from_bytes(new[site + offset:site + offset + 2], "little"), actual)
            excluded.update(range(site + offset, site + offset + 2))

        word(16, 1, 0x5404, capture["MAP.UpgradeDirectoryPath"])
        word(1679, 2, 0x7730, capture["MAP.FinanceMenuFormPtr"])
        for ins in ni:
            if ins.mnemonic == "cmp" and ins.op_str.startswith("byte ptr [0x71]"):
                word(ins.address, 2, 0x71, capture["DATEN.EndingFinanceColorState"] + 1)
            if ins.mnemonic == "cmp" and ins.op_str.startswith("byte ptr [0x6f]"):
                word(ins.address, 2, 0x6F, capture["DATEN.ScenarioStateFlags"] + 1)
            if ins.mnemonic == "mov" and ins.op_str == "al, byte ptr [0x6e]":
                word(ins.address, 1, 0x6E, capture["DATEN.ScenarioStateFlags"])
            if ins.mnemonic == "push" and ins.op_str in {"word ptr [0x68]", "word ptr [0x6a]"}:
                address = ins.operands[0].mem.disp
                word(ins.address, 2, address, capture["DATEN.EndingScoreState"] + address - 0x68)
        for site, address in [(26, 0x26A), *((i, 0x292) for i in (1484, 1581, 1661, 1764, 1844, 1940))]:
            word(site, 1, address, address + delta)
        word(397, 3, 0x276, 0x276 + delta)
        prefix_mask = set()
        for index in range(14):
            at = 0x276 + index * 2
            target = int.from_bytes(native[at:at + 2], "little")
            self.assertTrue(0x294 <= target < 0xB4D)
            self.assertEqual(int.from_bytes(code[at + delta:at + delta + 2], "little"), target + delta)
            prefix_mask.update(range(at - 0x26A, at - 0x26A + 2))
        self.assertEqual(bytes(v for i, v in enumerate(native[0x26A:0x294]) if i not in prefix_mask),
                         bytes(v for i, v in enumerate(code[0x26A + delta:entry]) if i not in prefix_mask))
        named = {(2, 0x103C): "ComputeActorNetWorth", (7, 0x2308): "FormatScaledInteger",
                 (16, 0x1345): "TGeldmenuform.SumRecentFinanceHistory", (34, 0x764): "IntToStr"}
        far_count, near_count = 0, 0
        for x, y in zip(ni, ai, strict=True):
            if x.mnemonic == "lcall":
                target = self.native_calls[15, 0x294 + x.address]
                expected = self.unique(named[target]) if target in named else sdk[target]
                self.assertEqual(self.calls[owner, entry + x.address], expected)
                excluded.update(range(x.address + 1, x.address + 5))
                far_count += 1
            if x.mnemonic == "call":
                self.assertEqual(x.bytes, y.bytes)
                self.assertEqual((entry + y.operands[0].imm) & 65535, 0x23A + delta)
                near_count += 1
        self.assertEqual((far_count, near_count), (122, 28))
        nested_old, nested_new = native[0x23A:0x26A], code[0x23A + delta:0x26A + delta]
        nested = list(self.engine().disasm(nested_new, 0))
        self.assertEqual(sum(i.size for i in nested), 48)
        self.assertEqual((nested[-1].mnemonic, nested[-1].op_str), ("ret", "8"))
        self.assertEqual(self.native_calls[15, 0x23A + 31], (35, 0x8EF))
        self.assertEqual(self.calls[owner, 0x23A + delta + 31], sdk[35, 0x8EF])
        self.assertEqual(nested_old[:32] + nested_old[36:], nested_new[:32] + nested_new[36:])
        self.assertEqual(bytes(v for i, v in enumerate(old) if i not in excluded),
                         bytes(v for i, v in enumerate(new) if i not in excluded))

    def test_complete_english_activation_strings_tables_and_virtual_slot(self):
        owner, entry, old, new, ni, ai = self.complete(
            "TSchlussform.ShowGameOutcomeMovie", 0x128D, 1121, 406, "\nbegin\n  Image1.Show;")
        self.assertEqual(ai[0].op_str, "0x100, 0")
        c, sdk, excluded = self.bindings(), self.sdk(), set()
        bindings = {0x5B: c["DATEN.MusicOptionBytes"] + 1, 0x7B6E: c["MAP.ContextHintFormSlot.FormPointer"],
                    0x7CF6: c["Forms.Application"], 0x6848: c["MAP.DummyFormPtr"],
                    0x71: c["DATEN.EndingFinanceColorState"] + 1, 0x6F: c["DATEN.ScenarioStateFlags"] + 1,
                    0x6E: c["DATEN.ScenarioStateFlags"], 0x5098: c["MAP.MusicDirectoryStorage[$7A]"],
                    0x51BC: c["MAP.BitmapPathTail[$8E]"]}
        named = {(5, 0x24A0): "PauseMainAnimationTimer", (3, 0x3DF6): "StopMusicPlayback",
                 (1, 0x3FAB): "THelpform.CollapseControlHeight", (10, 0x77A): "CloseNewsMonitor",
                 (3, 0x39CA): "SaveAndDisableOtherWindows", (15, 0xB73): "TSchlussform.InitializeEndingWindow",
                 (9, 0x31ED): "DeactivateWaveMixer"}
        native, code = self.native.seg_bytes(14), self.image.seg_bytes(owner - 1)
        strings, tables, far_count, virtual_count = set(), set(), 0, 0
        for x, y in zip(ni, ai, strict=True):
            at = x.address
            if x.mnemonic == "lcall":
                if x.operands[0].type == X86_OP_IMM:
                    target = self.native_calls[15, 0x128D + at]
                    expected = self.unique(named[target]) if target in named else sdk[target]
                    self.assertEqual(self.calls[owner, entry + at], expected)
                    excluded.update(range(at + 1, at + 5))
                    far_count += 1
                else:
                    self.assertEqual(x.bytes, y.bytes)
                    self.assertEqual(x.op_str, "es:[di + 0x78]")
                    virtual_count += 1
                continue
            if x.mnemonic == "jmp" and "cs:[bx +" in x.op_str:
                old_at, new_at = x.operands[0].mem.disp, y.operands[0].mem.disp
                self.assertIn(old_at, (0x11BE, 0x1269))
                count = {0x11BE: 7, 0x1269: 6}[old_at]
                for i in range(count):
                    old_target = int.from_bytes(native[old_at + 2*i:old_at + 2*i + 2], "little")
                    new_target = int.from_bytes(code[new_at + 2*i:new_at + 2*i + 2], "little")
                    self.assertTrue(0x128D <= old_target < 0x16EE)
                    self.assertEqual(new_target - entry, old_target - 0x128D)
                excluded.update(range(at + 3, at + 5))
                tables.add(old_at)
                continue
            if x.mnemonic == "mov" and x.op_str.startswith("di, 0x"):
                old_at, new_at = x.operands[1].imm, y.operands[1].imm
                if old_at in bindings:
                    self.assertEqual(new_at, bindings[old_at])
                else:
                    self.assertTrue(0x1161 <= old_at < 0x128D)
                    literal = native[old_at:old_at + native[old_at] + 1]
                    self.assertEqual(code[new_at:new_at + len(literal)], literal)
                    strings.add(old_at)
                excluded.update(range(at + 1, at + 3))
                continue
            if x.mnemonic in {"mov", "les", "cmp"}:
                mem = [op for op in x.operands if op.type == X86_OP_MEM and not op.mem.base and not op.mem.index]
                if mem and mem[0].mem.disp in bindings:
                    other = [op for op in y.operands if op.type == X86_OP_MEM and not op.mem.base and not op.mem.index]
                    self.assertEqual(other[0].mem.disp, bindings[mem[0].mem.disp])
                    self.assertEqual((x.disp_offset, x.disp_size), (y.disp_offset, y.disp_size))
                    excluded.update(range(at + x.disp_offset, at + x.disp_offset + x.disp_size))
        self.assertEqual((far_count, virtual_count, len(strings), tables), (66, 1, 16, {0x11BE, 0x1269}))
        self.assertEqual(bytes(v for i, v in enumerate(old) if i not in excluded),
                         bytes(v for i, v in enumerate(new) if i not in excluded))


if __name__ == "__main__":
    unittest.main()
