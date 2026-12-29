"""Keep complete scroll and drag bodies equal outside their explicit bindings."""

import re
import shutil
import tomllib
import unittest
from pathlib import Path

import decompile
from rebrew.compiler.delphi16 import compile_ne
from rebrew.formats import ne_loader

ROOT = Path(__file__).resolve().parent.parent
ORIGINAL = ROOT / "original/holiday.exe"
COMPILER_TIMEOUT = tomllib.loads((ROOT / "rebrew-project.toml").read_text())["compiler"]["timeout"]


@unittest.skipUnless(ORIGINAL.is_file() and shutil.which("docker"), "native image and Docker required")
class OverviewInterpolationTest(unittest.TestCase):
    def test_complete_vertical_scroll_bodies(self):
        source = (ROOT / "src/main/UEMAP2.PAS").read_text()
        cases = (("HitTestOverviewControl", 0x02E9, 164), ("GetOverviewVerticalThumbY", 0x1E96, 188), ("OverviewVerticalThumbYToScrollValue", 0x1F52, 188),
                 ("OverviewHorizontalThumbXToScrollValue", 0x26A8, 221),
                 ("GetOverviewHorizontalThumbX", 0x25CB, 221),
                 ("TUebersichtsmap2.NSScrollbildMouseMove", 0x2421, 128),
                 ("TUebersichtsmap2.UmschaltbildMouseDown", 0x1C74, 173),
                 ("TUebersichtsmap2.UmschaltbildMouseUp", 0x1D21, 260),
                 ("TUebersichtsmap2.UeberschriftbildMouseMove", 0x3C9B, 144),
                 ("TUebersichtsmap2.MenubildMouseMove", 0x2E01, 152),
                 ("StepOverviewHorizontalScroll", 0x2869, 114), ("DrawOverviewCloseCaption", 0x3EEE, 145),
                 ("RestoreOverviewControlBitmap", 0x31F8, 363), ("CopyOverviewImageBackground", 0x346A, 233),
                 ("SelectOverviewLayer", 0x303E, 442), ("SetOverviewImageBounds", 0x3363, 263), ("ReleaseOverviewWindowAssets", 0x4B29, 304), ("CloseOverviewWindow", 0x3F7F, 44),
                 ("PanOverviewMap", 0x1A6E, 518), ("InitializeOverviewHorizontalScroll", 0x257F, 41), ("InitializeOverviewVerticalScroll", 0x1E4A, 41), ("SyncOverviewScrollThumbs", 0x1E25, 37),
                 ("TUebersichtsmap2.NSScrollBildMouseUp", 0x24A1, 222), ("LayoutOverviewControls", 0x3553, 674), ("TUebersichtsmap2.MenubildMouseUp", 0x2E99, 411), ("TUebersichtsmap2.UeberschriftbildMouseDown", 0x3AC3, 472),
                 ("DrawOverviewVerticalThumb", 0x200E, 151), ("EraseOverviewVerticalThumb", 0x20A5, 77), ("StepOverviewVerticalScroll", 0x20F2, 114),
                 ("TUebersichtsmap2.NSScrollBildMouseDown", 0x222B, 502))
        impl = source.index("\nimplementation\n")
        bodies = []
        for name, _, _ in cases:
            full = name if "." in name else "TUebersichtsmap2." + name
            prefix = "procedure " if "procedure " + full in source[impl:] else "function "
            start = source.index(prefix + full, impl)
            bodies.append(source[start:source.index("\nend;", start) + 5])
        start = source.index("procedure TUebersichtsmap2.FormKeyDown", impl)
        parent_end = source.index("\nend;", source.index("\n{$F+}", start)) + 5
        bodies.append(source[start:parent_end])
        cases += (("PanOverviewFromKeyboard", 0x4C59, 60), ("TUebersichtsmap2.FormKeyDown", 0x4C95, 415))
        form_start = source.index("  TUebersichtsmap2 = class(TForm)")
        form_end = source.index("    function HitTestOverviewControl(", form_start)
        form = source[form_start:form_end].replace("\n  private\n", "\n  public\n")
        declarations = "\n    ".join(
            re.match(r"(?s)^(?:procedure|function) [^(\n;]+(?:\([^)]*\))?(?:\s*:\s*[^;\n]+)?;", body)
            .group().strip().replace("TUebersichtsmap2.", "")
            for body in bodies
        )
        lines = source.splitlines()
        grid = []
        for name in ("TOverviewControlBounds", "TOverviewLayoutBounds", "POverviewLayoutBounds", "TOverviewLayerAtlasBounds", "POverviewLayerAtlasBounds"):
            idx = next(i for i, line in enumerate(lines) if line.startswith("  " + name + " ="))
            end = idx
            if "record" in lines[idx] and not lines[idx].rstrip().endswith("end;"):
                end = next(i for i in range(idx + 1, len(lines)) if lines[i].rstrip().endswith("end;"))
            grid.append("\n".join(lines[idx:end + 1]))

        def method_declaration(name):
            return next(line.strip() for line in source.splitlines()
                        if line.strip().startswith(("procedure " + name + "(", "procedure " + name + ";")))

        helper_decls = [method_declaration(name)
                        for name in ("EraseOverviewHorizontalThumb", "DrawOverviewHorizontalThumb", "StopOverviewVerticalScroll", "DrawOverviewExposedPixels", "SetOverviewVerticalThumb", "SetOverviewHorizontalThumb", "RedrawWholeOverview", "StopOverviewHorizontalScroll", "StartOverviewVerticalScroll")]
        overview_consts = source[source.index("\nconst\n") + 1:source.index("\ntype\n")]
        work = ROOT / ".scratch/overview-interpolation-test"
        work.mkdir(parents=True, exist_ok=True)
        (work / "BMATCHU.PAS").write_text(
            "unit BMATCHU;\n{$F+}\ninterface\nuses WinTypes,Graphics,ExtCtrls,Controls,Forms,Classes;\n"
            + overview_consts + "\ntype\n"
            "THeadingCaptionLines=array[1..1] of string[255];PHeadingCaptionLines=^THeadingCaptionLines;\n"
            + "\n".join(grid) + "\n" + form
            + "    " + declarations + "\n    " + "\n    ".join(helper_decls) + "\n  end;\n"
            + "procedure InspectOwners(var A,B,C,D,E,F,G);\nvar ProbeForm:TUebersichtsmap2;\nimplementation\nuses MAP,GFX,WinProcs,SCHIRM,DATEN,MODEBAR,WAVEFX;\n"
            + "procedure InspectOwners(var A,B,C,D,E,F,G);begin end;\n"
            + "\n".join(header.replace("procedure ", "procedure TUebersichtsmap2.", 1) + "\nbegin end;" for header in helper_decls) + "\n"
            + "\n".join(bodies) + "\nend.\n")
        graphics = (ROOT / "src/main/GFX.PAS").read_text()
        draw_decl = re.search(r"(?m)^procedure DrawBitmapText\([^)]*\);", graphics)[0]
        math = []
        for name in ("MaxInt32", "MinInt32", "ClampNonNegative", "PointWithinBounds"):
            start = graphics.index("function " + name + "(", graphics.index("\nimplementation\n"))
            math.append(graphics[start:graphics.index("\nend;", start) + 5])
        (work / "GFX.PAS").write_text("unit GFX;\n{$F+}\ninterface\nuses ExtCtrls;\nconst TextAlignLeft=0;TextAlignCenter=1;TextAlignRight=2;\n  FontTitle=1;FontPrompt=7;FontBody=9;FontHighlight=10;FontAlert=11;\ntype PPointerSlot=^Pointer;\n"
                                      + "\n".join(body.splitlines()[0] for body in math)
                                      + "\n" + draw_decl + "\nimplementation\n" + "\n".join(math)
                                      + "\n" + draw_decl + "\nbegin end;\nend.\n")
        map_source = (ROOT / "src/main/MAP.PAS").read_text()
        globals_ = [next(line for line in map_source.splitlines() if line.startswith("  " + name + ":"))
                    for name in ("DisplayWidth", "DisplayHeight", "SharedTextPointers", "MainScreenFormPtr", "OverviewMapFormPtr", "SharedBitmapSlots")]
        start = map_source.index("  MapDirectory:")
        end = map_source.index("\n", map_source.index("  GraphicResources:", start))
        globals_.append(map_source[start:end])
        graphic_type = "  PGraphicPositionTable = Pointer;\n  PGroundPositionTable = Pointer;\n" + re.search(r"(?ms)^  TGraphicResourceStateView = packed record.*?^  end;", map_source)[0]
        start = map_source.index("  TSharedBitmapSlots =")
        end = map_source.index("\n  end;", start) + len("\n  end;")
        text_start = map_source.index("  PShortString = ^string;")
        text_end = map_source.index("\n  end;", map_source.index("  TSharedTextPointerView = packed record")) + len("\n  end;")
        sound_consts = "\n".join(line for line in map_source.splitlines()
                                 if re.match(r"  (?:Sound\w+|ModeButton\w+|MapTool\w+|SharedBitmap(?:Close|Button|List|Scroll)\w*|Locale\w+|CommonMenuCaptionCount|CommonCaption\w+|KeyConsumed) = ", line))
        (work / "MAP.PAS").write_text("unit MAP;interface\nuses WinTypes,Graphics,Forms;\nconst\n" + sound_consts + "\ntype\n" + graphic_type + "\n" + map_source[start:end]
                                      + "\n" + map_source[text_start:text_end]
                                      + "\nvar\n" + "\n".join(globals_)
                                      + "\nimplementation\nend.\n")
        (work / 'SCHIRM.PAS').write_text(
            "unit SCHIRM;{$F+}interface\nuses Classes,Controls;\ntype THauptschirm=class(TObject)\n"
            " procedure FormKeyDown(Sender:TObject;var Key:Word;Shift:TShiftState);end;\n"
            "implementation\nprocedure THauptschirm.FormKeyDown(Sender:TObject;var Key:Word;"
            "Shift:TShiftState);begin end;\nend.\n")
        for unit, name in (("MODEBAR", "DeactivateModeButton"), ("WAVEFX", "PlaySoundEffect")):
            dependency = (ROOT / "src/main" / (unit + ".PAS")).read_text()
            declaration = next(line for line in dependency.splitlines() if line.startswith("procedure " + name + "("))
            (work / (unit + ".PAS")).write_text("unit " + unit + ";interface\nuses Classes,Controls,Forms;\n"
                                                 + declaration + "\nimplementation\n" + declaration + "begin end;\nend.\n")
        daten_source = (ROOT / "src/main/DATEN.PAS").read_text()
        captions = daten_source[daten_source.index("const\n{$IFDEF EXPANDED}"):daten_source.index("  ContextHintCount =")]
        (work / "DATEN.PAS").write_text("unit DATEN;interface\nuses Classes,Controls,Forms;\n" + captions + "\nimplementation\nend.\n")
        program = work / "PROBE.DPR"
        program.write_text("program PROBE; uses BMATCHU,Controls,MAP; var Key:Word; begin\nProbeForm.GetOverviewVerticalThumbY;\n"
                           "ProbeForm.OverviewVerticalThumbYToScrollValue(0);\nProbeForm.NSScrollbildMouseMove(nil,[],0,0);\n"
                           "ProbeForm.UeberschriftbildMouseMove(nil,[],0,0);\nProbeForm.OverviewHorizontalThumbXToScrollValue(0);\n"
                           "ProbeForm.GetOverviewHorizontalThumbX;\nProbeForm.MenubildMouseMove(nil,[],0,0);\n"
                           "ProbeForm.DrawOverviewCloseCaption;\nProbeForm.NSScrollBildMouseUp(nil,mbLeft,[],0,0);\nProbeForm.FormKeyDown(nil,Key,[]);\nProbeForm.UmschaltbildMouseDown(nil,mbLeft,[],0,0);\nProbeForm.UmschaltbildMouseUp(nil,mbLeft,[],0,0);\nProbeForm.SelectOverviewLayer(16);\nProbeForm.SetOverviewImageBounds(nil,0);\nProbeForm.ReleaseOverviewWindowAssets;\nProbeForm.CopyOverviewImageBackground(ProbeForm.Umschaltbild,0,ProbeForm.MapTileAtlas);\nProbeForm.InitializeOverviewHorizontalScroll(-4,123,7);\nProbeForm.LayoutOverviewControls;\nif ProbeForm.HitTestOverviewControl(0,0,1)<>0 then ProbeForm.PressedControl:=1;\nProbeForm.MenubildMouseUp(nil,mbLeft,[],0,0);\nProbeForm.UeberschriftbildMouseDown(nil,mbLeft,[],0,0);\nProbeForm.NSScrollBildMouseDown(nil,mbLeft,[],0,0);\nInspectOwners(MAP.MapDirectory,MAP.SharedButtonBitmaps[1],MAP.OverviewMapFormPtr,\nMAP.DisplayWidth,MAP.SharedBitmapSlots,MAP.SharedBitmapSlots.UpPressedBitmap,\nMAP.SharedBitmapSlots.DownPressedBitmap);\nend.\n")
        result = compile_ne(program, workdir=work / "compiler", timeout=COMPILER_TIMEOUT, extra_args=("-$S-",))
        image = decompile.Image(result.exe_path)
        built = image.segments[0]
        functions = decompile.discover(built, [])
        original = decompile.Image(ORIGINAL)
        targets = decompile.internal_call_address_targets(image)
        probe_sites = [site for (seg, site), target in targets.items() if seg == 0
                       and image.segments[target[0]].data[target[1]:target[1] + 7] == bytes.fromhex("5589e5c9ca1c00")]
        self.assertEqual(len(probe_sites), 1)
        site = probe_sites[0]
        caller = next(f for f in functions if f.offset <= site < f.offset + f.size)
        instructions = list(decompile.engine().disasm(built.data[caller.offset:site], caller.offset))
        owner_addresses = [i.operands[1].imm for i in instructions if i.mnemonic == "mov" and i.op_str.startswith("di, 0x")][-7:]
        self.assertEqual(len(owner_addresses), 7)
        self.assertEqual(owner_addresses[1] - owner_addresses[0], 1024)
        self.assertEqual(owner_addresses[5] - owner_addresses[4], 62)
        self.assertEqual(owner_addresses[6] - owner_addresses[4], 66)
        self.assertEqual(owner_addresses[6] + 4 - owner_addresses[4], 70)
        matched_offsets = {}
        for name, offset, size in cases:
            with self.subTest(name=name):
                native = original.segments[23].data[offset:offset + size]
                calls = [i for i in decompile.engine().disasm(native, 0) if i.mnemonic in ("lcall", "call")]
                self.assertEqual(len(calls), {0x02E9: 1, 0x1E96: 3, 0x1F52: 3, 0x26A8: 3, 0x25CB: 3,
                                             0x2421: 2, 0x3C9B: 7, 0x2E01: 2, 0x2869: 3, 0x3EEE: 1, 0x31F8: 5, 0x24A1: 7, 0x4C59: 3, 0x1A6E: 16, 0x1E25: 2, 0x303E: 10, 0x3F7F: 4, 0x4C95: 17, 0x1C74: 9, 0x1D21: 12, 0x3363: 4, 0x4B29: 19, 0x346A: 5, 0x257F: 1, 0x1E4A: 1, 0x3553: 19, 0x2E99: 16, 0x3AC3: 18, 0x200E: 9, 0x20A5: 2, 0x20F2: 3, 0x222B: 28}[offset])
                excluded = {j for i in calls for j in range(i.address + 1, i.address + i.size)}
                globals_ = [i for i in decompile.engine().disasm(native, 0) if i.disp in (0x54FC, 0x54FE, 0x734E, 0x6532, 0x54BC, 0x723A, 0x6016, 0x6022, 0x6026)]
                excluded |= {j for i in globals_ for j in range(i.address + i.disp_offset,
                                                               i.address + i.disp_offset + i.disp_size)}
                dispatches = [i for i in decompile.engine().disasm(native, 0) if "cs:[" in i.op_str]
                excluded |= {j for i in dispatches for j in range(i.address + i.disp_offset,
                                                                  i.address + i.disp_offset + i.disp_size)}
                matches = []
                for function in functions:
                    if function.size != size:
                        continue
                    actual = built.data[function.offset:function.offset + size]
                    if all(a == b for i, (a, b) in enumerate(zip(actual, native)) if i not in excluded):
                        matches.append(function)
                self.assertEqual(len(matches), 1)
                matched_offsets[offset] = matches[0].offset
                if offset in (0x200E, 0x20A5, 0x20F2, 0x222B):
                    expected = {
                        0x200E: [(28, 0x56AC), (28, 0x1F2E), (27, 0xE60), (28, 0x1F2E), (23, 0x1E96), None, (23, 0x1E96), None, (29, 0x22C6)],
                        0x20A5: [(23, 0x31F8)] * 2,
                        0x20F2: [(23, 0x20A5), (23, 0x200E), (23, 0x1A6E)],
                        0x222B: ([(28, 0x56AC), (28, 0x1F2E), (27, 0xE60), (28, 0x1F2E), None, (29, 0x22C6), (20, 0x30B6), (23, 0x20F2), (23, 0x21C7)] * 2
                                 + [(23, 0x1E96), (23, 0x20F2), (20, 0x30B6), (23, 0x21C7), (23, 0x1E96), (23, 0x20F2), (20, 0x30B6), (23, 0x21C7), (23, 0x1E96), (20, 0x30B6)])
                    }[offset]
                    self.assertEqual(len(excluded), {0x200E: 38, 0x20A5: 8, 0x20F2: 12, 0x222B: 116}[offset])
                    native_targets = decompile.internal_call_address_targets(original)
                    targets = decompile.internal_call_address_targets(image)
                    for call, target in zip(calls, expected, strict=True):
                        if target:
                            self.assertEqual(native_targets[(23, offset + call.address)], target)
                            actual_target = targets[(0, matches[0].offset + call.address)]
                            if target[0] == 23 and target[1] != 0x21C7:
                                self.assertEqual(actual_target, (0, matched_offsets[target[1]]))
                            elif target == (23, 0x21C7):
                                self.assertEqual(image.segments[actual_target[0]].data[actual_target[1]:actual_target[1] + 7],
                                                 bytes.fromhex("5589e5c9ca0600"))
                            elif target == (29, 0x22C6):
                                self.assertEqual(image.segments[actual_target[0]].data[actual_target[1]:actual_target[1] + 19],
                                                 original.segments[29].data[0x22C6:0x22C6 + 19])
                    for instruction in globals_:
                        site = matches[0].offset + instruction.address + instruction.disp_offset
                        self.assertEqual(int.from_bytes(built.data[site:site + 2], "little"),
                                         owner_addresses[4] + instruction.disp - 0x5FE4)
                    imported_calls = [call for call, target in zip(calls, expected, strict=True) if target is None]
                    if imported_calls:
                        for candidate, seg, base in ((image, 0, matches[0].offset), (original, 23, offset)):
                            ne_offset, header = ne_loader.read_ne_header(candidate.data)
                            modules = ne_loader.parse_imports(candidate.data, ne_offset, header)
                            wanted = {base + call.address + 1: ("GDI", 34) for call in imported_calls}
                            imports = {}
                            for segment_index, address_type, relocation_type, site, module, ordinal in decompile.relocation_records(candidate):
                                if segment_index != seg or (address_type, relocation_type) != (3, 1):
                                    continue
                                seen = set()
                                while site != 0xFFFF and site not in seen:
                                    seen.add(site)
                                    if site in wanted:
                                        imports[site] = (modules[module - 1].module, ordinal)
                                    site = int.from_bytes(candidate.segments[seg].data[site:site + 2], "little")
                            self.assertEqual(imports, wanted)
                if offset == 0x3AC3:
                    self.assertEqual(len(excluded), 80)
                    native_targets = decompile.internal_call_address_targets(original)
                    targets = decompile.internal_call_address_targets(image)
                    expected = [(28, 0x56AC), (28, 0x1F2E), (27, 0xE60), (28, 0x1F2E), None,
                                (29, 0x22C6), (20, 0x30B6), (28, 0x56AC), (28, 0x1F2E),
                                (28, 0x56AC), (28, 0x1F2E), (27, 0xE60), (28, 0x1F2E), None,
                                (29, 0x22C6), (20, 0x30B6), None, (30, 0x2E58)]
                    for call, target in zip(calls, expected, strict=True):
                        if target:
                            self.assertEqual(native_targets[(23, offset + call.address)], target)
                        if target == (29, 0x22C6):
                            actual_target = targets[(0, matches[0].offset + call.address)]
                            self.assertEqual(image.segments[actual_target[0]].data[actual_target[1]:actual_target[1] + 19],
                                             original.segments[29].data[0x22C6:0x22C6 + 19])
                    for instruction in globals_:
                        site = matches[0].offset + instruction.address + instruction.disp_offset
                        self.assertEqual(int.from_bytes(built.data[site:site + 2], "little"),
                                         owner_addresses[1 if instruction.disp == 0x54BC else 2])
                    client = targets[(0, matches[0].offset + calls[-1].address)]
                    native_client = original.segments[30].data[0x2E58:0x2E58 + 40]
                    actual_client = image.segments[client[0]].data[client[1]:client[1] + 40]
                    client_calls = [i for i in decompile.engine().disasm(native_client, 0) if i.mnemonic == "lcall"]
                    self.assertEqual(len(client_calls), 1)
                    masked = set(range(client_calls[0].address + 1, client_calls[0].address + 5))
                    self.assertTrue(all(a == b for j, (a, b) in enumerate(zip(actual_client, native_client)) if j not in masked))
                    for candidate, seg, base in ((image, 0, matches[0].offset), (original, 23, offset)):
                        ne_offset, header = ne_loader.read_ne_header(candidate.data)
                        modules = ne_loader.parse_imports(candidate.data, ne_offset, header)
                        wanted = {base + calls[n].address + 1: expected_import
                                  for n, expected_import in ((4, ("GDI", 34)), (13, ("GDI", 34)), (16, ("USER", 17)))}
                        imports = {}
                        for segment_index, address_type, relocation_type, site, module, ordinal in decompile.relocation_records(candidate):
                            if segment_index != seg or (address_type, relocation_type) != (3, 1):
                                continue
                            seen = set()
                            while site != 0xFFFF and site not in seen:
                                seen.add(site)
                                if site in wanted:
                                    imports[site] = (modules[module - 1].module, ordinal)
                                site = int.from_bytes(candidate.segments[seg].data[site:site + 2], "little")
                        self.assertEqual(imports, wanted)
                    base_client = targets[(client[0], client[1] + client_calls[0].address)]
                    native_base = original.segments[29].data[0x1919:0x1919 + 38]
                    actual_base = image.segments[base_client[0]].data[base_client[1]:base_client[1] + 38]
                    masked = {j for i in decompile.engine().disasm(native_base, 0) if i.mnemonic == "lcall"
                              for j in range(i.address + 1, i.address + 5)}
                    self.assertEqual(len(masked), 12)
                    self.assertTrue(all(a == b for j, (a, b) in enumerate(zip(actual_base, native_base)) if j not in masked))
                if offset == 0x2E99:
                    self.assertEqual(len(excluded), 64)
                    native_targets = decompile.internal_call_address_targets(original)
                    targets = decompile.internal_call_address_targets(image)
                    expected = [(23, 0x31F8), (23, 0x31F8), (29, 0x22C6),
                                (23, 0x31F8), (23, 0x31F8), (29, 0x22C6),
                                (23, 0x02E9), (23, 0x303E), (23, 0x31F8), (23, 0x31F8),
                                (23, 0x3EEE), (29, 0x22C6), (20, 0x30B6), (23, 0x02E9),
                                (23, 0x3F7F), (23, 0x2971)]
                    self.assertEqual([native_targets[(23, offset + call.address)] for call in calls], expected)
                    for call, (seg, entry) in zip(calls, expected, strict=True):
                        target = targets[(0, matches[0].offset + call.address)]
                        if seg == 23 and entry != 0x2971:
                            self.assertEqual(target, (0, matched_offsets[entry]))
                        elif seg == 29:
                            self.assertEqual(image.segments[target[0]].data[target[1]:target[1] + 19],
                                             original.segments[29].data[entry:entry + 19])
                        elif entry == 0x2971:
                            self.assertEqual(image.segments[target[0]].data[target[1]:target[1] + 7],
                                             bytes.fromhex("5589e5c9ca0400"))
                if offset == 0x02E9:
                    self.assertEqual(len(excluded), 4)
                    native_targets = decompile.internal_call_address_targets(original)
                    self.assertEqual(native_targets[(23, offset + calls[0].address)], (6, 0x1517))
                    targets = decompile.internal_call_address_targets(image)
                    target = targets[(0, matches[0].offset + calls[0].address)]
                    self.assertEqual(image.segments[target[0]].data[target[1]:target[1] + 53],
                                     original.segments[6].data[0x1517:0x1517 + 53])
                if offset == 0x3553:
                    self.assertEqual(len(excluded), 76)
                    native_targets = decompile.internal_call_address_targets(original)
                    targets = decompile.internal_call_address_targets(image)
                    expected = [(23, 0x3363)] * 5 + [(6, 0xF53)] * 2 + [(23, 0x1E4A), (23, 0x257F)]
                    expected += [(23, 0x346A)] * 8 + [(23, 0x3EEE), (6, 0x23D3)]
                    self.assertEqual([native_targets[(23, offset + call.address)] for call in calls], expected)
                    for call, (seg, entry) in zip(calls, expected, strict=True):
                        if seg == 23:
                            self.assertEqual(targets[(0, matches[0].offset + call.address)], (0, matched_offsets[entry]))
                        elif entry == 0xF53:
                            target = targets[(0, matches[0].offset + call.address)]
                            self.assertEqual(image.segments[target[0]].data[target[1]:target[1] + 58],
                                             original.segments[6].data[0xF53:0xF53 + 58])
                if offset == 0x1E4A:
                    self.assertEqual(len(excluded), 4)
                    native_targets = decompile.internal_call_address_targets(original)
                    self.assertEqual(native_targets[(23, offset + calls[0].address)], (23, 0x200E))
                if offset == 0x257F:
                    self.assertEqual(len(excluded), 4)
                    native_targets = decompile.internal_call_address_targets(original)
                    self.assertEqual(native_targets[(23, offset + calls[0].address)], (23, 0x2785))
                if offset == 0x346A:
                    self.assertEqual(len(excluded), 20)
                    native_targets = decompile.internal_call_address_targets(original)
                    self.assertEqual([native_targets[(23, offset + call.address)] for call in calls[:4]],
                                     [(27, 0xE60), (28, 0x1F2E), (28, 0x56AC), (28, 0x1F2E)])
                    for candidate, seg, base in ((image, 0, matches[0].offset), (original, 23, offset)):
                        ne_offset, header = ne_loader.read_ne_header(candidate.data)
                        modules = ne_loader.parse_imports(candidate.data, ne_offset, header)
                        imports = []
                        for segment_index, address_type, relocation_type, site, module, ordinal in decompile.relocation_records(candidate):
                            if segment_index != seg or (address_type, relocation_type) != (3, 1):
                                continue
                            seen = set()
                            while site != 0xFFFF and site not in seen:
                                seen.add(site)
                                if site == base + calls[-1].address + 1:
                                    imports.append((modules[module - 1].module, ordinal))
                                site = int.from_bytes(candidate.segments[seg].data[site:site + 2], "little")
                        self.assertEqual(imports, [("GDI", 34)])
                if offset == 0x4B29:
                    self.assertEqual(len(excluded), 76)
                    native_targets = decompile.internal_call_address_targets(original)
                    self.assertEqual([native_targets[(23, offset + call.address)] for call in calls],
                                     [(30, 0x56CE)] + [(33, 0x20C4)] * 15 + [(33, 0x19C)] * 3)
                    targets = decompile.internal_call_address_targets(image)
                    for call in calls[1:16]:
                        target = targets[(0, matches[0].offset + call.address)]
                        self.assertEqual(image.segments[target[0]].data[target[1]:target[1] + 27],
                                         original.segments[33].data[0x20C4:0x20C4 + 27])
                    for call in calls[16:]:
                        target = targets[(0, matches[0].offset + call.address)]
                        native_heap = original.segments[33].data[0x19C:0x19C + 32]
                        actual_heap = image.segments[target[0]].data[target[1]:target[1] + 32]
                        relative = {j for i in decompile.engine().disasm(native_heap, 0) if i.mnemonic in ("call", "jmp")
                                    for j in range(i.address + 1, i.address + i.size)}
                        self.assertEqual(len(relative), 4)
                        self.assertTrue(all(a == b for j, (a, b) in enumerate(zip(actual_heap, native_heap)) if j not in relative))
                    target = targets[(0, matches[0].offset + calls[0].address)]
                    native_hide = original.segments[30].data[0x56CE:0x56CE + 19]
                    actual_hide = image.segments[target[0]].data[target[1]:target[1] + 19]
                    hide_calls = [i for i in decompile.engine().disasm(native_hide, 0) if i.mnemonic == "lcall"]
                    self.assertEqual(len(hide_calls), 1)
                    masked = set(range(hide_calls[0].address + 1, hide_calls[0].address + 5))
                    self.assertTrue(all(a == b for j, (a, b) in enumerate(zip(actual_hide, native_hide)) if j not in masked))
                    setter = targets[(target[0], target[1] + hide_calls[0].address)]
                    native_setter = original.segments[30].data[0x2E80:0x2E80 + 57]
                    actual_setter = image.segments[setter[0]].data[setter[1]:setter[1] + 57]
                    masked = {j for i in decompile.engine().disasm(native_setter, 0) if i.mnemonic == "lcall" and i.bytes[0] == 0x9A
                              for j in range(i.address + 1, i.address + 5)}
                    self.assertEqual(len(masked), 4)
                    self.assertTrue(all(a == b for j, (a, b) in enumerate(zip(actual_setter, native_setter)) if j not in masked))
                if offset == 0x3363:
                    self.assertEqual(len(excluded), 16)
                    native_targets = decompile.internal_call_address_targets(original)
                    targets = decompile.internal_call_address_targets(image)
                    expected = ((29, 0x17BF), (29, 0x17E1), (29, 0x177B), (29, 0x179D))
                    self.assertEqual([native_targets[(23, offset + call.address)] for call in calls], list(expected))
                    for call, (seg, entry) in zip(calls, expected, strict=True):
                        target = targets[(0, matches[0].offset + call.address)]
                        self.assertEqual(image.segments[target[0]].data[target[1]:target[1] + 34],
                                         original.segments[seg].data[entry:entry + 34])
                if offset == 0x1D21:
                    self.assertEqual(len(excluded), 48)
                    native_targets = decompile.internal_call_address_targets(original)
                    self.assertEqual([native_targets.get((23, offset + call.address)) for call in calls],
                                     [(6, 0x1517), (23, 0x1A49), (29, 0x22C6),
                                      (28, 0x56AC), (28, 0x1F2E), (28, 0x56AC), (28, 0x1F2E),
                                      (27, 0xE60), (28, 0x1F2E), None, (29, 0x22C6), (20, 0x30B6)])
                    targets = decompile.internal_call_address_targets(image)
                    for index, native_segment, entry, length in ((0, 6, 0x1517, 53), (2, 29, 0x22C6, 19),
                                                                  (10, 29, 0x22C6, 19)):
                        target = targets[(0, matches[0].offset + calls[index].address)]
                        self.assertEqual(image.segments[target[0]].data[target[1]:target[1] + length],
                                         original.segments[native_segment].data[entry:entry + length])
                if offset == 0x1C74:
                    self.assertEqual(len(excluded), 36)
                    native_targets = decompile.internal_call_address_targets(original)
                    self.assertEqual([native_targets.get((23, offset + call.address)) for call in calls],
                                     [(28, 0x56AC), (28, 0x1F2E)] * 2 + [(27, 0xE60), (28, 0x1F2E),
                                       None, (29, 0x22C6), (20, 0x30B6)])
                    target = decompile.internal_call_address_targets(image)[(0, matches[0].offset + calls[-2].address)]
                    self.assertEqual(image.segments[target[0]].data[target[1]:target[1] + 19],
                                     original.segments[29].data[0x22C6:0x22C6 + 19])
                if offset == 0x4C95:
                    self.assertEqual(len(excluded), 56)
                    actual = built.data[matches[0].offset:matches[0].offset + size]
                    near = [i for i in calls if i.mnemonic == "call"]
                    self.assertEqual(len(near), 8)
                    destinations = {matches[0].offset + i.address + i.size
                                    + int.from_bytes(actual[i.address + 1:i.address + i.size], "little", signed=True)
                                    for i in near}
                    self.assertEqual(len(destinations), 1)
                    self.assertEqual(destinations.pop(), matches[0].offset - 60)
                    self.assertTrue(all((i.operands[0].imm & 0xFFFF) == ((0x4C59 - offset) & 0xFFFF) for i in near))
                    self.assertEqual(len(globals_), 2)
                    bindings = {int.from_bytes(actual[i.address + i.disp_offset:
                                                      i.address + i.disp_offset + i.disp_size], "little") for i in globals_}
                    self.assertEqual(len(bindings), 1)
                    compiled_targets = decompile.internal_call_address_targets(image)
                    far = [call for call in calls if call.mnemonic == "lcall"]
                    for call, entry in zip(far[:6] + far[8:], [0x303E] * 5 + [0x3F7F] * 2, strict=True):
                        self.assertEqual(compiled_targets[(0, matches[0].offset + call.address)], (0, matched_offsets[entry]))
                    native_targets = decompile.internal_call_address_targets(original)
                    self.assertEqual([native_targets[(23, offset + call.address)] for call in calls if call.mnemonic == "lcall"],
                                     [(23, 0x303E)] * 5 + [(23, 0x3F7F), (29, 0x201C), (4, 0x2E09), (23, 0x3F7F)])
                if offset == 0x303E:
                    self.assertEqual(len(excluded), 42)
                    self.assertEqual(len(dispatches), 1)
                    instruction = dispatches[0]
                    site = instruction.address + instruction.disp_offset
                    actual = built.data[matches[0].offset:matches[0].offset + size]
                    table = int.from_bytes(actual[site:site + 2], "little")
                    self.assertEqual(table, matches[0].offset - 10)
                    for index in range(5):
                        native_entry = int.from_bytes(original.segments[23].data[0x3034 + index * 2:0x3036 + index * 2], "little")
                        actual_entry = int.from_bytes(built.data[table + index * 2:table + index * 2 + 2], "little")
                        self.assertEqual(actual_entry - matches[0].offset, native_entry - offset)
                    native_targets = decompile.internal_call_address_targets(original)
                    self.assertEqual([native_targets.get((23, offset + call.address)) for call in calls],
                                     [(23, 0x31F8)] * 2 + [(28, 0x56AC), (28, 0x1F2E), (27, 0xE60),
                                       (28, 0x1F2E), None, (29, 0x22C6), (23, 0x1A49), (29, 0x22C6)])
                    targets = decompile.internal_call_address_targets(image)
                    for call in (calls[7], calls[9]):
                        target = targets[(0, matches[0].offset + call.address)]
                        self.assertEqual(image.segments[target[0]].data[target[1]:target[1] + 19],
                                         original.segments[29].data[0x22C6:0x22C6 + 19])
                if offset == 0x4C59:
                    self.assertEqual(len(excluded), 12)
                    native_targets = decompile.internal_call_address_targets(original)
                    self.assertEqual([native_targets[(23, offset + call.address)] for call in calls],
                                     [(23, 0x1A6E), (23, 0x1E25), (29, 0x22C6)])
                    target = decompile.internal_call_address_targets(image)[(0, matches[0].offset + calls[-1].address)]
                    self.assertEqual(image.segments[target[0]].data[target[1]:target[1] + 19],
                                     original.segments[29].data[0x22C6:0x22C6 + 19])
                if offset == 0x24A1:
                    self.assertEqual(len(excluded), 28)
                    targets = decompile.internal_call_address_targets(image)
                    native_targets = decompile.internal_call_address_targets(original)
                    expected = ((23, 0x31F8), (23, 0x31F8), (29, 0x22C6),
                                (23, 0x31F8), (23, 0x31F8), (29, 0x22C6), (23, 0x21FA))
                    for call, target in zip(calls, expected, strict=True):
                        self.assertEqual(native_targets[(23, offset + call.address)], target)
                        if target == (29, 0x22C6):
                            actual_target = targets[(0, matches[0].offset + call.address)]
                            self.assertEqual(image.segments[actual_target[0]].data[actual_target[1]:actual_target[1] + 19],
                                             original.segments[29].data[0x22C6:0x22C6 + 19])
                        elif target == (23, 0x31F8):
                            actual_target = targets[(0, matches[0].offset + call.address)]
                            candidate = image.segments[actual_target[0]].data[actual_target[1]:actual_target[1] + 363]
                            reference = original.segments[23].data[0x31F8:0x31F8 + 363]
                            masked = {j for i in decompile.engine().disasm(reference, 0) if i.mnemonic == "lcall"
                                      for j in range(i.address + 1, i.address + 5)}
                            self.assertEqual(len(masked), 20)
                            self.assertTrue(all(a == b for j, (a, b) in enumerate(zip(candidate, reference)) if j not in masked))
                if offset == 0x3EEE:
                    self.assertEqual(len(excluded), 6)
                    native_targets = decompile.internal_call_address_targets(original)
                    self.assertEqual(native_targets[(23, offset + calls[0].address)], (6, 0x23D3))
                if offset == 0x2E01:
                    targets = decompile.internal_call_address_targets(image)
                    native_targets = decompile.internal_call_address_targets(original)
                    for call, (entry, length) in zip(calls, ((0x26A8, 221), (0x2869, 114)), strict=True):
                        self.assertEqual(native_targets[(23, offset + call.address)], (23, entry))
                        target = targets[(0, matches[0].offset + call.address)]
                        native_callee = original.segments[23].data[entry:entry + length]
                        actual_callee = image.segments[target[0]].data[target[1]:target[1] + length]
                        self.assertEqual(len(actual_callee), length)
                        callee_excluded = {j for i in decompile.engine().disasm(native_callee, 0) if i.mnemonic == "lcall"
                                           for j in range(i.address + 1, i.address + 5)}
                        self.assertEqual(len(callee_excluded), 12)
                        self.assertTrue(all(a == b for j, (a, b) in enumerate(zip(actual_callee, native_callee))
                                            if j not in callee_excluded))
                if offset in (0x26A8, 0x25CB):
                    targets = decompile.internal_call_address_targets(image)
                    cpu_deltas = set()
                    for call, (entry, length) in zip(calls, ((0x14A4, 61), (0x14A4, 61), (0x14E1, 166)), strict=True):
                        target = targets[(0, matches[0].offset + call.address)]
                        native_callee = original.segments[33].data[entry:entry + length]
                        actual_callee = image.segments[target[0]].data[target[1]:target[1] + length]
                        self.assertEqual(len(actual_callee), length)
                        runtime_excluded = set()
                        for instruction in decompile.engine().disasm(native_callee, entry):
                            start = instruction.address - entry
                            if instruction.disp == 0x4A14:
                                site = start + instruction.disp_offset
                                runtime_excluded.update(range(site, site + 2))
                                cpu_deltas.add((int.from_bytes(actual_callee[site:site + 2], "little") - 0x4A14) & 0xFFFF)
                            elif instruction.mnemonic == "jmp" and instruction.operands[0].imm == 0x60:
                                runtime_excluded.update(range(start + 1, start + instruction.size))
                        self.assertEqual(len(runtime_excluded), 2 if length == 61 else 4)
                        self.assertTrue(all(a == b for j, (a, b) in enumerate(zip(actual_callee, native_callee))
                                            if j not in runtime_excluded))
                    self.assertEqual(len(cpu_deltas), 1)
                if offset != 0x3C9B:
                    continue
                self.assertEqual(len(excluded), 32)
                actual = built.data[matches[0].offset:matches[0].offset + size]
                self.assertEqual(len({(int.from_bytes(actual[i.address + i.disp_offset:
                                                             i.address + i.disp_offset + i.disp_size], "little")
                                       - i.disp) & 0xFFFF for i in globals_}), 1)
                targets = decompile.internal_call_address_targets(image)
                expected = ((6, 0xF19, 58), (6, 0xF53, 58), (29, 0x177B, 34),
                            (6, 0xF19, 58), (6, 0xF53, 58), (29, 0x179D, 34))
                for call, (seg, entry, length) in zip(calls[1:], expected, strict=True):
                    target = targets[(0, matches[0].offset + call.address)]
                    self.assertEqual(image.segments[target[0]].data[target[1]:target[1] + length],
                                     original.segments[seg].data[entry:entry + length])
                ne_offset, header = ne_loader.read_ne_header(image.data)
                modules = ne_loader.parse_imports(image.data, ne_offset, header)
                imports = []
                for seg, address_type, relocation_type, site, module, ordinal in decompile.relocation_records(image):
                    if seg != 0 or (address_type, relocation_type) != (3, 1):
                        continue
                    seen = set()
                    while site != 0xFFFF and site not in seen:
                        seen.add(site)
                        if site == matches[0].offset + calls[0].address + 1:
                            imports.append((modules[module - 1].module, ordinal))
                        site = int.from_bytes(built.data[site:site + 2], "little")
                self.assertEqual(imports, [("USER", 17)])
