"""Check the complete English return-to-start caller in its owning DATEN unit.

Typed roots bind the constructor class and SDK operations independently.
No executable is run; transitive providers and whole-image identity are outside scope.
"""
from pathlib import Path
import functools
import re
import shutil
import tempfile
import unittest

from capstone.x86 import X86_OP_IMM, X86_OP_MEM
from rebrew.formats.ne_analysis import NeImage, internal_far_calls, walk_fixup_chain

ROOT = Path(__file__).resolve().parent.parent
REFERENCE = ROOT / "original/holiday_en.exe"
CAPTURES = ((0x524E, "MAP.MapScenarioSoundPathStorage[$2C]"), (0x6690, "MAP.WindowUiStateStorage[$12]"),
            (0x667A, "MAP.BackgroundFormPtr"), (0x51BC, "MAP.BitmapPathTail[$8E]"),
            (0x5098, "MAP.MusicDirectoryStorage[$7A]"), (0x7CF6, "Forms.Application"),
            (0x68EE, "MAP.StartFormPtr"))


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
        source = (work / "DATEN.PAS").read_text()
        capture = "\n".join(f" Slots[{i}]:=Ofs({name});" for i, (_, name) in enumerate(CAPTURES))
        (work / "RETPROBE.DPR").write_text("""program RetProbe;
uses Forms,Controls,SysUtils,Dialogs,MPlayer,BACKGROU,START,DATEN,MAP;
type TFormClass=class of TForm;
var Slots:array[0..6]of Word;Control:TControl;Player:TMediaPlayer;Form:TForm;
function CaptureStartClass:TFormClass;
begin CaptureStartClass:=START.TStartform;end;
procedure CaptureBindings;
begin
""" + capture + """
end;
procedure ProbeCopyString(var A:string;const B:string);begin A:=B;end;
procedure ProbeConcatString(var A:string;const B,C:string);begin A:=B+C;end;
procedure ProbeHalt;begin Halt(0);end;
procedure ProbeWindowOperations;
begin
 Form.Hide;Control.Refresh;Player.Open;Player.Play;Control.Enabled:=False;
 Form:=TForm.Create(Application);
end;
procedure RetainSdkOperations;
var A,B,C:string;F:TFormClass;
begin
 ProbeCopyString(A,B);ProbeConcatString(A,B,C);
 ProbeWindowOperations;F:=CaptureStartClass;if F=nil then ProbeHalt;
end;
begin CaptureBindings;RetainSdkOperations;ReturnToStartMenu;end.
""")
        result = compile_ne(work / "RETPROBE.DPR", workdir=work / "compiler",
                            extra_args=["-$S-", "-$D+", "-$L+", "-DEXPANDED", "-DENGLISH", "-GS", "-GD"],
                            map_file=True)
        return NeImage(result.exe_path), result.map_path.read_text(), source


