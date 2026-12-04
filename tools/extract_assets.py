#!/usr/bin/env python3
"""Copy Holiday Island media from a game directory or CD image."""
import argparse
from contextlib import ExitStack, contextmanager
from dataclasses import dataclass
import hashlib
import io
import json
import os
from pathlib import Path
import re
import shutil
import stat
import subprocess
import sys
import tarfile


ROOT = Path(__file__).resolve().parents[1]
ASSETS = {
    "DATA": (".DAT",), "GRAFIK": (".BMP",), "FILMHI": (".AVI",), "FILMLO": (".AVI",),
    "MUSIK": (".MID",), "SOUND": (".WAV",), "SOUNDLO": (".WAV",), "SPRADEU1": (".WAV",),
    "SPRADEU2": (".WAV",), "SPRADEU3": (".WAV",), "MAPS": (".MAP",),
    "SZENARIO": (".HIS",), "TEXTE": (".TXT",),
    "SPRACHE1": (".WAV",), "SPRACHE2": (".WAV",), "SPRACHE3": (".WAV",),
    "UPGRADE": (".DAT", ".BMP", ".HIS", ".TXT", ".WAV", ".AVI", ".MID", ".MAP"),
}
WAVEMIX_SIZE = 26112
WAVEMIX_SHA256 = "bccd6ea5572138fc267899449f9dd6373a4d7768fe5f45ba075092ec24cc46c6"
DIR_FLAGS = os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW


FIXED_ROWS = {
    'ANIMDAT1.DAT': (5, 11, 683),
    'ANIMDAT2.DAT': (5, 4, 1064),
    'ANIMDAT3.DAT': (5, 3, 204),
    'ANIMDAT4.DAT': (5, 3, 128),
    'NEINTRAG.DAT': (3, 4, 101),
    'FONTDAT1.DAT': (5, 8, 32),
    'FONTDAT2.DAT': (5, 8, 32),
    'HAUSPOS.DAT': (5, 12, 673),
    'HAUSNR.DAT': (5, 8, 127),
    'GROUNDNR.DAT': (5, 2, 95),
    'GFXPOS.DAT': (5, 6, 133),
    'STRASPOS.DAT': (5, 6, 45),
    'FLUSSPOS.DAT': (5, 6, 40),
    **{name: (10, 12, 41) for name in
       ('EREIGNIS.DAT', *(f'EREIGN{i}.DAT' for i in range(1, 7)))},
}
SIGNED_DECIMAL = re.compile(rb'[ \t]*[+-]?[0-9]+[ \t]*')


def physical_lines(data):
    if not data:
        return []
    records = data.split(b'\r\n')
    return [*(record + b'\r\n' for record in records[:-1]), *([records[-1]] if records[-1] else [])]


def decode_fixed_rows(name, data):
    width, count, consumed = FIXED_ROWS[name]
    lines = physical_lines(data)
    if len(lines) < consumed:
        raise ValueError(f'{name} has fewer than {consumed} physical rows')
    group = 0
    for i, raw in enumerate(lines, 1):
        result = {'line': i, 'raw_hex': raw.hex()}
        if i <= consumed:
            body = raw.removesuffix(b'\r\n')
            cells = [body[offset:offset + width] for offset in range(0, width * count, width)]
            if len(body) < width * count or any(not SIGNED_DECIMAL.fullmatch(cell) for cell in cells):
                raise ValueError(f'{name} line {i} has a malformed numeric prefix')
            result['values'] = [int(cell) for cell in cells]
            result['tail_hex'] = body[width * count:].hex()
            if name == 'ANIMDAT2.DAT':
                result['sequence_index'] = group
                group += (result['values'][3] & 255) == 255
        yield result
    if name == 'ANIMDAT2.DAT' and group != 40:
        raise ValueError(f'{name} contains {group} sequence terminators')


@dataclass(frozen=True)
class Entry:
    path: str
    size: int | None

    @property
    def selected(self):
        parts = self.path.upper().split("/")
        if len(parts) == 1:
            return parts[0] == "HOLIDA1A.ICO"
        return (not parts[-1].endswith(".UTF8.TXT")
                and Path(parts[-1]).suffix in ASSETS.get(parts[0], ()))


def check_path(name):
    if (any(part in ("", ".", "..") for part in name.split("/"))
            or any(c in name for c in "\\:")
            or any(ord(c) < 32 or ord(c) == 127 for c in name)):
        raise ValueError(f"Unsafe asset path: {name!r}")


