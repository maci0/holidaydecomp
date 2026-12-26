"""Decode Holiday Island's LAN protocol (src/plus/lan/LANPLAY.PAS, LANWORLD.PAS)."""

from __future__ import annotations

import collections
import contextlib
import struct
import subprocess
from dataclasses import dataclass, field

PORT = 17492
MAX_HEADER = 4  # bytes: kind + size * 8, seven bits to a byte, lowest first
REPLY = struct.Struct("<6i")
MOMENTS = {0: "pointer", 3: "sound", 4: "pointer", 9: "view", 15: "news"}  # by size, as LANPLAY.PAS tells them apart
MAX_STATE = 8 * 1024 * 1024
HELLO = b"Holiday LAN protocol HILAN007"  # WireHello in LANPLAY.PAS
KINDS = {0: "moment", 1: "hello", 2: "approved", 3: "declined", 4: "busy", 5: "state", 6: "action", 7: "note"}
MAP_SIDE = 251
GRID = MAP_SIDE * MAP_SIDE
COARSE = 126 * 126
GRIDS = ("height", "ground", "structure", "slope", "variant", "owner", "rating")
HEADER_BYTES = 21216
WORLD_MAP_BYTES = GRID * len(GRIDS) + COARSE + 126 * MAP_SIDE * 2
RECORD_BYTES = {"placements": 8, "first": 15, "second": 15, "regions": 9}


@dataclass
class World:
    """The fields of one TWorldHeader and its map that the tests compare."""

    data: bytes
    figures: int = 0

    def __post_init__(self) -> None:
        self.version, self.company, self.outcome = struct.unpack_from("<HBB", self.data, 0)
        self.day, self.month = self.data[7], self.data[8]
        self.year, = struct.unpack_from("<H", self.data, 275)
        self.status = self.data[10:10 + self.data[9]].decode("cp1252")
        self.status_serial, self.status_code = struct.unpack_from("<IH", self.data, 265)
        names = (self.data[286 + 33 * i:319 + 33 * i] for i in range(8))
        self.names = tuple(name[1:1 + name[0]].decode("cp1252", "replace") for name in names)
        self.balance = struct.unpack_from("<8i", self.data, 550)
        self.loan = struct.unpack_from("<8i", self.data, 582)
        self.advertising = tuple(self.data[682:690])
        self.renovation = tuple(self.data[698:700])
        counts = struct.unpack_from("<4H", self.data, HEADER_BYTES - 8)
        self.counts = dict(zip(RECORD_BYTES, counts))
        expected = HEADER_BYTES + WORLD_MAP_BYTES + sum(n * RECORD_BYTES[k] for k, n in self.counts.items())
        if self.version != 7 or len(self.data) != expected:
            raise ValueError(f"world version {self.version}, {len(self.data)} bytes, expected {expected}")

    def grid(self, name: str) -> bytes:
        start = HEADER_BYTES + GRIDS.index(name) * GRID
        return self.data[start:start + GRID]

    def values(self) -> dict[str, int]:
        """Every number a script can compare; the suffix is the company."""
        owner = self.grid("owner")
        result = {"company": self.company, "outcome": self.outcome, "status": self.status_serial,
                  "date": self.year * 10000 + self.month * 100 + self.day,
                  "ground": sum(self.grid("ground")), "height": sum(self.grid("height")), **self.counts, "actors": self.figures,
                  "companies": self.data[4], "rivals": sum(owner.count(i) for i in range(self.company + 1, 9))}
        for i in (0, 1):
            result |= {f"balance{i + 1}": self.balance[i], f"loan{i + 1}": self.loan[i],
                       f"advertising{i + 1}": self.advertising[i], f"renovation{i + 1}": self.renovation[i],
                       f"tiles{i + 1}": owner.count(i + 1)}
        return result


@dataclass
class State:
    """What a state message brings besides the world."""

    turn: int  # the number the guest puts on its actions, 0 while it may not act
    ticks: int
    sounds: int
    ping: float  # milliseconds, 0 without a new measurement


class StateReader:
    """Decodes state messages with LANREAD.EXE, which is built from the game's own coder."""

    def __init__(self, command: list[str]) -> None:
        self.process = subprocess.Popen(command, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)

    def restart(self) -> None:
        """A new connection starts without a world."""
        self.send(struct.pack("<i", -1))

    def send(self, data: bytes) -> None:
        assert self.process.stdin
        self.process.stdin.write(data)
        self.process.stdin.flush()

    def receive(self, size: int) -> bytes:
        assert self.process.stdout
        data = self.process.stdout.read(size)
        if len(data) != size:
            raise ValueError("LANREAD.EXE stopped")
        return data

    def decode(self, body: bytes) -> tuple[World, State]:
        self.send(struct.pack("<i", len(body)) + body)
        size, turn, figures, ticks, sounds, ping = REPLY.unpack(self.receive(REPLY.size))
        if size < 0:
            raise ValueError("a damaged state message")
        return World(self.receive(size), figures), State(turn, ticks, sounds, ping / 10)

    def close(self) -> None:
        assert self.process.stdin
        with contextlib.suppress(OSError):
            self.process.stdin.close()
        self.process.wait(timeout=300)  # a busy Docker removes containers slowly


@dataclass
class Decoder:
    """One direction of a connection: splits its bytes into packets and counts them."""

    buffer: bytearray = field(default_factory=bytearray)
    packets: collections.Counter = field(default_factory=collections.Counter)
    traffic: collections.Counter = field(default_factory=collections.Counter)

    def feed(self, chunk: bytes) -> list[tuple[str, bytes]]:
        self.buffer += chunk
        done = []
        while True:
            header = 0
            for at, value in enumerate(self.buffer[:MAX_HEADER]):
                header |= (value & 127) << 7 * at
                if value < 128:
                    break
            else:
                if len(self.buffer) >= MAX_HEADER:
                    raise ValueError("bad packet header")
                return done
            start, number, size = at + 1, header & 7, header >> 3
            if number not in KINDS or size > MAX_STATE:
                raise ValueError(f"bad packet kind {number} size {size}")
            if len(self.buffer) < start + size:
                return done
            body = bytes(self.buffer[start:start + size])
            del self.buffer[:start + size]
            kind = KINDS[number]
            if kind == "hello" and body != HELLO:
                raise ValueError(f"unknown version {body!r}")
            self.packets[kind] += 1
            self.traffic[kind] += start + size
            done.append((kind, body))
