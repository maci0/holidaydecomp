"""Check complete English accounting bodies with explicit operand translation.

These compiler checks do not claim raw linked byte equality.
"""
from pathlib import Path
import functools
import re
import shutil
import struct
import tempfile
import unittest

from capstone.x86 import X86_OP_IMM, X86_OP_MEM
from rebrew.formats.ne_analysis import internal_far_calls
from rebrew.formats.ne_loader import read_ne_header

ROOT = next(path for path in Path(__file__).resolve().parents
            if (path / "rebrew-project.toml").is_file())
REFERENCE = ROOT / "original/holiday_en.exe"
DATA_VIEWS = {
    0x006E: "DATEN.ScenarioStateFlags", 0x1438: "DATEN.ScenarioKindSets", 0x1458: "DATEN.ScenarioKindSets.Scenario11Objects",
    0x4E10: "MAP.RegionAccountingCursor", 0x4E1C: "MAP.FirstChildAccountingCursor", 0x4E20: "MAP.SecondChildAccountingCursor",
    0x4E28: "MAP.AccountingTotal", 0x5730: "MAP.TerrainSlopeKindMap",
    0x5738: "MAP.TileOwnerIdMap", 0x574C: "MAP.TileRegionIdHalfMap",
    0x67FA: "MAP.GameCalendar", 0x7730: "MAP.FinanceMenuFormPtr",
    0x7738: "MAP.RegionHeadOffset", 0x773C: "MAP.FirstRegionChildHeadOffset", 0x7740: "MAP.SecondRegionChildHeadOffset",
    0x7750: "MAP.ActorStatusPtr",
}
POINTER_HIGH_WORDS = (0x4E10, 0x4E1C, 0x4E20, 0x4E28, 0x7738, 0x773C, 0x7740)
PRIVATE_SYMBOLS = {
    0x0002: "IsActorNewlyBankrupt", 0x00A2: "SumActorSurfRentalQuantity",
    0x0134: "SumActorCampingSiteClassZeroCount", 0x01C4: "SumActorClassZeroCountsAboveFee320",
    0x0262: "ComputeWeightedRegionScore", 0x0317: "HasSingleRegionAtThreshold42",
    0x036E: "HasNineScenario11Objects", 0x03FC: "AllRegionsMeetScenario13Threshold",
    0x0555: "HasPlayerWonScenario", 0x075F: "HasPlayerLostScenario",
}
# Complete code extents exclude the compiler's preceding switch tables.
BODY_CASES = (
    ("ABRECHNE.SumActorCampingSiteClassZeroCount", 1, 0x0134, 144, None),
    ("ABRECHNE.HasSingleRegionAtThreshold42", 1, 0x0317, 87, None),
    ("ABRECHNE.HasNineScenario11Objects", 1, 0x036E, 142, None),
    ("ABRECHNE.AllRegionsMeetScenario13Threshold", 1, 0x03FC, 317, None),
    ("ABRECHNE.HasPlayerWonScenario", 1, 0x0555, 494, 0x0539),
    ("ABRECHNE.HasPlayerLostScenario", 1, 0x075F, 385, 0x0743),
    ("GFX.GetRegionIdAtCell", 6, 0x2FCA, 305, None),
)
SWITCH_TARGETS = {
    0x0539: (0x56D, 0x586, 0x5A6, 0x5CB, 0x637, 0x654, 0x671,
             0x70C, 0x6A5, 0x6AE, 0x6CA, 0x6E2, 0x6EC, 0x704),
    0x0743: (0x777, 0x792, 0x7AB, 0x7C4, 0x7DD, 0x7F6, 0x80F,
             0x8BD, 0x828, 0x841, 0x859, 0x873, 0x88B, 0x8A5),
}


