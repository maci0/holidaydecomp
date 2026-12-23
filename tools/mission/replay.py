"""Play the same mission in two builds of the game and compare the simulation state after every tick.

    uv run --frozen python tools/mission/replay.py --game DIR --out DIR SCRIPT A/HOLIDAY.EXE [B/HOLIDAY.EXE]

One EXE alone is recorded without a comparison, which is enough while writing a script.

Build the test copies with build.py first. DIR is an installed English game (copied, not changed). Each build
runs under Wine 8.0 in its own container without a network, on its own 640x480 Xvfb display. REPLAY.PAS in the
test copy drives the animation and auction timers from one tick count, so auctions take ticks too. It sends the
script's input as window messages at the given ticks, answers the game's questions for the pointer position, and
writes the sections of a saved game plus RandSeed after each tick. So the speed of the machine changes how long a
run takes, not what it does. A WAVEMIX.DLL beside an EXE replaces the game's own (the Win32 build needs a 32-bit
one).

Script lines, `#` starts a comment:
    menu X Y                          before the mission: click at this screen position in the start window
    TICK click CLASS X Y              press at TICK, release at TICK + 1, in client coordinates of that form
    TICK down|drag|move|up CLASS X Y
    TICK center X Y                   put this map tile into the middle of the main window
    TICK place X Y HEIGHT             use the selected map tool on this map tile, which has this ground height
    TICK key CLASS CODE               Windows virtual key code
    TICK shot NAME                    screenshot, up to 60 ticks later
    TICK auctions leave|attend        close every auction one tick after it opens (attend is the default)
    TICK end [won|lost]               last tick; the ending window must then show this outcome
CLASS is the form's Pascal class, e.g. THauptschirm. Ticks must not decrease.
"""

from __future__ import annotations

import argparse
import contextlib
import shutil
import struct
import sys
import threading
import time
import zlib
from collections.abc import Container, Iterator
from pathlib import Path
from typing import BinaryIO

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lan"))
import tas  # noqa: E402
from tas import IMAGE, Failure, Player, run  # noqa: E402

SCREEN = (640, 480)
START_WINDOW = ("Holiday Island", "500x334")
STALL, CHECK = 60.0, 1.0
SECTIONS = ("core", "regions", "economy", "accounting", "actors", "auction", "build menu", "map tools", "mode buttons",
            "building", "render", "file menu", "events", "finance", "calendar", "cursor", "midi", "news", "session",
            "main window", "wave", "statistics", "drag", "overview", "sabotage")
OUTCOMES = ("end", "won", "lost")
TRAILER = struct.Struct(f"<5i{len(SECTIONS)}i")
REGION_BYTES, FIRST_BYTES, SECOND_BYTES, PLACEMENT_BYTES = 868, 44, 27, 13  # node sizes in SCHLUSS.PAS
TOURISTS, TOURIST_COUNT = 23, 43  # TouristTilePositions and TouristTileCount in a first child node
BLOCK = 1024
WINDOW_BYTES = 160  # position, size and flags of 16 windows end the economy section
DRAWING = (1952, 1984)  # RenderSpanWidth to RenderTileVariant, set and read by DARSTELL.RenderMapColumns only
MAIN_HEIGHT = 126  # SCHIRM.PAS takes 480 from HDVIEW in Win32 builds, 479 from its layout table in retail


def parse(path: Path) -> tuple[list[tuple[int, int]], list[tuple[int, str, str, int, int]], int, int]:
    """Start menu clicks, (tick, verb, class or name, number, number) steps, the last tick and the expected outcome."""
    menu, steps = [], []
    for number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        words = line.split("#")[0].split()
        try:
            match words:
                case []:
                    pass
                case ["menu", x, y]:
                    menu.append((int(x), int(y)))
                case [tick, "end" as outcome] | [tick, "end", ("won" | "lost") as outcome]:
                    if steps != sorted(steps, key=lambda step: step[0]) or (steps and steps[-1][0] > int(tick)):
                        raise ValueError("ticks decrease")
                    return menu, steps, int(tick), OUTCOMES.index(outcome)
                case [tick, "click", form, x, y]:
                    steps += [(int(tick), "down", form, int(x), int(y)), (int(tick) + 1, "up", form, int(x), int(y))]
                case [tick, ("down" | "drag" | "move" | "up") as verb, form, x, y]:
                    steps.append((int(tick), verb, form, int(x), int(y)))
                case [tick, ("key" | "random") as verb, form, code]:
                    steps.append((int(tick), verb, form, int(code), 0))
                case [tick, "auctions", ("leave" | "attend") as choice]:
                    steps.append((int(tick), "leave", "TAuktionsform", int(choice == "leave"), 0))
                case [tick, "center", x, y]:
                    steps.append((int(tick), "center", "THauptschirm", int(x), int(y)))
                case [tick, "place", x, y, height]:
                    pointer = "THauptschirm", 320, 297 - 9 * int(height)
                    steps += [(int(tick), "center", "THauptschirm", int(x), int(y) - 1), (int(tick), "move", *pointer),
                              (int(tick) + 1, "down", *pointer), (int(tick) + 2, "up", *pointer)]
                case [tick, "shot", name]:
                    steps.append((int(tick), "shot", name, 0, 0))
                case _:
                    raise ValueError("not a script line")
        except ValueError as error:
            raise Failure(f"{path.name}:{number}: {error}") from None
    raise Failure(f"{path.name}: no end")


