"""Check both native path-bank layouts against the actual generated owners."""
from pathlib import Path
import functools
import re
import shutil
import tempfile
import unittest

from rebrew.formats.ne_analysis import internal_far_calls

ROOT = Path(__file__).resolve().parent.parent
REFERENCES = [ROOT / "original/holiday.exe", ROOT / "original/holiday_en.exe"]


@functools.cache
def _fixture(target):
    import decompile
    from proj_lock import locked
    from rebrew.compiler.delphi16 import compile_ne
    from rebrew.config import load_config

    with tempfile.TemporaryDirectory(dir=ROOT / ".scratch") as temporary:
        work = Path(temporary)
        with locked(ROOT, quiet=True):
            for source in (ROOT / "src/main").iterdir():
                if source.suffix.upper() in {".PAS", ".INC", ".RES"}:
                    shutil.copyfile(source, work / source.name)
        program = work / "PATHS.DPR"
        program.write_text("""program Paths; {$F+}
uses MAP;
type TDirectoryPath=string[144]; PDirectoryPath=^TDirectoryPath;
var Captured:array[0..19]of Word; PathText:string;
 MapsView,ScenarioView,SoundView:PDirectoryPath;
procedure CaptureBindings;
begin
 Captured[0]:=Ofs(MAP.TileAnchorA); Captured[1]:=SizeOf(MAP.TileAnchorA);
 Captured[2]:=Ofs(MAP.TileAnchorA[$2C]); Captured[3]:=Ofs(MAP.TileAnchorA[$BE]);
 Captured[4]:=Ofs(MAP.TileAnchorA[$150]);
{$IFDEF ENGLISH}
 Captured[5]:=Ofs(MAP.UpgradeDirectoryPath); Captured[6]:=SizeOf(MAP.UpgradeDirectoryPath);
{$ELSE}
 Captured[5]:=$FFFF; Captured[6]:=$FFFF;
{$ENDIF}
 Captured[7]:=Ofs(MAP.PendingGeneratedMapFileName); Captured[8]:=SizeOf(MAP.PendingGeneratedMapFileName);
 Captured[9]:=Ofs(MAP.SpeechDirectoryPaths[0]); Captured[10]:=Ofs(MAP.SpeechDirectoryPaths[1]);
 Captured[11]:=Ofs(MAP.SpeechDirectoryPaths[2]); Captured[12]:=SizeOf(MAP.SpeechDirectoryPaths);
 Captured[13]:=SizeOf(MAP.SpeechDirectoryPaths[0]); Captured[14]:=Ofs(MAP.ShutdownObjects);
 Captured[15]:=SizeOf(TDirectoryPath);
 Captured[16]:=SizeOf(MapsView^);
 Captured[17]:=SizeOf(ScenarioView^);
 Captured[18]:=SizeOf(SoundView^); Captured[19]:=Ofs(PathText);
end;
procedure WritePaths;
begin
 PDirectoryPath(@MAP.TileAnchorA[$2C])^:=PathText;
 PDirectoryPath(@MAP.TileAnchorA[$BE])^:=PathText;
 PDirectoryPath(@MAP.TileAnchorA[$150])^:=PathText;
{$IFDEF ENGLISH}
 MAP.UpgradeDirectoryPath:=PathText;
{$ENDIF}
 MAP.PendingGeneratedMapFileName:=PathText;
 MAP.SpeechDirectoryPaths[0]:=PathText;
 MAP.SpeechDirectoryPaths[1]:=PathText;
 MAP.SpeechDirectoryPaths[2]:=PathText;
end;
begin CaptureBindings; WritePaths; end.
""")
        config = load_config(root=ROOT, target=target)
        assert config.compiler_profile == "delphi-1.0"
        assert ("-DENGLISH" in config.cflags.split()) == (target == "english")
        result = compile_ne(program, workdir=work / "compiler", timeout=config.compile_timeout,
                            extra_args=[*config.cflags.split(), "-GS", "-GD"], map_file=True)
        image, mapping = decompile.Image(result.exe_path), result.map_path.read_text()
    symbols = {}
    for segment, offset, name in re.findall(
            r"^\s*([\dA-Fa-f]{4}):([\dA-Fa-f]{4})\s+(\S+)\s*$", mapping, re.M):
        symbols.setdefault(name, set()).add((int(segment, 16), int(offset, 16)))
    return image, symbols


