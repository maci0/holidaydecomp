unit Monitor;
{ Reconstructed scaffold, holiday.exe code segment 9 (16016 bytes).
  This is form unit for TFernseher; the original kept its forms inside the segment's own  unit
  (docs/tree.md).
  Evidence: form TFernseher, 5 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

uses WinTypes, MPlayer, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils;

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
  TTVDragStateView = packed record
    UnknownPrefix: array[0..$1D] of Byte;
    WindowLeft, WindowTop, WindowWidth, WindowHeight: Integer;
    UnknownControlFields: array[0..$169] of Byte;
    Dragging: Byte;
    Anchor, Cursor: TPoint;
    ExpandedHeight: Integer;
    Collapsed: Byte;
  end;
  PTVDragStateView = ^TTVDragStateView;

function FieldAddr9(P: PFar9): Pointer;
function Proc9_3942(Root: PChar; N: Word): PChar;
function Proc9_396E(Key: string; Root: PChar): LongInt;
function Proc9_39C2(Key: string; Root: PChar): LongInt;
procedure CloseNewsMonitor;
procedure QueueNewsMessage(A0, A1, A2: Word; A3, A4, A5: LongInt; Flag: Boolean);
procedure ShowNewsEntry(Index: Word);
procedure HandleMonitorImageMouseDown(X, Y: Integer);
procedure HandleMonitorImageMouseUp(X, Y: Integer);
procedure HandleMonitorTitleMouseDown(X, Y: Integer);
procedure HandleMonitorTitleMouseUp(X, Y: Integer);
procedure UpdateNewsMonitorPlayback;
procedure Stub15CD(var A);
procedure Stub625(var A, B);
procedure Stub6AC(var A);
procedure Stub70B(var A);
procedure StubA31(var A, B; N: Word);
procedure Stub8EF;
procedure LoadNewsMonitorResources;
procedure FreeNewsMonitorResources;
procedure WriteNewsMonitorState(var F: file);
procedure ReadNewsMonitorState(var F: file);
procedure InitializeSessionOptions;
procedure LoadSavedGame(FileName: string);
procedure SaveGameToFile(FileName: string);
procedure SaveTerrainMapToFile(FileName: string);
procedure LoadBuildingPositions;
procedure LoadBuildingNumbers;
procedure LoadGroupPositions;
procedure LoadGroundNumbers;
procedure LoadGraphicPositions;
procedure LoadRoadPositions;
procedure LoadRiverPositions;
procedure LoadBuildingPrices;
procedure LoadBuildingData;
procedure LoadBuildingNames;
procedure LoadBuildingCategoryNames;
procedure LoadSabotageText;
procedure LoadErrorMessages;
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

{$IFDEF ENGLISH}
uses WinProcs, STATEIO, BACKGROU, MIDIPLAY, DUMMY, ABRECHNE, DATEN, BAUMENU, SCHIRM, ENDE, AUKTION,
  SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS, DARSTELL, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, SEG15,
  UBERMENU, WASNUN, PAUSE, HELP, ANIM, OBJEKT, SOUND, BAUEN, MAP, UEMAP2, SEG24;
{$ELSE}
uses WinProcs, STATEIO, BACKGROU, DUMMY, ABRECHNE, DATEN, BAUMENU, SCHIRM, ENDE, AUKTION, SABOTAGE,
  GFX, INFOBOXU, DATMENU, KOMPASS, DARSTELL, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, SEG15, UBERMENU,
  WASNUN, PAUSE, HELP, ANIM, OBJEKT, SOUND, BAUEN, MAP, UEMAP2, SEG24;
{$ENDIF}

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
procedure PlayMonitorVideo(FileName: string);
type
  TWords6670 = packed record Pad: Word; Value: LongInt; end;
  PPath9 = ^string;
var
  SavedTimer, SavedEnabled: Boolean;
  TV: TFernseher absolute MAP.MonitorFormPtr;
  Main: THauptschirm absolute MAP.MainScreenFormPtr;
  Other: TForm absolute MAP.InfoBoxFormPtr;
  App: TApplication absolute Forms.Application;
  Words: TWords6670 absolute MAP.Pad6670;
begin
  if TV.Visible then
  begin
    SOUND.DeactivateWaveMixer;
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
procedure StopMonitorVideo;
type
  TWords6670 = packed record
    Pad: Word;
    Value: LongInt;
  end;
var
  Words: TWords6670 absolute MAP.Pad6670;
  TV: TFernseher absolute MAP.MonitorFormPtr;
begin
  Words.Value := 2;
  TV.Panel1.Hide;
  TV.MediaPlayer1.Eject;
  MAP.B662C := 0;
  TV.MediaPlayer1.Close;
  if MAP.B662D = 1 then
  begin
    TV.MediaPlayer2.Close;
    ActivateWaveMixer;
    SetWaveOutputVolume(MAP.WaveEffectsVolume);
    MAP.B662D := 0;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000903c5 }
function FormatNewsMessage(Index: Word): string;
type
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
  Queue: PQueue9 absolute MAP.G663A;
  Texts: array[0..2] of PText9 absolute MAP.G663E;
  Names: TNames9 absolute DATEN.Buf0902;
  NameCell: TNameCell9 absolute MAP.Pad734E;
begin
  I := 1;
  Unused.B13 := 0;
  S := '';
  Unused.W8 := 0;
  Unused.W4 := 0;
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
            '1': begin S := S + GFX.FormatScaledInteger(Queue^[Index].V0); Inc(I); end;
            '2': begin S := S + GFX.FormatScaledInteger(Queue^[Index].V1); Inc(I); end;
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
  FormatNewsMessage := S;
