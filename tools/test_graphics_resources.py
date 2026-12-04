"""Compare an isolated Graphics resource family with complete operand bindings.

These source probes do not replace the production Graphics provider or record
managed byte verdicts. Native helpers and the semantic color table are checked
in full; linked stock providers are identified through independent typed probes.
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
PROBE = """program GLBPROBE;
uses GRAPHRSC,WinTypes,WinProcs,Classes,SysUtils,Graphics;
var C:LongInt; S:string; P:Pointer;
var Captured:array[0..7]of Word;
procedure Capture;
begin
 Captured[0]:=Ofs(GRAPHRSC.Colors);
 Captured[1]:=Ofs(GRAPHRSC.CanvasList);
 Captured[2]:=Ofs(GRAPHRSC.PenManager);
 Captured[3]:=Ofs(GRAPHRSC.BrushManager);
 Captured[4]:=Ofs(GRAPHRSC.StockPen);
 Captured[5]:=Ofs(GRAPHRSC.StockBrush);
 Captured[6]:=Ofs(GRAPHRSC.StockFont);
 Captured[7]:=Ofs(HeapAllocFlags);
end;
procedure ProbeSDK;
var L:TList; B:array[0..63]of Char; W:Word;
begin
 S:=StrPas(P);
 StrPLCopy(B,S,63);
 W:=StrIComp(P,B);
 P:=L[0];
 GetMem(P,0);
 W:=GlobalAlloc(HeapAllocFlags,0);
 P:=GlobalLock(W);
end;
begin
 C:=GRAPHRSC.ColorToRGB(0);
 GRAPHRSC.PaletteChanged;
 GRAPHRSC.ColorToIdent(C,S);
 GRAPHRSC.IdentToColor(S,C);
 P:=GRAPHRSC.MemAlloc(0);
 Capture; ProbeSDK;