@unittest.skipUnless(all(path.is_file() for path in REFERENCES) and shutil.which("docker"),
                     "local references and Docker required for isolated native compilation")
class PathOwnerTest(unittest.TestCase):
    def test_actual_owners_keep_both_native_layouts_and_full_string_capacity(self):
        import decompile
        from capstone.x86 import X86_OP_IMM

        layouts = {}
        # Native DS addresses identify the independently evidenced objects;
        # fixture addresses are compared relatively because the root is isolated.
        native = {"main": (0x5090, 0x5272, 0x5304, 0x5395, 0x5426, 0x54B8),
                  "english": (0x5222, 0x5496, 0x5528, 0x55B9, 0x564A, 0x56DC)}
        for target in ("main", "english"):
            with self.subTest(target=target):
                image, symbols = _fixture(target)

                def function(name):
                    self.assertEqual(len(symbols.get(name, ())), 1, name)
                    segment, entry = next(iter(symbols[name]))
                    procedure = next(f for f in decompile.discover(image.segments[segment - 1]) if f.offset == entry)
                    return segment, entry, procedure

                segment, _, capture = function("CaptureBindings")
                captured = [i.operands[-1].imm for i in decompile.procedure_body(image.segments[segment - 1], capture)
                            if i.mnemonic == "mov" and len(i.operands) == 2 and i.operands[-1].type == X86_OP_IMM]
                self.assertEqual(len(captured), 20)
                base, low_size = captured[:2]
                upgrade, upgrade_size, pending, pending_size = captured[5:9]
                speech = captured[9:12]
                speech_size, element_size, following = captured[12:15]
                self.assertEqual((low_size, pending_size, speech_size, element_size), (482, 145, 435, 145))
                self.assertEqual(captured[15:19], [145] * 4)
                self.assertEqual([address - base for address in captured[2:5]], [0x2C, 0xBE, 0x150])
                self.assertEqual([address - base for address in (pending, *speech, following)],
                                 [address - native[target][0] for address in native[target][1:]])
                self.assertEqual((speech[1] - speech[0], speech[2] - speech[1]), (145, 145))
                self.assertEqual(speech[0] - pending, 146)
                self.assertEqual(following - (speech[2] + 145), 1)
                if target == "english":
                    self.assertEqual((upgrade - base, upgrade_size, pending - upgrade), (482, 145, 146))
                    self.assertNotEqual(upgrade, pending)
                else:
                    self.assertEqual((upgrade, upgrade_size, pending - base), (0xFFFF, 0xFFFF, 482))
                segment, entry, writer = function("WritePaths")
                instructions = decompile.procedure_body(image.segments[segment - 1], writer)
                destinations = [*captured[2:5], *([upgrade] if target == "english" else []), pending, *speech]
                pointer_operands = [i.operands[-1].imm for i in instructions
                                    if i.mnemonic == "mov" and i.op_str.startswith("di, 0x")]
                self.assertEqual(pointer_operands, [value for destination in destinations for value in (captured[19], destination)])
                self.assertEqual([i.operands[0].imm for i in instructions
                                  if i.mnemonic == "push" and i.operands[0].type == X86_OP_IMM], [144] * len(destinations))
                calls = [callee for (owner, site), callee in internal_far_calls(image.native).items()
                         if owner == segment and entry <= site < entry + writer.size]
                self.assertEqual(len(calls), len(destinations))
                self.assertEqual(len(set(calls)), 1)
                layouts[target] = following - base
        self.assertEqual(layouts, {"main": 1064, "english": 1210})
        self.assertEqual(layouts["english"] - layouts["main"], 146)
