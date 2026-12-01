unit GFX;
{ Reconstructed scaffold, holiday.exe code segment 6 (16269 bytes).
  This is form unit for TCreditform; the original kept its forms inside the segment's own  unit
  (docs/tree.md).
  Evidence: form TCreditform, 1 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

uses ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DataVal;

type
  PByte6 = ^Byte;
  PPByte6 = ^PByte6;
  TFlag6 = packed record
    Byte0: Byte;
  end;
  TCoordinateQueue = packed record
    Values: PChar;
    XCoordinates: PChar;
    YCoordinates: PChar;
  end;
  PCoordinateQueue = ^TCoordinateQueue;
  TMonthName = String[15];
  TMonthNameTable = array[1..12] of TMonthName;
  PMonthNameTable = ^TMonthNameTable;
  TMessageSlots6 = array[1..31] of String;
  PMessageSlots6 = ^TMessageSlots6;
  { The cursor record the three field getters 0382/0397/03AC read: +4 and +5
    are the two Byte counters 0x00EB advances, +6 the Word page they report. }
  TCalendarFieldsView = packed record
    MonthNamePointerByte0, MonthNamePointerByte1, MonthNamePointerByte2, MonthNamePointerByte3: Byte;
    Day, Month: Byte;
    Year: Word;
  end;
  PCalendarFieldsView = ^TCalendarFieldsView;
  TCoordinateQueuePointers = packed record
    Values, XCoordinates, YCoordinates: Pointer;
  end;
  PCoordinateQueuePointers = ^TCoordinateQueuePointers;
  { NormalizeMapPoint indexes a 16-byte stride record whose +6 and +6+4 fields are
    Words: neither DARSTELL's TRow16 (Bytes there) nor MAP's TCell22 fits, so
    GFX keeps its own; the Words are Integer because the body divides by them
    signed (cdq/idiv, not xor dx,dx/div). }
  TSel6 = packed record
    B0, B1, B2, B3, B4, B5: Byte;
    W6: Integer;
    B8, B9: Byte;
    W0A: Integer;
    BC, BD, BE, BF: Byte;
  end;
  TSelArr6 = array[0..255] of TSel6;
  PSel6 = ^TSelArr6;
  { The two-Word record NormalizeMapPoint writes through its var parameter: same shape
    as MAP's TCell22, kept local so the interface needs no new uses edge. }
  TMapPoint = packed record
    X: Word;
    Y: Word;
  end;
  { The cell GetEarlierCalendarMonthName walks: Ptr at +0 is loaded with les di, and B4/B5/W6
    sit at +4/+5/+6 exactly as in TCalendarFieldsView. The grid is 16-byte stride: the
    element size is what shl ax,4 scales by, TCalendarTextView fills the first 8 bytes,
    and the second 8 are never touched by GetEarlierCalendarMonthName or Proc6_0000d. }
  TCalendarTextView = packed record
    MonthNames: Pointer;
    Day, Month: Byte;
    Year: Word;
  end;
  PCalendarTextView=^TCalendarTextView;
  { What keeps a computed far pointer in es:di so it pushes es then di: an
    index on a pointer-to-grid yields the address (les di, es:[di], add di,
    ax), where PChar arithmetic over a Pointer field moved the value through
    ax:dx and pushed dx then ax instead. }
  TCell16 = array[0..15] of Byte;
  TCell16Grid = array[0..0] of TCell16;
  PCell16Grid = ^TCell16Grid;
  { Byte-extent views for embedded credit controls. The published callbacks
    use OPTION.PDispatch for the native near VMT pointer at +9. }
  TDisp1C = packed record
    Pad: array[0..$1B] of Byte;
    Handler: function(A0, A1: Word; A2, A3: Pointer): Boolean;
  end;
  PDisp1C = ^TDisp1C;
  TDisp20 = packed record
    Pad: array[0..$1F] of Byte;
    Handler: function(A0, A1: Word; A2, A3: Pointer): Boolean;
  end;
  PDisp20 = ^TDisp20;
  TThing6 = packed record
    Pad: array[0..1] of Byte;
  end;
  PThing6 = ^TThing6;
  TItem1C = packed record
    Pad: array[0..8] of Byte;
    Disp: PDisp1C;
    Rest: array[0..264] of Byte;
  end;
  TItem20 = packed record
    Pad: array[0..8] of Byte;
    Disp: PDisp20;
    Rest: array[0..264] of Byte;
  end;
  TOut6A = packed record
    Pad0: array[0..$17B] of Byte;
    F17C: PThing6;
    Pad180: array[0..$B] of Byte;
    Sub1: TItem1C;
    Sub2: TItem1C;
  end;
  POut6A = ^TOut6A;
  TOut6B = packed record
    Pad0: array[0..$17B] of Byte;
    F17C: PThing6;
    Pad180: array[0..$B] of Byte;
    Sub1: TItem20;
    Sub2: TItem20;
  end;
  POut6B = ^TOut6B;
  PPtr6 = ^Pointer;
  { The 16-byte tile shape record behind the 0x54f2 table Sel10Board
    points at: W6 and W8 are Integers at +6 and +8, and Delphi 1 packs
    without word alignment, so the six-byte pad in front lands the fields
    (Pad[0..4] measured at +5/+7 with imul 0x12 stride, tag seg6dc6h). }
  TTileTbl6 = packed record
    Pad0: array[0..5] of Byte;
    W6, W8: Integer;
    Rest: array[0..5] of Byte;
  end;
  TTileTblArr6 = array[0..0] of TTileTbl6;
  PTileTbl6 = ^TTileTblArr6;
  { The 20-byte tile record behind MAP.G7372, TRec736E's shape:
    127 records, WE at +0xe and W10 at +0x10 for the two
    ValidateTilePlacement dispatches, W12 at +0x12 for the 1DC6/1D10 pair. }
  TTileRec6 = packed record
    Pad0: array[0..$d] of Byte;
    WE, W10: Word;
    W12: Integer;
  end;
  TTileRecArr6 = array[0..0] of TTileRec6;
  PTileRec6 = ^TTileRecArr6;
  { The 16-byte record behind MAP.G736E: ValidateTilePlacement reads and writes
    the LongInt at +0 through its var parameter, shl ax,4 stride.
    Layout copies key21 TRec736E (A, gap, C, gap). }
  TRecE16 = packed record
    A: LongInt;
    Gap4: array[0..3] of Byte;
    C: LongInt;
    GapC: array[0..3] of Byte;
  end;
  TRecE16Arr = array[0..0] of TRecE16;
  PRecE16 = ^TRecE16Arr;
  { The native object has eight data bytes followed by its constructor VMT word. }
  TCalendarState = object
    MonthNames: PMonthNameTable;
    Day, Month: Byte;
    Year: Word;
    constructor Initialize;
  end;
  PCalendarState = ^TCalendarState;
  TPair2 = packed record
    X, Y: Integer;
  end;
  TThingQ = packed record
    Pad: array[0..3] of Byte;
  end;
  PThingQ = ^TThingQ;
  TGlyphByteTable = array[0..0] of Byte;
  PGlyphByteTable = ^TGlyphByteTable;
  TClassSlotIndices = array[0..11] of ShortInt;
var
  ClassSlotIndices: TClassSlotIndices absolute DataVal.Cell134C;
function AppendByteBufferEntry(var Buffer: PChar; Value: Char): Byte;
function AppendCoordinateQueueEntry(Queue: PCoordinateQueue; Y, X: Word; Value: Byte): Byte;
function ClampNonNegative(Value: LongInt): LongInt;
function MaxInt32(Left, Right: LongInt): LongInt;
function MinInt32(Left, Right: LongInt): LongInt;
function AbsDifference32(Left, Right: LongInt): LongInt;
function PointWithinBounds(X, Y, MinX, MinY, MaxX, MaxY: Integer): Boolean;
function GetRegionIdAtCell(Row, Col: SmallInt): Word;
function IsValidMapPoint(X, Y: Integer): Boolean;
function IsValidPackedMapPoint(Position: LongInt): Boolean;
procedure ClearByteBufferView(Buffer: PPByte6);
procedure Far0468;
procedure Far15CDB(A0, A1, A2: string);
procedure Far625;
procedure Far6AC(A0: string);
function FarB47(A0: string): Boolean;
procedure FarA31(A0, A1: string; A2: Word);
procedure Far8EF;
procedure Far15E7E(A0: string; A1: Pointer; A2: Word);
procedure Far70B(A0: string);
procedure Far0093;
procedure AdvanceCalendarDay(var Calendar: TCalendarFieldsView);
function FormatCalendarDate(var Calendar:TCalendarTextView):string;
procedure SetCloseActionToFree(A0: Pointer; A1: PByte6; A2: Pointer);
procedure Far164C(A0: string);
procedure Far764(A0: Pointer; A1: LongInt);
procedure Far15E7(A0, A1: Pointer; A2: Word);
function GetEarlierCalendarMonthName(MonthsBefore: LongInt; var Calendar: TCalendarTextView): String;
procedure Far15E7B(var A0, A1; A2: Word);
procedure Far16E9(A0: string; A1: Char);
procedure Far1716A(A0, A1: string; A2, A3: Word);
procedure Far1716B(A0: string; A1, A2: Word);
function FormatGroupedNumberString(S: String): String;
function FormatEarlierCalendarYear(YearsBefore: LongInt; var Calendar: TCalendarFieldsView): String;
function GetCalendarMonthName(var Calendar: TCalendarTextView): String;
function FormatCalendarYear(var Calendar: TCalendarFieldsView): String;
function GetCalendarDay(Calendar: PCalendarFieldsView): Byte;
function GetCalendarMonth(Calendar: PCalendarFieldsView): Byte;
function GetCalendarYear(Calendar: PCalendarFieldsView): Word;
procedure WriteCalendarDate(var Stream: File; var Calendar: TCalendarFieldsView);
procedure ReadCalendarDate(var Stream: File; var Calendar: TCalendarFieldsView);
function GetMappedCategoryName(Category: Byte): String;
function ValidateTilePlacement(A0, A1: Integer; A2, A3: Byte; var A4: LongInt): Word;
procedure InitializeByteBuffer(var Buffer: PByte6);
function GetByteBufferEntry(var Buffer: PByte6; Index: Byte): Byte;
function RemoveByteBufferEntry(var Buffer: PByte6; Index: Byte): Byte;
function GetByteBufferCount(Buffer: PPByte6): Byte;
procedure ClearByteBuffer(Buffer: PPByte6);
procedure ReleaseByteBuffer(var Buffer: PByte6);
procedure WriteByteBuffer(var Stream: File; var Buffer: PByte6);
procedure ReadByteBuffer(var Stream: File; var Buffer: PByte6);
procedure InitializeCoordinateQueue(var Queue: TCoordinateQueue);
function GetCoordinateQueueEntry(var Queue: TCoordinateQueue; Index: Byte; var Point: TMapPoint): Byte;
function RemoveCoordinateQueueEntry(var Queue: TCoordinateQueue; Index: Byte): Byte;
function GetCoordinateQueueCount(Queue: PCoordinateQueuePointers): Byte;
procedure ClearCoordinateQueue(Queue: PCoordinateQueuePointers);
procedure ReleaseCoordinateQueue(var Queue: TCoordinateQueue);
procedure WriteCoordinateQueue(var F: File; var Queue: TCoordinateQueue);
procedure ReadCoordinateQueue(var F: File; var Queue: TCoordinateQueue);
function SquareInt32(Value: LongInt): LongInt;
function FormatScaledInteger(Value: LongInt): string;
function FormatScaledHundredths(Value: LongInt): String;
procedure CacheBitmapCanvasHandles;
procedure NormalizeMapPoint(Position: LongInt; var Point: TMapPoint);
function GetRegionTileRangeFlag(RegionId, Row, Column: Integer): Byte;
function FindEligibleRegionTileDistance(FirstRow, FirstColumn, LastRow, LastColumn: Integer): Word;
function GetCoarseMapValue(Row, Column: Integer): Byte;
procedure ScaleCoarseMapDiamondAndRedraw(A0, A1: Integer; A2, A3: LongInt; A4: Byte);
procedure ApplyTileCoarseMapEffect(A0, A1: Integer; A2, A3: Byte);
procedure ScaleCoarseMapAtPoint(A0, A1: Integer; A2: LongInt);
procedure ApplyTileCoarseMapEffectAndRedraw(A0, A1: Integer; A2, A3: Byte);
function GetMaxCellHeight(Row, Column: SmallInt): Byte;
function GetMinCellHeight(Row, Column: SmallInt): Byte;
procedure RestoreInfoImageStrip(Left, Width: Word);
procedure RestoreStatusImageStrip(Left, Width: Word);
procedure DrawSignedInfoText(S: String);
procedure DrawRightInfoText(S: String);
procedure DrawStatusText(S: String);
procedure ShowStatusMessage(MessageIndex: Word);
procedure ShowTileStatusMessage(Column, Row: Word);
procedure DrawBitmapText(Image: Pointer; FontIndex: Word; Left, Top, Width: Integer; RefreshAfterDraw: Byte;
  TextAlignment: Word; Text: string);
procedure InitializeFontResources;
procedure ReleaseFontResources;
procedure WriteGameCalendar(var Stream: File);
procedure ReadGameCalendar(var Stream: File);
procedure Far19C(A0: Pointer; A1: Word);
procedure InitializeGameResources;
procedure ReleaseGameResources;
procedure GenerateMapWithBusyCursor;
procedure LoadGameResources;
procedure ReleaseGameSession;
procedure CloseCreditsFromButton(A0, A1: Word);
procedure ShowCredits(var Window);
procedure CloseCredits(P: Pointer);
procedure SetTwo6(A: Pointer; var P: TFlag6);
procedure SetTwo6B(A: Pointer; var P: TFlag6);
var
  MonateText6: string;


type
  TCreditform = class(TForm)
    Bild: TImage;
  private
    { shortcut: opaque private storage; name fields as accesses are recovered. }
    UnrecoveredState: array[0..567] of Byte;
  published
    procedure BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  end;

implementation

uses STATEIO, BACKGROU, DUMMY, ABRECHNE, DATEN, BAUFEN, DATWIN, AUKTION, KOMPASS, HIGHSCOR, HAUS, DARSTELL,
  GELD, SEG15, ANIM, SOUND, BAUEN, MAP, UEBERMAP, SEG24, OPTION, WinProcs, WinTypes;

{ ADDRESS: MAIN 0x00060af2 }
function AppendByteBufferEntry(var Buffer: PChar; Value: Char): Byte;
begin
  if Ord(Buffer[0]) < $FE then
  begin
    Inc(Buffer[0]);
    Buffer[Ord(Buffer[0])] := Value;
    AppendByteBufferEntry := Ord(Buffer[0]);
  end
  else
    AppendByteBufferEntry := $FF;
end;

{ ADDRESS: MAIN 0x00060caf }
function AppendCoordinateQueueEntry(Queue: PCoordinateQueue; Y, X: Word; Value: Byte): Byte;
var
  Index: Byte;
begin
  if IsValidPackedMapPoint(MAP.PLong22(@X)^) then
  begin
    Index := AppendByteBufferEntry(Queue^.Values, Chr(Value));
    if (Index <> $FF) and (AppendByteBufferEntry(Queue^.XCoordinates, Chr(X)) = Index)
      and (AppendByteBufferEntry(Queue^.YCoordinates, Chr(Y)) = Index) then
      AppendCoordinateQueueEntry := Index
    else
      AppendCoordinateQueueEntry := $FF;
  end
  else
    AppendCoordinateQueueEntry := $FF;
end;

{ ADDRESS: MAIN 0x00060ee7 }
function ClampNonNegative(Value: LongInt): LongInt;
begin
  if Value > 0 then
    ClampNonNegative := Value
  else
    ClampNonNegative := 0;
end;

{ ADDRESS: MAIN 0x00060f19 }
function MaxInt32(Left, Right: LongInt): LongInt;
begin
  if Left > Right then
    MaxInt32 := Left
  else
    MaxInt32 := Right;
end;

{ ADDRESS: MAIN 0x00060f53 }
function MinInt32(Left, Right: LongInt): LongInt;
begin
  if Left < Right then
    MinInt32 := Left
  else
    MinInt32 := Right;
end;

{ ADDRESS: MAIN 0x00060fb2 }
function AbsDifference32(Left, Right: LongInt): LongInt;
begin
  AbsDifference32 := Abs(Left - Right);
end;

{ ADDRESS: MAIN 0x00061517 }
function PointWithinBounds(X, Y, MinX, MinY, MaxX, MaxY: Integer): Boolean;
begin
  if (X >= MinX) and (X <= MaxX) and (Y >= MinY) and (Y <= MaxY) then
    PointWithinBounds := True
  else
    PointWithinBounds := False;
end;

{ ADDRESS: MAIN 0x00061e62 }
function GetRegionIdAtCell(Row, Col: SmallInt): Word;
begin
  if (Row < 0) or (Row > $fa) or (Col < 0) or (Col > $fa) then
    GetRegionIdAtCell := 0
  else if HalfMap^[Row div 2, Col] > 0 then
    GetRegionIdAtCell := HalfMap^[Row div 2, Col]
  else
  begin
    case MapTileC^[Row, Col] of
      0: GetRegionIdAtCell := HalfMap^[(Row - 1) div 2, Col];
      1: GetRegionIdAtCell := HalfMap^[Row div 2, Col + 1];
      2: GetRegionIdAtCell := HalfMap^[(Row + 1) div 2, Col];
      3: GetRegionIdAtCell := HalfMap^[Row div 2, Col - 1];
    else
      GetRegionIdAtCell := 0;
    end;
  end;
end;

{ ADDRESS: MAIN 0x00061f93 }
function IsValidMapPoint(X, Y: Integer): Boolean;
begin
  if (X < 0) or (X > $FA) or (Y < 0) or (Y > $FA) then
    IsValidMapPoint := False
  else
    IsValidMapPoint := True;
end;

{ ADDRESS: MAIN 0x00061fc2 }
function IsValidPackedMapPoint(Position: LongInt): Boolean;
type TPackedMapPointView = packed record X, Y: Word; end;
var Point: TPackedMapPointView absolute Position;
begin
  IsValidPackedMapPoint := IsValidMapPoint(Integer(Point.X), Integer(Point.Y));
end;

procedure ClearByteBufferView(Buffer: PPByte6);
begin
  Buffer^^ := 0;
end;

{$I-}
{ ADDRESS: MAIN 0x0006000d }
constructor TCalendarState.Initialize;
type PString6 = ^String;
var I: Byte; F: Text; S: String;
begin
  GetMem(MonthNames, $C0);
  Assign(F, PString6(@MAP.AuktionTxt)^ + 'Monate.txt');
  Reset(F);
  for I := 1 to 12 do
    if not Eof(F) then
    begin
      ReadLn(F, S);
      MonthNames^[I] := S;
    end
    else
      Halt(0);
  Close(F);
  Day := 1;
  Month := 1;
  Year := $7CC;
end;
{$I+}

procedure Far0468;
begin
end;

procedure Far15CDB(A0, A1, A2: string);
begin
end;

procedure Far625;
begin
end;

procedure Far6AC(A0: string);
begin
end;

function FarB47(A0: string): Boolean;
begin
  FarB47 := True;
end;

procedure FarA31(A0, A1: string; A2: Word);
begin
end;

procedure Far8EF;
begin
end;

procedure Far15E7E(A0: string; A1: Pointer; A2: Word);
begin
end;

procedure Far70B(A0: string);
begin
end;

procedure Far0093;
begin
end;

{ ADDRESS: MAIN 0x000600eb }
procedure AdvanceCalendarDay(var Calendar: TCalendarFieldsView);
begin
  Inc(Calendar.Day);
  if Data1600[(Calendar.Year mod 4) * 12 + Calendar.Month] < Calendar.Day then begin
    Calendar.Day := 1;
    Inc(Calendar.Month);
    if Calendar.Month > $C then begin
      Inc(Calendar.Year);
      Calendar.Month := 1;
    end;
  end;
end;

{ ADDRESS: MAIN 0x00060148 }
function FormatCalendarDate(var Calendar:TCalendarTextView):string;
const
  C138='st';C13B='nd';C13E='rd';C141='th';C144='.';C146=' ';
var Suffix:string[3];
begin
  case MAP.Pad64BE[0] of
    1,2:
      case Calendar.Day of
        1,21,31:Suffix:=C138;
        2,22:Suffix:=C13B;
        3,23:Suffix:=C13E;
      else Suffix:=C141;
      end;
    0:Suffix:=C144;
    3:Suffix:='';
  end;
  FormatCalendarDate:=IntToStr(Calendar.Day)+Suffix+C146+
    PMonthNameTable(Calendar.MonthNames)^[Calendar.Month]+C146+IntToStr(Calendar.Year);
end;


procedure SetCloseActionToFree(A0: Pointer; A1: PByte6; A2: Pointer);
begin
  A1^ := 2;
end;

procedure Far164C(A0: string);
begin
end;

procedure Far764(A0: Pointer; A1: LongInt);
begin
end;

procedure Far15E7(A0, A1: Pointer; A2: Word);
begin
end;

{ ADDRESS: MAIN 0x00060263 }
function GetEarlierCalendarMonthName(MonthsBefore: LongInt; var Calendar: TCalendarTextView): String;
begin
  if (Calendar.Year - $7CC) * 12 + Calendar.Month > MonthsBefore then
    GetEarlierCalendarMonthName := PMonthNameTable(Calendar.MonthNames)^[((Calendar.Month + $1D4BF - MonthsBefore) mod 12) + 1]
  else
    GetEarlierCalendarMonthName := PMonthNameTable(Calendar.MonthNames)^[1];
end;

procedure Far15E7B(var A0, A1; A2: Word);
begin
end;

procedure Far16E9(A0: string; A1: Char);
begin
end;

procedure Far1716A(A0, A1: string; A2, A3: Word);
begin
end;

procedure Far1716B(A0: string; A1, A2: Word);
begin
end;

{$F-}
{ ADDRESS: MAIN 0x0006108b }
function FormatHundredthsString(S: String): String;
var
  I, Sign: Integer;
  DecimalSep, GroupSep: Char;
begin
  case MAP.Pad64BE[0] of
    0: begin DecimalSep := ','; GroupSep := '.'; end;
    3: begin DecimalSep := '.'; GroupSep := '_'; end;
  else
    DecimalSep := '.'; GroupSep := ',';
  end;
  if S[1] = '-' then Sign := 1 else Sign := 0;
  while Length(S) - Sign < 3 do
    Insert('0', S, Sign + 1);
  I := Length(S) - 1;
  Insert(DecimalSep, S, I);
  I := I - 5;
  while Sign + 2 <= I do
  begin
    Insert(GroupSep, S, I);
    I := I - 3;
  end;
  FormatHundredthsString := S;
end;
{$F+}

{ ADDRESS: MAIN 0x00060fdd }
function FormatGroupedNumberString(S: String): String;
var
  I, Sign: Integer;
  GroupSep: Char;
begin
  case MAP.Pad64BE[0] of
    0: GroupSep := '.';
    3: GroupSep := '_';
  else
    GroupSep := ',';
  end;
  I := Length(S) - 2;
  if S[1] = '-' then Sign := 1 else Sign := 0;
  while Sign + 2 <= I do
  begin
    Insert(GroupSep, S, I);
    I := I - 3;
  end;
  FormatGroupedNumberString := S;
end;

{ ADDRESS: MAIN 0x000602ef }
function FormatEarlierCalendarYear;
begin
  FormatEarlierCalendarYear := IntToStr(MaxInt32($7CC, Calendar.Year - YearsBefore));
end;

{ ADDRESS: MAIN 0x0006032c }
function GetCalendarMonthName;
begin
  GetCalendarMonthName := PMonthNameTable(Calendar.MonthNames)^[Calendar.Month];
end;

{ ADDRESS: MAIN 0x00060357 }
function FormatCalendarYear;
begin
  FormatCalendarYear := IntToStr(Calendar.Year);
end;

{ ADDRESS: MAIN 0x00060382 }
function GetCalendarDay(Calendar: PCalendarFieldsView): Byte;
begin
  GetCalendarDay := Calendar^.Day;
end;

{ ADDRESS: MAIN 0x00060397 }
function GetCalendarMonth(Calendar: PCalendarFieldsView): Byte;
begin
  GetCalendarMonth := Calendar^.Month;
end;

{ ADDRESS: MAIN 0x000603ac }
function GetCalendarYear(Calendar: PCalendarFieldsView): Word;
begin
  GetCalendarYear := Calendar^.Year;
end;

{ ADDRESS: MAIN 0x000603c1 }
procedure WriteCalendarDate;
begin
  {$I-}
  BlockWrite(Stream, Calendar.Day, 1);
  BlockWrite(Stream, Calendar.Month, 1);
  BlockWrite(Stream, Calendar.Year, 2);
  {$I+}
end;

{ ADDRESS: MAIN 0x00060413 }
procedure ReadCalendarDate;
begin
  {$I-}
  BlockRead(Stream, Calendar.Day, 1);
  BlockRead(Stream, Calendar.Month, 1);
  BlockRead(Stream, Calendar.Year, 2);
  {$I+}
end;

{ ADDRESS: MAIN 0x00060465 }
function GetMappedCategoryName(Category: Byte): String;
type
  TNameSlots6 = array[0..7] of String[25];
  PNameSlots6 = ^TNameSlots6;
begin
  if (Category >= 2) and (Category <> 7) and (Category <= 11) then
    if Category <= 10 then
      GetMappedCategoryName := PNameSlots6(PPtr6(@MAP.Pad65E8[16])^)^[ClassSlotIndices[Category]]
    else
      GetMappedCategoryName := PNameSlots6(PPtr6(@MAP.Pad65E8[16])^)^[7];
end;

{ ADDRESS: MAIN 0x000604e3 }
function ValidateTilePlacement(A0, A1: Integer; A2, A3: Byte; var A4: LongInt): Word;
label LoopRow, LoopCol, NextRow, ContinueCol, Join, FDBCheck, Done;
var
  Row, Col: SmallInt;
  Check1: Byte;
  Flag: Word;
begin
  Flag := 0;
  if (A0 < 0) or (A1 < 0) or (PTileTbl6(MAP.Sel10Board)^[A2].W6 + A0 - 1 > $FA)
     or (PTileTbl6(MAP.Sel10Board)^[A2].W8 + A1 - 1 > $FA) then
  begin
    Flag := $16;
    goto Done;
  end;
  A4 := PRecE16(MAP.G736E)^[A2].A;
  if Proc15_0191(A3) < A4 then
    if A3 = 1 then
    begin
      Flag := $e;
      goto Done;
    end;
  Check1 := GetMaxCellHeight(A0, A1);
  Row := A1;
LoopRow:
  if PTileTbl6(MAP.Sel10Board)^[A2].W8 + A1 - 1 < Row then goto Done;
  if Flag <> 0 then goto Done;
  Col := A0;
LoopCol:
  if PTileTbl6(MAP.Sel10Board)^[A2].W6 + A0 - 1 < Col then goto NextRow;
  if Flag <> 0 then goto NextRow;
  if GetMaxCellHeight(Col, Row) > GetMinCellHeight(Col, Row) then
  begin
    if (PTileRec6(MAP.G7372)^[A2].WE = 2) and (A2 <> $C) then
    begin
      A4 := A4 + PLong22(@MAP.Pad64F6)^;
      if Proc15_0191(A3) < A4 then
        if A3 = 1 then
          Flag := $e;
    end;
  end;
  if Flag <> 0 then goto Join;
  if (MAP.MapTileA^[Col, Row] >= $A) and (MAP.MapTileA^[Col, Row] < $37) then
            begin
              Flag := $2;
              goto Join;
            end;
            if (MAP.MapTileA^[Col, Row] >= $37) and (MAP.MapTileA^[Col, Row] <= $3A) then
            begin
              Flag := $F;
              goto Join;
            end;
            if MAP.MapTileA^[Col, Row] > $3A then
            begin
              Flag := $10;
              goto Join;
            end;
            if (MAP.MapTileMid^[Col, Row] <> $FF) and (MAP.MapTileMid^[Col, Row] <> $C) then
            begin
              Flag := $1;
              MAP.W64BA := Col;
              MAP.W64BC := Row;
              goto Join;
  if GetMaxCellHeight(Col, Row) <> Check1 then
  begin
    Flag := $C;
    goto Join;
  end;
            end;
  case PTileRec6(MAP.G7372)^[A2].WE of
              0: if MAP.MapTileA^[Col, Row] <> 0 then Flag := $11;
              1: if MAP.MapTileA^[Col, Row] <> 1 then Flag := $12;
              2: if MAP.MapTileA^[Col, Row] = 2 then Flag := $0B;
              3: if MAP.MapTileA^[Col, Row] <> 2 then Flag := $13;
              4: if Col = A0 then
                 begin
                   if MAP.MapTileA^[Col, Row] <> 0 then Flag := $11;
                 end
                 else if MAP.MapTileA^[Col, Row] <> 2 then Flag := $13;
              5: if Row = A1 then
                 begin
                   if MAP.MapTileA^[Col, Row] <> 2 then Flag := $13;
                 end
                 else if MAP.MapTileA^[Col, Row] <> 0 then Flag := $11;
              6: if Col = A0 then
                 begin
                   if MAP.MapTileA^[Col, Row] <> 2 then Flag := $13;
                 end
                 else if MAP.MapTileA^[Col, Row] <> 0 then Flag := $11;
              7: if Row = A1 then
                 begin
                   if MAP.MapTileA^[Col, Row] <> 0 then Flag := $11;
                 end
                 else if MAP.MapTileA^[Col, Row] <> 2 then Flag := $13;
            end;
  Join:
  if Flag <> 0 then goto ContinueCol;
  case PTileRec6(MAP.G7372)^[A2].W10 of
                0: if MAP.MapTileC^[Col, Row] <> $10 then Flag := $14;
                1: if (MAP.MapTileC^[Col, Row] >= 8) and (MAP.MapTileC^[Col, Row] <= $B) then Flag := $A;
                2: if (MAP.MapTileC^[Col, Row] < 0) or (MAP.MapTileC^[Col, Row] > 3) then Flag := $15;
                4: if Col = A0 then
                   begin
                     if MAP.MapTileC^[Col, Row] <> $10 then Flag := $14;
                   end
                   else if MAP.MapTileC^[Col, Row] <> 0 then Flag := $15;
                5: if Row = A1 then
                   begin
                     if MAP.MapTileC^[Col, Row] <> 1 then Flag := $15;
                   end
                   else if MAP.MapTileC^[Col, Row] <> $10 then Flag := $14;
                6: if Col = A0 then
                   begin
                     if MAP.MapTileC^[Col, Row] <> 2 then Flag := $15;
                   end
                   else if MAP.MapTileC^[Col, Row] <> $10 then Flag := $14;
                7: if Row = A1 then
                   begin
                     if MAP.MapTileC^[Col, Row] <> $10 then Flag := $14;
                   end
                   else if MAP.MapTileC^[Col, Row] <> 3 then Flag := $15;
                8: if MAP.MapTileMid^[Col, Row] = $C then Flag := $1B;
              end;
ContinueCol:
  Inc(Col);
  goto LoopCol;
NextRow:
  Inc(Row);
  goto LoopRow;
Done:
  ValidateTilePlacement := Flag;
end;


{ ADDRESS: MAIN 0x00060ad2 }
procedure InitializeByteBuffer;
begin
  GetMem(Buffer, $100);
  Buffer^ := 0;
end;

{ ADDRESS: MAIN 0x00060b3d }
function GetByteBufferEntry(var Buffer: PByte6; Index: Byte): Byte;
begin
  if (GetByteBufferCount(@Buffer) >= Index) and (Index > 0) then
    GetByteBufferEntry := Ord(PChar(Buffer)[Index])
  else
    GetByteBufferEntry := $FF;
end;

{ ADDRESS: MAIN 0x00060b76 }
function RemoveByteBufferEntry;
var Cursor: Byte;
begin
  if (GetByteBufferCount(@Buffer) >= Index) and (Index > 0) then
  begin
    RemoveByteBufferEntry := Ord(PChar(Buffer)[Index]);
    for Cursor := Index to GetByteBufferCount(@Buffer) - 1 do
      PChar(Buffer)[Cursor] := PChar(Buffer)[Cursor + 1];
    Dec(Buffer^);
  end
  else
    RemoveByteBufferEntry := $FF;
end;

{ ADDRESS: MAIN 0x00060c01 }
function GetByteBufferCount(Buffer: PPByte6): Byte;
begin
  GetByteBufferCount := Buffer^^;
end;

{ ADDRESS: MAIN 0x00060c18 }
procedure ClearByteBuffer(Buffer: PPByte6);
begin
  Buffer^^ := 0;
end;

{ ADDRESS: MAIN 0x00060c29 }
procedure ReleaseByteBuffer;
begin
  FreeMem(Buffer, $100);
end;

{ ADDRESS: MAIN 0x00060c42 }
procedure WriteByteBuffer;
begin
  {$I-}
  BlockWrite(Stream, Buffer^, $100);
  {$I+}
end;

{ ADDRESS: MAIN 0x00060c62 }
procedure ReadByteBuffer;
begin
  {$I-}
  BlockRead(Stream, Buffer^, $100);
  {$I+}
end;

{ ADDRESS: MAIN 0x00060c82 }
procedure InitializeCoordinateQueue;
begin
  InitializeByteBuffer(PPByte6(@Queue.Values)^);
  InitializeByteBuffer(PPByte6(@Queue.XCoordinates)^);
  InitializeByteBuffer(PPByte6(@Queue.YCoordinates)^);
end;

{ ADDRESS: MAIN 0x00060d20 }
function GetCoordinateQueueEntry;
begin
  Point.X := GetByteBufferEntry(PPByte6(@Queue.XCoordinates)^, Index);
  Point.Y := GetByteBufferEntry(PPByte6(@Queue.YCoordinates)^, Index);
  GetCoordinateQueueEntry := GetByteBufferEntry(PPByte6(@Queue.Values)^, Index);
end;

{ ADDRESS: MAIN 0x00060d71 }
function RemoveCoordinateQueueEntry;
var Value: Byte;
begin
  Value := RemoveByteBufferEntry(PPByte6(@Queue.Values)^, Index);
  if (Value <> $FF) and
     (RemoveByteBufferEntry(PPByte6(@Queue.YCoordinates)^, Index) <> $FF) and
     (RemoveByteBufferEntry(PPByte6(@Queue.XCoordinates)^, Index) <> $FF) then
    RemoveCoordinateQueueEntry := Value
  else
    RemoveCoordinateQueueEntry := $FF;
end;

{ ADDRESS: MAIN 0x00060dcb }
function GetCoordinateQueueCount(Queue: PCoordinateQueuePointers): Byte;
var
  Count: Byte;
begin
  Count := GetByteBufferCount(@Queue^.Values);
  if (GetByteBufferCount(@Queue^.XCoordinates) = Count) and (GetByteBufferCount(@Queue^.YCoordinates) = Count) then
    GetCoordinateQueueCount := Count
  else
    GetCoordinateQueueCount := $FF;
end;

{ ADDRESS: MAIN 0x00060e15 }
procedure ClearCoordinateQueue(Queue: PCoordinateQueuePointers);
begin
  ClearByteBuffer(@Queue^.Values);
  ClearByteBuffer(@Queue^.XCoordinates);
  ClearByteBuffer(@Queue^.YCoordinates);
end;

{ ADDRESS: MAIN 0x00060e42 }
procedure ReleaseCoordinateQueue;
begin
  ReleaseByteBuffer(PPByte6(@Queue.Values)^);
  ReleaseByteBuffer(PPByte6(@Queue.XCoordinates)^);
  ReleaseByteBuffer(PPByte6(@Queue.YCoordinates)^);
end;

{ ADDRESS: MAIN 0x00060e6f }
procedure WriteCoordinateQueue;
begin
  WriteByteBuffer(F, PPByte6(@Queue.Values)^);
  WriteByteBuffer(F, PPByte6(@Queue.XCoordinates)^);
  WriteByteBuffer(F, PPByte6(@Queue.YCoordinates)^);
end;

{ ADDRESS: MAIN 0x00060eab }
procedure ReadCoordinateQueue;
begin
  ReadByteBuffer(F, PPByte6(@Queue.Values)^);
  ReadByteBuffer(F, PPByte6(@Queue.XCoordinates)^);
  ReadByteBuffer(F, PPByte6(@Queue.YCoordinates)^);
end;

{ ADDRESS: MAIN 0x00060f8d }
function SquareInt32;
begin
  SquareInt32 := Value * Value;
end;

{ ADDRESS: MAIN 0x000611a0 }
function FormatScaledInteger(Value: LongInt): string;
var Cents: LongInt; Sign: String[1];
begin
  if Value < 0 then Sign := '-' else Sign := '';
  Value := Abs(Value);
  if Value < $7FFFFFFF div MAP.PLong22(@MAP.TileAnchorB[$100])^ then
    FormatScaledInteger := Sign + FormatGroupedNumberString(IntToStr(Value * MAP.PLong22(@MAP.TileAnchorB[$100])^))
  else
  begin
    Cents := (Value mod 100) * MAP.PLong22(@MAP.TileAnchorB[$100])^;
    Value := (Value div 100) * MAP.PLong22(@MAP.TileAnchorB[$100])^ + Cents div 100;
    Cents := Cents mod 100;
    if Value = 0 then
      FormatScaledInteger := Sign + FormatGroupedNumberString(IntToStr(Cents))
    else if Cents < 10 then
      FormatScaledInteger := Sign + FormatGroupedNumberString(IntToStr(Value) + '0' + IntToStr(Cents))
    else
      FormatScaledInteger := Sign + FormatGroupedNumberString(IntToStr(Value) + IntToStr(Cents));
  end;
end;

{ ADDRESS: MAIN 0x000613da }
function FormatScaledHundredths;
begin
  FormatScaledHundredths := FormatHundredthsString(IntToStr(Value * MAP.PLong22(@MAP.TileAnchorB[$100])^));
end;

{ ADDRESS: MAIN 0x00061418 }
procedure CacheBitmapCanvasHandles;
type PWord6 = ^Word;
begin
  MAP.W5FC0 := Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$2])^).Canvas.Handle;
  MAP.W5FC2 := Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$E])^).Canvas.Handle;
  PWord6(@MAP.Pad5FC4[$0])^ := Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$12])^).Canvas.Handle;
  PWord6(@MAP.Pad5FC4[$2])^ := Graphics.TBitmap(PPtr6(@MAP.Pad6032[$8])^).Canvas.Handle;
  PWord6(@MAP.Pad5FC4[$4])^ := Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$16])^).Canvas.Handle;
  PWord6(@MAP.Pad5FC4[$6])^ := Graphics.TBitmap(PPtr6(@MAP.Pad6032[$C])^).Canvas.Handle;
  MAP.W5FCE := Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$A])^).Canvas.Handle;
  PWord6(@MAP.Pad5FD0[$2])^ := Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$1A])^).Canvas.Handle;
  PWord6(@MAP.Pad5FD0[$6])^ := Graphics.TBitmap(PPtr6(@MAP.Pad6032[$4])^).Canvas.Handle;
  PWord6(@MAP.Pad5FD0[$E])^ := Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$6])^).Canvas.Handle;