end;
{$F+}

{ ADDRESS: MAIN 0x0009077a }
procedure CloseNewsMonitor;
var
  TV: TFernseher absolute MAP.MonitorFormPtr;
  Main: TForm absolute MAP.MainScreenFormPtr;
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
    DATEN.DeactivateModeButton(3);
    if MAP.B662C <> 0 then
      StopMonitorVideo;
    if MAP.B662D = 1 then
    begin
      TV.MediaPlayer2.Close;
      SOUND.ActivateWaveMixer;
      SOUND.SetWaveOutputVolume(MAP.WaveEffectsVolume);
      MAP.B662D := 0;
    end;
    TV.Hide;
    SOUND.PlaySoundEffect($E);
    Main.Show;
  end;
  DATEN.Pair0066[1] := 0;
  if DATEN.Pair0060[1] <> 0 then
  begin
    SOUND.ActivateWaveMixer;
    SOUND.SetWaveOutputVolume(MAP.WaveEffectsVolume);
  end;
end;

{$F-}
{ ADDRESS: MAIN 0x0009087f }
procedure DrawNewsEntry(Index: Word);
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
  TV: TFernseher absolute MAP.MonitorFormPtr;
  Back: Graphics.TBitmap absolute MAP.G6650;
  Photo: Graphics.TBitmap absolute MAP.Pad6654;
  Marker: Graphics.TBitmap absolute MAP.G6666;
  Handles: THandles9 absolute MAP.Pad665C;
  MarkerHandle: Word absolute MAP.Pad666A;
  MarkerPos: TMarkerPos9 absolute KOMPASS.Data1A00_0000;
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
  GFX.DrawBitmapText(Pointer(TV.tvimage), 9, $C0, $26, $87, 0, 1, Queue^[Index].Text);
  GFX.DrawBitmapText(Pointer(TV.tvimage), $A, $18, $D6, $131, 0, 1, FormatNewsMessage(Index));
  TV.tvimage.Refresh;
end;
{$F+}

{ ADDRESS: MAIN 0x00090a54 }
procedure QueueNewsMessage(A0, A1, A2: Word; A3, A4, A5: LongInt; Flag: Boolean);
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
  TCoord9 = packed record X, Y: Word; end;
  TCategories9 = packed record
    Kind: array[0..89] of Word;
  end;
var
  Unused, J, I: Integer;
  Queue: PQueue9 absolute MAP.G663A;
  Names: PMediaNames9 absolute MAP.G6630;
  TV: TFernseher absolute MAP.MonitorFormPtr;
  Main: THauptschirm absolute MAP.MainScreenFormPtr;
  Stamp: LongInt absolute MAP.G653A;
  Coord: LongInt absolute MAP.ViewportOriginX;
  Ticks: LongInt absolute MAP.W6676;
  Categories: TCategories9 absolute KOMPASS.G199E;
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
          Queue^[J].Text := Queue^[J + 1].Text;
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
  Queue^[MAP.W6638].Text := GFX.FormatCalendarDate(GFX.PCalendarTextView(MAP.GameCalendar)^);
  Queue^[MAP.W6638].CoordB := Coord;
  Queue^[MAP.W6638].CoordA := A5;
  case Categories.Kind[A0] of
    0:
      if DATEN.Pair005C[0] <> 0 then
      begin
        if Flag then
        begin
          SCHIRM.RecenterMainMapViewport(TCoord9(Queue^[MAP.W6638].CoordA).X,
            TCoord9(Queue^[MAP.W6638].CoordA).Y, @SCHIRM.TState4(MAP.MainScreenFormPtr^));
          Main.Hauptbild.Refresh;
        end;
        ShowNewsEntry(MAP.W6638);
        MAP.B667D := 1;
        if (DATEN.Pair0066[0] <> 0) and (Names^[Queue^[MAP.W6638].Kind].Sound <> 'kein') then
        begin
          TV.MediaPlayer2.FileName := MAP.SpeechDirectoryPaths[Queue^[MAP.W6638].Code mod 3] +
            Names^[Queue^[MAP.W6638].Kind].Sound;
          TV.MediaPlayer2.Open;
          MAP.B662D := 1;
        end
        else
          MAP.B662D := 0;
        SOUND.PlaySoundEffect($24);
        Ticks := WinProcs.GetTickCount;
      end;
    1:
      if DATEN.Pair005C[1] <> 0 then
      begin
        if Flag then
        begin
          SCHIRM.RecenterMainMapViewport(TCoord9(Queue^[MAP.W6638].CoordA).X,
            TCoord9(Queue^[MAP.W6638].CoordA).Y, @SCHIRM.TState4(MAP.MainScreenFormPtr^));
          Main.Hauptbild.Refresh;
        end;
        ShowNewsEntry(MAP.W6638);
        MAP.B667D := 1;
        if (DATEN.Pair0066[0] <> 0) and (Names^[Queue^[MAP.W6638].Kind].Sound <> 'kein') then
        begin
          TV.MediaPlayer2.FileName := MAP.SpeechDirectoryPaths[Queue^[MAP.W6638].Code mod 3] +
            Names^[Queue^[MAP.W6638].Kind].Sound;
          TV.MediaPlayer2.Open;
          MAP.B662D := 1;
        end
        else
          MAP.B662D := 0;
        SOUND.PlaySoundEffect($24);
        Ticks := WinProcs.GetTickCount;
      end;
    2:
      if DATEN.Pair005E[0] <> 0 then
      begin
        if Flag then
        begin
          SCHIRM.RecenterMainMapViewport(TCoord9(Queue^[MAP.W6638].CoordA).X,
            TCoord9(Queue^[MAP.W6638].CoordA).Y, @SCHIRM.TState4(MAP.MainScreenFormPtr^));
          Main.Hauptbild.Refresh;
        end;
        ShowNewsEntry(MAP.W6638);
        MAP.B667D := 1;
        if (DATEN.Pair0066[0] <> 0) and (Names^[Queue^[MAP.W6638].Kind].Sound <> 'kein') then
        begin
          TV.MediaPlayer2.FileName := MAP.SpeechDirectoryPaths[Queue^[MAP.W6638].Code mod 3] +
            Names^[Queue^[MAP.W6638].Kind].Sound;
          TV.MediaPlayer2.Open;
          MAP.B662D := 1;
        end
        else
          MAP.B662D := 0;
        SOUND.PlaySoundEffect($24);
        Ticks := WinProcs.GetTickCount;
      end;
    3:
      if DATEN.Pair005E[1] <> 0 then
      begin
        if Flag then
        begin
          SCHIRM.RecenterMainMapViewport(TCoord9(Queue^[MAP.W6638].CoordA).X,
            TCoord9(Queue^[MAP.W6638].CoordA).Y, @SCHIRM.TState4(MAP.MainScreenFormPtr^));
          Main.Hauptbild.Refresh;
        end;
        ShowNewsEntry(MAP.W6638);
        MAP.B667D := 1;
        if (DATEN.Pair0066[0] <> 0) and (Names^[Queue^[MAP.W6638].Kind].Sound <> 'kein') then
        begin
          TV.MediaPlayer2.FileName := MAP.SpeechDirectoryPaths[Queue^[MAP.W6638].Code mod 3] +
            Names^[Queue^[MAP.W6638].Kind].Sound;
          TV.MediaPlayer2.Open;
          MAP.B662D := 1;
        end
        else
          MAP.B662D := 0;
        SOUND.PlaySoundEffect($24);
        Ticks := WinProcs.GetTickCount;
      end;
    4:
      begin
        ShowNewsEntry(MAP.W6638);
        MAP.B667D := 1;
        if (DATEN.Pair0066[0] <> 0) and (Names^[Queue^[MAP.W6638].Kind].Sound <> 'kein') then
        begin
          TV.MediaPlayer2.FileName := MAP.SpeechDirectoryPaths[Queue^[MAP.W6638].Code mod 3] +
            Names^[Queue^[MAP.W6638].Kind].Sound;
          TV.MediaPlayer2.Open;
          MAP.B662D := 1;
        end
        else
          MAP.B662D := 0;
        SOUND.PlaySoundEffect($24);
        Ticks := WinProcs.GetTickCount;
      end;
  end;
