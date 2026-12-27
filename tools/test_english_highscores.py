"""Compile the recovered English high-score source and check complete native bodies."""
from pathlib import Path
import functools
import json
import re
import shutil
import tempfile
import unittest

from rebrew.formats.ne_analysis import NeImage, internal_far_calls, walk_fixup_chain
from rebrew.metadata.functions import load_metadata

ROOT = Path(__file__).resolve().parent.parent
REFERENCE = ROOT / "original/holiday_en.exe"


@functools.cache
def _fixture():
    import decompile
    from proj_lock import locked
    from rebrew.compiler.delphi16 import compile_ne
    from rebrew.config import load_config

    expressions = ["Ofs(MAP.HighScoreTablePtr)", "Ofs(MAP.LegacyHighScoreTablePtr)",
                   "Ofs(MAP.SelectedHighScoreCategory)", "Ofs(MAP.HighScoreCaptionsPtr)",
                   "Ofs(MAP.AdditionalHighScoreCaptionsPtr)", "Ofs(MAP.HighscoreFormPtr)",
                   "Ofs(MAP.MapScenarioSoundPathStorage[$150])", "Ofs(MAP.UpgradeDirectoryPath)", "Ofs(MAP.TextFilesDirectory)",
                   "SizeOf(DATMENU.THighScoreEntry)", "SizeOf(DATMENU.TLegacyHighScoreTable) div 10",
                   "SizeOf(DATMENU.THighScoreTable) div 10", "SizeOf(DATMENU.TLegacyHighScoreTable)",
                   "SizeOf(DATMENU.THighScoreTable)", "Ofs(HIGHSCOR.Thighscoreform(nil).ReturnToOptions) + 1"]
    categories = (1, 2, 3, 4, 5, 6, 0, 8, 9, 10, 11, 12, 13)
    expressions += [f"Ofs(HIGHSCOR.ScoreCategory{category}VMT)" for category in categories]
    expressions += ["SizeOf(HIGHSCOR.TNativeHighScoreCategory1Toggle)", "Ofs(MAP.DisplayWidth)", "Ofs(MAP.DisplayHeight)",
                    "Ofs(MAP.BitmapDirectory)", "Ofs(MAP.SharedButtonBitmaps[0])", "Ofs(MAP.SharedButtonBitmaps[1])",
                    "Ofs(DATEN.ScenarioStateFlags)", "Ofs(HIGHSCOR.ScoreCloseButtonVMT)",
                    "Ofs(HIGHSCOR.ScoreBackButtonVMT)", "Ofs(HIGHSCOR.ScoreClearButtonVMT)",
                    "Ofs(MAP.EndingFormPtr)", "Ofs(MAP.OptionsFormSlot.FormPtr)"]
    capture = "\n".join(f" Captured[{i}] := {expression};" for i, expression in enumerate(expressions))
    (ROOT / ".scratch").mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=ROOT / ".scratch") as temporary:
        work = Path(temporary)
        with locked(ROOT, quiet=True):
            for source in (ROOT / "src/main").iterdir():
                if source.suffix.upper() in {".PAS", ".INC", ".RES"}:
                    shutil.copyfile(source, work / source.name)
        program = work / "SCORES.DPR"
        program.write_text("""program Scores; {$F+}
uses HIGHSCOR, DATMENU, MAP, DATEN, UIBASE, Forms, ExtCtrls, Graphics, Controls, SysUtils;
var Captured: array[0..39] of Word;
 F:file; T:Text; S,Other:string; Buffer,OtherBuffer:array[0..66]of Byte;
 P:Pointer; IoStatus:Integer; Toggle:UIBASE.TBitmapToggle;
 ExtendedToggle:UIBASE.TExtendedBitmapToggle; Button:UIBASE.TBitmapButton;
 Bitmap:TBitmap; Image:TImage; FormRef:TForm; ScoreForm:Thighscoreform;
procedure CaptureBindings;
begin
""" + capture + """
end;
procedure ProbeFileRead;
{$I-}
begin Assign(F,S+'x'); Reset(F,1); BlockRead(F,Buffer,67); IoStatus:=IOResult; Close(F); end;
{$I+}
procedure ProbeFileWrite;
{$I-}
begin Assign(F,S+'x'); Rewrite(F,1); BlockWrite(F,Buffer,67); IoStatus:=IOResult; Close(F); end;
{$I+}
procedure ProbeTextRead;
{$I-}
begin Assign(T,S+'x'); Reset(T); ReadLn(T,S); IoStatus:=IOResult; Close(T); end;
{$I+}
procedure ProbeMove;
begin OtherBuffer := Buffer; end;
procedure ProbeHeap;
begin GetMem(P,67); FreeMem(P,67); end;
procedure ProbeString;
begin Other:=S; end;
procedure ProbeClearSelection;
begin Toggle.ClearSelection(nil); end;
procedure ProbeBitmapCreate;
begin Bitmap:=TBitmap.Create; end;
procedure ProbeControlConstructors;
begin
 ExtendedToggle.Initialize(nil,nil,S,0,9,10,3,230,126,13);
 Button.Initialize(nil,nil,S,9,0,0,16,16);
end;
procedure ProbeWindowPositions;
begin FormRef.Left:=0; FormRef.Top:=0; FormRef.Width:=0; FormRef.Height:=0; end;
procedure ProbeCanvasDraw;
begin Image.Canvas.Draw(0,0,Bitmap); end;
procedure ProbeWindowVisible;
begin Image.Refresh; FormRef.Show; FormRef.Enabled:=True; FormRef.Hide; end;
procedure ProbeBitmapHandles;
begin IoStatus:=Image.Canvas.Handle; IoStatus:=Bitmap.Canvas.Handle; end;
procedure ProbeFreeObject;
begin Bitmap.Free; end;
procedure ProbeIntToStr;
begin Other:=IntToStr(IoStatus); end;
procedure RetainScores;
begin
 ScoreForm.ReadHighScoreFiles; ScoreForm.WriteHighScoreFiles;
 ScoreForm.LoadHighScoreCaptions;
 ScoreForm.InitializeHighScoreResources;
 ScoreForm.ReleaseHighScoreResources;
 ScoreForm.InitializeHighScoreWindow; ScoreForm.ShowHighScoreWindow;
 ScoreForm.SortAndSaveHighScoreTables; ScoreForm.HideHighScoreWindow;
 ScoreForm.RecordCurrentHighScore(S,S,S,1); ScoreForm.RedrawHighScoreRows;
 ScoreForm.ReleaseHighScoreWindowBitmaps;
 ScoreForm.BildMouseDown(nil,mbLeft,[],0,0); ScoreForm.BildMouseUp(nil,mbLeft,[],0,0);
end;
begin
 Application.CreateForm(Thighscoreform,MAP.HighscoreFormPtr);
 CaptureBindings; RetainScores; ProbeFileRead; ProbeFileWrite; ProbeTextRead;
 ProbeMove; ProbeHeap; ProbeString; ProbeClearSelection; ProbeBitmapCreate;
 ProbeControlConstructors; ProbeWindowPositions; ProbeCanvasDraw; ProbeWindowVisible;
 ProbeBitmapHandles; ProbeFreeObject; ProbeIntToStr;
end.
""")
        config = load_config(root=ROOT, target="english")
        assert config.compiler_profile == "delphi-1.0" and "-DENGLISH" in config.cflags.split()
        result = compile_ne(program, workdir=work / "compiler", timeout=config.compile_timeout,
                            extra_args=[*config.cflags.split(), "-GS", "-GD"], map_file=True)
        image, mapping = decompile.Image(result.exe_path), result.map_path.read_text()
        hs_source = (work / "HIGHSCOR.PAS").read_text(encoding="latin1")
    symbols = {}
    for segment, offset, name in re.findall(
            r"^\s*([\dA-Fa-f]{4}):([\dA-Fa-f]{4})\s+(\S+)\s*$", mapping, re.M):
        symbols.setdefault(name, set()).add((int(segment, 16), int(offset, 16)))
    hs_section = re.split(r"Line numbers for highscor\(", mapping, flags=re.I)[1].split("Line numbers for")[0]
    hs_points = [(int(line), int(segment, 16), int(offset, 16))
                 for line, segment, offset in re.findall(r"(\d+) ([0-9A-F]{4}):([0-9A-F]{4})", hs_section)]
    hs_impl = hs_source.index("\nimplementation")
    for method in ("SortAndSaveHighScoreTables", "HideHighScoreWindow", "RecordCurrentHighScore",
                   "RedrawHighScoreRows", "ReadHighScoreFiles", "WriteHighScoreFiles",
                   "ShowHighScoreWindow", "LoadHighScoreCaptions", "InitializeHighScoreWindow",
                   "ReleaseHighScoreWindowBitmaps", "ReleaseHighScoreResources", "InitializeHighScoreResources"):
        full = "Thighscoreform." + method
        match = re.search(rf"^procedure {re.escape(full)}\b", hs_source[hs_impl:], re.M)
        assert match is not None
        begin = hs_source.index("\nbegin\n", hs_impl + match.start()) + 1
        line = hs_source[:begin].count("\n") + 1
        _, segment, offset = min(point for point in hs_points if point[0] >= line)
        symbols[full] = {(segment, offset)}
    uibase_src = (ROOT / "src/main/UIBASE.PAS").read_text()
    uibase_impl = uibase_src.index("\nimplementation")
    uibase_sec = re.split(r"Line numbers for uibase\(", mapping, flags=re.I)[1].split("Line numbers for")[0]
    uibase_pts = [(int(line), int(segment, 16), int(offset, 16))
                  for line, segment, offset in re.findall(r"(\d+) ([0-9A-F]{4}):([0-9A-F]{4})", uibase_sec)]
    match = re.search(r"^function TBitmapToggle\.SelectAtPoint\b", uibase_src[uibase_impl:], re.M)
    assert match is not None
    begin = uibase_src.index("\nbegin\n", uibase_impl + match.start()) + 1
    line = uibase_src[:begin].count("\n") + 1
    _, segment, offset = min(point for point in uibase_pts if point[0] >= line)
    symbols["TBitmapToggle.SelectAtPoint"] = {(segment, offset)}
    return image, symbols


