#!/usr/bin/env python3
r"""Reconstruct the Delphi source tree from native evidence and managed bindings.

The reference has 25 packed game-code segments plus VCL/System and data.
Observed form RTTI supplies reviewed unit identifiers and boundaries; other
source groupings remain reconstruction choices. Whole-program builds check
native first-fit packing, procedure order and literal bytes independently.

Usage: python3 tools/gen_tree.py [--check]
"""

from __future__ import annotations

import argparse
import re
import struct
import sys
from pathlib import Path

from pascal_templates.declarations import MEASURED_TYPES as _MEASURED_TYPES
from pascal_templates.declarations import MEASURED_VARS as _MEASURED_VARS
from pascal_templates.routines import RECOVERED_FREE_BODIES as _RECOVERED_FREE_BODIES

REPO = Path(__file__).resolve().parent.parent
ORIGINAL = REPO / "original" / "holiday.exe"
SRC = REPO / "src" / "main"

#: segment index -> (unit name, form classes declared there, evidence note).
#: Segment sizes and the class names are re-read from the binary at run time;
#: only the naming decision is curated here, because the image cannot express
#: it. Keep filenames within the configured toolchain's 8.3 limit.
#: Classes are the RTTI names whose strings sit in that segment; several of
#: them may belong to different units if the linker packed the segment.
def unit_name(segment: int) -> str:
    """Read the shared working unit name for a native code segment."""
    import unit_names

    entry = unit_names.JOBS.get(segment)
    return entry[0].replace(".PAS", "") if entry else f"SEG{segment}"


UNITS: dict[int, tuple[str, tuple[str, ...], str]] = {
    0: (
        "BACKGROU",
        ("THintergrund", "TDummyForm"),
        "background/film/music player, CD-setup messages",
    ),
    1: ("ABRECHNE", (), "abrechne.dat"),
    2: ("DATEN", (), "MoDatyp/Namen/ereignis/holiday.mid, font tables"),
    3: ("TBAUMENU", ("TBaumenue",), "build menu form, Baumenu.dat/.txt, bauwin*.BMP"),
    4: ("TENDE", ("TEndeform", "THauptschirm"), "end form, references the main screen"),
    5: (
        "TAUKTION",
        ("TAuktionsform", "TSabowin"),
        "auction form, aukt*.BMP, sabotage.txt",
    ),
    6: ("TCREDIT", ("TCreditform",), "credits form, credits.bmp, fontdat*.dat"),
    7: (
        "TKOMPASS",
        ("TKompassform", "TLadenForm", "TInfobox2"),
        "compass + shop + infobox forms",
    ),
    8: (
        "TDATEIME",
        ("TDateimenue", "THelpform", "TPauseform", "TWasNunForm", "Thighscoreform"),
        "file menu, help, pause, highscore",
    ),
    9: ("TFERNSEH", ("TFernseher",), "TV form, Haus*.dat, Auswahl.txt"),
    10: ("DARSTELL", (), "darstell.dat, links TPrinter (Printers unit)"),
    11: ("TSTART", ("TStartform",), "start screen, start*.bmp, scr*.bmp"),
    12: ("TOPTIONE", ("TOptionenform",), "options form, optionen.bmp, opt*.bmp"),
    13: ("TSCHLUSS", ("TSchlussform",), "closing form, AB*.avi endings"),
    14: ("TGELDMEN", ("TGeldmenuform",), 'money menu form, Geldmenu.dat, GELDMENU*.BMP'),
    15: ("WORLDOBJ", (), "world-object placement, actor balances and region membership"),
    16: ("TUMENU", ("Tumenuform",), "upper menu form, menu*.bmp"),
    # Animation and object unit names follow their table consumers.
    17: (unit_name(17), (), "animdat1-4.dat, neintrag.dat: animation tables"),
    18: (unit_name(18), (), "event actors and construction previews"),
    19: (unit_name(19), (), "object motion, dispatch and event callbacks"),
    20: ("SOUND", (), "wav bank (butt*.wav, brandung.wav and more)"),
    21: ("BAUEN", (), "WLB*/WLT* road- and building-placement logic, Compbau.dat"),
    22: ("MAP", (), "Maperste.dat: map data"),
    23: ("TUEBERSI", ("TUebersichtsmap2",), 'overview map form, UEMAP2.dat, ue*.BMP'),
    24: ("UIBASE", (), "shared bitmap controls and input dispatch"),
}

#: VCL/System segments of the original, by segment index: the unit a program
#: unit's relocation records point at.  A segment can hold more than one unit
#: (segment 26 carries StdCtrls/FileCtrl strings next to Buttons, 27 ExtCtrls
#: with Menus), so a reference names the segment's dominant unit.
LIB_UNITS = {
    25: "MPlayer",
    26: "Buttons",
    27: "ExtCtrls",
    28: "Graphics",
    29: "Controls",
    30: "Forms",
    31: "Classes",
    32: "SysUtils",
    # Every unit implicitly uses System (segment 33). Listing it raises Error 4:
    # Duplicate identifier (System). Omit it from this table.
}

#: The original's resource name table order (`docs/segment-map.md`): the form
#: classes as the linker recorded them, i.e. the order their units were linked.
FORM_ORDER = (
    "THintergrund",
    "TBaumenue",
    "THauptschirm",
    "TAuktionsform",
    "TSabowin",
    "TInfobox2",
    "TDateimenue",
    "TEndeform",
    "TKompassform",
    "TDummyForm",
    "TFernseher",
    "TStartform",
    "TLadenForm",
    "TOptionenform",
    "Thighscoreform",
    "TSchlussform",
    "TGeldmenuform",
    "Tumenuform",
    "TWasNunForm",
    "TCreditform",
    "TPauseform",
    "TUebersichtsmap2",
    "THelpform",
)


NATIVE_FORM_UNIT_NAMES = {'THintergrund': 'Backgrou', 'TDummyForm': 'Dummy', 'TFernseher': 'Monitor', 'TCreditform': 'Credit',
                          'TDateimenue': 'Datmenu', 'Thighscoreform': 'highscor', 'TWasNunForm': 'Wasnun',
                          'TPauseform': 'Pause', 'THelpform': 'Help', 'TStartform': 'Start', 'Tumenuform': 'ubermenu', 'TBaumenue': 'Baumenu',
                          'TSchlussform': 'Schluss', 'TOptionenform': 'Optionen', 'TGeldmenuform': 'Geldmenu',
                          'TInfobox2': 'Infoboxu', 'TKompassform': 'Kompass', 'TLadenForm': 'Laden',
                          'THauptschirm': 'Schirm', 'TEndeform': 'Ende',
                          'TAuktionsform': 'Auktion', 'TSabowin': 'Sabotage',
                          'TUebersichtsmap2': 'Uemap2'}


def unit_name_for(cls: str) -> str:
    """Use observed unit identifiers where reviewed; derive other working names."""
    if cls in NATIVE_FORM_UNIT_NAMES:
        return NATIVE_FORM_UNIT_NAMES[cls].upper()
    name = cls.upper()[:8]
    if name == cls.upper():
        name = cls.upper().lstrip("T")[:8]
    return name


def segment_of_class(cls: str) -> int:
    """The segment whose evidence lists *cls*."""
    for index, (_name, classes, _evidence) in UNITS.items():
        if cls in classes:
            return index
    raise SystemExit(f"no segment evidence for {cls}")


def form_units() -> dict[int, list[tuple[str, str]]]:
    """segment index -> [(unit name, form class)], in link order."""
    out: dict[int, list[tuple[str, str]]] = {}
    for cls in FORM_ORDER:
        out.setdefault(segment_of_class(cls), []).append((unit_name_for(cls), cls))
    return out


DPR_TEMPLATE = """{{ ADDRESS: MAIN 0x00000043 }}
program HOLIDAY;
{{ Source: original/holiday.exe, main 0:0043. Module guard, title, eighteen
  CreateForm calls, background setup and Run. Form streams use the tracked
  asset-free model and local resources. DATAVAL backs initialized game data.
  No retention loaders run. Keep the uses list within Delphi 1's line limit. }}
{uses}
{{$IFDEF ENGLISH}}
{{$R HOLIDAYE.RES}}
{{$ELSE}}
{{$R *.RES}}
{{$ENDIF}}

{formvars}
begin
{{$IFDEF ENGLISH}}
  SavedErrorMode:=SetErrorMode($8001);
{{$ENDIF}}
  ModuleState.Module:=GetModuleHandle(PChar(@DataVal.GameModuleNameChars));
  if(ModuleState.Module=0)or(GetModuleUsage(ModuleState.Module)<=1)then
  begin
    Application.Title := 'Holiday Island';
{formcreates}
    Application.Run;
{{$IFDEF ENGLISH}}
    SetErrorMode(SavedErrorMode);
{{$ENDIF}}
  end;
end.
"""

DPR_STARTUP_FORMS = (
    ('THintergrund', 0x6456, 'MAP.BackgroundFormPtr'),
    ('TAuktionsform', 0x6544, 'MAP.AuctionDecisions.FormPtr'),
    ('TBaumenue', 0x6516, 'MAP.BuildMenuFormPtr'),
    ('TDateimenue', 0x6600, 'PPointerSlot(@MAP.FileMenuState.FormPtr)^'),
    ('TDummyForm', 0x6624, 'MAP.DummyFormPtr'),
    ('TEndeform', 0x6612, 'MAP.EndFormPtr'),
    ('TGeldmenuform', 0x6F04, 'MAP.FinanceMenuFormPtr'),
    ('THelpform', 0x7342, 'MAP.ContextHintFormSlot.FormPointer'),
    ('Thighscoreform', 0x6EE0, 'MAP.HighscoreFormPtr'),
    ('TInfobox2', 0x65FC, 'MAP.InfoBoxFormPtr'),
    ('TKompassform', 0x6620, 'MAP.CompassFormPtr'),
    ('TLadenForm', 0x6ED0, 'MAP.LoadGameFormPtr'),
    ('TFernseher', 0x6628, 'MAP.MonitorFormPtr'),
    ('TSabowin', 0x65C0, 'PPointerSlot(@MAP.SabotageWindowStorage)^'),
    ('THauptschirm', 0x6532, 'MAP.MainScreenFormPtr'),
    ('TSchlussform', 0x6EEE, 'MAP.EndingFormPtr'),
    ('Tumenuform', 0x6FB4, 'PPointerSlot(@MAP.MenuWindowOffset)^'),
    ('TUebersichtsmap2', 0x723A, 'MAP.OverviewMapFormPtr'),
)

def program_source(units=None) -> str:
    """Render the native startup order into the owned program file."""
    units = generated_units() if units is None else units
    names = ["Forms", "WinProcs", "STATEIO", *[name for _, name, _, _ in units], "DATAVAL"]
    creates = []
    for index, (cls, _address, reference) in enumerate(DPR_STARTUP_FORMS):
        creates.append(f"    Application.CreateForm({cls}, {reference});")
        if index == 0:
            creates.append("    STATEIO.LoadAndValidateInstallationPaths;")
    aliases = ("type\n  PPointerSlot=^Pointer;\n"
               "  TModuleState=packed record\n"
               "    Module:Word;\n  end;\n"
               '{ The module word and accounting prefix retain their target-specific storage views. }\n'
               '{$IFDEF ENGLISH}\nvar ModuleState:TModuleState absolute MAP.ModuleHandleWord;\n    SavedErrorMode:Word absolute MAP.ProgramAndAccountingStorage;\n{$ELSE}\nvar ModuleState:TModuleState absolute MAP.ProgramAndAccountingStorage;\n{$ENDIF}\n')
    return DPR_TEMPLATE.format(count=len(units), last=max(UNITS),
                               uses=wrap_uses(names), formvars=aliases,
                               formcreates="\n".join(creates))





def is_83_safe(name: str) -> bool:
    """True when *name* fits DOS 8.3: DCC inside DOSBox cannot open longer."""
    base, dot, ext = name.partition(".")
    if dot and "." in ext:  # more than one dot
        return False
    if not base or len(base) > 8 or len(ext) > 3:
        return False
    return all(33 <= ord(c) < 127 and c not in '*?<>|"\\/' for c in name)


def ne_segments_offsets(data: bytes) -> list[tuple[int, int]]:
    """File offsets/lengths for Holiday's segment-order generator."""
    from rebrew.formats.ne_loader import parse_segments, read_ne_header

    offset, header = read_ne_header(data)
    return [(segment.file_offset, segment.length) for segment in parse_segments(data, offset, header)]


def ne_segments(path: Path) -> list[tuple[int, int]]:
    """Read the segment inventory used by this project's unit generator."""
    return ne_segments_offsets(path.read_bytes())


def _short_string_at(data: bytes, pos: int) -> str | None:
    length = data[pos]
    if length == 0 or length > 64:
        return None
    text = data[pos + 1 : pos + 1 + length]
    if len(text) != length or not text.decode("latin1").isascii():
        return None
    return text.decode("latin1")


def published_methods(segment: bytes, cls: str) -> list[str]:
    """The published method names of *cls*, from its RTTI table.

    Delphi 1 writes, per published class: WORD, class-name shortstring, WORD
    method count, then (4-byte code pointer, method-name shortstring) per
    method, the table the RTL uses to wire `OnClick = Handler` from a form
    stream.  Only entries that parse as identifier-like names are accepted, and
    the whole table has to parse, so a chance match cannot invent names.
    """
    marker = bytes([len(cls)]) + cls.encode("ascii")
    start = 0
    while True:
        at = segment.find(marker, start)
        if at < 0:
            return []
        start = at + 1
        pos = at + len(marker)
        if pos + 2 > len(segment):
            continue
        count = struct.unpack_from("<H", segment, pos)[0]
        if not 0 < count <= 64:
            continue
        pos += 2
        names: list[str] = []
        ok = True
        for _ in range(count):
            pos += 4  # code pointer, relocated at load
            name = _short_string_at(segment, pos) if pos < len(segment) else None
            if name is None or not name.replace("_", "").isalnum():
                ok = False
                break
            names.append(name)
            pos += 1 + len(name)
        if ok:
            return names


_CLASS_NAME = re.compile(rb"T[A-Za-z][A-Za-z0-9_]{2,23}")


def discover_classes(data: bytes) -> dict[int, list[str]]:
    """Per segment, the class names the image declares.

    A Delphi 1 class name is a `T`-prefixed identifier stored as a shortstring
    in the declaring unit's RTTI, so scanning for that shape reads a class
    inventory straight out of the image, the same inventory `UNITS` carries by
    hand.  Two false-positive sources are removed with evidence rather than by
    guessing:

    * component names (`Timer1`): exactly the names the recovered form streams
      declare, so they are subtracted;
    * handler names that start with `T` (`Textefestlegen`): every published
      method table in the segment is decoded first and those names are
      subtracted too.

    Matching is case-insensitive after the `T` (the game spells
    `Thighscoreform`, `Tumenuform`), which a case-sensitive scan misses.
    """
    from rebrew.formats.dfm import parse_forms

    forms = parse_forms(data)
    components = {kid.name for _o, root, _e in forms for kid in root.walk()}
    form_classes = {root.cls for _o, root, _e in forms}
    out: dict[int, list[str]] = {}
    for index, (start, length) in enumerate(ne_segments_offsets(data)):
        segment = data[start : start + length]
        candidates: set[str] = set()
        pos = 0
        while pos + 5 <= len(segment):
            size = segment[pos]
            if 4 <= size <= 24 and pos + 1 + size <= len(segment):
                name = segment[pos + 1 : pos + 1 + size]
                if _CLASS_NAME.fullmatch(name):
                    candidates.add(name.decode("ascii"))
            pos += 1
        candidates -= components
        found = {
            name
            for name in candidates
            if name in form_classes or published_methods(segment, name)
        }
        if found:
            out[index] = sorted(found)
    return out


#: Delphi 1 event-handler signatures, keyed by the form-stream property that
#: wires them.  These are the real VCL types: `TMouseButton`, `TShiftState`,
#: `Word`, `TNotifyEvent` and `TMouseEvent` all compile under DCC 1.0 (measured
#: with tools/reach_sweep.py: an earlier version of this table claimed they did
#: not and used plain Integers, which changed every published method's type code
#: in the class's RTTI table).
_EVENT_SIGNATURES = {
    "OnMouseDown": "Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer",
    "OnMouseMove": "Sender: TObject; Shift: TShiftState; X, Y: Integer",
    "OnMouseUp": "Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer",
    "OnDblClick": "Sender: TObject",
    "OnKeyDown": "Sender: TObject; var Key: Word; Shift: TShiftState",
    "OnKeyPress": "Sender: TObject; var Key: Char",
    "OnKeyUp": "Sender: TObject; var Key: Word; Shift: TShiftState",
    "OnDragOver": "Sender, Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean",
    "OnDragDrop": "Sender, Source: TObject; X, Y: Integer",
    "OnClose": "Sender: TObject; var Action: TCloseAction",
    "OnCloseQuery": "Sender: TObject; var CanClose: Boolean",
    "OnChange": "Sender: TObject",
    "OnTimer": "Sender: TObject",
    "OnPaint": "Sender: TObject",
    "OnResize": "Sender: TObject",
    "OnEnter": "Sender: TObject",
    "OnExit": "Sender: TObject",
    "OnClick": "Sender: TObject",
}
_DEFAULT_SIGNATURE = "Sender: TObject"


def event_for(handlers: dict[str, str], method: str) -> str | None:
    """The `On...` event a form stream wires *method* to (case-insensitively:
    the stream and the RTTI table spell handler names differently)."""
    for handler, event in handlers.items():
        if handler.lower() == method.lower():
            return event
    return None


def wrap_uses(names: list[str], opening: str = "uses ") -> str:
    """A `uses` clause wrapped to fit Delphi 1's 126-character line limit
    (`Error 11: Line too long`); the continuation lines are plain indent."""
    lines: list[str] = []
    current = opening
    for position, name in enumerate(names):
        token = name + ("," if position < len(names) - 1 else ";")
        if len(current) + len(token) + 1 > 100:
            lines.append(current.rstrip())
            current = "  "
        current += token + " "
    lines.append(current.rstrip())
    return "\n".join(lines)


#: Delphi 1 refuses a source line longer than 126 characters (`Error 11: Line
#: too long`), which is the limit `wrap_uses` already keeps to. Declarations aim
#: six under it so a long method name costs a line break instead of a failed
#: build: `UeberschriftbildMouseDown` reached 127 characters.
DCC_LINE_LIMIT = 126


def wrap_decl(decl: str, indent: str = "", width: int = DCC_LINE_LIMIT - 6) -> str:
    """Split a method declaration at its parameter separators so every line fits.

    A line break inside a parameter list is whitespace to DCC, so the signature
    the compiler reads is the one the unwrapped line would have written; only the
    source bytes move. Continuation lines take two spaces past `indent`, and each
    break falls after a `;`, which is why the pieces rejoin to the original
    declaration with a single space between them.

    A parameter that cannot fit on a line of its own is a limit rather than a
    formatting problem, and is reported with the declaration that produced it.
    """
    if len(indent) + len(decl) <= width:
        return indent + decl
    opening = decl.find("(")
    closing = decl.rfind(")")
    if opening < 0 or closing <= opening:
        raise ValueError(f"cannot wrap {decl!r}: no parameter list to break at")
    breaks: list[int] = []
    search = opening + 1
    while True:
        at = decl.find("; ", search)
        if at < 0 or at >= closing:
            break
        breaks.append(at + 2)          # the next line starts after the space
        search = at + 2
    continuation = indent + "  "
    lines: list[str] = []
    start = 0
    while start < len(decl):
        prefix = indent if not lines else continuation
        chosen: int | None = None
        for nxt in [*breaks, len(decl)]:
            if nxt <= start:
                continue
            end = len(decl) if nxt == len(decl) else nxt - 1
            if len(prefix) + len(decl[start:end]) <= width:
                chosen = end
            else:
                break
        if chosen is None:
            raise ValueError(
                f"cannot wrap {decl!r}: no parameter boundary fits a "
                f"{width}-character line from {decl[start:]!r}")
        lines.append(prefix + decl[start:chosen])
        start = chosen + 1              # the break point leaves one space behind
    return "\n".join(lines)


def _near(note: str) -> bool:
    """True when a free-body note carries the `, near` marker, wherever it sits.

    The marker used to be read with `endswith(", near")`, so an explanation
    appended after it flipped the row to far and emitted a bogus interface line
    (AUKTION.PAS:43). `{$F+}` puts the four-byte far return below the parameters
    and shifts every slot, so a near body is declared and defined under `{$F-}`
    and kept out of the interface. The token must not open a longer word:
    `", nearby"` is not the marker.
    """
    at = note.find(", near")
    while at >= 0:
        after = at + len(", near")
        if after == len(note) or not note[after].isalnum():
            return True
        at = note.find(", near", after)
    return False


_SHUTDOWN_OBJECT_COUNT = 9
_MAIN_FORM_CLOSE_OBJECT_COUNT = 4









_RECOVERED_METHOD_PARAMS: dict[tuple[str, str], str] = {('TSabowin', 'ErneuerFenster'): 'ControlIndex: ShortInt', ('TSabowin', 'Schreibaufunpressedbutton'): 'ControlIndex: ShortInt; Caption: string', ('TSabowin', 'Schreibaufpressedbutton'): 'ControlIndex: ShortInt; Caption: string', ('TSabowin', 'Malbuttonunpressed'): 'ControlIndex: ShortInt', ('TSabowin', 'Malbuttonpressed'): 'ControlIndex: ShortInt'}
_RECOVERED_METHOD_PARAMS.update({
    ('THauptschirm', 'InfoboxOKButtonClick'): 'Sender: TObject',
    ('THauptschirm', 'InfoboxInselbuttonClick'): 'Sender: TObject',
    ('THauptschirm', 'CloseButtonDblClick'): 'Sender: TObject',
})

# Nested procedures retain the native compiler-supplied BP argument.
_NESTED_FREE_DECLARATIONS: dict[tuple[str, str], tuple[str, ...]] = {
    ("THauptschirm", "FormKeyDown"): (
        'procedure RotateMapAndRefreshCompass(Orientation: Byte);',
        'procedure ScrollMapFromKeyboard(DeltaX, DeltaY: Integer);',
        'procedure ToggleModeButtonFromKeyboard(ModeIndex: Byte);',
    ),
}

_RECOVERED_METHOD_LOCALS: dict[tuple[str, str], str] = {
    ('Thighscoreform', 'BildMouseDown'): 'type PCustomBitmapButton = ^TBitmapButton;\n',
    ('Thighscoreform', 'BildMouseUp'): 'type PCustomBitmapButton = ^TBitmapButton;\n',
    ('TDateimenue', 'DateimenuebildMouseMove'): r"""var
  CursorPos: TPoint absolute MAP.WindowDragCursor;
  DragOffset: TPoint absolute MAP.WindowDragOffset;
""",
    ('TAuktionsform', 'knopfimageMouseDown'): r"""var Tables:TAuctionSabotageTablesView absolute DATAVAL.Data1600;
Auction: TAuctionStateView absolute MAP.AuctionStateStorage;
""",
    ('TAuktionsform', 'FormKeyDown'): r"""var Tables:TAuctionSabotageTablesView absolute DATAVAL.Data1600;
Auction: TAuctionStateView absolute MAP.AuctionStateStorage;
""",
    ('TAuktionsform', 'leisteMouseDown'): r"""var Auction: TAuctionStateView absolute MAP.AuctionStateStorage;
DragOrigin:TPoint absolute MAP.WindowDragOffset;
""",
    ('TAuktionsform', 'Timer2Timer'): 'var Auction:TAuctionStateView absolute MAP.AuctionStateStorage;\n',
    ('TAuktionsform', 'Timer1Timer'): 'var Auction:TAuctionStateView absolute MAP.AuctionStateStorage;\n',
    ('TSabowin', 'FormKeyDown'): r"""var Tables:TAuctionSabotageTablesView absolute DATAVAL.Data1600;
WindowState: TSabotageWindowView absolute MAP.SabotageWindowStorage;
SelectionState:TAuctionStateView absolute MAP.AuctionStateStorage;
""",
    ('TSabowin', 'SaboimageMouseUp'): r"""var Tables:TAuctionSabotageTablesView absolute DATAVAL.Data1600;
WindowState: TSabotageWindowView absolute MAP.SabotageWindowStorage;
""",
    ('TSabowin', 'SaboimageMouseDown'): r"""const
  SabotageListRowHeight = 14;
var Tables:TAuctionSabotageTablesView absolute DATAVAL.Data1600;
WindowState: TSabotageWindowView absolute MAP.SabotageWindowStorage;
SelectionState:TAuctionStateView absolute MAP.AuctionStateStorage;
DragOrigin:TPoint absolute MAP.WindowDragOffset;
""",
    ('TSabowin', 'FormShow'): r"""var Tables:TAuctionSabotageTablesView absolute DATAVAL.Data1600;
WindowState: TSabotageWindowView absolute MAP.SabotageWindowStorage;
SourceDC,DestinationDC:Word;
""",
    ('TSabowin', 'Textefestlegen'): r"""const
  SabotageListRowHeight = 14;
var Tables:TAuctionSabotageTablesView absolute DATAVAL.Data1600;
WindowState: TSabotageWindowView absolute MAP.SabotageWindowStorage;
SelectionState:TAuctionStateView absolute MAP.AuctionStateStorage;
Items:PSabotageListEntries absolute MAP.SabotageActionsPtr;
ItemIndex:ShortInt;
DisplayRow:Integer;
SourceDC,DestinationDC:Word;
""",
    ('TSabowin', 'Malbuttonpressed'): r"""var Tables:TAuctionSabotageTablesView absolute DATAVAL.Data1600;
WindowState: TSabotageWindowView absolute MAP.SabotageWindowStorage;
SourceDC,DestinationDC: Word;
""",
    ('TSabowin', 'Malbuttonunpressed'): r"""""",
    ('TSabowin', 'Schreibaufpressedbutton'): 'var Tables:TAuctionSabotageTablesView absolute DATAVAL.Data1600;\n',
    ('TSabowin', 'Schreibaufunpressedbutton'): 'var Tables:TAuctionSabotageTablesView absolute DATAVAL.Data1600;\n',
    ('TSabowin', 'ErneuerFenster'): r"""var Tables:TAuctionSabotageTablesView absolute DATAVAL.Data1600;
WindowState: TSabotageWindowView absolute MAP.SabotageWindowStorage;
SourceDC,DestinationDC: Word;
""",
    ('TAuktionsform', 'knopfimageMouseUp'): r"""var Tables:TAuctionSabotageTablesView absolute DATAVAL.Data1600;
Auction: TAuctionStateView absolute MAP.AuctionStateStorage;
""",
    ('TAuktionsform', 'leisteMouseUp'): r"""var Tables:TAuctionSabotageTablesView absolute DATAVAL.Data1600;
Auction: TAuctionStateView absolute MAP.AuctionStateStorage;
""",
    ('TSabowin', 'SaboimageMouseMove'): r"""var WindowState: TSabotageWindowView absolute MAP.SabotageWindowStorage;
CursorPoint: TPoint absolute MAP.WindowDragCursor;
DragOrigin: TPoint absolute MAP.WindowDragOffset;
""",
    ('TAuktionsform', 'leisteMouseMove'): r"""var Auction: TAuctionStateView absolute MAP.AuctionStateStorage;
CursorPoint: TPoint absolute MAP.WindowDragCursor;
DragOrigin: TPoint absolute MAP.WindowDragOffset;
""",
    ('TAuktionsform', 'Timer3Timer'): r"""var Tables:TAuctionSabotageTablesView absolute DATAVAL.Data1600;
Auction:TAuctionStateView absolute MAP.AuctionStateStorage;
  BidderIndex, Unused: LongInt;
""",
    ('TSabowin', 'FormHide'): 'var SabotageWindowState: TSabotageWindowView absolute MAP.SabotageWindowStorage;\n',
    ("THintergrund", "Timer1Timer"): r"""type
 PPointerSlot=^Pointer;PLongIntValue=^LongInt;PShortString=^string;
 TSessionPath=string[144];PSessionPath=^TSessionPath;
 TSessionStartInit=START.TStartWindowStateView;PSessionStartInit=^TSessionStartInit;
 TPlayerColorOrderCopy=packed record Bytes:array[0..7]of Byte;end;PPlayerColorOrderCopy=^TPlayerColorOrderCopy;
 TSessionOptionWords=DataVal.TOptionWords;
{$IFDEF ENGLISH}
 TSessionStartOptions=packed record
  Pad:array[0..$3B18]of Byte;Name:string[255];
  Gap:array[0..45]of Byte;Options:TSessionOptionWords;
 end;
{$ELSE}
 TSessionStartOptions=packed record
  Pad:array[0..$3474]of Byte;Name:string[255];
  Gap:array[0..45]of Byte;Options:TSessionOptionWords;
 end;
{$ENDIF}
 PSessionStartOptions=^TSessionStartOptions;
var ActorIndex:Integer;
""",
    ("TDummyForm", "FormKeyDown"): "",
    ("THauptschirm", "AnimationsTimerTimer"): r"""type
  PTimerState = ^TMainWindowStateView;
  TTimerRect = packed record Left, Top, Right, Bottom: Integer; end;
  TTimerRects = array[0..255] of TTimerRect;
  PTimerRects = ^TTimerRects;
  TTimerMoney = packed record
    Prefix: array[0..387] of Byte;
    Image: TImage;
    Gap: array[0..1289] of Byte;
    Rects: PTimerRects;
    Busy: Byte;
  end;
  PTimerMoney = ^TTimerMoney;
  TTimerOverview = packed record
    Prefix: array[0..391] of Byte;
    Image: TImage;
    Gap: array[0..129] of Byte;
    Rects: UEMAP2.POverviewLayoutBounds;
    Busy: Byte;
    Mode: ShortInt;
  end;
  PTimerOverview = ^TTimerOverview;
  TTimerHints = packed record
    case Byte of
      0: (Prefix26: array[0..37] of Byte; Overview: array[0..255] of Byte);
      1: (Prefix27: array[0..38] of Byte; Money: array[0..255] of Byte);
      2: (Prefix3C: array[0..59] of Byte; Main: array[0..255] of Byte);
  end;
var
  Reserved: Word;
  FinanceItem, OverviewItem, MainMenuItem: ShortInt;
  Cursor: TPoint;
  Found: Boolean;
  Hints: TTimerHints absolute DataVal.Data1600;
  StatusTicks: Integer absolute DataVal.StatusMessageTicksBytes;
  FrameTick: Integer absolute DataVal.ScheduledEventPhaseBytes;
""",
    ("THauptschirm", "FormKeyDown"): r"""var Reserved: Word;
""",
    ('THauptschirm', 'HauptbildMouseDown'): r"""var Cursor: TPoint;
""",
    ('THauptschirm', 'WOScrollBildMouseDown'): r"""var Src, Dest: Word;
""",
    ('THauptschirm', 'WOScrollbildMouseMove'): r"""var ThumbOffset: Integer; Reserved: Word;
""",
    ('THauptschirm', 'NSScrollbildMouseMove'): r"""var ThumbOffset: LongInt;
""",
    ('THauptschirm', 'NSScrollBildMouseDown'): r"""var Src, Dest: Word;
""",
    ('THauptschirm', 'WOScrollBildMouseUp'): r"""var Src, Dest: Word;
""",
    ('THauptschirm', 'NSScrollBildMouseUp'): r"""var Src, Dest: Word;
""",
    ("THauptschirm", "HauptbildMouseUp"): r"""""",
    ("TEndeform", "FormShow"): r"""type
  TEndMenuBitmap = Graphics.TBitmap;
  PEndMenuBitmap = ^TEndMenuBitmap;
  TBitmapDirectoryPath = string;
  PEndMenuExtent = ^Integer;
  PEndMenuReceiverByte = ^Byte;
var Src, Dest: Word;
""",
    ("TEndeform", "EndeImageMouseUp"): r"""type
  PEndingFormSlot = ^Pointer;
  TSaveDirectory = string;
  PSaveDirectory = ^TSaveDirectory;
  PEndMenuReceiver = ^Byte;
  PEndMenuHeight = ^Integer;
""",
    ("TEndeform", "FormKeyDown"): r"""type
  PEndingFormSlot = ^Pointer;
  TSaveDirectory = string;
  PSaveDirectory = ^TSaveDirectory;
""",
    ("TEndeform", "EndeImageMouseDown"): r"""type
  PCursorPoint = ^TPoint;
  PEndMenuReceiver = ^Byte;
""",
    ("TEndeform", "EndeImageMouseMove"): r"""type
  PCursorPoint = ^TPoint;
""",
    ("THauptschirm", "UeberschriftbildMouseMove"): r"""type
  PDragPoint = ^TPoint;
""",
    ("THauptschirm", "UeberschriftbildMouseDown"): r"""type
  PDragOffsetPoint = ^TPoint;
""",
    ("THauptschirm", "FormShow"): r"""var SavedTagBits: Pointer;
""",
    ("THauptschirm", "HauptbildMouseMove"): r"""""",
    ("THauptschirm", "ButtonImageMouseMove"): "var Reserved: Word; { Preserve the native two-byte frame. }\n",
    ("THauptschirm", "eckimageMouseDown"): r"""""",
    ("THauptschirm", "UeberschriftbildMouseUp"): r"""""",
    ("TEndeform", "FormHide"): r"""type
  PEndMenuBitmapObjectSlot = ^TObject;
""",
    ("TGeldmenuform", "BildimageMouseUp"): r"""type
  TRenovationCycles = packed record
    Pad: array[0..147] of Byte; Previous, Next: array[0..5] of Byte;
    Tail: array[0..351] of Byte;
  end;
const
  RenovationCyclesSizeCheck = 1 div Ord(SizeOf(TRenovationCycles) = 512);
  FinanceTermsSizeCheck = 1 div Ord(SizeOf(MAP.TFinanceTerms) = 24);
var
  Names: TFinanceCaptionBanks absolute MAP.WindowUiStateStorage;
  RenovationCycles: TRenovationCycles absolute DataVal.Data3200;
""",
    ("TGeldmenuform", "FormKeyDown"): '',
    ("TGeldmenuform", "MenuImageMouseDown"): 'var ItemIndex: ShortInt;\n',
    ("TGeldmenuform", "UeberschriftImageMouseDown"): r"""type
  PPoint = ^TPoint;
""",
    ("TGeldmenuform", "UeberschriftImageMouseMove"): r"""type
  PPoint = ^TPoint;
""",
    ("TDateimenue", "FormKeyDown"): "",
    ("TDateimenue", "DateimenuebildMouseDown"): r"""""",
    ("TDateimenue", "DateimenuebildMouseUp"): r"""""",
    ("TDateimenue", "FormShow"): r"""var SourceDC,DestDC:Word;
""",
    ("TFernseher", "FormKeyDown"): r"""type
  TNewsPlaybackView = TSharedNewsPlayback;
var
  Queue: PNewsQueueStorage absolute MAP.NewsQueuePtr;
  Playback: TNewsPlaybackView absolute MAP.NewsPlaybackStateBytes;
{$F-}
procedure StopTV;
var
  TV: TFernseher absolute MAP.MonitorFormPtr;
begin
  if MAP.NewsVideoPlaying = 1 then
  begin
    StopMonitorVideo;
    if MAP.NewsSpeechOpen = 1 then
    begin
      TV.MediaPlayer2.Close;
      ActivateWaveMixer;
      SetWaveOutputVolume(MAP.WaveEffectsVolume);
      MAP.NewsSpeechOpen := 0;
    end;
  end;
end;
{$F+}
""",
    ('TSchlussform', 'Timer1Timer'): '',
    ("Tumenuform", "FormKeyDown"): r"""var
  Menu:Pointer absolute MenuWindowOffset;
  Mode:Integer absolute MenuMode;
  Index:Integer absolute MenuSelectedIndex;
  Limit:Integer absolute MenuLastEntryIndex;
""",
    ("Tumenuform", "BildMouseDown"): r"""var
  Mode:Integer absolute MenuMode;
  Index:Integer absolute MenuSelectedIndex;
{$IFDEF ENGLISH}
  PreviousMode:Integer;
{$ENDIF}
""",
    ("Tumenuform", "BildMouseUp"): '',
    ("Tumenuform", "BildMouseMove"): '',
    ('TBaumenue', 'BaumenuebildMouseUp'): r"""""",
    ('TUebersichtsmap2', 'MapBildMouseDown'): r"""type
  TOverviewPanAnchorView = packed record
    Prefix: array[0..459] of Byte;
    X, Y: Integer;
  end;
  POverviewPanAnchorView = ^TOverviewPanAnchorView;
var
  FramePad: LongInt;
  Cursor: TPoint;
  Geometry: TOverviewOutlineGeometry absolute DataVal.Data3C00;
""",
    ('TUebersichtsmap2', 'MapBildMouseMove'): r"""var
  FramePadA, FramePadB: LongInt;
  Geometry: TOverviewOutlineGeometry absolute DataVal.Data3C00;
""",
    ('TBaumenue', 'FormCreate'): r"""type TBuildMenuGameDirectoryPath = string[144];
{ Native capacity145 includes the existing prefix and following layout padding. }
var Path: TBuildMenuGameDirectoryPath absolute MAP.BitmapPathHead;
""",
    ('TBaumenue', 'BaumenuebildMouseDown'): r"""var Base: TPoint absolute MAP.WindowDragOffset;
""",
    ('TUebersichtsmap2', 'NSScrollBildMouseDown'): 'var Src, Dest: Word;\n',
    ('TUebersichtsmap2', 'UeberschriftbildMouseDown'): 'var Dest, Src: Word;\n',
    ('TUebersichtsmap2', 'MenubildMouseUp'): 'var FramePad: LongInt;\n',
    ('TUebersichtsmap2', 'UmschaltbildMouseUp'): r"""var
  Src, Dest: Word;
""",
    ('TUebersichtsmap2', 'UmschaltbildMouseDown'): r"""var
  Src, Dest: Word;
""",
    ('TUebersichtsmap2', 'FormKeyDown'): '{$F-}\n' + next(
        body for decl, body, _ in _RECOVERED_FREE_BODIES[23]
        if decl.startswith('procedure PanOverviewFromKeyboard(')) + r"""
{$F+}
""",
    ('TUebersichtsmap2', 'NSScrollBildMouseUp'): r"""var
  { Native unused four-byte frame. }
  Pad4: LongInt;
""",
    ('TBaumenue', 'BaumenuebildMouseMove'): r"""var
  CursorPos: TPoint absolute MAP.WindowDragCursor;
  DragOffset: TPoint absolute MAP.WindowDragOffset;
""",
    ('TUebersichtsmap2', 'MenubildMouseMove'): r"""var
  ThumbPixelX, NewScrollValue: Integer;
  { Native unused stack slot. }
  Pad6: Integer;
""",
    ('TUebersichtsmap2', 'UeberschriftbildMouseMove'): r"""type
  TOverviewHeadingDragView = packed record
    Pad00: array[0..435] of Byte;
    Origin, Cursor: TPoint;
  end;
  POverviewHeadingDragView = ^TOverviewHeadingDragView;
""",
    ('TUebersichtsmap2', 'NSScrollbildMouseMove'): r"""var
  ThumbPixelY: Integer;
""",
    ("TGeldmenuform", "MenuImageMouseMove"):
        r"""{ Original two-byte frame; local name and type are unresolved. }
var Reserved: Integer;
""",
    ("TUebersichtsmap2", "MenubildMouseDown"): "var SourceHandle, DestinationHandle: Word;\n",
    ('TKompassform', 'BildMouseDown'): '',
    ('TLadenForm', 'BildMouseDown'): '',
    ('TLadenForm', 'BildMouseUp'): '',
    ('TKompassform', 'BildMouseUp'): '',
    ('TKompassform', 'BildMouseMove'): r"""type
  PCompassMouseDragView = ^TCompassMouseDragView;
  TCompassMouseDragView = packed record
    Pad: array[0..1817] of Byte;
    Dragging: Byte;
    PointerOffset, ScreenCursor: TPoint;
  end;
var
  DragView: PCompassMouseDragView absolute Self;
""",
    ('TInfobox2', 'InfoimageMouseUp'): r"""type
  PInfoBoxState = ^TInfoBoxState;
var
  ButtonIndex: ShortInt;
""",
    ('TInfobox2', 'FormKeyDown'): r"""type
  PInfoBoxState = ^TInfoBoxState;
var
  RawShift: Byte absolute Shift;
""",
    ('TInfobox2', 'InfoimageMouseDown'): r"""type
  PInfoBoxState = ^TInfoBoxState;
var
  ButtonIndex: ShortInt;
""",
}

_RECOVERED_METHOD_BODIES: dict[tuple[str, str], str] = {
    ('Thighscoreform', 'BildMouseDown'): r"""{$IFDEF ENGLISH}
  if (ssLeft in Shift) and
    (PCustomBitmapButton(@PScoreControlView(Self)^.CloseButton)^.HandleMouseDown(X, Y, PMenuImageView(Self)^.Image) or
     PCustomBitmapButton(@PScoreControlView(Self)^.BackButton)^.HandleMouseDown(X, Y, PMenuImageView(Self)^.Image) or
     PCustomBitmapButton(@PScoreControlView(Self)^.ClearButton)^.HandleMouseDown(X, Y, PMenuImageView(Self)^.Image) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category1Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category2Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category3Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category4Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category5Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category6Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category8Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category9Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category10Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category11Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category12Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category13Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category0Toggle)) then
    TImage(PMenuImageView(Self)^.Image).Refresh;
{$ELSE}
  if (ssLeft in Shift) and
    (PCustomBitmapButton(@PScoreControlView(Self)^.CloseButton)^.HandleMouseDown(X, Y, PMenuImageView(Self)^.Image) or
     PCustomBitmapButton(@PScoreControlView(Self)^.BackButton)^.HandleMouseDown(X, Y, PMenuImageView(Self)^.Image) or
     PCustomBitmapButton(@PScoreControlView(Self)^.ClearButton)^.HandleMouseDown(X, Y, PMenuImageView(Self)^.Image) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category1Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category2Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category3Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category4Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category5Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category6Toggle) or
     UIBASE.SelectBitmapToggleAtPoint(X, Y, PMenuImageView(Self)^.Image, PScoreControlView(Self)^.Category0Toggle)) then
    TImage(PMenuImageView(Self)^.Image).Refresh;
{$ENDIF}""",
    ('Thighscoreform', 'BildMouseUp'): r"""  if PCustomBitmapButton(@PScoreControlView(Self)^.CloseButton)^.HandleMouseUp(X, Y, PMenuImageView(Self)^.Image) or
     PCustomBitmapButton(@PScoreControlView(Self)^.BackButton)^.HandleMouseUp(X, Y, PMenuImageView(Self)^.Image) or
     PCustomBitmapButton(@PScoreControlView(Self)^.ClearButton)^.HandleMouseUp(X, Y, PMenuImageView(Self)^.Image) then
    TImage(PMenuImageView(Self)^.Image).Refresh;""",
    ('TDateimenue', 'DateimenuebildMouseMove'): r"""  if MAP.FileMenuState.PressedRegion = 2 then
    if ssLeft in Shift then
    begin
      WinProcs.GetCursorPos(CursorPos);
      Left := Integer(GFX.MinInt32(LongInt(Integer(MAP.DisplayWidth) - Width),
        GFX.MaxInt32(0, LongInt(CursorPos.X - DragOffset.X))));
      Top := Integer(GFX.MinInt32(LongInt(Integer(MAP.DisplayHeight) - Height),
        GFX.MaxInt32(0, LongInt(CursorPos.Y - DragOffset.Y))));
    end;""",
    ('TAuktionsform', 'knopfimageMouseDown'): r"""if TAuktionsform(Auction.Form).Timer1.Enabled then Exit;
if (DATAVAL.GameFeatureFlags[3] <> 0) and not Auction.Active then begin
 if PointInAuctionRegion(X,Y,3) then begin
 Auction.PressedRegion := 3;
Auction.ButtonStripWorkBitmap := Graphics.TBitmap.Create;
Auction.ButtonStripWorkBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktknop.BMP');
Auction.BlitSourceDC := Auction.ButtonStripWorkBitmap.Canvas.Handle;
Auction.TransferBlitDC := TAuktionsform(Auction.Form).knopfimage.Canvas.Handle;
WinProcs.BitBlt(Auction.TransferBlitDC, Tables.AuctionRegions[3].Left, Tables.AuctionRegions[3].Top, 102, 26,
  Auction.BlitSourceDC, 0, 0, SRCCOPY);
Auction.ButtonStripWorkBitmap.Free;
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 201, 6, 100, 0, 1, Auction.Texts^[0]);
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 201, 18, 100, 0, 1, Auction.Texts^[11]);
TAuktionsform(Auction.Form).knopfimage.Refresh;
end;
end else if PointInAuctionRegion(X,Y,3) then begin
if Auction.Amounts[0] div 20 + Auction.Amounts[0] <= Auction.Amounts[1] then begin
 Auction.PressedRegion := 3;
Auction.ButtonStripWorkBitmap := Graphics.TBitmap.Create;
Auction.ButtonStripWorkBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktknop.BMP');
Auction.BlitSourceDC := Auction.ButtonStripWorkBitmap.Canvas.Handle;
Auction.TransferBlitDC := TAuktionsform(Auction.Form).knopfimage.Canvas.Handle;
WinProcs.BitBlt(Auction.TransferBlitDC, Tables.AuctionRegions[3].Left, Tables.AuctionRegions[3].Top, 102, 26,
  Auction.BlitSourceDC, 0, 0, SRCCOPY);
Auction.ButtonStripWorkBitmap.Free;
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 201, 6, 100, 0, 1,
  GFX.FormatScaledInteger(Auction.Amounts[0] div 20) + ' ' +
  PShortString(MAP.SharedTextPointers.CurrencyTextPtr)^);
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 201, 18, 100, 0, 1, Auction.Texts^[2]);
TAuktionsform(Auction.Form).knopfimage.Refresh;
end else GFX.ShowStatusMessage(14);
end;
if PointInAuctionRegion(X,Y,4) then begin
 Auction.PressedRegion := 4;
Auction.ButtonStripWorkBitmap := Graphics.TBitmap.Create;
Auction.ButtonStripWorkBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktknop.BMP');
Auction.BlitSourceDC := Auction.ButtonStripWorkBitmap.Canvas.Handle;
Auction.TransferBlitDC := TAuktionsform(Auction.Form).knopfimage.Canvas.Handle;
WinProcs.BitBlt(Auction.TransferBlitDC, Tables.AuctionRegions[4].Left, Tables.AuctionRegions[4].Top, 102, 26,
  Auction.BlitSourceDC, 0, 0, SRCCOPY);
Auction.ButtonStripWorkBitmap.Free;
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 201, 35, 100, 0, 1, Auction.Texts^[0]);
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 201, 46, 100, 0, 1, Auction.Texts^[1]);
TAuktionsform(Auction.Form).knopfimage.Refresh;
ResolveAuctionWithComputerBid;
end;""",
    ('TAuktionsform', 'FormKeyDown'): r"""if (Shift = []) or (Shift = [ssShift]) then begin
 case Key of
 27,32: begin CloseAuctionWindow; ResolveAuctionWithComputerBid; end;
{$IFNDEF ENGLISH}
 13: if (DATAVAL.GameFeatureFlags[3] <> 0) and not Auction.Active then begin
  Auction.Active := True;
Auction.PanelBitmapDC := Auction.AuctionPanelBitmap.Canvas.Handle;
Auction.TransferBlitDC := TAuktionsform(Auction.Form).knopfimage.Canvas.Handle;
WinProcs.BitBlt(Auction.TransferBlitDC, Tables.AuctionRegions[2].Left, Tables.AuctionRegions[2].Top, 340, 65,
  Auction.PanelBitmapDC, 0, 0,
  SRCCOPY);
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 46, 8, 128, 0, 1, Auction.Texts^[8]);
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 46, 22, 128, 0, 1,
  GFX.FormatScaledInteger(Auction.Amounts[0]) + ' ' +
  PShortString(MAP.SharedTextPointers.CurrencyTextPtr)^);
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 6, 100, 0, 1,
  GFX.FormatScaledInteger(Auction.Amounts[0] div 20) + ' ' +
  PShortString(MAP.SharedTextPointers.CurrencyTextPtr)^);
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 17, 100, 0, 1, Auction.Texts^[2]);
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 35, 100, 0, 1, Auction.Texts^[0]);
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 46, 100, 0, 1, Auction.Texts^[1]);
TAuktionsform(Auction.Form).knopfimage.Refresh;
 end else RaiseAuctionBid(1);
{$ENDIF}
 end;
end else if (Shift = [ssAlt]) and (Key = 115) then begin
 CloseAuctionWindow; ResolveAuctionWithComputerBid;
end;""",
    ('TAuktionsform', 'leisteMouseDown'): r"""if PointInAuctionRegion(X,Y,6) then begin
 Auction.PressedRegion := 6;
 Auction.BlitSourceDC := Graphics.TBitmap(MAP.ShutdownObjects[1]).Canvas.Handle;
 Auction.TransferBlitDC := TAuktionsform(Auction.Form).leiste.Canvas.Handle;
 WinProcs.BitBlt(Auction.TransferBlitDC, 0, 0, 16, 16, Auction.BlitSourceDC, 0, 0, SRCCOPY);
 TAuktionsform(Auction.Form).leiste.Refresh;
 ResolveAuctionWithComputerBid;
end;
if PointInAuctionRegion(X,Y,5) then begin
 Auction.PressedRegion := 5;
 GetCursorPos(DragOrigin);
 DragOrigin.X := DragOrigin.X - TAuktionsform(Auction.Form).Left;
 DragOrigin.Y := DragOrigin.Y - TAuktionsform(Auction.Form).Top;
 TAuktionsform(Auction.Form).ClientHeight := 16;
 Auction.DoubleClickFlag := Byte(ssDouble in Shift);
end;""",
    ('TAuktionsform', 'Timer2Timer'): r""" if MAP.NewsSpeechOpen=0 then begin
  TAuktionsform(Auction.Form).Timer2.Enabled:=False;
  BeginAuction(LongInt(Auction.Selector),Auction.Amounts[0]);
 end;""",
    ('TAuktionsform', 'Timer1Timer'): r""" TAuktionsform(Auction.Form).Timer1.Enabled:=False;
 if Timer1.Tag=0 then CloseAuctionWindow;
 SettleWinningAuctionBid;""",
    ('TSabowin', 'FormKeyDown'): r"""if (Shift = []) or (Shift = [ssShift]) then begin
 case Key of
  27,32: begin TSabowin(WindowState.Form).Hide;
DATEN.DeactivateModeButton(21);
DATEN.ActivateModeButton(22);
MAP.ActiveMapToolMode := 22; end;
  38: if Tables.SabotageKeyboardOrder[SelectionState.SelectedSabotageItem] > 0 then begin
   Dec(SelectionState.SelectedSabotageItem); Textefestlegen; Saboimage.Refresh;
  end;
  40: if Tables.SabotageKeyboardOrder[SelectionState.SelectedSabotageItem] < 8 then begin
   Inc(SelectionState.SelectedSabotageItem); Textefestlegen; Saboimage.Refresh;
  end;
  13: begin
   Malbuttonunpressed(6); Saboimage.Refresh; SOUND.PlaySoundEffect(10);
   MAP.ActiveMapToolMode := 21; MAP.SabotageTargetSelectionFlag := 1; TSabowin(WindowState.Form).Hide;
  end;
 end;
end else if (Shift = [ssAlt]) and (Key = 115) then begin
 Key := 255;
 TSabowin(WindowState.Form).Hide;
DATEN.DeactivateModeButton(21);
DATEN.ActivateModeButton(22);
MAP.ActiveMapToolMode := 22;
end;""",
    ('TSabowin', 'SaboimageMouseUp'): r"""if Button <> mbLeft then Exit;
if WindowState.PressedControlIndex = SabotageCloseRegion then begin
 Malbuttonunpressed(SabotageCloseRegion); Saboimage.Refresh; SOUND.PlaySoundEffect(10);
 if PointInSabotageControl(X,Y,SabotageCloseRegion) then begin TSabowin(WindowState.Form).Hide;
DATEN.DeactivateModeButton(21);
DATEN.ActivateModeButton(22);
MAP.ActiveMapToolMode := 22; end;
end else if WindowState.PressedControlIndex = SabotageCancelRegion then begin
 Malbuttonunpressed(SabotageCancelRegion); Saboimage.Refresh; SOUND.PlaySoundEffect(10);
 if PointInSabotageControl(X,Y,SabotageCancelRegion) then begin TSabowin(WindowState.Form).Hide;
DATEN.DeactivateModeButton(21);
DATEN.ActivateModeButton(22);
MAP.ActiveMapToolMode := 22; end;
end else if WindowState.PressedControlIndex = SabotageApplyRegion then begin
 Malbuttonunpressed(SabotageApplyRegion); Saboimage.Refresh; SOUND.PlaySoundEffect(10);
 MAP.ActiveMapToolMode := 21;
 MAP.SabotageTargetSelectionFlag := 1;
 if PointInSabotageControl(X,Y,SabotageApplyRegion) then TSabowin(WindowState.Form).Hide;
end else if WindowState.PressedControlIndex = SabotageTitleRegion then
  TSabowin(WindowState.Form).ClientHeight := Tables.SabotageControlBounds[0].Bottom;""",
    ('TSabowin', 'SaboimageMouseDown'): r"""WindowState.PressedControlIndex := SabotageNoPressedControl;
if Button <> mbLeft then Exit;
if PointInSabotageControl(X,Y,SabotageCloseRegion) then begin
 WindowState.PressedControlIndex := SabotageCloseRegion; Malbuttonpressed(SabotageCloseRegion);
   Saboimage.Refresh; SOUND.PlaySoundEffect(8);
end else if PointInSabotageControl(X,Y,SabotageCancelRegion) then begin
 WindowState.PressedControlIndex := SabotageCancelRegion; Malbuttonpressed(SabotageCancelRegion);
   Saboimage.Refresh; SOUND.PlaySoundEffect(8);
end else if PointInSabotageControl(X,Y,SabotageApplyRegion) then begin
 WindowState.PressedControlIndex := SabotageApplyRegion; Malbuttonpressed(SabotageApplyRegion);
   Saboimage.Refresh; SOUND.PlaySoundEffect(8);
end else if PointInSabotageControl(X,Y,SabotageTitleRegion) then begin
 WindowState.PressedControlIndex := SabotageTitleRegion;
 GetCursorPos(DragOrigin);
 DragOrigin.X := DragOrigin.X - TSabowin(WindowState.Form).Left;
 DragOrigin.Y := DragOrigin.Y - TSabowin(WindowState.Form).Top;
 TSabowin(WindowState.Form).ClientHeight := 16;
end else if PointInSabotageControl(X,Y,SabotageListRegion) then begin
 WindowState.PressedControlIndex := SabotageListRegion;
 if (Y - Tables.SabotageControlBounds[SabotageListRegion].Top) div SabotageListRowHeight <= 8 then begin
  SelectionState.SelectedSabotageItem := Tables.SabotageRowToItem[(Y -
    Tables.SabotageControlBounds[SabotageListRegion].Top) div SabotageListRowHeight];
  Textefestlegen;
  Saboimage.Refresh;
 end;
 SOUND.PlaySoundEffect(9);
end;""",
    ('TSabowin', 'FormShow'): r"""TSabowin(WindowState.Form).Saboimage.ClientWidth := Tables.SabotageControlBounds[0].Right;
TSabowin(WindowState.Form).Saboimage.ClientHeight := Tables.SabotageControlBounds[0].Bottom;
TSabowin(WindowState.Form).ClientWidth := Tables.SabotageControlBounds[0].Right;
TSabowin(WindowState.Form).ClientHeight := Tables.SabotageControlBounds[0].Bottom;
WindowState.BackgroundBitmap := Graphics.TBitmap.Create;
WindowState.BackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'samenu.bmp');
WindowState.PressedButtonBitmap := Graphics.TBitmap.Create;
WindowState.PressedButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'sabupr.BMP');
SourceDC := WindowState.BackgroundBitmap.Canvas.Handle;
DestinationDC := Saboimage.Canvas.Handle;
WinProcs.BitBlt(DestinationDC, Tables.SabotageControlBounds[0].Left, Tables.SabotageControlBounds[0].Top,
  Tables.SabotageControlBounds[0].Right - Tables.SabotageControlBounds[0].Left,
  Tables.SabotageControlBounds[0].Bottom -
  Tables.SabotageControlBounds[0].Top, SourceDC, 0, 0, SRCCOPY);
Textefestlegen;
Saboimage.Refresh;
SOUND.PlaySoundEffect(13);""",
    ('TSabowin', 'Textefestlegen'): r"""Schreibaufunpressedbutton(4,PShortString(MAP.SharedTextPointers.SabotageCancelPtr)^);
Schreibaufunpressedbutton(6,PShortString(MAP.SharedTextPointers.SabotageApplyPtr)^);
GFX.DrawBitmapText(Saboimage, 1, Tables.SabotageControlBounds[1].Left, Tables.SabotageControlBounds[1].Top,
  Tables.SabotageControlBounds[1].Right -
  Tables.SabotageControlBounds[1].Left, 0, 1, PShortString(MAP.SharedTextPointers.SabotageHeadingPtr)^);
DisplayRow := 0;
for ItemIndex := 0 to 8 do begin
 if ItemIndex = SelectionState.SelectedSabotageItem then
 GFX.DrawBitmapText(Saboimage, 11, Tables.SabotageControlBounds[12].Left, DisplayRow * SabotageListRowHeight +
   Tables.SabotageControlBounds[12].Top, Tables.SabotageControlBounds[12].Right -
  Tables.SabotageControlBounds[12].Left, 0,
  0, Items^[ItemIndex].Name)
 else
 GFX.DrawBitmapText(Saboimage, 9, Tables.SabotageControlBounds[12].Left, DisplayRow * SabotageListRowHeight +
   Tables.SabotageControlBounds[12].Top, Tables.SabotageControlBounds[12].Right -
  Tables.SabotageControlBounds[12].Left, 0,
  0, Items^[ItemIndex].Name);
 Inc(DisplayRow);
end;
ErneuerFenster(13);
GFX.DrawBitmapText(Saboimage, 9, Tables.SabotageControlBounds[13].Left, Tables.SabotageControlBounds[13].Top,
  Tables.SabotageControlBounds[13].Right -
  Tables.SabotageControlBounds[13].Left, 0, 1,
  Items^[SelectionState.SelectedSabotageItem].Name);
ErneuerFenster(14);
GFX.DrawBitmapText(Saboimage, 9, Tables.SabotageControlBounds[14].Left, Tables.SabotageControlBounds[14].Top,
  Tables.SabotageControlBounds[14].Right -
  Tables.SabotageControlBounds[14].Left, 0, 1,
  Items^[SelectionState.SelectedSabotageItem].Description);
GFX.DrawBitmapText(Saboimage, 9, Tables.SabotageControlBounds[14].Left,
  Tables.SabotageControlBounds[14].Bottom - 56, Tables.SabotageControlBounds[14].Right -
  Tables.SabotageControlBounds[14].Left, 0, 1,
  WindowState.DetailLabels^[0]);
GFX.DrawBitmapText(Saboimage, 9, Tables.SabotageControlBounds[14].Left,
  Tables.SabotageControlBounds[14].Bottom - 42, Tables.SabotageControlBounds[14].Right -
  Tables.SabotageControlBounds[14].Left, 0, 1,
  Items^[SelectionState.SelectedSabotageItem].Description2);
GFX.DrawBitmapText(Saboimage, 9, Tables.SabotageControlBounds[14].Left,
  Tables.SabotageControlBounds[14].Bottom - 28, Tables.SabotageControlBounds[14].Right -
  Tables.SabotageControlBounds[14].Left, 0, 1,
  WindowState.DetailLabels^[1]);
GFX.DrawBitmapText(Saboimage, 9, Tables.SabotageControlBounds[14].Left,
  Tables.SabotageControlBounds[14].Bottom - 14, Tables.SabotageControlBounds[14].Right -
  Tables.SabotageControlBounds[14].Left, 0, 1,
  GFX.FormatScaledInteger(Items^[SelectionState.SelectedSabotageItem].Cost) + ' ' +
  PShortString(MAP.SharedTextPointers.CurrencyTextPtr)^);
WindowState.PreviewBitmap := Graphics.TBitmap.Create;
WindowState.PreviewBitmap.LoadFromFile(MAP.BitmapDirectory + Items^[SelectionState.SelectedSabotageItem].ImageName);
SourceDC := WindowState.PreviewBitmap.Canvas.Handle;
DestinationDC := Saboimage.Canvas.Handle;
WinProcs.BitBlt(DestinationDC, Tables.SabotageControlBounds[3].Left, Tables.SabotageControlBounds[3].Top,
  Tables.SabotageControlBounds[3].Right - Tables.SabotageControlBounds[3].Left,
  Tables.SabotageControlBounds[3].Bottom -
  Tables.SabotageControlBounds[3].Top, SourceDC, 0, 0, SRCCOPY);
WindowState.PreviewBitmap.Free;
TSabowin(WindowState.Form).Saboimage.Refresh;""",
    ('TSabowin', 'Malbuttonpressed'): r"""DestinationDC := Saboimage.Canvas.Handle;
case ControlIndex of
 2: SourceDC := Graphics.TBitmap(MAP.ShutdownObjects[1]).Canvas.Handle;
 4,6: SourceDC := WindowState.PressedButtonBitmap.Canvas.Handle;
end;
WinProcs.BitBlt(DestinationDC, Tables.SabotageControlBounds[ControlIndex].Left,
  Tables.SabotageControlBounds[ControlIndex].Top,
  Tables.SabotageControlBounds[ControlIndex].Right - Tables.SabotageControlBounds[ControlIndex].Left,
  Tables.SabotageControlBounds[ControlIndex].Bottom -
  Tables.SabotageControlBounds[ControlIndex].Top, SourceDC, 0, 0, SRCCOPY);
case ControlIndex of
 4: Schreibaufpressedbutton(ControlIndex,PShortString(MAP.SharedTextPointers.SabotageCancelPtr)^);
 6: Schreibaufpressedbutton(ControlIndex,PShortString(MAP.SharedTextPointers.SabotageApplyPtr)^);
end;""",
    ('TSabowin', 'Malbuttonunpressed'): r"""ErneuerFenster(ControlIndex);
case ControlIndex of
 4: Schreibaufunpressedbutton(ControlIndex, PShortString(MAP.SharedTextPointers.SabotageCancelPtr)^);
 6: Schreibaufunpressedbutton(ControlIndex, PShortString(MAP.SharedTextPointers.SabotageApplyPtr)^);
end;""",
    ('TSabowin', 'Schreibaufpressedbutton'): r"""GFX.DrawBitmapText(Saboimage, 9, Tables.SabotageControlBounds[ControlIndex].Left + 3,
  Tables.SabotageControlBounds[ControlIndex].Top + 2, Tables.SabotageControlBounds[ControlIndex].Right -
  Tables.SabotageControlBounds[ControlIndex].Left, 1, 1, Caption);""",
    ('TSabowin', 'Schreibaufunpressedbutton'): r"""GFX.DrawBitmapText(Saboimage, 9, Tables.SabotageControlBounds[ControlIndex].Left + 2,
  Tables.SabotageControlBounds[ControlIndex].Top + 1, Tables.SabotageControlBounds[ControlIndex].Right -
  Tables.SabotageControlBounds[ControlIndex].Left, 1, 1, Caption);""",
    ('TSabowin', 'ErneuerFenster'): r"""SourceDC := WindowState.BackgroundBitmap.Canvas.Handle;
DestinationDC := Saboimage.Canvas.Handle;
WinProcs.BitBlt(DestinationDC, Tables.SabotageControlBounds[ControlIndex].Left,
  Tables.SabotageControlBounds[ControlIndex].Top,
  Tables.SabotageControlBounds[ControlIndex].Right - Tables.SabotageControlBounds[ControlIndex].Left,
  Tables.SabotageControlBounds[ControlIndex].Bottom -
  Tables.SabotageControlBounds[ControlIndex].Top, SourceDC, Tables.SabotageControlBounds[ControlIndex].Left,
    Tables.SabotageControlBounds[ControlIndex].Top, SRCCOPY);""",
    ('TAuktionsform', 'knopfimageMouseUp'): r"""if (DATAVAL.GameFeatureFlags[3] <> 0) and not Auction.Active then begin
 if PointInAuctionRegion(X,Y,3) and (Auction.PressedRegion = 3) then begin
 Auction.Active := True;
Auction.PanelBitmapDC := Auction.AuctionPanelBitmap.Canvas.Handle;
Auction.TransferBlitDC := TAuktionsform(Auction.Form).knopfimage.Canvas.Handle;
WinProcs.BitBlt(Auction.TransferBlitDC, Tables.AuctionRegions[2].Left, Tables.AuctionRegions[2].Top, 340, 65,
  Auction.PanelBitmapDC, 0, 0,
  SRCCOPY);
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 46, 8, 128, 0, 1, Auction.Texts^[8]);
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 46, 22, 128, 0, 1,
  GFX.FormatScaledInteger(Auction.Amounts[0]) + ' ' +
  PShortString(MAP.SharedTextPointers.CurrencyTextPtr)^);
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 6, 100, 0, 1,
  GFX.FormatScaledInteger(Auction.Amounts[0] div 20) + ' ' +
  PShortString(MAP.SharedTextPointers.CurrencyTextPtr)^);
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 17, 100, 0, 1, Auction.Texts^[2]);
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 35, 100, 0, 1, Auction.Texts^[0]);
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 46, 100, 0, 1, Auction.Texts^[1]);
TAuktionsform(Auction.Form).knopfimage.Refresh;
 end;
end else if PointInAuctionRegion(X,Y,3) and (Auction.PressedRegion = 3) then RaiseAuctionBid(1);
if PointInAuctionRegion(X,Y,4) and (Auction.PressedRegion = 4) and (Timer1.Tag = 0) then CloseAuctionWindow;
Auction.PressedRegion := 0;""",
    ('TAuktionsform', 'leisteMouseUp'): r"""if (Auction.PressedRegion = 5) and (Auction.DoubleClickFlag = 0) then TAuktionsform(Auction.Form).ClientHeight := 316;
if PointInAuctionRegion(X,Y,6) and (Auction.PressedRegion = 6) and (Timer1.Tag = 0) then CloseAuctionWindow;
Auction.TitleStripWorkBitmap := Graphics.TBitmap.Create;
Auction.TitleStripWorkBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktleis.BMP');
Auction.TransferBlitDC := Auction.TitleStripWorkBitmap.Canvas.Handle;
Auction.BackgroundCopyDC := TAuktionsform(Auction.Form).leiste.Canvas.Handle;
WinProcs.BitBlt(Auction.BackgroundCopyDC, 0, 0, 340, 16, Auction.TransferBlitDC, 0, 0, SRCCOPY);
Auction.TitleStripWorkBitmap.Free;
GFX.DrawBitmapText(TAuktionsform(Auction.Form).leiste, 10, 0, 0, Tables.AuctionRegions[5].Right -
  Tables.AuctionRegions[5].Left, 0, 1,
  Auction.Texts^[10]);
TAuktionsform(Auction.Form).leiste.Refresh;
Auction.PressedRegion := 0;""",
    ('TSabowin', 'SaboimageMouseMove'): r"""if (WindowState.PressedControlIndex = SabotageTitleRegion) and (ssLeft in Shift) then begin
 GetCursorPos(CursorPoint);
 Self.Left := Integer(GFX.MinInt32(
   LongInt(Integer(MAP.DisplayWidth) - Self.Width),
   GFX.MaxInt32(0, LongInt(CursorPoint.X - DragOrigin.X))));
 Self.Top := Integer(GFX.MinInt32(
   LongInt(Integer(MAP.DisplayHeight) - Self.Height),
   GFX.MaxInt32(0, LongInt(CursorPoint.Y - DragOrigin.Y))));
end;""",
    ('TAuktionsform', 'leisteMouseMove'): r"""if (Auction.PressedRegion = 5) and (ssLeft in Shift) then begin
 GetCursorPos(CursorPoint);
 TAuktionsform(Auction.Form).Left := Integer(GFX.MinInt32(
   LongInt(Integer(MAP.DisplayWidth) - TAuktionsform(Auction.Form).Width),
   GFX.MaxInt32(0, LongInt(CursorPoint.X - DragOrigin.X))));
 TAuktionsform(Auction.Form).Top := Integer(GFX.MinInt32(
   LongInt(Integer(MAP.DisplayHeight) - TAuktionsform(Auction.Form).Height),
   GFX.MaxInt32(0, LongInt(CursorPoint.Y - DragOrigin.Y))));
end;""",
    ('TAuktionsform', 'Timer3Timer'): r"""  if Auction.Active then begin
    Inc(Auction.Ticks);
    if Auction.Phase <> 255 then
      if Auction.Ticks > Auction.Limit + 10 then begin
        if Random(20) = 1 then begin
          Inc(Auction.Phase);
          Auction.TickStamp := GetTickCount;
          case Auction.Phase of
            1: SOUND.PlaySoundEffect(26);
            2: SOUND.PlaySoundEffect(27);
            3: SOUND.PlaySoundEffect(28);
          end;
          Auction.StageSpriteAnimating := True;
          DrawAuctionBidPanel(Auction.Bidder);
          Auction.Limit := 0;
          Auction.Ticks := 0;
          if Auction.Phase = 3 then begin
            Auction.PanelBitmapDC := Auction.AuctionPanelBitmap.Canvas.Handle;
            Auction.TransferBlitDC := TAuktionsform(Auction.Form).knopfimage.Canvas.Handle;
            BitBlt(Auction.TransferBlitDC,
              Tables.AuctionRegions[2].Left,
              Tables.AuctionRegions[2].Top,
              340, 65, Auction.PanelBitmapDC, 0, 0, SRCCOPY);
            GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 46, 10, 128, 1, 1,
              DataVal.TileOwnerDisplayNames[Auction.Bidder]
              + ' ' + Auction.Texts^[9]);
            TAuktionsform(Auction.Form).Timer1.Enabled := True;
          end;
        end;
        if Random(15) = 1 then
          if not Auction.StageSpriteAnimating then Auction.SideSpriteAnimating := True;
      end;
    if not TAuktionsform(Auction.Form).Timer1.Enabled then begin
      BidderIndex := Random(7) + 2;
      if LongInt(Auction.Bidder) <> BidderIndex then
        if Auction.PressedRegion = 0 then
          if Random(30) = 1 then
            if Auction.Amounts[Integer(BidderIndex)] > Auction.Amounts[0] then
              RaiseAuctionBid(Integer(BidderIndex));
    end;
    if TAuktionsform(Auction.Form).AuktionsImage.Visible = True then DrawAuctionAnimationFrame;
  end;""",
    ('TSabowin', 'FormHide'): r"""  SOUND.PlaySoundEffect(14);
  SabotageWindowState.BackgroundBitmap.Free;
  SabotageWindowState.PressedButtonBitmap.Free;""",
    ("THintergrund", "Timer1Timer"): r"""{$IFDEF ENGLISH}
 case Word(Timer1.Tag)of
  100:begin
   GFX.InitializeGameResources;
   MAP.ShutdownObjects[0]:=TBitmap.Create;
   MAP.ShutdownObjects[1]:=TBitmap.Create;
   MAP.ShutdownObjects[2]:=TBitmap.Create;
   MAP.ShutdownObjects[3]:=TBitmap.Create;
   MAP.ShutdownObjects[4]:=TBitmap.Create;
   MAP.ShutdownObjects[5]:=TBitmap.Create;
   MAP.ShutdownObjects[6]:=TBitmap.Create;
   MAP.ShutdownObjects[7]:=TBitmap.Create;
   MAP.ShutdownObjects[8]:=TBitmap.Create;
   TBitmap(MAP.ShutdownObjects[0]).LoadFromFile(MAP.BitmapDirectory+'close.bmp');
   TBitmap(MAP.ShutdownObjects[1]).LoadFromFile(MAP.BitmapDirectory+'closepre.bmp');
   TBitmap(MAP.ShutdownObjects[2]).LoadFromFile(MAP.BitmapDirectory+'datB1.bmp');
   TBitmap(MAP.ShutdownObjects[3]).LoadFromFile(MAP.BitmapDirectory+'datB1pr.bmp');
   TBitmap(MAP.ShutdownObjects[4]).LoadFromFile(MAP.BitmapDirectory+'datListe.bmp');
   TBitmap(MAP.ShutdownObjects[5]).LoadFromFile(MAP.BitmapDirectory+'datDow.bmp');
   TBitmap(MAP.ShutdownObjects[6]).LoadFromFile(MAP.BitmapDirectory+'datDowPr.bmp');
   TBitmap(MAP.ShutdownObjects[7]).LoadFromFile(MAP.BitmapDirectory+'datUp.bmp');
   TBitmap(MAP.ShutdownObjects[8]).LoadFromFile(MAP.BitmapDirectory+'datUpPr.bmp');
   Timer1.Tag:=422;
   Timer1.Interval:=1;
  end;
  110:begin
   SOUND.DeactivateWaveMixer;
   FilmPanel.Height:=320;
   FilmPanel.Width:=432;
   FilmPanel.Top:=(Height-FilmPanel.Height)div 2;
   FilmPanel.Left:=(Width-FilmPanel.Width)div 2;
   if(Height>=580)and(Width>=780)and(Height<=620)and(Width<=820)then
   begin MAP.DisplayWidth:=800;MAP.DisplayHeight:=600;end
   else if(Height>=460)and(Width>=620)and(Height<=500)and(Width<=660)then
   begin MAP.DisplayWidth:=640;MAP.DisplayHeight:=480;end
   else if(Width>=1004)and(Width<=1044)and(Height>=748)and(Height<=788)then
   begin MAP.DisplayWidth:=1024;MAP.DisplayHeight:=768;end
   else if(Width>=1132)and(Width<=1172)and(Height>=850)and(Height<=890)then
   begin MAP.DisplayWidth:=1152;MAP.DisplayHeight:=870;end
   else if(Width>=1260)and(Width<=1300)and(Height>=1004)and(Height<=1044)then
   begin MAP.DisplayWidth:=1280;MAP.DisplayHeight:=1024;end
   else begin MAP.DisplayWidth:=Width;MAP.DisplayHeight:=Height;end;
   backgroundimage.Width:=MAP.DisplayWidth;
   backgroundimage.Height:=MAP.DisplayHeight;
   backgroundimage.Top:=0;
   backgroundimage.Left:=0;
   Timer1.Tag:=300;
   Timer1.Interval:=1;
  end;
  300:begin
   Timer1.Tag:=400;
   Timer1.Interval:=1;
  end;
  400:begin
   Timer1.Tag:=410;
   Timer1.Interval:=200;
   Enabled:=True;
   backgroundimage.Enabled:=True;
   FilmPanel.Enabled:=True;
   FilmPanel.Show;
   FilmPanel.BringToFront;
   FilmMediaPlayer.FileName:=MAP.MovieDirectoryView.Directory+'sunflow.avi';
   if FilmMediaPlayer.Error=0 then FilmMediaPlayer.Open;
   if FilmMediaPlayer.Error=0 then FilmMediaPlayer.Play
   else Timer1.Tag:=420;
  end;
  410:begin
   if FilmMediaPlayer.Position=FilmMediaPlayer.Length then
   begin Timer1.Tag:=420;Timer1.Interval:=1;end;
  end;
  420:begin
   if FilmMediaPlayer.Error=0 then FilmMediaPlayer.Stop;
   FilmMediaPlayer.Close;
   FilmPanel.Hide;
   Enabled:=False;
   backgroundimage.Enabled:=False;
   Timer1.Interval:=10;
   Timer1.Tag:=100;
  end;
  422:begin
   MusikMediaPlayer.FileName:=MAP.MusicDirectoryView.Directory+'holiday.mid';
   MusikMediaPlayer.Open;
   Timer1.Interval:=1;
   Timer1.Tag:=424;
  end;
  424:begin
   if MusikMediaPlayer.Error=0 then MusikMediaPlayer.Play;
   Timer1.Interval:=1000;
   Timer1.Tag:=430;
  end;
  430:begin
   if (MAP.DisplayWidth=800)and(MAP.DisplayHeight=600)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'tit80x60.BMP')
   else if (MAP.DisplayWidth=640)and(MAP.DisplayHeight=480)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'tit64x48.BMP')
   else if (MAP.DisplayWidth=1024)and(MAP.DisplayHeight=768)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'tit10x76.BMP')
   else if (MAP.DisplayWidth=1152)and(MAP.DisplayHeight=870)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'tit11x87.BMP')
   else if (MAP.DisplayWidth=1280)and(MAP.DisplayHeight=1024)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'tit12x10.BMP');
   Timer1.Interval:=1;
   Timer1.Tag:=440;
  end;
  440:begin
   backgroundimage.Show;
   Timer1.Interval:=3000;
   Timer1.Tag:=450;
  end;
  450:begin
   if (MAP.DisplayWidth=800)and(MAP.DisplayHeight=600)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'bck80x60.BMP')
   else if (MAP.DisplayWidth=640)and(MAP.DisplayHeight=480)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'bck64x48.BMP')
   else if (MAP.DisplayWidth=1024)and(MAP.DisplayHeight=768)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'bck10x76.BMP')
   else if (MAP.DisplayWidth=1152)and(MAP.DisplayHeight=870)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'bck11x87.BMP')
   else if (MAP.DisplayWidth=1280)and(MAP.DisplayHeight=1024)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'bck12x10.BMP');
   Timer1.Interval:=1;
   Timer1.Tag:=500;
  end;
  500:begin
   Timer1.Enabled:=False;
   Enabled:=False;
   PPointerSlot(@MAP.StartFormPtr)^:=Pointer(START.TStartform.Create(Application));
   START.InitializeStartWindow(PSessionStartInit(PPointerSlot(@MAP.StartFormPtr)^)^);
   SOUND.ActivateWaveMixer;
   START.ShowStartWindow(START.PStartModeControlsView(PPointerSlot(@MAP.StartFormPtr)^)^);
  end;
  700:begin
   Timer1.Enabled:=False;
   Enabled:=False;
   GFX.GenerateMapWithBusyCursor;
   MONITOR.SaveTerrainMapToFile(PSessionPath(@MAP.PendingGeneratedMapFileName)^);
   START.ShowStartWindow(START.PStartModeControlsView(PPointerSlot(@MAP.StartFormPtr)^)^);
  end;
  1000:begin
   START.ReleaseStartWindowBitmaps(@START.TStartWindowStateView(PPointerSlot(@MAP.StartFormPtr)^^));
   if Byte(ScenarioModeFlag)<>0 then
   begin
    MAP.PlayerSetupSnapshot.PlayerDisplayName:=PSessionStartOptions(PPointerSlot(@MAP.StartFormPtr)^)^.Name;
    PPlayerColorOrderCopy(@MAP.PlayerSetupSnapshot.PlayerColorOrder)^ :=
      PPlayerColorOrderCopy(@DataVal.PlayerColorOrder)^;
    DataVal.StartMenuEconomyLevelSnapshot:=PSessionStartOptions(PPointerSlot(@MAP.StartFormPtr)^)^.Options;
   end;
   TObject(PPointerSlot(@MAP.StartFormPtr)^).Free;
   Timer1.Tag:=1111;
   Timer1.Interval:=1;
  end;
  1111:begin
   Timer1.Tag:=1113;
   Timer1.Interval:=200;
   Enabled:=True;
   SOUND.DeactivateWaveMixer;
   backgroundimage.Enabled:=True;
   FilmPanel.Enabled:=True;
   TForm(MAP.DummyFormPtr).SetFocus;
   FilmMediaPlayer.FileName:=MAP.MovieDirectoryView.Directory+'titel.avi';
   FilmMediaPlayer.Open;
   if FilmMediaPlayer.Error=0 then FilmMediaPlayer.Play
   else Timer1.Tag:=1120;
   Application.ProcessMessages;
   FilmPanel.Show;
   FilmPanel.BringToFront;
  end;
  1113:begin
   if FilmMediaPlayer.Position=FilmMediaPlayer.Length then
   begin Timer1.Tag:=1120;Timer1.Interval:=1;end;
  end;
  1120:begin
   if FilmMediaPlayer.Error=0 then FilmMediaPlayer.Stop;
   FilmMediaPlayer.Close;
   FilmPanel.Hide;
   Enabled:=False;
   backgroundimage.Enabled:=False;
   SOUND.ActivateWaveMixer;
   GFX.ReleaseFontResources;
   GFX.InitializeFontResources;
   Timer1.Interval:=10;
   Timer1.Tag:=1200;
  end;
  1130:begin
   if (MAP.DisplayWidth=800)and(MAP.DisplayHeight=600)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'bck80x60.BMP')
   else if (MAP.DisplayWidth=640)and(MAP.DisplayHeight=480)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'bck64x48.BMP')
   else if (MAP.DisplayWidth=1024)and(MAP.DisplayHeight=768)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'bck10x76.BMP')
   else if (MAP.DisplayWidth=1152)and(MAP.DisplayHeight=870)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'bck11x87.BMP')
   else if (MAP.DisplayWidth=1280)and(MAP.DisplayHeight=1024)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'bck12x10.BMP');
   Timer1.Interval:=10;
   Timer1.Tag:=1140;
  end;
  1140:begin
   backgroundimage.Show;
   Timer1.Interval:=10;
   Timer1.Tag:=1200;
  end;
  1200:begin
   MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]:=Pointer(WASNUN.TWasNunForm.Create(Self));
   WASNUN.ShowProgressWindow(DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
   Enabled:=False;
   Timer1.Tag:=1210;
   Timer1.Interval:=10;
  end;
  1210:begin
   Timer1.Enabled:=False;
   Timer1.Tag:=1220;
   Timer1.Interval:=10;
   GFX.GenerateMapWithBusyCursor;
   Timer1.Enabled:=True;
  end;
  1220:begin
   Timer1.Enabled:=False;
   Timer1.Tag:=1225;
   Timer1.Interval:=200;
   WASNUN.ShowProgressMessage(2,@DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
   GFX.LoadGameResources;
   Timer1.Tag:=1500;
   Timer1.Interval:=2;
   Timer1.Enabled:=True;
  end;
  1225:;
  1500:begin
   SCHIRM.InitializeMainWindowControls(SCHIRM.TMainWindowStateView(MAP.MainScreenFormPtr^));
   Timer1.Enabled:=False;
   if LoadMapFlag<>0 then
   begin
    WASNUN.ShowProgressMessage(0,@DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
    WASNUN.UpdateProgressPercent(100,@DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
    DATEN.RestoreMainMapScrollbarBackgrounds;
    WASNUN.UpdateProgressPercent(100,@DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
    MONITOR.LoadSavedGame(MAP.MapScenarioSoundPaths.MapDirectory+DataVal.SelectedMapFileName);
    DATEN.ApplyAudioAndRefreshWindows;
   end;
   if Byte(ScenarioModeFlag)<>0 then
   begin
    WASNUN.ShowProgressMessage(0,@DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
    WASNUN.UpdateProgressPercent(100,@DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
    DATEN.RestoreMainMapScrollbarBackgrounds;
    case ShortInt(DataVal.ScenarioStateFlags[0])of
     1:MONITOR.LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory+'Geld.his');
     2:MONITOR.LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory+'Urlauber.his');
     3:MONITOR.LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory+'Koenig.his');
     4:MONITOR.LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory+'Luxus.his');
     5:MONITOR.LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory+'Surfer.his');
     6:MONITOR.LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory+'Oeko.his');
     8:MONITOR.LoadSavedGame(PSessionPath(@MAP.UpgradeDirectoryPath)^+'Weltwund.his');
     9:MONITOR.LoadSavedGame(PSessionPath(@MAP.UpgradeDirectoryPath)^+'Camper.his');
     10:MONITOR.LoadSavedGame(PSessionPath(@MAP.UpgradeDirectoryPath)^+'BBonly.his');
     11:MONITOR.LoadSavedGame(PSessionPath(@MAP.UpgradeDirectoryPath)^+'PRWunder.his');
     12:MONITOR.LoadSavedGame(PSessionPath(@MAP.UpgradeDirectoryPath)^+'Hurryup.his');
     13:MONITOR.LoadSavedGame(PSessionPath(@MAP.UpgradeDirectoryPath)^+'Challeng.his');
    end;
    DataVal.TileOwnerDisplayNames[1]:=MAP.PlayerSetupSnapshot.PlayerDisplayName;
    PPlayerColorOrderCopy(@DataVal.PlayerColorOrder)^ :=
      PPlayerColorOrderCopy(@MAP.PlayerSetupSnapshot.PlayerColorOrder)^;
    DataVal.EconomyDifficulty:=DataVal.StartMenuEconomyLevelSnapshot.EconomyDifficulty;
    case DataVal.EconomyDifficulty of
     0:begin
      MAP.FinanceTerms.LoanLimit:=MAP.FinanceTerms.LoanLimit*2;
      MAP.FinanceTerms.InitialFunds:=MAP.FinanceTerms.LoanLimit div 2;
      DataVal.GameFeatureFlags[5]:=0;
      DataVal.PlayerRatingPenaltyFlag:=1;
     end;
     1:begin
      MAP.FinanceTerms.LoanLimit:=MAP.FinanceTerms.LoanLimit;
      MAP.FinanceTerms.InitialFunds:=MAP.FinanceTerms.LoanLimit div 2;
      DataVal.GameFeatureFlags[5]:=1;
      DataVal.PlayerRatingPenaltyFlag:=0;
     end;
     2:begin
      MAP.FinanceTerms.LoanLimit:=MAP.FinanceTerms.LoanLimit div 2;
      MAP.FinanceTerms.InitialFunds:=MAP.FinanceTerms.LoanLimit div 2;
      DataVal.GameFeatureFlags[5]:=1;
      DataVal.PlayerRatingPenaltyFlag:=0;
     end;
    end;
    MAP.FinanceTerms.LoanChargeFactor:=6;
    MAP.ActorLedgerAndWave.Balances[1]:=MAP.FinanceTerms.InitialFunds;
    WORLDOBJ.SetActorLoanBalance(MAP.FinanceTerms.InitialFunds,1);
    case ShortInt(DataVal.ScenarioStateFlags[0])of
     1:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=1;
      DATEN.LoadTimedEventsFromFile(MAP.GameDataDirectory+'ereign1.dat');
      RemoveScenarioBuildingChoices;
     end;
     2:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=3;
      DATEN.LoadTimedEventsFromFile(MAP.GameDataDirectory+'ereign2.dat');
     end;
     3:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=7;
      DATEN.LoadTimedEventsFromFile(MAP.GameDataDirectory+'ereign3.dat');
     end;
     4:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=2;
      DATEN.LoadTimedEventsFromFile(MAP.GameDataDirectory+'ereign4.dat');
      RemoveScenarioBuildingChoices;
     end;
     5:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=3;
      DATEN.LoadTimedEventsFromFile(MAP.GameDataDirectory+'ereign5.dat');
     end;
     6:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=0;
      DATEN.LoadTimedEventsFromFile(MAP.GameDataDirectory+'ereign6.dat');
      RemoveScenarioBuildingChoices;
     end;
     8:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=4;
      DATEN.LoadTimedEventsFromFile(PSessionPath(@MAP.UpgradeDirectoryPath)^+'ereign7.dat');
      RemoveScenarioBuildingChoices;
     end;
     9:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=3;
      DATEN.LoadTimedEventsFromFile(PSessionPath(@MAP.UpgradeDirectoryPath)^+'ereign8.dat');
     end;
     10:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=7;
      DATEN.LoadTimedEventsFromFile(PSessionPath(@MAP.UpgradeDirectoryPath)^+'ereign9.dat');
      BAUEN.SetScenario10BuildingChoiceCount;
     end;
     11:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=4;
      DATEN.LoadTimedEventsFromFile(PSessionPath(@MAP.UpgradeDirectoryPath)^+'ereign10.dat');
      RemoveScenario11BuildingChoices;
     end;
     12:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=0;
      DATEN.LoadTimedEventsFromFile(PSessionPath(@MAP.UpgradeDirectoryPath)^+'ereign11.dat');
      RemoveScenarioBuildingChoices;
      BAUMENU.ResetBuildMode14Value(BAUMENU.PBuildMenuHit(MAP.BuildMenuFormPtr)^);
     end;
     13:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=5;
      DATEN.LoadTimedEventsFromFile(PSessionPath(@MAP.UpgradeDirectoryPath)^+'ereign12.dat');
      RemoveScenarioBuildingChoices;
     end;
    end;
    DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex]:=DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]+1;
    for ActorIndex:=1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do MAP.ActorStatusPtr
      ^.BankruptcyEventIssuedBytes[ActorIndex]:=0;
    for ActorIndex:=DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex]+1 to 8 do MAP.ActorStatusPtr
      ^.BankruptcyEventIssuedBytes[ActorIndex]:=1;
    GELDMENU.ClearFinanceAccountValues(@GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
    DataVal.NewsAudioAndPauseFlags[0]:=1;
    DataVal.MusicOptionsView.Enabled:=1;
    case ShortInt(DataVal.ScenarioStateFlags[0])of
     1,2,3,4,5,6,7,8,11,13:BAUEN.InitializeActorBuildSeeds;
    end;
    DATEN.ApplyAudioAndRefreshWindows;
   end;
   WASNUN.UpdateProgressPercent(100,@DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
   WASNUN.HideProgressWindow(@DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
   TObject(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).Free;
   SCHIRM.ActivateMainWindowAfterStartup(@SCHIRM.TMainWindowStateView(MAP.MainScreenFormPtr^));
  end;
 end;
{$ELSE}
 case Word(Timer1.Tag)of
  100:begin
   GFX.InitializeGameResources;
   MAP.ShutdownObjects[0]:=TBitmap.Create;
   MAP.ShutdownObjects[1]:=TBitmap.Create;
   MAP.ShutdownObjects[2]:=TBitmap.Create;
   MAP.ShutdownObjects[3]:=TBitmap.Create;
   MAP.ShutdownObjects[4]:=TBitmap.Create;
   MAP.ShutdownObjects[5]:=TBitmap.Create;
   MAP.ShutdownObjects[6]:=TBitmap.Create;
   MAP.ShutdownObjects[7]:=TBitmap.Create;
   MAP.ShutdownObjects[8]:=TBitmap.Create;
   TBitmap(MAP.ShutdownObjects[0]).LoadFromFile(MAP.BitmapDirectory+'close.bmp');
   TBitmap(MAP.ShutdownObjects[1]).LoadFromFile(MAP.BitmapDirectory+'closepre.bmp');
   TBitmap(MAP.ShutdownObjects[2]).LoadFromFile(MAP.BitmapDirectory+'datB1.bmp');
   TBitmap(MAP.ShutdownObjects[3]).LoadFromFile(MAP.BitmapDirectory+'datB1pr.bmp');
   TBitmap(MAP.ShutdownObjects[4]).LoadFromFile(MAP.BitmapDirectory+'datListe.bmp');
   TBitmap(MAP.ShutdownObjects[5]).LoadFromFile(MAP.BitmapDirectory+'datDow.bmp');
   TBitmap(MAP.ShutdownObjects[6]).LoadFromFile(MAP.BitmapDirectory+'datDowPr.bmp');
   TBitmap(MAP.ShutdownObjects[7]).LoadFromFile(MAP.BitmapDirectory+'datUp.bmp');
   TBitmap(MAP.ShutdownObjects[8]).LoadFromFile(MAP.BitmapDirectory+'datUpPr.bmp');
   SOUND.DeactivateWaveMixer;
   Timer1.Tag:=110;
   Timer1.Interval:=1;
  end;
  110:begin
   FilmPanel.Height:=320;
   FilmPanel.Width:=432;
   FilmPanel.Top:=(Height-FilmPanel.Height)div 2;
   FilmPanel.Left:=(Width-FilmPanel.Width)div 2;
   if(Height>=580)and(Width>=780)and(Height<=620)and(Width<=820)then
   begin MAP.DisplayWidth:=800;MAP.DisplayHeight:=600;end
   else if(Height>=460)and(Width>=620)and(Height<=500)and(Width<=660)then
   begin MAP.DisplayWidth:=640;MAP.DisplayHeight:=480;end
   else if(Width>=1004)and(Width<=1044)and(Height>=748)and(Height<=788)then
   begin MAP.DisplayWidth:=1024;MAP.DisplayHeight:=768;end
   else if(Width>=1132)and(Width<=1172)and(Height>=850)and(Height<=890)then
   begin MAP.DisplayWidth:=1152;MAP.DisplayHeight:=870;end
   else if(Width>=1260)and(Width<=1300)and(Height>=1004)and(Height<=1044)then
   begin MAP.DisplayWidth:=1280;MAP.DisplayHeight:=1024;end
   else begin MAP.DisplayWidth:=Width;MAP.DisplayHeight:=Height;end;
   backgroundimage.Width:=MAP.DisplayWidth;
   backgroundimage.Height:=MAP.DisplayHeight;
   backgroundimage.Top:=0;
   backgroundimage.Left:=0;
   Timer1.Tag:=300;
   Timer1.Interval:=1;
  end;
  300:begin
   Timer1.Tag:=400;
   Timer1.Interval:=1;
  end;
  400:begin
   Timer1.Tag:=410;
   Timer1.Interval:=200;
   Enabled:=True;
   backgroundimage.Enabled:=True;
   FilmPanel.Enabled:=True;
   FilmPanel.Show;
   FilmPanel.BringToFront;
   FilmMediaPlayer.FileName:=MAP.MovieDirectoryView.Directory+'sunflow.avi';
   if FilmMediaPlayer.Error=0 then FilmMediaPlayer.Open;
   if FilmMediaPlayer.Error=0 then FilmMediaPlayer.Play
   else Timer1.Tag:=420;
  end;
  410:begin
   if FilmMediaPlayer.Position=FilmMediaPlayer.Length then
   begin Timer1.Tag:=420;Timer1.Interval:=1;end;
  end;
  420:begin
   if FilmMediaPlayer.Error=0 then FilmMediaPlayer.Stop;
   FilmMediaPlayer.Close;
   FilmPanel.Hide;
   Enabled:=False;
   backgroundimage.Enabled:=False;
   GFX.ReleaseFontResources;
   GFX.InitializeFontResources;
   Timer1.Interval:=10;
   Timer1.Tag:=422;
  end;
  422:begin
   MusikMediaPlayer.FileName:=MAP.MusicDirectoryView.Directory+'holiday.mid';
   MusikMediaPlayer.Open;
   Timer1.Interval:=1;
   Timer1.Tag:=424;
  end;
  424:begin
   if MusikMediaPlayer.Error=0 then MusikMediaPlayer.Play;
   Timer1.Interval:=1000;
   Timer1.Tag:=430;
  end;
  430:begin
   if (MAP.DisplayWidth=800)and(MAP.DisplayHeight=600)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'tit80x60.BMP')
   else if (MAP.DisplayWidth=640)and(MAP.DisplayHeight=480)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'tit64x48.BMP')
   else if (MAP.DisplayWidth=1024)and(MAP.DisplayHeight=768)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'tit10x76.BMP')
   else if (MAP.DisplayWidth=1152)and(MAP.DisplayHeight=870)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'tit11x87.BMP')
   else if (MAP.DisplayWidth=1280)and(MAP.DisplayHeight=1024)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'tit12x10.BMP');
   Timer1.Interval:=1;
   Timer1.Tag:=440;
  end;
  440:begin
   backgroundimage.Show;
   Timer1.Interval:=3000;
   Timer1.Tag:=450;
  end;
  450:begin
   if (MAP.DisplayWidth=800)and(MAP.DisplayHeight=600)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'bck80x60.BMP')
   else if (MAP.DisplayWidth=640)and(MAP.DisplayHeight=480)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'bck64x48.BMP')
   else if (MAP.DisplayWidth=1024)and(MAP.DisplayHeight=768)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'bck10x76.BMP')
   else if (MAP.DisplayWidth=1152)and(MAP.DisplayHeight=870)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'bck11x87.BMP')
   else if (MAP.DisplayWidth=1280)and(MAP.DisplayHeight=1024)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'bck12x10.BMP');
   Timer1.Interval:=1;
   Timer1.Tag:=500;
  end;
  500:begin
   Timer1.Enabled:=False;
   Enabled:=False;
   PPointerSlot(@MAP.StartFormPtr)^:=Pointer(START.TStartform.Create(Application));
   START.InitializeStartWindow(PSessionStartInit(PPointerSlot(@MAP.StartFormPtr)^)^);
   SOUND.ActivateWaveMixer;
   START.ShowStartWindow(START.PStartModeControlsView(PPointerSlot(@MAP.StartFormPtr)^)^);
  end;
  700:begin
   Timer1.Enabled:=False;
   Enabled:=False;
   GFX.GenerateMapWithBusyCursor;
   MONITOR.SaveTerrainMapToFile(PSessionPath(@MAP.PendingGeneratedMapFileName)^);
   START.ShowStartWindow(START.PStartModeControlsView(PPointerSlot(@MAP.StartFormPtr)^)^);
  end;
  1000:begin
   START.ReleaseStartWindowBitmaps(@START.TStartWindowStateView(PPointerSlot(@MAP.StartFormPtr)^^));
   if Byte(ScenarioModeFlag)<>0 then
   begin
    MAP.PlayerSetupSnapshot.PlayerDisplayName:=PSessionStartOptions(PPointerSlot(@MAP.StartFormPtr)^)^.Name;
    PPlayerColorOrderCopy(@MAP.PlayerSetupSnapshot.PlayerColorOrder)^ :=
      PPlayerColorOrderCopy(@DataVal.PlayerColorOrder)^;
    DataVal.StartMenuEconomyLevelSnapshot:=PSessionStartOptions(PPointerSlot(@MAP.StartFormPtr)^)^.Options;
   end;
   TObject(PPointerSlot(@MAP.StartFormPtr)^).Free;
   Timer1.Tag:=1111;
   Timer1.Interval:=1;
  end;
  1111:begin
   Timer1.Tag:=1113;
   Timer1.Interval:=200;
   Enabled:=True;
   SOUND.DeactivateWaveMixer;
   backgroundimage.Enabled:=True;
   FilmPanel.Enabled:=True;
   TForm(MAP.DummyFormPtr).SetFocus;
   FilmMediaPlayer.FileName:=MAP.MovieDirectoryView.Directory+'titel.avi';
   FilmMediaPlayer.Open;
   if FilmMediaPlayer.Error=0 then FilmMediaPlayer.Play
   else Timer1.Tag:=1120;
   Application.ProcessMessages;
   FilmPanel.Show;
   FilmPanel.BringToFront;
  end;
  1113:begin
   if FilmMediaPlayer.Position=FilmMediaPlayer.Length then
   begin Timer1.Tag:=1120;Timer1.Interval:=1;end;
  end;
  1120:begin
   if FilmMediaPlayer.Error=0 then FilmMediaPlayer.Stop;
   FilmMediaPlayer.Close;
   FilmPanel.Hide;
   Enabled:=False;
   backgroundimage.Enabled:=False;
   SOUND.ActivateWaveMixer;
   GFX.ReleaseFontResources;
   GFX.InitializeFontResources;
   Timer1.Interval:=10;
   Timer1.Tag:=1200;
  end;
  1130:begin
   if (MAP.DisplayWidth=800)and(MAP.DisplayHeight=600)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'bck80x60.BMP')
   else if (MAP.DisplayWidth=640)and(MAP.DisplayHeight=480)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'bck64x48.BMP')
   else if (MAP.DisplayWidth=1024)and(MAP.DisplayHeight=768)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'bck10x76.BMP')
   else if (MAP.DisplayWidth=1152)and(MAP.DisplayHeight=870)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'bck11x87.BMP')
   else if (MAP.DisplayWidth=1280)and(MAP.DisplayHeight=1024)then
    backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory+'bck12x10.BMP');
   Timer1.Interval:=10;
   Timer1.Tag:=1140;
  end;
  1140:begin
   backgroundimage.Show;
   Timer1.Interval:=10;
   Timer1.Tag:=1200;
  end;
  1200:begin
   MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]:=Pointer(WASNUN.TWasNunForm.Create(Self));
   WASNUN.ShowProgressWindow(DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
   Enabled:=False;
   Timer1.Tag:=1210;
   Timer1.Interval:=10;
  end;
  1210:begin
   Timer1.Enabled:=False;
   Timer1.Tag:=1220;
   Timer1.Interval:=10;
   GFX.GenerateMapWithBusyCursor;
   Timer1.Enabled:=True;
  end;
  1220:begin
   Timer1.Enabled:=False;
   Timer1.Tag:=1225;
   Timer1.Interval:=200;
   WASNUN.ShowProgressMessage(2,@DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
   GFX.LoadGameResources;
   Timer1.Tag:=1500;
   Timer1.Interval:=2;
   Timer1.Enabled:=True;
  end;
  1225:;
  1500:begin
   SCHIRM.InitializeMainWindowControls(SCHIRM.TMainWindowStateView(MAP.MainScreenFormPtr^));
   Timer1.Enabled:=False;
   if LoadMapFlag<>0 then
   begin
    WASNUN.ShowProgressMessage(0,@DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
    WASNUN.UpdateProgressPercent(100,@DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
    DATEN.RestoreMainMapScrollbarBackgrounds;
    WASNUN.UpdateProgressPercent(100,@DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
    MONITOR.LoadSavedGame(MAP.MapScenarioSoundPaths.MapDirectory+DataVal.SelectedMapFileName);
    DATEN.ApplyAudioAndRefreshWindows;
   end;
   if Byte(ScenarioModeFlag)<>0 then
   begin
    WASNUN.ShowProgressMessage(0,@DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
    WASNUN.UpdateProgressPercent(100,@DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
    DATEN.RestoreMainMapScrollbarBackgrounds;
    case ShortInt(DataVal.ScenarioStateFlags[0])of
     1:MONITOR.LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory+'Geld.his');
     2:MONITOR.LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory+'Urlauber.his');
     3:MONITOR.LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory+'Koenig.his');
     4:MONITOR.LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory+'Luxus.his');
     5:MONITOR.LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory+'Surfer.his');
     6:MONITOR.LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory+'Oeko.his');
    end;
    DataVal.TileOwnerDisplayNames[1]:=MAP.PlayerSetupSnapshot.PlayerDisplayName;
    PPlayerColorOrderCopy(@DataVal.PlayerColorOrder)^ :=
      PPlayerColorOrderCopy(@MAP.PlayerSetupSnapshot.PlayerColorOrder)^;
    DataVal.EconomyDifficulty:=DataVal.StartMenuEconomyLevelSnapshot.EconomyDifficulty;
    case DataVal.EconomyDifficulty of
     0:begin
      MAP.FinanceTerms.LoanLimit:=MAP.FinanceTerms.LoanLimit*2;
      MAP.FinanceTerms.InitialFunds:=MAP.FinanceTerms.LoanLimit div 2;
      DataVal.GameFeatureFlags[5]:=0;
      DataVal.PlayerRatingPenaltyFlag:=1;
     end;
     1:begin
      MAP.FinanceTerms.LoanLimit:=MAP.FinanceTerms.LoanLimit;
      MAP.FinanceTerms.InitialFunds:=MAP.FinanceTerms.LoanLimit div 2;
      DataVal.GameFeatureFlags[5]:=1;
      DataVal.PlayerRatingPenaltyFlag:=0;
     end;
     2:begin
      MAP.FinanceTerms.LoanLimit:=MAP.FinanceTerms.LoanLimit div 2;
      MAP.FinanceTerms.InitialFunds:=MAP.FinanceTerms.LoanLimit div 2;
      DataVal.GameFeatureFlags[5]:=1;
      DataVal.PlayerRatingPenaltyFlag:=0;
     end;
    end;
    MAP.FinanceTerms.LoanChargeFactor:=6;
    MAP.ActorLedgerAndWave.Balances[1]:=MAP.FinanceTerms.InitialFunds;
    WORLDOBJ.SetActorLoanBalance(MAP.FinanceTerms.InitialFunds,1);
    case ShortInt(DataVal.ScenarioStateFlags[0])of
     1:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=1;
      DATEN.LoadTimedEventsFromFile(MAP.GameDataDirectory+'ereign1.dat');
      RemoveScenarioBuildingChoices;
     end;
     2:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=3;
      DATEN.LoadTimedEventsFromFile(MAP.GameDataDirectory+'ereign2.dat');
     end;
     3:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=7;
      DATEN.LoadTimedEventsFromFile(MAP.GameDataDirectory+'ereign3.dat');
     end;
     4:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=2;
      DATEN.LoadTimedEventsFromFile(MAP.GameDataDirectory+'ereign4.dat');
      RemoveScenarioBuildingChoices;
     end;
     5:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=3;
      DATEN.LoadTimedEventsFromFile(MAP.GameDataDirectory+'ereign5.dat');
     end;
     6:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=0;
      DATEN.LoadTimedEventsFromFile(MAP.GameDataDirectory+'ereign6.dat');
      RemoveScenarioBuildingChoices;
     end;
    end;
    DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex]:=DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]+1;
    for ActorIndex:=1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do MAP.ActorStatusPtr
      ^.BankruptcyEventIssuedBytes[ActorIndex]:=0;
    for ActorIndex:=DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex]+1 to 8 do MAP.ActorStatusPtr
      ^.BankruptcyEventIssuedBytes[ActorIndex]:=1;
    GELDMENU.ClearFinanceAccountValues(@GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
    DataVal.NewsAudioAndPauseFlags[0]:=1;
    DataVal.MusicOptionsView.Enabled:=1;
    BAUEN.InitializeActorBuildSeeds;
    DATEN.ApplyAudioAndRefreshWindows;
   end;
   WASNUN.UpdateProgressPercent(100,@DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
   WASNUN.HideProgressWindow(@DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
   TObject(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).Free;
   SCHIRM.ActivateMainWindowAfterStartup(@SCHIRM.TMainWindowStateView(MAP.MainScreenFormPtr^));
  end;
 end;
{$ENDIF}""",
    ("THintergrund", "FormShow"): r"""  if DataVal.DeferBackgroundShowToTimer <> 0 then
  begin
    FilmPanel.Hide;
    backgroundimage.Hide;
    Timer1.Interval := 1;
{$IFDEF ENGLISH}
    Timer1.Tag := 110;
{$ELSE}
    Timer1.Tag := 100;
{$ENDIF}
    Timer1.Enabled := True;
    DataVal.DeferBackgroundShowToTimer := 0;
  end;""",
    ("THintergrund", "AppOnActivate"): '  if DataVal.RestoreGameWindowsOnActivate <> 0 then\n    DATEN.RestoreAndFocusGameWindows;',
    ("THintergrund", "FilmPanelClick"): r"""  if Timer1.Tag = 1113 then
  begin
    Timer1.Interval := 1;
    Timer1.Tag := 1120;
  end;
  if Timer1.Tag = 410 then
  begin
    Timer1.Interval := 1;
    Timer1.Tag := 420;
  end;""",
    ("THintergrund", "FormKeyDown"): r"""  Timer1.Interval := 1;
  if Timer1.Tag = 1113 then Timer1.Tag := 1120;
  if Timer1.Tag = 410 then
  begin
    Timer1.Interval := 1;
    Timer1.Tag := 420;
  end;""",
    ("TDummyForm", "FormKeyDown"): r"""  if TControl(MAP.EndingFormPtr).Visible then
    SCHLUSS.TSchlussform(MAP.EndingFormPtr).FormKeyDown(Sender, Key, Shift)
  else
    BACKGROU.THintergrund(MAP.BackgroundFormPtr).FormKeyDown(Sender, Key, Shift);""",
    ("THauptschirm", "AnimationsTimerTimer"): r"""  DATEN.EnableGameWindowsIfUnblocked;
  if StatusTicks > 0 then
  begin
    Dec(StatusTicks);
    if StatusTicks = 0 then GFX.DrawStatusText(' ');
  end;
  if DataVal.GameFeatureFlags[0] <> 0 then
  begin
    Found := False;
    with PTimerMoney(MAP.FinanceMenuFormPtr)^ do
    begin
    if (TWinControl(@Prefix[0]).Focused or TWinControl(MAP.ContextHintFormSlot.FormPointer).Focused)
        and TControl(@Prefix[0]).Enabled and (PTimerMoney(MAP.FinanceMenuFormPtr)^.Busy = 0) then
    begin
      WinProcs.GetCursorPos(Cursor);
      for FinanceItem := 9 to 14 do
        if GELDMENU.HitTestFinanceItem(Cursor.X - (Image.Left + TControl(@Prefix[0]).Left),
            Cursor.Y - (TControl(@Prefix[0]).Top + Image.Top),
            FinanceItem, GELDMENU.PFinanceItemTableView(@Prefix[0])^) <> 0 then
        begin
          HELP.ShowContextHint(Rects^[FinanceItem].Left + Image.Left
              + TControl(@Prefix[0]).Left,
            Rects^[FinanceItem].Bottom + TControl(@Prefix[0]).Top
              + Image.Top,
            Hints.Money[FinanceItem], DATMENU.PImageBitmapFormView(MAP.ContextHintFormSlot.FormPointer)^);
          TWinControl(@Prefix[0]).SetFocus;
          Found := True;
          Break;
        end;
    end;
    end;
    with PTimerOverview(MAP.OverviewMapFormPtr)^ do
    begin
    if (TWinControl(@Prefix[0]).Focused or TWinControl(MAP.ContextHintFormSlot.FormPointer).Focused)
        and TControl(@Prefix[0]).Enabled and (PTimerOverview(MAP.OverviewMapFormPtr)^.Busy = 0) then
    begin
      WinProcs.GetCursorPos(Cursor);
      for OverviewItem := 16 to 20 do
        if UEMAP2.HitTestOverviewControl(Cursor.X - (Image.Left + TControl(@Prefix[0]).Left),
            Cursor.Y - (TControl(@Prefix[0]).Top + Image.Top),
            OverviewItem, UEMAP2.POverviewWindowView(@Prefix[0])^) <> 0 then
        begin
          HELP.ShowContextHint(Integer(Rects^[Mode, OverviewItem].Left)
              + Image.Left + TControl(@Prefix[0]).Left,
            Integer(Rects^[Mode, OverviewItem].Bottom)
              + TControl(@Prefix[0]).Top + Image.Top,
            Hints.Overview[OverviewItem], DATMENU.PImageBitmapFormView(MAP.ContextHintFormSlot.FormPointer)^);
          TWinControl(@Prefix[0]).SetFocus;
          Found := True;
          Break;
        end;
    end;
    end;
    if (Focused or TWinControl(MAP.ContextHintFormSlot.FormPointer).Focused) and Enabled and (PMainWindowStateView(
      Self)^.TitleDoubleClick = 0) then
    begin
      WinProcs.GetCursorPos(Cursor);
      if (Top + 34 <= Cursor.Y) and (Top + 59 >= Cursor.Y)
          and (Cursor.X >= Left) and (Left + Width >= Cursor.X) then
      begin
        MainMenuItem := BAUMENU.GetMainMenuItemUnderCursor;
        if MainMenuItem <> 23 then
        begin
          HELP.ShowContextHint(DataVal.ModeBarGeometry.Bounds[MainMenuItem].Left + Left, Top + 59,
            Hints.Main[MainMenuItem], DATMENU.PImageBitmapFormView(MAP.ContextHintFormSlot.FormPointer)^);
          SetFocus;
          Found := True;
        end;
      end;
    end;
    if not Found then
      HELP.CollapseControlHeight(TControl(@PTimerState(MAP.ContextHintFormSlot.FormPointer)^));
  end;
  if DataVal.NewsAudioAndPauseFlags[1] = 0 then
  begin
    Inc(PTimerState(Self)^.AccountingTicks);
    Inc(PTimerState(Self)^.CalendarTicks);
    case PTimerState(Self)^.CalendarTicks of
      1: DATEN.AdvanceTimedEvents;
      2: SOUND.AdvanceSabotageAndBuildingEvents;
      3, 5: DATEN.UpdateRandomType12Tiles;
      4: ABRECHNE.UpdateClassZeroNodeKind36Tiles;
    end;
    if LongInt(PTimerState(Self)^.CalendarTicks) >= DataVal.GameSpeedPeriod * 6 then
    begin
      PTimerState(Self)^.CalendarTicks := 0;
      GFX.AdvanceCalendarDay(GFX.PCalendarFieldsView(MAP.GameCalendar)^);
      GFX.DrawRightInfoText(GFX.FormatCalendarDate(GFX.PCalendarTextView(MAP.GameCalendar)^));
      BAUMENU.UpdateMidiPlayback;
    end;
    if LongInt(PTimerState(Self)^.AccountingTicks) >= DataVal.GameSpeedPeriod * 1 then
    begin
      PTimerState(Self)^.AccountingTicks := 0;
      ABRECHNE.DispatchAccountingTick;
    end;
  end;
  Inc(FrameTick);
  FrameTick := FrameTick mod 30;
  WORLDOBJ.TriggerPhaseScheduledNodeEvents(FrameTick);
  case Word(THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag) of
    0: ;
    1: StepVerticalMapScrollbar(-1, PTimerState(Self)^);
    2: StepVerticalMapScrollbar(-16, PTimerState(Self)^);
    3: StepVerticalMapScrollbar(16, PTimerState(Self)^);
    4: StepVerticalMapScrollbar(1, PTimerState(Self)^);
    5: StepHorizontalMapScrollbar(-1, PTimerState(Self)^);
    6: StepHorizontalMapScrollbar(-18, PTimerState(Self)^);
    7: StepHorizontalMapScrollbar(18, PTimerState(Self)^);
    8: StepHorizontalMapScrollbar(1, PTimerState(Self)^);
  end;
  if DataVal.TerrainEventFlags.RandomTileDamageActive = 1 then
  begin
    TControl(MAP.MainScreenFormPtr).Left := LongInt(TControl(MAP.MainScreenFormPtr).Left) +
      LongInt(Word(Random(7))) - 3;
    TControl(MAP.MainScreenFormPtr).Top := LongInt(TControl(MAP.MainScreenFormPtr).Top) + LongInt(Word(Random(7))) - 3;
    if PTimerState(Self)^.AccountingTicks = 1 then SOUND.ApplyRandomTileDamageBatch;
  end;
  if Byte(TControl(MAP.MonitorFormPtr).Visible) = 1 then MONITOR.UpdateNewsMonitorPlayback;
  if DataVal.ActorProcessingOptions.ActorUpdatesEnabled <> 0 then
  begin
    EREIGN.AdvanceEventActors;
    if DataVal.ActorFrameEnabled = 1 then
    begin
      EREIGN.SpawnWorldAndViewportActors;
      ANIM.CollectAndSortVisibleActors;
      if ((Integer(MAP.ActiveMapToolMode) <= 21) and (Integer(MAP.ActiveMapToolMode) >= 8))
          or (MAP.ActiveMapToolMode = 6) or (MAP.ActiveMapToolMode = 7) then EREIGN.UpdateMapToolPreview;
      ANIM.RenderSortedVisibleActors;
      if ((Integer(MAP.ActiveMapToolMode) <= 21) and (Integer(MAP.ActiveMapToolMode) >= 8))
          or (MAP.ActiveMapToolMode = 6) or (MAP.ActiveMapToolMode = 7) then EREIGN.RenderConstructionPreview;
      THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Repaint;
      if ((Integer(MAP.ActiveMapToolMode) <= 21) and (Integer(MAP.ActiveMapToolMode) >= 8))
          or (MAP.ActiveMapToolMode = 6) or (MAP.ActiveMapToolMode = 7) then EREIGN.RestoreObjectBackgroundRects;
      EREIGN.RestoreSortedObjectBackgroundRects;
    end;
  end
  else THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Repaint;""",
    ("THauptschirm", "FormKeyDown"): r"""  if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      27, 81: if PEndMenuQuitStateView(MAP.EndFormPtr)^.QuitInProgress = 0 then
        TForm(MAP.EndFormPtr).Show;
      49, 68: ToggleModeButtonFromKeyboard(0);
      50, 19, 80: ToggleModeButtonFromKeyboard(1);
      51, 79: ToggleModeButtonFromKeyboard(2);
      52, 78: ToggleModeButtonFromKeyboard(3);
      53, 71: ToggleModeButtonFromKeyboard(4);
      54, 85, 186: ToggleModeButtonFromKeyboard(5);
      55, 72: ToggleModeButtonFromKeyboard(6);
      56, 83: ToggleModeButtonFromKeyboard(7);
      57, 65: ToggleModeButtonFromKeyboard(8);
      48, 89: ToggleModeButtonFromKeyboard(21);
      219, 73: ToggleModeButtonFromKeyboard(22);
      112: ToggleModeButtonFromKeyboard(9);
      113:
{$IFDEF ENGLISH}
        if DATEN.ScenarioStateFlags[0] <> 10 then
{$ENDIF}
          ToggleModeButtonFromKeyboard(10);
      114: ToggleModeButtonFromKeyboard(11);
      115: ToggleModeButtonFromKeyboard(12);
      116: ToggleModeButtonFromKeyboard(13);
      117: ToggleModeButtonFromKeyboard(14);
      118: ToggleModeButtonFromKeyboard(15);
      119: ToggleModeButtonFromKeyboard(16);
      120: ToggleModeButtonFromKeyboard(17);
      121: ToggleModeButtonFromKeyboard(18);
      122: ToggleModeButtonFromKeyboard(19);
      123: ToggleModeButtonFromKeyboard(20);
      35, 97: ScrollMapFromKeyboard(-2, 2);
      40, 98: ScrollMapFromKeyboard(0, 2);
      34, 99: ScrollMapFromKeyboard(2, 2);
      37, 100: ScrollMapFromKeyboard(-2, 0);
      39, 102: ScrollMapFromKeyboard(2, 0);
      36, 103: ScrollMapFromKeyboard(-2, -2);
      38, 104: ScrollMapFromKeyboard(0, -2);
      33, 105: ScrollMapFromKeyboard(2, -2);
      45, 96: RotateMapAndRefreshCompass(DataVal.FacingRotationTables.NextFacing[DataVal.MapFacing]);
      46, 110: RotateMapAndRefreshCompass(DataVal.FacingRotationTables.PreviousFacing[DataVal.MapFacing]);
    end
  else if Shift = [ssCtrl] then
    case Key of
      35, 97: ScrollMapFromKeyboard(-6, 6);
      40, 98: ScrollMapFromKeyboard(0, 6);
      34, 99: ScrollMapFromKeyboard(6, 6);
      37, 100: ScrollMapFromKeyboard(-6, 0);
      39, 102: ScrollMapFromKeyboard(6, 0);
      36, 103: ScrollMapFromKeyboard(-6, -6);
      38, 104: ScrollMapFromKeyboard(0, -6);
      33, 105: ScrollMapFromKeyboard(6, -6);
    end
  else if Shift = [ssAlt] then
  begin
    if Key = 115 then
    begin
      Key := 255;
      if PEndMenuQuitStateView(MAP.EndFormPtr)^.QuitInProgress = 0 then
        TForm(MAP.EndFormPtr).Show;
    end;
  end
  else if Shift = [ssShift, ssAlt, ssCtrl] then
    case Key of
      71: begin
        WORLDOBJ.AdjustActorBalance(1000000000, 1);
        DataVal.ScenarioStateFlags[1] := 1;
      end;
{$IFNDEF ENGLISH}
      78: AnimationsTimer.Interval := Word(GFX.MaxInt32(10, LongInt(Word(AnimationsTimer.Interval - 10))));
      77: AnimationsTimer.Interval := Word(GFX.MinInt32(200, LongInt(Word(AnimationsTimer.Interval + 10))));
{$ENDIF}
    end;""",
    ('THauptschirm', 'HauptbildMouseDown'): r"""  if Shift = [] then PMainWindowStateView(Self)^.HasPointerShiftState := 0
  else PMainWindowStateView(Self)^.HasPointerShiftState := 1;
  MAP.PointerInput.MouseX := X;
  MAP.PointerInput.MouseY := Y;
  if Shift = [ssLeft] then
  begin
    SABOTAGE.ApplySelectedMapTool;
    case MAP.ActiveMapToolMode of
      16: BeginConstructionLineDrag;
      22: begin
        MAP.WindowUiState.InfoBoxLatched := 0;
        ShowInfoBoxAtCursor(@PMainWindowStateView(Self)^);
      end;
    end;
  end
  else if Shift = [ssLeft, ssDouble] then
  begin
    case MAP.ActiveMapToolMode of
      22: begin
        MAP.WindowUiState.InfoBoxLatched := 1;
        ShowInfoBoxAtCursor(@PMainWindowStateView(Self)^);
      end;
    end;
  end
  else if Shift = [ssRight] then
  begin
    PMainWindowStateView(Self)^.MapPanAnchor.X := TControl(MAP.MainScreenFormPtr).Left + Hauptbild.Left +
      Hauptbild.Width div 2;
    PMainWindowStateView(Self)^.MapPanAnchor.Y := TControl(MAP.MainScreenFormPtr).Top + Hauptbild.Top +
      Hauptbild.Height div 2;
    WinProcs.GetCursorPos(Cursor);
    UEMAP2.EraseOverviewViewportOutline(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
    ScrollMainMapViewport((-PMainWindowStateView(Self)^.MapPanAnchor.X + Cursor.X) div 32,
      (-PMainWindowStateView(Self)^.MapPanAnchor.Y + Cursor.Y) div 18, PMainWindowStateView(Self)^);
    UEMAP2.DrawOverviewViewportOutline(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
    TControl(POverviewRefreshTargetView(MAP.OverviewMapFormPtr)^.RefreshControl).Refresh;
    RefreshMainMapScrollbars(PMainWindowStateView(Self)^);
  end
  else Hauptbild.Cursor := 0;""",
    ('THauptschirm', 'WOScrollBildMouseDown'): r"""  if Shift = [ssLeft] then
  begin
    if X <= 16 then
    begin
      Src := Graphics.TBitmap(MAP.LeftScrollPressedBitmap).Canvas.Handle;
      Dest := WOScrollbild.Canvas.Handle;
      WinProcs.BitBlt(Dest, 0, 0, 16, 16, Src, 0, 0, SRCCOPY);
      PMainWindowStateView(Self)^.LeftArrowPressed := 1;
      WOScrollbild.Refresh;
      StepHorizontalMapScrollbar(-1, PMainWindowStateView(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 5;
    end
    else if WOScrollbild.Width - 16 <= X then
    begin
      Src := Graphics.TBitmap(MAP.RightScrollPressedBitmap).Canvas.Handle;
      Dest := WOScrollbild.Canvas.Handle;
      WinProcs.BitBlt(Dest, WOScrollbild.Width - 16, 0, 16, 16, Src, 0, 0, SRCCOPY);
      PMainWindowStateView(Self)^.RightArrowPressed := 1;
      WOScrollbild.Refresh;
      StepHorizontalMapScrollbar(1, PMainWindowStateView(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 8;
    end
    else if LongInt(X) < HorizontalMapScrollbarThumbX(PMainWindowStateView(Self)^) then
    begin
      StepHorizontalMapScrollbar(-18, PMainWindowStateView(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 6;
    end
    else if LongInt(X) > HorizontalMapScrollbarThumbX(PMainWindowStateView(Self)^) + 15 then
    begin
      StepHorizontalMapScrollbar(18, PMainWindowStateView(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 7;
    end
    else
    begin
      PMainWindowStateView(Self)^.HorizontalThumbGrabOffset := LongInt(X) - HorizontalMapScrollbarThumbX(
        PMainWindowStateView(Self)^);
      PMainWindowStateView(Self)^.HorizontalThumbDragging := 1;
      PMainWindowStateView(Self)^.PreviousThumbOffset := X - PMainWindowStateView(Self)^.HorizontalThumbGrabOffset;
    end;
  end;""",
    ('THauptschirm', 'WOScrollbildMouseMove'): r"""  if (ssLeft in Shift) and (PMainWindowStateView(Self)^.HorizontalThumbDragging <> 0) and
     (X > 16) and (WOScrollbild.Width - 16 > X) then
  begin
    ThumbOffset := X - PMainWindowStateView(Self)^.HorizontalThumbGrabOffset;
    if ThumbOffset < 0 then
      ThumbOffset := 0
    else if ThumbOffset > WOScrollbild.Width - 14 then
      ThumbOffset := WOScrollbild.Width - 14;
    StepHorizontalMapScrollbar(Integer(((LongInt(ThumbOffset) - PMainWindowStateView(Self)^.PreviousThumbOffset) *
      LongInt(PMainWindowStateView(Self)^.HorizontalMaximum - PMainWindowStateView(Self)^.HorizontalMinimum) +
      LongInt((WOScrollbild.Width - 47) div 2)) div LongInt(WOScrollbild.Width - 48)), PMainWindowStateView(Self)^);
    PMainWindowStateView(Self)^.PreviousThumbOffset := ThumbOffset;
  end;""",
    ('THauptschirm', 'NSScrollbildMouseMove'): r"""  if (ssLeft in Shift) and (PMainWindowStateView(Self)^.VerticalThumbDragging <> 0) and
     (Y > 16) and (NSScrollbild.Height - 16 > Y) then
  begin
    ThumbOffset := Y - PMainWindowStateView(Self)^.VerticalThumbGrabOffset;
    if ThumbOffset < 0 then
      ThumbOffset := 0
    else if ThumbOffset > NSScrollbild.Height - 14 then
      ThumbOffset := NSScrollbild.Height - 14;
    StepVerticalMapScrollbar(Integer(((ThumbOffset - PMainWindowStateView(Self)^.PreviousThumbOffset) *
      LongInt(PMainWindowStateView(Self)^.VerticalMaximum - PMainWindowStateView(Self)^.VerticalMinimum) +
      LongInt((NSScrollbild.Height - 47) div 2)) div LongInt(NSScrollbild.Height - 48)), PMainWindowStateView(Self)^);
    PMainWindowStateView(Self)^.PreviousThumbOffset := ThumbOffset;
  end;""",
    ('THauptschirm', 'NSScrollBildMouseDown'): r"""  if Shift = [ssLeft] then
  begin
    if Y <= 16 then
    begin
      Src := Graphics.TBitmap(MAP.SharedBitmapSlots.UpPressedBitmap).Canvas.Handle;
      Dest := NSScrollbild.Canvas.Handle;
      WinProcs.BitBlt(Dest, 0, 0, 16, 16, Src, 0, 0, SRCCOPY);
      PMainWindowStateView(Self)^.UpArrowPressed := 1;
      NSScrollbild.Refresh;
      StepVerticalMapScrollbar(-1, PMainWindowStateView(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 1;
    end
    else if NSScrollbild.Height - 16 <= Y then
    begin
      Src := Graphics.TBitmap(MAP.SharedBitmapSlots.DownPressedBitmap).Canvas.Handle;
      Dest := NSScrollbild.Canvas.Handle;
      WinProcs.BitBlt(Dest, 0, NSScrollbild.Height - 16, 16, 16, Src, 0, 0, SRCCOPY);
      PMainWindowStateView(Self)^.DownArrowPressed := 1;
      NSScrollbild.Refresh;
      StepVerticalMapScrollbar(1, PMainWindowStateView(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 4;
    end
    else if LongInt(Y) < VerticalMapScrollbarThumbY(PMainWindowStateView(Self)^) then
    begin
      StepVerticalMapScrollbar(-16, PMainWindowStateView(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 2;
    end
    else if LongInt(Y) > VerticalMapScrollbarThumbY(PMainWindowStateView(Self)^) + 15 then
    begin
      StepVerticalMapScrollbar(16, PMainWindowStateView(Self)^);
      THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 3;
    end
    else
    begin
      PMainWindowStateView(Self)^.VerticalThumbGrabOffset := LongInt(Y) - VerticalMapScrollbarThumbY(
        PMainWindowStateView(Self)^);
      PMainWindowStateView(Self)^.VerticalThumbDragging := 1;
      PMainWindowStateView(Self)^.PreviousThumbOffset := Y - PMainWindowStateView(Self)^.VerticalThumbGrabOffset;
    end;
  end;""",
    ('THauptschirm', 'WOScrollBildMouseUp'): r"""  if PMainWindowStateView(Self)^.RightArrowPressed <> 0 then
  begin
    Src := Graphics.TBitmap(MAP.SharedBitmapSlots.HorizontalTrackBitmap).Canvas.Handle;
    Dest := WOScrollbild.Canvas.Handle;
    WinProcs.BitBlt(Dest, WOScrollbild.Width - 16, 0, 16, 16,
      Src, WOScrollbild.Width - 16, 0, SRCCOPY);
    PMainWindowStateView(Self)^.RightArrowPressed := 0;
    WOScrollbild.Refresh;
  end;
  if PMainWindowStateView(Self)^.LeftArrowPressed <> 0 then
  begin
    Src := Graphics.TBitmap(MAP.SharedBitmapSlots.HorizontalTrackBitmap).Canvas.Handle;
    Dest := WOScrollbild.Canvas.Handle;
    WinProcs.BitBlt(Dest, 0, 0, 16, 16, Src, 0, 0, SRCCOPY);
    PMainWindowStateView(Self)^.LeftArrowPressed := 0;
    WOScrollbild.Refresh;
  end;
  PMainWindowStateView(Self)^.HorizontalThumbDragging := 0;
  THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 0;""",
    ('THauptschirm', 'NSScrollBildMouseUp'): r"""  if PMainWindowStateView(Self)^.DownArrowPressed <> 0 then
  begin
    Src := Graphics.TBitmap(MAP.SharedBitmapSlots.VerticalTrackBitmap).Canvas.Handle;
    Dest := NSScrollbild.Canvas.Handle;
    WinProcs.BitBlt(Dest, 0, NSScrollbild.Height - 16, 16, 16,
      Src, 0, NSScrollbild.Height - 16, SRCCOPY);
    PMainWindowStateView(Self)^.DownArrowPressed := 0;
    NSScrollbild.Refresh;
  end;
  if PMainWindowStateView(Self)^.UpArrowPressed <> 0 then
  begin
    Src := Graphics.TBitmap(MAP.SharedBitmapSlots.VerticalTrackBitmap).Canvas.Handle;
    Dest := NSScrollbild.Canvas.Handle;
    WinProcs.BitBlt(Dest, 0, 0, 16, 16, Src, 0, 0, SRCCOPY);
    PMainWindowStateView(Self)^.UpArrowPressed := 0;
    NSScrollbild.Refresh;
  end;
  PMainWindowStateView(Self)^.VerticalThumbDragging := 0;
  THauptschirm(MAP.MainScreenFormPtr).AnimationsTimer.Tag := 0;""",
    ("THauptschirm", "HauptbildMouseUp"): r"""  if Shift = [] then
    PMainWindowStateView(Self)^.HasPointerShiftState := 0
  else
    PMainWindowStateView(Self)^.HasPointerShiftState := 1;
  Hauptbild.Cursor := 0;
  case MAP.ActiveMapToolMode of
    16: if Button = mbLeft then PlaceSelectedConstructionLine;
    22: if MAP.WindowUiState.InfoBoxLatched = 0 then HideMainInfoBox(PMainWindowStateView(Self)^);
  end;""",
    ("TEndeform", "FormShow"): r"""  PauseMainAnimationTimer;
  DATEN.SaveAndDisableOtherWindows(3);
  Enabled := True;
  Top := (Integer(MAP.DisplayHeight) - PEndMenuExtent(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 6])^) div 2;
  Left := (Integer(MAP.DisplayWidth) - PEndMenuExtent(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 4])^) div 2;
  Width := PEndMenuExtent(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 4])^ + 1;
  Height := PEndMenuExtent(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 6])^ + 1;
  EndeImage.Top := 0;
  EndeImage.Left := 0;
  EndeImage.Width := PEndMenuExtent(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 4])^ + 1;
  EndeImage.Height := PEndMenuExtent(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 6])^ + 1;
  PEndMenuBitmap(@MAP.EndMenuResources.BackgroundBitmapPtr)^ := Graphics.TBitmap.Create;
  PEndMenuBitmap(@MAP.EndMenuResources.BackgroundBitmapPtr)^.LoadFromFile(MAP.BitmapDirectory + 'Exitform.BMP');
  PEndMenuBitmap(@MAP.EndMenuResources.PressedButtonsBitmapPtr)^ := Graphics.TBitmap.Create;
  PEndMenuBitmap(@MAP.EndMenuResources.PressedButtonsBitmapPtr)^.LoadFromFile(MAP.BitmapDirectory + 'BilButPr.BMP');
  Src := PEndMenuBitmap(@MAP.EndMenuResources.BackgroundBitmapPtr)^.Canvas.Handle;
  Dest := EndeImage.Canvas.Handle;
  WinProcs.BitBlt(Dest, 0, 0, Width, Height, Src, 0, 0, SRCCOPY);
  DrawEndMenuCaptions(@PEndMenuReceiverByte(Self)^);
  EndeImage.Refresh;""",
    ("TEndeform", "EndeImageMouseUp"): r"""  if Button = mbLeft then
  begin
    if MAP.EndMenuResources.PressedControlId = 1 then
    begin
      RestoreReleasedEndMenuButton(1, @PEndMenuReceiver(Self)^);
      EndeImage.Refresh;
      SOUND.PlaySoundEffect(10);
      if PointInEndMenuRegion(X, Y, 1) then
      begin
        Hide;
        ResumeMainAnimationTimer;
      end;
    end
    else if MAP.EndMenuResources.PressedControlId = 5 then
    begin
      RestoreReleasedEndMenuButton(4, @PEndMenuReceiver(Self)^);
      EndeImage.Refresh;
      SOUND.PlaySoundEffect(10);
      if PointInEndMenuRegion(X, Y, 5) then
      begin
        Hide;
        ResumeMainAnimationTimer;
      end;
    end
    else if MAP.EndMenuResources.PressedControlId = 7 then
    begin
      RestoreReleasedEndMenuButton(6, @PEndMenuReceiver(Self)^);
      EndeImage.Refresh;
      SOUND.PlaySoundEffect(10);
      if PointInEndMenuRegion(X, Y, 7) then
      begin
        Hide;
        PEndMenuQuitStateView(Self)^.QuitInProgress := 1;
        Application.ProcessMessages;
        MONITOR.SaveGameToFile(PSaveDirectory(@MAP.MapScenarioSoundPaths.MapDirectory)^ + 'Last.map');
        SCHLUSS.ShowQuitMovie(@Byte(PEndingFormSlot(@MAP.EndingFormPtr)^^));
        PEndMenuQuitStateView(Self)^.QuitInProgress := 0;
      end;
    end
    else if MAP.EndMenuResources.PressedControlId = 2 then
      Height := PEndMenuHeight(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 6])^ + 1;
    MAP.EndMenuResources.PressedControlId := 0;
  end;""",
    ("TEndeform", "FormKeyDown"): r"""  case Key of
  32, 27:
    if PEndMenuQuitStateView(Self)^.QuitInProgress = 0 then
    begin
      Hide;
      ResumeMainAnimationTimer;
    end;
  13:
    begin
      Hide;
      PEndMenuQuitStateView(Self)^.QuitInProgress := 1;
      Application.ProcessMessages;
      MONITOR.SaveGameToFile(PSaveDirectory(@MAP.MapScenarioSoundPaths.MapDirectory)^ + 'Last.map');
      SCHLUSS.ShowQuitMovie(@Byte(PEndingFormSlot(@MAP.EndingFormPtr)^^));
      PEndMenuQuitStateView(Self)^.QuitInProgress := 0;
    end;
  end;""",
    ("TEndeform", "EndeImageMouseDown"): r"""  if Button = mbLeft then
  begin
    if PointInEndMenuRegion(X, Y, 1) then
    begin
      MAP.EndMenuResources.PressedControlId := 1;
      DrawPressedEndMenuButton(1, @PEndMenuReceiver(Self)^);
      EndeImage.Refresh;
      SOUND.PlaySoundEffect(8);
    end
    else if PointInEndMenuRegion(X, Y, 5) then
    begin
      MAP.EndMenuResources.PressedControlId := 5;
      DrawPressedEndMenuButton(4, @PEndMenuReceiver(Self)^);
      EndeImage.Refresh;
      SOUND.PlaySoundEffect(8);
    end
    else if PointInEndMenuRegion(X, Y, 7) then
    begin
      MAP.EndMenuResources.PressedControlId := 7;
      DrawPressedEndMenuButton(6, @PEndMenuReceiver(Self)^);
      EndeImage.Refresh;
      SOUND.PlaySoundEffect(8);
    end
    else if PointInEndMenuRegion(X, Y, 2) then
    begin
      MAP.EndMenuResources.PressedControlId := 2;
      WinProcs.GetCursorPos(PCursorPoint(@MAP.WindowDragOffset)^);
      PCursorPoint(@MAP.WindowDragOffset)^.X := PCursorPoint(@MAP.WindowDragOffset)^.X - Left;
      PCursorPoint(@MAP.WindowDragOffset)^.Y := PCursorPoint(@MAP.WindowDragOffset)^.Y - Top;
      Height := 16;
    end;
  end;""",
    ("TEndeform", "EndeImageMouseMove"): r"""  if (MAP.EndMenuResources.PressedControlId = 2) and (ssLeft in Shift) then
  begin
    WinProcs.GetCursorPos(PCursorPoint(@MAP.WindowDragCursor)^);
    TControl(Self).Left := Integer(GFX.MinInt32(
      LongInt(Integer(MAP.DisplayWidth) - TControl(Self).Width),
      GFX.MaxInt32(0, LongInt(PCursorPoint(@MAP.WindowDragCursor)^.X - PCursorPoint(@MAP.WindowDragOffset)^.X))));
    TControl(Self).Top := Integer(GFX.MinInt32(
      LongInt(Integer(MAP.DisplayHeight) - TControl(Self).Height),
      GFX.MaxInt32(0, LongInt(PCursorPoint(@MAP.WindowDragCursor)^.Y - PCursorPoint(@MAP.WindowDragOffset)^.Y))));
  end;""",
    ("THauptschirm", "UeberschriftbildMouseMove"): r"""  if ssLeft in Shift then
  begin
    WinProcs.GetCursorPos(PDragPoint(@MAP.WindowDragCursor)^);
    TControl(MAP.MainScreenFormPtr).Left := Integer(GFX.MinInt32(
      LongInt(Integer(MAP.DisplayWidth) - TControl(MAP.MainScreenFormPtr).Width),
      GFX.MaxInt32(0, LongInt(PDragPoint(@MAP.WindowDragCursor)^.X - PDragPoint(@MAP.WindowDragOffset)^.X))));
    TControl(MAP.MainScreenFormPtr).Top := Integer(GFX.MinInt32(
      LongInt(Integer(MAP.DisplayHeight) - TControl(MAP.MainScreenFormPtr).Height),
      GFX.MaxInt32(0, LongInt(PDragPoint(@MAP.WindowDragCursor)^.Y - PDragPoint(@MAP.WindowDragOffset)^.Y))));
  end;""",
    ("THauptschirm", "UeberschriftbildMouseDown"): r"""  PMainWindowStateView(Self)^.TitleDoubleClick := Byte(ssDouble in Shift);
  WinProcs.GetCursorPos(PDragOffsetPoint(@MAP.WindowDragOffset)^);
  PDragOffsetPoint(@MAP.WindowDragOffset)^.X := PDragOffsetPoint(@MAP.WindowDragOffset)^.X -
    TControl(MAP.MainScreenFormPtr).Left;
  PDragOffsetPoint(@MAP.WindowDragOffset)^.Y := PDragOffsetPoint(@MAP.WindowDragOffset)^.Y -
    TControl(MAP.MainScreenFormPtr).Top;
  TForm(MAP.MainScreenFormPtr).ClientHeight := 16;""",
    ("THauptschirm", "FormShow"): r"""  SavedTagBits := PStartupTimerTagBitsView(PBackgroundStartupTimerView(MAP.BackgroundFormPtr)^.StartupTimer)^.TagBits;
  PStartupTimerTagBitsView(PBackgroundStartupTimerView(MAP.BackgroundFormPtr)^.StartupTimer)^.TagBits := nil;
  Application.ProcessMessages;
  PStartupTimerTagBitsView(PBackgroundStartupTimerView(MAP.BackgroundFormPtr)^.StartupTimer)^.TagBits := SavedTagBits;
  DARSTELL.RenderFullMapView;""",
    ("THauptschirm", "HauptbildMouseMove"): r"""  if Byte(Shift) = 0 then
    PMainWindowStateView(Self)^.HasPointerShiftState := 0
  else
    PMainWindowStateView(Self)^.HasPointerShiftState := 1;
  MAP.PointerInput.ShiftBits := Byte(Shift);
  if MAP.HoldMouseHistory = 0 then
  begin
    MAP.PointerInput.PreviousMouseX := MAP.PointerInput.MouseX;
    MAP.PointerInput.PreviousMouseY := MAP.PointerInput.MouseY;
  end;
  MAP.PointerInput.MouseX := X;
  MAP.PointerInput.MouseY := Y;
  BAUMENU.ClearMouseHistoryHold;""",
    ("THauptschirm", "ButtonImageMouseMove"): r"""  MAP.PointerInput.ShiftBits := Byte(Shift);
  if MAP.HoldMouseHistory = 0 then
  begin
    MAP.PointerInput.PreviousMouseX := MAP.PointerInput.MouseX;
    MAP.PointerInput.PreviousMouseY := MAP.PointerInput.MouseY;
  end;
  MAP.PointerInput.MouseX := X;
  MAP.PointerInput.MouseY := Y;
  BAUMENU.ClearMouseHistoryHold;""",
    ("THauptschirm", "eckimageMouseDown"): r"""  if ToggleSelectionAtPoint(X, Y, PMainWindowStateView(Self)^.CompassButtonImage, PMainWindowStateView(
    Self)^.CompassToggleStorage) <> 0 then
    TControl(PMainWindowStateView(Self)^.CompassButtonImage).Refresh;""",
    ("THauptschirm", "CloseBildMouseUp"): "  if PMainCloseControlView(Self)^.CloseButton.HandleMouseUp(X, Y, PMainCloseControlView(Self)^.CloseImage) then\n    TControl(PMainCloseControlView(Self)^.CloseImage).Refresh;",
    ("THauptschirm", "CloseBildMouseDown"): "  if PMainCloseControlView(Self)^.CloseButton.HandleMouseDown(X, Y, PMainCloseControlView(Self)^.CloseImage) then\n    TControl(PMainCloseControlView(Self)^.CloseImage).Refresh;",
    ("THauptschirm", "KleinbildMouseUp"): "  if PMainMinimizeControlView(Self)^.MinimizeButton.HandleMouseUp(X, Y, PMainMinimizeControlView(Self)^.MinimizeImage) then\n    TControl(PMainMinimizeControlView(Self)^.MinimizeImage).Refresh;",
    ("THauptschirm", "UeberschriftbildMouseUp"): r"""  if PMainWindowStateView(Self)^.TitleDoubleClick = 0 then
    TForm(MAP.MainScreenFormPtr).ClientHeight := MainControlLayoutRows[0].Height;""",
    ("TEndeform", "FormHide"): r"""  PEndMenuBitmapObjectSlot(@MAP.EndMenuResources.BackgroundBitmapPtr)^.Free;
  PEndMenuBitmapObjectSlot(@MAP.EndMenuResources.PressedButtonsBitmapPtr)^.Free;
  DATEN.RestoreWindowEnabledStates;""",
    ("TGeldmenuform", "BildimageMouseDown"): r"""  if Button = mbLeft then
    if UIBASE.ToggleSelectionAtPoint(Word(X), Word(Y), BildImage,
      FinanceValueToggle) <> 0 then
      BildImage.Refresh
    else
      case FinanceViewMode of
        0:
          if HitTestFinanceItem(Word(X), Word(Y), 23, PFinanceItemTableView(Self)^) <> 0 then
          begin
            FinancePressedButton := 23;
            DrawFinancePressedItem(23, PFinanceItemTableView(Self)^);
            BildImage.Refresh;
            SOUND.PlaySoundEffect(8);
          end
          else if HitTestFinanceItem(Word(X), Word(Y), 24, PFinanceItemTableView(Self)^) <> 0 then
          begin
            FinancePressedButton := 24;
            DrawFinancePressedItem(24, PFinanceItemTableView(Self)^);
            BildImage.Refresh;
            SOUND.PlaySoundEffect(8);
          end
          else if HitTestFinanceItem(Word(X), Word(Y), 18, PFinanceItemTableView(Self)^) <> 0 then
          begin
            FinancePressedButton := 18;
            DrawFinancePressedItem(18, PFinanceItemTableView(Self)^);
            BildImage.Refresh;
            SOUND.PlaySoundEffect(8);
          end
          else if HitTestFinanceItem(Word(X), Word(Y), 19, PFinanceItemTableView(Self)^) <> 0 then
          begin
            FinancePressedButton := 19;
            DrawFinancePressedItem(19, PFinanceItemTableView(Self)^);
            BildImage.Refresh;
            SOUND.PlaySoundEffect(8);
          end
          else if HitTestFinanceItem(Word(X), Word(Y), 20, PFinanceItemTableView(Self)^) <> 0 then
          begin
            FinancePressedButton := 20;
            DrawFinancePressedItem(20, PFinanceItemTableView(Self)^);
            BildImage.Refresh;
            SOUND.PlaySoundEffect(8);
          end
          else if HitTestFinanceItem(Word(X), Word(Y), 21, PFinanceItemTableView(Self)^) <> 0 then
          begin
            FinancePressedButton := 21;
            DrawFinancePressedItem(21, PFinanceItemTableView(Self)^);
            BildImage.Refresh;
            SOUND.PlaySoundEffect(8);
          end;
      end;""",
    ("TGeldmenuform", "BildimageMouseUp"): r"""  if Button = mbLeft then
  begin
    case FinanceViewMode of
      0:
        if FinancePressedButton = 23 then
        begin
          RestoreFinanceReleasedItem(23, PFinanceItemTableView(Self)^);
          if HitTestFinanceItem(Word(X), Word(Y), 23, PFinanceItemTableView(Self)^) <> 0 then
          begin
            WORLDOBJ.TryTakeActorLoan(MAP.FinanceTerms.AILoanStep, 1);
            RefreshFinanceAccountSummary(PFinanceWindowStateView(Self)^);
            DrawFinanceAccountValues(PFinanceInteractionView(Self)^);
          end;
          BildImage.Refresh;
          SOUND.PlaySoundEffect(10);
        end
        else if FinancePressedButton = 24 then
        begin
          RestoreFinanceReleasedItem(24, PFinanceItemTableView(Self)^);
          if HitTestFinanceItem(Word(X), Word(Y), 24, PFinanceItemTableView(Self)^) <> 0 then
          begin
            WORLDOBJ.TryRepayActorLoan(MAP.FinanceTerms.AILoanStep, 1);
            RefreshFinanceAccountSummary(PFinanceWindowStateView(Self)^);
            DrawFinanceAccountValues(PFinanceInteractionView(Self)^);
          end;
          BildImage.Refresh;
          SOUND.PlaySoundEffect(10);
        end
        else if FinancePressedButton = 18 then
        begin
          RestoreFinanceReleasedItem(18, PFinanceItemTableView(Self)^);
          if HitTestFinanceItem(Word(X), Word(Y), 18, PFinanceItemTableView(Self)^) <> 0 then
          begin
            DATEN.RenovationPeriods[0] := RenovationCycles.Next[DATEN.RenovationPeriods[0]];
            DrawFinanceText(27, 5, Names.RenovationCaptions^[DATEN.RenovationPeriods[0]], PFinanceItemTableView(Self)^);
          end;
          BildImage.Refresh;
          SOUND.PlaySoundEffect(10);
        end
        else if FinancePressedButton = 19 then
        begin
          RestoreFinanceReleasedItem(19, PFinanceItemTableView(Self)^);
          if HitTestFinanceItem(Word(X), Word(Y), 19, PFinanceItemTableView(Self)^) <> 0 then
          begin
            DATEN.RenovationPeriods[0] := RenovationCycles.Previous[DATEN.RenovationPeriods[0]];
            DrawFinanceText(27, 5, Names.RenovationCaptions^[DATEN.RenovationPeriods[0]], PFinanceItemTableView(Self)^);
          end;
          BildImage.Refresh;
          SOUND.PlaySoundEffect(10);
        end
        else if FinancePressedButton = 20 then
        begin
          RestoreFinanceReleasedItem(20, PFinanceItemTableView(Self)^);
          if HitTestFinanceItem(Word(X), Word(Y), 20, PFinanceItemTableView(Self)^) <> 0 then
          begin
            MAP.ActorStatusPtr^.AdvertisingLevels[1] :=
              Byte(GFX.MaxInt32(0, Integer(MAP.ActorStatusPtr^.AdvertisingLevels[1]) - 1));
            DrawFinanceText(25, 5, Names.AdvertisingCaptions^[MAP.ActorStatusPtr^.AdvertisingLevels[1]],
              PFinanceItemTableView(Self)^);
            DrawFinanceText(26, 4, GFX.FormatScaledInteger(ABRECHNE.ComputeActorCompanyCharge(1)) + ' ' +
              DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[5], PFinanceItemTableView(Self)^);
          end;
          BildImage.Refresh;
          SOUND.PlaySoundEffect(10);
        end
        else if FinancePressedButton = 21 then
        begin
          RestoreFinanceReleasedItem(21, PFinanceItemTableView(Self)^);
          if HitTestFinanceItem(Word(X), Word(Y), 21, PFinanceItemTableView(Self)^) <> 0 then
          begin
            MAP.ActorStatusPtr^.AdvertisingLevels[1] :=
              Byte(GFX.MinInt32(7, Integer(MAP.ActorStatusPtr^.AdvertisingLevels[1]) + 1));
            DrawFinanceText(25, 5, Names.AdvertisingCaptions^[MAP.ActorStatusPtr^.AdvertisingLevels[1]],
              PFinanceItemTableView(Self)^);
            DrawFinanceText(26, 4, GFX.FormatScaledInteger(ABRECHNE.ComputeActorCompanyCharge(1)) + ' ' +
              DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[5], PFinanceItemTableView(Self)^);
          end;
          BildImage.Refresh;
          SOUND.PlaySoundEffect(10);
        end;
    end;
    FinancePressedButton := 0;
  end;""",
    ("TGeldmenuform", "FormKeyDown"): r"""  if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      13, 27: CloseFinanceWindow(@PFinanceInteractionView(Self)^);
      32: TControl(MAP.MainScreenFormPtr).BringToFront;
      37: SetFinanceViewMode(FinanceModeTables.PreviousMode[ShortInt(FinanceViewMode)],
        PFinanceInteractionView(Self)^);
      39: SetFinanceViewMode(FinanceModeTables.NextMode[ShortInt(FinanceViewMode)],
        PFinanceInteractionView(Self)^);
      49: if FinanceViewMode <> 0 then
        SetFinanceViewMode(0, PFinanceInteractionView(Self)^);
      50: if FinanceViewMode <> 1 then
        SetFinanceViewMode(1, PFinanceInteractionView(Self)^);
      51: if FinanceViewMode <> 2 then
        SetFinanceViewMode(2, PFinanceInteractionView(Self)^);
      52: if FinanceViewMode <> 3 then
        SetFinanceViewMode(3, PFinanceInteractionView(Self)^);
      53: if FinanceViewMode <> 4 then
        SetFinanceViewMode(4, PFinanceInteractionView(Self)^);
      54: if FinanceViewMode <> 5 then
        SetFinanceViewMode(5, PFinanceInteractionView(Self)^);
    else
      SCHIRM.THauptschirm(@GFX.PByteValue(MAP.MainScreenFormPtr)^).FormKeyDown(Sender, Key, Shift);
    end
  else if Shift = [ssAlt] then
    if Key = 115 then
    begin
      Key := 255;
      CloseFinanceWindow(@PFinanceInteractionView(Self)^);
    end;""",
    ("TGeldmenuform", "MenuImageMouseDown"): r"""  if Button = mbLeft then
    if OPTIONEN.PControlDispatchView(@FinanceMenuButton)^.HandleMouseDown(X, Y, MenuImage) then
      MenuImage.Refresh
    else if HitTestFinanceItem(Word(X), Word(Y), 15, PFinanceItemTableView(Self)^) <> 0 then
    begin
      FinancePressedButton := 15;
      DrawFinancePressedItem(15, PFinanceItemTableView(Self)^);
      MenuImage.Refresh;
      SOUND.PlaySoundEffect(8);
    end
    else
      for ItemIndex := 9 to 14 do
        if HitTestFinanceItem(Word(X), Word(Y), ItemIndex, PFinanceItemTableView(Self)^) <> 0 then
          if FinanceModeTables.ModeByItem[ItemIndex] <> FinanceViewMode then
          begin
            SetFinanceViewMode(FinanceModeTables.ModeByItem[ItemIndex], PFinanceInteractionView(Self)^);
            SOUND.PlaySoundEffect(9);
          end;""",
    ("TGeldmenuform", "UeberschriftImageMouseDown"): r"""  if (Button = mbLeft) and
    (HitTestFinanceItem(Word(X), Word(Y), 5, PFinanceItemTableView(Self)^) <> 0) then
  begin
    FinancePressedButton := 5;
    DrawFinancePressedItem(5, PFinanceItemTableView(Self)^);
    UeberschriftImage.Refresh;
    SOUND.PlaySoundEffect(8);
  end;
  if HitTestFinanceItem(Word(X), Word(Y), 6, PFinanceItemTableView(Self)^) <> 0 then
  begin
    FinancePressedButton := 6;
    WinProcs.GetCursorPos(PPoint(@FinanceDragOffset.X)^);
    FinanceDragOffset.X := FinanceDragOffset.X -
      TControl(@GFX.PByteValue(MAP.FinanceMenuFormPtr)^).Left;
    FinanceDragOffset.Y := FinanceDragOffset.Y -
      TControl(@GFX.PByteValue(MAP.FinanceMenuFormPtr)^).Top;
    TControl(@GFX.PByteValue(MAP.FinanceMenuFormPtr)^).Height := 16;
    FinanceTitleDoubleClick := Ord(ssDouble in Shift);
  end;""",
    ("TGeldmenuform", "UeberschriftImageMouseMove"): r"""  if (FinancePressedButton = 6) and
    (ssLeft in Shift) then
  begin
    WinProcs.GetCursorPos(PPoint(@FinanceDragPosition.X)^);
    Left := GFX.MinInt32(Integer(MAP.DisplayWidth) - Width,
      GFX.MaxInt32(0, FinanceDragPosition.X - FinanceDragOffset.X));
    Top := GFX.MinInt32(Integer(MAP.DisplayHeight) - Height,
      GFX.MaxInt32(0, FinanceDragPosition.Y - FinanceDragOffset.Y));
  end;""",
    ("TGeldmenuform", "MenuImageMouseUp"): r"""  if Button = mbLeft then
  begin
    if OPTIONEN.PControlDispatchView(@FinanceMenuButton)^.HandleMouseUp(X, Y, MenuImage) then
      MenuImage.Refresh
    else if FinancePressedButton = 15 then
    begin
      RestoreFinanceReleasedItem(15, PFinanceItemTableView(Self)^);
      MenuImage.Refresh;
      SOUND.PlaySoundEffect(10);
      if HitTestFinanceItem(Word(X), Word(Y), 15, PFinanceItemTableView(Self)^) <> 0 then
        CloseFinanceWindow(@GFX.PByteValue(MAP.FinanceMenuFormPtr)^);
    end;
    FinancePressedButton := 0;
  end;""",
    ("TGeldmenuform", "UeberschriftImageMouseUp"): r"""  if (Button = mbLeft) and
    (FinancePressedButton = 5) then
  begin
    RestoreFinanceReleasedItem(5, PFinanceItemTableView(Self)^);
    UeberschriftImage.Refresh;
    SOUND.PlaySoundEffect(10);
    if HitTestFinanceItem(Word(X), Word(Y), 5, PFinanceItemTableView(Self)^) <> 0 then
      CloseFinanceWindow(@GFX.PByteValue(MAP.FinanceMenuFormPtr)^);
  end;
  if (FinancePressedButton = 6) and (FinanceTitleDoubleClick = 0) then
    TControl(@GFX.PByteValue(MAP.FinanceMenuFormPtr)^).Height :=
      FinanceItemBounds^[0].Bottom + 1;
  FinancePressedButton := 0;""",
    ("TDateimenue", "FormShow"): r"""  SCHIRM.PauseMainAnimationTimer;
  HELP.CollapseControlHeight(TControl(@PByteValue(MAP.ContextHintFormSlot.FormPointer)^));
  DATEN.SaveAndDisableOtherWindows(2);
  TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).ClientWidth:=PFileMenuBoundsRows(@DataVal.FileEndMenuBoundsBytes[$0])^[0].Right+1;
  TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).ClientHeight:=PFileMenuBoundsRows(@DataVal.FileEndMenuBoundsBytes[$0])^[0].Bottom+1;
  TImage(Dateimenuebild).Top:=0;
  TImage(Dateimenuebild).Left:=0;
  TImage(Dateimenuebild).Width:=PFileMenuBoundsRows(@DataVal.FileEndMenuBoundsBytes[$0])^[0].Right+1;
  TImage(Dateimenuebild).Height:=PFileMenuBoundsRows(@DataVal.FileEndMenuBoundsBytes[$0])^[0].Bottom+1;
  PPointerSlot(@MAP.FileMenuState.BackgroundBitmapPtr)^:=TBitmap.Create;
{$IFDEF ENGLISH}
  TBitmap(PPointerSlot(@MAP.FileMenuState.BackgroundBitmapPtr)^).LoadFromFile(MAP.UpgradeDirectoryPath+'datwin1d.BMP');
{$ELSE}
  TBitmap(PPointerSlot(@MAP.FileMenuState.BackgroundBitmapPtr)^).LoadFromFile(MAP.BitmapDirectory+'datwin1c.BMP');
{$ENDIF}
  SourceDC:=TBitmap(PPointerSlot(@MAP.FileMenuState.BackgroundBitmapPtr)^).Canvas.Handle;
  DestDC:=TImage(Dateimenuebild).Canvas.Handle;
  WinProcs.BitBlt(DestDC,0,0,TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).ClientWidth,
   TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).ClientHeight,SourceDC,0,0,SRCCOPY);
  DrawFileMenuCaptions(@PMenuImageView(Self)^);
  DataVal.PNativeFileList(@FileListState)^.Initialize(
   @MAP.ShutdownObjects[4],9,10,15,97,46,96,108);
  DataVal.PNativeFileListDownButton(@FileListDownButton)^.Initialize(
   @MAP.ShutdownObjects[5],@MAP.ShutdownObjects[6],'',9,130,159,28,17);
  DataVal.PNativeFileListUpButton(@FileListUpButton)^.Initialize(
   @MAP.ShutdownObjects[7],@MAP.ShutdownObjects[8],'',9,130,25,28,17);
  DataVal.PNativeFileNameInput(@FileNameInput)^.Initialize(8,'',9,11,8,90,79,19);
  PMenuControlDispatchView(@FileNameInput)^.Enable(Dateimenuebild);
  MAP.FileMenuState.MapListCached:=0;
  PopulateFileMenuMapList(@PFileMenuControlView(Self)^);
  PMenuControlDispatchView(@FileListState)^.Enable(Dateimenuebild);
  PMenuControlDispatchView(@FileListUpButton)^.Enable(Dateimenuebild);
  PMenuControlDispatchView(@FileListDownButton)^.Enable(Dateimenuebild);
  DATEN.DeactivateModeButton(0);
  TImage(Dateimenuebild).Refresh;""",
    ('TSchlussform', 'Timer1Timer'): r""" if (PEndingWindowView(Self)^.FilmPlaying<>0) and (Filmplayer.Length=Filmplayer.Position) then
  FinishEndingMovie(PEndingWindowView(Self)^);
 if (PEndingWindowView(Self)^.MusicActive<>0) and (MusikPlayer.Length=MusikPlayer.Position) then
 begin
  if MusikPlayer.FileName<>MAP.MusicDirectoryView.Directory + 'endeloop.mid' then
  begin
   MusikPlayer.Eject;
   MusikPlayer.FileName:=MAP.MusicDirectoryView.Directory + 'endeloop.mid';
   MusikPlayer.Open;
  end;
  MusikPlayer.Play;
 end;""",
    ('TSchlussform', 'BildMouseUp'): r"""  if SummaryButtons[1].Dispatch.HandleMouseUp(X, Y, Bild) or
     SummaryButtons[2].Dispatch.HandleMouseUp(X, Y, Bild) or
     SummaryButtons[3].Dispatch.HandleMouseUp(X, Y, Bild) or
     SummaryButtons[4].Dispatch.HandleMouseUp(X, Y, Bild) or
     SummaryButtons[5].Dispatch.HandleMouseUp(X, Y, Bild) then
    Bild.Refresh;""",
    ('TSchlussform', 'BildMouseDown'): r"""  if SummaryButtons[1].Dispatch.HandleMouseDown(X, Y, Bild) or
     SummaryButtons[2].Dispatch.HandleMouseDown(X, Y, Bild) or
     SummaryButtons[3].Dispatch.HandleMouseDown(X, Y, Bild) or
     SummaryButtons[4].Dispatch.HandleMouseDown(X, Y, Bild) or
     SummaryButtons[5].Dispatch.HandleMouseDown(X, Y, Bild) then
    Bild.Refresh;""",
    ("Tumenuform", "FormKeyDown"): r"""  if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      27,32: HideMenu(@PMenuWindowState(Self)^);
      82: begin
        TMenuPurchaseButton(PMenuWindowState(Self)^.PurchaseButton).Activate;
        TControl(PMenuWindowState(Self)^.Image).Refresh;
      end;
      37: begin
        if Mode=0 then Mode:=11 else Dec(Mode);
        if Mode=7 then Mode:=6;
{$IFDEF ENGLISH}
        PMenuWindowState(Menu)^.ScrollBar.Value:=0;
        Index:=0;
{$ENDIF}
        DrawMenuModeHeader(Mode);
        TControl(PMenuWindowState(Self)^.Image).Refresh;
      end;
      39: begin
        if Mode=11 then Mode:=0 else Inc(Mode);
        if Mode=7 then Mode:=8;
{$IFDEF ENGLISH}
        PMenuWindowState(Menu)^.ScrollBar.Value:=0;
        Index:=0;
{$ENDIF}
        DrawMenuModeHeader(Mode);
        TControl(PMenuWindowState(Self)^.Image).Refresh;
      end;
      38: begin
        if Index>0 then Dec(Index);
        DrawMenuModeHeader(Mode);
        if LongInt(Index)>PMenuWindowState(Menu)^.ScrollBar.Value then
        begin
{$IFDEF ENGLISH}
          PMenuWindowState(Menu)^.ScrollBar.Value:=MaxInt32(0,MinInt32(LongInt(Index),LongInt(Limit-11)));
{$ELSE}
          PMenuWindowState(Menu)^.ScrollBar.Value:=MinInt32(LongInt(Index),LongInt(Limit-11));
{$ENDIF}
          TMenuScrollBar(PMenuWindowState(Menu)^.ScrollBar).Draw(PMenuWindowState(Menu)^.Image);
        end;
        DrawMenuRows(Index);
        TControl(PMenuWindowState(Self)^.Image).Refresh;
      end;
      40: begin
        if Index<Limit then Inc(Index);
        DrawMenuModeHeader(Mode);
        if Index>=11 then
        begin
{$IFDEF ENGLISH}
          PMenuWindowState(Menu)^.ScrollBar.Value:=MaxInt32(0,MinInt32(LongInt(Index-11),LongInt(Limit)));
{$ELSE}
          PMenuWindowState(Menu)^.ScrollBar.Value:=MinInt32(LongInt(Index-11),LongInt(Limit));
{$ENDIF}
          TMenuScrollBar(PMenuWindowState(Menu)^.ScrollBar).Draw(PMenuWindowState(Menu)^.Image);
        end;
        DrawMenuRows(Index);
        TControl(PMenuWindowState(Self)^.Image).Refresh;
      end;
      187,107: begin
        TMenuIncreaseButton(PMenuWindowState(Self)^.IncreaseButton).Activate;
        DrawMenuModeHeader(Mode);
        TControl(PMenuWindowState(Self)^.Image).Refresh;
      end;
      189,109: begin
        TMenuDecreaseButton(PMenuWindowState(Self)^.DecreaseButton).Activate;
        DrawMenuModeHeader(Mode);
        TControl(PMenuWindowState(Self)^.Image).Refresh;
      end;
      13: begin
        TMenuLocateButton(PMenuWindowState(Self)^.LocateButton).Activate;
        TControl(PMenuWindowState(Self)^.Image).Refresh;
      end;
    end
  else if (Shift=[ssAlt]) and (Key=115) then
  begin
    Key:=255;
    HideMenu(@PMenuWindowState(Self)^);
  end;""",
    ("Tumenuform", "BildMouseDown"): r"""  PMenuWindowState(Self)^.Dragging := 0;
  if ssLeft in Shift then
  begin
    if (X >= 8) and (X <= {$IFDEF ENGLISH}282{$ELSE}283{$ENDIF}) and (Y >= 287) and (Y <= 312) then
    begin
{$IFDEF ENGLISH}
      PreviousMode:=Mode;
{$ENDIF}
      Mode := (X-8) div 25;
      if Mode >= 7 then Inc(Mode);
{$IFDEF ENGLISH}
      if PreviousMode<>Mode then Index:=0;
{$ENDIF}
      DrawMenuModeHeader(Mode);
      TControl(PMenuWindowState(Self)^.Image).Refresh;
    end;
    if (X >= 8) and (X <= 300) and (Y >= 48) and (Y <= 240) then
    begin
      Index := ((Y-48) div 16)+PMenuWindowState(Self)^.ScrollBar.Value;
      DrawMenuRows(Mode);
      TControl(PMenuWindowState(Self)^.Image).Refresh;
    end;
    if UIBASE.HandleSliderMouseDown(X,Y,PMenuWindowState(Self)^.Image,PMenuWindowState(Self)^.ScrollBar) or
      TMenuPurchaseButton(PMenuWindowState(Self)^.PurchaseButton).HandleMouseDown(
        X,Y,PMenuWindowState(Self)^.Image) or
      TMenuLocateButton(PMenuWindowState(Self)^.LocateButton).HandleMouseDown(
        X,Y,PMenuWindowState(Self)^.Image) or
      TMenuDecreaseButton(PMenuWindowState(Self)^.DecreaseButton).HandleMouseDown(
        X,Y,PMenuWindowState(Self)^.Image) or
      TMenuIncreaseButton(PMenuWindowState(Self)^.IncreaseButton).HandleMouseDown(
        X,Y,PMenuWindowState(Self)^.Image) or
      TMenuCloseButton(PMenuWindowState(Self)^.CloseButton).HandleMouseDown(
        X,Y,PMenuWindowState(Self)^.Image) then
      TControl(PMenuWindowState(Self)^.Image).Refresh
    else if (X >= 16) and (X <= Width) and (Y >= 0) and (Y < 16) then
    begin
      PMenuWindowState(Self)^.Dragging := 1;
      GetCursorPos(PMenuWindowState(Self)^.DragOffset);
      PMenuWindowState(Self)^.DragOffset.X := PMenuWindowState(Self)^.DragOffset.X-Left;
      PMenuWindowState(Self)^.DragOffset.Y := PMenuWindowState(Self)^.DragOffset.Y-Top;
      if PMenuWindowState(Self)^.Collapsed = 0 then
      begin
        PMenuWindowState(Self)^.ExpandedHeight := Height;
        Height := 16;
      end;
      PMenuWindowState(Self)^.Collapsed := Byte(ssDouble in Shift);
    end;
  end;""",
    ("Tumenuform", "BildMouseUp"): r"""  if UIBASE.HandleSliderMouseUp(X,Y,PMenuWindowState(Self)^.Image,PMenuWindowState(Self)^.ScrollBar) or
    TMenuPurchaseButton(PMenuWindowState(Self)^.PurchaseButton).HandleMouseUp(
        X,Y,PMenuWindowState(Self)^.Image) or
    TMenuLocateButton(PMenuWindowState(Self)^.LocateButton).HandleMouseUp(
        X,Y,PMenuWindowState(Self)^.Image) or
    TMenuDecreaseButton(PMenuWindowState(Self)^.DecreaseButton).HandleMouseUp(
        X,Y,PMenuWindowState(Self)^.Image) or
    TMenuIncreaseButton(PMenuWindowState(Self)^.IncreaseButton).HandleMouseUp(
        X,Y,PMenuWindowState(Self)^.Image) or
    TMenuCloseButton(PMenuWindowState(Self)^.CloseButton).HandleMouseUp(
        X,Y,PMenuWindowState(Self)^.Image) then
    TControl(PMenuWindowState(Self)^.Image).Refresh
  else if (PMenuWindowState(Self)^.Dragging <> 0) and (PMenuWindowState(Self)^.Collapsed = 0) then
    Height := PMenuWindowState(Self)^.ExpandedHeight;""",
    ("Tumenuform", "BildMouseMove"): r"""  if (Shift = [ssLeft]) and UIBASE.HandleSliderMouseMove(X,Y,PMenuWindowState(Self)^.Image,
    PMenuWindowState(Self)^.ScrollBar) then
    TControl(PMenuWindowState(Self)^.Image).Refresh;
  if (PMenuWindowState(Self)^.Dragging <> 0) and (ssLeft in Shift) then
  begin
    GetCursorPos(PMenuWindowState(Self)^.DragPosition);
    Left := MinInt32(Integer(DisplayWidth)-Width,
      MaxInt32(0,PMenuWindowState(Self)^.DragPosition.X-PMenuWindowState(Self)^.DragOffset.X));
    Top := MinInt32(Integer(DisplayHeight)-Height,
      MaxInt32(0,PMenuWindowState(Self)^.DragPosition.Y-PMenuWindowState(Self)^.DragOffset.Y));
  end;""",
    ('TBaumenue', 'CollapseBuildMenu'): r"""  SOUND.PlaySoundEffect(14);
  Height := 0;
  PBuildMenuHit(Self)^.ActiveToolLayoutShown := 0;
  TControl(MAP.MainScreenFormPtr).BringToFront;""",
    ('TBaumenue', 'BaumenuebildMouseUp'): r"""  if Button = mbLeft then
  begin
    if PBuildMenuHit(Self)^.PressedControl = 1 then
    begin
      RestoreBuildMenuCloseButton(@PBuildMenuHit(Self)^);
      Baumenuebild.Refresh;
      SOUND.PlaySoundEffect(10);
      if HitTestBuildMenuControl(X, Y, 1, PBuildMenuHit(Self)^) then
      begin
        DATEN.DeactivateModeAndSelectDefault(PBuildMenuHit(Self)^.MainMenuItem);
        TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
      end;
    end
    else if PBuildMenuHit(Self)^.PressedControl = 29 then
    begin
      RestoreBuildMenuCancelButton(PBuildMenuHit(Self)^);
      Baumenuebild.Refresh;
      SOUND.PlaySoundEffect(10);
      if HitTestBuildMenuControl(X, Y, 29, PBuildMenuHit(Self)^) then
      begin
        DATEN.DeactivateModeAndSelectDefault(PBuildMenuHit(Self)^.MainMenuItem);
        TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
      end;
    end
    else if PBuildMenuHit(Self)^.PressedControl = 31 then
    begin
      RestoreBuildMenuKeepToolButton(PBuildMenuHit(Self)^);
      Baumenuebild.Refresh;
      SOUND.PlaySoundEffect(10);
      if HitTestBuildMenuControl(X, Y, 31, PBuildMenuHit(Self)^) then
      begin
        TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
      end;
    end
    else if PBuildMenuHit(Self)^.PressedControl = 10 then
    begin
      ReleaseBuildRotationButton(@PBuildMenuHit(Self)^);
      SOUND.PlaySoundEffect(10);
      if HitTestBuildMenuControl(X, Y, 10, PBuildMenuHit(Self)^) then
      begin
        PBuildMenuHit(Self)^.ChoiceRotation[PBuildMenuHit(Self)^.BuildMode] :=
          (PBuildMenuHit(Self)^.ChoiceRotation[PBuildMenuHit(Self)^.BuildMode] + 1) mod 4;
        DrawSelectedBuildingDetails(PBuildMenuHit(Self)^);
      end;
      Baumenuebild.Refresh;
    end
    else if PBuildMenuHit(Self)^.PressedControl = 5 then
    begin
      RestoreBuildScrollUpButton(PBuildMenuHit(Self)^);
      SOUND.PlaySoundEffect(10);
      if HitTestBuildMenuControl(X, Y, 5, PBuildMenuHit(Self)^) then
      begin
        PBuildMenuHit(Self)^.FirstVisibleChoice^[PBuildMenuHit(Self)^.BuildMode] :=
          GFX.MaxInt32(0, PBuildMenuHit(Self)^.FirstVisibleChoice^[PBuildMenuHit(Self)^.BuildMode] - 1);
        DrawBuildMenuChoiceList(PBuildMenuHit(Self)^);
      end;
      Baumenuebild.Refresh;
    end
    else if PBuildMenuHit(Self)^.PressedControl = 7 then
    begin
      RestoreBuildScrollDownButton(PBuildMenuHit(Self)^);
      SOUND.PlaySoundEffect(10);
      if HitTestBuildMenuControl(X, Y, 7, PBuildMenuHit(Self)^) then
      begin
        PBuildMenuHit(Self)^.FirstVisibleChoice^[PBuildMenuHit(Self)^.BuildMode] :=
          GFX.MinInt32(GFX.MaxInt32(0,
            Integer(PBuildMenuHit(Self)^.ChoiceCounts^[PBuildMenuHit(Self)^.BuildMode]) -
              DataVal.BuildMenuCycleKeys.VisibleRows[
            PBuildMenuHit(Self)^.LayoutIndex]),
            PBuildMenuHit(Self)^.FirstVisibleChoice^[PBuildMenuHit(Self)^.BuildMode] + 1);
        DrawBuildMenuChoiceList(PBuildMenuHit(Self)^);
      end;
      Baumenuebild.Refresh;
    end;
  end;
  if (PBuildMenuHit(Self)^.PressedControl = 2) and (PBuildMenuHit(Self)^.TitleDoubleClick = 0) then
    TBaumenue(MAP.BuildMenuFormPtr).ClientHeight := PBuildMenuHit(Self)^.ControlBounds^[PBuildMenuHit(
      Self)^.LayoutIndex, 0]
      .Bottom + 1;
  PBuildMenuHit(Self)^.PressedControl := 0;""",
    ('TUebersichtsmap2', 'MapBildMouseDown'): r"""  if Shift = [ssLeft] then
  begin
    EraseOverviewViewportOutline(POverviewWindowView(Self)^);
    X := X - Geometry.Rows[DataVal.MapFacing, 8];
    Y := Y - Geometry.Rows[DataVal.MapFacing, 9];
    PMainViewportProjectionView(MAP.MainScreenFormPtr)^.ScrollCoordinateX := (X +
    Integer(POverviewWindowView(Self)^.MapScrollPixelX)) div 2;
    PMainViewportProjectionView(MAP.MainScreenFormPtr)^.ScrollCoordinateY := Y +
      Integer(POverviewWindowView(Self)^.MapScrollPixelY);
    X := Geometry.Rows[DataVal.MapFacing, 8] + X;
    Y := Geometry.Rows[DataVal.MapFacing, 9] + Y;
    DrawOverviewViewportOutline(POverviewWindowView(Self)^);
    TImage(POverviewWindowView(Self)^.MapImage).Refresh;
    RefreshMainMapScrollbars(SCHIRM.TMainWindowStateView(MAP.MainScreenFormPtr^));
    RedrawMainMap(@MAP.MainScreenFormPtr^);
  end
  else if Shift = [ssRight] then
  begin
    POverviewPanAnchorView(Self)^.X := TUebersichtsmap2(MAP.OverviewMapFormPtr).Left +
      TImage(POverviewWindowView(Self)^.MapImage).Left +
      (Integer(State.LayoutControlBounds^[State.LayoutIndex, 9].Right) -
    Integer(State.LayoutControlBounds^[State.LayoutIndex, 9].Left)) div 2;
    POverviewPanAnchorView(Self)^.Y := TUebersichtsmap2(MAP.OverviewMapFormPtr).Top +
      TImage(POverviewWindowView(Self)^.MapImage).Top +
      (Integer(State.LayoutControlBounds^[State.LayoutIndex, 9].Bottom) -
    Integer(State.LayoutControlBounds^[State.LayoutIndex, 9].Top)) div 2;
    WinProcs.GetCursorPos(Cursor);
    PanOverviewMap(-POverviewPanAnchorView(Self)^.X + Cursor.X, -POverviewPanAnchorView(Self)^.Y + Cursor.Y,
      POverviewWindowView(Self)^);
    SyncOverviewScrollThumbs(POverviewWindowView(Self)^);
    TImage(POverviewWindowView(Self)^.MapImage).Refresh;
  end;""",
    ('TUebersichtsmap2', 'MapBildMouseMove'): r"""  if X < 0 then Exit;
  if X > POverviewWindowView(Self)^.MapImage^.Width then Exit;
  if Y < 0 then Exit;
  if Y > POverviewWindowView(Self)^.MapImage^.Height then Exit;
  if Shift <> [ssLeft] then Exit;
  EraseOverviewViewportOutline(POverviewWindowView(Self)^);
  X := X - Geometry.Rows[DataVal.MapFacing, 8];
  Y := Y - Geometry.Rows[DataVal.MapFacing, 9];
  PMainViewportProjectionView(MAP.MainScreenFormPtr)^.ScrollCoordinateX := (X +
    Integer(POverviewWindowView(Self)^.MapScrollPixelX)) div 2;
  PMainViewportProjectionView(MAP.MainScreenFormPtr)^.ScrollCoordinateY := Y +
    Integer(POverviewWindowView(Self)^.MapScrollPixelY);
  X := Geometry.Rows[DataVal.MapFacing, 8] + X;
  Y := Geometry.Rows[DataVal.MapFacing, 9] + Y;
  DrawOverviewViewportOutline(POverviewWindowView(Self)^);
  TImage(POverviewWindowView(Self)^.MapImage).Refresh;
  RefreshMainMapScrollbars(SCHIRM.TMainWindowStateView(MAP.MainScreenFormPtr^));
  RedrawMainMap(@MAP.MainScreenFormPtr^);""",
    ('TBaumenue', 'FormCreate'): r"""  PBuildMenuHit(Self)^.MenuBitmaps.GrassBackground := Graphics.TBitmap.Create;
  PBuildMenuHit(Self)^.MenuBitmaps.SandBackground := Graphics.TBitmap.Create;
  PBuildMenuHit(Self)^.MenuBitmaps.FirstLayoutBackground := Graphics.TBitmap.Create;
  PBuildMenuHit(Self)^.MenuBitmaps.SecondLayoutBackground := Graphics.TBitmap.Create;
  PBuildMenuHit(Self)^.MenuBitmaps.PressedButton := Graphics.TBitmap.Create;
  PBuildMenuHit(Self)^.MenuBitmaps.RotationButton := Graphics.TBitmap.Create;
  PBuildMenuHit(Self)^.MenuBitmaps.PressedRotationButton := Graphics.TBitmap.Create;
  PBuildMenuHit(Self)^.MenuBitmaps.PressedScrollUp := Graphics.TBitmap.Create;
  PBuildMenuHit(Self)^.MenuBitmaps.PressedScrollDown := Graphics.TBitmap.Create;
  PBuildMenuHit(Self)^.MenuBitmaps.GrassBackground.LoadFromFile(Path + 'backgras.BMP');
  PBuildMenuHit(Self)^.MenuBitmaps.SandBackground.LoadFromFile(Path + 'backsand.BMP');
  PBuildMenuHit(Self)^.MenuBitmaps.FirstLayoutBackground.LoadFromFile(Path + 'bauwin1.BMP');
  PBuildMenuHit(Self)^.MenuBitmaps.SecondLayoutBackground.LoadFromFile(Path + 'bauwin2.BMP');
  PBuildMenuHit(Self)^.MenuBitmaps.PressedButton.LoadFromFile(Path + 'bmbutpre.BMP');
  PBuildMenuHit(Self)^.MenuBitmaps.RotationButton.LoadFromFile(Path + 'bmdrehbu.BMP');
  PBuildMenuHit(Self)^.MenuBitmaps.PressedRotationButton.LoadFromFile(Path + 'bmdrbupr.BMP');
  PBuildMenuHit(Self)^.MenuBitmaps.PressedScrollUp.LoadFromFile(Path + 'bmuppres.BMP');
  PBuildMenuHit(Self)^.MenuBitmaps.PressedScrollDown.LoadFromFile(Path + 'bmdownpr.BMP');""",
    ('TBaumenue', 'BaumenuebildMouseDown'): r"""  if Button = mbLeft then
  begin
    if HitTestBuildMenuControl(X, Y, 1, PBuildMenuHit(Self)^) then
    begin
      PBuildMenuHit(Self)^.PressedControl := 1;
      DrawPressedBuildMenuCloseButton(PBuildMenuHit(Self)^);
      Baumenuebild.Refresh;
      SOUND.PlaySoundEffect(8);
    end
    else if (PBuildMenuHit(Self)^.CanRotateChoice <> 0) and HitTestBuildMenuControl(X, Y, 10, PBuildMenuHit(Self)^) then
    begin
      PBuildMenuHit(Self)^.PressedControl := 10;
      DrawPressedBuildRotationButton(PBuildMenuHit(Self)^);
      Baumenuebild.Refresh;
      SOUND.PlaySoundEffect(8);
    end
    else if HitTestBuildMenuControl(X, Y, 5, PBuildMenuHit(Self)^) then
    begin
      PBuildMenuHit(Self)^.PressedControl := 5;
      DrawPressedBuildScrollUpButton(PBuildMenuHit(Self)^);
      Baumenuebild.Refresh;
      SOUND.PlaySoundEffect(8);
    end
    else if HitTestBuildMenuControl(X, Y, 7, PBuildMenuHit(Self)^) then
    begin
      PBuildMenuHit(Self)^.PressedControl := 7;
      DrawPressedBuildScrollDownButton(PBuildMenuHit(Self)^);
      Baumenuebild.Refresh;
      SOUND.PlaySoundEffect(8);
    end
    else if HitTestBuildMenuControl(X, Y, 8, PBuildMenuHit(Self)^) then
    begin
      SelectBuildChoiceAtListY(Y - PBuildMenuHit(Self)^.ControlBounds^[PBuildMenuHit(Self)^.LayoutIndex, 8].Top,
        PBuildMenuHit(Self)^);
      Baumenuebild.Refresh;
      SOUND.PlaySoundEffect(8);
      if ssDouble in Shift then
        TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
    end
    else if HitTestBuildMenuControl(X, Y, 31, PBuildMenuHit(Self)^) then
    begin
      PBuildMenuHit(Self)^.PressedControl := 31;
      DrawPressedBuildMenuKeepToolButton(PBuildMenuHit(Self)^);
      Baumenuebild.Refresh;
      SOUND.PlaySoundEffect(8);
    end
    else if HitTestBuildMenuControl(X, Y, 29, PBuildMenuHit(Self)^) then
    begin
      PBuildMenuHit(Self)^.PressedControl := 29;
      DrawPressedBuildMenuCancelButton(PBuildMenuHit(Self)^);
      Baumenuebild.Refresh;
      SOUND.PlaySoundEffect(8);
    end;
  end;
  if HitTestBuildMenuControl(X, Y, 2, PBuildMenuHit(Self)^) then
  begin
    PBuildMenuHit(Self)^.PressedControl := 2;
    WinProcs.GetCursorPos(Base);
    Base.X := Base.X - TBaumenue(MAP.BuildMenuFormPtr).Left;
    Base.Y := Base.Y - TBaumenue(MAP.BuildMenuFormPtr).Top;
    TBaumenue(MAP.BuildMenuFormPtr).ClientHeight := 16;
    PBuildMenuHit(Self)^.TitleDoubleClick := Byte(ssDouble in Shift);
  end;""",
    ('TUebersichtsmap2', 'NSScrollBildMouseDown'): r"""  if Y < 16 then
  begin
    Src := Graphics.TBitmap(MAP.SharedBitmapSlots.UpPressedBitmap).Canvas.Handle;
    Dest := NSScrollbild.Canvas.Handle;
    WinProcs.BitBlt(Dest, 0, 0, 16, 16, Src, 0, 0, SRCCOPY);
    State.ScrollUpPressed := 1;
    NSScrollbild.Refresh;
    SOUND.PlaySoundEffect(9);
    StepOverviewVerticalScroll(-5, POverviewWindowView(Self)^);
    StartOverviewVerticalScroll(1, @POverviewWindowView(Self)^);
  end
  else if NSScrollbild.Height - 16 <= Y then
  begin
    Src := Graphics.TBitmap(MAP.SharedBitmapSlots.DownPressedBitmap).Canvas.Handle;
    Dest := NSScrollbild.Canvas.Handle;
    WinProcs.BitBlt(Dest, 0, NSScrollbild.Height - 16, 16, 16, Src, 0, 0, SRCCOPY);
    State.ScrollDownPressed := 1;
    NSScrollbild.Refresh;
    SOUND.PlaySoundEffect(9);
    StepOverviewVerticalScroll(5, POverviewWindowView(Self)^);
    StartOverviewVerticalScroll(4, @POverviewWindowView(Self)^);
  end
  else if Y < GetOverviewVerticalThumbY(POverviewWindowView(Self)^) then
  begin
    StepOverviewVerticalScroll(-30, POverviewWindowView(Self)^);
    SOUND.PlaySoundEffect(9);
    StartOverviewVerticalScroll(2, @POverviewWindowView(Self)^);
  end
  else if Y > GetOverviewVerticalThumbY(POverviewWindowView(Self)^) + 15 then
  begin
    StepOverviewVerticalScroll(30, POverviewWindowView(Self)^);
    SOUND.PlaySoundEffect(9);
    StartOverviewVerticalScroll(3, @POverviewWindowView(Self)^);
  end
  else
  begin
    State.VerticalThumbGrabY := Y - GetOverviewVerticalThumbY(POverviewWindowView(Self)^);
    SOUND.PlaySoundEffect(9);
    State.DraggingVerticalThumb := 1;
  end;""",
    ('TUebersichtsmap2', 'UeberschriftbildMouseDown'): r"""  if Integer(State.LayoutControlBounds^[State.LayoutIndex, 2].Right) >= X then
  begin
    if ssLeft in Shift then
    begin
      State.ActiveControl := 2;
      Src := Graphics.TBitmap(MAP.ShutdownObjects[1]).Canvas.Handle;
      Dest := Ueberschriftbild.Canvas.Handle;
      WinProcs.BitBlt(Dest, 0, 0, 16, 16, Src, 0, 0, SRCCOPY);
      Ueberschriftbild.Refresh;
      SOUND.PlaySoundEffect(8);
    end;
  end
  else if Integer(State.LayoutControlBounds^[State.LayoutIndex, 3].Left) <= X then
  begin
    if ssLeft in Shift then
    begin
      State.ActiveControl := 3;
      if State.LayoutIndex = 0 then
        Src := Graphics.TBitmap(State.SmallPressedHeadingBitmap).Canvas.Handle
      else
        Src := Graphics.TBitmap(State.LargePressedHeadingBitmap).Canvas.Handle;
      Dest := Ueberschriftbild.Canvas.Handle;
      WinProcs.BitBlt(Dest, State.LayoutControlBounds^[State.LayoutIndex, 3].Left, 0, 16, 16, Src, 0, 0, SRCCOPY);
      Ueberschriftbild.Refresh;
      SOUND.PlaySoundEffect(8);
    end;
  end
  else
  begin
    State.ActiveControl := 1;
    WinProcs.GetCursorPos(PPoint(@State.HeadingDragOffsetBytes)^);
    PPoint(@State.HeadingDragOffsetBytes)^.X := PPoint(@State.HeadingDragOffsetBytes)^.X -
    TUebersichtsmap2(MAP.OverviewMapFormPtr).Left;
    PPoint(@State.HeadingDragOffsetBytes)^.Y := PPoint(@State.HeadingDragOffsetBytes)^.Y -
    TUebersichtsmap2(MAP.OverviewMapFormPtr).Top;
    TUebersichtsmap2(MAP.OverviewMapFormPtr).ClientHeight := 16;
    State.HeadingDoubleClick := Byte(ssDouble in Shift);
  end;""",
    ('TUebersichtsmap2', 'MenubildMouseUp'): r"""  case State.ActiveControl of
    12:
    begin
      if State.LayoutIndex = 0 then
        RestoreOverviewControlBitmap(Menubild, 12, State.LargeMenuBitmap, POverviewWindowView(Self)^)
      else
        RestoreOverviewControlBitmap(Menubild, 12, State.SmallMenuBitmap, POverviewWindowView(Self)^);
      Menubild.Refresh;
    end;
    14:
    begin
      if State.LayoutIndex = 0 then
        RestoreOverviewControlBitmap(Menubild, 14, State.LargeMenuBitmap, POverviewWindowView(Self)^)
      else
        RestoreOverviewControlBitmap(Menubild, 14, State.SmallMenuBitmap, POverviewWindowView(Self)^);
      Menubild.Refresh;
    end;
    16..20:
      if HitTestOverviewControl(X, Y, State.ActiveControl, POverviewWindowView(Self)^) <> 0 then
        SelectOverviewLayer(State.ActiveControl, POverviewWindowView(Self)^);
    21:
    begin
      if State.LayoutIndex = 0 then
        RestoreOverviewControlBitmap(Menubild, 21, State.LargeMenuBitmap, POverviewWindowView(Self)^)
      else
        RestoreOverviewControlBitmap(Menubild, 21, State.SmallMenuBitmap, POverviewWindowView(Self)^);
      DrawOverviewCloseCaption(POverviewWindowView(Self)^);
      Menubild.Refresh;
      SOUND.PlaySoundEffect(10);
      if HitTestOverviewControl(X, Y, State.ActiveControl, POverviewWindowView(Self)^) <> 0 then
        CloseOverviewWindow(POverviewWindowView(Self)^);
    end;
  end;
  State.ActiveControl := 0;
  StopOverviewHorizontalScroll(@POverviewWindowView(Self)^);""",
    ('TUebersichtsmap2', 'UmschaltbildMouseUp'): r"""  if Button = mbLeft then begin
    if State.ActiveControl = 4 then
      if GFX.PointWithinBounds(X, Y, 0, 0, 16, 16) then begin
        if State.ReliefEnabled = 1 then State.ReliefEnabled := 0 else State.ReliefEnabled := 1;
        RedrawWholeOverview(POverviewWindowView(Self)^);
        MapBild.Refresh;
      end;
    if State.ReliefEnabled = 1 then
      Src := Graphics.TBitmap(Pointer(State.ReliefToggleBitmap)).Canvas.Handle
    else
      Src := Graphics.TBitmap(Pointer(State.SlopeToggleBitmap)).Canvas.Handle;
    Dest := Umschaltbild.Canvas.Handle;
    WinProcs.BitBlt(Dest, 0, 0, 16, 16, Src, 0, 0, SRCCOPY);
    Umschaltbild.Refresh;
    PlaySoundEffect(10);
    State.ActiveControl := 0;
  end;""",
    ('TUebersichtsmap2', 'UmschaltbildMouseDown'): r"""  if Button = mbLeft then begin
    if State.ReliefEnabled = 1 then
      Src := Graphics.TBitmap(Pointer(State.PressedReliefToggleBitmap)).Canvas.Handle
    else
      Src := Graphics.TBitmap(Pointer(State.PressedSlopeToggleBitmap)).Canvas.Handle;
    Dest := Umschaltbild.Canvas.Handle;
    State.ActiveControl := 4;
    WinProcs.BitBlt(Dest, 0, 0, 16, 16, Src, 0, 0, SRCCOPY);
    Umschaltbild.Refresh;
    PlaySoundEffect(8);
  end;""",
    ('TUebersichtsmap2', 'FormKeyDown'): r"""  if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      49, 112: SelectOverviewLayer(16, POverviewWindowView(Self)^);
      50, 113: SelectOverviewLayer(17, POverviewWindowView(Self)^);
      51, 114: SelectOverviewLayer(18, POverviewWindowView(Self)^);
      52, 115: SelectOverviewLayer(19, POverviewWindowView(Self)^);
      53, 116: SelectOverviewLayer(20, POverviewWindowView(Self)^);
      35, 97: PanOverviewFromKeyboard(-20, 20);
      40, 98: PanOverviewFromKeyboard(0, 20);
      34, 99: PanOverviewFromKeyboard(20, 20);
      37, 100: PanOverviewFromKeyboard(-20, 0);
      39, 102: PanOverviewFromKeyboard(20, 0);
      36, 103: PanOverviewFromKeyboard(-20, -20);
      38, 104: PanOverviewFromKeyboard(0, -20);
      33, 105: PanOverviewFromKeyboard(20, -20);
      13, 27: CloseOverviewWindow(POverviewWindowView(Self)^);
      32: TControl(@MAP.MainScreenFormPtr^).BringToFront;
    else
      SCHIRM.THauptschirm(@MAP.MainScreenFormPtr^).FormKeyDown(Sender, Key, Shift);
    end
  else if Shift = [ssAlt] then
    if Key = 115 then begin
      Key := 255;
      CloseOverviewWindow(POverviewWindowView(Self)^);
    end;""",
    ('TUebersichtsmap2', 'NSScrollBildMouseUp'): r"""  if State.ScrollDownPressed <> 0 then begin
    if State.LayoutIndex = 0 then
      RestoreOverviewControlBitmap(NSScrollbild, 8, State.LargeVerticalScrollBitmap, POverviewWindowView(Self)^)
    else
      RestoreOverviewControlBitmap(NSScrollbild, 8, State.SmallVerticalScrollBitmap, POverviewWindowView(Self)^);
    State.ScrollDownPressed := 0;
    NSScrollbild.Refresh;
  end;
  if State.ScrollUpPressed <> 0 then begin
    if State.LayoutIndex = 0 then
      RestoreOverviewControlBitmap(NSScrollbild, 6, State.LargeVerticalScrollBitmap, POverviewWindowView(Self)^)
    else
      RestoreOverviewControlBitmap(NSScrollbild, 6, State.SmallVerticalScrollBitmap, POverviewWindowView(Self)^);
    State.ScrollUpPressed := 0;
    NSScrollbild.Refresh;
  end;
  State.DraggingVerticalThumb := 0;
  StopOverviewVerticalScroll(@POverviewWindowView(Self)^);""",
    ('TBaumenue', 'FormDestroy'): r"""  PBuildMenuHit(Self)^.MenuBitmaps.GrassBackground.Free;
  PBuildMenuHit(Self)^.MenuBitmaps.SandBackground.Free;
  PBuildMenuHit(Self)^.MenuBitmaps.FirstLayoutBackground.Free;
  PBuildMenuHit(Self)^.MenuBitmaps.SecondLayoutBackground.Free;
  PBuildMenuHit(Self)^.MenuBitmaps.PressedButton.Free;
  PBuildMenuHit(Self)^.MenuBitmaps.RotationButton.Free;
  PBuildMenuHit(Self)^.MenuBitmaps.PressedRotationButton.Free;
  PBuildMenuHit(Self)^.MenuBitmaps.PressedScrollUp.Free;
  PBuildMenuHit(Self)^.MenuBitmaps.PressedScrollDown.Free;""",
    ('TBaumenue', 'BaumenuebildMouseMove'): r"""  if PBuildMenuHit(Self)^.PressedControl = 2 then
    if ssLeft in Shift then begin
      WinProcs.GetCursorPos(CursorPos);
      Left := Integer(GFX.MinInt32(LongInt(Integer(MAP.DisplayWidth) - Width),
        GFX.MaxInt32(0, LongInt(CursorPos.X - DragOffset.X))));
      Top := Integer(GFX.MinInt32(LongInt(Integer(MAP.DisplayHeight) - Height),
        GFX.MaxInt32(0, LongInt(CursorPos.Y - DragOffset.Y))));
    end;""",
    ('TUebersichtsmap2', 'MenubildMouseMove'): r"""  if ssLeft in Shift then
    if State.ActiveControl = 13 then begin
      ThumbPixelX := X - State.HorizontalThumbGrabX;
      if ThumbPixelX < 0 then ThumbPixelX := 0
      else if Integer(State.LayoutControlBounds^[State.LayoutIndex, 13].Right) - 14 < ThumbPixelX then
        ThumbPixelX := Integer(State.LayoutControlBounds^[State.LayoutIndex, 13].Right) - 14;
      NewScrollValue := Integer(OverviewHorizontalThumbXToScrollValue(ThumbPixelX, POverviewWindowView(Self)^));
      StepOverviewHorizontalScroll(NewScrollValue - Integer(State.MapScrollPixelX), POverviewWindowView(Self)^);
    end;""",
    ('TUebersichtsmap2', 'UeberschriftbildMouseMove'): r"""  if ssLeft in Shift then
    if State.ActiveControl = 1 then begin
      WinProcs.GetCursorPos(POverviewHeadingDragView(Self)^.Cursor);
      Left := Integer(GFX.MinInt32(LongInt(Integer(MAP.DisplayWidth) - Width),
        GFX.MaxInt32(0, LongInt(POverviewHeadingDragView(Self)^.Cursor.X - POverviewHeadingDragView(Self)^.Origin.X))));
      Top := Integer(GFX.MinInt32(LongInt(Integer(MAP.DisplayHeight) - Height),
        GFX.MaxInt32(0, LongInt(POverviewHeadingDragView(Self)^.Cursor.Y - POverviewHeadingDragView(Self)^.Origin.Y))));
    end;""",
    ('TUebersichtsmap2', 'NSScrollbildMouseMove'): r"""  if ssLeft in Shift then
    if State.DraggingVerticalThumb <> 0 then
    begin
      ThumbPixelY := Y - Integer(State.VerticalThumbGrabY);
      if ThumbPixelY < 0 then
        ThumbPixelY := 0
      else if NSScrollbild.Height - 14 < ThumbPixelY then
        ThumbPixelY := NSScrollbild.Height - 14;
      StepOverviewVerticalScroll(Integer(OverviewVerticalThumbYToScrollValue(ThumbPixelY, POverviewWindowView(Self)^) -
    Integer(State.MapScrollPixelY)),
                  POverviewWindowView(Self)^);
    end;""",
    ("TUebersichtsmap2", "WOScrolltimerTimer"):
        r"""  case POverviewHorizontalTimerView(Self)^.Timer^.Direction of
    0: ;
    1: StepOverviewHorizontalScroll(-5, POverviewWindowView(Self)^);
    2: StepOverviewHorizontalScroll(-30, POverviewWindowView(Self)^);
    3: StepOverviewHorizontalScroll(30, POverviewWindowView(Self)^);
    4: StepOverviewHorizontalScroll(5, POverviewWindowView(Self)^);
  end;""",
    ('TBaumenue', 'FormKeyDown'): r"""  case Key of
    112..123, 49..57, 19:
      SCHIRM.THauptschirm(@MAP.MainScreenFormPtr^).FormKeyDown(Sender, Key, Shift);
    39: begin
      MAP.MainMenuItemIndex := DataVal.BuildMenuCycleKeys.NextMode[PBuildMenuHit(Self)^.BuildMode];
{$IFDEF ENGLISH}
      if (DATEN.ScenarioIndex = 10) and (MAP.MainMenuItemIndex = 10) then
        MAP.MainMenuItemIndex := DataVal.BuildMenuCycleKeys.NextMode[10];
{$ENDIF}
      DATEN.ToggleSelectedModeButton;
    end;
    37: begin
      MAP.MainMenuItemIndex := DataVal.BuildMenuCycleKeys.PreviousMode[PBuildMenuHit(Self)^.BuildMode];
{$IFDEF ENGLISH}
      if (DATEN.ScenarioIndex = 10) and (MAP.MainMenuItemIndex = 10) then
        MAP.MainMenuItemIndex := DataVal.BuildMenuCycleKeys.PreviousMode[10];
{$ENDIF}
      DATEN.ToggleSelectedModeButton;
    end;
    27: begin
      DATEN.DeactivateModeAndSelectDefault(PBuildMenuHit(Self)^.MainMenuItem);
      CollapseBuildMenu;
    end;
    13: CollapseBuildMenu;
    32: TControl(MAP.MainScreenFormPtr).BringToFront;
  end;""",
    ("TUebersichtsmap2", "MapBildMouseUp"): '  if Button = mbLeft then RedrawMainMap(@MAP.MainScreenFormPtr^);',
    ("TUebersichtsmap2", "NSScrolltimerTimer"): r"""  case POverviewVerticalTimerView(Self)^.Timer^.Direction of
    0: ;
    1: StepOverviewVerticalScroll(-5, POverviewWindowView(Self)^);
    2: StepOverviewVerticalScroll(-30, POverviewWindowView(Self)^);
    3: StepOverviewVerticalScroll(30, POverviewWindowView(Self)^);
    4: StepOverviewVerticalScroll(5, POverviewWindowView(Self)^);
  end;""",
    ("TUebersichtsmap2", "UeberschriftbildMouseUp"): r"""  if State.ActiveControl = 2 then
  begin
    RestoreOverviewControlBitmap(Ueberschriftbild, 2, State.SmallHeadingBitmap, POverviewWindowView(Self)^);
    Ueberschriftbild.Refresh;
    PlaySoundEffect(10);
    if HitTestOverviewControl(X, Y, 2, POverviewWindowView(Self)^) <> 0 then
      CloseOverviewWindow(POverviewWindowView(Self)^);
  end
  else if State.ActiveControl = 3 then
  begin
    if State.LayoutIndex = 0 then
      RestoreOverviewControlBitmap(Ueberschriftbild, 3, State.LargeHeadingBitmap, POverviewWindowView(Self)^)
    else
      RestoreOverviewControlBitmap(Ueberschriftbild, 3, State.SmallHeadingBitmap, POverviewWindowView(Self)^);
    Ueberschriftbild.Refresh;
    PlaySoundEffect(10);
    if HitTestOverviewControl(X, Y, 3, POverviewWindowView(Self)^) <> 0 then
    begin
      if State.LayoutIndex = 0 then State.LayoutIndex := 1 else State.LayoutIndex := 0;
      ResizeOverviewForLayout(POverviewWindowView(Self)^);
    end;
  end
  else if State.ActiveControl = 1 then
    if State.HeadingDoubleClick = 0 then
      Height := Integer(State.LayoutControlBounds^[State.LayoutIndex, 0].Bottom) + 1;
  State.ActiveControl := 0;""",
    # MenubildMouseDown reaches the instance through POver23(Self)^. Two options
    # were weighed: declaring the private fields on TUebersichtsmap2 with pads
    # sized to the ancestor-plus-component instance layout (rejected: that size is
    # measurable, not derivable, so a class-layout change becomes a build-and-adjust
    # loop), and the cast (taken: compile-time only, it emits the original's own
    # les di,[bp+6] then es:[di+off] shape; probe .scratch/probe-selfcast.pas pins
    # the cast, the object-to-untyped-Pointer argument and the nested grid cast as
    # compile-clean, and GetOverviewHorizontalThumbX needs the same cast because it takes POver23
    # while an object only fits an untyped Pointer parameter). The original's private
    # fields may exist under unknown names; only offsets 0x188/0x19a/0x1bc/0x202/
    # 0x20e/0x213 are established. Plain Self.F188 would not compile, the class
    # declares no fields past its seven DFM components, whereas the two pre-existing
    # Self. sites sit on classes that do declare theirs (THauptschirm).
    ("TUebersichtsmap2", "MenubildMouseDown"):
        r"""  if Button <> mbLeft then Exit;
  if HitTestOverviewControl(X, Y, 12, POverviewWindowView(Self)^) <> 0 then
  begin
    SourceHandle := TBitmap(LeftScrollPressedBitmap).Canvas.Handle;
    DestinationHandle := TImage(POverviewWindowView(Self)^.MenuImage).Canvas.Handle;
    WinProcs.BitBlt(DestinationHandle, 0, 0, 16, 16, SourceHandle, 0, 0, SRCCOPY);
    POverviewWindowView(Self)^.ActiveControl := 12;
    TControl(POverviewWindowView(Self)^.MenuImage).Refresh;
    PlaySoundEffect(9);
    StepOverviewHorizontalScroll(-5, POverviewWindowView(Self)^);
    StartOverviewHorizontalScroll(1, @POverviewWindowView(Self)^);
  end
  else if HitTestOverviewControl(X, Y, 14, POverviewWindowView(Self)^) <> 0 then
  begin
    SourceHandle := TBitmap(RightScrollPressedBitmap).Canvas.Handle;
    DestinationHandle := TImage(POverviewWindowView(Self)^.MenuImage).Canvas.Handle;
    WinProcs.BitBlt(DestinationHandle,
      POverviewWindowView(Self)^.LayoutControlBounds^[POverviewWindowView(Self)^.LayoutIndex, 14].Left, 0, 16, 16,
        SourceHandle, 0, 0, SRCCOPY);
    POverviewWindowView(Self)^.ActiveControl := 14;
    TControl(POverviewWindowView(Self)^.MenuImage).Refresh;
    PlaySoundEffect(9);
    StepOverviewHorizontalScroll(5, POverviewWindowView(Self)^);
    StartOverviewHorizontalScroll(4, @POverviewWindowView(Self)^);
  end
  else if HitTestOverviewControl(X, Y, 13, POverviewWindowView(Self)^) <> 0 then
  begin
    if X < GetOverviewHorizontalThumbX(POverviewWindowView(Self)^) then
    begin
      StepOverviewHorizontalScroll(-30, POverviewWindowView(Self)^);
      PlaySoundEffect(9);
      StartOverviewHorizontalScroll(2, @POverviewWindowView(Self)^);
    end
    else if X > GetOverviewHorizontalThumbX(POverviewWindowView(Self)^) + 15 then
    begin
      StepOverviewHorizontalScroll(30, POverviewWindowView(Self)^);
      PlaySoundEffect(9);
      StartOverviewHorizontalScroll(3, @POverviewWindowView(Self)^);
    end
    else
    begin
      POverviewWindowView(Self)^.HorizontalThumbGrabX := X - GetOverviewHorizontalThumbX(POverviewWindowView(Self)^);
      PlaySoundEffect(9);
      POverviewWindowView(Self)^.ActiveControl := 13;
    end;
  end
  else if HitTestOverviewControl(X, Y, 16, POverviewWindowView(Self)^) <> 0 then
  begin
    POverviewWindowView(Self)^.ActiveControl := 16;
    PlaySoundEffect(9);
  end
  else if HitTestOverviewControl(X, Y, 17, POverviewWindowView(Self)^) <> 0 then
  begin
    POverviewWindowView(Self)^.ActiveControl := 17;
    PlaySoundEffect(9);
  end
  else if HitTestOverviewControl(X, Y, 18, POverviewWindowView(Self)^) <> 0 then
  begin
    POverviewWindowView(Self)^.ActiveControl := 18;
    PlaySoundEffect(9);
  end
  else if HitTestOverviewControl(X, Y, 19, POverviewWindowView(Self)^) <> 0 then
  begin
    POverviewWindowView(Self)^.ActiveControl := 19;
    PlaySoundEffect(9);
  end
  else if HitTestOverviewControl(X, Y, 20, POverviewWindowView(Self)^) <> 0 then
  begin
    POverviewWindowView(Self)^.ActiveControl := 20;
    PlaySoundEffect(9);
  end
  else if HitTestOverviewControl(X, Y, 21, POverviewWindowView(Self)^) <> 0 then
  begin
    SourceHandle := TBitmap(POverviewWindowView(Self)^.PressedMenuAtlas).Canvas.Handle;
    DestinationHandle := TImage(POverviewWindowView(Self)^.MenuImage).Canvas.Handle;
    WinProcs.BitBlt(DestinationHandle,
            POverviewWindowView(Self)^.LayoutControlBounds^[POverviewWindowView(Self)^.LayoutIndex, 21].Left,
            POverviewWindowView(Self)^.LayoutControlBounds^[POverviewWindowView(Self)^.LayoutIndex, 21].Top,
            POverviewWindowView(Self)^.LayoutControlBounds^[POverviewWindowView(Self)^.LayoutIndex, 21].Right -
    POverviewWindowView(Self)^.LayoutControlBounds^[POverviewWindowView(Self)^.LayoutIndex, 21].Left,
            POverviewWindowView(Self)^.LayoutControlBounds^[POverviewWindowView(Self)^.LayoutIndex, 21].Bottom -
    POverviewWindowView(Self)^.LayoutControlBounds^[POverviewWindowView(Self)^.LayoutIndex, 21].Top + 1,
            SourceHandle,
            POverviewWindowView(Self)^.LayoutControlBounds^[POverviewWindowView(Self)^.LayoutIndex, 21].Left -
    POverviewWindowView(Self)^.LayoutControlBounds^[POverviewWindowView(Self)^.LayoutIndex, 16].Left,
            0, SRCCOPY);
    DrawOverviewCloseCaption(POverviewWindowView(Self)^);
    POverviewWindowView(Self)^.ActiveControl := 21;
    TControl(POverviewWindowView(Self)^.MenuImage).Refresh;
    PlaySoundEffect(8);
  end;""",
    ("TStartform", "BildMouseMove"): (
        r"""  if Shift = [ssLeft] then
    if UIBASE.HandleSliderMouseMove(X, Y, Obj, TerrainSetting2Slider) or UIBASE.HandleSliderMouseMove(X, Y, Obj,
      TerrainSetting1Slider) or
       UIBASE.HandleSliderMouseMove(X, Y, Obj, OpponentCountSlider) or UIBASE.HandleSliderMouseMove(X, Y, Obj,
         TerrainIterationsSlider) or
       UIBASE.HandleSliderMouseMove(X, Y, Obj, EconomyLevelSlider) then
      TControl(@Obj^).Refresh;"""
    ),
    ('TInfobox2', 'InfoimageMouseDown'): r"""  for ButtonIndex := 0 to 8 do
    if (PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[ButtonIndex].Visible <> 0) and
      PointInInfoBoxButton(X, Y, ButtonIndex) then
    begin
      DrawInfoBoxPressedButton(ButtonIndex, PInfoBoxState(Self)^);
      Infoimage.Refresh;
      PlaySoundEffect(8);
      PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[ButtonIndex].Pressed := 1;
    end;
""",
    ("THauptschirm", "FormClose"): "\n".join(
        f"  CloseObjects[{index}].Free;" for index in range(_MAIN_FORM_CLOSE_OBJECT_COUNT)
    ) + "\n  Action := caFree;",
    ("THintergrund", "FormClose"): "\n".join(
        f"  ShutdownObjects[{index}].Free;" for index in range(_SHUTDOWN_OBJECT_COUNT)
    ) + "\n  Action := caFree;",
    ("TCreditform", "BildMouseDown"): r"""  if OPTIONEN.PControlDispatchView(@CreditCornerCloseButton)^.HandleMouseDown(X, Y,
    Bild) or
     OPTIONEN.PControlDispatchView(@CreditCloseButton)^.HandleMouseDown(X, Y,
    Bild) then
    Bild.Refresh;""",
    ("TCreditform", "BildMouseUp"): r"""  if OPTIONEN.PControlDispatchView(@CreditCornerCloseButton)^.HandleMouseUp(X, Y,
    Bild) or
     OPTIONEN.PControlDispatchView(@CreditCloseButton)^.HandleMouseUp(X, Y,
    Bild) then
    Bild.Refresh;""",
    ("TCreditform", "FormClose"): "  Action := caFree;",
    ("TLadenForm", "FormClose"): "  Action := caFree;",
    ("TPauseform", "PausebildClick"): '  ClosePauseWindow(@PByteValue(Self)^);',
    ("TDateimenue", "FormHide"): r"""  UIBASE.TBitmapList(FileListState).Destroy;
  TObject(PPointerSlot(@MAP.FileMenuState.BackgroundBitmapPtr)^).Free;
  DATEN.RestoreWindowEnabledStates;""",
    ("TDateimenue", "FormKeyDown"): r"""{$IFDEF ENGLISH}
  if UIBASE.HandleTextInputKeyDown(Key, Byte(Shift), Dateimenuebild, MAP.FileMenuState.BackgroundBitmapPtr,
    FileNameInput) then
    TImage(Dateimenuebild).Refresh
  else if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      27, 32:
        begin
          Hide;
          SCHIRM.ResumeMainAnimationTimer;
        end;
      13:
        begin
          FileNameInput.Focused := 1;
          PMenuControlDispatchView(@FileNameInput)
            ^.RestoreBackground(Dateimenuebild, @MAP.FileMenuState.BackgroundBitmapPtr);
          PMenuControlDispatchView(@FileNameInput)^.Draw(Dateimenuebild);
        end;
      76: LoadSelectedFileMenuGame(PFileMenuControlView(Pointer(Self))^);
      83: ActivateFileMenuSave(PFileMenuControlView(Pointer(Self))^);
      81:
        begin
          Hide;
          TForm(MAP.EndFormPtr).Show;
        end;
      68: DeleteSelectedMapFile(PFileMenuControlView(Pointer(Self))^);
      78: DATEN.ReturnToStartMenu;
      38:
        with PFileMenuControlView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.Scroll do
          if Integer(SelectedRowIndex) > 1 then
          begin
            Dec(SelectedRowIndex);
            if Integer(SelectedRowIndex) < FirstVisibleRow then Dec(FirstVisibleRow);
            PMenuControlDispatchView(@List[0])^.Draw(PMenuImageView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.Image);
          end;
      40:
        with PFileMenuControlView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.Scroll do
          if Integer(SelectedRowIndex) < RowCount then
          begin
            Inc(SelectedRowIndex);
            if FirstVisibleRow + UIBASE.PBitmapList(@List[0])^.VisibleCapacity <=
              Integer(SelectedRowIndex) then Inc(FirstVisibleRow);
            PMenuControlDispatchView(@List[0])^.Draw(PMenuImageView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.Image);
          end;
    end
  else if (Shift = [ssAlt]) and (Key = 115) then
  begin
    Key := 255;
    Hide;
    SCHIRM.ResumeMainAnimationTimer;
  end;
  TImage(Dateimenuebild).Refresh;
{$ELSE}
  if UIBASE.HandleTextInputKeyDown(Key, Byte(Shift), Dateimenuebild, MAP.FileMenuState.BackgroundBitmapPtr,
    FileNameInput) then
    TImage(Dateimenuebild).Refresh
  else if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      27, 32:
        begin
          Hide;
          SCHIRM.ResumeMainAnimationTimer;
        end;
      13:
        begin
          FileNameInput.Focused := 1;
          PMenuControlDispatchView(@FileNameInput)
            ^.RestoreBackground(Dateimenuebild, @MAP.FileMenuState.BackgroundBitmapPtr);
          PMenuControlDispatchView(@FileNameInput)^.Draw(Dateimenuebild);
        end;
      76: LoadSelectedFileMenuGame(PFileMenuControlView(Pointer(Self))^);
      83: ActivateFileMenuSave(PFileMenuControlView(Pointer(Self))^);
      81:
        begin
          Hide;
          TForm(MAP.EndFormPtr).Show;
        end;
      78: DATEN.ReturnToStartMenu;
      38:
        with PFileMenuControlView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.Scroll do
          if Integer(SelectedRowIndex) > 1 then
          begin
            Dec(SelectedRowIndex);
            if Integer(SelectedRowIndex) < FirstVisibleRow then Dec(FirstVisibleRow);
            PMenuControlDispatchView(@List[0])^.Draw(PMenuImageView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.Image);
          end;
      40:
        with PFileMenuControlView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.Scroll do
          if Integer(SelectedRowIndex) < RowCount then
          begin
            Inc(SelectedRowIndex);
            if FirstVisibleRow + UIBASE.PBitmapList(@List[0])^.VisibleCapacity <=
              Integer(SelectedRowIndex) then Inc(FirstVisibleRow);
            PMenuControlDispatchView(@List[0])^.Draw(PMenuImageView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.Image);
          end;
    end
  else if (Shift = [ssAlt]) and (Key = 115) then
  begin
    Key := 255;
    Hide;
    SCHIRM.ResumeMainAnimationTimer;
  end;
  TImage(Dateimenuebild).Refresh;
{$ENDIF}""",
    ("TDateimenue", "DateimenuebildMouseDown"): r"""{$IFDEF ENGLISH}
  if Button = mbLeft then
    if IsFileMenuRegionHit(X, Y, $1) then
    begin
      MAP.FileMenuState.PressedRegion := $1;
      DrawPressedFileMenuButton($1, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(8);
    end
    else if IsFileMenuRegionHit(X, Y, 20) then
    begin
      MAP.FileMenuState.PressedRegion := 20;
      DrawPressedFileMenuButton(19, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(8);
    end
    else if IsFileMenuRegionHit(X, Y, 22) then
    begin
      MAP.FileMenuState.PressedRegion := 22;
      DrawPressedFileMenuButton(21, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(8);
    end
    else if IsFileMenuRegionHit(X, Y, 18) then
    begin
      MAP.FileMenuState.PressedRegion := 18;
      DrawPressedFileMenuButton(17, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(8);
    end
    else if IsFileMenuRegionHit(X, Y, $9) then
    begin
      MAP.FileMenuState.PressedRegion := $9;
      DrawPressedFileMenuButton($8, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(8);
    end
    else if IsFileMenuRegionHit(X, Y, 11) then
    begin
      MAP.FileMenuState.PressedRegion := 11;
      DrawPressedFileMenuButton(10, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(8);
    end
    else if IsFileMenuRegionHit(X, Y, 14) then
    begin
      MAP.FileMenuState.PressedRegion := 14;
      DrawPressedFileMenuButton(13, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(8);
    end
    else if IsFileMenuRegionHit(X, Y, 16) then
    begin
      MAP.FileMenuState.PressedRegion := 16;
      DrawPressedFileMenuButton(15, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(8);
    end
    else if IsFileMenuRegionHit(X, Y, 2) then
    begin
      MAP.FileMenuState.PressedRegion := 2;
      WinProcs.GetCursorPos(TPoint(MAP.WindowDragOffset));
      TPoint(MAP.WindowDragOffset).X := TPoint(MAP.WindowDragOffset).X -
        TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Left;
      TPoint(MAP.WindowDragOffset).Y := TPoint(MAP.WindowDragOffset).Y -
        TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Top;
      TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).ClientHeight := 16;
    end;
  if UIBASE.PBitmapList(@FileListState)^.HandlePointerEvent(X, Y, Byte(Shift),
    Dateimenuebild)
    or UIBASE.HandleTextInputPointer(X, Y, Dateimenuebild, MAP.FileMenuState.BackgroundBitmapPtr,
      FileNameInput)
    or UIBASE.PBitmapButton(@FileListDownButton)^.HandleMouseDown(X, Y,
      Dateimenuebild)
    or UIBASE.PBitmapButton(@FileListUpButton)^.HandleMouseDown(X, Y,
      Dateimenuebild) then
    TImage(Dateimenuebild).Refresh;
{$ELSE}
  if Button = mbLeft then
    if IsFileMenuRegionHit(X, Y, $1) then
    begin
      MAP.FileMenuState.PressedRegion := $1;
      DrawPressedFileMenuButton($1, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(8);
    end
    else if IsFileMenuRegionHit(X, Y, 18) then
    begin
      MAP.FileMenuState.PressedRegion := 18;
      DrawPressedFileMenuButton(17, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(8);
    end
    else if IsFileMenuRegionHit(X, Y, 20) then
    begin
      MAP.FileMenuState.PressedRegion := 20;
      DrawPressedFileMenuButton(19, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(8);
    end
    else if IsFileMenuRegionHit(X, Y, 16) then
    begin
      MAP.FileMenuState.PressedRegion := 16;
      DrawPressedFileMenuButton(15, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(8);
    end
    else if IsFileMenuRegionHit(X, Y, $9) then
    begin
      MAP.FileMenuState.PressedRegion := $9;
      DrawPressedFileMenuButton($8, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(8);
    end
    else if IsFileMenuRegionHit(X, Y, 11) then
    begin
      MAP.FileMenuState.PressedRegion := 11;
      DrawPressedFileMenuButton(10, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(8);
    end
    else if IsFileMenuRegionHit(X, Y, 14) then
    begin
      MAP.FileMenuState.PressedRegion := 14;
      DrawPressedFileMenuButton(13, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(8);
    end
    else if IsFileMenuRegionHit(X, Y, 2) then
    begin
      MAP.FileMenuState.PressedRegion := 2;
      WinProcs.GetCursorPos(TPoint(MAP.WindowDragOffset));
      TPoint(MAP.WindowDragOffset).X := TPoint(MAP.WindowDragOffset).X -
        TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Left;
      TPoint(MAP.WindowDragOffset).Y := TPoint(MAP.WindowDragOffset).Y -
        TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Top;
      TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).ClientHeight := 16;
    end;
  if UIBASE.PBitmapList(@FileListState)^.HandlePointerEvent(X, Y, Byte(Shift),
    Dateimenuebild)
    or UIBASE.HandleTextInputPointer(X, Y, Dateimenuebild, MAP.FileMenuState.BackgroundBitmapPtr,
      FileNameInput)
    or UIBASE.PBitmapButton(@FileListDownButton)^.HandleMouseDown(X, Y,
      Dateimenuebild)
    or UIBASE.PBitmapButton(@FileListUpButton)^.HandleMouseDown(X, Y,
      Dateimenuebild) then
    TImage(Dateimenuebild).Refresh;
{$ENDIF}""",
    ("TDateimenue", "DateimenuebildMouseUp"): r"""{$IFDEF ENGLISH}
  if Button = mbLeft then
  begin
    if MAP.FileMenuState.PressedRegion = $1 then
    begin
      RestoreFileMenuButton($1, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(10);
      if IsFileMenuRegionHit(X, Y, $1) then
      begin
        TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Hide;
        SCHIRM.ResumeMainAnimationTimer;
      end;
    end
    else if MAP.FileMenuState.PressedRegion = 20 then
    begin
      RestoreFileMenuButton(19, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(10);
      if IsFileMenuRegionHit(X, Y, 20) then
      begin
        TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Hide;
        SCHIRM.ResumeMainAnimationTimer;
      end;
    end
    else if MAP.FileMenuState.PressedRegion = 22 then
    begin
      RestoreFileMenuButton(21, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(10);
      if IsFileMenuRegionHit(X, Y, 22) then
      begin
        TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Hide;
        SCHIRM.ResumeMainAnimationTimer;
      end;
    end
    else if MAP.FileMenuState.PressedRegion = 18 then
    begin
      RestoreFileMenuButton(17, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(10);
      if IsFileMenuRegionHit(X, Y, 18) then
      begin
        TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Hide;
        TForm(MAP.EndFormPtr).Show;
      end;
    end
    else if MAP.FileMenuState.PressedRegion = $9 then
    begin
      RestoreFileMenuButton($8, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(10);
      if IsFileMenuRegionHit(X, Y, $9) then LoadSelectedFileMenuGame(PFileMenuControlView(Pointer(Self))^);
      MAP.FileMenuState.NameEntryAction := 0;
    end
    else if MAP.FileMenuState.PressedRegion = 11 then
    begin
      RestoreFileMenuButton(10, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(10);
      if IsFileMenuRegionHit(X, Y, 11) then ActivateFileMenuSave(PFileMenuControlView(Pointer(Self))^);
      MAP.FileMenuState.NameEntryAction := 1;
    end
    else if MAP.FileMenuState.PressedRegion = 14 then
    begin
      RestoreFileMenuButton(13, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(10);
      if IsFileMenuRegionHit(X, Y, 14) then DeleteSelectedMapFile(PFileMenuControlView(Pointer(Self))^);
    end
    else if MAP.FileMenuState.PressedRegion = 16 then
    begin
      RestoreFileMenuButton(15, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(10);
      if IsFileMenuRegionHit(X, Y, 16) then DATEN.ReturnToStartMenu;
    end
    else if MAP.FileMenuState.PressedRegion = 2 then
      TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).ClientHeight :=
        PFileMenuBoundsRows(@FileEndMenuBoundsBytes[$0])^[0].Bottom + 1;
    MAP.FileMenuState.PressedRegion := 0;
  end;
  if UIBASE.PBitmapButton(@FileListDownButton)^.HandleMouseUp(X, Y,
    Dateimenuebild)
    or UIBASE.PBitmapButton(@FileListUpButton)^.HandleMouseUp(X, Y,
      Dateimenuebild)
      then
    TImage(Dateimenuebild).Refresh;
{$ELSE}
  if Button = mbLeft then
  begin
    if MAP.FileMenuState.PressedRegion = $1 then
    begin
      RestoreFileMenuButton($1, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(10);
      if IsFileMenuRegionHit(X, Y, $1) then
      begin
        TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Hide;
        SCHIRM.ResumeMainAnimationTimer;
      end;
    end
    else if MAP.FileMenuState.PressedRegion = 18 then
    begin
      RestoreFileMenuButton(17, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(10);
      if IsFileMenuRegionHit(X, Y, 18) then
      begin
        TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Hide;
        SCHIRM.ResumeMainAnimationTimer;
      end;
    end
    else if MAP.FileMenuState.PressedRegion = 20 then
    begin
      RestoreFileMenuButton(19, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(10);
      if IsFileMenuRegionHit(X, Y, 20) then
      begin
        TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Hide;
        SCHIRM.ResumeMainAnimationTimer;
      end;
    end
    else if MAP.FileMenuState.PressedRegion = 16 then
    begin
      RestoreFileMenuButton(15, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(10);
      if IsFileMenuRegionHit(X, Y, 16) then
      begin
        TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Hide;
        TForm(MAP.EndFormPtr).Show;
      end;
    end
    else if MAP.FileMenuState.PressedRegion = $9 then
    begin
      RestoreFileMenuButton($8, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(10);
      if IsFileMenuRegionHit(X, Y, $9) then LoadSelectedFileMenuGame(PFileMenuControlView(Pointer(Self))^);
      MAP.FileMenuState.NameEntryAction := 0;
    end
    else if MAP.FileMenuState.PressedRegion = 11 then
    begin
      RestoreFileMenuButton(10, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(10);
      if IsFileMenuRegionHit(X, Y, 11) then ActivateFileMenuSave(PFileMenuControlView(Pointer(Self))^);
      MAP.FileMenuState.NameEntryAction := 1;
    end
    else if MAP.FileMenuState.PressedRegion = 14 then
    begin
      RestoreFileMenuButton(13, @PByteValue(Pointer(Self))^);
      TImage(Dateimenuebild).Refresh;
      SOUND.PlaySoundEffect(10);
      if IsFileMenuRegionHit(X, Y, 14) then DATEN.ReturnToStartMenu;
    end
    else if MAP.FileMenuState.PressedRegion = 2 then
      TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).ClientHeight :=
        PFileMenuBoundsRows(@DataVal.FileEndMenuBoundsBytes[$0])^[0].Bottom + 1;
    MAP.FileMenuState.PressedRegion := 0;
  end;
  if UIBASE.PBitmapButton(@FileListDownButton)^.HandleMouseUp(X, Y,
    Dateimenuebild)
    or UIBASE.PBitmapButton(@FileListUpButton)^.HandleMouseUp(X, Y,
      Dateimenuebild)
      then
    TImage(Dateimenuebild).Refresh;
{$ENDIF}""",
    ("TDateimenue", "EditierfensterKeyDown"): r"""  if Key = 13 then begin
    if MAP.FileMenuState.NameEntryAction = 1 then
      ActivateFileMenuSave(PFileMenuControlView(Pointer(Self))^)
    else if MAP.FileMenuState.NameEntryAction = 0 then
      LoadSelectedFileMenuGame(PFileMenuControlView(Pointer(Self))^);
    Key := 255;
  end;""",
    ("TPauseform", "FormKeyDown"): '  ClosePauseWindow(@PByteValue(Self)^);',
    ("TPauseform", "FormClose"): "  Action := caFree;",
    ("TOptionenform", "FormClose"): "  Action := caFree;",
    ("TGeldmenuform", "MenuImageMouseMove"): "",
    ("THauptschirm", "ButtonImageClick"): "  HandleModeButtonClick;",
    ("THauptschirm", "InselboxOkbuttonClick"): "",
    ("THauptschirm", "GlobalboxOkbuttonClick"): "",
    ("TFernseher", "tvleiimageMouseMove"): r"""  if PTVDragStateView(Self)^.Dragging <> 0 then
    if ssLeft in Shift then
    begin
      WinProcs.GetCursorPos(PTVDragStateView(Self)^.Cursor);
      Left := Integer(MinInt32(LongInt(Integer(MAP.DisplayWidth) - Width),
        MaxInt32(0, LongInt(PTVDragStateView(Self)^.Cursor.X - PTVDragStateView(Self)^.Anchor.X))));
      Top := Integer(MinInt32(LongInt(Integer(MAP.DisplayHeight) - Height),
        MaxInt32(0, LongInt(PTVDragStateView(Self)^.Cursor.Y - PTVDragStateView(Self)^.Anchor.Y))));
    end;""",
    ("TFernseher", "FormHide"): r"""  if MAP.NewsVideoPlaying <> 0 then StopMonitorVideo;
  ActivateWaveMixer;
  SetWaveOutputVolume(MAP.WaveEffectsVolume);""",
    ("TFernseher", "tvimageMouseDown"): '  HandleMonitorImageMouseDown(X, Y);',
    ("TFernseher", "tvimageMouseUp"): '  HandleMonitorImageMouseUp(X, Y);',
    ("TFernseher", "tvleiimageMouseDown"): r"""  PTVDragStateView(Self)^.Dragging := 0;
  if (X >= 16) and (X <= PTVDragStateView(Self)^.WindowWidth) and (Y >= 0) and (Y < 16) then
  begin
    PTVDragStateView(Self)^.Dragging := 1;
    WinProcs.GetCursorPos(PTVDragStateView(Self)^.Anchor);
    PTVDragStateView(Self)^.Anchor.X := PTVDragStateView(Self)^.Anchor.X - PTVDragStateView(Self)^.WindowLeft;
    PTVDragStateView(Self)^.Anchor.Y := PTVDragStateView(Self)^.Anchor.Y - PTVDragStateView(Self)^.WindowTop;
    if PTVDragStateView(Self)^.Collapsed = 0 then
    begin
      PTVDragStateView(Self)^.ExpandedHeight := PTVDragStateView(Self)^.WindowHeight;
      Height := 16;
    end;
    PTVDragStateView(Self)^.Collapsed := Byte(ssDouble in Shift);
  end
  else
    HandleMonitorTitleMouseDown(X, Y);""",
    ("TFernseher", "tvleiimageMouseUp"): r"""  if PTVDragStateView(Self)^.Dragging <> 0 then
  begin
    if PTVDragStateView(Self)^.Collapsed = 0 then
      Height := PTVDragStateView(Self)^.ExpandedHeight;
  end
  else
    HandleMonitorTitleMouseUp(X, Y);""",
    ("TFernseher", "FormShow"): "",
    ("TFernseher", "FormKeyDown"): r"""  if (Shift = []) or (Shift = [ssShift]) then
  begin
    case Key of
      27, 32:
        begin
          StopTV;
          CloseNewsMonitor;
        end;
      37:
        begin
          StopTV;
          if Integer(MAP.SelectedNewsIndex) > 0 then
            Dec(MAP.SelectedNewsIndex)
          else
            MAP.SelectedNewsIndex := 0;
          Playback.Phase := 3;
          DrawNewsEntry(MAP.SelectedNewsIndex);
          SOUND.PlaySoundEffect(9);
        end;
      39:
        begin
          StopTV;
          if Integer(MAP.SelectedNewsIndex) < Integer(MAP.LatestNewsSlotIndex) then
            Inc(MAP.SelectedNewsIndex)
          else
            MAP.SelectedNewsIndex := MAP.LatestNewsSlotIndex;
          Playback.Phase := 3;
          DrawNewsEntry(MAP.SelectedNewsIndex);
          SOUND.PlaySoundEffect(9);
        end;
      13:
        begin
          StopTV;
          if MAP.NewsCenterOnEvent = 1 then
          begin
            MAP.NewsCenterOnEvent := 0;
            DrawNewsEntry(MAP.SelectedNewsIndex);
            SCHIRM.RecenterMainMapViewport(Queue^[MAP.SelectedNewsIndex].PreviousViewportX, Queue^[MAP.SelectedNewsIndex]
              .PreviousViewportY,
              @SCHIRM.TMainWindowStateView(MAP.MainScreenFormPtr^));
            TControl(SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild).Refresh;
            SOUND.PlaySoundEffect(9);
          end
          else
          begin
            MAP.NewsCenterOnEvent := 1;
            DrawNewsEntry(MAP.SelectedNewsIndex);
            SCHIRM.RecenterMainMapViewport(Queue^[MAP.SelectedNewsIndex].EventX, Queue^[MAP.SelectedNewsIndex].EventY,
              @SCHIRM.TMainWindowStateView(MAP.MainScreenFormPtr^));
            TControl(SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild).Refresh;
            SOUND.PlaySoundEffect(9);
          end;
        end;
    end;
  end
  else if Shift = [ssAlt] then
    if Key = 115 then
    begin
      Key := 255;
      CloseNewsMonitor;
    end;""",
    ("TStartform", "SprachButtonClick"): "",
    ("TStartform", "FormKeyDown"): r"""begin
  if (Shift = [ssAlt]) and (Key = 115) then begin
    Key := 255;
    GFX.ReleaseGameResources;
    Application.Terminate;
  end
  else if UIBASE.HandleTextInputKeyDown(Key, Byte(Shift), Obj, StartBackgroundBitmap, GameTitleInput) then
    TControl(@Obj^).Refresh;
end;""",
    ("TKompassform", "FormKeyDown"): '  SCHIRM.THauptschirm(@MAP.MainScreenFormPtr^).FormKeyDown(Sender, Key, Shift);',
    ("TStartform", "MaperstButtonClick"): r"""begin
  Self.Hide;
  PTimerTagView(PBackgroundFormView(BackgroundFormPtr)^.StartupTimer)^.Tag := 700;
  TTimer(PBackgroundFormView(BackgroundFormPtr)^.StartupTimer).Interval := 1;
  TTimer(PBackgroundFormView(BackgroundFormPtr)^.StartupTimer).Enabled := True;
end;""",
    ("TStartform", "BildMouseUp"): r"""  if
    UIBASE.HandleSliderMouseUp(X, Y, Obj, TerrainSetting2Slider) or UIBASE.HandleSliderMouseUp(X, Y, Obj,
      TerrainSetting1Slider) or UIBASE.HandleSliderMouseUp(X, Y, Obj, OpponentCountSlider) or
      UIBASE.HandleSliderMouseUp(X, Y, Obj, EconomyLevelSlider) or UIBASE.HandleSliderMouseUp(X, Y, Obj,
        TerrainIterationsSlider) or StartGameButton.HandleMouseUp(X, Y, Obj) or
      AuxiliaryButton.HandleMouseUp(X, Y, Obj) or ScenarioModeButton.HandleMouseUp(X, Y, Obj) or
        LoadGameButton.HandleMouseUp(X, Y, Obj) or
      ExitButton.HandleMouseUp(X, Y, Obj)
  then
    TControl(@Obj^).Refresh;""",
    ('TSchlussform', 'FormKeyDown'): '  FinishEndingMovie(PEndingWindowView(Self)^);',
    ('TSchlussform', 'Panel1Click'): '  FinishEndingMovie(PEndingWindowView(Self)^);',
    ("TStartform", "BildMouseDown"): r"""{$IFDEF ENGLISH}
  if ssLeft in Shift then
  if
    UIBASE.HandleSliderMouseDown(X, Y, Obj, TerrainSetting2Slider) or UIBASE.HandleSliderMouseDown(X, Y, Obj,
      TerrainSetting1Slider) or
      UIBASE.HandleSliderMouseDown(X, Y, Obj, OpponentCountSlider) or
      UIBASE.HandleSliderMouseDown(X, Y, Obj, EconomyLevelSlider) or UIBASE.HandleSliderMouseDown(X, Y, Obj,
        TerrainIterationsSlider) or
        StartGameButton.HandleMouseDown(X, Y, Obj) or
      AuxiliaryButton.HandleMouseDown(X, Y, Obj) or ScenarioModeButton.HandleMouseDown(X, Y, Obj) or
        LoadGameButton.HandleMouseDown(X, Y, Obj) or
      ExitButton.HandleMouseDown(X, Y, Obj) or UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, Mode2Toggle) or
        UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, Mode0Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, Mode1Toggle) or UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj,
        YellowToggle) or UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, OrangeToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, RedToggle) or UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj,
        PurpleToggle) or UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, PinkToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, CyanToggle) or UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj,
        BlueToggle) or UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, GreenToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, Scenario1Toggle) or UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj,
        Scenario2Toggle) or UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, Scenario3Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, Scenario4Toggle) or UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj,
        Scenario5Toggle) or UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, Scenario6Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, Scenario8Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, Scenario9Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, Scenario10Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, Scenario11Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, Scenario12Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, Scenario13Toggle) or
      UIBASE.HandleTextInputPointer(X, Y, Obj, StartBackgroundBitmap, GameTitleInput)
  then
    TControl(@Obj^).Refresh;
{$ELSE}
  if ssLeft in Shift then
  if
    UIBASE.HandleSliderMouseDown(X, Y, Obj, TerrainSetting2Slider) or UIBASE.HandleSliderMouseDown(X, Y, Obj,
      TerrainSetting1Slider) or UIBASE.HandleSliderMouseDown(X, Y, Obj, OpponentCountSlider) or
      UIBASE.HandleSliderMouseDown(X, Y, Obj, EconomyLevelSlider) or UIBASE.HandleSliderMouseDown(X, Y, Obj,
        TerrainIterationsSlider) or StartGameButton.HandleMouseDown(X, Y, Obj) or
      AuxiliaryButton.HandleMouseDown(X, Y, Obj) or ScenarioModeButton.HandleMouseDown(X, Y, Obj) or
        LoadGameButton.HandleMouseDown(X, Y, Obj) or
      ExitButton.HandleMouseDown(X, Y, Obj) or UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, Mode2Toggle) or
        UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, Mode0Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, Mode1Toggle) or UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, YellowToggle)
        or UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, OrangeToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, RedToggle) or UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, PurpleToggle)
        or UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, PinkToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, CyanToggle) or UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, BlueToggle) or
        UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, GreenToggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, Scenario1Toggle) or UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj,
        Scenario2Toggle) or UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, Scenario3Toggle) or
      UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, Scenario4Toggle) or UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj,
        Scenario5Toggle) or UIBASE.SelectBitmapToggleAtPoint(X, Y, Obj, Scenario6Toggle) or
      UIBASE.HandleTextInputPointer(X, Y, Obj, StartBackgroundBitmap, GameTitleInput)
  then
    TControl(@Obj^).Refresh;
{$ENDIF}""",
    ("TOptionenform", "FormShow"): "",
    ("TOptionenform", "bildMouseUp"): r"""  if
    CloseButton.HandleMouseUp(X, Y, Pointer(bild)) or
    DoneButton.HandleMouseUp(X, Y, Pointer(bild)) or
    ScoresButton.HandleMouseUp(X, Y, Pointer(bild)) or
      CreditsButton.HandleMouseUp(X, Y, Pointer(bild)) or
    UIBASE.HandleSliderMouseUp(X, Y, Pointer(bild), MidiVolumeSlider) or
    UIBASE.HandleSliderMouseUp(X, Y, Pointer(bild), WaveVolumeSlider) or
      UIBASE.HandleSliderMouseUp(X, Y, Pointer(bild), NewsVolumeSlider) or
    UIBASE.HandleSliderMouseUp(X, Y, Pointer(bild), GameSpeedSlider)
  then
    bild.Refresh
  else if (Drag.Active <> 0) and (Drag.Latched = 0) then
    Height := Drag.SavedHeight;""",
    ("TOptionenform", "bildMouseMove"): r"""  if
    UIBASE.HandleSliderMouseMove(X, Y, Pointer(bild), MidiVolumeSlider) or
    UIBASE.HandleSliderMouseMove(X, Y, Pointer(bild), WaveVolumeSlider) or
      UIBASE.HandleSliderMouseMove(X, Y, Pointer(bild), NewsVolumeSlider) or
    UIBASE.HandleSliderMouseMove(X, Y, Pointer(bild), GameSpeedSlider)
  then
    bild.Refresh
  else if Drag.Active <> 0 then
    if ssLeft in Shift then begin
      GetCursorPos(PPoint(@Drag.CurrentX)^);
      Left := GFX.MinInt32(Integer(MAP.DisplayWidth) - Width,
        GFX.MaxInt32(0, Drag.CurrentX - Drag.OriginX));
      Top := GFX.MinInt32(Integer(MAP.DisplayHeight) - Height,
        GFX.MaxInt32(0, Drag.CurrentY - Drag.OriginY));
    end;""",
    ("TOptionenform", "bildMouseDown"): r"""  Drag.Active := 0;
  if
    CloseButton.HandleMouseDown(X, Y, Pointer(bild)) or
    DoneButton.HandleMouseDown(X, Y, Pointer(bild)) or
    ScoresButton.HandleMouseDown(X, Y, Pointer(bild)) or
      CreditsButton.HandleMouseDown(X, Y, Pointer(bild)) or
    Boolean(UIBASE.ToggleSelectionAtPoint(X, Y, Pointer(bild), MusicEnabledToggle)) or
    Boolean(UIBASE.ToggleSelectionAtPoint(X, Y, Pointer(bild), Track1EnabledToggle)) or
        Boolean(UIBASE.ToggleSelectionAtPoint(X, Y, Pointer(bild), Track2EnabledToggle)) or
    Boolean(UIBASE.ToggleSelectionAtPoint(X, Y, Pointer(bild), Track3EnabledToggle)) or
    Boolean(UIBASE.ToggleSelectionAtPoint(X, Y, Pointer(bild), Track4EnabledToggle)) or
        Boolean(UIBASE.ToggleSelectionAtPoint(X, Y, Pointer(bild), Track5EnabledToggle)) or
    Boolean(UIBASE.ToggleSelectionAtPoint(X, Y, Pointer(bild), Track6EnabledToggle)) or
    Boolean(UIBASE.ToggleSelectionAtPoint(X, Y, Pointer(bild), Track7EnabledToggle)) or
        UIBASE.SelectBitmapToggleAtPoint(X, Y, Pointer(bild), Track1SelectionToggle) or
    UIBASE.SelectBitmapToggleAtPoint(X, Y, Pointer(bild), Track2SelectionToggle) or
    UIBASE.SelectBitmapToggleAtPoint(X, Y, Pointer(bild), Track3SelectionToggle) or
        UIBASE.SelectBitmapToggleAtPoint(X, Y, Pointer(bild), Track4SelectionToggle) or
    UIBASE.SelectBitmapToggleAtPoint(X, Y, Pointer(bild), Track5SelectionToggle) or
    UIBASE.SelectBitmapToggleAtPoint(X, Y, Pointer(bild), Track6SelectionToggle) or
        UIBASE.SelectBitmapToggleAtPoint(X, Y, Pointer(bild), Track7SelectionToggle) or
    UIBASE.HandleSliderMouseDown(X, Y, Pointer(bild), MidiVolumeSlider) or
    Boolean(UIBASE.ToggleSelectionAtPoint(X, Y, Pointer(bild), SoundEffectsEnabledToggle)) or
        UIBASE.HandleSliderMouseDown(X, Y, Pointer(bild), WaveVolumeSlider) or
    Boolean(UIBASE.ToggleSelectionAtPoint(X, Y, Pointer(bild), NewsAudioEnabledToggle)) or
    UIBASE.HandleSliderMouseDown(X, Y, Pointer(bild), NewsVolumeSlider) or
        Boolean(UIBASE.ToggleSelectionAtPoint(X, Y, Pointer(bild), NewsCategory0EnabledToggle)) or
    Boolean(UIBASE.ToggleSelectionAtPoint(X, Y, Pointer(bild), NewsCategory1EnabledToggle)) or
    Boolean(UIBASE.ToggleSelectionAtPoint(X, Y, Pointer(bild), NewsCategory2EnabledToggle)) or
        Boolean(UIBASE.ToggleSelectionAtPoint(X, Y, Pointer(bild), NewsCategory3EnabledToggle)) or
    Boolean(UIBASE.ToggleSelectionAtPoint(X, Y, Pointer(bild), AutoFinanceDisplayToggle)) or
    Boolean(UIBASE.ToggleSelectionAtPoint(X, Y, Pointer(bild), AuctionStartPromptToggle)) or
        Boolean(UIBASE.ToggleSelectionAtPoint(X, Y, Pointer(bild), ContextHintsEnabledToggle)) or
    Boolean(UIBASE.ToggleSelectionAtPoint(X, Y, Pointer(bild), AnimationsEnabledToggle)) or
    UIBASE.HandleSliderMouseDown(X, Y, Pointer(bild), GameSpeedSlider) or
        Boolean(UIBASE.ToggleSelectionAtPoint(X, Y, Pointer(bild), DifficultyLinkedToggle)) or
    UIBASE.SelectBitmapToggleAtPoint(X, Y, Pointer(bild), OwnershipOverlayToggle) or
    UIBASE.SelectBitmapToggleAtPoint(X, Y, Pointer(bild), DamageOverlayToggle) or
        UIBASE.SelectBitmapToggleAtPoint(X, Y, Pointer(bild), NoOverlayToggle)
  then
    bild.Refresh
  else if (X >= 16) and (X <= Width) and (Y >= 0) and (Y < 16) then begin
    Drag.Active := 1;
    GetCursorPos(PPoint(@Drag.OriginX)^);
    Drag.OriginX := Drag.OriginX - Left;
    Drag.OriginY := Drag.OriginY - Top;
    if Drag.Latched = 0 then begin
      Drag.SavedHeight := Height;
      Height := 16;
    end;
    Drag.Latched := Ord(ssDouble in Shift);
  end;""",
    ("TOptionenform", "FormKeyDown"): r"""  if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      27, 13: CloseButton.Activate;
      32: CreditsButton.Activate;
      84: ScoresButton.Activate;
      77: UIBASE.ToggleBitmapSelection(Pointer(bild), MusicEnabledToggle);
      49: UIBASE.ToggleBitmapSelection(Pointer(bild), Track1EnabledToggle);
      50: UIBASE.ToggleBitmapSelection(Pointer(bild), Track2EnabledToggle);
      51: UIBASE.ToggleBitmapSelection(Pointer(bild), Track3EnabledToggle);
      52: UIBASE.ToggleBitmapSelection(Pointer(bild), Track4EnabledToggle);
      53: UIBASE.ToggleBitmapSelection(Pointer(bild), Track5EnabledToggle);
      54: UIBASE.ToggleBitmapSelection(Pointer(bild), Track6EnabledToggle);
      55: UIBASE.ToggleBitmapSelection(Pointer(bild), Track7EnabledToggle);
      97: UIBASE.SelectBitmapToggle(Pointer(bild), Track1SelectionToggle);
      98: UIBASE.SelectBitmapToggle(Pointer(bild), Track2SelectionToggle);
      99: UIBASE.SelectBitmapToggle(Pointer(bild), Track3SelectionToggle);
      100: UIBASE.SelectBitmapToggle(Pointer(bild), Track4SelectionToggle);
      101: UIBASE.SelectBitmapToggle(Pointer(bild), Track5SelectionToggle);
      102: UIBASE.SelectBitmapToggle(Pointer(bild), Track6SelectionToggle);
      103: UIBASE.SelectBitmapToggle(Pointer(bild), Track7SelectionToggle);
      37: begin
        MidiVolumeSlider.Value := GFX.MaxInt32(MidiVolumeSlider.Value - 1, MidiVolumeSlider.Minimum);
        MidiVolumeSlider.Activate;
        MidiVolumeSlider.Draw(Pointer(bild));
      end;
      39: begin
        MidiVolumeSlider.Value := GFX.MinInt32(MidiVolumeSlider.Value + 1, MidiVolumeSlider.Maximum);
        MidiVolumeSlider.Activate;
        MidiVolumeSlider.Draw(Pointer(bild));
      end;
      71: UIBASE.ToggleBitmapSelection(Pointer(bild), SoundEffectsEnabledToggle);
      83: UIBASE.ToggleBitmapSelection(Pointer(bild), NewsAudioEnabledToggle);
      112: UIBASE.ToggleBitmapSelection(Pointer(bild), NewsCategory0EnabledToggle);
      113: UIBASE.ToggleBitmapSelection(Pointer(bild), NewsCategory1EnabledToggle);
      114: UIBASE.ToggleBitmapSelection(Pointer(bild), NewsCategory2EnabledToggle);
      115: UIBASE.ToggleBitmapSelection(Pointer(bild), NewsCategory3EnabledToggle);
      116: UIBASE.SelectBitmapToggle(Pointer(bild), OwnershipOverlayToggle);
      117: UIBASE.SelectBitmapToggle(Pointer(bild), DamageOverlayToggle);
      118: UIBASE.SelectBitmapToggle(Pointer(bild), NoOverlayToggle);
      120: UIBASE.ToggleBitmapSelection(Pointer(bild), AutoFinanceDisplayToggle);
      121: UIBASE.ToggleBitmapSelection(Pointer(bild), AuctionStartPromptToggle);
      122: UIBASE.ToggleBitmapSelection(Pointer(bild), ContextHintsEnabledToggle);
      123: UIBASE.ToggleBitmapSelection(Pointer(bild), AnimationsEnabledToggle);
      189, 109: begin
        GameSpeedSlider.Value := GFX.MaxInt32(GameSpeedSlider.Value - 1, GameSpeedSlider.Minimum);
        GameSpeedSlider.Activate;
        GameSpeedSlider.Draw(Pointer(bild));
      end;
      187, 107: begin
        GameSpeedSlider.Value := GFX.MinInt32(GameSpeedSlider.Value + 1, GameSpeedSlider.Maximum);
        GameSpeedSlider.Activate;
        GameSpeedSlider.Draw(Pointer(bild));
      end;
      75: UIBASE.ToggleBitmapSelection(Pointer(bild), DifficultyLinkedToggle);
    end
  else if Shift = [ssCtrl] then
    case Key of
      37: begin
        WaveVolumeSlider.Value := GFX.MaxInt32(WaveVolumeSlider.Value - 1, WaveVolumeSlider.Minimum);
        WaveVolumeSlider.Activate;
        WaveVolumeSlider.Draw(Pointer(bild));
      end;
      39: begin
        WaveVolumeSlider.Value := GFX.MinInt32(WaveVolumeSlider.Value + 1, WaveVolumeSlider.Maximum);
        WaveVolumeSlider.Activate;
        WaveVolumeSlider.Draw(Pointer(bild));
      end;
    end
  else if Shift = [ssAlt] then
    case Key of
      37: begin
        NewsVolumeSlider.Value := GFX.MaxInt32(NewsVolumeSlider.Value - 1,
          NewsVolumeSlider.Minimum);
        NewsVolumeSlider.Activate;
        NewsVolumeSlider.Draw(Pointer(bild));
      end;
      39: begin
        NewsVolumeSlider.Value := GFX.MinInt32(NewsVolumeSlider.Value + 1,
          NewsVolumeSlider.Maximum);
        NewsVolumeSlider.Activate;
        NewsVolumeSlider.Draw(Pointer(bild));
      end;
      115: begin
        Key := 255;
        CloseButton.Activate;
      end;
    end;
  bild.Refresh;""",
    ("THauptschirm", "KleinbildMouseDown"): "  if PMainMinimizeControlView(Self)^.MinimizeButton.HandleMouseDown(X, Y, PMainMinimizeControlView(Self)^.MinimizeImage) then\n    TControl(PMainMinimizeControlView(Self)^.MinimizeImage).Refresh;",
    ("TOptionenform", "FormHide"): "",
    ("THauptschirm", "InfoboxGlobalbuttonClick"): '  GlobalInfoButtonHook(Pointer(Self)^);',
    ("THauptschirm", "InfoboxOKButtonClick"): '  HideMainInfoBox(Pointer(Self)^);',
    ("THauptschirm", "InfoboxInselbuttonClick"): '  HideMainInfoBox(Pointer(Self)^);\n  IslandInfoButtonHook(Pointer(Self)^);',
    ("THauptschirm", "CloseButtonDblClick"): '  if PEndMenuQuitStateView(MAP.EndFormPtr)^.QuitInProgress = 0 then\n    TForm(MAP.EndFormPtr).Show;',
    ("THauptschirm", "MinimizeButtonClick"): "  Application.Minimize;",
    ("THintergrund", "FormCreate"): "  Application.OnActivate := AppOnActivate;",
    ("THintergrund", "FormActivate"): "  AppOnActivate(Sender);",
    ("THintergrund", "backgroundimageClick"): "  FilmPanelClick(Sender);",
    ('TKompassform', 'BildMouseDown'): r"""  Drag.Active := 0;
  if
    UIBASE.SelectBitmapToggleAtPoint(X, Y, Pointer(Bild), ModeButtons[0]) or
    UIBASE.SelectBitmapToggleAtPoint(X, Y, Pointer(Bild), ModeButtons[1]) or
    UIBASE.SelectBitmapToggleAtPoint(X, Y, Pointer(Bild), ModeButtons[2]) or
    UIBASE.SelectBitmapToggleAtPoint(X, Y, Pointer(Bild), ModeButtons[3]) or
    UIBASE.PBitmapButton(@CollapseButton)^.HandleMouseDown(X, Y, Pointer(Bild)) then
    Bild.Refresh
  else
  if (X >= 16) and (X <= Width) and (Y >= 0) and (Y < 16) then
  begin
    Drag.Active := 1;
    GetCursorPos(PPoint(@Drag.OriginX)^);
    Drag.OriginX := Drag.OriginX - Left;
    Drag.OriginY := Drag.OriginY - Top;
    if Drag.Latched = 0 then
    begin
      Drag.SavedHeight := Height;
      Height := 16;
    end;
    Drag.Latched := Ord(ssDouble in Shift);
  end;
""",
    ('TLadenForm', 'BildMouseDown'): r"""  if UIBASE.PBitmapListCallView(@Selector)^.HandlePointerEvent(X,Y,Byte(Shift),Pointer(Bild))
     or UIBASE.PBitmapButton(@CancelButton)^.HandleMouseDown(X,Y,Pointer(Bild))
     or UIBASE.PBitmapButton(@LoadButton)^.HandleMouseDown(X,Y,Pointer(Bild))
     or UIBASE.PBitmapButton(@DownButton)^.HandleMouseDown(X,Y,Pointer(Bild))
     or UIBASE.PBitmapButton(@UpButton)^.HandleMouseDown(X,Y,Pointer(Bild)) then
    Bild.Refresh;
""",
    ('TLadenForm', 'BildMouseUp'): r"""  if UIBASE.PBitmapButton(@LoadButton)^.HandleMouseUp(X,Y,Pointer(Bild))
     or UIBASE.PBitmapButton(@CancelButton)^.HandleMouseUp(X,Y,Pointer(Bild))
     or UIBASE.PBitmapButton(@DownButton)^.HandleMouseUp(X,Y,Pointer(Bild))
     or UIBASE.PBitmapButton(@UpButton)^.HandleMouseUp(X,Y,Pointer(Bild)) then
    Bild.Refresh;
""",
    ('TKompassform', 'BildMouseUp'): r"""  if UIBASE.PBitmapButton(@CollapseButton)^.HandleMouseUp(X, Y, Pointer(Bild)) then
    Bild.Refresh
  else
  if (Drag.Active <> 0) and (Drag.Latched = 0) then
    Height := Drag.SavedHeight;
""",
    ('TKompassform', 'BildMouseMove'): r"""  if (DragView^.Dragging <> 0) and (ssLeft in Shift) then
  begin
    GetCursorPos(DragView^.ScreenCursor);
    Left := MinInt32(Integer(MAP.DisplayWidth) - Width,
      MaxInt32(0, DragView^.ScreenCursor.X - DragView^.PointerOffset.X));
    Top := MinInt32(Integer(MAP.DisplayHeight) - Height,
      MaxInt32(0, DragView^.ScreenCursor.Y - DragView^.PointerOffset.Y));
  end;
""",
    ('TInfobox2', 'InfoimageMouseUp'): r"""  for ButtonIndex := 0 to 8 do
    if (PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[ButtonIndex].Visible <> 0) and
      (PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[ButtonIndex].Pressed <> 0) then
    begin
      DrawInfoBoxReleasedButton(ButtonIndex, PInfoBoxState(Self)^);
      Infoimage.Refresh;
      PlaySoundEffect(10);
      if PointInInfoBoxButton(X, Y, ButtonIndex) then
        DispatchInfoBoxAction(ButtonIndex, PInfoBoxState(Self)^);
      PInfoBoxButtonTable(MAP.InfoBoxTables.Buttons)^[ButtonIndex].Pressed := 0;
    end;
""",
    ('TInfobox2', 'FormKeyDown'): r"""  if MONITOR.TFernseher(MAP.MonitorFormPtr).Visible then
  begin
    MONITOR.TFernseher(MAP.MonitorFormPtr).FormKeyDown(Sender, Key, Shift);
  end
  else if (RawShift = 0) or (RawShift = 1) then
  begin
    case Key of
      13, 27: HideInfoBox(@PInfoBoxState(Self)^);
    end;
  end
  else if RawShift = 2 then
  begin
    if Key = 115 then
    begin
      Key := 255;
      HideInfoBox(@PInfoBoxState(Self)^);
    end;
  end;
""",
}


_RECOVERED_NOTIFICATION_METHODS: set[tuple[str, str]] = {
    ("THauptschirm", "InselboxOkbuttonClick"),
    ("THauptschirm", "GlobalboxOkbuttonClick"),
    ("THauptschirm", "InfoboxGlobalbuttonClick"),
    ("TFernseher", "FormShow"),
    ("TStartform", "MaperstButtonClick"),
    ("TStartform", "SprachButtonClick"),
    ("TOptionenform", "FormShow"),
    ("TOptionenform", "FormHide"),
}


def _impl_header(cls: str, method: str, params: str | None) -> str:
    """The whole `procedure Class.Method(...);` header, wrapped to fit one line.

    The class prefix is what pushes a published handler's implementation header
    past DCC's limit while its interface declaration still fits:
    `TUebersichtsmap2.UeberschriftbildMouseDown` reached 127 characters.
    `wrap_decl` breaks it at its parameter boundaries, and a parameter-list break
    is whitespace to DCC, so the compiled bytes do not change.
    """
    decl = f"{cls}.{method};" if not params else f"{cls}.{method}({params});"
    return wrap_decl(f"procedure {decl}")




# Native published-field order and spelling can differ from DFM object metadata.
_FORM_FIELD_ORDER = {'Thighscoreform': ('Bild',),
 'THintergrund': ('FilmMediaPlayer', 'backgroundimage', 'Timer1', 'MusikMediaPlayer', 'FilmPanel'),
 'THauptschirm': ('Ueberschriftbild',
                  'ButtonImage',
                  'Hauptbild',
                  'NSScrollbild',
                  'WOScrollbild',
                  'AnimationsTimer',
                  'InfoImage',
                  'Statusimage',
                  'eckimage',
                  'CloseBild',
                  'Kleinbild'),
 'TAuktionsform': ('AuktionsImage', 'Timer1', 'Timer2', 'Timer3', 'leiste', 'knopfimage'),
 'TSchlussform': ('Bild', 'Panel1', 'Filmplayer', 'Timer1', 'MusikPlayer', 'Image1')}
_FORM_STATE_TAIL_BYTES = {'THintergrund': 2,
 'TDummyForm': 4,
 'TBaumenue': 127,
 'TEndeform': 1,
 'THauptschirm': 876,
 'TCreditform': 568,
 'TKompassform': 1446,
 'TLadenForm': 1149,
 'TInfobox2': 103,
 'TDateimenue': 864,
 'THelpform': 5,
 'TPauseform': 4,
 'TWasNunForm': 297,
 'Thighscoreform': 2829,
 'TFernseher': 12,
 'TStartform': 61,
 'TOptionenform': 0,
 'TSchlussform': 3578,
 'TGeldmenuform': 1575,
 'Tumenuform': 1528}


def class_block(
    classes: tuple[str, ...],
    fields: dict[str, tuple[tuple[str, str], ...]],
    methods: dict[str, tuple[str, ...]],
    handlers: dict[str, dict[str, str]],
) -> tuple[str, str]:
    """`type` declarations and method stubs for *classes*, used by units and by the DPR.

    Unrecovered methods remain stubs. A method with no known event binding is
    declared bare; Delphi 1 rejects an empty parameter list. AppOnActivate is
    bound programmatically by FormCreate, not by the form stream.
    """
    fields = dict(fields)
    for cls, order in _FORM_FIELD_ORDER.items():
        rank = {name.lower(): index for index, name in enumerate(order)}
        spelling = {name.lower(): name for name in order}
        ordered = sorted(fields.get(cls, ()), key=lambda item: rank.get(item[0].lower(), len(rank)))
        fields[cls] = tuple((spelling.get(name.lower(), name), kind) for name, kind in ordered)
    decls: list[str] = []
    stubs = ""
    for cls in classes:
        decls.append(f"  {cls} = class(TForm)")
        if cls == "TStartform":
            # Native field RTTI puts Bild at 0x17c; private state follows the component.
            decls.extend([
                "  published",
                "    Bild: TImage;",
                "  private",
                "    { Observed private fields; original field names are unresolved. }",
                "    SliderDecreaseBitmap: Graphics.TBitmap;",
                "    SliderIncreaseBitmap: Graphics.TBitmap;",
                "    SliderDecreasePressedBitmap: Graphics.TBitmap;",
                "    SliderIncreasePressedBitmap: Graphics.TBitmap;",
                "    SliderThumbBitmap: Graphics.TBitmap;",
                "    SliderTrackBitmap: Graphics.TBitmap;",
                "    ButtonBitmap: Graphics.TBitmap;",
                "    ButtonPressedBitmap: Graphics.TBitmap;",
                "    ModeToggleBitmap: Graphics.TBitmap;",
                "    ModeToggleSelectedBitmap: Graphics.TBitmap;",
                "{$IFDEF ENGLISH}",
                "    ScenarioToggleBitmap: Graphics.TBitmap;",
                "    ScenarioToggleSelectedBitmap: Graphics.TBitmap;",
                "{$ENDIF}",
                "    YellowToggleBitmap: Graphics.TBitmap;",
                "    OrangeToggleBitmap: Graphics.TBitmap;",
                "    RedToggleBitmap: Graphics.TBitmap;",
                "    PurpleToggleBitmap: Graphics.TBitmap;",
                "    PinkToggleBitmap: Graphics.TBitmap;",
                "    CyanToggleBitmap: Graphics.TBitmap;",
                "    BlueToggleBitmap: Graphics.TBitmap;",
                "    GreenToggleBitmap: Graphics.TBitmap;",
                "    YellowToggleSelectedBitmap: Graphics.TBitmap;",
                "    OrangeToggleSelectedBitmap: Graphics.TBitmap;",
                "    RedToggleSelectedBitmap: Graphics.TBitmap;",
                "    PurpleToggleSelectedBitmap: Graphics.TBitmap;",
                "    PinkToggleSelectedBitmap: Graphics.TBitmap;",
                "    CyanToggleSelectedBitmap: Graphics.TBitmap;",
                "    BlueToggleSelectedBitmap: Graphics.TBitmap;",
                "    GreenToggleSelectedBitmap: Graphics.TBitmap;",
                '    TerrainSetting1Slider: TStartTerrainSetting1Slider;',
                '    TerrainSetting2Slider: TStartTerrainSetting2Slider;',
                '    OpponentCountSlider: TStartOpponentCountSlider;',
                '    TerrainIterationsSlider: TStartTerrainIterationsSlider;',
                '    StartGameButton: TStartGameButton;',
                '    ScenarioModeButton: TStartScenarioModeButton;',
                '    LoadGameButton: TStartLoadButton;',
                '    ExitButton: TStartExitButton;',
                "    FullWidthLabel: DATEN.TLabelCallbacks;",
                "    UpperLeftLabel: DATEN.TLabelCallbacks;",
                "    FirstCreditNameLabel: DATEN.TLabelCallbacks;",
                "    SecondCreditNameLabel: DATEN.TLabelCallbacks;",
                "    ThirdCreditNameLabel: DATEN.TLabelCallbacks;",
                "    SecondaryWideLabel: DATEN.TLabelCallbacks;",
                "    OpponentCountRowMiddleLabel: DATEN.TLabelCallbacks;",
                "    OpponentCountLabel: DATEN.TLabelCallbacks;",
                "    TerrainPresetRowLeftLabel: DATEN.TLabelCallbacks;",
                "    TerrainPresetRowCenterLabel: DATEN.TLabelCallbacks;",
                "    TerrainPresetRowRightLabel: DATEN.TLabelCallbacks;",
                "    TerrainPresetColumnLeftLabel: DATEN.TLabelCallbacks;",
                "    TerrainPresetColumnCenterLabel: DATEN.TLabelCallbacks;",
                "    TerrainPresetColumnRightLabel: DATEN.TLabelCallbacks;",
                "    RiverCountLeftLabel: DATEN.TLabelCallbacks;",
                "    RiverCountCenterLabel: DATEN.TLabelCallbacks;",
                "    RiverCountRightLabel: DATEN.TLabelCallbacks;",
                "    OpponentCountLeftLabel: DATEN.TLabelCallbacks;",
                "    ColorRowLeftLabel: DATEN.TLabelCallbacks;",
                "    GameTitleRowLeftLabel: DATEN.TLabelCallbacks;",
                "    GameTitleRowRightLabel: DATEN.TLabelCallbacks;",
                "    ColorRowCenterLabel: DATEN.TLabelCallbacks;",
                "    ColorRowRightLabel: DATEN.TLabelCallbacks;",
                '    Mode0Toggle: TStartMode0Toggle;',
                '    Mode2Toggle: TStartMode2Toggle;',
                '    Mode1Toggle: TStartMode1Toggle;',
                '    YellowToggle: TStartYellowToggle;',
                '    OrangeToggle: TStartOrangeToggle;',
                '    RedToggle: TStartRedToggle;',
                '    PurpleToggle: TStartPurpleToggle;',
                '    PinkToggle: TStartPinkToggle;',
                '    CyanToggle: TStartCyanToggle;',
                '    BlueToggle: TStartBlueToggle;',
                '    GreenToggle: TStartGreenToggle;',
                "    ScenarioDescriptionLabel: DATEN.TLabelCallbacks;",
                '    Scenario1Toggle: TStartScenario1Toggle;',
                '    Scenario2Toggle: TStartScenario2Toggle;',
                '    Scenario3Toggle: TStartScenario3Toggle;',
                '    Scenario4Toggle: TStartScenario4Toggle;',
                '    Scenario5Toggle: TStartScenario5Toggle;',
                '    Scenario6Toggle: TStartScenario6Toggle;',
                r"""{$IFDEF ENGLISH}
    Scenario8Toggle:TStartScenario8Toggle;
    Scenario9Toggle:TStartScenario9Toggle;
    Scenario10Toggle:TStartScenario10Toggle;
    Scenario11Toggle:TStartScenario11Toggle;
    Scenario12Toggle:TStartScenario12Toggle;
    Scenario13Toggle:TStartScenario13Toggle;
{$ENDIF}
    AuxiliaryButton: TStartAuxiliaryButton;""",
                '    StartBackgroundBitmap: Graphics.TBitmap;',
                '    GameTitleInput: DATEN.TTextInputCallbacks;',
                '    EconomyLevelSlider: TStartEconomyLevelSlider;',
            ])
            decls.append("  published")
            decls.extend(
                f"    {field_name}: {field_cls};"
                for field_name, field_cls in fields.get(cls, ()) if field_name.lower() != "bild"
            )
            published_open = True
        elif cls == "TOptionenform":
            decls.extend([
                "  published",
                "    bild: TImage;",
                "  private",
                "    Drag: TOptionsDragState;",
                "    BackgroundBitmap: TBitmap;",
                "    ToggleBitmap: TBitmap;",
                "    ToggleSelectedBitmap: TBitmap;",
                "    SelectionBitmap: TBitmap;",
                "    SelectedSelectionBitmap: TBitmap;",
                "    SmallButtonBitmap: TBitmap;",
                "    SmallButtonPressedBitmap: TBitmap;",
                "    ButtonBitmap: TBitmap;",
                "    ButtonPressedBitmap: TBitmap;",
                "    SliderDecreaseBitmap: TBitmap;",
                "    SliderDecreasePressedBitmap: TBitmap;",
                "    SliderIncreaseBitmap: TBitmap;",
                "    SliderIncreasePressedBitmap: TBitmap;",
                "    SliderThumbBitmap: TBitmap;",
                "    SliderTrackBitmap: TBitmap;",
                "    CloseButton: TOptionsCloseButton;",
                "    DoneButton: TOptionsDoneButton;",
                "    ScoresButton: TOptionsScoresButton;",
                "    CreditsButton: TOptionsCreditsButton;",
                "    MusicEnabledToggle: TOptionsMusicEnabledToggle;",
                "    Track1EnabledToggle: TOptionsTrack1EnabledToggle;",
                "    Track2EnabledToggle: TOptionsTrack2EnabledToggle;",
                "    Track3EnabledToggle: TOptionsTrack3EnabledToggle;",
                "    Track4EnabledToggle: TOptionsTrack4EnabledToggle;",
                "    Track5EnabledToggle: TOptionsTrack5EnabledToggle;",
                "    Track6EnabledToggle: TOptionsTrack6EnabledToggle;",
                "    Track7EnabledToggle: TOptionsTrack7EnabledToggle;",
                "    Track1SelectionToggle: TOptionsTrack1SelectionToggle;",
                "    Track2SelectionToggle: TOptionsTrack2SelectionToggle;",
                "    Track3SelectionToggle: TOptionsTrack3SelectionToggle;",
                "    Track4SelectionToggle: TOptionsTrack4SelectionToggle;",
                "    Track5SelectionToggle: TOptionsTrack5SelectionToggle;",
                "    Track6SelectionToggle: TOptionsTrack6SelectionToggle;",
                "    Track7SelectionToggle: TOptionsTrack7SelectionToggle;",
                "    MidiVolumeSlider: TOptionsMidiVolumeSlider;",
                "    SoundEffectsEnabledToggle: TOptionsSoundEffectsEnabledToggle;",
                "    WaveVolumeSlider: TOptionsWaveVolumeSlider;",
                "    NewsAudioEnabledToggle: TOptionsNewsAudioEnabledToggle;",
                "    NewsVolumeSlider: TOptionsNewsVolumeSlider;",
                "    NewsCategory0EnabledToggle: TOptionsNewsCategory0EnabledToggle;",
                "    NewsCategory1EnabledToggle: TOptionsNewsCategory1EnabledToggle;",
                "    NewsCategory2EnabledToggle: TOptionsNewsCategory2EnabledToggle;",
                "    NewsCategory3EnabledToggle: TOptionsNewsCategory3EnabledToggle;",
                "    AutoFinanceDisplayToggle: TOptionsAutoFinanceDisplayToggle;",
                "    AuctionStartPromptToggle: TOptionsAuctionStartPromptToggle;",
                "    ContextHintsEnabledToggle: TOptionsContextHintsEnabledToggle;",
                "    AnimationsEnabledToggle: TOptionsAnimationsEnabledToggle;",
                "    GameSpeedSlider: TOptionsGameSpeedSlider;",
                "    DifficultyLinkedToggle: TOptionsDifficultyLinkedToggle;",
                "    HeaderLabel: UIBASE.TTextLabel;",
                "    MusicVolumeLabel: UIBASE.TTextLabel;",
                "    WaveVolumeLabel: UIBASE.TTextLabel;",
                "    NewsVolumeLabel: UIBASE.TTextLabel;",
                "    GameSpeedLabel: UIBASE.TTextLabel;",
                "    NewsCategoryLabel: UIBASE.TTextLabel;",
                "    OverlayLabel: UIBASE.TTextLabel;",
                "    AutomaticActionsLabel: UIBASE.TTextLabel;",
                "    OwnershipOverlayToggle: TOptionsOwnershipOverlayToggle;",
                "    DamageOverlayToggle: TOptionsDamageOverlayToggle;",
                "    NoOverlayToggle: TOptionsNoOverlayToggle;",
                "  public",
                "    procedure ShowOptionsWindow;",
                "    procedure CloseOptionsWindow;",
                "    procedure LoadOptionsText;",
                "    procedure InitializeOptionsWindow;",
                "    procedure ReleaseOptionsBitmaps;",
                "  published",
            ])
            decls.extend(
                f"    {field_name}: {field_cls};"
                for field_name, field_cls in fields.get(cls, ()) if field_name.lower() != "bild"
            )
            published_open = True
        else:
            decls.extend(
                f"    {field_name}: {field_cls};"
                for field_name, field_cls in fields.get(cls, ())
            )
            published_open = False
        if cls == "TUebersichtsmap2":
            decls.extend(("  private", '    State: TOverviewFormState;'))
        if cls == "TInfobox2" and not fields.get(cls):
            decls.append("    Infoimage: TImage;")
        class_methods = methods.get(cls, ())
        if cls == "THauptschirm":
            decls.extend([
                "  private",
                "    { Observed private references; original field names and subclasses are unresolved. }",
                f"    CloseObjects: array[0..{_MAIN_FORM_CLOSE_OBJECT_COUNT - 1}] of TObject;",
            ])
        if cls == "TBaumenue":
            decls.extend(("  public", "    { Called by menu handlers and other units when the build menu must collapse. }", "    procedure CollapseBuildMenu;"))
        tail = _FORM_STATE_TAIL_BYTES.get(cls, 0)
        if cls == "TStartform":
            tail = 0  # EconomyLevelSlider now accounts for the remaining storage.
        if cls == "TKompassform":
            decls.extend(("  private",
                          "    Bitmaps: array[0..8] of Graphics.TBitmap;",
                          '    ModeButtons: array[0..3] of UIBASE.TBitmapToggle;',
                          "    CollapseButton: array[0..277] of Byte;",
                          "    Drag: TCompassDragState;",
                          "  public",
                          "    { GFX calls this receiver helper too. }",
                          "    procedure InitializeCompass;"))
            published_open = False
        elif cls == "TLadenForm":
            decls.extend(("  private",
                          '    Selector: TLoaderMapList;',
                          "    UpButton, DownButton, LoadButton, CancelButton: array[0..277] of Byte;",
                          "    BackgroundBitmap: Graphics.TBitmap;",
                          "  public",
                          "    { START calls this receiver helper too. }",
                          "    procedure InitializeMapLoader;"))
            published_open = False
        elif cls == "TInfobox2":
            decls.extend(("  private",
                          "    InfoUseStoredScreenPosition: Byte;",
                          "    InfoRowVisibilityMasks: Pointer;",
                          "    InfoTextRows: PInfoBoxTextRowLayouts;",
                          "    InfoWidthRef, InfoHeightRef: PIntegerValue;",
                          "    InfoTextPairs: PInfoBoxRowTextPairs;",
                          "    InfoTextAlignments: PInfoBoxTextAlignments;",
                          "    InfoLabels: PInfoBoxTerrainLabels;",
                          "    InfoStoredHeight, InfoStoredWidth: Integer;",
                          "    InfoKind, InfoTerrain, InfoTerrainGroup, InfoDisplayMode, InfoUnreadDisplayByte, InfoRate: Byte;",
                          "    InfoMoney: LongInt;",
                          "    InfoUnreadAfterMoney: array[0..3] of Byte;",
                          "    InfoCapacity: Integer;",
                          "    InfoUnreadBeforePlacement: Byte;",
                          "    InfoSpecial: PInfoBoxPlacementView;",
                          "    InfoBuilding: PInfoBoxBuildingView;",
                          "    InfoRegion: PInfoBoxRegionView;",
                          "    InfoBitmaps: array[0..8] of Graphics.TBitmap;",
                          "    InfoPackedMapPoint: LongInt;",
                          "    InfoBoxActive: Byte;"))
            published_open = False
        elif cls == "TDateimenue":
            decls.extend(("  private",
                          "    FileNameInput: UIBASE.TTextInput;",
                          "    FileListState: TFileListSelectionView;",
                          "    FileListUpButton, FileListDownButton: UIBASE.TBitmapButton;"))
            published_open = False
        elif cls == "THelpform":
            decls.extend(("  private",
                          "    HintBitmap: TBitmap;",
                          "    HintKind: ShortInt;"))
            published_open = False
        elif cls == "TPauseform":
            decls.extend(("  private", "    PauseBitmap: TBitmap;"))
            published_open = False
        elif cls == "TWasNunForm":
            decls.extend(("  private",
                          "    ProgressPercent: Word;",
                          "    ProgressMessageText: string;",
                          "    ProgressMessageBuffer, ProgressBackgroundBitmap: Pointer;",
                          "    ProgressPercentBaseBitmap, ProgressPercentOverlayBitmap: TBitmap;",
                          "    ProgressIndicator: TProgressIndicatorPrefix;",
                          "    ProgressIndicatorPercent: LongInt;"))
            published_open = False
        elif cls == "TCreditform":
            decls.extend(("  private",
                          "    CreditBackgroundBitmap, CreditButtonBitmap, CreditPressedButtonBitmap: Graphics.TBitmap;",
                          "    CreditCloseButton, CreditCornerCloseButton: TCreditCloseButton;"))
            published_open = False
        elif cls == "TGeldmenuform":
            decls.extend(("  private",
                          "    FinanceViewMode: Byte;",
                          "    FinanceWindowLabels: PFinanceWindowLabels;",
                          "    FinanceCloseLabelBank: PFinanceCloseLabelView;",
                          "    FinanceAccountValues: TFinanceAccountValues;",
                          "    FinancePressedButton: Byte;",
                          "    FinanceDragOffset, FinanceDragPosition: WinTypes.TPoint;",
                          "    FinanceSavedMainMenuItemIndex: Byte;",
                          "    FinanceBitmaps: array[0..14] of Graphics.TBitmap;",
                          "    FinanceHistoryGraphs: PFinanceHistoryTable;",
                          "    FinanceMenuButton: TFinanceMenuButton;",
                          "    FinancePrimaryCaption, FinanceSecondaryCaption, FinanceValueCaption: DATEN.TLabelCallbacks;",
                          "    FinanceItemBounds: PFinanceByteIndexedItemBounds;",
                          "    FinanceTitleDoubleClick: Byte;",
                          "    FinanceValueToggle: TFinanceValueToggle;"))
            published_open = False
        elif cls == "TBaumenue":
            decls.extend(("  private",
                          "    { TBuildMenuHit exposes the named fields over this same storage. }",
                          f"    PrivateStateStorage: array[0..{tail - 1}] of Byte;"))
            published_open = False
        elif cls == "THintergrund":
            decls.extend(("  private", "    LoadMapFlag: Byte;", "    ScenarioModeFlag: Boolean;"))
            published_open = False
        elif tail:
            if cls == "TSchlussform":
                decls.extend(("  private",
                              "    DispatchPrefix: array[0..15] of Byte;",
                              '    SummaryButtons: array[1..5] of TEndingSummaryButtonView;',
                              f"    UnrecoveredState: array[0..{tail - 1406 - 1}] of Byte;"))
            else:
                decls.extend(("  private",
                              "    { shortcut: opaque private storage; name fields as accesses are recovered. }"))
                if cls == "Thighscoreform":
                    decls.extend(("{$IFDEF ENGLISH}", "    UnrecoveredState: array[0..4520] of Byte;",
                                  "{$ELSE}", f"    UnrecoveredState: array[0..{tail - 1}] of Byte;", "{$ENDIF}"))
                else:
                    decls.append(f"    UnrecoveredState: array[0..{tail - 1}] of Byte;")
            published_open = False
        class_handlers = dict(handlers.get(cls, {}))
        if cls == "TInfobox2" and "InfoimageMouseDown" in class_methods:
            class_handlers["InfoimageMouseDown"] = "OnMouseDown"
        for method in class_methods:
            if (cls, method) in _RECOVERED_NOTIFICATION_METHODS and event_for(class_handlers, method) is None:
                class_handlers[method] = "OnClick"
        if cls == "TDateimenue" and "EditierfensterKeyDown" in class_methods:
            class_handlers["EditierfensterKeyDown"] = "OnKeyDown"
        if cls == "THintergrund" and "AppOnActivate" in class_methods:
            class_handlers["AppOnActivate"] = "OnActivate"
        if cls == "THauptschirm" and "MinimizeButtonClick" in class_methods:
            class_handlers["MinimizeButtonClick"] = "OnClick"
        if class_methods:
            if not published_open:
                decls.append("  published")
            for method in class_methods:
                event = event_for(class_handlers, method)
                params = (
                    _EVENT_SIGNATURES.get(event, _DEFAULT_SIGNATURE) if event else None
                )
                params = _RECOVERED_METHOD_PARAMS.get((cls, method), params)
                decl = (
                    f"procedure {method};"
                    if not params
                    else f"procedure {method}({params});"
                )
                decls.extend(wrap_decl(decl, indent="    ").split("\n"))
        decls.append("  end;")
        for method in class_methods:
            event = event_for(class_handlers, method)
            params = _EVENT_SIGNATURES.get(event) if event else None
            params = _RECOVERED_METHOD_PARAMS.get((cls, method), params)
            decl = _impl_header(cls, method, params)
            statements = _RECOVERED_METHOD_BODIES.get((cls, method), "")
            if cls in ("TStartform", "TOptionenform"):
                view = 'PStartImageView' if cls == "TStartform" else "PThing"
                statements = re.sub(r"\bObj\b", f"{view}(Bild)", statements)
                statements = "\n".join(line.replace(" or ", " or\n      ")
                                         if len(line) > 120 else line
                                         for line in statements.splitlines())
            statements = f"{statements}\n" if statements else ""
            locals_decl = _RECOVERED_METHOD_LOCALS.get((cls, method), "")
            nested = _NESTED_FREE_DECLARATIONS.get((cls, method), ())
            if nested:
                nested_rows = [row for row in _RECOVERED_FREE_BODIES.get(segment_of_class(cls), [])
                               if row[0] in nested]
                if len(nested_rows) != len(nested):
                    raise ValueError(f"Missing nested definition for {cls}.{method}")
                locals_decl += "".join(r"""
{$F-}
""" + body + r"""
{$F+}
"""
                                       for _decl, body, _note in nested_rows)
            stubs += f"\n{decl}\n{locals_decl}begin\n{statements}end;\n"

        if cls == "TBaumenue":
            body = _RECOVERED_METHOD_BODIES[(cls, "CollapseBuildMenu")]
            stubs += f"\nprocedure TBaumenue.CollapseBuildMenu;\nbegin\n{body}\nend;\n"
    return r"""
type
""" + "\n".join(decls) + "\n", stubs


def dpr_classes() -> tuple[str, ...]:
    """Segment 0's form classes: they belong in the program file, not a unit."""
    return tuple(UNITS[0][1])


#: Units whose interface declares typed views `absolute DataVal.Cell<offset>`
#: (tools/gen_data.py UNIT_VIEWS), so DataVal moves to their interface uses.
_DATAVAL_VIEW_UNITS = {18, 19, 20}


SEGMENT4_FORM_UNITS = (
    ('SCHIRM', 'THauptschirm', 'Schirm', 0x3334),
    ('ENDE', 'TEndeform', 'Ende', 0x10000),
)


def segment4_unit_for(symbol: str, addresses: dict[str, int]) -> str:
    address = native_definition_order(symbol, addresses)
    return next(name for name, _cls, _identifier, end in SEGMENT4_FORM_UNITS if address < end)


SEGMENT5_FORM_UNITS = (
    ('AUKTION', 'TAuktionsform', 'Auktion', 0x2900),
    ('SABOTAGE', 'TSabowin', 'Sabotage', 0x10000),
)


def segment5_unit_for(symbol: str, addresses: dict[str, int]) -> str:
    address = native_definition_order(symbol, addresses)
    return next(name for name, _cls, _identifier, end in SEGMENT5_FORM_UNITS if address < end)


SEGMENT7_FORM_UNITS = (
    ('INFOBOXU', 'TInfobox2', 'Infoboxu', 0x28BF),
    ('KOMPASS', 'TKompassform', 'Kompass', 0x3578),
    ('LADEN', 'TLadenForm', 'Laden', 0x10000),
)


def segment7_unit_for(symbol: str, addresses: dict[str, int]) -> str:
    address = native_definition_order(symbol, addresses)
    return next(name for name, _cls, _identifier, end in SEGMENT7_FORM_UNITS if address < end)


def segment7_types(name: str, measured: str) -> str:
    loader_buttons, tail = measured.split('  TCompassSouthToggle =', 1)
    compass, tail = tail.split('  TLoaderMapList =', 1)
    loader_list, shared = tail.split('  TCompassDragState =', 1)
    return {
        'INFOBOXU': 'type\n  TCompassDragState =' + shared,
        'KOMPASS': 'type\n  TCompassSouthToggle =' + compass,
        'LADEN': loader_buttons + '  TLoaderMapList =' + loader_list,
    }[name]


SEGMENT8_FORM_UNITS = (
    ('DATMENU', 'TDateimenue', 'Datmenu', 0x174C),
    ('HIGHSCOR', 'Thighscoreform', 'highscor', 0x33C9),
    ('WASNUN', 'TWasNunForm', 'Wasnun', 0x392A),
    ('PAUSE', 'TPauseform', 'Pause', 0x3C24),
    ('HELP', 'THelpform', 'Help', 0x10000),
)


def native_function_offsets(segment: int) -> dict[str, int]:
    from rebrew.metadata.functions import load_metadata
    return {row['symbol']: va & 0xFFFF for (module, va), row in load_metadata(REPO).items()
            if module == 'MAIN' and va >> 16 == segment and row.get('symbol')}


def pascal_definition_name(declaration: str) -> str:
    return re.match(r'(?:procedure|function|constructor|destructor)\s+([\w.]+)', declaration)[1]


def segment8_unit_for(symbol: str, addresses: dict[str, int]) -> str:
    address = addresses.get(symbol)
    if address is None:
        alias = re.fullmatch(r'Proc8_([\dA-F]+)', symbol)
        address = int(alias[1], 16) if alias else None
    if address is not None:
        return next(name for name, _cls, _identifier, end in SEGMENT8_FORM_UNITS if address < end)
    if symbol.startswith(('THighScore', 'Thighscoreform.')):
        return 'HIGHSCOR'
    if symbol.startswith('TPauseform.'):
        return 'PAUSE'
    if symbol in ('Far15E7', 'Far0E60', 'Far1B39'):
        return 'WASNUN'
    return 'DATMENU'


def native_definition_order(symbol: str, addresses: dict[str, int]) -> int:
    if symbol in addresses:
        return addresses[symbol]
    alias = re.fullmatch(r'Proc[0-9]+_([\dA-F]+)', symbol)
    return int(alias[1], 16) if alias else -1


def unit_source(
    name: str,
    index: int,
    length: int,
    classes: tuple[str, ...],
    evidence: str,
    library_uses: list[str],
    sibling_uses: list[str],
    fields: tuple[tuple[str, str], ...] = (),
    methods: tuple[str, ...] = (),
    handlers: dict[str, str] | None = None,
) -> str:
    """One scaffold.

    `uses` is observed, not guessed: the library list comes from the segment's
    relocation records (see `NeImage.fixups`), the sibling list from
    the program segments those records point at.  Siblings go in the
    implementation section because the graph is full of mutual references and
    interface cycles do not compile.  A form class also gets its component
    fields (from the recovered form stream) and its published methods (from the
    class's RTTI table). Unrecovered methods receive empty bodies; a published
    method without an implementation is `Error 59: Undefined forward`.
    """
    handlers = handlers or {}
    iface = list(library_uses)
    if name == "CREDIT":
        iface.append("GFX")
    if name == "BAUEN":
        iface.append("GFX")
        sibling_uses = [unit for unit in sibling_uses if unit.upper() != "GFX"]
    if index == 5 and "WinTypes" not in iface:
        iface.insert(0, "WinTypes")
    if index == 9:
        iface.insert(0, "WinTypes")
        sibling_uses = [unit for unit in sibling_uses if unit != "WinTypes"]
    if index == 0 and "Dialogs" not in iface:
        iface.append("Dialogs")
    if index == 13 and 'OPTIONEN' not in iface:
        iface.append('OPTIONEN')
    if index in (8, 10, 14, 16, 17, 23, 24) and "WinTypes" not in iface:
        iface.insert(0, "WinTypes")
    if index in (4, 6, 7, 8, 11, 12, 13, 14, 16):
        iface.append("DATEN")
        sibling_uses = [unit for unit in sibling_uses if unit.upper() != "DATEN"]
    if index in (2, 4, 7, 8, 12, 14):
        iface.append("UIBASE")
        sibling_uses = [unit for unit in sibling_uses if unit.upper() != "UIBASE"]
    if index in _DATAVAL_VIEW_UNITS:
        iface.append("DataVal")
        sibling_uses = [unit for unit in sibling_uses if unit.lower() != "dataval"]
    if index == 4 and name == "ENDE":
        iface.append("SCHIRM")
        sibling_uses = [unit for unit in sibling_uses if unit.upper() != "SCHIRM"]
    if index == 5 and name == "SABOTAGE":
        iface.append("AUKTION")
        sibling_uses = [unit for unit in sibling_uses if unit.upper() != "AUKTION"]
    if index == 7 and name != "INFOBOXU":
        iface.append("INFOBOXU")
        sibling_uses = [unit for unit in sibling_uses if unit.upper() != "INFOBOXU"]
    if index == 8 and name != "DATMENU":
        iface.insert(0, "DATMENU")
    if classes and "Forms" not in iface:
        iface.insert(0, "Forms")
    if not iface:
        iface = ["Classes"]
    if classes:
        body, stubs = class_block(classes, fields, methods, handlers)
    else:
        body = ""
        stubs = ""
    if "THintergrund" in classes:
        body += (
            f"\nconst ShutdownObjectCount = {_SHUTDOWN_OBJECT_COUNT};\n"
            "{ ShutdownObjects (nine shutdown references) now lives in MAP's DGROUP row so it\n"
            "  lands at its original 0x54B8; reconstruction choice per close-handler-codegen.md. }\n"
        )
    nested_decls = {decl for (owner, _method), declarations in _NESTED_FREE_DECLARATIONS.items()
                    if owner in classes for decl in declarations}
    # Nested helpers belong to their original parent stack frames.
    free = [row for row in _RECOVERED_FREE_BODIES.get(index, [])
            if row[0] not in nested_decls
            and not ((index == 23 and row[0].startswith('procedure PanOverviewFromKeyboard('))
                     or (index == 3 and row[0].startswith('procedure BlitBuildPreviewTile(')))]
    # Emit these once; split_startup_units assigns their final source owners.
    if name == "DUMMY":
        free = []
    if index == 3:
        preview_helper = next(body for decl, body, _ in _RECOVERED_FREE_BODIES[3]
                              if decl.startswith('procedure BlitBuildPreviewTile('))
        preview_helper = (r"""{$F-}
{ ADDRESS: MAIN 0x00030b9a }
"""
                          + preview_helper + '\n{$F+}')
        free = [(decl, body.replace('{ PREVIEW DRAW HELPER }', preview_helper), note)
                for decl, body, note in free]
    if index == 6:
        credit_start = next(i for i, row in enumerate(free)
                            if row[0] == 'procedure TCreditCloseButton.Activate;')
        free = free[credit_start:] if name == "CREDIT" else free[:credit_start]
    if index == 4:
        native_addresses = native_function_offsets(4)
        free = [row for row in free if segment4_unit_for(pascal_definition_name(row[0]), native_addresses) == name]
    if index == 5:
        native_addresses = native_function_offsets(5)
        free = [row for row in free if segment5_unit_for(pascal_definition_name(row[0]), native_addresses) == name]
    if index == 7:
        native_addresses = native_function_offsets(7)
        free = [row for row in free if segment7_unit_for(pascal_definition_name(row[0]), native_addresses) == name]
    if index == 8:
        native_addresses = native_function_offsets(8)
        free = [row for row in free if segment8_unit_for(pascal_definition_name(row[0]), native_addresses) == name]
    measured = _MEASURED_TYPES.get(index, "")
    if (index == 4 and name == "ENDE") or (index == 5 and name == "SABOTAGE"):
        measured = ""
    if index == 7:
        measured = segment7_types(name, measured)
    if index == 6:
        credit_type, helper_types = measured.split('  PByteValue = ^Byte;', 1)
        measured = credit_type if name == "CREDIT" else 'type\n  PByteValue = ^Byte;' + helper_types
    if index == 8:
        score_types, shared_views = measured.split('  TImageBitmapFormView =', 1)
        measured = ('type\n  TImageBitmapFormView =' + shared_views if name == 'DATMENU'
                    else score_types if name == 'HIGHSCOR' else '')
    if index in (1, 2, 10, 17, 18, 22, 24):
        native_addresses = native_function_offsets(index)
        # English scenario siblings follow the common pair without claiming MAIN VAs.
        scenario_callbacks = {"TScenarioToggleCallbacks.Draw": 1,
                              "TScenarioToggleCallbacks.OnStateChange": 2}
        def source_body_order(row):
            symbol = pascal_definition_name(row[0])
            if index == 2 and symbol in scenario_callbacks:
                return (native_addresses["TExtendedToggleCallbacks.OnStateChange"],
                        scenario_callbacks[symbol])
            return (native_definition_order(symbol, native_addresses), 0)
        free.sort(key=source_body_order)
    # an object method (`TDispatch.Call`) belongs to its type block: naming it in the
    # interface is invalid Pascal and DCC reports Error 85 at the end of the line, so only
    # its implementation body is emitted.
    def _declares_in_interface(declaration: str) -> bool:
        name = declaration.split(" ", 1)[1].split("(")[0].split(":")[0].strip()
        return "." not in name

    # round 525's probes settle it: DCC 1.0 keeps a procedure FAR when it is declared in
    # the interface, `{$F-}` cannot override that, while an implementation-private
    # procedure under `{$F-}` compiles near with its parameters at `[bp+4]`. Near bodies
    # therefore get NO interface line; the init-section caller lives in this unit anyway.
    interface_free = [row for row in free
                      if _declares_in_interface(row[0]) and not _near(row[2])]

    free_declarations = (f"\n{measured}" if measured else "") + "".join(
        f"\n{decl}" for decl, _body, _note in interface_free)
    rendered_bodies = [
        (decl, ("\n{$F-}\n" + body + "\n{$F+}\n") if _near(note) else f"\n{body}\n")
        for decl, body, note in free]
    if index in (3, 4, 5, 7, 8, 11, 12, 13, 14, 16, 23):
        native_addresses = native_function_offsets(index)
        ordered_bodies = [(native_definition_order(pascal_definition_name(decl), native_addresses), source)
                          for decl, source in rendered_bodies]
        for cls in classes:
            _declaration, source = class_block((cls,), fields, {cls: methods.get(cls, ())}, handlers)
            for definition in re.split(r'(?=\nprocedure ' + re.escape(cls) + r'\.)', source):
                if definition.strip():
                    symbol = pascal_definition_name(definition.lstrip())
                    ordered_bodies.append((native_addresses[symbol], definition))
        free_bodies = ''.join(source for _address, source in sorted(ordered_bodies, key=lambda item: item[0]))
        stubs = ''
    else:
        free_bodies = ''.join(source for _decl, source in rendered_bodies)
    if index == 8:
        for dependency, _cls, _identifier, _end in SEGMENT8_FORM_UNITS:
            if dependency != name and dependency not in iface and re.search(r'\b' + dependency + r'\.', free_bodies):
                sibling_uses = [*sibling_uses, dependency]
    if index == 9:
        # The native TV callbacks precede the remaining file routines.
        marker = '\nprocedure InitializeSessionOptions;'
        assert free_bodies.count(marker) == 1
        free_bodies = free_bodies.replace(marker, '\n' + stubs + marker, 1)
        stubs = ""
    if index == 14:
        free_bodies = (r"""
const
  FinanceItemBoundsCount = 118;
type
  TFinanceAllocatedItemBounds = array[0..FinanceItemBoundsCount - 1] of TFinanceItemBounds;
var
  FinanceModeTables: TFinanceModeTables absolute DataVal.Data3200;
"""
                       + free_bodies)
    if index == 20:
        free_bodies = ("\n{ Native WAVEMIX imports; function names are descriptive. }\n"
                       "const\n"
                       "  WaveMixFile = 1;\n"
                       "  WaveMixOpenAll = 1;\n"
                       "  WaveMixAll = 1;\n"
                       "function WaveMixActivate(Session, Active: Word): Word; far;\n"
                       "  external 'WAVEMIX' index 4;\n"
                       "function WaveMixPlay(var P: TWaveMixPlayParams): Word; far;\n"
                       "  external 'WAVEMIX' index 7;\n"
                       "function WaveMixFreeWave(Session: Word; Wave: LongInt): Word; far;\n"
                       "  external 'WAVEMIX' index 10;\n"
                       "function WaveMixCloseSession(Session: Word): Word; far;\n"
                       "  external 'WAVEMIX' index 11;\n"
                       "function WaveMixFlushChannel(Session, Channel, FlagsHigh, FlagsLow: Word): Word; far;\n"
                       "  external 'WAVEMIX' index 8;\n"
                       "function WaveMixCloseChannel(Session, Channel, FlagsHigh, FlagsLow: Word): Word; far;\n"
                       "  external 'WAVEMIX' index 9;\n"
                       "function WaveMixGetInfo(Info: Pointer): Word; far;\n"
                       "  external 'WAVEMIX' index 14;\n"
                       "function WaveMixConfigureInit(Config: Pointer): Word; far;\n"
                       "  external 'WAVEMIX' index 15;\n"
                       "function WaveMixOpenWave(Session: Word; Name: PChar; Instance, FlagsHigh, FlagsLow: Word): LongInt; far;\n"
                       "  external 'WAVEMIX' index 5;\n"
                       "function WaveMixOpenChannel(Session, Channel, FlagsHigh, FlagsLow: Word): Word; far;\n"
                       "  external 'WAVEMIX' index 6;\n"
                       + free_bodies)
    measured_vars = _MEASURED_VARS.get(index, "") if name not in ("CREDIT", "SABOTAGE") else ""
    if index == 5:
        sibling_uses = list(sibling_uses)
        for dependency in ("WinProcs", "DATAVAL"):
            if dependency not in sibling_uses:
                sibling_uses.append(dependency)
    if name == "CREDIT":
        sibling_uses = ["INFOBOXU", "KOMPASS", "LADEN", "OBJEKT", 'OPTIONEN', "MAP", "DataVal", "WinProcs", "WinTypes"]
    if index == 18:
        for dependency in ("WinProcs", "WinTypes"):
            if dependency not in sibling_uses:
                sibling_uses = [*sibling_uses, dependency]
    if name == "BAUEN" and "UIBASE" not in sibling_uses:
        sibling_uses = [*sibling_uses, "UIBASE"]
    impl_uses = f"\n{wrap_uses(sibling_uses)}\n" if sibling_uses else "\n"
    if name == "BAUEN":
        impl_uses += r"""
type
  TPlayerCoordinateQueues = array[2..8] of GFX.TCoordinateQueue;
  PPlayerCoordinateQueues = ^TPlayerCoordinateQueues;
  PPPlayerCoordinateQueues = ^PPlayerCoordinateQueues;
  TPlayerCoordinateQueuePointers = array[2..8] of GFX.TCoordinateQueuePointers;
  PPlayerCoordinateQueuePointers = ^TPlayerCoordinateQueuePointers;
  PPPlayerCoordinateQueuePointers = ^PPlayerCoordinateQueuePointers;
  TConstructionChoices = array[0..12, 0..40] of Byte;
  PConstructionChoices = ^TConstructionChoices;
  PPConstructionChoices = ^PConstructionChoices;
  TConstructionActorBytes = array[2..8] of Byte;
  TConstructionActorWords = array[2..8] of Word;
  TConstructionActorPoints = array[2..8] of TBuildCoordinate;
  PConstructionCoords = ^TConstructionActorPoints;
  PPConstructionCoords = ^PConstructionCoords;
  TConstructionCategoryCosts = MAP.TAICategoryCostTable;
  TConstructionActorCells = array[2..8, 0..11] of Byte;
  TBuildingRuleRows = array[0..12, 0..6] of Byte;
  TActorBuildFixedState = packed record
    Pad0: array[0..1] of Byte;
    case Boolean of
      False: (WaitTickBytes, RedevelopmentTickBytes, LevelingPhaseBytes: array[0..15] of Byte;
        TargetHeightBytes, SampledTileOwnerBytes: array[0..7] of Byte);
      True: (WaitTicks, RedevelopmentTicks, LevelingPhases: array[1..8] of Word;
        TargetHeights, SampledTileOwners: array[1..8] of Byte);
  end;
"""
    if name == "MAP":
        impl_uses += r"""
const
  RaisedCellQueueCapacity = 80;
type
  TRaisedCellQueue = packed record
    Count: Word;
    Entries: array[1..RaisedCellQueueCapacity] of TByteTilePoint;
  end;
  PRaisedCellQueue = ^TRaisedCellQueue;
"""
    if name == "ABRECHNE":
        impl_uses += r"""
type
  TAccountingBandRow = DATEN.TRegionStatisticsRow;
  TAccountingBoard = DATEN.TRegionStatistics;
  PAccountingBoard = ^TAccountingBoard;
  TAccountingKind = GFX.TPlacementTileRuleView;
  TAccountingKinds = GFX.TAllocatedPlacementRuleTable;
  PAccountingKinds = ^TAccountingKinds;
  TBuildingBasePrices = GFX.TByteIndexedBuildingPrices;
  PBuildingBasePrices = ^TBuildingBasePrices;
  TPackedTilePosition = packed record TileX, TileY: Integer; end;
  TKind36TileStorageView = packed record
    Pad0: array[0..2]of Byte;
    AnchorTileX,AnchorTileY: Integer;
    Pad7: array[7..18]of Byte;
    case Boolean of
      False: (TilePositions: array[0..5]of LongInt; TileCount: Byte);
      True: (TileCoordinates: array[0..5]of TPackedTilePosition);
  end;
  PKind36TileStorageView = ^TKind36TileStorageView;
  PAccountingClassZeroNode = ^TAccountingClassZeroNode;
  TAccountingClassZeroNode = packed record
    Kind, WeightedTargetPercent, DistanceLookupValue: Byte;
    TileX, TileY: Integer;
    Condition: Byte;
    Next: PAccountingClassZeroNode;
    RequestedQuantity: LongInt;
    case Boolean of
      False: (ClassZeroCount: Integer; Fee: LongInt; ValueRatioScore: Byte);
      True: (AllocatedQuantity: Integer);
  end;
  PAccountingCategoryNode = ^TAccountingCategoryNode;
  TAccountingCategoryNode = packed record
    Kind, WeightedTargetPercent, DistanceLookupValue: Byte;
    TileX, TileY: Integer;
    Condition: Byte;
    Next: PAccountingCategoryNode;
    AllocatedQuantity, RequestedQuantity: LongInt;
    ValueBand, CapacityPercent: Byte;
    Price: LongInt;
    ValueRatioScore: Byte;
  end;
  TOriginActorAllocationView = packed record
    Pad0: array[0..2]of Byte;
    case Byte of
      0: (OriginTileX, OriginTileY: Integer; Pad7: array[7..20]of Byte; ActorThresholdInput: Byte);
      1: (PackedOrigin: LongInt);
  end;
  POriginActorAllocationView = ^TOriginActorAllocationView;
  TAccountingStateHeaderView = packed record
    Pad: array[0..1]of Byte;
    Tick: LongInt;
    DayMark: Word;
    BaseLower,BaseUpper,BaseTargetRange: LongInt;
    CategoryLowerTargets,CategoryUpperTargets: array[0..10]of LongInt;
  end;
  TAccountingSaveBlock = array[0..383]of Byte;
  TAccountingBoundStorageView = MAP.TAccountingBoundStorageView;

"""
    if name == "WORLDOBJ":
        impl_uses += r"""
type
  TActorClassZeroCountView = packed record
    Opaque: array[0..91] of Byte;
    Counts: array[0..8] of LongInt;
  end;
  TSineDivisorView = packed record
    Opaque: array[0..127] of Byte;
    PrimaryDivisor: Integer;
    SecondaryDivisor: Integer;
  end;
  TActorLoanBalanceView = packed record
    Opaque: array[0..27] of Byte;
    Balances: array[0..8] of LongInt;
  end;
  TActorLoanChargeView = packed record
    Opaque: array[0..59] of Byte;
    Charges: array[0..8] of LongInt;
  end;

  PGlobalStatisticsView = ^TGlobalStatisticsView;
  TGlobalStatisticsView = packed record
    ClassNineOrTenRegionCount: Word;
    First, Second: DATEN.TRegionStatistics;
    WaveValue: Byte;
  end;
  TGlobalStatisticsSlot = packed record
    Opaque: Word;
    State: PGlobalStatisticsView;
  end;

"""
    if name == "ENDE":
        impl_uses += r"""
type
  TEndMenuImageView = packed record
    SkippedBeforeImage: array[0..379] of Byte;
    Image: TImage;
  end;
  PEndMenuImageView = ^TEndMenuImageView;
  TEndMenuBounds = packed record
    Left, Top, Right, Bottom: Integer;
  end;
  TEndMenuBoundsRows = array[0..7] of TEndMenuBounds;
  PEndMenuBoundsRows = ^TEndMenuBoundsRows;
"""
    if name == "SOUND":
        impl_uses += r"""
type
  TUnsignedFootprintRow = GFX.TFootprintView;
  TUnsignedFootprintTable = array[0..255] of TUnsignedFootprintRow;
  PUnsignedFootprintTable = ^TUnsignedFootprintTable;
"""
    if name == "INFOBOXU":
        impl_uses += r"""
const
  InfoBoxGroupLayoutBytes = SizeOf(TInfoGroupLayouts);
  InfoBoxButtonBytes = SizeOf(TInfoBoxButtonTable);
  InfoBoxGroupButtonMaskBytes = SizeOf(TInfoBoxGroupButtonMaskTable);
  InfoBoxModeGroupMaskBytes = SizeOf(TInfoBoxModeGroupMaskTable);
  InfoBoxCategoryNameBytes = SizeOf(TInfoBoxCategoryTable);
  InfoBoxRowVisibilityBytes = SizeOf(TInfoBoxRowMaskTable);
  InfoBoxTextRowBytes = SizeOf(TInfoBoxTextRowLayouts);
  InfoBoxDimensionBytes = SizeOf(Integer);
  InfoBoxTextPairBytes = SizeOf(TInfoBoxRowTextPairs);
  InfoBoxTextAlignmentBytes = SizeOf(TInfoBoxTextAlignments);
  InfoBoxTerrainLabelBytes = SizeOf(TInfoBoxTerrainLabels);
  InfoBoxBackgroundBitmapIndex = 8;
  InfoBoxCursorGap = 10;
  InfoBoxCursorClearance = 20;
"""
    if name == "UIBASE":
        impl_uses += r"""
const
  SliderDecreaseArrow = 0;
  SliderPageDecrease = 1;
  SliderThumb = 2;
  SliderPageIncrease = 3;
  SliderIncreaseArrow = 4;
  SliderIdle = 5;
  DecreaseImageSlot = 0;
  IncreaseImageSlot = 1;
  DecreasePressedImageSlot = 2;
  IncreasePressedImageSlot = 3;
  ThumbImageSlot = 4;
  TrackImageSlot = 5;
  ListSelectShift = $08;
  ListActivateShift = 72;
"""
    if name == "SABOTAGE":
        impl_uses += r"""
const
  SabotageNoPressedControl = 0;
  SabotageTitleRegion = 1;
  SabotageCloseRegion = 2;
  SabotageCancelRegion = 4;
  SabotageApplyRegion = 6;
  SabotageListRegion = 12;
"""
    # Wrap headers: Delphi 1 limits lines to 126 characters (Error 11 with five form names, round 463).
    header = [f"{{ Pascal reconstruction of German code segment {index} ({length} bytes).",
              f"  Role: {evidence}.",
              "  Published members follow native RTTI and form streams.",
              "  Ownership and language partitions: docs/source-layout.md. }"]
    wrapped: list[str] = []
    for header_line in header:
        rest = header_line
        while len(rest) > 100:
            cut = rest.rfind(" ", 0, 100)
            wrapped.append(rest[:cut].rstrip())
            rest = "  " + rest[cut + 1:]
        wrapped.append(rest.rstrip())
    identifier = NATIVE_FORM_UNIT_NAMES.get(classes[0], name) if len(classes) == 1 else name
    return (
        f"unit {identifier};\n"
        + "\n".join(wrapped) + "\n"
        # round 329: a far procedure needs its own segment, which is why the
        # original has one segment per unit and this rebuild packs seven into one
        f"{{$F+}}\n"
        f"interface\n\n{wrap_uses(iface)}\n{free_declarations}\n{measured_vars}\n{body}\n"
        f"implementation\n{impl_uses}{free_bodies}{stubs}end.\n"
    )


def dedup(names) -> list[str]:
    """The names, in order, without repeats."""
    seen: list[str] = []
    for name in names:
        if name not in seen:
            seen.append(name)
    return seen


def form_variable(cls: str) -> str:
    """A legal variable name for a form class (`THauptschirm` -> `FHauptschirm`)."""
    return "F" + cls[1:] if cls.startswith("T") else "F" + cls


def generated_units() -> list[tuple[int, str, tuple[str, ...], str]]:
    'Form-bearing source units in native segment order. Most groupings remain reconstruction choices; segment zero uses the observed Backgrou and Dummy identifiers, with early routines emitted separately.'
    units: list[tuple[int, str, tuple[str, ...], str]] = []
    forms = form_units()
    for index in sorted(UNITS):
        _old_name, classes, evidence = UNITS[index]
        if index == 0:
            # Their distinct unit identifiers survive in native class RTTI.
            for unit, cls in forms.get(index, ()):
                units.append((index, unit, (cls,), f"form {cls}"))
            continue
        if index == 4:
            units.extend((4, name, (cls,), "native " + identifier + " form unit")
                         for name, cls, identifier, _end in SEGMENT4_FORM_UNITS)
            continue
        if index == 5:
            units.extend((5, name, (cls,), "native " + identifier + " form unit")
                         for name, cls, identifier, _end in SEGMENT5_FORM_UNITS)
            continue
        if index == 6:
            units.append((index, "GFX", (), "calendar, graphics and game resource helpers"))
            units.append((index, "CREDIT", ("TCreditform",), "native Credit form unit"))
            continue
        if index == 7:
            units.extend((7, name, (cls,), "native " + identifier + " form unit")
                         for name, cls, identifier, _end in SEGMENT7_FORM_UNITS)
            continue
        if index == 8:
            units.extend((8, name, (cls,), 'native ' + identifier + ' form unit')
                         for name, cls, identifier, _end in SEGMENT8_FORM_UNITS)
            continue
        # the unit's name comes from the dossier's table (`unit_name`), not from
        # this file's older form-derived labels: the original's names are what the
        # emitted unit carries, and a name is content (round 463)
        units.append((index, unit_name(index), tuple(classes), evidence))
    units.sort(key=lambda item: item[0])
    return units


STATE_IO_PROCEDURES = ('WriteTerrainSnapshot', 'WriteCoreGameState', 'ReadCoreGameState',
                       'LoadAndValidateInstallationPaths', 'GameResourceShutdownHook', 'InitializeGameOptions')


DUMMY_PROCEDURES = ('InitializeDummyCloseImage', 'ReleaseDummyCloseImage', 'ReadBoundedActorTileState', 'RandomRollBelowThreshold', 'ReadBoundedStructureTileKind', 'ReadBoundedTerrainBaseKind', 'ReadBoundedMaxCellHeight', 'ReadBoundedTerrainSlopeKind', 'ReadBoundedTileVisualVariant', 'ReadBoundedTileOwnerId')


def split_startup_units(files: dict[str, str]) -> None:
    """Keep native 0:0243..1FCD ahead of THintergrund's class metadata."""
    source = files['BACKGROU.PAS']
    interface, implementation = source.split(r"""
implementation
""", 1)
    rows = [row for row in _RECOVERED_FREE_BODIES[0]
            if row[0].split(' ', 1)[1].split('(')[0].rstrip(';') in STATE_IO_PROCEDURES]
    assert len(rows) == 6
    for declaration, body, _note in rows:
        assert interface.count('\n' + declaration + '\n') == 1
        assert implementation.count('\n' + body + '\n') == 1
        interface = interface.replace('\n' + declaration + '\n', '\n', 1)
        implementation = implementation.replace('\n' + body + '\n', '\n', 1)
    library = re.search(r'uses (.*?);', interface, re.S)[1].replace('\n', ' ')
    siblings = re.search(r'uses (.*?);', implementation, re.S)[1].replace('\n', ' ')
    files['STATEIO.PAS'] = (
        'unit STATEIO;\n{ Reconstruction name; native code 0:0243..1FCD has no recovered unit name. }\n'
        '{$F+}\ninterface\n' + '\n'.join(row[0] for row in rows)
        + r"""
implementation
""" + wrap_uses(['BACKGROU', *library.split(', '), *siblings.split(', ')])
        + '\n' + '\n'.join(row[1] for row in rows) + r"""
end.
""")
    implementation = implementation.replace('\nuses ', '\nuses STATEIO, ', 1)
    # Native callbacks precede the remaining free routines in segment zero.
    start = implementation.index('\nprocedure WriteStateHook;')
    end = implementation.index('\nprocedure THintergrund.AppOnActivate;', start)
    later = implementation[start:end]
    implementation = implementation[:start] + implementation[end:]
    before_end, separator, tail = implementation.rpartition(r"""
end.
""")
    assert separator and not tail
    implementation = before_end + later + separator
    files['BACKGROU.PAS'] = interface + r"""
implementation
""" + implementation
    for filename, source in list(files.items()):
        if filename == 'STATEIO.PAS':
            continue
        if 'STATEIO.' in source and filename.endswith('.PAS') and filename != 'BACKGROU.PAS':
            files[filename] = source.replace(r"""
implementation

uses """,
                                             r"""
implementation

uses STATEIO, """, 1)


    interface, implementation = files['BACKGROU.PAS'].split(r"""
implementation
""", 1)
    rows = [row for row in _RECOVERED_FREE_BODIES[0]
            if row[0].split(' ', 1)[1].split('(')[0].rstrip(';') in DUMMY_PROCEDURES]
    assert len(rows) == 10
    for declaration, body, _note in rows:
        assert interface.count('\n' + declaration + '\n') == 1
        assert implementation.count('\n' + body + '\n') == 1
        interface = interface.replace('\n' + declaration + '\n', '\n', 1)
        implementation = implementation.replace('\n' + body + '\n', '\n', 1)
    files['BACKGROU.PAS'] = interface + r"""
implementation
""" + implementation
    interface, implementation = files['DUMMY.PAS'].split(r"""
implementation
""", 1)
    assert interface.count(r"""
type
""") == 1
    interface = interface.replace(r"""
type
""", '\n' + '\n'.join(row[0] for row in rows) + r"""
type
""", 1)
    method = '\nprocedure TDummyForm.FormKeyDown('
    assert implementation.count(method) == 1
    implementation = implementation.replace(method, '\n' + '\n'.join(row[1] for row in rows[:2]) + method, 1)
    before_end, separator, tail = implementation.rpartition(r"""
end.
""")
    assert separator and not tail
    implementation = before_end + '\n' + '\n'.join(row[1] for row in rows[2:]) + separator
    files['DUMMY.PAS'] = interface + r"""
implementation
""" + implementation


_ENGLISH_HIGH_SCORE_CALLBACK_BODIES = r"""
{$IFDEF ENGLISH}
procedure THighScoreCategory8Toggle.Activate;
begin
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[0])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[1])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[2])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[3])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[4])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[5])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[8])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[9])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[10])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[11])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[12])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[6])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  SelectedHighScoreCategory := 8;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
end;

procedure THighScoreCategory9Toggle.Activate;
begin
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[0])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[1])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[2])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[3])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[4])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[5])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[7])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[9])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[10])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[11])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[12])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[6])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  SelectedHighScoreCategory := 9;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
end;

procedure THighScoreCategory10Toggle.Activate;
begin
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[0])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[1])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[2])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[3])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[4])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[5])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[7])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[8])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[10])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[11])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[12])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[6])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  SelectedHighScoreCategory := 10;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
end;

procedure THighScoreCategory11Toggle.Activate;
begin
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[0])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[1])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[2])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[3])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[4])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[5])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[7])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[8])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[9])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[11])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[12])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[6])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  SelectedHighScoreCategory := 11;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
end;

procedure THighScoreCategory12Toggle.Activate;
begin
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[0])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[1])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[2])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[3])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[4])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[5])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[7])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[8])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[9])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[10])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[12])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[6])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  SelectedHighScoreCategory := 12;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
end;

procedure THighScoreCategory13Toggle.Activate;
begin
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[0])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[1])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[2])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[3])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[4])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[5])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[7])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[8])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[9])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[10])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[11])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  UIBASE.PBitmapToggle(@PScoreCategoryView(HighscoreFormPtr)^.CategoryToggles[6])
    ^.ClearSelection(Pointer(PScoreCategoryView(HighscoreFormPtr)^.ImageBits));
  SelectedHighScoreCategory := 13;
  RedrawHighScoreRows(@PByteValue(HighscoreFormPtr)^);
end;
{$ENDIF}
"""


_ENGLISH_MAP_DELETE_BODY = r"""procedure DeleteSelectedMapFile(var MenuState: TFileMenuControlView);
var Prompt: string;
begin
  if (Integer(MenuState.Scroll.SelectedRowIndex) <= MenuState.Scroll.RowCount) and
     (Integer(MenuState.Scroll.SelectedRowIndex) >= 1) then begin
    case MAP.LocaleMode of
      0: Prompt := 'Wirklich loeschen?';
      3: Prompt := 'Vous '#234'tes s'#251'r?';
      1, 2: Prompt := 'Are you sure?';
    end;
    if MessageDlg(Prompt, mtConfirmation, [mbOK, mbCancel], 0) = mrOK then begin
      Screen.Cursor := -11;
      DeleteFile(MAP.MapScenarioSoundPaths.MapDirectory +
        MenuState.Scroll.FileNames^[Integer(MenuState.Scroll.SelectedRowIndex)] + '.map');
      MAP.FileMenuState.MapListCached := 0;
      PMenuControlDispatchView(@MenuState.Scroll)^.RestoreBackground(
        PMenuImageView(@MenuState)^.Image, @MAP.FileMenuState.BackgroundBitmapPtr);
      PopulateFileMenuMapList(@MenuState);
      PMenuControlDispatchView(@MenuState.Scroll)^.Draw(PMenuImageView(@MenuState)^.Image);
      Screen.Cursor := 0;
      PFileMenuControlView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.NameInput.Text := '';
      PMenuControlDispatchView(@PFileMenuControlView(
        PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.NameInput)^.RestoreBackground(
        PMenuImageView(PPointerSlot(@MAP.FileMenuState.FormPtr)^)^.Image, @MAP.FileMenuState.BackgroundBitmapPtr);
      TImage(PMenuImageView(@MenuState)^.Image).Refresh;
    end;
  end;
end;
"""

def compose_english_state_partitions(files: dict[str, str]) -> dict[str, set[str]]:
    """Place the economy, mode and timed-event routines in their English groups."""
    def select_range(text, start, stop, first_directive=''):
        first = text.index(first_directive + start)
        last = text.index(stop, first + len(first_directive + start))
        block = text[first:last]
        return text[:first] + '{$IFNDEF ENGLISH}\n' + block + '{$ENDIF}\n' + text[last:], block

    daten_front, separator, daten_body = files['DATEN.PAS'].partition(r"""
implementation
""")
    bg_front, bg_separator, bg_body = files['BACKGROU.PAS'].partition(r"""
implementation
""")
    assert separator and bg_separator
    economy_start = 'procedure LoadEconomyModelData;'
    mode_start = 'procedure ActivateModeButton;'
    timed_start = 'procedure ArmTimedEvent('
    daten_body, economy = select_range(
        daten_body, economy_start, 'function ComputePlayerRatingScore', '{$F-}\n')
    daten_body, mode = select_range(daten_body, mode_start, timed_start)
    daten_body, timed = select_range(daten_body, timed_start, 'end.\n')
    bg_body, hooks = select_range(bg_body, 'procedure WriteStateHook;', 'end.\n')

    daten_dependencies = ['DATEN']
    for section in (daten_front, daten_body):
        for match in re.finditer(r'^uses\s+[^;]+;', section, re.M | re.I):
            daten_dependencies.extend(name.strip() for name in match[0][5:-1].split(','))
    daten_dependencies = list(dict.fromkeys(daten_dependencies))

    def declarations(front, bodies):
        symbols = '|'.join(re.findall(r'^(?:procedure|function) (\w+)\b', bodies, re.M))
        pattern = re.compile(r'^(?:procedure|function) (' + symbols + r')\b[^\n]*;\n', re.M)
        matches = list(pattern.finditer(front))
        for match in reversed(matches):
            front = (front[:match.start()] + '{$IFNDEF ENGLISH}\n' + match[0]
                     + '{$ENDIF}\n' + front[match.end():])
        return front, ''.join(match[0] for match in matches), {match[1] for match in matches}

    daten_front, session_declarations, session_names = declarations(daten_front, economy + mode)
    daten_front, timed_declarations, timed_names = declarations(daten_front, timed)
    bg_front, hook_declarations, hook_names = declarations(bg_front, hooks)
    files['DATEN.PAS'] = daten_front + separator + daten_body
    files['BACKGROU.PAS'] = bg_front + bg_separator + bg_body

    routed: dict[str, set[str]] = {}
    for owner, declarations_text, bodies in (
        ('SESSION', session_declarations + hook_declarations, economy + mode + hooks),
        ('TIMEEVNT', timed_declarations, timed),
    ):
        files[owner + '.PAS'] = (
            f'unit {owner};\n{{$F+}}\ninterface\n' + declarations_text + r"""
implementation
"""
            + wrap_uses(daten_dependencies) + '\n' + bodies + 'end.\n'
        )

    for old, new, names in (
        ('DATEN', 'SESSION', session_names), ('DATEN', 'TIMEEVNT', timed_names),
        ('BACKGROU', 'SESSION', hook_names),
    ):
        symbols = '|'.join(sorted(names))
        qualification = re.compile(r'[ \t]*\b' + old + r'\.(' + symbols + r')\b')
        bare = re.compile(r'\b(?<!\.)(' + symbols + r')\b')
        for filename, source in list(files.items()):
            unit = Path(filename).stem.upper()
            _, _, body = source.partition(r"""
implementation
""")
            if unit != new and (qualification.search(body) or (
                old == 'DATEN' and bare.search(body)
            )):
                routed.setdefault(unit, set()).add(new)
            def select_owner(match):
                return (r"""
{$IFDEF ENGLISH}
""" + new + '.' + match[1]
                        + r"""
{$ELSE}
""" + match[0].lstrip() + r"""
{$ENDIF}
""")
            files[filename] = qualification.sub(select_owner, source)
    return routed


def compose_english_source_profiles(files: dict[str, str], main_order: tuple[str, ...]) -> None:
    """Select English code owners and dependencies without moving storage."""
    symbols = ('SetMidiOutputVolume', 'UpdateMidiPlayback', 'ResetMidiPlaylist', 'CloseMidiPlayer',
               'StartMusicPlayback', 'StopMusicPlayback', 'WriteStateHook', 'ReadStateHook')
    interface, separator, implementation = files['BAUMENU.PAS'].partition(r"""
implementation
""")
    assert separator
    declarations = []
    for symbol in symbols:
        matches = re.findall(r'^procedure ' + re.escape(symbol) + r'[^\n]*;\n', interface, re.M)
        assert len(matches) == 1, symbol
        declarations.append(matches[0])
    declaration_block = ''.join(declarations)
    assert interface.count(declaration_block) == 1
    interface = interface.replace(declaration_block,
                                  '{$IFNDEF ENGLISH}\n' + declaration_block + '{$ENDIF}\n', 1)
    start = implementation.index('procedure SetMidiOutputVolume(VolumePercent: LongInt);')
    end = implementation.index('procedure UpdateHoveredMainMenuItem;', start)
    bodies = implementation[start:end]
    implementation = (implementation[:start] + '{$IFNDEF ENGLISH}\n' + bodies
                      + '{$ENDIF}\n' + implementation[end:])
    files['BAUMENU.PAS'] = interface + separator + implementation
    files['MIDIPLAY.PAS'] = (
        'unit MIDIPLAY;\n{ Reconstruction unit for the English MIDI playback family. }\n'
        '{$F+}\ninterface\n{$IFDEF ENGLISH}\n' + declaration_block
        + r"""{$ENDIF}
implementation
"""
        + wrap_uses(['MMSystem', 'MPlayer', 'BACKGROU', 'MAP', 'DATEN', 'SCHLUSS'])
        + r"""
{$IFDEF ENGLISH}
""" + bodies + r"""{$ENDIF}
end.
""")

    pattern = re.compile(r'[ \t]*\bBAUMENU\.(' + '|'.join(map(re.escape, symbols)) + r')\b')
    routed = {'OPTIONEN'}  # Its existing music-toggle calls are unqualified.
    for filename, source in list(files.items()):
        if not pattern.search(source):
            continue
        routed.add(Path(filename).stem.upper())
        def select_owner(match):
            return (r"""
{$IFDEF ENGLISH}
MIDIPLAY.""" + match[1]
                    + r"""
{$ELSE}
""" + match[0].lstrip() + r"""
{$ENDIF}
""")
        files[filename] = pattern.sub(select_owner, source)

    english_order = list(main_order)
    english_order.insert(english_order.index('BACKGROU') + 1, 'MIDIPLAY')
    state_routes = compose_english_state_partitions(files)
    english_order.insert(english_order.index('STATEIO') + 1, 'SESSION')
    english_order.insert(english_order.index('AUKTION'), 'TIMEEVNT')
    rank = {unit: index for index, unit in enumerate(english_order)}
    for index, unit in enumerate(english_order):
        filename = unit + '.PAS'
        front, separator, implementation = files[filename].partition(r"""
implementation
""")
        assert separator, unit
        match = re.search(r'^uses\s+.*?;', implementation, re.M | re.S | re.I)
        assert match, unit
        front_uses = re.search(r'^uses\s+.*?;', front, re.M | re.S | re.I)
        imported = ({name.strip().upper() for name in front_uses[0][5:-1].split(',')}
                    if front_uses else set())
        names = [name.strip() for name in match[0][5:-1].replace('\n', ' ').split(',')]
        needed = english_order[index + 1:index + 2]
        needed.extend(sorted(state_routes.get(unit, ())))
        if unit in routed:
            needed = [*needed, 'MIDIPLAY']
        if unit == 'DATEN':
            needed = [*needed, 'Dialogs']
        for name in needed:
            if name not in imported and name not in {item.upper() for item in names}:
                names.append(name)
        external = [name for name in names if name.upper() not in rank]
        local = sorted((name for name in names if name.upper() in rank),
                       key=lambda name: rank[name.upper()])
        selected = wrap_uses([*external, *local]).rstrip('\n')
        if selected == match[0]:
            continue
        block = '{$IFDEF ENGLISH}\n' + selected + r"""
{$ELSE}
""" + match[0] + '\n{$ENDIF}'
        files[filename] = front + separator + implementation[:match.start()] + block + implementation[match.end():]
    program = files['HOLIDAY.DPR']
    match = re.search(r'^uses\s+.*?;', program, re.M | re.S)
    assert match
    selected = wrap_uses(['Forms', 'WinProcs', *english_order]).rstrip('\n')
    files['HOLIDAY.DPR'] = (program[:match.start()] + '{$IFDEF ENGLISH}\n' + selected
                            + r"""
{$ELSE}
""" + match[0] + '\n{$ENDIF}' + program[match.end():])


def compose_english_layout_partitions(files: dict[str, str]) -> None:
    """Select the remaining English code families and their native link order."""
    uses = re.compile(r'^uses\s+[^;]+;', re.M | re.I)

    def names(clause):
        return [name.strip() for name in clause[5:-1].split(',')]

    def alternate(english, german):
        return '{$IFDEF ENGLISH}\n' + english + r"""
{$ELSE}
""" + german + r"""
{$ENDIF}
"""

    def guard(body):
        return '{$IFNDEF ENGLISH}\n' + body + '{$ENDIF}\n'

    routing = []
    for owner, helper, declaration, after_declarations, first_body in (
        ('ENDE', 'COMMONTX', 'procedure InitializeCommonTextResources;', r"""

type""",
         '{$F-}\nprocedure LoadCommonTextResources;'),
        ('SOUND', 'WAVEFX', 'procedure SetWaveOutputVolume(', r"""
var
""",
         'procedure SetWaveOutputVolume;'),
        ('GFX', 'GAMELOAD', 'procedure InitializeGameResources;', r"""
var
""",
         '{$F-}\nprocedure InitializeIsometricCoordinateGrid;'),
        ('SABOTAGE', 'MAPTOOLS', 'procedure ApplySelectedMapTool;', r"""

type""",
         '{$F-}\nprocedure TryLowerTerrainAtCursor('),
    ):
        front, separator, body = files[owner + '.PAS'].partition(r"""
implementation
""")
        assert separator, owner
        first = front.index(declaration)
        last = front.index(after_declarations, first)
        declarations = front[first:last].rstrip() + '\n'
        front = front[:first] + guard(declarations) + front[last:]
        first = body.index(first_body)
        last = body.rindex('\nend.')
        family = body[first:last].rstrip() + '\n'
        body = body[:first] + guard(family) + body[last:]
        imports = ''
        if owner == 'SOUND':
            first = body.index('{ Native WAVEMIX imports;')
            last = body.index('{$F-}', first)
            imports = body[first:last]
            body = body[:first] + guard(imports) + body[last:]
        files[owner + '.PAS'] = front + separator + body
        dependencies = [owner, 'MAP'] if owner != 'SABOTAGE' else [owner]
        for section in (front, body):
            for match in uses.finditer(section):
                dependencies.extend(names(match[0]))
        files[helper + '.PAS'] = (
            f'unit {helper};\n{{$F+}}\ninterface\n' + declarations + r"""
implementation
"""
            + wrap_uses(list(dict.fromkeys(dependencies))) + '\n' + imports + family + 'end.\n'
        )
        symbols = re.findall(r'^procedure (\w+)\b', declarations, re.M)
        routing.append((owner, helper, symbols))

    routed: dict[str, set[str]] = {}
    for owner, helper, symbols in routing:
        owner_call = re.compile(r'[ \t]*\b' + owner + r'\.(' + '|'.join(symbols) + r')\b')
        ordinary = [symbol for symbol in symbols if symbol not in ('ReadStateHook', 'WriteStateHook')]
        unqualified = re.compile(r'\b(?<!\.)(' + '|'.join(ordinary) + r')\b')
        for filename, source in list(files.items()):
            unit = Path(filename).stem.upper()
            _, _, body = source.partition(r"""
implementation
""")
            if unit != helper and (owner_call.search(body) or (
                unit != owner and unqualified.search(body)
            )):
                routed.setdefault(unit, set()).add(helper)
            def choose_call(match):
                return '\n' + alternate(helper + '.' + match[1], match[0].lstrip()).rstrip('\n') + '\n'
            files[filename] = owner_call.sub(choose_call, source)

    # These packed records are shared with the help/progress forms. Moving type
    # declarations alone keeps DATMENU's allocations in their existing owner.
    menu = files['DATMENU.PAS']
    view_blocks = []
    for opening, closing in (
        ('  TImageBitmapFormView = packed record', '  TScoreControlView = packed record'),
        ('  TProgressImageAnchor = packed record', '  PByteValue = ^Byte;'),
    ):
        first = menu.index(opening)
        last = menu.index(closing, first)
        block = menu[first:last].rstrip()
        aliases = re.findall(r'^  (\w+) = ', block, re.M)
        alias_text = '\n'.join(f'  {name} = DATVIEWS.{name};' for name in aliases)
        menu = menu[:first] + alternate(alias_text, block) + menu[last:]
        view_blocks.append(block)
    files['DATMENU.PAS'] = menu
    files['DATVIEWS.PAS'] = (r"""unit DATVIEWS;
interface
uses ExtCtrls, Graphics;
type
"""
                            + '\n'.join(view_blocks) + r"""
implementation
end.
""")

    order = (
        'STATEIO SESSION DUMMY HELP ABRECHNE BACKGROU DATEN MIDIPLAY COMMONTX BAUMENU MAPTOOLS '
        'SCHIRM ENDE TIMEEVNT AUKTION WASNUN PAUSE SABOTAGE GFX INFOBOXU GAMELOAD DATMENU KOMPASS '
        'MONITOR DARSTELL START LADEN WAVEFX OPTIONEN HIGHSCOR SCHLUSS GELDMENU WORLDOBJ UBERMENU '
        'CREDIT ANIM EREIGN OBJEKT SOUND BAUEN MAP UEMAP2 UIBASE'
    ).split()
    rank = {unit: index for index, unit in enumerate(order)}
    for unit, index in rank.items():
        filename = unit + '.PAS'
        front, separator, body = files[filename].partition(r"""
implementation
""")
        interface_uses = uses.search(front)
        moved = ('DATMENU', 'DATEN', 'UIBASE') if unit in ('HELP', 'WASNUN', 'PAUSE') else ()
        imports = names(interface_uses[0]) if interface_uses else []
        if moved:
            selected = ['DATVIEWS', *(name for name in imports if name.upper() not in moved)]
        elif unit == 'DATMENU' or any(name.upper() == 'DATMENU' for name in imports):
            selected = ['DATVIEWS', *imports]
        else:
            selected = imports
        if selected != imports:
            assert interface_uses
            first, last = interface_uses.span()
            front = front[:first] + alternate(wrap_uses(selected), interface_uses[0]) + front[last:]
        imports = {name.upper() for name in selected}
        match = uses.search(body)
        assert match, unit
        required = [*names(match[0]), *moved, *order[index + 1:index + 2], *sorted(routed.get(unit, ()))]
        selected = list(dict.fromkeys(name.upper() for name in required
                                      if name.upper() not in imports and name.upper() != unit))
        selected.sort(key=lambda name: rank.get(name, -1))
        first, last = match.span()
        prefix = body[:first]
        clause = wrap_uses(selected)
        # The earlier profile pass already guards some implementation uses clauses.
        if not prefix.rstrip().endswith('{$IFDEF ENGLISH}'):
            clause = alternate(clause, match[0])
        files[filename] = front + separator + prefix + clause + body[last:]

    program = files['HOLIDAY.DPR']
    match = uses.search(program)
    assert match and '{$IFDEF ENGLISH}' in program[:match.start()]
    files['HOLIDAY.DPR'] = program[:match.start()] + wrap_uses(['Forms', 'WinProcs', *order]) + program[match.end():]


def fold_nested_edition_guards(text: str) -> str:
    """Keep only the reachable branch when an enclosing guard fixes the edition."""
    directive = re.compile(r'\{\$(?:(IFDEF|IFNDEF)\s+(\w+)|(ELSE|ENDIF))\}', re.I)
    # Each frame stores the known edition, whether its guard was folded,
    # and whether its current branch remains reachable.
    stack: list[tuple[bool | None, bool, bool]] = []
    output = []
    for line in text.splitlines(keepends=True):
        match = directive.fullmatch(line.strip())
        keep = True
        if match:
            opening, symbol, closing = match.groups()
            if opening:
                edition = stack[-1][0] if stack else None
                if symbol.upper() == 'ENGLISH':
                    selected = opening.upper() == 'IFDEF'
                    keep = edition is None
                    stack.append((selected if keep else edition, not keep, keep or edition == selected))
                else:
                    stack.append((edition, False, True))
            else:
                edition, folded, reachable = stack.pop()
                keep = not folded
                if closing.upper() == 'ELSE':
                    if folded:
                        reachable = not reachable
                    elif edition is not None and (not stack or stack[-1][0] is None):
                        edition = not edition
                    stack.append((edition, folded, reachable))
        if keep and all(reachable for _, _, reachable in stack):
            output.append(line)
    assert not stack
    return ''.join(output)


def annotate_addresses(text: str, file: str, metadata: dict) -> str:
    """Reference managed native identities without inventing addresses for helpers."""
    interface, separator, implementation = text.partition(r"""
implementation
""")
    if not separator:
        return text
    for (module, va), row in sorted(metadata.items()):
        if row.get("file") != file or not row.get("symbol"):
            continue
        pattern = r"(?mi)^[ \t]*(?:procedure|function|constructor|destructor)\s+" + re.escape(row["symbol"]) + r"\b"
        comment = f"{{ ADDRESS: {module} 0x{va:08x} }}\n"

        def _annotate(match, comment=comment):
            prev = match.string[:match.start()].splitlines()
            for previous in reversed(prev):
                binding = re.fullmatch(r"\{ ADDRESS: (\S+) 0x([0-9a-fA-F]+) \}", previous.strip())
                if not binding:
                    break
                if binding[1] == module:
                    if int(binding[2], 16) == va:
                        return match[0]
                    raise ValueError(f"Conflicting ADDRESS binding for {row['symbol']} in {file}; refresh metadata")
            return comment + match[0]

        implementation, count = re.subn(pattern, _annotate, implementation, count=1)
        if count != 1:
            raise ValueError(f"Native binding {module}.{va:#x} has no definition in {file}; refresh metadata")
    return interface + separator + implementation


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument(
        "--check", action="store_true", help="fail when the tree on disk is stale"
    )
    args = ap.parse_args()

    segments = ne_segments(ORIGINAL)
    if len(segments) != 35:
        raise SystemExit(f"expected 35 segments in {ORIGINAL}, found {len(segments)}")

    from rebrew.formats.dfm import Identifier, parse_forms
    from rebrew.formats.ne_analysis import NeImage

    image = NeImage(ORIGINAL)
    refs = {
        index: {fixup.target - 1 for fixup in image.fixups(index)
                if fixup.relocation_type & 3 == 0 and 1 <= fixup.target <= image.seg_count}
        for index, segment in enumerate(image.segment_records) if segment.flags & 0x0100
    }
    original = ORIGINAL.read_bytes()
    fields_by_class: dict[str, tuple[tuple[str, str], ...]] = {}
    handlers_by_class: dict[str, dict[str, str]] = {}
    for _offset, root, _end in parse_forms(original):
        fields_by_class[root.cls] = tuple((kid.name, kid.cls) for kid in root.kids)
        handlers: dict[str, str] = {}
        for comp in root.walk():
            for prop, value in comp.props:
                if prop.startswith("On") and isinstance(value, Identifier):
                    handlers[value.value] = prop
        handlers_by_class[root.cls] = handlers
    raw_segments = [
        original[start : start + length]
        for start, length in ne_segments_offsets(original)
    ]
    methods_by_class: dict[str, tuple[str, ...]] = {}
    for cls in FORM_ORDER:
        names = published_methods(raw_segments[segment_of_class(cls)], cls)
        if names:
            methods_by_class[cls] = tuple(names)

    units = generated_units()

    by_segment: dict[int, list[str]] = {}
    for index, name, _classes, _evidence in units:
        by_segment.setdefault(index, []).append(name)

    files: dict[str, str] = {}
    for index, name, classes, evidence in units:
        if not is_83_safe(f"{name}.PAS"):
            raise SystemExit(f"unit name {name} is not DOS 8.3 safe")
        targets = sorted(t for t in refs.get(index, ()) if t != index)
        # Data references create no relocation-derived sibling edge (round 627).
        # Delphi 1 permits implementation uses cycles. Add the measured
        # MAP DGROUP edges below, starting with the fill bodies.
        if index in (13, 17):
            targets = sorted(set(targets) | {22})
        # DARSTELL and ABRECHNE view MAP-owned DS storage.
        if index in (1, 10):
            targets = sorted(set(targets) | {22})
        # DATEN (index 2) reads MAP ModeButtonStates/MainScreenFormPtr at 2:2AC7/2ADE/2AF5.
        if index == 2:
            targets = sorted(set(targets) | {22})
        # MAP (index 22) far-calls RefreshOverviewMapArea at unrelocated 0x1504.
        # segment_refs misses 0xffff entries (round 705).
        if index == 22:
            targets = sorted(set(targets) | {23})
        # round 671 thin test: THINTERG (index 0) -> MAP
        if index == 0:
            targets = sorted(set(targets) | {22})
        # EREIGN reads MAP's object tables and isometric grid.
        if index == 18:
            targets = sorted(set(targets) | {22})
        # MenubildMouseDown reads MAP LeftScrollPressedBitmap/RightScrollPressedBitmap
        # (0x602a/0x602e). Later UEBERMAP bodies need boards 0x5504/0x5508/0x550c/0x5514.
        # Both uses clauses are implementation-only.
        if index == 23:
            targets = sorted(set(targets) | {22})
        # Round 712: KOMPASS (7) reads CompassFormPtr at 0x6620. HIGHSCOR (8)
        # reads HighscoreFormPtr/G6EE8 at 0x6ee0/0x6ee8. DATWIN (4) reads
        # MapWorkspacePointers[18] at 0x723a.
        if index in (4, 7, 8):
            targets = sorted(set(targets) | {22})
        # OBJEKT (19) reads Slots (0x6FD6), PrimaryActorTileStateMap (0x551C)
        # and CompactActorFrameTablePtr (0x6FC6), carved in round 771.
        # Same DGROUP dependency as rounds 627/665/712/770.
        if index == 19:
            targets = sorted(set(targets) | {22})
        # MONITOR (9), 9:0x1FFD, reads MAP's three-plane NewsTemplateTablePtrs,
        # NewsTitleTextPtr/NewsMediaNamesPtr line buffers, NewsQueuePtr records,
        # four VMT cells, derived scalars and TextFilesDirectory/GameDataPathHead/
        # BitmapPathHead line constants (round 781).
        if index == 9:
            targets = sorted(set(targets) | {22})
        library = [LIB_UNITS[t] for t in targets if t in LIB_UNITS]
        if index == 20:
            library.append("MMSystem")
        sibling: list[str] = []
        if index == 3:
            sibling.extend(["MAP", "DataVal"])
        for target in targets:
            owners = by_segment.get(target, ())
            if target == 6 and name != 'OPTIONEN':
                owners = ["GFX"]
            sibling.extend(owners)
        if index in (13, 15) and "DataVal" not in sibling:
            sibling.append("DataVal")
        # Round 786: DATWIN (index 4) reads DataVal's file-image cells -
        # ScenarioStateFlags[1], MapFacing and FacingRotationKeyBytes in 4:0x2e09 and its nested 2d31,
        # GameSpeedPeriod/StatusMessageTicks/ScheduledEventPhase in 4:0x1e9b (round 665/770/780/781 class,
        # visibility only, granted 2026-11-03; round-627 rule: data
        # references never create the edge; round-713 cost record: edges
        # cost nothing under the file-image measurement).
        if index == 4 and "DataVal" not in sibling:
            sibling.append("DataVal")
        # Round 665: named data cells (MapFacing/FourColumnFrameRotationBytes/SixColumnFrameRotationBytes) live in DataVal.
        if index == 10 and "DataVal" not in sibling:
            sibling.append("DataVal")
        # Round 771: OBJEKT's phase-indexed arms read MapFacing at 0x7C, the byte
        # DataVal owns (round 665 rule). Stated now rather than with those arms so
        # the file-image order cost is measured on its own, with no body riding it.
        if index == 19 and "DataVal" not in sibling:
            sibling.append("DataVal")
        # Round 770: EREIGN reads DataVal's file-image cells (MapFacing at 0x7c,
        # Data0000_0000[0x55]); the addresses already match, only the name
        # was missing (round 665 rule).
        if index == 18 and "DataVal" not in sibling:
            sibling.append("DataVal")
        # Round 780: GFX reads DataVal's 0x174b table in AdvanceCalendarDay; the
        # file-image address already matches, only the name was missing
        # (round 665 rule, lead-approved for this body).
        if index == 6 and "DataVal" not in sibling:
            sibling.append("DataVal")
        if index == 6 and 'OPTIONEN' not in sibling:
            sibling.append('OPTIONEN')
        if index == 14 and 'OPTIONEN' not in sibling:
            sibling.append('OPTIONEN')
        if index == 14 and "WinProcs" not in sibling:
            sibling.append("WinProcs")
        if index == 6:
            for win_unit in ("WinProcs", "WinTypes"):
                if win_unit not in sibling:
                    sibling.append(win_unit)
        if index == 14 and "MAP" not in sibling:
            sibling.append("MAP")
        if index == 14 and "DataVal" not in sibling:
            sibling.append("DataVal")
        # Round 713: MAP's six file-backed stand-ins (TerrainPresetRow/TerrainPresetColumn/TerrainGeneratorMode/
        # GeneratedRiverCount/TerrainSlopeTableOffsets/SlopeCornerHeightDeltas) move to DataVal's interface as absolute aliases,
        # so MAP's bodies need the name (round 627 rule: state the edge).
        if index == 22 and "DataVal" not in sibling:
            sibling.append("DataVal")
        # Round 665 class, lead-approved: the landings are read from OPTION
        # (segment 12) and the program unit (segment 0), visibility only.
        # MONITOR reads opcode-identified rectangle words in the logical data image.
        if index in (9, 12) and "DataVal" not in sibling:
            sibling.append("DataVal")
        # Lead-approved 2026-10-31 (round-627/665/770/780 class): 29F0 reads
        # DisplayWidth/DisplayHeight landed in key 22. Implementation clause, visibility only,
        # edges cost nothing (round 713 step-1 measurement).
        if index == 12 and "MAP" not in sibling:
            sibling.append("MAP")
        # Same approval class (round-627/665, visibility only): 19DF reads
        # BackgroundFormPtr in MAP; data-globals confirmed the placement 2026-10-31
        # (0x6456..0x6459 Pointer, WindowUiStateStorage next, no carve).
        if index == 11 and "MAP" not in sibling:
            sibling.append("MAP")
        if index in (9, 11) and "UIBASE" not in sibling:
            sibling.append("UIBASE")
        # Resolve START's option and scenario references through the data-owner map.
        if index == 11 and "DataVal" not in sibling:
            sibling.append("DataVal")
        if index == 8 and "DataVal" not in sibling:
            sibling.append("DataVal")
        if index == 8 and "WinProcs" not in sibling:
            sibling.append("WinProcs")
        if index == 8 and "Dialogs" not in sibling:
            sibling.append("Dialogs")
        if name == "DUMMY" and "BACKGROU" not in sibling:
            sibling.append("BACKGROU")
        if index in (0, 2) and "DataVal" not in sibling:
            sibling.append("DataVal")
        # Round 665 rule, re-approved: ANIM reads DataVal's file-image cells
        # (MapFacing and actor-processing flags); the addresses already
        # match, only the name was missing.
        if index == 17 and "DataVal" not in sibling:
            sibling.append("DataVal")
        # Round 713: UEBERMAP (index 23) reads DataVal's 0x7C cell (MapFacing, 39B1's row);
        # 0x64bf/0x64c0 wait behind it in 17CF's row. Implementation clause, visibility
        # only: round 713 step-1 measured that these edges cost nothing (round 665 rule).
        if index == 23 and "DataVal" not in sibling:
            sibling.append("DataVal")
        if index == 5 and "DATAVAL" not in sibling:
            sibling.append("DATAVAL")
        if index == 24 and "WinProcs" not in sibling:
            sibling.append("WinProcs")
        if index == 4:
            sibling.extend(name for name in ("WinProcs", "WinTypes") if name not in sibling)
        if index == 17 and "WinProcs" not in sibling:
            sibling.append("WinProcs")
        if index == 23 and "WinProcs" not in sibling:
            sibling.append("WinProcs")
        if index == 16:
            for support in ("WinProcs", "DataVal"):
                if support not in sibling:
                    sibling.append(support)
        # ABRECHNE 062C uses the individually checked scalar flag at 114.
        if index == 1 and "DataVal" not in sibling:
            sibling.append("DataVal")
        # DARSTELL coordinate backing awaits the logical iterated-data owner.
        if index == 10 and "WinProcs" not in sibling:
            sibling.append("WinProcs")
        if index == 8 and "BACKGROU" not in sibling:
            sibling.append("BACKGROU")
        if index == 3:
            sibling.extend(["WinProcs", "WinTypes", "BACKGROU", "MMSystem"])
        if index == 20 and "MAP" not in sibling:
            sibling.append("MAP")
        if index in (7, 20, 21) and "DataVal" not in sibling:
            sibling.append("DataVal")
        if index == 22 and "OBJEKT" not in sibling:
            sibling.append("OBJEKT")
        if index == 9 and "OBJEKT" not in sibling:
            sibling.append("OBJEKT")
        if index in (7, 9, 12, 20) and "WinProcs" not in sibling:
            sibling.append("WinProcs")
        if index in (7, 9, 12) and "WinTypes" not in sibling:
            sibling.append("WinTypes")
        if classes:
            note = ", ".join(
                f"form {cls} (component count {len(fields_by_class.get(cls, ()))})"
                for cls in classes
            )
        else:
            note = evidence
        files[f"{name}.PAS"] = unit_source(
            name,
            index,
            segments[index][1],
            classes,
            note,
            library,
            sibling,
            fields_by_class,
            methods_by_class,
            handlers_by_class,
        )

    files["HOLIDAY.DPR"] = program_source(units)
    for name in ("GRAPHICS.PAS", "SDKPRIM.INC"):
        files[name] = (REPO / "src/runtime" / name).read_text(encoding="utf-8")
    split_startup_units(files)
    import gen_data
    gen_data.distribute_sources(files, gen_data.decompile.Image(gen_data.decompile.ORIGINAL), wrap_uses)
    from rebrew.metadata.functions import load_metadata
    metadata = load_metadata(REPO)
    menu_interface, separator, menu_implementation = files["DATMENU.PAS"].partition(r"""
implementation
""")
    assert separator
    menu_interface += r"""
{$IFDEF ENGLISH}
procedure DeleteSelectedMapFile(var MenuState: TFileMenuControlView);
{$ENDIF}
"""
    delete_anchor = r"""
{$F-}
procedure ClearFileMenuListHead;"""
    assert menu_implementation.count(delete_anchor) == 1
    menu_implementation = menu_implementation.replace(
        delete_anchor,
        r"""
{$IFDEF ENGLISH}
{$F+}
""" + _ENGLISH_MAP_DELETE_BODY + "{$ENDIF}\n" + delete_anchor,
    )
    files["DATMENU.PAS"] = menu_interface + separator + menu_implementation
    score_anchor = "\nprocedure THighScoreCategory0Toggle.Activate;"
    assert files["HIGHSCOR.PAS"].count(score_anchor) == 1
    files["HIGHSCOR.PAS"] = files["HIGHSCOR.PAS"].replace(
        score_anchor, _ENGLISH_HIGH_SCORE_CALLBACK_BODIES + score_anchor, 1)
    compose_english_source_profiles(files, gen_data.DATA_UNIT_ORDER)
    compose_english_layout_partitions(files)
    files = {name: fold_nested_edition_guards(text) for name, text in files.items()}
    files = {name: annotate_addresses(text, f"src/main/{name}", metadata)
             for name, text in files.items()}

    # A previous run's units whose names changed (a segment split into per-form
    # units) would otherwise linger and still be staged into the build.
    manifest = SRC / ".gen_tree_files"
    if manifest.is_file():
        for previous in manifest.read_text(encoding="utf-8").split():
            if previous not in files:
                (SRC / previous).unlink(missing_ok=True)
    stale = []
    SRC.mkdir(parents=True, exist_ok=True)
    for name, text in files.items():
        path = SRC / name
        if path.is_file() and path.read_text(encoding="utf-8") == text:
            continue
        stale.append(name)
        if not args.check:
            path.write_text(text, encoding="utf-8")
    if args.check and stale:
        print("stale: " + ", ".join(sorted(stale)), file=sys.stderr)
        return 1
    if not args.check:
        manifest.write_text("\n".join(sorted(files)) + "\n", encoding="utf-8")
    print(f"{'wrote' if not args.check else 'checked'} {len(files)} file(s) in {SRC}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