@functools.cache
def _fixture():
    import decompile
    from proj_lock import locked
    from rebrew.compiler.delphi16 import compile_ne
    from rebrew.config import load_config

    names = sorted(set(DATA_VIEWS.values()))
    captures = "\n".join(f" Captured[{index}]:=Ofs({name});"
                         for index, name in enumerate(names))
    with tempfile.TemporaryDirectory(dir=ROOT / ".scratch") as temporary:
        work = Path(temporary)
        with locked(ROOT, quiet=True):
            for path in (ROOT / "src/main").iterdir():
                if path.suffix.upper() in {".PAS", ".INC", ".RES"}:
                    shutil.copyfile(path, work / path.name)
        source = (work / "ABRECHNE.PAS").read_text(encoding="latin1")
        assert all("function " + name in source for name in PRIVATE_SYMBOLS.values())
        program = work / "ACCOUNT.DPR"
        program.write_text("""program Account; {$F+}
uses ABRECHNE,DATEN,MAP,GFX,GELDMENU,Forms;
const KindSetViewSize=1 div Ord(SizeOf(DATEN.ScenarioKindSets)=64);
 ScenarioSetSize=1 div Ord(SizeOf(DATEN.ScenarioKindSets.Scenario11Objects)=32);
type TKindSet=set of Byte;
var Captured:array[0..""" + str(len(names) - 1) + """]of Word;
 LeftValue,RightValue:LongInt;Kind:Byte;Kinds:TKindSet;Matched:Boolean;
procedure CaptureBindings;
begin
""" + captures + """
end;
procedure ProbeArithmetic;
begin LeftValue:=LeftValue*RightValue;LeftValue:=LeftValue div RightValue;end;
procedure ProbeMembership;
begin Matched:=Kind in Kinds;end;
begin
 CaptureBindings;ProbeArithmetic;ProbeMembership;
 ABRECHNE.DispatchAccountingTick;
 LeftValue:=ABRECHNE.ComputeActorCompanyCharge(1);
 LeftValue:=GFX.GetRegionIdAtCell(1,1);
end.
""")
        assert max(map(len, program.read_text().splitlines())) <= 126
        config = load_config(root=ROOT, target="english")
        assert config.compiler_profile == "delphi-1.0" and "-DENGLISH" in config.cflags.split()
        result = compile_ne(program, workdir=work / "compiler", timeout=config.compile_timeout,
                            extra_args=[*config.cflags.split(), "-GS", "-GD"], map_file=True)
        image, mapping = decompile.Image(result.exe_path), result.map_path.read_text()
    scopes = [(int(segment, 16), int(offset, 16), int(size, 16), unit.upper())
              for segment, offset, size, unit in re.findall(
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
    section = re.split(r"Line numbers for ABRECHNE\(", mapping, flags=re.I)[1].split("Line numbers for")[0]
    points = [(int(line), int(segment, 16), int(offset, 16))
              for line, segment, offset in re.findall(r"(\d+) ([0-9A-F]{4}):([0-9A-F]{4})", section)]
    for name in PRIVATE_SYMBOLS.values():
        declaration = source.index("function " + name, source.index("\nimplementation"))
        begin = source.index("\nbegin\n", declaration) + 1
        line = source[:begin].count("\n") + 1
        matches = {(segment, offset) for at, segment, offset in points if at == line}
        assert len(matches) == 1, (name, line, matches)
        symbols["ABRECHNE." + name] = matches
    geld_source = (ROOT / "src/main/GELDMENU.PAS").read_text()
    geld_section = re.split(r"Line numbers for GELDMENU\(", mapping, flags=re.I)[1].split("Line numbers for")[0]
    geld_points = [(int(line), int(segment, 16), int(offset, 16))
                   for line, segment, offset in re.findall(r"(\d+) ([0-9A-F]{4}):([0-9A-F]{4})", geld_section)]
    geld_decl = geld_source.index("function TGeldmenuform.SumRecentFinanceHistory(", geld_source.index("\nimplementation"))
    geld_begin = geld_source.index("\nbegin\n", geld_decl) + 1
    geld_line = geld_source[:geld_begin].count("\n") + 1
    _, gseg, goff = min(point for point in geld_points if point[0] >= geld_line)
    symbols["GELDMENU.TGeldmenuform.SumRecentFinanceHistory"] = {(gseg, goff)}
    gfx_source = (ROOT / "src/main/GFX.PAS").read_text()
    gfx_section = re.split(r"Line numbers for GFX\(", mapping, flags=re.I)[1].split("Line numbers for")[0]
    gfx_points = [(int(line), int(segment, 16), int(offset, 16))
                  for line, segment, offset in re.findall(r"(\d+) ([0-9A-F]{4}):([0-9A-F]{4})", gfx_section)]
    gfx_decl = gfx_source.index("function TCalendarState.GetYear:", gfx_source.index("\nimplementation"))
    gfx_begin = gfx_source.index("\nbegin\n", gfx_decl) + 1
    gfx_line = gfx_source[:gfx_begin].count("\n") + 1
    _, cseg, coff = min(point for point in gfx_points if point[0] >= gfx_line)
    symbols["GFX.TCalendarState.GetYear"] = {(cseg, coff)}
    return image, symbols, scopes, names


@unittest.skipUnless(REFERENCE.is_file() and shutil.which("docker"),
                     "local English reference and Docker required")
class EnglishAccountingTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        import decompile

        cls.image, cls.symbols, cls.scopes, cls.capture_names = _fixture()
        cls.reference = decompile.Image(REFERENCE)
        cls.calls = internal_far_calls(cls.image.native)
        cls.native_calls = internal_far_calls(cls.reference.native)

    def unique(self, name):
        self.assertEqual(len(self.symbols.get(name, ())), 1, name)
        return next(iter(self.symbols[name]))

    def instructions(self, name):
        import decompile

        owner, entry = self.unique(name)
        function = next(row for row in decompile.discover(self.image.segments[owner - 1])
                        if row.offset == entry)
        return owner, list(decompile.procedure_body(self.image.segments[owner - 1], function))

    def bindings(self):
        _, instructions = self.instructions("CaptureBindings")
        values = [item.operands[-1].imm for item in instructions if item.mnemonic == "mov"
                  and len(item.operands) == 2 and item.operands[-1].type == X86_OP_IMM]
        self.assertEqual(len(values), len(self.capture_names))
        bases = dict(zip(self.capture_names, values, strict=True))
        bindings = {address: bases[name] for address, name in DATA_VIEWS.items()}
        bindings.update({address + 2: bindings[address] + 2 for address in POINTER_HIGH_WORDS})
        self.assertEqual(bindings[0x1458] - bindings[0x1438], 32)
        data_owner = read_ne_header(self.image.data)[1].autodata_segment - 1
        self.assertEqual(self.image.segments[data_owner].at(bindings[0x1458], 32),
                         self.reference.data_segment().at(0x1458, 32))
        return bindings

    def providers(self):
        providers = {(2, 0x103C): self.unique("ABRECHNE.ComputeActorNetWorth"),
                     (16, 0x1345): self.unique("GELDMENU.TGeldmenuform.SumRecentFinanceHistory"),
                     (7, 0x1514): self.unique("GFX.TCalendarState.GetYear"),
                     (7, 0x2FCA): self.unique("GFX.GetRegionIdAtCell")}
        for probe, identities in (("ProbeArithmetic", ((35, 0x14A4), (35, 0x14E1))),
                                  ("ProbeMembership", ((35, 0x1899),))):
            owner, instructions = self.instructions(probe)
            targets = [self.calls[owner, item.address] for item in instructions if item.mnemonic == "lcall"]
            self.assertEqual(len(targets), len(identities))
            for native, target in zip(identities, targets, strict=True):
                self.assertEqual([unit for own, first, size, unit in self.scopes
                                  if own == target[0] and first <= target[1] < first + size], ["SYSTEM"])
                self.assertEqual(providers.setdefault(native, target), target)
        return providers

    def test_complete_bodies_preserve_explicit_operands_and_all_switch_targets(self):
        import decompile

        bindings, providers = self.bindings(), self.providers()
        for name, native_owner, start, size, table in BODY_CASES:
            with self.subTest(name=name):
                owner, entry = self.unique(name)
                expected = self.reference.segments[native_owner].at(start, size)
                actual = self.image.segments[owner - 1].at(entry, size)
                before, after = [list(decompile.engine().disasm(body, 0)) for body in (expected, actual)]
                self.assertEqual(sum(item.size for item in before), size)
                self.assertEqual(sum(item.size for item in after), size)
                self.assertEqual(len(before), len(after))
                self.assertEqual(actual[:4], expected[:4])
                self.assertIn(before[-1].mnemonic, ("ret", "retf"))
                self.assertEqual(after[-1].bytes, before[-1].bytes)
                checked_fields, switches = set(), 0
                for old, new in zip(before, after, strict=True):
                    self.assertEqual((old.address, old.size, old.mnemonic),
                                     (new.address, new.size, new.mnemonic))
                    at = old.address
                    for operand in old.operands:
                        if operand.type != X86_OP_MEM:
                            continue
                        if old.reg_name(operand.mem.segment) in ("es", "cs", "ss"):
                            continue
                        direct = not operand.mem.base and not operand.mem.index
                        set_view = (name == "ABRECHNE.HasNineScenario11Objects"
                                    and old.mnemonic == "test" and operand.mem.disp == 0x1458)
                        if direct or set_view:
                            self.assertIn(operand.mem.disp, bindings)
                            self.assertEqual(old.disp_size, 2)
                            position = at + old.disp_offset
                            self.assertEqual(int.from_bytes(actual[position:position + 2], "little"),
                                             bindings[operand.mem.disp])
                            checked_fields.update(range(position, position + 2))
                    if old.mnemonic == "lcall":
                        self.assertEqual(len(old.operands), 2)
                        target = self.native_calls[native_owner + 1, start + at]
                        self.assertIn(target, providers)
                        self.assertEqual(self.calls[owner, entry + at], providers[target])
                        checked_fields.update(range(at + 1, at + 5))
                    if old.mnemonic == "call":
                        target = (start + old.operands[0].imm) & 0xFFFF
                        self.assertIn(target, PRIVATE_SYMBOLS)
                        callee_owner, callee_entry = self.unique("ABRECHNE." + PRIVATE_SYMBOLS[target])
                        self.assertEqual(owner, callee_owner)
                        self.assertEqual((entry + new.operands[0].imm) & 0xFFFF, callee_entry)
                        checked_fields.update(range(at + old.imm_offset, at + old.imm_offset + old.imm_size))
                    if old.mnemonic == "jmp" and old.op_str.startswith("word ptr cs:[bx +"):
                        self.assertIn(table, SWITCH_TARGETS)
                        self.assertEqual(old.operands[0].mem.disp, table)
                        actual_table = new.operands[0].mem.disp
                        self.assertEqual(actual_table, entry - 28)
                        targets = struct.unpack("<14H", self.reference.segments[native_owner].at(table, 28))
                        self.assertEqual(targets, SWITCH_TARGETS[table])
                        actual_targets = struct.unpack("<14H", self.image.segments[owner - 1].at(actual_table, 28))
                        self.assertEqual(actual_targets, tuple(entry + point - start for point in targets))
                        checked_fields.update(range(at + old.disp_offset, at + old.disp_offset + old.disp_size))
                        switches += 1
                self.assertEqual(switches, int(table is not None))
                # The huge-frame predicate is not accepted by the entry discoverer;
                # its exact map entry, full return and following table bound it here.
                if name == "ABRECHNE.AllRegionsMeetScenario13Threshold":
                    win_owner, win_entry = self.unique("ABRECHNE.HasPlayerWonScenario")
                    self.assertEqual(owner, win_owner)
                    self.assertEqual(entry + size, win_entry - 28)
                self.assertEqual(bytes(byte for at, byte in enumerate(actual) if at not in checked_fields),
                                 bytes(byte for at, byte in enumerate(expected) if at not in checked_fields))