end;


{ ADDRESS: MAIN 0x000912e9 }
procedure ShowNewsEntry(Index: Word);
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
  Base, Pos: TMapPoint;
  Kind, I, J: Integer;
  TV: TFernseher absolute MAP.MonitorFormPtr;
  Queue: PQueue9 absolute MAP.G663A;
  Words: TWords6670 absolute MAP.Pad6670;
  Back: Graphics.TBitmap absolute MAP.G6658;
  Marker: Graphics.TBitmap absolute MAP.G6666;
  MarkerHandle: Word absolute MAP.Pad666A;
  Handles: THandles9 absolute MAP.Pad665C;
  Bounds: TLabelBounds9 absolute KOMPASS.Data1A00_0000;
  Ticks: LongInt absolute MAP.W6676;
begin
  if MAP.B667C = 0 then
  begin
    TV.Panel1.Hide;
    DATEN.Pair0066[1] := 1;
    MAP.B667D := 0;
    DATEN.ActivateModeButton(3);
    MAP.Pad667A[0] := 0;
    Words.Value := 0;
    TV.Top := Integer(MAP.W664C);
    TV.Left := Integer(MAP.W664A);
    if Queue^[Index].Kind = $15 then
    begin
      GFX.NormalizeMapPoint(MAP.PLong22(@Queue^[Index].AX)^, Base);
      Kind := DUMMY.ReadBoundedStructureTileKind(Integer(Base.X), Integer(Base.Y));
      for I := 0 to GFX.PSel6(MAP.Sel10Board)^[Kind].W6 - 1 do
        for J := 0 to PIntegerTile9(@GFX.PSel6(MAP.Sel10Board)^[Kind].B8)^ - 1 do
        begin
          Pos.X := Integer(Base.X) + I;
          Pos.Y := Integer(Base.Y) + J;
          ANIM.SpawnActorAtPosition(MAP.PLong22(@Pos)^, $46);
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
    DrawNewsEntry(Index);
    Handles.Source := Back.Canvas.Handle;
    Handles.Dest := TV.tvleiimage.Canvas.Handle;
    WinProcs.BitBlt(Handles.Dest, 0, 0, $160, $10, Handles.Source, 0, 0, $00CC0020);
    GFX.DrawBitmapText(Pointer(TV.tvleiimage), $A, 0, 0, Bounds.Right - Bounds.Left,
      0, 1, PLabelText9(MAP.G6634)^);
    MarkerHandle := Marker.Canvas.Handle;
    INFOBOXU.HideInfoBox(@PChar(MAP.InfoBoxFormPtr)^);
    TV.Enabled := True;
    TV.Show;
    SOUND.PlaySoundEffect($D);
    Ticks := WinProcs.GetTickCount;
  end
  else
    DATEN.DeactivateModeButton(3);
end;

