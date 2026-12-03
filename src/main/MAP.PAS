unit MAP;
{ Reconstructed scaffold, holiday.exe code segment 22 (22740 bytes).
  This is unit; the original kept its forms inside the segment's own  unit (docs/tree.md).
  Evidence: Maperste.dat: map data.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Recovered free bodies are listed in the
  implementation; the other bodies are not recovered. }
{$F+}
interface

uses Classes;

type
  TThree22 = packed record
    A: Byte;
    B: Byte;
    C: Byte;
  end;

  PFar4 = ^TFar4;
  TFar4 = packed record
    Lo: Word;
    Hi: Word;
  end;
  TCell22 = packed record
    X: Word;
    Y: Word;
  end;
  PCell22 = ^TCell22;
  TBytes22 = array[0..0] of Byte;
  PBytes22 = ^TBytes22;
  TGrid22 = array[0..0, 0..250] of Byte;
  PGrid22 = ^TGrid22;
  THalfGrid22 = array[0..0, 0..250] of Word;
  PWords22 = ^THalfGrid22;
  TSlot22W = packed record
    W0, W1: Word;
    Pad: array[0..19] of Byte;
    W18: Word;
    Rest: array[0..13] of Byte;
  end;
  TSlotArr22W = array[0..0] of TSlot22W;
  PSlotArr22W = ^TSlotArr22W;
  TObjectSlotView = packed record
    Coordinate0, Coordinate1: Word;
    Prefix04: array[0..7] of Byte;
    ScreenLeft, ScreenTop, ScreenWidth, ScreenHeight: Word;
    Prefix14: array[0..2] of Byte;
    Kind, LayerValue: Byte;
    Tail: array[0..14] of Byte;
  end;
  TObjectSlotViews = array[0..0] of TObjectSlotView;
  PObjectSlotViews = ^TObjectSlotViews;
  TCoarseMapValues = array[0..0, 0..125] of Byte;
  PCoarseMapValues = ^TCoarseMapValues;
  TSlot22WA = packed record
    W0, W1: Word;
    Pad: array[0..19] of Byte;
    W18, W1A: Word;
    Rest: array[0..11] of Byte;
  end;
  PSlotArrWA22 = ^TSlotArr22WA;
  TSlotArr22WA = array[0..0] of TSlot22WA;
  TFour22 = packed record B0, B1, B2, B3: Byte; end;
  TTableRow22 = array[0..46] of TFour22;
  TTable22 = array[0..0] of TTableRow22;
  PTable22 = ^TTable22;
  TSlotF17 = packed record
    W0, W1, W2, W3, W4, W5: Word;
    Pad: array[0..7] of Byte;
    B14, B15, B16, B17: Byte;
    W18: Word;
    L1A: LongInt;
    W1E, W20, W22, W24, W26: Word;
  end;
  TSlotArrF17 = array[0..0] of TSlotF17;
  PSlotArrF17 = ^TSlotArrF17;
  PLong22 = ^LongInt;
  TMapDataGrid = array[0..4, 0..4] of Word;
  PMapDataGrid = ^TMapDataGrid;
  PByte22 = ^Byte;
  TFar4Arr22 = array[0..63] of TFar4;
  PFar4Arr22 = ^TFar4Arr22;
  TGridM50W22 = array[-50..50, -50..50] of Word;
  PTGridM50W22 = ^TGridM50W22;
  TMask20 = record
    Cells: array[-20..20, -20..20] of Byte;
  end;
  PMask20 = ^TMask20;
  PW22 = ^Word;
  TEnt2 = packed record
    F0: Byte;
    F1: Byte;
  end;
  TEntArr = array[0..0] of TEnt2;
  PTEntArr = ^TEntArr;
  TRec6456 = packed record
    Pad: array[0..399] of Byte;
    B190: Byte;
    B191: Byte;
  end;
  PTRec6456 = ^TRec6456;
  TRecLad22 = packed record
    Pad: array[0..279] of Byte;
  end;
  TLad22 = packed record
    Pad17C: array[0..$17B] of Byte;
    L17C: LongInt;
    Pad180: array[0..$23] of Byte;
    Items: array[0..3] of TRecLad22;
  end;
  PLad22 = ^TLad22;
  TCell17 = packed record
    W0: Word;
    Pad: Word;
    Key: SmallInt;
  end;
  TCellArr17 = array[0..0] of TCell17;
  PCell17 = ^TCellArr17;
  TFar22L = packed record
    Head: array[0..$23] of Byte;
    W24: SmallInt;
    Tail: array[0..34] of Byte;
    Items: array[0..255] of LongInt;
  end;
  PFar22L = ^TFar22L;
  TPair653A = array[0..1] of Word;
