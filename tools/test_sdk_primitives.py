"""Check reconstructed SDK assembler against complete pinned SDK members."""
from pathlib import Path
import hashlib
import re
import shutil
import tempfile
import unittest
from rebrew.compiler.toolchain import get_toolchain, image_present

ROOT = Path(__file__).resolve().parent.parent
# Complete unrelocated members 392/400 of GRAPHICS.DCU, SHA256
# 3a639dbefeac45b7e5e5806721aa7e5c00bd3bde8b282a94cb710a90987c61ce.
MEMBERS = (
    (24, 6, "ee92466a1584f89a9900743af574aede65ba72eb4e6b897f7602ea705c595b80"),
    (26, 10, "6242adc28e1ab56143b0ba198539d3e5544e9c8ca155de10a21425d28d4fa10a"),
)
UNIT = """unit PrimTest;
{$S-}
interface
function Exercise:Word;
implementation
{$I SDKPRIM.INC}
{$F+}
function Exercise:Word;
var Left,Right:array[0..31]of Byte; Hash:Word; Equal:Boolean;
begin
 FillChar(Left,SizeOf(Left),1);
 FillChar(Right,SizeOf(Right),2);
 Hash:=GetHashCode(Left,16);
 Equal:=BlockCompare(Left,Right,16);
 Exercise:=Hash+Ord(Equal);
end;
end.
"""
PROGRAM = """program PrimProbe;
uses PrimTest,Graphics;
var Font:TFont; Answer:Word;
begin Font:=TFont.Create; Answer:=Exercise; end.
"""


@unittest.skipUnless(image_present(get_toolchain("delphi-1.0").image), "local pinned Delphi compiler image required")
class SdkPrimitivesTest(unittest.TestCase):
    def test_full_members_near_calls_and_original_order(self):
        import decompile
        from rebrew.compiler.delphi16 import compile_ne
        from rebrew.formats.ne_analysis import walk_fixup_chain

        (ROOT / ".scratch").mkdir(exist_ok=True)
        with tempfile.TemporaryDirectory(dir=ROOT / ".scratch") as temporary:
            work = Path(temporary)
            shutil.copyfile(ROOT / "src/runtime/SDKPRIM.INC", work / "SDKPRIM.INC")
            (work / "PRIMTEST.PAS").write_text(UNIT)
            (work / "PRIMPROB.DPR").write_text(PROGRAM)
            result = compile_ne(work / "PRIMPROB.DPR", workdir=work / "compiler",
                                extra_args=["-$S-", "-GS", "-GD"], map_file=True)
            image, mapping = decompile.Image(result.exe_path), result.map_path.read_text()
        scopes = {name.upper(): (int(segment, 16) - 1, int(start, 16), int(size, 16))
                  for segment, start, size, name in re.findall(
                      r"^\s*([0-9A-F]{4}):([0-9A-F]{4})\s+([0-9A-F]+)H\s+(\S+)\s+CODE\s*$",
                      mapping, re.M)}
        owner, first, size = scopes["PRIMTEST"]
        symbols = {(int(segment, 16) - 1, int(offset, 16))
                   for segment, offset, name in re.findall(
                       r"^\s*([0-9A-F]{4}):([0-9A-F]{4})\s+(\S+)\s*$", mapping, re.M)
                   if name.casefold() == "exercise"}
        self.assertEqual(len(symbols), 1)
        exercise_owner, exercise = next(iter(symbols))
        self.assertEqual(exercise_owner, owner)
        code = image.segments[owner].data
        function = next(f for f in decompile.discover(image.segments[owner])
                        if f.offset == exercise)
        calls = [i for i in decompile.procedure_body(image.segments[owner], function)
                 if i.mnemonic == "call"]
        self.assertEqual(len(calls), 2)
        entries = []
        for call, (length, cleanup, digest) in zip(calls, MEMBERS, strict=True):
            entry = call.operands[0].imm
            self.assertEqual(call.bytes[0], 0xE8)
            self.assertTrue(first <= entry < entry + length <= exercise < first + size)
            body = code[entry:entry + length]
            self.assertEqual(hashlib.sha256(body).hexdigest(), digest)
            instructions = list(decompile.engine().disasm(body, entry))
            self.assertEqual(sum(i.size for i in instructions), length)
            self.assertEqual(instructions[-1].mnemonic, "ret")
            self.assertEqual(instructions[-1].operands[0].imm, cleanup)
            for head, _ in image.native.fixup_records(owner):
                self.assertFalse(any(entry <= site < entry + length
                                     for site in walk_fixup_chain(code, head)))
            # Independently link the normal SDK provider in this same build.
            sdk_owner, sdk_first, sdk_size = scopes["GRAPHICS"]
            sdk = image.segments[sdk_owner].data
            hits = [at for at in range(sdk_first, sdk_first + sdk_size - length + 1)
                    if hashlib.sha256(sdk[at:at + length]).hexdigest() == digest]
            self.assertEqual(len(hits), 1)
            entries.append(entry)
        self.assertEqual(entries[1], entries[0] + MEMBERS[0][0])


if __name__ == "__main__":
    unittest.main()