end;

{ ADDRESS: MAIN 0x0006154c }
procedure NormalizeMapPoint(Position: LongInt; var Point: TMapPoint);
type TPackedMapPointView = packed record X, Y: Integer; end;
var
  Coordinates: TPackedMapPointView absolute Position;
  CellOffset: Integer;
  Kind: Word;
  FootprintWidth: Integer;
  UnusedStackWord: Word;
begin
  Kind := MapTileMid^[Coordinates.X, Coordinates.Y];
  CellOffset := G5510^[Coordinates.X, Coordinates.Y] mod PSel6(Sel10Board)^[Kind].W0A;
  FootprintWidth := PSel6(Sel10Board)^[Kind].W6;
  Point.X := Coordinates.X - (CellOffset mod FootprintWidth);
  Point.Y := Coordinates.Y - (CellOffset div FootprintWidth);
end;

{$F-}
{ ADDRESS: MAIN 0x000615d2 }
function IsRegionTileEligible(RegionId, Row, Column: Word): Boolean;
type
  TMapTileKindView = packed record
    Pad0: array[0..9] of Byte;
    ClassID: Word;
    Tail: array[0..7] of Byte;
  end;
  TMapTileKindViews = array[0..0] of TMapTileKindView;
  PMapTileKindViews = ^TMapTileKindViews;
