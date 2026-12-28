"""Check the complete English background timer and its scenario helpers."""
from pathlib import Path
import functools
import re
import shutil
import tempfile
import unittest

from rebrew.formats.ne_analysis import internal_far_calls

ROOT = next(path for path in Path(__file__).resolve().parents
            if (path / "rebrew-project.toml").is_file())
REFERENCE = ROOT / "original/holiday_en.exe"
# Constants below are bounded reference expectations, not a second inventory.
DATA_BINDINGS = {91: ('DATEN.MusicOptionBytes', 1),
 101: ('DATEN.GameOptionSaveBytes', 17),
 102: ('DATEN.GameOptionSaveBytes', 18),
 110: ('DATEN.ScenarioIndex', 0),
 116: ('DATEN.EndingFinanceColorState', 4),
 140: ('DATEN.EconomyDifficulty', 0),
 2562: ('DATEN.TileOwnerDisplayNames', 256),
 4898: ('DATEN.SelectedMapFileName', 0),
 4912: ('DATEN.StartMenuEconomyLevelSnapshot', 0),
 4914: ('DATEN.StartMenuEconomyLevelSnapshot', 2),
 4924: ('DATEN.PlayerRatingPenaltyFlag', 0),
 5240: ('DATEN.ActorCountBytes', 0),
 5241: ('DATEN.ActorCountBytes', 1),
 20340: ('MAP.GameDataPathHead', 0),
 20632: ('MAP.MusicDirectoryStorage', 122),
 20778: ('MAP.BitmapPathHead', 0),
 20924: ('MAP.BitmapPathTail', 142),
 21070: ('MAP.MapScenarioSoundPathStorage', 44),
 21216: ('MAP.MapScenarioSoundPathStorage', 190),
 21508: ('MAP.UpgradeDirectoryPath', 0),
 21654: ('MAP.PendingGeneratedMapFileName', 0),
 22236: ('MAP.SharedButtonBitmaps', 0),
 22238: ('MAP.SharedButtonBitmaps', 2),
 22240: ('MAP.SharedButtonBitmaps', 4),
 22242: ('MAP.SharedButtonBitmaps', 6),
 22244: ('MAP.SharedButtonBitmaps', 8),
 22246: ('MAP.SharedButtonBitmaps', 10),
 22248: ('MAP.SharedButtonBitmaps', 12),
 22250: ('MAP.SharedButtonBitmaps', 14),
 22252: ('MAP.SharedButtonBitmaps', 16),
 22254: ('MAP.SharedButtonBitmaps', 18),
 22256: ('MAP.SharedButtonBitmaps', 20),
 22258: ('MAP.SharedButtonBitmaps', 22),
 22260: ('MAP.SharedButtonBitmaps', 24),
 22262: ('MAP.SharedButtonBitmaps', 26),
 22264: ('MAP.SharedButtonBitmaps', 28),
 22266: ('MAP.SharedButtonBitmaps', 30),
 22268: ('MAP.SharedButtonBitmaps', 32),
 22270: ('MAP.SharedButtonBitmaps', 34),
 22304: ('MAP.DisplayWidth', 0),
 22306: ('MAP.DisplayHeight', 0),
 25970: ('MAP.PlayerSetupSnapshotStorage', 0),
 25978: ('MAP.PlayerSetupSnapshotStorage', 8),
 26354: ('MAP.FinanceParametersStorage', 12),
 26356: ('MAP.FinanceParametersStorage', 14),
 26358: ('MAP.FinanceParametersStorage', 16),
 26360: ('MAP.FinanceParametersStorage', 18),
 26362: ('MAP.FinanceParametersStorage', 20),
 26364: ('MAP.FinanceParametersStorage', 22),
 26426: ('MAP.BuildMenuFormPtr', 0),
 26454: ('MAP.MainScreenFormPtr', 0),
 26696: ('MAP.DummyFormPtr', 0),
 26862: ('MAP.StartFormPtr', 0),
 26864: ('MAP.StartFormPtr', 2),
 30512: ('MAP.FinanceMenuFormPtr', 0),
 30544: ('MAP.ActorStatusPtr', 0),
 30556: ('MAP.ActorLedgerAndWaveStorage', 0),
 30558: ('MAP.ActorLedgerAndWaveStorage', 2),
 30998: ('MAP.AIQueueAndChoiceStorage', 8),
 31322: ('MAP.MapWorkspacePointers', 60),
 31324: ('MAP.MapWorkspacePointers', 62),
 31990: ('Forms.Application', 0),
 31992: ('Forms.Application', 2)}
