from token_check import missing


def test_reports_dropped_address_and_count():
    old = "Proc at `2:0x2AC7` reads 0x10 bytes from [map](docs/a.md) 3 times."
    new = "Proc at `2:0x2AC7` reads bytes from map 3 times."
    assert missing(old, new) == {"0x10": 1, "](docs/a.md)": 1}


def test_reworded_text_with_all_tokens_passes():
    old = "It is worth noting that segment 14 has 177 procedures at 14:0x0ad5."
    new = "Segment 14 has 177 procedures at 14:0x0ad5."
    assert not missing(old, new)


def test_double_backtick_span_is_one_token():
    old = "``**`14:0x210A`** (1291 bytes)`` (round 638)"
    assert missing(old, "``**`14:0x210A`** (1291 bytes)``") == {"638": 1}


def test_counts_repeats():
    assert missing("0x1 and 0x1", "0x1") == {"0x1": 1}


def test_reflowed_span_passes():
    assert not missing("run `kuna 0x18004d\n--count 8` once", "run `kuna 0x18004d --count 8` once")


def test_span_does_not_cross_paragraphs():
    old = "a ` stray\n\nnext `x` 7"
    assert missing(old, "a stray\n\nnext `x` 7") == {}