var Eligible: Boolean;
begin
  Eligible := False;
  if IsValidMapPoint(Integer(Row), Integer(Column)) and
     (GetRegionIdAtCell(Integer(Row), Integer(Column)) = RegionId) then
    if (MAP.MapTileA^[Row, Column] >= $A) and (MAP.MapTileA^[Row, Column] <= $3A) then
      Eligible := True
    else if (MAP.MapTileMid^[Row, Column] <= $7F) and
      ((PMapTileKindViews(MAP.G7372)^[MAP.MapTileMid^[Row, Column]].ClassID = 9) or
       (PMapTileKindViews(MAP.G7372)^[MAP.MapTileMid^[Row, Column]].ClassID = $A)) then
      Eligible := True;
  IsRegionTileEligible := Eligible;
end;
{$F+}

{ ADDRESS: MAIN 0x000616a2 }
function GetRegionTileRangeFlag(RegionId, Row, Column: Integer): Byte;
var
  MatchesRange: Byte;
begin
  MatchesRange := 0;
  if IsValidMapPoint(Row, Column) and (GetRegionIdAtCell(Row, Column) = RegionId) and
     (MapTileA^[Row, Column] >= $0A) and (MapTileA^[Row, Column] <= $3A) then
    MatchesRange := 1;
  GetRegionTileRangeFlag := MatchesRange;
