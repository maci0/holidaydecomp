"""Compile the Graphics provider and verify the packaged German reference.

Controls/Forms remain SDK DCUs. These checks do not execute the game.
"""
from pathlib import Path
import hashlib
import re
import shutil
import tempfile
import unittest

from rebrew.compiler.delphi16 import compile_ne
from rebrew.compiler.toolchain import get_toolchain, image_present
from rebrew.formats.ne_analysis import NeImage

from proj_lock import locked
from test_sdk_primitives import MEMBERS

ROOT = Path(__file__).resolve().parent.parent
REFERENCE = ROOT / "original/holiday.exe"
FLAGS = ["-$S-", "-$D+", "-$L+", "-GS", "-GD"]
PROBE = """program MiniProbe;
{ Compile only. Never execute this program. }
uses Graphics, Controls, Forms, Classes;
var Font:TFont; Pen:TPen; Brush:TBrush; Bitmap:TBitmap; Icon:TIcon;
 Metafile:TMetafile; Picture:TPicture; Images:TImageList; Stream:TMemoryStream;
begin
 Font:=TFont.Create; Pen:=TPen.Create; Brush:=TBrush.Create;
 Bitmap:=TBitmap.Create; Icon:=TIcon.Create; Metafile:=TMetafile.Create;
 Picture:=TPicture.Create; Images:=TImageList.Create(16,16);
 Stream:=TMemoryStream.Create;
 Bitmap.LoadFromStream(Stream); Icon.LoadFromStream(Stream);
 Metafile.LoadFromStream(Stream); Picture.Assign(Bitmap);
 Images.Add(Bitmap,Bitmap); Images.Draw(Bitmap.Canvas,0,0,0);
 Bitmap.SaveToStream(Stream); Icon.SaveToStream(Stream);
 Metafile.SaveToStream(Stream); Picture.LoadFromFile('');
end.
"""


def _compile(work, program):
    for name in ("GRAPHICS.PAS", "SDKPRIM.INC"):
        shutil.copyfile(ROOT / "src/runtime" / name, work / name)
    result = compile_ne(work / program, workdir=work / "compiler",
                        extra_args=FLAGS, map_file=True)
    return NeImage(result.exe_path), result.map_path.read_text()


def _scope(mapping):
    scopes = [(int(seg, 16) - 1, int(at, 16), int(size, 16))
              for seg, at, size in re.findall(
                  r"^\s*([0-9A-F]{4}):([0-9A-F]{4})\s+([0-9A-F]+)H"
                  r"\s+GRAPHICS\s+CODE\s*$", mapping, re.M | re.I)]
    assert len(scopes) == 1, scopes
    return scopes[0]


def _points(mapping):
    sections = re.findall(
        r"Line numbers for Graphics\(GRAPHICS\.PAS\) segment Graphics\s*\n"
        r"(.*?)(?=\nLine numbers for |\Z)", mapping, re.S | re.I)
    assert sections, "same-invocation Graphics source map missing"
    return {(int(line), int(seg, 16) - 1, int(at, 16))
            for section in sections
            for line, seg, at in re.findall(r"(\d+) ([0-9A-F]{4}):([0-9A-F]{4})", section)}


def _retained_definitions(source, points):
    # This bounded source scan classifies empty bodies, never native extents.
    clean = re.sub(r"\{.*?\}|\(\*.*?\*\)",
                   lambda m: "".join("\n" if c == "\n" else " " for c in m[0]),
                   source, flags=re.S)
    heads = list(re.finditer(
        r"(?m)^(?:class\s+)?(?:procedure|function|constructor|destructor)"
        r"\s+(\w+(?:\.\w+)?)", clean))
    for index, head in enumerate(heads):
        if head.start() < clean.index("\nimplementation\n"):
            continue
        end = heads[index + 1].start() if index + 1 < len(heads) else len(clean)
        body = re.search(r"\bbegin\b", clean[head.start():end], re.I)
        if body is None:
            continue
        start = head.start() + body.start()
        line = clean[:start].count("\n") + 1
        entries = {(seg, at) for ln, seg, at in points if ln == line}
        if entries:
            yield head[1], entries, bool(re.match(r"begin\s*end\s*;", clean[start:], re.I))