GAME_PROVIDERS = {(3, 14148): 'DATEN.RestoreMainMapScrollbarBackgrounds',
 (3, 14458): 'DATEN.ApplyAudioAndRefreshWindows',
 (4, 351): 'BAUMENU.TBaumenue.ResetBuildMode14Scroll',
 (4, 9934): 'BAUMENU.TBaumenue.RemoveBuildMenuChoice',
 (5, 9473): 'SCHIRM.THauptschirm.InitializeMainWindowControls',
 (5, 10299): 'SCHIRM.THauptschirm.ActivateMainWindowAfterStartup',
 (6, 1780): 'TIMEEVNT.LoadTimedEventsFromFile',
 (6, 14819): 'WASNUN.TWasNunForm.ShowProgressMessage',
 (6, 14857): 'WASNUN.TWasNunForm.UpdateProgressPercent',
 (6, 15164): 'WASNUN.TWasNunForm.ShowProgressWindow',
 (6, 15274): 'WASNUN.TWasNunForm.HideProgressWindow',
 (7, 15489): 'GFX.InitializeFontResources',
 (7, 15590): 'GFX.ReleaseFontResources',
 (8, 13702): 'GAMELOAD.InitializeGameResources',
 (8, 13809): 'GAMELOAD.GenerateMapWithBusyCursor',
 (8, 13845): 'GAMELOAD.LoadGameResources',
 (9, 12781): 'WAVEFX.DeactivateWaveMixer',
 (9, 12836): 'WAVEFX.ActivateWaveMixer',
 (10, 10777): 'MONITOR.LoadSavedGame',
 (10, 11634): 'MONITOR.SaveTerrainMapToFile',
 (12, 10136): 'START.TStartform.ShowStartWindow',
 (12, 14223): 'START.TStartform.InitializeStartWindow',
 (12, 19689): 'START.TStartform.ReleaseStartWindowBitmaps',
 (16, 9811): 'GELDMENU.TGeldmenuform.ClearFinanceAccountValues',
 (17, 1126): 'WORLDOBJ.SetActorLoanBalance',
 (23, 2): 'BAUEN.SetScenario10BuildingChoiceCount',
 (23, 17): 'BAUEN.InitializeActorBuildSeeds'}
LITERAL_EXPECTATIONS = {1677: (796, '09636c6f73652e626d70'),
 1716: (806, '0c636c6f73657072652e626d70'),
 1755: (819, '0964617442312e626d70'),
 1794: (829, '0b646174423170722e626d70'),
 1833: (841, '0c6461744c697374652e626d70'),
 1872: (854, '0a646174446f772e626d70'),
 1911: (865, '0c646174446f7750722e626d70'),
 1950: (878, '0964617455702e626d70'),
 1989: (888, '0b646174557050722e626d70'),
 2736: (900, '0b73756e666c6f772e617669'),
 3113: (912, '0b686f6c696461792e6d6964'),
 3321: (924, '0c74697438307836302e424d50'),
 3386: (937, '0c74697436347834382e424d50'),
 3451: (950, '0c74697431307837362e424d50'),
 3515: (963, '0c74697431317838372e424d50'),
 3579: (976, '0c74697431327831302e424d50'),
 3750: (989, '0c62636b38307836302e424d50'),
 3815: (1002, '0c62636b36347834382e424d50'),
 3880: (1015, '0c62636b31307837362e424d50'),
 3944: (1028, '0c62636b31317838372e424d50'),
 4008: (1041, '0c62636b31327831302e424d50'),
 4504: (1054, '09746974656c2e617669'),
 4936: (989, '0c62636b38307836302e424d50'),
 5001: (1002, '0c62636b36347834382e424d50'),
 5066: (1015, '0c62636b31307837362e424d50'),
 5130: (1028, '0c62636b31317838372e424d50'),
 5194: (1041, '0c62636b31327831302e424d50'),
 5861: (1064, '0847656c642e686973'),
 5895: (1073, '0c55726c61756265722e686973'),
 5929: (1086, '0a4b6f656e69672e686973'),
 5963: (1097, '094c757875732e686973'),
 5997: (1107, '0a5375726665722e686973'),
 6031: (1118, '084f656b6f2e686973'),
 6065: (1127, '0c57656c7477756e642e686973'),
 6099: (1140, '0a43616d7065722e686973'),
 6133: (1151, '0a42426f6e6c792e686973'),
 6166: (1162, '0c505257756e6465722e686973'),
 6199: (1175, '0b487572727975702e686973'),
 6232: (1187, '0c4368616c6c656e672e686973'),
 6558: (1226, '0b65726569676e312e646174'),
 6600: (1238, '0b65726569676e322e646174'),
 6639: (1250, '0b65726569676e332e646174'),
 6678: (1262, '0b65726569676e342e646174'),
 6720: (1274, '0b65726569676e352e646174'),
 6759: (1286, '0b65726569676e362e646174'),
 6801: (1298, '0b65726569676e372e646174'),
 6843: (1310, '0b65726569676e382e646174'),
 6882: (1322, '0b65726569676e392e646174'),
 6926: (1334, '0c65726569676e31302e646174'),
 6967: (1347, '0c65726569676e31312e646174'),
 7019: (1360, '0c65726569676e31322e646174')}
