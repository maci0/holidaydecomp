from pathlib import Path

import pytest

from pas2c import to_c, to_pas

ROOT = next(p for p in Path(__file__).resolve().parents if (p / "rebrew-project.toml").is_file())
UNITS = sorted(p for p in (ROOT / "src" / "main").iterdir() if p.suffix.upper() in (".PAS", ".INC", ".DPR"))


@pytest.mark.parametrize("path", UNITS, ids=lambda p: p.name)
def test_unit_round_trips(path: Path) -> None:
    text = path.read_bytes().decode("latin-1")
    assert to_pas(to_c(text)) == text


@pytest.mark.parametrize(("pas", "c"), [
    ("if a <> b then x := y div 2;", "if( a != b ) x = y / 2;"),
    ("while p^.Next <> nil do p := p^.Next;", "while( p[*].Next != NULL ) p = p[*].Next;"),
    ("case k of 1: s := 'it''s'#13; end;", 'switch( k ){ 1: s = "it\'s"CHR(13); };'),
    ("T = record case Integer of 0: (w: Word); end;", "T == struct { switch( Integer ) 0: (w: Word); };"),
    ("repeat Inc(i) until i >= $FF;", "do { Inc(i) } UNTIL i >= 0xFF;"),
    ("{ a */ b } (* ~c *) struct: Byte;", "/* a *\\/ b */ /*~ ~c */ pas_struct: Byte;"),
    ("asm mov ax, $10 { n } end;", "__asm { mov ax, $10 /* n */ };"),
    ("TF = class(TForm) end; TG = class;", "TF == CLASS(TForm) END; TG == CLASS;"),
])
def test_translation(pas: str, c: str) -> None:
    assert to_c(pas) == c
    assert to_pas(c) == pas
