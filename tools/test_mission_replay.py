"""tools/mission/replay.py runs tas.Player with a session of its own."""
import re
import sys
from pathlib import Path

ROOT = next(p for p in Path(__file__).resolve().parents if (p / "rebrew-project.toml").is_file())
sys.path[:0] = [str(ROOT / "tools/mission"), str(ROOT / "tools/lan")]
import pytest  # noqa: E402
import replay  # noqa: E402
import tas  # noqa: E402


def test_the_session_has_what_a_player_reads_at_its_start(monkeypatch: pytest.MonkeyPatch):
    monkeypatch.setattr(tas, "SCREEN", tas.SCREEN)  # a Session changes it
    source = Path(tas.__file__).read_text()
    start = source[source.index("class Player:"):]
    start = start[start.index("def __init__"):start.index("\n    def ", start.index("def __init__") + 1)]
    names = set(re.findall(r"\bsession\.(\w+)", start))
    assert "screen" in names
    session = replay.Session(Path())
    assert session.screen == tas.SCREEN == "640x480"
    assert [n for n in sorted(names) if not hasattr(session, n)] == []