{$F-}
{ ADDRESS: MAIN 0x00091599 }
function IsMonitorControlHit(X, Y: Integer; Region: ShortInt): Boolean;
type
  TBounds9 = packed record
    AMin, BMin, AMax, BMax: Integer;
  end;
  TBoundsView9 = packed record
    Pad: array[0..81] of Byte;
    Rows: array[0..6] of TBounds9;
  end;
var
  Bounds: TBoundsView9 absolute KOMPASS.Data1A00_0000;
begin
  IsMonitorControlHit := PointWithinBounds(X, Y,
    Bounds.Rows[Region].AMin, Bounds.Rows[Region].BMin,
    Bounds.Rows[Region].AMax, Bounds.Rows[Region].BMax);
end;
{$F+}

{ ADDRESS: MAIN 0x000915e6 }
procedure HandleMonitorImageMouseDown(X, Y: Integer);
type
  TBoundsEntry9 = packed record AX, AY, BX, BY: Integer; end;
  TBounds9 = packed record
    Pad: array[0..81] of Byte;
    Rows: array[0..6] of TBoundsEntry9;
  end;
  THandles9 = packed record Source, Dest, Back: Word; end;
var
  TV: TFernseher absolute MAP.MonitorFormPtr;
  Marker: Graphics.TBitmap absolute MAP.G6666;
  MarkerHandle: Word absolute MAP.Pad666A;
  Handles: THandles9 absolute MAP.Pad665C;
  Bounds: TBounds9 absolute KOMPASS.Data1A00_0000;
  Region: Byte absolute MAP.Pad664E;
begin
  if MAP.B662C = 1 then
    StopMonitorVideo;
  if MAP.B662D = 1 then
  begin
    TV.MediaPlayer2.Close;
    SOUND.ActivateWaveMixer;
    SOUND.SetWaveOutputVolume(MAP.WaveEffectsVolume);
    MAP.B662D := 0;
  end;
  MarkerHandle := Marker.Canvas.Handle;
  Handles.Dest := TV.tvimage.Canvas.Handle;
  MAP.B6662 := 0;
  if IsMonitorControlHit(X, Y, 2) and (MAP.B6663 = 1) then
  begin
    Region := 2;
    WinProcs.BitBlt(Handles.Dest, Bounds.Rows[2].AX, Bounds.Rows[2].AY,
      $20, $20, MarkerHandle, $24, 0, $00CC0020);
    TV.tvimage.Refresh;
    SOUND.PlaySoundEffect(8);
  end;
  if IsMonitorControlHit(X, Y, 3) and (MAP.B6663 = 1) then
  begin
    Region := 3;
    WinProcs.BitBlt(Handles.Dest, Bounds.Rows[3].AX, Bounds.Rows[3].AY,
      $20, $20, MarkerHandle, $48, 0, $00CC0020);
    TV.tvimage.Refresh;
    SOUND.PlaySoundEffect(8);
  end;
  if IsMonitorControlHit(X, Y, 1) and (MAP.B6663 = 1) then
  begin
    Region := 1;
    TV.tvimage.Refresh;
    SOUND.PlaySoundEffect(8);
  end;
  if IsMonitorControlHit(X, Y, 4) and (MAP.B6663 = 1) then
  begin
    Region := 4;
    WinProcs.BitBlt(Handles.Dest, Bounds.Rows[4].AX, Bounds.Rows[4].AY,
      $20, $20, MarkerHandle, $6C, 0, $00CC0020);
    TV.tvimage.Refresh;
    SOUND.PlaySoundEffect(8);
  end;
  MAP.B6663 := 0;
end;

{ ADDRESS: MAIN 0x00091794 }
procedure HandleMonitorImageMouseUp(X, Y: Integer);
type
  TQueueEntry9 = packed record Pad: array[0..$113] of Byte; AX, AY, BX, BY: Word; end;
  TQueue9 = array[0..25] of TQueueEntry9;
  PQueue9 = ^TQueue9;
  TWords6670 = packed record Pad: Word; Value: LongInt; end;
  PMain9 = ^TMain9;
  TMain9 = packed record Pad: array[0..$183] of Byte; Image: TControl; end;
var
  Queue: PQueue9 absolute MAP.G663A;
  Words: TWords6670 absolute MAP.Pad6670;
  Region: Byte absolute MAP.Pad664E;
begin
  if IsMonitorControlHit(X, Y, 2) and (MAP.B6663 = 0) and (Region = 2) then
  begin
    if Integer(MAP.W6638) > 0 then
      Dec(MAP.W6638)
    else
      MAP.W6638 := 0;
    Words.Value := 3;
    DrawNewsEntry(MAP.W6638);
    SOUND.PlaySoundEffect($A);
  end;
  if IsMonitorControlHit(X, Y, 3) and (MAP.B6663 = 0) and (Region = 3) then
  begin
    if Integer(MAP.W6638) < Integer(MAP.W6664) then
      Inc(MAP.W6638)
    else
      MAP.W6638 := MAP.W6664;
    Words.Value := 3;
    DrawNewsEntry(MAP.W6638);
    SOUND.PlaySoundEffect($A);
  end;
  if IsMonitorControlHit(X, Y, 1) and (MAP.B6663 = 0) and (Region = 1) then
  begin
    if MAP.B662E = 1 then
    begin
      MAP.B662E := 0;
      SCHIRM.RecenterMainMapViewport(Queue^[MAP.W6638].BX, Queue^[MAP.W6638].BY,
        @SCHIRM.TState4(MAP.MainScreenFormPtr^));
      PMain9(MAP.MainScreenFormPtr)^.Image.Refresh;
      SOUND.PlaySoundEffect($A);
    end
    else
    begin
      MAP.B662E := 1;
      SCHIRM.RecenterMainMapViewport(Queue^[MAP.W6638].AX, Queue^[MAP.W6638].AY,
        @SCHIRM.TState4(MAP.MainScreenFormPtr^));
      PMain9(MAP.MainScreenFormPtr)^.Image.Refresh;
      SOUND.PlaySoundEffect($A);
    end;
  end;
  if IsMonitorControlHit(X, Y, 4) and (MAP.B6663 = 0) and (Region = 4) then
  begin
    MAP.B6662 := 1;
    SOUND.PlaySoundEffect($A);
  end;
  MAP.B6663 := 1;
  if MAP.B6662 = 1 then
    CloseNewsMonitor;
  if MAP.B6662 = 0 then
    DrawNewsEntry(MAP.W6638);
