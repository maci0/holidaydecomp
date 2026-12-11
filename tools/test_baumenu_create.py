"""Check bitmap creation, VMT identity, file literals and the bounded path view."""

import re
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
class BaumenuCreateTest(unittest.TestCase):
    def test_complete_bitmap_loader_and_path_capacity(self):
        source = (ROOT / "src/main/BAUMENU.PAS").read_text()
        types = source[source.index("\ntype\n") + 1:source.index("function HitTestBuildMenuControl(")]
        start = source.index("procedure TBaumenue.FormCreate(", source.index("\nimplementation\n"))
        body = source[start:source.index("\nend;", start) + 5]
        declaration = "procedure FormCreate(Sender:TObject);"
        start = source.index("  TBaumenue = class(TForm)")
        # Cut before first visibility section. The probe restores needed members.
        form = source[start:start + re.search(r"\n  (?:public|private)\n", source[start:]).start()]
        state = next(line for line in source.splitlines() if "PrivateStateStorage:" in line)
        form += "\n  private\n" + state + "\n  public " + declaration + "\n  end;\n"
        work = ROOT / ".scratch/baumenu-create-test"
        work.mkdir(parents=True, exist_ok=True)
        (work / "BMATCHU.PAS").write_text("unit BMATCHU;{$F+}interface\nuses Forms,Graphics,ExtCtrls,Classes;\n"
                                          + types + form + "\nprocedure InspectPaths(var A,B,C,D,E,F,G,H);\n"
                                          + "var ProbeForm:TBaumenue;\nimplementation\nuses MAP;\n"
                                          + "procedure InspectPaths(var A,B,C,D,E,F,G,H);begin end;\n" + body + "\nend.\n")
        map_source = (ROOT / "src/main/MAP.PAS").read_text()
        names = ("GameDataPathHead", "GameDataPathTail", "TextFilesDirectory", "TextFilesPathTail", "MusicDirectoryStorage", "BitmapPathHead", "BitmapPathTail", "MapScenarioSoundPathStorage")
        declarations = [next(line for line in map_source.splitlines() if line.startswith("  " + name + ":")) for name in (*names, "GameDataDirectory", "BitmapDirectory")]
        (work / "MAP.PAS").write_text("unit MAP;interface\nvar\n" + "\n".join(declarations) + "\nimplementation\nend.\n")
        program = work / "PROBE.DPR"
        program.write_text("program PROBE;uses BMATCHU,MAP;begin\n"
                           "InspectPaths(BitmapPathHead,BitmapPathTail,MapScenarioSoundPathStorage,\n"
                           "  GameDataPathHead,GameDataPathTail,TextFilesDirectory,TextFilesPathTail,MusicDirectoryStorage);\n"
                           "ProbeForm.FormCreate(nil);\nend.\n")
        result = compile_ne(program, workdir=work / "compiler", timeout=TIMEOUT, extra_args=("-$S-",))
        image, original = decompile.Image(result.exe_path), decompile.Image(ORIGINAL)
        segment = image.segments[0]
        functions = decompile.discover(segment, [])
        targets = decompile.internal_call_address_targets(image)
        native_targets = decompile.internal_call_address_targets(original)
        probe_sites = [site for (seg, site), target in targets.items() if seg == 0
                       and image.segments[target[0]].data[target[1]:target[1] + 7] == bytes.fromhex("5589e5c9ca2000")]
        self.assertEqual(len(probe_sites), 1)
        caller = next(f for f in functions if f.offset <= probe_sites[0] < f.offset + f.size)
        instructions = list(decompile.engine().disasm(segment.data[caller.offset:probe_sites[0]], caller.offset))
        addresses = [i.operands[1].imm for i in instructions if i.mnemonic == "mov" and i.op_str.startswith("di, 0x")][-8:]
        self.assertEqual(len(addresses), 8)
        self.assertEqual(addresses[1] - addresses[0], 4)
        self.assertEqual(addresses[2] - addresses[0], 248)
        self.assertLessEqual(145, addresses[2] - addresses[0])
        self.assertEqual(addresses[4] - addresses[3], 2)
        self.assertEqual(addresses[5] - addresses[3], 146)
        self.assertEqual(addresses[6] - addresses[5], 23)
        self.assertEqual(addresses[7] - addresses[5], 24)

        native = original.segments[3].data[0x2D12:0x2FA2]
        instructions = list(decompile.engine().disasm(native, 0))
        calls = [i for i in instructions if i.mnemonic == "lcall" and i.bytes[0] == 0x9A]
        virtuals = [i for i in instructions if i.mnemonic == "lcall" and i.bytes[0] != 0x9A]
        vmt_offsets = [i for i in instructions if i.mnemonic == "mov" and i.op_str == "ax, 0x83f"]
        selectors = [i for i in instructions if i.mnemonic == "mov" and i.op_str.startswith("dx, 0x")]
        path_refs = [i for i in instructions if i.mnemonic == "mov" and i.op_str == "di, 0x4f98"]
        literal_refs = [i for i in instructions if i.mnemonic == "mov" and i.op_str.startswith("di, 0x") and i not in path_refs]
        self.assertEqual([len(group) for group in (calls, virtuals, vmt_offsets, selectors, path_refs, literal_refs)],
                         [27, 9, 9, 9, 9, 9])
        masked = {j for i in calls for j in range(i.address + 1, i.address + 5)}
        masked |= {j for i in vmt_offsets + selectors + path_refs + literal_refs for j in range(i.address + 1, i.address + 3)}
        self.assertEqual(len(masked), 180)
        matches = []
        for function in functions:
            if function.size != 656:
                continue
            actual = segment.data[function.offset:function.offset + 656]
            if all(a == b for j, (a, b) in enumerate(zip(actual, native)) if j not in masked):
                matches.append(function)
        self.assertEqual(len(matches), 1)
        entry = matches[0].offset
        self.assertEqual([native_targets[(3, 0x2D12 + call.address)] for call in calls],
                         [(28, 0x535A)] * 9 + [(33, 0x15CD), (33, 0x164C)] * 9)
        for instruction in path_refs:
            site = entry + instruction.address + 1
            self.assertEqual(int.from_bytes(segment.data[site:site + 2], "little"), addresses[0])
        files = ("backgras.BMP", "backsand.BMP", "bauwin1.BMP", "bauwin2.BMP", "bmbutpre.BMP",
                 "bmdrehbu.BMP", "bmdrbupr.BMP", "bmuppres.BMP", "bmdownpr.BMP")
        for instruction, name in zip(literal_refs, files, strict=True):
            native_offset = instruction.operands[1].imm
            actual_offset = int.from_bytes(segment.data[entry + instruction.address + 1:entry + instruction.address + 3], "little")
            expected = bytes([len(name)]) + name.encode("ascii")
            self.assertEqual(original.segments[3].data[native_offset:native_offset + len(expected)], expected)
            self.assertEqual(segment.data[actual_offset:actual_offset + len(expected)], expected)

        def selector_target(candidate, seg, wanted):
            found = []
            for source_seg, address_type, relocation_type, site, target, _ in decompile.relocation_records(candidate):
                if source_seg != seg or (address_type, relocation_type) != (2, 0):
                    continue
                seen = set()
                while site != 0xFFFF and site not in seen:
                    seen.add(site)
                    if site == wanted:
                        found.append(target - 1)
                    site = int.from_bytes(candidate.segments[seg].data[site:site + 2], "little")
            self.assertEqual(len(found), 1)
            return found[0]

        def pointer_target(candidate, seg, wanted):
            found = []
            for source_seg, address_type, relocation_type, site, target, addend in decompile.relocation_records(candidate):
                if source_seg != seg or relocation_type != 0 or address_type not in (2, 3):
                    continue
                data = candidate.segments[seg].data
                seen = set()
                while site != 0xFFFF and site not in seen:
                    seen.add(site)
                    if address_type == 2 and site == wanted + 2:
                        found.append((target - 1, int.from_bytes(data[wanted:wanted + 2], "little")))
                    elif address_type == 3 and site == wanted:
                        found.append((target - 1, addend))
                    site = int.from_bytes(data[site:site + 2], "little")
            self.assertEqual(len(found), 1)
            return found[0]

        ctor_targets = {targets[(0, entry + call.address)] for call in calls[:9]}
        self.assertEqual(len(ctor_targets), 1)
        ctor = ctor_targets.pop()
        for candidate, seg, base, wanted_seg in ((original, 3, 0x2D12, 28), (image, 0, entry, ctor[0])):
            for offset_instruction, selector_instruction in zip(vmt_offsets, selectors, strict=True):
                vmt = int.from_bytes(candidate.segments[seg].data[base + offset_instruction.address + 1:base + offset_instruction.address + 3], "little")
                vmt_seg = selector_target(candidate, seg, base + selector_instruction.address + 1)
                self.assertEqual(vmt_seg, wanted_seg)
                data = candidate.segments[vmt_seg].data
                name_ptr = int.from_bytes(data[vmt - 24:vmt - 22], "little")
                self.assertEqual(data[name_ptr:name_ptr + 8], b"\x07TBitmap")
                self.assertEqual(int.from_bytes(data[vmt - 22:vmt - 20], "little"), 22)
                load_seg, load_offset = pointer_target(candidate, vmt_seg, vmt + 0x30)
                loader = candidate.segments[load_seg].data[load_offset:load_offset + 92]
                native_loader = original.segments[28].data[0x3E42:0x3E42 + 92]
                excluded = {j for i in decompile.engine().disasm(native_loader, 0) if i.mnemonic == "lcall" and i.bytes[0] == 0x9A
                            for j in range(i.address + 1, i.address + 5)}
                for i in decompile.engine().disasm(native_loader, 0):
                    if i.disp == 0x49E4:
                        excluded.update(range(i.address + i.disp_offset, i.address + i.disp_offset + i.disp_size))
                    elif i.mnemonic == "mov" and (i.op_str.startswith("dx, 0x") or i.op_str.startswith("ax, 0x")):
                        excluded.update(range(i.address + 1, i.address + 3))
                self.assertEqual(len(excluded), 22)
                # Stock SDK differs at the file-sharing mode; preserve this measured gap.
                expected_differences = [] if candidate is original else [(10, 0, 0x40)]
                self.assertEqual([(j, a, b) for j, (a, b) in enumerate(zip(loader, native_loader))
                                  if j not in excluded and a != b], expected_differences)

        native_ctor = original.segments[28].data[0x535A:0x535A + 91]
        actual_ctor = image.segments[ctor[0]].data[ctor[1]:ctor[1] + 91]
        excluded = set()
        for i in decompile.engine().disasm(native_ctor, 0):
            if i.mnemonic == "lcall" and i.bytes[0] == 0x9A:
                excluded.update(range(i.address + 1, i.address + 5))
            elif i.disp == 0x49E4:
                excluded.update(range(i.address + i.disp_offset, i.address + i.disp_offset + i.disp_size))
            elif i.mnemonic == "mov" and i.op_str.startswith(("ax, 0x", "dx, 0x")):
                excluded.update(range(i.address + 1, i.address + 3))
        self.assertEqual(len(excluded), 22)
        self.assertEqual([(j, a, b) for j, (a, b) in enumerate(zip(actual_ctor, native_ctor))
                          if j not in excluded and a != b], [])
