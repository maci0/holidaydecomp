unit HAUS;
{ Reconstructed scaffold, holiday.exe code segment 9 (16016 bytes).
  This is form unit for TFernseher; the original kept its forms inside the segment's own  unit
  (docs/tree.md).
  Evidence: form TFernseher, 5 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

uses MPlayer, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils;

type
  PFar9 = ^TFar9;
  TFar9 = packed record
    Len: Byte;
    Data: array[0..255] of Byte;
  end;
  PChar9 = ^Char;
  PWord9 = ^Word;

  PPointer9 = ^Pointer;
  TArr9 = array[0..1023] of PChar;
  PArr9 = ^TArr9;
  { 9:0x0A54 and 9:0x1FFD share this record: 0x11c = 284 bytes, ten header Words at 0x00..0x12 with 0x00
    and 0x02 the $FFFF empty sentinel, a 255-byte field at 0x14, one pad byte at 0x113, then the eight
    tail bytes 0x114..0x11b, so 20 + 255 + 1 + 8 = 284. Initialisation is per caller and not per type.
    1FFD clears only 0x00..0x12 and FillChars 0x14 for 255 bytes, and never reads the array at all:
    every es:[di + ...] in that body is a store, and its four es:[di] reads are the VMT loads through
    0x6650, 0x666c, 0x6666 and 0x6658, not through 0x663a. 0A54 writes the tail at rel 0x1a0, 0x1a5,
    0x1cd, 0x1d2, 0x2e8, 0x2ed, 0x304 and 0x309 and reads it at rel 0x18b, 0x190, 0x1b8, 0x1bd, 0x344,
    0x355, 0x469, 0x47a, 0x58e, 0x59f, 0x6b3 and 0x6c4, so the split is safe: 0x113 is touched by
    neither body, and every tail read in 0A54 sees either loader zero or a value 0A54 itself stored on
    an earlier call, which is the state the original also has. The one ordering that does matter is the
    head: 0A54 tests 0x00 and 0x02 against $FFFF at rel 0x1e and 0x25, so 1FFD's clear must already have
    run. It does, because 1FFD's only caller is GFX 6:0x36E5 while 0A54's 46 sites sit in DATEN, AUKTION
    and SOUND. }
  TPair9 = array[0..1] of Word;
  TRec9 = packed record
    H00: TPair9;
    F04, F06: Integer;
    P08: Pointer;
    P0C: Pointer;
    F10, F12: Integer;
    Buf: array[0..254] of Byte;
    Pad113: Byte;
    P114: Pointer;
    P118: Pointer;
  end;
  PRec9 = ^TRec9;
  TRecArr9 = array[0..25] of TRec9;
  PRecArr9 = ^TRecArr9;
function FieldAddr9(P: PFar9): Pointer;
function Proc9_3942(Root: PChar; N: Word): PChar;
function Proc9_396E(Key: string; Root: PChar): LongInt;
function Proc9_39C2(Key: string; Root: PChar): LongInt;
procedure Proc9_077A;
procedure Proc9_0A54(A0, A1, A2: Word; A3, A4, A5: LongInt; Flag: Boolean);
procedure Proc9_12E9(Index: Word);
procedure Proc9_15E6(X, Y: Integer);
procedure Proc9_1794(X, Y: Integer);
procedure Proc9_1939(X, Y: Integer);
procedure Proc9_1A4B(X, Y: Integer);
procedure Proc9_1B3E;
procedure Stub15CD(var A);
procedure Stub625(var A, B);
procedure Stub6AC(var A);
procedure Stub70B(var A);
procedure StubA31(var A, B; N: Word);
procedure Stub8EF;
procedure Proc9_1FFD;
procedure Proc9_249D;
procedure Proc9_2524(var F: file);
procedure Proc9_25EA(var F: file);
procedure Proc9_26B0(A0, A1, A2, A3: Word);
procedure Proc9_26F6(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc9_286B(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc9_287D(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc9_288F(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc9_2922(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc9_2955(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc9_29E2(A0, A1, A2, A3: Word);
procedure Proc9_2A05;
procedure Proc9_2A19(FileName: string);
procedure Proc9_2BAE(FileName: string);
procedure Proc9_2D72(FileName: string);
procedure Proc9_2DFF;
procedure Proc9_2ED8;
procedure Proc9_2FBD;
procedure Proc9_3098;
procedure Proc9_3172;
procedure Proc9_3256;
procedure Proc9_3339;
procedure Proc9_341C;
procedure Proc9_34EE;
procedure Proc9_358F;
procedure Proc9_36B2;
procedure Proc9_375E;
procedure Proc9_387C;
procedure Proc9_3A30(Bucket: PArr9; Root: PChar);
var
  W3D94: Word;
  Pad3D96: array[0..5] of Byte;
  W3D9C: Word;

type
  TFernseher = class(TForm)
    tvimage: TImage;
    tvleiimage: TImage;
    MediaPlayer1: TMediaPlayer;
    Panel1: TPanel;
    MediaPlayer2: TMediaPlayer;
  private
    { shortcut: opaque private storage; name fields as accesses are recovered. }
    UnrecoveredState: array[0..11] of Byte;
  published
    procedure FormShow(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure tvimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure tvimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure tvleiimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure tvleiimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure tvleiimageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure FormHide(Sender: TObject);
  end;

implementation

uses THINTERG, TDUMMYFO, ABRECHNE, DATEN, BAUFEN, DATWIN, AUKTION, GFX, KOMPASS, HIGHSCOR,
  DARSTELL, SCHLUSS, GELD, SEG15, MENU, ANIM, SOUND, BAUEN, MAP, UEBERMAP, DataVal, SEG24, OBJEKT,
  WinProcs, WinTypes;

function FieldAddr9(P: PFar9): Pointer;
begin
  FieldAddr9 := @P^.Data[P^.Len];
end;

{ ADDRESS: MAIN 0x00093942 }
function Proc9_3942(Root: PChar; N: Word): PChar;
var
  At: PChar;
  K: Word;
begin
  Root := PChar(PPointer9(@Root[Ord(Root[1]) + $B])^);
  At := PChar(@Root[Ord(Root[1]) + $F]);
  for K := 1 to N do
    Inc(At, Ord(At[0]) + 1);
  Proc9_3942 := At;
end;

{ ADDRESS: MAIN 0x0009396e }
function Proc9_396E(Key: string; Root: PChar): LongInt;
var
  K, Count: Word;
  At: PChar;
begin
  Root := PChar(PPointer9(@Root[Ord(Root[1]) + $B])^);
  Count := PWord9(@Root[Ord(Root[1]) + 7])^;
  At := PChar(@Root[Ord(Root[1]) + $F]);
  for K := 0 to Count do
  begin
    if Ord(At[0]) = Ord(Key[0]) then
    begin
      Count := 0;
      for Count := 1 to Ord(Key[0]) do
        if UpCase(At[Count]) <> UpCase(Key[Count]) then
        begin
          Count := 0;
          Break;
        end;
      if Count <> 0 then
      begin
        Proc9_396E := K;
        Break;
      end;
    end;
    Inc(At, Ord(At[0]) + 1);
  end;
  Proc9_396E := -1;
end;

{ ADDRESS: MAIN 0x000939c2 }
function Proc9_39C2(Key: string; Root: PChar): LongInt;
var
  K, Count: Word;
  P: PChar;
  Hit: PChar;
begin
  repeat
    Inc(Root, Ord(Root[1]) + 2);
    Count := PWord9(@Root[Ord(Root[$A]) + $B])^;
    P := PChar(@Root[Ord(Root[$A]) + $D]);
    Hit := nil;
    for K := 1 to Count do
    begin
      if (PWord9(@Key[0])^ and $DFFF) = (PWord9(@P[$18])^ and $DFFF) then
      begin
        Hit := P;
        Break;
      end;
      Inc(P, Ord(P[$18]) + $19);
    end;
    if Hit <> nil then
    begin
      for K := 1 to Ord(Key[0]) do
        if UpCase(PChar(@Hit[$19])[K]) <> UpCase(Key[K]) then
        begin
          Hit := nil;
          Break;
        end;
      if Hit <> nil then
      begin
        Proc9_39C2 := LongInt(PWord9(@Hit[$18])^);
        Exit;
      end;
    end;
    Root := PChar(PPointer9(@Root[4])^);
  until Root = nil;
  Proc9_39C2 := 0;
end;

{$F-}
{ ADDRESS: MAIN 0x000901bd }
procedure Proc9_01BD(FileName: string);
type
  TWords6670 = packed record Pad: Word; Value: LongInt; end;
  PPath9 = ^string;
var
  SavedTimer, SavedEnabled: Boolean;
  TV: TFernseher absolute MAP.G6628;
  Main: THauptschirm absolute MAP.P6532;
  Other: TForm absolute MAP.P65FC;
  App: TApplication absolute SEG24.P74CA;
  Words: TWords6670 absolute MAP.Pad6670;
begin
  if TV.Visible then
  begin
    SOUND.Proc20_2518;
    SavedTimer := Main.AnimationsTimer.Enabled;
    Main.AnimationsTimer.Enabled := False;
    SavedEnabled := Main.Enabled;
    Main.Enabled := True;
    Main.SetFocus;
    Main.Enabled := SavedEnabled;
    App.ProcessMessages;
    Words.Value := 1;
    TV.Panel1.Height := 0;
    TV.Panel1.Show;
    Other.SetFocus;
    TV.Panel1.Left := 9;
    TV.Panel1.Top := $19;
    TV.Panel1.Width := $14C;
    MAP.B662C := 1;
    TV.MediaPlayer1.FileName := PPath9(@MAP.Pad4F9C[$8E])^ + FileName;
    TV.MediaPlayer1.Open;
    TV.MediaPlayer1.Play;
    App.ProcessMessages;
    TV.Panel1.Height := $100;
    Main.AnimationsTimer.Enabled := SavedTimer;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0009034f }
procedure Proc9_034F;
type
  TWords6670 = packed record
    Pad: Word;
    Value: LongInt;
  end;
var
  Words: TWords6670 absolute MAP.Pad6670;
  TV: TFernseher absolute MAP.G6628;
begin
  Words.Value := 2;
  TV.Panel1.Hide;
  TV.MediaPlayer1.Eject;
  MAP.B662C := 0;
  TV.MediaPlayer1.Close;
  if MAP.B662D = 1 then
  begin
    TV.MediaPlayer2.Close;
    Proc20_254F;
    Proc20_2453(MAP.P6334);
    MAP.B662D := 0;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000903c5 }
function Proc9_03C5(Index: Word): string;
type
{$F+}
  TValueText9 = function(Value: LongInt): string;
{$F-}
  TQueueEntry9 = packed record
    Stamp: LongInt;
    N0, N1: Word;
    V0, V1: LongInt;
    Code: Integer;
    Kind: Word;
    Tail: array[0..263] of Byte;
  end;
  TQueue9 = array[0..25] of TQueueEntry9;
  PQueue9 = ^TQueue9;
  TText9 = array[0..89, 0..255] of Char;
  PText9 = ^TText9;
  TNames9 = array[0..8] of string;
  PStringFormat9 = ^string;
  TNameCell9 = packed record Pad: array[0..3] of Byte; Value: PStringFormat9; end;
  TUnused9 = packed record
    Pad0: array[0..3] of Byte;
    W4: Word;
    Pad6: array[0..1] of Byte;
    W8: Word;
    PadA: array[0..2] of Byte;
    B13: Byte;
    PadE: array[0..1] of Byte;
  end;
var
  S: string;
  I: Integer;
  Unused: TUnused9;
  ValueText: TValueText9 absolute Unused;
  ValueTextAddress: Pointer absolute ValueText;
  Queue: PQueue9 absolute MAP.G663A;
  Texts: array[0..2] of PText9 absolute MAP.G663E;
  Names: TNames9 absolute DataVal.Buf0902;
  NameCell: TNameCell9 absolute MAP.Pad734E;
begin
  I := 1;
  Unused.B13 := 0;
  S := '';
  Unused.W8 := 0;
  Unused.W4 := 0;
  { shortcut: GFX exposes the string function as two Words; remove this ABI view when its owner fixes the declaration. }
  ValueTextAddress := @GFX.Proc6_11A0;
  repeat
    case Texts[Queue^[Index].Code mod 3]^[Queue^[Index].Code div 3, I] of
      '&':
        begin
          Inc(I);
          case Texts[Queue^[Index].Code mod 3]^[Queue^[Index].Code div 3, I] of
            '1': begin S := S + Names[Queue^[Index].N0]; Inc(I); end;
            '2': begin S := S + Names[Queue^[Index].N1]; Inc(I); end;
          end;
          S := S + ' ';
        end;
      '}':
        begin
          Inc(I);
          case Texts[Queue^[Index].Code mod 3]^[Queue^[Index].Code div 3, I] of
            '1': begin S := S + ValueText(Queue^[Index].V0); Inc(I); end;
            '2': begin S := S + ValueText(Queue^[Index].V1); Inc(I); end;
          end;
          S := S + ' ';
        end;
      '$':
        begin
          Inc(I);
          S := S + NameCell.Value^;
          S := S + ' ';
        end;
    else
      S := S + Texts[Queue^[Index].Code mod 3]^[Queue^[Index].Code div 3, I];
    end;
    Inc(I);
  until Texts[Queue^[Index].Code mod 3]^[Queue^[Index].Code div 3, I] = '*';
  Proc9_03C5 := S;
end;
{$F+}

{ ADDRESS: MAIN 0x0009077a }
procedure Proc9_077A;
var
  TV: TFernseher absolute MAP.G6628;
  Main: TForm absolute MAP.P6532;
begin
  if TV.Visible then
  begin
    MAP.W664A := TV.Left;
    MAP.W664C := TV.Top;
    TV.ClientWidth := 0;
    TV.ClientHeight := 0;
    TV.tvleiimage.Height := 0;
    TV.tvleiimage.Width := 0;
    TV.tvimage.Height := 0;
    TV.tvimage.Width := 0;
    DATEN.Proc2_2ADE(3);
    if MAP.B662C <> 0 then
      Proc9_034F;
    if MAP.B662D = 1 then
    begin
      TV.MediaPlayer2.Close;
      SOUND.Proc20_254F;
      SOUND.Proc20_2453(MAP.P6334);
      MAP.B662D := 0;
    end;
    TV.Hide;
    SOUND.Proc20_30B6($E);
    Main.Show;
  end;
  DataVal.Pair0066[1] := 0;
  if DataVal.Pair0060[1] <> 0 then
  begin
    SOUND.Proc20_254F;
    SOUND.Proc20_2453(MAP.P6334);
  end;
end;

{$F-}
{ ADDRESS: MAIN 0x0009087f }
procedure Proc9_087F(Index: Word);
type
  TQueueEntry9 = packed record
    Stamp: LongInt;
    N0, N1: Word;
    V0, V1: LongInt;
    Code: Integer;
    Kind: Word;
    Text: string;
    AX, AY, BX, BY: Word;
  end;
  TQueue9 = array[0..25] of TQueueEntry9;
  PQueue9 = ^TQueue9;
  TMediaName9 = packed record Image, Video, Sound: string[12]; end;
  TMediaNames9 = array[0..89] of TMediaName9;
  PMediaNames9 = ^TMediaNames9;
  THandles9 = packed record Source, Dest, Back: Word; end;
  TMarkerPos9 = packed record Pad: array[0..$59] of Byte; X, Y: Integer; end;
  PPath9 = ^string;
var
  TV: TFernseher absolute MAP.G6628;
  Back: Graphics.TBitmap absolute MAP.G6650;
  Photo: Graphics.TBitmap absolute MAP.Pad6654;
  Marker: Graphics.TBitmap absolute MAP.G6666;
  Handles: THandles9 absolute MAP.Pad665C;
  MarkerHandle: Word absolute MAP.Pad666A;
  MarkerPos: TMarkerPos9 absolute DataVal.Data1A00_0000;
  Queue: PQueue9 absolute MAP.G663A;
  Names: PMediaNames9 absolute MAP.G6630;
begin
  MAP.B667C := 0;
  Handles.Back := Back.Canvas.Handle;
  Handles.Dest := TV.tvimage.Canvas.Handle;
  WinProcs.BitBlt(Handles.Dest, 0, 0, $160, $13F, Handles.Back, 0, 0, $00CC0020);
  Photo := Graphics.TBitmap.Create;
  Photo.LoadFromFile(PPath9(@MAP.G4F98)^ + Names^[Queue^[Index].Kind].Image);
  Handles.Source := Photo.Canvas.Handle;
  Handles.Dest := TV.tvimage.Canvas.Handle;
  WinProcs.BitBlt(Handles.Dest, $36, $48, $7D, $7D, Handles.Source, 0, 0, $00CC0020);
  Photo.Free;
  if MAP.B662E = 1 then
  begin
    MarkerHandle := Marker.Canvas.Handle;
    WinProcs.BitBlt(Handles.Dest, MarkerPos.X, MarkerPos.Y, $20, $20, MarkerHandle, 0, 0, $00CC0020);
  end;
  GFX.Proc6_23D3(Pointer(TV.tvimage), 9, $C0, $26, $87, 0, 1, Queue^[Index].Text);
  GFX.Proc6_23D3(Pointer(TV.tvimage), $A, $18, $D6, $131, 0, 1, Proc9_03C5(Index));
  TV.tvimage.Refresh;
end;
{$F+}

{ ADDRESS: MAIN 0x00090a54 }
procedure Proc9_0A54(A0, A1, A2: Word; A3, A4, A5: LongInt; Flag: Boolean);
type
  TQueueEntry9 = packed record
    Stamp: LongInt; N0, N1: Word; V0, V1: LongInt;
    Code: Integer; Kind: Word; Text: string; CoordA, CoordB: LongInt;
  end;
  TQueue9 = array[0..25] of TQueueEntry9;
  PQueue9 = ^TQueue9;
  TMediaName9 = packed record Image, Video, Sound: string[12]; end;
  TMediaNames9 = array[0..89] of TMediaName9;
  PMediaNames9 = ^TMediaNames9;
  TPrefixes9 = packed record
    Pad: array[0..$273] of Byte; Paths: array[0..2] of string[144]; Tail: Byte;
  end;
  TCoord9 = packed record X, Y: Word; end;
  TCategories9 = packed record
    Pad1984: array[0..$19] of Byte;
    Kind: array[0..89] of Word;
  end;
  TGetter9 = function(P: Pointer): string;
  TFarWords9 = packed record Offset, Selector: Word; end;
var
  Unused, J, I: Integer;
  Getter: TGetter9 absolute J;
  GetterAddress: Pointer absolute Getter;
  Queue: PQueue9 absolute MAP.G663A;
  Names: PMediaNames9 absolute MAP.G6630;
  TV: TFernseher absolute MAP.G6628;
  Main: THauptschirm absolute MAP.P6532;
  MainWords: TFarWords9 absolute MAP.P6532;
  Stamp: LongInt absolute MAP.G653A;
  Coord: LongInt absolute MAP.W5530;
  Prefixes: TPrefixes9 absolute MAP.TileAnchorA;
  Ticks: LongInt absolute MAP.W6676;
  Categories: TCategories9 absolute DataVal.Data1800_0184;
begin
  MAP.B667C := 0;
  for I := 0 to 25 do
    if (Queue^[I].Stamp = -1) or (I = 25) then
    begin
      MAP.W6638 := I;
      MAP.W6664 := I;
      if I = 25 then
        for J := 0 to 24 do
        begin
          Queue^[J].Stamp := Queue^[J + 1].Stamp;
          Queue^[J].N0 := Queue^[J + 1].N0;
          Queue^[J].N1 := Queue^[J + 1].N1;
          Queue^[J].V0 := Queue^[J + 1].V0;
          Queue^[J].V1 := Queue^[J + 1].V1;
          Queue^[J].Code := Queue^[J + 1].Code;
          Queue^[J].Kind := Queue^[J + 1].Kind;
          Move(Queue^[J + 1].Text, Queue^[J].Text, $FF);
          Queue^[J].CoordA := Queue^[J + 1].CoordA;
          Queue^[J].CoordB := Queue^[J + 1].CoordB;
        end;
      I := 25;
    end;
  MAP.B662E := Ord(Flag);
  Queue^[MAP.W6638].Stamp := Stamp;
  Queue^[MAP.W6638].N0 := A1;
  Queue^[MAP.W6638].N1 := A2;
  Queue^[MAP.W6638].V0 := A3;
  Queue^[MAP.W6638].V1 := A4;
  Queue^[MAP.W6638].Code := Integer(A0 * 3) + LongInt(Random(3));
  Queue^[MAP.W6638].Kind := A0;
  { shortcut: verified string-result ABI view until the GFX owner retypes 6:0148. }
  GetterAddress := @GFX.Proc6_0148;
  Queue^[MAP.W6638].Text := Getter(@PChar(MAP.G65D6)^);
  Queue^[MAP.W6638].CoordB := Coord;
  Queue^[MAP.W6638].CoordA := A5;
  case Categories.Kind[A0] of
    0:
      if DataVal.Pair005C[0] <> 0 then
      begin
        if Flag then
        begin
          DATWIN.Proc4_0787(TCoord9(Queue^[MAP.W6638].CoordA).X,
            TCoord9(Queue^[MAP.W6638].CoordA).Y, MainWords.Selector, MainWords.Offset);
          Main.Hauptbild.Refresh;
        end;
        Proc9_12E9(MAP.W6638);
        MAP.B667D := 1;
        if (DataVal.Pair0066[0] <> 0) and (Names^[Queue^[MAP.W6638].Kind].Sound <> 'kein') then
        begin
          TV.MediaPlayer2.FileName := Prefixes.Paths[Queue^[MAP.W6638].Code mod 3] + Names^[Queue^[MAP.W6638].Kind].Sound;
          TV.MediaPlayer2.Open;
          MAP.B662D := 1;
        end
        else
          MAP.B662D := 0;
        SOUND.Proc20_30B6($24);
        Ticks := WinProcs.GetTickCount;
      end;
    1:
      if DataVal.Pair005C[1] <> 0 then
      begin
        if Flag then
        begin
          DATWIN.Proc4_0787(TCoord9(Queue^[MAP.W6638].CoordA).X,
            TCoord9(Queue^[MAP.W6638].CoordA).Y, MainWords.Selector, MainWords.Offset);
          Main.Hauptbild.Refresh;
        end;
        Proc9_12E9(MAP.W6638);
        MAP.B667D := 1;
        if (DataVal.Pair0066[0] <> 0) and (Names^[Queue^[MAP.W6638].Kind].Sound <> 'kein') then
        begin
          TV.MediaPlayer2.FileName := Prefixes.Paths[Queue^[MAP.W6638].Code mod 3] + Names^[Queue^[MAP.W6638].Kind].Sound;
          TV.MediaPlayer2.Open;
          MAP.B662D := 1;
        end
        else
          MAP.B662D := 0;
        SOUND.Proc20_30B6($24);
        Ticks := WinProcs.GetTickCount;
      end;
    2:
      if DataVal.Pair005E[0] <> 0 then
      begin
        if Flag then
        begin
          DATWIN.Proc4_0787(TCoord9(Queue^[MAP.W6638].CoordA).X,
            TCoord9(Queue^[MAP.W6638].CoordA).Y, MainWords.Selector, MainWords.Offset);
          Main.Hauptbild.Refresh;
        end;
        Proc9_12E9(MAP.W6638);
        MAP.B667D := 1;
        if (DataVal.Pair0066[0] <> 0) and (Names^[Queue^[MAP.W6638].Kind].Sound <> 'kein') then
        begin
          TV.MediaPlayer2.FileName := Prefixes.Paths[Queue^[MAP.W6638].Code mod 3] + Names^[Queue^[MAP.W6638].Kind].Sound;
          TV.MediaPlayer2.Open;
          MAP.B662D := 1;
        end
        else
          MAP.B662D := 0;
        SOUND.Proc20_30B6($24);
        Ticks := WinProcs.GetTickCount;
      end;
    3:
      if DataVal.Pair005E[1] <> 0 then
      begin
        if Flag then
        begin
          DATWIN.Proc4_0787(TCoord9(Queue^[MAP.W6638].CoordA).X,
            TCoord9(Queue^[MAP.W6638].CoordA).Y, MainWords.Selector, MainWords.Offset);
          Main.Hauptbild.Refresh;
        end;
        Proc9_12E9(MAP.W6638);
        MAP.B667D := 1;
        if (DataVal.Pair0066[0] <> 0) and (Names^[Queue^[MAP.W6638].Kind].Sound <> 'kein') then
        begin
          TV.MediaPlayer2.FileName := Prefixes.Paths[Queue^[MAP.W6638].Code mod 3] + Names^[Queue^[MAP.W6638].Kind].Sound;
          TV.MediaPlayer2.Open;
          MAP.B662D := 1;
        end
        else
          MAP.B662D := 0;
        SOUND.Proc20_30B6($24);
        Ticks := WinProcs.GetTickCount;
      end;
    4:
      begin
        Proc9_12E9(MAP.W6638);
        MAP.B667D := 1;
        if (DataVal.Pair0066[0] <> 0) and (Names^[Queue^[MAP.W6638].Kind].Sound <> 'kein') then
        begin
          TV.MediaPlayer2.FileName := Prefixes.Paths[Queue^[MAP.W6638].Code mod 3] + Names^[Queue^[MAP.W6638].Kind].Sound;
          TV.MediaPlayer2.Open;
          MAP.B662D := 1;
        end
        else
          MAP.B662D := 0;
        SOUND.Proc20_30B6($24);
        Ticks := WinProcs.GetTickCount;
      end;
  end;
end;

{ ADDRESS: MAIN 0x000912e9 }
procedure Proc9_12E9(Index: Word);
type
  TQueueEntry9 = packed record
    Pad0: array[0..$11] of Byte;
    Kind: Word;
    Text: string;
    AX, AY, BX, BY: Word;
  end;
  TQueue9 = array[0..25] of TQueueEntry9;
  PQueue9 = ^TQueue9;
  PIntegerTile9 = ^Integer;
  TWords6670 = packed record Pad: Word; Value: LongInt; end;
  THandles9 = packed record Source, Dest, Back: Word; end;
  TLabelBounds9 = packed record Pad: array[0..$81] of Byte; Left, Top, Right, Bottom: Integer; end;
  TLabelText9 = string[30];
  PLabelText9 = ^TLabelText9;
var
  Base, Pos: TCoord6;
  Kind, I, J: Integer;
  TV: TFernseher absolute MAP.G6628;
  Queue: PQueue9 absolute MAP.G663A;
  Words: TWords6670 absolute MAP.Pad6670;
  Back: Graphics.TBitmap absolute MAP.G6658;
  Marker: Graphics.TBitmap absolute MAP.G6666;
  MarkerHandle: Word absolute MAP.Pad666A;
  Handles: THandles9 absolute MAP.Pad665C;
  Bounds: TLabelBounds9 absolute DataVal.Data1A00_0000;
  Ticks: LongInt absolute MAP.W6676;
begin
  if MAP.B667C = 0 then
  begin
    TV.Panel1.Hide;
    DataVal.Pair0066[1] := 1;
    MAP.B667D := 0;
    DATEN.Proc2_2AC7(3);
    MAP.Pad667A[0] := 0;
    Words.Value := 0;
    TV.Top := Integer(MAP.W664C);
    TV.Left := Integer(MAP.W664A);
    if Queue^[Index].Kind = $15 then
    begin
      GFX.Proc6_154C(Integer(Queue^[Index].AY), Integer(Queue^[Index].AX), Base);
      Kind := THINTERG.Proc0_3DC9(Integer(Base.X), Integer(Base.Y));
      for I := 0 to GFX.PSel6(MAP.Sel10Board)^[Kind].W6 - 1 do
        for J := 0 to PIntegerTile9(@GFX.PSel6(MAP.Sel10Board)^[Kind].B8)^ - 1 do
        begin
          Pos.X := Integer(Base.X) + I;
          Pos.Y := Integer(Base.Y) + J;
          ANIM.Proc17_0324(Pos.Y, Pos.X, $46);
        end;
      TV.Left := 0;
    end;
    TV.ClientWidth := $160;
    TV.ClientHeight := $14F;
    TV.tvimage.Top := $10;
    TV.tvimage.Left := 0;
    TV.tvleiimage.Width := $160;
    TV.tvleiimage.Height := $10;
    TV.tvleiimage.Top := 0;
    TV.tvleiimage.Left := 0;
    TV.tvimage.Width := $160;
    TV.tvimage.Height := $13F;
    Proc9_087F(Index);
    Handles.Source := Back.Canvas.Handle;
    Handles.Dest := TV.tvleiimage.Canvas.Handle;
    WinProcs.BitBlt(Handles.Dest, 0, 0, $160, $10, Handles.Source, 0, 0, $00CC0020);
    GFX.Proc6_23D3(Pointer(TV.tvleiimage), $A, 0, 0, Bounds.Right - Bounds.Left,
      0, 1, PLabelText9(MAP.G6634)^);
    MarkerHandle := Marker.Canvas.Handle;
    KOMPASS.Proc7_1EE0(@PChar(MAP.P65FC)^);
    TV.Enabled := True;
    TV.Show;
    SOUND.Proc20_30B6($D);
    Ticks := WinProcs.GetTickCount;
  end
  else
    DATEN.Proc2_2ADE(3);
end;

{$F-}
{ ADDRESS: MAIN 0x00091599 }
function Proc9_1599(X, Y: Integer; Region: ShortInt): Boolean;
type
  TBounds9 = packed record
    AMin, BMin, AMax, BMax: Integer;
  end;
  TBoundsView9 = packed record
    Pad: array[0..81] of Byte;
    Rows: array[0..6] of TBounds9;
  end;
var
  Bounds: TBoundsView9 absolute DataVal.Data1A00_0000;
begin
  Proc9_1599 := Proc6_1517(X, Y,
    Bounds.Rows[Region].AMin, Bounds.Rows[Region].BMin,
    Bounds.Rows[Region].AMax, Bounds.Rows[Region].BMax);
end;
{$F+}

{ ADDRESS: MAIN 0x000915e6 }
procedure Proc9_15E6(X, Y: Integer);
type
  TBoundsEntry9 = packed record AX, AY, BX, BY: Integer; end;
  TBounds9 = packed record
    Pad: array[0..81] of Byte;
    Rows: array[0..6] of TBoundsEntry9;
  end;
  THandles9 = packed record Source, Dest, Back: Word; end;
var
  TV: TFernseher absolute MAP.G6628;
  Marker: Graphics.TBitmap absolute MAP.G6666;
  MarkerHandle: Word absolute MAP.Pad666A;
  Handles: THandles9 absolute MAP.Pad665C;
  Bounds: TBounds9 absolute DataVal.Data1A00_0000;
  Region: Byte absolute MAP.Pad664E;
begin
  if MAP.B662C = 1 then
    Proc9_034F;
  if MAP.B662D = 1 then
  begin
    TV.MediaPlayer2.Close;
    SOUND.Proc20_254F;
    SOUND.Proc20_2453(MAP.P6334);
    MAP.B662D := 0;
  end;
  MarkerHandle := Marker.Canvas.Handle;
  Handles.Dest := TV.tvimage.Canvas.Handle;
  MAP.B6662 := 0;
  if Proc9_1599(X, Y, 2) and (MAP.B6663 = 1) then
  begin
    Region := 2;
    WinProcs.BitBlt(Handles.Dest, Bounds.Rows[2].AX, Bounds.Rows[2].AY,
      $20, $20, MarkerHandle, $24, 0, $00CC0020);
    TV.tvimage.Refresh;
    SOUND.Proc20_30B6(8);
  end;
  if Proc9_1599(X, Y, 3) and (MAP.B6663 = 1) then
  begin
    Region := 3;
    WinProcs.BitBlt(Handles.Dest, Bounds.Rows[3].AX, Bounds.Rows[3].AY,
      $20, $20, MarkerHandle, $48, 0, $00CC0020);
    TV.tvimage.Refresh;
    SOUND.Proc20_30B6(8);
  end;
  if Proc9_1599(X, Y, 1) and (MAP.B6663 = 1) then
  begin
    Region := 1;
    TV.tvimage.Refresh;
    SOUND.Proc20_30B6(8);
  end;
  if Proc9_1599(X, Y, 4) and (MAP.B6663 = 1) then
  begin
    Region := 4;
    WinProcs.BitBlt(Handles.Dest, Bounds.Rows[4].AX, Bounds.Rows[4].AY,
      $20, $20, MarkerHandle, $6C, 0, $00CC0020);
    TV.tvimage.Refresh;
    SOUND.Proc20_30B6(8);
  end;
  MAP.B6663 := 0;
end;

{ ADDRESS: MAIN 0x00091794 }
procedure Proc9_1794(X, Y: Integer);
type
  TQueueEntry9 = packed record Pad: array[0..$113] of Byte; AX, AY, BX, BY: Word; end;
  TQueue9 = array[0..25] of TQueueEntry9;
  PQueue9 = ^TQueue9;
  TWords6670 = packed record Pad: Word; Value: LongInt; end;
  TFarWords9 = packed record Offset, Selector: Word; end;
  PMain9 = ^TMain9;
  TMain9 = packed record Pad: array[0..$183] of Byte; Image: TControl; end;
var
  Queue: PQueue9 absolute MAP.G663A;
  Words: TWords6670 absolute MAP.Pad6670;
  MainParts: TFarWords9 absolute MAP.P6532;
  Region: Byte absolute MAP.Pad664E;
begin
  if Proc9_1599(X, Y, 2) and (MAP.B6663 = 0) and (Region = 2) then
  begin
    if Integer(MAP.W6638) > 0 then
      Dec(MAP.W6638)
    else
      MAP.W6638 := 0;
    Words.Value := 3;
    Proc9_087F(MAP.W6638);
    SOUND.Proc20_30B6($A);
  end;
  if Proc9_1599(X, Y, 3) and (MAP.B6663 = 0) and (Region = 3) then
  begin
    if Integer(MAP.W6638) < Integer(MAP.W6664) then
      Inc(MAP.W6638)
    else
      MAP.W6638 := MAP.W6664;
    Words.Value := 3;
    Proc9_087F(MAP.W6638);
    SOUND.Proc20_30B6($A);
  end;
  if Proc9_1599(X, Y, 1) and (MAP.B6663 = 0) and (Region = 1) then
  begin
    if MAP.B662E = 1 then
    begin
      MAP.B662E := 0;
      DATWIN.Proc4_0787(Queue^[MAP.W6638].BX, Queue^[MAP.W6638].BY,
        MainParts.Selector, MainParts.Offset);
      PMain9(MAP.P6532)^.Image.Refresh;
      SOUND.Proc20_30B6($A);
    end
    else
    begin
      MAP.B662E := 1;
      DATWIN.Proc4_0787(Queue^[MAP.W6638].AX, Queue^[MAP.W6638].AY,
        MainParts.Selector, MainParts.Offset);
      PMain9(MAP.P6532)^.Image.Refresh;
      SOUND.Proc20_30B6($A);
    end;
  end;
  if Proc9_1599(X, Y, 4) and (MAP.B6663 = 0) and (Region = 4) then
  begin
    MAP.B6662 := 1;
    SOUND.Proc20_30B6($A);
  end;
  MAP.B6663 := 1;
  if MAP.B6662 = 1 then
    Proc9_077A;
  if MAP.B6662 = 0 then
    Proc9_087F(MAP.W6638);
end;

{ ADDRESS: MAIN 0x00091939 }
procedure Proc9_1939(X, Y: Integer);
type
  TCanvasHandles9 = packed record
    Source, Dest: Word;
    Spare: Word;
  end;
var
  TV: TFernseher absolute MAP.G6628;
  Pictures: array[0..8] of Graphics.TBitmap absolute MAP.ShutdownObjects;
  Handles: TCanvasHandles9 absolute MAP.Pad665C;
  Region: Byte absolute MAP.Pad664E;
  Cursor: TPoint absolute MAP.P6046;
begin
  if MAP.B662C = 1 then
    Proc9_034F;
  if MAP.B662D = 1 then
  begin
    TV.MediaPlayer2.Close;
    SOUND.Proc20_254F;
    SOUND.Proc20_2453(MAP.P6334);
    MAP.B662D := 0;
  end;
  if Proc9_1599(X, Y, 5) and (MAP.B6663 = 1) then
  begin
    Region := 5;
    Handles.Source := Pictures[1].Canvas.Handle;
    Handles.Dest := TV.tvleiimage.Canvas.Handle;
    WinProcs.BitBlt(Handles.Dest, 0, 0, $10, $10, Handles.Source, 0, 0, $00CC0020);
    TV.tvleiimage.Refresh;
  end;
  if Proc9_1599(X, Y, 6) and (MAP.B6663 = 1) then
  begin
    Region := 6;
    WinProcs.GetCursorPos(Cursor);
    Cursor.X := Cursor.X - TV.Left;
    Cursor.Y := Cursor.Y - TV.Top;
    TV.ClientHeight := $10;
  end;
  MAP.B6663 := 0;
end;

{ ADDRESS: MAIN 0x00091a4b }
procedure Proc9_1A4B(X, Y: Integer);
type
  THandles9 = packed record Source, Dest, Back: Word; end;
  TLabelBounds9 = packed record
    Pad: array[0..$81] of Byte;
    Left, Top, Right, Bottom: Integer;
  end;
  TLabelText9 = string[30];
  PLabelText9 = ^TLabelText9;
var
  TV: TFernseher absolute MAP.G6628;
  Back: Graphics.TBitmap absolute MAP.G6658;
  Handles: THandles9 absolute MAP.Pad665C;
  Bounds: TLabelBounds9 absolute DataVal.Data1A00_0000;
  Region: Byte absolute MAP.Pad664E;
begin
  if Proc9_1599(X, Y, 5) and (MAP.B6663 = 0) and (Region = 5) then
    MAP.B6662 := 1;
  if Region = 6 then
    TV.ClientHeight := $14F;
  if MAP.B6662 = 1 then
    Proc9_077A;
  Handles.Source := Back.Canvas.Handle;
  Handles.Dest := TV.tvleiimage.Canvas.Handle;
  WinProcs.BitBlt(Handles.Dest, 0, 0, $160, $10, Handles.Source, 0, 0, $00CC0020);
  GFX.Proc6_23D3(Pointer(TV.tvleiimage), $A, 0, 0, Bounds.Right - Bounds.Left,
    0, 1, PLabelText9(MAP.G6634)^);
  TV.tvleiimage.Refresh;
  if MAP.B6662 = 0 then
    Proc9_087F(MAP.W6638);
  MAP.B6663 := 1;
end;

{ ADDRESS: MAIN 0x00091b3e }
procedure Proc9_1B3E;
type
  TQueueEntry9 = packed record
    Pad0: array[0..$11] of Byte; Kind: Word; Text: string;
    AX, AY, BX, BY: Word;
  end;
  TQueue9 = array[0..25] of TQueueEntry9;
  PQueue9 = ^TQueue9;
  TMediaName9 = packed record Image, Video, Sound: string[12]; end;
  TMediaNames9 = array[0..89] of TMediaName9;
  PMediaNames9 = ^TMediaNames9;
  THandles9 = packed record Source, Dest, Back: Word; end;
  TWords6670 = packed record Handle: Word; Value: LongInt; end;
  TFarWords9 = packed record Offset, Selector: Word; end;
var
  TV: TFernseher absolute MAP.G6628;
  Queue: PQueue9 absolute MAP.G663A;
  Names: PMediaNames9 absolute MAP.G6630;
  Ticks: LongInt absolute MAP.W6676;
  Handles: THandles9 absolute MAP.Pad665C;
  Words: TWords6670 absolute MAP.Pad6670;
  Sprite: Graphics.TBitmap absolute MAP.G666C;
  Mixer: TFarWords9 absolute MAP.L6338;
begin
  if MAP.B667D = 1 then
  begin
    if (WinProcs.GetTickCount - Ticks >= 3000) and (MAP.Pad667A[0] = 0) then
      if Names^[Queue^[MAP.W6638].Kind].Sound <> 'kein' then
      begin
        if MAP.B662D = 1 then
        begin
          SOUND.Proc20_2518;
          SOUND.Proc20_24BC(Mixer.Selector, Mixer.Offset);
          TV.MediaPlayer2.Play;
        end;
        MAP.Pad667A[0] := 1;
        MAP.Pad667A[1] := 0;
      end;
    Handles.Back := TV.tvimage.Canvas.Handle;
    Words.Handle := Sprite.Canvas.Handle;
    if MAP.B662D = 1 then
      if MAP.Pad667A[0] <> 0 then
        if TV.MediaPlayer2.Position <> TV.MediaPlayer2.Length then
        begin
          WinProcs.BitBlt(Handles.Back, $F2, $75, $28, $10, Words.Handle, Random(5) * $28, 0, $00CC0020);
          WinProcs.BitBlt(Handles.Back, $F3, $5B, $28, $14, Words.Handle, 0, $10, $00CC0020);
          if Random($14) = 1 then
            WinProcs.BitBlt(Handles.Back, $F3, $5B, $28, $14, Words.Handle, (Random(3) + 1) * $28, $10, $00CC0020);
          TV.tvimage.Refresh;
        end
        else
        begin
          WinProcs.BitBlt(Handles.Back, $F2, $75, $28, $10, Words.Handle, 0, 0, $00CC0020);
          WinProcs.BitBlt(Handles.Back, $F3, $5B, $28, $14, Words.Handle, 0, $10, $00CC0020);
          TV.tvimage.Refresh;
        end
      else
      begin
        WinProcs.BitBlt(Handles.Back, $F2, $75, $28, $10, Words.Handle, 0, 0, $00CC0020);
        WinProcs.BitBlt(Handles.Back, $F3, $5B, $28, $14, Words.Handle, 0, $10, $00CC0020);
        TV.tvimage.Refresh;
      end
    else
    begin
      WinProcs.BitBlt(Handles.Back, $F2, $75, $28, $10, Words.Handle, 0, 0, $00CC0020);
      WinProcs.BitBlt(Handles.Back, $F3, $5B, $28, $14, Words.Handle, 0, $10, $00CC0020);
      TV.tvimage.Refresh;
    end;
    if MAP.B662D = 1 then
    begin
      if TV.MediaPlayer2.Position = TV.MediaPlayer2.Length then
      begin
        if Names^[Queue^[MAP.W6638].Kind].Video <> 'kein' then
        begin
          if Words.Value = 0 then
            Proc9_01BD(Names^[Queue^[MAP.W6638].Kind].Video);
          if (Words.Value <> 2) and (Words.Value <> 3) and (MAP.B662C = 1) then
            if (TV.MediaPlayer1.Position = TV.MediaPlayer1.Length) and (MAP.B662C = 1) then
            begin
              Proc9_034F;
              Proc9_077A;
            end;
        end
        else
          Proc9_077A;
      end;
    end
    else if WinProcs.GetTickCount - Ticks >= 6000 then
    begin
      if Names^[Queue^[MAP.W6638].Kind].Video <> 'kein' then
      begin
        if Words.Value = 0 then
          Proc9_01BD(Names^[Queue^[MAP.W6638].Kind].Video);
        if (Words.Value <> 2) and (Words.Value <> 3) and (MAP.B662C = 1) then
          if (TV.MediaPlayer1.Position = TV.MediaPlayer1.Length) and (MAP.B662C = 1) then
          begin
            Proc9_034F;
            Proc9_077A;
          end;
      end
      else
        Proc9_077A;
    end;
  end;
end;

procedure Stub15CD(var A);
begin
end;

procedure Stub625(var A, B);
begin
end;

procedure Stub6AC(var A);
begin
end;

procedure Stub70B(var A);
begin
end;

procedure StubA31(var A, B; N: Word);
begin
end;

procedure Stub8EF;
begin
end;

{ ADDRESS: MAIN 0x00091ffd }
procedure Proc9_1FFD;
var
  Unused128: array[0..127] of Byte;
  I, J: Word;
  BufC: array[0..255] of Byte;
  BufB: array[0..255] of Byte;
  BufA: array[0..255] of Byte;
  FEv: Integer absolute MAP.W54FE;
  FCv: Integer absolute MAP.W54FC;
  PT: array[0..2] of Pointer absolute MAP.G663E;
  O6650: TThing23 absolute MAP.G6650;
  O666C: TThing23 absolute MAP.G666C;
  O6666: TThing23 absolute MAP.G6666;
  O6658: TThing23 absolute MAP.G6658;
begin
  { phase 1: three plane allocations and the first line setup }
  for I := 0 to 2 do
    PT[I] := Far182($5a00);
  MAP.G6634 := Far182($1f);
  Stub15CD(MAP.AuktionTxt);
  Far164C('line 1');
  Stub625(BufB, BufA);
  Stub6AC(BufB);
  StubA31(BufB, BufC, $ff);
  Stub8EF;
  Far15E7(@BufC, MAP.G6634, $1e);

  { phase 2: fill the three planes, 90 rows of 255 bytes each }
  for I := 0 to $59 do
    for J := 0 to 2 do
    begin
      StubA31(BufB, BufC, $ff);
      Stub8EF;
      Far15E7(@BufC, Ptr(Seg(PT[J]), Ofs(PT[J]) + I * 256), $ff);
    end;

  { phase 3: name table, row stride $27, three $c-byte fields at 0, $d, $1a }
  Stub70B(BufB);
  MAP.G6630 := Far182($db6);
  MAP.G663A := Far182($1cd8);
  Stub15CD(MAP.G4DE2);
  Far164C('line 2');
  Stub625(BufB, BufA);
  Stub6AC(BufB);
  for I := 0 to $59 do
  begin
    StubA31(BufB, BufC, $ff);
    Stub8EF;
    Far15E7(@BufC, Ptr(Seg(MAP.G6630), Ofs(MAP.G6630) + I * $27), $c);
  end;

  Stub70B(BufB);
  Stub15CD(MAP.G4DE2);
  Far164C('line 3');
  Stub625(BufB, BufA);
  Stub6AC(BufB);
  for I := 0 to $59 do
  begin
    StubA31(BufB, BufC, $ff);
    Stub8EF;
    Far15E7(@BufC, Ptr(Seg(MAP.G6630), Ofs(MAP.G6630) + I * $27 + $d), $c);
  end;

  Stub70B(BufB);
  Stub15CD(MAP.G4DE2);
  Far164C('line 4');
  Stub625(BufB, BufA);
  Stub6AC(BufB);
  for I := 0 to $59 do
  begin
    StubA31(BufB, BufC, $ff);
    Stub8EF;
    Far15E7(@BufC, Ptr(Seg(MAP.G6630), Ofs(MAP.G6630) + I * $27 + $1a), $c);
  end;

  { phase 6: clear the 26 records of the shared array }
  Stub70B(BufB);
  for I := 0 to $19 do
  begin
    PRecArr9(MAP.G663A)^[I].H00[0] := $FFFF;
    PRecArr9(MAP.G663A)^[I].H00[1] := $FFFF;
    PRecArr9(MAP.G663A)^[I].F04 := 0;
    PRecArr9(MAP.G663A)^[I].F06 := 0;
    PRecArr9(MAP.G663A)^[I].P08 := nil;
    PRecArr9(MAP.G663A)^[I].P0C := nil;
    PRecArr9(MAP.G663A)^[I].F10 := 0;
    PRecArr9(MAP.G663A)^[I].F12 := 0;
    Far15E7(Ptr(CSeg, $1fc5), @PRecArr9(MAP.G663A)^[I].Buf, $ff);
  end;

  { phase 7: derived scalars }
  MAP.W664C := (FEv - $14e) div 2;
  MAP.W664A := (FCv - $160) div 2;
  MAP.B667C := 1;
  MAP.B6663 := 1;
  MAP.B6662 := 0;
  MAP.W6664 := 0;
  MAP.W6638 := 0;

  { phase 8: four virtual method constructions }
  O6650 := Far535A(1, Ptr($23b1, $83f));
  Stub15CD(MAP.G4F98);
  Far164C('line 5');
  O6650.Slot12;

  O666C := Far535A(1, Ptr($23ef, $83f));
  Stub15CD(MAP.G4F98);
  Far164C('line 6');
  O666C.Slot12;

  O6666 := Far535A(1, Ptr($242d, $83f));
  Stub15CD(MAP.G4F98);
  Far164C('line 7');
  O6666.Slot12;

  O6658 := Far535A(1, Ptr($246b, $83f));
  Stub15CD(MAP.G4F98);
  Far164C('line 8');
  O6658.Slot12;
end;

{ ADDRESS: MAIN 0x0009249d }
procedure Proc9_249D;
var
  I: Word;
begin
  for I := 0 to 2 do
    FreeMem(MAP.G663E[I], $5A00);
  FreeMem(MAP.G6630, $DB6);
  FreeMem(MAP.G663A, $1CD8);
  FreeMem(MAP.G6634, $1F);
  TObject(MAP.G6650).Free;
  TObject(MAP.G6658).Free;
  TObject(MAP.G6666).Free;
  TObject(MAP.G666C).Free;
end;

{ ADDRESS: MAIN 0x00092524 }
procedure Proc9_2524(var F: file);
{$I-}
begin
  BlockWrite(F, MAP.W6664, $2);
  BlockWrite(F, MAP.B667C, $1);
  BlockWrite(F, MAP.W6638, $2);
  BlockWrite(F, PRecArr9(MAP.G663A)^, $1CD8);
  BlockWrite(F, MAP.W664A, $4);
  BlockWrite(F, MAP.B662E, $1);
  BlockWrite(F, MAP.Pad664E[0], $1);
  BlockWrite(F, MAP.B6662, $1);
  BlockWrite(F, MAP.B6663, $1);
end;
{$I+}

{ ADDRESS: MAIN 0x000925ea }
procedure Proc9_25EA(var F: file);
{$I-}
begin
  BlockRead(F, MAP.W6664, $2);
  BlockRead(F, MAP.B667C, $1);
  BlockRead(F, MAP.W6638, $2);
  BlockRead(F, PRecArr9(MAP.G663A)^, $1CD8);
  BlockRead(F, MAP.W664A, $4);
  BlockRead(F, MAP.B662E, $1);
  BlockRead(F, MAP.Pad664E[0], $1);
  BlockRead(F, MAP.B6662, $1);
  BlockRead(F, MAP.B6663, $1);
end;
{$I+}

procedure Proc9_26B0;
begin
end;

procedure Proc9_26F6;
begin
end;

procedure Proc9_286B;
begin
end;

procedure Proc9_287D;
begin
end;

procedure Proc9_288F;
begin
end;

procedure Proc9_2922;
begin
end;

procedure Proc9_2955;
begin
end;

procedure Proc9_29E2;
begin
end;

{ ADDRESS: MAIN 0x00092a05 }
procedure Proc9_2A05;
begin
  THINTERG.Proc0_1EA0;
  DATEN.Proc2_0F96;
  ANIM.Proc17_0002;
end;

{ ADDRESS: MAIN 0x00092a19 }
procedure Proc9_2A19(FileName: string);
{$I-}
type
  TFarWordsFile9 = packed record Offset, Selector: Word; end;
  PStateFile9 = ^TState4;
  { shortcut: GELD types its file formal as a record; remove this view when its owner fixes the declaration. }
  PMoneyFile9 = ^TRec3B27;
var
  F: file;
  Header: array[0..255] of Byte;
  MainParts: TFarWordsFile9 absolute MAP.P6516;
  OverParts: TFarWordsFile9 absolute MAP.G723A;
begin
  Assign(F, FileName);
  Reset(F, 1);
  BlockRead(F, Header, 6);
  THINTERG.Proc0_0C6A(Seg(F), Ofs(F));
  SCHLUSS.Proc13_32B5(@F);
  DATEN.Proc2_0D4C(Seg(F), Ofs(F));
  ABRECHNE.Proc1_539F(Seg(F), Ofs(F));
  ANIM.Proc17_8A07(Seg(F), Ofs(F));
  AUKTION.Proc5_2506(Seg(F), Ofs(F));
  BAUFEN.Proc3_34A0(Seg(F), Ofs(F), MainParts.Selector, MainParts.Offset);
  AUKTION.Proc5_3E41(Seg(F), Ofs(F));
  DATEN.Proc2_2FEA(Seg(F), Ofs(F));
  BAUEN.Proc21_32EC(Seg(F), Ofs(F));
  DARSTELL.Proc10_313A(Seg(F), Ofs(F));
  HIGHSCOR.Proc8_1564(Seg(F), Ofs(F));
  DATEN.Proc2_3E8A(Seg(F), Ofs(F));
  GELD.Proc14_3BF8(PMoneyFile9(@F)^, PMoneyFile9(MAP.G6F04)^);
  GFX.Proc6_2BC5(Seg(F), Ofs(F));
  BAUFEN.Proc3_3E46(Seg(F), Ofs(F));
  BAUFEN.Proc3_38FD(Seg(F), Ofs(F));
  HAUS.Proc9_25EA(F);
  THINTERG.Proc0_3B06(Seg(F), Ofs(F));
  DATWIN.Proc4_2B1D(F, PStateFile9(MAP.P6532)^);
  SOUND.Proc20_314C(Seg(F), Ofs(F));
  SEG15.Proc15_34AD(Seg(F), Ofs(F));
  MENU.Proc16_3C6D(Seg(F), Ofs(F));
  DATWIN.Proc4_3F4E(Seg(F), Ofs(F));
  UEBERMAP.Proc23_50DE(Seg(F), Ofs(F), OverParts.Selector, OverParts.Offset);
  SOUND.Proc20_23C9(Seg(F), Ofs(F));
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x00092bae }
procedure Proc9_2BAE(FileName: string);
{$I-}
type
  TFarWordsFile9 = packed record Offset, Selector: Word; end;
  PStateFile9 = ^TState4;
  { shortcut: GELD types its file formal as a record; remove this view when its owner fixes the declaration. }
  PMoneyFile9 = ^TRec3B27;
var
  F: file;
  MainParts: TFarWordsFile9 absolute MAP.P6516;
  OverParts: TFarWordsFile9 absolute MAP.G723A;
begin
  Assign(F, FileName);
  Rewrite(F, 1);
  BlockWrite(F, DataVal.Data0000_004E[0], 6);
  THINTERG.Proc0_032E(F);
  SCHLUSS.Proc13_32DF(@F);
  DATEN.Proc2_0B02(Seg(F), Ofs(F));
  ABRECHNE.Proc1_54C0(Seg(F), Ofs(F));
  ANIM.Proc17_8950(Seg(F), Ofs(F));
  AUKTION.Proc5_25F4(Seg(F), Ofs(F));
  BAUFEN.Proc3_3350(Seg(F), Ofs(F), MainParts.Selector, MainParts.Offset);
  AUKTION.Proc5_3E3A(Seg(F), Ofs(F));
  DATEN.Proc2_2FCE(Seg(F), Ofs(F));
  BAUEN.Proc21_3080(Seg(F), Ofs(F));
  DARSTELL.Proc10_2EAA(Seg(F), Ofs(F));
  HIGHSCOR.Proc8_156B(Seg(F), Ofs(F));
  Close(F);
  Reset(F, 1);
  Seek(F, FileSize(F));
  DATEN.Proc2_3EE7(Seg(F), Ofs(F));
  GELD.Proc14_3B27(PMoneyFile9(@F)^, PMoneyFile9(MAP.G6F04)^);
  GFX.Proc6_2BAE(Seg(F), Ofs(F));
  BAUFEN.Proc3_3DD6(Seg(F), Ofs(F));
  BAUFEN.Proc3_38F6(Seg(F), Ofs(F));
  HAUS.Proc9_2524(F);
  THINTERG.Proc0_3AFF(Seg(F), Ofs(F));
  DATWIN.Proc4_2909(F, PStateFile9(MAP.P6532)^);
  SOUND.Proc20_3145(Seg(F), Ofs(F));
  SEG15.Proc15_33E5(Seg(F), Ofs(F));
  MENU.Proc16_3C3C(Seg(F), Ofs(F));
  DATWIN.Proc4_3F47(Seg(F), Ofs(F));
  UEBERMAP.Proc23_4E34(F, POver23(MAP.G723A)^);
  SOUND.Proc20_232F(Seg(F), Ofs(F));
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x00092d72 }
procedure Proc9_2D72(FileName: string);
{$I-}
type
  TMapHeader9 = packed array[0..$FF] of Byte;
  TMapHeaders9 = packed record
    Pad2E00: array[0..$1D5] of Byte;
    BeforeMap, AfterMap: TMapHeader9;
  end;
var
  F: file;
  { Logical $2e00..$31d6 spans adjacent DATAVAL chunks; no second storage. }
  Headers: TMapHeaders9 absolute DataVal.Data2E00;
begin
  Assign(F, FileName);
  Rewrite(F, 1);
  BlockWrite(F, Headers.BeforeMap, SizeOf(TMapHeader9));
  THINTERG.Proc0_0243(Seg(F), Ofs(F));
  BlockWrite(F, Headers.AfterMap, SizeOf(TMapHeader9));
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x00092dff }
procedure Proc9_2DFF;
{$I-}
type
  PString9 = ^string;
  TRows9 = array[0..672, 0..11] of Word;
  PRows9 = ^TRows9;
var
  I: Integer;
  J: ShortInt;
  F: Text;
  S: string;
  Rows: PRows9 absolute MAP.Pad54F6;
begin
  Assign(F, PString9(@MAP.G4DE2)^ + 'Hauspos.dat');
  Reset(F);
  for I := 0 to 672 do
  begin
    if not Eof(F) then
      ReadLn(F, S);
    for J := 0 to 11 do
    begin
      Rows^[I, J] := StrToInt(Copy(S, 1, 5));
      Delete(S, 1, 5);
    end;
  end;
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x00092ed8 }
procedure Proc9_2ED8;
{$I-}
type
  PString9 = ^string;
  TRows9 = array[0..126, 0..7] of Word;
  PRows9 = ^TRows9;
var
  I: Integer;
  J: ShortInt;
  F: Text;
  S: string;
  Rows: PRows9 absolute MAP.Sel10Board;
begin
  Assign(F, PString9(@MAP.G4DE2)^ + 'HausNr.dat');
  Reset(F);
  for I := 0 to 126 do
  begin
    if not Eof(F) then
      ReadLn(F, S)
    else
      Halt(0);
    for J := 0 to 7 do
    begin
      Rows^[I, J] := StrToInt(Copy(S, 1, 5));
      Delete(S, 1, 5);
    end;
  end;
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x00092fbd }
procedure Proc9_2FBD;
{$I-}
type
  PString9 = ^string;
  TRows9 = array[0..140, 0..5] of Word;
  PRows9 = ^TRows9;
  TSlots9 = packed record
    Pad: array[0..5] of Byte;
    Rows: PRows9;
  end;
var
  I: Integer;
  J: Integer;
  F: Text;
  S: string;
  Slots: TSlots9 absolute MAP.Pad54DC;
begin
  Assign(F, PString9(@MAP.G4DE2)^ + 'grounpos.dat');
  Reset(F);
  for I := 0 to 140 do
  begin
    if not Eof(F) then
      ReadLn(F, S);
    for J := 0 to 5 do
    begin
      Slots.Rows^[I, J] := StrToInt(Copy(S, 1, 5));
      Delete(S, 1, 5);
    end;
  end;
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x00093098 }
procedure Proc9_3098;
{$I-}
type
  PString9 = ^string;
  TRows9 = array[0..94, 0..1] of Word;
  PRows9 = ^TRows9;
