unit Optionen;
{ Reconstructed Pascal unit for German code segment 12 (13272 bytes).
  Role: form TOptionenform (component count 1).
  Native RTTI and form streams preserve published class members.
  Source ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses MPlayer, ExtCtrls, Graphics, Controls, Forms, Classes, DATEN, UIBASE;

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
  TOptionsNewsVolumeSlider = object(DATEN.TSliderCallbacks)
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
  TControlDispatchView = object
    TopLowByte, TopHighByte, LeftLowByte, LeftHighByte: Byte;
    WidthLowByte, WidthHighByte, HeightLowByte, HeightHighByte, Enabled: Byte;
    procedure Activate; virtual;
    procedure Enable(Image: Pointer); virtual;
    { Enable and Draw take one Pointer; Disable takes two.
      The reserved RestoreBackground lane retains its unresolved zero-argument signature. }
    procedure Disable(Image, Background: Pointer); virtual;
    procedure Draw(Image: Pointer); virtual;
    procedure ReservedRestoreBackgroundSlot; virtual;
    function HandleMouseDown(PointerX, PointerY: Word; Image: Pointer): Boolean; virtual;
    function HandleMouseUp(PointerX, PointerY: Word; Image: Pointer): Boolean; virtual;
  end;
  PControlDispatchView = ^TControlDispatchView;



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
    NewsVolumeSlider: TOptionsNewsVolumeSlider;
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
    HeaderLabel: UIBASE.TTextLabel;
    MusicVolumeLabel: UIBASE.TTextLabel;
    WaveVolumeLabel: UIBASE.TTextLabel;
    NewsVolumeLabel: UIBASE.TTextLabel;
    GameSpeedLabel: UIBASE.TTextLabel;
    NewsCategoryLabel: UIBASE.TTextLabel;
    OverlayLabel: UIBASE.TTextLabel;
    AutomaticActionsLabel: UIBASE.TTextLabel;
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

{$I OPTIONEN.INC}

implementation

{$IFDEF ENGLISH}
uses WINPROCS, WINTYPES, SESSION, HELP, MIDIPLAY, BAUMENU, SCHIRM, ENDE, WASNUN, PAUSE, GFX,
  DATMENU, WAVEFX, HIGHSCOR, SCHLUSS, CREDIT, ANIM, SOUND, MAP;
{$ELSE}
uses WinProcs, WinTypes, BAUMENU, SCHIRM, ENDE, GFX, DATMENU, HIGHSCOR, SCHLUSS, CREDIT, WASNUN,
  PAUSE, HELP, ANIM, SOUND, MAP;
{$ENDIF}

procedure TControlDispatchView.Activate;
begin
end;

procedure TControlDispatchView.Enable;
begin
end;

procedure TControlDispatchView.Disable;
begin
end;

procedure TControlDispatchView.ReservedRestoreBackgroundSlot;
begin
end;

procedure TControlDispatchView.Draw(Image: Pointer);
begin
end;

function TControlDispatchView.HandleMouseDown(PointerX, PointerY: Word; Image: Pointer): Boolean;
begin
  HandleMouseDown := False;
end;

function TControlDispatchView.HandleMouseUp(PointerX, PointerY: Word; Image: Pointer): Boolean;
begin
  HandleMouseUp := False;
end;

{ ADDRESS: MAIN 0x000c0151 }
procedure TOptionsCloseButton.Activate;
type
  TOptionsFormSlotView = packed record
    Pad: array[0..7] of Byte;
    Value: TOptionenform;
  end;
var
  Options: TOptionsFormSlotView absolute MAP.MapFileCacheAndOptionsStorage;
begin
  Options.Value.CloseOptionsWindow;
end;

{ ADDRESS: MAIN 0x000c0163 }
procedure TOptionsDoneButton.Activate;
type
  TOptionsFormSlotView = packed record
    Pad: array[0..7] of Byte;
    Value: TOptionenform;
  end;
var
  Options: TOptionsFormSlotView absolute MAP.MapFileCacheAndOptionsStorage;
begin
  Options.Value.CloseOptionsWindow;
end;

{ ADDRESS: MAIN 0x000c0175 }
procedure TOptionsScoresButton.Activate;
type
  TOptionsControlSlotView = packed record
    Pad: array[0..7] of Byte;
    Root: TControl;
  end;
var
  SourceControl: TControl absolute MAP.HighscoreFormPtr;
  Options: TOptionsControlSlotView absolute MAP.MapFileCacheAndOptionsStorage;
begin
  HIGHSCOR.ShowHighScoreWindow(DATMENU.PScoreBitmapView(MAP.HighscoreFormPtr)^);
  DATMENU.PScoreBitmapView(MAP.HighscoreFormPtr)^.ReturnToOptions := 1;
  SourceControl.Enabled := True;
  Options.Root.Enabled := False;
end;

{ ADDRESS: MAIN 0x000c01ab }
procedure TOptionsCreditsButton.Activate;
var
  Credits: array[0..17] of TCreditform absolute MAP.MapWorkspacePointers;
begin
  Credits[MAP.CreditWindowSlot] := TCreditform.Create(Application);
  CREDIT.ShowCredits(Byte(MAP.MapWorkspacePointers[MAP.CreditWindowSlot]^));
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
procedure UpdateMusicTrackEnabled(TrackNumber: Word; var Enabled: Byte);
type
  TMusicTrackFlagsView = packed record
    Pad: array[0..7] of Byte;
    TrackEnabled: array[0..6] of Byte;
    Gap: Byte;
    SelectedTrackIndex: Word;
  end;
var
  Tracks: TMusicTrackFlagsView absolute MAP.EndingMusicStateView;
begin
  if TrackNumber - 1 = Tracks.SelectedTrackIndex then
    Enabled := 1
  else
    Tracks.TrackEnabled[TrackNumber - 1] := Enabled;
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
procedure SelectMusicTrack(TrackNumber: Word; var Selected: Byte);
type
  TMusicTrackFlagsView = packed record
    Pad: array[0..7] of Byte;
    TrackEnabled: array[0..6] of Byte;
    Gap: Byte;
    SelectedTrackIndex: Word;
  end;
  POptionsWidgetView = ^TOptionsWidgetView;
  TOptionsWidgetView = packed record
    Pad0: array[0..$17B] of Byte;
    OptionsImagePtr: LongInt;
    Pad180: array[0..$D5F] of Byte;
    TrackToggles: array[0..6] of packed array[0..$117] of Byte;
  end;
  TOptionsFormSlotView = packed record Pad: array[0..7] of Byte; Value: POptionsWidgetView; end;
  PBackgroundMusicPlayerView = ^TBackgroundMusicPlayerView;
  TBackgroundMusicPlayerView = packed record Pad: array[0..$187] of Byte; Player: TMediaPlayer; end;
  TTrackFilename = string[12];
  TTrackFilenames = array[0..6] of TTrackFilename;
  TTrackFilenameDataView = packed record Pad3000: array[0..$1D5] of Byte; Names: TTrackFilenames; end;
var
  Tracks: TMusicTrackFlagsView absolute MAP.EndingMusicStateView;
  Options: TOptionsFormSlotView absolute MAP.MapFileCacheAndOptionsStorage;
  Music: PBackgroundMusicPlayerView absolute MAP.BackgroundFormPtr;
  { Logical $31d6..$3231 is seven 13-byte rows in adjacent DATAVAL chunks. }
  TrackData: TTrackFilenameDataView absolute SCHLUSS.Data3000;
begin
  if Tracks.TrackEnabled[TrackNumber - 1] <> 0 then
  begin
    with Options.Value^ do
    begin
      if TrackNumber <> 1 then UIBASE.PBitmapToggle(@TrackToggles[0])^.ClearSelection(Pointer(OptionsImagePtr));
      if TrackNumber <> 2 then UIBASE.PBitmapToggle(@TrackToggles[1])^.ClearSelection(Pointer(OptionsImagePtr));
      if TrackNumber <> 3 then UIBASE.PBitmapToggle(@TrackToggles[2])^.ClearSelection(Pointer(OptionsImagePtr));
      if TrackNumber <> 4 then UIBASE.PBitmapToggle(@TrackToggles[3])^.ClearSelection(Pointer(OptionsImagePtr));
      if TrackNumber <> 5 then UIBASE.PBitmapToggle(@TrackToggles[4])^.ClearSelection(Pointer(OptionsImagePtr));
      if TrackNumber <> 6 then UIBASE.PBitmapToggle(@TrackToggles[5])^.ClearSelection(Pointer(OptionsImagePtr));
      if TrackNumber <> 7 then UIBASE.PBitmapToggle(@TrackToggles[6])^.ClearSelection(Pointer(OptionsImagePtr));
    end;
    if DATEN.MusicOptionBytes[1] <> 0 then
    begin
      Music^.Player.Stop;
      Music^.Player.Eject;
      Music^.Player.Close;
    end;
    Tracks.SelectedTrackIndex := TrackNumber - 1;
    Music^.Player.FileName := MAP.MusicDirectoryView.Directory + TrackData.Names[TrackNumber - 1];
    if DATEN.MusicOptionBytes[1] <> 0 then
    begin
      Music^.Player.Open;
      Music^.Player.Play;
    end;
  end
  else
    Selected := 0;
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
  GameFeatureFlags[1] := Selected;
end;

{ ADDRESS: MAIN 0x000c050b }
procedure TOptionsWaveVolumeSlider.Activate;
begin
  SetWaveOutputVolume(Value);
end;

{ ADDRESS: MAIN 0x000c0522 }
procedure TOptionsNewsAudioEnabledToggle.Activate;
begin
  NewsAudioAndPauseFlags[0] := Selected;
end;

{ ADDRESS: MAIN 0x000c0534 }
procedure TOptionsNewsVolumeSlider.Activate;
begin
  MAP.NewsVolume := Value;
end;

{ ADDRESS: MAIN 0x000c054d }
procedure TOptionsNewsCategory0EnabledToggle.Activate;
begin
  NewsCategoryFlags01[0] := Selected;
end;

{ ADDRESS: MAIN 0x000c055f }
procedure TOptionsNewsCategory1EnabledToggle.Activate;
begin
  NewsCategoryFlags01[1] := Selected;
end;

{ ADDRESS: MAIN 0x000c0571 }
procedure TOptionsNewsCategory2EnabledToggle.Activate;
begin
  NewsCategoryFlags23[0] := Selected;
end;

{ ADDRESS: MAIN 0x000c0583 }
procedure TOptionsNewsCategory3EnabledToggle.Activate;
begin
  NewsCategoryFlags23[1] := Selected;
end;

{ ADDRESS: MAIN 0x000c0595 }
procedure TOptionsAutoFinanceDisplayToggle.Activate;
begin
  GameFeatureFlags[4] := Selected;
end;

{ ADDRESS: MAIN 0x000c05a7 }
procedure TOptionsAuctionStartPromptToggle.Activate;
begin
  GameFeatureFlags[3] := Selected;
end;

{ ADDRESS: MAIN 0x000c05b9 }
procedure TOptionsContextHintsEnabledToggle.Activate;
begin
  GameFeatureFlags[0] := Selected;
end;

{ ADDRESS: MAIN 0x000c05cb }
procedure TOptionsAnimationsEnabledToggle.Activate;
type
  POptionsMain = ^TOptionsMain;
  TOptionsMain = packed record
    Pad: array[0..$183] of Byte;
    Image: TControl;
  end;
begin
  DATEN.Data0000_004E[7] := Selected;
  if DATEN.Data0000_004E[7] <> 0 then
    ANIM.ShowFilteredActorKinds
  else
    ANIM.HideFilteredActorKinds;
  if DATEN.Data0000_004E[7] <> 0 then
    ANIM.RenderAnimationFrame
  else
  begin
    SCHIRM.RedrawMainMap(@POptionsMain(MAP.MainScreenFormPtr)^);
    POptionsMain(MAP.MainScreenFormPtr)^.Image.Refresh;
  end;
end;

{ ADDRESS: MAIN 0x000c0619 }
procedure TOptionsGameSpeedSlider.Activate;
type
  PLongIntValue = ^LongInt;
begin
  PLongIntValue(@GameSpeedPeriodLowBytes)^ := 100 - Value;
end;

{ ADDRESS: MAIN 0x000c0637 }
procedure TOptionsDifficultyLinkedToggle.Activate;
begin
  GameFeatureFlags[5] := Selected;
  if Selected = 0 then
    PlayerRatingPenaltyFlag := 1;
end;

{ ADDRESS: MAIN 0x000c0656 }
procedure TOptionsOwnershipOverlayToggle.Activate;
type
  POptionsMain = ^TOptionsMain;
  TOptionsMain = packed record
    Pad: array[0..$183] of Byte;
    Image: TControl;
  end;
  POptionsWidgetView = ^TOptionsWidgetView;
  TOptionsWidgetView = packed record
    Pad0: array[0..$17B] of Byte;
    OptionsImagePtr: LongInt;
    Pad180: array[0..$2A7F] of Byte;
    MapOverlayToggles: array[0..2] of packed array[0..$117] of Byte;
  end;
  TOptionsFormSlotView = packed record
    Pad: array[0..7] of Byte;
    Value: POptionsWidgetView;
  end;
var
  Cell: TOptionsFormSlotView absolute MAP.MapFileCacheAndOptionsStorage;
begin
  DATEN.MapOverlayFlags[0] := 1;
  DATEN.MapOverlayFlags[1] := 0;
  with Cell.Value^ do
  begin
    UIBASE.PBitmapToggle(@MapOverlayToggles[1])^.ClearSelection(Pointer(OptionsImagePtr));
    UIBASE.PBitmapToggle(@MapOverlayToggles[2])^.ClearSelection(Pointer(OptionsImagePtr));
  end;
  SCHIRM.RedrawMainMap(@POptionsMain(MAP.MainScreenFormPtr)^);
  POptionsMain(MAP.MainScreenFormPtr)^.Image.Refresh;
end;

{ ADDRESS: MAIN 0x000c06ba }
procedure TOptionsDamageOverlayToggle.Activate;
type
  POptionsMain = ^TOptionsMain;
  TOptionsMain = packed record
    Pad: array[0..$183] of Byte;
    Image: TControl;
  end;
  POptionsWidgetView = ^TOptionsWidgetView;
  TOptionsWidgetView = packed record
    Pad0: array[0..$17B] of Byte;
    OptionsImagePtr: LongInt;
    Pad180: array[0..$2A7F] of Byte;
    MapOverlayToggles: array[0..2] of packed array[0..$117] of Byte;
  end;
  TOptionsFormSlotView = packed record
    Pad: array[0..7] of Byte;
    Value: POptionsWidgetView;
  end;
var
  Cell: TOptionsFormSlotView absolute MAP.MapFileCacheAndOptionsStorage;
begin
  DATEN.MapOverlayFlags[0] := 0;
  DATEN.MapOverlayFlags[1] := 1;
  with Cell.Value^ do
  begin
    UIBASE.PBitmapToggle(@MapOverlayToggles[0])^.ClearSelection(Pointer(OptionsImagePtr));
    UIBASE.PBitmapToggle(@MapOverlayToggles[2])^.ClearSelection(Pointer(OptionsImagePtr));
  end;
  SCHIRM.RedrawMainMap(@POptionsMain(MAP.MainScreenFormPtr)^);
  POptionsMain(MAP.MainScreenFormPtr)^.Image.Refresh;
end;

{ ADDRESS: MAIN 0x000c071e }
procedure TOptionsNoOverlayToggle.Activate;
type
  POptionsMain = ^TOptionsMain;
  TOptionsMain = packed record
    Pad: array[0..$183] of Byte;
    Image: TControl;
  end;
  POptionsWidgetView = ^TOptionsWidgetView;
  TOptionsWidgetView = packed record
    Pad0: array[0..$17B] of Byte;
    OptionsImagePtr: LongInt;
    Pad180: array[0..$2A7F] of Byte;
    MapOverlayToggles: array[0..2] of packed array[0..$117] of Byte;
  end;
  TOptionsFormSlotView = packed record
    Pad: array[0..7] of Byte;
    Value: POptionsWidgetView;
  end;
var
  Cell: TOptionsFormSlotView absolute MAP.MapFileCacheAndOptionsStorage;
begin
  DATEN.MapOverlayFlags[0] := 0;
  DATEN.MapOverlayFlags[1] := 0;
  with Cell.Value^ do
  begin
    UIBASE.PBitmapToggle(@MapOverlayToggles[0])^.ClearSelection(Pointer(OptionsImagePtr));
    UIBASE.PBitmapToggle(@MapOverlayToggles[1])^.ClearSelection(Pointer(OptionsImagePtr));
  end;
  SCHIRM.RedrawMainMap(@POptionsMain(MAP.MainScreenFormPtr)^);
  POptionsMain(MAP.MainScreenFormPtr)^.Image.Refresh;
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
var
  Tracks: TMusicTrackStateView absolute MAP.EndingMusicStateView;
  MidiVolume: LongInt absolute MAP.MidiVolumeBits;
  GameSpeed: LongInt absolute DATEN.GameSpeedPeriodLowBytes;
begin
  DATEN.SaveAndDisableOtherWindows($A);
  { Preserve the native receiver load before passing the control. }
  HELP.CollapseControlHeight(TControl(@PControlByte(MAP.ContextHintFormSlot.FormPointer)^));
  SCHIRM.PauseMainAnimationTimer;
  InitializeOptionsWindow;
  MusicEnabledToggle.Selected := DATEN.MusicOptionBytes[1];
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
  SoundEffectsEnabledToggle.Selected := DATEN.GameFeatureFlags[1];
  WaveVolumeSlider.Minimum := 0;
  WaveVolumeSlider.Maximum := $64;
  if DATEN.GameFeatureFlags[2] <> 0 then
    WaveVolumeSlider.Value := MAP.WaveEffectsVolume
  else
    WaveVolumeSlider.Value := WaveVolumeSlider.Minimum;
  NewsAudioEnabledToggle.Selected := DATEN.NewsAudioAndPauseFlags[0];
  NewsVolumeSlider.Minimum := 0;
  NewsVolumeSlider.Maximum := $64;
  NewsVolumeSlider.Value := MAP.NewsVolume;
  NewsCategory0EnabledToggle.Selected := DATEN.NewsCategoryFlags01[0];
  NewsCategory1EnabledToggle.Selected := DATEN.NewsCategoryFlags01[1];
  NewsCategory2EnabledToggle.Selected := DATEN.NewsCategoryFlags23[0];
  NewsCategory3EnabledToggle.Selected := DATEN.NewsCategoryFlags23[1];
  AutoFinanceDisplayToggle.Selected := DATEN.GameFeatureFlags[4];
  AuctionStartPromptToggle.Selected := DATEN.GameFeatureFlags[3];
  ContextHintsEnabledToggle.Selected := DATEN.GameFeatureFlags[0];
  AnimationsEnabledToggle.Selected := DATEN.Data0000_004E[7];
  GameSpeedSlider.Value := 100 - GameSpeed;
  GameSpeedSlider.Minimum := $50;
  GameSpeedSlider.Maximum := $63;
  DifficultyLinkedToggle.Selected := DATEN.GameFeatureFlags[5];
  OwnershipOverlayToggle.Selected := DATEN.MapOverlayFlags[0];
  DamageOverlayToggle.Selected := DATEN.MapOverlayFlags[1];
  NoOverlayToggle.Selected := Ord((DATEN.MapOverlayFlags[0] = 0) and (DATEN.MapOverlayFlags[1] = 0));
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
  NewsVolumeSlider.Enable(Pointer(bild));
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

{ ADDRESS: MAIN 0x000c0e79 }
procedure TOptionenform.FormHide;
begin
end;

{ ADDRESS: MAIN 0x000c0e80 }
procedure TOptionenform.CloseOptionsWindow;
begin
  Hide;
  DATEN.RestoreWindowEnabledStates;

{$IFDEF ENGLISH}
SESSION.DeactivateModeButton
{$ELSE}
DATEN.DeactivateModeButton
{$ENDIF}
(2);
  ReleaseOptionsBitmaps;
  SCHIRM.ResumeMainAnimationTimer;
  TForm(MAP.MainScreenFormPtr).SetFocus;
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
  BackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'optionen.bmp');
  ToggleBitmap.LoadFromFile(MAP.BitmapDirectory + 'optch.bmp');
  ToggleSelectedBitmap.LoadFromFile(MAP.BitmapDirectory + 'optchpr.bmp');
  SelectionBitmap.LoadFromFile(MAP.BitmapDirectory + 'optra.bmp');
  SelectedSelectionBitmap.LoadFromFile(MAP.BitmapDirectory + 'optrapr.bmp');
  ButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'optkn.bmp');
  ButtonPressedBitmap.LoadFromFile(MAP.BitmapDirectory + 'optknpr.bmp');
  SmallButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'opttop.bmp');
  SmallButtonPressedBitmap.LoadFromFile(MAP.BitmapDirectory + 'opttoppr.bmp');
  SliderDecreaseBitmap.LoadFromFile(MAP.BitmapDirectory + 'optli.bmp');
  SliderDecreasePressedBitmap.LoadFromFile(MAP.BitmapDirectory + 'optlipr.bmp');
  SliderIncreaseBitmap.LoadFromFile(MAP.BitmapDirectory + 'optre.bmp');
  SliderIncreasePressedBitmap.LoadFromFile(MAP.BitmapDirectory + 'optrepr.bmp');
  SliderThumbBitmap.LoadFromFile(MAP.BitmapDirectory + 'optscrol.bmp');
  SliderTrackBitmap.LoadFromFile(MAP.BitmapDirectory + 'optpanel.bmp');
  PNativeOptionsCloseButton(@CloseButton)^.Initialize(
    @MAP.ShutdownObjects, @MAP.ShutdownObjects[1], '', 9, 0, 0, $10, $10);
  PNativeOptionsDoneButton(@DoneButton)^.Initialize(
    @ButtonBitmap, @ButtonPressedBitmap, '', 9, $B3, $158, $96, $16);
  PNativeOptionsScoresButton(@ScoresButton)^.Initialize(
    @SmallButtonBitmap, @SmallButtonPressedBitmap, '', 9, $B3, $13E, $46, $16);
  PNativeOptionsCreditsButton(@CreditsButton)^.Initialize(
    @SmallButtonBitmap, @SmallButtonPressedBitmap, '', 9, $103, $13E, $46, $16);
  PNativeOptionsMusicEnabledToggle(@MusicEnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $C, $18, $7A, $10);
  PNativeOptionsTrack1EnabledToggle(@Track1EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, 'Anotrian', 0, 9, $C, $2C, $7A, $10);
  PNativeOptionsTrack2EnabledToggle(@Track2EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, 'Dub''o''What?', 0, 9, $C, $3E, $7A, $10);
  PNativeOptionsTrack3EnabledToggle(@Track3EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, 'Floatin''', 0, 9, $C, $50, $7A, $10);
  PNativeOptionsTrack4EnabledToggle(@Track4EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, 'Samba do...', 0, 9, $C, $62, $7A, $10);
  PNativeOptionsTrack5EnabledToggle(@Track5EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, 'Ukanchi', 0, 9, $C, $74, $7A, $10);
  PNativeOptionsTrack6EnabledToggle(@Track6EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, 'Cuban Memories', 0, 9, $C, $86, $7A, $10);
  PNativeOptionsTrack7EnabledToggle(@Track7EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, 'Holiday Island', 0, 9, $C, $98, $7A, $10);
  PNativeOptionsTrack1SelectionToggle(@Track1SelectionToggle)^.Initialize(
    @SelectionBitmap, @SelectedSelectionBitmap, '', 0, 9, $92, $2C, $10, $10);
  PNativeOptionsTrack2SelectionToggle(@Track2SelectionToggle)^.Initialize(
    @SelectionBitmap, @SelectedSelectionBitmap, '', 0, 9, $92, $3E, $10, $10);
  PNativeOptionsTrack3SelectionToggle(@Track3SelectionToggle)^.Initialize(
    @SelectionBitmap, @SelectedSelectionBitmap, '', 0, 9, $92, $50, $10, $10);
  PNativeOptionsTrack4SelectionToggle(@Track4SelectionToggle)^.Initialize(
    @SelectionBitmap, @SelectedSelectionBitmap, '', 0, 9, $92, $62, $10, $10);
  PNativeOptionsTrack5SelectionToggle(@Track5SelectionToggle)^.Initialize(
    @SelectionBitmap, @SelectedSelectionBitmap, '', 0, 9, $92, $74, $10, $10);
  PNativeOptionsTrack6SelectionToggle(@Track6SelectionToggle)^.Initialize(
    @SelectionBitmap, @SelectedSelectionBitmap, '', 0, 9, $92, $86, $10, $10);
  PNativeOptionsTrack7SelectionToggle(@Track7SelectionToggle)^.Initialize(
    @SelectionBitmap, @SelectedSelectionBitmap, '', 0, 9, $92, $98, $10, $10);
  PNativeOptionsMidiVolumeSlider(@MidiVolumeSlider)^.Initialize(
    @SliderDecreaseBitmap, @SliderIncreaseBitmap, @SliderDecreasePressedBitmap, @SliderIncreasePressedBitmap,
    @SliderThumbBitmap, @SliderTrackBitmap, $C, $BE, $97, $10);
  PNativeOptionsSoundEffectsEnabledToggle(@SoundEffectsEnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $C, $D7, $7A, $10);
  PNativeOptionsWaveVolumeSlider(@WaveVolumeSlider)^.Initialize(
    @SliderDecreaseBitmap, @SliderIncreaseBitmap, @SliderDecreasePressedBitmap, @SliderIncreasePressedBitmap,
    @SliderThumbBitmap, @SliderTrackBitmap, $C, $FB, $97, $10);
  PNativeOptionsNewsAudioEnabledToggle(@NewsAudioEnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $C, $113, $7A, $10);
  PNativeOptionsNewsVolumeSlider(@NewsVolumeSlider)^.Initialize(
    @SliderDecreaseBitmap, @SliderIncreaseBitmap, @SliderDecreasePressedBitmap, @SliderIncreasePressedBitmap,
    @SliderThumbBitmap, @SliderTrackBitmap, $C, $137, $97, $10);
  PNativeOptionsNewsCategory0EnabledToggle(@NewsCategory0EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $B3, $2A, $7A, $10);
  PNativeOptionsNewsCategory1EnabledToggle(@NewsCategory1EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $B3, $3C, $7A, $10);
  PNativeOptionsNewsCategory2EnabledToggle(@NewsCategory2EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $B3, $4E, $7A, $10);
  PNativeOptionsNewsCategory3EnabledToggle(@NewsCategory3EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $B3, $60, $7A, $10);
  PNativeOptionsAutoFinanceDisplayToggle(@AutoFinanceDisplayToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $B3, $D9, $7A, $10);
  PNativeOptionsAuctionStartPromptToggle(@AuctionStartPromptToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $B3, $EB, $7A, $10);
  PNativeOptionsContextHintsEnabledToggle(@ContextHintsEnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $B3, $FD, $7A, $10);
  PNativeOptionsAnimationsEnabledToggle(@AnimationsEnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $B3, $10F, $7A, $10);
  PNativeOptionsGameSpeedSlider(@GameSpeedSlider)^.Initialize(
    @SliderDecreaseBitmap, @SliderIncreaseBitmap, @SliderDecreasePressedBitmap, @SliderIncreasePressedBitmap,
    @SliderThumbBitmap, @SliderTrackBitmap, $C, $161, $97, $10);
  PNativeOptionsDifficultyLinkedToggle(@DifficultyLinkedToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $B3, $127, $7A, $10);
  PNativeOptionsOwnershipOverlayToggle(@OwnershipOverlayToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $B3, $8B, $7A, $10);
  PNativeOptionsDamageOverlayToggle(@DamageOverlayToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $B3, $9D, $7A, $10);
  PNativeOptionsNoOverlayToggle(@NoOverlayToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, $B3, $AF, $7A, $10);
  DATEN.PNativeTextLabel(@HeaderLabel)^.Initialize('', 1, 1, $10, 0, $146, $10);
  DATEN.PNativeTextLabel(@MusicVolumeLabel)^.Initialize('', 0, 9, $18, $AC, $96, $10);
  DATEN.PNativeTextLabel(@WaveVolumeLabel)^.Initialize('', 0, 9, $18, $E9, $96, $10);
  DATEN.PNativeTextLabel(@NewsVolumeLabel)^.Initialize('', 0, 9, $18, $125, $96, $10);
  DATEN.PNativeTextLabel(@GameSpeedLabel)^.Initialize('', 0, 9, $18, $14F, $96, $10);
  DATEN.PNativeTextLabel(@NewsCategoryLabel)^.Initialize('', 0, 9, $B3, $17, $96, $10);
  DATEN.PNativeTextLabel(@OverlayLabel)^.Initialize('', 0, 9, $B3, $78, $96, $10);
  DATEN.PNativeTextLabel(@AutomaticActionsLabel)^.Initialize('', 0, 9, $B3, $C6, $96, $10);
  Height := $179;
  Width := $156;
  bild.Height := $179;
  bild.Width := $156;
  bild.Top := 0;
  bild.Left := 0;
  Top := 0;
  Left := (Integer(MAP.DisplayWidth) - Width) div 2;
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