end;

{ ADDRESS: MAIN 0x00091939 }
procedure HandleMonitorTitleMouseDown(X, Y: Integer);
type
  TCanvasHandles9 = packed record
    Source, Dest: Word;
    Spare: Word;
  end;
var
  TV: TFernseher absolute MAP.MonitorFormPtr;
  Pictures: array[0..8] of Graphics.TBitmap absolute MAP.ShutdownObjects;
  Handles: TCanvasHandles9 absolute MAP.Pad665C;
  Region: Byte absolute MAP.Pad664E;
  Cursor: TPoint absolute MAP.P6046;
begin
  if MAP.B662C = 1 then
    StopMonitorVideo;
  if MAP.B662D = 1 then
  begin
    TV.MediaPlayer2.Close;
    SOUND.ActivateWaveMixer;
    SOUND.SetWaveOutputVolume(MAP.WaveEffectsVolume);
    MAP.B662D := 0;
  end;
  if IsMonitorControlHit(X, Y, 5) and (MAP.B6663 = 1) then
  begin
    Region := 5;
    Handles.Source := Pictures[1].Canvas.Handle;
    Handles.Dest := TV.tvleiimage.Canvas.Handle;
    WinProcs.BitBlt(Handles.Dest, 0, 0, $10, $10, Handles.Source, 0, 0, $00CC0020);
    TV.tvleiimage.Refresh;
  end;
  if IsMonitorControlHit(X, Y, 6) and (MAP.B6663 = 1) then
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
procedure HandleMonitorTitleMouseUp(X, Y: Integer);
type
  THandles9 = packed record Source, Dest, Back: Word; end;
  TLabelBounds9 = packed record
    Pad: array[0..$81] of Byte;
    Left, Top, Right, Bottom: Integer;
  end;
  TLabelText9 = string[30];
  PLabelText9 = ^TLabelText9;
var
  TV: TFernseher absolute MAP.MonitorFormPtr;
  Back: Graphics.TBitmap absolute MAP.G6658;
  Handles: THandles9 absolute MAP.Pad665C;
  Bounds: TLabelBounds9 absolute KOMPASS.Data1A00_0000;
  Region: Byte absolute MAP.Pad664E;
begin
  if IsMonitorControlHit(X, Y, 5) and (MAP.B6663 = 0) and (Region = 5) then
    MAP.B6662 := 1;
  if Region = 6 then
    TV.ClientHeight := $14F;
  if MAP.B6662 = 1 then
    CloseNewsMonitor;
  Handles.Source := Back.Canvas.Handle;
  Handles.Dest := TV.tvleiimage.Canvas.Handle;
  WinProcs.BitBlt(Handles.Dest, 0, 0, $160, $10, Handles.Source, 0, 0, $00CC0020);
  GFX.DrawBitmapText(Pointer(TV.tvleiimage), $A, 0, 0, Bounds.Right - Bounds.Left,
    0, 1, PLabelText9(MAP.G6634)^);
  TV.tvleiimage.Refresh;
  if MAP.B6662 = 0 then
    DrawNewsEntry(MAP.W6638);
  MAP.B6663 := 1;
end;

{ ADDRESS: MAIN 0x00091b3e }
procedure UpdateNewsMonitorPlayback;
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
  TV: TFernseher absolute MAP.MonitorFormPtr;
  Queue: PQueue9 absolute MAP.G663A;
  Names: PMediaNames9 absolute MAP.G6630;
  Ticks: LongInt absolute MAP.W6676;
  Handles: THandles9 absolute MAP.Pad665C;
  Words: TWords6670 absolute MAP.Pad6670;
  Sprite: Graphics.TBitmap absolute MAP.G666C;
  Mixer: TFarWords9 absolute MAP.NewsVolume;
