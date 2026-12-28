#!/usr/bin/env python3
"""Package raw DCC output with the original, checksum-pinned W8LOSS tool."""
import argparse
from dataclasses import replace
from pathlib import Path
import shutil
import tempfile

from rebrew.compiler.toolchain import get_toolchain, run_toolchain
from rebrew.formats.ne_analysis import NeImage

from delphi_disc import disc_file

ROOT = Path(__file__).resolve().parent.parent
PROGRAMS = {"main": "HOLIDAY.EXE", "english": "HOLIDAYE.EXE", "erweitert": "HOLIDAYX.EXE",
            "japan": "HOLIDAYJ.EXE"}
TOOL_SHA256 = "671d3935c2cd85feb617de69f65ae858dee0fd5b556b22d13b182cd2b9bc99ce"
RUN_OPTIMIZER = r"""set -eu
. /usr/local/lib/rebrew/wrapper-common.sh
rebrew_dosbox_run /work 'C:\W8LOSS.EXE C:\RAW.EXE C:\OPT.EXE > C:\OPT.LOG'
cat /work/OPT.LOG
test "$DOSBOX_STATUS" -eq 0
test -s /work/OPT.EXE
"""


def tool_bytes(path: Path) -> bytes:
    return disc_file(path, "BIN/W8LOSS.EXE", TOOL_SHA256)


def optimize(raw: Path, output: Path, tool: Path, work_root: Path) -> Path:
    if raw.resolve() == output.resolve():
        raise ValueError("packaged output must differ from raw compiler output")
    NeImage(raw)
    payload = tool_bytes(tool)
    work_root.mkdir(parents=True, exist_ok=True)
    work = Path(tempfile.mkdtemp(prefix="w8loss-", dir=work_root))
    shutil.copyfile(raw, work / "RAW.EXE")
    (work / "W8LOSS.EXE").write_bytes(payload)
    spec = replace(get_toolchain("delphi-1.0"), image_entrypoint="/bin/sh")
    result = run_toolchain(spec, ["-c", RUN_OPTIMIZER], workdir=work, timeout=300)
    (work / "runner.log").write_text(result.stdout + result.stderr)
    if result.returncode:
        raise RuntimeError(f"W8LOSS failed; logs retained in {work}")
    packaged = work / "OPT.EXE"
    NeImage(packaged)
    output.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=output.parent, delete=False) as temporary:
        temporary.write(packaged.read_bytes())
    Path(temporary.name).replace(output)
    print(f"packaged {output}; raw input and optimizer logs retained in {work}")
    return work


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("target", nargs="?", choices=tuple(PROGRAMS), default="main")
    target = parser.parse_args().target
    optimize(ROOT / "bin" / target / "HOLIDAY.EXE", ROOT / "dist" / PROGRAMS[target],
             ROOT / "toolchain/W8LOSS.EXE", ROOT / "build" / target)
