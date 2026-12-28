"""The Win32 linker pads, drops and reorders typed constants and widens Integer, so no Win32
declaration may rely on the retail data segment or stack layout."""
from pathlib import Path
import re
import unittest

import decompile
import pascal_source

ROOT = Path(__file__).resolve().parent.parent
EDITIONS = [frozenset({"WIN32", *extra}) for extra in (
    (), ("EXPANDED", "ERWEITERT"), ("EXPANDED", "ENGLISH"), ("EXPANDED", "ENGLISH", "PLUS"))]
PLUS_EDITION = EDITIONS[-1]
SIZES = {"byte": 1, "shortint": 1, "char": 1, "boolean": 1, "word": 2, "smallint": 2,
         "integer": 4, "longint": 4, "pointer": 4, "uibase.tbyteset": 32}
NUMBER = r"-?(?:\$[0-9A-Fa-f]+|\d+)"
DATA_SEGMENT = 34


def compiled(path: Path, defines: frozenset[str]) -> str:
    """The source text one edition compiles, without comments."""
    out, active = [], []
    for piece in re.split(r"(\{[^}]*\})", path.read_text(encoding="latin-1")):
        if directive := pascal_source.CONDITIONAL.fullmatch(piece):
            kind = directive[1].upper()
            if kind == "ENDIF":
                active.pop()
            elif kind == "ELSE":
                active[-1] = not active[-1]
            else:
                active.append((directive[2].upper() in defines) == (kind == "IFDEF"))
        elif all(active) and not piece.startswith("{"):
            out.append(piece)
    return "".join(out)


def size_of(kind: str) -> int | None:
    """Win32 bytes of a type, or None for a named type this test does not resolve."""
    kind = kind.strip()
    if match := re.fullmatch(r"array\[([^\]]+)\] of (.+)", kind, re.S):
        size = size_of(match[2])
        for bounds in match[1].split(","):
            limits = re.fullmatch(rf"\s*({NUMBER})\.\.({NUMBER})\s*", bounds)
            if size is None or not limits:
                return None
            low, high = (int(text.replace("$", "0x"), 0) for text in limits.groups())
            size *= high - low + 1
        return size
    if match := re.fullmatch(r"string\[(\d+)\]", kind):
        return int(match[1]) + 1
    return SIZES.get(kind.lower())


def constants(text: str) -> dict[str, tuple[int, str]]:
    """{name: (bytes, initializer)} of the initialized chunks."""
    rows = re.findall(r"(?m)^  (\w+): ([^=;]+?) = ([^;]*);", text)
    return {name: (size, value) for name, kind, value in rows if (size := size_of(kind))}