def sections(state: bytes) -> dict[str, bytes]:
    """The sections of one dump without addresses, bytes that were never set, drawing variables and the main window height."""
    seed, _, x, y, outcome, *ends = TRAILER.unpack(state[-TRAILER.size:])
    result = {}
    for name, start, end in zip(SECTIONS, (0, *ends), ends):
        result[name] = state[start:end]
    result["random"] = struct.pack("<i", seed)
    result["pointer"] = struct.pack("<2i", x, y)
    result["outcome"] = struct.pack("<i", outcome)
    regions, at = bytearray(result["regions"]), 0
    for size, addresses in ((REGION_BYTES, ((856, 12),)), (FIRST_BYTES, ((8, 4),)), (SECOND_BYTES, ((8, 4),)),
                            (PLACEMENT_BYTES, ((0, 1), (9, 4)))):
        count, = struct.unpack_from("<H", regions, at)
        at += 2
        for node in range(at, at + count * size, size):
            for offset, length in addresses:
                regions[node + offset:node + offset + length] = bytes(length)
            if size == FIRST_BYTES:  # the array keeps old heap contents behind its last used entry
                used = TOURISTS + 4 * min(regions[node + TOURIST_COUNT], 5)
                regions[node + used:node + TOURIST_COUNT] = bytes(TOURIST_COUNT - used)
        at += count * size
    if at != len(regions):
        raise Failure(f"region lists end at {at} of {len(regions)}")
    result["regions"] = bytes(regions)
    # What the last map drawing left behind. Win32 clears the variables that drawing did not use, retail keeps them.
    result["render"] = result["render"][:DRAWING[0]] + result["render"][DRAWING[1]:]
    windows = bytearray(result["economy"][-WINDOW_BYTES:])
    windows[MAIN_HEIGHT:MAIN_HEIGHT + 2] = bytes(2)
    result["windows"] = bytes(windows)
    result["economy"] = result["economy"][:-WINDOW_BYTES]
    return result


def write_state(stream: BinaryIO, state: bytes, previous: bytes) -> None:
    """Store the blocks that changed since the previous tick."""
    changed = [at for at in range(0, len(state), BLOCK) if state[at:at + BLOCK] != previous[at:at + BLOCK]]
    packed = zlib.compress(struct.pack(f"<{len(changed)}I", *changed) + b"".join(state[at:at + BLOCK] for at in changed), 1)
    stream.write(struct.pack("<3I", len(state), len(changed), len(packed)) + packed)


def read_recording(path: Path) -> Iterator[bytes]:
    state = bytearray()
    with path.open("rb") as stream:
        while header := stream.read(12):
            size, count, packed = struct.unpack("<3I", header)
            blocks = zlib.decompress(stream.read(packed))
            state = state[:size].ljust(size, b"\0")
            at = 4 * count
            for start in struct.unpack_from(f"<{count}I", blocks):
                length = min(BLOCK, size - start)
                state[start:start + length] = blocks[at:at + length]
                at += length
            yield bytes(state)


def differences(first: bytes, second: bytes, known: Container[str] = ()) -> dict[str, str]:
    """Where the sections differ, without those already `known` to."""
    result, other = {}, sections(second)
    for name, mine in sections(first).items():
        if name not in known and mine != other[name]:
            at = [i for i, (a, b) in enumerate(zip(mine, other[name])) if a != b]
            result[name] = f"{len(mine)} and {len(other[name])} bytes" if len(mine) != len(other[name]) else (
                f"{len(at)} of {len(mine)} bytes, from offset {at[0]}: {mine[at[0]:at[0] + 8].hex(' ')} | {other[name][at[0]:at[0] + 8].hex(' ')}")
    return result