end;

{ ADDRESS: MAIN 0x00061706 }
function FindEligibleRegionTileDistance(FirstRow, FirstColumn, LastRow, LastColumn: Integer): Word;
var
  RegionId, ScanRow, ScanColumn, Distance: Integer;
  Found, UnusedStackByte: Byte;
begin
  RegionId := GetRegionIdAtCell(FirstRow, FirstColumn);
  Found := 0;
  Distance := 1;
  while (Found = 0) and (Distance < 5) do begin
    for ScanRow := FirstRow - Distance to LastRow + Distance do begin
      if IsRegionTileEligible(RegionId, ScanRow, FirstColumn - Distance) then begin
        Found := 1;
        FindEligibleRegionTileDistance := Distance;
      end;
      if IsRegionTileEligible(RegionId, ScanRow, LastColumn + Distance) then begin
        Found := 1;
        FindEligibleRegionTileDistance := Distance;
      end;
    end;
    for ScanColumn := FirstColumn - Distance + 1 to LastColumn + Distance - 1 do begin
      if IsRegionTileEligible(RegionId, FirstRow - Distance, ScanColumn) then begin
        Found := 1;
        FindEligibleRegionTileDistance := Distance;
      end;
      if IsRegionTileEligible(RegionId, LastRow + Distance, ScanColumn) then begin
        Found := 1;
        FindEligibleRegionTileDistance := Distance;
      end;
    end;
    Inc(Distance);
  end;
  if Found = 0 then
    FindEligibleRegionTileDistance := $FFFF;