var
  I: Integer;
  J: ShortInt;
  F: Text;
  S: string;
  Rows: PRows9 absolute MAP.Tbl54E6;
begin
  Assign(F, PString9(@MAP.G4DE2)^ + 'groundNr.dat');
  Reset(F);
  for I := 0 to 94 do
  begin
    if not Eof(F) then
      ReadLn(F, S);
    for J := 0 to 1 do
    begin
      Rows^[I, J] := StrToInt(Copy(S, 1, 5));
      Delete(S, 1, 5);
    end;
  end;
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x00093172 }
procedure Proc9_3172;
{$I-}
type
  PString9 = ^string;
  TRows9 = array[0..132, 0..5] of Word;
  PRows9 = ^TRows9;
  TSlots9 = packed record
    Pad: array[0..1] of Byte;
    Rows: PRows9;
  end;
var
  I: Integer;
  J: Integer;
  F: Text;
  S: string;
  Slots: TSlots9 absolute MAP.Pad54DC;
begin
  Assign(F, PString9(@MAP.G4DE2)^ + 'gfxpos.dat');
  Reset(F);
  for I := 0 to 132 do
  begin
    if not Eof(F) then
      ReadLn(F, S)
    else
      Halt(0);
    for J := 0 to 5 do
    begin
      Slots.Rows^[I, J] := StrToInt(Copy(S, 1, 5));
      Delete(S, 1, 5);
    end;
  end;
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x00093256 }
procedure Proc9_3256;
{$I-}
type
  PString9 = ^string;
  TRows9 = array[0..44, 0..5] of Word;
  PRows9 = ^TRows9;