function Div4_22(A: Byte): SmallInt;
function Init22(P: PFar4): Boolean;
function Lookup22(Y, X: Word): Word;
function Stub45A7(Y, X: Word): Byte;
function Stub470C(Y, X: Word): Word;
function Stub4786(Y, X: Word): Boolean;
function StubRand(N: Word): Word;
procedure Fill22;
procedure Loop22(N: Word);
function Far4CC(A0, A1: LongInt): Byte;
function Far4EC(A0, A1: LongInt): Byte;
function Far50C(A0, A1: LongInt): Byte;
function Far6DF(A0, A1: LongInt): Byte;
function Far0F07(A0: Word): PW22;
function Far0F16(A0: Word): Pointer;
function Far112E(A0: Word): Pointer;
function Far103A(A0, A1: Word): Byte;
function Far104F(A0, A1: Word; A2: LongInt): Word;
function Far1087(A0, A1: Word; A2: LongInt): Word;
function Far1072(A0, A1: Word; A2: LongInt): Word;
function Far172B(A0, A1: Word; A2: LongInt): Word;
procedure Far113E(A0: Pointer; A1: Word);
procedure Far1159(A0: Pointer; A1: Word);
procedure Far1972(A0: Pointer; A1: Word);
function FarC75(A0, A1: LongInt): Byte;
function FarC95(A0, A1: LongInt): Byte;
function FarCB5(A0, A1: LongInt): Byte;
function FarE34(A0, A1: LongInt): Byte;
function Far1AB3(A0, A1: Word): Boolean;
function Far1AC8(A0, A1: Word; A2: LongInt): Word;
function Far1AEB(A0, A1: Word; A2: LongInt): Word;
function Far1B00(A0, A1: Word; A2: LongInt): Word;
function Far1ECA(A0, A1: Word; A2: LongInt): Word;
function Far1BFE(A0: Byte): LongInt;
function Far174B(A0, A1: LongInt): Byte;
function Far176B(A0, A1: LongInt): Byte;
function Far178B(A0, A1: LongInt): Byte;
function Far19AF(A0, A1: LongInt): Byte;
function Far1981(A0: Word): Pointer;
function Far1C0E(A0: Word): Pointer;
procedure Far1C1E(A0: Pointer; A1: Word);
procedure Far20A6(A0: Pointer; A1: Word);
function Far20B5(A0: Word): Pointer;
function Far22B7(A0: Word): Pointer;
function Far21C3(A0, A1: Word): Byte;
function Far21D8(A0, A1: Word; A2: LongInt): Word;
function Far2210(A0, A1: Word; A2: LongInt): Word;
function Far21FB(A0, A1: Word; A2: LongInt): Word;
function Far31AB(A0, A1: Word; A2: LongInt): Word;
procedure Far22C7(A0: Pointer; A1: Word);
procedure Far29CA(A0: Pointer; A1: Word);
function Far1EEA(A0, A1: LongInt): Byte;
function Far1F0A(A0, A1: LongInt): Byte;
function Far1F2A(A0, A1: LongInt): Byte;
function Far20E3(A0, A1: LongInt): Byte;
function Far29D8(Arg: Word): Pointer;
function Far29E6(Arg: Word): Pointer;
function Far2B7B(Arg: Word): Pointer;
procedure Far2B89(Arg: Word; P: Pointer);
procedure Far2B97(Arg: Word; P: Pointer);
procedure Far37C1(Arg: Word; P: Pointer);
function Far31E4(A0, A1: Byte): Byte;
function Far4059(A0: LongInt; A1, A2: Word): Word;
function Far39FF(A0: Word): Word;
function Far3A14(A0: Word): Word;
function Far3A20(A0: Word): Word;
function Far3A35(A0: Word): Word;
function Far3A4A(A0: Word): Word;
function Far3A56(A0: Word): Word;
function Far3A62(A0: Word): Word;
function Far3C82(A0: Word): Word;
function Far41E4(Arg: Word): Word;
function Far41EF(Arg: Word): Word;
function Far4219(Arg: Word): Word;
function Far4518(Arg: Word): Word;
function Far4527(Arg: Word): Word;
function Far4621(Arg: Word): Word;
function Far49DC(A0, A1: LongInt): Byte;
function Far4E68(Arg: Word): Byte;
function Far49E3(A0, A1, A2, A3: LongInt): LongInt;
function Far49EA(A0: LongInt): LongInt;
function Far4AE0(A0: LongInt): LongInt;
function Far4D58(A0, A1: Word; A2: LongInt): Byte;
procedure Far4D05(A0, A1: Byte);
procedure Far54E7(A0, A1: Byte);
function Far4EF8(Arg: Word): Word;
function Far4F3D(Arg: Word): Word;
function Far4F6D(Arg: Word): Word;
function Far5332(Arg: Word): Word;
function Far5341(A0: Word): Pointer;
function Far5379(A0: Word): Pointer;
procedure Far5389(A0: Pointer; A1: Word);
procedure Far5677(A0: Pointer; A1: Word);
procedure Step22(Dir: Byte; P: PFar4);
procedure Store3_22(var P: TThree22; B, C: Byte);
procedure Stub4D19;
procedure Stub517B(P: Word; J, I: Byte);
procedure Swap22(P, Q: PFar4);
function RaiseTerrainVertexWithCost(X, Y: Integer; B: Byte; var L: LongInt): Word;
function LowerTerrainVertexWithCost(X, Y: Integer; B: Byte; var L: LongInt): Word;
function LevelVertexToHeightWithCost(X, Y, W: Integer; B: Byte; var P: LongInt): Word;
function StepVertexTowardHeightWithCost(X, Y, W: Integer; B: Byte; var P: LongInt): Word;
procedure RefreshTerrainTile(X, Y: Byte);
procedure UpdateTerrainSlopesInRect(A0, A1, A2, A3: Byte);
procedure InitializeMapTerrain;
function TryLevelTerrainEdge(Y, X: Integer; Direction, Actor: Byte): Byte;
procedure InitializeMapDataGrids;
procedure ReleaseMapDataGrids;
var
{$IFDEF ENGLISH}
  ModuleHandleWord: Word;
{$ENDIF}
  MapShift22: array[0..107] of Byte;
  G4AEE: Word;
  G4AF0: Word;
  Pad0C54: array[0..27] of Byte;
  G4B0E: Word;
  G4B10: Word;
  Pad0C74: array[0..27] of Byte;
  G4B2E: Word;
  G4B30: Word;
  Pad0C94: array[0..27] of Byte;
  G4B4E: Word;
  G4B50: Word;
  Pad0CB4: array[0..27] of Byte;
  G4B6E: Word;
  G4B70: Word;
  Pad0CD4: array[0..27] of Byte;
  G4B8E: Word;
  G4B90: Word;
  Pad0CF4: array[0..27] of Byte;
  G4BAE: Word;
  G4BB0: Word;
  Pad0D14: array[0..27] of Byte;
  G4BCE: Word;
  G4BD0: Word;
  Pad0D34: array[0..27] of Byte;
  G4BEE: Word;
  G4BF0: Word;
  Pad0D54: array[0..27] of Byte;
  G4C0E: Word;
  G4C10: Word;
  Pad0D74: array[0..27] of Byte;
  G4C2E: Word;
  G4C30: Word;
  Pad0D94: array[0..75] of Byte;
  G4C7E: Word;
  G4C80: Word;
  G4C82: Word;
  G4C84: Word;
  G4C86: Word;
  G4C88: Word;
  G4C8A: Word;
  G4C8C: Word;
  G4C8E: Word;
  G4C90: Word;
  Pad0DF4: array[0..3] of Byte;
  G4C96: Word;
  G4C98: Word;
  Pad0DFC: array[0..3] of Byte;
  G4C9E: Word;
  G4CA0: Word;
  Pad0E04: array[0..3] of Byte;
  G4CA6: Byte;
  Pad0E09: Byte;
  G4CA8: Word;
  G4CAA: Word;
  G4CAC: Word;
  G4CAE: Byte;
  G4CB0: array[0..2, 0..9] of LongInt;
  G4D28: array[3..9] of LongInt;
  G4D44: Word;
  G4D46: Word;
  G4D48: Word;
  G4D4A: Word;
  G4D4C: Word;
  G4D4E: Word;
  L4D48: LongInt absolute G4D48;
  L4D4C: LongInt absolute G4D4C;
  Pad4D50: array[0..145] of Byte;
  G4DE2: array[0..0] of Char;
  Pad4DE3: array[0..143] of Byte;
  AuktionTxt: array[0..22] of Char;
  Pad4E8B: Byte;
  Pad4E8C: array[0..267] of Byte;
  G4F98: array[0..3] of Char;
  Pad4F9C: array[0..243] of Byte;
  TileAnchorA: array[0..481] of Byte;
{$IFDEF ENGLISH}
  UpgradeDirectoryPath: string[144];
{$ENDIF}
  PendingGeneratedMapFileName: string[144];
  SpeechDirectoryPaths: array[0..2] of string[144];
  ShutdownObjects: array[0..8] of TObject;
  Pad54DC: array[0..9] of Byte;
  Tbl54E6: Pointer;
  Pad54EA: array[0..7] of Byte;
  Sel10Board: Pointer;
  Pad54F6: array[0..3] of Byte;
  B54FA: Byte;
  B54FB: Byte;
  W54FC: Word;
  W54FE: Word;
  TerrainHeightMap: PGrid22;
  TerrainBaseKindMap: PGrid22;
  StructureTileKindMap: PGrid22;
  TerrainSlopeKindMap: PGrid22;
  TileVisualVariantMap: PGrid22;
  TileOwnerIdMap: PGrid22;
  TileRatingMap: PGrid22;
  PrimaryActorTileStateMap: PGrid22;
  SecondaryActorTileStateMap: PGrid22;
  CoarseMapValues: PCoarseMapValues;
  TileRegionIdHalfMap: PWords22;
  W552C: Word;
  Pad552E: array[0..1] of Byte;
  ViewportOriginX: Word;
  ViewportOriginXSigned: Integer absolute ViewportOriginX;
  ViewportOriginY: Word;
  ViewportOriginYSigned: Integer absolute ViewportOriginY;
  ViewportParityBias: Word;
  Pad5536: array[0..609] of Byte;
  Pad723E: array[0..2073] of Byte;
  W5FB2: Word;
  W5FB4: Word;
  W5FB6: Word;
  W5FB8: Word;
  W5FBA: Word;
  W5FBC: Word;
  W5FBE: Word;
  B5FBE: Byte absolute W5FBE;
  W5FC0: Word;
  W5FC2: Word;
  Pad5FC4: array[0..9] of Byte;
  W5FCE: Word;
  Pad5FD0: array[0..17] of Byte;
  MainMapCanvasHandle: Word;
  Pad5FE4: array[0..69] of Byte;
  G602A: Pointer;
  G602E: Pointer;
  Pad6032: array[0..15] of Byte;
  P6042: Pointer;
  P6046: Pointer;
  Pad604A: array[0..1] of Byte;
  P604C: Pointer;
  P6050: Pointer;
  B6054: Byte;
  B6055: Byte;
  ActiveMapToolMode: Word;
  Pad6058: array[0..1] of Byte;
  HoveredTileX: Word;
  HoveredTileY: Word;
  W605E: Word;
  Pad6060: array[0..1] of Byte;
  W6062: Word;
  W6064: Word;
  W6066: Word;
  W6068: Word;
  W606A: Word;
  W606C: Word;
  W606E: Word;
  W6070: Word;
  W6072: Word;
  W6074: Word;
  W6076: Word;
  Pad6078: array[0..1] of Byte;
  W607A: Word;
  W607C: Word;
  W607E: Word;
  B6080: Byte;
  B6081: Byte;
  Pad6082: array[0..1] of Byte;
  W6084: Word;
  W6086: Word;
  W6088: Word;
  W608A: Word;
  Pad608C: array[0..1] of Byte;
  W608E: Word;
  G6090: array[0..670] of Byte;
  B632F: Byte;
  MidiVolumeBits: Pointer;
  WaveEffectsVolume: LongInt;
  NewsVolume: LongInt;
  NewsVolumePointerView: Pointer absolute NewsVolume;
  Pad633C: array[0..7] of Byte;
  DragPreviewStartX: Word;
  DragPreviewStartY: Word;
  DragPreviewEndCoordBits: Pointer;
  DragPreviewActiveFlag: Byte;
  Pad634E: array[0..263] of Byte;
  BackgroundFormPtr: Pointer;
  Pad645A: array[0..95] of Byte;
  W64BA: Word;
  W64BC: Word;
  Pad64BE: array[0..0] of Byte;
  G64BF: Byte;
  G64C0: Word;
  Pad64C2: array[0..23] of Byte;
  L64DA: LongInt;
  L64DE: LongInt;
  L64E2: LongInt;
  L64E6: LongInt;
  Pad64EA: array[0..7] of Byte;
  L64F2: LongInt;
  Pad64F6: array[0..31] of Byte;
  BuildMenuFormPtr: Pointer;
  Pad651A: array[0..23] of Byte;
  MainScreenFormPtr: Pointer;
  Pad6536: array[0..3] of Byte;
  G653A: Pointer;
  Pair653A: TPair653A absolute G653A;
  Pad653E: array[0..125] of Byte;
  G65BC: Pointer;
  Pad65C0: array[0..21] of Byte;
  GameCalendar: Pointer;
  FontGlyphColumns: Pointer;
  FontGlyphAdvances: Pointer;
  FontBitmap: Pointer;
  FontCanvasHandle: Word;
  Pad65E8: array[0..19] of Byte;
  InfoBoxFormPtr: Pointer;
  Pad6600: array[0..17] of Byte;
  EndFormPtr: Pointer;
  Pad6616: array[0..9] of Byte;
  CompassFormPtr: PLad22;
  DummyFormPtr: Pointer;
  MonitorFormPtr: Pointer;
  B662C: Byte;
  B662D: Byte;
  B662E: Byte;
  Pad662F: Byte;
  G6630: Pointer;
  G6634: Pointer;
  W6638: Word;
  G663A: Pointer;
  G663E: array[0..2] of Pointer;
  W664A: Word;
  W664C: Word;
  Pad664E: array[0..1] of Byte;
  G6650: Pointer;
  Pad6654: array[0..3] of Byte;
  G6658: Pointer;
  Pad665C: array[0..5] of Byte;
  B6662: Byte;
  B6663: Byte;
  W6664: Word;
  G6666: Pointer;
  Pad666A: array[0..1] of Byte;
  G666C: Pointer;
  Pad6670: array[0..5] of Byte;
  W6676: Word;
  W6678: Word;
  Pad667A: array[0..1] of Byte;
  B667C: Byte;
  B667D: Byte;
  G667E: Pointer;
  G6682: Pointer;
  G6686: Pointer;
  G668A: Pointer;
  G668E: Pointer;
  G6692: Pointer;
  G6696: Pointer;
  G669A: Pointer;
  G669E: Pointer;
  W66A2: Word;
  W66A4: Word;
  W66A6: Word;
  W66A8: Word;
  W66AA: Word;
  W66AC: Word;
  W66AE: Word;
  W66B0: Word;
  W66B2: Word;
  W66B4: Word;
  W66B6: Word;
  W66B8: Word;
  W66BA: Word;
  B66BC: Byte;
  B66BD: Byte;
  B66BE: Byte;
  B66BF: Byte;
  B66C0: Byte;
  B66C1: Byte;
  G66C2: Pointer;
  G66C6: Pointer;
  StartFormPtr: Pointer;
  StartNormalModeCaption: string;
  StartScenarioModeCaption: string;
{$IFDEF ENGLISH}
  StartScenarioDescriptions: array[0..11] of string;
{$ELSE}
  StartScenarioDescriptions: array[0..5] of string;
{$ENDIF}
  StartScenarioModeActive: Byte;
  LoadGameFormPtr: Pointer;
  Pad6ED4: array[0..11] of Byte;
  HighscoreFormPtr: Pointer;
  HighScoreTablePtr: Pointer;
{$IFDEF ENGLISH}
  LegacyHighScoreTablePtr: Pointer;
{$ENDIF}
  SelectedHighScoreCategory: Byte;
  HighScoreCaptionsPtr: Pointer;
{$IFDEF ENGLISH}
  AdditionalHighScoreCaptionsPtr: Pointer;
{$ENDIF}
  EndingFormPtr: Pointer;
  MusicTrackEnabledFlags: array[0..6] of Byte;
  SelectedMusicTrack: Integer;
  SavedMusicPosition: LongInt;
  ScaledMidiVolume: LongInt;
  { Compatibility view of ending/music storage; its first pointer is opaque. }
{$IFDEF ENGLISH}
  EndingMusicStateView: array[0..25] of Byte absolute AdditionalHighScoreCaptionsPtr;
{$ELSE}
  EndingMusicStateView: array[0..25] of Byte absolute HighScoreCaptionsPtr;
{$ENDIF}
  FinanceMenuFormPtr: PFar22L;
  W6F08: Word;
  W6F0A: Word;
  W6F0C: Word;
  W6F0E: Word;
  W6F10: Word;
  W6F12: Word;
  W6F14: Word;
  W6F16: Word;
  W6F18: Word;
  W6F1A: Word;
  W6F1C: Word;
  Pad1786: array[0..5] of Byte;
  G6F24: Pointer;
  G6F28: array[0..7] of Byte;
  Pad6F30: array[0..131] of Byte;
  MenuWindowOffset: Word;
  MenuWindowSelector: array[0..1] of Byte;
  MenuMode: Word;
  MenuTextTablePointer: array[0..3] of Byte;
  MenuSelectedIndex: Word;
  MenuEntriesOffset: Word;
  Pad182E: array[0..1] of Byte;
  MenuLastEntryIndex: Word;
  G6FC6: Pointer;
  W6FCA: Word;
  W6FCC: Word;
  Pad6FCE: array[0..7] of Byte;
  Slots: PObjectSlotViews;
  Table: PTable22;
  Pad717E: array[0..3] of Byte;
  G6FE2: Pointer;
  G6FE6: Word;
  Pad6FE8: array[0..1] of Byte;
  G6FEA: Pointer;
  G6FEE: Word;
  G6FF0: Word;
  Pad6FF2: array[0..1] of Byte;
  HighMark17: Word;
  SortPad17: array[0..3] of Byte;
  W6FFA: Word;
  W6FFC: Word;
  SortCount17: SmallInt;
  SortSlots17: PCell17;
  Pad7004: array[0..59] of Byte;
  W7040: Word;
  W7042: Word;
  Pad7044: array[0..11] of Byte;
  G7050: Word;
  G7052: Word;
  G7054: Byte;
  G7055: Byte;
  G7056: Word;
  G7058: Word;
  G705A: Word;
  G705C: Word;
  G705E: Word;
  G7060: array[0..7] of Word;
  G7070: array[0..7] of Word;
  Pad7080: array[0..69] of Byte;
  AIBuildStateTablePtr: Pointer;
  AITaskStateTablePtr: Pointer;
  AIChosenCategoryTablePtr: Pointer;
  G70D2: Pointer;
  G70D6: Pointer;
  AIChosenBuildingTablePtr: Pointer;
  AIBuildStepStateTablePtr: Pointer;
  Pad70E2: array[0..11] of Byte;
  AIBuildingRulesTablePtr: Pointer;
  AIBuildStateText: string[255];
  G71F2: array[0..17] of Pointer;
  OverviewMapFormPtr: Pointer;
  SwapP22A: TCell22;
  SwapP22B: TCell22;
  TileAnchorB: array[0..259] of Byte;
  G734A: Pointer;
  Pad734E: array[0..19] of Byte;
  BuildingCategoryNamesPtr: Pointer;
  BuildingShortNamesPtr: Pointer;
  BuildingLongNamesPtr: Pointer;
  G736E: Pointer;
  G7372: Pointer;
  { ADDRESS: MAIN 0x00227376 }
  UnresolvedBuffer: Pointer;
  { ADDRESS: MAIN 0x0022737A }
  ContextHints: Pointer;


implementation

uses DATEN, GFX, DATMENU, DARSTELL, HIGHSCOR, SEG15, WASNUN, PAUSE, HELP, ANIM, OBJEKT, UEMAP2;

function Div4_22(A: Byte): SmallInt;
var
  R: SmallInt;
begin
  R := (A + 2) div 4;
  Div4_22 := R;
end;

function Init22(P: PFar4): Boolean;
var
  I: Word;
begin
  Init22 := False;
  for I := 2 to $5DC do
  begin
    P^.Lo := StubRand(249) + 1;
    P^.Hi := StubRand(249) + 1;
    if I >= $5DC then
      Break;
    if Stub45A7(P^.Lo, P^.Hi) < 4 then
    begin
      Init22 := True;
      Break;
    end;
  end;
end;

function Lookup22(Y, X: Word): Word;
var
  R: Word;
label
  Done;
begin
  R := $FFFF;
  if Y < 1 then goto Done;
  if X < 1 then goto Done;
  if Y > 249 then goto Done;
  if X > 249 then goto Done;
  if Stub4786(Y, X) then goto Done;
  R := Stub470C(Y, X);
Done:
  Lookup22 := R;
end;

function Stub45A7(Y, X: Word): Byte;
begin
  Stub45A7 := 0;
end;

function Stub470C(Y, X: Word): Word;
begin
  Stub470C := 0;
end;

function Stub4786(Y, X: Word): Boolean;
begin
  Stub4786 := False;
end;

function StubRand(N: Word): Word;
begin
  StubRand := 1;
end;

procedure Fill22;
var
  I, J: Byte;
begin
  for I := 0 to 250 do
    for J := 0 to 250 do
      Stub517B(0, J, I);
end;

procedure Loop22(N: Word);
var I: Word;
begin
  for I := 1 to N do
    Stub4D19;
end;

function Far4CC(A0, A1: LongInt): Byte;
begin
  Far4CC := 0;
end;

function Far4EC(A0, A1: LongInt): Byte;
begin
  Far4EC := 0;
end;

function Far50C(A0, A1: LongInt): Byte;
begin
  Far50C := 0;
end;

function Far6DF(A0, A1: LongInt): Byte;
begin
  Far6DF := 0;
end;

function Far0F07(A0: Word): PW22;
begin
  Far0F07 := NIL;
end;

function Far0F16(A0: Word): Pointer;
begin
  Far0F16 := NIL;
end;

function Far112E(A0: Word): Pointer;
begin
  Far112E := NIL;
end;

function Far103A(A0, A1: Word): Byte;
begin
  Far103A := 0;
end;

function Far104F(A0, A1: Word; A2: LongInt): Word;
begin
  Far104F := 0;
end;

function Far1087(A0, A1: Word; A2: LongInt): Word;
begin
  Far1087 := 0;
end;

function Far1072(A0, A1: Word; A2: LongInt): Word;
begin
  Far1072 := 0;
end;

function Far172B(A0, A1: Word; A2: LongInt): Word;
begin
  Far172B := 0;
end;

procedure Far113E(A0: Pointer; A1: Word);
begin
end;

procedure Far1159(A0: Pointer; A1: Word);
begin
end;

procedure Far1972(A0: Pointer; A1: Word);
begin
end;

function FarC75(A0, A1: LongInt): Byte;
begin
  FarC75 := 0;
end;

function FarC95(A0, A1: LongInt): Byte;
begin
  FarC95 := 0;
end;

function FarCB5(A0, A1: LongInt): Byte;
begin
  FarCB5 := 0;
end;

function FarE34(A0, A1: LongInt): Byte;
begin
  FarE34 := 0;
end;

function Far1AB3(A0, A1: Word): Boolean;
begin
  Far1AB3 := False;
end;

function Far1AC8(A0, A1: Word; A2: LongInt): Word;
begin
  Far1AC8 := 0;
end;

function Far1AEB(A0, A1: Word; A2: LongInt): Word;
begin
  Far1AEB := 0;
end;

