"""Replay a two-player input script against HOLIDAY32HD.EXE and check the shared world.

    uv run --frozen python tools/lan/tas.py --game DIR [--guest-game DIR] [--exe EXE] [--out DIR] tools/lan/scripts/*.tas

Host and guest each run under Wine in their own container on a private Docker network, with their own
Xvfb display on this machine. The guest joins a proxy here, which forwards to the host, decodes the
protocol (wire.py), records it and can cut the line. The test copy of the EXE gets a constant random
seed, so a script plays the same island whenever the host has the same data. The game clock follows real time.
The players may have different data. A game without English texts (the German CD) runs with /de instead of /en,
and the runner waits for the German titles of its windows.

Script lines, `#` starts a comment, quotes group words:
    start host|guest [ARGUMENT...]    run the game (/host or /join is added)
    stop PLAYER                       kill that game
    window PLAYER TITLE WxH           wait for a visible window and send later input to it; the size may have
                                      wildcards, as some windows are as wide as their picture
    click|right|move PLAYER X Y       pointer input relative to that window
    build PLAYER X,Y...               click the points in turn until the selected building stands; the island's slopes
                                      depend on the host's data
    click PLAYER built                click where the last `build` succeeded
    drag PLAYER X Y X2 Y2             press, move, release
    key PLAYER KEYS                   as xdotool, e.g. ctrl+s
    type PLAYER TEXT
    shot PLAYER NAME                  screenshot into the output directory
    sleep SECONDS
    cut                               drop the TCP connection
    mark                              remember the world's values
    expect NAME OP VALUE [SECONDS]    wait until it holds; VALUE is a number or `mark`. Balances are not compared with
                                      a mark from another month or a first: during the first both companies pay
    hold NAME OP VALUE SECONDS        it holds the whole time
    named COMPANY NAME [SECONDS]      wait until the company has that name
    asked                             the guest's request to join has reached the host
    connected | disconnected [SECONDS]
    file PLAYER PATH [SECONDS]        a non-empty file exists in that player's game directory
    alive PLAYER
    same X Y WIDTH HEIGHT PERCENT     both selected windows show the same area, up to PERCENT of its pixels; skipped
                                      with --guest-game
    second                            another guest calls the host and must be told it is busy
    latency FIELD X Y X Y COUNT       guest clicks the two points in turn, COUNT times; prints how long FIELD took to change
    inject PLAYER HEX                 send raw bytes to that player, as if from the other
    include FILE                      relative to this script
    bytes NAME                        print and store the traffic since the last `bytes`
Names: see World.values, plus `turn` (nonzero while the guest may act), and since the start `pointer1` and `pointer2`
(places where that player pointed) and `sounds` (sent to the guest).
"""

from __future__ import annotations

import argparse
import collections
import contextlib
import fnmatch
import json
import operator
import os
import re
import shlex
import shutil
import socket
import struct
import subprocess
import sys
import threading
import time
from typing import Any
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from wire import PORT, Decoder, StateReader, World  # noqa: E402

ROOT = next(p for p in Path(__file__).resolve().parents if (p / "rebrew-project.toml").is_file())
IMAGE = "192.168.0.100:5000/rebrew/delphi:1.0-win16"  # Wine 8.0
EXE = "HOLIDAY32HD.EXE"
SEED = 1996
SCREEN = "1280x1024x24"
WAIT = 60.0
LATE_CONTAINER = 300.0
OPERATORS = {"<": operator.lt, ">": operator.gt, "==": operator.eq, "!=": operator.ne,
             "<=": operator.le, ">=": operator.ge}
PLAYERS = ("host", "guest")
MOMENTS = ("pointer1", "pointer2", "sounds")
GERMAN = {"/en": "/de", "Holiday Island LAN - Host": "Holiday Island LAN - Gastgeber",
          "Holiday Island LAN - Guest": "Holiday Island LAN - Gast", "Save LAN game": "LAN-Spiel speichern",
          "Load LAN game": "LAN-Spiel laden"}


class Failure(Exception):
    pass


def run(*command: str, env: dict[str, str] | None = None, check: bool = True, seconds: float = 300) -> str:
    result = subprocess.run(command, env=env, capture_output=True, text=True, timeout=seconds)
    if check and result.returncode:
        raise Failure(f"{shlex.join(command)}: {result.stderr.strip() or result.returncode}")
    return result.stdout


