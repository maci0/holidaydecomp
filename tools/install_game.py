#!/usr/bin/env python3
"""Assemble the verified German Holiday Island build in a fresh directory."""
import argparse
import hashlib
import json
import ntpath
import os
from pathlib import Path
import re
import shutil
import tempfile

from extract_assets import Entry, inventory

ROOT = Path(__file__).resolve().parents[1]

GERMAN_SHA256 = "dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07"
ENGLISH_SHA256 = "cfdda08c46a8500e151421209a6b8e3bed7edca8cd64593135db1f3bc670d7f9"
WAVEMIX_SHA256 = "bccd6ea5572138fc267899449f9dd6373a4d7768fe5f45ba075092ec24cc46c6"
SETUP = b".\\\r\n0\r\n0\r\nH\r\nH\r\n"
REQUIRED_DIRS = {
    "data", "filmhi", "grafik", "maps", "musik", "sound",
    "spradeu1", "spradeu2", "spradeu3", "szenario", "texte",
}
# STATEIO validates these movies explicitly. The other entries are startup inputs.
REQUIRED_FILES = {
    "data/modatyp.dat", "texte/start.txt", "texte/szenario.txt", "grafik/start1.bmp",
    *("filmhi/" + movie + ".avi" for movie in (
        "abende", "abgeld", "abking", "ableute", "abluxus", "aboeko", "abpleite",
        "absurfer", "haitauch", "miss", "oel", "piranhas", "pleite", "ratten",
        "saufbier", "spreng", "stink", "surfwm", "tennis", "tuschel", "abrente",
    )),
}


def checked_path(path):
    path = path.absolute()
    if ".." in path.parts:
        raise ValueError(f"Parent traversal is not allowed: {path}")
    for part in (*reversed(path.parents), path):
        if part.is_symlink():
            raise ValueError(f"Symlinks are not allowed: {part}")
    return path


def sha256(path):
    if not path.is_file():
        raise ValueError(f"Required file is missing or is not a regular file: {path}")
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def read_native_manifest(manifest):
    if not manifest.is_file():
        raise ValueError(f"Required asset manifest is missing or is not a regular file: {manifest}")
    data = json.loads(manifest.read_text(encoding="utf-8"))
    if (
        not isinstance(data, dict) or type(data.get("version")) is not int
        or data["version"] != 1 or not isinstance(data.get("entries"), list)
        or not isinstance(data.get("counts"), dict) or data.get("errors") != []
        or data["counts"].get("failed") != 0
    ):
        raise ValueError("Expected a successful version 1 asset manifest")

    native = []
    for row in data["entries"]:
        if not isinstance(row, dict) or row.get("status") not in ("copied", "skipped", "failed"):
            raise ValueError("Invalid asset manifest entry")
        if row["status"] == "failed":
            raise ValueError("The asset manifest contains a failed native entry")
        if row["status"] == "skipped":
            continue

        raw = row.get("path")
        if not isinstance(raw, str) or any(ntpath.isreserved(part) for part in raw.split("/")):
            raise ValueError(f"Invalid asset path: {raw!r}")
        expected = row.get("source_sha256")
        size = row.get("bytes")
        if (not isinstance(expected, str) or not re.fullmatch(r"[0-9a-f]{64}", expected)
                or row.get("output_sha256") != expected or type(size) is not int or size < 0):
            raise ValueError(f"Invalid native asset size or hashes: {raw}")
        entry = Entry(raw, size)
        if not entry.selected or raw.casefold().endswith(".utf8.txt"):
            raise ValueError(f"Not a German native asset: {raw}")
        native.append((entry, expected))

    inventory(entry for entry, _ in native)
    files = {}
    for entry, expected in native:
        relative = Path(entry.path)
        source = checked_path(manifest.parent / relative)
        if sha256(source) != expected or source.stat().st_size != entry.size:
            raise ValueError(f"Asset size or SHA-256 mismatch: {entry.path}")
        files[entry.path.casefold()] = (source, relative, expected)

    if type(data["counts"].get("copied")) is not int or data["counts"]["copied"] != len(files):
        raise ValueError("Manifest copied count does not match its native entries")
    directories = {path.split("/")[0] for path in files if "/" in path}
    missing = sorted((REQUIRED_FILES - files.keys()) | (REQUIRED_DIRS - directories))
    if missing:
        raise ValueError("Missing required German assets: " + ", ".join(missing))
    return list(files.values()), data.get("runtime", [])