function Far1B00(A0, A1: Word; A2: LongInt): Word;
begin
  Far1B00 := 0;
end;

function Far1ECA(A0, A1: Word; A2: LongInt): Word;
begin
  Far1ECA := 0;
end;

function Far1BFE(A0: Byte): LongInt;
begin
  Far1BFE := 0;
end;

function Far174B(A0, A1: LongInt): Byte;
begin
  Far174B := 0;
end;

function Far176B(A0, A1: LongInt): Byte;
begin
  Far176B := 0;
end;

function Far178B(A0, A1: LongInt): Byte;
begin
  Far178B := 0;
end;

function Far19AF(A0, A1: LongInt): Byte;
begin
  Far19AF := 0;
end;

function Far1981(A0: Word): Pointer;
begin
  Far1981 := NIL;
end;

function Far1C0E(A0: Word): Pointer;
begin
  Far1C0E := NIL;
end;

procedure Far1C1E(A0: Pointer; A1: Word);
begin
end;

procedure Far20A6(A0: Pointer; A1: Word);
begin
end;

function Far20B5(A0: Word): Pointer;
begin
  Far20B5 := NIL;
end;

function Far22B7(A0: Word): Pointer;
begin
  Far22B7 := NIL;
end;

function Far21C3(A0, A1: Word): Byte;
begin
  Far21C3 := 0;
end;

function Far21D8(A0, A1: Word; A2: LongInt): Word;
begin
  Far21D8 := 0;
end;

function Far2210(A0, A1: Word; A2: LongInt): Word;
begin
  Far2210 := 0;
end;

function Far21FB(A0, A1: Word; A2: LongInt): Word;
begin
  Far21FB := 0;
end;

function Far31AB(A0, A1: Word; A2: LongInt): Word;
begin
  Far31AB := 0;
end;

procedure Far22C7(A0: Pointer; A1: Word);
begin
end;

procedure Far29CA(A0: Pointer; A1: Word);
begin
end;

function Far1EEA(A0, A1: LongInt): Byte;
begin
  Far1EEA := 0;
end;

function Far1F0A(A0, A1: LongInt): Byte;
begin
  Far1F0A := 0;
end;

function Far1F2A(A0, A1: LongInt): Byte;
begin
  Far1F2A := 0;
end;

function Far20E3(A0, A1: LongInt): Byte;
begin
  Far20E3 := 0;
end;

function Far29D8(Arg: Word): Pointer;
begin
  Far29D8 := nil;
end;

function Far29E6(Arg: Word): Pointer;
begin
  Far29E6 := nil;
end;

function Far2B7B(Arg: Word): Pointer;
begin
  Far2B7B := nil;
end;

procedure Far2B89(Arg: Word; P: Pointer);
begin
end;

procedure Far2B97(Arg: Word; P: Pointer);
begin
end;

procedure Far37C1(Arg: Word; P: Pointer);
begin
end;

function Far31E4(A0, A1: Byte): Byte;
begin
  Far31E4 := 0;
end;

function Far4059(A0: LongInt; A1, A2: Word): Word;
begin
  Far4059 := 0;
end;

function Far39FF(A0: Word): Word;
begin
  Far39FF := 0;
end;

function Far3A14(A0: Word): Word;
begin
  Far3A14 := 0;
end;

function Far3A20(A0: Word): Word;
begin
  Far3A20 := 0;
end;

function Far3A35(A0: Word): Word;
begin
  Far3A35 := 0;
end;

function Far3A4A(A0: Word): Word;
begin
  Far3A4A := 0;
end;

function Far3A56(A0: Word): Word;
begin
  Far3A56 := 0;
end;

function Far3A62(A0: Word): Word;
begin
  Far3A62 := 0;
end;

function Far3C82(A0: Word): Word;
begin
  Far3C82 := 0;
end;

function Far41E4(Arg: Word): Word;
begin
  Far41E4 := 0;
end;

function Far41EF(Arg: Word): Word;
begin
  Far41EF := 0;
end;

function Far4219(Arg: Word): Word;
begin
  Far4219 := 0;
end;

function Far4518(Arg: Word): Word;
begin
  Far4518 := 0;
end;

function Far4527(Arg: Word): Word;
begin
  Far4527 := 0;
end;

function Far4621(Arg: Word): Word;
begin
  Far4621 := 0;
end;

function Far49DC(A0, A1: LongInt): Byte;
begin
  Far49DC := 0;
end;

function Far4E68(Arg: Word): Byte;
begin
  Far4E68 := 0;
end;

function Far49E3(A0, A1, A2, A3: LongInt): LongInt;
begin
  Far49E3 := 0;
end;

function Far49EA(A0: LongInt): LongInt;
begin
  Far49EA := 0;
end;

function Far4AE0(A0: LongInt): LongInt;
begin
  Far4AE0 := 0;
end;

function Far4D58(A0, A1: Word; A2: LongInt): Byte;
begin
  Far4D58 := 0;
end;

procedure Far4D05(A0, A1: Byte);
begin
end;

procedure Far54E7(A0, A1: Byte);
begin
end;

function Far4EF8(Arg: Word): Word;
begin
  Far4EF8 := 0;
end;

function Far4F3D(Arg: Word): Word;
begin
  Far4F3D := 0;
end;

function Far4F6D(Arg: Word): Word;
begin
  Far4F6D := 0;
end;

function Far5332(Arg: Word): Word;
begin
  Far5332 := 0;
end;

function Far5341(A0: Word): Pointer;
begin
  Far5341 := NIL;
end;

function Far5379(A0: Word): Pointer;
begin
  Far5379 := NIL;
end;

procedure Far5389(A0: Pointer; A1: Word);
begin
end;

procedure Far5677(A0: Pointer; A1: Word);
begin
end;

procedure Step22(Dir: Byte; P: PFar4);
begin
  case Dir of
    0: Inc(P^.Hi);
    1: Inc(P^.Lo);
    2: Dec(P^.Hi);
    3: Dec(P^.Lo);
  end;
end;

procedure Store3_22(var P: TThree22; B, C: Byte);
begin
  P.A := 0;
  P.B := C;
  P.C := B;
end;

procedure Stub4D19;
begin
end;

procedure Stub517B(P: Word; J, I: Byte);
begin
end;

procedure Swap22(P, Q: PFar4);
var T: TFar4;
begin
  T := Q^;
  Q^ := P^;
  P^ := T;
end;

{$F-}
{ ADDRESS: MAIN 0x00160130 }
function RaiseHeightWithinBounds(A0, A1: Integer): Word;
{ ADDRESS: MAIN 0x00160002 }
procedure RaiseHeightRecursive(X, Y: Word);
begin
  Inc(TerrainHeightMap^[X, Y]);
  if TerrainHeightMap^[X, Y] - TerrainHeightMap^[X + 1, Y] = 2 then
    RaiseHeightRecursive(X + 1, Y);
  if TerrainHeightMap^[X, Y] - TerrainHeightMap^[X, Y + 1] = 2 then
    RaiseHeightRecursive(X, Y + 1);
  if TerrainHeightMap^[X, Y] - TerrainHeightMap^[X - 1, Y] = 2 then
    RaiseHeightRecursive(X - 1, Y);
  if TerrainHeightMap^[X, Y] - TerrainHeightMap^[X, Y - 1] = 2 then
    RaiseHeightRecursive(X, Y - 1);
end;

begin
  if (TerrainHeightMap^[A0, A1] < $14) and (TerrainHeightMap^[A0, A1] <= $FA - A0 - 2) and
     (TerrainHeightMap^[A0, A1] <= A1 - 2) and (TerrainHeightMap^[A0, A1] <= A0 - 2) and
     (TerrainHeightMap^[A0, A1] <= $FA - A1 - 2) then
  begin
    RaiseHeightRecursive(A0, A1);
    RaiseHeightWithinBounds := 0;
  end
  else
    RaiseHeightWithinBounds := 1;
end;
{$F+}

{ ADDRESS: MAIN 0x0016069f }
function RaiseTerrainVertexWithCost(X, Y: Integer; B: Byte; var L: LongInt): Word;
var
  Flag: Word;
  PosY: Word;
  PosX: Word;
  Q: PW22;
  V9: Byte;
  VA: Byte;
  VB: Byte;
  VC: Byte;
  o1: Integer;
  o2: Integer;
{$F-}
{ ADDRESS: MAIN 0x001601f0 }
  function IsRaisedTerrainCellQueued(A0, A1: Byte): Byte;
  var
    i: Word;
    Stopped: Byte;
  begin
    i := 1;
    Stopped := 0;
    while (i <= Q^) and (Stopped = 0) do
    begin
      if (PTEntArr(Q)^[i].F0 = A0) and (PTEntArr(Q)^[i].F1 = A1) then
      begin
        IsRaisedTerrainCellQueued := 1;
        Stopped := 1;
      end
      else
        Inc(i);
    end;
    IsRaisedTerrainCellQueued := Stopped;
  end;
{ ADDRESS: MAIN 0x0016025b }
  procedure EnqueueRaisedTerrainCell(A0, A1: Word);
  type
    TQueue = packed record
      Count: Word;
      Entries: array[1..80] of TEnt2;
    end;
    PQueue = ^TQueue;
  begin
    with PQueue(Q)^ do
    begin
      Inc(Count);
      Entries[Count].F0 := A0;
      Entries[Count].F1 := A1;
    end;
  end;
{ ADDRESS: MAIN 0x001603fa }
  procedure PropagateTerrainRaise(A0, A1: Integer);
{ ADDRESS: MAIN 0x00160291 }
  function ValidateRaiseTerrainCell(A0, A1: Integer): Word;
  var
    Flag2: Word;
  begin
    Flag2 := 0;
    if PMask20(G71F2[12])^.Cells[A0, A1] <> $FF then
    begin
      if PMask20(G71F2[12])^.Cells[A0, A1] = $C then
      begin
        PMask20(G71F2[12])^.Cells[A0, A1] := $FF;
        L := L + L64F2;
      end
      else
        Flag2 := 1;
    end;
    if Flag2 = 0 then
      if TerrainBaseKindMap^[A0 + X, A1 + Y] >= $0a then
        if TerrainBaseKindMap^[A0 + X, A1 + Y] < $37 then
          Flag2 := 2;
    if Flag2 = 0 then
      if TerrainBaseKindMap^[A0 + X, A1 + Y] >= $37 then
        Flag2 := $10;
    if Flag2 = 0 then
      if PrimaryActorTileStateMap^[A0 + X, A1 + Y] <> $FF then
        Flag2 := $1c;
    if Flag2 <> 0 then
    begin
      PosX := A0 + X;
      PosY := A1 + Y;
    end;
    ValidateRaiseTerrainCell := Flag2;
  end;
  begin
    if Flag = 0 then
      Flag := ValidateRaiseTerrainCell(A0, A1);
    if Flag = 0 then
      Flag := ValidateRaiseTerrainCell(A0 + 1, A1);
    if Flag = 0 then
      Flag := ValidateRaiseTerrainCell(A0, A1 + 1);
    if Flag = 0 then
      Flag := ValidateRaiseTerrainCell(A0 + 1, A1 + 1);
    if Flag = 0 then
    begin
      Inc(PMask20(G71F2[11])^.Cells[A0, A1]);
      V9 := GFX.MinInt32(V9, X + A0);
      VB := GFX.MinInt32(VB, Y + A1);
      VA := GFX.MaxInt32(VA, X + A0);
      VC := GFX.MaxInt32(VC, Y + A1);
      if PMask20(G71F2[11])^.Cells[A0, A1] = 1 then
      begin
        L := L + L64DA;
        EnqueueRaisedTerrainCell(A0 + X, A1 + Y);
      end
      else
        L := L + L64DE;
      if PMask20(G71F2[11])^.Cells[A0, A1] -
         PMask20(G71F2[11])^.Cells[A0 + 1, A1] = 2 then
        PropagateTerrainRaise(A0 + 1, A1);
      if PMask20(G71F2[11])^.Cells[A0, A1] -
         PMask20(G71F2[11])^.Cells[A0, A1 + 1] = 2 then
        PropagateTerrainRaise(A0, A1 + 1);
      if PMask20(G71F2[11])^.Cells[A0, A1] -
         PMask20(G71F2[11])^.Cells[A0 - 1, A1] = 2 then
        PropagateTerrainRaise(A0 - 1, A1);
      if PMask20(G71F2[11])^.Cells[A0, A1] -
         PMask20(G71F2[11])^.Cells[A0, A1 - 1] = 2 then
        PropagateTerrainRaise(A0, A1 - 1);
    end;
  end;
{$F+}
begin
  GetMem(Q, $A2);
  Q^ := 0;
  PosX := X;
  PosY := Y;
  Flag := 0;
  L := 0;
  if IsValidMapPoint(X, Y) then
  begin
    if TerrainHeightMap^[X, Y] >= $14 then Flag := 4
    else if TerrainHeightMap^[X, Y] > Pred(Pred(250 - X)) then Flag := 5
    else if TerrainHeightMap^[X, Y] > Pred(Pred(Y)) then Flag := 6
    else if TerrainHeightMap^[X, Y] > Pred(Pred(X)) then Flag := 7
    else if TerrainHeightMap^[X, Y] > Pred(Pred(250 - Y)) then Flag := 8
    else
    begin
      GetMem(G71F2[11], $691);
      GetMem(G71F2[12], $691);
      for o1 := -20 to 20 do
        for o2 := -20 to 20 do
          if (X + o1 >= 0) and (X + o1 <= 250) and (Y + o2 >= 0)
             and (Y + o2 <= 250) then
          begin
            PMask20(G71F2[11])^.Cells[o1, o2] := TerrainHeightMap^[X + o1, Y + o2];
            PMask20(G71F2[12])^.Cells[o1, o2] :=
              StructureTileKindMap^[X + o1, Y + o2];
          end
          else
          begin
            PMask20(G71F2[11])^.Cells[o1, o2] := 0;
            PMask20(G71F2[12])^.Cells[o1, o2] := $FF;
          end;
      V9 := X;
      VA := X;
      VB := Y;
      VC := Y;
      PropagateTerrainRaise(0, 0);
      if B = 1 then
        if SEG15.GetActorBalance(B) < L then
          Flag := 14;
      if Flag = 0 then
      begin
        for o1 := Integer(MaxInt32(0, X - 20)) to Integer(MinInt32($FA, X + 20)) do
          for o2 := Integer(MaxInt32(0, Y - 20)) to Integer(MinInt32($FA, Y + 20)) do
          begin
            TerrainHeightMap^[o1, o2] :=
              PMask20(G71F2[11])^.Cells[o1 - X, o2 - Y];
            StructureTileKindMap^[o1, o2] :=
              PMask20(G71F2[12])^.Cells[o1 - X, o2 - Y];
            if TerrainHeightMap^[o1, o2] = 1 then
              if IsRaisedTerrainCellQueued(Byte(o1), Byte(o2)) <> 0 then
                SEG15.UpdateCellRegionMembership(Byte(o1), Byte(o2));
          end;
        UpdateTerrainSlopesInRect(V9, VB, VA, VC);
        RedrawMapBetweenPoints(V9, VB, VA + 1, VC + 1);
        RefreshOverviewMapArea(V9, VB, VA + 1, VC + 1, @UEMAP2.POver23(OverviewMapFormPtr)^);
      end;
      FreeMem(G71F2[11], $691);
      FreeMem(G71F2[12], $691);
    end;
  end
  else
    Flag := 13;
  if Flag <> 0 then
  begin
    SpawnActorAtPosition(PLong22(@PosX)^, $2a);
    PLong22(@W64BA)^ := PLong22(@PosX)^;
  end;
  RaiseTerrainVertexWithCost := Flag;
  FreeMem(Q, $A2);
