"""Check map dragging and its actual providers against the logical geometry owner."""

import shutil
import tomllib
import unittest
from pathlib import Path

import decompile
from native_test_data import flat_data_references
import gen_data
from rebrew.compiler.delphi16 import compile_ne
from rebrew.formats import ne_loader

ROOT = Path(__file__).resolve().parent.parent
ORIGINAL = ROOT / "original/holiday.exe"
TIMEOUT = tomllib.loads((ROOT / "rebrew-project.toml").read_text())["compiler"]["timeout"]


@unittest.skipUnless(ORIGINAL.is_file() and shutil.which("docker"), "native image and Docker required")
class OverviewGeometryTest(unittest.TestCase):
    def test_map_drag_and_logical_geometry(self):
        source = flat_data_references((ROOT / "src/main/UEMAP2.PAS").read_text())
        records = []
        for name in ("TOverviewMapImageBounds", "TOverviewWindowView", "TOverviewFormState", "TMainViewportProjectionView", "TOverviewOutlineGeometry"):
            start = source.index("  " + name + " = packed record")
            records.append(source[start:source.index("\n  end;", start) + 7])
        start = source.index("  TUebersichtsmap2 = class(TForm)")
        form = source[start:source.index("\n  private", start)]
        method = "TUebersichtsmap2.MapBildMouseMove"
        start = source.index("procedure " + method + "(", source.index("\nimplementation\n"))
        callback = source[start:source.index("\nend;", start) + 5]
        start = source.index("procedure TUebersichtsmap2.MapBildMouseDown(", source.index("\nimplementation\n"))
        press = source[start:source.index("\nend;", start) + 5]
        bodies, declarations = [], []
        for name in ("DrawOverviewViewportOutline", "EraseOverviewViewportOutline", "SyncOverviewScrollThumbs"):
            declarations.append(next(line for line in source.splitlines() if line.startswith("procedure " + name + "(")))
            start = source.index("procedure " + name + "(", source.index("\nimplementation\n"))
            bodies.append(source[start:source.index("\nend;", start) + 5])
        helper = next(line for line in source.splitlines() if line.startswith("procedure DrawOverviewPixels("))
        other_helpers = [next(line for line in source.splitlines() if line.startswith("procedure " + name + "("))
                         for name in ("PanOverviewMap", "SetOverviewVerticalThumb", "SetOverviewHorizontalThumb")]
        method_decl = callback[:callback.index(");") + 2].replace("TUebersichtsmap2.", "")
        method_decl += "\n" + press[:press.index(");") + 2].replace("TUebersichtsmap2.", "")
        grid = "\n".join(next(line for line in source.splitlines() if line.startswith("  " + name + " ="))
                         for name in ("TOverviewControlBounds", "TOverviewLayoutBounds", "POverviewLayoutBounds"))
        outline = next(line for line in source.splitlines() if line.startswith("  OutlineGeometry: "))
        work = ROOT / ".scratch/overview-geometry-test"
        work.mkdir(parents=True, exist_ok=True)
        (work / "BMATCHU.PAS").write_text(
            "unit BMATCHU;{$F+}interface\nuses WinTypes,Forms,Graphics,ExtCtrls,Controls,Classes;\ntype\n"
            "TThing23=TObject;POverviewLayerAtlasBounds=Pointer;\n" + grid + "\n" + "\n".join(records)
            + "\nPOverviewMapImageBounds=^TOverviewMapImageBounds;PMainViewportProjectionView=^TMainViewportProjectionView;\nPOverviewWindowView=^TOverviewWindowView;\n" + form
            + "\nprivate State:TOverviewFormState;\npublic " + method_decl + "\nend;\n"
            + "\n".join(declarations + [helper] + other_helpers)
            + "\nprocedure Inspect(var A,B,C,D,E);\nvar ProbeForm:TUebersichtsmap2;\nimplementation\nuses DataVal,MAP,WinProcs,SCHIRM;\nvar\n" + outline + "\n"
            "procedure Inspect(var A,B,C,D,E);begin end;\n" + helper + "begin end;\n"
            + "\n".join(h + "begin end;" for h in other_helpers) + "\n"
            + "\n".join(bodies + [callback, press]) + "\nend.\n")
        # POverviewMapImageBounds is needed before TOverviewWindowView; preserve its declaration order.
        p = work / "BMATCHU.PAS"
        text = p.read_text().replace("\nPOverviewMapImageBounds=^TOverviewMapImageBounds;PMainViewportProjectionView", "\nPMainViewportProjectionView")
        first_end = text.index("\n  end;", text.index("  TOverviewMapImageBounds =")) + 7
        p.write_text(text[:first_end] + "\nPOverviewMapImageBounds=^TOverviewMapImageBounds;" + text[first_end:])
        # Isolated probe reads only these byte views, never VMTs.
        native_data = decompile.Image(ORIGINAL).data_segment()
        constants = gen_data._decl("Data3C00", native_data.at(0x3C00, 512))
        predicate = int.from_bytes(native_data.at(0x7C, 1), 'little', signed=True)
        constants += f"\nMapFacing: ShortInt = {predicate};"
        (work / "DATAVAL.PAS").write_text("unit DataVal;interface\nconst\n" + constants
                                          + "\nimplementation\nend.\n")
        (work / "MAP.PAS").write_text("unit MAP;interface\nconst LastMapTileIndex=250;\nvar MainScreenFormPtr,OverviewMapFormPtr:Pointer;\nimplementation\nend.\n")
        datwin = (ROOT / 'src/main/SCHIRM.PAS').read_text()
        state_types = []
        for name in ("TMapPanAnchor", "TMainWindowStateView"):
            start = datwin.index("  " + name + " = packed record")
            state_types.append(datwin[start:datwin.index("\n  end;", start) + 7])
            if name != "TMainWindowStateView":
                state_types.append("P" + name[1:] + "=^" + name + ";")
        (work / 'SCHIRM.PAS').write_text("unit SCHIRM;interface\ntype\n" + "\n".join(state_types)
                                         + "\nprocedure RefreshMainMapScrollbars(var Window:TMainWindowStateView);"
                                         "procedure RedrawMainMap(A0:Pointer);\nimplementation\n"
                                         "procedure RefreshMainMapScrollbars;begin end;procedure RedrawMainMap;begin end;end.\n")
        program = work / "PROBE.DPR"
        program.write_text("program PROBE;uses BMATCHU,DataVal,MAP,Controls;begin\n"
                           "Inspect(DataVal.Data3C00,DataVal.MapFacing,MAP.MainScreenFormPtr,DataVal.Data3C00[$180],MAP.OverviewMapFormPtr);\n"
                           "ProbeForm.MapBildMouseMove(nil,[],0,0);\nProbeForm.MapBildMouseDown(nil,mbLeft,[],0,0);end.\n")
        result = compile_ne(program, workdir=work / "compiler", timeout=TIMEOUT, extra_args=("-$S-",))
        image, original = decompile.Image(result.exe_path), decompile.Image(ORIGINAL)
        segment = image.segments[0]
        functions = decompile.discover(segment, [])
        targets = decompile.internal_call_address_targets(image)
        native_targets = decompile.internal_call_address_targets(original)
        sites = [site for (seg, site), target in targets.items() if seg == 0
                 and image.segments[target[0]].data[target[1]:target[1] + 7] == bytes.fromhex("5589e5c9ca1400")]
        self.assertEqual(len(sites), 1)
        caller = next(f for f in functions if f.offset <= sites[0] < f.offset + f.size)
        ins = list(decompile.engine().disasm(segment.data[caller.offset:sites[0]], caller.offset))
        addresses = [i.operands[1].imm for i in ins if i.mnemonic == "mov" and i.op_str.startswith("di, 0x")][-5:]
        self.assertEqual(len(addresses), 5)
        self.assertEqual(addresses[3] - addresses[0], 0x180)
        entries, call_rows = {}, {}
        for offset, size in ((0x1349, 316), (0x1485, 127), (0x1E25, 37), (0x39B1, 250), (0x37F5, 444)):
            native = original.segments[23].data[offset:offset + size]
            ins = list(decompile.engine().disasm(native, 0))
            calls = [i for i in ins if i.mnemonic == "lcall"]
            references = [i for i in ins if i.disp in (0x7C, 0x6532, 0x723A) or 0x3D80 <= i.disp <= 0x3D92]
            excluded = {j for i in calls for j in range(i.address + 1, i.address + 5)}
            excluded |= {j for i in references for j in range(i.address + i.disp_offset, i.address + i.disp_offset + i.disp_size)}
            matches = []
            for f in functions:
                if f.size == size:
                    actual = segment.data[f.offset:f.offset + size]
                    if all(a == b for j, (a, b) in enumerate(zip(actual, native)) if j not in excluded):
                        matches.append(f)
            self.assertEqual(len(matches), 1, (hex(offset), size, len(excluded)))
            entry = matches[0].offset
            entries[offset] = entry
            actual = segment.data[entry:entry + size]
            for i in references:
                expected = (addresses[1] if i.disp == 0x7C else addresses[2] if i.disp == 0x6532
                            else addresses[4] if i.disp == 0x723A else addresses[0] + i.disp - 0x3C00)
                site = i.address + i.disp_offset
                self.assertEqual(int.from_bytes(actual[site:site + 2], "little"), expected)
            call_rows[offset] = (calls, excluded)
        for offset, expected, mask_size in (
                (0x1349, [(27, 0xE60), (28, 0x1F2E), (28, 0x56AC), (28, 0x1F2E), None, None], 80),
                (0x1485, [(23, 0x16FA)], 24)):
            calls, excluded = call_rows[offset]
            self.assertEqual(len(excluded), mask_size)
            self.assertEqual([native_targets.get((23, offset + i.address)) for i in calls], expected)
        calls, _ = call_rows[0x1485]
        seg, offset = targets[(0, entries[0x1485] + calls[0].address)]
        self.assertEqual(image.segments[seg].data[offset:offset + 7], bytes.fromhex("5589e5c9ca0c00"))
        for candidate, source_seg, base in ((original, 23, 0x1349), (image, 0, entries[0x1349])):
            ne_offset, header = ne_loader.read_ne_header(candidate.data)
            modules = ne_loader.parse_imports(candidate.data, ne_offset, header)
            for call in call_rows[0x1349][0][-2:]:
                imports = []
                for seg, address_type, relocation_type, site, module, ordinal in decompile.relocation_records(candidate):
                    if seg != source_seg or (address_type, relocation_type) != (3, 1):
                        continue
                    seen = set()
                    while site != 0xFFFF and site not in seen:
                        seen.add(site)
                        if site == base + call.address + 1:
                            imports.append((modules[module - 1].module, ordinal))
                        site = int.from_bytes(candidate.segments[seg].data[site:site + 2], "little")
                self.assertEqual(imports, [("GDI", 34)])
        calls, excluded = call_rows[0x39B1]
        self.assertEqual(len(excluded), 44)
        self.assertEqual([native_targets[(23, 0x39B1 + i.address)] for i in calls],
                         [(23, 0x1485), (23, 0x1349), (29, 0x22C6), (4, 0x5A7), (4, 0x4B0)])
        destinations = [targets[(0, entries[0x39B1] + i.address)] for i in calls]
        self.assertEqual(destinations[:2], [(0, entries[0x1485]), (0, entries[0x1349])])
        seg, offset = destinations[2]
        self.assertEqual(image.segments[seg].data[offset:offset + 19], original.segments[29].data[0x22C6:0x22D9])
        for seg, offset in destinations[3:]:
            self.assertEqual(image.segments[seg].data[offset:offset + 7], bytes.fromhex("5589e5c9ca0400"))
        self.assertEqual(image.segments[-1].data[addresses[0]:addresses[0] + 512], original.segments[34].data[0x3C00:0x3E00])

        calls, excluded = call_rows[0x37F5]
        self.assertEqual(len(excluded), 64)
        expected_calls = [(23, 0x1485), (23, 0x1349), (29, 0x22C6), (4, 0x5A7), (4, 0x4B0),
                          None, (23, 0x1A6E), (23, 0x1E25), (29, 0x22C6)]
        self.assertEqual([native_targets.get((23, 0x37F5 + i.address)) for i in calls], expected_calls)
        actual_targets = [targets.get((0, entries[0x37F5] + i.address)) for i in calls]
        self.assertEqual(actual_targets[:5], destinations)
        self.assertEqual(actual_targets[7], (0, entries[0x1E25]))
        seg, offset = actual_targets[6]
        self.assertEqual(image.segments[seg].data[offset:offset + 7], bytes.fromhex("5589e5c9ca0800"))
        seg, offset = actual_targets[8]
        self.assertEqual(image.segments[seg].data[offset:offset + 19], original.segments[29].data[0x22C6:0x22D9])
        for candidate, source_seg, base in ((original, 23, 0x37F5), (image, 0, entries[0x37F5])):
            ne_offset, header = ne_loader.read_ne_header(candidate.data)
            modules = ne_loader.parse_imports(candidate.data, ne_offset, header)
            imports = []
            for seg, address_type, relocation_type, site, module, ordinal in decompile.relocation_records(candidate):
                if seg != source_seg or (address_type, relocation_type) != (3, 1):
                    continue
                seen = set()
                while site != 0xFFFF and site not in seen:
                    seen.add(site)
                    if site == base + calls[5].address + 1:
                        imports.append((modules[module - 1].module, ordinal))
                    site = int.from_bytes(candidate.segments[seg].data[site:site + 2], "little")
            self.assertEqual(imports, [("USER", 17)])
        calls, excluded = call_rows[0x1E25]
        self.assertEqual(len(excluded), 8)
        self.assertEqual([native_targets[(23, 0x1E25 + i.address)] for i in calls], [(23, 0x1E73), (23, 0x25A8)])
        for call in calls:
            seg, offset = targets[(0, entries[0x1E25] + call.address)]
            self.assertEqual(image.segments[seg].data[offset:offset + 7], bytes.fromhex("5589e5c9ca0600"))
