"""Build the test copies for replay.py: the game as shipped plus REPLAY.PAS.

    DELPHI32=... uv run --frozen python tools/mission/build.py [--source DIR] [--german] OUT win16|win32 [DEFINES]

win16 is the retail English source, win32 the classic HOLIDAY32E of build.sh; with --german both are the German
edition, win32 then HOLIDAY32. These lines differ from the shipped
program, on both sides alike:
    HOLIDAY.DPR                   calls InstallReplay before Application.Run
    GAMELOAD                      sets RandSeed to SEED where it called Randomize
    BAUMENU, MAPCURS, SCHIRM, UEMAP2 ask MOUSEPOS.PAS for the pointer instead of Windows
    AUKTION, MONITOR              ask MOUSEPOS.PAS for the time instead of Windows
    MONITOR                       takes 6 seconds of that time for every spoken report, then ends its film at once
    BACKGROU                      ends a film at once: under Wine its position never reaches its length
"""

from __future__ import annotations

import os
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = next(p for p in Path(__file__).resolve().parents if (p / "rebrew-project.toml").is_file())
SEED = 1996
EDITIONS = {"main": ("HOLIDAY", ""), "english": ("HOLIDAYE", "EXPANDED;ENGLISH")}
SYSTEMS = {"win16": "", "win32": "WIN32"}


def patch(path: Path, old: str, new: str, count: int = 1) -> None:
    text = path.read_bytes().decode("latin-1")
    if text.count(old) != count:
        raise SystemExit(f"{path.name}: expected {count} of {old!r}")
    path.write_bytes(text.replace(old, new).encode("latin-1"))


def build(source: Path, out: Path, system: str, target: str, defines: str) -> None:
    stage = out / "source"
    shutil.rmtree(stage, ignore_errors=True)
    stage.mkdir(parents=True)
    subprocess.run([sys.executable, "tools/prepare_feature_inputs.py", system, stage, target],
                   cwd=source, check=True)
    for unit in ("REPLAY.PAS", "MOUSEPOS.PAS"):
        shutil.copyfile(Path(__file__).with_name(unit), stage / unit)
    patch(stage / "HOLIDAY.DPR", "UEMAP2, UIBASE\n", "UEMAP2, UIBASE, REPLAY\n")
    patch(stage / "HOLIDAY.DPR", "UEMAP2, UIBASE{$IFDEF", "UEMAP2, UIBASE, REPLAY{$IFDEF")
    patch(stage / "HOLIDAY.DPR", "    Application.Run;\n", "    InstallReplay;\n    Application.Run;\n")
    patch(stage / "GAMELOAD.PAS", "  Randomize;\n", f"  RandSeed := {SEED};\n")
    for unit, question, answer, count in (
        ("BAUMENU.PAS", "WinProcs.GetCursorPos(", "MOUSEPOS.GetScripted(", 2),
        ("MAPCURS.PAS", "WinProcs.GetCursorPos(", "MOUSEPOS.GetScripted(", 2),
        ("SCHIRM.PAS", "WinProcs.GetCursorPos(", "MOUSEPOS.GetScripted(", 7),
        ("UEMAP2.PAS", "WinProcs.GetCursorPos(", "MOUSEPOS.GetScripted(", 3),
        ("AUKTION.PAS", "GetTickCount", "MOUSEPOS.GetScriptedTime", 7),
        ("MONITOR.PAS", "WinProcs.GetTickCount", "MOUSEPOS.GetScriptedTime", 8)):
        patch(stage / unit, question, answer, count)
        for name in (b"WINPROCS, ", b"WinProcs, "):  # the English and the German uses
            text = (stage / unit).read_bytes()
            (stage / unit).write_bytes(text.replace(name, name + b"MOUSEPOS, ", 1))
    speech = "MOUSEPOS.GetScriptedTime - MAP.NewsPlaybackStartTick"
    patch(stage / "MONITOR.PAS", "TV.MediaPlayer2.Length <> TV.MediaPlayer2.Position", f"{speech} < 6000")
    patch(stage / "MONITOR.PAS", "TV.MediaPlayer2.Length = TV.MediaPlayer2.Position", f"{speech} >= 6000")
    patch(stage / "MONITOR.PAS", "(TV.MediaPlayer1.Length = TV.MediaPlayer1.Position) and ", "", 2)
    patch(stage / "MONITOR.PAS", " and AVIPlaybackFinished(TV.MediaPlayer1)", "", 2)
    patch(stage / "BACKGROU.PAS", "if AVIPlaybackFinished(FilmMediaPlayer) then", "if FilmMediaPlayer.Position >= 0 then", 2)
    patch(stage / "BACKGROU.PAS", "if FilmMediaPlayer.Position = FilmMediaPlayer.Length then", "if FilmMediaPlayer.Position >= 0 then", 2)
    if system == "win16":
        subprocess.run(["rebrew", "build", "delphi", stage / "HOLIDAY.DPR", "--target", target, *([f"--dcc-args=-D{defines}"] if defines else []),
                        "--output", out / "HOLIDAY.EXE", "--map", out / "HOLIDAY.MAP", "--work-dir", out / "work"], cwd=source, check=True)
        return
    name = EDITIONS[target][0]
    subprocess.run(["i686-w64-mingw32-windres", "-J", "rc", "-O", "res", "-i", f"{name}.rc", "-o", f"{name}.RES"], cwd=stage, check=True)
    if "DELPHI32" in os.environ and os.environ["DELPHI32"]:
        kit = Path(os.environ["DELPHI32"]).resolve()
        units = subprocess.run(["winepath", "-w", kit / "LIB/Obj"], capture_output=True, text=True, check=True).stdout.strip()
        compiler = ["wine", str(kit / "BIN/DCC32.EXE")]
    else:
        image = os.environ.get("BORLAND_IMAGE", "rebrew/borland:5.6-win32")
        units = r"Z:\opt\bcc56\LIB\Obj"
        compiler = ["docker", "run", "--rm", "-u", f"{os.getuid()}:{os.getgid()}", "-v", f"{stage.resolve()}:/work",
                    "-w", "/work", "--entrypoint", "wine", image, "/opt/bcc56/BIN/DCC32.EXE"]
    subprocess.run([*compiler, "-Q", "-B", "-CG", "-GD", f"-U{units}", "-AWinTypes=Windows;WinProcs=Windows",
                    f"-D{defines}", "-$H-", "-$J+", "-$A-", "-$Z1", "HOLIDAY.DPR"], cwd=stage, check=True)
    shutil.move(stage / "HOLIDAY.exe", out / "HOLIDAY.EXE")
    shutil.move(stage / "HOLIDAY.map", out / "HOLIDAY.MAP")


def main() -> int:
    arguments = sys.argv[1:]
    source = ROOT
    if arguments[:1] == ["--source"]:
        source, arguments = Path(arguments[1]).resolve(), arguments[2:]
    target = "english"
    if arguments[:1] == ["--german"]:
        target, arguments = "main", arguments[1:]
    if len(arguments) not in (2, 3) or arguments[1] not in SYSTEMS:
        raise SystemExit(__doc__)
    out, system = Path(arguments[0]).resolve(), arguments[1]
    defines = ";".join(filter(None, (EDITIONS[target][1], SYSTEMS[system])))
    build(source, out, system, target, arguments[2] if len(arguments) == 3 else defines)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