var
  I: Integer;
  J: Integer;
  F: Text;
  S: string;
  Rows: PRows9 absolute MAP.Pad54EA;
begin
  Assign(F, PString9(@MAP.G4DE2)^ + 'straspos.dat');
  Reset(F);
  for I := 0 to 44 do
  begin
    if not Eof(F) then
      ReadLn(F, S)
    else
      Halt(0);
    for J := 0 to 5 do
    begin
      Rows^[I, J] := StrToInt(Copy(S, 1, 5));
      Delete(S, 1, 5);
    end;
  end;
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x00093339 }
procedure Proc9_3339;
{$I-}
type
  PString9 = ^string;
  TRows9 = array[0..39, 0..5] of Word;
  PRows9 = ^TRows9;
  TSlots9 = packed record
    Pad: array[0..3] of Byte;
    Rows: PRows9;
  end;
var
  I: Integer;
  J: Integer;
  F: Text;
  S: string;
  Slots: TSlots9 absolute MAP.Pad54EA;
begin
  Assign(F, PString9(@MAP.G4DE2)^ + 'Flusspos.dat');
  Reset(F);
  for I := 0 to 39 do
  begin
    if not Eof(F) then
      ReadLn(F, S)
    else
      Halt(0);
    for J := 0 to 5 do
    begin
      Slots.Rows^[I, J] := StrToInt(Copy(S, 1, 5));
      Delete(S, 1, 5);
    end;
  end;
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x0009341c }
procedure Proc9_341C;
{$I-}
type
  PString9 = ^string;
  TRows9 = array[0..126, 0..3] of LongInt;
  PRows9 = ^TRows9;