end;

{ ADDRESS: MAIN 0x0006180d }
function GetCoarseMapValue(Row, Column: Integer): Byte;
begin
  if (Row >= 0) and (Row <= $FA) and (Column >= 0) and (Column <= $FA) then
    GetCoarseMapValue := CoarseMapValues^[Row div 2, Column div 2]
  else
    GetCoarseMapValue := 0;
end;

{ ADDRESS: MAIN 0x0006185d }
procedure ScaleCoarseMapDiamondAndRedraw(A0, A1: Integer; A2, A3: LongInt; A4: Byte);
var HX, HY, I, J, F, D, Reserved: LongInt;
begin
  if A2 = 100 then Exit;
  HX := A0 div 2;
  HY := A1 div 2;
  for I := MaxInt32(0, HX - A3) to MinInt32(125, HX + A3) do
    for J := MaxInt32(0, HY - A3) to MinInt32(125, HY + A3) do
    begin
      D := Abs(HX - I) + Abs(HY - J);
      F := (A2 - 100) * MaxInt32(0, A3 + 1 - D) div (A3 + 1) + 100;
      if A4 <> 0 then F := (F div 2 + 10000) div F;
      MAP.CoarseMapValues^[I, J] := Byte(MaxInt32(2,
        MinInt32(255, (MAP.CoarseMapValues^[I, J] * F + 50) div 100)));
    end;
  UEBERMAP.Proc23_15C4(Word(MaxInt32(0, A0 - A3)),
    Word(MaxInt32(0, A1 - A3)), Word(MinInt32(250, A0 + A3)),
    Word(MinInt32(250, A1 + A3)), @PByte6(MAP.G723A)^);
end;

{$F-}
{ ADDRESS: MAIN 0x00061ae9 }
procedure ScaleCoarseMapDiamond(A0, A1: Integer; A2, A3: LongInt; A4: Byte);
var HX, HY, I, J, F, D, Reserved: LongInt;
begin
  if A2 = 100 then Exit;
  HX := A0 div 2;
  HY := A1 div 2;
  for I := MaxInt32(0, HX - A3) to MinInt32(125, HX + A3) do
    for J := MaxInt32(0, HY - A3) to MinInt32(125, HY + A3) do
    begin
      D := Abs(HX - I) + Abs(HY - J);
      F := (A2 - 100) * MaxInt32(0, A3 + 1 - D) div (A3 + 1) + 100;
      if A4 <> 0 then F := (F div 2 + 10000) div F;
      MAP.CoarseMapValues^[I, J] := Byte(MaxInt32(2,
        MinInt32(255, (MAP.CoarseMapValues^[I, J] * F + 50) div 100)));
    end;
end;
{$F+}

{ ADDRESS: MAIN 0x00061d10 }
procedure ApplyTileCoarseMapEffect(A0, A1: Integer; A2, A3: Byte);
begin
  ScaleCoarseMapDiamond(
    PTileTbl6(MAP.Sel10Board)^[A2].W6 div 2 + A0,
    PTileTbl6(MAP.Sel10Board)^[A2].W8 div 2 + A1,
    PTileRec6(MAP.G7372)^[A2].W12,
    MaxInt32(1, MinInt32(MAP.G64BF shr 1,
      Abs(PTileRec6(MAP.G7372)^[A2].W12 - $64) div 6)),
    A3);
end;

{ ADDRESS: MAIN 0x00061daa }
procedure ScaleCoarseMapAtPoint;
begin
  ScaleCoarseMapDiamond(A0, A1, A2, 3, 0);
end;

{ ADDRESS: MAIN 0x00061dc6 }
procedure ApplyTileCoarseMapEffectAndRedraw(A0, A1: Integer; A2, A3: Byte);
begin
  ScaleCoarseMapDiamondAndRedraw(
    PTileTbl6(MAP.Sel10Board)^[A2].W6 div 2 + A0,
    PTileTbl6(MAP.Sel10Board)^[A2].W8 div 2 + A1,
    PTileRec6(MAP.G7372)^[A2].W12,
    MaxInt32(1, MinInt32(MAP.G64BF shr 1,
      Abs(PTileRec6(MAP.G7372)^[A2].W12 - $64) div 6)),
    A3);
end;

{ ADDRESS: MAIN 0x00061fdb }
function GetMaxCellHeight(Row, Column: SmallInt): Byte;
begin
  if (Row <= 0) or (Row >= $FA) or (Column <= 0) or (Column >= $FA) then
    GetMaxCellHeight := 0
  else
    GetMaxCellHeight := MaxInt32(Map0^[Row, Column],
      MaxInt32(Map0^[Row - 1, Column],
        MaxInt32(Map0^[Row, Column - 1], Map0^[Row - 1, Column - 1])));
end;

{ ADDRESS: MAIN 0x0006208d }
function GetMinCellHeight(Row, Column: SmallInt): Byte;
begin
  if (Row <= 0) or (Row >= $FA) or (Column <= 0) or (Column >= $FA) then
    GetMinCellHeight := 0
  else
    GetMinCellHeight := MinInt32(Map0^[Row, Column],
      MinInt32(Map0^[Row - 1, Column],
        MinInt32(Map0^[Row, Column - 1], Map0^[Row - 1, Column - 1])));
end;

{ ADDRESS: MAIN 0x0006213f }
procedure RestoreInfoImageStrip;
var Dst, Src: Word;
begin
  Src := Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$2A])^).Canvas.Handle;
  Dst := DATWIN.THauptschirm(MAP.P6532).InfoImage.Canvas.Handle;
  BitBlt(Dst, Left, 0, Width, DATWIN.THauptschirm(MAP.P6532).InfoImage.Height,
    Src, Left, 0, SRCCOPY);
end;

{ ADDRESS: MAIN 0x000621a8 }
procedure RestoreStatusImageStrip;
var Dst, Src: Word;
begin
  Src := Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$2E])^).Canvas.Handle;
  Dst := DATWIN.THauptschirm(MAP.P6532).Statusimage.Canvas.Handle;
  BitBlt(Dst, Left, 0, Width, DATWIN.THauptschirm(MAP.P6532).Statusimage.Height,
    Src, Left, 0, SRCCOPY);
end;

{ ADDRESS: MAIN 0x00062211 }
procedure DrawSignedInfoText;
begin
  RestoreInfoImageStrip(0, $98);
  if S[1] = '-' then
    DrawBitmapText(DATWIN.THauptschirm(MAP.P6532).InfoImage, $B, 4, 1, $78, 1, 2, S)
  else
    DrawBitmapText(DATWIN.THauptschirm(MAP.P6532).InfoImage, $A, 4, 1, $78, 1, 2, S);
end;

{ ADDRESS: MAIN 0x0006228d }
procedure DrawRightInfoText;
begin
  RestoreInfoImageStrip($190, $280);
  DrawBitmapText(DATWIN.THauptschirm(MAP.P6532).InfoImage, $A, $1C2, 1, $B6, 1, 2, S);
end;

{ ADDRESS: MAIN 0x000622de }
procedure DrawStatusText;
begin
  RestoreStatusImageStrip(0, $DC);
  DrawBitmapText(DATWIN.THauptschirm(MAP.P6532).Statusimage, $B, 2, 0, $C8, 1, 1, S);
end;

{ ADDRESS: MAIN 0x0006232d }
procedure ShowStatusMessage;
begin
  DataVal.G009A := $14;
  DrawStatusText(PMessageSlots6(MAP.G734A)^[MessageIndex]);
  SOUND.Proc20_30B6($C);
end;

{ ADDRESS: MAIN 0x0006235a }
procedure ShowTileStatusMessage;
type
  TTileMessages6 = array[0..126] of String;
  PTileMessages6 = ^TTileMessages6;
var Kind: Byte;
begin
  Kind := MAP.MapTileMid^[Row, Column];
  if Kind < $7F then
  begin
    if Kind <> $C then
    begin
      DataVal.G009A := $14;
      DrawStatusText(PTileMessages6(MAP.G7366)^[Kind] + ' ' +
        PMessageSlots6(MAP.G734A)^[30]);
      SOUND.Proc20_30B6($C);
    end;
  end
  else
    ShowStatusMessage(1);
end;