begin
  if MAP.B667D = 1 then
  begin
    if (WinProcs.GetTickCount - Ticks >= 3000) and (MAP.Pad667A[0] = 0) then
      if Names^[Queue^[MAP.W6638].Kind].Sound <> 'kein' then
      begin
        if MAP.B662D = 1 then
        begin
          SOUND.DeactivateWaveMixer;
          SOUND.ApplyNewsVolume(Mixer.Selector, Mixer.Offset);
          TV.MediaPlayer2.Play;
        end;
        MAP.Pad667A[0] := 1;
        MAP.Pad667A[1] := 0;
      end;
    Handles.Back := TV.tvimage.Canvas.Handle;
    Words.Handle := Sprite.Canvas.Handle;
    if MAP.B662D = 1 then
      if MAP.Pad667A[0] <> 0 then
        if TV.MediaPlayer2.Length <> TV.MediaPlayer2.Position then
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
      if TV.MediaPlayer2.Length = TV.MediaPlayer2.Position then
      begin
        if Names^[Queue^[MAP.W6638].Kind].Video <> 'kein' then
        begin
          if Words.Value = 0 then
            PlayMonitorVideo(Names^[Queue^[MAP.W6638].Kind].Video);
          if (Words.Value <> 2) and (Words.Value <> 3) and (MAP.B662C = 1) then
            if (TV.MediaPlayer1.Length = TV.MediaPlayer1.Position) and (MAP.B662C = 1) then
            begin
              StopMonitorVideo;
              CloseNewsMonitor;
            end;
        end
        else
          CloseNewsMonitor;
      end;
    end
    else if WinProcs.GetTickCount - Ticks >= 6000 then
    begin
      if Names^[Queue^[MAP.W6638].Kind].Video <> 'kein' then
      begin
        if Words.Value = 0 then
          PlayMonitorVideo(Names^[Queue^[MAP.W6638].Kind].Video);
        if (Words.Value <> 2) and (Words.Value <> 3) and (MAP.B662C = 1) then
          if (TV.MediaPlayer1.Length = TV.MediaPlayer1.Position) and (MAP.B662C = 1) then
          begin
            StopMonitorVideo;
            CloseNewsMonitor;
          end;
      end
      else
        CloseNewsMonitor;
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
procedure LoadNewsMonitorResources;
{$I-}
type
  PString9 = ^string;
  PLong9 = ^LongInt;
  THeader9 = string[30];
  PHeader9 = ^THeader9;
  TPlane9 = array[0..89] of string;
  PPlane9 = ^TPlane9;
  TNameRow9 = packed record
    FileName, FilmName, SoundName: string[12];
  end;
  TNameRows9 = array[0..89] of TNameRow9;
  PNameRows9 = ^TNameRows9;
var
  Unused128: array[0..127] of Byte;
  I, J: Word;
  Line: string;
  F: Text;
  FEv: Integer absolute MAP.W54FE;
  FCv: Integer absolute MAP.W54FC;
  PT: array[0..2] of PPlane9 absolute MAP.G663E;
  O6650: Graphics.TBitmap absolute MAP.G6650;
  O666C: Graphics.TBitmap absolute MAP.G666C;
  O6666: Graphics.TBitmap absolute MAP.G6666;
  O6658: Graphics.TBitmap absolute MAP.G6658;
begin
  for I := 0 to 2 do GetMem(PT[I], $5A00);
  GetMem(MAP.G6634, $1F);
  Assign(F, PString9(@MAP.AuktionTxt)^ + 'nachrich.txt');
  Reset(F);
  ReadLn(F, Line);
  PHeader9(MAP.G6634)^ := Line;
  for I := 0 to 89 do
    for J := 0 to 2 do
    begin
      ReadLn(F, Line);
      PT[J]^[I] := Line;
    end;
  Close(F);
  GetMem(MAP.G6630, $DB6);
  GetMem(MAP.G663A, $1CD8);
  Assign(F, PString9(@MAP.G4DE2)^ + 'filename.dat');
  Reset(F);
  for I := 0 to 89 do
  begin
    ReadLn(F, Line);
    PNameRows9(MAP.G6630)^[I].FileName := Line;
  end;
  Close(F);
  Assign(F, PString9(@MAP.G4DE2)^ + 'filmname.dat');
  Reset(F);
  for I := 0 to 89 do
  begin
    ReadLn(F, Line);
    PNameRows9(MAP.G6630)^[I].FilmName := Line;
  end;
  Close(F);
  Assign(F, PString9(@MAP.G4DE2)^ + 'sounname.dat');
  Reset(F);
  for I := 0 to 89 do
  begin
    ReadLn(F, Line);
    PNameRows9(MAP.G6630)^[I].SoundName := Line;
  end;
  Close(F);
  for I := 0 to 25 do
  begin
    PLong9(@PRecArr9(MAP.G663A)^[I].H00)^ := -1;
    PRecArr9(MAP.G663A)^[I].F04 := 0;
    PRecArr9(MAP.G663A)^[I].F06 := 0;
    PRecArr9(MAP.G663A)^[I].P08 := nil;
    PRecArr9(MAP.G663A)^[I].P0C := nil;
    PRecArr9(MAP.G663A)^[I].F10 := 0;
    PRecArr9(MAP.G663A)^[I].F12 := 0;
    PString9(@PRecArr9(MAP.G663A)^[I].Buf)^ := 'kein Datum';
  end;
  MAP.W664C := (FEv - $14E) div 2;
  MAP.W664A := (FCv - $160) div 2;
  MAP.B667C := 1;
  MAP.B6663 := 1;
  MAP.B6662 := 0;
  MAP.W6664 := 0;
  MAP.W6638 := 0;
  O6650 := Graphics.TBitmap.Create;
  O6650.LoadFromFile(PString9(@MAP.G4F98)^ + 'tvbild.BMP');
  O666C := Graphics.TBitmap.Create;
  O666C.LoadFromFile(PString9(@MAP.G4F98)^ + 'tvanim.BMP');
  O6666 := Graphics.TBitmap.Create;
  O6666.LoadFromFile(PString9(@MAP.G4F98)^ + 'tvknopf.BMP');
  O6658 := Graphics.TBitmap.Create;
  O6658.LoadFromFile(PString9(@MAP.G4F98)^ + 'tvleis.BMP');
end;
{$I+}

{ ADDRESS: MAIN 0x0009249d }
procedure FreeNewsMonitorResources;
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
procedure WriteNewsMonitorState(var F: file);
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
procedure ReadNewsMonitorState(var F: file);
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
  PMainKey9 = ^TMainKey9;
  TMainKey9 = packed record Pad: array[0..$183] of Byte; Image: TControl; end;