var
  I: Integer;
  J: ShortInt;
  F: Text;
  UnusedLine: string;
  Rows: PRows9 absolute MAP.G736E;
begin
  Assign(F, PString9(@MAP.G4DE2)^ + 'Hausprei.dat');
  Reset(F);
  for I := 0 to 126 do
  begin
    for J := 0 to 2 do
      Read(F, Rows^[I, J]);
    Rows^[I, 3] := Rows^[I, 2];
    ReadLn(F);
  end;
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x000934ee }
procedure Proc9_34EE;
{$I-}
type
  PString9 = ^string;
  TRows9 = array[0..126, 0..9] of Word;
  PRows9 = ^TRows9;
var
  I: Integer;
  J: ShortInt;
  F: Text;
  UnusedLine: string;
  Rows: PRows9 absolute MAP.G7372;
begin
  Assign(F, PString9(@MAP.G4DE2)^ + 'Hausdata.dat');
  Reset(F);
  for I := 0 to 126 do
  begin
    for J := 0 to 9 do
      Read(F, Rows^[I, J]);
    ReadLn(F);
  end;
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x0009358f }
procedure Proc9_358F;
{$I-}
type
  PString9 = ^string;
  TLines9 = array[0..126] of string;
  PLines9 = ^TLines9;
var
  I: Integer;
  F: Text;
  S: string;
  Done: Boolean;
  First: PLines9 absolute MAP.G7366;
  Second: PLines9 absolute MAP.G736A;
