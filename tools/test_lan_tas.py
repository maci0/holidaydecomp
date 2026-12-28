"""Check the LAN replay runner's protocol decoder and its scripts. The replays themselves need Docker."""
from pathlib import Path
import re
import struct
import sys

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parent / "lan"))
import tas  # noqa: E402
import wire  # noqa: E402

GAME = Path(__file__).resolve().parents[1] / "src/plus/lan"
HELLO = wire.HELLO.pack(wire.VERSION, 0x12345678)
SCRIPTS = sorted((Path(__file__).resolve().parent / "lan" / "scripts").glob("*.tas"))


def packet(kind: int, body: bytes = b"") -> bytes:
    header, rest = bytearray(), kind | len(body) << 3
    while rest > 127:
        header.append(rest & 127 | 128)
        rest >>= 7
    return bytes(header) + bytes([rest]) + body


def record_size(source: str, record: str) -> int:
    """Bytes of a packed record in the game's source."""
    widths = {"Boolean": 1, "Byte": 1, "ShortInt": 1, "Word": 2, "LongInt": 4, "LongWord": 4}
    fields = source.split(f" {record} = packed record")[1].split("end;")[0]
    return sum(len(names.split(",")) * (widths.get(kind) or record_size(source, kind))
               for names, kind in re.findall(r"([\w, ]+): (\w+);", fields))


@pytest.mark.parametrize("step", [1, 5, 4096])
def test_packets_are_split_wherever_the_bytes_arrive(step: int) -> None:
    sent = [("hello", HELLO), ("state", b""), ("state", b"x" * 15), ("state", b"y" * 16), ("state", b"z" * 3000), ("note", b"")]
    numbers = {name: number for number, name in wire.KINDS.items()}
    stream = b"".join(packet(numbers[kind], body) for kind, body in sent)
    decoder = wire.Decoder()
    assert [found for at in range(0, len(stream), step) for found in decoder.feed(stream[at:at + step])] == sent
    assert decoder.packets["state"] == 4
    assert decoder.traffic["state"] == 1 + 16 + 18 + 3003


def test_first_message_is_the_one_of_the_game() -> None:
    source = (GAME / "LANPLAY.PAS").read_text("latin-1")
    assert f"WireHello: array[0..28] of Char = 'Holiday LAN protocol HILAN{wire.VERSION:03}';" in source
    assert record_size(source, "THello") == wire.HELLO.size


def test_start_header_has_the_size_of_the_game() -> None:
    source = (GAME / "LANCODE.PAS").read_text("latin-1")
    assert f"LanHeaderBytes = {len(wire.start_header())};" in source


def test_moments_are_told_apart_by_the_sizes_of_the_game() -> None:
    source = (GAME / "LANPLAY.PAS").read_text("latin-1") + (GAME / "LANCODE.PAS").read_text("latin-1")
    near = re.search(r"TNearCursor = array\[0\.\.(\d+)\] of Byte;", source)
    assert near
    sizes = [(0, "pointer"), (int(near[1]) + 1, "pointer")]
    for name, record in (("pointer", "TLanCursor"), ("view", "TViewPlace"), ("view", "TWholeView"), ("sound", "TLoneSound"),
                         ("hash", "TWorldHash"), ("news", "TLanNews")):
        sizes.append((record_size(source, record), name))
    assert dict(sizes) == wire.MOMENTS
    assert len(sizes) == len(wire.MOMENTS)


def test_world_hash_moment_packet_and_counters() -> None:
    decoded = wire.Decoder().feed(bytes.fromhex("40ffffffffdeadbeef"))
    assert decoded == [("moment", bytes.fromhex("ffffffffdeadbeef"))]
    assert wire.MOMENTS[len(decoded[0][1])] == "hash"
    assert {"hashes", "desyncs"} <= set(tas.COUNTED)


@pytest.mark.parametrize("data", [packet(1, b"HIL4"), packet(1, wire.HELLO.pack(wire.VERSION - 1, 0)), b"\xff" * 4, b"\xfd\xff\xff\x7f"])
def test_bad_packets_are_rejected(data: bytes) -> None:
    with pytest.raises(ValueError):
        wire.Decoder().feed(data)


# Answers like LANREAD.EXE: the reply for each message is the message itself. A new connection brings the start header.
ECHO = """
import struct, sys
while size := sys.stdin.buffer.read(4):
    size, = struct.unpack("<i", size)
    if size < 0:
        sys.stdin.buffer.read(HEADER_BYTES)
    else:
        sys.stdout.buffer.write(sys.stdin.buffer.read(size))
        sys.stdout.buffer.flush()
"""


def world_bytes(version: int = 7) -> bytes:
    data = bytearray(wire.HEADER_BYTES + wire.WORLD_MAP_BYTES + 8)
    struct.pack_into("<HBB", data, 0, version, 2, 0)
    data[7], data[8] = 14, 2
    struct.pack_into("<H", data, 275, 1996)
    struct.pack_into("<H", data, wire.HEADER_BYTES - 8, 1)  # one placement
    return bytes(data)