end.
"""


@unittest.skipUnless(
    REFERENCE.is_file() and shutil.which("docker"),
    "local German reference and Docker required",
)
class GraphicsResourcesTest(unittest.TestCase):
    def test_complete_resource_family(self):
        import decompile
        from rebrew.compiler.delphi16 import compile_ne

        with tempfile.TemporaryDirectory(dir=ROOT / ".scratch") as temporary:
            work = Path(temporary)
            shutil.copyfile(ROOT / "src/probes/graphics/GRAPHRSC.PAS", work / "GRAPHRSC.PAS")
            (work / "GLBPROBE.DPR").write_text(PROBE)
            result = compile_ne(
                work / "GLBPROBE.DPR",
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
            if int(a, 16) == 1
        }
        owner, entry, extent, _ = next(s for s in scopes if s[3] == "GRAPHRSC")
        functions = [
            f
            for f in decompile.discover(actual.segments[owner - 1])
            if entry <= f.offset < entry + extent
        ]
        assert sorted(f.size for f in functions) == [71, 76, 87, 87, 98, 99, 106]
        ncalls = internal_far_calls(native.native)
        acalls = internal_far_calls(actual.native)

        def instructions(name):
            o, at = symbols[name]
            f = next(
                f for f in decompile.discover(actual.segments[o - 1]) if f.offset == at
            )
            return o, list(decompile.procedure_body(actual.segments[o - 1], f))

        o, probe = instructions("Capture")
        captured = [
            i.operands[-1].imm
            for i in probe
            if i.mnemonic == "mov" and i.operands[-1].type == 2
        ]
        assert len(captured) == 8, captured
        data_bindings = dict(
            zip(
                [0x4126, 0x73CC, 0x73C4, 0x73C8, 0x73B8, 0x73BA, 0x73BC, 0x4A26],
                captured,
                strict=True,
            )
        )
        for add in [2, 4, 6]:
            data_bindings[0x4126 + add] = captured[0] + add
        o, probe = instructions("ProbeSDK")
        sdk_calls = [
            acalls[o, i.address]
            for i in probe
            if i.mnemonic == "lcall" and (o, i.address) in acalls
        ]
        assert len(sdk_calls) == 6, sdk_calls
        sdk = dict(
            zip(
                [
                    (33, 0xBE5),
                    (34, 0x15E7),
                    (33, 0xAE1),
                    (33, 0xB52),
                    (32, 0xD86),
                    (34, 0x182),
                ],
                sdk_calls,
                strict=True,
            )
        )

        def imports(im):
            off, h = ne_loader.read_ne_header(im.data)
            modules = ne_loader.parse_imports(im.data, off, h)
            return {
                (r[0] + 1, s): (modules[r[4] - 1].module, r[5])
                for r in decompile.relocation_records(im)
                if r[2] == 1
                for s in walk_fixup_chain(im.segments[r[0]].data, r[3])
            }

        ni = imports(native)
        ai = imports(actual)
        # Bind handle names to the native GetStockObject arguments and stores.
        initialization = list(decompile.engine().disasm(
            native.segments[28].data[0x6C92:0x6E45], 0x6C92))
        stock_handles = []
        for index, instruction in enumerate(initialization):
            if ni.get((29, instruction.address + 1)) != ("GDI", 87):
                continue
            argument, store = initialization[index - 1], initialization[index + 1]
            assert argument.mnemonic == "push" and argument.operands[0].type == 2
            assert store.mnemonic == "mov" and store.op_str.endswith(", ax")
            stock_handles.append((argument.operands[0].imm, store.operands[0].mem.disp))
        assert stock_handles == [(7, 0x73B8), (5, 0x73BA), (13, 0x73BC)]
        native_bodies = [
            ("TCanvas.DeselectHandles", 0x1F5B, 87),
            ("ColorToRGB", 0xCA5, 71),
            ("ClearColor", 0xCEC, 87),
            ("PaletteChanged", 0xD43, 98),
            ("ColorToIdent", 0xDA5, 99),
            ("IdentToColor", 0xE08, 106),
            ("MemAlloc", 0x230B, 76),
        ]
        bindings = {
            (29, start): (owner, f.offset)
            for (_, start, size), f in zip(native_bodies, functions, strict=True)
        }
        assert all(
            size == f.size
            for (_, _, size), f in zip(native_bodies, functions, strict=True)
        )
        checked_sizes = []
        for (name, start, size), f in zip(native_bodies, functions, strict=True):
            a = native.segments[28].data[start : start + size]
            b = actual.segments[owner - 1].data[f.offset : f.offset + size]
            left = list(decompile.engine().disasm(a, 0))
            right = list(decompile.engine().disasm(b, 0))
            assert len(left) == len(right), (name, len(left), len(right))
            fields = set()
            for old, new in zip(left, right, strict=True):
                at = old.address
                assert (old.address, old.mnemonic, old.size) == (
                    new.address,
                    new.mnemonic,
                    new.size,
                ), (name, at)
                if old.mnemonic == "lcall":
                    nk = (29, start + at + 1)
                    ak = (owner, f.offset + at + 1)
                    if nk in ni:
                        assert ni[nk] == ai[ak]
                        identity = ni[nk]
                    else:
                        identity = ncalls[29, start + at]
                        assert acalls[owner, f.offset + at] == bindings.get(
                            identity, sdk.get(identity)
                        ), (name, at, identity, acalls.get((owner, f.offset + at)))
                    fields.update(range(at + 1, at + 5))
                if old.mnemonic == "call":
                    assert (start + old.operands[0].imm) & 65535 == 0xCEC
                    assert (
                        owner,
                        (f.offset + new.operands[0].imm) & 65535,
                    ) == bindings[29, 0xCEC]
                    fields.update(range(at + 1, at + 3))
                for op in old.operands:
                    if op.type == 3 and op.mem.disp in data_bindings:
                        assert new.disp == data_bindings[op.mem.disp], (
                            name,
                            at,
                            old.op_str,
                            new.op_str,
                        )
                        fields.update(
                            range(at + old.disp_offset, at + old.disp_offset + 2)
                        )
            assert bytes(x for at, x in enumerate(a) if at not in fields) == bytes(
                x for at, x in enumerate(b) if at not in fields
            ), (name, "literal difference")
            checked_sizes.append(size)

        # Every table entry is a public color constant plus a readable literal, not an opaque blob.
        # Resolve each far string pointer through existing NE fixups, checking its owner.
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
            assert len(set(results)) == 1, (at, results)
            return results[0]

        nd = 35
        ad = next(s.index for s in actual.native.segment_records if s.flags & 1)
        for i in range(37):
            na = 0x4126 + i * 8
            aa = captured[0] + i * 8
            assert (
                native.segments[nd - 1].data[na : na + 4]
                == actual.segments[ad - 1].data[aa : aa + 4]
            )
            texts = []
            for im, seg, at in [(native, nd, na + 4), (actual, ad, aa + 4)]:
                target, offset = far_pointer(im, seg, at)
                assert target == seg
                texts.append(
                    im.segments[target - 1].data[offset:].split(b"\0", 1)[0].decode()
                )
            assert texts[0] == texts[1]
        for (native_owner, _), (seg, at) in sdk.items():
            expected = {32: "CLASSES", 33: "SYSUTILS", 34: "SYSTEM"}[native_owner]
            owners = [
                unit
                for s, start, size, unit in scopes
                if s == seg and start <= at < start + size
            ]
            assert owners == [expected], (expected, owners)
        assert sorted(checked_sizes) == [71, 76, 87, 87, 98, 99, 106]
        assert sum(checked_sizes) == 624


if __name__ == "__main__":
    unittest.main()