begin
  Assign(F, PString9(@MAP.AuktionTxt)^ + 'HausName.txt');
  Reset(F);
  I := 0;
  Done := False;
  repeat
    ReadLn(F, S);
    if (S[1] = '*') and (S[2] = '*') and (S[3] = '*') then
      Done := True
    else if I <= 126 then
    begin
      Move(S, First^[I], $FF);
      Inc(I);
    end;
  until Done;
  I := 0;
  Done := False;
  repeat
    ReadLn(F, S);
    if ((S[1] = '*') and (S[2] = '*') and (S[3] = '*')) or (I > 126) then
      Done := True
    else
    begin
      Move(S, Second^[I], $FF);
      Inc(I);
    end;
  until Done;
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x000936b2 }
procedure Proc9_36B2;
{$I-}
type
  PString9 = ^string;
  TLines9 = array[0..7] of string;
  PLines9 = ^TLines9;
var
  I: Integer;
  F: Text;
  S: string;
  Lines: PLines9 absolute MAP.G7362;
begin
  Assign(F, PString9(@MAP.AuktionTxt)^ + 'Auswahl.txt');
  Reset(F);
  ReadLn(F, S);
  for I := 0 to 7 do
  begin
    ReadLn(F, S);
    Move(S, Lines^[I], $FF);
  end;
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x0009375e }
procedure Proc9_375E;
{$I-}
type
  PString9 = ^string;
  TTextSlots9 = packed record
    Pad: array[0..7] of Byte;
    First, Second, Third: Pointer;
  end;