class Win32DataTest(unittest.TestCase):
    def test_plus_scenario_load_retains_configured_main_window_dimensions(self):
        source = ROOT / "src/main"
        for defines in (PLUS_EDITION,):
            session = compiled(source / "SESSION.PAS", defines)
            self.assertIn("RestoreGeometry := (WindowIndex <> WindowIndexMainScreen)", session)
            for dimension in ("Width", "Height"):
                self.assertRegex(session, rf"if RestoreGeometry then\s+{dimension} := GeometryValue;")
            screen = compiled(source / "SCHIRM.PAS", defines)
            self.assertIn(
                "SetBounds(Left, Top, MainControlLayoutRows[WindowRow].Width, MainControlLayoutRows[WindowRow].Height);",
                screen,
            )
            activation = screen.split("procedure THauptschirm.ActivateMainWindowAfterStartup;")[-1]
            self.assertLess(activation.index("  Show;"), activation.index("  AnimationsTimer.Enabled := True;"))

    def test_only_plus_looks_for_german_retail_media(self):
        for defines in EDITIONS:
            text = compiled(ROOT / "src/main/STATEIO.PAS", defines)
            with self.subTest(defines=defines):
                self.assertEqual(text.count("MAP.GermanRetailMedia :="), int(defines == PLUS_EDITION))
                self.assertIn("FileExists(MAP.GameDataDirectory + 'Modatyp.dat')", text)

    def test_win32_scenario_saves_open_read_only(self):
        for defines in EDITIONS:
            monitor = compiled(ROOT / "src/main/MONITOR.PAS", defines)
            self.assertRegex(monitor, r"FileMode := fmOpenRead or fmShareDenyWrite;\s+try\s+Reset\(StateFile, 1\);")
            self.assertRegex(monitor, r"OpenSaveRead\(StateFile, FileName\);\s+try\s+BlockRead\(StateFile, Header, 6\);")

    def test_single_tile_overview_updates_use_tile_endpoints(self):
        source = ROOT / "src/main"
        for defines in EDITIONS:
            data = re.sub(r"\s+", " ", compiled(source / "DATEN.PAS", defines))
            self.assertEqual(data.count("RefreshOverviewChangedArea( TileX, TileY, TileX, TileY);"), 2)
            self.assertIn("RefreshOverviewPlacementArea( XY.X, XY.Y, XY.X, XY.Y);", data)
            overview = compiled(source / "UEMAP2.PAS", defines)
            self.assertIn("if (FirstCellX > LastCellX) or (FirstCellY > LastCellY) then Exit;", overview)
            self.assertIn("RightPixel := MinInt32(MapImageWidth,", overview)
            self.assertIn("if (LeftPixel <= RightPixel) and (TopPixel <= BottomPixel) then", overview)

    def test_views_stay_inside_their_constant(self):
        for defines in EDITIONS:
            for path in sorted((ROOT / "src/data").glob("*.INC")):
                text = compiled(path, defines)
                chunks = constants(text)
                for name, kind, base in re.findall(r"(?m)^  (\w+): ([^=;]+?) absolute (\w+);", text):
                    size = size_of(kind)
                    if size and base in chunks:
                        with self.subTest(file=path.name, view=name):
                            self.assertLessEqual(size, chunks[base][0])

    def test_packed_tiles_do_not_overlay_separate_variables(self):
        for defines in EDITIONS:
            for path in sorted((ROOT / "src/main").glob("*.PAS")):
                # Globals keep their declared order; only parameters and locals move.
                text = re.split(r"(?mi)^implementation\b", compiled(path, defines))[-1]
                for view in re.finditer(r"LongInt absolute (\w+);|PLongIntValue\(@(\w+)\)", text):
                    name = view[1] or view[2]
                    owner = re.findall(rf"\b{name}\b(?:\s*,\s*\w+)*\s*:\s*(\w+)", text[:view.start()])
                    if owner:
                        with self.subTest(file=path.name, variable=name):
                            self.assertNotIn(owner[-1].lower(), {"integer", "smallint", "word"})

    def test_every_win32_program_assembles_the_spanning_tables(self):
        for defines in EDITIONS:
            uses = compiled(ROOT / "src/main/HOLIDAY.DPR", defines).split("uses", 1)[1].split(";", 1)[0]
            self.assertIn("SPANDATA", uses)

    @unittest.skipUnless(decompile.ORIGINAL.is_file(), "local native executable required")
    def test_spanning_tables_copy_each_chunk_from_its_retail_address(self):
        text = (ROOT / "src/win32/SPANDATA.PAS").read_text()
        const_offsets = {
            name: int(value, 16)
            for name, value in re.findall(r"  (\w+)\s*=\s*\$([0-9A-Fa-f]+);", text)
        }
        copies = re.findall(r"  Copy\((\w+)\.(\w+), SizeOf\(\1\.\2\), (\$[0-9A-Fa-f]+|\w+)\);", text)
        self.assertEqual(len(copies), text.count("  Copy("))
        data = decompile.Image(decompile.ORIGINAL).segments[DATA_SEGMENT].data
        for unit, name, address in copies:
            offset = int(address[1:], 16) if address.startswith("$") else const_offsets[address]
            size, value = constants(compiled(ROOT / f"src/data/{unit}.INC", EDITIONS[0]))[name]
            chunk = bytes(int(byte, 16) for byte in re.findall(r"\$([0-9A-Fa-f]{2})", value))
            with self.subTest(chunk=name):
                self.assertEqual(len(chunk), size)
                self.assertEqual(chunk, data[offset:offset + size])


if __name__ == "__main__":
    unittest.main()