def fix_seed(exe: Path, symbols: Path, seed: int) -> None:
    """Replace System.Randomize by `RandSeed := seed`, at the addresses of the linker map."""
    text = symbols.read_text(encoding="latin-1")
    found = {name: int(offset, 16) for offset, name in
             re.findall(r"^ 000[12]:([0-9A-F]{8})\s+(Randomize|RandSeed)\s*$", text, re.M)}
    data = bytearray(exe.read_bytes())
    pe, = struct.unpack_from("<I", data, 60)
    sections, optional = struct.unpack_from("<H", data, pe + 6)[0], struct.unpack_from("<H", data, pe + 20)[0]
    base, = struct.unpack_from("<I", data, pe + 52)
    table = {}  # section name -> (virtual address, file offset)
    for at in range(pe + 24 + optional, pe + 24 + optional + 40 * sections, 40):
        address, _, offset = struct.unpack_from("<3I", data, at + 12)
        table[bytes(data[at:at + 8]).rstrip(b"\0")] = address, offset
    code = table[b"CODE"][1] + found["Randomize"]
    patch = b"\xc7\x05" + struct.pack("<II", base + table[b"DATA"][0] + found["RandSeed"], seed) + b"\xc3"
    data[code:code + len(patch)] = patch
    exe.write_bytes(data)


class Proxy:
    """Forwards the guest to the host and decodes both directions."""

    def __init__(self, address: str, target: str, record: Path, reader: StateReader) -> None:
        self.reader, self.turn = reader, 0
        self.target, self.record = target, record.open("wb", buffering=0)
        self.lock = threading.Lock()
        self.sockets: list[socket.socket] = []
        self.host, self.guest = Decoder(), Decoder()
        self.sent = {"host": 0, "guest": 0}
        self.acted_at = self.world_at = 0.0  # when the last action and the last world passed
        self.worlds = self.connections = self.asked = 0  # asked: the last connection that sent a hello
        self.moments: collections.Counter = collections.Counter()  # pointers of either player, and sounds
        self.error = ""
        self.world: World | None = None
        self.listener = socket.create_server((address, PORT))
        threading.Thread(target=self.accept, daemon=True).start()

    def accept(self) -> None:
        with contextlib.suppress(OSError):
            while True:
                guest, _ = self.listener.accept()
                try:
                    host = socket.create_connection((self.target, PORT), timeout=5)
                except OSError:
                    guest.close()
                    continue
                host.settimeout(None)
                with self.lock:
                    packets = self.host.packets, self.host.traffic, self.guest.packets, self.guest.traffic
                    self.host, self.guest = Decoder(packets=packets[0], traffic=packets[1]), Decoder(packets=packets[2], traffic=packets[3])
                    self.world = None
                    self.reader.restart()
                    self.sockets = [host, guest]
                    self.connections += 1
                for name, source, sink in (("host", host, guest), ("guest", guest, host)):
                    threading.Thread(target=self.pump, args=(name, source, sink, self.connections), daemon=True).start()

    def pump(self, name: str, source: socket.socket, sink: socket.socket, serial: int) -> None:
        with contextlib.suppress(OSError):
            while chunk := source.recv(65536):
                now = time.monotonic()
                sink.sendall(chunk)
                with self.lock:
                    if serial != self.connections:
                        break
                    self.sent[name] += len(chunk)
                    self.record.write(struct.pack("<dBI", time.monotonic(), PLAYERS.index(name), len(chunk)) + chunk)
                    try:
                        for kind, body in getattr(self, name).feed(chunk):
                            if kind == "hello":
                                self.asked = serial
                            if kind == "action":
                                self.acted_at = now
                            if kind == "moment":
                                self.moments["sounds" if len(body) == 3 else f"pointer{PLAYERS.index(name) + 1}"] += 1
                            if kind == "state":
                                self.world_at = now
                                self.world, self.turn = self.reader.decode(body)
                                self.worlds += 1
                    except (ValueError, OSError, struct.error) as error:
                        self.error = f"{name} sent {error}"
                        break
        self.close(source, sink)
        with self.lock:
            if serial == self.connections:
                self.sockets = []

    @staticmethod
    def close(*sockets: socket.socket) -> None:
        for s in sockets:
            with contextlib.suppress(OSError):
                s.shutdown(socket.SHUT_RDWR)
            s.close()

    def cut(self) -> None:
        with self.lock:
            sockets, self.sockets = self.sockets, []
        self.close(*sockets)

    def values(self) -> dict[str, int]:
        with self.lock:
            if self.error:
                raise Failure(self.error)
            return self.world.values() | {"turn": self.turn} | {n: self.moments[n] for n in MOMENTS} if self.world else {}

    def connected(self) -> bool:
        with self.lock:
            return bool(self.sockets) and self.host.packets["approved"] >= 1 and self.world is not None