var
  F: Text;
  S: string;
  Slots: TTextSlots9 absolute MAP.Pad734E;
begin
  Assign(F, PString9(@MAP.AuktionTxt)^ + 'Sabotext.txt');
  Reset(F);
  ReadLn(F, S);
  ReadLn(F, S);
  Move(S, Slots.First^, $FF);
  ReadLn(F, S);
  ReadLn(F, S);
  Move(S, Slots.Second^, $FF);
  ReadLn(F, S);
  ReadLn(F, S);
  Move(S, Slots.Third^, $FF);
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x0009387c }
procedure Proc9_387C;
{$I-}
type
  PString9 = ^string;
  TLines9 = array[1..31] of string;
  PLines9 = ^TLines9;
var
  I: Integer;
  F: Text;
  S: string;
  Lines: PLines9 absolute MAP.G734A;
begin
  Assign(F, PString9(@MAP.AuktionTxt)^ + 'Fehler.txt');
  Reset(F);
  for I := 1 to 31 do
    if not Eof(F) then
    begin
      ReadLn(F, S);
      Delete(S, 1, 3);
      Move(S, Lines^[I], $FF);
    end
    else
      Halt(0);
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x00093a30 }
procedure Proc9_3A30(Bucket: PArr9; Root: PChar);
var
  K, Count, Idx: Word;
  Entry, Next: PChar;