@contextmanager
def directory(parent, parts, *, create=False):
    fd = os.dup(parent)
    try:
        for part in parts:
            if create:
                try:
                    os.mkdir(part, 0o700, dir_fd=fd)
                except FileExistsError:
                    pass
            child = os.open(part, DIR_FLAGS, dir_fd=fd)
            os.close(fd)
            fd = child
        yield fd
    finally:
        os.close(fd)


@contextmanager
def archive(image):
    # Convert through stdout so the archive program never writes any paths.
    image.seek(0)
    with subprocess.Popen(["bsdtar", "-cf", "-", "@-"], stdin=image,
                          stdout=subprocess.PIPE) as process:
        try:
            with tarfile.open(fileobj=process.stdout, mode="r|") as stream:
                yield stream
            while process.stdout.read(1 << 20):
                pass
        except BaseException:
            process.kill()
            raise
        if process.wait():
            raise ValueError("bsdtar could not read the ISO")


def archive_entry(member):
    if member.isdir():
        return Entry(member.name, None)
    if member.type not in (tarfile.REGTYPE, tarfile.AREGTYPE) or member.sparse is not None:
        raise ValueError(f"Unsupported archive entry type: {member.name!r}")
    return Entry(member.name, member.size)


def folder_entries(source):
    for path, dirs, names, fd in os.fwalk(".", dir_fd=source):
        prefix = "" if path == "." else path[2:] + "/"
        for name in dirs + names:
            mode = os.stat(name, dir_fd=fd, follow_symlinks=False)
            entry = prefix + name
            if stat.S_ISDIR(mode.st_mode):
                yield Entry(entry, None)
            elif stat.S_ISREG(mode.st_mode):
                yield Entry(entry, mode.st_size)
            else:
                raise ValueError(f"Unsupported folder entry type: {entry!r}")


def inventory(entries):
    result = {}
    spellings = {}
    for entry in entries:
        if entry == Entry(".", None):
            continue
        check_path(entry.path)
        if entry.path in result:
            raise ValueError(f"Duplicate input path: {entry.path!r}")
        parts = entry.path.split("/")
        for index in range(1, len(parts) + 1):
            prefix = "/".join(parts[:index])
            if spellings.setdefault(prefix.casefold(), prefix) != prefix:
                raise ValueError(f"Case-colliding input path: {prefix!r}")
        result[entry.path] = entry
    for path in result:
        parent = path.rpartition("/")[0]
        while parent:
            if parent in result and result[parent].size is not None:
                raise ValueError(f"Input file is also a directory: {parent!r}")
            parent = parent.rpartition("/")[0]
    if not any(entry.selected for entry in result.values() if entry.size is not None):
        raise ValueError("No Holiday Island assets found at the input root")
    return result


def write_file(parent, name, source, size):
    fd = os.open(name, os.O_RDWR | os.O_CREAT | os.O_EXCL | os.O_NOFOLLOW, 0o600, dir_fd=parent)
    try:
        with os.fdopen(fd, "w+b") as output:
            digest = hashlib.sha256()
            copied = 0
            for chunk in iter(lambda: source.read(1 << 20), b""):
                output.write(chunk)
                digest.update(chunk)
                copied += len(chunk)
            output.seek(0)
            expected = digest.hexdigest()
            actual = hashlib.file_digest(output, "sha256").hexdigest()
            if copied != size or actual != expected:
                raise ValueError(f"Size or digest mismatch while copying {name!r}")
    except BaseException:
        os.unlink(name, dir_fd=parent)
        raise
    return {"bytes": copied, "source_sha256": expected, "output_sha256": actual}


