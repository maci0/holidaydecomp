"""Full native-body checks; addresses and call fixups remain separate evidence."""
from copy import copy
from functools import cache
from pathlib import Path
import re
import unittest
from unittest.mock import patch
from rebrew.metadata.functions import load_metadata

import gen_rebrew_functions

import decompile
import byte_match
import pascal_source
from native_test_data import flat_data_references, with_unit_declarations

ROOT = Path(__file__).resolve().parent.parent

# Lightweight Win16 control stubs matching UIBASE.TBitmapButton (278 B) and
# UIBASE.TBitmapSlider (62 B) field offsets and virtual slots for isolated probes.
MENU_CONTROL_STUBS = """type
  TMenuControlStub = object
    Top, Left, Width, Height: Integer;
    Enabled: Byte;
    procedure Activate; virtual;
    procedure Enable(Control: Pointer); virtual;
    procedure Disable(Control, Bitmap: Pointer); virtual;
    procedure Draw(Control: Pointer); virtual;
    procedure RestoreBackground(Control, Bitmap: Pointer); virtual;
  end;
  TMenuButtonStub = object(TMenuControlStub)
    BitmapButtonFields: array[0..266] of Byte;
    function MouseDown(X, Y: Integer; Control: Pointer): Boolean; virtual;
    function MouseUp(X, Y: Integer; Control: Pointer): Boolean; virtual;
  end;
  TMenuScrollStub = object(TMenuControlStub)
    SliderPrefixBeforeMinimum: array[0..24] of Byte;
    Minimum: LongInt;
    Maximum: LongInt;
    Value: LongInt;
    SliderTailAfterValue: array[0..13] of Byte;
  end;
"""
MENU_CONTROL_STUB_IMPLS = """procedure TMenuControlStub.Activate; begin end;
procedure TMenuControlStub.Enable(Control: Pointer); begin end;
procedure TMenuControlStub.Disable(Control, Bitmap: Pointer); begin end;
procedure TMenuControlStub.Draw(Control: Pointer); begin end;
procedure TMenuControlStub.RestoreBackground(Control, Bitmap: Pointer); begin end;
function TMenuButtonStub.MouseDown(X, Y: Integer; Control: Pointer): Boolean; begin MouseDown := False; end;
function TMenuButtonStub.MouseUp(X, Y: Integer; Control: Pointer): Boolean; begin MouseUp := False; end;
"""


# Unit-level constants and types that probes of a segment's routines declare locally.
PROBE_UNIT_DECLARATIONS = {
    1: ('ABRECHNE', ('MaximumPercent', 'PercentDivisor')),
    10: ('DARSTELL', ('LastViewportColumn', 'LastRotationIndex',
                      'TRiverRotationRows', 'TRoadRotationRows',
                      'TRatingMarkRectangleWords', 'TOwnerMarkRectangleWords')),
}


def _probe_text(segment, text):
    unit, names = PROBE_UNIT_DECLARATIONS.get(segment, (None, ()))
    if not unit:
        return text
    chosen = []
    while True:  # the names the routine uses, then those their declarations use
        used = {word.lower() for word in re.findall(r'\w+', with_unit_declarations(text, unit, *chosen))}
        grown = [n for n in names if n.lower() in used]
        if grown == chosen:
            return with_unit_declarations(text, unit, *chosen)
        chosen = grown


@cache
def _segment_routines(segment):
    # Probes compile the German arm of one-line call-owner guards, declare the unit-level
    # names above, and bind flat data globals through `DataVal.`, as flat_data_references does.
    return {routine_name(header): (header, flat_data_references(
                re.sub(r'\{\$IFDEF EXPANDED\}[^{\n]*\{\$ELSE\}([^{\n]*)\{\$ENDIF\}', r'\1',
                       _probe_text(segment, text))))
            for header, text in pascal_source.segment_routines(segment)}


def routine_name(header):
    return re.match(r'(?:procedure|function|constructor|destructor)\s+([\w.]+)', header, re.I)[1]


def routine(segment, name):
    """(header, full text) of a committed routine, by bare name or by any declaration of it."""
    return _segment_routines(segment)[routine_name(name) if ' ' in name else name]

LIST_GLOBALS = """type TTileByteGrid=array[0..0,0..250] of Byte;PTileByteGrid=^TTileByteGrid;
var RegionAccountingCursor:Pointer;
 LodgingReferenceCursor:Pointer;
 FacilityReferenceCursor:Pointer;
 LodgingAccountingCursor:Pointer;
 FacilityAccountingCursor:Pointer;
 PlacementValueCursor:Pointer;AccountingTotal:LongInt;
 Gap4C9A:array[0..$879]of Byte;TileOwnerIdMap:PTileByteGrid;
 Gap5518:array[0..$19EF]of Byte;
 PlacementHeadOffset,PlacementHeadSelector,RegionHeadOffset,RegionHeadSelector:Word;\n LodgingHeadOffset,LodgingHeadSelector:Word;\n FacilityHeadOffset,FacilityHeadSelector:Word;
 Gap6F18:array[0..$455]of Byte;BuildingPricesPtr,BuildingAttributesPtr:Pointer;Anchor:Word;
"""


def add_accounting_probe_types(source):
    map_source = (ROOT / 'src/main/MAP.PAS').read_text()
    bounds = re.search(r'  TAccountingBoundValues =[^\n]+\n  PAccountingBoundValues =[^\n]+', map_source).group()
    text = source.read_text().replace('DATEN.AccountingScoreState', 'AccountingScoreState')
    source.write_text(text.replace('\nimplementation\n',
        '\nimplementation\ntype\n' + bounds + '\n', 1))


def add_tourist_tile_probe_types(source):
    uibase = (ROOT / 'src/main/UIBASE.PAS').read_text()
    footprint = re.search(r'  TMultiTileFootprintView = packed record\n.*?\n  end;', uibase, re.S).group()
    nodes = re.search(r'  TRegionTilePoint = packed record\n.*?  PPlacementNode =', uibase, re.S).group()
    nodes = nodes.rsplit('  PPlacementNode =', 1)[0]
    text = source.read_text().replace('GFX.TByteIndexedFootprints', 'TByteIndexedFootprints')
    text = text.replace('GFX.PFootprintViews', 'PFootprintViews').replace('SCHLUSS.', '')
    declarations = (footprint + '\n' + nodes +
        '  TPackedTilePosition = TRegionTilePoint;\n'
        '  TByteIndexedFootprints = array[0..255] of TMultiTileFootprintView;\n'
        '  TFootprintViews = array[0..126] of TMultiTileFootprintView;\n'
        '  PFootprintViews = ^TFootprintViews;\n')
    if 'implementation\ntype ' in text:
        source.write_text(text.replace('implementation\ntype ',
                                       'implementation\ntype\n' + declarations, 1))
    else:
        source.write_text(text.replace('implementation\nvar ',
                                       'implementation\ntype\n' + declarations + 'var ', 1))
    add_accounting_aliases(source)


def add_finance_constants(source):
    owner = (ROOT / 'src/main/GELDMENU.PAS').read_text()
    start = owner.index('const\n  FinanceTakeLoanLabelIndex')
    constants = owner[start:owner.index('\ntype\n', start)]
    source.write_text(source.read_text().replace('\nimplementation\n', '\nimplementation\n' + constants + '\n', 1))


def add_shared_text_pointers(source):
    text = source.read_text()
    anchor = 'SharedTextPointerStorage:array[0..19]of Byte;'
    assert text.count(anchor) == 1
    text = text.replace('\nimplementation\n', '\nimplementation\ntype\n'
        '  PShortString = ^string;\n'
        '  TCommonMenuCaptions = array[0..24] of string;\n'
        '  PCommonMenuCaptions = ^TCommonMenuCaptions;\n'
        '  TMenuTextLines = array[0..10] of String[255];\n'
        '  PMenuTextLines = ^TMenuTextLines;\n', 1)
    source.write_text(text.replace(anchor, anchor + '\n'
        'SharedTextPointers:packed record CommonCaptionsPtr:PCommonMenuCaptions; CurrencyTextPtr:PShortString; end\n'
        ' absolute SharedTextPointerStorage;\n', 1))


def add_actor_finance_views(source):
    actor_status = re.search(r'  TActorStatusTable = packed record\n.*?\n  end;',
                             (ROOT / 'src/main/MAP.PAS').read_text(), re.S).group()
    probe_source = source.read_text().replace('MAP.TActorStatusTable', 'TActorStatusTable').replace(
        'MAP.PActorStatusTable', 'PActorStatusTable').replace(
        'ActorStatusPtr:Pointer;', 'ActorStatusPtr:PActorStatusTable;').replace(
        'MAP.FinanceTerms', 'FinanceTerms')
    probe_source = probe_source.replace('implementation\nvar ',
        'implementation\ntype\n' + actor_status + '\n'
        '  PActorStatusTable = ^TActorStatusTable;\n'
        '  TFinanceTerms = packed record Prefix: array[0..11] of Byte; LoanLimit: LongInt; end;\nvar ', 1)
    probe_source = probe_source.replace('FinanceParametersStorage:array[0..23]of Byte;',
        'FinanceParametersStorage:array[0..23]of Byte;\n FinanceTerms:TFinanceTerms absolute FinanceParametersStorage;\n', 1)
    source.write_text(probe_source)


def source_types(unit, *names):
    """Slice each named type declaration, single-line or record/class/object, from a unit."""
    text = (ROOT / 'src/main' / (unit if '.' in unit else unit + '.PAS')).read_text()
    parts = []
    for name in names:
        match = re.search(rf'(?m)^  {name} =[^\n]*\n', text)
        assert match, f'{unit}.{name}'
        end = match.end()
        if re.search(r'\b(record|class|object)\b', match.group()) and not match.group().rstrip().endswith('end;'):
            end = text.index('\n  end;\n', end) + len('\n  end;\n')
        parts.append(text[match.start():end])
    return ''.join(parts)


def add_types(source, declarations):
    text = source.read_text()
    assert text.count('\nimplementation\n') == 1
    source.write_text(text.replace('\nimplementation\n', '\nimplementation\n' + declarations, 1))
    add_accounting_aliases(source)


RENDER_TABLE_TYPES = 'type\n' + source_types('UIBASE', 'TBuildingSpritePosition', 'TSlopeRotationRows', 'TRiverRotations',
                                              'TRoadRotations', 'TRatingMarkRectangleTableWords',
                                              'TOwnerMarkRectangleTableWords', 'PSlopeRotationRows',
                                              'PRiverRotations', 'PRoadRotations',
                                              'PRatingMarkRectangleWords', 'POwnerMarkRectangleWords') + source_types('MAP', 'TViewportColumnOffsets', 'TViewportRowOffsets', 'TViewportSteps')
# Unit-level ABRECHNE, SCHLUSS and UBERMENU types that recovered bodies name.
ACCOUNTING_TYPES = 'type\n' + (source_types('UIBASE', 'TPlacementBaseScore', 'TPlacementTileRuleView',
                                            'TPlacementTileRuleTable', 'PPlacementTileRuleTable',
                                            'TByteIndexedPlacementRules', 'PByteIndexedPlacementRules',
                                            'TBuildingPriceView', 'TBuildingPriceTable', 'PBuildingPriceTable',
                                            'TByteIndexedBuildingPrices', 'PByteIndexedBuildingPrices')
                               ).replace('GFX.', '')
REGION_TYPES = 'type\n' + source_types('UIBASE', 'TRegionStatisticsRow', 'TRegionStatistics',
                                       'PRegionChildCoordinatesView', 'TRegionChildCoordinatesView',
                                       'TRegionTilePoint', 'PLodgingNode', 'TLodgingNode',
                                       'PFacilityNode', 'TFacilityNode', 'PPlacementNode',
                                       'TPlacementNode', 'PRegionChildReference', 'TRegionChildReference',
                                       'PRegionState', 'TRegionState')
MENU_ENTRY_TYPES = 'type\n' + source_types('UIBASE', 'PMenuEntryView', 'TMenuEntryView', 'TMenuEntryTable',
                                           'PMenuEntryTable', 'TMenuTextLines', 'PMenuTextLines')
# Field view of the menu form: each control object becomes its equal-size stub
# so fields keep native offsets and virtual slots without pulling in UIBASE/DATEN.
MENU_FORM_VIEW = re.sub(r'(?s)  public\n.*?(?=  end;)', '', source_types('UBERMENU', 'Tumenuform'))
MENU_FORM_VIEW = re.sub(r'\bTMenu(?:Repair|Locate|Decrease|Increase|Close)Button\b', 'TMenuButtonStub',
                        MENU_FORM_VIEW).replace('TMenuScrollBar', 'TMenuScrollStub')
MENU_FORM_USES = 'uses WinTypes,Classes,Controls,Forms,Graphics,ExtCtrls;\n'


def add_accounting_aliases(source):
    text = source.read_text()
    impl_pos = text.index('\nimplementation\n')
    var_pos = text.find('\nvar ', impl_pos)
    if var_pos == -1:
        var_pos = text.find('\nvar\n', impl_pos)
    if var_pos != -1:
        ends = [p for p in (text.find('\nprocedure ', var_pos), text.find('\nfunction ', var_pos),
                            text.find('\n{$F', var_pos)) if p != -1]
        end_pos = min(ends)
        prefix, body, suffix = text[:var_pos], text[var_pos:end_pos], text[end_pos:]
        typed_patterns = [
            (r'PlacementHeadOffset\s*,\s*PlacementHeadSelector\s*,\s*Anchor\s*:\s*Word;',
             'PPlacementNode', 'PlacementHeadOffset:PPlacementNode;Anchor:Word;'),
            (r'PlacementHeadOffset\s*,\s*PlacementHeadSelector\s*,\s*RegionHeadOffset\s*,\s*RegionHeadSelector\s*:\s*Word;',
             'PPlacementNode', 'PlacementHeadOffset:PPlacementNode;RegionHeadOffset:PRegionState;'),
            (r'PlacementHeadOffset\s*,\s*PlacementHeadSelector\s*,\s*RegionHeadOffset\s*,\s*RegionHeadSelector\s*:\s*Word;',
             'PRegionState', 'PlacementHeadOffset:Pointer;RegionHeadOffset:PRegionState;'),
            (r'LodgingHeadOffset\s*,\s*LodgingHeadSelector\s*:\s*Word;', 'PLodgingNode', 'LodgingHeadOffset:PLodgingNode;'),
            (r'FacilityHeadOffset\s*,\s*FacilityHeadSelector\s*,\s*Anchor\s*,\s*Marker\s*:\s*Word;',
             'PFacilityNode', 'FacilityHeadOffset:PFacilityNode;Anchor,Marker:Word;'),
            (r'FacilityHeadOffset\s*,\s*FacilityHeadSelector\s*:\s*Word;', 'PFacilityNode', 'FacilityHeadOffset:PFacilityNode;'),
            (r'LodgingHeadOffset\s*,\s*LodgingHeadSelector\s*,\s*FacilityHeadOffset\s*,\s*FacilityHeadSelector\s*:\s*Word;',
             'PLodgingNode', 'LodgingHeadOffset:PLodgingNode;FacilityHeadOffset:PFacilityNode;'),
            (r'RegionHeadOffset\s*:\s*(?:array\[0\.\.3\]\s*of\s*Byte|Pointer);', 'PRegionState', 'RegionHeadOffset:PRegionState;'),
            (r'LodgingHeadOffset\s*:\s*(?:array\[0\.\.3\]\s*of\s*Byte|Pointer);', 'PLodgingNode', 'LodgingHeadOffset:PLodgingNode;'),
            (r'FacilityHeadOffset\s*:\s*(?:array\[0\.\.3\]\s*of\s*Byte|Pointer);', 'PFacilityNode', 'FacilityHeadOffset:PFacilityNode;'),
            (r'PlacementHeadOffset\s*:\s*(?:array\[0\.\.3\]\s*of\s*Byte|Pointer);', 'PPlacementNode', 'PlacementHeadOffset:PPlacementNode;'),
            (r'RegionAccountingCursor\s*:\s*Pointer;', 'PRegionState', 'RegionAccountingCursor:PRegionState;'),
            (r'LodgingAccountingCursor\s*:\s*Pointer;', 'PLodgingNode', 'LodgingAccountingCursor:PLodgingNode;'),
            (r'FacilityAccountingCursor\s*:\s*Pointer;', 'PFacilityNode', 'FacilityAccountingCursor:PFacilityNode;'),
            (r'PlacementValueCursor\s*:\s*Pointer;', 'PPlacementNode', 'PlacementValueCursor:PPlacementNode;'),
            (r'LodgingReferenceCursor\s*:\s*Pointer;', 'PRegionChildReference', 'LodgingReferenceCursor:PRegionChildReference;'),
            (r'FacilityReferenceCursor\s*:\s*Pointer;', 'PRegionChildReference', 'FacilityReferenceCursor:PRegionChildReference;'),
            (r'GlobalStatisticsPtr\s*:\s*Pointer;', 'PGlobalStatistics', 'GlobalStatisticsPtr:PGlobalStatistics;'),
            (r'BuildingPricesPtr\s*,\s*BuildingAttributesPtr\s*:\s*Pointer;', 'PByteIndexedBuildingPrices',
             'BuildingPricesPtr:PByteIndexedBuildingPrices;\n  BuildingAttributesPtr:PByteIndexedPlacementRules;'),
            (r'BuildingPricesPtr\s*,\s*BuildingAttributesPtr\s*:\s*Pointer;', 'PBuildingPriceTable',
             'BuildingPricesPtr:PBuildingPriceTable;\n  BuildingAttributesPtr:PPlacementTileRuleTable;'),
            (r'BuildingPricesPtr\s*:\s*Pointer;', 'PByteIndexedBuildingPrices', 'BuildingPricesPtr:PByteIndexedBuildingPrices;'),
            (r'BuildingPricesPtr\s*:\s*Pointer;', 'PBuildingPriceTable', 'BuildingPricesPtr:PBuildingPriceTable;'),
            (r'BuildingAttributesPtr\s*:\s*Pointer;', 'PByteIndexedPlacementRules', 'BuildingAttributesPtr:PByteIndexedPlacementRules;'),
            (r'BuildingAttributesPtr\s*:\s*Pointer;', 'PPlacementTileRuleTable', 'BuildingAttributesPtr:PPlacementTileRuleTable;'),
            (r'TileRenderDefinitionsPtr\s*:\s*Pointer;', 'PTileRenderDefinitions', 'TileRenderDefinitionsPtr:PTileRenderDefinitions;'),
            (r'TileRenderDefinitionsPtr\s*:\s*Pointer;', 'PByteIndexedFootprints', 'TileRenderDefinitionsPtr:PByteIndexedFootprints;'),
            (r'TileRenderDefinitionsPtr\s*:\s*Pointer;', 'PFootprintViews', 'TileRenderDefinitionsPtr:PFootprintViews;'),
        ]
        for pattern, typ, new in typed_patterns:
            if re.search(rf'\b{typ}\b', prefix):
                body = re.sub(pattern, new, body)
        if (re.search(r'\bGameCalendar\b', body) and re.search(r'\bPCalendarState\b', prefix)
                and 'Calendar: PCalendarState absolute GameCalendar;' not in body):
            body += '\n  Calendar: PCalendarState absolute GameCalendar;\n'
        source.write_text(prefix + body + suffix)


def add_region_types(source):
    source.write_text(source.read_text().replace('SCHLUSS.', '').replace('UIBASE.', ''))
    add_types(source, REGION_TYPES)
    add_accounting_aliases(source)


def add_finance_terms(source):
    text = source.read_text().replace('MAP.FinanceTerms', 'FinanceTerms')
    storage = re.search(r'FinanceParametersStorage\s*:\s*array\[0\.\.23\]\s*of Byte;', text).group()
    assert text.count(storage) == 1
    source.write_text(text.replace(storage, storage +
                                   '\n FinanceTerms:TFinanceTerms absolute FinanceParametersStorage;\n', 1))
    add_types(source, 'type\n' + source_types('MAP', 'TFinanceTerms'))


def menu_form_declaration(*methods):
    if not methods:
        return MENU_FORM_VIEW
    header = '  public\n' + ''.join(f'    {m}\n' for m in methods)
    return MENU_FORM_VIEW.replace('  end;\n', header + '  end;\n', 1)


def add_menu_aliases(source):
    text = source.read_text()
    impl_pos = text.index('\nimplementation\n')
    var_pos = text.find('\nvar ', impl_pos)
    if var_pos == -1:
        var_pos = text.find('\nvar\n', impl_pos)
    if var_pos != -1:
        end_pos = min(p for p in (text.find('\nprocedure ', var_pos), text.find('\nfunction ', var_pos),
                                  text.find('\n{$F', var_pos)) if p != -1)
        var_block = text[var_pos:end_pos]
        var_block = re.sub(r'\bMenuMode\s*:\s*Word;', 'MenuMode:SmallInt;', var_block)
        var_block = re.sub(
            r'MenuSelectedIndex\s*,\s*MenuEntriesOffset\s*,\s*Gap6FC2\s*,\s*MenuLastEntryIndex\s*,\s*Anchor\s*:\s*Word;',
            'MenuSelectedIndex:SmallInt;MenuEntriesPtr:PMenuEntryTable;\n  MenuLastEntryIndex:SmallInt;Anchor:Word;',
            var_block)
        var_block = re.sub(
            r'MenuSelectedIndex\s*,\s*MenuEntriesOffset\s*,\s*MenuEntriesSelector\s*,\s*MenuLastEntryIndex\s*:\s*Word;',
            'MenuSelectedIndex:SmallInt;MenuEntriesPtr:PMenuEntryTable;\n  MenuLastEntryIndex:SmallInt;',
            var_block)
        var_block = re.sub(
            r'MenuWindowOffset\s*,\s*G6FB6\s*,\s*MenuMode\s*:\s*Word;',
            'MenuWindowOffset,G6FB6:Word;MenuMode:SmallInt;',
            var_block)
        var_block = re.sub(r'MenuTextTablePointer\s*:\s*array\[0\.\.3\]\s*of\s*Byte;', 'MenuTextTablePtr:PMenuTextLines;', var_block)
        aliases = [
            ('MenuWindowOffset', '  MenuForm: Tumenuform absolute MenuWindowOffset;\n'),
        ]
        extra = ''.join(decl for sym, decl in aliases
                        if re.search(rf'\b{sym}\b', var_block)
                        and decl.strip() not in text
                        and 'Tumenuform' in text)
        text = text[:var_pos] + var_block + ('\n' + extra if extra else '') + text[end_pos:]
        source.write_text(text)


def add_menu_form_view(source, *methods):
    text = source.read_text()
    anchor = '    SliderTailAfterValue: array[0..13] of Byte;\n  end;\n'
    assert text.count(anchor) == 1
    source.write_text(text.replace(anchor, anchor + menu_form_declaration(*methods), 1))
    add_menu_aliases(source)


@unittest.skipUnless((ROOT / 'original/holiday.exe').is_file() and
                     (ROOT / 'bin/main/HOLIDAY.EXE').is_file(),
                     'local reference and rebuilt images required')