end;

{$F-}
{ ADDRESS: MAIN 0x00160e0c }
function RaiseTerrainVertexFree(A0, A1: Integer): Word;
var
  Flag: Word;
  Q: PW22;
  M1: Byte;
  M2: Byte;
  M3: Byte;
  M4: Byte;
  o1: Integer;
  o2: Integer;
{ ADDRESS: MAIN 0x00160ace }
  procedure EnqueueFreeRaisedTerrainCell(A0, A1: Word);
  type
    TQueue = packed record
      Count: Word;
      Entries: array[1..80] of TEnt2;
    end;
    PQueue = ^TQueue;
  begin
    with PQueue(Q)^ do
    begin
      Inc(Count);
      Entries[Count].F0 := A0;
      Entries[Count].F1 := A1;
    end;
  end;
{ ADDRESS: MAIN 0x00160ba3 }
  procedure PropagateFreeTerrainRaise(P1, P2: Integer);
{ ADDRESS: MAIN 0x00160b04 }
  function ValidateFreeRaiseTerrainCell(P1, P2: Integer): Word;
  var
    Flag2: Word;
  begin
    Flag2 := 0;
    if PMask20(G71F2[12])^.Cells[P1, P2] = $C then
      PMask20(G71F2[12])^.Cells[P1, P2] := $FF;
    if Flag2 = 0 then
      if (TerrainBaseKindMap^[P1 + A0, P2 + A1] >= $37) and
         (TerrainBaseKindMap^[P1 + A0, P2 + A1] <= $5e) then
        Flag2 := $10;
    ValidateFreeRaiseTerrainCell := Flag2;
  end;
  begin
    if Flag = 0 then
      Flag := ValidateFreeRaiseTerrainCell(P1, P2);
    if Flag = 0 then
      Flag := ValidateFreeRaiseTerrainCell(P1 + 1, P2);
    if Flag = 0 then
      Flag := ValidateFreeRaiseTerrainCell(P1, P2 + 1);
    if Flag = 0 then
      Flag := ValidateFreeRaiseTerrainCell(P1 + 1, P2 + 1);
    if Flag = 0 then
    begin
      Inc(PMask20(G71F2[11])^.Cells[P1, P2]);
      M1 := GFX.MinInt32(M1, A0 + P1);
      M3 := GFX.MinInt32(M3, A1 + P2);
      M2 := GFX.MaxInt32(M2, A0 + P1);
      M4 := GFX.MaxInt32(M4, A1 + P2);
      if PMask20(G71F2[11])^.Cells[P1, P2] = 1 then
        EnqueueFreeRaisedTerrainCell(P1 + A0, P2 + A1);
      if PMask20(G71F2[11])^.Cells[P1, P2] -
         PMask20(G71F2[11])^.Cells[P1 + 1, P2] = 2 then
        PropagateFreeTerrainRaise(P1 + 1, P2);
      if PMask20(G71F2[11])^.Cells[P1, P2] -
         PMask20(G71F2[11])^.Cells[P1, P2 + 1] = 2 then
        PropagateFreeTerrainRaise(P1, P2 + 1);
      if PMask20(G71F2[11])^.Cells[P1, P2] -
         PMask20(G71F2[11])^.Cells[P1 - 1, P2] = 2 then
        PropagateFreeTerrainRaise(P1 - 1, P2);
      if PMask20(G71F2[11])^.Cells[P1, P2] -
         PMask20(G71F2[11])^.Cells[P1, P2 - 1] = 2 then
        PropagateFreeTerrainRaise(P1, P2 - 1);
    end;
  end;
begin
  GetMem(Q, $A2);
  Q^ := 0;
  Flag := 0;
  if GFX.IsValidMapPoint(A0, A1) then
  begin
    if TerrainHeightMap^[A0, A1] >= $14 then Flag := 4
    else if TerrainHeightMap^[A0, A1] > Pred(Pred(250 - A0)) then Flag := 5
    else if TerrainHeightMap^[A0, A1] > Pred(Pred(A1)) then Flag := 6
    else if TerrainHeightMap^[A0, A1] > Pred(Pred(A0)) then Flag := 7
    else if TerrainHeightMap^[A0, A1] > Pred(Pred(250 - A1)) then Flag := 8
    else
    begin
      GetMem(G71F2[11], $691);
      GetMem(G71F2[12], $691);
      for o1 := -20 to 20 do
        for o2 := -20 to 20 do
          if (A0 + o1 >= 0) and (A0 + o1 <= 250) and (A1 + o2 >= 0)
             and (A1 + o2 <= 250) then
          begin
            PMask20(G71F2[11])^.Cells[o1, o2] := TerrainHeightMap^[A0 + o1, A1 + o2];
            PMask20(G71F2[12])^.Cells[o1, o2] :=
              StructureTileKindMap^[A0 + o1, A1 + o2];
          end
          else
          begin
            PMask20(G71F2[11])^.Cells[o1, o2] := 0;
            PMask20(G71F2[12])^.Cells[o1, o2] := $FF;
          end;
      M1 := A0;
      M2 := A0;
      M3 := A1;
      M4 := A1;
      PropagateFreeTerrainRaise(0, 0);
      if Flag = 0 then
      begin
        for o1 := Integer(GFX.MaxInt32(0, A0 - 20)) to Integer(GFX.MinInt32($FA, A0 + 20)) do
          for o2 := Integer(GFX.MaxInt32(0, A1 - 20)) to Integer(GFX.MinInt32($FA, A1 + 20)) do
          begin
            TerrainHeightMap^[o1, o2] :=
              PMask20(G71F2[11])^.Cells[o1 - A0, o2 - A1];
            StructureTileKindMap^[o1, o2] :=
              PMask20(G71F2[12])^.Cells[o1 - A0, o2 - A1];
          end;
        UpdateTerrainSlopesInRect(M1, M3, M2, M4);
      end;
      FreeMem(G71F2[11], $691);
      FreeMem(G71F2[12], $691);
    end;
  end
  else
    Flag := 13;
  RaiseTerrainVertexFree := Flag;
  FreeMem(Q, $A2);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00161290 }
function LowerHeightAboveZero(A0, A1: Word): Word;
{ ADDRESS: MAIN 0x00161162 }
procedure LowerHeightRecursive(X, Y: Word);
begin
  Dec(TerrainHeightMap^[X, Y]);
  if TerrainHeightMap^[X + 1, Y] - TerrainHeightMap^[X, Y] = 2 then
    LowerHeightRecursive(X + 1, Y);
  if TerrainHeightMap^[X, Y + 1] - TerrainHeightMap^[X, Y] = 2 then
    LowerHeightRecursive(X, Y + 1);
  if TerrainHeightMap^[X - 1, Y] - TerrainHeightMap^[X, Y] = 2 then
    LowerHeightRecursive(X - 1, Y);
  if TerrainHeightMap^[X, Y - 1] - TerrainHeightMap^[X, Y] = 2 then
    LowerHeightRecursive(X, Y - 1);
end;

begin
  if TerrainHeightMap^[A0, A1] > 0 then
  begin
    LowerHeightRecursive(A0, A1);
    LowerHeightAboveZero := 0;
  end
  else
    LowerHeightAboveZero := 1;
end;
{$F+}

{ ADDRESS: MAIN 0x00161907 }
function LowerTerrainVertexWithCost(X, Y: Integer; B: Byte; var L: LongInt): Word;
type PLong22 = ^LongInt;
var
  Flag: Word;
  PosY: Word;
  PosX: Word;
  L9: Byte;
  LA: Byte;
  LB: Byte;
  LC: Byte;
  o1: Integer;
  o2: Integer;
{$F-}
{ ADDRESS: MAIN 0x001612c7 }
  procedure PropagateTerrainLower(dx, dy: Integer);
  begin
    if PMask20(G71F2[12])^.Cells[dx, dy] <> $FF then
    begin
      if PMask20(G71F2[12])^.Cells[dx, dy] = $C then
      begin
        PMask20(G71F2[12])^.Cells[dx, dy] := $FF;
        L := L + L64F2;
      end
      else
      begin
        Flag := 1;
        PosX := dx + X;
        PosY := dy + Y;
      end;
    end;
    if PMask20(G71F2[12])^.Cells[dx + 1, dy] <> $FF then
    begin
      if PMask20(G71F2[12])^.Cells[dx + 1, dy] = $C then
      begin
        PMask20(G71F2[12])^.Cells[dx + 1, dy] := $FF;
        L := L + L64F2;
      end
      else
      begin
        Flag := 1;
        PosX := dx + X + 1;
        PosY := dy + Y;
      end;
    end;
    if PMask20(G71F2[12])^.Cells[dx, dy + 1] <> $FF then
    begin
      if PMask20(G71F2[12])^.Cells[dx, dy + 1] = $C then
      begin
        PMask20(G71F2[12])^.Cells[dx, dy + 1] := $FF;
        L := L + L64F2;
      end
      else
      begin
        Flag := 1;
        PosX := dx + X;
        PosY := dy + Y + 1;
      end;
    end;
    if PMask20(G71F2[12])^.Cells[dx + 1, dy + 1] <> $FF then
    begin
      if PMask20(G71F2[12])^.Cells[dx + 1, dy + 1] = $C then
      begin
        PMask20(G71F2[12])^.Cells[dx + 1, dy + 1] := $FF;
        L := L + L64F2;
      end
      else
      begin
        Flag := 1;
        PosX := dx + X + 1;
        PosY := dy + Y + 1;
      end;
    end;
    if Flag = 0 then
    begin
      if TerrainBaseKindMap^[dx + X, dy + Y] >= 10 then
      begin
        if TerrainBaseKindMap^[dx + X, dy + Y] >= 55 then Flag := 16
        else Flag := 2;
        PosX := dx + X;
        PosY := dy + Y;
      end
      else if TerrainBaseKindMap^[dx + X + 1, dy + Y] >= 10 then
      begin
        if TerrainBaseKindMap^[dx + X + 1, dy + Y] >= 55 then Flag := 16
        else Flag := 2;
        PosX := dx + X + 1;
        PosY := dy + Y;
      end
      else if TerrainBaseKindMap^[dx + X, dy + Y + 1] >= 10 then
      begin
        if TerrainBaseKindMap^[dx + X, dy + Y + 1] >= 55 then Flag := 16
        else Flag := 2;
        PosX := dx + X;
        PosY := dy + Y + 1;
      end
      else if TerrainBaseKindMap^[dx + X + 1, dy + Y + 1] >= 10 then
      begin
        if TerrainBaseKindMap^[dx + X + 1, dy + Y + 1] >= 55 then Flag := 16
        else Flag := 2;
        PosX := dx + X + 1;
        PosY := dy + Y + 1;
      end;
    end;
    if Flag = 0 then
    begin
      Dec(PMask20(G71F2[11])^.Cells[dx, dy]);
      L9 := GFX.MinInt32(L9, X + dx);
      LB := GFX.MinInt32(LB, Y + dy);
      LA := GFX.MaxInt32(LA, X + dx);
      LC := GFX.MaxInt32(LC, Y + dy);
      if PMask20(G71F2[11])^.Cells[dx, dy] = 0 then
        L := L + L64E2
      else
        L := L + L64E6;
      if PMask20(G71F2[11])^.Cells[dx + 1, dy] -
         PMask20(G71F2[11])^.Cells[dx, dy] = 2 then
        PropagateTerrainLower(dx + 1, dy);
      if PMask20(G71F2[11])^.Cells[dx, dy + 1] -
         PMask20(G71F2[11])^.Cells[dx, dy] = 2 then
        PropagateTerrainLower(dx, dy + 1);
      if PMask20(G71F2[11])^.Cells[dx - 1, dy] -
         PMask20(G71F2[11])^.Cells[dx, dy] = 2 then
        PropagateTerrainLower(dx - 1, dy);
      if PMask20(G71F2[11])^.Cells[dx, dy - 1] -
         PMask20(G71F2[11])^.Cells[dx, dy] = 2 then
        PropagateTerrainLower(dx, dy - 1);
    end;
  end;
{$F+}
begin
  PosX := X;
  PosY := Y;
  Flag := 0;
  L := 0;
  if (X >= 0) and (X <= 250) and (Y >= 0) and (Y <= 250) then
  begin
    if TerrainHeightMap^[X, Y] <= 0 then
      Flag := 3
    else
    begin
      GetMem(G71F2[11], $691);
      GetMem(G71F2[12], $691);
      for o1 := -20 to 20 do
        for o2 := -20 to 20 do
          if GFX.IsValidMapPoint(X + o1, Y + o2) then
          begin
            PMask20(G71F2[11])^.Cells[o1, o2] := TerrainHeightMap^[X + o1, Y + o2];
            PMask20(G71F2[12])^.Cells[o1, o2] :=
              StructureTileKindMap^[X + o1, Y + o2];
          end
          else
          begin
            PMask20(G71F2[11])^.Cells[o1, o2] := 0;
            PMask20(G71F2[12])^.Cells[o1, o2] := $FF;
          end;
      L9 := X;
      LA := X;
      LB := Y;
      LC := Y;
      PropagateTerrainLower(0, 0);
      if B = 1 then
        if SEG15.GetActorBalance(B) < L then
          Flag := 14;
      if Flag = 0 then
      begin
        for o1 := Integer(GFX.MaxInt32(0, X - 20)) to
                  Integer(GFX.MinInt32($FA, X + 20)) do
          for o2 := Integer(GFX.MaxInt32(0, Y - 20)) to
                    Integer(GFX.MinInt32($FA, Y + 20)) do
          begin
            TerrainHeightMap^[o1, o2] :=
              PMask20(G71F2[11])^.Cells[o1 - X, o2 - Y];
            StructureTileKindMap^[o1, o2] :=
              PMask20(G71F2[12])^.Cells[o1 - X, o2 - Y];
          end;
        UpdateTerrainSlopesInRect(L9, LB, LA, LC);
        RedrawMapBetweenPoints(L9, LB, LA + 1, LC + 1);
        RefreshOverviewMapArea(L9, LB, LA + 1, LC + 1, @UEMAP2.POver23(OverviewMapFormPtr)^);
        if TerrainHeightMap^[X, Y] = 0 then
          RemoveCellFromRegion(Byte(X), Byte(Y));
      end;
      FreeMem(G71F2[11], $691);
      FreeMem(G71F2[12], $691);
    end;
  end
  else
    Flag := 3;
  if Flag <> 0 then
  begin
    SpawnActorAtPosition(PLong22(@PosX)^, $2a);
    PLong22(@W64BA)^ := PLong22(@PosX)^;
  end;
  LowerTerrainVertexWithCost := Flag;