def add_companion(parent, name, entry, row, occupied, *, png):
    suffix = Path(name).suffix.upper()
    if suffix not in (".TXT", ".DAT") and not (png and suffix == ".BMP"):
        return
    with os.fdopen(os.open(name, os.O_RDONLY | os.O_NOFOLLOW, dir_fd=parent), "rb") as original:
        if suffix == ".BMP":
            result = subprocess.run(
                ["ffmpeg", "-nostdin", "-v", "error", "-f", "image2pipe", "-c:v", "bmp",
                 "-i", "pipe:0", "-frames:v", "1", "-c:v", "png", "-f", "image2pipe", "pipe:1"],
                stdin=original, capture_output=True, check=False,
            )
            if result.returncode or not result.stdout.startswith(b"\x89PNG\r\n\x1a\n"):
                original.seek(0)
                header = original.read(6)
                if header.startswith(b"BM") and len(header) == 6:
                    declared = int.from_bytes(header[2:], "little")
                    if declared > entry.size:
                        raise ValueError(f"BMP declares {declared} bytes but the source has {entry.size} bytes")
                raise ValueError(result.stderr.decode(errors="replace").strip() or "No PNG produced")
            payload, extension = result.stdout, ".png"
        else:
            payload = original.read()
            table = name.upper()
            if entry.path.upper().startswith("DATA/") and entry.path.count("/") == 1 and table in FIXED_ROWS:
                payload = "".join(json.dumps(line) + "\n" for line in decode_fixed_rows(table, payload)).encode("utf-8")
                extension = ".jsonl"
            elif not payload.isascii():
                row["companion"] = {"status": "skipped", "reason": "text encoding not established"}
                return
            else:
                extension = ".utf8.txt"
    local = name + extension
    if (entry.path + extension).casefold() in occupied:
        row["companion"] = {"status": "skipped", "reason": "companion path exists in the source inventory"}
        return
    written = write_file(parent, local, io.BytesIO(payload), len(payload))
    row["companion"] = {"status": "decoded", "path": entry.path + extension,
                        "bytes": written["bytes"], "sha256": written["output_sha256"]}


def copy_asset(entry, source, target, row, occupied, *, png):
    parts = entry.path.split("/")
    try:
        with directory(target, parts[:-1], create=True) as parent:
            row.update(write_file(parent, parts[-1], source, entry.size), status="copied")
            try:
                add_companion(parent, parts[-1], entry, row, occupied, png=png)
            except (OSError, ValueError) as error:
                row["companion"] = {"status": "failed", "reason": str(error)}
    except (OSError, ValueError, tarfile.TarError) as error:
        row.update(status="failed", reason=str(error))


def extract(source_fd, target, entries, source_info, *, image=None, png=False, wavemix=None):
    rows = {
        path: {"path": path, "bytes": entry.size, "status": "pending" if entry.selected else "skipped"}
        for path, entry in sorted(entries.items()) if entry.size is not None
    }
    for row in rows.values():
        if row["status"] == "skipped":
            row["reason"] = "outside Holiday Island asset layout"
    occupied = {path.casefold() for path in entries}
    errors = []
    try:
        if image is not None:
            seen = set()
            with archive(image) as stream:
                for member in stream:
                    entry = archive_entry(member)
                    if entry == Entry(".", None):
                        continue
                    if entry.path in seen or entries.get(entry.path) != entry:
                        raise ValueError(f"ISO inventory changed: {entry.path!r}")
                    seen.add(entry.path)
                    if entry.size is not None and entry.selected:
                        with stream.extractfile(member) as source:
                            copy_asset(entry, source, target, rows[entry.path], occupied, png=png)
            if seen != entries.keys():
                raise ValueError("ISO inventory changed")
            image.seek(0)
            if hashlib.file_digest(image, "sha256").hexdigest() != source_info["sha256"]:
                raise ValueError("ISO changed while assets were copied")
        else:
            for path, row in rows.items():
                if row["status"] != "pending":
                    continue
                parts = path.split("/")
                try:
                    with directory(source_fd, parts[:-1]) as parent:
                        fd = os.open(parts[-1], os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK, dir_fd=parent)
                        with os.fdopen(fd, "rb") as source:
                            if not stat.S_ISREG(os.fstat(source.fileno()).st_mode):
                                raise ValueError("Input is no longer a regular file")
                            copy_asset(entries[path], source, target, row, occupied, png=png)
                except (OSError, ValueError) as error:
                    row.update(status="failed", reason=str(error))
    except (OSError, ValueError, tarfile.TarError) as error:
        errors.append(str(error))
    for row in rows.values():
        if row["status"] == "pending":
            row.update(status="failed", reason="input ended before this asset was copied")
    counts = {key: sum(row["status"] == key for row in rows.values()) for key in ("copied", "skipped", "failed")}
    counts["selected"] = counts["copied"] + counts["failed"]
    counts["directories"] = len(entries) - len(rows)
    for outcome in ("decoded", "skipped", "failed"):
        counts[f"companion_{outcome}"] = sum(row.get("companion", {}).get("status") == outcome for row in rows.values())
    runtime = []
    if wavemix is not None:
        row = {"module": "WAVEMIX", "path": "runtime/WAVEMIX.DLL"}
        try:
            with directory(target, ("runtime",), create=True) as parent:
                row.update(write_file(parent, "WAVEMIX.DLL", io.BytesIO(wavemix), len(wavemix)), status="copied")
        except (OSError, ValueError) as error:
            row.update(status="failed", reason=str(error))
            errors.append(str(error))
        runtime.append(row)
    manifest = {"version": 1, "source": source_info, "counts": counts, "errors": errors,
                "entries": list(rows.values()), "runtime": runtime}
    data = (json.dumps(manifest, indent=2) + "\n").encode("utf-8")
    write_file(target, "manifest.json", io.BytesIO(data), len(data))
    return manifest