{ ADDRESS: MAIN 0x000623d3 }
procedure DrawBitmapText(Image: Pointer; FontIndex: Word; Left, Top, Width: Integer;
              RefreshAfterDraw: Byte; TextAlignment: Word; Text: string);
            label Finish, InitializeNextLine, CheckRemainingText, ScanLineText, CheckFirstLine, CheckCurrentSpace,
  CheckOverflow,
                  WrapAtLastSpace, FinishLine, CheckCompleteText, AlignWrappedLine, ResetLineWidth,
  AlignSingleCharacter,
                  BeginRendering, RefreshImage, StoreLineCount;
            type TTextLine = packed record EndIndex, OffsetX: Integer; end;
            var
              TargetCanvasHandle, CharacterIndex, BreakOrLineIndex, WidthOrCursorX, LineIndex, SavedWidthOrLineCount:
  Integer;
              Lines: array[0..9] of TTextLine;
              NoWordBreak, FitsFirstLine: Byte;
            begin
              if Length(Text) <= 0 then
                goto Finish;
              TargetCanvasHandle := TImage(@PByte6(Image)^).Canvas.Handle;
              MAP.FontCanvasHandle := Graphics.TBitmap(MAP.FontBitmap).Canvas.Handle;
              CharacterIndex := 0;
              goto InitializeNextLine;
              repeat
                Inc(CharacterIndex);
              InitializeNextLine:
                Lines[CharacterIndex].EndIndex := 0;
                Lines[CharacterIndex].OffsetX := 0;
              until CharacterIndex = 9;
              CharacterIndex := 1;
              BreakOrLineIndex := 1;
              LineIndex := 0;
              WidthOrCursorX := 0;
              SavedWidthOrLineCount := 0;
              Lines[0].EndIndex := 0;
              Lines[1].EndIndex := 1;
              Lines[0].OffsetX := 0;
              Lines[1].OffsetX := 0;
              NoWordBreak := 1;
              if Length(Text) <= 1 then
                goto AlignSingleCharacter;
            CheckRemainingText:
              if Length(Text) <= CharacterIndex then
                goto StoreLineCount;
            ScanLineText:
              while (PGlyphByteTable(MAP.FontGlyphAdvances)^[Ord(Text[CharacterIndex])] + WidthOrCursorX <= Width)
  and (Length(Text) > CharacterIndex) do
              begin
                if Text[CharacterIndex] = ' ' then
                begin
                  BreakOrLineIndex := CharacterIndex;
                  SavedWidthOrLineCount := WidthOrCursorX;
                  NoWordBreak := 0;
                end;
                WidthOrCursorX := WidthOrCursorX + PGlyphByteTable(MAP.FontGlyphAdvances)^[Ord(Text[CharacterIndex])];
                Inc(CharacterIndex);
              end;
            CheckFirstLine:
              if (Length(Text) <= CharacterIndex) and (LineIndex = 0) then
                FitsFirstLine := 1
              else
                FitsFirstLine := 0;
              if Length(Text) <= BreakOrLineIndex then
                goto FinishLine;
            CheckCurrentSpace:
              if Text[CharacterIndex] = ' ' then
                goto FinishLine;
              if Length(Text) <= CharacterIndex then
                goto FinishLine;
            CheckOverflow:
              if PGlyphByteTable(MAP.FontGlyphAdvances)^[Ord(Text[CharacterIndex])] + WidthOrCursorX <= Width then
                goto FinishLine;
            WrapAtLastSpace:
              CharacterIndex := BreakOrLineIndex;
              WidthOrCursorX := SavedWidthOrLineCount;
              if NoWordBreak = 1 then
                CharacterIndex := Length(Text);
              Inc(LineIndex);
              Lines[LineIndex].EndIndex := CharacterIndex;
              case TextAlignment of
                1:
                  Lines[LineIndex].OffsetX := (Width - WidthOrCursorX) div 2;
                2:
                  Lines[LineIndex].OffsetX := Width - WidthOrCursorX;
              else
                Lines[LineIndex].OffsetX := 0;
              end;
              goto ResetLineWidth;
            FinishLine:
              if NoWordBreak <> 0 then
                CharacterIndex := Length(Text);
              Inc(LineIndex);
              Lines[LineIndex].EndIndex := CharacterIndex;
              if NoWordBreak = 0 then
                goto CheckCompleteText;
              case TextAlignment of
                1:
                  Lines[LineIndex].OffsetX := (Width - WidthOrCursorX -
  PGlyphByteTable(MAP.FontGlyphAdvances)^[Ord(Text[CharacterIndex])]) div 2;
                2:
                  Lines[LineIndex].OffsetX := Width - WidthOrCursorX -
  PGlyphByteTable(MAP.FontGlyphAdvances)^[Ord(Text[CharacterIndex])];
              else
                Lines[LineIndex].OffsetX := 0;
              end;
              goto ResetLineWidth;
            CheckCompleteText:
              if FitsFirstLine <> 0 then
              begin
                case TextAlignment of
                  1:
                    Lines[LineIndex].OffsetX := (Width - WidthOrCursorX -
  PGlyphByteTable(MAP.FontGlyphAdvances)^[Ord(Text[CharacterIndex])]) div 2;
                  2:
                    Lines[LineIndex].OffsetX := Width - WidthOrCursorX -
  PGlyphByteTable(MAP.FontGlyphAdvances)^[Ord(Text[CharacterIndex])];
                else
                  Lines[LineIndex].OffsetX := 0;
                end;
                goto ResetLineWidth;
              end;
            AlignWrappedLine:
              case TextAlignment of
                1:
                  Lines[LineIndex].OffsetX := (Width - WidthOrCursorX) div 2;
                2:
                  Lines[LineIndex].OffsetX := Width - WidthOrCursorX -
  PGlyphByteTable(MAP.FontGlyphAdvances)^[Ord(Text[CharacterIndex])];
              else
                Lines[LineIndex].OffsetX := 0;
              end;
            ResetLineWidth:
              WidthOrCursorX := 0;
              goto CheckRemainingText;
            StoreLineCount:
              SavedWidthOrLineCount := LineIndex;
              goto BeginRendering;
            AlignSingleCharacter:
              LineIndex := 1;
              case TextAlignment of
                1:
                  Lines[LineIndex].OffsetX := (Width - PGlyphByteTable(MAP.FontGlyphAdvances)^[Ord(Text[1])]) div 2;
                2:
                  Lines[LineIndex].OffsetX := Width - PGlyphByteTable(MAP.FontGlyphAdvances)^[Ord(Text[1])];
              else
                Lines[LineIndex].OffsetX := 0;
              end;
            BeginRendering:
              LineIndex := 1;
              WidthOrCursorX := Left + Lines[LineIndex].OffsetX;
              for BreakOrLineIndex := 0 to SavedWidthOrLineCount do
              begin
                for CharacterIndex := Lines[LineIndex - 1].EndIndex + 1 to Lines[LineIndex].EndIndex do
                begin
                  WinProcs.BitBlt(TargetCanvasHandle, WidthOrCursorX, Top, $C, $E, MAP.FontCanvasHandle,
                    PGlyphByteTable(MAP.FontGlyphColumns)^[Ord(Text[CharacterIndex])] * 12, 0, SRCAND);
                  WinProcs.BitBlt(TargetCanvasHandle, WidthOrCursorX, Top, $C, $E, MAP.FontCanvasHandle,
                    PGlyphByteTable(MAP.FontGlyphColumns)^[Ord(Text[CharacterIndex])] * 12, FontIndex * 14, SRCINVERT);
                  WidthOrCursorX := WidthOrCursorX + PGlyphByteTable(MAP.FontGlyphAdvances)^[Ord(Text[CharacterIndex])];
                end;
                Inc(LineIndex);
                Top := Top + $E;
                WidthOrCursorX := Left + Lines[LineIndex].OffsetX;
              end;
            RefreshImage:
              if RefreshAfterDraw <> 0 then
                TImage(@PByte6(Image)^).Refresh;
            Finish:
            end;

{$F-}
{$I-}
{ ADDRESS: MAIN 0x00062972 }
procedure LoadFontMetrics;
type PString6 = ^String;
var I, J: Integer; F: Text; S: String;
begin
  Assign(F, PString6(@MAP.G4DE2)^ + 'fontdat1.dat');
  Reset(F);
  for I := 0 to 31 do
  begin
    if not Eof(F) then ReadLn(F, S) else Halt(0);
    for J := 0 to 7 do
    begin
      PGlyphByteTable(MAP.FontGlyphColumns)^[I * 8 + J] := Byte(StrToInt(Copy(S, 1, 5)));
      Delete(S, 1, 5);
    end;
  end;
  Close(F);
  Assign(F, PString6(@MAP.G4DE2)^ + 'fontdat2.dat');
  Reset(F);
  for I := 0 to 31 do
  begin
    if not Eof(F) then ReadLn(F, S) else Halt(0);
    for J := 0 to 7 do
    begin
      PGlyphByteTable(MAP.FontGlyphAdvances)^[I * 8 + J] := Byte(StrToInt(Copy(S, 1, 5)));
      Delete(S, 1, 5);
    end;
  end;
  Close(F);
end;
{$I+}
{$F+}

{ ADDRESS: MAIN 0x00062b19 }
procedure InitializeFontResources;
type PString6 = ^String;
begin
  MAP.FontBitmap := Pointer(Graphics.TBitmap.Create);
  Graphics.TBitmap(MAP.FontBitmap).LoadFromFile(PString6(@MAP.G4F98)^ + 'font.BMP');
  GetMem(MAP.FontGlyphAdvances, $100);
  GetMem(MAP.FontGlyphColumns, $100);
  LoadFontMetrics;
end;

{ ADDRESS: MAIN 0x00062b7e }
procedure ReleaseFontResources;
begin
  TObject(MAP.FontBitmap).Free;
  FreeMem(MAP.FontGlyphAdvances, $100);
  FreeMem(MAP.FontGlyphColumns, $100);
end;

{ ADDRESS: MAIN 0x00062bae }
procedure WriteGameCalendar;
begin
  WriteCalendarDate(Stream, PCalendarFieldsView(MAP.GameCalendar)^);
end;

{ ADDRESS: MAIN 0x00062bc5 }
procedure ReadGameCalendar;
begin
  ReadCalendarDate(Stream, PCalendarFieldsView(MAP.GameCalendar)^);
end;