end;

{$F-}
{ ADDRESS: MAIN 0x00162053 }
function LowerTerrainVertexFree(A0, A1: Integer): Word;
var
  Flag: Word;
  N1: Byte;
  N2: Byte;
  N3: Byte;
  N4: Byte;
  o1: Integer;
  o2: Integer;
{ ADDRESS: MAIN 0x00161c54 }
  procedure PropagateFreeTerrainLower(P1, P2: Integer);
  begin
    if PMask20(G71F2[12])^.Cells[P1, P2] = $C then
      PMask20(G71F2[12])^.Cells[P1, P2] := $FF;
    if PMask20(G71F2[12])^.Cells[P1 + 1, P2] = $C then
      PMask20(G71F2[12])^.Cells[P1 + 1, P2] := $FF;
    if PMask20(G71F2[12])^.Cells[P1, P2 + 1] = $C then
      PMask20(G71F2[12])^.Cells[P1, P2 + 1] := $FF;
    if PMask20(G71F2[12])^.Cells[P1 + 1, P2 + 1] = $C then
      PMask20(G71F2[12])^.Cells[P1 + 1, P2 + 1] := $FF;
    if Flag = 0 then
      if (TerrainBaseKindMap^[P1 + A0, P2 + A1] >= $37) and
         (TerrainBaseKindMap^[P1 + A0, P2 + A1] <= $5e) then
        Flag := $10;
    if Flag = 0 then
      if (TerrainBaseKindMap^[P1 + A0 + 1, P2 + A1] >= $37) and
         (TerrainBaseKindMap^[P1 + A0 + 1, P2 + A1] <= $5e) then
        Flag := $10;
    if Flag = 0 then
      if (TerrainBaseKindMap^[P1 + A0, P2 + A1 + 1] >= $37) and
         (TerrainBaseKindMap^[P1 + A0, P2 + A1 + 1] <= $5e) then
        Flag := $10;
    if Flag = 0 then
      if (TerrainBaseKindMap^[P1 + A0 + 1, P2 + A1 + 1] >= $37) and
         (TerrainBaseKindMap^[P1 + A0 + 1, P2 + A1 + 1] <= $5e) then
        Flag := $10;
    if Flag = 0 then
    begin
      Dec(PMask20(G71F2[11])^.Cells[P1, P2]);
      N1 := GFX.MinInt32(N1, A0 + P1);
      N3 := GFX.MinInt32(N3, A1 + P2);
      N2 := GFX.MaxInt32(N2, A0 + P1);
      N4 := GFX.MaxInt32(N4, A1 + P2);
      if PMask20(G71F2[11])^.Cells[P1 + 1, P2] -
         PMask20(G71F2[11])^.Cells[P1, P2] = 2 then
        PropagateFreeTerrainLower(P1 + 1, P2);
      if PMask20(G71F2[11])^.Cells[P1, P2 + 1] -
         PMask20(G71F2[11])^.Cells[P1, P2] = 2 then
        PropagateFreeTerrainLower(P1, P2 + 1);
      if PMask20(G71F2[11])^.Cells[P1 - 1, P2] -
         PMask20(G71F2[11])^.Cells[P1, P2] = 2 then
        PropagateFreeTerrainLower(P1 - 1, P2);
      if PMask20(G71F2[11])^.Cells[P1, P2 - 1] -
         PMask20(G71F2[11])^.Cells[P1, P2] = 2 then
        PropagateFreeTerrainLower(P1, P2 - 1);
    end;
  end;
begin
  Flag := 0;
  if (A0 >= 0) and (A0 <= 250) and (A1 >= 0) and (A1 <= 250) then
  begin
    if TerrainHeightMap^[A0, A1] <= 0 then
      Flag := 3
    else
    begin
      GetMem(G71F2[11], $691);
      GetMem(G71F2[12], $691);
      for o1 := -20 to 20 do
        for o2 := -20 to 20 do
          if GFX.IsValidMapPoint(A0 + o1, A1 + o2) then
          begin
            PMask20(G71F2[11])^.Cells[o1, o2] := TerrainHeightMap^[A0 + o1, A1 + o2];
            PMask20(G71F2[12])^.Cells[o1, o2] :=
              StructureTileKindMap^[A0 + o1, A1 + o2];
          end
          else
          begin
            PMask20(G71F2[11])^.Cells[o1, o2] := 0;
            PMask20(G71F2[12])^.Cells[o1, o2] := $FF;
          end;
      N1 := A0;
      N2 := A0;
      N3 := A1;
      N4 := A1;
      PropagateFreeTerrainLower(0, 0);
      if Flag = 0 then
      begin
        for o1 := Integer(GFX.MaxInt32(0, A0 - 20)) to Integer(GFX.MinInt32($FA, A0 + 20)) do
          for o2 := Integer(GFX.MaxInt32(0, A1 - 20)) to Integer(GFX.MinInt32($FA, A1 + 20)) do
          begin
            TerrainHeightMap^[o1, o2] :=
              PMask20(G71F2[11])^.Cells[o1 - A0, o2 - A1];
            StructureTileKindMap^[o1, o2] :=
              PMask20(G71F2[12])^.Cells[o1 - A0, o2 - A1];
          end;
        UpdateTerrainSlopesInRect(N1, N3, N2, N4);
      end;
      FreeMem(G71F2[11], $691);
      FreeMem(G71F2[12], $691);
    end;
  end
  else
    Flag := 3;
  LowerTerrainVertexFree := Flag;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001629c0 }
procedure RebuildLandRegions;
var
  Count: Word;
  S1: Pointer;
  S2: Pointer;
  S3: Pointer;
  J: Byte;
  I: Byte;
{ ADDRESS: MAIN 0x001623c3 }
procedure FloodFillLandRegion(A1, A2: Byte);
label LoopTop;
var
  Flag: Byte;
  Code: Byte;
  Row: Byte;
  Col: Byte;
  Counter: Word;
  Temp: Byte;
  { Nested helpers: discovery entries 22:0x239A / 22DD / 233B,
    pushed-BP static-link protocol (round 675). This whole procedure is the
    middle frame of RebuildLandRegions (round 680): Count and S1..S3 resolve through
    the static link instead of a parameter. }
{ ADDRESS: MAIN 0x001622dd }
  procedure PushState(N: Byte);
  begin
    PBytes22(S1)^[Counter] := Col;
    PBytes22(S2)^[Counter] := Row;
    PBytes22(S3)^[Counter] := N;
    Inc(Counter);
  end;
{ ADDRESS: MAIN 0x0016233b }
  procedure PopState;
  begin
    Dec(Counter);
    Col := PBytes22(S1)^[Counter];
    Row := PBytes22(S2)^[Counter];
    Code := PBytes22(S3)^[Counter];
  end;
{ ADDRESS: MAIN 0x0016239a }
  procedure SetCell(First, Second: Byte);
  begin
    Col := First;
    Row := Second;
    Code := 0;
  end;

begin
  Counter := 0;
  Flag := 0;
  SetCell(Byte(A1), Byte(A2));
LoopTop:
  if Flag <> 0 then
    Exit;
  Temp := Code;
  case Temp of
    0:
      begin
        TileRegionIdHalfMap^[Col div 2, Row] := Count;
        Code := 1;
      end;
    1:
      if Col mod 2 = 0 then
      begin
        if (TerrainHeightMap^[Col, Row - 1] > 0) and (TileRegionIdHalfMap^[Col div 2, Row - 1] = $FFFF) then
        begin
          PushState(2);
          SetCell(Col, Row - 1);
        end
        else if (TerrainHeightMap^[Col + 1, Row] > 0) and (TerrainHeightMap^[Col + 1, Row - 1] > 0)
          and (TileRegionIdHalfMap^[Col div 2, Row - 1] = $FFFF) then
        begin
          PushState(2);
          SetCell(Col + 1, Row - 1);
        end
        else
          Code := 2;
      end
      else
      begin
        if (TerrainHeightMap^[Col, Row - 1] > 0) and (TileRegionIdHalfMap^[Col div 2, Row - 1] = $FFFF) then
        begin
          PushState(2);
          SetCell(Col, Row - 1);
        end
        else if (TerrainHeightMap^[Col - 1, Row] > 0) and (TerrainHeightMap^[Col - 1, Row - 1] > 0)
          and (TileRegionIdHalfMap^[Col div 2, Row - 1] = $FFFF) then
        begin
          PushState(2);
          SetCell(Col - 1, Row - 1);
        end
        else
          Code := 2;
      end;
    2:
      if Col mod 2 = 0 then
      begin
        if (TerrainHeightMap^[Col, Row + 1] > 0) and (TileRegionIdHalfMap^[Col div 2, Row + 1] = $FFFF) then
        begin
          PushState(3);
          SetCell(Col, Row + 1);
        end
        else if (TerrainHeightMap^[Col + 1, Row] > 0) and (TerrainHeightMap^[Col + 1, Row + 1] > 0)
          and (TileRegionIdHalfMap^[Col div 2, Row + 1] = $FFFF) then
        begin
          PushState(3);
          SetCell(Col + 1, Row + 1);
        end
        else
          Code := 3;
      end
      else
      begin
        if (TerrainHeightMap^[Col, Row + 1] > 0) and (TileRegionIdHalfMap^[Col div 2, Row + 1] = $FFFF) then
        begin
          PushState(3);
          SetCell(Col, Row + 1);
        end
        else if (TerrainHeightMap^[Col - 1, Row] > 0) and (TerrainHeightMap^[Col - 1, Row + 1] > 0)
          and (TileRegionIdHalfMap^[Col div 2, Row + 1] = $FFFF) then
        begin
          PushState(3);
          SetCell(Col - 1, Row + 1);
        end
        else
          Code := 3;
      end;
    3:
      if Col mod 2 = 0 then
      begin
        if (TerrainHeightMap^[Col - 1, Row] > 0) and (TileRegionIdHalfMap^[Col div 2 - 1, Row] = $FFFF) then
        begin
          PushState(4);
          SetCell(Col - 1, Row);
        end
        else
          Code := 4;
      end
      else
      begin
        if (TerrainHeightMap^[Col - 1, Row] > 0) and (TerrainHeightMap^[Col - 2, Row] > 0)
          and (TileRegionIdHalfMap^[Col div 2 - 1, Row] = $FFFF) then
        begin
          PushState(4);
          SetCell(Col - 2, Row);
        end
        else
          Code := 4;
      end;
    4:
      if Col mod 2 = 0 then
      begin
        if (TerrainHeightMap^[Col + 1, Row] > 0) and (TerrainHeightMap^[Col + 2, Row] > 0)
          and (TileRegionIdHalfMap^[Col div 2 + 1, Row] = $FFFF) then
        begin
          PushState(5);
          SetCell(Col + 2, Row);
        end
        else
          Code := 5;
      end
      else
      begin
        if (TerrainHeightMap^[Col + 1, Row] > 0) and (TileRegionIdHalfMap^[Col div 2 + 1, Row] = $FFFF) then
        begin
          PushState(5);
          SetCell(Col + 1, Row);
        end
        else
          Code := 5;
      end;
    5:
      if Counter = 0 then
        Flag := 1
      else
        PopState;
  end;
  goto LoopTop;
end;
begin
  GetMem(S1, $88B9);
  GetMem(S2, $88B9);
  GetMem(S3, $88B9);
  Count := 1;
  for I := 0 to 250 do
    for J := 0 to 125 do
      TileRegionIdHalfMap^[J, I] := $FFFF;
  for I := 0 to 250 do
    for J := 0 to 250 do
      if J mod 2 = 0 then
      begin
        if (TerrainHeightMap^[J, I] = 0) and (TileRegionIdHalfMap^[J div 2, I] = $FFFF) then
          TileRegionIdHalfMap^[J div 2, I] := 0;
        if (TerrainHeightMap^[J, I] > 0) and (TileRegionIdHalfMap^[J div 2, I] = $FFFF) then
        begin
          FloodFillLandRegion(J, I);
          Inc(Count);
        end;
      end
      else if (TerrainHeightMap^[J, I] > 0) and (TileRegionIdHalfMap^[J div 2, I] = 0) then
      begin
        FloodFillLandRegion(J, I);
        Inc(Count);
      end;
  W552C := Count - 1;
  FreeMem(S1, $88B9);
  FreeMem(S2, $88B9);
  FreeMem(S3, $88B9);
end;
{$F+}

{ ADDRESS: MAIN 0x00162b9b }
function LevelVertexToHeightWithCost(X, Y, W: Integer; B: Byte; var P: LongInt): Word;
var
  Flag: Word;
  L: LongInt;
