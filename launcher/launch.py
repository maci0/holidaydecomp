"""Installed editions and their supported launch arguments."""

from __future__ import annotations

import os
import re
import subprocess
from dataclasses import dataclass
from ipaddress import IPv4Address
from pathlib import Path


@dataclass(frozen=True)
class Build:
    executable: str
    fixed_language: str = ""
    hd: bool = False
    win16: bool = True

    @property
    def options(self) -> bool:
        """The retail editions and their Win32 build take none."""
        return self.hd


BUILDS = {
    "german": Build("HOLIDAY.EXE", "Deutsch"),
    "english": Build("HOLIDAYE.EXE", "English"),
    "german32": Build("HOLIDAY32.EXE", "Deutsch", win16=False),
    "english32": Build("HOLIDAY32E.EXE", "English", win16=False),
    "plus": Build("HOLIDAYPLUS.EXE", hd=True, win16=False),
}
VERSIONS = {"classic16": "16-bit Classic", "classic32": "32-bit Classic", "plus": "Plus"}
CLASSIC_VARIANTS = {"classic16": {"Deutsch": "german", "English": "english"},
                    "classic32": {"Deutsch": "german32", "English": "english32"}}
ASSETS = {"free": "Free · Classic", "rgb": "Free · HD", "original": "Original"}
LANGUAGES = {"Saved language": "", "Ask on startup": "/lang", "English": "/en", "Deutsch": "/de"}
SOLO, HOST_LAN, JOIN_LAN = "Solo", "Host LAN", "Join LAN"
PLAY_MODES = (SOLO, HOST_LAN, JOIN_LAN)
LAN_PORT = 17492
SCALES = ("1×", "2×")
DEFAULT_SCALE = "2×"
DEFAULT_MAP_SCALE = "2×"
SIZES = (
    "Game default", "640×480", "1024×768", "1280×720", "1280×960", "1600×1000", "1920×1080",
    "2560×1080", "2560×1440", "3440×1440", "3840×1600", "3840×2160", "5120×1440", "5120×2160", "7680×4320",
)
MAX_DIMENSION = 8192
MAX_PIXELS = 8192 * 4320
PLAY_ROOT = Path(__file__).resolve().parent.parent / "play"
WINE8_IMAGE = "rebrew/delphi:1.0-win16"


def find_executable(directory: Path, build: Build) -> Path | None:
    exact = directory / build.executable
    if exact.is_file():
        return exact
    if directory.is_dir():
        for candidate in directory.iterdir():
            if candidate.name.casefold() == build.executable.casefold() and candidate.is_file():
                return candidate
    return None


def find_installation(play_root: Path, variant: str, pack: str, original_text: bool = False) -> Path:
    """Return the preferred installation folder, falling back to an existing launcher install in play_root."""
    default = play_root / installation_name(variant, pack, original_text)
    build = BUILDS[variant]
    try:
        if find_executable(default, build):
            return default
        if play_root.is_dir():
            fallback_names = {
                "free": ("holiday-free", "holiday-mixed"),
                "rgb": ("holiday-free", "holiday-mixed"),
                "original": ("holiday-original", "holiday-english", "holiday-german"),
            }.get(pack, ())
            candidates = [play_root / name for name in fallback_names] + sorted(
                path for path in play_root.iterdir()
                if path.is_dir() and path.name.startswith("holiday-") and path.name not in fallback_names
            )
            for candidate in candidates:
                if find_executable(candidate, build):
                    return candidate
    except OSError:
        pass
    return default


def default_profile(play_root: Path) -> tuple[str, str]:
    for variant in ("plus", "german", "english", "german32", "english32"):
        build = BUILDS[variant]
        packs = ("rgb", "free", "original") if build.hd else ("free", "original")
        for pack in packs:
            try:
                if find_executable(play_root / f"{variant}-{pack}", build):
                    return variant, pack
            except OSError:
                continue
    for variant in ("plus", "english32", "german32", "english", "german"):
        build = BUILDS[variant]
        for pack in (("free", "original") if not build.hd else ("rgb", "free", "original")):
            candidate = find_installation(play_root, variant, pack)
            if candidate != play_root / f"{variant}-{pack}":
                return variant, pack
    return "plus", "rgb"


def version_for(variant: str) -> str:
    return next((version for version, variants in CLASSIC_VARIANTS.items() if variant in variants.values()), variant)


def variant_for(version: str, language: str) -> str:
    return CLASSIC_VARIANTS[version][language] if version in CLASSIC_VARIANTS else version


def installation_name(variant: str, pack: str, original_text: bool) -> str:
    suffix = "-text" if original_text and pack != "original" else ""
    return f"{variant}-{pack}{suffix}"


