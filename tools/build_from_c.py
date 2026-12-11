"""Build both executables from the C translation and check their SHA-256.

Stages a copy of the project in .scratch/c-build, converts src/main to C
(.scratch/c-build/c), deletes the Pascal, regenerates it from the C with
`pas2c.to_pas`, runs ./build.sh for each target and compares dist/*.EXE with
the reference hashes in status.json. Exit status 1 on any mismatch.
"""

import hashlib
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path

from pas2c import to_c, to_pas

PASCAL_SUFFIXES = (".PAS", ".INC", ".DPR")
SKIP = {".git", ".scratch", ".venv", "build", "output", "dist", "bin", ".rebrew", ".pytest_cache"}
TARGETS = {"main": ("measurement", "HOLIDAY.EXE"), "english": ("english_measurement", "HOLIDAYE.EXE")}


def project_root() -> Path:
    for path in Path(__file__).resolve().parents:
        if (path / "rebrew-project.toml").is_file():
            return path
    raise SystemExit("rebrew-project.toml not found above " + __file__)


def main() -> int:
    root = project_root()
    stage = root / ".scratch" / "c-build"
    shutil.rmtree(stage, ignore_errors=True)
    shutil.copytree(root, stage, ignore=lambda d, names: SKIP & set(names) if Path(d) == root else ())
    pas_dir, c_dir = stage / "src" / "main", stage / "c"
    c_dir.mkdir()
    for path in sorted(pas_dir.iterdir()):
        if path.suffix.upper() in PASCAL_SUFFIXES:
            (c_dir / (path.name + ".c")).write_bytes(to_c(path.read_bytes().decode("latin-1")).encode("latin-1"))
            path.unlink()
    for path in sorted(c_dir.iterdir()):
        (pas_dir / path.name.removesuffix(".c")).write_bytes(to_pas(path.read_bytes().decode("latin-1")).encode("latin-1"))

    refs = json.loads((root / "status.json").read_text())
    env = os.environ | {"UV_PROJECT_ENVIRONMENT": str(root / ".venv")}
    failed = False
    for target, (key, exe) in TARGETS.items():
        # The Delphi 1 toolchain runs in Docker behind build.sh; no in-process API exists.
        subprocess.run(["./build.sh", target], cwd=stage, env=env, check=True)
        got = hashlib.sha256((stage / "dist" / exe).read_bytes()).hexdigest()
        want = refs[key]["reference_sha256"]
        print(f"{target}: {exe} {got} {'MATCH' if got == want else 'MISMATCH, want ' + want}")
        failed |= got != want
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