{ ADDRESS: MAIN 0x000c2404 }
procedure TOptionenform.bildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  Drag.Active := 0;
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
      Height := $10;
    end;
    Drag.Latched := Ord(ssDouble in Shift);
  end;
end;

{ ADDRESS: MAIN 0x000c29f0 }
procedure TOptionenform.bildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if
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
    end;
end;

{ ADDRESS: MAIN 0x000c2b17 }
procedure TOptionenform.bildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if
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
    Height := Drag.SavedHeight;
end;

{ ADDRESS: MAIN 0x000c2c72 }
procedure TOptionenform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      $1B, $0D: CloseButton.Activate;
      $20: CreditsButton.Activate;
      $54: ScoresButton.Activate;
      $4D: UIBASE.ToggleBitmapSelection(Pointer(bild), MusicEnabledToggle);
      $31: UIBASE.ToggleBitmapSelection(Pointer(bild), Track1EnabledToggle);
      $32: UIBASE.ToggleBitmapSelection(Pointer(bild), Track2EnabledToggle);
      $33: UIBASE.ToggleBitmapSelection(Pointer(bild), Track3EnabledToggle);
      $34: UIBASE.ToggleBitmapSelection(Pointer(bild), Track4EnabledToggle);
      $35: UIBASE.ToggleBitmapSelection(Pointer(bild), Track5EnabledToggle);
      $36: UIBASE.ToggleBitmapSelection(Pointer(bild), Track6EnabledToggle);
      $37: UIBASE.ToggleBitmapSelection(Pointer(bild), Track7EnabledToggle);
      $61: UIBASE.SelectBitmapToggle(Pointer(bild), Track1SelectionToggle);
      $62: UIBASE.SelectBitmapToggle(Pointer(bild), Track2SelectionToggle);
      $63: UIBASE.SelectBitmapToggle(Pointer(bild), Track3SelectionToggle);
      $64: UIBASE.SelectBitmapToggle(Pointer(bild), Track4SelectionToggle);
      $65: UIBASE.SelectBitmapToggle(Pointer(bild), Track5SelectionToggle);
      $66: UIBASE.SelectBitmapToggle(Pointer(bild), Track6SelectionToggle);
      $67: UIBASE.SelectBitmapToggle(Pointer(bild), Track7SelectionToggle);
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
      $47: UIBASE.ToggleBitmapSelection(Pointer(bild), SoundEffectsEnabledToggle);
      $53: UIBASE.ToggleBitmapSelection(Pointer(bild), NewsAudioEnabledToggle);
      $70: UIBASE.ToggleBitmapSelection(Pointer(bild), NewsCategory0EnabledToggle);
      $71: UIBASE.ToggleBitmapSelection(Pointer(bild), NewsCategory1EnabledToggle);
      $72: UIBASE.ToggleBitmapSelection(Pointer(bild), NewsCategory2EnabledToggle);
      $73: UIBASE.ToggleBitmapSelection(Pointer(bild), NewsCategory3EnabledToggle);
      $74: UIBASE.SelectBitmapToggle(Pointer(bild), OwnershipOverlayToggle);
      $75: UIBASE.SelectBitmapToggle(Pointer(bild), DamageOverlayToggle);
      $76: UIBASE.SelectBitmapToggle(Pointer(bild), NoOverlayToggle);
      $78: UIBASE.ToggleBitmapSelection(Pointer(bild), AutoFinanceDisplayToggle);
      $79: UIBASE.ToggleBitmapSelection(Pointer(bild), AuctionStartPromptToggle);
      $7A: UIBASE.ToggleBitmapSelection(Pointer(bild), ContextHintsEnabledToggle);
      $7B: UIBASE.ToggleBitmapSelection(Pointer(bild), AnimationsEnabledToggle);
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
      $4B: UIBASE.ToggleBitmapSelection(Pointer(bild), DifficultyLinkedToggle);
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
        NewsVolumeSlider.Value := GFX.MaxInt32(NewsVolumeSlider.Value - 1,
          NewsVolumeSlider.Minimum);
        NewsVolumeSlider.Activate;
        NewsVolumeSlider.Draw(Pointer(bild));
      end;
      $27: begin
        NewsVolumeSlider.Value := GFX.MinInt32(NewsVolumeSlider.Value + 1,
          NewsVolumeSlider.Maximum);
        NewsVolumeSlider.Activate;
        NewsVolumeSlider.Draw(Pointer(bild));
      end;
      $73: begin
        Key := $00FF;
        CloseButton.Activate;
      end;
    end;
  bild.Refresh;
end;

{ ADDRESS: MAIN 0x000c33cb }
procedure TOptionenform.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;
end.