def read_wavemix(root, runtime_dir):
    with directory(root, runtime_dir.parts[1:]) as folder:
        names = [name for name in os.listdir(folder) if name.casefold() == "wavemix.dll"]
        if len(names) != 1:
            raise ValueError("Runtime directory must contain one WAVEMIX.DLL")
        fd = os.open(names[0], os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK, dir_fd=folder)
        with os.fdopen(fd, "rb") as source:
            info = os.fstat(source.fileno())
            if not stat.S_ISREG(info.st_mode) or info.st_size != WAVEMIX_SIZE:
                raise ValueError("WAVEMIX.DLL has an unexpected type or size")
            data = source.read(WAVEMIX_SIZE + 1)
    if hashlib.sha256(data).hexdigest() != WAVEMIX_SHA256:
        raise ValueError("WAVEMIX.DLL does not match the reviewed vendor DLL")
    return data


def run(source, output, *, png=False, runtime_dir=None):
    source = Path(os.path.abspath(source))
    output = Path(os.path.abspath(output))
    inputs = [source]
    if runtime_dir is not None:
        runtime_dir = Path(os.path.abspath(runtime_dir))
        inputs.append(runtime_dir)
    if any(path == output or path in output.parents or output in path.parents for path in inputs):
        raise ValueError("Input and output paths overlap")
    if png and shutil.which("ffmpeg") is None:
        raise ValueError("--png requires ffmpeg")
    with ExitStack() as stack:
        root = os.open("/", DIR_FLAGS)
        stack.callback(os.close, root)
        with directory(root, source.parts[1:-1]) as parent:
            fd = os.open(source.name, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK, dir_fd=parent)
        stack.callback(os.close, fd)
        mode = os.fstat(fd).st_mode
        image = None
        if stat.S_ISDIR(mode):
            info = {"kind": "folder", "path": str(source)}
            entries = inventory(folder_entries(fd))
        elif stat.S_ISREG(mode) and source.suffix.lower() == ".iso":
            if shutil.which("bsdtar") is None:
                raise ValueError("ISO extraction requires bsdtar")
            image = stack.enter_context(os.fdopen(fd, "rb", closefd=False))
            image.seek(16 * 2048 + 1)
            if image.read(5) != b"CD001":
                raise ValueError("Input lacks an ISO 9660 volume descriptor")
            image.seek(0)
            info = {"kind": "iso", "path": str(source), "sha256": hashlib.file_digest(image, "sha256").hexdigest()}
            with archive(image) as stream:
                entries = inventory(archive_entry(member) for member in stream)
        else:
            raise ValueError("Input must be a game directory or a regular .iso file")
        wavemix = read_wavemix(root, runtime_dir) if runtime_dir is not None else None
        with directory(root, output.parts[1:], create=True) as target:
            if os.listdir(target):
                raise ValueError("Output directory is not empty")
            return extract(fd, target, entries, info, image=image, png=png, wavemix=wavemix)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("--output", type=Path, default=ROOT / "output/assets")
    parser.add_argument("--runtime-dir", type=Path, help="include the reviewed WAVEMIX.DLL from an installed game")
    parser.add_argument("--png", action="store_true", help="create PNG companions for BMP files using ffmpeg")
    args = parser.parse_args()
    try:
        report = run(args.source, args.output, png=args.png, runtime_dir=args.runtime_dir)
    except (OSError, ValueError, tarfile.TarError) as error:
        parser.exit(1, f"{parser.prog}: {error}\n")
    counts = report["counts"]
    print(f"{counts['copied']} native assets copied, {counts['skipped']} skipped, "
          f"{counts['failed']} failed. Manifest at {args.output / 'manifest.json'}.")
    if counts["companion_failed"]:
        print(f"{counts['companion_failed']} companion conversions failed. Native copies are recorded separately.")
    return int(bool(report["errors"] or counts["failed"] or counts["companion_failed"]))


if __name__ == "__main__":
    sys.exit(main())
