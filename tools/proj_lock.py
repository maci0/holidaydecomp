#!/usr/bin/env python3
"""Project root discovery (`project_root()` -> `rebrew-project.toml`) and `.scratch/proj.lock` (`locked()`, shared with shell `flock` so `./build.sh` and `rebrew binary ne-compare` serialize).

    from proj_lock import locked

    with locked():
        ...  # build, compare
"""

from __future__ import annotations

import contextlib
import fcntl
import os
import sys
from collections.abc import Iterator
from pathlib import Path

#: The lock file, shared with the shell commands that run the same pipeline.
LOCK_NAME = ".scratch/proj.lock"


def project_root(start: Path | None = None) -> Path:
    """The checkout root, found by walking up to the project marker."""
    here = (start or Path(__file__)).resolve()
    for candidate in (here, *here.parents):
        if (candidate / "rebrew-project.toml").is_file():
            return candidate
    raise FileNotFoundError("no rebrew-project.toml above this script")


def inherits_lock(path: Path) -> bool:
    """True if this process inherited an open fd to `path` via `flock -c` (inspected via `/proc`; returns False if `/proc` unavailable)."""
    try:
        names = os.listdir("/proc/self/fd")
    except OSError:
        return False
    wanted = os.path.realpath(path)
    for name in names:
        try:
            target = os.readlink(f"/proc/self/fd/{name}")
        except OSError:
            continue                      # the descriptor closed while we read it
        if os.path.realpath(target.removesuffix(" (deleted)")) == wanted:
            return True
    return False


@contextlib.contextmanager
def locked(root: Path | None = None, *, quiet: bool = False) -> Iterator[Path]:
    """Hold `.scratch/proj.lock` across the block (re-entrant under an outer `flock FILE cmd`, prints one line when waiting).

    Wrap externally with `flock`: plain `./build.sh`, plain `rebrew binary ne-compare`, and `dfm`/`gen_*` `--check` scripts (probe-building tests lock internally).
    """
    base = root or project_root()
    path = base / LOCK_NAME
    if inherits_lock(path):
        if not quiet:
            print(f"running under an outer {LOCK_NAME} holder", file=sys.stderr,
                  flush=True)
        yield path
        return
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("a+") as handle:
        try:
            fcntl.flock(handle, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            if not quiet:
                print(f"waiting for {LOCK_NAME}", file=sys.stderr, flush=True)
            fcntl.flock(handle, fcntl.LOCK_EX)
        try:
            yield path
        finally:
            fcntl.flock(handle, fcntl.LOCK_UN)
