"""Check the complete English installation validator in its actual owning unit.

SDK probes establish source-operation bindings, not fresh complete SDK proofs.
Nothing is executed and these checks make no whole-image identity claim.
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
    (0x667A, "MAP.BackgroundFormPtr"), (0x4EE2, "MAP.InstallationDirectoryStorage"),
    (0x4F74, "MAP.GameDataDirectory"), (0x5006, "MAP.TextFilesDirectory"),
    (0x524E, "MAP.MapScenarioSoundPathStorage[$2C]"), (0x5404, "MAP.UpgradeDirectoryPath"),
    (0x52E0, "MAP.MapScenarioSoundPathStorage[$BE]"), (0x5372, "MAP.MapScenarioSoundPathStorage[$150]"),
    (0x5098, "MAP.MusicDirectoryStorage[$7A]"), (0x5528, "MAP.SpeechDirectoryPaths[0]"),
    (0x512A, "MAP.BitmapDirectory"), (0x51BC, "MAP.BitmapPathTail[$8E]"),
    (0x62, "DATEN.GameFeatureFlags[2]"), (0x5700, "MAP.GraphicResources.LowQualitySound"), (0x627C, "MAP.SelectedConstructionKindStorage"),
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
                if path.suffix.upper() in {".PAS", ".INC", ".RES"} and path.name.upper() != "DATAVAL.PAS":
                    shutil.copyfile(path, work / path.name)
        source = (work / "STATEIO.PAS").read_text()
        capture = "\n".join(f" Slots[{i}]:=Ofs({name});" for i, (_, name) in enumerate(CAPTURES))
        (work / "SETPROBE.DPR").write_text("""program SetProbe;
uses Forms,SysUtils,Dialogs,ExtCtrls,STATEIO,MAP,DATEN;
var Slots:array[0..14]of Word;Timer:TTimer;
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
function ProbeCompareString(const A,B:string):Boolean;begin ProbeCompareString:=A=B;end;
procedure ProbeHalt;begin Halt(0);end;
procedure ProbeTimer;begin Timer.Enabled:=False;end;
procedure RetainSdkOperations;
var F:Text;A,B,C:string;Match:Boolean;
begin
 ProbeAssign(F,A);ProbeReset(F);ProbeClose(F);ProbeReadString(F,A);
 ProbeCopyString(A,B);ProbeConcatString(A,B,C);Match:=ProbeCompareString(A,B);
 ProbeTimer;if Match then ProbeHalt;