@unittest.skipUnless(
    REFERENCE.is_file() and (ROOT / "src/main/DATAVAL.PAS").is_file() and shutil.which("docker"),
    "local English reference, generated game data and Docker required",
)
class EnglishReturnMenuTest(unittest.TestCase):
    def test_complete_return_body_prefix_class_and_operand_bindings(self):
        import decompile

        image, mapping, source = _fixture()
        native = NeImage(REFERENCE)
        symbols = {}
        for seg, offset, name in re.findall(
                r"^\s*([\dA-Fa-f]{4}):([\dA-Fa-f]{4})\s+(\S+)\s*$", mapping, re.M):
            symbols.setdefault(name.casefold(), set()).add((int(seg, 16), int(offset, 16)))
        start_source = (ROOT / "src/main/START.PAS").read_text(encoding="latin1")
        start_section = re.split(r"Line numbers for START\(", mapping, flags=re.I)[1].split("Line numbers for")[0]
        start_points = [(int(line), int(seg, 16), int(off, 16))
                        for line, seg, off in re.findall(r"(\d+) ([0-9A-F]{4}):([0-9A-F]{4})", start_section)]
        start_impl = start_source.index("\nimplementation")
        for method in ("TStartform.InitializeStartWindow", "TStartform.ShowStartWindow"):
            declaration = start_source.index("procedure " + method + ";", start_impl)
            begin = start_source.index("\nbegin\n", declaration) + 1
            line = start_source[:begin].count("\n") + 1
            _, seg, off = min(point for point in start_points if point[0] >= line)
            symbols[method.casefold()] = {(seg, off)}
        scopes = [(int(s, 16), int(o, 16), int(z, 16), unit.upper())
                  for s, o, z, unit in re.findall(
                      r"^\s*([\dA-Fa-f]{4}):([\dA-Fa-f]{4})\s+([\dA-Fa-f]+)H"
                      r"\s+(\S+)\s+CODE\s*$", mapping, re.M)]

        def unique(name):
            self.assertEqual(len(symbols[name.casefold()]), 1, name)
            return next(iter(symbols[name.casefold()]))

        def probe(name):
            owner, entry = unique(name)
            rows = []
            for ins in decompile.engine().disasm(image.seg_bytes(owner - 1)[entry:entry + 256], entry):
                rows.append(ins)
                if ins.mnemonic in {"ret", "retf"}:
                    return owner, rows
            self.fail("probe has no complete return: " + name)

        calls, native_calls = internal_far_calls(image), internal_far_calls(native)
        sdk = {}
        specs = {"ProbeCopyString": [(35, 0x15E7)],
                 "ProbeConcatString": [(35, 0x15CD), (35, 0x164C), (35, 0x15E7)],
                 "ProbeHalt": [(35, 0x93)],
                 "ProbeWindowOperations": [(32, 0x56CE), (31, 0x22C6), (27, 0x1810),
                                            (27, 0x1C10), (31, 0x1CB8), (32, 0x24BA)]}
        for name, identities in specs.items():
            owner, rows = probe(name)
            targets = [calls[owner, i.address] for i in rows if i.mnemonic == "lcall"]
            self.assertEqual(len(targets), len(identities), name)
            for identity, target in zip(identities, targets, strict=True):
                if identity in sdk:
                    self.assertEqual(sdk[identity], target)
                sdk[identity] = target
        for identity, (seg, entry) in sdk.items():
            owners = [unit for owner, at, size, unit in scopes if owner == seg and at <= entry < at + size]
            self.assertEqual(owners, [{35: "SYSTEM", 32: "FORMS", 31: "CONTROLS", 27: "MPLAYER"}[identity[0]]])
        named = {(10, 0x2BAE): "SaveGameToFile", (8, 0x3657): "ReleaseGameSession",
                 (10, 0x2A05): "InitializeSessionOptions", (8, 0x3586): "InitializeGameResources",
                 (12, 0x378F): "TStartform.InitializeStartWindow", (12, 0x2798): "TStartform.ShowStartWindow",
                 (34, 0x8E1): "FileExists", (28, 0x7BF): "MessageDlg"}
        owner, rows = probe("CaptureBindings")
        values = [i.operands[1].imm for i in rows
                  if i.mnemonic == "mov" and i.operands[1].type == X86_OP_IMM]
        self.assertEqual(len(values), len(CAPTURES))
        bindings = dict(zip((old for old, _ in CAPTURES), values, strict=True))
        bindings[0x7CF8], bindings[0x68F0] = bindings[0x7CF6] + 2, bindings[0x68EE] + 2

        def selector(im, owner, site):
            fixups = [fixup for head, fixup in im.fixup_records(owner - 1)
                      if site in walk_fixup_chain(im.seg_bytes(owner - 1), head)]
            self.assertEqual(len(fixups), 1)
            fixup = fixups[0]
            self.assertEqual((fixup.address_type, fixup.relocation_type), (2, 0))
            return fixup.target

        class_owner, rows = probe("CaptureStartClass")
        offsets = [i.operands[1].imm for i in rows if i.mnemonic == "mov"
                   and i.op_str.startswith("ax, ") and i.operands[1].type == X86_OP_IMM]
        selectors = [i for i in rows if i.mnemonic == "mov"
                     and i.op_str.startswith("dx, ") and i.operands[1].type == X86_OP_IMM]
        self.assertEqual((len(offsets), len(selectors)), (1, 1))
        class_offset = offsets[0]
        class_segment = selector(image, class_owner, selectors[0].address + 1)
        self.assertEqual([unit for owner, at, size, unit in scopes
                          if owner == class_segment and at <= class_offset < at + size], ["START"])
        owner, entry = unique("ReturnToStartMenu")
        begin = source.index("procedure ReturnToStartMenu;", source.index("\nimplementation\n"))
        begin = re.compile(r"\nbegin\n\s+MONITOR\.SaveGameToFile").search(source, begin).start() + 1
        line = source[:begin].count("\n") + 1
        sections = re.findall(r"Line numbers for DATEN\(DATEN\.PAS\) segment DATEN\s*\n"
                              r"(.*?)(?=\nLine numbers for |\Z)", mapping, re.S | re.I)
        points = {(int(ln), int(seg, 16), int(at, 16)) for section in sections
                  for ln, seg, at in re.findall(r"(\d+) ([0-9A-F]{4}):([0-9A-F]{4})", section)}
        self.assertIn((line, owner, entry), points)
        native_code, code = native.seg_bytes(2), image.seg_bytes(owner - 1)
        old, new = native_code[0x3582:0x3744], code[entry:entry + 450]
        ni, ai = list(decompile.engine().disasm(old, 0)), list(decompile.engine().disasm(new, 0))
        self.assertEqual(len(ni), 168)
        self.assertEqual([(i.address, i.size, i.mnemonic) for i in ni],
                         [(i.address, i.size, i.mnemonic) for i in ai])
        self.assertEqual(sum(i.size for i in ai), 450)
        self.assertEqual((ai[0].mnemonic, ai[0].op_str), ("enter", "0x202, 0"))
        self.assertEqual((ai[-1].mnemonic, ai[-1].op_str), ("retf", ""))
        self.assertEqual(code[entry - 148:entry], native_code[0x34EE:0x3582])
        excluded, far_count, constant_count, class_parts = set(), 0, 0, [0, 0]
        for x, y in zip(ni, ai, strict=True):
            at = x.address
            if x.mnemonic.startswith("j"):
                self.assertTrue(0 <= x.operands[0].imm < 450)
                self.assertEqual(x.bytes, y.bytes)
            if x.mnemonic == "lcall":
                target = native_calls[3, 0x3582 + at]
                expected = unique(named[target]) if target in named else sdk[target]
                self.assertEqual(calls[owner, entry + at], expected)
                excluded.update(range(at + 1, at + 5))
                far_count += 1
                continue
            if x.mnemonic == "mov" and x.op_str == "ax, 0x22":
                self.assertEqual(y.operands[1].imm, class_offset)
                excluded.update(range(at + 1, at + 3))
                class_parts[0] += 1
                continue
            if x.mnemonic == "mov" and x.op_str.startswith("dx, 0x"):
                self.assertEqual(selector(native, 3, 0x3582 + at + 1), 12)
                self.assertEqual(selector(image, owner, entry + at + 1), class_segment)
                excluded.update(range(at + 1, at + 3))
                class_parts[1] += 1
                continue
            if x.mnemonic == "mov" and x.op_str.startswith("di, 0x"):
                old_at, new_at = x.operands[1].imm, y.operands[1].imm
                if old_at in bindings:
                    self.assertEqual(new_at, bindings[old_at])
                else:
                    self.assertTrue(0x34EE <= old_at < 0x3582)
                    self.assertEqual(new_at - entry, old_at - 0x3582)
                    literal = native_code[old_at:old_at + native_code[old_at] + 1]
                    self.assertEqual(code[new_at:new_at + len(literal)], literal)
                    constant_count += 1
                excluded.update(range(at + 1, at + 3))
                continue
            memory = [op for op in x.operands if op.type == X86_OP_MEM and op.mem.disp in bindings]
            if memory:
                other = [op for op in y.operands if op.type == X86_OP_MEM]
                self.assertEqual(other[0].mem.disp, bindings[memory[0].mem.disp])
                self.assertEqual((x.disp_offset, x.disp_size), (y.disp_offset, y.disp_size))
                excluded.update(range(at + x.disp_offset, at + x.disp_offset + x.disp_size))
        self.assertEqual((far_count, constant_count, class_parts), (27, 6, [1, 1]))
        self.assertEqual(bytes(v for at, v in enumerate(old) if at not in excluded),
                         bytes(v for at, v in enumerate(new) if at not in excluded))


if __name__ == "__main__":
    unittest.main()
