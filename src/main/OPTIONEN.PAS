unit Optionen;
{ Reconstructed scaffold, holiday.exe code segment 12 (13272 bytes).
  This is form unit for TOptionenform; the original kept its forms inside the segment's own  unit
  (docs/tree.md).
  Evidence: form TOptionenform, 1 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

uses MPlayer, ExtCtrls, Graphics, Controls, Forms, Classes, DATEN, SEG24;

type
  TOptionsDragState = packed record
    Active:Byte;
    OriginX,OriginY,CurrentX,CurrentY,SavedHeight:Integer;
    Latched:Byte;
  end;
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

procedure Proc12_0782(A0, A1, A2, A3: Word);
procedure Proc12_0E79(A0, A1, A2, A3: Word);
procedure Proc12_2404(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc12_29F0(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc12_2B17(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc12_2C72(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc12_33CB(A0, A1, A2, A3, A4, A5: Word);


type
  TOptionenform = class(TForm)
  published
    bild: TImage;
  private
    Drag: TOptionsDragState;
    BackgroundBitmap: TBitmap;
    ToggleBitmap: TBitmap;
    ToggleSelectedBitmap: TBitmap;
    SelectionBitmap: TBitmap;
    SelectedSelectionBitmap: TBitmap;
    SmallButtonBitmap: TBitmap;
    SmallButtonPressedBitmap: TBitmap;
    ButtonBitmap: TBitmap;
    ButtonPressedBitmap: TBitmap;
    SliderDecreaseBitmap: TBitmap;
    SliderDecreasePressedBitmap: TBitmap;
    SliderIncreaseBitmap: TBitmap;
    SliderIncreasePressedBitmap: TBitmap;
    SliderThumbBitmap: TBitmap;
    SliderTrackBitmap: TBitmap;
    CloseButton: TOptionsCloseButton;
    DoneButton: TOptionsDoneButton;
    ScoresButton: TOptionsScoresButton;
    CreditsButton: TOptionsCreditsButton;
    MusicEnabledToggle: TOptionsMusicEnabledToggle;
    Track1EnabledToggle: TOptionsTrack1EnabledToggle;
    Track2EnabledToggle: TOptionsTrack2EnabledToggle;
    Track3EnabledToggle: TOptionsTrack3EnabledToggle;
    Track4EnabledToggle: TOptionsTrack4EnabledToggle;
    Track5EnabledToggle: TOptionsTrack5EnabledToggle;
    Track6EnabledToggle: TOptionsTrack6EnabledToggle;
    Track7EnabledToggle: TOptionsTrack7EnabledToggle;
    Track1SelectionToggle: TOptionsTrack1SelectionToggle;
    Track2SelectionToggle: TOptionsTrack2SelectionToggle;
    Track3SelectionToggle: TOptionsTrack3SelectionToggle;
    Track4SelectionToggle: TOptionsTrack4SelectionToggle;
    Track5SelectionToggle: TOptionsTrack5SelectionToggle;
    Track6SelectionToggle: TOptionsTrack6SelectionToggle;
    Track7SelectionToggle: TOptionsTrack7SelectionToggle;
    MidiVolumeSlider: TOptionsMidiVolumeSlider;
    SoundEffectsEnabledToggle: TOptionsSoundEffectsEnabledToggle;
    WaveVolumeSlider: TOptionsWaveVolumeSlider;
    NewsAudioEnabledToggle: TOptionsNewsAudioEnabledToggle;
    AlternateWaveVolumeSlider: TOptionsAlternateWaveVolumeSlider;
    NewsCategory0EnabledToggle: TOptionsNewsCategory0EnabledToggle;
    NewsCategory1EnabledToggle: TOptionsNewsCategory1EnabledToggle;
    NewsCategory2EnabledToggle: TOptionsNewsCategory2EnabledToggle;
    NewsCategory3EnabledToggle: TOptionsNewsCategory3EnabledToggle;
    AutoFinanceDisplayToggle: TOptionsAutoFinanceDisplayToggle;
    AuctionStartPromptToggle: TOptionsAuctionStartPromptToggle;
    ContextHintsEnabledToggle: TOptionsContextHintsEnabledToggle;
    AnimationsEnabledToggle: TOptionsAnimationsEnabledToggle;
    GameSpeedSlider: TOptionsGameSpeedSlider;
    DifficultyLinkedToggle: TOptionsDifficultyLinkedToggle;
    HeaderLabel: SEG24.TTextLabel;
    MusicVolumeLabel: SEG24.TTextLabel;
    WaveVolumeLabel: SEG24.TTextLabel;
    NewsVolumeLabel: SEG24.TTextLabel;
    GameSpeedLabel: SEG24.TTextLabel;
    NewsCategoryLabel: SEG24.TTextLabel;
    OverlayLabel: SEG24.TTextLabel;
    AutomaticActionsLabel: SEG24.TTextLabel;
    OwnershipOverlayToggle: TOptionsOwnershipOverlayToggle;
    DamageOverlayToggle: TOptionsDamageOverlayToggle;
    NoOverlayToggle: TOptionsNoOverlayToggle;
  public
    procedure ShowOptionsWindow;
    procedure CloseOptionsWindow;
    procedure LoadOptionsText;
    procedure InitializeOptionsWindow;
    procedure ReleaseOptionsBitmaps;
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

uses SCHLUSS, BAUMENU, SCHIRM, ENDE, GFX, CREDIT, DATMENU, HIGHSCOR, WASNUN, PAUSE, HELP, ANIM,
  SOUND, DataVal, MAP, WinProcs, WinTypes;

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
  TOptionsCell12 = packed record
    Pad: array[0..7] of Byte;
    Value: TOptionenform;
  end;
var
  Options: TOptionsCell12 absolute MAP.Pad6ED4;
begin
  Options.Value.CloseOptionsWindow;
end;

{ ADDRESS: MAIN 0x000c0163 }
procedure TOptionsDoneButton.Activate;
type
  TOptionsCell12 = packed record
    Pad: array[0..7] of Byte;
    Value: TOptionenform;
  end;
var
  Options: TOptionsCell12 absolute MAP.Pad6ED4;
begin
  Options.Value.CloseOptionsWindow;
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
  HIGHSCOR.Proc8_2579(DATMENU.PBlk8(MAP.G6EE0)^);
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
  CREDIT.ShowCredits(Byte(MAP.G71F2[16]^));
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
    SCHIRM.RedrawMainMap(@PMain12(MAP.P6532)^);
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
  SCHIRM.RedrawMainMap(@PMain12(MAP.P6532)^);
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
  SCHIRM.RedrawMainMap(@PMain12(MAP.P6532)^);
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
  SCHIRM.RedrawMainMap(@PMain12(MAP.P6532)^);
  PMain12(MAP.P6532)^.Image.Refresh;
end;

procedure Proc12_0782;
begin
end;

{ ADDRESS: MAIN 0x000c0782 }
procedure TOptionenform.FormShow;
begin
end;

{ ADDRESS: MAIN 0x000c0789 }
procedure TOptionenform.ShowOptionsWindow;
type
  PControlByte = ^Byte;
  TMusicTrackStateView = packed record
    Pad: array[0..7] of Byte; Enabled: array[0..6] of Byte; Gap: Byte; Selected: Word;
  end;
  TCollapsibleControlCell = packed record Pad: array[0..$FB] of Byte; Value: TControl; Tail: array[0..3] of Byte; end;
var
  Tracks: TMusicTrackStateView absolute MAP.Pad1751;
  CollapsibleControl: TCollapsibleControlCell absolute MAP.TileAnchorB;
  MidiVolume: LongInt absolute MAP.P6330;
  GameSpeed: LongInt absolute DataVal.Pair0096;
begin
  DATEN.Proc2_2970($A);
  { Preserve the native receiver load before passing the control. }
  HELP.CollapseControlHeight(TControl(@PControlByte(CollapsibleControl.Value)^));
  SCHIRM.Proc4_24A0;
  InitializeOptionsWindow;
  MusicEnabledToggle.Selected := DataVal.Pair005A[1];
  Track1EnabledToggle.Selected := Tracks.Enabled[0];
  Track2EnabledToggle.Selected := Tracks.Enabled[1];
  Track3EnabledToggle.Selected := Tracks.Enabled[2];
  Track4EnabledToggle.Selected := Tracks.Enabled[3];
  Track5EnabledToggle.Selected := Tracks.Enabled[4];
  Track6EnabledToggle.Selected := Tracks.Enabled[5];
  Track7EnabledToggle.Selected := Tracks.Enabled[6];
  Track1SelectionToggle.Selected := Ord(Tracks.Selected = 0);
  Track2SelectionToggle.Selected := Ord(Tracks.Selected = 1);
  Track3SelectionToggle.Selected := Ord(Tracks.Selected = 2);
  Track4SelectionToggle.Selected := Ord(Tracks.Selected = 3);
  Track5SelectionToggle.Selected := Ord(Tracks.Selected = 4);
  Track6SelectionToggle.Selected := Ord(Tracks.Selected = 5);
  Track7SelectionToggle.Selected := Ord(Tracks.Selected = 6);
  MidiVolumeSlider.Minimum := 0;
  MidiVolumeSlider.Maximum := $64;
  MidiVolumeSlider.Value := MidiVolume;
  SoundEffectsEnabledToggle.Selected := DataVal.Pair0060[1];
  WaveVolumeSlider.Minimum := 0;
  WaveVolumeSlider.Maximum := $64;
  if DataVal.Pair0060[2] <> 0 then
    WaveVolumeSlider.Value := MAP.P6334
  else
    WaveVolumeSlider.Value := WaveVolumeSlider.Minimum;
  NewsAudioEnabledToggle.Selected := DataVal.Pair0066[0];
  AlternateWaveVolumeSlider.Minimum := 0;
  AlternateWaveVolumeSlider.Maximum := $64;
  AlternateWaveVolumeSlider.Value := MAP.L6338;
  NewsCategory0EnabledToggle.Selected := DataVal.Pair005C[0];
  NewsCategory1EnabledToggle.Selected := DataVal.Pair005C[1];
  NewsCategory2EnabledToggle.Selected := DataVal.Pair005E[0];
  NewsCategory3EnabledToggle.Selected := DataVal.Pair005E[1];
  AutoFinanceDisplayToggle.Selected := DataVal.Pair0060[4];
  AuctionStartPromptToggle.Selected := DataVal.Pair0060[3];
  ContextHintsEnabledToggle.Selected := DataVal.Pair0060[0];
  AnimationsEnabledToggle.Selected := DataVal.Data0000_004E[7];
  GameSpeedSlider.Value := 100 - GameSpeed;
  GameSpeedSlider.Minimum := $50;
  GameSpeedSlider.Maximum := $63;
  DifficultyLinkedToggle.Selected := DataVal.Pair0060[5];
  OwnershipOverlayToggle.Selected := DataVal.Pair0058[0];
  DamageOverlayToggle.Selected := DataVal.Pair0058[1];
  NoOverlayToggle.Selected := Ord((DataVal.Pair0058[0] = 0) and (DataVal.Pair0058[1] = 0));
  bild.Canvas.Draw(0, 0, BackgroundBitmap);
  CloseButton.Enable(Pointer(bild));
  DoneButton.Enable(Pointer(bild));
  ScoresButton.Enable(Pointer(bild));
  CreditsButton.Enable(Pointer(bild));
  MusicEnabledToggle.Enable(Pointer(bild));
  Track1EnabledToggle.Enable(Pointer(bild));
  Track2EnabledToggle.Enable(Pointer(bild));
  Track3EnabledToggle.Enable(Pointer(bild));
  Track4EnabledToggle.Enable(Pointer(bild));
  Track5EnabledToggle.Enable(Pointer(bild));
  Track6EnabledToggle.Enable(Pointer(bild));
  Track7EnabledToggle.Enable(Pointer(bild));
  Track1SelectionToggle.Enable(Pointer(bild));
  Track2SelectionToggle.Enable(Pointer(bild));
  Track3SelectionToggle.Enable(Pointer(bild));
  Track4SelectionToggle.Enable(Pointer(bild));
  Track5SelectionToggle.Enable(Pointer(bild));
  Track6SelectionToggle.Enable(Pointer(bild));
  Track7SelectionToggle.Enable(Pointer(bild));
  MidiVolumeSlider.Enable(Pointer(bild));
  SoundEffectsEnabledToggle.Enable(Pointer(bild));
  WaveVolumeSlider.Enable(Pointer(bild));
  NewsAudioEnabledToggle.Enable(Pointer(bild));
  AlternateWaveVolumeSlider.Enable(Pointer(bild));
  NewsCategory0EnabledToggle.Enable(Pointer(bild));
  NewsCategory1EnabledToggle.Enable(Pointer(bild));
  NewsCategory2EnabledToggle.Enable(Pointer(bild));
  NewsCategory3EnabledToggle.Enable(Pointer(bild));
  AutoFinanceDisplayToggle.Enable(Pointer(bild));
  AuctionStartPromptToggle.Enable(Pointer(bild));
  ContextHintsEnabledToggle.Enable(Pointer(bild));
  AnimationsEnabledToggle.Enable(Pointer(bild));
  GameSpeedSlider.Enable(Pointer(bild));
  DifficultyLinkedToggle.Enable(Pointer(bild));
  OwnershipOverlayToggle.Enable(Pointer(bild));
  DamageOverlayToggle.Enable(Pointer(bild));
  NoOverlayToggle.Enable(Pointer(bild));
  HeaderLabel.Enable(Pointer(bild));
  MusicVolumeLabel.Enable(Pointer(bild));
  WaveVolumeLabel.Enable(Pointer(bild));
  NewsVolumeLabel.Enable(Pointer(bild));
  GameSpeedLabel.Enable(Pointer(bild));
  NewsCategoryLabel.Enable(Pointer(bild));
  OverlayLabel.Enable(Pointer(bild));
  AutomaticActionsLabel.Enable(Pointer(bild));
  Show;
end;

procedure Proc12_0E79;
begin
end;

{ ADDRESS: MAIN 0x000c0e79 }
procedure TOptionenform.FormHide;
begin
end;

{ ADDRESS: MAIN 0x000c0e80 }
procedure TOptionenform.CloseOptionsWindow;
begin
  Hide;
  DATEN.Proc2_29CC;
  DATEN.Proc2_2ADE(2);
  ReleaseOptionsBitmaps;
  SCHIRM.Proc4_24B7;
  TForm(MAP.P6532).SetFocus;
  Close;
end;

{ ADDRESS: MAIN 0x000c0ed0 }
procedure TOptionenform.LoadOptionsText;
{$I-}
type
  PPath = ^string;
var
  OptionsFile: System.Text;
  CaptionText: string;
begin
  System.Assign(OptionsFile, PPath(@MAP.AuktionTxt)^ + 'Optionen.txt');
  System.Reset(OptionsFile);
  System.ReadLn(OptionsFile, CaptionText);
  HeaderLabel.Text := CaptionText;
  System.ReadLn(OptionsFile, CaptionText);
  MusicEnabledToggle.Text := CaptionText;
  System.ReadLn(OptionsFile, CaptionText);
  MusicVolumeLabel.Text := CaptionText;
  System.ReadLn(OptionsFile, CaptionText);
  SoundEffectsEnabledToggle.Text := CaptionText;
  System.ReadLn(OptionsFile, CaptionText);
  WaveVolumeLabel.Text := CaptionText;
  System.ReadLn(OptionsFile, CaptionText);
  NewsAudioEnabledToggle.Text := CaptionText;
  System.ReadLn(OptionsFile, CaptionText);
  NewsVolumeLabel.Text := CaptionText;
  System.ReadLn(OptionsFile, CaptionText);
  GameSpeedLabel.Text := CaptionText;
  System.ReadLn(OptionsFile, CaptionText);
  NewsCategoryLabel.Text := CaptionText;
  System.ReadLn(OptionsFile, CaptionText);
  NewsCategory0EnabledToggle.Text := CaptionText;
  System.ReadLn(OptionsFile, CaptionText);
  NewsCategory1EnabledToggle.Text := CaptionText;
  System.ReadLn(OptionsFile, CaptionText);
  NewsCategory2EnabledToggle.Text := CaptionText;
  System.ReadLn(OptionsFile, CaptionText);
  NewsCategory3EnabledToggle.Text := CaptionText;
  System.ReadLn(OptionsFile, CaptionText);
  OverlayLabel.Text := CaptionText;
  System.ReadLn(OptionsFile, CaptionText);
  OwnershipOverlayToggle.Text := CaptionText;
  System.ReadLn(OptionsFile, CaptionText);
  DamageOverlayToggle.Text := CaptionText;
  System.ReadLn(OptionsFile, CaptionText);
  NoOverlayToggle.Text := CaptionText;
  System.ReadLn(OptionsFile, CaptionText);
  AutomaticActionsLabel.Text := CaptionText;
  System.ReadLn(OptionsFile, CaptionText);
  AutoFinanceDisplayToggle.Text := CaptionText;
  System.ReadLn(OptionsFile, CaptionText);
  AuctionStartPromptToggle.Text := CaptionText;
  System.ReadLn(OptionsFile, CaptionText);
  ContextHintsEnabledToggle.Text := CaptionText;
  System.ReadLn(OptionsFile, CaptionText);
  AnimationsEnabledToggle.Text := CaptionText;
  System.ReadLn(OptionsFile, CaptionText);
  DifficultyLinkedToggle.Text := CaptionText;
  System.ReadLn(OptionsFile, CaptionText);
  DoneButton.Text := CaptionText;
  System.ReadLn(OptionsFile, CaptionText);
  ScoresButton.Text := CaptionText;
  System.ReadLn(OptionsFile, CaptionText);
  CreditsButton.Text := CaptionText;
  System.Close(OptionsFile);
end;
{$I+}

{ ADDRESS: MAIN 0x000c14f1 }
procedure TOptionenform.InitializeOptionsWindow;
type PPath = ^string;
begin
  BackgroundBitmap := Graphics.TBitmap.Create;
  ToggleBitmap := Graphics.TBitmap.Create;
  ToggleSelectedBitmap := Graphics.TBitmap.Create;
  SelectionBitmap := Graphics.TBitmap.Create;
  SelectedSelectionBitmap := Graphics.TBitmap.Create;
  ButtonBitmap := Graphics.TBitmap.Create;
  ButtonPressedBitmap := Graphics.TBitmap.Create;
  SmallButtonBitmap := Graphics.TBitmap.Create;
  SmallButtonPressedBitmap := Graphics.TBitmap.Create;
  SliderDecreaseBitmap := Graphics.TBitmap.Create;
  SliderDecreasePressedBitmap := Graphics.TBitmap.Create;
  SliderIncreaseBitmap := Graphics.TBitmap.Create;
  SliderIncreasePressedBitmap := Graphics.TBitmap.Create;
  SliderThumbBitmap := Graphics.TBitmap.Create;
  SliderTrackBitmap := Graphics.TBitmap.Create;
  BackgroundBitmap.LoadFromFile(PPath(@MAP.G4F98)^ + 'optionen.bmp');
  ToggleBitmap.LoadFromFile(PPath(@MAP.G4F98)^ + 'optch.bmp');
  ToggleSelectedBitmap.LoadFromFile(PPath(@MAP.G4F98)^ + 'optchpr.bmp');
  SelectionBitmap.LoadFromFile(PPath(@MAP.G4F98)^ + 'optra.bmp');
  SelectedSelectionBitmap.LoadFromFile(PPath(@MAP.G4F98)^ + 'optrapr.bmp');
  ButtonBitmap.LoadFromFile(PPath(@MAP.G4F98)^ + 'optkn.bmp');
  ButtonPressedBitmap.LoadFromFile(PPath(@MAP.G4F98)^ + 'optknpr.bmp');
  SmallButtonBitmap.LoadFromFile(PPath(@MAP.G4F98)^ + 'opttop.bmp');
  SmallButtonPressedBitmap.LoadFromFile(PPath(@MAP.G4F98)^ + 'opttoppr.bmp');
  SliderDecreaseBitmap.LoadFromFile(PPath(@MAP.G4F98)^ + 'optli.bmp');
  SliderDecreasePressedBitmap.LoadFromFile(PPath(@MAP.G4F98)^ + 'optlipr.bmp');
  SliderIncreaseBitmap.LoadFromFile(PPath(@MAP.G4F98)^ + 'optre.bmp');
  SliderIncreasePressedBitmap.LoadFromFile(PPath(@MAP.G4F98)^ + 'optrepr.bmp');
  SliderThumbBitmap.LoadFromFile(PPath(@MAP.G4F98)^ + 'optscrol.bmp');
  SliderTrackBitmap.LoadFromFile(PPath(@MAP.G4F98)^ + 'optpanel.bmp');
  DataVal.PNativeOptionsCloseButton(@CloseButton)^.Initialize(
    @MAP.ShutdownObjects, @MAP.ShutdownObjects[1], '', 9, 0, 0, $10, $10);
  DataVal.PNativeOptionsDoneButton(@DoneButton)^.Initialize(
    @ButtonBitmap, @ButtonPressedBitmap, '', 9, $B3, $158, $96, $16);
  DataVal.PNativeOptionsScoresButton(@ScoresButton)^.Initialize(
    @SmallButtonBitmap, @SmallButtonPressedBitmap, '', 9, $B3, $13E, $46, $16);
  DataVal.PNativeOptionsCreditsButton(@CreditsButton)^.Initialize(
    @SmallButtonBitmap, @SmallButtonPressedBitmap, '', 9, $103, $13E, $46, $16);
  DataVal.PNativeOptionsMusicEnabledToggle(@MusicEnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $C, $18, $7A, $10);
  DataVal.PNativeOptionsTrack1EnabledToggle(@Track1EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, 'Anotrian', 0, 9, $C, $2C, $7A, $10);
  DataVal.PNativeOptionsTrack2EnabledToggle(@Track2EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, 'Dub''o''What?', 0, 9, $C, $3E, $7A, $10);
  DataVal.PNativeOptionsTrack3EnabledToggle(@Track3EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, 'Floatin''', 0, 9, $C, $50, $7A, $10);
  DataVal.PNativeOptionsTrack4EnabledToggle(@Track4EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, 'Samba do...', 0, 9, $C, $62, $7A, $10);
  DataVal.PNativeOptionsTrack5EnabledToggle(@Track5EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, 'Ukanchi', 0, 9, $C, $74, $7A, $10);
  DataVal.PNativeOptionsTrack6EnabledToggle(@Track6EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, 'Cuban Memories', 0, 9, $C, $86, $7A, $10);
  DataVal.PNativeOptionsTrack7EnabledToggle(@Track7EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, 'Holiday Island', 0, 9, $C, $98, $7A, $10);
  DataVal.PNativeOptionsTrack1SelectionToggle(@Track1SelectionToggle)^.Initialize(
    @SelectionBitmap, @SelectedSelectionBitmap, '', 0, 9, $92, $2C, $10, $10);
  DataVal.PNativeOptionsTrack2SelectionToggle(@Track2SelectionToggle)^.Initialize(
    @SelectionBitmap, @SelectedSelectionBitmap, '', 0, 9, $92, $3E, $10, $10);
  DataVal.PNativeOptionsTrack3SelectionToggle(@Track3SelectionToggle)^.Initialize(
    @SelectionBitmap, @SelectedSelectionBitmap, '', 0, 9, $92, $50, $10, $10);
  DataVal.PNativeOptionsTrack4SelectionToggle(@Track4SelectionToggle)^.Initialize(
    @SelectionBitmap, @SelectedSelectionBitmap, '', 0, 9, $92, $62, $10, $10);
  DataVal.PNativeOptionsTrack5SelectionToggle(@Track5SelectionToggle)^.Initialize(
    @SelectionBitmap, @SelectedSelectionBitmap, '', 0, 9, $92, $74, $10, $10);
  DataVal.PNativeOptionsTrack6SelectionToggle(@Track6SelectionToggle)^.Initialize(
    @SelectionBitmap, @SelectedSelectionBitmap, '', 0, 9, $92, $86, $10, $10);
  DataVal.PNativeOptionsTrack7SelectionToggle(@Track7SelectionToggle)^.Initialize(
    @SelectionBitmap, @SelectedSelectionBitmap, '', 0, 9, $92, $98, $10, $10);
  DataVal.PNativeOptionsMidiVolumeSlider(@MidiVolumeSlider)^.Initialize(
    @SliderDecreaseBitmap, @SliderIncreaseBitmap, @SliderDecreasePressedBitmap, @SliderIncreasePressedBitmap,
    @SliderThumbBitmap, @SliderTrackBitmap, $C, $BE, $97, $10);
  DataVal.PNativeOptionsSoundEffectsEnabledToggle(@SoundEffectsEnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $C, $D7, $7A, $10);
  DataVal.PNativeOptionsWaveVolumeSlider(@WaveVolumeSlider)^.Initialize(
    @SliderDecreaseBitmap, @SliderIncreaseBitmap, @SliderDecreasePressedBitmap, @SliderIncreasePressedBitmap,
    @SliderThumbBitmap, @SliderTrackBitmap, $C, $FB, $97, $10);
  DataVal.PNativeOptionsNewsAudioEnabledToggle(@NewsAudioEnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $C, $113, $7A, $10);
  DataVal.PNativeOptionsAlternateWaveVolumeSlider(@AlternateWaveVolumeSlider)^.Initialize(
    @SliderDecreaseBitmap, @SliderIncreaseBitmap, @SliderDecreasePressedBitmap, @SliderIncreasePressedBitmap,
    @SliderThumbBitmap, @SliderTrackBitmap, $C, $137, $97, $10);
  DataVal.PNativeOptionsNewsCategory0EnabledToggle(@NewsCategory0EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $B3, $2A, $7A, $10);
  DataVal.PNativeOptionsNewsCategory1EnabledToggle(@NewsCategory1EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $B3, $3C, $7A, $10);
  DataVal.PNativeOptionsNewsCategory2EnabledToggle(@NewsCategory2EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $B3, $4E, $7A, $10);
  DataVal.PNativeOptionsNewsCategory3EnabledToggle(@NewsCategory3EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $B3, $60, $7A, $10);
  DataVal.PNativeOptionsAutoFinanceDisplayToggle(@AutoFinanceDisplayToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $B3, $D9, $7A, $10);
  DataVal.PNativeOptionsAuctionStartPromptToggle(@AuctionStartPromptToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $B3, $EB, $7A, $10);
  DataVal.PNativeOptionsContextHintsEnabledToggle(@ContextHintsEnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $B3, $FD, $7A, $10);
  DataVal.PNativeOptionsAnimationsEnabledToggle(@AnimationsEnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $B3, $10F, $7A, $10);
  DataVal.PNativeOptionsGameSpeedSlider(@GameSpeedSlider)^.Initialize(
    @SliderDecreaseBitmap, @SliderIncreaseBitmap, @SliderDecreasePressedBitmap, @SliderIncreasePressedBitmap,
    @SliderThumbBitmap, @SliderTrackBitmap, $C, $161, $97, $10);
  DataVal.PNativeOptionsDifficultyLinkedToggle(@DifficultyLinkedToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $B3, $127, $7A, $10);
  DataVal.PNativeOptionsOwnershipOverlayToggle(@OwnershipOverlayToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $B3, $8B, $7A, $10);
  DataVal.PNativeOptionsDamageOverlayToggle(@DamageOverlayToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $B3, $9D, $7A, $10);
  DataVal.PNativeOptionsNoOverlayToggle(@NoOverlayToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $B3, $AF, $7A, $10);
  DataVal.PNativeTextLabel(@HeaderLabel)^.Initialize('', 1, 1, $10, 0, $146, $10);
  DataVal.PNativeTextLabel(@MusicVolumeLabel)^.Initialize('', 0, 9, $18, $AC, $96, $10);
  DataVal.PNativeTextLabel(@WaveVolumeLabel)^.Initialize('', 0, 9, $18, $E9, $96, $10);
  DataVal.PNativeTextLabel(@NewsVolumeLabel)^.Initialize('', 0, 9, $18, $125, $96, $10);
  DataVal.PNativeTextLabel(@GameSpeedLabel)^.Initialize('', 0, 9, $18, $14F, $96, $10);
  DataVal.PNativeTextLabel(@NewsCategoryLabel)^.Initialize('', 0, 9, $B3, $17, $96, $10);
  DataVal.PNativeTextLabel(@OverlayLabel)^.Initialize('', 0, 9, $B3, $78, $96, $10);
  DataVal.PNativeTextLabel(@AutomaticActionsLabel)^.Initialize('', 0, 9, $B3, $C6, $96, $10);
  Height := $179;
  Width := $156;
  bild.Height := $179;
  bild.Width := $156;
  bild.Top := 0;
  bild.Left := 0;
  Top := 0;
  Left := (Integer(MAP.W54FC) - Width) div 2;
  LoadOptionsText;
end;

{ ADDRESS: MAIN 0x000c231c }
procedure TOptionenform.ReleaseOptionsBitmaps;
begin
  BackgroundBitmap.Free;
  SmallButtonBitmap.Free;
  SmallButtonPressedBitmap.Free;
  ToggleBitmap.Free;
  ToggleSelectedBitmap.Free;
  SelectionBitmap.Free;
  SelectedSelectionBitmap.Free;
  ButtonBitmap.Free;
  ButtonPressedBitmap.Free;
  SliderDecreaseBitmap.Free;
  SliderDecreasePressedBitmap.Free;
  SliderIncreaseBitmap.Free;
  SliderIncreasePressedBitmap.Free;
  SliderThumbBitmap.Free;
  SliderTrackBitmap.Free;
end;

procedure Proc12_2404;
begin
end;

{ ADDRESS: MAIN 0x000c2404 }
procedure TOptionenform.bildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  Drag.Active := 0;
  if
    CloseButton.HandleMouseDown(X, Y, Pointer(bild)) or
    DoneButton.HandleMouseDown(X, Y, Pointer(bild)) or
    ScoresButton.HandleMouseDown(X, Y, Pointer(bild)) or
      CreditsButton.HandleMouseDown(X, Y, Pointer(bild)) or
    Boolean(SEG24.ToggleSelectionAtPoint(X, Y, Pointer(bild), MusicEnabledToggle)) or
    Boolean(SEG24.ToggleSelectionAtPoint(X, Y, Pointer(bild), Track1EnabledToggle)) or
        Boolean(SEG24.ToggleSelectionAtPoint(X, Y, Pointer(bild), Track2EnabledToggle)) or
    Boolean(SEG24.ToggleSelectionAtPoint(X, Y, Pointer(bild), Track3EnabledToggle)) or
    Boolean(SEG24.ToggleSelectionAtPoint(X, Y, Pointer(bild), Track4EnabledToggle)) or
        Boolean(SEG24.ToggleSelectionAtPoint(X, Y, Pointer(bild), Track5EnabledToggle)) or
    Boolean(SEG24.ToggleSelectionAtPoint(X, Y, Pointer(bild), Track6EnabledToggle)) or
    Boolean(SEG24.ToggleSelectionAtPoint(X, Y, Pointer(bild), Track7EnabledToggle)) or
        SEG24.SelectBitmapToggleAtPoint(X, Y, Pointer(bild), Track1SelectionToggle) or
    SEG24.SelectBitmapToggleAtPoint(X, Y, Pointer(bild), Track2SelectionToggle) or
    SEG24.SelectBitmapToggleAtPoint(X, Y, Pointer(bild), Track3SelectionToggle) or
        SEG24.SelectBitmapToggleAtPoint(X, Y, Pointer(bild), Track4SelectionToggle) or
    SEG24.SelectBitmapToggleAtPoint(X, Y, Pointer(bild), Track5SelectionToggle) or
    SEG24.SelectBitmapToggleAtPoint(X, Y, Pointer(bild), Track6SelectionToggle) or
        SEG24.SelectBitmapToggleAtPoint(X, Y, Pointer(bild), Track7SelectionToggle) or
    SEG24.HandleSliderMouseDown(X, Y, Pointer(bild), MidiVolumeSlider) or
    Boolean(SEG24.ToggleSelectionAtPoint(X, Y, Pointer(bild), SoundEffectsEnabledToggle)) or
        SEG24.HandleSliderMouseDown(X, Y, Pointer(bild), WaveVolumeSlider) or
    Boolean(SEG24.ToggleSelectionAtPoint(X, Y, Pointer(bild), NewsAudioEnabledToggle)) or
    SEG24.HandleSliderMouseDown(X, Y, Pointer(bild), AlternateWaveVolumeSlider) or
        Boolean(SEG24.ToggleSelectionAtPoint(X, Y, Pointer(bild), NewsCategory0EnabledToggle)) or
    Boolean(SEG24.ToggleSelectionAtPoint(X, Y, Pointer(bild), NewsCategory1EnabledToggle)) or
    Boolean(SEG24.ToggleSelectionAtPoint(X, Y, Pointer(bild), NewsCategory2EnabledToggle)) or
        Boolean(SEG24.ToggleSelectionAtPoint(X, Y, Pointer(bild), NewsCategory3EnabledToggle)) or
    Boolean(SEG24.ToggleSelectionAtPoint(X, Y, Pointer(bild), AutoFinanceDisplayToggle)) or
    Boolean(SEG24.ToggleSelectionAtPoint(X, Y, Pointer(bild), AuctionStartPromptToggle)) or
        Boolean(SEG24.ToggleSelectionAtPoint(X, Y, Pointer(bild), ContextHintsEnabledToggle)) or
    Boolean(SEG24.ToggleSelectionAtPoint(X, Y, Pointer(bild), AnimationsEnabledToggle)) or
    SEG24.HandleSliderMouseDown(X, Y, Pointer(bild), GameSpeedSlider) or
        Boolean(SEG24.ToggleSelectionAtPoint(X, Y, Pointer(bild), DifficultyLinkedToggle)) or
    SEG24.SelectBitmapToggleAtPoint(X, Y, Pointer(bild), OwnershipOverlayToggle) or
    SEG24.SelectBitmapToggleAtPoint(X, Y, Pointer(bild), DamageOverlayToggle) or
        SEG24.SelectBitmapToggleAtPoint(X, Y, Pointer(bild), NoOverlayToggle)
  then
    bild.Refresh
  else if (X >= 16) and (X <= Width) and (Y >= 0) and (Y < 16) then begin
    Drag.Active := 1;
    GetCursorPos(PPoint(@Drag.OriginX)^);
    Drag.OriginX := Drag.OriginX - Left;
    Drag.OriginY := Drag.OriginY - Top;
    if Drag.Latched = 0 then begin
      Drag.SavedHeight := Height;
      Height := $10;
    end;
    Drag.Latched := Ord(ssDouble in Shift);
  end;
end;

procedure Proc12_29F0;
begin
end;

{ ADDRESS: MAIN 0x000c29f0 }
procedure TOptionenform.bildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if
    SEG24.HandleSliderMouseMove(X, Y, Pointer(bild), MidiVolumeSlider) or
    SEG24.HandleSliderMouseMove(X, Y, Pointer(bild), WaveVolumeSlider) or
      SEG24.HandleSliderMouseMove(X, Y, Pointer(bild), AlternateWaveVolumeSlider) or
    SEG24.HandleSliderMouseMove(X, Y, Pointer(bild), GameSpeedSlider)
  then
    bild.Refresh
  else if Drag.Active <> 0 then
    if ssLeft in Shift then begin
      GetCursorPos(PPoint(@Drag.CurrentX)^);
      Left := GFX.MinInt32(Integer(MAP.W54FC) - Width,
        GFX.MaxInt32(0, Drag.CurrentX - Drag.OriginX));
      Top := GFX.MinInt32(Integer(MAP.W54FE) - Height,
        GFX.MaxInt32(0, Drag.CurrentY - Drag.OriginY));
    end;
end;

procedure Proc12_2B17;
begin
end;

{ ADDRESS: MAIN 0x000c2b17 }
procedure TOptionenform.bildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if
    CloseButton.HandleMouseUp(X, Y, Pointer(bild)) or
    DoneButton.HandleMouseUp(X, Y, Pointer(bild)) or
    ScoresButton.HandleMouseUp(X, Y, Pointer(bild)) or
      CreditsButton.HandleMouseUp(X, Y, Pointer(bild)) or
    SEG24.HandleSliderMouseUp(X, Y, Pointer(bild), MidiVolumeSlider) or
    SEG24.HandleSliderMouseUp(X, Y, Pointer(bild), WaveVolumeSlider) or
      SEG24.HandleSliderMouseUp(X, Y, Pointer(bild), AlternateWaveVolumeSlider) or
    SEG24.HandleSliderMouseUp(X, Y, Pointer(bild), GameSpeedSlider)
  then
    bild.Refresh
  else if (Drag.Active <> 0) and (Drag.Latched = 0) then
    Height := Drag.SavedHeight;
end;

procedure Proc12_2C72;
begin
end;

{ ADDRESS: MAIN 0x000c2c72 }
procedure TOptionenform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      $1B, $0D: CloseButton.Activate;
      $20: CreditsButton.Activate;
      $54: ScoresButton.Activate;
      $4D: SEG24.ToggleBitmapSelection(Pointer(bild), MusicEnabledToggle);
      $31: SEG24.ToggleBitmapSelection(Pointer(bild), Track1EnabledToggle);
      $32: SEG24.ToggleBitmapSelection(Pointer(bild), Track2EnabledToggle);
      $33: SEG24.ToggleBitmapSelection(Pointer(bild), Track3EnabledToggle);
      $34: SEG24.ToggleBitmapSelection(Pointer(bild), Track4EnabledToggle);
      $35: SEG24.ToggleBitmapSelection(Pointer(bild), Track5EnabledToggle);
      $36: SEG24.ToggleBitmapSelection(Pointer(bild), Track6EnabledToggle);
      $37: SEG24.ToggleBitmapSelection(Pointer(bild), Track7EnabledToggle);
      $61: SEG24.SelectBitmapToggle(Pointer(bild), Track1SelectionToggle);
      $62: SEG24.SelectBitmapToggle(Pointer(bild), Track2SelectionToggle);
      $63: SEG24.SelectBitmapToggle(Pointer(bild), Track3SelectionToggle);
      $64: SEG24.SelectBitmapToggle(Pointer(bild), Track4SelectionToggle);
      $65: SEG24.SelectBitmapToggle(Pointer(bild), Track5SelectionToggle);
      $66: SEG24.SelectBitmapToggle(Pointer(bild), Track6SelectionToggle);
      $67: SEG24.SelectBitmapToggle(Pointer(bild), Track7SelectionToggle);
      $25: begin
        MidiVolumeSlider.Value := GFX.MaxInt32(MidiVolumeSlider.Value - 1, MidiVolumeSlider.Minimum);
        MidiVolumeSlider.Activate;
        MidiVolumeSlider.Draw(Pointer(bild));
      end;
      $27: begin
        MidiVolumeSlider.Value := GFX.MinInt32(MidiVolumeSlider.Value + 1, MidiVolumeSlider.Maximum);
        MidiVolumeSlider.Activate;
        MidiVolumeSlider.Draw(Pointer(bild));
      end;
      $47: SEG24.ToggleBitmapSelection(Pointer(bild), SoundEffectsEnabledToggle);
      $53: SEG24.ToggleBitmapSelection(Pointer(bild), NewsAudioEnabledToggle);
      $70: SEG24.ToggleBitmapSelection(Pointer(bild), NewsCategory0EnabledToggle);
      $71: SEG24.ToggleBitmapSelection(Pointer(bild), NewsCategory1EnabledToggle);
      $72: SEG24.ToggleBitmapSelection(Pointer(bild), NewsCategory2EnabledToggle);
      $73: SEG24.ToggleBitmapSelection(Pointer(bild), NewsCategory3EnabledToggle);
      $74: SEG24.SelectBitmapToggle(Pointer(bild), OwnershipOverlayToggle);
      $75: SEG24.SelectBitmapToggle(Pointer(bild), DamageOverlayToggle);
      $76: SEG24.SelectBitmapToggle(Pointer(bild), NoOverlayToggle);
      $78: SEG24.ToggleBitmapSelection(Pointer(bild), AutoFinanceDisplayToggle);
      $79: SEG24.ToggleBitmapSelection(Pointer(bild), AuctionStartPromptToggle);
      $7A: SEG24.ToggleBitmapSelection(Pointer(bild), ContextHintsEnabledToggle);
      $7B: SEG24.ToggleBitmapSelection(Pointer(bild), AnimationsEnabledToggle);
      $BD, $6D: begin
        GameSpeedSlider.Value := GFX.MaxInt32(GameSpeedSlider.Value - 1, GameSpeedSlider.Minimum);
        GameSpeedSlider.Activate;
        GameSpeedSlider.Draw(Pointer(bild));
      end;
      $BB, $6B: begin
        GameSpeedSlider.Value := GFX.MinInt32(GameSpeedSlider.Value + 1, GameSpeedSlider.Maximum);
        GameSpeedSlider.Activate;
        GameSpeedSlider.Draw(Pointer(bild));
      end;
      $4B: SEG24.ToggleBitmapSelection(Pointer(bild), DifficultyLinkedToggle);
    end
  else if Shift = [ssCtrl] then
    case Key of
      $25: begin
        WaveVolumeSlider.Value := GFX.MaxInt32(WaveVolumeSlider.Value - 1, WaveVolumeSlider.Minimum);
        WaveVolumeSlider.Activate;
        WaveVolumeSlider.Draw(Pointer(bild));
      end;
      $27: begin
        WaveVolumeSlider.Value := GFX.MinInt32(WaveVolumeSlider.Value + 1, WaveVolumeSlider.Maximum);
        WaveVolumeSlider.Activate;
        WaveVolumeSlider.Draw(Pointer(bild));
      end;
    end
  else if Shift = [ssAlt] then
    case Key of
      $25: begin
        AlternateWaveVolumeSlider.Value := GFX.MaxInt32(AlternateWaveVolumeSlider.Value - 1,
          AlternateWaveVolumeSlider.Minimum);
        AlternateWaveVolumeSlider.Activate;
        AlternateWaveVolumeSlider.Draw(Pointer(bild));
      end;
      $27: begin
        AlternateWaveVolumeSlider.Value := GFX.MinInt32(AlternateWaveVolumeSlider.Value + 1,
          AlternateWaveVolumeSlider.Maximum);
        AlternateWaveVolumeSlider.Activate;
        AlternateWaveVolumeSlider.Draw(Pointer(bild));
      end;
      $73: begin
        Key := $00FF;
        CloseButton.Activate;
      end;
    end;
  bild.Refresh;
end;

procedure Proc12_33CB;
begin
end;

{ ADDRESS: MAIN 0x000c33cb }
procedure TOptionenform.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;
end.