def _data_targets(image):
    segments = [(i, segment.data) for i, (segment, record) in
                enumerate(zip(image.segments, image.native.segment_records)) if record.flags & 1]
    assert len(segments) == 1
    index, data = segments[0]
    targets = {}
    for head, fixup in image.native.fixup_records(index):
        if fixup.relocation_type & 3 == 0:
            for site in walk_fixup_chain(data, head):
                if fixup.address_type == 3:
                    targets[site] = (fixup.target, fixup.addend)
                elif fixup.address_type == 2:
                    targets[site - 2] = (fixup.target, int.from_bytes(data[site - 2:site], "little"))
    return data, targets


@unittest.skipUnless(REFERENCE.is_file() and shutil.which("docker"), "local English reference and Docker required")
class EnglishHighScoreTest(unittest.TestCase):
    def assert_binding(self, start, symbol, size):
        row = load_metadata(ROOT)["ENGLISH", 0xD0000 + start]
        self.assertEqual((row["file"], row["symbol"], row["size"]), ("src/main/HIGHSCOR.PAS", symbol, size))
        inventory = {row["va"]: row for row in json.loads((ROOT / "src/english/function_structure.json").read_text())}
        self.assertEqual(inventory[0xD0000 + start]["size"], size)

    def test_actual_class_retains_native_instance_size_and_published_field(self):
        import decompile
        from native_test_data import form_layout

        image, _ = _fixture()
        expected = form_layout(decompile.Image(REFERENCE), "Thighscoreform")
        self.assertEqual(expected, (0x1329, {"Bild": 0x17C}))
        self.assertEqual(form_layout(image, "Thighscoreform"), expected)

    def test_io_lifecycle_sort_and_remaining_consumers_preserve_native_bodies(self):
        import decompile
        from capstone.x86 import X86_OP_IMM, X86_OP_MEM

        image, symbols = _fixture()
        reference = NeImage(REFERENCE)
        actual_calls, native_calls = internal_far_calls(image.native), internal_far_calls(reference)

        method_targets = {}

        def unique(name):
            if name in method_targets:
                return method_targets[name]
            if name in symbols:
                self.assertEqual(len(symbols[name]), 1, name)
                return next(iter(symbols[name]))
            if name.startswith("Thighscoreform."):
                method = name.split(".")[1]
                matches = [(segment.index + 1, entry) for segment in image.segments
                           for candidate, entry in decompile.published_methods(segment, "Thighscoreform")
                           if candidate == method]
                self.assertEqual(len(matches), 1, name)
                return matches[0]
            self.assertEqual(len(symbols.get(name, ())), 1, name)
            return next(iter(symbols[name]))

        def body(name):
            segment, entry = unique(name)
            function = next(f for f in decompile.discover(image.segments[segment - 1]) if f.offset == entry)
            return segment, entry, function

        def calls(name):
            segment, entry, function = body(name)
            return [target for (seg, site), target in sorted(actual_calls.items())
                    if seg == segment and entry <= site < entry + function.size]

        segment, _, function = body("CaptureBindings")
        values = [i.operands[-1].imm for i in decompile.procedure_body(image.segments[segment - 1], function)
                  if i.mnemonic == "mov" and len(i.operands) == 2 and i.operands[-1].type == X86_OP_IMM]
        self.assertEqual(len(values), 40)
        self.assertEqual(values[9:15], [67, 469, 938, 4690, 9380, 0x1329])
        self.assertEqual(values[28], 282)
        table, legacy, selected, captions, extra, form, directory, upgrade, texts = values[:9]
        _, vmt_targets = _data_targets(image)
        for name, vmt in zip(("THighScoreCloseButton.Activate", "THighScoreBackButton.Activate",
                              "THighScoreClearButton.Activate"), values[35:38], strict=True):
            method_targets[name] = vmt_targets[vmt + 8]
        slots = {0x7708: table, 0x770A: table + 2, 0x770C: legacy, 0x770E: legacy + 2,
                 0x7710: selected, 0x7712: captions, 0x7714: captions + 2,
                 0x7716: extra, 0x7718: extra + 2, 0x7704: form, 0x6E: values[34],
                 0x7700: values[39], 0x771A: values[38]}
        pointers = {0x5372: directory, 0x5404: upgrade, 0x5006: texts}
        sdk = {}
        probes = (("ProbeFileRead", [0x15CD, 0x164C, 0xB88, 0xBCC, 0xCB7, 0x401, 0xC4D]),
                  ("ProbeFileWrite", [0x15CD, 0x164C, 0xB88, 0xBD5, 0xCBE, 0x401, 0xC4D]),
                  ("ProbeTextRead", [0x15CD, 0x164C, 0x625, 0x6AC, 0xA31, 0x8EF, 0x401, 0x70B]),
                  ("ProbeMove", [0x148C]), ("ProbeHeap", [0x182, 0x19C]), ("ProbeString", [0x15E7]))
        for name, offsets in probes:
            targets = calls(name)
            self.assertEqual(len(targets), len(offsets), name)
            for offset, target in zip(offsets, targets, strict=True):
                self.assertEqual(sdk.setdefault((35, offset), target), target)
        for name, offsets in (("ProbeBitmapHandles", [(29, 0xE60), (30, 0x1F2E), (30, 0x56AC), (30, 0x1F2E)]),
                              ("ProbeWindowVisible", [(31, 0x22C6), (32, 0x56E1), (31, 0x1CB8), (32, 0x56CE)]),
                              ("ProbeFreeObject", [(35, 0x20C4)]), ("ProbeIntToStr", [(34, 0x764), (35, 0x15E7)])):
            targets = calls(name)
            self.assertEqual(len(targets), len(offsets), name)
            for target, identity in zip(targets, offsets, strict=True):
                self.assertEqual(sdk.setdefault(identity, target), target)
        games = {(14, 0x1ADF): unique("Thighscoreform.ReadHighScoreFiles"),
                 (14, 0x2493): unique("Thighscoreform.LoadHighScoreCaptions"),
                 (14, 0x1E08): unique("Thighscoreform.WriteHighScoreFiles"),
                 (14, 0x109): unique("Thighscoreform.SortAndSaveHighScoreTables"),
                 (14, 0x412): unique("Thighscoreform.HideHighScoreWindow"),
                 (14, 0x319B): unique("Thighscoreform.ReleaseHighScoreWindowBitmaps"),
                 (14, 0x5FF): unique("Thighscoreform.RedrawHighScoreRows"),
                 (7, 0x353B): unique("DrawBitmapText"),
                 (26, 0x666): unique("TBitmapToggle.SelectAtPoint")}
        # Private runtime edges are identified by independent source operations.
        # This does not compare SDK provider bodies or earn a linked verdict.
        cases = (("Thighscoreform.ReadHighScoreFiles", 0x1ADF, 783, 271, 388),
                 ("Thighscoreform.WriteHighScoreFiles", 0x1E08, 783, 271, 388),
                 ("Thighscoreform.LoadHighScoreCaptions", 0x2493, 1214, 447, 770),
                 ("Thighscoreform.InitializeHighScoreResources", 0x3234, 87, 28, 0),
                 ("Thighscoreform.ReleaseHighScoreResources", 0x31ED, 71, 20, 0),
                 ("Thighscoreform.SortAndSaveHighScoreTables", 0x109, 777, 280, 266),
                 ("Thighscoreform.HideHighScoreWindow", 0x412, 73, 27, 0),
                 ("THighScoreBackButton.Activate", 0x45B, 29, 12, 0),
                 ("THighScoreCloseButton.Activate", 0x478, 29, 12, 0),
                 ("Thighscoreform.RecordCurrentHighScore", 0x495, 200, 83, 768),
                 ("THighScoreClearButton.Activate", 0x55D, 158, 55, 2),
                 ("Thighscoreform.RedrawHighScoreRows", 0x5FF, 495, 180, 260),
                 ("Thighscoreform.ReleaseHighScoreWindowBitmaps", 0x319B, 82, 29, 0),
                 ("Thighscoreform.BildMouseDown", 0x328B, 617, 203, 0),
                 ("Thighscoreform.BildMouseUp", 0x34F4, 130, 45, 0))
        for name, start, size, count, frame in cases:
            with self.subTest(procedure=name):
                stored_size = 129 if start == 0x34F4 else size
                self.assert_binding(start, name, stored_size)
                segment, entry = unique(name)
                native = reference.seg_bytes(13)[start:start + stored_size]
                if start == 0x34F4:
                    # The final zero is allocated by NE, not stored in the file.
                    record = reference.segment_records[13]
                    self.assertEqual((record.length, record.min_allocation), (0x3575, 0x3576))
                    self.assertEqual(native[-2:], bytes.fromhex("ca10"))
                    native += b"\0"

                actual = image.segments[segment - 1].data[entry:entry + size]
                before, after = [list(decompile.engine().disasm(raw, 0)) for raw in (native, actual)]
                self.assertEqual(len(after), count)
                self.assertEqual(sum(i.size for i in after), size)
                cleanup = 20 if start == 0x495 else 16 if start in (0x328B, 0x34F4) else 4
                self.assertEqual(actual[-4:], bytes((0xC9, 0xCA, cleanup, 0)))
                self.assertEqual(actual[:4], native[:4])
                if frame:
                    self.assertEqual((after[0].mnemonic, after[0].operands[0].imm), ("enter", frame))
                excluded = set()
                for original, rebuilt in zip(before, after, strict=True):
                    self.assertEqual((original.address, original.size), (rebuilt.address, rebuilt.size))
                    for operand in original.operands:
                        if operand.type == X86_OP_MEM and not operand.mem.base and not operand.mem.index:
                            self.assertIn(operand.mem.disp, slots)
                            at = original.address + original.disp_offset
                            self.assertEqual(int.from_bytes(actual[at:at + 2], "little"), slots[operand.mem.disp])
                            excluded.update(range(at, at + 2))
                    if original.mnemonic == "mov" and original.op_str.startswith("di, 0x"):
                        address = original.operands[-1].imm
                        at = original.address + original.imm_offset
                        rebuilt_address = int.from_bytes(actual[at:at + 2], "little")
                        if address in pointers:
                            self.assertEqual(rebuilt_address, pointers[address])
                        else:
                            literal = reference.seg_bytes(13)[address:address + 1 + reference.seg_bytes(13)[address]]
                            self.assertIn(literal, (b"\x0chighscor.wav", b"\x0chighsco2.wav", b"\x0chighscor.txt", b"\x0chighsco2.txt", b"\x03...", b"\x00"))
                            self.assertEqual(image.segments[segment - 1].data[rebuilt_address:rebuilt_address + len(literal)], literal)
                        excluded.update(range(at, at + 2))
                    if original.mnemonic == "lcall" and len(original.operands) == 2:
                        from test_native_recovery import _far_ordinal_import_sites
                        site = original.address
                        target = native_calls.get((14, start + site))
                        if target is None:
                            self.assertEqual(_far_ordinal_import_sites(decompile.Image(REFERENCE))[13, start + site + 1], ("GDI", 34))
                            self.assertEqual(_far_ordinal_import_sites(image)[segment - 1, entry + site + 1], ("GDI", 34))
                        else:
                            self.assertIn(target, sdk | games)
                            self.assertEqual(actual_calls[segment, entry + site], (sdk | games)[target])
                        excluded.update(range(site + 1, site + 5))
                self.assertEqual(bytes(b for i, b in enumerate(native) if i not in excluded),
                                 bytes(b for i, b in enumerate(actual) if i not in excluded))

    def test_thirteen_category_callbacks_keep_clear_order_and_vmt_targets(self):
        import decompile
        from capstone.x86 import X86_OP_IMM, X86_OP_MEM

        image, symbols = _fixture()
        reference = decompile.Image(REFERENCE)
        actual_calls, native_calls = internal_far_calls(image.native), internal_far_calls(reference.native)

        def unique(name):
            self.assertEqual(len(symbols.get(name, ())), 1, name)
            return next(iter(symbols[name]))

        def function(name):
            segment, entry = unique(name)
            return segment, entry, next(f for f in decompile.discover(image.segments[segment - 1]) if f.offset == entry)

        segment, _, capture = function("CaptureBindings")
        captured = [i.operands[-1].imm for i in decompile.procedure_body(image.segments[segment - 1], capture)
                    if i.mnemonic == "mov" and len(i.operands) == 2 and i.operands[-1].type == X86_OP_IMM]
        self.assertEqual(len(captured), 40)
        self.assertEqual(captured[28], 282)
        selected, form = captured[2], captured[5]
        data, vmt_targets = _data_targets(image)
        probe_segment, probe_entry, probe = function("ProbeClearSelection")
        clear_calls = [target for (seg, site), target in actual_calls.items()
                       if seg == probe_segment and probe_entry <= site < probe_entry + probe.size]
        self.assertEqual(len(clear_calls), 1)
        categories = (1, 2, 3, 4, 5, 6, 0, 8, 9, 10, 11, 12, 13)
        for category, vmt in zip(categories, captured[15:28], strict=True):
            with self.subTest(category=category):
                self.assertEqual(data[vmt:vmt + 8], bytes.fromhex("1a01e6fe00000000"))
                target = vmt_targets[vmt + 8]
                segment, entry = target
                native_index = (1, 2, 3, 4, 5, 6, 8, 9, 10, 11, 12, 13, 0).index(category)
                start = 0x7EE + 371 * native_index
                self.assert_binding(start, f"THighScoreCategory{category}Toggle.Activate", 371)
                native = reference.segments[13].data[start:start + 371]
                actual = image.segments[segment - 1].data[entry:entry + 371]
                before, after = [list(decompile.engine().disasm(raw, 0)) for raw in (native, actual)]
                self.assertEqual((len(after), sum(i.size for i in after)), (105, 371))
                self.assertEqual(actual[-4:], bytes.fromhex("c9ca0400"))
                excluded = set()
                for original, rebuilt in zip(before, after, strict=True):
                    self.assertEqual((original.address, original.size), (rebuilt.address, rebuilt.size))
                    for operand in original.operands:
                        if operand.type == X86_OP_MEM and not operand.mem.base and not operand.mem.index:
                            self.assertIn(operand.mem.disp, (0x7704, 0x7710))
                            expected = form if operand.mem.disp == 0x7704 else selected
                            at = original.address + original.disp_offset
                            self.assertEqual(int.from_bytes(actual[at:at + 2], "little"), expected)
                            excluded.update(range(at, at + 2))
                    if original.mnemonic == "lcall":
                        site = original.address
                        native_target = native_calls[14, start + site]
                        self.assertIn(native_target, ((26, 0x6FE), (14, 0x5FF)))
                        expected = clear_calls[0] if native_target == (26, 0x6FE) else unique("Thighscoreform.RedrawHighScoreRows")
                        self.assertEqual(actual_calls[segment, entry + site], expected)
                        excluded.update(range(site + 1, site + 5))
                # Every clear receiver offset, its order and the selected value
                # remain unmasked bytes, including all twelve distinct peers.
                self.assertEqual(bytes(b for i, b in enumerate(native) if i not in excluded),
                                 bytes(b for i, b in enumerate(actual) if i not in excluded))

    def test_constructor_and_show_preserve_all_operands_and_control_positions(self):
        import decompile
        from capstone.x86 import X86_OP_IMM, X86_OP_MEM
        from test_native_recovery import _internal_selector_sites

        image, symbols = _fixture()
        reference = decompile.Image(REFERENCE)
        actual_calls, native_calls = internal_far_calls(image.native), internal_far_calls(reference.native)

        def unique(name):
            self.assertEqual(len(symbols.get(name, ())), 1, name)
            return next(iter(symbols[name]))

        def function(name):
            segment, entry = unique(name)
            return segment, entry, next(f for f in decompile.discover(image.segments[segment - 1]) if f.offset == entry)

        def calls(name):
            segment, entry, procedure = function(name)
            return [target for (seg, site), target in sorted(actual_calls.items())
                    if seg == segment and entry <= site < entry + procedure.size]

        segment, _, capture = function("CaptureBindings")
        values = [i.operands[-1].imm for i in decompile.procedure_body(image.segments[segment - 1], capture)
                  if i.mnemonic == "mov" and len(i.operands) == 2 and i.operands[-1].type == X86_OP_IMM]
        self.assertEqual(len(values), 40)
        slots = {0x5720: values[29], 0x5722: values[30], 0x6E: values[34],
                 0x7712: values[3], 0x7716: values[4], 0x7704: values[5]}
        pointers = {0x5404: values[7], 0x512A: values[31], 0x56DC: values[32], 0x56E0: values[33]}
        categories = (1, 2, 3, 4, 5, 6, 0, 8, 9, 10, 11, 12, 13)
        native_categories = (1, 2, 3, 4, 5, 6, 8, 9, 10, 11, 12, 13, 0)
        vmts = {0x2512 + native_categories.index(category) * 32: address
                for category, address in zip(categories, values[15:28], strict=True)}
        vmts.update(zip((0x24A6, 0x24CA, 0x24EE), values[35:38], strict=True))
        providers = {}
        for name, identities in (("ProbeBitmapCreate", [(30, 0x535A)]),
                                 ("ProbeControlConstructors", [(26, 0x72C), (26, 0x83B)]),
                                 ("ProbeWindowPositions", [(31, 0x177B), (31, 0x179D), (31, 0x17BF), (31, 0x17E1)]),
                                 ("ProbeCanvasDraw", [(29, 0xE60), (30, 0x1B39)]),
                                 ("ProbeWindowVisible", [(31, 0x22C6), (32, 0x56E1), (31, 0x1CB8), (32, 0x56CE)])):
            targets = calls(name)
            self.assertEqual(len(targets), len(identities), name)
            providers.update(zip(identities, targets, strict=True))
        providers.update(zip(((35, 0x15CD), (35, 0x164C)), calls("ProbeFileRead")[:2], strict=True))
        providers.update({(14, 0x109): unique("Thighscoreform.SortAndSaveHighScoreTables"),
                          (14, 0x29AC): unique("Thighscoreform.InitializeHighScoreWindow"),
                          (14, 0x5FF): unique("Thighscoreform.RedrawHighScoreRows"),
                          (7, 0x353B): unique("DrawBitmapText")})
        for name, start, size, count in (("Thighscoreform.InitializeHighScoreWindow", 0x29AC, 2031, 798),
                                         ("Thighscoreform.ShowHighScoreWindow", 0x2117, 866, 287)):
            with self.subTest(procedure=name):
                self.assert_binding(start, name, size)
                segment, entry = unique(name)
                native = reference.segments[13].data[start:start + size]
                actual = image.segments[segment - 1].data[entry:entry + size]
                before, after = [list(decompile.engine().disasm(raw, 0)) for raw in (native, actual)]
                self.assertEqual((len(after), sum(i.size for i in after)), (count, size))
                self.assertEqual(actual[:4], native[:4])
                self.assertEqual(actual[-4:], bytes.fromhex("c9ca0400"))
                native_selectors = _internal_selector_sites(reference, 13)
                actual_selectors = _internal_selector_sites(image, segment - 1)
                excluded = set()
                class_count = vmt_count = tables = 0
                for index, (original, rebuilt) in enumerate(zip(before, after, strict=True)):
                    self.assertEqual((original.address, original.size), (rebuilt.address, rebuilt.size))
                    at = original.address
                    if original.mnemonic == "lcall" and len(original.operands) == 2:
                        target = native_calls[14, start + at]
                        self.assertIn(target, providers)
                        self.assertEqual(actual_calls[segment, entry + at], providers[target])
                        excluded.update(range(at + 1, at + 5))
                    if original.mnemonic == "mov" and start + at + original.imm_offset in native_selectors:
                        self.assertEqual(original.reg_name(original.operands[0].reg), "dx")
                        self.assertEqual(native_selectors[start + at + original.imm_offset], 29)
                        graphics = providers[30, 0x535A][0] - 1
                        self.assertEqual(actual_selectors[entry + at + rebuilt.imm_offset], graphics)
                        previous, previous_actual = before[index - 1], after[index - 1]
                        self.assertEqual((previous.mnemonic, previous.reg_name(previous.operands[0].reg)), ("mov", "ax"))
                        for owner, code, instruction in ((reference, 29, previous), (image, graphics, previous_actual)):
                            raw = owner.segments[code].data
                            vmt = instruction.operands[-1].imm
                            class_at = int.from_bytes(raw[vmt - 24:vmt - 22], "little")
                            self.assertEqual(raw[class_at:class_at + 8], b"\x07TBitmap")
                        excluded.update(range(at + original.imm_offset, at + original.imm_offset + 2))
                        excluded.update(range(previous.address + previous.imm_offset, previous.address + previous.imm_offset + 2))
                        class_count += 1
                    if original.mnemonic == "mov" and original.op_str.startswith("ax, 0x") and original.operands[-1].imm in vmts:
                        value = original.operands[-1].imm
                        self.assertEqual(rebuilt.operands[-1].imm, vmts[value])
                        excluded.update(range(at + original.imm_offset, at + original.imm_offset + 2))
                        vmt_count += 1
                    if original.mnemonic == "mov" and original.op_str.startswith("di, 0x"):
                        value = original.operands[-1].imm
                        rebuilt_value = rebuilt.operands[-1].imm
                        if value in pointers:
                            self.assertEqual(rebuilt_value, pointers[value])
                        else:
                            self.assertEqual(before[index + 1].op_str, "cs")
                            code = reference.segments[13].data
                            literal = code[value:value + 1 + code[value]]
                            self.assertEqual(image.segments[segment - 1].data[rebuilt_value:rebuilt_value + len(literal)], literal)
                        excluded.update(range(at + original.imm_offset, at + original.imm_offset + 2))
                    for operand in original.operands:
                        if operand.type == X86_OP_MEM and not operand.mem.base and not operand.mem.index:
                            self.assertIn(operand.mem.disp, slots)
                            self.assertEqual(rebuilt.disp, slots[operand.mem.disp])
                            excluded.update(range(at + original.disp_offset, at + original.disp_offset + 2))
                    if original.mnemonic == "jmp" and original.op_str.startswith("word ptr cs:[bx +"):
                        self.assertEqual((original.disp, rebuilt.disp), (start - 28, entry - 28))
                        for category in range(14):
                            old = int.from_bytes(reference.segments[13].data[original.disp + 2 * category:original.disp + 2 * category + 2], "little")
                            new = int.from_bytes(image.segments[segment - 1].data[rebuilt.disp + 2 * category:rebuilt.disp + 2 * category + 2], "little")
                            self.assertEqual(old - start, new - entry)
                            self.assertTrue(0 <= new - entry < size)
                        excluded.update(range(at + original.disp_offset, at + original.disp_offset + 2))
                        tables += 1
                self.assertEqual((class_count, vmt_count, tables), (5, 16, 1) if size == 2031 else (0, 0, 0))
                # All indirect dispatch instructions, control positions, scalar
                # constructor arguments and receiver offsets stay unmasked.
                self.assertEqual(bytes(b for i, b in enumerate(native) if i not in excluded),
                                 bytes(b for i, b in enumerate(actual) if i not in excluded))