class Player:
    def __init__(self, name: str, session: Session) -> None:
        self.name, self.session = name, session
        self.directory = session.work / name
        self.words = {} if (self.directory / "UPGRADE").is_dir() else GERMAN
        self.container = f"holiday-tas-{os.getpid()}-{name}"
        self.window = self.title = self.size = ""
        self.starting = False
        read, write = os.pipe()
        self.display = subprocess.Popen(
            ["Xvfb", "-displayfd", str(write), "-screen", "0", SCREEN, "-ac", "-nolisten", "tcp", "-extension", "MIT-SHM"],
            pass_fds=(write,), stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        session.cleanup.callback(self.close)
        os.close(write)
        with os.fdopen(read) as stream:
            self.number = stream.readline().strip()
        if not self.number:
            raise Failure("Xvfb did not start")
        self.env = {**os.environ, "DISPLAY": f":{self.number}"}

    def start(self, arguments: list[str]) -> None:
        display_socket = f"/tmp/.X11-unix/X{self.number}"
        arguments = [self.words.get(argument, argument) for argument in arguments]
        setup = 'HOME=$(mktemp -d); export HOME WINEPREFIX="$HOME/wine"; exec wine "$@"'
        self.starting = True
        run("docker", "run", "-d", "--name", self.container, "--pull=never", "--init",
            f"--network={self.session.network}", "--cap-drop=ALL", "--security-opt=no-new-privileges",
            "--security-opt=seccomp=unconfined", "--user", f"{os.getuid()}:{os.getgid()}",
            "--mount", f"type=bind,source={self.directory},target=/game",
            "--mount", f"type=bind,source={display_socket},target={display_socket},readonly",
            "--workdir", "/game", "--env", f"DISPLAY=:{self.number}", "--env", "WINEARCH=win32",
            "--entrypoint", "/bin/sh", IMAGE, "-c", setup, "holiday", f"/game/{EXE}", *arguments)
        self.starting = False

    def stop(self) -> None:
        """Removes the container. After a `docker run` that timed out, Docker may still be creating it."""
        end = time.monotonic() + (LATE_CONTAINER if self.starting else 0)
        while not run("docker", "rm", "-f", self.container, check=False).strip():
            if time.monotonic() >= end:
                if self.starting:
                    print(f"  {self.container} may be left over", flush=True)
                break
            time.sleep(1)
        self.starting = False
        self.window = ""

    def close(self) -> None:
        self.stop()
        self.display.terminate()
        self.display.wait(timeout=10)

    def address(self) -> str:
        return run("docker", "inspect", "-f", "{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}", self.container).strip()

    def alive(self) -> bool:
        return run("docker", "inspect", "-f", "{{.State.Running}}", self.container, check=False).strip() == "true"

    def xdo(self, *arguments: str, check: bool = True) -> str:
        return run("xdotool", *arguments, env=self.env, check=check)

    def windows(self) -> list[tuple[str, str, str]]:
        result = []
        for window in self.xdo("search", "--onlyvisible", "--name", ".", check=False).split():
            size = dict(re.findall(r"^(WIDTH|HEIGHT)=(\d+)$", self.xdo("getwindowgeometry", "--shell", window, check=False), re.M))
            if size:
                result.append((window, self.xdo("getwindowname", window, check=False).strip(), f"{size['WIDTH']}x{size['HEIGHT']}"))
        return result

    def select(self, title: str, size: str) -> bool:
        for window, name, found in self.windows():
            if name == self.words.get(title, title) and fnmatch.fnmatchcase(found, size):
                self.window, self.title, self.size = window, title, size
                return True
        return False

    def pointer(self, *steps: str) -> None:
        if not self.window:
            raise Failure(f"no window selected for {self.name}")
        try:
            self.xdo("windowraise", self.window, "windowfocus", self.window)
        except Failure:  # the game recreates its windows while it loads
            if not self.select(self.title, self.size):
                raise
            self.xdo("windowraise", self.window, "windowfocus", self.window)
        # the button is held for a moment: the game polls it from its timer
        for step in steps:
            if step in ("down1", "up1", "down3", "up3"):
                self.xdo("mousedown" if step[0] == "d" else "mouseup", step[-1])
                time.sleep(0.12)
            else:
                self.xdo("mousemove", "--window", self.window, *step.split(","))
                time.sleep(0.08)


class Session:
    def __init__(self, games: dict[str, Path], exe: Path, symbols: Path, out: Path, seed: int) -> None:
        self.cleanup = contextlib.ExitStack()
        self.games, self.exe, self.symbols, self.out, self.seed = games, exe, symbols, out, seed
        self.work = out / "play"
        self.reader_exe = exe.with_name("LANREAD.EXE")
        self.network = f"holiday-tas-{os.getpid()}"
        self.proxy: Proxy | None = None
        self.marked: dict[str, int] = {}
        self.built = ""
        self.reported = (0, 0, 0.0)
        self.traffic: dict[str, dict[str, float]] = {}

    def __enter__(self) -> Session:
        shutil.rmtree(self.work, ignore_errors=True)
        self.work.mkdir(parents=True)
        self.cleanup.callback(shutil.rmtree, self.work, ignore_errors=True)
        try:
            for name in PLAYERS:
                run("cp", "-a", "--reflink=auto", str(self.games[name]), str(self.work / name), seconds=1200)
                shutil.copyfile(self.exe, self.work / name / EXE)
                fix_seed(self.work / name / EXE, self.symbols, self.seed)
            run("docker", "network", "create", "--internal", self.network)
            self.cleanup.callback(run, "docker", "network", "rm", self.network, check=False)
            self.gateway = run("docker", "network", "inspect", "-f", "{{(index .IPAM.Config 0).Gateway}}", self.network).strip()
            self.reader = StateReader(["docker", "run", "-i", "--rm", "--pull=never", "--init", "--network=none", "--cap-drop=ALL",
                                       "--security-opt=seccomp=unconfined", "--mount", f"type=bind,source={self.reader_exe},target=/LANREAD.EXE,readonly",
                                       "--entrypoint", "/usr/bin/env", IMAGE, "WINEARCH=win32", "wine", "/LANREAD.EXE"])
            self.cleanup.callback(self.reader.close)
            self.players = {name: Player(name, self) for name in PLAYERS}
        except BaseException:
            self.cleanup.close()
            raise
        return self

    def __exit__(self, *_: object) -> None:
        if self.proxy:
            self.proxy.cut()
            self.proxy.listener.shutdown(socket.SHUT_RDWR)  # wakes accept(), which would keep the port
            self.proxy.listener.close()
        self.cleanup.close()

    def until(self, seconds: float, holds, describe, pause: float = 0.1) -> None:
        end = time.monotonic() + seconds
        while not holds():
            if time.monotonic() > end:
                raise Failure(describe())
            time.sleep(pause)

    def line(self) -> Proxy:
        if not self.proxy:
            raise Failure("no host was started")
        return self.proxy

    def compare(self, name: str, op: str, value: str) -> bool:
        values = self.line().values()
        if not values:
            return False
        if name not in values:
            raise Failure(f"unknown name {name}; known: {', '.join(values)}")
        if value == "mark" and name.startswith("balance"):
            marked = self.marked["date"]
            if marked % 100 == 1 or marked // 100 != values["date"] // 100:
                print(f"  {name} not compared: the monthly charges may have been paid since the mark", flush=True)
                return True
        return OPERATORS[op](values[name], self.marked[name] if value == "mark" else int(value))

    def latency(self, name: str, points: list[str], count: int) -> None:
        """Click to action on the wire, and action to the host's answer. Uneven gaps avoid falling in step with a timer."""
        proxy, guest = self.line(), self.players["guest"]
        sending: list[float] = []
        answering: list[float] = []
        for i in range(count):
            before, acted = proxy.values()[name], proxy.acted_at
            guest.pointer(points[i % 2])
            guest.xdo("mousedown", "1")
            time.sleep(0.12)
            clicked = time.monotonic()  # buttons act on release
            guest.xdo("mouseup", "1")
            self.until(5, lambda: proxy.acted_at != acted, lambda: "the guest sent nothing", 0.001)
            worlds = -1

            def answered() -> bool:
                nonlocal worlds
                if proxy.worlds == worlds:
                    return False
                worlds = proxy.worlds
                return proxy.values()[name] != before

            self.until(5, answered, lambda: f"{name} stayed {before}", 0.001)
            sending.append(proxy.acted_at - clicked)
            answering.append(proxy.world_at - proxy.acted_at)
            time.sleep(0.2 + 0.037 * (i % 7))
        for what, seconds in ("click to action", sending), ("action to world", answering):
            ordered = sorted(1000 * s for s in seconds)
            print(f"  {what}: median {ordered[count // 2]:.1f} ms, worst {ordered[-1]:.1f} ms", flush=True)

    def step(self, words: list[str]) -> None:
        verb, *rest = words
        player: Any = self.players.get(rest[0]) if rest else None  # None only for verbs that name no player
        match verb, rest:
            case "start", ["host", *arguments]:
                player.start(["/host", "/skipintro", *arguments])
                if self.proxy:
                    self.proxy.target = player.address()
                else:
                    self.proxy = Proxy(self.gateway, player.address(), self.out / "wire.bin", self.reader)
            case "start", ["guest", *arguments]:
                player.start([f"/join={self.gateway}", *arguments])
            case "stop", [_]:
                player.stop()
            case "window", [_, title, size]:
                self.until(WAIT, lambda: player.select(title, size),
                           lambda: f"no window {title!r} {size}; found {[w[1:] for w in player.windows()]}")
                time.sleep(0.3)
            case "click", [_, x, y]:
                player.pointer(f"{x},{y}", "down1", "up1")
            case "build", [_, *points]:
                before = self.line().values()["placements"]
                for point in points:
                    player.pointer(point, "down1", "up1")
                    try:
                        self.until(3, lambda: self.line().values()["placements"] > before, lambda: point)
                    except Failure:
                        continue
                    self.built = point
                    return
                raise Failure(f"nothing built at {' '.join(points)}")
            case "click", [_, "built"]:
                player.pointer(self.built, "down1", "up1")
            case "right", [_, x, y]:
                player.pointer(f"{x},{y}", "down3", "up3")
            case "move", [_, x, y]:
                player.pointer(f"{x},{y}")
            case "drag", [_, x, y, x2, y2]:
                middle = f"{(int(x) + int(x2)) // 2},{(int(y) + int(y2)) // 2}"
                player.pointer(f"{x},{y}", "down1", middle, f"{x2},{y2}", "up1")
            case "key", [_, keys]:
                player.pointer()
                player.xdo("key", "--delay", "80", keys)
            case "type", [_, text]:
                player.pointer()
                player.xdo("type", "--delay", "40", text)
            case "shot", [_, name]:
                run("import", "-window", "root", str(self.out / f"{name}.png"), env=player.env)
            case "sleep", [seconds]:
                time.sleep(float(seconds))
            case "cut", []:
                self.line().cut()
            case "mark", []:
                self.marked = self.line().values()
            case "expect", [name, op, value, *seconds]:
                self.until(float(seconds[0]) if seconds else 5, lambda: self.compare(name, op, value),
                           lambda: f"{name} is {self.line().values().get(name)}, mark {self.marked.get(name)}")
            case "named", [company, wanted, *seconds]:
                def name() -> str:
                    with self.line().lock:
                        world = self.line().world
                    return world.names[int(company) - 1] if world else ""

                self.until(float(seconds[0]) if seconds else 5, lambda: name() == wanted, lambda: f"company {company} is {name()!r}")
            case "hold", [name, op, value, seconds]:
                end = time.monotonic() + float(seconds)
                while time.monotonic() < end:
                    if not self.compare(name, op, value):
                        raise Failure(f"{name} became {self.line().values().get(name)}, mark {self.marked.get(name)}")
                    time.sleep(0.1)
            case "asked", []:
                self.until(WAIT, lambda: bool(self.line().sockets) and self.line().asked == self.line().connections,
                           lambda: "no request from the guest")
                time.sleep(0.4)
            case ("connected" | "disconnected"), [*seconds]:
                self.until(float(seconds[0]) if seconds else WAIT, lambda: self.line().connected() if verb == "connected" else not self.line().sockets,
                           lambda: f"not {verb}: {self.line().error}")
            case "file", [_, path, *seconds]:
                target = player.directory / path
                self.until(float(seconds[0]) if seconds else 5, lambda: target.is_file() and target.stat().st_size > 0,
                           lambda: f"{path} is missing or empty")
            case "alive", [_]:
                if not player.alive():
                    raise Failure(f"{player.name} is not running")
            case "same", [_, _, _, _, _] if self.games["host"] != self.games["guest"]:
                print("  windows not compared: the players have different data", flush=True)
            case "same", [x, y, width, height, percent]:
                areas = [self.out / f"same-{name}.png" for name in PLAYERS]
                for other, area in zip(self.players.values(), areas):
                    other.xdo("windowraise", other.window)
                    run("import", "-window", other.window, "-crop", f"{width}x{height}+{x}+{y}", "+repage", str(area), env=other.env)
                share = run("magick", *map(str, areas), "-compose", "difference", "-composite", "-separate",
                            "-evaluate-sequence", "max", "-threshold", "8%", "-format", "%[fx:mean]", "info:")
                differing = float(share) * 100
                print(f"  {differing:.2f}% of the pixels differ", flush=True)
                if differing > float(percent):
                    raise Failure(f"{differing:.2f}% of the pixels differ")
            case "second", []:
                with socket.create_connection((self.line().target, PORT), timeout=5) as caller:
                    reply = Decoder().feed(caller.recv(1))
                if [kind for kind, _ in reply] != ["busy"]:
                    raise Failure(f"the host answered {reply}")
            case "latency", [name, x1, y1, x2, y2, count]:
                self.latency(name, [f"{x1},{y1}", f"{x2},{y2}"], int(count))
            case "inject", [name, data]:
                proxy = self.line()
                with proxy.lock:
                    if not proxy.sockets:
                        raise Failure("no connection")
                    proxy.sockets[PLAYERS.index(name)].sendall(bytes.fromhex(data))
            case "bytes", [name]:
                proxy, now = self.line(), time.monotonic()
                with proxy.lock:
                    total, worlds = proxy.sent["host"] + proxy.sent["guest"], proxy.worlds
                seconds = now - self.reported[2] if self.reported[2] else 0
                sample = {"bytes": total - self.reported[0], "worlds": worlds - self.reported[1], "seconds": round(seconds, 1)}
                self.reported = (total, worlds, now)
                self.traffic[name] = sample
                print(f"  {name}: {sample}", flush=True)
            case _:
                raise Failure("not a script line")


def parse(path: Path) -> list[tuple[str, list[str]]]:
    """(place, words) of every step, with included files in place."""
    steps = []
    for number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        match shlex.split(line, comments=True):
            case []:
                pass
            case ["include", name]:
                steps += parse(path.parent / name)
            case words:
                steps.append((f"{path.name}:{number}", words))
    return steps


def play(script: Path, session: Session) -> bool:
    started, steps = time.monotonic(), parse(script)
    with session:
        for place, words in steps:
            try:
                if (session.out / "trace").exists():
                    print(f"  {time.monotonic() - started:6.1f} {shlex.join(words)}", flush=True)
                session.step(words)
            except (Failure, subprocess.SubprocessError, KeyError, ValueError) as error:
                print(f"{place}: {shlex.join(words)}: {error}")
                for name, player in session.players.items():
                    with contextlib.suppress(Failure):
                        run("import", "-window", "root", str(session.out / f"failed-{name}.png"), env=player.env)
                return False
        if session.proxy:
            totals = {n: {k: [d.packets[k], d.traffic[k]] for k in d.packets}
                      for n, d in (("host", session.proxy.host), ("guest", session.proxy.guest))}
            (session.out / "traffic.json").write_text(json.dumps({"samples": session.traffic, "packets": totals}, indent=1) + "\n")
    print(f"{script.name}: passed in {time.monotonic() - started:.0f} s")
    return True


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("scripts", nargs="+", type=Path)
    parser.add_argument("--game", type=Path, required=True, help="installed HOLIDAY32HD game (copied, not changed)")
    parser.add_argument("--guest-game", type=Path, help="the guest's, if it has other data")
    parser.add_argument("--exe", type=Path, default=ROOT / "dist" / EXE, help="its .MAP file and LANREAD.EXE must sit beside it")
    parser.add_argument("--out", type=Path, default=ROOT / ".scratch" / "lan-tas")
    parser.add_argument("--seed", type=int, default=SEED)
    args = parser.parse_args()
    for needed in (args.exe, args.exe.with_suffix(".MAP"), args.exe.with_name("LANREAD.EXE")):
        if not needed.is_file():
            parser.error(f"{needed} is missing; run make win32")
    games = {"host": args.game.resolve(), "guest": (args.guest_game or args.game).resolve()}
    ok = True
    for script in args.scripts:
        out = args.out.resolve() / script.stem
        out.mkdir(parents=True, exist_ok=True)
        ok &= play(script, Session(games, args.exe.resolve(), args.exe.resolve().with_suffix(".MAP"), out, args.seed))
    return 0 if ok else 1


if __name__ == "__main__":
    raise SystemExit(main())