TABLE_EXPECTATIONS = {1200: [5845, 5879, 5913, 5947, 5981, 6015, 6247, 6049, 6083, 6117, 6150, 6183, 6216],
 1373: [6537, 6579, 6618, 6657, 6699, 6738, 7037, 6780, 6822, 6861, 6905, 6946, 6998],
 1399: [7171, 7171, 7171, 7171, 7171, 7171, 7171, 7171, 7176, 7176, 7171, 7176, 7171]}


@functools.cache
def _fixture():
    import decompile
    from proj_lock import locked
    from rebrew.compiler.delphi16 import compile_ne
    from rebrew.config import load_config

    names = sorted({source for source, _ in DATA_BINDINGS.values()})
    captures = "\n".join(f" Captured[{index}]:=Ofs({source});"
                         for index, source in enumerate(names))
    (ROOT / ".scratch").mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=ROOT / ".scratch") as temporary:
        work = Path(temporary)
        with locked(ROOT, quiet=True):
            for source in (ROOT / "src/main").iterdir():
                if source.suffix.upper() in {".PAS", ".INC", ".RES"}:
                    shutil.copyfile(source, work / source.name)
        background = (work / "BACKGROU.PAS").read_text(encoding="latin1")
        assert "procedure RemoveEventVenueBuildingChoices;" in background
        assert "procedure RemoveScenarioBuildingChoices;" in background
        program = work / "BGTIMER.DPR"
        program.write_text("""program BgTimer; {$F+}
uses BACKGROU,MAP,DATEN,BAUMENU,BAUEN,START,UIBASE,Forms,Controls,ExtCtrls,Graphics,MPlayer;
type TByteCopyBlock=packed record Bytes:array[0..7]of Byte;end;
var Captured:array[0..""" + str(len(names) - 1) + """]of Word;
 TailCaptured:array[0..6]of Word;
 { Compile-only layout anchor. The aliases are used by Ofs/SizeOf only;
   no instance allocation, field read or runtime execution is claimed here. }
 LayoutAnchor:Byte;
 Input:UIBASE.TTextInput absolute LayoutAnchor;
 Slider:START.TStartEconomyLevelSlider absolute LayoutAnchor;
 Background:THintergrund; FormRef:TForm; Control:TControl; Timer:TTimer;
 Media:TMediaPlayer; Picture:TPicture; Bitmap:TBitmap; S,Other:string;
 LongValue,RightLong:LongInt; A,B:TByteCopyBlock;
procedure CaptureBindings;
begin
""" + captures + """
end;
procedure CaptureStartTail;
begin
 TailCaptured[0]:=Ofs(LayoutAnchor);
 TailCaptured[1]:=Ofs(START.TStartform(nil).PlayerNameInput);
 TailCaptured[2]:=Ofs(Input.Text);
 TailCaptured[3]:=Ofs(START.TStartform(nil).EconomyLevelSlider.Value);
 TailCaptured[4]:=SizeOf(UIBASE.TOptionWords);
 TailCaptured[5]:=SizeOf(Slider.Value);
 TailCaptured[6]:=SizeOf(START.TStartEconomyLevelSlider);
end;
procedure ProbeString;
begin Other:=S+'x'; end;
procedure ProbeTimer;
begin Timer.Enabled:=False; Timer.Interval:=0; end;
procedure ProbeControl;
begin
 Control.Enabled:=True; Control.Hide; Control.Show; Control.BringToFront;
 Control.Left:=0; Control.Top:=0; Control.Width:=0; Control.Height:=0;
end;
procedure ProbeBitmap;
begin Bitmap:=TBitmap.Create; Bitmap.Free; end;
procedure ProbePicture;
begin Picture.LoadFromFile(S); end;
procedure ProbeMedia;
begin
 Media.Open; Media.Play; Media.Close; Media.Stop;
 LongValue:=Media.Length; LongValue:=Media.Position;
end;
procedure ProbeForms;
begin FormRef:=TForm.Create(nil); Application.ProcessMessages; end;
procedure ProbeMove;
begin B:=A; end;
procedure ProbeArithmetic;
begin LongValue:=LongValue*RightLong; LongValue:=LongValue div RightLong; end;
begin
 Application.CreateForm(THintergrund,Background);
 CaptureBindings; CaptureStartTail; Background.Timer1Timer(nil);
 ProbeString; ProbeTimer; ProbeControl; ProbeBitmap; ProbePicture;
 ProbeMedia; ProbeForms; ProbeMove; ProbeArithmetic;
end.
""")
        assert max(map(len, program.read_text().splitlines())) <= 126
        config = load_config(root=ROOT, target="english")
        result = compile_ne(program, workdir=work / "compiler", timeout=config.compile_timeout,
                            extra_args=[*config.cflags.split(), "-GS", "-GD"], map_file=True)
        image, mapping = decompile.Image(result.exe_path), result.map_path.read_text()
        source = (work / "BACKGROU.PAS").read_text(encoding="latin1")
        start_source = (work / "START.PAS").read_text(encoding="latin1")
        wasnun_source = (work / "WASNUN.PAS").read_text(encoding="latin1")
    scopes = [(int(segment, 16), int(offset, 16), int(length, 16), unit.upper())
              for segment, offset, length, unit in re.findall(
                  r"^\s*([\dA-Fa-f]{4}):([\dA-Fa-f]{4})\s+([\dA-Fa-f]+)H\s+(\S+)\s+CODE\s*$",
                  mapping, re.M)]
    symbols = {}
    for segment, offset, name in re.findall(
            r"^\s*([\dA-Fa-f]{4}):([\dA-Fa-f]{4})\s+(\S+)\s*$", mapping, re.M):
        point = (int(segment, 16), int(offset, 16))
        symbols.setdefault(name, set()).add(point)
        for owner, first, size, unit in scopes:
            if owner == point[0] and first <= point[1] < first + size:
                symbols.setdefault(unit + "." + name, set()).add(point)
    section = re.split(r"Line numbers for BACKGROU\(", mapping, flags=re.I)[1].split("Line numbers for")[0]
    points = [(int(line), int(segment, 16), int(offset, 16))
              for line, segment, offset in re.findall(r"(\d+) ([0-9A-F]{4}):([0-9A-F]{4})", section)]
    for name in ("RemoveEventVenueBuildingChoices", "RemoveScenarioBuildingChoices"):
        declaration = source.index("procedure " + name + ";", source.index("\nimplementation"))
        begin = source.index("\nbegin\n", declaration) + 1
        line = source[:begin].count("\n") + 1
        _, segment, offset = min(point for point in points if point[0] >= line)
        symbols["BACKGROU." + name] = {(segment, offset)}
    start_section = re.split(r"Line numbers for START\(", mapping, flags=re.I)[1].split("Line numbers for")[0]
    start_points = [(int(line), int(segment, 16), int(offset, 16))
                    for line, segment, offset in re.findall(r"(\d+) ([0-9A-F]{4}):([0-9A-F]{4})", start_section)]
    start_impl = start_source.index("\nimplementation")
    for method in ("TStartform.ShowStartWindow", "TStartform.InitializeStartWindow",
                   "TStartform.ReleaseStartWindowBitmaps"):
        declaration = start_source.index("procedure " + method + ";", start_impl)
        begin = start_source.index("\nbegin\n", declaration) + 1
        line = start_source[:begin].count("\n") + 1
        _, segment, offset = min(point for point in start_points if point[0] >= line)
        symbols["START." + method] = {(segment, offset)}
    wasnun_section = re.split(r"Line numbers for WASNUN\(", mapping, flags=re.I)[1].split("Line numbers for")[0]
    wasnun_points = [(int(line), int(segment, 16), int(offset, 16))
                     for line, segment, offset in re.findall(r"(\d+) ([0-9A-F]{4}):([0-9A-F]{4})", wasnun_section)]
    wasnun_impl = wasnun_source.index("\nimplementation")
    for method in ("TWasNunForm.ShowProgressMessage", "TWasNunForm.UpdateProgressPercent",
                   "TWasNunForm.ShowProgressWindow", "TWasNunForm.HideProgressWindow"):
        match = re.search(rf"^procedure {re.escape(method)}\b", wasnun_source[wasnun_impl:], re.M)
        assert match is not None
        begin = wasnun_source.index("\nbegin\n", wasnun_impl + match.start()) + 1
        line = wasnun_source[:begin].count("\n") + 1
        _, segment, offset = min(point for point in wasnun_points if point[0] >= line)
        symbols["WASNUN." + method] = {(segment, offset)}
    geld_source = (ROOT / "src/main/GELDMENU.PAS").read_text()
    geld_section = re.split(r"Line numbers for GELDMENU\(", mapping, flags=re.I)[1].split("Line numbers for")[0]
    geld_points = [(int(line), int(segment, 16), int(offset, 16))
                   for line, segment, offset in re.findall(r"(\d+) ([0-9A-F]{4}):([0-9A-F]{4})", geld_section)]
    geld_decl = geld_source.index("procedure TGeldmenuform.ClearFinanceAccountValues;", geld_source.index("\nimplementation"))
    geld_begin = geld_source.index("\nbegin\n", geld_decl) + 1
    geld_line = geld_source[:geld_begin].count("\n") + 1
    _, gseg, goff = min(point for point in geld_points if point[0] >= geld_line)
    symbols["GELDMENU.TGeldmenuform.ClearFinanceAccountValues"] = {(gseg, goff)}
    bau_source = (ROOT / "src/main/BAUMENU.PAS").read_text()
    bau_section = re.split(r"Line numbers for BAUMENU\(", mapping, flags=re.I)[1].split("Line numbers for")[0]
    bau_points = [(int(line), int(segment, 16), int(offset, 16))
                  for line, segment, offset in re.findall(r"(\d+) ([0-9A-F]{4}):([0-9A-F]{4})", bau_section)]
    bau_impl = bau_source.index("\nimplementation")
    for method in ("TBaumenue.ResetBuildMode14Scroll", "TBaumenue.RemoveBuildMenuChoice"):
        match = re.search(rf"^procedure {re.escape(method)}\b", bau_source[bau_impl:], re.M)
        assert match is not None
        begin = bau_source.index("\nbegin\n", bau_impl + match.start()) + 1
        line = bau_source[:begin].count("\n") + 1
        _, bseg, boff = min(point for point in bau_points if point[0] >= line)
        symbols["BAUMENU." + method] = {(bseg, boff)}
    schirm_source = (ROOT / "src/main/SCHIRM.PAS").read_text()
    schirm_section = re.split(r"Line numbers for SCHIRM\(", mapping, flags=re.I)[1].split("Line numbers for")[0]
    schirm_points = [(int(line), int(segment, 16), int(offset, 16))
                     for line, segment, offset in re.findall(r"(\d+) ([0-9A-F]{4}):([0-9A-F]{4})", schirm_section)]
    schirm_impl = schirm_source.index("\nimplementation")
    for method in ("THauptschirm.InitializeMainWindowControls", "THauptschirm.ActivateMainWindowAfterStartup"):
        match = re.search(rf"^procedure {re.escape(method)}\b", schirm_source[schirm_impl:], re.M)
        assert match is not None
        begin = schirm_source.index("\nbegin\n", schirm_impl + match.start()) + 1
        line = schirm_source[:begin].count("\n") + 1
        _, sseg, soff = min(point for point in schirm_points if point[0] >= line)
        symbols["SCHIRM." + method] = {(sseg, soff)}
    return image, symbols, scopes, names


