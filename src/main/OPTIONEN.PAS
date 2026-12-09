unit Optionen;
{ Pascal reconstruction of German code segment 12 (13272 bytes).
  Role: form TOptionenform (component count 1).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses MPlayer, ExtCtrls, Graphics, Controls, Forms, Classes, DATEN, UIBASE;

type
  TOptionsDragState = packed record
    Active: Byte;
    OriginX, OriginY, CurrentX, CurrentY, SavedHeight: Integer;
    Latched: Byte;
  end;
  TOptionsSoundEffectsEnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsNewsAudioEnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsNewsCategory0EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsNewsCategory1EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsNewsCategory2EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsNewsCategory3EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsAutoFinanceDisplayToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsAuctionStartPromptToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsContextHintsEnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsAnimationsEnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsDifficultyLinkedToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsOwnershipOverlayToggle = object(DATEN.TToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsDamageOverlayToggle = object(DATEN.TToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsNoOverlayToggle = object(DATEN.TToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsMusicEnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsTrack1EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsTrack2EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsTrack3EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsTrack4EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsTrack5EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsTrack6EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsTrack7EnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsTrack1SelectionToggle = object(DATEN.TToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsTrack2SelectionToggle = object(DATEN.TToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsTrack3SelectionToggle = object(DATEN.TToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsTrack4SelectionToggle = object(DATEN.TToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsTrack5SelectionToggle = object(DATEN.TToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsTrack6SelectionToggle = object(DATEN.TToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsTrack7SelectionToggle = object(DATEN.TToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsMidiVolumeSlider = object(DATEN.TSliderCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsWaveVolumeSlider = object(DATEN.TSliderCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsNewsVolumeSlider = object(DATEN.TSliderCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsGameSpeedSlider = object(DATEN.TSliderCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsCloseButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsDoneButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsScoresButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsCreditsButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;

  { View for the existing control-call sites. Recovered constructors install
    the native near VMT pointer at +9. This declaration supplies partial call
    signatures; its local stubs are not native providers. }
  TControlDispatchView = object
    Top, Left, Width, Height: Integer;
    Enabled: Byte;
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

procedure TControlDispatchView.Enable(Image: Pointer);
begin
end;

procedure TControlDispatchView.Disable(Image, Background: Pointer);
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
begin
  TOptionenform(MAP.OptionsFormSlot.FormPtr).CloseOptionsWindow;
end;

{ ADDRESS: MAIN 0x000c0163 }
procedure TOptionsDoneButton.Activate;
begin
  TOptionenform(MAP.OptionsFormSlot.FormPtr).CloseOptionsWindow;
end;

{ ADDRESS: MAIN 0x000c0175 }
procedure TOptionsScoresButton.Activate;
var
  HighScoreForm: TControl absolute MAP.HighscoreFormPtr;
begin
  HIGHSCOR.ShowHighScoreWindow(DATMENU.PScoreBitmapView(MAP.HighscoreFormPtr)^);
  DATMENU.PScoreBitmapView(MAP.HighscoreFormPtr)^.ReturnToOptions := 1;
  HighScoreForm.Enabled := True;
  TControl(MAP.OptionsFormSlot.FormPtr).Enabled := False;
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

var
  SelectedTrack: Word absolute MAP.SelectedMusicTrack;

{$F-}
{ ADDRESS: MAIN 0x000c01fa }
procedure UpdateMusicTrackEnabled(TrackNumber: Word; var Enabled: Byte);
begin
  if TrackNumber - 1 = SelectedTrack then
    Enabled := 1
  else
    MAP.MusicTrackEnabledFlags[TrackNumber - 1] := Enabled;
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
  PBackgroundMusicPlayerView = ^TBackgroundMusicPlayerView;
  TBackgroundMusicPlayerView = packed record Pad: array[0..391] of Byte; Player: TMediaPlayer; end;
  TTrackFilename = string[12];
  TTrackFilenames = array[0..6] of TTrackFilename;
  TTrackFilenameDataView = packed record Pad3000: array[0..469] of Byte; Names: TTrackFilenames; end;
var
  Music: PBackgroundMusicPlayerView absolute MAP.BackgroundFormPtr;
  { Logical $31d6..$3231 is seven 13-byte rows in adjacent DATAVAL chunks. }
  TrackData: TTrackFilenameDataView absolute SCHLUSS.Data3000;
begin
  if MAP.MusicTrackEnabledFlags[TrackNumber - 1] <> 0 then
  begin
    with TOptionenform(MAP.OptionsFormSlot.FormPtr) do
    begin
      if TrackNumber <> 1 then Track1SelectionToggle.ClearSelection(Pointer(bild));
      if TrackNumber <> 2 then Track2SelectionToggle.ClearSelection(Pointer(bild));
      if TrackNumber <> 3 then Track3SelectionToggle.ClearSelection(Pointer(bild));
      if TrackNumber <> 4 then Track4SelectionToggle.ClearSelection(Pointer(bild));
      if TrackNumber <> 5 then Track5SelectionToggle.ClearSelection(Pointer(bild));
      if TrackNumber <> 6 then Track6SelectionToggle.ClearSelection(Pointer(bild));
      if TrackNumber <> 7 then Track7SelectionToggle.ClearSelection(Pointer(bild));
    end;
    if DATEN.MusicOptionsView.Enabled <> 0 then
    begin
      Music^.Player.Stop;
      Music^.Player.Eject;
      Music^.Player.Close;
    end;
    SelectedTrack := TrackNumber - 1;
    Music^.Player.FileName := MAP.MusicDirectoryView.Directory + TrackData.Names[TrackNumber - 1];
    if DATEN.MusicOptionsView.Enabled <> 0 then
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
begin
  DATEN.ActorProcessingOptions.AnimationsEnabled := Selected;
  if DATEN.ActorProcessingOptions.AnimationsEnabled <> 0 then
    ANIM.ShowFilteredActorKinds
  else
    ANIM.HideFilteredActorKinds;
  if DATEN.ActorProcessingOptions.AnimationsEnabled <> 0 then
    ANIM.RenderAnimationFrame
  else
  begin
    SCHIRM.RedrawMainMap(@SCHIRM.PMainWindowStateView(MAP.MainScreenFormPtr)^);
    TControl(SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild).Refresh;
  end;
end;

{ ADDRESS: MAIN 0x000c0619 }
procedure TOptionsGameSpeedSlider.Activate;
begin
  DATEN.GameSpeedPeriod := 100 - Value;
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
begin
  DATEN.MapOverlayFlags[0] := 1;
  DATEN.MapOverlayFlags[1] := 0;
  with TOptionenform(MAP.OptionsFormSlot.FormPtr) do
  begin
    DamageOverlayToggle.ClearSelection(Pointer(bild));
    NoOverlayToggle.ClearSelection(Pointer(bild));
  end;
  SCHIRM.RedrawMainMap(@SCHIRM.PMainWindowStateView(MAP.MainScreenFormPtr)^);
  TControl(SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild).Refresh;
end;

{ ADDRESS: MAIN 0x000c06ba }
procedure TOptionsDamageOverlayToggle.Activate;
begin
  DATEN.MapOverlayFlags[0] := 0;
  DATEN.MapOverlayFlags[1] := 1;
  with TOptionenform(MAP.OptionsFormSlot.FormPtr) do
  begin
    OwnershipOverlayToggle.ClearSelection(Pointer(bild));
    NoOverlayToggle.ClearSelection(Pointer(bild));
  end;
  SCHIRM.RedrawMainMap(@SCHIRM.PMainWindowStateView(MAP.MainScreenFormPtr)^);
  TControl(SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild).Refresh;
end;

{ ADDRESS: MAIN 0x000c071e }
procedure TOptionsNoOverlayToggle.Activate;
begin
  DATEN.MapOverlayFlags[0] := 0;
  DATEN.MapOverlayFlags[1] := 0;
  with TOptionenform(MAP.OptionsFormSlot.FormPtr) do
  begin
    OwnershipOverlayToggle.ClearSelection(Pointer(bild));
    DamageOverlayToggle.ClearSelection(Pointer(bild));
  end;
  SCHIRM.RedrawMainMap(@SCHIRM.PMainWindowStateView(MAP.MainScreenFormPtr)^);
  TControl(SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild).Refresh;
end;

{ ADDRESS: MAIN 0x000c0782 }
procedure TOptionenform.FormShow(Sender: TObject);
begin
end;

{ ADDRESS: MAIN 0x000c0789 }
procedure TOptionenform.ShowOptionsWindow;
type
  PControlByte = ^Byte;
begin
  DATEN.SaveAndDisableOtherWindows(10);
  { Preserve the native receiver load before passing the control. }
  HELP.CollapseControlHeight(TControl(@PControlByte(MAP.ContextHintFormSlot.FormPointer)^));
  SCHIRM.PauseMainAnimationTimer;
  InitializeOptionsWindow;
  MusicEnabledToggle.Selected := DATEN.MusicOptionsView.Enabled;
  Track1EnabledToggle.Selected := MAP.MusicTrackEnabledFlags[0];
  Track2EnabledToggle.Selected := MAP.MusicTrackEnabledFlags[1];
  Track3EnabledToggle.Selected := MAP.MusicTrackEnabledFlags[2];
  Track4EnabledToggle.Selected := MAP.MusicTrackEnabledFlags[3];
  Track5EnabledToggle.Selected := MAP.MusicTrackEnabledFlags[4];
  Track6EnabledToggle.Selected := MAP.MusicTrackEnabledFlags[5];
  Track7EnabledToggle.Selected := MAP.MusicTrackEnabledFlags[6];
  Track1SelectionToggle.Selected := Ord(SelectedTrack = 0);
  Track2SelectionToggle.Selected := Ord(SelectedTrack = 1);
  Track3SelectionToggle.Selected := Ord(SelectedTrack = 2);
  Track4SelectionToggle.Selected := Ord(SelectedTrack = 3);
  Track5SelectionToggle.Selected := Ord(SelectedTrack = 4);
  Track6SelectionToggle.Selected := Ord(SelectedTrack = 5);
  Track7SelectionToggle.Selected := Ord(SelectedTrack = 6);
  MidiVolumeSlider.Minimum := 0;
  MidiVolumeSlider.Maximum := 100;
  MidiVolumeSlider.Value := MAP.MidiVolumePercent;
  SoundEffectsEnabledToggle.Selected := DATEN.GameFeatureFlags[1];
  WaveVolumeSlider.Minimum := 0;
  WaveVolumeSlider.Maximum := 100;
  if DATEN.GameFeatureFlags[2] <> 0 then
    WaveVolumeSlider.Value := MAP.WaveEffectsVolume
  else
    WaveVolumeSlider.Value := WaveVolumeSlider.Minimum;
  NewsAudioEnabledToggle.Selected := DATEN.NewsAudioAndPauseFlags[0];
  NewsVolumeSlider.Minimum := 0;
  NewsVolumeSlider.Maximum := 100;
  NewsVolumeSlider.Value := MAP.NewsVolume;
  NewsCategory0EnabledToggle.Selected := DATEN.NewsCategoryFlags01[0];
  NewsCategory1EnabledToggle.Selected := DATEN.NewsCategoryFlags01[1];
  NewsCategory2EnabledToggle.Selected := DATEN.NewsCategoryFlags23[0];
  NewsCategory3EnabledToggle.Selected := DATEN.NewsCategoryFlags23[1];
  AutoFinanceDisplayToggle.Selected := DATEN.GameFeatureFlags[4];
  AuctionStartPromptToggle.Selected := DATEN.GameFeatureFlags[3];
  ContextHintsEnabledToggle.Selected := DATEN.GameFeatureFlags[0];
  AnimationsEnabledToggle.Selected := DATEN.ActorProcessingOptions.AnimationsEnabled;
  GameSpeedSlider.Value := 100 - DATEN.GameSpeedPeriod;
  GameSpeedSlider.Minimum := 80;
  GameSpeedSlider.Maximum := 99;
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
procedure TOptionenform.FormHide(Sender: TObject);
begin
end;

{ ADDRESS: MAIN 0x000c0e80 }
procedure TOptionenform.CloseOptionsWindow;
begin
  Hide;
  DATEN.RestoreWindowEnabledStates;
  {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.DeactivateModeButton(2);
  ReleaseOptionsBitmaps;
  SCHIRM.ResumeMainAnimationTimer;
  TForm(MAP.MainScreenFormPtr).SetFocus;
  Close;
end;

{ ADDRESS: MAIN 0x000c0ed0 }
procedure TOptionenform.LoadOptionsText;
type
  PPath = ^string;
var
  OptionsFile: System.Text;
  CaptionText: string;
begin
  {$I-}
  System.Assign(OptionsFile, PPath(@MAP.TextFilesDirectory)^ + 'Optionen.txt');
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
{$IFDEF FREE_DATA}
  if not System.Eof(OptionsFile) then System.ReadLn(OptionsFile, Track1EnabledToggle.Text);
  if not System.Eof(OptionsFile) then System.ReadLn(OptionsFile, Track2EnabledToggle.Text);
  if not System.Eof(OptionsFile) then System.ReadLn(OptionsFile, Track3EnabledToggle.Text);
  if not System.Eof(OptionsFile) then System.ReadLn(OptionsFile, Track4EnabledToggle.Text);
  if not System.Eof(OptionsFile) then System.ReadLn(OptionsFile, Track5EnabledToggle.Text);
  if not System.Eof(OptionsFile) then System.ReadLn(OptionsFile, Track6EnabledToggle.Text);
  if not System.Eof(OptionsFile) then System.ReadLn(OptionsFile, Track7EnabledToggle.Text);
{$ENDIF}
  System.Close(OptionsFile);
  {$I+}
end;

{ ADDRESS: MAIN 0x000c14f1 }
procedure TOptionenform.InitializeOptionsWindow;
type
  PPath = ^string;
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
    @MAP.SharedButtonBitmaps[0], @MAP.SharedButtonBitmaps[1], '', 9, 0, 0, 16, 16);
  PNativeOptionsDoneButton(@DoneButton)^.Initialize(
    @ButtonBitmap, @ButtonPressedBitmap, '', 9, 179, 344, 150, 22);
  PNativeOptionsScoresButton(@ScoresButton)^.Initialize(
    @SmallButtonBitmap, @SmallButtonPressedBitmap, '', 9, 179, 318, 70, 22);
  PNativeOptionsCreditsButton(@CreditsButton)^.Initialize(
    @SmallButtonBitmap, @SmallButtonPressedBitmap, '', 9, 259, 318, 70, 22);
  PNativeOptionsMusicEnabledToggle(@MusicEnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, 12, 24, 122, 16);
  PNativeOptionsTrack1EnabledToggle(@Track1EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, 'Anotrian', 0, 9, 12, 44, 122, 16);
  PNativeOptionsTrack2EnabledToggle(@Track2EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, 'Dub''o''What?', 0, 9, 12, 62, 122, 16);
  PNativeOptionsTrack3EnabledToggle(@Track3EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, 'Floatin''', 0, 9, 12, 80, 122, 16);
  PNativeOptionsTrack4EnabledToggle(@Track4EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, 'Samba do...', 0, 9, 12, 98, 122, 16);
  PNativeOptionsTrack5EnabledToggle(@Track5EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, 'Ukanchi', 0, 9, 12, 116, 122, 16);
  PNativeOptionsTrack6EnabledToggle(@Track6EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, 'Cuban Memories', 0, 9, 12, 134, 122, 16);
  PNativeOptionsTrack7EnabledToggle(@Track7EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, 'Holiday Island', 0, 9, 12, 152, 122, 16);
  PNativeOptionsTrack1SelectionToggle(@Track1SelectionToggle)^.Initialize(
    @SelectionBitmap, @SelectedSelectionBitmap, '', 0, 9, 146, 44, 16, 16);
  PNativeOptionsTrack2SelectionToggle(@Track2SelectionToggle)^.Initialize(
    @SelectionBitmap, @SelectedSelectionBitmap, '', 0, 9, 146, 62, 16, 16);
  PNativeOptionsTrack3SelectionToggle(@Track3SelectionToggle)^.Initialize(
    @SelectionBitmap, @SelectedSelectionBitmap, '', 0, 9, 146, 80, 16, 16);
  PNativeOptionsTrack4SelectionToggle(@Track4SelectionToggle)^.Initialize(
    @SelectionBitmap, @SelectedSelectionBitmap, '', 0, 9, 146, 98, 16, 16);
  PNativeOptionsTrack5SelectionToggle(@Track5SelectionToggle)^.Initialize(
    @SelectionBitmap, @SelectedSelectionBitmap, '', 0, 9, 146, 116, 16, 16);
  PNativeOptionsTrack6SelectionToggle(@Track6SelectionToggle)^.Initialize(
    @SelectionBitmap, @SelectedSelectionBitmap, '', 0, 9, 146, 134, 16, 16);
  PNativeOptionsTrack7SelectionToggle(@Track7SelectionToggle)^.Initialize(
    @SelectionBitmap, @SelectedSelectionBitmap, '', 0, 9, 146, 152, 16, 16);
  PNativeOptionsMidiVolumeSlider(@MidiVolumeSlider)^.Initialize(
    @SliderDecreaseBitmap, @SliderIncreaseBitmap, @SliderDecreasePressedBitmap, @SliderIncreasePressedBitmap,
    @SliderThumbBitmap, @SliderTrackBitmap, 12, 190, 151, 16);
  PNativeOptionsSoundEffectsEnabledToggle(@SoundEffectsEnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, 12, 215, 122, 16);
  PNativeOptionsWaveVolumeSlider(@WaveVolumeSlider)^.Initialize(
    @SliderDecreaseBitmap, @SliderIncreaseBitmap, @SliderDecreasePressedBitmap, @SliderIncreasePressedBitmap,
    @SliderThumbBitmap, @SliderTrackBitmap, 12, 251, 151, 16);
  PNativeOptionsNewsAudioEnabledToggle(@NewsAudioEnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, 12, 275, 122, 16);
  PNativeOptionsNewsVolumeSlider(@NewsVolumeSlider)^.Initialize(
    @SliderDecreaseBitmap, @SliderIncreaseBitmap, @SliderDecreasePressedBitmap, @SliderIncreasePressedBitmap,
    @SliderThumbBitmap, @SliderTrackBitmap, 12, 311, 151, 16);
  PNativeOptionsNewsCategory0EnabledToggle(@NewsCategory0EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, 179, 42, 122, 16);
  PNativeOptionsNewsCategory1EnabledToggle(@NewsCategory1EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, 179, 60, 122, 16);
  PNativeOptionsNewsCategory2EnabledToggle(@NewsCategory2EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, 179, 78, 122, 16);
  PNativeOptionsNewsCategory3EnabledToggle(@NewsCategory3EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, 179, 96, 122, 16);
  PNativeOptionsAutoFinanceDisplayToggle(@AutoFinanceDisplayToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, 179, 217, 122, 16);
  PNativeOptionsAuctionStartPromptToggle(@AuctionStartPromptToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, 179, 235, 122, 16);
  PNativeOptionsContextHintsEnabledToggle(@ContextHintsEnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, 179, 253, 122, 16);
  PNativeOptionsAnimationsEnabledToggle(@AnimationsEnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, 179, 271, 122, 16);
  PNativeOptionsGameSpeedSlider(@GameSpeedSlider)^.Initialize(
    @SliderDecreaseBitmap, @SliderIncreaseBitmap, @SliderDecreasePressedBitmap, @SliderIncreasePressedBitmap,
    @SliderThumbBitmap, @SliderTrackBitmap, 12, 353, 151, 16);
  PNativeOptionsDifficultyLinkedToggle(@DifficultyLinkedToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, 179, 295, 122, 16);
  PNativeOptionsOwnershipOverlayToggle(@OwnershipOverlayToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, 179, 139, 122, 16);
  PNativeOptionsDamageOverlayToggle(@DamageOverlayToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, 179, 157, 122, 16);
  PNativeOptionsNoOverlayToggle(@NoOverlayToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', 0, 9, 179, 175, 122, 16);
  DATEN.PNativeTextLabel(@HeaderLabel)^.Initialize('', 1, 1, 16, 0, 326, 16);
  DATEN.PNativeTextLabel(@MusicVolumeLabel)^.Initialize('', 0, 9, 24, 172, 150, 16);
  DATEN.PNativeTextLabel(@WaveVolumeLabel)^.Initialize('', 0, 9, 24, 233, 150, 16);
  DATEN.PNativeTextLabel(@NewsVolumeLabel)^.Initialize('', 0, 9, 24, 293, 150, 16);
  DATEN.PNativeTextLabel(@GameSpeedLabel)^.Initialize('', 0, 9, 24, 335, 150, 16);
  DATEN.PNativeTextLabel(@NewsCategoryLabel)^.Initialize('', 0, 9, 179, 23, 150, 16);
  DATEN.PNativeTextLabel(@OverlayLabel)^.Initialize('', 0, 9, 179, 120, 150, 16);
  DATEN.PNativeTextLabel(@AutomaticActionsLabel)^.Initialize('', 0, 9, 179, 198, 150, 16);
  Height := 377;
  Width := 342;
  bild.Height := 377;
  bild.Width := 342;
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
  if CloseButton.HandleMouseDown(X, Y, Pointer(bild)) or DoneButton.HandleMouseDown(X, Y, Pointer(bild)) or
    ScoresButton.HandleMouseDown(X, Y, Pointer(bild)) or CreditsButton.HandleMouseDown(X, Y, Pointer(bild)) or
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
    UIBASE.SelectBitmapToggleAtPoint(X, Y, Pointer(bild), NoOverlayToggle) then
    bild.Refresh
  else if (X >= 16) and (X <= Width) and (Y >= 0) and (Y < 16) then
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
end;

{ ADDRESS: MAIN 0x000c29f0 }
procedure TOptionenform.bildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if UIBASE.HandleSliderMouseMove(X, Y, Pointer(bild), MidiVolumeSlider) or
    UIBASE.HandleSliderMouseMove(X, Y, Pointer(bild), WaveVolumeSlider) or
    UIBASE.HandleSliderMouseMove(X, Y, Pointer(bild), NewsVolumeSlider) or
    UIBASE.HandleSliderMouseMove(X, Y, Pointer(bild), GameSpeedSlider) then
    bild.Refresh
  else if Drag.Active <> 0 then
    if ssLeft in Shift then
    begin
      GetCursorPos(PPoint(@Drag.CurrentX)^);
      Left := GFX.MinInt32(Integer(MAP.DisplayWidth) - Width, GFX.MaxInt32(0, Drag.CurrentX - Drag.OriginX));
      Top := GFX.MinInt32(Integer(MAP.DisplayHeight) - Height, GFX.MaxInt32(0, Drag.CurrentY - Drag.OriginY));
    end;
end;

{ ADDRESS: MAIN 0x000c2b17 }
procedure TOptionenform.bildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if CloseButton.HandleMouseUp(X, Y, Pointer(bild)) or DoneButton.HandleMouseUp(X, Y, Pointer(bild)) or
    ScoresButton.HandleMouseUp(X, Y, Pointer(bild)) or CreditsButton.HandleMouseUp(X, Y, Pointer(bild)) or
    UIBASE.HandleSliderMouseUp(X, Y, Pointer(bild), MidiVolumeSlider) or
    UIBASE.HandleSliderMouseUp(X, Y, Pointer(bild), WaveVolumeSlider) or
    UIBASE.HandleSliderMouseUp(X, Y, Pointer(bild), NewsVolumeSlider) or
    UIBASE.HandleSliderMouseUp(X, Y, Pointer(bild), GameSpeedSlider) then
    bild.Refresh
  else if (Drag.Active <> 0) and (Drag.Latched = 0) then
    Height := Drag.SavedHeight;
end;

{ ADDRESS: MAIN 0x000c2c72 }
procedure TOptionenform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      VK_ESCAPE, VK_RETURN: CloseButton.Activate;
      VK_SPACE: CreditsButton.Activate;
      Ord('T'): ScoresButton.Activate;
      Ord('M'): UIBASE.ToggleBitmapSelection(Pointer(bild), MusicEnabledToggle);
      Ord('1'): UIBASE.ToggleBitmapSelection(Pointer(bild), Track1EnabledToggle);
      Ord('2'): UIBASE.ToggleBitmapSelection(Pointer(bild), Track2EnabledToggle);
      Ord('3'): UIBASE.ToggleBitmapSelection(Pointer(bild), Track3EnabledToggle);
      Ord('4'): UIBASE.ToggleBitmapSelection(Pointer(bild), Track4EnabledToggle);
      Ord('5'): UIBASE.ToggleBitmapSelection(Pointer(bild), Track5EnabledToggle);
      Ord('6'): UIBASE.ToggleBitmapSelection(Pointer(bild), Track6EnabledToggle);
      Ord('7'): UIBASE.ToggleBitmapSelection(Pointer(bild), Track7EnabledToggle);
      VK_NUMPAD1: UIBASE.SelectBitmapToggle(Pointer(bild), Track1SelectionToggle);
      VK_NUMPAD2: UIBASE.SelectBitmapToggle(Pointer(bild), Track2SelectionToggle);
      VK_NUMPAD3: UIBASE.SelectBitmapToggle(Pointer(bild), Track3SelectionToggle);
      VK_NUMPAD4: UIBASE.SelectBitmapToggle(Pointer(bild), Track4SelectionToggle);
      VK_NUMPAD5: UIBASE.SelectBitmapToggle(Pointer(bild), Track5SelectionToggle);
      VK_NUMPAD6: UIBASE.SelectBitmapToggle(Pointer(bild), Track6SelectionToggle);
      VK_NUMPAD7: UIBASE.SelectBitmapToggle(Pointer(bild), Track7SelectionToggle);
      VK_LEFT:
        begin
          MidiVolumeSlider.Value := GFX.MaxInt32(MidiVolumeSlider.Value - 1, MidiVolumeSlider.Minimum);
          MidiVolumeSlider.Activate;
          MidiVolumeSlider.Draw(Pointer(bild));
        end;
      VK_RIGHT:
        begin
          MidiVolumeSlider.Value := GFX.MinInt32(MidiVolumeSlider.Value + 1, MidiVolumeSlider.Maximum);
          MidiVolumeSlider.Activate;
          MidiVolumeSlider.Draw(Pointer(bild));
        end;
      Ord('G'): UIBASE.ToggleBitmapSelection(Pointer(bild), SoundEffectsEnabledToggle);
      Ord('S'): UIBASE.ToggleBitmapSelection(Pointer(bild), NewsAudioEnabledToggle);
      VK_F1: UIBASE.ToggleBitmapSelection(Pointer(bild), NewsCategory0EnabledToggle);
      VK_F2: UIBASE.ToggleBitmapSelection(Pointer(bild), NewsCategory1EnabledToggle);
      VK_F3: UIBASE.ToggleBitmapSelection(Pointer(bild), NewsCategory2EnabledToggle);
      VK_F4: UIBASE.ToggleBitmapSelection(Pointer(bild), NewsCategory3EnabledToggle);
      VK_F5: UIBASE.SelectBitmapToggle(Pointer(bild), OwnershipOverlayToggle);
      VK_F6: UIBASE.SelectBitmapToggle(Pointer(bild), DamageOverlayToggle);
      VK_F7: UIBASE.SelectBitmapToggle(Pointer(bild), NoOverlayToggle);
      VK_F9: UIBASE.ToggleBitmapSelection(Pointer(bild), AutoFinanceDisplayToggle);
      VK_F10: UIBASE.ToggleBitmapSelection(Pointer(bild), AuctionStartPromptToggle);
      VK_F11: UIBASE.ToggleBitmapSelection(Pointer(bild), ContextHintsEnabledToggle);
      VK_F12: UIBASE.ToggleBitmapSelection(Pointer(bild), AnimationsEnabledToggle);
      189, VK_SUBTRACT:
        begin
          GameSpeedSlider.Value := GFX.MaxInt32(GameSpeedSlider.Value - 1, GameSpeedSlider.Minimum);
          GameSpeedSlider.Activate;
          GameSpeedSlider.Draw(Pointer(bild));
        end;
      187, VK_ADD:
        begin
          GameSpeedSlider.Value := GFX.MinInt32(GameSpeedSlider.Value + 1, GameSpeedSlider.Maximum);
          GameSpeedSlider.Activate;
          GameSpeedSlider.Draw(Pointer(bild));
        end;
      Ord('K'): UIBASE.ToggleBitmapSelection(Pointer(bild), DifficultyLinkedToggle);
    end
  else if Shift = [ssCtrl] then
    case Key of
      VK_LEFT:
        begin
          WaveVolumeSlider.Value := GFX.MaxInt32(WaveVolumeSlider.Value - 1, WaveVolumeSlider.Minimum);
          WaveVolumeSlider.Activate;
          WaveVolumeSlider.Draw(Pointer(bild));
        end;
      VK_RIGHT:
        begin
          WaveVolumeSlider.Value := GFX.MinInt32(WaveVolumeSlider.Value + 1, WaveVolumeSlider.Maximum);
          WaveVolumeSlider.Activate;
          WaveVolumeSlider.Draw(Pointer(bild));
        end;
    end
  else if Shift = [ssAlt] then
    case Key of
      VK_LEFT:
        begin
          NewsVolumeSlider.Value := GFX.MaxInt32(NewsVolumeSlider.Value - 1, NewsVolumeSlider.Minimum);
          NewsVolumeSlider.Activate;
          NewsVolumeSlider.Draw(Pointer(bild));
        end;
      VK_RIGHT:
        begin
          NewsVolumeSlider.Value := GFX.MinInt32(NewsVolumeSlider.Value + 1, NewsVolumeSlider.Maximum);
          NewsVolumeSlider.Activate;
          NewsVolumeSlider.Draw(Pointer(bild));
        end;
      VK_F4:
        begin
          Key := 255;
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
