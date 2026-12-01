unit OPTION;
{ Reconstructed scaffold, holiday.exe code segment 12 (13272 bytes).
  This is form unit for TOptionenform; the original kept its forms inside the segment's own  unit
  (docs/tree.md).
  Evidence: form TOptionenform, 1 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

uses MPlayer, ExtCtrls, Graphics, Controls, Forms, Classes, DATEN;

type
  TOptionsSoundEffectsEnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsNewsAudioEnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsNewsCategory0EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsNewsCategory1EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsNewsCategory2EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsNewsCategory3EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsAutoFinanceDisplayToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsAuctionStartPromptToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsContextHintsEnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsAnimationsEnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsDifficultyLinkedToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsOwnershipOverlayToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsDamageOverlayToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsNoOverlayToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsMusicEnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsTrack1EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsTrack2EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsTrack3EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsTrack4EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsTrack5EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsTrack6EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsTrack7EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsTrack1SelectionToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsTrack2SelectionToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsTrack3SelectionToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsTrack4SelectionToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsTrack5SelectionToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsTrack6SelectionToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsTrack7SelectionToggle = object(DATEN.TToggleCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsMidiVolumeSlider = object(DATEN.TSliderCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsWaveVolumeSlider = object(DATEN.TSliderCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsAlternateWaveVolumeSlider = object(DATEN.TSliderCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsGameSpeedSlider = object(DATEN.TSliderCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsCloseButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsDoneButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsScoresButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TOptionsCreditsButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  TThing = packed record
    Pad: array[0..0] of Byte;
  end;
  PThing = ^TThing;
  TItem = packed record
    B: Byte;
  end;
  { View for the existing control-call sites. Recovered constructors install
    the native near VMT pointer at +9. This declaration supplies partial call
    signatures; its local stubs are not native providers. }
  TDispatch = object
    F0, F1, F2, F3, F4, F5, F6, F7, F8: Byte;
    procedure Slot1; virtual;
    procedure Slot2(O: Pointer); virtual;
    { Slot2 and Slot3 arities amended with the lead's nod, 2026-11-01:
      11:0x02cf carries 26 slot2 sites and 21 slot4 sites at the identical
      4-push shape, one Pointer argument read in the two-word memory form
      plus the receiver, and 26 slot3 sites at 6 pushes, two Pointers plus
      the receiver. The Word, Word, Pointer reading does not compile: no
      word-typed lvalue exists at +0x17e while +0x17c is the Pointer field
      that slot4 pushes, the same impossibility that forced the Pointer
      reading on 1C1B. The landed eight touch slots 1, 4, 6, 7 only, so
      they are unaffected; slot1 stays no-argument per 2C72 and slot5
      stays evidence-open. }
    procedure Slot3(O1, O2: Pointer); virtual;
    procedure Slot4(O: Pointer); virtual;
    procedure Slot5; virtual;
    function Slot6(X, Y: Word; O: Pointer): Boolean; virtual;
    function Slot7(X, Y: Word; O: Pointer): Boolean; virtual;
  end;
  PDispatch = ^TDispatch;

  TThing23 = class(TObject)
    procedure Slot0; virtual;
    procedure Slot1; virtual;
    procedure Slot2; virtual;
    procedure Slot3; virtual;
    procedure Slot4; virtual;
    procedure Slot5; virtual;
    procedure Slot6; virtual;
    procedure Slot7; virtual;
    procedure Slot8; virtual;
    procedure Slot9; virtual;
    procedure Slot10; virtual;
    procedure Slot11; virtual;
    procedure Slot12; virtual;
  end;
  TRecP = packed record
    P0: array[0..33] of Byte;
    F22: Word;
    P24: array[0..7] of Byte;
    L2C: LongInt;
    P30: array[0..222] of Byte;
    B10F: Byte;
    P112: array[0..107] of Byte;
    F17C: Pointer;
    P180: array[0..11] of Byte;
    F18C: TBitmap;
    F190: TBitmap;
    F194: TBitmap;
    F198: TBitmap;
    F19C: TBitmap;
    F1A0: TBitmap;
    F1A4: TBitmap;
    F1A8: TBitmap;
    F1AC: TBitmap;
    F1B0: TBitmap;
    F1B4: TBitmap;
    F1B8: TBitmap;
    F1BC: TBitmap;
    F1C0: TBitmap;
    F1C4: TBitmap;
    F1C8: Pointer;
    P1CC: array[0..273] of Byte;
    F2DE: Pointer;
    P2E2: array[0..273] of Byte;
    F3F4: Pointer;
    P3F8: array[0..273] of Byte;
    F50A: Pointer;
    P50E: array[0..273] of Byte;
    F620: Pointer;
    P624: array[0..275] of Byte;
    F738: Pointer;
    P73C: array[0..275] of Byte;
    F850: Pointer;
    P854: array[0..275] of Byte;
    F968: Pointer;
    P96C: array[0..275] of Byte;
    FA80: Pointer;
    PA84: array[0..275] of Byte;
    FB98: Pointer;
    PB9C: array[0..275] of Byte;
    FCB0: Pointer;
    PCB4: array[0..275] of Byte;
    FDC8: Pointer;
    PDCC: array[0..275] of Byte;
    FEE0: Pointer;
    PEE4: array[0..275] of Byte;
    FFF8: Pointer;
    PFFC: array[0..275] of Byte;
    F1110: Pointer;
    P1114: array[0..275] of Byte;
    F1228: Pointer;
    P122C: array[0..275] of Byte;
    F1340: Pointer;
    P1344: array[0..275] of Byte;
    F1458: Pointer;
    P145C: array[0..275] of Byte;
    F1570: Pointer;
    P1574: array[0..275] of Byte;
    F1688: Pointer;
    P168C: array[0..57] of Byte;
    F16C6: Pointer;
    P16CA: array[0..275] of Byte;
    F17DE: Pointer;
    P17E2: array[0..57] of Byte;
    F181C: Pointer;
    P1820: array[0..275] of Byte;
    F1934: Pointer;
    P1938: array[0..57] of Byte;
    F1972: Pointer;
    P1976: array[0..275] of Byte;
    F1A8A: Pointer;
    P1A8E: array[0..275] of Byte;
    F1BA2: Pointer;
    P1BA6: array[0..275] of Byte;
    F1CBA: Pointer;
    P1CBE: array[0..275] of Byte;
    F1DD2: Pointer;
    P1DD6: array[0..275] of Byte;
    F1EEA: Pointer;
    P1EEE: array[0..275] of Byte;
    F2002: Pointer;
    P2006: array[0..275] of Byte;
    F211A: Pointer;
    P211E: array[0..275] of Byte;
    F2232: Pointer;
    P2236: array[0..57] of Byte;
    F2270: Pointer;
    P2274: array[0..275] of Byte;
    F2388: Pointer;
    P238C: array[0..266] of Byte;
    F2497: Pointer;
    P249B: array[0..266] of Byte;
    F25A6: Pointer;
    P25AA: array[0..266] of Byte;
    F26B5: Pointer;
    P26B9: array[0..266] of Byte;
    F27C4: Pointer;
    P27C8: array[0..266] of Byte;
    F28D3: Pointer;
    P28D7: array[0..266] of Byte;
    F29E2: Pointer;
    P29E6: array[0..266] of Byte;
    F2AF1: Pointer;
    P2AF5: array[0..266] of Byte;
    F2C00: Pointer;
    P2C04: array[0..275] of Byte;
    F2D18: Pointer;
    P2D1C: array[0..275] of Byte;
    F2E30: Pointer;
  end;
function Far15F7(A0, A1: Word; A2: Pointer; var A3): Boolean;
function Far797(A0, A1: Word; A2: Pointer; var A3): Boolean;
function Far666(A0, A1: Word; A2: Pointer; var A3): Boolean;
function FarFE3(A0, A1: Word; A2: Pointer; var A3): Boolean;
procedure Far7FA(A0: Pointer; var A1);
procedure Far17E1(A0: Word; var A1);
procedure Far2AA5(var X);
procedure Far185(var X);
function Far13B0(A0, A1: Word; A2: Pointer; var A3): Boolean;
function FarF19(A0, A1, A2: LongInt): LongInt;
function FarF53(A0: LongInt): Word;
function FarF19B(A0, A1: LongInt): LongInt;
function FarF53B(A0, A1: LongInt): LongInt;
procedure Far22C6(var X: TThing);
procedure Proc12_0782(A0, A1, A2, A3: Word);
procedure Proc12_0789(var A0: TRecP);
procedure Proc12_0E79(A0, A1, A2, A3: Word);
procedure Proc12_0E80(var A0: TRecP);
procedure Proc12_0ED0(var A0: TRecP);
procedure InitializeOptionsWindow(var A0: TRecP);
procedure Proc12_231C(var A0: TRecP);
procedure Proc12_2404(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc12_29F0(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc12_2B17(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc12_2C72(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc12_33CB(A0, A1, A2, A3, A4, A5: Word);
function Far535A(A0: Byte; A1: Pointer): TThing23;
procedure Far15CD(A0, A1: Pointer);
procedure Far177B(A0: Word; A1: Pointer);
procedure Far179D(A0: Word; A1: Pointer);
procedure Far17BF(A0: Word; A1: Pointer);


type
  TOptionenform = class(TForm)
  published
    bild: TImage;
  private
    { Observed private fields; original field names are unresolved. }
    Flag180: Byte;
    Field181: Integer;
    Field183: Integer;
    Field185: Integer;
    Field187: Integer;
    Field189: Integer;
    Flag18B: Byte;
    Pad18C: array[0..59] of Byte;
    Host1C8: TDispatch;
    Pad1D3: array[0..266] of Byte;
    Host2DE: TDispatch;
    Pad2E9: array[0..266] of Byte;
    Host3F4: TDispatch;
    Pad3FF: array[0..266] of Byte;
    Host50A: TDispatch;
    Pad515: array[0..266] of Byte;
    Item620: TItem;
    Pad621: array[0..278] of Byte;
    Item738: TItem;
    Pad739: array[0..278] of Byte;
    Item850: TItem;
    Pad851: array[0..278] of Byte;
    Item968: TItem;
    Pad969: array[0..278] of Byte;
    ItemA80: TItem;
    PadA81: array[0..278] of Byte;
    ItemB98: TItem;
    PadB99: array[0..278] of Byte;
    ItemCB0: TItem;
    PadCB1: array[0..278] of Byte;
    ItemDC8: TItem;
    PadDC9: array[0..278] of Byte;
    ItemEE0: TItem;
    PadEE1: array[0..278] of Byte;
    ItemFF8: TItem;
    PadFF9: array[0..278] of Byte;
    Item1110: TItem;
    Pad1111: array[0..278] of Byte;
    Item1228: TItem;
    Pad1229: array[0..278] of Byte;
    Item1340: TItem;
    Pad1341: array[0..278] of Byte;
    Item1458: TItem;
    Pad1459: array[0..278] of Byte;
    Item1570: TItem;
    Pad1571: array[0..278] of Byte;
    Host1688: TDispatch;
    Pad1693: array[0..24] of Byte;
    L16AC: LongInt;
    L16B0: LongInt;
    L16B4: LongInt;
    Pad16B8: array[0..13] of Byte;
    Item16C6: TItem;
    Pad16C7: array[0..278] of Byte;
    Host17DE: TDispatch;
    Pad17E9: array[0..24] of Byte;
    L1802: LongInt;
    L1806: LongInt;
    L180A: LongInt;
    Pad180E: array[0..13] of Byte;
    Item181C: TItem;
    Pad181D: array[0..278] of Byte;
    Host1934: TDispatch;
    Pad193F: array[0..24] of Byte;
    L1958: LongInt;
    L195C: LongInt;
    L1960: LongInt;
    Pad1964: array[0..13] of Byte;
    Item1972: TItem;
    Pad1973: array[0..278] of Byte;
    Item1A8A: TItem;
    Pad1A8B: array[0..278] of Byte;
    Item1BA2: TItem;
    Pad1BA3: array[0..278] of Byte;
    Item1CBA: TItem;
    Pad1CBB: array[0..278] of Byte;
    Item1DD2: TItem;
    Pad1DD3: array[0..278] of Byte;
    Item1EEA: TItem;
    Pad1EEB: array[0..278] of Byte;
    Item2002: TItem;
    Pad2003: array[0..278] of Byte;
    Item211A: TItem;
    Pad211B: array[0..278] of Byte;
    Host2232: TDispatch;
    Pad223D: array[0..24] of Byte;
    L2256: LongInt;
    L225A: LongInt;
    L225E: LongInt;
    Pad2262: array[0..13] of Byte;
    Item2270: TItem;
    Pad2271: array[0..2446] of Byte;
    Item2C00: TItem;
    Pad2C01: array[0..278] of Byte;
    Item2D18: TItem;
    Pad2D19: array[0..278] of Byte;
    Item2E30: TItem;
    procedure M17E1(A0: Word);
    procedure M177B(A0: Word);
    procedure M179D(A0: Word);
  published
  private
    { shortcut: opaque private storage; name fields as accesses are recovered. }
    UnrecoveredState: array[0..278] of Byte;
  published
    procedure FormShow(Sender: TObject);
    procedure FormHide(Sender: TObject);
    procedure bildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure bildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure bildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  end;

implementation

uses BAUFEN, DATWIN, GFX, HIGHSCOR, ANIM, SOUND, SEG24, DataVal, MAP;

function Far15F7(A0, A1: Word; A2: Pointer; var A3): Boolean;
begin
  Far15F7 := False;
end;

function Far797(A0, A1: Word; A2: Pointer; var A3): Boolean;
begin
  Far797 := False;
end;

function Far666(A0, A1: Word; A2: Pointer; var A3): Boolean;
begin
  Far666 := False;
end;

function FarFE3(A0, A1: Word; A2: Pointer; var A3): Boolean;
begin
  FarFE3 := False;
end;

procedure Far7FA(A0: Pointer; var A1);
begin
end;

procedure Far17E1(A0: Word; var A1);
begin
end;

procedure Far2AA5(var X);
begin
end;

procedure Far185(var X);
begin
end;

function Far13B0(A0, A1: Word; A2: Pointer; var A3): Boolean;
begin
  Far13B0 := False;
end;

function FarF19(A0, A1, A2: LongInt): LongInt;
begin
  FarF19 := 0;
end;

function FarF53(A0: LongInt): Word;
begin
  FarF53 := 0;
end;

function FarF19B(A0, A1: LongInt): LongInt;
begin
  FarF19B := 0;
end;

function FarF53B(A0, A1: LongInt): LongInt;
begin
  FarF53B := 0;
end;

procedure Far22C6(var X: TThing);
begin
end;

procedure TDispatch.Slot1;
begin
end;

procedure TDispatch.Slot2;
begin
end;

procedure TDispatch.Slot3;
begin
end;

procedure TDispatch.Slot5;
begin
end;

procedure TDispatch.Slot4(O: Pointer);
begin
end;

function TDispatch.Slot6(X, Y: Word; O: Pointer): Boolean;
begin
  Slot6 := False;
end;

function TDispatch.Slot7(X, Y: Word; O: Pointer): Boolean;
begin
  Slot7 := False;
end;

{ ADDRESS: MAIN 0x000c0151 }
procedure TOptionsCloseButton.Activate;
type
  POptions12 = ^TRecP;
  TOptionsCell12 = packed record
    Pad: array[0..7] of Byte;
    Value: POptions12;
  end;
var
  Options: TOptionsCell12 absolute MAP.Pad6ED4;
begin
  Proc12_0E80(Options.Value^);
end;

{ ADDRESS: MAIN 0x000c0163 }
procedure TOptionsDoneButton.Activate;
type
  POptions12 = ^TRecP;
  TOptionsCell12 = packed record
    Pad: array[0..7] of Byte;
    Value: POptions12;
  end;
var
  Options: TOptionsCell12 absolute MAP.Pad6ED4;
begin
  Proc12_0E80(Options.Value^);
end;

{ ADDRESS: MAIN 0x000c0175 }
procedure TOptionsScoresButton.Activate;
type
  TOptionsControl12 = packed record
    Pad: array[0..7] of Byte;
    Root: TControl;
  end;
var
  SourceControl: TControl absolute MAP.G6EE0;
  Options: TOptionsControl12 absolute MAP.Pad6ED4;
begin
  Proc8_2579(HIGHSCOR.PBlk8(MAP.G6EE0)^);
  PChar(SourceControl)[$C8C] := #1;
  SourceControl.Enabled := True;
  Options.Root.Enabled := False;
end;

{ ADDRESS: MAIN 0x000c01ab }
procedure TOptionsCreditsButton.Activate;
var
  Credits: array[0..17] of TCreditform absolute MAP.G71F2;
begin
  Credits[16] := TCreditform.Create(Application);
  GFX.ShowCredits(Byte(MAP.G71F2[16]^));
end;

{ ADDRESS: MAIN 0x000c01dc }
procedure TOptionsMusicEnabledToggle.Activate;
begin
  if Selected <> 0 then
    StartMusicPlayback
  else
    StopMusicPlayback;
end;

{$F-}
{ ADDRESS: MAIN 0x000c01fa }
procedure UpdateMusicTrackEnabled(N: Word; var Flag: Byte);
type
  TTrackFlags12 = packed record
    Pad: array[0..7] of Byte;
    Enabled: array[0..6] of Byte;
    Gap: Byte;
    Selected: Word;
  end;
var
  Tracks: TTrackFlags12 absolute MAP.Pad1751;
begin
  if N - 1 = Tracks.Selected then
    Flag := 1
  else
    Tracks.Enabled[N - 1] := Flag;
end;
{$F+}

{ ADDRESS: MAIN 0x000c0224 }
procedure TOptionsTrack1EnabledToggle.Activate;
begin
  UpdateMusicTrackEnabled(1, Selected);
end;

{ ADDRESS: MAIN 0x000c0239 }
procedure TOptionsTrack2EnabledToggle.Activate;
begin
  UpdateMusicTrackEnabled(2, Selected);
end;

{ ADDRESS: MAIN 0x000c024e }
procedure TOptionsTrack3EnabledToggle.Activate;
begin
  UpdateMusicTrackEnabled(3, Selected);
end;

{ ADDRESS: MAIN 0x000c0263 }
procedure TOptionsTrack4EnabledToggle.Activate;
begin
  UpdateMusicTrackEnabled(4, Selected);
end;

{ ADDRESS: MAIN 0x000c0278 }
procedure TOptionsTrack5EnabledToggle.Activate;
begin
  UpdateMusicTrackEnabled(5, Selected);
end;

{ ADDRESS: MAIN 0x000c028d }
procedure TOptionsTrack6EnabledToggle.Activate;
begin
  UpdateMusicTrackEnabled(6, Selected);
end;

{ ADDRESS: MAIN 0x000c02a2 }
procedure TOptionsTrack7EnabledToggle.Activate;
begin
  UpdateMusicTrackEnabled(7, Selected);
end;

{$F-}
{ ADDRESS: MAIN 0x000c02b7 }
procedure SelectMusicTrack(N: Word; var Flag: Byte);
type
  TTrackFlags12 = packed record
    Pad: array[0..7] of Byte;
    Enabled: array[0..6] of Byte;
    Gap: Byte;
    Selected: Word;
  end;
  POptions12 = ^TOptions12;
  TOptions12 = packed record
    Pad0: array[0..$17B] of Byte;
    Canvas: LongInt;
    Pad180: array[0..$D5F] of Byte;
    Radios: array[0..6] of packed array[0..$117] of Byte;
  end;
  TOptionsCell12 = packed record Pad: array[0..7] of Byte; Value: POptions12; end;
  PMusic12 = ^TMusic12;
  TMusic12 = packed record Pad: array[0..$187] of Byte; Player: TMediaPlayer; end;
  TTrackName12 = string[12];
  TTrackNames12 = array[0..6] of TTrackName12;
  TTrackData12 = packed record Pad3000: array[0..$1D5] of Byte; Names: TTrackNames12; end;
  TMusicPath12 = string[144];
  PMusicPath12 = ^TMusicPath12;
var
  Tracks: TTrackFlags12 absolute MAP.Pad1751;
  Options: TOptionsCell12 absolute MAP.Pad6ED4;
  Music: PMusic12 absolute MAP.P6456;
  { Logical $31d6..$3231 is seven 13-byte rows in adjacent DATAVAL chunks. }
  TrackData: TTrackData12 absolute DataVal.Data3000;
begin
  if Tracks.Enabled[N - 1] <> 0 then
  begin
    with Options.Value^ do
    begin
      if N <> 1 then SEG24.PBitmapToggle(@Radios[0])^.ClearSelection(Pointer(Canvas));
      if N <> 2 then SEG24.PBitmapToggle(@Radios[1])^.ClearSelection(Pointer(Canvas));
      if N <> 3 then SEG24.PBitmapToggle(@Radios[2])^.ClearSelection(Pointer(Canvas));
      if N <> 4 then SEG24.PBitmapToggle(@Radios[3])^.ClearSelection(Pointer(Canvas));
      if N <> 5 then SEG24.PBitmapToggle(@Radios[4])^.ClearSelection(Pointer(Canvas));
      if N <> 6 then SEG24.PBitmapToggle(@Radios[5])^.ClearSelection(Pointer(Canvas));
      if N <> 7 then SEG24.PBitmapToggle(@Radios[6])^.ClearSelection(Pointer(Canvas));
    end;
    if DataVal.Pair005A[1] <> 0 then
    begin
      Music^.Player.Stop;
      Music^.Player.Eject;
      Music^.Player.Close;
    end;
    Tracks.Selected := N - 1;
    Music^.Player.FileName := PMusicPath12(@MAP.Pad4E8C[$7A])^ + TrackData.Names[N - 1];
    if DataVal.Pair005A[1] <> 0 then
    begin
      Music^.Player.Open;
      Music^.Player.Play;
    end;
  end
  else
    Flag := 0;
end;
{$F+}

{ ADDRESS: MAIN 0x000c044f }
procedure TOptionsTrack1SelectionToggle.Activate;
begin
  SelectMusicTrack(1, Selected);
end;

{ ADDRESS: MAIN 0x000c0464 }
procedure TOptionsTrack2SelectionToggle.Activate;
begin
  SelectMusicTrack(2, Selected);
end;

{ ADDRESS: MAIN 0x000c0479 }
procedure TOptionsTrack3SelectionToggle.Activate;
begin
  SelectMusicTrack(3, Selected);
end;

{ ADDRESS: MAIN 0x000c048e }
procedure TOptionsTrack4SelectionToggle.Activate;
begin
  SelectMusicTrack(4, Selected);
end;

{ ADDRESS: MAIN 0x000c04a3 }
procedure TOptionsTrack5SelectionToggle.Activate;
begin
  SelectMusicTrack(5, Selected);
end;

{ ADDRESS: MAIN 0x000c04b8 }
procedure TOptionsTrack6SelectionToggle.Activate;
begin
  SelectMusicTrack(6, Selected);
end;

{ ADDRESS: MAIN 0x000c04cd }
procedure TOptionsTrack7SelectionToggle.Activate;
begin
  SelectMusicTrack(7, Selected);
end;

{ ADDRESS: MAIN 0x000c04e2 }
procedure TOptionsMidiVolumeSlider.Activate;
begin
  SetMidiOutputVolume(Value);
end;

{ ADDRESS: MAIN 0x000c04f9 }
procedure TOptionsSoundEffectsEnabledToggle.Activate;
begin
  Pair0060[1] := Selected;
end;

{ ADDRESS: MAIN 0x000c050b }
procedure TOptionsWaveVolumeSlider.Activate;
begin
  SetWaveOutputVolume(Value);
end;

{ ADDRESS: MAIN 0x000c0522 }
procedure TOptionsNewsAudioEnabledToggle.Activate;
begin
  Pair0066[0] := Selected;
end;

{ ADDRESS: MAIN 0x000c0534 }
procedure TOptionsAlternateWaveVolumeSlider.Activate;
begin
  MAP.L6338 := Value;
end;

{ ADDRESS: MAIN 0x000c054d }
procedure TOptionsNewsCategory0EnabledToggle.Activate;
begin
  Pair005C[0] := Selected;
end;

{ ADDRESS: MAIN 0x000c055f }
procedure TOptionsNewsCategory1EnabledToggle.Activate;
begin
  Pair005C[1] := Selected;
end;

{ ADDRESS: MAIN 0x000c0571 }
procedure TOptionsNewsCategory2EnabledToggle.Activate;
begin
  Pair005E[0] := Selected;
end;

{ ADDRESS: MAIN 0x000c0583 }
procedure TOptionsNewsCategory3EnabledToggle.Activate;
begin
  Pair005E[1] := Selected;
end;

{ ADDRESS: MAIN 0x000c0595 }
procedure TOptionsAutoFinanceDisplayToggle.Activate;
begin
  Pair0060[4] := Selected;
end;

{ ADDRESS: MAIN 0x000c05a7 }
procedure TOptionsAuctionStartPromptToggle.Activate;
begin
  Pair0060[3] := Selected;
end;

{ ADDRESS: MAIN 0x000c05b9 }
procedure TOptionsContextHintsEnabledToggle.Activate;
begin
  Pair0060[0] := Selected;
end;

{ ADDRESS: MAIN 0x000c05cb }
procedure TOptionsAnimationsEnabledToggle.Activate;
type
  PMain12 = ^TMain12;
  TMain12 = packed record
    Pad: array[0..$183] of Byte;
    Image: TControl;
  end;
begin
  DataVal.Data0000_004E[7] := Selected;
  if DataVal.Data0000_004E[7] <> 0 then
    ANIM.Proc17_7F4A
  else
    ANIM.Proc17_7EE3;
  if DataVal.Data0000_004E[7] <> 0 then
    ANIM.Proc17_7FB1
  else
  begin
    DATWIN.Proc4_04B0(@PMain12(MAP.P6532)^);
    PMain12(MAP.P6532)^.Image.Refresh;
  end;
end;

{ ADDRESS: MAIN 0x000c0619 }
procedure TOptionsGameSpeedSlider.Activate;
type
  PLong12 = ^LongInt;
begin
  PLong12(@Pair0096)^ := 100 - Value;
end;

{ ADDRESS: MAIN 0x000c0637 }
procedure TOptionsDifficultyLinkedToggle.Activate;
begin
  Pair0060[5] := Selected;
  if Selected = 0 then
    PadData1200_00CA[$72] := 1;
end;

{ ADDRESS: MAIN 0x000c0656 }
procedure TOptionsOwnershipOverlayToggle.Activate;
type
  PMain12 = ^TMain12;
  TMain12 = packed record
    Pad: array[0..$183] of Byte;
    Image: TControl;
  end;
  POptions12 = ^TOptions12;
  TOptions12 = packed record
    Pad0: array[0..$17B] of Byte;
    Canvas: LongInt;
    Pad180: array[0..$2A7F] of Byte;
    Buttons: array[0..2] of packed array[0..$117] of Byte;
  end;
  TOptionsCell12 = packed record
    Pad: array[0..7] of Byte;
    Value: POptions12;
  end;
var
  Cell: TOptionsCell12 absolute MAP.Pad6ED4;
begin
  DataVal.Pair0058[0] := 1;
  DataVal.Pair0058[1] := 0;
  with Cell.Value^ do
  begin
    SEG24.PBitmapToggle(@Buttons[1])^.ClearSelection(Pointer(Canvas));
    SEG24.PBitmapToggle(@Buttons[2])^.ClearSelection(Pointer(Canvas));
  end;
  DATWIN.Proc4_04B0(@PMain12(MAP.P6532)^);
  PMain12(MAP.P6532)^.Image.Refresh;
end;

{ ADDRESS: MAIN 0x000c06ba }
procedure TOptionsDamageOverlayToggle.Activate;
type
  PMain12 = ^TMain12;
  TMain12 = packed record
    Pad: array[0..$183] of Byte;
    Image: TControl;
  end;
  POptions12 = ^TOptions12;
  TOptions12 = packed record
    Pad0: array[0..$17B] of Byte;
    Canvas: LongInt;
    Pad180: array[0..$2A7F] of Byte;
    Buttons: array[0..2] of packed array[0..$117] of Byte;
  end;
  TOptionsCell12 = packed record
    Pad: array[0..7] of Byte;
    Value: POptions12;
  end;
var
  Cell: TOptionsCell12 absolute MAP.Pad6ED4;
begin
  DataVal.Pair0058[0] := 0;
  DataVal.Pair0058[1] := 1;
  with Cell.Value^ do
  begin
    SEG24.PBitmapToggle(@Buttons[0])^.ClearSelection(Pointer(Canvas));
    SEG24.PBitmapToggle(@Buttons[2])^.ClearSelection(Pointer(Canvas));
  end;
  DATWIN.Proc4_04B0(@PMain12(MAP.P6532)^);
  PMain12(MAP.P6532)^.Image.Refresh;
end;

{ ADDRESS: MAIN 0x000c071e }
procedure TOptionsNoOverlayToggle.Activate;
type
  PMain12 = ^TMain12;
  TMain12 = packed record
    Pad: array[0..$183] of Byte;
    Image: TControl;
  end;
  POptions12 = ^TOptions12;
  TOptions12 = packed record
    Pad0: array[0..$17B] of Byte;
    Canvas: LongInt;
    Pad180: array[0..$2A7F] of Byte;
    Buttons: array[0..2] of packed array[0..$117] of Byte;
  end;
  TOptionsCell12 = packed record
    Pad: array[0..7] of Byte;
    Value: POptions12;
  end;
var
  Cell: TOptionsCell12 absolute MAP.Pad6ED4;
begin
  DataVal.Pair0058[0] := 0;
  DataVal.Pair0058[1] := 0;
  with Cell.Value^ do
  begin
    SEG24.PBitmapToggle(@Buttons[0])^.ClearSelection(Pointer(Canvas));
    SEG24.PBitmapToggle(@Buttons[1])^.ClearSelection(Pointer(Canvas));
  end;
  DATWIN.Proc4_04B0(@PMain12(MAP.P6532)^);
  PMain12(MAP.P6532)^.Image.Refresh;
end;

procedure Proc12_0782;
begin
end;

{ ADDRESS: MAIN 0x000c0789 }
procedure Proc12_0789(var A0: TRecP);
type
  TState12 = packed record
    Pad0000: array[0..$72E] of Byte;
    B072F: Byte;
    Pad0730: array[0..$116] of Byte;
    B0847: Byte;
    Pad0848: array[0..$116] of Byte;
    B095F: Byte;
    Pad0960: array[0..$116] of Byte;
    B0A77: Byte;
    Pad0A78: array[0..$116] of Byte;
    B0B8F: Byte;
    Pad0B90: array[0..$116] of Byte;
    B0CA7: Byte;
    Pad0CA8: array[0..$116] of Byte;
    B0DBF: Byte;
    Pad0DC0: array[0..$116] of Byte;
    B0ED7: Byte;
    Pad0ED8: array[0..$116] of Byte;
    B0FEF: Boolean;
    Pad0FF0: array[0..$116] of Byte;
    B1107: Boolean;
    Pad1108: array[0..$116] of Byte;
    B121F: Boolean;
    Pad1220: array[0..$116] of Byte;
    B1337: Boolean;
    Pad1338: array[0..$116] of Byte;
    B144F: Boolean;
    Pad1450: array[0..$116] of Byte;
    B1567: Boolean;
    Pad1568: array[0..$116] of Byte;
    B167F: Boolean;
    Pad1680: array[0..$2B] of Byte;
    L16AC: LongInt;
    L16B0: LongInt;
    L16B4: LongInt;
    Pad16B8: array[0..$11C] of Byte;
    B17D5: Byte;
    Pad17D6: array[0..$2B] of Byte;
    L1802: LongInt;
    L1806: LongInt;
    L180A: LongInt;
    Pad180E: array[0..$11C] of Byte;
    B192B: Byte;
    Pad192C: array[0..$2B] of Byte;
    L1958: LongInt;
    L195C: LongInt;
    L1960: LongInt;
    Pad1964: array[0..$11C] of Byte;
    B1A81: Byte;
    Pad1A82: array[0..$116] of Byte;
    B1B99: Byte;
    Pad1B9A: array[0..$116] of Byte;
    B1CB1: Byte;
    Pad1CB2: array[0..$116] of Byte;
    B1DC9: Byte;
    Pad1DCA: array[0..$116] of Byte;
    B1EE1: Byte;
    Pad1EE2: array[0..$116] of Byte;
    B1FF9: Byte;
    Pad1FFA: array[0..$116] of Byte;
    B2111: Byte;
    Pad2112: array[0..$116] of Byte;
    B2229: Byte;
    Pad222A: array[0..$2B] of Byte;
    L2256: LongInt;
    L225A: LongInt;
    L225E: LongInt;
    Pad2262: array[0..$11C] of Byte;
    B237F: Byte;
    Pad2380: array[0..$98E] of Byte;
    B2D0F: Byte;
    Pad2D10: array[0..$116] of Byte;
    B2E27: Byte;
    Pad2E28: array[0..$116] of Byte;
    B2F3F: Boolean;
  end;
  TTracks12 = packed record
    Pad: array[0..7] of Byte; Enabled: array[0..6] of Byte; Gap: Byte; Selected: Word;
  end;
  TProbe12 = HIGHSCOR.TObj8;
  PProbe12 = ^TProbe12;
  TProbeCell12 = packed record Pad: array[0..$FB] of Byte; Value: PProbe12; Tail: array[0..3] of Byte; end;
var
  State: TState12 absolute A0;
  Tracks: TTracks12 absolute MAP.Pad1751;
  ProbeCell: TProbeCell12 absolute MAP.TileAnchorB;
  MusicVolume: LongInt absolute MAP.P6330;
  Speed: LongInt absolute DataVal.Pair0096;
begin
  DATEN.Proc2_2970($A);
  ProbeCell.Value^.Probe;
  DATWIN.Proc4_24A0;
  InitializeOptionsWindow(A0);
  State.B072F := DataVal.Pair005A[1];
  State.B0847 := Tracks.Enabled[0];
  State.B095F := Tracks.Enabled[1];
  State.B0A77 := Tracks.Enabled[2];
  State.B0B8F := Tracks.Enabled[3];
  State.B0CA7 := Tracks.Enabled[4];
  State.B0DBF := Tracks.Enabled[5];
  State.B0ED7 := Tracks.Enabled[6];
  State.B0FEF := Tracks.Selected = 0;
  State.B1107 := Tracks.Selected = 1;
  State.B121F := Tracks.Selected = 2;
  State.B1337 := Tracks.Selected = 3;
  State.B144F := Tracks.Selected = 4;
  State.B1567 := Tracks.Selected = 5;
  State.B167F := Tracks.Selected = 6;
  State.L16AC := 0;
  State.L16B0 := $64;
  State.L16B4 := MusicVolume;
  State.B17D5 := DataVal.Pair0060[1];
  State.L1802 := 0;
  State.L1806 := $64;
  if DataVal.Pair0060[2] <> 0 then
    State.L180A := MAP.P6334
  else
    State.L180A := State.L1802;
  State.B192B := DataVal.Pair0066[0];
  State.L1958 := 0;
  State.L195C := $64;
  State.L1960 := MAP.L6338;
  State.B1A81 := DataVal.Pair005C[0];
  State.B1B99 := DataVal.Pair005C[1];
  State.B1CB1 := DataVal.Pair005E[0];
  State.B1DC9 := DataVal.Pair005E[1];
  State.B1EE1 := DataVal.Pair0060[4];
  State.B1FF9 := DataVal.Pair0060[3];
  State.B2111 := DataVal.Pair0060[0];
  State.B2229 := DataVal.Data0000_004E[7];
  State.L225E := 100 - Speed;
  State.L2256 := $50;
  State.L225A := $63;
  State.B237F := DataVal.Pair0060[5];
  State.B2D0F := DataVal.Pair0058[0];
  State.B2E27 := DataVal.Pair0058[1];
  State.B2F3F := (DataVal.Pair0058[0] = 0) and (DataVal.Pair0058[1] = 0);
  TImage(A0.F17C).Canvas.Draw(0, 0, Graphics.TBitmap(A0.F18C));
  PDispatch(@A0.F1C8)^.Slot2(A0.F17C);
  PDispatch(@A0.F2DE)^.Slot2(A0.F17C);
  PDispatch(@A0.F3F4)^.Slot2(A0.F17C);
  PDispatch(@A0.F50A)^.Slot2(A0.F17C);
  PDispatch(@A0.F620)^.Slot2(A0.F17C);
  PDispatch(@A0.F738)^.Slot2(A0.F17C);
  PDispatch(@A0.F850)^.Slot2(A0.F17C);
  PDispatch(@A0.F968)^.Slot2(A0.F17C);
  PDispatch(@A0.FA80)^.Slot2(A0.F17C);
  PDispatch(@A0.FB98)^.Slot2(A0.F17C);
  PDispatch(@A0.FCB0)^.Slot2(A0.F17C);
  PDispatch(@A0.FDC8)^.Slot2(A0.F17C);
  PDispatch(@A0.FEE0)^.Slot2(A0.F17C);
  PDispatch(@A0.FFF8)^.Slot2(A0.F17C);
  PDispatch(@A0.F1110)^.Slot2(A0.F17C);
  PDispatch(@A0.F1228)^.Slot2(A0.F17C);
  PDispatch(@A0.F1340)^.Slot2(A0.F17C);
  PDispatch(@A0.F1458)^.Slot2(A0.F17C);
  PDispatch(@A0.F1570)^.Slot2(A0.F17C);
  PDispatch(@A0.F1688)^.Slot2(A0.F17C);
  PDispatch(@A0.F16C6)^.Slot2(A0.F17C);
  PDispatch(@A0.F17DE)^.Slot2(A0.F17C);
  PDispatch(@A0.F181C)^.Slot2(A0.F17C);
  PDispatch(@A0.F1934)^.Slot2(A0.F17C);
  PDispatch(@A0.F1972)^.Slot2(A0.F17C);
  PDispatch(@A0.F1A8A)^.Slot2(A0.F17C);
  PDispatch(@A0.F1BA2)^.Slot2(A0.F17C);
  PDispatch(@A0.F1CBA)^.Slot2(A0.F17C);
  PDispatch(@A0.F1DD2)^.Slot2(A0.F17C);
  PDispatch(@A0.F1EEA)^.Slot2(A0.F17C);
  PDispatch(@A0.F2002)^.Slot2(A0.F17C);
  PDispatch(@A0.F211A)^.Slot2(A0.F17C);
  PDispatch(@A0.F2232)^.Slot2(A0.F17C);
  PDispatch(@A0.F2270)^.Slot2(A0.F17C);
  PDispatch(@A0.F2C00)^.Slot2(A0.F17C);
  PDispatch(@A0.F2D18)^.Slot2(A0.F17C);
  PDispatch(@A0.F2E30)^.Slot2(A0.F17C);
  PDispatch(@A0.F2388)^.Slot2(A0.F17C);
  PDispatch(@A0.F2497)^.Slot2(A0.F17C);
  PDispatch(@A0.F25A6)^.Slot2(A0.F17C);
  PDispatch(@A0.F26B5)^.Slot2(A0.F17C);
  PDispatch(@A0.F27C4)^.Slot2(A0.F17C);
  PDispatch(@A0.F28D3)^.Slot2(A0.F17C);
  PDispatch(@A0.F29E2)^.Slot2(A0.F17C);
  PDispatch(@A0.F2AF1)^.Slot2(A0.F17C);
  TForm(@A0).Show;
end;

procedure Proc12_0E79;
begin
end;

{ ADDRESS: MAIN 0x000c0e80 }
procedure Proc12_0E80(var A0: TRecP);
begin
  TForm(@A0).Hide;
  DATEN.Proc2_29CC;
  DATEN.Proc2_2ADE(2);
  Proc12_231C(A0);
  DATWIN.Proc4_24B7;
  TForm(MAP.P6532).SetFocus;
  TForm(@A0).Close;
end;

{ ADDRESS: MAIN 0x000c0ed0 }
procedure Proc12_0ED0(var A0: TRecP);
{$I-}
type
  PPath12 = ^string;
var
  F: Text;
  S: string;
begin
  Assign(F, PPath12(@MAP.AuktionTxt)^ + 'Optionen.txt');
  Reset(F);
  ReadLn(F, S);
  Move(S, PChar(@A0)[$2393], $FF);
  ReadLn(F, S);
  Move(S, PChar(@A0)[$062B], $FF);
  ReadLn(F, S);
  Move(S, PChar(@A0)[$24A2], $FF);
  ReadLn(F, S);
  Move(S, PChar(@A0)[$16D1], $FF);
  ReadLn(F, S);
  Move(S, PChar(@A0)[$25B1], $FF);
  ReadLn(F, S);
  Move(S, PChar(@A0)[$1827], $FF);
  ReadLn(F, S);
  Move(S, PChar(@A0)[$26C0], $FF);
  ReadLn(F, S);
  Move(S, PChar(@A0)[$27CF], $FF);
  ReadLn(F, S);
  Move(S, PChar(@A0)[$28DE], $FF);
  ReadLn(F, S);
  Move(S, PChar(@A0)[$197D], $FF);
  ReadLn(F, S);
  Move(S, PChar(@A0)[$1A95], $FF);
  ReadLn(F, S);
  Move(S, PChar(@A0)[$1BAD], $FF);
  ReadLn(F, S);
  Move(S, PChar(@A0)[$1CC5], $FF);
  ReadLn(F, S);
  Move(S, PChar(@A0)[$29ED], $FF);
  ReadLn(F, S);
  Move(S, PChar(@A0)[$2C0B], $FF);
  ReadLn(F, S);
  Move(S, PChar(@A0)[$2D23], $FF);
  ReadLn(F, S);
  Move(S, PChar(@A0)[$2E3B], $FF);
  ReadLn(F, S);
  Move(S, PChar(@A0)[$2AFC], $FF);
  ReadLn(F, S);
  Move(S, PChar(@A0)[$1DDD], $FF);
  ReadLn(F, S);
  Move(S, PChar(@A0)[$1EF5], $FF);
  ReadLn(F, S);
  Move(S, PChar(@A0)[$200D], $FF);
  ReadLn(F, S);
  Move(S, PChar(@A0)[$2125], $FF);
  ReadLn(F, S);
  Move(S, PChar(@A0)[$227B], $FF);
  ReadLn(F, S);
  Move(S, PChar(@A0)[$02F2], $FF);
  ReadLn(F, S);
  Move(S, PChar(@A0)[$0408], $FF);
  ReadLn(F, S);
  Move(S, PChar(@A0)[$051E], $FF);
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x000c14f1 }
procedure InitializeOptionsWindow(var A0: TRecP);
type PPath12 = ^string;
begin
  A0.F18C := TBitmap.Create;
  A0.F190 := TBitmap.Create;
  A0.F194 := TBitmap.Create;
  A0.F198 := TBitmap.Create;
  A0.F19C := TBitmap.Create;
  A0.F1A8 := TBitmap.Create;
  A0.F1AC := TBitmap.Create;
  A0.F1A0 := TBitmap.Create;
  A0.F1A4 := TBitmap.Create;
  A0.F1B0 := TBitmap.Create;
  A0.F1B4 := TBitmap.Create;
  A0.F1B8 := TBitmap.Create;
  A0.F1BC := TBitmap.Create;
  A0.F1C0 := TBitmap.Create;
  A0.F1C4 := TBitmap.Create;
  A0.F18C.LoadFromFile(PPath12(@MAP.G4F98)^ + 'optionen.bmp');
  A0.F190.LoadFromFile(PPath12(@MAP.G4F98)^ + 'optch.bmp');
  A0.F194.LoadFromFile(PPath12(@MAP.G4F98)^ + 'optchpr.bmp');
  A0.F198.LoadFromFile(PPath12(@MAP.G4F98)^ + 'optra.bmp');
  A0.F19C.LoadFromFile(PPath12(@MAP.G4F98)^ + 'optrapr.bmp');
  A0.F1A8.LoadFromFile(PPath12(@MAP.G4F98)^ + 'optkn.bmp');
  A0.F1AC.LoadFromFile(PPath12(@MAP.G4F98)^ + 'optknpr.bmp');
  A0.F1A0.LoadFromFile(PPath12(@MAP.G4F98)^ + 'opttop.bmp');
  A0.F1A4.LoadFromFile(PPath12(@MAP.G4F98)^ + 'opttoppr.bmp');
  A0.F1B0.LoadFromFile(PPath12(@MAP.G4F98)^ + 'optli.bmp');
  A0.F1B4.LoadFromFile(PPath12(@MAP.G4F98)^ + 'optlipr.bmp');
  A0.F1B8.LoadFromFile(PPath12(@MAP.G4F98)^ + 'optre.bmp');
  A0.F1BC.LoadFromFile(PPath12(@MAP.G4F98)^ + 'optrepr.bmp');
  A0.F1C0.LoadFromFile(PPath12(@MAP.G4F98)^ + 'optscrol.bmp');
  A0.F1C4.LoadFromFile(PPath12(@MAP.G4F98)^ + 'optpanel.bmp');
  DataVal.PNativeOptionsCloseButton(@A0.F1C8)^.Initialize(
    @MAP.ShutdownObjects, @MAP.ShutdownObjects[1], '', 9, 0, 0, $10, $10);
  DataVal.PNativeOptionsDoneButton(@A0.F2DE)^.Initialize(
    @A0.F1A8, @A0.F1AC, '', 9, $B3, $158, $96, $16);
  DataVal.PNativeOptionsScoresButton(@A0.F3F4)^.Initialize(
    @A0.F1A0, @A0.F1A4, '', 9, $B3, $13E, $46, $16);
  DataVal.PNativeOptionsCreditsButton(@A0.F50A)^.Initialize(
    @A0.F1A0, @A0.F1A4, '', 9, $103, $13E, $46, $16);
  DataVal.PNativeOptionsMusicEnabledToggle(@A0.F620)^.Initialize(
    @A0.F190, @A0.F194, '', 0, 9, $C, $18, $7A, $10);
  DataVal.PNativeOptionsTrack1EnabledToggle(@A0.F738)^.Initialize(
    @A0.F190, @A0.F194, 'Anotrian', 0, 9, $C, $2C, $7A, $10);
  DataVal.PNativeOptionsTrack2EnabledToggle(@A0.F850)^.Initialize(
    @A0.F190, @A0.F194, 'Dub''o''What?', 0, 9, $C, $3E, $7A, $10);
  DataVal.PNativeOptionsTrack3EnabledToggle(@A0.F968)^.Initialize(
    @A0.F190, @A0.F194, 'Floatin''', 0, 9, $C, $50, $7A, $10);
  DataVal.PNativeOptionsTrack4EnabledToggle(@A0.FA80)^.Initialize(
    @A0.F190, @A0.F194, 'Samba do...', 0, 9, $C, $62, $7A, $10);
  DataVal.PNativeOptionsTrack5EnabledToggle(@A0.FB98)^.Initialize(
    @A0.F190, @A0.F194, 'Ukanchi', 0, 9, $C, $74, $7A, $10);
  DataVal.PNativeOptionsTrack6EnabledToggle(@A0.FCB0)^.Initialize(
    @A0.F190, @A0.F194, 'Cuban Memories', 0, 9, $C, $86, $7A, $10);
  DataVal.PNativeOptionsTrack7EnabledToggle(@A0.FDC8)^.Initialize(
    @A0.F190, @A0.F194, 'Holiday Island', 0, 9, $C, $98, $7A, $10);
  DataVal.PNativeOptionsTrack1SelectionToggle(@A0.FEE0)^.Initialize(
    @A0.F198, @A0.F19C, '', 0, 9, $92, $2C, $10, $10);
  DataVal.PNativeOptionsTrack2SelectionToggle(@A0.FFF8)^.Initialize(
    @A0.F198, @A0.F19C, '', 0, 9, $92, $3E, $10, $10);
  DataVal.PNativeOptionsTrack3SelectionToggle(@A0.F1110)^.Initialize(
    @A0.F198, @A0.F19C, '', 0, 9, $92, $50, $10, $10);
  DataVal.PNativeOptionsTrack4SelectionToggle(@A0.F1228)^.Initialize(
    @A0.F198, @A0.F19C, '', 0, 9, $92, $62, $10, $10);
  DataVal.PNativeOptionsTrack5SelectionToggle(@A0.F1340)^.Initialize(
    @A0.F198, @A0.F19C, '', 0, 9, $92, $74, $10, $10);
  DataVal.PNativeOptionsTrack6SelectionToggle(@A0.F1458)^.Initialize(
    @A0.F198, @A0.F19C, '', 0, 9, $92, $86, $10, $10);
  DataVal.PNativeOptionsTrack7SelectionToggle(@A0.F1570)^.Initialize(
    @A0.F198, @A0.F19C, '', 0, 9, $92, $98, $10, $10);
  DataVal.PNativeOptionsMidiVolumeSlider(@A0.F1688)^.Initialize(
    @A0.F1B0, @A0.F1B8, @A0.F1B4, @A0.F1BC, @A0.F1C0, @A0.F1C4, $C, $BE, $97, $10);
  DataVal.PNativeOptionsSoundEffectsEnabledToggle(@A0.F16C6)^.Initialize(
    @A0.F190, @A0.F194, '', 0, 9, $C, $D7, $7A, $10);
  DataVal.PNativeOptionsWaveVolumeSlider(@A0.F17DE)^.Initialize(
    @A0.F1B0, @A0.F1B8, @A0.F1B4, @A0.F1BC, @A0.F1C0, @A0.F1C4, $C, $FB, $97, $10);
  DataVal.PNativeOptionsNewsAudioEnabledToggle(@A0.F181C)^.Initialize(
    @A0.F190, @A0.F194, '', 0, 9, $C, $113, $7A, $10);
  DataVal.PNativeOptionsAlternateWaveVolumeSlider(@A0.F1934)^.Initialize(
    @A0.F1B0, @A0.F1B8, @A0.F1B4, @A0.F1BC, @A0.F1C0, @A0.F1C4, $C, $137, $97, $10);
  DataVal.PNativeOptionsNewsCategory0EnabledToggle(@A0.F1972)^.Initialize(
    @A0.F190, @A0.F194, '', 0, 9, $B3, $2A, $7A, $10);
  DataVal.PNativeOptionsNewsCategory1EnabledToggle(@A0.F1A8A)^.Initialize(
    @A0.F190, @A0.F194, '', 0, 9, $B3, $3C, $7A, $10);
  DataVal.PNativeOptionsNewsCategory2EnabledToggle(@A0.F1BA2)^.Initialize(
    @A0.F190, @A0.F194, '', 0, 9, $B3, $4E, $7A, $10);
  DataVal.PNativeOptionsNewsCategory3EnabledToggle(@A0.F1CBA)^.Initialize(
    @A0.F190, @A0.F194, '', 0, 9, $B3, $60, $7A, $10);
  DataVal.PNativeOptionsAutoFinanceDisplayToggle(@A0.F1DD2)^.Initialize(
    @A0.F190, @A0.F194, '', 0, 9, $B3, $D9, $7A, $10);
  DataVal.PNativeOptionsAuctionStartPromptToggle(@A0.F1EEA)^.Initialize(
    @A0.F190, @A0.F194, '', 0, 9, $B3, $EB, $7A, $10);
  DataVal.PNativeOptionsContextHintsEnabledToggle(@A0.F2002)^.Initialize(
    @A0.F190, @A0.F194, '', 0, 9, $B3, $FD, $7A, $10);
  DataVal.PNativeOptionsAnimationsEnabledToggle(@A0.F211A)^.Initialize(
    @A0.F190, @A0.F194, '', 0, 9, $B3, $10F, $7A, $10);
  DataVal.PNativeOptionsGameSpeedSlider(@A0.F2232)^.Initialize(
    @A0.F1B0, @A0.F1B8, @A0.F1B4, @A0.F1BC, @A0.F1C0, @A0.F1C4, $C, $161, $97, $10);
  DataVal.PNativeOptionsDifficultyLinkedToggle(@A0.F2270)^.Initialize(
    @A0.F190, @A0.F194, '', 0, 9, $B3, $127, $7A, $10);
  DataVal.PNativeOptionsOwnershipOverlayToggle(@A0.F2C00)^.Initialize(
    @A0.F190, @A0.F194, '', 0, 9, $B3, $8B, $7A, $10);
  DataVal.PNativeOptionsDamageOverlayToggle(@A0.F2D18)^.Initialize(
    @A0.F190, @A0.F194, '', 0, 9, $B3, $9D, $7A, $10);
  DataVal.PNativeOptionsNoOverlayToggle(@A0.F2E30)^.Initialize(
    @A0.F190, @A0.F194, '', 0, 9, $B3, $AF, $7A, $10);
  DataVal.PNativeTextLabel(@A0.F2388)^.Initialize('', 1, 1, $10, 0, $146, $10);
  DataVal.PNativeTextLabel(@A0.F2497)^.Initialize('', 0, 9, $18, $AC, $96, $10);
  DataVal.PNativeTextLabel(@A0.F25A6)^.Initialize('', 0, 9, $18, $E9, $96, $10);
  DataVal.PNativeTextLabel(@A0.F26B5)^.Initialize('', 0, 9, $18, $125, $96, $10);
  DataVal.PNativeTextLabel(@A0.F27C4)^.Initialize('', 0, 9, $18, $14F, $96, $10);
  DataVal.PNativeTextLabel(@A0.F28D3)^.Initialize('', 0, 9, $B3, $17, $96, $10);
  DataVal.PNativeTextLabel(@A0.F29E2)^.Initialize('', 0, 9, $B3, $78, $96, $10);
  DataVal.PNativeTextLabel(@A0.F2AF1)^.Initialize('', 0, 9, $B3, $C6, $96, $10);
  Far17e1($179, A0);
  Far17bf($156, @A0);
  Far17e1($179, A0.F17C);
  Far17bf($156, A0.F17C);
  Far179d(0, A0.F17C);
  Far177b(0, A0.F17C);
  Far179d(0, @A0);
  Far177b((MAP.W54FC - A0.F22) div 2, @A0);
  Proc12_0ED0(A0);
end;

{ ADDRESS: MAIN 0x000c231c }
procedure Proc12_231C(var A0: TRecP);
begin
  A0.F18C.Free;
  A0.F1A0.Free;
  A0.F1A4.Free;
  A0.F190.Free;
  A0.F194.Free;
  A0.F198.Free;
  A0.F19C.Free;
  A0.F1A8.Free;
  A0.F1AC.Free;
  A0.F1B0.Free;
  A0.F1B4.Free;
  A0.F1B8.Free;
  A0.F1BC.Free;
  A0.F1C0.Free;
  A0.F1C4.Free;
end;

procedure Proc12_2404;
begin
end;

procedure Proc12_29F0;
begin
end;

procedure Proc12_2B17;
begin
end;

procedure Proc12_2C72;
begin
end;

procedure Proc12_33CB;
begin
end;

function Far535A(A0: Byte; A1: Pointer): TThing23;
begin
end;

procedure Far15CD(A0, A1: Pointer);
begin
end;

procedure Far177B(A0: Word; A1: Pointer);
begin
end;

procedure Far179D(A0: Word; A1: Pointer);
begin
end;

procedure Far17BF(A0: Word; A1: Pointer);
begin
end;

procedure TThing23.Slot0;
begin
end;

procedure TThing23.Slot1;
begin
end;

procedure TThing23.Slot2;
begin
end;

procedure TThing23.Slot3;
begin
end;

procedure TThing23.Slot4;
begin
end;

procedure TThing23.Slot5;
begin
end;

procedure TThing23.Slot6;
begin
end;

procedure TThing23.Slot7;
begin
end;

procedure TThing23.Slot8;
begin
end;

procedure TThing23.Slot9;
begin
end;

procedure TThing23.Slot10;
begin
end;

procedure TThing23.Slot11;
begin
end;

procedure TThing23.Slot12;
begin
end;

{ ADDRESS: MAIN 0x000c0782 }
procedure TOptionenform.FormShow;
begin
end;

{ ADDRESS: MAIN 0x000c0e79 }
procedure TOptionenform.FormHide;
begin
end;

{ ADDRESS: MAIN 0x000c2404 }
procedure TOptionenform.bildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  Flag180 := 0;
  if
    Host1C8.Slot6(X, Y, PThing(Bild)) or Host2DE.Slot6(X, Y, PThing(Bild)) or Host3F4.Slot6(X, Y, PThing(Bild)) or
      Host50A.Slot6(X, Y, PThing(Bild)) or Far797(X, Y, PThing(Bild), Item620) or Far797(X, Y, PThing(Bild), Item738) or
        Far797(X, Y, PThing(Bild), Item850) or
      Far797(X, Y, PThing(Bild), Item968) or
      Far797(X, Y, PThing(Bild), ItemA80) or
        Far797(X, Y, PThing(Bild), ItemB98) or
      Far797(X, Y, PThing(Bild), ItemCB0) or
      Far797(X, Y, PThing(Bild), ItemDC8) or
        Far666(X, Y, PThing(Bild), ItemEE0) or
      Far666(X, Y, PThing(Bild), ItemFF8) or
      Far666(X, Y, PThing(Bild), Item1110) or
        Far666(X, Y, PThing(Bild), Item1228) or
      Far666(X, Y, PThing(Bild), Item1340) or
      Far666(X, Y, PThing(Bild), Item1458) or
        Far666(X, Y, PThing(Bild), Item1570) or
      FarFE3(X, Y, PThing(Bild), Host1688) or
      Far797(X, Y, PThing(Bild), Item16C6) or
        FarFE3(X, Y, PThing(Bild), Host17DE) or
      Far797(X, Y, PThing(Bild), Item181C) or
      FarFE3(X, Y, PThing(Bild), Host1934) or
        Far797(X, Y, PThing(Bild), Item1972) or
      Far797(X, Y, PThing(Bild), Item1A8A) or
      Far797(X, Y, PThing(Bild), Item1BA2) or
        Far797(X, Y, PThing(Bild), Item1CBA) or
      Far797(X, Y, PThing(Bild), Item1DD2) or
      Far797(X, Y, PThing(Bild), Item1EEA) or
        Far797(X, Y, PThing(Bild), Item2002) or
      Far797(X, Y, PThing(Bild), Item211A) or
      FarFE3(X, Y, PThing(Bild), Host2232) or
        Far797(X, Y, PThing(Bild), Item2270) or
      Far666(X, Y, PThing(Bild), Item2C00) or
      Far666(X, Y, PThing(Bild), Item2D18) or
        Far666(X, Y, PThing(Bild), Item2E30)
  then
    Far22C6(PThing(Bild)^)
  else if (X >= 16) and (X <= Width) and (Y >= 0) and (Y < 16) then begin
    Flag180 := 1;
    Far2AA5(Field181);
    Field181 := Field181 - Left;
    Field183 := Field183 - Top;
    if Flag18B = 0 then begin
      Field189 := Height;
      Self.M17E1($10);
    end;
    Flag18B := Ord(ssDouble in Shift);
  end;
end;

{ ADDRESS: MAIN 0x000c29f0 }
procedure TOptionenform.bildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if
    Far13B0(X, Y, PThing(Bild), Host1688) or Far13B0(X, Y, PThing(Bild), Host17DE) or
      Far13B0(X, Y, PThing(Bild), Host1934) or Far13B0(X, Y, PThing(Bild), Host2232)
  then
    Far22C6(PThing(Bild)^)
  else if Flag180 <> 0 then
    if ssLeft in Shift then begin
      Far185(Field185);
      Self.M177B(FarF53(FarF19(LongInt(Integer(W54FC) - Width), 0, LongInt(Field185 - Field181))));
      Self.M179D(FarF53(FarF19(LongInt(Integer(W54FE) - Height), 0, LongInt(Field187 - Field183))));
    end;
end;

{ ADDRESS: MAIN 0x000c2b17 }
procedure TOptionenform.bildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if
    Host1C8.Slot7(X, Y, PThing(Bild)) or Host2DE.Slot7(X, Y, PThing(Bild)) or Host3F4.Slot7(X, Y, PThing(Bild)) or
      Host50A.Slot7(X, Y, PThing(Bild)) or
      Far15F7(X, Y, PThing(Bild), Host1688) or
      Far15F7(X, Y, PThing(Bild), Host17DE) or
      Far15F7(X, Y, PThing(Bild), Host1934) or Far15F7(X, Y, PThing(Bild), Host2232)
  then
    Far22C6(PThing(Bild)^)
  else if (Flag180 <> 0) and (Flag18B = 0) then
    Self.M17E1(Field189);
end;

{ ADDRESS: MAIN 0x000c2c72 }
procedure TOptionenform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      $1B, $0D: Host1C8.Slot1;
      $20: Host50A.Slot1;
      $54: Host3F4.Slot1;
      $4D: Far7FA(PThing(Bild), Item620);
      $31: Far7FA(PThing(Bild), Item738);
      $32: Far7FA(PThing(Bild), Item850);
      $33: Far7FA(PThing(Bild), Item968);
      $34: Far7FA(PThing(Bild), ItemA80);
      $35: Far7FA(PThing(Bild), ItemB98);
      $36: Far7FA(PThing(Bild), ItemCB0);
      $37: Far7FA(PThing(Bild), ItemDC8);
      $61: SEG24.SelectBitmapToggle(PThing(Bild), ItemEE0);
      $62: SEG24.SelectBitmapToggle(PThing(Bild), ItemFF8);
      $63: SEG24.SelectBitmapToggle(PThing(Bild), Item1110);
      $64: SEG24.SelectBitmapToggle(PThing(Bild), Item1228);
      $65: SEG24.SelectBitmapToggle(PThing(Bild), Item1340);
      $66: SEG24.SelectBitmapToggle(PThing(Bild), Item1458);
      $67: SEG24.SelectBitmapToggle(PThing(Bild), Item1570);
      $25: begin
        L16B4 := FarF19B(L16B4 - 1, L16AC);
        Host1688.Slot1;
        Host1688.Slot4(PThing(Bild));
      end;
      $27: begin
        L16B4 := FarF53B(L16B4 + 1, L16B0);
        Host1688.Slot1;
        Host1688.Slot4(PThing(Bild));
      end;
      $47: Far7FA(PThing(Bild), Item16C6);
      $53: Far7FA(PThing(Bild), Item181C);
      $70: Far7FA(PThing(Bild), Item1972);
      $71: Far7FA(PThing(Bild), Item1A8A);
      $72: Far7FA(PThing(Bild), Item1BA2);
      $73: Far7FA(PThing(Bild), Item1CBA);
      $74: SEG24.SelectBitmapToggle(PThing(Bild), Item2C00);
      $75: SEG24.SelectBitmapToggle(PThing(Bild), Item2D18);
      $76: SEG24.SelectBitmapToggle(PThing(Bild), Item2E30);
      $78: Far7FA(PThing(Bild), Item1DD2);
      $79: Far7FA(PThing(Bild), Item1EEA);
      $7A: Far7FA(PThing(Bild), Item2002);
      $7B: Far7FA(PThing(Bild), Item211A);
      $BD, $6D: begin
        L225E := FarF19B(L225E - 1, L2256);
        Host2232.Slot1;
        Host2232.Slot4(PThing(Bild));
      end;
      $BB, $6B: begin
        L225E := FarF53B(L225E + 1, L225A);
        Host2232.Slot1;
        Host2232.Slot4(PThing(Bild));
      end;
      $4B: Far7FA(PThing(Bild), Item2270);
    end
  else if Shift = [ssCtrl] then
    case Key of
      $25: begin
        L180A := FarF19B(L180A - 1, L1802);
        Host17DE.Slot1;
        Host17DE.Slot4(PThing(Bild));
      end;
      $27: begin
        L180A := FarF53B(L180A + 1, L1806);
        Host17DE.Slot1;
        Host17DE.Slot4(PThing(Bild));
      end;
    end
  else if Shift = [ssAlt] then
    case Key of
      $25: begin
        L1960 := FarF19B(L1960 - 1, L1958);
        Host1934.Slot1;
        Host1934.Slot4(PThing(Bild));
      end;
      $27: begin
        L1960 := FarF53B(L1960 + 1, L195C);
        Host1934.Slot1;
        Host1934.Slot4(PThing(Bild));
      end;
      $73: begin
        Key := $00FF;
        Host1C8.Slot1;
      end;
    end;
  Far22C6(PThing(Bild)^);
end;

{ ADDRESS: MAIN 0x000c33cb }
procedure TOptionenform.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TOptionenform.M17E1(A0: Word);
begin
end;

procedure TOptionenform.M177B(A0: Word);
begin
end;

procedure TOptionenform.M179D(A0: Word);
begin
end;
{ Synthetic CallersInit12 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  native startup is HOLIDAY.DPR module guard/CreateForm/Run.
  Dummy nil arguments must never run. }
end.