def compare(first: Path, second: Path) -> tuple[int, dict[str, tuple[int, str]]]:
    """Number of ticks compared, and for every section that ever differs its first tick and bytes."""
    ticks, found = 0, {}
    for a, b in zip(read_recording(first), read_recording(second), strict=True):
        ticks += 1
        if a != b:
            found |= {name: (ticks, text) for name, text in differences(a, b, found).items()}
    return ticks, found


def add_padded_names(directory: Path) -> None:
    """FILENAME.DAT pads some picture names with blanks before the extension. DOS ignored them, Wine does not."""
    folders = {path.name.upper(): path for path in directory.iterdir() if path.is_dir()}
    names = next(path for path in folders["DATA"].iterdir() if path.name.upper() == "FILENAME.DAT")
    padded = [name for line in names.read_text(encoding="latin-1").splitlines() if " ." in (name := line.strip())]
    for folder in (folders[name] for name in ("GRAFIK", "GRAFIK2") if name in folders):
        pictures = {path.name.upper(): path for path in folder.iterdir()}
        for name in padded:
            stem, _, extension = name.rpartition(".")
            picture = pictures.get(f"{stem.rstrip()}.{extension}".upper())
            if picture and Path(name).name == name and not (folder / name).exists():
                shutil.copyfile(picture, folder / name)


class Stopped(Exception):
    """The other build failed."""


class Session:
    def __init__(self, work: Path) -> None:
        self.work, self.cleanup, self.failed = work, contextlib.ExitStack(), threading.Event()


class Mission(Player):
    def __init__(self, name: str, session: Session, game: Path, exe: Path, steps: list[tuple[int, str, str, int, int]], end: int, outcome: int) -> None:
        shutil.rmtree(session.work / name, ignore_errors=True)
        session.cleanup.callback(shutil.rmtree, session.work / name, ignore_errors=True)  # after the container stops
        super().__init__(name, session)  # ty: ignore[invalid-argument-type]
        self.container = f"holiday-mission-{self.number}-{name}"
        self.failed, self.steps, self.end, self.outcome = session.failed, steps, end, outcome
        run("cp", "-a", "--reflink=auto", str(game), str(self.directory))
        add_padded_names(self.directory)
        shutil.copyfile(exe, self.directory / "HOLIDAY.EXE")
        if (mixer := exe.with_name("WAVEMIX.DLL")).is_file():
            shutil.copyfile(mixer, self.directory / "WAVEMIX.DLL")
        if not (self.directory / "FILMLO").exists():
            shutil.copytree(self.directory / "FILMHI", self.directory / "FILMLO")
        lines = [f"{tick} {verb} {form} {x} {y}" for tick, verb, form, x, y in steps if verb != "shot"]
        (self.directory / "REPLAY.TXT").write_text("\r\n".join([*lines, f"{end + 1}", ""]), newline="")

    def start(self, arguments: list[str]) -> None:
        display = f"/tmp/.X11-unix/X{self.number}"
        setup = 'HOME=$(mktemp -d); export HOME WINEPREFIX="$HOME/wine"; exec wine explorer /desktop=holiday,640x480 "$@"'
        run("docker", "run", "-d", "--name", self.container, "--pull=never", "--init", "--network=none", "--cap-drop=ALL",
            "--security-opt=no-new-privileges", "--security-opt=seccomp=unconfined", "--user", f"{tas.os.getuid()}:{tas.os.getgid()}",
            "--mount", f"type=bind,source={self.directory},target=/game",
            "--mount", f"type=bind,source={display},target={display},readonly",
            "--workdir", "/game", "--env", f"DISPLAY=:{self.number}", "--env", "WINEARCH=win32",
            "--entrypoint", "/bin/sh", IMAGE, "-c", setup, "holiday", r"Z:\game\HOLIDAY.EXE", *arguments)

    def wait(self, what: str, holds) -> None:
        now = time.monotonic()
        end, check = now + STALL, now + CHECK
        while not holds():
            if self.failed.is_set():
                raise Stopped
            if (now := time.monotonic()) > check:  # asking Docker is slow, and one bad answer is not the end
                check = now + CHECK
                if now > end or not (self.alive() or self.alive()):
                    report = self.directory / "ERROR.TXT"
                    raise Failure(f"{self.name}: " + (report.read_text(encoding="latin-1").strip() if report.is_file() else f"no {what}"))
            time.sleep(0.002)

    def begin(self, menu: list[tuple[int, int]]) -> None:
        self.wait("start window", lambda: self.select(*START_WINDOW))
        time.sleep(2)
        for x, y in menu:
            self.xdo("mousemove", str(x), str(y))
            time.sleep(0.2)
            self.xdo("mousedown", "1")
            time.sleep(0.2)
            self.xdo("mouseup", "1")
            time.sleep(1)

    def record(self, target: Path) -> None:
        previous = b""
        shots = [(tick, name) for tick, verb, name, *_ in self.steps if verb == "shot"]
        with target.open("wb") as stream:
            for tick in range(1, self.end + 1):
                dump = self.directory / f"T{tick:07}.BIN"
                self.wait(f"tick {tick}", dump.exists)
                while shots and shots[0][0] == tick:
                    run("import", "-window", "root", str(target.with_name(f"{target.stem}-{shots.pop(0)[1]}.png")), env=self.env)
                state = dump.read_bytes()
                if TRAILER.unpack(state[-TRAILER.size:])[1] != tick:
                    raise Failure(f"{self.name}: wrong tick in {dump.name}")
                write_state(stream, state, previous)
                dump.unlink()
                previous = state
        if (outcome := TRAILER.unpack(previous[-TRAILER.size:])[4]) != self.outcome:
            raise Failure(f"{self.name}: outcome {OUTCOMES[outcome]}, expected {OUTCOMES[self.outcome]}")


