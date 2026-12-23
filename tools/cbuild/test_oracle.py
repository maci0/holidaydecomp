"""oracle.py without DCC: how a failed probe is split and which scopes are asked."""

import json
from pathlib import Path

import oracle
import pytest

UNITS = {"BITBLT": "WinProcs", "TCONTROL.REFRESH": "Controls", "GETMEM": "System"}


class FakeDcc(oracle.Oracle):
    """Answers from UNITS; a failed run logs the first bad line, as DCC does."""

    runs = 0

    def compile(self, todo: list[tuple], uses: tuple[str, ...], work: Path) -> bool:
        self.runs += 1
        bad = next((i for i, q in enumerate(todo) if UNITS.get(q[1]) not in (*uses, "System")), None)
        if bad is None:
            return True
        line = oracle.probe_head(uses).count("\n") + bad + 1
        (work / "dccout.txt").write_text(f"PROBE.DPR(1)\rPROBE.DPR({line}): Error 3: Unknown identifier.")
        return False

    def classify_all(self, todo: list[tuple], work: Path) -> None:
        for q in todo:
            self.answers[json.dumps(q)] = UNITS[q[1]] if q[0] == "unit" else "0:1:2"


def test_a_scope_without_the_unit_costs_no_probe(tmp_path: Path) -> None:
    dcc = FakeDcc(tmp_path / "oracle.json", tmp_path / "work")
    graphics, windows = ("Graphics",), ("WinTypes", "WinProcs", "Controls")
    names = [*UNITS, "SPLICE_X"]
    dcc.ask([("basm", name, scope) for scope in (graphics, windows) for name in names])
    assert [dcc.get(("basm", name, graphics)) for name in names] == [None, None, "0:1:2", None]
    assert [dcc.get(("basm", name, windows)) for name in names] == ["0:1:2", "0:1:2", "0:1:2", None]
    assert dcc.runs <= 5  # the units (one rejected name splits the batch), then one run per scope


@pytest.mark.parametrize(("line", "question"), [(5, None), (6, 0), (7, 1), (8, 1), (9, 2), (10, None)])
def test_an_error_line_names_its_question(tmp_path: Path, line: int, question: int | None) -> None:
    todo = [("const", "A"), ("instance", "TForm"), ("size", "TPoint")]  # an instance question takes two lines
    (tmp_path / "dccout.txt").write_text(f"PROBE.DPR(1)\rPROBE.DPR({line}): Error 3: Unknown identifier.")
    assert oracle.rejected(todo, ("WinTypes",), tmp_path) == question


def test_no_log_names_no_question(tmp_path: Path) -> None:
    assert oracle.rejected([("const", "A")], (), tmp_path) is None


def test_the_unit_of_an_answer() -> None:
    units = [(1, 2, 0x73, "PROBE"), (7, 2, 0x2293, "SysUtils"), (7, 0x2295, 0x11AD, "System")]
    assert oracle.unit_of("0:7:2300", units) == "System"
    assert oracle.unit_of("0:7:795", units) == "SysUtils"
    assert oracle.unit_of("1:5:22", units) == "WinProcs"
    assert oracle.unit_of(None, units) is None