{$F-}
{ ADDRESS: MAIN 0x00062bdc }
procedure InitializeIsometricCoordinateGrid;
type
  PPair2_6 = ^TPair2;
  TCoordGrid6 = array[0..10, 0..60] of TPair2;
  PCoordGrid6 = ^TCoordGrid6;
{ Preserve the native $18-byte frame and counters at bp-$C and bp-$E. }
var
  ReservedBefore: array[0..9] of Byte;
  Col, Row: Integer;
  ReservedAfter: array[0..9] of Byte;
begin
  MAP.W5530 := $14;
  MAP.W5532 := $14;
  PPair2_6(@MAP.P604C)^.X := $14;
  PPair2_6(@MAP.P604C)^.Y := $14;
  for Row := 0 to 60 do
    for Col := 0 to 10 do
    begin
      PCoordGrid6(@MAP.Pad5536)^[Col, Row].X := (Row + 1) div 2 + Col;
      PCoordGrid6(@MAP.Pad5536)^[Col, Row].Y := -Col + Row div 2;
    end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00062c5f }
procedure AllocateMapLayers;
begin
  GetMem(MAP.Map0, $F619);
  GetMem(MAP.MapTileC, $F619);
  GetMem(MAP.MapTileA, $F619);
  GetMem(MAP.MapTileMid, $F619);
  GetMem(MAP.G5510, $F619);
  GetMem(MAP.G5514, $F619);
  GetMem(MAP.G5518, $F619);
  GetMem(MAP.HalfMap, $F714);
  GetMem(MAP.CoarseMapValues, $3E04);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00062ceb }
procedure ReleaseMapLayers;
begin
  FreeMem(MAP.Map0, $F619);
  FreeMem(MAP.MapTileC, $F619);
  FreeMem(MAP.MapTileA, $F619);
  FreeMem(MAP.MapTileMid, $F619);
  FreeMem(MAP.G5510, $F619);
  FreeMem(MAP.G5514, $F619);
  FreeMem(MAP.G5518, $F619);
  FreeMem(MAP.HalfMap, $F714);
  FreeMem(MAP.CoarseMapValues, $3E04);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00062d80 }
procedure AllocateGameDataTables;
begin
  GetMem(PPtr6(@MAP.Pad54F6)^, $3F18);
  GetMem(MAP.Sel10Board, $7F0);
  GetMem(PPtr6(@MAP.Pad54DC[6])^, $69C);
  GetMem(MAP.Tbl54E6, $17C);
  GetMem(PPtr6(@MAP.Pad54DC[2])^, $63C);
  GetMem(PPtr6(@MAP.Pad54EA)^, $21C);
  GetMem(PPtr6(@MAP.Pad54EA[4])^, $1E0);
  GetMem(MAP.G736E, $7F0);
  GetMem(MAP.G7372, $9EC);
  GetMem(MAP.G734A, $1F00);
  GetMem(MAP.G7366, $7F00);
  GetMem(MAP.G736A, $7F00);
  GetMem(MAP.G7362, $800);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00062e48 }
procedure LoadGameDataTables;
begin
  HAUS.Proc9_2DFF;
  HAUS.Proc9_2ED8;
  HAUS.Proc9_2FBD;
  HAUS.Proc9_3098;
  HAUS.Proc9_3172;
  HAUS.Proc9_3256;
  HAUS.Proc9_3339;
  HAUS.Proc9_341C;
  HAUS.Proc9_34EE;
  HAUS.Proc9_387C;
  HAUS.Proc9_358F;
  HAUS.Proc9_36B2;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00062e89 }
procedure InitializeGameDataTables;
begin
  AllocateGameDataTables;
  LoadGameDataTables;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00062e94 }
procedure ReleaseGameDataTables;
begin
  Far19C(PPtr6(@MAP.Pad54F6)^, $3F18);
  Far19C(PPtr6(@MAP.Sel10Board)^, $7F0);
  Far19C(PPtr6(@MAP.Pad54DC[6])^, $69C);
  Far19C(PPtr6(@MAP.Tbl54E6)^, $17C);
  Far19C(PPtr6(@MAP.Pad54DC[2])^, $63C);
  Far19C(PPtr6(@MAP.Pad54EA)^, $21C);
  Far19C(PPtr6(@MAP.Pad54EA[4])^, $1E0);
  Far19C(MAP.G7366, $7F00);
  Far19C(MAP.G736A, $7F00);
  Far19C(MAP.G7362, $800);
  Far19C(MAP.G736E, $7F0);
  Far19C(MAP.G7372, $9EC);
  Far19C(MAP.G734A, $1F00);
end;
{$F+}

procedure Far19C(A0: Pointer; A1: Word);
begin
end;

{$F-}
{ ADDRESS: MAIN 0x0006307a }
procedure LoadGameBitmaps;
type PString6 = ^String;
begin
  PPtr6(@MAP.Pad5FE4[$1E])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad6032[$C])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$2A])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$2E])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$26])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$22])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$36])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$3A])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$32])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$3E])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$42])^ := Pointer(Graphics.TBitmap.Create);
  MAP.G602A := Pointer(Graphics.TBitmap.Create);
  MAP.G602E := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad6032[$4])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad6032[$8])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$2])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$6])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$A])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$E])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$12])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$16])^ := Pointer(Graphics.TBitmap.Create);
  PPtr6(@MAP.Pad5FE4[$1A])^ := Pointer(Graphics.TBitmap.Create);
  HIGHSCOR.Proc8_376E(9, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$1E])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'second.bmp');
  HIGHSCOR.Proc8_376E(11, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad6032[$C])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'auto.bmp');
  HIGHSCOR.Proc8_376E(13, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$2A])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'statusle.bmp');
  HIGHSCOR.Proc8_376E(15, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$2E])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'infolei.bmp');
  HIGHSCOR.Proc8_376E(16, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$26])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'buttoff.bmp');
  HIGHSCOR.Proc8_376E(18, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$22])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'button.bmp');
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$36])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'scronosu.BMP');
  HIGHSCOR.Proc8_376E(20, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$3A])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'scroweos.BMP');
  HIGHSCOR.Proc8_376E(22, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$32])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'scroll1.BMP');
  HIGHSCOR.Proc8_376E(24, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$3E])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'scrbutno.BMP');
  HIGHSCOR.Proc8_376E(25, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$42])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'scrbutsu.BMP');
  HIGHSCOR.Proc8_376E(26, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(MAP.G602A).LoadFromFile(PString6(@MAP.G4F98)^ + 'scrbutwe.BMP');
  HIGHSCOR.Proc8_376E(27, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(MAP.G602E).LoadFromFile(PString6(@MAP.G4F98)^ + 'scrbutos.BMP');
  HIGHSCOR.Proc8_376E(28, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad6032[$4])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'groundan.BMP');
  HIGHSCOR.Proc8_376E(30, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad6032[$8])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'granim2.BMP');
  HIGHSCOR.Proc8_376E(33, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$2])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'gfxPalm2.BMP');
  HIGHSCOR.Proc8_376E(35, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$6])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'gfxflug.BMP');
  HIGHSCOR.Proc8_376E(37, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$A])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'gfxgroun.BMP');
  HIGHSCOR.Proc8_376E(40, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$E])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'gfxhaus1.BMP');
  HIGHSCOR.Proc8_376E(42, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$12])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'gfxhaus6.BMP');
  HIGHSCOR.Proc8_376E(45, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$16])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'gfxhaus5.BMP');
  HIGHSCOR.Proc8_376E(47, @PByte6(MAP.G71F2[15])^);
  Graphics.TBitmap(PPtr6(@MAP.Pad5FE4[$1A])^).LoadFromFile(PString6(@MAP.G4F98)^ + 'gfxhaus9.BMP');
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000636e5 }
procedure InitializeGameSubsystems;
type
  TPair6 = packed record Lo, Hi: Word; end;
  PPair6 = ^TPair6;
begin
  Screen.Cursor := -13;
  MAP.W6056 := 22;
  DATEN.Proc2_2FA9;
  MAP.GameCalendar := New(PCalendarState, Initialize);
  HIGHSCOR.Proc8_376E(55, @PByte6(MAP.G71F2[15])^);
  ABRECHNE.Proc1_57DC;
  HIGHSCOR.Proc8_376E(57, @PByte6(MAP.G71F2[15])^);
  ANIM.Proc17_868C;
  HIGHSCOR.Proc8_376E(60, @PByte6(MAP.G71F2[15])^);
  BAUEN.InitializeBuildState;
  HIGHSCOR.Proc8_376E(62, @PByte6(MAP.G71F2[15])^);
  AUKTION.Proc5_361F;
  HIGHSCOR.Proc8_376E(65, @PByte6(MAP.G71F2[15])^);
  HIGHSCOR.Proc8_154D;
  HIGHSCOR.Proc8_376E(67, @PByte6(MAP.G71F2[15])^);
  SEG15.Proc15_3271;
  HIGHSCOR.Proc8_376E(70, @PByte6(MAP.G71F2[15])^);
  HAUS.Proc9_1FFD;
  HIGHSCOR.Proc8_376E(72, @PByte6(MAP.G71F2[15])^);
  AUKTION.Proc5_2449;
  HIGHSCOR.Proc8_376E(75, @PByte6(MAP.G71F2[15])^);
  BAUFEN.Proc3_2FA2(BAUFEN.TBuildHit3(MAP.P6516^));
  HIGHSCOR.Proc8_376E(77, @PByte6(MAP.G71F2[15])^);
  UEBERMAP.Proc23_4538(UEBERMAP.POver23(@PByte6(MAP.G723A)^)^);
  HIGHSCOR.Proc8_376E(80, @PByte6(MAP.G71F2[15])^);
  KOMPASS.InitializeInfoBox(PByte6(MAP.P65FC)^);
  HIGHSCOR.Proc8_376E(82, @PByte6(MAP.G71F2[15])^);
  GELD.InitializeFinanceWindow(PByte6(PPtr6(@MAP.G6F04)^)^);
  HIGHSCOR.Proc8_376E(85, @PByte6(MAP.G71F2[15])^);
  DATEN.Proc2_3AB4;
  HIGHSCOR.Proc8_376E(90, @PByte6(MAP.G71F2[15])^);
  DARSTELL.Proc10_2D4C;
  HIGHSCOR.Proc8_376E(92, @PByte6(MAP.G71F2[15])^);
  SOUND.Proc20_0F6C;
  HIGHSCOR.Proc8_376E(94, @PByte6(MAP.G71F2[15])^);
  BAUFEN.Proc3_37DE;
  HIGHSCOR.Proc8_376E(96, @PByte6(MAP.G71F2[15])^);
  HIGHSCOR.Proc8_3D02(@HIGHSCOR.TBitmapForm8(PPtr6(@MAP.TileAnchorB[$FC])^^));
  HIGHSCOR.Proc8_376E(98, @PByte6(MAP.G71F2[15])^);
  HIGHSCOR.Proc8_3183(@Byte(PPtr6(@MAP.G6EE0)^^));
  HIGHSCOR.Proc8_376E(99, @PByte6(MAP.G71F2[15])^);
  KOMPASS.TKompassform(MAP.G6620).InitializeCompass;
  Screen.Cursor := crDefault;