def test_state_reader_returns_the_world_and_the_rest_of_the_message(tmp_path: Path) -> None:
    program = tmp_path / "echo.py"
    program.write_text(ECHO.replace("HEADER_BYTES", str(wire.HEADER_BYTES)))
    reader = wire.StateReader([sys.executable, str(program)])
    try:
        reader.restart()
        world = world_bytes()
        found, state = reader.decode(wire.REPLY.pack(len(world), 7, 3, 30, 2, 415) + world)
        assert state == wire.State(turn=7, ticks=30, sounds=2, ping=41.5)
        values = found.values()
        assert (values["company"], values["date"], values["placements"], values["actors"]) == (2, 19960214, 1, 3)
        old = world_bytes(version=6)
        for damaged in (wire.REPLY.pack(-1, 0, 0, 0, 0, 0), wire.REPLY.pack(len(old), 0, 0, 0, 0, 0) + old):
            with pytest.raises(ValueError):
                reader.decode(damaged)
    finally:
        reader.close()


def test_fixed_seed_replaces_randomize(tmp_path: Path) -> None:
    exe, symbols = tmp_path / "GAME.EXE", tmp_path / "GAME.MAP"
    image = bytearray(0x600)
    struct.pack_into("<I", image, 60, 0x80)
    struct.pack_into("<HI", image, 0x86, 2, 0)
    struct.pack_into("<H", image, 0x80 + 20, 0xE0)
    struct.pack_into("<I", image, 0x80 + 52, 0x400000)
    for i, (name, address, offset) in enumerate([(b"CODE", 0x1000, 0x400), (b"DATA", 0x2000, 0x500)]):
        struct.pack_into("<8s4I", image, 0x80 + 24 + 0xE0 + 40 * i, name, 0x100, address, 0x100, offset)
    exe.write_bytes(image)
    symbols.write_text(" 0001:00000010       Randomize\n 0002:00000008       RandSeed\n")
    tas.fix_seed(exe, symbols, 5)
    assert exe.read_bytes()[0x410:0x41B] == b"\xc7\x05" + struct.pack("<II", 0x402008, 5) + b"\xc3"


class Line:
    """Stands in for the proxy: a world with these values."""

    def __init__(self, **values: int) -> None:
        self.found = values

    def values(self) -> dict[str, int]:
        return self.found


@pytest.mark.parametrize(("marked", "date", "balance", "holds", "compared"), [
    (19960129, 19960131, 994801, True, True), (19960129, 19960131, 989602, False, True), (19960129, 19960201, 989602, True, False),
    (19960201, 19960201, 989602, True, False), (19960201, 19960202, 989602, True, False), (19960202, 19960203, 989602, False, True)])
def test_balances_are_not_compared_across_the_monthly_charges(marked: int, date: int, balance: int, holds: bool, compared: bool,
                                                              monkeypatch: pytest.MonkeyPatch,
                                                              capsys: pytest.CaptureFixture[str]) -> None:
    session = object.__new__(tas.Session)
    session.marked = {"date": marked, "balance1": 994801, "loan1": 0}
    line = Line(date=date, balance1=balance, loan1=5000)
    monkeypatch.setattr(session, "line", lambda: line)
    assert session.compare("balance1", "==", "mark") is holds
    assert ("not compared" in capsys.readouterr().out) is not compared
    assert not session.compare("loan1", "==", "mark")
    assert not session.compare("balance1", "==", "1")


@pytest.mark.parametrize(("starting", "answers", "calls"), [(False, [""], 1), (True, ["", "", "holiday-tas-1-host\n"], 3)])
def test_a_container_that_docker_creates_late_is_removed(starting: bool, answers: list[str], calls: int,
                                                         monkeypatch: pytest.MonkeyPatch) -> None:
    player = object.__new__(tas.Player)
    player.container, player.starting = "holiday-tas-1-host", starting
    made: list[tuple[str, ...]] = []

    def run(*command: str, **_: object) -> str:
        made.append(command)
        return answers[len(made) - 1]

    monkeypatch.setattr(tas, "run", run)
    monkeypatch.setattr(tas.time, "sleep", lambda _: None)
    player.stop()
    assert made == [("docker", "rm", "-f", player.container)] * calls


@pytest.mark.parametrize("script", SCRIPTS, ids=lambda p: p.stem)
def test_scripts_parse_and_start_both_players(script: Path) -> None:
    steps = [words for _, words in tas.parse(script)]
    assert {tuple(words[:2]) for words in steps} >= {("start", "host"), ("start", "guest")}
    assert {words[0] for words in steps} <= set(help_verbs())


def help_verbs() -> list[str]:
    """The verbs the runner's help lists."""
    text = (tas.__doc__ or "").split("group words:")[1].split("Names:")[0].replace(" | ", "|").replace(" [SECONDS]", "")
    return [verb for line in text.splitlines() if line.strip() for verb in line.split()[0].split("|")]