def install_game(executable, manifest, wavemix, destination):
    executable, manifest, destination = map(checked_path, (executable, manifest, destination))
    if wavemix is not None:
        wavemix = checked_path(wavemix)
    inputs = [executable, manifest.parent]
    if wavemix is not None:
        inputs.append(wavemix)
    for source in inputs:
        if destination.is_relative_to(source) or source.is_relative_to(destination):
            raise ValueError(f"Destination overlaps an input: {source}")
    if destination.exists() and (not destination.is_dir() or any(destination.iterdir())):
        raise ValueError(f"Destination must be absent or an empty directory: {destination}")
    if not destination.parent.is_dir():
        raise ValueError(f"Destination parent does not exist: {destination.parent}")

    exe_digest = sha256(executable)
    if exe_digest == ENGLISH_SHA256:
        raise ValueError("English requires matching English assets, which this German installer does not assemble")
    if exe_digest != GERMAN_SHA256:
        raise ValueError("Executable SHA-256 does not match the verified German build")
    files, runtimes = read_native_manifest(manifest)
    if wavemix is None:
        if not runtimes:
            raise ValueError("WAVEMIX.DLL is required. Use an asset bundle with the vendor runtime or --wavemix")
        if not isinstance(runtimes, list) or len(runtimes) != 1 or not isinstance(runtimes[0], dict):
            raise ValueError("Expected one WAVEMIX.DLL runtime manifest entry")
        row = runtimes[0]
        if (
            row.get("module") != "WAVEMIX" or row.get("path") != "runtime/WAVEMIX.DLL"
            or row.get("status") != "copied" or row.get("bytes") != 26112
            or row.get("source_sha256") != WAVEMIX_SHA256 or row.get("output_sha256") != WAVEMIX_SHA256
        ):
            raise ValueError("Invalid WAVEMIX.DLL runtime manifest entry")
        wavemix = checked_path(manifest.parent / row["path"])
    if sha256(wavemix) != WAVEMIX_SHA256:
        raise ValueError("WAVEMIX.DLL SHA-256 does not match the verified vendor runtime")
    files += [
        (executable, Path("HOLIDAY.EXE"), exe_digest),
        (wavemix, Path("WAVEMIX.DLL"), WAVEMIX_SHA256),
    ]

    with tempfile.TemporaryDirectory(prefix=".holiday-install-", dir=destination.parent) as temporary:
        payload = Path(temporary) / "game"
        payload.mkdir()
        for source, relative, expected in files:
            target = payload / relative
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(checked_path(source), target)
            if sha256(target) != expected:
                raise ValueError(f"Input changed while copying: {source}")
        (payload / "setup.dat").write_bytes(SETUP)
        checked_path(destination)
        # On the Linux build host this atomically installs into an absent or empty target.
        # Renaming a directory onto a nonempty target fails without replacing its contents.
        os.rename(payload, destination)
    return len(files) - 2


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("destination", type=Path, help="new or empty game directory")
    parser.add_argument("--manifest", required=True, type=Path, help="asset extractor manifest.json")
    parser.add_argument("--exe", type=Path, default=ROOT / "dist/HOLIDAY.EXE")
    parser.add_argument("--wavemix", type=Path, help="verified vendor DLL for an asset-only manifest")
    args = parser.parse_args()
    try:
        count = install_game(args.exe, args.manifest, args.wavemix, args.destination)
    except (OSError, ValueError) as exc:
        parser.exit(1, f"install_game: {exc}\n")
    print(f"Installed HOLIDAY.EXE, WAVEMIX.DLL, setup.dat and {count} native assets in {args.destination}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