end;
begin CaptureBindings;RetainSdkOperations;LoadAndValidateInstallationPaths;end.
""")
        result = compile_ne(work / "SETPROBE.DPR", workdir=work / "compiler",
                            extra_args=["-$S-", "-$D+", "-$L+", "-DEXPANDED", "-DENGLISH", "-GS", "-GD"],
                            map_file=True)
        return NeImage(result.exe_path), result.map_path.read_text(), source


@unittest.skipUnless(
    REFERENCE.is_file() and shutil.which("docker"),
    "local English reference and Docker required",
)
class EnglishSetupTest(unittest.TestCase):
    def test_complete_validator_body_prefix_and_sdk_bindings(self):
        import decompile

        image, mapping, source = _fixture()
        native = NeImage(REFERENCE)
        symbols = {}
        for seg, offset, name in re.findall(
                r"^\s*([\dA-Fa-f]{4}):([\dA-Fa-f]{4})\s+(\S+)\s*$", mapping, re.M):
            symbols.setdefault(name.casefold(), set()).add((int(seg, 16), int(offset, 16)))

        def unique(name):
            values = symbols[name.casefold()]
            self.assertEqual(len(values), 1, name)
            return next(iter(values))

        scopes = [(int(s, 16), int(o, 16), int(z, 16), name.upper())
                  for s, o, z, name in re.findall(
                      r"^\s*([\dA-Fa-f]{4}):([\dA-Fa-f]{4})\s+([\dA-Fa-f]+)H"
                      r"\s+(\S+)\s+CODE\s*$", mapping, re.M)]
        calls, native_calls = internal_far_calls(image), internal_far_calls(native)

        def probe(name):
            owner, start = unique(name)
            result = []
            for ins in decompile.engine().disasm(image.seg_bytes(owner - 1)[start:start + 256], start):
                if ins.mnemonic in {"ret", "retf"}:
                    return result
                if ins.mnemonic == "lcall":
                    result.append(calls[owner, ins.address])
            self.fail("probe has no complete return: " + name)

        specs = {"ProbeAssign": [0x625], "ProbeReset": [0x6AC], "ProbeClose": [0x70B],
                 "ProbeReadString": [0xA31, 0x8EF], "ProbeCopyString": [0x15E7],
                 "ProbeConcatString": [0x15CD, 0x164C, 0x15E7],
                 "ProbeCompareString": [0x16BE], "ProbeHalt": [0x93]}
        sdk = {}
        for name, entries in specs.items():
            targets = probe(name)
            self.assertEqual(len(targets), len(entries), name)
            for entry, target in zip(entries, targets, strict=True):
                if (35, entry) in sdk:
                    self.assertEqual(sdk[35, entry], target)
                sdk[35, entry] = target
        timer = probe("ProbeTimer")
        self.assertEqual(len(timer), 1)
        sdk[29, 0x123D] = timer[0]
        sdk[34, 0x8E1] = unique("FileExists")
        sdk[28, 0x7BF] = unique("MessageDlg")
        for old, (seg, entry) in sdk.items():
            owners = [name for owner, at, size, name in scopes
                      if owner == seg and at <= entry < at + size]
            self.assertEqual(owners, [{35: "SYSTEM", 29: "EXTCTRLS", 34: "SYSUTILS",
                                       28: "DIALOGS"}[old[0]]])
        owner, entry = unique("CaptureBindings")
        captured = []
        for ins in decompile.engine().disasm(image.seg_bytes(owner - 1)[entry:entry + 256], entry):
            if ins.mnemonic in {"ret", "retf"}:
                break
            if ins.mnemonic == "mov" and ins.operands[1].type == X86_OP_IMM:
                captured.append(ins.operands[1].imm)
        self.assertEqual(len(captured), len(CAPTURES))
        bindings = dict(zip((old for old, _ in CAPTURES), captured, strict=True))
        bindings[0x55B9] = bindings[0x5528] + 145
        bindings[0x564A] = bindings[0x5528] + 290
        owner, entry = unique("LoadAndValidateInstallationPaths")
        begin = source.index("procedure LoadAndValidateInstallationPaths;", source.index("implementation"))
        begin = source.index("\nbegin\n  if not FileExists", begin) + 1
        line = source[:begin].count("\n") + 1
        sections = re.findall(r"Line numbers for STATEIO\(STATEIO\.PAS\) segment STATEIO\s*\n"
                              r"(.*?)(?=\nLine numbers for |\Z)", mapping, re.S | re.I)
        points = {(int(ln), int(seg, 16), int(at, 16)) for section in sections
                  for ln, seg, at in re.findall(r"(\d+) ([0-9A-F]{4}):([0-9A-F]{4})", section)}
        self.assertIn((line, owner, entry), points)
        native_code, code = native.seg_bytes(0), image.seg_bytes(owner - 1)
        old, new = native_code[0x196D:0x22AF], code[entry:entry + 2370]
        ni, ai = list(decompile.engine().disasm(old, 0)), list(decompile.engine().disasm(new, 0))
        self.assertEqual(len(ni), 959)
        self.assertEqual([(i.address, i.size, i.mnemonic) for i in ni],
                         [(i.address, i.size, i.mnemonic) for i in ai])
        self.assertEqual(sum(i.size for i in ai), 2370)
        self.assertEqual((ai[0].mnemonic, ai[0].op_str), ("enter", "0x1902, 0"))
        self.assertEqual((ai[-1].mnemonic, ai[-1].op_str), ("retf", ""))
        # This entire local prefix is literal, including unused localized messages.
        self.assertEqual(code[entry - 947:entry], native_code[0x15BA:0x196D])
        excluded, constants, far_count, file_checks = set(), [], 0, 0
        for x, y in zip(ni, ai, strict=True):
            at = x.address
            if x.mnemonic.startswith("j") and x.operands[0].type == X86_OP_IMM:
                self.assertTrue(0 <= x.operands[0].imm < 2370)
                self.assertEqual(x.bytes, y.bytes)
            if x.mnemonic == "lcall":
                target = native_calls[1, 0x196D + at]
                self.assertEqual(calls[owner, entry + at], sdk[target])
                excluded.update(range(at + 1, at + 5))
                far_count += 1
                file_checks += target == (34, 0x8E1)
                continue
            if x.mnemonic == "mov" and x.op_str.startswith("di, 0x"):
                old_at, new_at = x.operands[1].imm, y.operands[1].imm
                if old_at in bindings:
                    self.assertEqual(new_at, bindings[old_at])
                else:
                    self.assertTrue(0x15BA <= old_at < 0x196D)
                    self.assertEqual(new_at - entry, old_at - 0x196D)
                    literal = native_code[old_at:old_at + native_code[old_at] + 1]
                    self.assertEqual(code[new_at:new_at + len(literal)], literal)
                    constants.append(literal[1:])
                excluded.update(range(at + 1, at + 3))
                continue
            memory = [op for op in x.operands if op.type == X86_OP_MEM and not op.mem.base and not op.mem.index]
            if memory and memory[0].mem.disp in bindings:
                other = [op for op in y.operands if op.type == X86_OP_MEM and not op.mem.base and not op.mem.index]
                self.assertEqual(other[0].mem.disp, bindings[memory[0].mem.disp])
                self.assertEqual((x.disp_offset, x.disp_size), (y.disp_offset, y.disp_size))
                excluded.update(range(at + x.disp_offset, at + x.disp_offset + x.disp_size))
        self.assertEqual((far_count, file_checks, len(constants)), (166, 29, 66))
        self.assertEqual(constants[0], b"setup.dat")
        self.assertEqual(bytes(v for i, v in enumerate(old) if i not in excluded),
                         bytes(v for i, v in enumerate(new) if i not in excluded))


if __name__ == "__main__":
    unittest.main()
