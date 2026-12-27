"""Complete native byte checks for an isolated recovered bitmap source family.

The production executable still links its stock Graphics provider. These checks
bind every relocated operand explicitly and leave virtual slots unmasked.
"""

from pathlib import Path
import re
import shutil
import tempfile
import unittest

from rebrew.formats import ne_loader
from rebrew.formats.ne_analysis import internal_far_calls, walk_fixup_chain

ROOT = Path(__file__).resolve().parent.parent
REFERENCE = ROOT / "original/holiday.exe"
PROBE = """program BMPPROBE;
uses READBMP, Classes, SysUtils, Graphics, WinTypes, WinProcs;
var Bitmap: TBitmapReadProbe; Stream:TStream; Memory:TMemoryStream; Buffer:Byte;
procedure ProbeStream;
var Position:LongInt; Buffer:Byte; Memory:TMemoryStream;
begin
 Position:=Stream.Position;
 Stream.ReadBuffer(Buffer,1);
 Memory:=TMemoryStream.Create;
 Memory.SetSize(1);
 Memory.Position:=0;
 Memory.Free;
end;
procedure ProbeCanvas;
var C:TCanvas; L:TList; P:Pointer; W:Word;
begin
 C.Handle:=0;
 L.Remove(P);
 P:=L[0];
 SelectObject(0,0);
 SelectPalette(0,0,True);
 DeleteDC(0);
 DeleteObject(0);
 W:=Ofs(BitmapCanvasList);
end;
procedure ProbeRaise;
begin raise EInvalidGraphic.Create('x'); end;
procedure ProbeExcept;
begin
 try
  Stream.ReadBuffer(Buffer,1);
 except
  Memory.Free;
  raise;
 end;
end;
begin
 Bitmap.ReadStream(0,Stream);
 ProbeStream; ProbeExcept; ProbeRaise; ProbeCanvas;
end.
"""