def play(game: Path, exes: list[Path], script: Path, out: Path, seed: int | None) -> list[Path]:
    """Record every EXE at the same time. `seed` changes the random sequence of the last one."""
    menu, steps, end, outcome = parse(script)
    session = Session(out)
    recordings, errors = [], []
    tas.SCREEN = f"{SCREEN[0]}x{SCREEN[1]}x24"  # ty: ignore[invalid-assignment]

    def drive(mission: Mission, target: Path) -> None:
        try:
            mission.start(["/en"] if mission.name.endswith("win32") else [])
            mission.begin(menu)
            mission.record(target)
        except Stopped:
            pass
        except Exception as error:  # noqa: BLE001 - reported by the main thread
            errors.append(error)
            session.failed.set()
            with contextlib.suppress(Failure):
                run("import", "-window", "root", str(target.with_suffix(".failed.png")), env=mission.env)

    with session.cleanup:
        threads = []
        for number, exe in enumerate(exes):
            name = f"{number + 1}-{exe.parent.name}"
            changed = [(1, "random", "THauptschirm", seed, 0), *steps] if seed is not None and number == len(exes) - 1 else steps
            mission = Mission(name, session, game, exe, changed, end, outcome)
            recordings.append(out / f"{name}.rec")
            threads.append(threading.Thread(target=drive, args=(mission, recordings[-1])))
        for thread in threads:
            thread.start()
        for thread in threads:
            thread.join()
    if errors:
        raise Failure("; ".join(map(str, errors)))
    return recordings


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("script", type=Path)
    parser.add_argument("exes", nargs="+", type=Path, help="one or two test copies; the directory of a Win32 one must end in win32")
    parser.add_argument("--game", type=Path, required=True)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--seed", type=int, help="control run: give the second EXE this random seed at tick 1")
    args = parser.parse_args()
    if len(args.exes) > 2:
        parser.error("more than two test copies")
    out = args.out.resolve()
    out.mkdir(parents=True, exist_ok=True)
    started = time.monotonic()
    try:
        recordings = play(args.game.resolve(), [exe.resolve() for exe in args.exes], args.script, out, args.seed)
        ticks, found = compare(recordings[0], recordings[-1])
    except Failure as error:
        print(error)
        return 2
    for name, (tick, text) in sorted(found.items(), key=lambda item: item[1][0]):
        print(f"tick {tick}: {name}: {text}")
    result = "recorded" if len(recordings) == 1 else "different" if found else "identical"
    print(f"{ticks} ticks in {time.monotonic() - started:.0f} s: {result}")
    return 1 if found else 0


if __name__ == "__main__":
    raise SystemExit(main())