begin
  FillChar(Bucket^, PWord9(@Root[Ord(Root[1]) + $A])^ * 4, 0);
  repeat
    Inc(Root, Ord(Root[1]) + 2);
    Next := PChar(PPointer9(@Root[4])^);
    Count := PWord9(@Root[Ord(Root[1]) + $B])^;
    Entry := PChar(@Root[Ord(Root[1]) + $D]);
    for K := 1 to Count do
    begin
      Idx := PWord9(@Entry[$16])^;
      if Bucket^[Idx] = nil then
        Bucket^[Idx] := Entry;
      Inc(Entry, Ord(Entry[$18]) + $19);
    end;
    Root := Next;
  until Root = nil;
end;

{ ADDRESS: MAIN 0x000926b0 }
procedure TFernseher.FormShow;
begin
end;

{ ADDRESS: MAIN 0x000926f6 }
procedure TFernseher.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
type
  TQueueEntry9 = packed record
    Pad: array[0..$113] of Byte;
    AX, AY, BX, BY: Word;
  end;
  TQueue9 = array[0..25] of TQueueEntry9;
  PQueue9 = ^TQueue9;
  TWords6670 = packed record Pad: Word; Value: LongInt; end;
  TFarWordsKey9 = packed record Offset, Selector: Word; end;
  PMainKey9 = ^TMainKey9;
  TMainKey9 = packed record Pad: array[0..$183] of Byte; Image: TControl; end;