begin
  P := 0;
  if (X > 0) and (Y > 0) and (X < 250) and (Y < 250) then
  begin
    Flag := 0;
    while (TerrainHeightMap^[X, Y] < W) and (Flag = 0) do
    begin
      Flag := RaiseTerrainVertexWithCost(X, Y, B, L);
      P := P + L;
    end;
    while (TerrainHeightMap^[X, Y] > W) and (Flag = 0) do
    begin
      Flag := LowerTerrainVertexWithCost(X, Y, B, L);
      P := P + L;
    end;
  end;
  LevelVertexToHeightWithCost := Flag;
end;

{ ADDRESS: MAIN 0x00162c83 }
function StepVertexTowardHeightWithCost(X, Y, W: Integer; B: Byte; var P: LongInt): Word;
var
  Flag: Word;
  L: LongInt;
begin
  P := 0;
  if (X > 0) and (Y > 0) and (X < 250) and (Y < 250) then
  begin
    Flag := 0;
    if (TerrainHeightMap^[X, Y] < W) and (Flag = 0) then
    begin
      Flag := RaiseTerrainVertexWithCost(X, Y, B, L);
      P := P + L;
    end
    else if (TerrainHeightMap^[X, Y] > W) and (Flag = 0) then
    begin
      Flag := LowerTerrainVertexWithCost(X, Y, B, L);
      P := P + L;
    end;
  end
  else
    Flag := 22;
  StepVertexTowardHeightWithCost := Flag;
end;

{$F-}
{ ADDRESS: MAIN 0x00162d70 }
function LevelVertexToHeightFree(X, Y, W: Integer): Word;
var
  Flag: Word;
begin
  Flag := 0;
  if (X > 0) and (Y > 0) and (X < 250) and (Y < 250) then
  begin
    while (TerrainHeightMap^[X, Y] < W) and (Flag = 0) do
      Flag := RaiseTerrainVertexFree(X, Y);
    while (TerrainHeightMap^[X, Y] > W) and (Flag = 0) do
      Flag := LowerTerrainVertexFree(X, Y);
  end
  else
    Flag := 22;
  LevelVertexToHeightFree := Flag;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00162e03 }
function LevelCellCornersToHeight(Y, X, W: Integer): Word;
var
  Flag: Word;
begin
  Flag := 0;
  Flag := LevelVertexToHeightFree(X, Y, W);
  if Flag = 0 then
    Flag := LevelVertexToHeightFree(X - 1, Y, W);
  if Flag = 0 then
    Flag := LevelVertexToHeightFree(X, Y - 1, W);
  if Flag = 0 then
    Flag := LevelVertexToHeightFree(X - 1, Y - 1, W);
  LevelCellCornersToHeight := Flag;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00162e6f }
function SetDirectionalCellSlope(Y, X: Integer; Cell, B: Byte): Word;
var
  R: Word;
begin
  R := 0;
  case B of
    0:
      begin
        R := LevelVertexToHeightFree(X, Y, Cell - 1);
        if R = 0 then
          R := LevelVertexToHeightFree(X - 1, Y, Cell - 1);
        if R = 0 then
          R := LevelVertexToHeightFree(X, Y - 1, Cell);
        if R = 0 then
          R := LevelVertexToHeightFree(X - 1, Y - 1, Cell);
      end;
    1:
      begin
        R := LevelVertexToHeightFree(X, Y, Cell - 1);
        if R = 0 then
          R := LevelVertexToHeightFree(X - 1, Y, Cell);
        if R = 0 then
          R := LevelVertexToHeightFree(X, Y - 1, Cell - 1);
        if R = 0 then
          R := LevelVertexToHeightFree(X - 1, Y - 1, Cell);
      end;
    2:
      begin
        R := LevelVertexToHeightFree(X, Y, Cell);
        if R = 0 then
          R := LevelVertexToHeightFree(X - 1, Y, Cell);
        if R = 0 then
          R := LevelVertexToHeightFree(X, Y - 1, Cell - 1);
        if R = 0 then
          R := LevelVertexToHeightFree(X - 1, Y - 1, Cell - 1);
      end;
    3:
      begin
        R := LevelVertexToHeightFree(X, Y, Cell);
        if R = 0 then
          R := LevelVertexToHeightFree(X - 1, Y, Cell - 1);
        if R = 0 then
          R := LevelVertexToHeightFree(X, Y - 1, Cell);
        if R = 0 then
          R := LevelVertexToHeightFree(X - 1, Y - 1, Cell - 1);
      end;
  end;
  SetDirectionalCellSlope := R;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00163030 }
procedure ResetMapLayers;
var
  Col, Row: Byte;
begin
  for Row := 0 to 250 do
  begin
    for Col := 0 to 250 do
    begin
      TerrainHeightMap^[Col, Row] := 0;
      TerrainSlopeKindMap^[Col, Row] := $10;
      StructureTileKindMap^[Col, Row] := $ff;
      TerrainBaseKindMap^[Col, Row] := 2;
      TileVisualVariantMap^[Col, Row] := 0;
      TileOwnerIdMap^[Col, Row] := 0;
      TileRatingMap^[Col, Row] := 0;
    end;
  end;
  for Row := 0 to 250 do
    for Col := 0 to 125 do
      TileRegionIdHalfMap^[Col, Row] := 0;
  W552C := 0;
  for Row := 0 to 125 do
    for Col := 0 to 125 do
      CoarseMapValues^[Col, Row] := $7f;
end;
{$F+}

{ ADDRESS: MAIN 0x00163199 }
procedure RefreshTerrainTile(X, Y: Byte);
begin
  if GFX.IsValidMapPoint(X, Y) then
  begin
    if StructureTileKindMap^[X, Y] = $FF then
    begin
      case GetMinCellHeight(X, Y) of
        0: TerrainBaseKindMap^[X, Y] := 2;
        1:
          if GetMaxCellHeight(X, Y) >= 3 then
          begin
            TerrainBaseKindMap^[X, Y] := 4;
            TileVisualVariantMap^[X, Y] := 1;
          end
          else
            TerrainBaseKindMap^[X, Y] := 0;
        2:
          if GetMaxCellHeight(X, Y) >= 3 then
          begin
            TerrainBaseKindMap^[X, Y] := 4;
            TileVisualVariantMap^[X, Y] := 0;
          end
          else
            TerrainBaseKindMap^[X, Y] := 0;
      else
        TerrainBaseKindMap^[X, Y] := 1;
      end;
      if TerrainBaseKindMap^[X, Y] <> 4 then
      begin
        if TileVisualVariantMap^[X, Y] >=
          Integer(PFar4Arr22(Tbl54E6)^[G1202[TerrainBaseKindMap^[X, Y]] + TerrainSlopeKindMap^[X, Y]].Lo) then
          TileVisualVariantMap^[X, Y] := 0;
      end;
    end;
  end;
end;

{ ADDRESS: MAIN 0x001633bc }
procedure UpdateTerrainSlopesInRect(A0, A1, A2, A3: Byte);
var
  N: Byte;
  v2: Integer;
  v1: Integer;
begin
    for v1 := A1 to A3 + 1 do
    begin
        for v2 := A0 to A2 + 1 do
        begin
          N := 0;
          while not ((TerrainHeightMap^[v2, v1] + G1226[N][0] = TerrainHeightMap^[v2, v1 - 1]) and
            (TerrainHeightMap^[v2, v1] + G1226[N][1] = TerrainHeightMap^[v2 - 1, v1 - 1]) and
            (TerrainHeightMap^[v2, v1] + G1226[N][2] = TerrainHeightMap^[v2 - 1, v1])) and (N <= $12) do
            Inc(N);
          if N > $12 then
            TerrainSlopeKindMap^[v2, v1] := N
          else
            TerrainSlopeKindMap^[v2, v1] := N;
          if TerrainBaseKindMap^[v2, v1] < $0a then
            RefreshTerrainTile(Byte(v2), Byte(v1));
        end;
    end;
end;

{$F-}
{ ADDRESS: MAIN 0x0016354c }
procedure UpdateAllTerrainSlopes;
var
  N: Byte;
  v2: Byte;
  v1: Byte;
begin
  for v1 := 1 to $f9 do
    for v2 := 1 to $f9 do
      if GetMaxCellHeight(v2, v1) = 0 then
      begin
        TerrainSlopeKindMap^[v2, v1] := $10;
        TerrainBaseKindMap^[v2, v1] := 2;
      end
      else
      begin
        N := 0;
          while not ((TerrainHeightMap^[v2, v1] + G1226[N][0] = TerrainHeightMap^[v2, v1 - 1]) and
            (TerrainHeightMap^[v2, v1] + G1226[N][1] = TerrainHeightMap^[v2 - 1, v1 - 1]) and
            (TerrainHeightMap^[v2, v1] + G1226[N][2] = TerrainHeightMap^[v2 - 1, v1])) and (N <= $12) do
            Inc(N);
        if N > $12 then
          TerrainSlopeKindMap^[v2, v1] := N
        else
          TerrainSlopeKindMap^[v2, v1] := N;
        RefreshTerrainTile(v2, v1);
      end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0016371e }
procedure SwapMapCells(var A, B: TCell22);
var
  Temp: TCell22;
begin
  Temp := A;
  A := B;
  B := Temp;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00163904 }
procedure RaiseRandomTerrainPolygon(A0, A1, A2: Integer);
type
  TPointI = packed record X, Y: Integer; end;
var
  C1: TPointI;
  C2: TPointI;
  C3: TPointI;
  C4: TPointI;
  Min: Integer;
  Bottom: Integer;
  v: Integer;
  x: Integer;
{ ADDRESS: MAIN 0x0016375a }
  procedure RasterizeTerrainPolygonEdge(P1, P2: TPointI);
  var
    i: Integer;
    Slope: Double;
    Acc: Double;
    Numerator: Double;
  begin
    if Abs(P2.Y - P1.Y) > Abs(P2.X - P1.X) then
    begin
      if P1.Y > P2.Y then
        SwapMapCells(TCell22(P1), TCell22(P2));
      Numerator := P2.X - P1.X;
      Slope := Numerator / (P2.Y - P1.Y);
      Acc := P1.X;
      PTGridM50W22(G71F2[13])^[P1.X, P1.Y] := 1;
      for i := P1.Y + 1 to P2.Y do
      begin
        Acc := Acc + Slope;
        PTGridM50W22(G71F2[13])^[Round(Acc), i] := 1;
      end;
    end
    else
    begin
      if P1.X > P2.X then
        SwapMapCells(TCell22(P1), TCell22(P2));
      Numerator := P2.Y - P1.Y;
      Slope := Numerator / (P2.X - P1.X);
      Acc := P1.Y;
      PTGridM50W22(G71F2[13])^[P1.X, P1.Y] := 1;
      for i := P1.X + 1 to P2.X do
      begin
        Acc := Acc + Slope;
        PTGridM50W22(G71F2[13])^[i, Round(Acc)] := 1;
      end;
    end;
  end;
begin
  A2 := GFX.MinInt32(A2, 50);
  if (A0 > A2) and (A1 > A2) and (250 - A2 > A0) and (250 - A2 > A1) then
  begin
    for v := -A2 to A2 do
      for x := -A2 to A2 do
      begin
        PTGridM50W22(G71F2[13])^[v, x] := 0;
        PTGridM50W22(G71F2[14])^[v, x] := TerrainHeightMap^[v + A0, x + A1];
      end;
    C1.X := -(LongInt(Random(A2) + 1));
    C1.Y := -(LongInt(Random(A2) + 1));
    C2.X := Random(A2) + 1;
    C2.Y := -(LongInt(Random(A2) + 1));
    C3.X := -(LongInt(Random(A2) + 1));
    C3.Y := Random(A2) + 1;
    C4.X := Random(A2) + 1;
    C4.Y := Random(A2) + 1;
    RasterizeTerrainPolygonEdge(C1, C3);
    RasterizeTerrainPolygonEdge(C2, C4);
    RasterizeTerrainPolygonEdge(C1, C2);
    RasterizeTerrainPolygonEdge(C3, C4);
    for x := -A2 to A2 do
    begin
      v := -A2;
      while (PTGridM50W22(G71F2[13])^[v, x] = 0) and (v <= A2) do
        Inc(v);
      if v < A2 then
      begin
        Min := v;
        v := A2;
        while (PTGridM50W22(G71F2[13])^[v, x] = 0) and (v > Min) do
          Dec(v);
        Bottom := v;
        for v := Min to Bottom do
            PTGridM50W22(G71F2[13])^[v, x] := 1;
      end;
    end;
    for v := -A2 to A2 do
      for x := -A2 to A2 do
        repeat
        until (Integer(PTGridM50W22(G71F2[13])^[v, x] +
                 PTGridM50W22(G71F2[14])^[v, x]) <= TerrainHeightMap^[v + A0, x + A1]) or
              (TerrainHeightMap^[v + A0, x + A1] >= $14) or
              (RaiseHeightWithinBounds(v + A0, x + A1) <> 0);
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00163c5c }
procedure GenerateClosedPathTerrain;
type
  TRange4 = packed record
    lo, hi: Integer;
  end;
  PGridI = ^TGridI;
  TGridI = array[0..4, 0..4] of Integer;
var
  A: array[0..12] of TRange4;
  R: Integer;
  S, P, Q: Word;
  I: Integer;
  K: Integer;