var
  Queue: PQueue9 absolute MAP.G663A;
  Words: TWords6670 absolute MAP.Pad6670;
{$F-}
{ ADDRESS: MAIN 0x000926b7 }
procedure StopTV;
var
  TV: TFernseher absolute MAP.MonitorFormPtr;
begin
  if MAP.B662C = 1 then
  begin
    StopMonitorVideo;
    if MAP.B662D = 1 then
    begin
      TV.MediaPlayer2.Close;
      ActivateWaveMixer;
      SetWaveOutputVolume(MAP.WaveEffectsVolume);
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
          CloseNewsMonitor;
        end;
      $25:
        begin
          StopTV;
          if Integer(MAP.W6638) > 0 then
            Dec(MAP.W6638)
          else
            MAP.W6638 := 0;
          Words.Value := 3;
          DrawNewsEntry(MAP.W6638);
          SOUND.PlaySoundEffect(9);
        end;
      $27:
        begin
          StopTV;
          if Integer(MAP.W6638) < Integer(MAP.W6664) then
            Inc(MAP.W6638)
          else
            MAP.W6638 := MAP.W6664;
          Words.Value := 3;
          DrawNewsEntry(MAP.W6638);
          SOUND.PlaySoundEffect(9);
        end;
      $D:
        begin
          StopTV;
          if MAP.B662E = 1 then
          begin
            MAP.B662E := 0;
            DrawNewsEntry(MAP.W6638);
            SCHIRM.RecenterMainMapViewport(Queue^[MAP.W6638].BX, Queue^[MAP.W6638].BY,
              @SCHIRM.TState4(MAP.MainScreenFormPtr^));
            PMainKey9(MAP.MainScreenFormPtr)^.Image.Refresh;
            SOUND.PlaySoundEffect(9);
          end
          else
          begin
            MAP.B662E := 1;
            DrawNewsEntry(MAP.W6638);
            SCHIRM.RecenterMainMapViewport(Queue^[MAP.W6638].AX, Queue^[MAP.W6638].AY,
              @SCHIRM.TState4(MAP.MainScreenFormPtr^));
            PMainKey9(MAP.MainScreenFormPtr)^.Image.Refresh;
            SOUND.PlaySoundEffect(9);
          end;
        end;
    end;
  end
  else if Shift = [ssAlt] then
    if Key = $73 then
    begin
      Key := $FF;
      CloseNewsMonitor;
    end;
end;

{ ADDRESS: MAIN 0x0009286b }
procedure TFernseher.tvimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  HandleMonitorImageMouseDown(X, Y);
end;

{ ADDRESS: MAIN 0x0009287d }
procedure TFernseher.tvimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  HandleMonitorImageMouseUp(X, Y);
end;

{ ADDRESS: MAIN 0x0009288f }
procedure TFernseher.tvleiimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  PTVDragStateView(Self)^.Dragging := 0;
  if (X >= $10) and (X <= PTVDragStateView(Self)^.WindowWidth) and (Y >= 0) and (Y < $10) then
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
    HandleMonitorTitleMouseDown(X, Y);
end;

{ ADDRESS: MAIN 0x00092922 }
procedure TFernseher.tvleiimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if PTVDragStateView(Self)^.Dragging <> 0 then
  begin
    if PTVDragStateView(Self)^.Collapsed = 0 then
      Height := PTVDragStateView(Self)^.ExpandedHeight;
  end
  else
    HandleMonitorTitleMouseUp(X, Y);
end;

{ ADDRESS: MAIN 0x00092955 }
procedure TFernseher.tvleiimageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if PTVDragStateView(Self)^.Dragging <> 0 then
    if ssLeft in Shift then
    begin
      WinProcs.GetCursorPos(PTVDragStateView(Self)^.Cursor);
      Left := Integer(MinInt32(LongInt(Integer(MAP.W54FC) - Width),
        MaxInt32(0, LongInt(PTVDragStateView(Self)^.Cursor.X - PTVDragStateView(Self)^.Anchor.X))));
      Top := Integer(MinInt32(LongInt(Integer(MAP.W54FE) - Height),
        MaxInt32(0, LongInt(PTVDragStateView(Self)^.Cursor.Y - PTVDragStateView(Self)^.Anchor.Y))));
    end;
end;

{ ADDRESS: MAIN 0x000929e2 }
procedure TFernseher.FormHide;
begin
  if MAP.B662C <> 0 then StopMonitorVideo;
  ActivateWaveMixer;
  SetWaveOutputVolume(MAP.WaveEffectsVolume);
end;

{ ADDRESS: MAIN 0x00092a05 }
procedure InitializeSessionOptions;
begin
  STATEIO.InitializeGameOptions;
  DATEN.ResetSessionFlags;
  ANIM.ClearAnimationControlFlag;
end;

{ ADDRESS: MAIN 0x00092a19 }
procedure LoadSavedGame(FileName: string);
{$I-}
type
  PStateFile9 = ^TState4;
var
  F: file;
  Header: array[0..255] of Byte;
