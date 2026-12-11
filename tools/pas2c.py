"""Lossless Delphi 1 Pascal <-> C-syntax translation.

`to_c` rewrites Pascal tokens into C spelling (blocks, conditions, operators,
literals, comments) and keeps all whitespace; `to_pas` inverts it exactly,
except that Pascal keyword case is normalized to lowercase. Delphi 1 is the
only compiler that reproduces the shipped bytes, so building the C means
lowering it back with `to_pas` and compiling that (see `build_from_c.py`).

The C is not accepted by a C compiler: declarations, sets, ranges and
Pascal-only constructs stay as uppercase macro-style words.
"""

import re
import sys
from pathlib import Path

KEYWORDS = set(
    "and array as asm begin case class const constructor destructor div do downto else end except "
    "exports file finally for function goto if implementation in inherited initialization inline "
    "interface is label library mod nil not object of or packed procedure program property raise "
    "record repeat set shl shr string then to try type unit until uses var while with xor".split()
)
SIMPLE = {"else": "else", "not": "!", "and": "&&", "or": "||", "xor": "^", "div": "/", "mod": "%",
          "shl": "<<", "shr": ">>", "nil": "NULL"}
OPS = {":=": "=", "=": "==", "<>": "!=", "^": "[*]", "@": "&", "@@": "[&]", "/": "[/]"}
OPENERS = {"if": "if(", "while": "while(", "for": "for(", "with": "WITH(", "case": "switch("}
BLOCK_OPEN = {"begin": "{", "record": "struct {", "try": "try {", "repeat": "do {"}
ESCAPE = "pas_"

# Every word to_c can emit; Pascal identifiers equal to one of them get ESCAPE.
EMITTED = ({w.upper() for w in KEYWORDS} | {"if", "while", "for", "switch", "struct", "try", "do",
           "else", "NULL", "CHR", "WITH", "END", "UNTIL", "EXCEPT",
           "FINALLY", "__asm", "OF"})

PAS_TOKEN = re.compile(r"""
    (?P<ws>\s+)
  | (?P<brace>\{[^}]*\})
  | (?P<paren>\(\*.*?\*\))
  | (?P<str>'(?:[^']|'')*')
  | (?P<chr>\#(?:\$[0-9A-Fa-f]+|[0-9]+))
  | (?P<hex>\$[0-9A-Fa-f]+)
  | (?P<num>[0-9]+(?:\.(?!\.)[0-9]*)?(?:[eE][+-]?[0-9]+)?)
  | (?P<word>[A-Za-z_][A-Za-z0-9_]*)
  | (?P<op>:=|<>|<=|>=|\.\.|@@|.)
""", re.S | re.X)

C_TOKEN = re.compile(r"""
    (?P<ws>\s+)
  | (?P<com>/\*.*?\*/)
  | (?P<str>"(?:[^"\\]|\\.)*")
  | (?P<raw>'(?:[^']|'')*')
  | (?P<chr>CHR\((?:0x[0-9A-Fa-f]+|[0-9]+)\))
  | (?P<hex>0x[0-9A-Fa-f]+)
  | (?P<num>[0-9]+(?:\.(?!\.)[0-9]*)?(?:[eE][+-]?[0-9]+)?)
  | (?P<multi>struct\ \{|try\ \{|do\ \{|__asm\ \{|\}\ EXCEPT\ \{|\}\ FINALLY\ \{|\}\ UNTIL|\[\*\]|\[&\]|\[/\]
       |if\(|while\(|for\(|WITH\(|switch\()
  | (?P<word>[A-Za-z_][A-Za-z0-9_]*)
  | (?P<op>==|!=|<=|>=|\.\.|&&|\|\||<<|>>|.)
""", re.S | re.X)


def _comment_to_c(text: str) -> str:
    body = text[1:-1] if text[0] == "{" else text[2:-2]
    body = body.replace("\\", "\\\\").replace("*/", "*\\/")
    if body.startswith("~"):
        body = "\\" + body
    return "/*" + ("~" if text[0] == "(" else "") + body + "*/"


def _comment_to_pas(text: str) -> str:
    body = text[2:-2]
    paren = body.startswith("~")
    if paren:
        body = body[1:]
    body = re.sub(r"\\(.)", r"\1", body, flags=re.S)
    return "(*" + body + "*)" if paren else "{" + body + "}"


def _tokens(pattern: re.Pattern[str], text: str) -> list[tuple[str, str]]:
    out, pos = [], 0
    while pos < len(text):
        m = pattern.match(text, pos)
        if m is None:
            raise ValueError(f"cannot lex at offset {pos}: {text[pos:pos + 20]!r}")
        out.append((m.lastgroup, m.group()))
        pos = m.end()
    return out


def _next_code(toks: list[tuple[str, str]], i: int) -> str:
    for kind, text in toks[i + 1:]:
        if kind not in ("ws", "brace", "paren"):
            return text.lower()
    return ""