end;
{$F+}

{ ADDRESS: MAIN 0x000638a3 }
procedure InitializeGameResources;
begin
  Randomize;
  DUMMY.Proc0_3C01(G6624^);
  DATEN.Proc2_064A;
  Proc22_5788;
  AllocateMapLayers;
  InitializeGameDataTables;
  InitializeIsometricCoordinateGrid;
  InitializeFontResources;
  SOUND.Proc20_2F5E;
  DATWIN.Proc4_3EA6;
end;

{ ADDRESS: MAIN 0x000638da }
procedure ReleaseGameResources;
begin
  ReleaseGameDataTables;
  Proc22_582A;
  ReleaseMapLayers;
  DATEN.Proc2_0765;
  STATEIO.Proc0_1E9B;
  ReleaseFontResources;
  SOUND.Proc20_2577;
  DATWIN.Proc4_3F02;
  DUMMY.Proc0_3CEC(G6624^);
end;

{ ADDRESS: MAIN 0x0006390e }
procedure GenerateMapWithBusyCursor;
begin
  Screen.Cursor := -13;
  MAP.Proc22_52D4;
  Screen.Cursor := crDefault;
end;

{ ADDRESS: MAIN 0x00063932 }
procedure LoadGameResources;
begin
  HIGHSCOR.Proc8_376E(1, @PByte6(MAP.G71F2[15])^);
  LoadGameDataTables;
  HIGHSCOR.Proc8_376E(7, @PByte6(MAP.G71F2[15])^);
  LoadGameBitmaps;
  HIGHSCOR.Proc8_376E($32, @PByte6(MAP.G71F2[15])^);
  InitializeGameSubsystems;
  HIGHSCOR.Proc8_376E($64, @PByte6(MAP.G71F2[15])^);
end;

{ ADDRESS: MAIN 0x00063974 }
procedure ReleaseGameSession;
type
  PFinance6 = ^TRec38D2;
begin
  DataVal.G0056 := 0;
  DATWIN.Proc4_24A0;
  TForm(PPtr6(@MAP.Pad6600[0])^).Hide;
  AUKTION.Proc5_38F8;
  BAUFEN.Proc3_3203(BAUFEN.TBuildHit3(MAP.P6516^));
  SEG15.Proc15_33C6;
  ANIM.Proc17_88BB;
  BAUEN.ReleaseBuildState;
  HAUS.Proc9_249D;
  AUKTION.Proc5_24F1;
  UEBERMAP.Proc23_4B29(UEBERMAP.TOver23(MAP.G723A^));
  KOMPASS.Proc7_2302(TForm(@PByte6(MAP.P65FC)^));
  BAUFEN.Proc3_3814;
  GELD.Proc14_38D2(PFinance6(MAP.G6F04)^);
  ABRECHNE.Proc1_582F;
  DATEN.Proc2_3E75;
  SOUND.Proc20_0FEC;
  DARSTELL.Proc10_2DF8;
  HIGHSCOR.Proc8_3DB1(@HIGHSCOR.TBlk8(PPtr6(@MAP.TileAnchorB[$FC])^^));
  HIGHSCOR.Proc8_315C(@PByte6(MAP.G6EE0)^);
  KOMPASS.Proc7_30B7(KOMPASS.PBlk7(@PByte6(MAP.G6620)^));
  FreeMem(MAP.GameCalendar, SizeOf(TCalendarState));
  TObject(PPtr6(@MAP.Pad5FE4[$2])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$6])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$A])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$E])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$12])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$16])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$1A])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$3E])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$42])^).Free;
  TObject(MAP.G602A).Free;
  TObject(MAP.G602E).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$1E])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$2A])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$26])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$22])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$36])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$3A])^).Free;
  TObject(PPtr6(@MAP.Pad5FE4[$32])^).Free;
  TObject(PPtr6(@MAP.Pad6032[$C])^).Free;
  TObject(PPtr6(@MAP.Pad6032[$4])^).Free;
  ReleaseGameResources;
end;

{ ADDRESS: MAIN 0x00063c0f }
procedure CloseCreditsFromButton;
begin
  CloseCredits(@PByte6(MAP.G71F2[16])^);
end;

{ ADDRESS: MAIN 0x00063c42 }
procedure ShowCredits(var Window);
type
  TCreditWindowStateView = packed record
    Pad0: array[0..$17B] of Byte;
    Image: TImage;
    BackgroundBitmap, ButtonBitmap, PressedButtonBitmap: Graphics.TBitmap;
    CloseButton, CornerCloseButton: array[0..$115] of Byte;
  end;
  PCreditCaptionView = ^TCreditCaptionView;
  TCreditCaptionView = packed record Pad0: array[0..$CFF] of Byte; Caption: String; end;
  PAssetPathString = ^String;
  TCreditButtonVMT = packed record
    InstanceSize: Word;
    NegativeInstanceSize: Integer;
    Reserved: LongInt;
    Activate, Enable, Disable, Draw, RestoreBackground, MouseDown, MouseUp: Pointer;
  end;
const
  CreditWindowSizeCheck = 1 div Ord(SizeOf(TCreditWindowStateView) = $3B8);
  CreditButtonVMTSizeCheck = 1 div Ord(SizeOf(TCreditButtonVMT) = 36);
  { shortcut: explicit native VMT until the shared object types are recovered. }
  CreditButtonVMT: TCreditButtonVMT = (
    InstanceSize: $116; NegativeInstanceSize: -$116; Reserved: 0;
    Activate: @CloseCreditsFromButton;
    Enable: @SEG24.TBitmapControl.Enable;
    Disable: @SEG24.TBitmapControl.Disable;
    Draw:
    @DATEN.TButtonCallbacks.DrawCaption;
    RestoreBackground: @SEG24.TBitmapControl.RestoreBackground;
    MouseDown:
    @DATEN.TButtonCallbacks.MouseDownWithSound;
    MouseUp:
    @DATEN.TButtonCallbacks.MouseUpWithSound);

var Credit:TCreditWindowStateView absolute Window;
begin
  Credit.BackgroundBitmap := Graphics.TBitmap.Create;
  Credit.ButtonBitmap := Graphics.TBitmap.Create;
  Credit.PressedButtonBitmap := Graphics.TBitmap.Create;
  Credit.BackgroundBitmap.LoadFromFile(PAssetPathString(@MAP.G4F98)^ + 'credits.bmp');
  Credit.ButtonBitmap.LoadFromFile(PAssetPathString(@MAP.G4F98)^ + 'stkn.bmp');
  Credit.PressedButtonBitmap.LoadFromFile(PAssetPathString(@MAP.G4F98)^ + 'stknpr.bmp');
  DataVal.BitmapButtonConstructor.Invoke(
    @Credit.ButtonBitmap, @Credit.PressedButtonBitmap,
    PCreditCaptionView(PPtr6(@MAP.Pad734E)^)^.Caption,
    9, $F8, $1C4, $90, $16, Ofs(CreditButtonVMT), @Credit.CloseButton);
  DataVal.BitmapButtonConstructor.Invoke(
    @MAP.ShutdownObjects[0], @MAP.ShutdownObjects[1], '',
    9, 0, 0, $10, $10, Ofs(CreditButtonVMT), @Credit.CornerCloseButton);
  Credit.Image.Height := 480;
  Credit.Image.Width := 640;
  Credit.Image.Top := 0;
  Credit.Image.Left := 0;
  Credit.Image.Canvas.Draw(0, 0, Credit.BackgroundBitmap);
  TForm(@Window).Height := 480;
  TForm(@Window).Width := 640;
  TForm(@Window).Top := (Integer(MAP.W54FE) - 480) div 2;
  TForm(@Window).Left := (Integer(MAP.W54FC) - 640) div 2;
  OPTION.PDispatch(@Credit.CornerCloseButton)^.Slot2(Credit.Image);
  TControl(PPtr6(@MAP.Pad6ED4[8])^).Enabled := False;
  TForm(@Window).Show;
end;

{ ADDRESS: MAIN 0x00063e6f }
procedure CloseCredits;
begin
  TCreditform(P).Hide;
  TControl(PPtr6(@MAP.Pad6ED4[8])^).Enabled := True;
  TObject(PPtr6(@TCreditform(P).UnrecoveredState[0])^).Free;
  TObject(PPtr6(@TCreditform(P).UnrecoveredState[4])^).Free;
  TObject(PPtr6(@TCreditform(P).UnrecoveredState[8])^).Free;
  TCreditform(P).Close;
end;

procedure SetTwo6(A: Pointer; var P: TFlag6);
begin
  P.Byte0 := 2;
end;

procedure SetTwo6B(A: Pointer; var P: TFlag6);
begin
  P.Byte0 := 2;
end;

{ ADDRESS: MAIN 0x00063ec4 }
procedure TCreditform.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if OPTION.PDispatch(@POut6A(Self)^.Sub2)^.Slot6(X, Y, POut6A(Self)^.F17C) or
     OPTION.PDispatch(@POut6A(Self)^.Sub1)^.Slot6(X, Y, POut6A(Self)^.F17C) then
    Bild.Refresh;
end;

{ ADDRESS: MAIN 0x00063f22 }
procedure TCreditform.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if OPTION.PDispatch(@POut6B(Self)^.Sub2)^.Slot7(X, Y, POut6B(Self)^.F17C) or
     OPTION.PDispatch(@POut6B(Self)^.Sub1)^.Slot7(X, Y, POut6B(Self)^.F17C) then
    Bild.Refresh;
end;

{ ADDRESS: MAIN 0x00063f80 }
procedure TCreditform.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;
{ Synthetic CallersInit6 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  native startup is HOLIDAY.DPR module guard/CreateForm/Run.
  Dummy nil arguments must never run. }
end.