@unittest.skipUnless(REFERENCE.is_file() and shutil.which("docker"),
                     "local English reference and Docker required")
class EnglishBackgroundTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        import decompile

        cls.image, cls.symbols, cls.scopes, cls.capture_names = _fixture()
        cls.reference = decompile.Image(REFERENCE)
        cls.calls = internal_far_calls(cls.image.native)
        cls.native_calls = internal_far_calls(cls.reference.native)

    def unique(self, name):
        matches = self.symbols.get(name, ())
        self.assertEqual(len(matches), 1, name)
        return next(iter(matches))

    def instructions(self, name):
        import decompile

        segment, entry = self.unique(name)
        function = next(row for row in decompile.discover(self.image.segments[segment - 1])
                        if row.offset == entry)
        return segment, entry, list(decompile.procedure_body(self.image.segments[segment - 1], function))

    def captured(self, name):
        from capstone.x86 import X86_OP_IMM

        _, _, instructions = self.instructions(name)
        return [item.operands[-1].imm for item in instructions
                if item.mnemonic == "mov" and len(item.operands) == 2
                and item.operands[-1].type == X86_OP_IMM]

    def providers(self):
        probes = (("ProbeString", ((35, 0x15CD), (35, 0x164C), (35, 0x15E7))),
                  ("ProbeTimer", ((29, 0x123D), (29, 0x125E))),
                  ("ProbeControl", ((31, 0x1CB8), (31, 0x2258), (31, 0x226B), (31, 0x201C),
                                    (31, 0x177B), (31, 0x179D), (31, 0x17BF), (31, 0x17E1))),
                  ("ProbeBitmap", ((30, 0x535A), (35, 0x20C4))),
                  ("ProbePicture", ((30, 0x4030),)),
                  ("ProbeMedia", ((27, 0x1810), (27, 0x1C10), (27, 0x1B18), (27, 0x1EE2),
                                  (27, 0x2EA9), (27, 0x2FD7))),
                  ("ProbeForms", ((32, 0x24BA), (32, 0x6D18))),
                  ("ProbeMove", ((35, 0x148C),)),
                  ("ProbeArithmetic", ((35, 0x14A4), (35, 0x14E1))))
        providers = {}
        for name, identities in probes:
            owner, _, instructions = self.instructions(name)
            targets = [self.calls[owner, item.address] for item in instructions if item.mnemonic == "lcall"]
            self.assertEqual(len(targets), len(identities), name)
            for identity, target in zip(identities, targets, strict=True):
                unit = {27: "MPLAYER", 29: "EXTCTRLS", 30: "GRAPHICS", 31: "CONTROLS",
                        32: "FORMS", 35: "SYSTEM"}[identity[0]]
                self.assertEqual([name for owner, first, length, name in self.scopes
                                  if owner == target[0] and first <= target[1] < first + length], [unit])
                self.assertEqual(providers.setdefault(identity, target), target)
        for native, name in GAME_PROVIDERS.items():
            providers[native] = self.unique(name)
        return providers

    def bindings(self):
        captures = self.captured("CaptureBindings")
        self.assertEqual(len(captures), len(self.capture_names))
        bases = dict(zip(self.capture_names, captures, strict=True))
        return {address: bases[name] + offset for address, (name, offset) in DATA_BINDINGS.items()}

    def compare(self, native_owner, start, size, actual_target, providers, bindings, cleanup, *, timer=False):
        import decompile
        from capstone.x86 import X86_OP_MEM
        from test_native_recovery import _internal_selector_sites

        owner, entry = actual_target
        expected = self.reference.segments[native_owner].data[start:start + size]
        actual = self.image.segments[owner - 1].data[entry:entry + size]
        before, after = [list(decompile.engine().disasm(raw, 0)) for raw in (expected, actual)]
        self.assertEqual(sum(item.size for item in after), size)
        if len(before) != len(after):
            index = next((index for index, (old, new) in enumerate(zip(before, after))
                          if (old.address, old.size, old.mnemonic) !=
                             (new.address, new.size, new.mnemonic)), 0)
            old, new = before[index], after[index]
            self.fail(f"instruction counts {len(before)}/{len(after)}; first shape difference "
                      f"at native {native_owner}:{start + old.address:04X} "
                      f"({old.mnemonic} {old.op_str}) / actual {owner}:{entry + new.address:04X} "
                      f"({new.mnemonic} {new.op_str})")
        self.assertEqual(actual[:3], expected[:3])
        if cleanup is None:
            self.assertEqual(actual[-2:], bytes.fromhex("c9c3"))
        elif cleanup:
            self.assertEqual(actual[-4:], bytes((0xC9, 0xCA, cleanup, 0)))
        else:
            self.assertEqual(actual[-2:], bytes.fromhex("c9cb"))
        fields = set()
        selectors = _internal_selector_sites(self.reference, native_owner)
        actual_selectors = _internal_selector_sites(self.image, owner - 1)
        classes, literals, tables, near, far, virtual = [], [], [], [], [], []
        for index, (old, new) in enumerate(zip(before, after, strict=True)):
            at = old.address
            self.assertEqual((old.address, old.size), (new.address, new.size))
            for operand in old.operands:
                if operand.type != X86_OP_MEM or operand.mem.base or operand.mem.index:
                    continue
                if old.reg_name(operand.mem.segment) in ("es", "cs", "ss"):
                    continue
                self.assertIn(operand.mem.disp, bindings)
                position = at + old.disp_offset
                self.assertEqual(int.from_bytes(actual[position:position + 2], "little"), bindings[operand.mem.disp])
                fields.update(range(position, position + 2))
            if old.mnemonic == "lcall":
                if len(old.operands) == 2:
                    target = self.native_calls[native_owner + 1, start + at]
                    self.assertIn(target, providers)
                    self.assertEqual(self.calls[owner, entry + at], providers[target],
                                     f"native {native_owner}:{start + at:04X} provider {target}")
                    far.append(target)
                    fields.update(range(at + 1, at + 5))
                else:
                    virtual.append(old.op_str)
            if old.mnemonic == "call":
                destination = (start + old.operands[0].imm) & 0xFFFF
                self.assertIn(destination, (0x1D5, 0x201))
                name = "RemoveEventVenueBuildingChoices" if destination == 0x1D5 else "RemoveScenarioBuildingChoices"
                actual_owner, actual_entry = self.unique("BACKGROU." + name)
                self.assertEqual(owner, actual_owner)
                self.assertEqual((entry + new.operands[0].imm) & 0xFFFF, actual_entry)
                near.append(destination)
                fields.update(range(at + old.imm_offset, at + old.imm_offset + old.imm_size))
            if old.mnemonic == "mov" and start + at + old.imm_offset in selectors:
                self.assertEqual(old.reg_name(old.operands[0].reg), "dx")
                previous, actual_previous = before[index - 1], after[index - 1]
                self.assertEqual(previous.reg_name(previous.operands[0].reg), "ax")
                names = []
                for image, source_owner, instruction in (
                        (self.reference, selectors[start + at + old.imm_offset], previous),
                        (self.image, actual_selectors[entry + at + new.imm_offset], actual_previous)):
                    code = image.segments[source_owner].data
                    vmt = instruction.operands[-1].imm
                    name_at = int.from_bytes(code[vmt - 24:vmt - 22], "little")
                    length = code[name_at]
                    names.append(code[name_at + 1:name_at + 1 + length].decode("ascii"))
                self.assertEqual(*names)
                classes.append(names[0])
                fields.update(range(at + old.imm_offset, at + old.imm_offset + 2))
                fields.update(range(previous.address + previous.imm_offset, previous.address + previous.imm_offset + 2))
            if old.mnemonic == "mov" and old.op_str.startswith("di, 0x"):
                address, rebuilt_address = old.operands[-1].imm, new.operands[-1].imm
                following = before[index + 1].op_str
                if following == "ds":
                    self.assertIn(address, bindings)
                    self.assertEqual(rebuilt_address, bindings[address])
                else:
                    self.assertEqual(following, "cs")
                    self.assertTrue(timer)
                    literal = LITERAL_EXPECTATIONS[start + at]
                    self.assertEqual(address, literal[0])
                    payload = bytes.fromhex(literal[1])
                    self.assertLessEqual(rebuilt_address + len(payload), entry)
                    self.assertEqual(self.image.segments[owner - 1].data[rebuilt_address:rebuilt_address + len(payload)], payload)
                    literals.append(start + at)
                fields.update(range(at + old.imm_offset, at + old.imm_offset + 2))
            if old.mnemonic == "jmp" and old.op_str.startswith("word ptr cs:[bx +"):
                self.assertTrue(timer)
                self.assertIn(old.disp, TABLE_EXPECTATIONS)
                self.assertLessEqual(new.disp + 26, entry)
                targets = TABLE_EXPECTATIONS[old.disp]
                for position, target in enumerate(targets):
                    linked = int.from_bytes(self.image.segments[owner - 1].data[
                        new.disp + position * 2:new.disp + position * 2 + 2], "little")
                    self.assertEqual(linked - entry, target - start)
                    self.assertTrue(0 <= linked - entry < size)
                tables.append(old.disp)
                fields.update(range(at + old.disp_offset, at + old.disp_offset + 2))
        self.assertEqual(bytes(value for index, value in enumerate(expected) if index not in fields),
                         bytes(value for index, value in enumerate(actual) if index not in fields))
        if timer:
            self.assertEqual((len(before), before[0].op_str), (1962, "0x102, 0"))
            self.assertEqual(classes, ["TBitmap"] * 9 + ["TStartform", "TWasNunForm"])
            self.assertEqual(set(literals), set(LITERAL_EXPECTATIONS))
            self.assertEqual(tables, [0x4B0, 0x55D, 0x577])
            self.assertEqual(near.count(0x201), 6)
            self.assertEqual(near.count(0x1D5), 1)
            self.assertEqual(len(far), 276)
            self.assertEqual(virtual, ["es:[di + 0x30]"] * 9 + ["es:[di + 0x78]"])

    def test_complete_timer_and_helpers(self):
        import decompile
        from native_test_data import form_layout

        bindings, providers = self.bindings(), self.providers()
        actual = [(segment.index + 1, offset) for segment in self.image.segments
                  for name, offset in decompile.published_methods(segment, "THintergrund") if name == "Timer1Timer"]
        self.assertEqual(len(actual), 1)
        self.assertEqual(form_layout(self.image, "THintergrund"), form_layout(self.reference, "THintergrund"))
        with self.subTest(procedure="THintergrund.Timer1Timer"):
            self.compare(2, 0x591, 5806, actual[0], providers, bindings, 8, timer=True)
        for owner, entry, size, symbol, cleanup in (
                (2, 0x1D5, 44, "BACKGROU.RemoveEventVenueBuildingChoices", None),
                (2, 0x201, 161, "BACKGROU.RemoveScenarioBuildingChoices", None),
                (3, 0x15F, 21, "BAUMENU.TBaumenue.ResetBuildMode14Scroll", 4),
                (22, 2, 15, "BAUEN.SetScenario10BuildingChoiceCount", 0)):
            with self.subTest(helper=symbol):
                self.compare(owner, entry, size, self.unique(symbol), providers, bindings, cleanup)

    def test_start_tail_views_refer_to_real_controls_and_preserve_widths(self):
        values = self.captured("CaptureStartTail")
        self.assertEqual(len(values), 7)
        base, input_base, text, options, record_size, value_size, slider_size = values
        self.assertEqual((input_base, text - base), (0x3B08, 17))
        self.assertEqual(input_base + text - base, 0x3B19)
        self.assertEqual(options, 0x3C47)
        self.assertEqual((record_size, value_size), (4, 4))
        self.assertEqual(slider_size, 62)