begin
  Assign(F, FileName);
  Reset(F, 1);
  BlockRead(F, Header, 6);
  STATEIO.ReadCoreGameState(F);
  SCHLUSS.ReadRegionState(F);
  DATEN.ReadEconomyAndWindowStates(F);
  ABRECHNE.ReadAccountingStateFromFile(F);
  ANIM.ReadAnimationState(F);
  AUKTION.ReadAuctionState(F);
  BAUMENU.ReadBuildMenuState(F, BAUMENU.TBuildHit3(MAP.BuildMenuFormPtr^));
  SABOTAGE.ReadStateHook(F);
  DATEN.ReadModeButtonStates(F);
  BAUEN.ReadBuildState(F);
  DARSTELL.ReadRenderState(F);
  DATMENU.ReadStateHook(F);
  DATEN.ReadTimedEventsState(F);
  GELDMENU.ReadFinanceWindowState(F, GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
  GFX.ReadGameCalendar(F);
  BAUMENU.ReadCursorState(F);

{$IFDEF ENGLISH}
MIDIPLAY.ReadStateHook
{$ELSE}
BAUMENU.ReadStateHook
{$ENDIF}
(F);
  MONITOR.ReadNewsMonitorState(F);
  BACKGROU.ReadStateHook(F);
  SCHIRM.ReadMainWindowState(F, PStateFile9(MAP.MainScreenFormPtr)^);
  SOUND.ReadStateHook(F);
  SEG15.ReadFinanceAndStatisticsState(@F);
  UBERMENU.ReadConstructionDragState(F);
  ENDE.ReadStateHook(F);
  UEMAP2.ReadOverviewWindowState(F, UEMAP2.TOver23(MAP.OverviewMapFormPtr^));
  SOUND.ReadSoundEventState(F);
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x00092bae }
procedure SaveGameToFile(FileName: string);
{$I-}
type
  PStateFile9 = ^TState4;
var
  F: file;
begin
  Assign(F, FileName);
  Rewrite(F, 1);
  BlockWrite(F, DATEN.Data0000_004E[0], 6);
  STATEIO.WriteCoreGameState(F);
  SCHLUSS.WriteRegionState(F);
  DATEN.WriteEconomyAndWindowStates(F);
  ABRECHNE.WriteAccountingStateToFile(F);
  ANIM.WriteAnimationState(F);
  AUKTION.WriteAuctionState(F);
  BAUMENU.WriteBuildMenuState(F, BAUMENU.TBuildHit3(MAP.BuildMenuFormPtr^));
  SABOTAGE.WriteStateHook(F);
  DATEN.WriteModeButtonStates(F);
  BAUEN.WriteBuildState(F);
  DARSTELL.WriteRenderState(F);
  DATMENU.WriteStateHook(F);
  Close(F);
  Reset(F, 1);
  Seek(F, FileSize(F));
  DATEN.WriteTimedEventsState(F);
  GELDMENU.WriteFinanceWindowState(F, GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
  GFX.WriteGameCalendar(F);
  BAUMENU.WriteCursorState(F);

{$IFDEF ENGLISH}
MIDIPLAY.WriteStateHook
{$ELSE}
BAUMENU.WriteStateHook
{$ENDIF}
(F);
  MONITOR.WriteNewsMonitorState(F);
  BACKGROU.WriteStateHook(F);
  SCHIRM.WriteMainWindowState(F, PStateFile9(MAP.MainScreenFormPtr)^);
  SOUND.WriteStateHook(F);
  SEG15.WriteFinanceAndStatisticsState(@F);
  UBERMENU.WriteConstructionDragState(F);
  ENDE.WriteStateHook(F);
  UEMAP2.WriteOverviewWindowState(F, POver23(MAP.OverviewMapFormPtr)^);
  SOUND.WriteSoundEventState(F);
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x00092d72 }
procedure SaveTerrainMapToFile(FileName: string);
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
  Headers: TMapHeaders9 absolute SCHLUSS.Data2E00;
begin
  Assign(F, FileName);
  Rewrite(F, 1);
  BlockWrite(F, Headers.BeforeMap, SizeOf(TMapHeader9));
  STATEIO.WriteTerrainSnapshot(F);
  BlockWrite(F, Headers.AfterMap, SizeOf(TMapHeader9));
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x00092dff }
procedure LoadBuildingPositions;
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
procedure LoadBuildingNumbers;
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
procedure LoadGroupPositions;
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
procedure LoadGroundNumbers;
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
procedure LoadGraphicPositions;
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
procedure LoadRoadPositions;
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
procedure LoadRiverPositions;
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
procedure LoadBuildingPrices;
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
procedure LoadBuildingData;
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
procedure LoadBuildingNames;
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
  First: PLines9 absolute MAP.BuildingShortNamesPtr;
  Second: PLines9 absolute MAP.BuildingLongNamesPtr;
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
      First^[I] := S;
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
      Second^[I] := S;
      Inc(I);
    end;
  until Done;
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x000936b2 }
procedure LoadBuildingCategoryNames;
{$I-}
type
  PString9 = ^string;
  TLines9 = array[0..7] of string;
  PLines9 = ^TLines9;
var
  I: Integer;
  F: Text;
  S: string;
  Lines: PLines9 absolute MAP.BuildingCategoryNamesPtr;
begin
  Assign(F, PString9(@MAP.AuktionTxt)^ + 'Auswahl.txt');
  Reset(F);
  ReadLn(F, S);
  for I := 0 to 7 do
  begin
    ReadLn(F, S);
    Lines^[I] := S;
  end;
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x0009375e }
procedure LoadSabotageText;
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
  PString9(Slots.First)^ := S;
  ReadLn(F, S);
  ReadLn(F, S);
  PString9(Slots.Second)^ := S;
  ReadLn(F, S);
  ReadLn(F, S);
  PString9(Slots.Third)^ := S;
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x0009387c }
procedure LoadErrorMessages;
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
      Lines^[I] := S;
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
{ Synthetic CallersInit9 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  native startup is HOLIDAY.DPR module guard/CreateForm/Run.
  Dummy nil arguments must never run. }
end.