begin
  for I := 0 to 11 do
  begin
    A[I].lo := G3CF4[I, 0] + Random(G3CF4[I, 2] - G3CF4[I, 0]);
    A[I].hi := G3CF4[I, 1] + Random(G3CF4[I, 3] - G3CF4[I, 1]);
  end;
  A[12] := A[0];
  for I := 0 to 11 do
  begin
    for K := 1 to PGridI(G71F2[5])^[G008E, G0090] do
    begin
      R := Random(101);
      P := (A[I + 1].lo - A[I].lo) * R div 100 + A[I].lo
           + LongInt(Random(PGridI(G71F2[9])^[G008E, G0090]))
           - LongInt(PGridI(G71F2[9])^[G008E, G0090] div 2);
      Q := (A[I + 1].hi - A[I].hi) * R div 100 + A[I].hi
           + LongInt(Random(PGridI(G71F2[9])^[G008E, G0090]))
           - LongInt(PGridI(G71F2[9])^[G008E, G0090] div 2);
      RaiseRandomTerrainPolygon(P, Q, Random(PGridI(G71F2[7])^[G008E, G0090]) + 1);
    end;
    for K := 1 to PGridI(G71F2[6])^[G008E, G0090] do
    begin
      R := Random(101);
      P := (A[I + 1].lo - A[I].lo) * R div 100 + A[I].lo
           + LongInt(Random(PGridI(G71F2[10])^[G008E, G0090]))
           - LongInt(PGridI(G71F2[9])^[G008E, G0090] div 2);
      Q := (A[I + 1].hi - A[I].hi) * R div 100 + A[I].hi
           + LongInt(Random(PGridI(G71F2[10])^[G008E, G0090]))
           - LongInt(PGridI(G71F2[9])^[G008E, G0090] div 2);
      RaiseRandomTerrainPolygon(P, Q, Random(PGridI(G71F2[8])^[G008E, G0090]) + 1);
    end;
  end;
  S := Random(30) + 20;
  for I := 1 to S do
    RaiseRandomTerrainPolygon(LongInt(G3CF4[12, 2] - G3CF4[12, 0]) * Random(101) div 100 + G3CF4[12, 0],
                LongInt(G3CF4[12, 3] - G3CF4[12, 1]) * Random(101) div 100 + G3CF4[12, 1],
                Random(3) + 2);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0016404c }
procedure ScatterTerrainPolygonsInCircle(A0, A1, A2, A3, A4: Integer);
var
  Ext: LongInt;
  v1: Integer;
  v2: Integer;
  T: Integer;
begin
  Ext := SquareInt32(A2);
  A4 := MinInt32($27, A4);
  for v1 := A0 - A2 to A0 + A2 do
    for v2 := A1 - A2 to A1 + A2 do
      if (SquareInt32(v1 - A0) + SquareInt32(v2 - A1) <= Ext) and (Random(A3) = 0) then
      begin
        T := Random(A4 - 4) + 4;
        case T of
          1..49: RaiseRandomTerrainPolygon(v1, v2, T);
        end;
      end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0016412c }
procedure GenerateCentralTerrain;
begin
  ScatterTerrainPolygonsInCircle(125, 125,
    PMapDataGrid(G71F2[2])^[G008E, G0090],
    PMapDataGrid(G71F2[3])^[G008E, G0090], 35);
  ScatterTerrainPolygonsInCircle(Random(50) + 100, Random(50) + 100,
    PMapDataGrid(G71F2[2])^[G008E, G0090] - 30,
    PMapDataGrid(G71F2[4])^[G008E, G0090], 20);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001641b5 }
procedure GenerateScatteredTerrain(N: Integer);
var
  i: Integer;
begin
  for i := 1 to N do
  begin
    ScatterTerrainPolygonsInCircle(Random(200) + $19, Random(200) + $19,
      Random(10) + Integer(PMapDataGrid(G71F2[1])^[G008E, G0090]),
      Random(15) + Integer(PMapDataGrid(G71F2[0])^[G008E, G0090]), 15);
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0016424f }
procedure AssignRiverTileGraphic(Col, Row: Word; P6, P4: Byte);
var
  B1, B2, Result: Byte;
begin
  B1 := TerrainBaseKindMap^[Row, Col];
  B2 := TerrainSlopeKindMap^[Row, Col];
    Result := $ff;
    case P6 of
      0:
        begin
          case P4 of
            0:
              begin
                case B2 of
                  $10:
                    begin
                      case B1 of
                        0:
                          begin
                            Result := 4;
                          end;
                        1:
                          begin
                            Result := 5;
                          end;
                      end;
                    end;
                  3:
                    begin
                      case B1 of
                        0:
                          begin
                            Result := $19;
                          end;
                        1:
                          begin
                            Result := $1a;
                          end;
                        4:
                          begin
                            Result := $1b;
                          end;
                        2:
                          begin
                            Result := $1f;
                          end;
                      end;
                    end;
                end;
              end;
            1:
              begin
                case B1 of
                  0:
                    begin
                      Result := $c;
                    end;
                  1:
                    begin
                      Result := $d;
                    end;
                end;
              end;
            3:
              begin
                case B1 of
                  0:
                    begin
                      Result := $a;
                    end;
                  1:
                    begin
                      Result := $b;
                    end;
                end;
              end;
          end;
        end;
      1:
        begin
          case P4 of
            0:
              begin
                case B1 of
                  0:
                    begin
                      Result := 8;
                    end;
                  1:
                    begin
                      Result := 9;
                    end;
                end;
              end;
            1:
              begin
                case B2 of
                  $10:
                    begin
                      case B1 of
                        0:
                          begin
                            Result := 6;
                          end;
                        1:
                          begin
                            Result := 7;
                          end;
                      end;
                    end;
                  0:
                    begin
                      case B1 of
                        0:
                          begin
                            Result := $10;
                          end;
                        1:
                          begin
                            Result := $11;
                          end;
                        4:
                          begin
                            Result := $12;
                          end;
                        2:
                          begin
                            Result := $1c;
                          end;
                      end;
                    end;
                end;
              end;
            2:
              begin
                case B1 of
                  0:
                    begin
                      Result := $a;
                    end;
                  1:
                    begin
                      Result := $b;
                    end;
                end;
              end;
          end;
        end;
      2:
        begin
          case P4 of
            1:
              begin
                case B1 of
                  0:
                    begin
                      Result := $e;
                    end;
                  1:
                    begin
                      Result := $f;
                    end;
                end;
              end;
            2:
              begin
                case B2 of
                  $10:
                    begin
                      case B1 of
                        0:
                          begin
                            Result := 4;
                          end;
                        1:
                          begin
                            Result := 5;
                          end;
                      end;
                    end;
                  1:
                    begin
                      case B1 of
                        0:
                          begin
                            Result := $13;
                          end;
                        1:
                          begin
                            Result := $14;
                          end;
                        4:
                          begin
                            Result := $15;
                          end;
                        2:
                          begin
                            Result := $1d;
                          end;
                      end;
                    end;
                end;
              end;
            3:
              begin
                case B1 of
                  0:
                    begin
                      Result := 8;
                    end;
                  1:
                    begin
                      Result := 9;
                    end;
                end;
              end;
          end;
        end;
      3:
        begin
          case P4 of
            0:
              begin
                case B1 of
                  0:
                    begin
                      Result := $e;
                    end;
                  1:
                    begin
                      Result := $f;
                    end;
                end;
              end;
            2:
              begin
                case B1 of
                  0:
                    begin
                      Result := $c;
                    end;
                  1:
                    begin
                      Result := $d;
                    end;
                end;
              end;
            3:
              begin
                case B2 of
                  $10:
                    begin
                      case B1 of
                        0:
                          begin
                            Result := 6;
                          end;
                        1:
                          begin
                            Result := 7;
                          end;
                      end;
                    end;
                  2:
                    begin
                      case B1 of
                        0:
                          begin
                            Result := $16;
                          end;
                        1:
                          begin
                            Result := $17;
                          end;
                        4:
                          begin
                            Result := $18;
                          end;
                        2:
                          begin
                            Result := $1e;
                          end;
                      end;
                    end;
                end;
              end;
          end;
        end;
    end;
  { 40 leaves, 28 distinct values }
  if Result <> $ff then
  begin
    StructureTileKindMap^[Row, Col] := $ff;
    TerrainBaseKindMap^[Row, Col] := Result + $37;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00164506 }
function ChooseRiverSourceCandidate(var P: TCell22): Boolean;
var
  Counter: Word;
begin
  Counter := 0;
  repeat
    Inc(Counter);
    P.X := Random($F9) + 1;
    P.Y := Random($F9) + 1;
  until (Counter >= 1500) or (GetMinCellHeight(P.X, P.Y) >= 4);
  if Counter > 1500 then ChooseRiverSourceCandidate := False
  else ChooseRiverSourceCandidate := True;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00164560 }
procedure StepCellInCardinalDirection(Dest: PCell22; Mode: Byte);
begin
  case Mode of
    0:
      Inc(Dest^.Y);
    1:
      Inc(Dest^.X);
    2:
      Dec(Dest^.Y);
    3:
      Dec(Dest^.X);
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0016459a }
function FlattenRiverSourcePair(A0, A1: TCell22; A2: Byte): Word;
var
  T: Byte;
  R: Word;
begin
  T := GFX.MinInt32(GetMinCellHeight(A0.X, A0.Y), GetMinCellHeight(A1.X, A1.Y));
  if T >= 3 then
  begin
    R := LevelCellCornersToHeight(A0.Y, A0.X, T);
    if R = 0 then
      R := LevelCellCornersToHeight(A1.Y, A1.X, T);
    if R = 0 then
      FlattenRiverSourcePair := 0
    else
      FlattenRiverSourcePair := 1;
  end
  else
    FlattenRiverSourcePair := 1;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00164618 }
function PlaceRiverSourcePair(var B: TCell22; var A: Byte): Word;
var
  Temp: TCell22;
begin
  A := Random(4);
  Temp := B;
  StepCellInCardinalDirection(@Temp, A);
  if FlattenRiverSourcePair(B, Temp, A) = 0 then
  begin
    StructureTileKindMap^[B.X, B.Y] := $FF;
    StructureTileKindMap^[Temp.X, Temp.Y] := $FF;
    TerrainBaseKindMap^[B.X, B.Y] := A * 2 + $57;
    TerrainBaseKindMap^[Temp.X, Temp.Y] := A * 2 + $58;
    B := Temp;
    StepCellInCardinalDirection(@B, A);
    PlaceRiverSourcePair := 0;
  end
  else
    PlaceRiverSourcePair := 1;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0016470c }
function SumCellCornerHeights(X, Y: Integer): Word;
begin
  SumCellCornerHeights := TerrainHeightMap^[X, Y] + TerrainHeightMap^[X, Y - 1] + TerrainHeightMap^[X - 1, Y] +
    TerrainHeightMap^[X - 1, Y - 1];
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00164786 }
function HasAdjacentRiverTile(Row, Col: Integer): Boolean;
const
  AdjacentThreshold = $37;
begin
  if (TerrainBaseKindMap^[Row - 1][Col] >= AdjacentThreshold) or
     (TerrainBaseKindMap^[Row + 1][Col] >= AdjacentThreshold) or
     (TerrainBaseKindMap^[Row][Col - 1] >= AdjacentThreshold) or
     (TerrainBaseKindMap^[Row][Col + 1] >= AdjacentThreshold) then
    HasAdjacentRiverTile := True
  else
    HasAdjacentRiverTile := False;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001647ff }
function CountAdjacentRiverTiles(Row, Col: Integer): Integer;
var
  Count: Word;
begin
  Count := 0;
  if TerrainBaseKindMap^[Col - 1, Row] >= $37 then Inc(Count);
  if TerrainBaseKindMap^[Col, Row - 1] >= $37 then Inc(Count);
  if TerrainBaseKindMap^[Col + 1, Row] >= $37 then Inc(Count);
  if TerrainBaseKindMap^[Col, Row + 1] >= $37 then Inc(Count);
  CountAdjacentRiverTiles := Count;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001648d7 }
function ChooseRiverDirectionByHeight(Y, X: Integer; Mode: Byte): Byte;
var
  R0, R1, R2, R3: Word;
  M0, M1, M2, M3: Word;
  Best: Word;
  K: Word;
{ ADDRESS: MAIN 0x00164885 }
  function GetRiverCandidateHeightScore(A, B: Integer): Word;
  var
    Tmp: Word;
  begin
    if (A >= 1) and (B >= 1) and (A <= 249) and (B <= 249) then
    begin
      if HasAdjacentRiverTile(A, B) then
        Tmp := $FFFF
      else
        Tmp := SumCellCornerHeights(A, B);
    end
    else
      Tmp := $FFFF;
    GetRiverCandidateHeightScore := Tmp;
  end;
begin
  M0 := 1;
  M1 := 1;
  M2 := 1;
  M3 := 1;
  case Mode of
    0:
      begin
        M0 := 0;
        R0 := $FFFF;
      end;
    1:
      begin
        M1 := 0;
        R1 := $FFFF;
      end;
    2:
      begin
        M2 := 0;
        R2 := $FFFF;
      end;
    3:
      begin
        M3 := 0;
        R3 := $FFFF;
      end;
  end;
  K := 1;
  repeat
    if M0 = 1 then
      R0 := GetRiverCandidateHeightScore(X, Y - K);
    if M1 = 1 then
      R1 := GetRiverCandidateHeightScore(X - K, Y);
    if M2 = 1 then
      R2 := GetRiverCandidateHeightScore(X, Y + K);
    if M3 = 1 then
      R3 := GetRiverCandidateHeightScore(X + K, Y);
    Best := GFX.MinInt32(R0, GFX.MinInt32(R1, GFX.MinInt32(R2, R3)));
    if R0 > Best then
    begin
      M0 := 0;
      R0 := $FFFF;
    end;
    if R1 > Best then
    begin
      M1 := 0;
      R1 := $FFFF;
    end;
    if R3 > Best then
    begin
      M3 := 0;
      R3 := $FFFF;
    end;
    if R2 > Best then
    begin
      M2 := 0;
      R2 := $FFFF;
    end;
    Inc(K);
  until (M1 + M0 + M2 + M3) <= 1;
  if M1 = 1 then
    ChooseRiverDirectionByHeight := 3;
  if M0 = 1 then
    ChooseRiverDirectionByHeight := 2;
  if M2 = 1 then
    ChooseRiverDirectionByHeight := 0;
  if M3 = 1 then
    ChooseRiverDirectionByHeight := 1;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00164a7d }
function AdvanceRiverOneTile(var C: TCell22; var B: Byte): Word;
var
  Cell: Byte;
  Alt: Byte;
  Dir: Byte;
  R: Word;
begin
  case B of
    0, 1: Cell := TerrainHeightMap^[C.X - 1, C.Y - 1];
    2, 3: Cell := TerrainHeightMap^[C.X, C.Y];
  end;
  if GetMaxCellHeight(C.X, C.Y) > Cell then
    Alt := Cell
  else
    Alt := GFX.MaxInt32(0, Cell - 1);
  R := 0;
  if Alt = Cell then
  begin
    R := LevelCellCornersToHeight(C.Y, C.X, Cell);
    if R = 0 then
      Dir := ChooseRiverDirectionByHeight(C.Y, C.X, B);
  end
  else
  begin
    R := SetDirectionalCellSlope(C.Y, C.X, Cell, B);
    Dir := B;
  end;
  if R = 0 then
  begin
    if CountAdjacentRiverTiles(C.Y, C.X) > 1 then
      R := 1
    else
    begin
      AssignRiverTileGraphic(C.Y, C.X, B, Dir);
      case Dir of
        0: Inc(C.Y);
        1: Inc(C.X);
        2: Dec(C.Y);
        3: Dec(C.X);
      end;
      B := Dir;
    end;
  end;
  AdvanceRiverOneTile := R;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00164bea }