class LaneBodiesTest(unittest.TestCase):
    def test_generated_interfaces_follow_native_return_conventions(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        metadata = load_metadata(ROOT)
        cases = {1: (0x2, 0xA2, 0x134, 0x1D2, 0x297, 0x42B, 0x512, 0x5D9, 0x62C, 0x660, 0x709, 0x829, 0x907, 0x97F, 0xA56, 0xB0B, 0xC6E, 0xD10, 0xDE9, 0xEA1, 0xF37, 0x15DD, 0x16BE, 0x179F, 0x1848, 0x19EA, 0x1A52, 0x1A81, 0x1AEA, 0x1B4B, 0x1BF7, 0x4F64, 0x5212, 0x5307, 0x539F, 0x54C0, 0x55EE, 0x57DC, 0x582F),
                 10: (0x2, 0x74, 0x144, 0x75E, 0xE68, 0x21F9, 0x245B, 0x264D, 0x2697, 0x26AE, 0x26C8, 0x2700, 0x271B, 0x2D4C, 0x2DF8, 0x2EAA, 0x313A),
                 16: (0x123, 0x14C, 0x17F, 0x1B2, 0x235, 0x2BC, 0x2D9, 0xBE9, 0xBFB, 0xE8B, 0xE92, 0xEA8, 0x1141, 0x145F, 0x1B24, 0x2831, 0x3195, 0x31ED, 0x3216, 0x3C3C, 0x3C6D)}
        for segment, offsets in cases.items():
            unit = {1: 'ABRECHNE', 10: 'DARSTELL', 16: 'UBERMENU'}[segment]
            interface = (ROOT / f'src/main/{unit}.PAS').read_text().split('\nimplementation', 1)[0]
            functions = {f.offset: f for f in decompile.discover(native.segments[segment])}
            for offset in offsets:
                with self.subTest(segment=segment, offset=hex(offset)):
                    function = functions[offset]
                    if (segment,offset)==(10,0xE68):
                        function = copy(function)
                        function.end = 0x21B7  # The false prologue starts inside a far-call operand.
                    body = decompile.procedure_body(native.segments[segment], function)
                    self.assertIn(body[-1].mnemonic, ('ret', 'retf'))
                    symbol = metadata['MAIN', segment * 0x10000 + offset]['symbol']
                    declaration_scope = interface
                    if '.' in symbol:
                        owner, symbol = symbol.rsplit('.', 1)
                        declaration_scope = re.search(r'\b' + re.escape(owner) +
                                                      r'\s*=\s*(?:object|class)\b.*?\bend;', interface, re.S).group()
                    exposed = bool(re.search(r'\b(?:procedure|function)\s+' + symbol + r'\b', declaration_scope))
                    self.assertEqual(exposed, body[-1].mnemonic == 'retf')

    def test_near_vmt_slot_is_never_masked_as_a_global_address(self):
        native = decompile.Image(ROOT/'original/holiday.exe')
        altered = copy(native)
        altered.segments = list(native.segments)
        altered.segments[16] = copy(native.segments[16])
        data = bytearray(native.segments[16].data)
        self.assertEqual(data[0xEA8+125:0xEA8+128],bytes.fromhex('ff5d0c'))
        data[0xEA8+127] = 0x14
        altered.segments[16].data = bytes(data)
        self.assertNotIn((16,0xEA8),self.body_matches(native,altered,16,0xEA8,655))

    def test_anchor_checks_reject_an_uncovered_native_data_operand(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        with self.assertRaises(AssertionError):
            self.assert_anchor_fields(native, [], 0x62C, 52, (), 0x70)

    def compile_widget_probe(self, source, tag, call, dcc_args):
        text = source.read_text()
        self.assertTrue(text.endswith('end.\n'))
        source.write_text(text[:-5]+'\n'+MENU_CONTROL_STUB_IMPLS+'\nend.\n')
        return byte_match.compile_probe(source,tag,call,dcc_args)

    def test_menu_initialization_preserves_bitmap_arguments_and_vmt_bindings(self):
        import hashlib
        import struct
        from test_native_recovery import _linked_symbols, _table_targets
        native, rebuilt = decompile.Image(ROOT/'original/holiday.exe'), decompile.Image(ROOT/'bin/main/HOLIDAY.EXE')
        self.assertEqual(hashlib.sha256(native.data).hexdigest(),
                         'dfdfe07f7cc34cc1717c1a1419f2ab773a13d074e8bbcb0d33659c3e6575dd07')
        scroll = ((16,0xBE9),(24,0xBA),(24,0xE4),(24,0xAEC),(24,0x11D),(2,0x17F0),(2,0x1808),(2,0x1820))
        tail = ((24,0xBA),(24,0xE4),(2,0x1432),(24,0x11D),(2,0x14C1),(2,0x14F7))
        rows = [(0x32A0,62,scroll)]+[(base,278,((16,action),)+tail) for base,action in
                ((0x32C8,0x14C),(0x32EC,0x17F),(0x3310,0x1B2),(0x3334,0x235),(0x3358,0x2BC))]
        symbols, _ = _linked_symbols()
        metadata = load_metadata(ROOT)
        for base, size, providers in rows:
            self.assertEqual(tuple(_table_targets(native,base,len(providers))),providers)
            self.assertEqual(rebuilt.data_segment().at(base,8),struct.pack('<HHI',size,-size&0xFFFF,0))
            wanted=[]
            for segment,offset in providers:
                row=metadata['MAIN',segment*0x10000+offset]
                wanted.append(symbols[Path(row['file']).stem.upper()+'.'+row['symbol']])
            self.assertEqual(_table_targets(rebuilt,base,len(providers)),wanted)

    def ne_pointer_target(self, data, records, offset):
        if offset in records:
            record = records[offset]
            self.assertEqual(record.source,3)
            target = record.target2
        else:
            record = records[offset+2]
            self.assertEqual(record.source,2)
            target = int.from_bytes(data[offset:offset+2],'little')
        self.assertEqual(record.flags&3,0)
        self.assertFalse(record.additive)
        return record.target1-1,target

    def assert_marker_target(self, built, target, marker, pop):
        segment,offset = target
        functions = [f for f in decompile.discover(built.segments[segment]) if f.offset==offset]
        self.assertEqual(len(functions),1)
        body = decompile.procedure_body(built.segments[segment],functions[0])
        values = [i.operands[-1].imm for i in body if i.mnemonic=='mov' and i.operands[-1].type==decompile.capstone.CS_OP_IMM]
        self.assertIn(marker,values)
        self.assertEqual(body[-1].mnemonic,'retf')
        self.assertEqual(body[-1].operands[0].imm if body[-1].operands else 0,pop)

    def test_menu_presentation_preserves_dispatch_text_background_and_show(self):
        from rebrew.formats.ne_relocations import read_segment_fixups

        native = decompile.Image(ROOT/'original/holiday.exe')
        declaration = 'procedure Tumenuform.ShowMenu;'
        body = routine(16, declaration)[1]
        painter = routine(6, 'DrawBitmapText')[0]
        source = ROOT/'.scratch/g10-menu-presentation-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nuses WinTypes,Classes,Controls,Forms,Graphics,ExtCtrls;\n'+
                          MENU_CONTROL_STUBS+'\nconst TextAlignLeft=0;TextAlignCenter=1;TextAlignRight=2;\n'
                          '  FontTitle=1;FontPrompt=7;FontBody=9;FontHighlight=10;FontAlert=11;\nprocedure Run;\n'+painter+'\n'
                          'procedure DrawMenuRows(SelectedMode:Word);\nimplementation\n'
                          'var DisplayWidth,DisplayHeight:SmallInt;Gap5500:array[0..$1AB3]of Byte;MenuWindowOffset:Pointer;MenuMode:Word;\n'
                          'MenuTextTablePointer:array[0..3]of Byte;Gap6FBE:array[0..$38F]of Byte;SharedTextPointerStorage:array[0..19]of Byte;Anchor:Word;\n'+
                          painter+'begin end;\nprocedure Tumenuform.InitializeMenu;begin end;\n'
                          'procedure DrawMenuRows(SelectedMode:Word);begin end;\n{$F-}\n'
                          'procedure DrawMenuModeHeader(A0:Integer);begin end;\n{$F+}\n'+body.replace('GFX.','')+
                          '\nprocedure Run;var Menu:Tumenuform;begin Menu.ShowMenu;Anchor:=Ofs(DisplayWidth);end;\nend.\n')
        add_shared_text_pointers(source)
        add_menu_form_view(source, 'procedure InitializeMenu;', 'procedure ShowMenu;')
        probes = self.compile_widget_probe(source,'g10-menu-presentation-test','Run;','-$S-')
        self.assertTrue(probes)
        checked = 0
        for path in probes:
            built = decompile.Image(path)
            segment = built.segments[0]
            records = read_segment_fixups(built.data,built.native.segment_records[0],segment.data)
            for function in decompile.discover(segment):
                if function.size!=655:
                    continue
                entry = function.offset
                actual = segment.data[entry:entry+655]
                near = [i for i in decompile.engine().disasm(actual,entry) if i.mnemonic=='call']
                self.assertEqual(len(near),1)
                command = near[0].operands[0].imm&0xFFFF
                self.assertEqual(segment.data[command:command+7],bytes.fromhex('5589e5c9c20200'))
                self.assertEqual(segment.data[entry-5:entry],b'\x02_%\x01_')
                expected = self.menu_presentation_expected(native.segments[16].data[0xEA8:0x1137],entry,command)
                adapted = copy(native)
                adapted.segments = list(native.segments)
                adapted.segments[16] = copy(native.segments[16])
                adapted.segments[16].data = native.segments[16].data[:0xEA8]+expected+native.segments[16].data[0x1137:]
                self.assertIn((0,entry),self.body_matches(adapted,built,16,0xEA8,655))
                self.assert_anchor_fields(adapted,[path],0xEA8,655,(0x54FC,0x54FE,0x6FB4,0x6FB8,0x6FBA,0x7352),0x54FC,16)
                calls = [i for i in decompile.engine().disasm(actual,0) if i.mnemonic=='lcall' and len(i.operands)==2]
                self.assertEqual(len(calls),24)
                for position,native_segment,native_offset,size in ((4,28,0x1B39,203),(23,30,0x56E1,29)):
                    target = records[entry+calls[position].address+1]
                    self.assertIn((target.target1-1,target.target2),self.body_matches(native,built,native_segment,native_offset,size))
                for position,native_offset in ((1,0x179D),(2,0x177B)):
                    target = records[entry+calls[position].address+1]
                    self.assertEqual(built.segments[target.target1-1].data[target.target2:target.target2+34],native.segments[29].data[native_offset:native_offset+34])
                canvas = records[entry+calls[3].address+1]
                canvas_code = built.segments[canvas.target1-1].data[canvas.target2:canvas.target2+247]
                self.assertEqual(canvas_code[:22],native.segments[27].data[0xE60:0xE60+22])
                self.assertEqual(canvas_code[-4:],bytes.fromhex('c9ca0400'))
                checked += 1
        self.assertGreaterEqual(checked,2)

    def menu_presentation_expected(self, raw, entry, command):
        self.assertEqual(len(raw),655)
        expected = bytearray(raw)
        strings = {388:(0xEA3,entry-5),450:(0xEA3,entry-5),512:(0xEA6,entry-2),586:(0xEA6,entry-2)}
        for address,(old,new) in strings.items():
            self.assertEqual(raw[address:address+3],b'\xbf'+old.to_bytes(2,'little'))
            expected[address+1:address+3] = new.to_bytes(2,'little')
        near = [i for i in decompile.engine().disasm(raw,0) if i.mnemonic=='call']
        self.assertEqual(len(near),1)
        ins = near[0]
        self.assertEqual((0xEA8+ins.operands[0].imm)&0xFFFF,0xBFB)
        delta = command-entry-ins.address-ins.size
        expected[ins.address+ins.imm_offset:ins.address+ins.imm_offset+2] = delta.to_bytes(2,'little',signed=True)
        return bytes(expected)

    def test_render_stream_read_preserves_all_thirty_transfers_and_dos_mode(self):
        self.render_stream_probe(0x313A,0xCB7,104,b'\xb3\x3f')

    def test_render_stream_write_preserves_all_thirty_transfers_and_dos_mode(self):
        self.render_stream_probe(0x2EAA,0xCBE,97,b'\xb3\x40')

    def render_stream_probe(self, offset, provider, provider_size, opcode):
        from rebrew.formats.ne_relocations import read_segment_fixups

        native = decompile.Image(ROOT/'original/holiday.exe')
        name = load_metadata(ROOT)['MAIN', 0xA0000 + offset]['symbol']
        declaration = f'procedure {name}(var StateFile:File);'
        body = routine(10, declaration)[1]
        source = ROOT/f'.scratch/g10-render-stream-{offset:04x}.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n'+declaration+'\nimplementation\n' + RENDER_TABLE_TYPES +
                          'var SlopeRotationTablePtr,RotatedRiverTilesPtr,RotatedRoadTilesPtr,\n'
                          '  RowStepXTablePtr,RowStepYTablePtr,ColumnTileXOffsetsPtr,\n'
                          '  RowTileXOffsetsPtr,ColumnTileYOffsetsPtr,RowTileYOffsetsPtr:Pointer;\n'
                          'RenderSpanWidth,RenderHalfWidth,RenderObjectElevation,RenderRowParity,RenderColumnParity,\n'
                          '  RenderExtraRowIndex,RenderColumnIndex,RenderScreenX,RenderScreenY,RenderDestinationY,\n'
                          '  RenderLimitY,RenderWorldX,RenderWorldY:Word;\n'
                          'RenderGroundMaskPending,RenderTerrainElevation,RenderSlopeKind,\n'
                          '  RenderGroundKind,RenderStructureKind,RenderTileVariant:Byte;\n'
                          '  RenderRatingMarkRectsPtr,RenderOwnerMarkRectsPtr:Pointer;Anchor:Word;\n'+body.replace('MAP.','')+
                          f'\nprocedure Run;var F:File;begin {name}(F);Anchor:=Ofs(SlopeRotationTablePtr);end;\nend.\n')
        probes = byte_match.compile_probe(source,f'g10-render-stream-{offset:04x}','Run;','-$S-')
        self.assertTrue(probes)
        original = native.segments[10].data[offset:offset+656]
        instructions = list(decompile.engine().disasm(original,0))
        addresses = tuple(i.address for i in instructions if i.mnemonic=='mov' and i.op_str.split(',')[0]=='di')
        self.assertEqual(len(addresses),19)
        self.assertEqual({i.operands[-1].imm for i in instructions if i.address in addresses},
                         set(range(0x66A2,0x66BC,2))|set(range(0x66BC,0x66C2)))
        self.assert_anchor_fields(native,probes,offset,656,
                                  (0x667E,0x6682,0x6686,0x668A,0x668E,0x6692,0x6696,0x669A,0x669E,0x66C2,0x66C6),
                                  0x667E,10,addresses)
        calls = [i for i in instructions if i.mnemonic=='lcall']
        self.assertEqual(len(calls),30)
        for path in probes:
            built = decompile.Image(path)
            matches = [(s,o) for s,o in self.body_matches(native,built,10,offset,656,addresses) if s==0]
            self.assertEqual(len(matches),1)
            segment,entry = matches[0]
            records = read_segment_fixups(built.data,built.native.segment_records[segment],built.segments[segment].data)
            targets = {(records[entry+i.address+1].target1-1,records[entry+i.address+1].target2) for i in calls}
            self.assertEqual(len(targets),1)
            target_segment,target_entry = targets.pop()
            self.assertEqual(built.segments[target_segment].data[target_entry:target_entry+2],opcode)
            self.assertIn((target_segment,target_entry),self.body_matches(native,built,33,provider,provider_size))

    def test_menu_text_loader_preserves_lines_filename_slots_and_addresses(self):
        native = decompile.Image(ROOT/'original/holiday.exe')
        declaration = 'procedure Tumenuform.LoadMenuText;'
        body = routine(16, declaration)[1]
        source = ROOT/'.scratch/g10-menu-text-test.pas'
        source.write_text('unit BMATCHU;\ninterface\n'+MENU_FORM_USES+
                          'type Tumenuform=class(TForm) public procedure LoadMenuText; end;\nprocedure Run;\nimplementation\n'
                          'var TextDirectory:string[144];Gap4F05:array[0..$20B2]of Byte;MenuTextTablePointer:array[0..3]of Byte;Anchor:Word;\n'+body+
                          '\nprocedure Run;var Menu:Tumenuform;begin Menu.LoadMenuText;Anchor:=Ofs(TextDirectory);end;\nend.\n')
        add_types(source, MENU_ENTRY_TYPES)
        add_menu_aliases(source)
        probes = byte_match.compile_probe(source,'g10-menu-text-test','Run;','-$S-')
        self.assertTrue(probes)
        literal = native.segments[16].data[0x1137:0x1141]
        self.assertEqual(literal,b'\x09umenu.txt')
        checked = 0
        for path in probes:
            built = decompile.Image(path)
            for segment in built.segments:
                if segment.index!=0:
                    continue
                for function in decompile.discover(segment):
                    if function.size!=602:
                        continue
                    entry = function.offset
                    self.assertEqual(segment.data[entry-10:entry],literal)
                    expected = bytearray(native.segments[16].data[0x1141:0x139B])
                    self.assertEqual(expected[26:29],bytes.fromhex('bf3711'))
                    expected[27:29] = (entry-10).to_bytes(2,'little')
                    adapted = copy(native)
                    adapted.segments = list(native.segments)
                    adapted.segments[16] = copy(native.segments[16])
                    adapted.segments[16].data = native.segments[16].data[:0x1141]+expected+native.segments[16].data[0x139B:]
                    self.assertIn((segment.index,entry),self.body_matches(adapted,built,16,0x1141,602,(16,)))
                    self.assert_anchor_fields(adapted,[path],0x1141,602,(0x6FBA,),0x4E74,16,(16,))
                    checked += 1
        self.assertGreaterEqual(checked,2)

    def test_calendar_dispatch_preserves_tick_gates_and_actual_near_providers(self):
        native = decompile.Image(ROOT/'original/holiday.exe')
        declaration = 'procedure DispatchAccountingTick;'
        body = routine(1, declaration)[1]
        getters = [routine(6, name) for name in ('TCalendarState.GetDay', 'TCalendarState.GetMonth')]
        self.assertEqual(len(getters),2)
        source = ROOT/'.scratch/g10-calendar-dispatch-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nuses Forms;\nprocedure Run;\n'+declaration+'\n'
                          'type PCalendarState=^TCalendarState;\n'
                          'TCalendarState=object Pad:LongInt;Day,Month:Byte;function GetDay:Byte;function GetMonth:Byte;end;\n'
                          'TInfoBoxMapPoint=packed record case Boolean of False:(PackedValue:LongInt);True:(TileX,TileY:SmallInt);end;\n'
                          'TInfobox2=class(TForm)\n  private Pad:array[0..101]of Byte;\n'
                          '  public SelectedPoint:TInfoBoxMapPoint;InfoBoxActive:Byte;procedure HideInfoBox;end;\n'
                          'procedure CompleteTimedPlacement(P:Pointer);\nimplementation\n'
                          'var ModuleHandleWord:Word;AccountingTick:LongInt;AccountingDayMark:Word;\n'
                          'Gap4A8A:array[0..$A67]of Byte;TileRenderDefinitionsPtr:PFootprintViews;\n'
                          'Gap54F6:array[0..$10DF]of Byte;GameCalendar:Pointer;Gap65DA:array[0..$21]of Byte;InfoBoxFormPtr:Pointer;\n'
                          'Gap6600:array[0..$907]of Byte;PlacementHeadOffset:PPlacementNode;Anchor:Word;\n'
                          'Calendar:PCalendarState absolute GameCalendar;\n'+
                          '\n'.join(row[1] for row in getters)+'\n'
                          'procedure TInfobox2.HideInfoBox;begin end;\nprocedure CompleteTimedPlacement(P:Pointer);begin end;\n'
                          '{$F-}\nprocedure RunAccountingPhase(A0:Word);begin end;\n'
                          'procedure RunAnnualAccountingRollover;begin end;\nprocedure CheckScenarioOutcome;begin end;\n'+
                          '{$F+}\n'+body.replace('INFOBOXU.','').replace('WORLDOBJ.','')+
                          '\nprocedure Run;begin DispatchAccountingTick;Anchor:=Ofs(ModuleHandleWord);end;\nend.\n')
        add_accounting_probe_types(source)
        placement = re.search(r'  PPlacementNode =.*?\n  end;',
                              (ROOT / 'src/main/UIBASE.PAS').read_text(), re.S).group()
        footprint = re.search(r'  TMultiTileFootprintView = packed record\n.*?\n  end;',
                              (ROOT / 'src/main/UIBASE.PAS').read_text(), re.S).group()
        probe_source = source.read_text().replace('SCHLUSS.PPlacementNode', 'PPlacementNode')
        probe_source = probe_source.replace('GFX.PFootprintViews', 'PFootprintViews')
        source.write_text(probe_source.replace('implementation\ntype\n',
            'implementation\ntype\n' + placement + '\n' + footprint + '\n'
            '  TFootprintViews = array[0..126] of TMultiTileFootprintView;\n'
            '  PFootprintViews = ^TFootprintViews;\n', 1))
        probes = byte_match.compile_probe(source,'g10-calendar-dispatch-test','Run;','-$S-')
        self.assertTrue(probes)
        checked = 0
        for path in probes:
            built = decompile.Image(path)
            expiring = self.body_matches(native,built,1,0x5212,245)
            self.assertEqual(len(expiring),1)
            segment,offset = expiring[0]
            functions = list(decompile.discover(built.segments[segment]))
            prefix = sorted((f for f in functions if f.offset<offset),key=lambda f:f.offset)[-3:]
            self.assertEqual([f.size for f in prefix],[7,5,5])
            targets = {0x1BF7:prefix[0].offset,0x4F64:prefix[1].offset,0x512:prefix[2].offset,0x5212:offset}
            for function in functions:
                if function.offset != offset + 245:
                    continue
                self.assertEqual(function.size, 152)
                entry = function.offset
                raw = native.segments[1].data[0x5307:0x539F]
                instructions = list(decompile.engine().disasm(raw,0))
                blocks,positions = {},{}
                position = 0
                for ins in instructions:
                    block = ins.bytes
                    if ins.address==22:
                        self.assertEqual(ins.bytes,b'\x55')
                    positions[ins.address] = position
                    blocks[ins.address] = bytearray(block)
                    position += len(block)
                self.assertEqual(position,152)
                seen = set()
                for ins in instructions:
                    if ins.mnemonic=='call':
                        target = (0x5307+ins.operands[0].imm)&0xFFFF
                        self.assertIn(target,targets)
                        delta = targets[target]-entry-positions[ins.address]-ins.size
                        seen.add(target)
                    elif ins.mnemonic.startswith('j'):
                        delta = positions[ins.operands[0].imm]-positions[ins.address]-ins.size
                    else:
                        continue
                    blocks[ins.address][ins.imm_offset:ins.imm_offset+ins.imm_size] = delta.to_bytes(ins.imm_size,'little',signed=True)
                self.assertEqual(seen,set(targets))
                expected = b''.join(blocks[ins.address] for ins in instructions)
                adapted = copy(native)
                adapted.segments = list(native.segments)
                adapted.segments[1] = copy(native.segments[1])
                adapted.segments[1].data = native.segments[1].data[:0x5307]+expected+native.segments[1].data[0x539F:]
                self.assertIn((segment,entry),self.body_matches(adapted,built,1,0x5307,152))
                self.assert_anchor_fields(adapted,[path],0x5307,152,(0x4A84,0x4A86,0x4A88,0x65D6),0x4A82)
                checked += 1
        self.assertGreaterEqual(checked,2)

    def test_score_submission_preserves_logical_title_flags_stack_and_all_operands(self):
        from rebrew.formats.ne_relocations import read_segment_fixups
        native = decompile.Image(ROOT/'original/holiday.exe')
        raw = native.segments[1].data[0x512:0x5D9]
        original = list(decompile.engine().disasm(raw,0x512))
        self.assertEqual((len(original),len(raw)),(70,199))
        self.assertEqual(native.segments[34].data[0xA02:0xA0A],b'\x07Holiday')
        self.assertEqual(native.segments[34].data[0x71],0)
        daten_inc = (ROOT / 'src/data/DATEN.INC').read_text(encoding='latin1')
        owner_names = re.findall(r"'([^']*)'", re.search(
            r'TileOwnerDisplayNames:\s*array\[0\.\.8\] of string\[255\] = \((.*?)\);', daten_inc, re.S).group(1))
        self.assertEqual(owner_names[1], 'Holiday')
        owner_color_type = ('TPlayerColorOrder = array[0..7] of Byte;\n'
                            + re.search(r'TOwnerColorState = packed record.*?end;',
                                        (ROOT/'src/main/DATEN.PAS').read_text(), re.S).group(0).replace('UIBASE.', ''))
        ending_flags = [int(v) for v in re.findall(r'\d+', re.search(
            r'EndingAndFinanceFlags:\s*\((.*?)\);', daten_inc, re.S).group(1))]
        self.assertEqual(ending_flags[1], 0)
        body = routine(1, 'procedure CheckScenarioOutcome;')[1]
        fixture = body
        for prefix in ('DataVal.','MAP.','DATEN.','GFX.','HIGHSCOR.','SCHLUSS.'):
            fixture = fixture.replace(prefix,'')
        source = ROOT/'.scratch/g10-score-submission-test.pas'
        score_type = re.search(r'TEndingScoreStateView = packed record.*?end;',
                               (ROOT/'src/main/DATEN.PAS').read_text(), re.S).group(0)
        scen_type = re.search(r'TScenarioStateFlags = packed record.*?end;',
                              (ROOT/'src/main/DATEN.PAS').read_text(), re.S).group(0)
        source.write_text("unit BMATCHU;\n{$F+}\ninterface\nuses SysUtils;\nconst ScenarioCheatUsedFlag=1;FreeBuildModeFlag=0;ScenarioWonFlag=1;\nprocedure Run;\nimplementation\ntype "+score_type+"\n"+scen_type+"\n"+owner_color_type+"\nTSchlussform=class public procedure ShowGameOutcomeMovie;end;\nThighscoreform=class public procedure RecordCurrentHighScore(A,B,C:string;N:LongInt);end;\nvar EndingScoreState:TEndingScoreStateView;\nScenarioStateFlags:TScenarioStateFlags;OwnerColorState:TOwnerColorState;\nGap007C:array[0..$885]of Byte;\nTileOwnerDisplayNames:array[0..8]of string[255];\nGap1202:array[0..$5CDD]of Byte;\nHighscoreFormPtr:Pointer;Gap6EE4:array[0..3]of Byte;SelectedHighScoreCategory:Byte;\nEndingFormPrefix:array[0..3]of Byte;EndingFormPtr:Pointer;EndingMusicTail:array[0..17]of Byte;\nAnchor,Marker,FormatAnchor:Word;\nfunction ComputePlayerRatingScore(A:Byte):LongInt;begin Marker:=$FAA;ComputePlayerRatingScore:=0;end;\nfunction FormatScaledInteger(N:LongInt):string;begin Marker:=$11A0;FormatScaledInteger:='';end;\nprocedure Thighscoreform.RecordCurrentHighScore(A,B,C:string;N:LongInt);begin Marker:=$1BDF;end;\nprocedure TSchlussform.ShowGameOutcomeMovie;begin Marker:=$1016;end;\nfunction ComputeActorNetWorth(A:Byte):LongInt;begin Marker:=$C6E;ComputeActorNetWorth:=0;end;\n{$F-}\nfunction HasPlayerWonScenario:Boolean;begin Marker:=$297;HasPlayerWonScenario:=False;end;\nfunction HasPlayerLostScenario:Boolean;begin Marker:=$42B;HasPlayerLostScenario:=False;end;\n"+fixture+'\n{$F+}\nprocedure Run;begin CheckScenarioOutcome;Anchor:=Ofs(HighscoreFormPtr);FormatAnchor:=Ofs(SysUtils.ShortDateFormat);end;\nend.\n')
        probes = byte_match.compile_probe(source,'g10-score-submission-test','Run;','-$S-')
        self.assertEqual(len(probes),2)
        native_records = read_segment_fixups(native.data,native.native.segment_records[1],native.segments[1].data)
        native_indices = {i.address:n for n,i in enumerate(original)}
        contracts = {(2,0xFAA):2,(6,0x11A0):4,(8,0x1BDF):20,(13,0x1016):4,(1,0xC6E):2}
        fields = {0x68,0x6A,0x6C,0x6F,0x70,0x71,0x6EE0,0x6EEE}
        for path in probes:
            built = decompile.Image(path)
            code = built.segments[0]
            functions = list(decompile.discover(code))
            candidates = [f for f in functions if f.size==199]
            self.assertEqual(len(candidates),1)
            function = candidates[0]
            actual = list(decompile.procedure_body(code,function))
            self.assertEqual(len(actual),70)
            indices = {i.address:n for n,i in enumerate(actual)}
            records = read_segment_fixups(built.data,built.native.segment_records[0],code.data)
            run = min((f for f in functions if f.offset>function.offset),key=lambda f:f.offset)
            anchors = [i.operands[-1].imm for i in decompile.procedure_body(code,run)
                       if i.mnemonic=='mov' and i.op_str.startswith('ax, 0x')]
            self.assertEqual(len(anchors),2)
            anchor,format_anchor = anchors
            delta = anchor-0x6EE0
            checked,bridges,providers = set(),0,{}
            for left,right in zip(original,actual):
                expected,got = bytearray(left.bytes),bytearray(right.bytes)
                if left.mnemonic=='lcall':
                    identity = self.ne_pointer_target(native.segments[1].data,native_records,left.address+1)
                    self.assertEqual(len(right.operands),2)
                    target = self.ne_pointer_target(code.data,records,right.address+1)
                    if identity in contracts:
                        native_function = next(f for f in decompile.discover(native.segments[identity[0]]) if f.offset==identity[1])
                        ret = decompile.procedure_body(native.segments[identity[0]],native_function)[-1]
                        self.assertEqual((ret.mnemonic,ret.operands[0].imm),('retf',contracts[identity]))
                        self.assert_marker_target(built,target,identity[1],contracts[identity])
                    else:
                        self.assertIn(identity,((32,0x1142),(32,0x1808)))
                        native_function = next(f for f in decompile.discover(native.segments[32]) if f.offset==identity[1])
                        if identity[1]==0x1808:
                            self.assertEqual(native_function.size,37)
                            self.assertIn(target,self.body_matches(native,built,32,0x1808,37,(0xB,)))
                            provider = built.segments[target[0]].data
                            format_address = int.from_bytes(provider[target[1]+12:target[1]+14],'little')
                            self.assertEqual(format_address,format_anchor)
                        else:
                            self.assertIn(target,self.body_matches(native,built,32,identity[1],native_function.size))
                    providers[identity] = providers.get(identity,0)+1
                    continue
                if left.mnemonic=='call':
                    self.assertEqual(right.mnemonic,'call')
                    self.assertIn(left.operands[-1].imm,(0x297,0x42B))
                    called = next(f for f in functions if f.offset==right.operands[-1].imm)
                    instructions = decompile.procedure_body(code,called)
                    self.assertTrue(any(i.mnemonic=='mov' and i.operands[-1].type==decompile.capstone.CS_OP_IMM
                                        and i.operands[-1].imm==left.operands[-1].imm for i in instructions))
                    self.assertEqual(instructions[-1].mnemonic,'ret')
                    expected[left.imm_offset:left.imm_offset+left.imm_size]=got[right.imm_offset:right.imm_offset+right.imm_size]
                elif left.mnemonic.startswith('j'):
                    self.assertEqual(native_indices[left.operands[-1].imm],indices[right.operands[-1].imm])
                    expected[left.imm_offset:left.imm_offset+left.imm_size]=got[right.imm_offset:right.imm_offset+right.imm_size]
                elif self.is_ds_address(left):
                    self.assertTrue(self.is_ds_address(right))
                    self.assertEqual(right.disp-left.disp,delta,(left.op_str,right.op_str))
                    checked.add(left.disp)
                    expected[left.disp_offset:left.disp_offset+left.disp_size]=got[right.disp_offset:right.disp_offset+right.disp_size]
                elif left.address==0x54B:
                    self.assertEqual((left.mnemonic,left.op_str),('mov','di, 0xa02'))
                    self.assertEqual(right.operands[-1].imm-left.operands[-1].imm,delta)
                    expected[left.imm_offset:left.imm_offset+left.imm_size]=got[right.imm_offset:right.imm_offset+right.imm_size]
                self.assertEqual(expected,got,(left.op_str,right.op_str))
            self.assertEqual(checked,fields)
            self.assertEqual(bridges,0)
            self.assertEqual(providers,{(2,0xFAA):1,(32,0x1142):1,(32,0x1808):1,(1,0xC6E):1,
                                        (6,0x11A0):1,(8,0x1BDF):1,(13,0x1016):2})

    def test_button_press_blit_preserves_logical_coordinates_and_real_providers(self):
        self.assert_logical_button_blit('DrawActiveModeButton',0x2,114,0x6006,1)

    def test_button_release_blit_preserves_toolbar_special_case_and_real_providers(self):
        self.assert_logical_button_blit('DrawInactiveModeButtons',0x74,208,0x600A,2)

    def assert_logical_button_blit(self, name, offset, size, bitmap, blits):
        import struct
        from rebrew.formats.ne_relocations import read_segment_fixups
        from rebrew.formats.import_table import parse_imports
        native = decompile.Image(ROOT/'original/holiday.exe')
        logical = native.segments[34].data
        starts = (0,25,50,88,113,138,176,201,226,264,289,314,339,364,389,414,439,464,489,514,539,577,615)
        self.assertEqual([struct.unpack_from('<hh',logical,0x12C0+i*4) for i in range(23)],
                         [(x,x+24) for x in starts])
        daten_inc = (ROOT / 'src/data/DATEN.INC').read_text(encoding='latin1')
        bounds_block = re.search(r'ModeBarGeometry:\s*UIBASE\.TModeBarGeometry = \((.*?)\);', daten_inc, re.S).group(1)
        pairs = [(int(left), int(right)) for left, right in re.findall(r'\(Left:\s*(\d+);\s*Right:\s*(\d+)\)', bounds_block)]
        self.assertEqual(pairs, [(x, x + 24) for x in starts])
        declaration = f'procedure {name}(Index: ShortInt);'
        body = routine(10, declaration)[1]
        source = ROOT/f'.scratch/g10-button-{offset:04x}-test.pas'
        slots = re.search(r'TSharedBitmapSlots = packed record.*?end;',
                          (ROOT / 'src/main/MAP.PAS').read_text(), re.S).group(0)
        mode_types = re.search(r'TModeButtonBounds = packed record.*?TModeBarGeometry = packed record.*?end;',
                               (ROOT / 'src/data/UIBASE.INC').read_text(), re.S).group(0)
        source.write_text('unit BMATCHU;\n{$F+}\ninterface\nuses WinTypes,ExtCtrls,Graphics,Forms,WinProcs;\nprocedure Run;\nimplementation\nconst AllModeButtons=23;\ntype THauptschirm = class(TForm) Ueberschriftbild,ButtonImage,Hauptbild:TImage; end;\n'+slots+'\n'+mode_types+'\nvar Gap12AA:array[0..19]of Byte;\nModeBarGeometry:TModeBarGeometry;\nGap131C:array[0..$4CC5]of Byte;\nMainMapCanvasHandle:Word;\nSharedBitmapStorage:array[0..69]of Byte;\nSharedBitmapSlots:TSharedBitmapSlots absolute SharedBitmapStorage;\nGap602A:array[0..31]of Byte;\nModeButtonCanvasStorage:array[0..1]of Byte;\nModeButtonCanvasHandle:Word absolute ModeButtonCanvasStorage;\nGap604C:array[0..$4E5]of Byte;\nMainScreenFormPtr:Pointer;\nAnchor:Word;\n'+re.sub(r'\b(?:MAP|DataVal|SCHIRM)\.', '', body)+
                          f'\nprocedure Run;begin {name}(0);Anchor:=Ofs(MainMapCanvasHandle);end;\nend.\n')
        probes = byte_match.compile_probe(source,f'g10-button-{offset:04x}-test','Run;','-$S-')
        self.assertEqual(len(probes),2)
        self.assert_anchor_fields(native,probes,offset,size,(0x12C0,0x5FE2,bitmap,0x604A,0x6532),0x5FE2,10)
        raw = native.segments[10].data[offset:offset+size]
        instructions = list(decompile.engine().disasm(raw,0))
        original_records = read_segment_fixups(native.data,native.native.segment_records[10],native.segments[10].data)
        for path in probes:
            built = decompile.Image(path)
            matches = self.body_matches(native,built,10,offset,size)
            self.assertEqual(len(matches),1)
            segment,entry = matches[0]
            code = built.segments[segment]
            records = read_segment_fixups(built.data,built.native.segment_records[segment],code.data)
            imported = parse_imports(path)
            providers = {}
            for ins in instructions:
                if ins.mnemonic!='lcall':
                    continue
                at = ins.address
                record = original_records.get(offset+at+1) or original_records[offset+at+3]
                other = records.get(entry+at+1) or records[entry+at+3]
                if record.flags&3==1:
                    self.assertEqual((record.target2,other.flags&3,other.target2),(34,1,34))
                    self.assertEqual(imported[other.target1-1]['dll'],'GDI')
                    identity = 'BitBlt'
                else:
                    identity = self.ne_pointer_target(native.segments[10].data,original_records,offset+at+1)
                    self.assertIn(identity,((28,0x56AC),(28,0x1F2E),(27,0xE60)))
                    target = self.ne_pointer_target(code.data,records,entry+at+1)
                    if identity==(27,0xE60):
                        provider = built.segments[target[0]].data[target[1]:target[1]+247]
                        self.assertEqual(provider[:22],native.segments[27].data[0xE60:0xE60+22])
                        self.assertEqual(provider[-4:],bytes.fromhex('c9ca0400'))
                    elif identity==(28,0x56AC):
                        expected = bytearray(native.segments[28].data[0x56AC:0x573B])
                        provider = built.segments[target[0]].data[target[1]:target[1]+143]
                        provider_records = read_segment_fixups(built.data,built.native.segment_records[target[0]],
                                                              built.segments[target[0]].data)
                        native_provider_records = read_segment_fixups(native.data,native.native.segment_records[28],
                                                                     native.segments[28].data)
                        for at,callee in ((0x21,0x4D2B),(0x3B,0x3DBE),(0x5A,0x554B)):
                            self.assertEqual(expected[at:at+1],b'\xb8')
                            selector = provider_records[target[1]+at+4]
                            self.assertEqual((selector.source,selector.flags&3),(2,0))
                            pointer = selector.target1-1,int.from_bytes(provider[at+1:at+3],'little')
                            if callee==0x4D2B:
                                # The first pointer is TBitmapCanvas's VMT, not a callback.
                                vmt = built.segments[pointer[0]].data
                                self.assertEqual(vmt[pointer[1]+24:pointer[1]+38],b'\x0dTBitmapCanvas')
                                self.assertEqual(vmt[pointer[1]-22:pointer[1]-20],b'\x33\x00')
                            else:
                                callback = next(f for f in decompile.discover(native.segments[28]) if f.offset==callee)
                                self.assertIn(pointer,self.body_matches(native,built,28,callee,callback.size))
                            expected[at+1:at+3] = provider[at+1:at+3]
                            expected[at+4:at+6] = provider[at+4:at+6]
                        for at,callee in ((0x13,0x5861),(0x29,0x4DFF)):
                            self.assertEqual(self.ne_pointer_target(native.segments[28].data,native_provider_records,
                                                                   0x56AC+at+1),(28,callee))
                            pointer = self.ne_pointer_target(built.segments[target[0]].data,provider_records,target[1]+at+1)
                            called = next(f for f in decompile.discover(built.segments[pointer[0]]) if f.offset==pointer[1])
                            original_called = next(f for f in decompile.discover(native.segments[28]) if f.offset==callee)
                            self.assertEqual(called.size,original_called.size)
                            expected[at+1:at+5] = provider[at+1:at+5]
                        self.assertEqual(expected,provider)
                    else:
                        function = next(f for f in decompile.discover(native.segments[identity[0]]) if f.offset==identity[1])
                        self.assertIn(target,self.body_matches(native,built,identity[0],identity[1],function.size))
                providers[identity] = providers.get(identity,0)+1
            self.assertEqual(providers,{(28,0x56AC):blits,(28,0x1F2E):2*blits,(27,0xE60):blits,'BitBlt':blits})

    def test_accounting_phases_preserve_full_body_branches_storage_and_providers(self):
        from rebrew.formats.ne_relocations import read_segment_fixups
        native = decompile.Image(ROOT/'original/holiday.exe')
        original = list(decompile.engine().disasm(native.segments[1].data[0x1BF7:0x4F64],0x1BF7))
        self.assertEqual((len(original),sum(i.size for i in original)),(4368,13165))
        native_records = read_segment_fixups(native.data,native.native.segment_records[1],native.segments[1].data)
        body = routine(1, 'procedure RunAccountingPhase(Phase: Word);')[1]
        fixture = body.replace('ClassCategories[', 'ClassCategoryView.Categories[\n')
        for prefix in ('DataVal.','DATEN.','WORLDOBJ.','GELDMENU.','UEMAP2.','DARSTELL.','UBERMENU.','BAUEN.'):
            fixture = fixture.replace(prefix,'')
        source = ROOT/'.scratch/g10-accounting-phases-test.pas'
        source.write_text('unit BMATCHU;\n{$F+}\ninterface\nuses Forms;\ntype\n' +
                          source_types('UIBASE', 'TRegionStatisticsRow', 'TRegionStatistics',
                                       'PRegionStatistics', 'TGlobalStatistics', 'PGlobalStatistics') +
                          '  TAccountingBandRow = TRegionStatisticsRow;\n'
                          '  TAccountingBoard = TRegionStatistics;\n'
                          '  PAccountingBoard = ^TAccountingBoard;\n'
                          '  TGeldmenuform = class(TForm)\n  public\n'
                          '    procedure AddFinanceAccountValue(I: ShortInt; N: LongInt);\n'
                          '    procedure RefreshFinanceTotalsIfVisible;\n'
                          '    procedure RecordFinanceHistorySample;\n  end;\n'
                          '  TUebersichtsmap2 = class(TForm)\n  public\n'
                          '    procedure RefreshOverviewTileRatingArea(A0, A1, A2, A3: Word);\n  end;\n'
                          'const MapOverlayRating=1;ActiveScenarioIndexFlag=0;ScenarioCheatUsedFlag=1;\n'
                          '  FreeBuildModeFlag=0;ScenarioWonFlag=1;FinanceAutoCompensationFlag=2;\n'
                          'procedure Run;\nimplementation\ntype TTileByteGrid=array[0..0,0..250]of Byte;PTileByteGrid=^TTileByteGrid;PByteValue=^Byte;\nvar\nGap0000:array[0..75]of Byte;\nAccountingScoreState:TAccountingScoreState;\nGap004E:array[0..7]of Byte;\nActorUpdateFlags:TActorUpdateFlags;\nMapOverlayFlags:TMapOverlayFlags;\nMapOverlayPad:array[0..1]of Byte;\nGap005C:array[0..17]of Byte;\nScenarioStateFlags:TScenarioStateFlags;\nOwnerColorState:TOwnerColorState;\nGap007C:array[0..4685]of Byte;\nModeBarAndOptionSpacer:array[0..127]of Byte;\nClassCategoryView:packed record Prefix:array[0..$75]of Byte;\n Categories:array[-1..11]of Byte;end absolute ModeBarAndOptionSpacer;\nGap134A:array[0..181]of Byte;\nBuildingSetAndActorCountSpacer:array[0..511]of Byte;\nGap1600:array[0..13441]of Byte;\nProgramAndAccountingStorage:array[0..717]of Byte;\nGap4D50:array[0..1953]of Byte;\nTileRenderDefinitionsPtr:Pointer;\nGap54F6:array[0..29]of Byte;\nTileOwnerIdMap:PTileByteGrid;\nTileRatingMap:PTileByteGrid;\nGap551C:array[0..19]of Byte;\nViewportOriginX:Word;\nViewportOriginY:Word;\nGap5534:array[0..4033]of Byte;\nEconomyModelStorage:array[0..31]of Byte;\nGap6516:array[0..31]of Byte;\nTimedEventTableStorage:array[0..3]of Byte;\nGap653A:array[0..2505]of Byte;\nFinanceMenuFormPtr:Pointer;\nGap6F08:array[0..3]of Byte;\nRegionHeadOffset:array[0..3]of Byte;\nLodgingHeadOffset:array[0..3]of Byte;\nFacilityHeadOffset:array[0..3]of Byte;\nGap6F18:array[0..7]of Byte;\nGlobalStatisticsPtr:Pointer;\nActorStatusPtr:Pointer;\nGap6F28:array[0..785]of Byte;\nOverviewMapFormPtr:Pointer;\nGap723E:array[0..303]of Byte;\nBuildingPricesPtr:Pointer;\nBuildingAttributesPtr:Pointer;\nAnchor,Marker:Word;\nfunction ComputeActorCompanyCharge(A0: Byte): LongInt;\nbegin Marker:=$05D9;ComputeActorCompanyCharge:=0;end;\nfunction ComputeSelectedPropertyValueCharge: LongInt;\nbegin Marker:=$062C;ComputeSelectedPropertyValueCharge:=0;end;\nfunction GetActorLoanInterestCharge(Actor: Byte): LongInt;\nbegin Marker:=$05A0;GetActorLoanInterestCharge:=0;end;\nprocedure AdjustActorBalance(A0: LongInt; A1: Byte);\nbegin Marker:=$01E7;end;\nprocedure TGeldmenuform.AddFinanceAccountValue(I: ShortInt; N: LongInt);\nbegin Marker:=$1419;end;\nprocedure TGeldmenuform.RefreshFinanceTotalsIfVisible;\nbegin Marker:=$2617;end;\nfunction GetCoarseMapValue(Row, Col: Integer): Byte;\nbegin Marker:=$180D;GetCoarseMapValue:=0;end;\nfunction MinInt32(A, B: LongInt): LongInt;\nbegin Marker:=$0F53;MinInt32:=0;end;\nprocedure RefreshMenu;\nbegin Marker:=$0123;end;\nprocedure TUebersichtsmap2.RefreshOverviewTileRatingArea(A0, A1, A2, A3: Word);\nbegin Marker:=$1534;end;\nprocedure RedrawMapBetweenPoints(A0, A1, A2, A3: Integer);\nbegin Marker:=$264D;end;\nprocedure SetActorGuestCount(Count: LongInt; Actor: Byte);\nbegin Marker:=$0172;end;\nfunction GetActorGuestCount(Actor: Byte): LongInt;\nbegin Marker:=$014C;GetActorGuestCount:=0;end;\nprocedure TransformStatisticsVector(Vector: Pointer);\nbegin Marker:=$0780;end;\nfunction GetTileStatisticsCategory(A0: Byte): Byte;\nbegin Marker:=$2493;GetTileStatisticsCategory:=0;end;\nfunction MaxInt32(A, B: LongInt): LongInt;\nbegin Marker:=$0F19;MaxInt32:=0;end;\nfunction ComputeActorPropertyValue(A0: Byte): LongInt;\nbegin Marker:=$0B0B;ComputeActorPropertyValue:=0;end;\nprocedure ArmTimedEvent(A0: Word; A1, A2, A3, A4: LongInt; A5, A6: Word);\nbegin Marker:=$3006;end;\nfunction ComputeActorNetWorth(A0: Byte): LongInt;\nbegin Marker:=$0C6E;ComputeActorNetWorth:=0;end;\nfunction StepFeeUp(N: LongInt): LongInt;\nbegin Marker:=$1D62;StepFeeUp:=0;end;\nfunction StepFeeDown(N: LongInt): LongInt;\nbegin Marker:=$1E05;StepFeeDown:=0;end;\nfunction StepPriceUp(A0: LongInt; A1: Byte): LongInt;\nbegin Marker:=$1AE2;StepPriceUp:=0;end;\nfunction StepPriceDown(A0: LongInt): LongInt;\nbegin Marker:=$1C86;StepPriceDown:=0;end;\nprocedure TGeldmenuform.RecordFinanceHistorySample;\nbegin Marker:=$210A;end;\nprocedure StepNextActorTask;\nbegin Marker:=$302E;end;\n{$F-}\nfunction QuantizeBaseValueBand(A0: LongInt): Byte;\nbegin Marker:=$097F;QuantizeBaseValueBand:=0;end;\nprocedure UpdateRegionCompositeScores(A0:Pointer);\nbegin Marker:=$0F37;end;\nfunction NormalizeScorePercent(A0: LongInt; A1: ShortInt): LongInt;\nbegin Marker:=$0D10;NormalizeScorePercent:=0;end;\nfunction ApplyWeightedScoreFactor(A0, A1: LongInt; A2: ShortInt): LongInt;\nbegin Marker:=$0DE9;ApplyWeightedScoreFactor:=0;end;\nfunction ComputeBaseValueRatioScore(N: LongInt; B: Byte): Byte;\nbegin Marker:=$0863;ComputeBaseValueRatioScore:=0;end;\nfunction ComputeCategoryValueRatioScore(N: LongInt; A0, A1: Byte): Byte;\nbegin Marker:=$0776;ComputeCategoryValueRatioScore:=0;end;\nfunction QuantizeCategoryValueBand(A0: LongInt; A1: ShortInt): Byte;\nbegin Marker:=$0907;QuantizeCategoryValueBand:=0;end;\nprocedure ClearAccountingBoardTail(P: PAccountingBoard);\nbegin Marker:=$09C8;end;\nfunction ComputeClampedHalfPercentRatio(A0, A1: LongInt): Byte;\nbegin Marker:=$06B6;ComputeClampedHalfPercentRatio:=0;end;\nfunction BlendTowardTargetScore(A0, A1: LongInt; A2: ShortInt): LongInt;\nbegin Marker:=$0EA1;BlendTowardTargetScore:=0;end;\nfunction IsActorNewlyBankrupt(A0: Byte): Boolean;\nbegin Marker:=$0002;IsActorNewlyBankrupt:=False;end;\nprocedure AdjustOriginActorsNearClearRegionRoadTile(A0: Word);\nbegin Marker:=$15DD;end;\nprocedure AdjustOriginActorsNearClearFlatWaterTile(A0: Word);\nbegin Marker:=$16BE;end;\n'+fixture+'\n{$F+}\nprocedure Run;begin RunAccountingPhase(2);Anchor:=Ofs(TileOwnerIdMap);end;\nend.\n')
        map_source = (ROOT / 'src/main/MAP.PAS').read_text()
        uibase_source = (ROOT / 'src/main/UIBASE.PAS').read_text()
        actor_types = re.search(r'  TActorStatusTable = packed record\n.*?  PActorStatusTable = \^TActorStatusTable;', map_source, re.S).group()
        event_types = re.search(r'  TTimedEventWordPair = packed record\n.*?\nconst', map_source, re.S).group().rsplit('\nconst', 1)[0]
        event_types += '\n  TTimedEventRows = array[0..40] of TTimedEventRow;\n  PTimedEventRows = ^TTimedEventRows;\n'
        footprint_type = re.search(r'  TMultiTileFootprintView = packed record\n.*?\n  end;', uibase_source, re.S).group()
        rule_types = re.search(r'  TPlacementBaseScore = packed record\n.*?  PByteIndexedBuildingPrices = \^TByteIndexedBuildingPrices;', uibase_source, re.S).group()
        accounting_types = (
            '  TPlayerColorOrder = array[0..7] of Byte;\n'
            + source_types('DATEN', 'TAccountingScoreState', 'TActorUpdateFlags', 'TMapOverlayFlags', 'TScenarioStateFlags', 'TOwnerColorState').replace('UIBASE.', '')
            + source_types('UIBASE', 'PRegionChildCoordinatesView', 'TRegionChildCoordinatesView',
                                        'TRegionTilePoint', 'PLodgingNode', 'TLodgingNode',
                                        'PFacilityNode', 'TFacilityNode', 'PPlacementNode',
                                        'TPlacementNode', 'PRegionChildReference', 'TRegionChildReference',
                                        'PRegionState', 'TRegionState'))
        probe_types = (actor_types + '\n' + event_types + footprint_type + '\n' + rule_types + '\n' + accounting_types +
            '  TFootprintViews = array[0..126] of TMultiTileFootprintView;\n'
            '  PFootprintViews = ^TFootprintViews;\n')
        probe_source = source.read_text().replace('MAP.', '').replace('GFX.', '').replace('SCHLUSS.', '')
        phase_storage = map_source.split('  RegionAccountingCursor:', 1)[1].split('  InstallationDirectory:', 1)[0]
        probe_source = probe_source.replace('ProgramAndAccountingStorage:array[0..717]of Byte;',
            'ModuleHandleWord:Word;Gap4A84:array[0..105]of Byte;\n'
            '  AccountingOwnerLedgerRows:array[0..11,1..8]of LongInt;Gap4C6E:array[0..15]of Byte;\n  RegionAccountingCursor:' + phase_storage)
        probe_source = probe_source.replace('ActorStatusPtr:Pointer;', 'ActorStatusPtr:PActorStatusTable;')
        probe_source = probe_source.replace('ActorLiquidationEventIndex', '10')
        probe_source = probe_source.replace('TimedEventTableStorage:array[0..3]of Byte;',
            'TimedEventTableStorage:array[0..3]of Byte;\nTimedEventTablePtr:PTimedEventRows absolute TimedEventTableStorage;')
        probe_source = probe_source.replace('BuildingSetAndActorCountSpacer:array[0..511]of Byte;',
            'BuildingSetAndActorCountSpacer:array[0..511]of Byte;\n'
            ' ActorCountView:packed record Pad:array[0..$77]of Byte; Bytes:array[0..1]of Byte; end absolute BuildingSetAndActorCountSpacer;\n'
            ' BuildingKindSets:packed record Pad:array[0..$17]of Byte;\n RevenueRateCappedBuildingKinds, ResetAmountBuildingKinds:set of Byte; end absolute BuildingSetAndActorCountSpacer;')
        probe_source = probe_source.replace('Kind in ResetAmountBuildingKinds', 'Kind in BuildingKindSets.ResetAmountBuildingKinds')
        probe_source = probe_source.replace('Kind in RevenueRateCappedBuildingKinds', 'Kind in BuildingKindSets.RevenueRateCappedBuildingKinds')
        probe_source = probe_source.replace(') and not (Kind in BuildingKindSets.', ') and\n not (Kind in BuildingKindSets.')
        probe_source = probe_source.replace('ActorCountState.LastConfiguredActorIndex', 'ActorCountView.Bytes[1]')
        probe_source = probe_source.replace('EconomyModelStorage:array[0..31]of Byte;',
            'EconomyModelStorage:array[0..31]of Byte;\n'
            ' EconomyFixedChargeView:packed record Pad:LongInt; FixedCharge:LongInt;\n'
            '  Gap:array[8..23]of Byte; DecayProbabilities:array[0..2]of Byte;\n'
            ' end absolute EconomyModelStorage;')
        probe_source = probe_source.replace('EconomyModelState.Statistics.FixedCharge', 'EconomyFixedChargeView.FixedCharge')
        probe_source = probe_source.replace('EconomyModelState.DecayProbabilities', 'EconomyFixedChargeView.DecayProbabilities')
        source.write_text(probe_source.replace('implementation\ntype ',
                          'implementation\ntype\n' + probe_types + ' ', 1))
        add_accounting_aliases(source)
        add_finance_constants(source)
        probes = byte_match.compile_probe(source,'g10-accounting-phases-test','Run;','-$S-')
        self.assertEqual(len(probes),2)
        bridge_targets = {(15,0x5A0),(15,0x14C),(15,0x172),(15,0x1E7),(2,0x2493),(2,0x1AE2)}
        fields = {i.disp for i in original if self.is_ds_address(i)}
        self.assertEqual(len(fields),105)
        native_indices = {i.address:n for n,i in enumerate(original)}
        for path in probes:
            built = decompile.Image(path)
            code = built.segments[0]
            functions = list(decompile.discover(code))
            candidates = [f for f in functions if f.size==13165]
            self.assertEqual(len(candidates),1)
            function = candidates[0]
            actual = list(decompile.procedure_body(code,function))
            self.assertEqual(len(actual),len(original))
            indices = {i.address:n for n,i in enumerate(actual)}
            records = read_segment_fixups(built.data,built.native.segment_records[0],code.data)
            groups = [s for s in built.segments if built.native.segment_records[s.index].flags&1]
            self.assertEqual(len(groups),1)
            data = groups[0]
            data_records = read_segment_fixups(built.data,built.native.segment_records[data.index],data.data)
            run = min((f for f in functions if f.offset>function.offset),key=lambda f:f.offset)
            anchors = [i.operands[-1].imm for i in decompile.procedure_body(code,run)
                       if i.mnemonic=='mov' and i.op_str.startswith('ax, 0x')]
            self.assertEqual(len(anchors),1)
            delta = anchors[0]-0x5514
            bridge_count = 0
            checked_far,checked_near,checked_fields = set(),set(),set()
            for left,right in zip(original,actual):
                expected,got = bytearray(left.bytes),bytearray(right.bytes)
                if left.mnemonic=='lcall':
                    identity = self.ne_pointer_target(native.segments[1].data,native_records,left.address+1)
                    if right.mnemonic=='lcall' and len(right.operands)==2:
                        target = self.ne_pointer_target(code.data,records,right.address+1)
                    else:
                        self.assertEqual((right.mnemonic,right.bytes[:2]),('lcall',bytes.fromhex('ff1e')))
                        self.assertIn(identity,bridge_targets)
                        target = self.ne_pointer_target(data.data,data_records,right.disp)
                        bridge_count += 1
                    segment,callee = identity
                    if segment==33:
                        if callee in (0x148C,0x14A4,0x14E1):
                            self.assert_stock_arithmetic_target(native,built,target,callee)
                        elif callee==0x1899:
                            self.assertEqual(built.segments[target[0]].data[target[1]:target[1]+32],
                                             native.segments[33].data[callee:callee+32])
                        else:
                            self.assertEqual(callee,0x1D8C)
                            provider = built.segments[target[0]].data[target[1]:target[1]+29]
                            self.assertEqual(provider[3:],native.segments[33].data[callee+3:callee+29])
                            seed = next(decompile.engine().disasm(provider,target[1])).operands[-1].imm
                            seed_body = list(decompile.engine().disasm(built.segments[target[0]].data[seed:seed+54],seed))
                            seed_native = list(decompile.engine().disasm(native.segments[33].data[0x1DE9:0x1E1F],0x1DE9))
                            self.assertEqual(len(seed_body),len(seed_native))
                            seed_delta = seed_body[0].disp-0x4A06
                            for a,b in zip(seed_native,seed_body):
                                e,g = bytearray(a.bytes),bytearray(b.bytes)
                                if self.is_ds_address(a):
                                    self.assertEqual(b.disp-a.disp,seed_delta)
                                    e[a.disp_offset:a.disp_offset+a.disp_size]=g[b.disp_offset:b.disp_offset+b.disp_size]
                                elif a.mnemonic=='mul':
                                    self.assertEqual(b.disp,seed+54)
                                    e[a.disp_offset:a.disp_offset+a.disp_size]=g[b.disp_offset:b.disp_offset+b.disp_size]
                                self.assertEqual(e,g)
                            self.assertEqual(built.segments[target[0]].data[seed+54:seed+56],
                                             native.segments[33].data[0x1E1F:0x1E21])
                    else:
                        callee_function = next(f for f in decompile.discover(native.segments[segment]) if f.offset==callee)
                        ret = decompile.procedure_body(native.segments[segment],callee_function)[-1]
                        self.assertEqual(ret.mnemonic,'retf')
                        self.assert_marker_target(built,target,callee,ret.operands[0].imm if ret.operands else 0)
                    checked_far.add(identity)
                    continue
                if left.mnemonic=='call':
                    self.assertEqual(right.mnemonic,'call')
                    callee = left.operands[-1].imm
                    provider = next(f for f in functions if f.offset==right.operands[-1].imm)
                    called = decompile.procedure_body(code,provider)
                    self.assertTrue(any(i.mnemonic=='mov' and i.operands[-1].type==decompile.capstone.CS_OP_IMM
                                        and i.operands[-1].imm==callee for i in called))
                    original_function = next(f for f in decompile.discover(native.segments[1]) if f.offset==callee)
                    ret = decompile.procedure_body(native.segments[1],original_function)[-1]
                    self.assertEqual((called[-1].mnemonic,called[-1].op_str),(ret.mnemonic,ret.op_str))
                    checked_near.add(callee)
                    expected[left.imm_offset:left.imm_offset+left.imm_size]=got[right.imm_offset:right.imm_offset+right.imm_size]
                elif left.mnemonic.startswith('j'):
                    self.assertEqual(native_indices[left.operands[-1].imm],indices[right.operands[-1].imm])
                    expected[left.imm_offset:left.imm_offset+left.imm_size]=got[right.imm_offset:right.imm_offset+right.imm_size]
                elif self.is_ds_address(left):
                    self.assertTrue(self.is_ds_address(right))
                    self.assertEqual(right.disp-left.disp,delta)
                    checked_fields.add(left.disp)
                    expected[left.disp_offset:left.disp_offset+left.disp_size]=got[right.disp_offset:right.disp_offset+right.disp_size]
                self.assertEqual(expected,got,(hex(left.address),left.op_str,right.op_str))
            self.assertEqual((bridge_count,len(checked_far),len(checked_near)),(0,30,13))
            self.assertEqual(checked_fields,fields)
        emitted = flat_data_references((ROOT/'src/main/ABRECHNE.PAS').read_text())
        from naming_stats import TOKEN, tokens
        def german_tokens(source):
            return '\0'.join(TOKEN.match(source, offset)[0] for _, offset in tokens(source, False))
        committed = dict(pascal_source.segment_routines(1))[routine(1, 'RunAccountingPhase')[0]]
        self.assertIn(german_tokens(flat_data_references(committed)), german_tokens(emitted))

    def test_layered_tile_renderer_preserves_full_extent_tables_and_all_operands(self):
        from rebrew.formats.ne_relocations import read_segment_fixups
        from rebrew.formats.import_table import parse_imports
        native = decompile.Image(ROOT/'original/holiday.exe')
        raw = native.segments[10].data[0xE68:0x21B7]
        self.assertEqual(len(raw),4943)
        self.assertEqual(raw[-3:],bytes.fromhex('c20600'))
        self.assertEqual(raw[0x1E9D-0xE68],0x9A)
        instructions = list(decompile.engine().disasm(raw,0))
        self.assertEqual(sum(i.size for i in instructions),4943)
        native_records = read_segment_fixups(native.data,native.native.segment_records[10],native.segments[10].data)
        split = native_records[0x1E9E]
        self.assertEqual((split.source,split.flags&3,split.target2),(3,1,34))
        body = routine(10, 'procedure RenderMapColumns(First,Last,Shift:Integer);')[1]
        source = ROOT/'.scratch/g10-layered-renderer-test.pas'
        source.write_text(r"""unit BMATCHU;
{$F+}
interface
uses WinTypes,ExtCtrls,Graphics,Forms,WinProcs;
type
  PCharPointerSlot = ^PChar;
  TTileKindView = packed record
    Kind: Byte;
  end;
  PTileKindView = ^TTileKindView;
"""+source_types('UIBASE', 'TMultiTileFootprintView', 'TFootprintView', 'TByteIndexedFootprints', 'PByteIndexedFootprints')+r"""  TTileRenderDefinitionView = TMultiTileFootprintView;
  TTileRenderDefinitions = TByteIndexedFootprints;
  PTileRenderDefinitions = PByteIndexedFootprints;
const
  MapOverlayRating = 1;
procedure Run;
implementation
type TTileByteGrid=array[0..0,0..250]of Byte;PTileByteGrid=^TTileByteGrid;
var
Gap0000:array[0..85]of Byte;
ActorUpdateFlags:TActorUpdateFlags;
MapOverlayFlags:TMapOverlayFlags;
MapOverlayPad:array[0..1]of Byte;
Gap005C:array[0..19]of Byte;
OwnerColorState:TOwnerColorState;
MapFacingStorage:array[0..1]of Byte;
Gap007E:array[0..7]of Byte;
TerrainEventFlagBytes:array[0..1]of Byte;
Gap0088:array[0..35]of Byte;
TerrainSlopeHeights:array[0..18]of SmallInt;
Gap00D2:array[0..47]of Byte;
Gap0102:array[0..4349]of Byte;
TerrainSlopeLeadSpacer:array[0..1]of Byte;
TerrainSlopeTableOffsets:array[0..21]of Word;
TerrainSlopeTailSpacer:array[0..91]of Byte;
Gap128A:array[0..31]of Byte;
SlopeAndDisplayPrefix:array[0..17]of Byte;
MapImageWidthWord:SmallInt;
MapImageHeightWord:SmallInt;
SlopeAndDisplayTail:array[0..9]of Byte;
Gap12CA:array[0..1983]of Byte;
RenderTileHalfWidths:array[0..1]of SmallInt;
Gap1A8E:array[0..14925]of Byte;
GraphicResources:TGraphicResourceStateView;
GroundNumberTablePtr:PGroundFrameEntries;
TerrainPositionTables:TTerrainPositionPointers;
TileRenderDefinitionsPtr:PTileRenderDefinitions;
BuildingPositionsPtr:PAllocatedBuildingSpritePositions;
Gap54FA:array[0..5]of Byte;
TerrainHeightMap:PTileByteGrid;
TerrainBaseKindMap:PTileByteGrid;
StructureTileKindMap:PTileByteGrid;
TerrainSlopeKindMap:PTileByteGrid;
TileVisualVariantMap:PTileByteGrid;
TileOwnerIdMap:PTileByteGrid;
TileRatingMap:PTileByteGrid;
Gap551C:array[0..19]of Byte;
ViewportOriginX:Word;
ViewportOriginY:Word;
ViewportParityBias:Word;
Gap5536:array[0..2697]of Byte;
PalmAtlasDC:Word;
HouseAtlasDC:Word;
Gap5FC4:array[0..9]of Byte;
GroundAtlasDC:Word;
Gap5FD0:array[0..17]of Byte;
MainMapCanvasHandle:Word;
BitmapCanvases:packed record Values:array[0..17]of HDC;end absolute PalmAtlasDC;
Gap5FE4:array[0..145]of Byte;
SpriteDescriptorIndex:SmallInt;
Gap6078:array[0..11]of Byte;
ElevationPixelOffset:SmallInt;
RenderedTileImageHeight:SmallInt;
RenderedObjectSheet:Word;
RenderedTilePainted:Byte;
Gap608C:array[0..1189]of Byte;
MainScreenFormPtr:Pointer;
Gap6536:array[0..327]of Byte;
SlopeRotationTablePtr:array[0..75]of Byte;
Anchor,Marker:Word;
StormSurgeActive:ShortInt absolute TerrainEventFlagBytes;
MapFacing:ShortInt absolute MapFacingStorage;
ConstructionPreviewSprites:TConstructionPreviewSprites absolute TerrainSlopeTableOffsets;
ViewportOriginXSigned:Integer absolute ViewportOriginX;ViewportOriginYSigned:Integer absolute ViewportOriginY;
procedure CacheBitmapCanvasHandles;begin Marker:=$1418;end;
function GetViewCornerHeight(A,B:Integer):Byte;begin Marker:=$75E;GetViewCornerHeight:=0;end;
function GetMinCellHeight(A,B:Integer):Byte;begin Marker:=$208D;GetMinCellHeight:=0;end;
function GetMaxCellHeight(A,B:Integer):Byte;begin Marker:=$1FDB;GetMaxCellHeight:=0;end;
function MinInt32(A,B:LongInt):LongInt;begin Marker:=$F53;MinInt32:=0;end;
function RotateTileKindAndFrame(var P:Byte;X:Byte):Byte;begin Marker:=$997;RotateTileKindAndFrame:=0;end;
{$F-}
"""+re.sub(r'\b(?:DataVal|GFX|MAP|DATEN|SCHIRM|UIBASE)\.', '', body)+
                          '\n{$F+}\nprocedure Run;begin RenderMapColumns(0,19,0);Anchor:=Ofs(SlopeRotationTablePtr);end;\nend.\n')
        add_types(source, (RENDER_TABLE_TYPES + 'type\n' +
                  '  THauptschirm = class(TForm) Ueberschriftbild,ButtonImage,Hauptbild:TImage; end;\n' +
                  source_types('UIBASE', 'TAllocatedBuildingSpritePositions',
                               'PAllocatedBuildingSpritePositions',
                               'TGroundSpritePosition', 'TGroundSpritePositions', 'PGroundSpritePositions',
                               'TGraphicSpritePositions', 'PGraphicSpritePositions',
                               'TRoadSpritePositions', 'PRoadSpritePositions',
                               'TRiverSpritePositions', 'PRiverSpritePositions') +
                  source_types('UIBASE.INC', 'TConstructionPreviewSprites') +
                  source_types('UIBASE', 'TPlayerColorOrder') +
                  source_types('DATEN', 'TActorUpdateFlags', 'TMapOverlayFlags', 'TOwnerColorState') +
                  source_types('MAP', 'TGroundFrameEntry', 'TGroundFrameEntries', 'PGroundFrameEntries',
                               'TGroundPositionTable', 'PGroundPositionTable',
                               'TGraphicPositionTable', 'PGraphicPositionTable',
                               'TRoadPositionTable', 'PRoadPositionTable',
                               'TRiverPositionTable', 'PRiverPositionTable',
                               'TGraphicResourceStateView', 'TTerrainPositionPointers',
                               'PViewportColumnOffsets', 'PViewportRowOffsets', 'PViewportSteps')).replace('UIBASE.', ''))
        probes = byte_match.compile_probe(source,'g10-layered-renderer-test','Run;','-$S-')
        self.assertTrue(probes)
        fields = (86, 88, 89, 115, 124, 134, 172, 4610, 4620, 4624, 4626, 4628, 4630, 4632, 4798, 6794, 21726, 21730, 21734, 21738, 21742, 21746, 21750, 21760, 21764, 21768, 21772, 21776, 21780, 21784, 21808, 21810, 21812, 24512, 24514, 24526, 24546, 24694, 24708, 24710, 24712, 24714, 25906, 26238, 26242, 26246, 26250, 26254, 26258, 26262, 26266, 26270, 26274, 26276, 26278, 26280, 26282, 26284, 26286, 26288, 26290, 26292, 26294, 26296, 26298, 26300, 26301, 26302, 26303, 26304, 26305, 26306, 26310)
        immediates = (971,4424)
        contracts = {0x1418:(6,0),0x75E:(10,4),0x208D:(6,4),0xF53:(6,8),0x1FDB:(6,4),0x997:(10,6)}
        checked = 0
        for path in probes:
            built = decompile.Image(path)
            matches = self.body_matches(native,built,10,0xE68,4943,immediates)
            self.assertEqual(len(matches),1)
            self.assert_anchor_fields(native,[path],0xE68,4943,fields,0x667E,10,immediates)
            segment,entry = matches[0]
            code = built.segments[segment]
            records = read_segment_fixups(built.data,built.native.segment_records[segment],code.data)
            imports = parse_imports(path)
            counted = {}
            for ins in instructions:
                if ins.mnemonic!='lcall':
                    continue
                at = ins.address
                record = native_records.get(0xE68+at+1) or native_records[0xE68+at+3]
                other = records.get(entry+at+1) or records[entry+at+3]
                if record.flags&3==1:
                    self.assertEqual((record.target2,other.source,other.flags&3,other.target2),(34,3,1,34))
                    self.assertEqual(imports[other.target1-1]['dll'],'GDI')
                    callee = 'BitBlt'
                else:
                    callee = ins.operands[-1].imm
                    target = self.ne_pointer_target(code.data,records,entry+at+1)
                    if callee in contracts:
                        self.assertEqual(record.target1-1,contracts[callee][0])
                        self.assert_marker_target(built,target,callee,contracts[callee][1])
                    elif callee==0x1F2E:
                        self.assertEqual(record.target1-1,28)
                        self.assertIn(target,self.body_matches(native,built,28,0x1F2E,45))
                    else:
                        self.assertEqual((record.target1-1,callee),(27,0xE60))
                        provider = built.segments[target[0]].data[target[1]:target[1]+247]
                        self.assertEqual(provider[:22],native.segments[27].data[0xE60:0xE60+22])
                        self.assertEqual(provider[-4:],bytes.fromhex('c9ca0400'))
                counted[callee] = counted.get(callee,0)+1
            self.assertEqual(counted,{'BitBlt':20,0x1418:1,0xE60:1,0x1F2E:1,0x75E:1,0x208D:1,0x997:2,0xF53:16,0x1FDB:2})
            checked += 1
        self.assertEqual(checked,2)
        whole = decompile.Image(ROOT/'bin/main/HOLIDAY.EXE')
        self.assertEqual(len(self.body_matches(native,whole,10,0xE68,4943,immediates)),1)

    def test_owner_line_preserves_boolean_outputs_directions_and_callee_bindings(self):
        from rebrew.formats.ne_relocations import read_segment_fixups
        native = decompile.Image(ROOT/'original/holiday.exe')
        raw = native.segments[16].data[0x3216:0x3C3C]
        instructions = list(decompile.engine().disasm(raw,0))
        native_records = read_segment_fixups(native.data,native.native.segment_records[16],native.segments[16].data)
        body = routine(16, 'TryPlaceOwnedTileLine')[1]
        source = ROOT/'.scratch/g10-owner-line-test.pas'
        source.write_text('unit BMATCHU;\n{$F+}\ninterface\nprocedure Run;\nimplementation\nconst SoundRoadBuild=17;ActiveCompany=1;\n'
                          ' SlopeRisingNegX=0;SlopeRisingPosY=1;SlopeRisingPosX=2;SlopeRisingNegY=3;\n'
                          ' ShoreTerrainKind=3;LastRiverBridgeTerrainKind=58;\n'
                          ' FirstBridgeableRiverTerrainKind=59;LastBridgeableRiverTerrainKind=62;\n'
                          'type TTileByteGrid=array[0..0,0..250]of Byte;PTileByteGrid=^TTileByteGrid;\n'
                          'var ActorUpdateFlags:packed record ActorFrameEnabled:ShortInt;RivalTaskUpdatesEnabled:Byte;end;\n'
                          ' Gap0058:array[0..$54BB]of Byte;TileOwnerIdMap:PTileByteGrid;\n'
                          ' Gap5518:array[0..$E2B]of Byte;DragPreviewStartX,DragPreviewStartY:Word;Pad6348:array[0..3]of Byte;\n'
                          ' Pair634C:array[0..1]of Byte;Gap634E:array[0..$CF5]of Byte;PointerInput: packed record\n'
                          '    MouseX, MouseY, PreviousMouseX, PreviousMouseY: Integer;\n'
                          '    ShiftBits, UnusedAfterShiftBits: Byte;\n'
                          '    DragStartTerrainKind, DragStartSlopeKind: Byte;\n'
                          '  end;\n\n'
                          ' Anchor,Marker:Word;DragPreviewActiveFlag:Byte absolute Pair634C;\n'
                          'function CanExtendConstructionDragLine(A,B:Word):Boolean;begin Marker:=$2831;CanExtendConstructionDragLine:=False;end;\n'
                          'function CanPlaceConstructionCrossingTile(A,B:Word):Boolean;begin Marker:=$2A82;CanPlaceConstructionCrossingTile:=False;end;\n'
                          'procedure PlaceConstructionGroundTile(A,B:Word);begin Marker:=$2B0C;end;\n'
                          'function ReadBoundedTerrainBaseKind(A,B:Integer):Integer;begin Marker:=$3E0D;ReadBoundedTerrainBaseKind:=0;end;\n'
                          'function ReadBoundedTerrainSlopeKind(A,B:Integer):Integer;begin Marker:=$3E8D;ReadBoundedTerrainSlopeKind:=0;end;\n'
                          'function ReadBoundedTileOwnerId(A,B:Integer):Integer;begin Marker:=$3F15;ReadBoundedTileOwnerId:=0;end;\n'
                          'procedure PlaySoundEffect(A:Word);begin Marker:=$30B6;end;\n{$F-}\n'
                          'procedure PlaceConstructionCrossingTile(A,B:Word);begin Marker:=$2E6A;end;\n{$F+}\n'
                          + body.replace('DataVal.', '').replace('SOUND.', '').replace('MAP.', '') +
                          '\nprocedure Run;var X,Y:Byte;N:LongInt;B:Boolean;begin B:=TryPlaceOwnedTileLine(1,2,3,4,5,X,Y,N);Anchor:=Ofs(TileOwnerIdMap);end;\nend.\n')
        probes = byte_match.compile_probe(source,'g10-owner-line-test','Run;','-$S-')
        self.assertTrue(probes)
        identities = {0x2831:(16,4),0x2A82:(16,4),0x2B0C:(16,4),
                      0x3E0D:(0,4),0x3E8D:(0,4),0x3F15:(0,4),0x30B6:(20,2)}
        checked = 0
        for path in probes:
            built = decompile.Image(path)
            code = built.segments[0]
            records = read_segment_fixups(built.data,built.native.segment_records[0],code.data)
            functions = list(decompile.discover(code))
            for function in functions:
                if function.size!=2598:
                    continue
                entry = function.offset
                actual = code.data[entry:entry+2598]
                others = {i.address:i for i in decompile.engine().disasm(actual,entry)}
                expected = bytearray(raw)
                near_count,far_count = 0,0
                for ins in instructions:
                    if ins.mnemonic=='call':
                        self.assertEqual((0x3216+ins.operands[0].imm)&0xFFFF,0x2E6A)
                        other = others[entry+ins.address]
                        target = other.operands[0].imm&0xFFFF
                        helper, = [f for f in functions if f.offset==target]
                        code_ins = decompile.procedure_body(code,helper)
                        self.assertTrue(any(i.mnemonic=='mov' and i.operands[-1].type==decompile.capstone.CS_OP_IMM
                                            and i.operands[-1].imm==0x2E6A for i in code_ins))
                        self.assertEqual((code_ins[-1].mnemonic,code_ins[-1].operands[0].imm),('ret',4))
                        expected[ins.address+1:ins.address+3] = other.bytes[1:3]
                        near_count += 1
                    elif ins.mnemonic=='lcall':
                        callee = ins.operands[-1].imm
                        record = native_records[0x3216+ins.address+3]
                        self.assertEqual((record.source,record.flags&3,record.target1-1),(2,0,identities[callee][0]))
                        target = self.ne_pointer_target(code.data,records,entry+ins.address+1)
                        self.assert_marker_target(built,target,callee,identities[callee][1])
                        far_count += 1
                self.assertEqual((near_count,far_count),(4,53))
                adapted = copy(native)
                adapted.segments = list(native.segments)
                adapted.segments[16] = copy(native.segments[16])
                adapted.segments[16].data = native.segments[16].data[:0x3216]+expected+native.segments[16].data[0x3C3C:]
                self.assertIn((0,entry),self.body_matches(adapted,built,16,0x3216,2598))
                self.assert_anchor_fields(adapted,[path],0x3216,2598,(0x56,0x5514,0x6344,0x6346,0x634C,0x704E),0x5514,16)
                self.assertEqual(actual[-3:],bytes.fromhex('ca1600'))
                self.assertEqual(actual[:4],bytes.fromhex('c8080000'))
                checked += 1
        self.assertEqual(checked,2)

    def test_menu_rows_preserve_filters_colors_bars_and_selected_cost(self):
        from rebrew.formats.ne_relocations import read_segment_fixups
        from rebrew.formats.import_table import parse_imports
        native = decompile.Image(ROOT/'original/holiday.exe')
        raw = native.segments[16].data[0x2D9:0xBE9]
        instructions = list(decompile.engine().disasm(raw,0))
        native_records = read_segment_fixups(native.data,native.native.segment_records[16],native.segments[16].data)
        body = routine(16, 'procedure DrawMenuRows(SelectedMode:Word);')[1]
        source = ROOT/'.scratch/g10-menu-rows-test.pas'
        source.write_text('unit BMATCHU;\n{$F+}\ninterface\nuses WinTypes,Classes,Controls,Forms,Graphics,ExtCtrls,SysUtils,WinProcs;\n'+MENU_CONTROL_STUBS+'\nconst TextAlignLeft=0;TextAlignCenter=1;TextAlignRight=2;ActiveCompany=1;\n  FontTitle=1;FontPrompt=7;FontBody=9;FontHighlight=10;FontAlert=11;\n  MenuRowColors:array[Boolean]of Word=(9,7);\nprocedure Run;\nimplementation\ntype TTileByteGrid=array[0..0,0..250]of Byte;PTileByteGrid=^TTileByteGrid;\nvar TileOwnerIdMap:PTileByteGrid;Gap5518:array[0..$19F7]of Byte;LodgingHeadOffset,LodgingHeadSelector:Word;\n FacilityHeadOffset,FacilityHeadSelector:Word;\n Gap6F18:array[0..$9B]of Byte;MenuWindowOffset,G6FB6,MenuMode:Word;\n Gap6FBA:array[0..3]of Byte;MenuSelectedIndex,MenuEntriesOffset,MenuEntriesSelector,MenuLastEntryIndex:Word;\n Gap6FC6:array[0..$39F]of Byte;BuildingShortNamesPtr:Pointer;Gap736A:array[0..3]of Byte;\n BuildingPricesPtr,BuildingAttributesPtr:Pointer;Anchor,Marker:Word;\nfunction FormatScaledHundredths(N:LongInt):String;begin Marker:=$13DA;FormatScaledHundredths:=\'\';end;\nfunction MaxInt32(A,B:LongInt):LongInt;begin Marker:=$F19;MaxInt32:=0;end;\nfunction FormatScaledInteger(N:LongInt):String;begin Marker:=$11A0;FormatScaledInteger:=\'\';end;\nprocedure DrawBitmapText(A0:Pointer;A1:Word;A2,A3,A4:Integer;A5:Byte;A6:Word;A7:String);begin Marker:=$23D3;end;\n'+body.replace('GFX.','').replace('DataVal.','')+
                          '\nprocedure Run;begin DrawMenuRows(0);Anchor:=Ofs(TileOwnerIdMap);end;\nend.\n')
        map_source = (ROOT / 'src/main/MAP.PAS').read_text()
        name_types = re.search(r'(?ms)^  TBuildingNameRows =.*?^  PBuildingNameRows = \^TBuildingNameRows;', map_source).group()
        uibase_source = (ROOT / 'src/main/UIBASE.PAS').read_text()
        rule_types = re.search(r'(?ms)^  TPlacementBaseScore = packed record\n.*?^  PByteIndexedBuildingPrices = \^TByteIndexedBuildingPrices;', uibase_source).group()
        entry_types = source_types('UIBASE', 'TRegionTilePoint', 'PLodgingNode', 'TLodgingNode',
                                   'PFacilityNode', 'TFacilityNode', 'PMenuEntryView', 'TMenuEntryView',
                                   'TMenuEntryTable', 'PMenuEntryTable')
        probe_source = source.read_text().replace('BuildingShortNamesPtr:Pointer;', 'BuildingShortNamesPtr:PBuildingNameRows;')
        probe_source = probe_source.replace(
            'BuildingPricesPtr,BuildingAttributesPtr:Pointer;',
            'BuildingPricesPtr:PByteIndexedBuildingPrices;\n BuildingAttributesPtr:PByteIndexedPlacementRules;')
        probe_source = probe_source.replace(
            'LodgingHeadOffset,LodgingHeadSelector:Word;\n FacilityHeadOffset,FacilityHeadSelector:Word;',
            'LodgingHeadOffset:PLodgingNode;\n FacilityHeadOffset:PFacilityNode;')
        probe_source = probe_source.replace('type TTileByteGrid=', 'type\n' + name_types + '\n' + rule_types + '\n' + entry_types + '\n TTileByteGrid=', 1)
        source.write_text(probe_source)
        add_menu_form_view(source)
        probes = self.compile_widget_probe(source,'g10-menu-rows-test','Run;','-$S-')
        self.assertTrue(probes)
        checked = 0
        for path in probes:
            built = decompile.Image(path)
            code = built.segments[0]
            records = read_segment_fixups(built.data,built.native.segment_records[0],code.data)
            data_segment, = [i for i,r in enumerate(built.native.segment_records) if r.flags&1]
            data = built.segments[data_segment].data
            imports = parse_imports(path)
            functions = list(decompile.discover(code))
            for function in functions:
                if function.size!=2320:
                    continue
                entry = function.offset
                actual = code.data[entry:entry+2320]
                others = {i.address:i for i in decompile.engine().disasm(actual,0)}
                positions,position = {},0
                for ins in instructions:
                    positions[ins.address] = position
                    position += ins.size
                self.assertEqual(position,2320)
                run = min((f for f in functions if f.offset>entry),key=lambda f:f.offset)
                anchors = [i.operands[-1].imm for i in decompile.procedure_body(code,run)
                           if i.mnemonic=='mov' and i.op_str.startswith('ax, 0x')]
                self.assertEqual(len(anchors),1)
                anchor = anchors[0]
                blocks = []
                color_sites,formatter_sites,far_sites,globals_ = [],[],0,set()
                for ins in instructions:
                    at = positions[ins.address]
                    other = others[at]
                    block = bytearray(ins.bytes)
                    if ins.mnemonic=='lcall' and len(ins.operands)==2:
                        record = native_records.get(0x2D9+ins.address+1) or native_records[0x2D9+ins.address+3]
                        if record.flags&3==1:
                            target = records[entry+at+1]
                            self.assertEqual((record.target2,target.source,target.flags&3,target.target2),(34,3,1,34))
                            self.assertEqual(imports[target.target1-1]['dll'],'GDI')
                        else:
                            callee = ins.operands[-1].imm
                            if callee in (0x11A0,0x13DA):
                                self.assertEqual(record.target1-1,6)
                                self.assertEqual((other.mnemonic,len(other.operands)),('lcall',2))
                                target = self.ne_pointer_target(code.data,records,entry+at+1)
                                self.assert_marker_target(built,target,callee,4)
                                formatter_sites.append(callee)
                            else:
                                target = self.ne_pointer_target(code.data,records,entry+at+1)
                                if callee in (0xF19,0x23D3):
                                    self.assertEqual(record.target1-1,6)
                                    self.assert_marker_target(built,target,callee,8 if callee==0xF19 else 20)
                                elif callee==0x1F2E:
                                    self.assertEqual(record.target1-1,28)
                                    self.assertIn(target,self.body_matches(native,built,28,0x1F2E,45))
                                elif callee==0xE60:
                                    self.assertEqual(record.target1-1,27)
                                    provider = built.segments[target[0]].data[target[1]:target[1]+247]
                                    self.assertEqual(provider[:22],native.segments[27].data[0xE60:0xE60+22])
                                    self.assertEqual(provider[-4:],bytes.fromhex('c9ca0400'))
                                elif callee==0x56AC:
                                    self.assertEqual(record.target1-1,28)
                                    self.assertEqual(built.segments[target[0]].data[target[1]:target[1]+19],native.segments[28].data[0x56AC:0x56AC+19])
                                else:
                                    self.assertIn((record.target1-1,callee),((32,0x764),(33,0x14A4),(33,0x14E1)))
                                    if record.target1-1==33:
                                        self.assert_stock_arithmetic_target(native,built,target,callee)
                                    else:
                                        self.assertEqual(built.segments[target[0]].data[target[1]-3:target[1]],b'\x02%d')
                                        expected_formatter = bytearray(native.segments[32].data[0x764:0x795])
                                        expected_formatter[13:15] = (target[1]-3).to_bytes(2,'little')
                                        formatter = copy(native)
                                        formatter.segments = list(native.segments)
                                        formatter.segments[32] = copy(native.segments[32])
                                        formatter.segments[32].data = native.segments[32].data[:0x764]+expected_formatter+native.segments[32].data[0x795:]
                                        self.assertIn(target,self.body_matches(formatter,built,32,0x764,49))
                        far_sites += 1
                    elif self.is_ds_address(ins):
                        if ins.disp==0x337C:
                            self.assertEqual(data[other.disp:other.disp+4],bytes.fromhex('09000700'))
                            color_sites.append(other.disp)
                        else:
                            self.assertEqual(other.disp-anchor,ins.disp-0x5514)
                            globals_.add(ins.disp)
                    if ins.mnemonic.startswith('j'):
                        self.assertEqual(other.size,ins.size)
                        delta = positions[ins.operands[0].imm]-at-ins.size
                        block[ins.imm_offset:ins.imm_offset+ins.imm_size] = delta.to_bytes(ins.imm_size,'little',signed=True)
                    blocks.append(bytes(block))
                self.assertEqual((len(color_sites),len(set(color_sites))),(8,1))
                self.assertEqual(formatter_sites,[0x11A0,0x11A0,0x11A0,0x13DA])
                self.assertEqual(far_sites,74)
                self.assertEqual(globals_,{0x5514,0x6F10,0x6F12,0x6F14,0x6F16,0x6FB4,0x6FB8,0x6FBE,0x6FC0,0x6FC4,0x7366,0x736E,0x7372})
                expected = b''.join(blocks)
                adapted = copy(native)
                adapted.segments = list(native.segments)
                adapted.segments[16] = copy(native.segments[16])
                adapted.segments[16].data = native.segments[16].data[:0x2D9]+expected+native.segments[16].data[0xBE9:]
                self.assertIn((0,entry),self.body_matches(adapted,built,16,0x2D9,2320))
                checked += 1
        self.assertEqual(checked,2)

    def test_rotated_viewport_scroll_preserves_blits_and_redraw_contracts(self):
        from rebrew.formats.ne_relocations import read_segment_fixups
        from rebrew.formats.import_table import parse_imports
        native = decompile.Image(ROOT/'original/holiday.exe')
        raw = native.segments[10].data[0x144:0x75E]
        instructions = list(decompile.engine().disasm(raw,0))
        native_records = read_segment_fixups(native.data,native.native.segment_records[10],native.segments[10].data)
        native_imports = parse_imports(native.native.path)
        body = routine(10, 'procedure ScrollMapView(X,Y:Integer);')[1]
        source = ROOT/'.scratch/g10-scroll-view-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nuses WinTypes,ExtCtrls,Graphics,Forms,WinProcs;\nprocedure Run;\nimplementation\ntype\n  THauptschirm = class(TForm) Ueberschriftbild,ButtonImage,Hauptbild:TImage; end;\nvar Prefix:array[0..$7B]of Byte;MapFacingStorage:array[0..1]of Byte;\n Gap007E:array[0..$122B]of Byte;SlopeAndDisplayPrefix:array[0..17]of Byte;\n MapImageWidthWord:SmallInt;MapImageHeightWord:SmallInt;\n SlopeAndDisplayTail:array[0..9]of Byte;\n ModeBarAndOptionSpacer:array[0..115]of Byte;\n MapOrientationSetStorage:array[0..1]of Byte;\n MapOrientationSetFlag:Byte absolute MapOrientationSetStorage;\n UnresolvedFlagTail:array[0..9]of Byte;\n Gap134A:array[0..$4C97]of Byte;MainMapCanvasHandle:Word;\n Gap5FE4:array[0..$54D]of Byte;MainScreenFormPtr:Pointer;Anchor,Marker:Word;MapFacing:ShortInt absolute MapFacingStorage;\n{$F+}\nprocedure RenderFullMapView;begin Marker:=$2700;end;\nprocedure RedrawMapColumnRange(A,B:Integer);begin Marker:=$26C8;end;\nprocedure RedrawBottomMapRows(A:Integer);begin Marker:=$2697;end;\nprocedure RedrawTopMapRows(A:Integer);begin Marker:=$26AE;end;\n'+re.sub(r'\b(?:DataVal|DATEN|SCHIRM)\.', '', body)+
                          '\nprocedure Run;begin ScrollMapView(1,0);Anchor:=Ofs(MainMapCanvasHandle);end;\nend.\n')
        probes = byte_match.compile_probe(source,'g10-scroll-view-test','Run;','-$S-')
        self.assertTrue(probes)
        checked = 0
        for path in probes:
            built = decompile.Image(path)
            self.assertEqual(len(self.body_matches(native,built,10,0x144,1562)),1)
            self.assert_anchor_fields(native,[path],0x144,1562,(0x7C,0x12BC,0x12BE,0x133E,0x5FE2,0x6532),0x5FE2,10)
            segment,entry = self.body_matches(native,built,10,0x144,1562)[0]
            code = built.segments[segment]
            records = read_segment_fixups(built.data,built.native.segment_records[segment],code.data)
            imports = parse_imports(path)
            counters = {}
            for ins in instructions:
                if ins.mnemonic!='lcall':
                    continue
                at = ins.address
                record = native_records.get(0x144+at+1) or native_records[0x144+at+3]
                other = records.get(entry+at+1) or records[entry+at+3]
                if record.flags&3==1:
                    self.assertEqual((record.target2,other.source,other.flags&3,other.target2),(34,3,1,34))
                    self.assertEqual(native_imports[record.target1-1]['dll'],'GDI')
                    self.assertEqual(imports[other.target1-1]['dll'],'GDI')
                    callee = 'BitBlt'
                else:
                    callee = ins.operands[-1].imm
                    target = self.ne_pointer_target(code.data,records,entry+at+1)
                    if callee in (0x2697,0x26AE,0x26C8,0x2700):
                        self.assertEqual(record.target1-1,10)
                        self.assert_marker_target(built,target,callee,0 if callee==0x2700 else 4 if callee==0x26C8 else 2)
                    elif callee==0x1F2E:
                        self.assertEqual(record.target1-1,28)
                        self.assertIn(target,self.body_matches(native,built,28,0x1F2E,45))
                    else:
                        self.assertEqual((record.target1-1,callee),(27,0xE60))
                        provider = built.segments[target[0]].data[target[1]:target[1]+247]
                        self.assertEqual(provider[:22],native.segments[27].data[0xE60:0xE60+22])
                        self.assertEqual(provider[-4:],bytes.fromhex('c9ca0400'))
                counters[callee] = counters.get(callee,0)+1
            self.assertEqual(counters,{'BitBlt':15,0xE60:8,0x1F2E:8,0x2697:3,0x26AE:4,0x26C8:8,0x2700:6})
            checked += 1
        self.assertEqual(checked,2)

    def test_positive_row_shift_uses_signed_guard_and_actual_near_redraw(self):
        self.assert_redraw_helper(0x2697,23)

    def test_negative_row_shift_uses_signed_guard_and_actual_near_redraw(self):
        self.assert_redraw_helper(0x26AE,26)

    def test_full_row_redraw_binds_actual_near_provider(self):
        self.assert_redraw_helper(0x2700,14)

    def assert_redraw_helper(self, offset, size):
        from rebrew.metadata.functions import load_metadata
        native = decompile.Image(ROOT/'original/holiday.exe')
        name = load_metadata(ROOT)['MAIN', 0xA0000 + offset]['symbol']
        body = routine(10, name)[1]
        source = ROOT/f'.scratch/g10-redraw-helper-{offset:04x}.pas'
        argument = '' if offset==0x2700 else '(1)'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\nimplementation\nvar Marker:Word;\n'
                          '{$F-}\nprocedure RenderMapColumns(A,B,C:Word);begin Marker:=$E68;end;\n{$F+}\n'+body+
                          f'\nprocedure Run;begin {name}{argument};end;\nend.\n')
        probes = byte_match.compile_probe(source,f'g10-redraw-helper-{offset:04x}','Run;','-$S-')
        self.assertTrue(probes)
        raw = native.segments[10].data[offset:offset+size]
        original, = [i for i in decompile.engine().disasm(raw,0) if i.mnemonic=='call']
        self.assertEqual((offset+original.operands[0].imm)&0xFFFF,0xE68)
        checked = 0
        for path in probes:
            built = decompile.Image(path)
            functions = list(decompile.discover(built.segments[0]))
            for function in functions:
                if function.size!=size:
                    continue
                entry = function.offset
                actual = built.segments[0].data[entry:entry+size]
                calls = [i for i in decompile.engine().disasm(actual,entry) if i.mnemonic=='call']
                if len(calls)!=1:
                    continue
                call = calls[0]
                target = call.operands[0].imm&0xFFFF
                helpers = [f for f in functions if f.offset==target]
                self.assertEqual(len(helpers),1)
                instructions = decompile.procedure_body(built.segments[0],helpers[0])
                self.assertTrue(any(i.mnemonic=='mov' and i.operands[-1].type==decompile.capstone.CS_OP_IMM
                                    and i.operands[-1].imm==0xE68 for i in instructions))
                self.assertEqual((instructions[-1].mnemonic,instructions[-1].operands[0].imm),('ret',6))
                expected = bytearray(raw)
                expected[original.address+1:original.address+3] = call.bytes[1:3]
                self.assertEqual(actual,expected)
                checked += 1
        self.assertEqual(checked,2)

    def assert_stock_arithmetic_target(self, native, built, target, callee):
        size = {0x148C:24,0x14A4:61,0x14E1:166}[callee]
        provider = bytearray(built.segments[target[0]].data[target[1]:target[1]+size])
        original = bytearray(native.segments[33].data[callee:callee+size])
        if callee!=0x148C:
            self.assertEqual(original[:2],bytes.fromhex('803e'))
            self.assertEqual(provider[:2],original[:2])
            original[2:4] = provider[2:4]
        if callee==0x14E1:
            jump = next(decompile.engine().disasm(provider[124:127],target[1]+124))
            self.assertEqual(jump.mnemonic,'jmp')
            error_at = jump.operands[0].imm
            original[125:127] = provider[125:127]
            error_bytes = bytearray(native.segments[33].data[0x60:0x85])
            error_bytes[31:33] = (error_at+36).to_bytes(2,'little')
            adapted_error = copy(native)
            adapted_error.segments = list(native.segments)
            adapted_error.segments[33] = copy(native.segments[33])
            adapted_error.segments[33].data = native.segments[33].data[:0x60]+error_bytes+native.segments[33].data[0x85:]
            self.assertIn((target[0],error_at),self.body_matches(adapted_error,built,33,0x60,37))
            error = list(decompile.engine().disasm(built.segments[target[0]].data[error_at:error_at+37],error_at))
            self.assertEqual([i.disp-int.from_bytes(provider[2:4],'little')
                              for i in error if self.is_ds_address(i)],
                             [0x49EC-0x4A14,0x49EE-0x4A14,0x49EC-0x4A14,0x4A04-0x4A14])
        self.assertEqual(provider,original)

    def test_weighted_state_update_preserves_native_locals_and_percent_composition(self):
        from rebrew.formats.ne_relocations import read_segment_fixups
        native = decompile.Image(ROOT/'original/holiday.exe')
        raw = native.segments[1].data[0xF37:0x15DD]
        instructions = list(decompile.engine().disasm(raw,0))
        body = routine(1, 'procedure UpdateRegionCompositeScores(RegionState:Pointer);')[1]
        source = ROOT/'.scratch/g10-weighted-state-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\nimplementation\ntype\n' +
                          source_types('ABRECHNE', 'TAccountingBandRow', 'TAccountingBoard', 'PAccountingBoard').replace('DATEN.', '') +
                          'var ModeBarAndOptionSpacer:array[0..127]of Byte;\nClassCategoryView:packed record Prefix:array[0..$75]of Byte;\n Categories:array[-1..11]of Byte;end absolute ModeBarAndOptionSpacer;\n Gap134A:array[0..$393B]of Byte;FacilityReferenceCursor:Pointer;\n Gap4C8A:array[0..$26E7]of Byte;BuildingAttributesPtr:Pointer;Anchor,Marker:Word;\n{$F+}\nprocedure TransformStatisticsVector(A:Pointer);begin Marker:=$780;end;\nfunction MaxInt32(A,B:LongInt):LongInt;begin Marker:=$F19;MaxInt32:=0;end;\nfunction MinInt32(A,B:LongInt):LongInt;begin Marker:=$F53;MinInt32:=0;end;\n{$F-}\nfunction ApplyWeightedScoreFactor(A,B:LongInt;C:ShortInt):LongInt;begin Marker:=$DE9;ApplyWeightedScoreFactor:=0;end;\nfunction NormalizeScorePercent(A:LongInt;B:ShortInt):LongInt;begin Marker:=$D10;NormalizeScorePercent:=0;end;\n'+body.replace('DataVal.','').replace('WORLDOBJ.','').replace('ClassCategories[','ClassCategoryView.Categories[')+
                          '\n{$F+}\nprocedure Run;begin UpdateRegionCompositeScores(nil);Anchor:=Ofs(FacilityReferenceCursor);end;\nend.\n')
        add_region_types(source)
        add_types(source, ACCOUNTING_TYPES)
        probes = byte_match.compile_probe(source,'g10-weighted-state-test','Run;','-$S-')
        self.assertTrue(probes)
        native_records = read_segment_fixups(native.data,native.native.segment_records[1],native.segments[1].data)
        checked = 0
        for path in probes:
            built = decompile.Image(path)
            code = built.segments[0]
            records = read_segment_fixups(built.data,built.native.segment_records[0],code.data)
            for function in decompile.discover(code):
                if function.size!=1702:
                    continue
                entry = function.offset
                actual = code.data[entry:entry+1702]
                others = {i.address:i for i in decompile.engine().disasm(actual,0)}
                expected = bytearray(raw)
                near_count,far_count = 0,0
                for ins in instructions:
                    at = ins.address
                    other = others[at]
                    if ins.mnemonic=='call':
                        callee = (0xF37+ins.operands[-1].imm)&0xFFFF
                        self.assertIn(callee,(0xD10,0xDE9))
                        target = (other.operands[-1].imm+entry)&0xFFFF
                        funcs = [f for f in decompile.discover(code) if f.offset==target]
                        self.assertEqual(len(funcs),1)
                        called = decompile.procedure_body(code,funcs[0])
                        self.assertTrue(any(i.mnemonic=='mov' and i.operands[-1].type==decompile.capstone.CS_OP_IMM
                                            and i.operands[-1].imm==callee for i in called))
                        self.assertEqual(called[-1].mnemonic,'ret')
                        self.assertEqual(called[-1].operands[0].imm,6 if callee==0xD10 else 10)
                        expected[at+1:at+3] = other.bytes[1:3]
                        near_count += 1
                    elif ins.mnemonic=='lcall':
                        record = native_records[0xF37+at+3]
                        self.assertEqual((record.source,record.flags&3),(2,0))
                        callee = ins.operands[-1].imm
                        target = self.ne_pointer_target(code.data,records,entry+at+1)
                        if callee in (0xF19,0xF53,0x780):
                            self.assertEqual(record.target1-1,15 if callee==0x780 else 6)
                            self.assert_marker_target(built,target,callee,4 if callee==0x780 else 8)
                        else:
                            self.assertEqual(record.target1-1,33)
                            self.assertIn(callee,(0x148C,0x14A4,0x14E1))
                            self.assert_stock_arithmetic_target(native,built,target,callee)
                        far_count += 1
                self.assertEqual((near_count,far_count),(23,28))
                adapted = copy(native)
                adapted.segments = list(native.segments)
                adapted.segments[1] = copy(native.segments[1])
                adapted.segments[1].data = native.segments[1].data[:0xF37]+expected+native.segments[1].data[0x15DD:]
                self.assertIn((0,entry),self.body_matches(adapted,built,1,0xF37,1702))
                self.assert_anchor_fields(adapted,[path],0xF37,1702,(0x1341,0x4C86,0x4C88,0x7372),0x4C86)
                checked += 1
        self.assertEqual(checked,2)

    def test_accounting_expiry_preserves_periods_cursors_and_actual_callees(self):
        from rebrew.formats.ne_relocations import read_segment_fixups
        native = decompile.Image(ROOT/'original/holiday.exe')
        raw = native.segments[1].data[0x4F64:0x5212]
        instructions = list(decompile.engine().disasm(raw,0))
        native_records = read_segment_fixups(native.data,native.native.segment_records[1],native.segments[1].data)
        contracts = {0x269D:(14,112,4),0x2B11:(14,41,6),0x3AC:(6,21,4),
                     0x660:(1,86,4),0x1E7:(15,639,6),0x1419:(14,57,10)}
        calls = [i for i in instructions if i.mnemonic=='lcall']
        self.assertEqual(len(calls),12)
        for ins in calls:
            callee = ins.operands[-1].imm
            segment,size,pop = contracts[callee]
            record = native_records[0x4F64+ins.address+3]
            self.assertEqual((record.source,record.flags&3,record.target1),(2,0,segment+1))
            self.assertEqual(native.segments[segment].data[callee+size-3:callee+size],b'\xca'+pop.to_bytes(2,'little'))
        body = routine(1, 'procedure RunAnnualAccountingRollover;')[1]
        source = ROOT/'.scratch/g10-accounting-expiry-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nuses Forms;\ntype TGeldmenuform=class(TForm)\n public\n  procedure RollFinanceAccountValues;\n  procedure OpenFinanceView(A:Byte);\n  procedure AddFinanceAccountValue(I:ShortInt;N:LongInt);\n end;\nprocedure Run;\nimplementation\nconst FeatureAutoFinanceDisplay=4;EconomyDifficultyEasy=0;EconomyDifficultyNormal=1;EconomyDifficultyHard=2;\ntype TTileByteGrid=array[0..0,0..250]of Byte;PTileByteGrid=^TTileByteGrid;\n PCalendarState=^TCalendarState;\n TCalendarState=object B:Byte;function GetYear:Word;end;\nvar GameFeatureFlags:packed record\n  ContextHints,SoundEffects,WaveAudioAvailable,AuctionStartPrompt,AutoFinanceDisplay,Disasters:Byte;\n end;\n Gap0066:array[0..$25]of Byte;EconomyDifficultyBytes:Word;\n EconomyDifficulty:Word absolute EconomyDifficultyBytes;\n Gap008E:array[0..$123B]of Byte;RenovationPrefixSpacer:array[0..105]of Byte;\n RenovationPeriods:array[0..3]of Byte;RenovationTailSpacer:array[0..17]of Byte;\n Gap134A:array[0..$393F]of Byte;LodgingAccountingCursor:Pointer;\n FacilityAccountingCursor:Pointer;\n Gap4C92:array[0..$881]of Byte;TileOwnerIdMap:PTileByteGrid;\n Gap5518:array[0..$FA9]of Byte;FinanceParametersStorage:array[0..23]of Byte;\n Gap64DA:array[0..$FB]of Byte;GameCalendar:PCalendarState;\n Gap65DA:array[0..$929]of Byte;FinanceMenuFormPtr:Pointer;\n Gap6F08:array[0..7]of Byte;LodgingHeadOffset,LodgingHeadSelector:Word;\n FacilityHeadOffset,FacilityHeadSelector,Anchor,Marker:Word;\n{$F+}\nprocedure TGeldmenuform.RollFinanceAccountValues;begin Marker:=9885;end;\nprocedure TGeldmenuform.OpenFinanceView(A:Byte);begin Marker:=11025;end;\nprocedure TGeldmenuform.AddFinanceAccountValue(I:ShortInt;N:LongInt);begin Marker:=5145;end;\nprocedure AdjustActorBalance(A:LongInt;B:Byte);begin Marker:=487;end;\nfunction TCalendarState.GetYear:Word;begin Marker:=$3AC;GetYear:=0;end;\nfunction ComputeBuildingRepairCost(A,B:Byte):LongInt;begin Marker:=$660;ComputeBuildingRepairCost:=0;end;\n{$F-}\n'+body.replace('GELDMENU.','').replace('WORLDOBJ.','').replace('DATEN.','').replace('DataVal.','')+
                          '\n{$F+}\nprocedure Run;begin RunAnnualAccountingRollover;Anchor:=Ofs(GameFeatureFlags);end;\nend.\n')
        add_finance_constants(source)
        add_region_types(source)
        add_finance_terms(source)
        probes = byte_match.compile_probe(source,'g10-accounting-expiry-test','Run;','-$S-')
        self.assertTrue(probes)
        checked = 0
        for path in probes:
            built = decompile.Image(path)
            code = built.segments[0]
            records = read_segment_fixups(built.data,built.native.segment_records[0],code.data)
            functions = list(decompile.discover(code))
            for function in functions:
                if function.size!=686:
                    continue
                entry = function.offset
                actual = code.data[entry:entry+686]
                others = {i.address:i for i in decompile.engine().disasm(actual,0)}
                positions,position = {},0
                for ins in instructions:
                    positions[ins.address] = position
                    position += ins.size
                self.assertEqual(position,686)
                run = min((f for f in functions if f.offset>entry),key=lambda f:f.offset)
                anchors = [i.operands[-1].imm for i in decompile.procedure_body(code,run)
                           if i.mnemonic=='mov' and i.op_str.startswith('ax, 0x')]
                self.assertEqual(len(anchors),1)
                anchor = anchors[0]
                blocks = []
                seen = 0
                for ins in instructions:
                    at = positions[ins.address]
                    other = others[at]
                    block = bytearray(ins.bytes)
                    if ins.mnemonic=='lcall':
                        callee = ins.operands[-1].imm
                        self.assertEqual(other.mnemonic,'lcall')
                        target = self.ne_pointer_target(code.data,records,entry+at+1)
                        self.assert_marker_target(built,target,callee,contracts[callee][2])
                    elif self.is_ds_address(ins):
                        self.assertEqual(other.disp-anchor,ins.disp-0x60)
                        seen += 1
                    if ins.mnemonic.startswith('j'):
                        self.assertEqual(other.size,ins.size)
                        delta = positions[ins.operands[0].imm]-at-ins.size
                        block[ins.imm_offset:ins.imm_offset+ins.imm_size] = delta.to_bytes(ins.imm_size,'little',signed=True)
                    blocks.append(bytes(block))
                self.assertEqual(seen,51)
                expected = b''.join(blocks)
                adapted = copy(native)
                adapted.segments = list(native.segments)
                adapted.segments[1] = copy(native.segments[1])
                adapted.segments[1].data = native.segments[1].data[:0x4F64]+expected+native.segments[1].data[0x5212:]
                self.assertIn((0,entry),self.body_matches(adapted,built,1,0x4F64,686))
                checked += 1
        self.assertEqual(checked,2)

    def test_expiry_loop_preserves_nodes_viewport_and_resolved_far_identities(self):
        from rebrew.formats.ne_relocations import read_segment_fixups

        native = decompile.Image(ROOT/'original/holiday.exe')
        records = read_segment_fixups(native.data,native.native.segment_records[1],native.segments[1].data)
        for site,segment in ((0x52E7,8),(0x52F2,16)):
            self.assertEqual((records[site].source,records[site].flags&3,records[site].target1),(2,0,segment))
        self.assertEqual(native.segments[7].data[0x1EE0+48:0x1EE0+51],bytes.fromhex('ca0400'))
        self.assertEqual(native.segments[15].data[0x203D+312:0x203D+315],bytes.fromhex('ca0400'))
        parent = routine(1, 'procedure DispatchAccountingTick;')[1]
        declaration = 'procedure AdvancePlacementCountdowns;'
        body = declaration + parent.split(declaration, 1)[1].split('\n{$F+}\n', 1)[0]
        source = ROOT/'.scratch/g10-expiry-loop-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nuses Forms;\ntype\n'
                          'TInfoBoxMapPoint=packed record case Boolean of False:(PackedValue:LongInt);True:(TileX,TileY:SmallInt);end;\n'
                          'TInfobox2=class(TForm)\n  private Pad:array[0..101]of Byte;\n'
                          '  public SelectedPoint:TInfoBoxMapPoint;InfoBoxActive:Byte;procedure HideInfoBox;end;\n'
                          'procedure Run;\n'
                          'procedure CompleteTimedPlacement(P:Pointer);\nimplementation\n'
                          'var TileRenderDefinitionsPtr:Pointer;Gap54F6:array[0..$1105]of Byte;InfoBoxFormPtr:Pointer;\n'
                          'Gap6600:array[0..$907]of Byte;PlacementHeadOffset,PlacementHeadSelector,Anchor:Word;\n'
                          'procedure TInfobox2.HideInfoBox;begin end;\n'
                          'procedure CompleteTimedPlacement(P:Pointer);begin end;\n'
                          'procedure TestCountdowns;\n{$F-}\n'+
                          body.replace('INFOBOXU.','').replace('WORLDOBJ.','').replace('GFX.','')+'\n{$F+}\nbegin AdvancePlacementCountdowns;Anchor:=Ofs(PlacementHeadOffset);end;\n'
                          'procedure Run;begin TestCountdowns;end;\nend.\n')
        add_region_types(source)
        add_types(source, 'type\n' + source_types('UIBASE', 'TMultiTileFootprintView', 'TFootprintView',
                                                  'TFootprintViews', 'PFootprintViews'))
        probes = byte_match.compile_probe(source,'g10-expiry-loop-test','Run;','-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native,probes,0x5212,245,(0x54F2,0x65FC,0x6F08,0x6F0A),0x6F08)
        for path in probes:
            self.assertEqual(len(self.body_matches(native,decompile.Image(path),1,0x5212,245)),1)

    def test_menu_axis_gate_preserves_boolean_cases_and_all_global_operands(self):
        native = decompile.Image(ROOT/'original/holiday.exe')
        declaration = 'function CanExtendConstructionDragLine(TileX,TileY:Integer):Boolean;'
        body = routine(16, declaration)[1]
        source = ROOT/'.scratch/g10-menu-axis-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n'+declaration+'\n'+'function ReadBoundedStructureTileKind(TileX,TileY:Integer):Integer;\nfunction ReadBoundedTerrainBaseKind(TileX,TileY:Integer):Integer;\nfunction ReadBoundedTerrainSlopeKind(TileX,TileY:Integer):Integer;\nimplementation\nvar DragPreviewStartX,DragPreviewStartY:SmallInt;Gap6348:array[0..$CFB]of Byte;PointerInput: packed record\n    MouseX, MouseY, PreviousMouseX, PreviousMouseY: Integer;\n    ShiftBits, UnusedAfterShiftBits: Byte;\n    DragStartTerrainKind, DragStartSlopeKind: Byte;\n  end;\nAnchor:Word;\nfunction ReadBoundedStructureTileKind(TileX,TileY:Integer):Integer;begin ReadBoundedStructureTileKind:=0;end;\nfunction ReadBoundedTerrainBaseKind(TileX,TileY:Integer):Integer;begin ReadBoundedTerrainBaseKind:=0;end;\nfunction ReadBoundedTerrainSlopeKind(TileX,TileY:Integer):Integer;begin ReadBoundedTerrainSlopeKind:=0;end;\n'+body+'\n'+'procedure Run;var B:Boolean;begin B:=CanExtendConstructionDragLine(1,2);Anchor:=Ofs(DragPreviewStartX);end;\nend.\n')
        probes = byte_match.compile_probe(source,'g10-menu-axis-test','Run;','-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native,probes,0x2831,423,(0x6344,0x6346,0x704E),0x6344,16)
        for path in probes:
            matches = [(s,o) for s,o in self.body_matches(native,decompile.Image(path),16,0x2831,423) if s==0]
            self.assertEqual(len(matches),1)

    def test_published_keyboard_preserves_keys_dispatch_globals_and_repaint(self):
        from test_native_recovery import _linked_symbols
        built = decompile.Image(ROOT/'bin/main/HOLIDAY.EXE')
        symbols, _ = _linked_symbols()
        owner = symbols['UBERMENU.Tumenuform.InitializeMenu'][0]
        methods = dict(decompile.published_methods(built.segments[owner], 'Tumenuform'))
        entry = methods['FormKeyDown']
        actual = built.segments[owner].at(entry, 647)
        self.assertEqual(actual[-3:], bytes.fromhex('ca0e00'))
        instructions = list(decompile.engine().disasm(actual, 0))
        self.assertEqual((sum(i.size for i in instructions), len(instructions)), (647, 217))
        virtual = [i for i in instructions if i.mnemonic == 'lcall' and i.operands[0].type != 2]
        self.assertEqual([(i.address, i.disp) for i in virtual],
                         [(65,8),(321,20),(445,20),(498,8),(548,8),(593,8)])
        for ins in virtual:
            self.assertEqual(actual[ins.address-4:ins.address], bytes.fromhex('268b7d09'))
            self.assertEqual(bytes(ins.bytes), bytes((0xFF,0x5D,ins.disp)))
        calls = decompile.internal_call_address_targets(built)
        for position, target in ((39,'UBERMENU.Tumenuform.HideMenu'),(274,'GFX.MinInt32'),(398,'GFX.MinInt32'),(638,'UBERMENU.Tumenuform.HideMenu')):
            self.assertEqual(calls[owner,entry+position],symbols[target])
        near = [i for i in instructions if i.mnemonic == 'call']
        self.assertEqual(len(near),6)
        for ins in near:
            target = (entry + ins.operands[0].imm) & 0xFFFF
            self.assertEqual((owner,target),symbols['UBERMENU.DrawMenuModeHeader'])


    def test_menu_hide_binds_actual_form_provider(self):
        from rebrew.formats.ne_relocations import read_segment_fixups

        native = decompile.Image(ROOT/'original/holiday.exe')
        declaration = 'procedure Tumenuform.HideMenu;'
        body = routine(16, declaration)[1]
        source = ROOT/'.scratch/g10-menu-hide-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nuses Forms;\ntype Tumenuform=class(TForm) public procedure HideMenu; end;\nprocedure Run;'
                          '\nimplementation\n'+body+'\nprocedure Run;var Menu:Tumenuform;begin Menu.HideMenu;end;\nend.\n')
        probes = byte_match.compile_probe(source,'g10-menu-hide-test','Run;','-$S-')
        self.assertTrue(probes)
        checked = 0
        for path in probes:
            built = decompile.Image(path)
            wrappers = [(s,o) for s,o in self.body_matches(native,built,16,0xE92,17) if s==0]
            self.assertEqual(len(wrappers),1)
            segment,entry = wrappers[0]
            fixups = read_segment_fixups(built.data,built.native.segment_records[segment],built.segments[segment].data)
            target = fixups[entry+9]
            self.assertEqual((target.source,target.flags&3),(3,0))
            self.assertIn((target.target1-1,target.target2),self.body_matches(native,built,30,0x56CE,19))
            self.assertEqual(built.segments[target.target1-1].data[target.target2+3:target.target2+5],bytes.fromhex('6a00'))
            checked += 1
        self.assertGreaterEqual(checked,2)

    def test_published_mouse_handlers_preserve_native_dispatch_and_drag_state(self):
        from test_native_recovery import _linked_symbols
        built = decompile.Image(ROOT/'bin/main/HOLIDAY.EXE')
        symbols, _ = _linked_symbols()
        owner = symbols['UBERMENU.Tumenuform.InitializeMenu'][0]
        methods = dict(decompile.published_methods(built.segments[owner], 'Tumenuform'))
        calls = decompile.internal_call_address_targets(built)
        cases = (('BildMouseDown',537,173,16,[(241,28),(280,28),(316,28),(352,28),(388,28)],
                  200,'UIBASE.TBitmapSlider.HandleMouseDown'),
                 ('BildMouseMove',196,75,14,[],34,'UIBASE.TBitmapSlider.HandleMouseMove'),
                 ('BildMouseUp',275,92,16,[(69,32),(108,32),(144,32),(180,32),(216,32)],
                  28,'UIBASE.TBitmapSlider.HandleMouseUp'))
        for name,size,count,cleanup,slots,slider_site,slider in cases:
            with self.subTest(method=name):
                entry = methods[name]
                actual = built.segments[owner].at(entry,size)
                self.assertEqual(actual[-3:],bytes((0xCA,cleanup,0)))
                instructions = list(decompile.engine().disasm(actual,0))
                self.assertEqual((sum(i.size for i in instructions),len(instructions)),(size,count))
                virtual = [i for i in instructions if i.mnemonic=='lcall' and i.operands[0].type!=2]
                self.assertEqual([(i.address,i.disp) for i in virtual],slots)
                for ins in virtual:
                    self.assertEqual(actual[ins.address-4:ins.address],bytes.fromhex('268b7d09'))
                    self.assertEqual(bytes(ins.bytes),bytes((0xFF,0x5D,ins.disp)))
                self.assertEqual(calls[owner,entry+slider_site],symbols[slider])



    def test_menu_repaint_preserves_payloads_globals_string_result_and_near_contract(self):
        from rebrew.formats.ne_relocations import read_segment_fixups

        native = decompile.Image(ROOT/'original/holiday.exe')
        declaration = 'procedure DrawMenuModeHeader(SelectedMode: Integer);'
        body = routine(16, declaration)[1]
        painter = routine(6, 'DrawBitmapText')[0]
        bitmap_type = re.search(r"(?ms)^  TSharedBitmapSlots = packed record\n.*?^  end;",
                                (ROOT / "src/main/MAP.PAS").read_text())
        self.assertIsNotNone(bitmap_type)
        source = ROOT/'.scratch/g10-menu-repaint-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nuses Graphics,ExtCtrls,WinTypes,WinProcs,Classes,Controls,Forms;\n'+
                          MENU_CONTROL_STUBS+'\nconst TextAlignLeft=0;TextAlignCenter=1;TextAlignRight=2;\n'
                          '  FontTitle=1;FontPrompt=7;FontBody=9;FontHighlight=10;FontAlert=11;\nprocedure Run;\nfunction GetMappedCategoryName(A0:Byte):String;\n'+painter+
                          '\nprocedure DrawMenuRows(SelectedMode:Word);\nimplementation\n'
                          'type '+bitmap_type[0]+'\nvar SharedBitmapStorage:array[0..$FCF]of Byte;\n'
                          'SharedBitmapSlots:TSharedBitmapSlots absolute SharedBitmapStorage;\n'
                          'MenuWindowOffset:Word;Pad6FB6:array[0..3]of Byte;MenuTextTablePointer:array[0..3]of Byte;\n'
                          'Gap6FBE:array[0..$38F]of Byte;SharedTextPointerStorage:array[0..19]of Byte;Anchor,Marker:Word;\n'
                          'function GetMappedCategoryName(A0:Byte):String;begin Marker:=$465;GetMappedCategoryName:=\'\';end;\n'+painter+'begin end;\n'
                          'procedure DrawMenuRows(SelectedMode:Word);begin end;\n{$F-}\n'+body.replace('GFX.','')+
                          '\n{$F+}\nprocedure Run;begin DrawMenuModeHeader(0);Anchor:=Ofs(MenuWindowOffset);end;\nend.\n')
        add_shared_text_pointers(source)
        add_menu_form_view(source)
        probes = self.compile_widget_probe(source,'g10-menu-repaint-test','Run;','-$S-')
        self.assertTrue(probes)
        checked = 0
        for path in probes:
            built = decompile.Image(path)
            segment = built.segments[0]
            fixups = read_segment_fixups(built.data,built.native.segment_records[0],segment.data)
            for function in decompile.discover(segment):
                if function.size!=656:
                    continue
                entry = function.offset
                record = fixups[entry+430+1]
                self.assertEqual((record.source,record.flags&3),(3,0))
                self.assert_marker_target(built,(record.target1-1,record.target2),0x465,2)
                self.assertEqual(segment.data[entry-2:entry],b'\x01_')
                reference = self.menu_repaint_expected(native.segments[16].data[0xBFB:0xE8B],entry)
                adapted = copy(native)
                adapted.segments = list(native.segments)
                adapted.segments[16] = copy(native.segments[16])
                adapted.segments[16].data = (native.segments[16].data[:0xBFB]+reference+
                                            native.segments[16].data[0xE8B:])
                self.assert_anchor_fields(adapted,[path],0xBFB,656,
                                          (0x6006,0x600A,0x6FB4,0x6FBA,0x7352),0x6FB4,16)
                checked += 1
        self.assertGreaterEqual(checked,2)

    def menu_repaint_expected(self, raw, entry):
        self.assertEqual(len(raw),656)
        result = bytearray(raw)
        literals = 0
        for ins in decompile.engine().disasm(raw,0):
            if ins.mnemonic=='mov' and ins.op_str.startswith('di,') and ins.operands[-1].imm==0xBF9:
                position = ins.address+ins.imm_offset
                result[position:position+ins.imm_size] = (entry-2).to_bytes(ins.imm_size,'little')
                literals += 1
        self.assertEqual(literals,2)
        return bytes(result)









    def test_tile_visibility_preserves_orientations_result_and_actual_providers(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'function IsMapTileVisible(TileX,TileY:Integer):Boolean;'
        body = routine(10, declaration)[1]
        math = [routine(6, name) for name in ('MaxInt32', 'MinInt32')]
        height = routine(6, 'GetMaxCellHeight')
        gate = routine(10, 'IsProjectedMapRangeVisible')
        source = ROOT / '.scratch/g10-tile-visibility-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration + '\n' +
                          height[0] + '\n' + '\n'.join(row[0] for row in math) +
                          '\nimplementation\ntype TTileByteGrid=array[0..0,0..250]of Byte;PTileByteGrid=^TTileByteGrid;\n'
                          'var MapFacingStorage:array[0..1]of Byte;MapFacing:ShortInt absolute MapFacingStorage;Gap007E:array[0..$5481]of Byte;\n'
                          'TerrainHeightMap:PTileByteGrid;Gap5504:array[0..43]of Byte;\n'
                          'ViewportOriginX,ViewportOriginY:Word;ViewportOriginXSigned:SmallInt absolute ViewportOriginX;\n'
                          'ViewportOriginYSigned:SmallInt absolute ViewportOriginY;ViewportParityBias:SmallInt;Anchor:Word;\n' +
                          '\n'.join(row[1] for row in math) + '\n' + height[1] +
                          '\n{$F-}\nprocedure RenderMapColumns(A0,A1,A2:Word);begin end;\n' + gate[1] +
                          '\n{$F+}\n' + body.replace('DataVal.','') +
                          '\nprocedure Run;var B:Boolean;begin B:=IsMapTileVisible(0,0);Anchor:=Ofs(ViewportOriginX);end;\nend.\n')
        probes = byte_match.compile_probe(source,'g10-tile-visibility-test','Run;','-$S-')
        self.assertTrue(probes)
        checked = 0
        for probe in probes:
            built = decompile.Image(probe)
            gates = self.body_matches(native,built,10,0x21B7,66)
            heights = self.body_matches(native,built,6,0x1FDB,178)
            self.assertEqual(len(gates),1)
            self.assertEqual(len(heights),1)
            self.assertEqual(gates[0][0],heights[0][0])
            segment = built.segments[gates[0][0]]
            for function in decompile.discover(segment):
                if function.size != 498:
                    continue
                entry = function.offset
                reference = bytearray(native.segments[10].data[0x245B:0x264D])
                calls = 0
                for ins in decompile.engine().disasm(bytes(reference),0):
                    if ins.mnemonic == 'call':
                        self.assertEqual((0x245B+ins.operands[0].imm)&0xFFFF,0x21B7)
                        delta = gates[0][1]-entry-ins.address-ins.size
                        reference[ins.address+ins.imm_offset:ins.address+ins.imm_offset+ins.imm_size] = delta.to_bytes(2,'little',signed=True)
                        calls += 1
                self.assertEqual(calls,1)
                records = {r[3]:r for r in decompile.relocation_records(built) if r[0] == segment.index}
                far_calls = [i for i in decompile.engine().disasm(bytes(reference),0) if i.mnemonic == 'lcall']
                self.assertEqual(len(far_calls),8)
                targets = [records[entry+i.address+1][4:6] for i in far_calls]
                self.assertTrue(all(target == (heights[0][0]+1,heights[0][1]) for target in targets))
                run = min((f for f in decompile.discover(segment) if f.offset > entry),key=lambda f:f.offset)
                writes = [i for i in decompile.procedure_body(segment,run)
                          if i.mnemonic == 'mov' and i.op_str.startswith('ax, 0x')]
                self.assertEqual(len(writes),1)
                anchor = writes[0].operands[-1].imm
                original = native.segments[6].data[0x1FDB:0x208D]
                actual = segment.data[heights[0][1]:heights[0][1]+178]
                fields = 0
                for left,right in zip(decompile.engine().disasm(original,0),decompile.engine().disasm(actual,0)):
                    if left.disp == 0x5500:
                        self.assertEqual(left.disp-0x5530,right.disp-anchor)
                        fields += 1
                self.assertEqual(fields,4)
                adapted = copy(native)
                adapted.segments = list(native.segments)
                adapted.segments[10] = copy(native.segments[10])
                adapted.segments[10].data = (native.segments[10].data[:0x245B] + reference +
                                            native.segments[10].data[0x264D:])
                self.assert_anchor_fields(adapted,[probe],0x245B,498,
                                          (0x7C,0x5530,0x5532,0x5534),0x5530,10)
                checked += 1
        self.assertGreaterEqual(checked,1)

    def test_rectangle_redraw_preserves_orientations_slots_and_provider_bindings(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure RedrawMapRect(TileX, TileY, TileWidth, TileHeight: Integer);'
        body = routine(10, declaration)[1]
        math = [routine(6, name) for name in ('MaxInt32', 'MinInt32')]
        height = routine(6, 'GetMaxCellHeight')
        gate = routine(10, 'IsProjectedMapRangeVisible')
        span = routine(10, 'RedrawMapColumnRange')
        source = ROOT / '.scratch/g10-rectangle-redraw-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration + '\n' +
                          height[0] + '\n' + span[0] + '\n' + '\n'.join(row[0] for row in math) +
                          '\nimplementation\ntype TTileByteGrid=array[0..0,0..250]of Byte;PTileByteGrid=^TTileByteGrid;\n'
                          'var MapFacingStorage:array[0..1]of Byte;MapFacing:ShortInt absolute MapFacingStorage;Gap007E:array[0..$5481]of Byte;\n'
                          'TerrainHeightMap:PTileByteGrid;Gap5504:array[0..43]of Byte;\n'
                          'ViewportOriginX,ViewportOriginY:Word;ViewportOriginXSigned:SmallInt absolute ViewportOriginX;\n'
                          'ViewportOriginYSigned:SmallInt absolute ViewportOriginY;ViewportParityBias:SmallInt;Anchor:Word;\n' +
                          '\n'.join(row[1] for row in math) + '\n' + height[1] +
                          '\n{$F-}\nprocedure RenderMapColumns(A0,A1,A2:Word);begin end;\n' + gate[1] +
                          '\n{$F+}\n' + span[1] + '\n' + body.replace('DataVal.','') +
                          '\nprocedure Run;begin RedrawMapRect(0,0,1,1);Anchor:=Ofs(ViewportOriginX);end;\nend.\n')
        probes = byte_match.compile_probe(source,'g10-rectangle-redraw-test','Run;','-$S-')
        self.assertTrue(probes)
        checked = 0
        for probe in probes:
            built = decompile.Image(probe)
            gates = self.body_matches(native,built,10,0x21B7,66)
            heights = self.body_matches(native,built,6,0x1FDB,178)
            self.assertEqual(len(gates),1)
            self.assertEqual(len(heights),1)
            self.assertEqual(gates[0][0],heights[0][0])
            segment = built.segments[gates[0][0]]
            for function in decompile.discover(segment):
                if function.size != 610:
                    continue
                entry = function.offset
                reference = bytearray(native.segments[10].data[0x21F9:0x245B])
                calls = 0
                for ins in decompile.engine().disasm(bytes(reference),0):
                    if ins.mnemonic == 'call':
                        self.assertEqual((0x21F9+ins.operands[0].imm)&0xFFFF,0x21B7)
                        delta = gates[0][1]-entry-ins.address-ins.size
                        reference[ins.address+ins.imm_offset:ins.address+ins.imm_offset+ins.imm_size] = delta.to_bytes(2,'little',signed=True)
                        calls += 1
                self.assertEqual(calls,1)
                records = {r[3]:r for r in decompile.relocation_records(built) if r[0] == segment.index}
                far_calls = [i for i in decompile.engine().disasm(bytes(reference),0) if i.mnemonic == 'lcall']
                self.assertEqual(len(far_calls),9)
                targets = [records[entry+i.address+1][4:6] for i in far_calls]
                self.assertTrue(all(target == (heights[0][0]+1,heights[0][1]) for target in targets[:8]))
                span_segment,span_entry = targets[-1]
                actual_span = next(f for f in decompile.discover(built.segments[span_segment-1])
                                   if f.offset == span_entry)
                self.assertEqual(actual_span.size,56)
                self.assertEqual(built.segments[span_segment-1].data[span_entry+53:span_entry+56],bytes.fromhex('ca0400'))
                run = min((f for f in decompile.discover(segment) if f.offset > entry),key=lambda f:f.offset)
                writes = [i for i in decompile.procedure_body(segment,run)
                          if i.mnemonic == 'mov' and i.op_str.startswith('ax, 0x')]
                self.assertEqual(len(writes),1)
                anchor = writes[0].operands[-1].imm
                original = native.segments[6].data[0x1FDB:0x208D]
                actual = segment.data[heights[0][1]:heights[0][1]+178]
                fields = 0
                for left,right in zip(decompile.engine().disasm(original,0),decompile.engine().disasm(actual,0)):
                    if left.disp == 0x5500:
                        self.assertEqual(left.disp-0x5530,right.disp-anchor)
                        fields += 1
                self.assertEqual(fields,4)
                adapted = copy(native)
                adapted.segments = list(native.segments)
                adapted.segments[10] = copy(native.segments[10])
                adapted.segments[10].data = (native.segments[10].data[:0x21F9] + reference +
                                            native.segments[10].data[0x245B:])
                self.assert_anchor_fields(adapted,[probe],0x21F9,610,
                                          (0x7C,0x5530,0x5532,0x5534),0x5530,10)
                checked += 1
        self.assertGreaterEqual(checked,1)

    def test_redraw_span_preserves_clamps_and_native_near_contract(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure RedrawMapColumnRange(FirstColumn, LastColumn: Integer);'
        body = routine(10, declaration)[1]
        helpers = [routine(6, name) for name in ('MaxInt32', 'MinInt32')]
        self.assertEqual(len(helpers),2)
        source = ROOT / '.scratch/g10-redraw-span-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration + '\n' +
                          '\n'.join(row[0] for row in helpers) + '\nimplementation\n' +
                          '\n'.join(row[1] for row in helpers) +
                          '\n{$F-}\nprocedure RenderMapColumns(A0,A1,A2:Word);begin end;\n{$F+}\n' +
                          body + '\nprocedure Run;begin RedrawMapColumnRange(0,19);end;\nend.\n')
        probes = byte_match.compile_probe(source,'g10-redraw-span-test','Run;','-$S-')
        self.assertTrue(probes)
        interface = (ROOT/'src/main/DARSTELL.PAS').read_text().split('\nimplementation',1)[0]
        self.assertNotIn('procedure RenderMapColumns',interface)
        self.assertEqual(native.segments[10].data[0x21B4:0x21B7],bytes.fromhex('c20600'))
        checked = 0
        for probe in probes:
            built = decompile.Image(probe)
            for segment in built.segments:
                targets = [f for f in decompile.discover(segment)
                           if segment.data[f.offset:f.offset+7] == bytes.fromhex('5589e5c9c20600')]
                if not targets:
                    continue
                self.assertEqual(len(targets),1)
                for function in decompile.discover(segment):
                    if function.size != 56:
                        continue
                    entry = function.offset
                    reference = bytearray(native.segments[10].data[0x26C8:0x2700])
                    calls = 0
                    for ins in decompile.engine().disasm(bytes(reference),0):
                        if ins.mnemonic == 'call':
                            self.assertEqual((0x26C8+ins.operands[0].imm)&0xFFFF,0xE68)
                            delta = targets[0].offset-entry-ins.address-ins.size
                            reference[ins.address+ins.imm_offset:ins.address+ins.imm_offset+ins.imm_size] = delta.to_bytes(2,'little',signed=True)
                            calls += 1
                    self.assertEqual(calls,1)
                    adapted = copy(native)
                    adapted.segments = list(native.segments)
                    adapted.segments[10] = copy(native.segments[10])
                    adapted.segments[10].data = (native.segments[10].data[:0x26C8] + reference +
                                                native.segments[10].data[0x2700:])
                    self.assertIn((segment.index,entry),self.body_matches(adapted,built,10,0x26C8,56))
                    checked += 1
        self.assertGreaterEqual(checked,1)

    def test_completion_predicate_preserves_tables_thresholds_and_near_providers(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'function HasPlayerWonScenario: Boolean;'
        body = routine(1, declaration)[1]
        offsets = {0xA2:146,0x134:158,0x1D2:181}
        helper_names = {load_metadata(ROOT)['MAIN', 0x10000 + offset]['symbol'] for offset in offsets}
        helpers = [flat_data_references(body) for decl, body in pascal_source.segment_routines(1)
                   if routine_name(decl) in helper_names]
        self.assertEqual(len(helpers), 3)
        source = ROOT / '.scratch/g10-completion-test.pas'
        scenario_consts = '\n'.join(
            line for line in (ROOT / 'src/main/DATEN.PAS').read_text().splitlines()
            if re.match(r'^  Scenario[A-Z]\w* = \d+;', line))
        source.write_text('unit BMATCHU;\ninterface\nuses Forms;\nconst ActiveScenarioIndexFlag=0;\n' + scenario_consts + '\nprocedure Run;\ntype PCalendarState=^TCalendarState;\n TCalendarState=object Pad:array[0..5]of Byte;W6:Word;function GetYear:Word;end;\n TGeldmenuform=class(TForm) public function SumRecentFinanceHistory(A0:Byte):LongInt;end;\nfunction ComputeActorNetWorth(A0:Byte):LongInt;\nimplementation\n type TTileByteGrid=array[0..0,0..250]of Byte;PTileByteGrid=^TTileByteGrid;\nvar ScenarioStateFlags:packed record ActiveScenarioIndex:ShortInt;CheatUsed:Byte;end;\n Gap0070:array[0..$4C0D]of Byte;\n RegionAccountingCursor:Pointer;\n LodgingReferenceCursor:Pointer;\n FacilityReferenceCursor:Pointer;\n LodgingAccountingCursor:Pointer;\n FacilityAccountingCursor:Pointer;\n PlacementValueCursor:Pointer;AccountingTotal:LongInt;\n Gap4C9A:array[0..$879]of Byte;TileOwnerIdMap:PTileByteGrid;\n Gap5518:array[0..$10BD]of Byte;GameCalendar:Pointer;\n Gap65DA:array[0..$929]of Byte;FinanceMenuFormPtr:Pointer;\n PlacementHeadOffset,PlacementHeadSelector,RegionHeadOffset,RegionHeadSelector:Word;\n LodgingHeadOffset,LodgingHeadSelector:Word;\n FacilityHeadOffset,FacilityHeadSelector:Word;\n Gap6F18:array[0..11]of Byte;ActorStatusPtr:Pointer;Anchor:Word;\nfunction ComputeActorNetWorth(A0:Byte):LongInt;begin ComputeActorNetWorth:=0;end;\nfunction TCalendarState.GetYear:Word;begin GetYear:=W6;end;\nfunction TGeldmenuform.SumRecentFinanceHistory(A0:Byte):LongInt;begin SumRecentFinanceHistory:=0;end;\n' + '{$F-}\n' + '\n'.join(helpers) + '\n' +
                          body.replace('GELDMENU.','').replace('DataVal.','').replace('DATEN.','') + '\n{$F+}\nprocedure Run;var B:Boolean;\n'
                          'begin B:=HasPlayerWonScenario;Anchor:=Ofs(ActorStatusPtr);end;\nend.\n')
        actor_status = re.search(r'  TActorStatusTable = packed record\n.*?\n  end;',
                                 (ROOT / 'src/main/MAP.PAS').read_text(), re.S).group()
        accounting_types = re.search(r'  TRegionTilePoint = packed record\n.*?  PPlacementNode =',
                                     (ROOT / 'src/main/UIBASE.PAS').read_text(), re.S).group()
        accounting_types = accounting_types.rsplit('  PPlacementNode =', 1)[0]
        region_stats = re.search(r'  TRegionStatisticsRow =.*?  PRegionStatistics =',
                                 (ROOT / 'src/main/UIBASE.PAS').read_text(), re.S).group()
        region_stats = region_stats.rsplit('  PRegionStatistics =', 1)[0]
        region_state = source_types('UIBASE', 'PRegionState', 'TRegionState')
        region_state = '  PRegionChildReference = Pointer;\n' + region_state
        probe_source = source.read_text().replace('MAP.TActorStatusTable', 'TActorStatusTable').replace(
            'ActorStatusPtr:Pointer;', 'ActorStatusPtr:PActorStatusTable;').replace(
            'SCHLUSS.', '')
        source.write_text(probe_source.replace('implementation\n type ',
                          'implementation\n type\n' + actor_status + '\n' +
                          '  PActorStatusTable = ^TActorStatusTable;\n' + accounting_types +
                          region_stats + region_state + '\n ', 1))
        add_accounting_aliases(source)
        probes = byte_match.compile_probe(source, 'g10-completion-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        helper_fields = {0xA2:(0x4C8E,0x4C90,0x4C96,0x4C98,0x5514,0x6F14,0x6F16),
                         0x134:(0x4C8A,0x4C8C,0x4C96,0x4C98,0x5514,0x6F10,0x6F12),
                         0x1D2:(0x4C7E,0x4C80,0x6F0C,0x6F0E)}
        # The catalog tail is the next procedure's table, not executable0297.
        tail = native.segments[1].data[0x41B:0x42B]
        self.assertEqual(len(tail),16)
        self.assertTrue(all(0x42B <= int.from_bytes(tail[i:i+2],'little') < 0x512
                            for i in range(0,16,2)))
        checked = 0
        for probe in probes:
            built = decompile.Image(probe)
            targets = {}
            for offset, size in offsets.items():
                matches = self.body_matches(native, built, 1, offset, size)
                self.assertEqual(len(matches),1)
                targets[offset] = matches[0]
            segments = {value[0] for value in targets.values()}
            self.assertEqual(len(segments),1)
            segment = built.segments[segments.pop()]
            for function in decompile.discover(segment):
                if function.size != 388:
                    continue
                entry = function.offset
                run = min((f for f in decompile.discover(segment) if f.offset > entry),
                          key=lambda f:f.offset)
                writes = [i for i in decompile.procedure_body(segment,run)
                          if i.mnemonic == 'mov' and i.op_str.startswith('ax, 0x')]
                self.assertEqual(len(writes),1)
                anchor = writes[0].operands[-1].imm
                for offset, size in offsets.items():
                    original = native.segments[1].data[offset:offset+size]
                    actual_entry = targets[offset][1]
                    actual = segment.data[actual_entry:actual_entry+size]
                    seen = set()
                    for left,right in zip(decompile.engine().disasm(original,0),
                                          decompile.engine().disasm(actual,0)):
                        if left.disp in helper_fields[offset]:
                            self.assertEqual(left.disp-0x6F24,right.disp-anchor)
                            seen.add(left.disp)
                    self.assertEqual(seen,set(helper_fields[offset]))
                reference = bytearray(native.segments[1].data[0x297:0x41B])
                calls = 0
                for ins in decompile.engine().disasm(bytes(reference),0):
                    if ins.mnemonic == 'call':
                        target = (0x297+ins.operands[0].imm)&0xFFFF
                        self.assertIn(target, offsets)
                        delta = targets[target][1] - entry - ins.address - ins.size
                        reference[ins.address+ins.imm_offset:ins.address+ins.imm_offset+ins.imm_size] = delta.to_bytes(2,'little',signed=True)
                        calls += 1
                    if ins.mnemonic == 'jmp' and 'cs:' in ins.op_str:
                        self.assertEqual(ins.disp,0x287)
                        reference[ins.address+ins.disp_offset:ins.address+ins.disp_offset+ins.disp_size] = (entry-16).to_bytes(2,'little')
                self.assertEqual(calls,3)
                table = native.segments[1].data[0x287:0x297]
                expected = b''.join((int.from_bytes(table[i:i+2],'little')-0x297+entry).to_bytes(2,'little')
                                    for i in range(0,16,2))
                self.assertEqual(segment.data[entry-16:entry], expected)
                adapted = copy(native)
                adapted.segments = list(native.segments)
                adapted.segments[1] = copy(native.segments[1])
                adapted.segments[1].data = (native.segments[1].data[:0x297] + reference +
                                            native.segments[1].data[0x41B:])
                self.assert_anchor_fields(adapted,[probe],0x297,388,
                                          (0x6E,0x65D6,0x6F04,0x6F24),0x6F24)
                checked += 1
        self.assertGreaterEqual(checked,1)

    def test_cancellation_predicate_preserves_dispatch_table_and_callees(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        body = routine(1, 'function HasPlayerLostScenario: Boolean;')[1]
        helper = routine(1, 'function IsActorNewlyBankrupt(ActorIndex: Byte): Boolean;')[1]
        getter = routine(14, 'TGeldmenuform.GetFinanceAccountValue')[1]
        source = ROOT / '.scratch/g10-cancellation-test.pas'
        scenario_consts = '\n'.join(
            line for line in (ROOT / 'src/main/DATEN.PAS').read_text().splitlines()
            if re.match(r'^  Scenario[A-Z]\w* = \d+;', line))
        source.write_text('unit BMATCHU;\ninterface\nuses Forms;\nconst ActiveScenarioIndexFlag=0;\n' + scenario_consts + '\nprocedure Run;\ntype\n TGeldmenuform=class(TForm)\n  private Prefix:array[0..20]of Byte;FinanceAccountValues:array[$52..$6E]of LongInt;\n  public function GetFinanceAccountValue(AccountIndex:ShortInt):LongInt;\n end;\n PCalendarState=^TCalendarState;\n TCalendarState=object Pad:array[0..5]of Byte;W6:Word;function GetYear:Word;end;\nfunction ComputeActorNetWorth(A0:Byte):LongInt;\nimplementation\nvar ScenarioStateFlags:packed record ActiveScenarioIndex:ShortInt;CheatUsed:Byte;end;\n Gap0070:array[0..$6451]of Byte;\n FinanceParametersStorage:array[0..23]of Byte;Gap64DA:array[0..$FB]of Byte;GameCalendar:Pointer;\n Gap65DA:array[0..$929]of Byte;FinanceMenuFormPtr:Pointer;\n Gap6F08:array[0..$1B]of Byte;ActorStatusPtr:Pointer;Anchor:Word;\nfunction ComputeActorNetWorth(A0:Byte):LongInt;begin ComputeActorNetWorth:=0;end;\nfunction TCalendarState.GetYear:Word;begin GetYear:=W6;end;\n' + getter + '\n{$F-}\n' + helper.replace('GELDMENU.','') + '\n' +
                          body.replace('DataVal.','').replace('DATEN.','') + '\n{$F+}\nprocedure Run;var B:Boolean;\n'
                          'begin B:=HasPlayerLostScenario;Anchor:=Ofs(ActorStatusPtr);end;\nend.\n')
        add_actor_finance_views(source)
        add_finance_constants(source)
        add_accounting_aliases(source)
        probes = byte_match.compile_probe(source, 'g10-cancellation-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        checked = 0
        for probe in probes:
            built = decompile.Image(probe)
            helpers = self.body_matches(native, built, 1, 2, 160)
            self.assertEqual(len(helpers), 1)
            helper_segment, helper_entry = helpers[0]
            for function in decompile.discover(built.segments[helper_segment]):
                if function.size != 231:
                    continue
                entry = function.offset
                segment = built.segments[helper_segment]
                reference = bytearray(native.segments[1].data[0x42B:0x512])
                calls = 0
                for ins in decompile.engine().disasm(bytes(reference), 0):
                    if ins.mnemonic == 'call':
                        self.assertEqual((0x42B+ins.operands[0].imm)&0xFFFF, 2)
                        delta = helper_entry - entry - ins.address - ins.size
                        reference[ins.address+ins.imm_offset:ins.address+ins.imm_offset+ins.imm_size] = delta.to_bytes(2,'little',signed=True)
                        calls += 1
                    if ins.mnemonic == 'jmp' and 'cs:' in ins.op_str:
                        self.assertEqual(ins.disp, 0x41B)
                        reference[ins.address+ins.disp_offset:ins.address+ins.disp_offset+ins.disp_size] = (entry-16).to_bytes(2,'little')
                self.assertEqual(calls, 2)
                records = {r[3]:r for r in decompile.relocation_records(built) if r[0] == helper_segment}
                far_calls = [i for i in decompile.engine().disasm(bytes(reference),0)
                             if i.mnemonic == 'lcall']
                self.assertEqual(len(far_calls), 6)
                for ins in far_calls:
                    target = records[entry+ins.address+1]
                    self.assertEqual(built.segments[target[4]-1].data[target[5]:target[5]+21],
                                     native.segments[6].data[0x3AC:0x3C1])
                table = native.segments[1].data[0x41B:0x42B]
                expected = b''.join((int.from_bytes(table[i:i+2],'little')-0x42B+entry).to_bytes(2,'little')
                                    for i in range(0,16,2))
                self.assertEqual(segment.data[entry-16:entry], expected)
                adapted = copy(native)
                adapted.segments = list(native.segments)
                adapted.segments[1] = copy(native.segments[1])
                adapted.segments[1].data = (native.segments[1].data[:0x42B] + reference +
                                            native.segments[1].data[0x512:])
                self.assert_anchor_fields(adapted, [probe], 0x42B, 231,
                                          (0x6E,0x65D6,0x6F24), 0x6F24)
                checked += 1
        self.assertGreaterEqual(checked, 1)

    def test_accounting_stream_write_preserves_payload_and_all_addresses(self):
        self.accounting_stream_probe(0x54C0)

    def test_accounting_stream_read_preserves_payload_and_all_addresses(self):
        self.accounting_stream_probe(0x539F)

    def accounting_stream_probe(self, offset):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        symbol = load_metadata(ROOT)['MAIN', 0x10000 + offset]['symbol']
        declaration = f'procedure {symbol}(var StateFile: file);'
        body = routine(1, declaration)[1]
        source = ROOT / f'.scratch/g10-stream-{offset:04x}-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nimplementation\nvar AccountingScoreState:packed record ScoreInput:ShortInt;UnusedTailByte:Byte;end;\n'
                          'Gap004E:array[0..$4A33]of Byte;\n'
                          'ModuleHandleWord:Word;AccountingTick:LongInt;AccountingDayMark:Word;\n'
                          'AccountingBaseLower,AccountingBaseUpper,AccountingBaseTargetRange:LongInt;\n'
                          'AccountingCategoryLowerTargets,AccountingCategoryUpperTargets:array[0..10]of LongInt;\n'
                          'AccountingOwnerLedgerRows:array[0..11,1..8]of LongInt;\n'
                          'AccountingWeightNumerators,AccountingWeightDenominators,\n'
                          'AccountingPercentLower,AccountingPercentUpper:PAccountingBoundValues;Anchor:Word;\n' + body.replace('DataVal.','') +
                          f'\nprocedure Run;var F:File;begin {symbol}(F);Anchor:=Ofs(ModuleHandleWord);end;\nend.\n')
        add_accounting_probe_types(source)
        probes = byte_match.compile_probe(source, f'g10-stream-{offset:04x}-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, offset, 289,
                                  (0x4C6E,0x4C72,0x4C76,0x4C7A), 0x4A82, 1,
                                  (8,29,50,71,92,113,134,155,176))

    def test_render_text_loader_preserves_full_body_literals_and_table_extents(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        body = routine(10, 'procedure LoadRenderTablesFromFile;')[1]
        source = ROOT / '.scratch/g10-render-text-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\nprocedure LoadRenderTablesFromFile;\n'
                          'implementation\n' + RENDER_TABLE_TYPES + 'type\n' +
                          source_types('MAP', 'PViewportSteps', 'PViewportColumnOffsets', 'PViewportRowOffsets') +
                          'var GameDataDirectory:string[144];\n'
                          'Gap4E74:array[0..$1809]of Byte;\n'
                          'SlopeRotationTablePtr:PSlopeRotationRows;\n'
                          'RotatedRiverTilesPtr:PRiverRotations;RotatedRoadTilesPtr:PRoadRotations;\n'
                          '  RowStepXTablePtr,RowStepYTablePtr:PViewportSteps;\n'
                          '  ColumnTileXOffsetsPtr:PViewportColumnOffsets;RowTileXOffsetsPtr:PViewportRowOffsets;\n'
                          '  ColumnTileYOffsetsPtr:PViewportColumnOffsets;RowTileYOffsetsPtr:PViewportRowOffsets;\n'
                          'Gap66A2:array[0..31]of Byte;RenderRatingMarkRectsPtr:PRatingMarkRectangleWords;\n'
                          'RenderOwnerMarkRectsPtr:POwnerMarkRectangleWords;Anchor:Word;\n' + body.replace('MAP.', '') +
                          '\nprocedure Run;begin LoadRenderTablesFromFile;Anchor:=Ofs(SlopeRotationTablePtr);end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-render-text-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        literal = b'\x0cdarstell.dat'
        self.assertEqual(native.segments[10].data[0x270E:0x271B], literal)
        checked = 0
        for probe in probes:
            built = decompile.Image(probe)
            for segment in built.segments:
                for function in decompile.discover(segment):
                    if function.size != 1585:
                        continue
                    entry = function.offset
                    if segment.data[entry:entry+4] != bytes.fromhex('c80c0200'):
                        continue
                    self.assertEqual(segment.data[entry-13:entry], literal)
                    reference = bytearray(native.segments[10].data[0x271B:0x2D4C])
                    self.assertEqual(reference[26], 0xBF)
                    self.assertEqual(reference[29], 0x0E)
                    reference[27:29] = (entry-13).to_bytes(2, 'little')
                    adapted = copy(native)
                    adapted.segments = list(native.segments)
                    adapted.segments[10] = copy(native.segments[10])
                    adapted.segments[10].data = (native.segments[10].data[:0x271B] + reference +
                                                native.segments[10].data[0x2D4C:])
                    self.assert_anchor_fields(adapted, [probe], 0x271B, 1585,
                                              (0x667E,0x6682,0x6686,0x668A,0x668E,0x6692,
                                               0x6696,0x669A,0x669E,0x66C2,0x66C6), 0x667E, 10, (16,))
                    checked += 1
        self.assertGreaterEqual(checked, 1)

    def test_terrain_reader_preserves_signed_bounds_and_byte_return(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'function GetViewCornerHeight(X, Y: Integer): Byte;'
        body = routine(10, declaration)[1]
        source = ROOT / '.scratch/g10-terrain-reader-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nimplementation\ntype TTileByteGrid=array[0..0,0..250]of Byte;PTileByteGrid=^TTileByteGrid;\n'
                          'var MapFacingStorage:array[0..1]of Byte;MapFacing:ShortInt absolute MapFacingStorage;Gap007e:array[0..$5481]of Byte;\n'
                          'TerrainHeightMap:PTileByteGrid;Anchor:Word;\n' + body.replace('DataVal.','') +
                          '\nprocedure Run;var B:Byte;begin B:=GetViewCornerHeight(1,2);Anchor:=Ofs(MapFacingStorage);end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-terrain-reader-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x75E, 179, (0x7C,0x5500), 0x7C, 10)

    def test_render_tables_release_preserves_complete_body(self):
        self.render_memory_probe(0x2DF8, 178, False)

    def test_render_tables_allocation_preserves_complete_body(self):
        self.render_memory_probe(0x2D4C, 172, True)

    def render_memory_probe(self, offset, size, allocate):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        name = load_metadata(ROOT)['MAIN', 0xA0000 + offset]['symbol']
        declaration = f'procedure {name};'
        body = routine(10, declaration)[1]
        source = ROOT / f'.scratch/g10-render-memory-{offset:04x}-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nprocedure LoadRenderTablesFromFile;\nimplementation\n' + RENDER_TABLE_TYPES + 'var '
                          'SlopeRotationTablePtr,RotatedRiverTilesPtr,RotatedRoadTilesPtr,\n'
                          '  RowStepXTablePtr,RowStepYTablePtr,ColumnTileXOffsetsPtr,\n'
                          '  RowTileXOffsetsPtr,ColumnTileYOffsetsPtr,RowTileYOffsetsPtr:Pointer;\n'
                          'Gap66A2:array[0..31]of Byte;RenderRatingMarkRectsPtr,RenderOwnerMarkRectsPtr:Pointer;Anchor:Word;\n'
                          'procedure LoadRenderTablesFromFile;begin end;\n' + body.replace('MAP.', '') +
                          f'\nprocedure Run;begin {name};Anchor:=Ofs(SlopeRotationTablePtr);end;\nend.\n')
        probes = byte_match.compile_probe(source, f'g10-render-memory-{offset:04x}-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        roots = (0x667E,0x6682,0x6686,0x668A,0x668E,0x6692,0x6696,0x669A,0x669E,0x66C2,0x66C6)
        fields = tuple(address+d for address in roots for d in (0,2))
        self.assert_anchor_fields(native, probes, offset, size, fields, 0x667E, 10)

    def test_menu_adjustment_preserves_native_slots_and_return_contract(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure IncreaseSelectedMenuValue(UnusedReceiverWord0, UnusedReceiverWord1: Word);'
        body = routine(16, 'procedure TMenuIncreaseButton.Activate;')[1]
        body = body.replace(body.splitlines()[0], declaration, 1)
        source = ROOT / '.scratch/g10-menu-adjustment-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nprocedure DrawMenuRows(SelectedMode:Word);\nfunction StepPriceUp(N:LongInt;K:Byte):LongInt;\n'
                          'function StepFeeUp(N:LongInt):LongInt;\nimplementation\n'
                          'var MenuMode:Word;Gap6FBA:array[0..3]of Byte;'
                          'MenuSelectedIndex,MenuEntriesOffset,Gap6FC2,MenuLastEntryIndex,Anchor:Word;\n'
                          'procedure DrawMenuRows(SelectedMode:Word);begin end;\n'
                          'function StepPriceUp(N:LongInt;K:Byte):LongInt;begin StepPriceUp:=N;end;\n'
                          'function StepFeeUp(N:LongInt):LongInt;begin StepFeeUp:=N;end;\n' + body.replace('DATEN.','') +
                          '\nprocedure Run;begin IncreaseSelectedMenuValue(0,0);Anchor:=Ofs(MenuMode);end;\nend.\n')
        add_types(source, MENU_ENTRY_TYPES)
        add_menu_aliases(source)
        probes = byte_match.compile_probe(source, 'g10-menu-adjustment-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x235, 135,
                                  (0x6FB8,0x6FBE,0x6FC0,0x6FC4), 0x6FB8, 16)

    def test_menu_gate_preserves_complete_body(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        body = routine(16, 'procedure RefreshMenu;')[1]
        source = ROOT / '.scratch/g10-menu-gate-test.pas'
        source.parent.mkdir(exist_ok=True)
        source.write_text('unit BMATCHU;\ninterface\n' + MENU_FORM_USES + MENU_CONTROL_STUBS + 'procedure Run;\n'
                          'implementation\nvar MenuWindowOffset: Pointer; MenuMode: Word;\n'
                          'procedure DrawMenuRows(A0: Word); far;\nbegin end;\n' +
                          body.replace('procedure RefreshMenu;', 'procedure Run;') +
                          '\nend.\n')
        add_menu_form_view(source)
        probes = self.compile_widget_probe(source, 'g10-menu-gate-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assertTrue(any(self.body_matches(native, decompile.Image(p), 16, 0x123, 41)
                            for p in probes))

    def test_accounting_calculation_preserves_complete_body(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        body = routine(1, 'function InterpolateBaseTargetValue(Percent: Byte): LongInt;')[1]
        source = ROOT / '.scratch/g10-accounting-test.pas'
        source.parent.mkdir(exist_ok=True)
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\nimplementation\n'
                          'var ModuleHandleWord:Word;AccountingTick:LongInt;AccountingDayMark:Word;\n'
                          'AccountingBaseLower,AccountingBaseUpper,AccountingBaseTargetRange:LongInt;\n'
                          'AccountingCategoryLowerTargets,AccountingCategoryUpperTargets:array[0..10]of LongInt;\n'
                          'AccountingSaveBlockHead, Anchor: Word;\n{$F-}\n' + body +
                          '\n{$F+}\nprocedure Run;\nvar N: LongInt;\n'
                          'begin N := InterpolateBaseTargetValue(1); Anchor := Ofs(AccountingSaveBlockHead); end;\nend.\n')
        add_accounting_probe_types(source)
        probes = byte_match.compile_probe(source, 'g10-accounting-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x829, 58,
                                  (0x4A8A, 0x4A8C, 0x4A92, 0x4A94))

    def test_interpolation_preserves_signed_index_and_table_offsets(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        body = routine(1, 'function InterpolateCategoryTargetValue(Percent: Byte; CategoryIndex: ShortInt): LongInt;')[1]
        source = ROOT / '.scratch/g10-interpolation-test.pas'
        source.parent.mkdir(exist_ok=True)
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\nimplementation\n'
                          'var ModuleHandleWord:Word;AccountingTick:LongInt;AccountingDayMark:Word;\n'
                          'AccountingBaseLower,AccountingBaseUpper,AccountingBaseTargetRange:LongInt;\n'
                          'AccountingCategoryLowerTargets,AccountingCategoryUpperTargets:array[0..10]of LongInt;\n'
                          'AccountingSaveBlockHead, Anchor: Word;\n{$F-}\n' + body +
                          '\n{$F+}\nprocedure Run;\nvar N: LongInt;\n'
                          'begin N := InterpolateCategoryTargetValue(1, 0); Anchor := Ofs(AccountingSaveBlockHead); end;\nend.\n')
        add_accounting_probe_types(source)
        probes = byte_match.compile_probe(source, 'g10-interpolation-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x709, 109,
                                  (0x4A96, 0x4A98, 0x4AC2, 0x4AC4))

    def test_accounting_clamp_preserves_complete_body_and_fields(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        probes = self.clamp_probes('function QuantizeBaseValueBand(Value: LongInt): Byte;',
                                   'QuantizeBaseValueBand(1)', 'g10-clamp-test')
        self.assert_anchor_fields(native, probes, 0x97F, 73,
                                  (0x4A8A, 0x4A8C, 0x4A92, 0x4A94))

    def test_table_clamp_preserves_subtraction_order_and_fields(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        probes = self.clamp_probes('function QuantizeCategoryValueBand(Value: LongInt; CategoryIndex: ShortInt): Byte;',
                                   'QuantizeCategoryValueBand(1, 0)', 'g10-table-clamp-test')
        self.assert_anchor_fields(native, probes, 0x907, 120,
                                  (0x4A96, 0x4A98, 0x4AC2, 0x4AC4))

    def test_record_accounting_preserves_signed_divisor_branch(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        body = routine(1, 'function ComputeBuildingCurrentValue(BuildingNode: Pointer): LongInt;')[1]
        source = ROOT / '.scratch/g10-record-accounting-test.pas'
        source.parent.mkdir(exist_ok=True)
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\nimplementation\n'
                          'var BuildingPricesPtr, BuildingAttributesPtr: Pointer; Anchor: Word;\n{$F-}\n' + body +
                          '\n{$F+}\nprocedure Run;\nvar N: LongInt; R: array[0..7] of Byte;\n'
                          'begin N := ComputeBuildingCurrentValue(@R); Anchor := Ofs(BuildingPricesPtr); end;\nend.\n')
        add_region_types(source)
        add_types(source, ACCOUNTING_TYPES)
        probes = byte_match.compile_probe(source, 'g10-record-accounting-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0xA56, 181, (0x736E, 0x7372), 0x736E)

    def test_indexed_long_product_preserves_fields_and_global_offsets(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'function ComputeActorCompanyCharge(ActorIndex: Byte): LongInt;'
        body = routine(1, declaration)[1]
        actor_status = re.search(r'  TActorStatusTable = packed record\n.*?\n  end;',
                                 (ROOT / 'src/main/MAP.PAS').read_text(), re.S).group()
        body = body.replace('MAP.TActorStatusTable', 'TActorStatusTable').replace(
            'MAP.FinanceTerms', 'FinanceTerms')
        source = ROOT / '.scratch/g10-indexed-product-test.pas'
        source.parent.mkdir(exist_ok=True)
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nimplementation\ntype\n' + actor_status + '\n'
                          '  PActorStatusTable = ^TActorStatusTable;\n'
                          '  TFinanceTerms = packed record RepairCostFactor, CompanyChargeMultiplier: LongInt; end;\n'
                          'var FinanceParametersStorage: array[0..23] of Byte;\n'
                          'FinanceTerms: TFinanceTerms absolute FinanceParametersStorage;\n'
                          'Gap64DA: array[0..$A49] of Byte; ActorStatusPtr: PActorStatusTable; Anchor: Word;\n' + body +
                          '\nprocedure Run;\nvar N: LongInt;\n'
                          'begin N := ComputeActorCompanyCharge(1); Anchor := Ofs(ActorStatusPtr); end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-indexed-product-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x5D9, 83, (0x64C6, 0x64C8, 0x6F24), 0x6F24)

    def test_accounting_list_total_preserves_traversal_and_globals(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        body = routine(1, 'function ComputeActorPropertyValue(ActorIndex: Byte): LongInt;')[1]
        helper = routine(1, 'function ComputeBuildingCurrentValue(BuildingNode: Pointer): LongInt;')[1]
        source = ROOT / '.scratch/g10-list-total-test.pas'
        source.parent.mkdir(exist_ok=True)
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n'
                          'function ComputeActorPropertyValue(ActorIndex: Byte): LongInt;\nimplementation\n'
                          + LIST_GLOBALS +
                          '{$F-}\n' + helper + '\n{$F+}\n' + body +
                          '\nprocedure Run;\nvar N: LongInt;\n'
                          'begin N := ComputeActorPropertyValue(1); Anchor := Ofs(AccountingTotal); end;\nend.\n')
        add_region_types(source)
        add_types(source, ACCOUNTING_TYPES)
        probes = byte_match.compile_probe(source, 'g10-list-total-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        fields = (0x4C8A, 0x4C8C, 0x4C8E, 0x4C90, 0x4C92, 0x4C94, 0x4C96, 0x4C98,
                  0x5514, 0x6F08, 0x6F0A, 0x6F10, 0x6F12, 0x6F14, 0x6F16, 0x736E)
        self.assert_anchor_fields(native, probes, 0xB0B, 355, fields, 0x4C96)

    def test_signed_byte_difference_product_preserves_operands(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'function ComputeBuildingRepairCost(TileKind, Condition: Byte): LongInt;'
        body = routine(1, declaration)[1]
        source = ROOT / '.scratch/g10-byte-difference-test.pas'
        source.parent.mkdir(exist_ok=True)
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nimplementation\nvar FinanceParametersStorage: array[0..23] of Byte;\n'
                          'Gap64DA: array[0..$E93] of Byte; BuildingPricesPtr: Pointer; Anchor: Word;\n' + body +
                          '\nprocedure Run;\nvar N: LongInt;\n'
                          'begin N := ComputeBuildingRepairCost(1, 2); Anchor := Ofs(BuildingPricesPtr); end;\nend.\n')
        add_finance_terms(source)
        add_types(source, ACCOUNTING_TYPES)
        probes = byte_match.compile_probe(source, 'g10-byte-difference-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x660, 86, (0x64C2, 0x64C4, 0x736E), 0x736E)

    def test_selected_kind_sum_preserves_all_node_fields(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        probes = self.near_list_probes('function SumActorSurfRentalQuantity(ActorIndex: Byte): LongInt;',
                                       'SumActorSurfRentalQuantity(1)', 'g10-selected-kind-test')
        self.assert_anchor_fields(native, probes, 0xA2, 146,
                                  (0x4C8E, 0x4C90, 0x4C96, 0x4C98, 0x5514, 0x6F14, 0x6F16),
                                  0x4C96)

    def test_thresholded_sum_preserves_signed_fields_and_globals(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        probes = self.near_list_probes('function SumActorGuestsAboveFee320(ActorIndex: Byte): LongInt;',
                                       'SumActorGuestsAboveFee320(1)', 'g10-thresholded-sum-test')
        self.assert_anchor_fields(native, probes, 0x134, 158,
                                  (0x4C8A, 0x4C8C, 0x4C96, 0x4C98, 0x5514, 0x6F10, 0x6F12),
                                  0x4C96)

    def test_weighted_mean_preserves_list_fields_and_executable_extent(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        probes = self.near_list_probes('function ComputeWeightedRegionScore: LongInt;',
                                       'ComputeWeightedRegionScore', 'g10-weighted-mean-test')
        self.assert_anchor_fields(native, probes, 0x1D2, 181,
                                  (0x4C7E,0x4C80,0x6F0C,0x6F0E), 0x4C96)
        segment = native.segments[1]
        catalog = next(f for f in decompile.discover(segment) if f.offset == 0x1D2)
        self.assertEqual(catalog.size, 197)
        self.assertEqual(0x1D2 + 181, 0x287)
        self.assertEqual(segment.data[0x286], 0xC3)
        table = segment.data[0x287:0x297]
        targets = [int.from_bytes(table[i:i+2], 'little') for i in range(0,16,2)]
        following = list(decompile.engine().disasm(segment.data[0x297:0x42B], 0x297))
        self.assertTrue(any(i.mnemonic == 'jmp' and 'cs:[bx + 0x287]' in i.op_str
                            for i in following))
        self.assertEqual(len(set(targets)), 8)
        self.assertTrue(set(targets) <= {i.address for i in following})

    def near_list_probes(self, declaration, call, tag):
        body = routine(1, declaration)[1]
        source = ROOT / f'.scratch/{tag}.pas'
        source.parent.mkdir(exist_ok=True)
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\nimplementation\n' +
                          LIST_GLOBALS + '{$F-}\n' + body +
                          '\n{$F+}\nprocedure Run;\nvar N: LongInt;\n' +
                          f'begin N := {call}; Anchor := Ofs(AccountingTotal); end;\nend.\n')
        add_region_types(source)
        add_types(source, ACCOUNTING_TYPES)
        probes = byte_match.compile_probe(source, tag, 'Run;', '-$S-')
        self.assertTrue(probes)
        return probes

    def test_menu_entry_adjustment_preserves_modes_and_fields(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure DecreaseSelectedMenuValue(UnusedReceiverWord0, UnusedReceiverWord1: Word);'
        body = routine(16, 'procedure TMenuDecreaseButton.Activate;')[1]
        body = body.replace(body.splitlines()[0], declaration, 1)
        helpers = [routine(2, name) for name in ('StepFeeDown', 'StepPriceDown')]
        helpers += [routine(6, 'MaxInt32')]
        source = ROOT / '.scratch/g10-menu-entry-adjustment-test.pas'
        source.parent.mkdir(exist_ok=True)
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nprocedure DrawMenuRows(A0: Word);\n' + '\n'.join(r[0] for r in helpers) +
                          '\nimplementation\nvar MenuMode: Word; Gap6FBA: array[0..3] of Byte;\n'
                          'MenuSelectedIndex,MenuEntriesOffset,Gap6FC2,MenuLastEntryIndex,Anchor: Word;\n'
                          'procedure DrawMenuRows(A0: Word); begin end;\n' +
                          '\n'.join(r[1] for r in helpers) + '\n' + body +
                          '\nprocedure Run;\nbegin DecreaseSelectedMenuValue(0, 0); Anchor := Ofs(MenuMode); end;\nend.\n')
        add_types(source, MENU_ENTRY_TYPES)
        add_menu_aliases(source)
        probes = byte_match.compile_probe(source, 'g10-menu-entry-adjustment-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x1B2, 131,
                                  (0x6FB8, 0x6FBE, 0x6FC0, 0x6FC4), 0x6FB8, 16)

    def test_accounting_text_loader_preserves_full_body_literals_and_storage_views(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure LoadAccountingTablesFromFile;'
        body = routine(1, declaration)[1]
        source = ROOT / '.scratch/g10-accounting-text-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nimplementation\nvar ModuleHandleWord:Word;AccountingTick:LongInt;AccountingDayMark:Word;\n'
                          'AccountingBaseLower,AccountingBaseUpper,AccountingBaseTargetRange:LongInt;\n'
                          'AccountingCategoryLowerTargets,AccountingCategoryUpperTargets:array[0..10]of LongInt;\n'
                          'Gap4AEE:array[0..383]of Byte;AccountingWeightNumerators,AccountingWeightDenominators,\n'
                          'AccountingPercentLower,AccountingPercentUpper:PAccountingBoundValues;\n'
                          'Gap4C7E:array[0..$2F]of Byte;AccountingCategoryIndex:ShortInt;Gap4CB0:array[0..$131]of Byte;\n'
                          'GameDataDirectory:string[144];Anchor:Word;\n' +
                          body.replace('MAP.GameDataDirectory', 'GameDataDirectory') + '\nprocedure Run;begin LoadAccountingTablesFromFile;Anchor:=Ofs(AccountingCategoryIndex);end;\nend.\n')
        add_accounting_probe_types(source)
        probes = byte_match.compile_probe(source, 'g10-accounting-text-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        literal = b'\x0cabrechne.dat'
        self.assertEqual(native.segments[1].data[0x55E1:0x55EE], literal)
        checked = 0
        for probe in probes:
            built = decompile.Image(probe)
            for segment in built.segments:
                for function in decompile.discover(segment):
                    if function.size != 494:
                        continue
                    entry = function.offset
                    if segment.data[entry:entry+4] != bytes.fromhex('c8020200'):
                        continue
                    self.assertEqual(segment.data[entry-13:entry], literal)
                    reference = bytearray(native.segments[1].data[0x55EE:0x57DC])
                    self.assertEqual(reference[26], 0xBF)
                    self.assertEqual(reference[29], 0x0E)
                    reference[27:29] = (entry-13).to_bytes(2, 'little')
                    adapted = copy(native)
                    adapted.segments = list(native.segments)
                    adapted.segments[1] = copy(native.segments[1])
                    adapted.segments[1].data = (native.segments[1].data[:0x55EE] + reference +
                                                native.segments[1].data[0x57DC:])
                    self.assert_anchor_fields(adapted, [probe], 0x55EE, 494,
                                              (0x4A8A,0x4A8C,0x4A8E,0x4A90,0x4A92,0x4A94,
                                               0x4A96,0x4A98,0x4AC2,0x4AC4,0x4C6E,0x4C72,
                                               0x4C76,0x4C7A,0x4CAE), 0x4CAE, 1, (16,))
                    checked += 1
        self.assertGreaterEqual(checked, 1)

    def test_first_copy_handler_preserves_local_slots_and_callback_contract(self):
        self.copy_handler_probes(0x15DD, 'FindClearRegionRoadTileDistance', 'first')

    def test_second_copy_handler_preserves_local_slots_and_distinct_search(self):
        self.copy_handler_probes(0x16BE, 'FindClearFlatWaterTileDistance', 'second')

    def copy_handler_probes(self, offset, search, tag):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        symbol = load_metadata(ROOT)['MAIN', 0x10000 + offset]['symbol']
        body = routine(1, symbol)[1]
        sentinel = next(line for line in (ROOT / 'src/main/DATEN.PAS').read_text().splitlines()
                        if line.strip().startswith('TileDistanceNotFound ='))
        source = ROOT / f'.scratch/g10-copy-{tag}-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\ntype PWordValue=^Word;\n' +
                          f'function {search}(A0,A1,A2,A3,A4:SmallInt;P1,P2:PWordValue):Word;\n' +
                          'function TrySpawnOriginLinkedActor(A0:LongInt;A1,A2,A3:Word):Boolean;\n'
                          'function RemoveFirstOriginLinkedActor(A0,A1:Word):Boolean;\nimplementation\nconst\n' + sentinel + '\n' +
                          'type TTileByteGrid=array[0..0,0..250]of Byte;PTileByteGrid=^TTileByteGrid;\n'
                          'var FacilityAccountingCursor:Pointer;\n Gap4C92:array[0..$889]of Byte;PrimaryActorTileStateMap:PTileByteGrid;Anchor,Marker:Word;\n' +
                          f'function {search}(A0,A1,A2,A3,A4:SmallInt;P1,P2:PWordValue):Word;\n'
                          f'begin {search}:=0;end;\n' +
                          'function TrySpawnOriginLinkedActor(A0:LongInt;A1,A2,A3:Word):Boolean;begin Marker:=$2C04;TrySpawnOriginLinkedActor:=False;end;\n'
                          'function RemoveFirstOriginLinkedActor(A0,A1:Word):Boolean;begin RemoveFirstOriginLinkedActor:=False;end;\n{$F-}\n' +
                          body.replace('ANIM.','') + f'\n{{$F+}}\nprocedure Run;begin {symbol}(1);'
                          'Anchor:=Ofs(FacilityAccountingCursor);end;\nend.\n')
        add_region_types(source)
        add_types(source, ACCOUNTING_TYPES)
        probes = byte_match.compile_probe(source, f'g10-copy-{tag}-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, offset, 225,
                                  (0x4C8E,0x551C), 0x4C8E)
        checked = 0
        for probe in probes:
            built = decompile.Image(probe)
            targets = decompile.internal_call_address_targets(built)
            for segment, entry in self.body_matches(native, built, 1, offset, 225):
                self.assertEqual(built.segments[segment].at(entry, 4), bytes.fromhex('c80a0000'))
                self.assert_marker_target(built, targets[segment, entry + 0x87], 0x2C04, 10)
                checked += 1
        self.assertGreaterEqual(checked, 1)


    def test_balance_predicate_preserves_signed_comparisons_and_field_bindings(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        body = routine(1, 'function IsActorNewlyBankrupt(ActorIndex: Byte): Boolean;')[1]
        getter = routine(14, 'TGeldmenuform.GetFinanceAccountValue')
        source = ROOT / '.scratch/g10-balance-predicate-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nuses Forms;\nprocedure Run;\ntype\n TGeldmenuform=class(TForm)\n  private Prefix:array[0..20]of Byte;FinanceAccountValues:array[$52..$6E]of LongInt;\n  public function GetFinanceAccountValue(AccountIndex:ShortInt):LongInt;\n end;\nfunction ComputeActorNetWorth(A0:Byte):LongInt;\n' +
                          '\nimplementation\nvar FinanceParametersStorage:array[0..23]of Byte;\nGap64DA:array[0..$A29]of Byte;FinanceMenuFormPtr:Pointer;\nGap6F08:array[0..$1B]of Byte;ActorStatusPtr:Pointer;Anchor:Word;\nfunction ComputeActorNetWorth(A0:Byte):LongInt;begin ComputeActorNetWorth:=0;end;\n' +
                          getter[1] + '\n{$F-}\n' + body.replace('GELDMENU.','') +
                          '\n{$F+}\nprocedure Run;var B:Boolean;\n'
                          'begin B:=IsActorNewlyBankrupt(1);Anchor:=Ofs(ActorStatusPtr);end;\nend.\n')
        add_actor_finance_views(source)
        add_finance_constants(source)
        probes = byte_match.compile_probe(source, 'g10-balance-predicate-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x2, 160,
                                  (0x64CE,0x64D0,0x6F04,0x6F24), 0x6F24)
        reference = native.segments[14].data[0x13F1:0x1419]
        for probe in probes:
            built = decompile.Image(probe)
            for segment, entry in self.body_matches(native, built, 1, 0x2, 160):
                calls = [i for i in decompile.engine().disasm(
                    native.segments[1].data[2:162], 0) if i.mnemonic == 'lcall']
                self.assertEqual(len(calls), 3)
                records = {r[3]:r for r in decompile.relocation_records(built) if r[0] == segment}
                destinations = [records[entry+i.address+1][4:6] for i in calls]
                self.assertEqual(destinations[0], destinations[2])
                target_segment, target_offset = destinations[1]
                self.assertEqual(built.segments[target_segment-1].data[target_offset:target_offset+40],
                                 reference)

    def test_capped_total_preserves_complete_body_and_direct_balance_provider(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'function ComputeActorNetWorth(ActorIndex: Byte): LongInt;'
        body = routine(1, declaration)[1]
        helper = routine(6, 'ClampNonNegative')
        source = ROOT / '.scratch/g10-capped-total-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nfunction GetActorLoanBalance(Actor:Byte):LongInt;\n'
                          'function GetActorBalance(A0:Byte):LongInt;\n'
                          'function ComputeActorPropertyValue(A0:Byte):LongInt;\n' + helper[0] +
                          '\nimplementation\nvar Marker:Word;\nfunction GetActorLoanBalance(Actor:Byte):LongInt;begin Marker:=$57A;GetActorLoanBalance:=0;end;\n'
                          'function GetActorBalance(A0:Byte):LongInt;begin GetActorBalance:=0;end;\n'
                          'function ComputeActorPropertyValue(A0:Byte):LongInt;begin ComputeActorPropertyValue:=0;end;\n' +
                          helper[1] + '\n' + body.replace('WORLDOBJ.','') +
                          '\nprocedure Run;var N:LongInt;begin N:=ComputeActorNetWorth(1);end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-capped-total-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        checked = 0
        for probe in probes:
            built = decompile.Image(probe)
            for segment, entry in self.body_matches(native, built, 1, 0xC6E, 162):
                function = next(f for f in decompile.discover(built.segments[segment]) if f.offset == entry)
                self.assertEqual(function.size, 162)
                targets = decompile.internal_call_address_targets(built)
                # The direct balance call is at the native offset, with a byte argument.
                target = targets[segment, entry + 30]
                self.assert_marker_target(built, target, 0x57A, 2)
                checked += 1
        self.assertGreaterEqual(checked, 1)
        clamp = native.segments[6].data[0xEE7:0xF19]
        self.assertTrue(any(clamp in s.data for p in probes for s in decompile.Image(p).segments))

    def test_pair_insertion_preserves_search_output_and_byte_argument(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        body = routine(1, 'procedure AddTouristTileNearNode;')[1]
        probes = self.pair_chain_probes(body, 'AddTouristTileNearNode', 'g10-pair-insertion-test', 0x19EA)
        raw = native.segments[1].data[0x19EA:0x1A52]
        self.assertEqual(raw[0x20:0x22], bytes.fromhex('7444'))
        self.assertEqual(raw[0x40], 0x50)
        self.assert_anchor_fields(native, probes, 0x19EA, 104, (0x4C8A,0x5514), 0x5500)

    def test_pair_count_reconciliation_preserves_actions_and_near_targets(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        body = routine(1, 'procedure AdjustStoredTouristTileCount(TargetCount: Byte);')[1]
        probes = self.pair_chain_probes(body, 'AdjustStoredTouristTileCount(1)', 'g10-pair-count-test', 0x1AEA)
        self.assert_anchor_fields(native, probes, 0x1AEA, 97, (0x4C8A,), 0x5500)

    def test_pair_list_maintenance_preserves_signed_ranges_and_callback_targets(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        body = routine(1, 'procedure UpdateLodgingNodeTouristTiles;')[1]
        probes = self.pair_chain_probes(body, 'UpdateLodgingNodeTouristTiles', 'g10-pair-list-test', 0x1B4B)
        self.assert_anchor_fields(native, probes, 0x1B4B, 172,
                                  (0x4C8A,0x4C8C,0x6F10,0x6F12), 0x5500)

    def pair_chain_probes(self, body, call, tag, offset):
        metadata = load_metadata(ROOT)
        helper_names = {metadata['MAIN', 0x10000 + address]['symbol']
                        for address in (0x179F, 0x1848, 0x19EA, 0x1A52, 0x1A81, 0x1AEA)
                        if address < offset}
        helpers = [flat_data_references(body) for declaration, body in pascal_source.segment_routines(1)
                   if routine_name(declaration) in helper_names]
        source = ROOT / f'.scratch/{tag}.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' +
                          (body.splitlines()[0] + '\n' if offset == 0x1B4B else '') +
                          'procedure PlaceTouristTile(A0,A1:Word;A2:Byte);\n'
                          'procedure ClearTouristTileAtPosition(Position:LongInt);\n'
                          'procedure RedrawMapRect(A0,A1,A2,A3:Word);\n'
                          'function IsValidMapPoint(A,B:Integer):Boolean;\n'
                          'function GetRegionIdAtCell(A,B:Integer):Word;\nimplementation\n'
                          'type TTileByteGrid=array[0..0,0..250]of Byte;PTileByteGrid=^TTileByteGrid;\n'
                          'var LodgingAccountingCursor:Pointer;Gap4C8E:array[0..$863]of Byte;\n'
                          'TileRenderDefinitionsPtr:Pointer;Gap54F6:array[0..9]of Byte;\n'
                          'TerrainHeightMap,TerrainBaseKindMap,StructureTileKindMap,TerrainSlopeKindMap,TileVisualVariantMap,TileOwnerIdMap:PTileByteGrid;\n'
                          'Gap5518:array[0..$19EF]of Byte;\n'
                          'PlacementHeadOffset,PlacementHeadSelector,RegionHeadOffset,RegionHeadSelector:Word;\n LodgingHeadOffset,LodgingHeadSelector:Word;\n FacilityHeadOffset,FacilityHeadSelector,Anchor:Word;\n'
                          'procedure PlaceTouristTile(A0,A1:Word;A2:Byte);begin end;\n'
                          'procedure ClearTouristTileAtPosition(Position:LongInt);begin end;\n'
                          'procedure RedrawMapRect(A0,A1,A2,A3:Word);begin end;\n'
                          'function IsValidMapPoint(A,B:Integer):Boolean;begin IsValidMapPoint:=True;end;\n'
                          'function GetRegionIdAtCell(A,B:Integer):Word;begin GetRegionIdAtCell:=0;end;\n{$F-}\n' +
                          '\n'.join(helpers) + ('\n{$F+}\n' if offset == 0x1B4B else '\n') + body +
                          f'\n{{$F+}}\nprocedure Run;begin {call};Anchor:=Ofs(TerrainHeightMap);end;\nend.\n')
        add_tourist_tile_probe_types(source)
        probes = byte_match.compile_probe(source, tag, 'Run;', '-$S-')
        self.assertTrue(probes)
        return probes

    def test_random_pair_update_preserves_selection_board_and_redraw(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        body = routine(1, 'procedure RandomizeStoredTouristTileVariant;')[1]
        source = ROOT / '.scratch/g10-random-pair-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n'
                          'procedure RedrawMapRect(A0,A1,A2,A3:Word);\nimplementation\n'
                          'type TTileByteGrid=array[0..0,0..250]of Byte;PTileByteGrid=^TTileByteGrid;\n'
                          'var LodgingAccountingCursor:Pointer;Gap4C8E:array[0..$863]of Byte;\n'
                          'TileRenderDefinitionsPtr:Pointer;Gap54F6:array[0..$19]of Byte;TileVisualVariantMap:PTileByteGrid;Anchor:Word;\n'
                          'procedure RedrawMapRect(A0,A1,A2,A3:Word);begin end;\n{$F-}\n' + body +
                          '\n{$F+}\nprocedure Run;begin RandomizeStoredTouristTileVariant;Anchor:=Ofs(LodgingAccountingCursor);end;\nend.\n')
        add_tourist_tile_probe_types(source)
        probes = byte_match.compile_probe(source, 'g10-random-pair-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x1A81, 105,
                                  (0x4C8A,0x54F2,0x5510), 0x4C8A)

    def test_bounds_allocation_preserves_sizes_pointer_stores_and_scalar_resets(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure InitializeAccountingTables;'
        body = routine(1, declaration)[1]
        source = ROOT / '.scratch/g10-bounds-allocation-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nprocedure LoadAccountingTablesFromFile;\nimplementation\n'
                          'var ModuleHandleWord:Word;AccountingTick:LongInt;AccountingDayMark:Word;Gap4A8A:array[0..483]of Byte;\n'
                          'AccountingWeightNumerators,AccountingWeightDenominators,\n'
                          'AccountingPercentLower,AccountingPercentUpper:PAccountingBoundValues;RegionAccountingCursor:Pointer;Anchor:Word;\n'
                          'procedure LoadAccountingTablesFromFile;begin end;\n' + body +
                          '\nprocedure Run;begin InitializeAccountingTables;Anchor:=Ofs(RegionAccountingCursor);end;\nend.\n')
        add_accounting_probe_types(source)
        probes = byte_match.compile_probe(source, 'g10-bounds-allocation-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x57DC, 83,
                                  (0x4A84,0x4A86,0x4A88) + tuple(range(0x4C6E,0x4C7E,2)), 0x4C7E)

    def test_bounds_release_preserves_allocation_sizes_and_root_order(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure FreeAccountingTables;'
        body = routine(1, declaration)[1]
        source = ROOT / '.scratch/g10-bounds-release-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nimplementation\nvar AccountingWeightNumerators,AccountingWeightDenominators,\n'
                          'AccountingPercentLower,AccountingPercentUpper:PAccountingBoundValues;RegionAccountingCursor:Pointer;Anchor:Word;\n' +
                          body + '\nprocedure Run;begin FreeAccountingTables;Anchor:=Ofs(RegionAccountingCursor);end;\nend.\n')
        add_accounting_probe_types(source)
        probes = byte_match.compile_probe(source, 'g10-bounds-release-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x582F, 69,
                                  tuple(range(0x4C6E,0x4C7E,2)), 0x4C7E)

    def test_rounded_bounds_preserve_arithmetic_and_pointer_cells(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        probes = self.bounds_probes('function BlendTowardTargetScore(CurrentScore, TargetScore: LongInt; WeightIndex: ShortInt): LongInt;',
                                    'BlendTowardTargetScore(1,2,0)', 'g10-rounded-bounds-test')
        self.assert_anchor_fields(native, probes, 0xEA1, 150, (0x4C6E,0x4C72), 0x4C7E)

    def test_weighted_bounds_preserve_products_divisions_and_pointer_cells(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        probes = self.bounds_probes('function ApplyWeightedScoreFactor(Score, Factor: LongInt; WeightIndex: ShortInt): LongInt;',
                                    'ApplyWeightedScoreFactor(1,2,0)', 'g10-weighted-bounds-test')
        self.assert_anchor_fields(native, probes, 0xDE9, 184, (0x4C6E,0x4C72), 0x4C7E)

    def test_percentage_bounds_preserve_shortcut_and_pointer_cells(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        probes = self.bounds_probes('function NormalizeScorePercent(Score: LongInt; BoundsIndex: ShortInt): LongInt;',
                                    'NormalizeScorePercent(1,0)', 'g10-percentage-bounds-test')
        self.assert_anchor_fields(native, probes, 0xD10, 217, (0x4C76,0x4C7A), 0x4C7E)

    def bounds_probes(self, declaration, call, tag):
        body = routine(1, declaration)[1]
        helpers = [routine(6, name) for name in ('MaxInt32', 'MinInt32')]
        source = ROOT / f'.scratch/{tag}.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' +
                          '\n'.join(r[0] for r in helpers) +
                          '\nimplementation\nvar AccountingWeightNumerators,AccountingWeightDenominators,\n'
                          'AccountingPercentLower,AccountingPercentUpper:PAccountingBoundValues;RegionAccountingCursor:Pointer;Anchor:Word;\n' +
                          '\n'.join(r[1] for r in helpers) + '\n{$F-}\n' + body +
                          '\n{$F+}\nprocedure Run; var N:LongInt;\n' +
                          f'begin N:={call}; Anchor:=Ofs(RegionAccountingCursor); end;\nend.\n')
        add_accounting_probe_types(source)
        probes = byte_match.compile_probe(source, tag, 'Run;', '-$S-')
        self.assertTrue(probes)
        return probes

    def test_rectangle_wrapper_preserves_signed_minima_and_inclusive_spans(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure RedrawMapBetweenPoints(FirstX, FirstY, LastX, LastY: Integer);'
        body = routine(10, declaration)[1]
        helper = routine(6, 'MinInt32')
        source = ROOT / '.scratch/g10-rectangle-wrapper-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nprocedure RedrawMapRect(A0,A1,A2,A3: Word);\n' + helper[0] +
                          '\nimplementation\nprocedure RedrawMapRect(A0,A1,A2,A3: Word); begin end;\n' +
                          helper[1] + '\n' + body +
                          '\nprocedure Run; begin RedrawMapBetweenPoints(-1,2,3,-4); end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-rectangle-wrapper-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assertTrue(any(self.body_matches(native, decompile.Image(p), 10, 0x264D, 74)
                            for p in probes))

    def test_menu_flag_write_preserves_file_buffer_and_io_arguments(self):
        self.menu_flag_stream_probes(0x3C3C, 'write')

    def test_menu_flag_read_preserves_logical_tail_and_io_arguments(self):
        self.menu_flag_stream_probes(0x3C6D, 'read')

    def menu_flag_stream_probes(self, offset, tag):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        symbol = load_metadata(ROOT)['MAIN', 0x100000 + offset]['symbol']
        declaration = f'procedure {symbol}(var Stream: file);'
        body = routine(16, declaration)[1]
        source = ROOT / f'.scratch/g10-menu-flag-{tag}-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nimplementation\nvar PointerInput: packed record\n    MouseX, MouseY, PreviousMouseX, PreviousMouseY: Integer;\n    ShiftBits, UnusedAfterShiftBits: Byte;\n    DragStartTerrainKind, DragStartSlopeKind: Byte;\n  end;\n Anchor: Word;\n' +
                          body + '\nprocedure Run; var F: file;\n'
                          f'begin {symbol}(F); Anchor:=Ofs(PointerInput); end;\nend.\n')
        probes = byte_match.compile_probe(source, f'g10-menu-flag-{tag}-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        if offset == 0x3C6D:
            segment = native.segments[16]
            self.assertEqual(segment.alloc, len(segment.data) + 1)
            self.assertEqual(len(segment.data) - offset, 48)
            self.assertEqual(segment.data[-2:], bytes.fromhex('ca04'))
            native = copy(native)
            native.segments = list(native.segments)
            native.segments[16] = copy(segment)
            native.segments[16].data += b'\x00'
        raw = native.segments[16].data[offset:offset+49]
        immediate_sites = tuple(i.address for i in decompile.engine().disasm(raw, 0)
                                if i.mnemonic == 'mov' and i.op_str.startswith('di, 0x'))
        self.assertEqual([i.operands[-1].imm for i in decompile.engine().disasm(raw, 0)
                          if i.address in immediate_sites], [0x704E, 0x704F])
        self.assert_anchor_fields(native, probes, offset, 49, (), 0x7044, 16, immediate_sites)

    def test_menu_close_forwards_same_receiver_in_native_order(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure CloseMenu(UnusedReceiverWord0, UnusedReceiverWord1: Word);'
        body = routine(16, 'procedure TMenuCloseButton.Activate;')[1]
        body = body.replace(body.splitlines()[0], declaration, 1)
        source = ROOT / '.scratch/g10-menu-close-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nuses Forms;\n'
                          'type Tumenuform = class(TForm) public procedure HideMenu; procedure ReleaseMenuResources; end;\n'
                          'procedure Run;\n' + declaration +
                          '\nimplementation\n'
                          'var MenuWindowOffset,G6FB6,Anchor: Word;\n'
                          'procedure Tumenuform.HideMenu; begin end;\n'
                          'procedure Tumenuform.ReleaseMenuResources; begin end;\n' + body +
                          '\nprocedure Run; begin CloseMenu(0,0); Anchor:=Ofs(MenuWindowOffset); end;\nend.\n')
        add_menu_aliases(source)
        probes = byte_match.compile_probe(source, 'g10-menu-close-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x2BC, 29, (0x6FB4,), 0x6FB4, 16)

    def test_menu_release_preserves_sizes_fields_and_free_order(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure Tumenuform.ReleaseMenuResources;'
        body = routine(16, declaration)[1]
        source = ROOT / '.scratch/g10-menu-release-test.pas'
        source.write_text('unit BMATCHU;\ninterface\n' + MENU_FORM_USES + MENU_CONTROL_STUBS + 'procedure Run;\n'
                          '\nimplementation\nvar MenuTextTablePtr: PMenuTextLines; MenuSelectedIndex: SmallInt;\n'
                          'MenuEntriesPtr: PMenuEntryTable; Anchor: Word;\n' + body +
                          '\nprocedure Run; var Menu: Tumenuform; begin Menu.ReleaseMenuResources; Anchor:=Ofs(MenuTextTablePtr); end;\nend.\n')
        add_menu_form_view(source, 'procedure ReleaseMenuResources;')
        add_types(source, MENU_ENTRY_TYPES)
        add_menu_aliases(source)
        probes = self.compile_widget_probe(source, 'g10-menu-release-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x1B24, 279,
                                  (0x6FBA, 0x6FBC, 0x6FC0, 0x6FC2), 0x6FBA, 16)
        free_body = native.segments[33].data[0x20C4:0x20DF]
        self.assertTrue(any(free_body in s.data for p in probes for s in decompile.Image(p).segments))

    def test_native_noop_keeps_literal_body_and_far_cleanup(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure Tumenuform.MenuControlNoOp;'
        body = routine(16, declaration)[1]
        source = ROOT / '.scratch/g10-noop-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nuses Forms;\n'
                          'type Tumenuform = class(TForm) public procedure MenuControlNoOp; end;\nprocedure Run;\n'
                          '\nimplementation\n' + body +
                          '\nprocedure Run; var Menu: Tumenuform; begin Menu.MenuControlNoOp; end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-noop-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        raw = native.segments[16].data[0xE8B:0xE92]
        self.assertEqual(raw, bytes.fromhex('5589e5c9ca0400'))
        self.assertTrue(any(raw in s.data for p in probes for s in decompile.Image(p).segments))

    def test_gated_total_preserves_flag_and_signed_division(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'function ComputeSelectedPropertyValueCharge: LongInt;'
        body = routine(1, declaration)[1].replace('DataVal.', '').replace('DATEN.', '')
        source = ROOT / '.scratch/g10-gated-total-test.pas'
        owner_color_type = (source_types('UIBASE', 'TPlayerColorOrder')
                            + source_types('DATEN', 'TOwnerColorState').replace('UIBASE.', ''))
        source.write_text('unit BMATCHU;\ninterface\nconst FinanceAutoCompensationFlag=2;\nprocedure Run;\n' + declaration +
                          '\nfunction ComputeActorPropertyValue(A0: Byte): LongInt;\nimplementation\ntype\n' + owner_color_type +
                          '\nvar OwnerColorState: TOwnerColorState; Anchor: Word;\n'
                          'function ComputeActorPropertyValue(A0: Byte): LongInt; begin ComputeActorPropertyValue:=0; end;\n' +
                          body + '\nprocedure Run;\nvar N:LongInt;\n'
                          'begin N:=ComputeSelectedPropertyValueCharge; Anchor:=Ofs(OwnerColorState); end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-gated-total-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x62C, 52, (0x72,), 0x70)

    def test_selection_snapshot_preserves_word_order_flags_and_callees(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure BeginConstructionLineDrag;'
        body = routine(16, declaration)[1]
        source = ROOT / '.scratch/g10-selection-snapshot-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nprocedure UpdateHoveredMapTile;\nfunction IsValidPackedMapPoint(Position:LongInt):Boolean;\n'
                          'function ReadBoundedTerrainBaseKind(TileX,TileY:Integer):Integer;\n'
                          'function ReadBoundedTerrainSlopeKind(TileX,TileY:Integer):Integer;\nimplementation\n'
                          'type PLongIntValue=^LongInt;\nvar HoveredTileX,HoveredTileY:Word;HoveredTilePosition:LongInt absolute HoveredTileX;Gap605E:array[0..$2E5]of Byte;\n'
                          'DragPreviewStartX,DragPreviewStartY:Word;DragPreviewEnd:packed record X,Y:Word;end;DragPreviewActiveFlag:Byte;\nGap634E:array[0..$67A]of Word;\n'
                          'PointerInput: packed record\n    MouseX, MouseY, PreviousMouseX, PreviousMouseY: Integer;\n    ShiftBits, UnusedAfterShiftBits: Byte;\n    DragStartTerrainKind, DragStartSlopeKind: Byte;\n  end;\nAnchor:Word;\n'
                          'procedure UpdateHoveredMapTile;begin end;\n'
                          'function IsValidPackedMapPoint(Position:LongInt):Boolean;begin IsValidPackedMapPoint:=True;end;\n'
                          'function ReadBoundedTerrainBaseKind(TileX,TileY:Integer):Integer;begin ReadBoundedTerrainBaseKind:=0;end;\n'
                          'function ReadBoundedTerrainSlopeKind(TileX,TileY:Integer):Integer;begin ReadBoundedTerrainSlopeKind:=0;end;\n' +
                          body.replace('MAP.', '') + '\nprocedure Run;begin BeginConstructionLineDrag;Anchor:=Ofs(HoveredTileX);end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-selection-snapshot-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x3195, 88,
                                  (0x605A,0x605C,0x6344,0x6346,0x6348,0x634A,0x634C,0x704E,0x704F),
                                  0x605A,16)

    def test_active_selection_preserves_var_output_with_known_instruction_order(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure PlaceSelectedConstructionLine;'
        body = routine(16, declaration)[1]
        source = ROOT / '.scratch/g10-active-selection-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\ntype TConstructionPoint=packed record X,Y:SmallInt;end;\n'
                          'function TryPlaceConstructionLine(C1,R1,C2,R2:SmallInt;var Point:TConstructionPoint;Actor:Byte):Boolean;\nimplementation\n'
                          'const ActiveCompany=1;\n'
                          'var DragPreviewStartX,DragPreviewStartY:Word;DragPreviewEnd:packed record X,Y:Word;end;DragPreviewActiveFlag:Byte;Anchor:Word;\n'
                          'function TryPlaceConstructionLine(C1,R1,C2,R2:SmallInt;var Point:TConstructionPoint;Actor:Byte):Boolean;begin end;\n' +
                          body.replace('WORLDOBJ.', '') +
                          '\nprocedure Run;begin PlaceSelectedConstructionLine;Anchor:=Ofs(DragPreviewStartX);end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-active-selection-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        raw = native.segments[16].data[0x31ED:0x3216]
        # The typed var output keeps native LEA-before-PUSH order.
        self.assertEqual(raw[27:31], bytes.fromhex('8d7efc16'))
        self.assert_anchor_fields(native, probes, 0x31ED, 41,
                                  (0x6344,0x6346,0x6348,0x634A,0x634C), 0x6344,16)

    def test_menu_navigation_preserves_coordinates_and_known_receiver_reload(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure LocateSelectedMenuEntry(UnusedReceiverWord0, UnusedReceiverWord1: Word);'
        body = routine(16, 'procedure TMenuLocateButton.Activate;')[1]
        body = body.replace(body.splitlines()[0], declaration, 1)
        source = ROOT / '.scratch/g10-menu-navigation-test.pas'
        source.write_text('unit BMATCHU;\n{$F+}\ninterface\nuses Forms;\ntype THauptschirm = class(TForm)\n'
                          '  public procedure RecenterMainMapViewport(MapX,MapY:Integer);\nend;\nprocedure Run;\n' + declaration +
                          '\nimplementation\n'
                          'var MainScreenFormPtr:Pointer;Gap6536:array[0..$A87]of Byte;\n'
                          'MenuSelectedIndex,MenuEntriesOffset,Gap6FC2,MenuLastEntryIndex,Anchor:Word;\n'
                          'procedure THauptschirm.RecenterMainMapViewport(MapX,MapY:Integer);begin end;\n' + body +
                          '\nprocedure Run;begin LocateSelectedMenuEntry(0,0);Anchor:=Ofs(MainScreenFormPtr);end;\nend.\n')
        add_types(source, MENU_ENTRY_TYPES)
        add_menu_aliases(source)
        probes = byte_match.compile_probe(source, 'g10-menu-navigation-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        raw = native.segments[16].data[0x17F:0x1B2]
        self.assertEqual(raw[0xB], 0x7F)
        self.assertEqual(raw[0x24:0x28], bytes.fromhex('c43e3265'))
        self.assertEqual(raw[0x28:0x2A], bytes.fromhex('0657'))
        # The typed pointer argument keeps native's single LES before PUSH ES/DI.
        self.assert_anchor_fields(native, probes, 0x17F, 51,
                                  (0x6532,0x6FBE,0x6FC0,0x6FC4), 0x6532,16)

    def test_menu_selection_preserves_gate_and_pointer_payload(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'procedure RepairSelectedMenuEntry(UnusedReceiverWord0, UnusedReceiverWord1: Word);'
        body = routine(16, 'procedure TMenuRepairButton.Activate;')[1]
        body = body.replace(body.splitlines()[0], declaration, 1)
        source = ROOT / '.scratch/g10-menu-selection-test.pas'
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' + declaration +
                          '\nprocedure DrawMenuRows(A0: Word);\n'
                          'procedure RepairBuilding(A0: Pointer; A1: Byte);\nimplementation\n'
                          'const ActiveCompany = 1;\n'
                          'var MenuMode: Word; Gap6FBA: array[0..3] of Byte;\n'
                          'MenuSelectedIndex,MenuEntriesOffset,Gap6FC2,MenuLastEntryIndex,Anchor: Word;\n'
                          'procedure DrawMenuRows(A0: Word); begin end;\n'
                          'procedure RepairBuilding(A0: Pointer; A1: Byte); begin end;\n' + body +
                          '\nprocedure Run;\nbegin RepairSelectedMenuEntry(0,0); Anchor:=Ofs(MenuMode); end;\nend.\n')
        add_types(source, MENU_ENTRY_TYPES)
        add_menu_aliases(source)
        probes = byte_match.compile_probe(source, 'g10-menu-selection-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assertEqual(native.segments[16].data[0x14C:0x14F], bytes.fromhex('5589e5'))
        for probe in probes:
            built = decompile.Image(probe)
            # A direct pointer-value argument needs no WITH temporary, so the native frame remains.
            for segment, offset in self.body_matches(native, built, 16, 0x14F, 48):
                self.assertEqual(built.segments[segment].data[offset-3:offset],
                                 bytes.fromhex('5589e5'))
        self.assert_anchor_fields(native, probes, 0x14F, 48,
                                  (0x6FB8, 0x6FBE, 0x6FC0, 0x6FC4), 0x6FB8, 16)

    def test_pair_forwarding_preserves_index_and_byte_decrement(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        body = routine(1, 'procedure RemoveLastStoredTouristTile;')[1]
        source = ROOT / '.scratch/g10-pair-forward-test.pas'
        source.parent.mkdir(exist_ok=True)
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n'
                          'procedure ClearTouristTileAtPosition(Position:LongInt);\nimplementation\n'
                          'var LodgingAccountingCursor: Pointer; Anchor: Word;\n'
                          'procedure ClearTouristTileAtPosition(Position:LongInt); begin end;\n{$F-}\n' + body +
                          '\n{$F+}\nprocedure Run;\n'
                          'begin RemoveLastStoredTouristTile; Anchor := Ofs(LodgingAccountingCursor); end;\nend.\n')
        add_tourist_tile_probe_types(source)
        probes = byte_match.compile_probe(source, 'g10-pair-forward-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x1A52, 47, (0x4C8A,), 0x4C8A)

    def test_board_predicate_preserves_signed_gates_and_all_board_values(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        declaration = 'function IsClearGroundTileInRegion(RegionId: Word; X, Y: Integer): Boolean;'
        body = routine(1, declaration)[1]
        source = ROOT / '.scratch/g10-board-predicate-test.pas'
        source.parent.mkdir(exist_ok=True)
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\nfunction IsValidMapPoint(A,B: Integer): Boolean;\nfunction GetRegionIdAtCell(A,B: Integer): Word;\nimplementation\ntype TTileByteGrid=array[0..0,0..250] of Byte; PTileByteGrid=^TTileByteGrid;\nvar TerrainHeightMap,TerrainBaseKindMap,StructureTileKindMap,\n  TerrainSlopeKindMap,TileVisualVariantMap,TileOwnerIdMap: PTileByteGrid; Anchor: Word;\nfunction IsValidMapPoint(A,B: Integer): Boolean; begin IsValidMapPoint:=True; end;\nfunction GetRegionIdAtCell(A,B: Integer): Word; begin GetRegionIdAtCell:=0; end;\n{$F-}\n' + body + '\n{$F+}\nprocedure Run;\nvar B: Boolean;\n'
                          'begin B:=IsClearGroundTileInRegion(1,2,3); Anchor:=Ofs(TerrainHeightMap); end;\nend.\n')
        probes = byte_match.compile_probe(source, 'g10-board-predicate-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x179F, 169,
                                  (0x5500, 0x5504, 0x5508, 0x550C, 0x5514), 0x5500)

    def test_perimeter_search_preserves_frame_and_output_protocol(self):
        native = decompile.Image(ROOT / 'original/holiday.exe')
        body = routine(1, 'function FindClearGroundAroundFootprint(AnchorY, AnchorX: Integer; var Position: LongInt): Boolean;')[1]
        helper = routine(1, 'function IsClearGroundTileInRegion(RegionId: Word; X, Y: Integer): Boolean;')[1]
        source = ROOT / '.scratch/g10-perimeter-test.pas'
        source.parent.mkdir(exist_ok=True)
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\nfunction IsValidMapPoint(A,B: Integer): Boolean;\nfunction GetRegionIdAtCell(A,B: Integer): Word;\nimplementation\ntype TTileByteGrid=array[0..0,0..250] of Byte; PTileByteGrid=^TTileByteGrid;\nvar TileRenderDefinitionsPtr: Pointer; Gap54F6: array[0..9] of Byte;\nTerrainHeightMap,TerrainBaseKindMap,StructureTileKindMap,\n  TerrainSlopeKindMap,TileVisualVariantMap,TileOwnerIdMap: PTileByteGrid; Anchor: Word;\nfunction IsValidMapPoint(A,B: Integer): Boolean; begin IsValidMapPoint:=True; end;\nfunction GetRegionIdAtCell(A,B: Integer): Word; begin GetRegionIdAtCell:=0; end;\n{$F-}\n' + helper + '\n' + body +
                          '\n{$F+}\nprocedure Run;\nvar B: Boolean; P: LongInt;\n'
                          'begin B:=FindClearGroundAroundFootprint(1,2,P); Anchor:=Ofs(TerrainHeightMap); end;\nend.\n')
        add_tourist_tile_probe_types(source)
        probes = byte_match.compile_probe(source, 'g10-perimeter-test', 'Run;', '-$S-')
        self.assertTrue(probes)
        self.assert_anchor_fields(native, probes, 0x1848, 418, (0x54F2, 0x5508), 0x5500)

    def clamp_probes(self, declaration, call, tag):
        body = routine(1, declaration)[1]
        helpers = [routine(6, name) for name in ('MaxInt32', 'MinInt32')]
        source = ROOT / f'.scratch/{tag}.pas'
        source.parent.mkdir(exist_ok=True)
        source.write_text('unit BMATCHU;\ninterface\nprocedure Run;\n' +
                          '\n'.join(r[0] for r in helpers) +
                          '\nimplementation\nvar ModuleHandleWord:Word;AccountingTick:LongInt;AccountingDayMark:Word;\n'
                          'AccountingBaseLower,AccountingBaseUpper,AccountingBaseTargetRange:LongInt;\n'
                          'AccountingCategoryLowerTargets,AccountingCategoryUpperTargets:array[0..10]of LongInt;\n'
                          'AccountingSaveBlockHead, Anchor: Word;\n' +
                          '\n'.join(r[1] for r in helpers) + '\n{$F-}\n' + body +
                          '\n{$F+}\nprocedure Run;\nvar N: Byte;\n'
                          f'begin N := {call}; Anchor := Ofs(AccountingSaveBlockHead); end;\nend.\n')
        add_accounting_probe_types(source)
        probes = byte_match.compile_probe(source, tag, 'Run;', '-$S-')
        self.assertTrue(probes)
        return probes

    def is_ds_address(self, ins):
        return (ins.disp_size and '[' in ins.op_str and
                all(part not in ins.op_str for part in ('bp','es:','cs:','ss:')) and
                not (ins.mnemonic=='lcall' and any(op.type==decompile.capstone.CS_OP_MEM and
                     (op.mem.base or op.mem.index) for op in ins.operands)))

    def assert_anchor_fields(self, native, probes, native_offset, size, fields, native_anchor=0x4AEE, native_segment=1, address_immediates=()):
        checked = 0
        reference = list(decompile.engine().disasm(
            native.segments[native_segment].data[native_offset:native_offset+size], 0))
        ds_fields = {i.disp for i in reference if self.is_ds_address(i)}
        self.assertEqual(set(fields), ds_fields)
        self.assertLessEqual(set(address_immediates), {i.address for i in reference})
        for p in probes:
            built = decompile.Image(p)
            for segment, offset in self.body_matches(native, built, native_segment, native_offset, size, address_immediates):
                functions = list(decompile.discover(built.segments[segment]))
                run = min((f for f in functions if f.offset > offset), key=lambda f: f.offset)
                writes = [i for i in decompile.procedure_body(built.segments[segment], run)
                          if i.mnemonic == 'mov' and len(i.operands) == 2
                          and i.operands[0].type == decompile.capstone.CS_OP_REG
                          and i.reg_name(i.operands[0].reg) == 'ax'
                          and i.operands[1].type == decompile.capstone.CS_OP_IMM]
                self.assertEqual(len(writes), 1)
                anchor = writes[0].operands[1].imm
                original = native.segments[native_segment].data[native_offset:native_offset + size]
                candidate = built.segments[segment].data[offset:offset + size]
                for left, right in zip(decompile.engine().disasm(original, 0),
                                       decompile.engine().disasm(candidate, 0)):
                    if left.disp in fields:
                        self.assertEqual(left.disp - native_anchor, right.disp - anchor)
                        checked += 1
                    if left.address in address_immediates:
                        self.assertEqual(left.operands[-1].imm - native_anchor,
                                         right.operands[-1].imm - anchor)
                        checked += 1
        self.assertGreaterEqual(checked, len(fields) + len(address_immediates))

    def body_matches(self, native, rebuilt, segment, offset, size, address_immediates=()):
        raw = native.segments[segment].data[offset:offset + size]
        body = list(decompile.engine().disasm(raw, 0))
        self.assertEqual(sum(i.size for i in body), size)
        excluded = set()
        for ins in body:
            if ins.address in address_immediates:
                self.assertEqual(ins.mnemonic, 'mov')
                self.assertEqual(ins.op_str.split(',')[0], 'di')
                self.assertEqual(ins.operands[-1].type, decompile.capstone.CS_OP_IMM)
                excluded.update(range(ins.address + ins.imm_offset,
                                      ins.address + ins.imm_offset + ins.imm_size))
            if (ins.mnemonic == 'lcall' and len(ins.operands) == 2
                    and all(op.type == decompile.capstone.CS_OP_IMM for op in ins.operands)):
                excluded.update(range(ins.address + 1, ins.address + 5))
            elif self.is_ds_address(ins):
                excluded.update(range(ins.address + ins.disp_offset,
                                      ins.address + ins.disp_offset + ins.disp_size))
        pattern = b''.join(b'.' if i in excluded else re.escape(bytes([b]))
                           for i, b in enumerate(raw))
        matches = [(s.index, m.start()) for s in rebuilt.segments
                   for m in re.finditer(pattern, s.data, re.DOTALL)]
        return matches


class LibraryMetadataTest(unittest.TestCase):
    def test_regeneration_preserves_reviewed_library_origin(self):
        current = gen_rebrew_functions.load_metadata(ROOT)
        current[("MAIN", 0xA3644)] = current[("MAIN", 0xA3644)] | {"kind": "LIBRARY"}
        with patch.object(gen_rebrew_functions, "load_metadata", return_value=current):
            row = next(r for r in gen_rebrew_functions.rows() if r["va"] == 0xA3644)
        self.assertEqual(row["identity"]["kind"], "LIBRARY")