def launch_arguments(build: Build, language: str, size: str, scale: str,
                     fixes: bool, skip_intro: bool, *, map_scale: str = DEFAULT_MAP_SCALE, mode: str = SOLO,
                     host_address: str = "") -> list[str]:
    if mode != SOLO and build != BUILDS["plus"]:
        raise ValueError("LAN play requires the Plus build.")
    if not build.options:
        return []

    args = []
    if language_option := LANGUAGES[language]:
        args.append(language_option)
    if size != SIZES[0]:
        dimensions = re.fullmatch(r"([0-9]{1,4})\s*[xX×]\s*([0-9]{1,4})", size.strip())
        if dimensions is None:
            raise ValueError("Enter the window size as width × height, for example 1280×720.")
        width, height = (int(value) for value in dimensions.groups())
        if not (640 <= width <= MAX_DIMENSION and 480 <= height <= MAX_DIMENSION):
            raise ValueError(f"Window width must be 640–{MAX_DIMENSION} and height 480–{MAX_DIMENSION} pixels.")
        if width * height > MAX_PIXELS:
            raise ValueError(f"Window dimensions must fit within {MAX_PIXELS:,} pixels in total.")
        if scale == "2×" and (width < 1280 or height < 960):
            raise ValueError("2× interface scale requires a window of at least 1280×960.")
        args.append(f"/size={width}x{height}")
    args.append(f"/scale={scale[0]}")
    args.append(f"/mapscale={map_scale[0]}")
    args.append("/fixes" if fixes else "/original")
    if skip_intro and mode != JOIN_LAN:
        args.append("/skipintro")
    if mode == HOST_LAN:
        args.append("/host")
    elif mode == JOIN_LAN:
        try:
            address = IPv4Address(host_address.strip())
        except ValueError:
            raise ValueError("Enter the host’s IPv4 address, such as 192.168.1.20.") from None
        args.append(f"/join={address}")
    return args


def start_game(executable: Path, args: list[str]) -> subprocess.Popen[bytes]:
    command = [str(executable), *args]
    if os.name != "nt":
        command.insert(0, "wine")
    return subprocess.Popen(command, cwd=executable.parent)


def start_wine8_game(executable: Path, args: list[str]) -> subprocess.Popen[bytes]:
    display = os.environ.get("DISPLAY", "")
    display_match = re.fullmatch(r"(?:unix/)?:(\d+)(?:\.\d+)?", display)
    if not display_match:
        raise ValueError("Docker Wine 8 needs a local X11 or XWayland display.")

    records = subprocess.run(["xauth", "nlist", display], capture_output=True, text=True, timeout=5)
    if records.returncode or not records.stdout.strip():
        raise ValueError("Docker Wine 8 could not read the current X11 session cookie with xauth.")
    # FamilyWild lets the existing display cookie work across container hostnames.
    cookie = bytes.fromhex("".join("ffff" + record[4:] for record in records.stdout.splitlines()))
    socket = f"/tmp/.X11-unix/X{display_match[1]}"
    directory = str(executable.parent).replace('"', '""')
    setup = ('umask 077; HOME=$(mktemp -d) && '
             'export HOME XAUTHORITY="$HOME/Xauthority" WINEPREFIX="$HOME/wine" && '
             'cat > "$XAUTHORITY" && exec wine "$@"')
    uid, gid = os.getuid(), os.getgid()
    command = [
        "docker", "run", "--rm", "-i", "--pull=never", "--network=none", "--cap-drop=ALL",
        "--security-opt=no-new-privileges", "--security-opt=seccomp=unconfined", "--ipc=host",
        "--user", f"{uid}:{gid}",
        "--mount", f'type=bind,"source={directory}",target=/game',
        "--mount", f"type=bind,source={socket},target={socket},readonly",
        "--workdir", "/game", "--env", f"DISPLAY={display}", "--env", "WINEARCH=win32",
    ]
    pulse = Path(os.environ.get("XDG_RUNTIME_DIR", f"/run/user/{uid}")) / "pulse" / "native"
    if pulse.is_socket():
        pulse_source = str(pulse).replace('"', '""')
        command.extend(["--mount", f'type=bind,"source={pulse_source}",target=/tmp/holiday-pulse,readonly',
                        "--env", "PULSE_SERVER=unix:/tmp/holiday-pulse"])
    command.extend(["--entrypoint", "/bin/sh", WINE8_IMAGE, "-c", setup, "holiday", f"/game/{executable.name}", *args])
    process = subprocess.Popen(command, cwd=executable.parent, stdin=subprocess.PIPE)
    assert process.stdin is not None
    try:
        with process.stdin as stream:
            stream.write(cookie)
    except BrokenPipeError:
        # The launcher reports Docker's exit code if it closed stdin early.
        pass
    return process