function GetOppositeCardinalDirection(A: Byte): ShortInt;
begin
  GetOppositeCardinalDirection := (A + 2) mod 4;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00164cb1 }
procedure EraseFailedRiver(C: TCell22; B: Byte);
var
  R: Word;
{ ADDRESS: MAIN 0x00164c06 }
  function StepToAdjacentRiverTileForErasure(var P: TCell22): Word;
  begin
    StepToAdjacentRiverTileForErasure := 0;
    if TerrainBaseKindMap^[P.X, P.Y - 1] >= $37 then
      Dec(P.Y)
    else if TerrainBaseKindMap^[P.X - 1, P.Y] >= $37 then
      Dec(P.X)
    else if TerrainBaseKindMap^[P.X, P.Y + 1] >= $37 then
      Inc(P.Y)
    else if TerrainBaseKindMap^[P.X + 1, P.Y] >= $37 then
      Inc(P.X)
    else
      StepToAdjacentRiverTileForErasure := 1;
  end;
begin
  StepCellInCardinalDirection(@C, GetOppositeCardinalDirection(B));
  if TerrainBaseKindMap^[C.X, C.Y] >= $37 then
    RefreshTerrainTile(Byte(C.X), Byte(C.Y));
  R := StepToAdjacentRiverTileForErasure(C);
  while R = 0 do
  begin
    RefreshTerrainTile(Byte(C.X), Byte(C.Y));
    R := StepToAdjacentRiverTileForErasure(C);
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00164d19 }
procedure GenerateSingleRiver;
var
  C: TCell22;
  B: Byte;
  R: Word;
begin
  if ChooseRiverSourceCandidate(C) then
  begin
    R := PlaceRiverSourcePair(C, B);
    if R = 0 then
    begin
      repeat
        R := AdvanceRiverOneTile(C, B);
      until (GetMaxCellHeight(C.X, C.Y) = 0) or (R <> 0);
      if R <> 0 then
        EraseFailedRiver(C, B);
    end;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00164d79 }
procedure GenerateRivers(N: Word);
var
  i: Word;
begin
  for i := 1 to N do
    GenerateSingleRiver;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00164dae }
procedure PopulateTerrainVariantsAndKind12;
var
  Col, Row: Byte;
begin
  for Row := 1 to $F9 do
    for Col := 1 to $F9 do
    begin
      if (TerrainBaseKindMap^[Col, Row] = 1) or (TerrainBaseKindMap^[Col, Row] = 0) or
         (TerrainBaseKindMap^[Col, Row] = 4) then
      begin
        if TerrainBaseKindMap^[Col, Row] <> 4 then
        begin
          if TerrainSlopeKindMap^[Col, Row] = $10 then
            case Random(6) of
              0..2: TileVisualVariantMap^[Col, Row] := 0;
              3: TileVisualVariantMap^[Col, Row] := 1;
              4: TileVisualVariantMap^[Col, Row] := 2;
              5: TileVisualVariantMap^[Col, Row] := 3;
            end
          else
            TileVisualVariantMap^[Col, Row] := Random(2);
        end;
      if StructureTileKindMap^[Col, Row] = $FF then
        if Random(100) < DATEN.D0094 then
        begin
          StructureTileKindMap^[Col, Row] := $0C;
          TileVisualVariantMap^[Col, Row] := Byte(Integer(TileVisualVariantMap^[Col, Row] *
            PSel16(Sel10Board)^[12].W0C) + Random(PW22(@PSel16(Sel10Board)^[12].F0)^));
        end;
      end;
    end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00164fd1 }
procedure SmoothTerrainHeights;
var
  Val: Integer;
  v1: Word;
  v2: Word;
begin
  for v1 := 1 to $f9 do
    for v2 := 1 to $f9 do
    begin
      Val := TerrainHeightMap^[v1, v2] * 4 - TerrainHeightMap^[v1 - 1, v2] - TerrainHeightMap^[v1, v2 - 1] -
             TerrainHeightMap^[v1 + 1, v2] - TerrainHeightMap^[v1, v2 + 1];
      if Val >= 3 then
        LowerHeightAboveZero(v1, v2)
      else if Val <= -3 then
        RaiseHeightWithinBounds(v1, v2);
    end;
  for v1 := $f9 downto 1 do
    for v2 := $f9 downto 1 do
    begin
      Val := TerrainHeightMap^[v1, v2] * 4 - TerrainHeightMap^[v1 - 1, v2] - TerrainHeightMap^[v1, v2 - 1] -
             TerrainHeightMap^[v1 + 1, v2] - TerrainHeightMap^[v1, v2 + 1];
      if Val >= 3 then
        LowerHeightAboveZero(v1, v2)
      else if Val <= -3 then
        RaiseHeightWithinBounds(v1, v2);
    end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x001652a4 }
procedure ApplyInitialCoarseMapEffects;
var
  i1: Byte;
  i2: Byte;
{ ADDRESS: MAIN 0x0016517b }
  procedure ApplyInitialCoarseCellEffects(A0, A1: Byte);
  begin
    if TerrainBaseKindMap^[A0, A1] >= $37 then
      GFX.ScaleCoarseMapAtPoint(A0, A1, $70);
    if TerrainBaseKindMap^[A0, A1] = 2 then
      if TerrainSlopeKindMap^[A0, A1] <> $10 then
        GFX.ScaleCoarseMapAtPoint(A0, A1, $6C);
    if TerrainBaseKindMap^[A0, A1] = 0 then
      if TerrainHeightMap^[A0, A1] <= 1 then
        GFX.ScaleCoarseMapAtPoint(A0, A1, $65);
    if StructureTileKindMap^[A0, A1] <> $FF then
      GFX.ApplyTileCoarseMapEffect(A0, A1, StructureTileKindMap^[A0, A1], 0);
  end;
begin
  for i1 := 0 to 250 do
    for i2 := 0 to 250 do
      ApplyInitialCoarseCellEffects(i1, i2);
end;
{$F+}

{ ADDRESS: MAIN 0x001652d4 }
procedure InitializeMapTerrain;
begin
  if (PTRec6456(BackgroundFormPtr)^.B190 <> 0) or (PTRec6456(BackgroundFormPtr)^.B191 <> 0) then
  begin
    WASNUN.ShowProgressMessage(3, @DATMENU.PRec8(G71F2[15])^);
    ResetMapLayers;
    WASNUN.UpdateProgressPercent($64, @DATMENU.PRec8(G71F2[15])^);
  end
  else
  begin
    WASNUN.ShowProgressMessage(1, @DATMENU.PRec8(G71F2[15])^);
    ResetMapLayers;
    WASNUN.UpdateProgressPercent(5, @DATMENU.PRec8(G71F2[15])^);
    GetMem(G71F2[13], $4FB2);
    GetMem(G71F2[14], $4FB2);
    case G008A of
      0: GenerateClosedPathTerrain;
      1: GenerateScatteredTerrain($14);
      2: GenerateCentralTerrain;
    end;
    FreeMem(G71F2[13], $4FB2);
    FreeMem(G71F2[14], $4FB2);
    WASNUN.UpdateProgressPercent($1a, @DATMENU.PRec8(G71F2[15])^);
    SmoothTerrainHeights;
    WASNUN.UpdateProgressPercent($20, @DATMENU.PRec8(G71F2[15])^);
    UpdateAllTerrainSlopes;
    WASNUN.UpdateProgressPercent($30, @DATMENU.PRec8(G71F2[15])^);
    PopulateTerrainVariantsAndKind12;
    WASNUN.UpdateProgressPercent($33, @DATMENU.PRec8(G71F2[15])^);
    GenerateRivers(G0092);
    WASNUN.UpdateProgressPercent($46, @DATMENU.PRec8(G71F2[15])^);
    RebuildLandRegions;
    WASNUN.UpdateProgressPercent($4a, @DATMENU.PRec8(G71F2[15])^);
    ApplyInitialCoarseMapEffects;
    WASNUN.UpdateProgressPercent($64, @DATMENU.PRec8(G71F2[15])^);
  end;
end;

{ ADDRESS: MAIN 0x001653fe }
function TryLevelTerrainEdge(Y, X: Integer; Direction, Actor: Byte): Byte;
var
  FirstPoint, SecondPoint: SEG15.TConstructionPoint;
  BaseHeight: Byte;
  Cost: LongInt;
  Outcome: Byte;
  InputPoint: SEG15.TConstructionPoint absolute X;
begin
  if (X > 0) and (X < 250) and (Y > 0) and (Y < 250) then
  begin
    FirstPoint := InputPoint;
    SecondPoint := InputPoint;
    case Direction of
      1:
        begin
          BaseHeight := TerrainHeightMap^[X - 1, Y];
          Dec(SecondPoint.Y);
        end;
      0:
        begin
          BaseHeight := TerrainHeightMap^[X, Y - 1];
          Dec(FirstPoint.X);
        end;
      2:
        begin
          BaseHeight := TerrainHeightMap^[X, Y];
          Dec(FirstPoint.X);
          Dec(FirstPoint.Y);
          Dec(SecondPoint.Y);
        end;
      3:
        begin
          BaseHeight := TerrainHeightMap^[X, Y];
          Dec(FirstPoint.X);
          Dec(SecondPoint.X);
          Dec(SecondPoint.Y);
        end;
    end;
    LevelVertexToHeightWithCost(FirstPoint.X, FirstPoint.Y, BaseHeight, Actor, Cost);
    LevelVertexToHeightWithCost(SecondPoint.X, SecondPoint.Y, BaseHeight, Actor, Cost);
    if GetMaxCellHeight(X, Y) = GetMinCellHeight(X, Y) then
      Outcome := 1
    else if GetMinCellHeight(X, Y) < BaseHeight then
    begin
      LevelVertexToHeightWithCost(FirstPoint.X, FirstPoint.Y, BaseHeight - 1, Actor, Cost);
      LevelVertexToHeightWithCost(SecondPoint.X, SecondPoint.Y, BaseHeight - 1, Actor, Cost);
      if (TerrainHeightMap^[FirstPoint.X, FirstPoint.Y] = BaseHeight - 1) and
         (TerrainHeightMap^[SecondPoint.X, SecondPoint.Y] = BaseHeight - 1) then
        Outcome := 1
      else
        Outcome := 0;
    end
    else
    begin
      LevelVertexToHeightWithCost(FirstPoint.X, FirstPoint.Y, BaseHeight + 1, Actor, Cost);
      LevelVertexToHeightWithCost(SecondPoint.X, SecondPoint.Y, BaseHeight + 1, Actor, Cost);
      if (TerrainHeightMap^[FirstPoint.X, FirstPoint.Y] = BaseHeight + 1) and
         (TerrainHeightMap^[SecondPoint.X, SecondPoint.Y] = BaseHeight + 1) then
        Outcome := 1
      else
        Outcome := 0;
    end;
  end
  else
    Outcome := 0;
  TryLevelTerrainEdge := Outcome;
end;

{$F-}
{ ADDRESS: MAIN 0x001656ce }
procedure LoadMapDataGrids;
{$I-}
type
  PMapDataRoot = ^string;
var
  MapFile: Text;
{ ADDRESS: MAIN 0x00165653 }
procedure ReadMapDataGrid(var Grid: TMapDataGrid);
var
  Row, Column: Word;
begin
  for Row := 0 to 4 do
  begin
    for Column := 0 to 4 do
      Read(MapFile, Grid[Row, Column]);
    ReadLn(MapFile);
  end;
  ReadLn(MapFile);
end;
begin
  Assign(MapFile, PMapDataRoot(@G4DE2)^ + 'Maperste.dat');
  Reset(MapFile);
  ReadLn(MapFile);
  ReadMapDataGrid(PMapDataGrid(G71F2[0])^);
  ReadMapDataGrid(PMapDataGrid(G71F2[1])^);
  ReadMapDataGrid(PMapDataGrid(G71F2[2])^);
  ReadMapDataGrid(PMapDataGrid(G71F2[3])^);
  ReadMapDataGrid(PMapDataGrid(G71F2[4])^);
  ReadMapDataGrid(PMapDataGrid(G71F2[5])^);
  ReadMapDataGrid(PMapDataGrid(G71F2[6])^);
  ReadMapDataGrid(PMapDataGrid(G71F2[7])^);
  ReadMapDataGrid(PMapDataGrid(G71F2[8])^);
  ReadMapDataGrid(PMapDataGrid(G71F2[9])^);
  ReadMapDataGrid(PMapDataGrid(G71F2[10])^);
  Close(MapFile);
end;
{$I+}
{$F+}

{ ADDRESS: MAIN 0x00165788 }
procedure InitializeMapDataGrids;
begin
  GetMem(G71F2[0], 50);
  GetMem(G71F2[1], 50);
  GetMem(G71F2[2], 50);
  GetMem(G71F2[3], 50);
  GetMem(G71F2[4], 50);
  GetMem(G71F2[5], 50);
  GetMem(G71F2[6], 50);
  GetMem(G71F2[7], 50);
  GetMem(G71F2[8], 50);
  GetMem(G71F2[9], 50);
  GetMem(G71F2[10], 50);
  LoadMapDataGrids;
end;

{ ADDRESS: MAIN 0x0016582a }
procedure ReleaseMapDataGrids;
begin
  FreeMem(G71F2[0], 50);
  FreeMem(G71F2[1], 50);
  FreeMem(G71F2[2], 50);
  FreeMem(G71F2[3], 50);
  FreeMem(G71F2[4], 50);
  FreeMem(G71F2[5], 50);
  FreeMem(G71F2[6], 50);
  FreeMem(G71F2[7], 50);
  FreeMem(G71F2[8], 50);
  FreeMem(G71F2[9], 50);
  FreeMem(G71F2[10], 50);
end;
{ Synthetic CallersInit22 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  native startup is HOLIDAY.DPR module guard/CreateForm/Run.
  Dummy nil arguments must never run. }
end.