@unittest.skipUnless(
    REFERENCE.is_file() and shutil.which("docker"),
    "local German reference and Docker required",
)
class GraphicsRecoveryTest(unittest.TestCase):
    def test_complete_bitmap_stream_family(self):
        import decompile
        from rebrew.compiler.delphi16 import compile_ne
        from test_native_recovery import _internal_selector_sites

        with tempfile.TemporaryDirectory(dir=ROOT / ".scratch") as temporary:
            work = Path(temporary)
            shutil.copyfile(ROOT / "src/probes/graphics/READBMP.PAS", work / "READBMP.PAS")
            (work / "BMPPROBE.DPR").write_text(PROBE)
            result = compile_ne(
                work / "BMPPROBE.DPR",
                workdir=work / "compiler",
                extra_args=["-$S-", "-GS", "-GD"],
                map_file=True,
            )
            actual = decompile.Image(result.exe_path)
            mapping = result.map_path.read_text()
        native = decompile.Image(REFERENCE)
        scopes = [
            (int(a, 16), int(b, 16), int(c, 16), d.upper())
            for a, b, c, d in re.findall(
                r"^\s*([0-9A-F]{4}):([0-9A-F]{4})\s+([0-9A-F]+)H\s+(\S+)\s+CODE\s*$",
                mapping,
                re.M,
            )
        ]
        symbols = {
            name: (int(a, 16), int(b, 16))
            for a, b, name in re.findall(
                r"^\s*([0-9A-F]{4}):([0-9A-F]{4})\s+(\S+)\s*$", mapping, re.M
            )
        }
        functions = []
        for owner, start, size, unit in scopes:
            if unit != "READBMP":
                continue
            for f in decompile.discover(actual.segments[owner - 1]):
                if start <= f.offset < start + size:
                    functions.append((owner, f))
        owner, fn = next(
            (owner, f)
            for owner, f in functions
            if actual.segments[owner - 1].data[f.offset : f.offset + 4]
            == bytes.fromhex("c8500000")
        )
        entry = fn.offset
        assert fn.size == 501
        native_calls = internal_far_calls(native.native)
        actual_calls = internal_far_calls(actual.native)

        def function_instructions(name):
            owner, start = symbols[name]
            f = next(
                f
                for f in decompile.discover(actual.segments[owner - 1])
                if f.offset == start
            )
            return (
                owner,
                start,
                list(decompile.procedure_body(actual.segments[owner - 1], f)),
            )

        def called(name):
            owner, _start, ins = function_instructions(name)
            return [
                actual_calls[owner, i.address] for i in ins if i.mnemonic == "lcall"
            ]

        def far_pointer(im, source_owner, at):
            code = im.segments[source_owner - 1].data
            results = []
            for head, f in im.native.fixup_records(source_owner - 1):
                if f.relocation_type != 0 or f.address_type not in (2, 3):
                    continue
                for site in walk_fixup_chain(code, head):
                    if f.address_type == 3 and site == at:
                        results.append((f.target, f.addend))
                    elif f.address_type == 2 and site == at + 2:
                        results.append(
                            (f.target, int.from_bytes(code[at : at + 2], "little"))
                        )
            assert len(set(results)) == 1, (source_owner, at, results)
            return results[0]

        probe_calls = called("ProbeStream")
        assert len(probe_calls) == 6
        sdk = dict(
            zip(
                [
                    (32, 0x2180),
                    (32, 0x2213),
                    (34, 0x2095),
                    (32, 0x27BE),
                    (32, 0x21A6),
                    (34, 0x20C4),
                ],
                probe_calls,
                strict=True,
            )
        )
        except_owner, _except_entry, except_ins = function_instructions("ProbeExcept")
        except_calls = called("ProbeExcept")
        assert len(except_calls) == 3
        assert except_calls[0] == sdk[32, 0x2213] and except_calls[1] == sdk[34, 0x20C4]
        sdk[34, 0x12A5] = except_calls[2]
        ljmp = next(i for i in except_ins if i.mnemonic == "ljmp")
        sdk[34, 0x11F6] = far_pointer(actual, except_owner, ljmp.address + 1)
        stack_heads = [
            i.operands[0].mem.disp
            for i in except_ins
            if i.mnemonic == "mov"
            and i.op_str.endswith(", sp")
            and i.operands[0].type == 3
        ]
        assert len(stack_heads) == 1
        stack_head = stack_heads[0]
        # Recovered private callees are checked completely below.
        private = {
            target: actual_calls[owner, entry + offset]
            for offset, target in [(9, (29, 0x5842)), (0x29, (29, 0x5AFD))]
        }
        helpers = {}
        for o, f in functions:
            if f.size == 11 and actual.segments[o - 1].data[
                f.offset : f.offset + 6
            ] == bytes.fromhex("5589e56819f0"):
                helpers["InvalidBitmap"] = (o, f.offset)
            if f.size == 45 and actual.segments[o - 1].data[
                f.offset : f.offset + 4
            ] == bytes.fromhex("c8000100"):
                helpers["InvalidGraphic"] = (o, f.offset)
        assert set(helpers) == {"InvalidBitmap", "InvalidGraphic"}
        code = actual.segments[owner - 1].data
        a = native.segments[28].data[0x5BFF:0x5DF4]
        b = code[entry : entry + 501]
        ai = list(decompile.engine().disasm(a, 0))
        bi = list(decompile.engine().disasm(b, 0))
        assert len(ai) == len(bi) == 205
        fields = set()
        direct_count = 0
        near_count = 0
        virtual = []
        nselectors = _internal_selector_sites(native, 28)
        aselectors = _internal_selector_sites(actual, owner - 1)
        for n, (old, new) in enumerate(zip(ai, bi, strict=True)):
            assert (old.address, old.size, old.mnemonic) == (
                new.address,
                new.size,
                new.mnemonic,
            ), (old.address, old.op_str, new.op_str)
            at = old.address
            if old.mnemonic == "lcall" and len(old.operands) == 2:
                target = native_calls[29, 0x5BFF + at]
                observed = actual_calls[owner, entry + at]
                if target in private:
                    assert observed == private[target]
                else:
                    assert observed == sdk[target], (
                        at,
                        target,
                        observed,
                        sdk.get(target),
                    )
                direct_count += 1
                fields.update(range(at + 1, at + 5))
            elif old.mnemonic == "lcall":
                virtual.append(old.op_str)
            if old.mnemonic == "ljmp":
                assert far_pointer(native, 29, 0x5BFF + at + 1) == (34, 0x11F6)
                assert far_pointer(actual, owner, entry + at + 1) == sdk[34, 0x11F6]
                fields.update(range(at + 1, at + 5))
            if old.mnemonic == "call":
                assert (0x5BFF + old.operands[0].imm) & 65535 == 0x22BF
                assert (owner, (entry + new.operands[0].imm) & 65535) == helpers[
                    "InvalidBitmap"
                ]
                near_count += 1
                fields.update(range(at + 1, at + 3))
            for op in old.operands:
                if op.type == 3 and not op.mem.base and not op.mem.index:
                    assert op.mem.disp == 0x49E4
                    assert new.disp == stack_head
                    fields.update(range(at + old.disp_offset, at + old.disp_offset + 2))
            if old.mnemonic == "mov" and 0x5BFF + at + old.imm_offset in nselectors:
                assert old.reg_name(old.operands[0].reg) == "dx"
                previous, previous_actual = ai[n - 1], bi[n - 1]
                names = []
                for im, seg, ins in [
                    (native, nselectors[0x5BFF + at + old.imm_offset], previous),
                    (actual, aselectors[entry + at + new.imm_offset], previous_actual),
                ]:
                    data = im.segments[seg].data
                    vmt = ins.operands[-1].imm
                    ptr = int.from_bytes(data[vmt - 24 : vmt - 22], "little")
                    names.append(data[ptr + 1 : ptr + 1 + data[ptr]].decode())
                assert names == ["TMemoryStream", "TMemoryStream"]
                fields.update(range(at + old.imm_offset, at + old.imm_offset + 2))
                fields.update(
                    range(
                        previous.address + previous.imm_offset,
                        previous.address + previous.imm_offset + 2,
                    )
                )
            if old.mnemonic == "mov" and old.op_str == "ax, 0x5bf5":
                table = new.operands[-1].imm
                assert (
                    native.segments[28].data[0x5BF5:0x5BFB] == code[table : table + 6]
                )
                assert far_pointer(native, 29, 0x5BFB) == (29, 0x5DDC)
                assert far_pointer(actual, owner, table + 6) == (owner, entry + 0x1DD)
                fields.update(range(at + old.imm_offset, at + old.imm_offset + 2))
        assert near_count == 2 and direct_count == 11
        assert virtual == [
            "es:[di + 8]",
            "es:[di]",
            "es:[di]",
            "es:[di + 8]",
            "es:[di]",
            "es:[di]",
            "es:[di + 8]",
        ]
        assert bytes(x for n, x in enumerate(a) if n not in fields) == bytes(
            x for n, x in enumerate(b) if n not in fields
        )

        # Check the two supporting image methods before binding their callers.
        def body(target, size):
            assert [f.size for owner, f in functions
                    if (owner, f.offset) == target] == [size]
            return actual.segments[target[0] - 1].data[target[1] : target[1] + size]

        ref_target = next((o, f.offset) for o, f in functions if f.size == 14)
        release_target = next((o, f.offset) for o, f in functions if f.size == 61)
        assert body(ref_target, 14) == native.segments[28].data[0x4FB6:0x4FC4]
        checked_sizes = [501, 14]

        def verify_helper(native_start, size, target):
            aa = native.segments[28].data[native_start : native_start + size]
            bb = body(target, size)
            left = list(decompile.engine().disasm(aa, 0))
            right = list(decompile.engine().disasm(bb, 0))
            assert len(left) == len(right)
            skipped = set()
            for n, (old, new) in enumerate(zip(left, right, strict=True)):
                assert (old.address, old.size, old.mnemonic) == (
                    new.address,
                    new.size,
                    new.mnemonic,
                )
                at = old.address
                if old.mnemonic == "lcall" and len(old.operands) == 2:
                    original = native_calls[29, native_start + at]
                    found = actual_calls[target[0], target[1] + at]
                    if original == (29, 0x4E6E):
                        assert found == canvas_target
                    elif original == (29, 0x4FB6):
                        assert found == ref_target
                    elif original == (29, 0x4FC4):
                        assert found == release_target
                    else:
                        assert found == sdk[original], (
                            original,
                            found,
                            sdk.get(original),
                        )
                    skipped.update(range(at + 1, at + 5))
                if old.mnemonic == "ljmp":
                    assert far_pointer(native, 29, native_start + at + 1) == (
                        34,
                        0x11F6,
                    )
                    assert (
                        far_pointer(actual, target[0], target[1] + at + 1)
                        == sdk[34, 0x11F6]
                    )
                    skipped.update(range(at + 1, at + 5))
                if old.mnemonic == "call":
                    assert (native_start + old.operands[0].imm) & 65535 == 0x2292
                    assert (
                        target[0],
                        (target[1] + new.operands[0].imm) & 65535,
                    ) == helpers["InvalidGraphic"]
                    skipped.update(range(at + 1, at + 3))
                for op in old.operands:
                    if op.type == 3 and not op.mem.base and not op.mem.index:
                        assert op.mem.disp == 0x49E4 and new.disp == stack_head
                        skipped.update(
                            range(at + old.disp_offset, at + old.disp_offset + 2)
                        )
                if (
                    old.mnemonic == "mov"
                    and native_start + at + old.imm_offset in nselectors
                ):
                    previous, actual_previous = left[n - 1], right[n - 1]
                    facts = []
                    for im, seg, ins in [
                        (
                            native,
                            nselectors[native_start + at + old.imm_offset],
                            previous,
                        ),
                        (
                            actual,
                            aselectors[target[1] + at + new.imm_offset],
                            actual_previous,
                        ),
                    ]:
                        data = im.segments[seg].data
                        vmt = ins.operands[-1].imm
                        ptr = int.from_bytes(data[vmt - 24 : vmt - 22], "little")
                        facts.append(
                            (
                                data[ptr + 1 : ptr + 1 + data[ptr]].decode(),
                                int.from_bytes(data[vmt - 22 : vmt - 20], "little"),
                            )
                        )
                    assert facts[0] == facts[1]
                    skipped.update(range(at + old.imm_offset, at + old.imm_offset + 2))
                    skipped.update(
                        range(
                            previous.address + previous.imm_offset,
                            previous.address + previous.imm_offset + 2,
                        )
                    )
                if old.mnemonic == "mov" and old.op_str == "ax, 0x5af3":
                    table = new.operands[-1].imm
                    assert (
                        native.segments[28].data[0x5AF3:0x5AF9]
                        == actual.segments[target[0] - 1].data[table : table + 6]
                    )
                    assert far_pointer(native, 29, 0x5AF9) == (29, 0x5B71)
                    assert far_pointer(actual, target[0], table + 6) == (
                        target[0],
                        target[1] + 0x74,
                    )
                    skipped.update(range(at + old.imm_offset, at + old.imm_offset + 2))
            assert bytes(v for n, v in enumerate(aa) if n not in skipped) == bytes(
                v for n, v in enumerate(bb) if n not in skipped
            )
            checked_sizes.append(size)

        canvas_target = next((o, f.offset) for o, f in functions if f.size == 107)
        image_target = next((o, f.offset) for o, f in functions if f.size == 70)
        deselect_target = next((o, f.offset) for o, f in functions if f.size == 96)

        # Independent typed SDK/API probes, not inferred by subtracting link offsets.
        def imports(im):
            off, header = ne_loader.read_ne_header(im.data)
            modules = ne_loader.parse_imports(im.data, off, header)
            return {
                (row[0] + 1, site): (modules[row[4] - 1].module, row[5])
                for row in decompile.relocation_records(im)
                if row[2] == 1
                for site in walk_fixup_chain(im.segments[row[0]].data, row[3])
            }

        nimports = imports(native)
        aimports = imports(actual)
        po, _pe, pi = function_instructions("ProbeCanvas")
        probe_direct = [i for i in pi if i.mnemonic == "lcall"]
        assert len(probe_direct) == 7
        for target, ins in zip(
            [(29, 0x1FB9), (32, 0x0F5D), (32, 0x0D86)], probe_direct[:3], strict=True
        ):
            sdk[target] = actual_calls[po, ins.address]
        expected_imports = [("GDI", 45), ("USER", 282), ("GDI", 68), ("GDI", 69)]
        assert [
            aimports[po, i.address + 1] for i in probe_direct[3:]
        ] == expected_imports
        list_address = next(
            i.operands[-1].imm
            for i in pi
            if i.mnemonic == "mov" and i.op_str.startswith("ax, 0x")
        )
        family_targets = {(29, 0x4E6E): canvas_target}
        for start, size, target in [
            (0x4D9F, 96, deselect_target),
            (0x4E6E, 107, canvas_target),
            (0x5001, 70, image_target),
        ]:
            aa = native.segments[28].data[start : start + size]
            bb = body(target, size)
            left = list(decompile.engine().disasm(aa, 0))
            right = list(decompile.engine().disasm(bb, 0))
            assert len(left) == len(right)
            family_fields = set()
            for old, new in zip(left, right, strict=True):
                assert (old.address, old.size, old.mnemonic) == (
                    new.address,
                    new.size,
                    new.mnemonic,
                )
                at = old.address
                if old.mnemonic == "lcall":
                    nk = (29, start + at + 1)
                    ak = (target[0], target[1] + at + 1)
                    if nk in nimports:
                        assert nimports[nk] == aimports[ak]
                    else:
                        edge = native_calls[29, start + at]
                        observed = actual_calls[target[0], target[1] + at]
                        assert observed == family_targets.get(edge, sdk.get(edge)), (
                            edge,
                            observed,
                        )
                    family_fields.update(range(at + 1, at + 5))
                if old.mnemonic == "call":
                    assert (start + old.operands[0].imm) & 65535 == 0x4D9F
                    assert (
                        target[0],
                        (target[1] + new.operands[0].imm) & 65535,
                    ) == deselect_target
                    family_fields.update(range(at + 1, at + 3))
                for op in old.operands:
                    if op.type == 3 and not op.mem.base and not op.mem.index:
                        assert op.mem.disp == 0x7410 and new.disp == list_address
                        family_fields.update(
                            range(at + old.disp_offset, at + old.disp_offset + 2)
                        )
            assert bytes(
                v for n, v in enumerate(aa) if n not in family_fields
            ) == bytes(v for n, v in enumerate(bb) if n not in family_fields), (
                hex(start),
                "literal mismatch",
            )
            checked_sizes.append(size)

        verify_helper(0x4FC4, 61, release_target)
        verify_helper(0x5842, 31, private[29, 0x5842])
        verify_helper(0x5AFD, 182, private[29, 0x5AFD])
        # The local error helper is substantive source, not a nop calibration target.
        raise_calls = called("ProbeRaise")
        assert len(raise_calls) == 2
        sdk[33, 0x1E4A] = raise_calls[0]
        sdk[34, 0x120A] = raise_calls[1]
        sdk[33, 0x7E6] = symbols["LoadStr"]
        verify_helper(0x2292, 45, helpers["InvalidGraphic"])
        verify_helper(0x22BF, 11, helpers["InvalidBitmap"])

        # Typed probes establish the operation and its linked owning unit.
        # This checks provider provenance, not the stock provider's whole body.
        expected_units = {32: "CLASSES", 33: "SYSUTILS", 34: "SYSTEM"}
        for (native_owner, _), (linked_owner, linked_start) in sdk.items():
            expected = (
                "GRAPHICS" if native_owner == 29 else expected_units[native_owner]
            )
            owners = [
                unit.upper()
                for segment, start, size, unit in scopes
                if segment == linked_owner and start <= linked_start < start + size
            ]
            assert owners == [expected], (
                (native_owner, linked_start),
                owners,
                expected,
            )
        assert sorted(checked_sizes) == [11, 14, 31, 45, 61, 70, 96, 107, 182, 501]
        assert sum(checked_sizes) == 1118


if __name__ == "__main__":
    unittest.main()