var
  Queue: PQueue9 absolute MAP.G663A;
  Words: TWords6670 absolute MAP.Pad6670;
  MainParts: TFarWordsKey9 absolute MAP.P6532;
{$F-}
{ ADDRESS: MAIN 0x000926b7 }
procedure StopTV;
var
  TV: TFernseher absolute MAP.G6628;
begin
  if MAP.B662C = 1 then
  begin
    Proc9_034F;
    if MAP.B662D = 1 then
    begin
      TV.MediaPlayer2.Close;
      Proc20_254F;
      Proc20_2453(MAP.P6334);
      MAP.B662D := 0;
    end;
  end;
end;
{$F+}
begin
  if (Shift = []) or (Shift = [ssShift]) then
  begin
    case Key of
      $1B, $20:
        begin
          StopTV;
          Proc9_077A;
        end;
      $25:
        begin
          StopTV;
          if Integer(MAP.W6638) > 0 then
            Dec(MAP.W6638)
          else
            MAP.W6638 := 0;
          Words.Value := 3;
          Proc9_087F(MAP.W6638);
          SOUND.Proc20_30B6(9);
        end;
      $27:
        begin
          StopTV;
          if Integer(MAP.W6638) < Integer(MAP.W6664) then
            Inc(MAP.W6638)
          else
            MAP.W6638 := MAP.W6664;
          Words.Value := 3;
          Proc9_087F(MAP.W6638);
          SOUND.Proc20_30B6(9);
        end;
      $D:
        begin
          StopTV;
          if MAP.B662E = 1 then
          begin
            MAP.B662E := 0;
            Proc9_087F(MAP.W6638);
            DATWIN.Proc4_0787(Queue^[MAP.W6638].BX, Queue^[MAP.W6638].BY,
              MainParts.Selector, MainParts.Offset);
            PMainKey9(MAP.P6532)^.Image.Refresh;
            SOUND.Proc20_30B6(9);
          end
          else
          begin
            MAP.B662E := 1;
            Proc9_087F(MAP.W6638);
            DATWIN.Proc4_0787(Queue^[MAP.W6638].AX, Queue^[MAP.W6638].AY,
              MainParts.Selector, MainParts.Offset);
            PMainKey9(MAP.P6532)^.Image.Refresh;
            SOUND.Proc20_30B6(9);
          end;
        end;
    end;
  end
  else if Shift = [ssAlt] then
    if Key = $73 then
    begin
      Key := $FF;
      Proc9_077A;
    end;
end;

{ ADDRESS: MAIN 0x0009286b }
procedure TFernseher.tvimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  Proc9_15E6(X, Y);
end;

{ ADDRESS: MAIN 0x0009287d }
procedure TFernseher.tvimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  Proc9_1794(X, Y);
end;

{ ADDRESS: MAIN 0x0009288f }
procedure TFernseher.tvleiimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  PPoint9 = ^TPoint;
begin
  PChar(Self)[$190] := #0;
  if (X >= $10) and (X <= Integer(PWord9(PChar(Self) + $22)^)) and (Y >= 0) and (Y < $10) then begin
    PChar(Self)[$190] := #1;
    WinProcs.GetCursorPos(PPoint9(PChar(Self) + $191)^);
    PWord9(PChar(Self) + $191)^ := PWord9(PChar(Self) + $191)^ - PWord9(PChar(Self) + $1E)^;
    PWord9(PChar(Self) + $193)^ := PWord9(PChar(Self) + $193)^ - PWord9(PChar(Self) + $20)^;
    if PChar(Self)[$19B] = #0 then begin
      PWord9(PChar(Self) + $199)^ := PWord9(PChar(Self) + $24)^;
      Height := 16;
    end;
    if ssDouble in Shift then PChar(Self)[$19B] := #1 else PChar(Self)[$19B] := #0;
  end
  else
    Proc9_1939(X, Y);
end;

{ ADDRESS: MAIN 0x00092922 }
procedure TFernseher.tvleiimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if PChar(Self)[$190] <> #0 then begin
    if PChar(Self)[$19B] = #0 then
      Height := Integer(PWord9(PChar(Self) + $199)^);
  end
  else
    Proc9_1A4B(X, Y);
end;

{ ADDRESS: MAIN 0x00092955 }
procedure TFernseher.tvleiimageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
type
  TDrag9 = packed record
    Pad: array[0..$18F] of Byte;
    Dragging: Byte;
    Anchor, Cursor: TPoint;
  end;
  PDrag9 = ^TDrag9;
begin
  if PDrag9(Self)^.Dragging <> 0 then
    if ssLeft in Shift then
    begin
      WinProcs.GetCursorPos(PDrag9(Self)^.Cursor);
      Left := Integer(Proc6_0F53(LongInt(Integer(MAP.W54FC) - Width),
        Proc6_0F19(0, LongInt(PDrag9(Self)^.Cursor.X - PDrag9(Self)^.Anchor.X))));
      Top := Integer(Proc6_0F53(LongInt(Integer(MAP.W54FE) - Height),
        Proc6_0F19(0, LongInt(PDrag9(Self)^.Cursor.Y - PDrag9(Self)^.Anchor.Y))));
    end;
end;

{ ADDRESS: MAIN 0x000929e2 }
procedure TFernseher.FormHide;
begin
  if MAP.B662C <> 0 then Proc9_034F;
  Proc20_254F;
  Proc20_2453(MAP.P6334);
end;
{ Synthetic CallersInit9 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  genuine startup is HOLIDAY.DPR LoadPools/LoadTables/LoadData/
  CreateForm/Run. Dummy nil arguments must never run. }
end.