def to_c(pas: str) -> str:
    toks = _tokens(PAS_TOKEN, pas)
    out: list[str] = []
    pending: list[str] = []  # openers waiting for then/do/of
    blocks: list[str] = []  # "}" or "END" for each open end-terminated construct
    prev = ""
    i = 0
    while i < len(toks):
        kind, text = toks[i]
        low = text.lower()
        if kind == "ws":
            out.append(text)
        elif kind in ("brace", "paren"):
            out.append(_comment_to_c(text))
        elif kind == "str":
            body = text[1:-1].replace("''", "'").replace("\\", "\\\\").replace('"', '\\"')
            out.append('"' + body + '"')
        elif kind == "chr":
            out.append("CHR(" + text[1:].replace("$", "0x") + ")")
        elif kind == "hex":
            out.append("0x" + text[1:])
        elif kind == "num":
            out.append(text)
        elif kind == "word" and low not in KEYWORDS:
            out.append(ESCAPE + text if text in EMITTED or text.startswith(ESCAPE) else text)
        elif kind == "word":
            if low == "asm":
                out.append("__asm {")
                i += 1
                while not (toks[i][0] == "word" and toks[i][1].lower() == "end"):
                    k, t = toks[i]
                    out.append(_comment_to_c(t) if k in ("brace", "paren") else t)
                    i += 1
                out.append("}")
            elif low in OPENERS:
                if low == "case" and blocks and blocks[-1] == "record":
                    pending.append("variant")
                else:
                    pending.append(low)
                out.append(OPENERS[low])
            elif low == "then" or (low == "do" and pending and pending[-1] in ("while", "for", "with")):
                pending.pop()
                out.append(")")
            elif low == "of" and pending and pending[-1] in ("case", "variant"):
                if pending.pop() == "case":
                    out.append("){")
                    blocks.append("}")
                else:
                    out.append(")")
            elif low in BLOCK_OPEN:
                out.append(BLOCK_OPEN[low])
                blocks.append("record" if low == "record" else "repeat" if low == "repeat" else "}")
            elif low == "until":
                blocks.pop()
                out.append("} UNTIL")
            elif low in ("except", "finally"):
                out.append("} " + low.upper() + " {")
            elif low == "end":
                out.append("}" if blocks and blocks.pop() != "END" else "END")
            elif low in ("class", "object"):
                out.append(low.upper())
                if prev != "of" and _next_code(toks, i) not in (";", "of", "function", "procedure"):
                    blocks.append("END")
            elif low in SIMPLE:
                out.append(SIMPLE[low])
            else:
                out.append(low.upper())
        else:
            out.append(OPS.get(text, text))
        if kind not in ("ws", "brace", "paren"):
            prev = low
        i += 1
    return "".join(out)


C_MULTI = {"struct {": "record", "try {": "try", "do {": "repeat", "} EXCEPT {": "except",
           "} FINALLY {": "finally", "__asm {": "asm", "} UNTIL": "until", "[*]": "^", "[&]": "@@", "[/]": "/"}
C_OPENER = {"if(": "then", "while(": "do", "for(": "do", "WITH(": "do", "switch(": "of"}
C_OPS = {"=": ":=", "==": "=", "!=": "<>", "!": "not", "&&": "and", "||": "or", "^": "xor",
         "/": "div", "%": "mod", "<<": "shl", ">>": "shr", "&": "@", "{": "begin", "}": "end"}
C_WORDS = {"NULL": "nil", "else": "else", "END": "end"}


def to_pas(c: str) -> str:
    toks = _tokens(C_TOKEN, c)
    out: list[str] = []
    parens: list[str] = []
    i = 0
    while i < len(toks):
        kind, text = toks[i]
        if kind == "ws" or kind == "num" or kind == "raw":
            out.append(text)
        elif kind == "com":
            out.append(_comment_to_pas(text))
        elif kind == "str":
            body = re.sub(r"\\(.)", r"\1", text[1:-1], flags=re.S)
            out.append("'" + body.replace("'", "''") + "'")
        elif kind == "chr":
            out.append("#" + text[4:-1].replace("0x", "$"))
        elif kind == "hex":
            out.append("$" + text[2:])
        elif kind == "multi" and text == "__asm {":
            out.append("asm")
            i += 1
            while toks[i][1] != "}":
                k, t = toks[i]
                out.append(_comment_to_pas(t) if k == "com" else t)
                i += 1
            out.append("end")
        elif kind == "multi" and text in C_OPENER:
            parens.append(C_OPENER[text])
            out.append({"switch(": "case", "WITH(": "with"}.get(text, text[:-1]))
        elif kind == "multi":
            out.append(C_MULTI[text])
        elif kind == "word":
            if text.startswith(ESCAPE):
                out.append(text[len(ESCAPE):])
            elif text in C_WORDS:
                out.append(C_WORDS[text])
            elif text in EMITTED:
                out.append(text.lower())
            else:
                out.append(text)
        elif text == "(":
            parens.append("(")
            out.append(text)
        elif text == ")":
            closer = parens.pop()
            out.append(")" if closer == "(" else closer)
            if closer == "of" and i + 1 < len(toks) and toks[i + 1][1] == "{":
                i += 1  # statement case: the "{" belongs to "of"
        else:
            out.append(C_OPS.get(text, text))
        i += 1
    return "".join(out)


def main() -> int:
    """pas2c.py SRC_DIR OUT_DIR: write OUT_DIR/<name>.c for each .PAS/.INC/.DPR."""
    if len(sys.argv) != 3:
        print(main.__doc__, file=sys.stderr)
        return 2
    src, dst = Path(sys.argv[1]), Path(sys.argv[2])
    dst.mkdir(parents=True, exist_ok=True)
    for path in sorted(src.iterdir()):
        if path.suffix.upper() in (".PAS", ".INC", ".DPR"):
            text = path.read_bytes().decode("latin-1")
            (dst / (path.name + ".c")).write_bytes(to_c(text).encode("latin-1"))
    return 0


if __name__ == "__main__":
    sys.exit(main())
