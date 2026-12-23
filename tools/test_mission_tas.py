"""Check the mission replay's script parser, dump reader and comparison. The replays themselves need Docker."""
from pathlib import Path
import struct
import sys
import zlib

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parent / "mission"))
import replay  # noqa: E402

SCRIPTS = sorted((Path(__file__).resolve().parent / "mission" / "scripts").glob("*.tas"))


def first_child(link: bytes, tourists: bytes, count: int) -> bytes:
    return bytes(8) + link + bytes(11) + tourists + bytes([count])


def dump(tick: int = 1, child: bytes = b"", seed: int = 7, **changed: bytes) -> bytes:
    regions = struct.pack("<H", 0) + struct.pack("<H", 1 if child else 0) + child + bytes(4)
    contents = {name: bytes(4) for name in replay.SECTIONS} | {
        "regions": regions, "economy": bytes(replay.WINDOW_BYTES + 8), "render": bytes(replay.DRAWING[1] + 8)} | changed
    ends, state = [], b""
    for name in replay.SECTIONS:
        state += contents[name]
        ends.append(len(state))
    return state + replay.TRAILER.pack(seed, tick, 320, 0, 0, *ends)


def record(path: Path, states: list[bytes]) -> Path:
    previous = b""
    with path.open("wb") as stream:
        for state in states:
            replay.write_state(stream, state, previous)
            previous = state
    return path


@pytest.mark.parametrize("script", SCRIPTS, ids=lambda path: path.stem)
def test_scripts_parse(script: Path) -> None:
    menu, steps, end, _ = replay.parse(script)
    assert menu and steps and end >= steps[-1][0]


def test_a_click_is_pressed_for_one_tick(tmp_path: Path) -> None:
    script = tmp_path / "x.tas"
    script.write_text("menu 1 2\n5 click TForm 3 4  # note\n7 key TForm 112\n9 end\n")
    assert replay.parse(script) == ([(1, 2)], [(5, "down", "TForm", 3, 4), (6, "up", "TForm", 3, 4), (7, "key", "TForm", 112, 0)], 9, 0)


def test_map_tiles_auctions_and_the_outcome(tmp_path: Path) -> None:
    script = tmp_path / "x.tas"
    script.write_text("2 auctions leave\n3 center 40 50\n5 place 40 50 3\n8 auctions attend\n9 end won\n")
    main = "THauptschirm"
    assert replay.parse(script) == ([], [
        (2, "leave", "TAuktionsform", 1, 0), (3, "center", main, 40, 50),
        (5, "center", main, 40, 49), (5, "move", main, 320, 270), (6, "down", main, 320, 270), (7, "up", main, 320, 270),
        (8, "leave", "TAuktionsform", 0, 0)], 9, 1)


def test_names_with_blanks_before_the_extension_are_added(tmp_path: Path) -> None:
    for folder in ("data", "GRAFIK"):
        (tmp_path / folder).mkdir()
    (tmp_path / "data" / "Filename.dat").write_text("hai     .bmp\nshark.bmp\ngone    .bmp\n../up   .bmp\n")
    (tmp_path / "GRAFIK" / "HAI.BMP").write_bytes(b"picture")
    replay.add_padded_names(tmp_path)
    assert {path.name for path in (tmp_path / "GRAFIK").iterdir()} == {"HAI.BMP", "hai     .bmp"}
    assert (tmp_path / "GRAFIK" / "hai     .bmp").read_bytes() == b"picture"


@pytest.mark.parametrize("text", ["5 move TForm 1 2\n", "5 move TForm 1 2\n4 move TForm 1 2\n9 end\n", "5 move TForm 1 2\n4 end\n",
                                  "5 jump TForm 1 2\n9 end\n", "5 auctions skip\n9 end\n", "9 end maybe\n", "5 place 1 2\n9 end\n",
                                  "5 move TForm 1 x\n9 end\n"])
def test_bad_scripts_are_refused(tmp_path: Path, text: str) -> None:
    script = tmp_path / "x.tas"
    script.write_text(text)
    with pytest.raises(replay.Failure):
        replay.parse(script)


def test_addresses_and_unused_entries_do_not_count_but_used_ones_do() -> None:
    one = dump(child=first_child(b"\1\2\3\4", b"\5" * 4 + b"\6" * 16, 1))
    assert not replay.differences(one, dump(child=first_child(b"\4\3\2\1", b"\5" * 4 + b"\7" * 16, 1)))
    assert set(replay.differences(one, dump(child=first_child(b"\1\2\3\4", b"\7" * 4 + b"\6" * 16, 1)))) == {"regions"}


def test_drawing_variables_and_main_height_do_not_count_but_their_neighbours_do() -> None:
    def render(at: int) -> bytes:
        return bytes(at) + b"\1" + bytes(replay.DRAWING[1] + 7 - at)

    def economy(at: int) -> bytes:
        return bytes(8 + at) + b"\1" + bytes(replay.WINDOW_BYTES - 1 - at)

    first, last = replay.DRAWING
    height = replay.MAIN_HEIGHT
    assert not replay.differences(dump(), dump(render=render(first)))
    assert not replay.differences(dump(), dump(render=render(last - 1), economy=economy(height)))
    assert set(replay.differences(dump(), dump(render=render(first - 1)))) == {"render"}
    assert set(replay.differences(dump(), dump(render=render(last)))) == {"render"}
    assert set(replay.differences(dump(), dump(economy=economy(height + 2)))) == {"windows"}
    assert set(replay.differences(dump(), dump(economy=economy(-1)))) == {"economy"}


def test_a_region_list_of_the_wrong_length_is_an_error() -> None:
    with pytest.raises(replay.Failure):
        replay.sections(dump(regions=bytes(9)))


def test_compare_names_the_first_tick_of_every_section(tmp_path: Path) -> None:
    mine = [dump(tick) for tick in range(1, 6)]
    other = [dump(1), dump(2), dump(3, calendar=b"\1\0\0\0"), dump(4, calendar=b"\2\0\0\0", seed=8), dump(5, core=bytes(9))]
    first, second = record(tmp_path / "a", mine), record(tmp_path / "b", other)
    assert list(replay.read_recording(second)) == other  # also when the size changes
    assert replay.compare(first, first) == (5, {})
    ticks, found = replay.compare(first, second)
    assert ticks == 5
    assert {name: tick for name, (tick, _) in found.items()} == {"calendar": 3, "random": 4, "core": 5}


def test_recordings_of_different_length_do_not_compare_as_identical(tmp_path: Path) -> None:
    with pytest.raises(ValueError):
        replay.compare(record(tmp_path / "a", [dump(1)]), record(tmp_path / "b", [dump(1), dump(2)]))


def test_a_damaged_recording_is_an_error(tmp_path: Path) -> None:
    path = record(tmp_path / "a", [dump(1)])
    path.write_bytes(path.read_bytes()[:-9])
    with pytest.raises(zlib.error):
        list(replay.read_recording(path))