@unittest.skipUnless(image_present(get_toolchain("delphi-1.0").image), "local pinned Delphi compiler image required")
class GraphicsProviderTest(unittest.TestCase):
    def check_provider(self, image, mapping, source):
        owner, start, size = _scope(mapping)
        self.assertEqual(image.segments[owner][2] & 0x40, 0x40, "Graphics must preload")
        self.assertGreater(size, 0)
        code = image.seg_bytes(owner)[start:start + size]
        # These are independent pristine SDK member hashes, not provider snapshots.
        for length, _, digest in MEMBERS:
            hits = [at for at in range(len(code) - length + 1)
                    if hashlib.sha256(code[at:at + length]).hexdigest() == digest]
            self.assertEqual(len(hits), 1, digest)
        points = _points(mapping)
        retained = list(_retained_definitions(source, points))
        self.assertTrue(retained)
        return owner, points, retained

    def test_asset_free_public_roots_with_stock_controls_and_forms(self):
        (ROOT / ".scratch").mkdir(exist_ok=True)
        with tempfile.TemporaryDirectory(dir=ROOT / ".scratch") as temporary:
            work = Path(temporary)
            (work / "MINIPROB.DPR").write_text(PROBE)
            image, mapping = _compile(work, "MINIPROB.DPR")
            self.check_provider(image, mapping, (work / "GRAPHICS.PAS").read_text())
            # No source replacements or extracted SDK DCUs enter this fixture.
            self.assertFalse((work / "CONTROLS.PAS").exists())
            self.assertFalse((work / "FORMS.PAS").exists())

    @unittest.skipUnless(
        (ROOT / "original/holiday_en.exe").is_file()
        and (ROOT / "src/main/DATAVAL.PAS").is_file(),
        "local English reference and generated game assets required",
    )
    def test_english_provider_preserves_stock_sdk_output(self):
        import gen_forms
        from rebrew.config import load_config

        config = load_config(root=ROOT, target="english")
        flags = [*config.cflags.split(), "-GS", "-GD"]
        with tempfile.TemporaryDirectory(dir=ROOT / ".scratch") as temporary:
            work = Path(temporary)
            with locked(ROOT, quiet=True):
                for path in (ROOT / "src/main").iterdir():
                    if (path.is_file() and path.suffix.upper() in {".PAS", ".DPR", ".INC", ".RES"}
                            and path.name != "GRAPHICS.PAS"):
                        shutil.copyfile(path, work / path.name)
                forms = gen_forms.load_forms(target="english")
                (work / "HOLIDAYE.RES").write_bytes(gen_forms.resource(
                    forms, (ROOT / "original/holiday_en.exe").read_bytes()))
            stock = compile_ne(work / "HOLIDAY.DPR", workdir=work / "stock",
                               extra_args=flags, map_file=True).exe_path.read_bytes()
            for name in ("GRAPHICS.PAS", "SDKPRIM.INC"):
                shutil.copyfile(ROOT / "src/runtime" / name, work / name)
            rebuilt = compile_ne(work / "HOLIDAY.DPR", workdir=work / "rebuilt",
                                 extra_args=flags, map_file=True).exe_path.read_bytes()
            self.assertEqual(rebuilt, stock)

    @unittest.skipUnless(
        REFERENCE.is_file() and (ROOT / "src/main/HOLIDAY.RES").is_file(),
        "local German reference and staged form resource required",
    )
    def test_actual_german_provider_extent_flags_and_retained_bodies(self):
        import decompile

        (ROOT / ".scratch").mkdir(exist_ok=True)
        with tempfile.TemporaryDirectory(dir=ROOT / ".scratch") as temporary:
            work = Path(temporary)
            with locked(ROOT, quiet=True):
                for path in (ROOT / "src/main").iterdir():
                    if (path.is_file() and path.suffix.upper() in {".PAS", ".DPR", ".INC", ".RES"}
                            and path.name not in {"DATAVAL.PAS", "POOLS.PAS", "TABLES.PAS"}):
                        shutil.copyfile(path, work / path.name)
                for name in ("DATAVAL.PAS", "POOLS.PAS", "TABLES.PAS"):
                    self.assertFalse((work / name).exists(), name)
                image, mapping = _compile(work, "HOLIDAY.DPR")
            source = (work / "GRAPHICS.PAS").read_text()
            owner, points, retained = self.check_provider(image, mapping, source)
            self.assertEqual([name for name, _, empty in retained
                              if empty and name != "TCanvas.CreateHandle"], [])
            from optimize_executable import optimize

            raw = work / "FRESH.EXE"
            packaged = work / "PACKAGED.EXE"
            raw.write_bytes(image.data)
            optimize(raw, packaged, ROOT / "toolchain/W8LOSS.EXE", work / "optimizer")
            self.assertEqual(packaged.read_bytes(), REFERENCE.read_bytes())
            native = NeImage(REFERENCE)
            self.assertEqual(image.segments[owner][1], 28229)
            self.assertEqual(image.segments[owner][1:], native.segments[28][1:])
            empty = [(name, entries) for name, entries, is_empty in retained if is_empty]
            self.assertEqual([name for name, _ in empty], ["TCanvas.CreateHandle"])
            self.assertEqual(len(empty[0][1]), 1)
            seg, entry = next(iter(empty[0][1]))
            self.assertEqual(image.seg_bytes(seg)[entry:entry + 7], native.seg_bytes(28)[8114:8121])
            # Bind the changed open mode to its actual source line in this build.
            text = "  Stream := TFileStream.Create(Filename, fmOpenRead or fmShareDenyNone);"
            self.assertEqual(source.count(text), 1)
            line = source[:source.index(text)].count("\n") + 1
            entries = {(seg, at) for ln, seg, at in points if ln == line}
            self.assertEqual(len(entries), 1)
            seg, entry = next(iter(entries))
            end = min(at for _, s, at in points if s == seg and at > entry)
            instructions = list(decompile.engine().disasm(image.seg_bytes(seg)[entry:end], entry))
            self.assertEqual(sum(i.mnemonic == "push" and i.op_str == "0x40"
                                 for i in instructions), 1)
            self.assertTrue(any(i.mnemonic == "lcall" for i in instructions))


if __name__ == "__main__":
    unittest.main()
