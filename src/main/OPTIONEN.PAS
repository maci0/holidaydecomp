unit Optionen;
{ Pascal reconstruction of German code segment 12 (13272 bytes).
  Role: form TOptionenform (component count 1).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses MPlayer, ExtCtrls, Graphics, Controls, Forms, Classes, DATEN, UIBASE;

type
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
  TOptionsDisastersEnabledToggle = object(DATEN.TAlternateToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsOwnershipOverlayToggle = object(DATEN.TToggleCallbacks)
    procedure Activate; virtual;
  end;
  TOptionsRatingOverlayToggle = object(DATEN.TToggleCallbacks)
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

type
  TOptionenform = class(TForm)
  published
    bild: TImage;
  private
    Drag: UIBASE.TWindowDragState;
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
    DisastersEnabledToggle: TOptionsDisastersEnabledToggle;
    HeaderLabel: UIBASE.TTextLabel;
    MusicVolumeLabel: UIBASE.TTextLabel;
    WaveVolumeLabel: UIBASE.TTextLabel;
    NewsVolumeLabel: UIBASE.TTextLabel;
    GameSpeedLabel: UIBASE.TTextLabel;
    NewsCategoryLabel: UIBASE.TTextLabel;
    OverlayLabel: UIBASE.TTextLabel;
    AutomaticActionsLabel: UIBASE.TTextLabel;
    OwnershipOverlayToggle: TOptionsOwnershipOverlayToggle;
    RatingOverlayToggle: TOptionsRatingOverlayToggle;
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

{$IFDEF EXPANDED}
uses {$IFDEF PLUS}PLUSVIEW, {$ENDIF}{$IFDEF WIN32}BACKGROU, {$ENDIF}
  WINPROCS, WINTYPES, SESSION, MODEBAR, HELP, MIDIPLAY, BAUMENU, SCHIRM, ENDE, WASNUN, PAUSE, GFX,
  DATMENU, WAVEFX, HIGHSCOR, SCHLUSS, CREDIT, ANIM, SOUND, MAP;
{$ELSE}
uses {$IFDEF WIN32}BACKGROU, {$ENDIF}
  WinProcs, WinTypes, MODEBAR, BAUMENU, MIDIPLAY, SCHIRM, ENDE, GFX, DATMENU, HIGHSCOR, SCHLUSS, CREDIT, WASNUN,
  PAUSE, HELP, ANIM, SOUND, WAVEFX, MAP;
{$ENDIF}

{ ADDRESS: ENGLISH 0x000c0151 }
{ ADDRESS: ERWEITERT 0x000c0151 }
{ ADDRESS: MAIN 0x000c0151 }
procedure TOptionsCloseButton.Activate;
begin
  TOptionenform(MAP.OptionsFormSlot.FormPtr).CloseOptionsWindow;
end;

{ ADDRESS: ENGLISH 0x000c0163 }
{ ADDRESS: ERWEITERT 0x000c0163 }
{ ADDRESS: MAIN 0x000c0163 }
procedure TOptionsDoneButton.Activate;
begin
  TOptionenform(MAP.OptionsFormSlot.FormPtr).CloseOptionsWindow;
end;

{ ADDRESS: ENGLISH 0x000c0175 }
{ ADDRESS: ERWEITERT 0x000c0175 }
{ ADDRESS: MAIN 0x000c0175 }
procedure TOptionsScoresButton.Activate;
begin
  HIGHSCOR.Thighscoreform(MAP.HighscoreFormPtr).ShowHighScoreWindow;
  HIGHSCOR.Thighscoreform(MAP.HighscoreFormPtr).ReturnToOptions := 1;
  TControl(MAP.HighscoreFormPtr).Enabled := True;
  TControl(MAP.OptionsFormSlot.FormPtr).Enabled := False;
end;

{ ADDRESS: ENGLISH 0x000c01ab }
{ ADDRESS: ERWEITERT 0x000c01ab }
{ ADDRESS: MAIN 0x000c01ab }
procedure TOptionsCreditsButton.Activate;
begin
  MAP.MapWorkspacePointers[MAP.CreditWindowSlot] := Pointer(TCreditform.Create(Application));
  CREDIT.TCreditform(MAP.MapWorkspacePointers[MAP.CreditWindowSlot]).ShowCredits;
end;

{ ADDRESS: ENGLISH 0x000c01dc }
{ ADDRESS: ERWEITERT 0x000c01dc }
{ ADDRESS: MAIN 0x000c01dc }
procedure TOptionsMusicEnabledToggle.Activate;
begin
  if Selected <> 0 then
    StartMusicPlayback
  else
    StopMusicPlayback;
{$IFDEF WIN32}
  Selected := DATEN.MusicOptionsView.Enabled;
{$ENDIF}
end;

var
  SelectedTrack: Word absolute MAP.SelectedMusicTrack;

{$F-}
{ ADDRESS: ENGLISH 0x000c01fa }
{ ADDRESS: ERWEITERT 0x000c01fa }
{ ADDRESS: MAIN 0x000c01fa }
procedure UpdateMusicTrackEnabled(TrackNumber: Word; var Enabled: Byte);
begin
  if TrackNumber - 1 = SelectedTrack then
    Enabled := 1
  else
    MAP.MusicTrackEnabledFlags[TrackNumber - 1] := Enabled;
end;
{$F+}

{ ADDRESS: ENGLISH 0x000c0224 }
{ ADDRESS: ERWEITERT 0x000c0224 }
{ ADDRESS: MAIN 0x000c0224 }
procedure TOptionsTrack1EnabledToggle.Activate;
begin
  UpdateMusicTrackEnabled(1, Selected);
end;

{ ADDRESS: ENGLISH 0x000c0239 }
{ ADDRESS: ERWEITERT 0x000c0239 }
{ ADDRESS: MAIN 0x000c0239 }
procedure TOptionsTrack2EnabledToggle.Activate;
begin
  UpdateMusicTrackEnabled(2, Selected);
end;

{ ADDRESS: ENGLISH 0x000c024e }
{ ADDRESS: ERWEITERT 0x000c024e }
{ ADDRESS: MAIN 0x000c024e }
procedure TOptionsTrack3EnabledToggle.Activate;
begin
  UpdateMusicTrackEnabled(3, Selected);
end;

{ ADDRESS: ENGLISH 0x000c0263 }
{ ADDRESS: ERWEITERT 0x000c0263 }
{ ADDRESS: MAIN 0x000c0263 }
procedure TOptionsTrack4EnabledToggle.Activate;
begin
  UpdateMusicTrackEnabled(4, Selected);
end;

{ ADDRESS: ENGLISH 0x000c0278 }
{ ADDRESS: ERWEITERT 0x000c0278 }
{ ADDRESS: MAIN 0x000c0278 }
procedure TOptionsTrack5EnabledToggle.Activate;
begin
  UpdateMusicTrackEnabled(5, Selected);
end;

{ ADDRESS: ENGLISH 0x000c028d }
{ ADDRESS: ERWEITERT 0x000c028d }
{ ADDRESS: MAIN 0x000c028d }
procedure TOptionsTrack6EnabledToggle.Activate;
begin
  UpdateMusicTrackEnabled(6, Selected);
end;

{ ADDRESS: ENGLISH 0x000c02a2 }
{ ADDRESS: ERWEITERT 0x000c02a2 }
{ ADDRESS: MAIN 0x000c02a2 }
procedure TOptionsTrack7EnabledToggle.Activate;
begin
  UpdateMusicTrackEnabled(7, Selected);
end;

{$F-}
{ ADDRESS: ENGLISH 0x000c02b7 }
{ ADDRESS: ERWEITERT 0x000c02b7 }
{ ADDRESS: MAIN 0x000c02b7 }
procedure SelectMusicTrack(TrackNumber: Word; var Selected: Byte);
type
  PBackgroundMusicPlayerView = ^TBackgroundMusicPlayerView;
  TBackgroundMusicPlayerView = packed record
    FormFieldsAndLeadingControls: array[1..VclFormBytes + 12] of Byte;
    Player: TMediaPlayer;
  end;
var
  Music: PBackgroundMusicPlayerView absolute MAP.BackgroundFormPtr;
  { Logical $31d6..$3231 is seven 13-byte rows in adjacent DATAVAL chunks. }
  Playlist: SCHLUSS.TMidiPlaylistNamesView absolute SCHLUSS.Data3000;
begin
  if MAP.MusicTrackEnabledFlags[TrackNumber - 1] <> 0 then
  begin
    with TOptionenform(MAP.OptionsFormSlot.FormPtr) do
    begin
      if TrackNumber <> 1 then Track1SelectionToggle.ClearSelection(bild);
      if TrackNumber <> 2 then Track2SelectionToggle.ClearSelection(bild);
      if TrackNumber <> 3 then Track3SelectionToggle.ClearSelection(bild);
      if TrackNumber <> 4 then Track4SelectionToggle.ClearSelection(bild);
      if TrackNumber <> 5 then Track5SelectionToggle.ClearSelection(bild);
      if TrackNumber <> 6 then Track6SelectionToggle.ClearSelection(bild);
      if TrackNumber <> 7 then Track7SelectionToggle.ClearSelection(bild);
    end;
    if DATEN.MusicOptionsView.Enabled <> 0 then
    begin
{$IFDEF WIN32}
      BACKGROU.CloseOpenMidiPlayer;
{$ELSE}
      Music^.Player.Stop;
      Music^.Player.Eject;
      Music^.Player.Close;
{$ENDIF}
    end;
    SelectedTrack := TrackNumber - 1;
    Music^.Player.FileName := MAP.MusicDirectoryView.Directory + Playlist.TrackFileNames[TrackNumber - 1];
    if DATEN.MusicOptionsView.Enabled <> 0 then
    begin
{$IFDEF WIN32}
      if BACKGROU.TryOpenMidiPlayer then BACKGROU.PlayOpenMidiPlayer;
      TOptionenform(MAP.OptionsFormSlot.FormPtr).MusicEnabledToggle.Selected := DATEN.MusicOptionsView.Enabled;
{$ELSE}
      Music^.Player.Open;
      Music^.Player.Play;
{$ENDIF}
    end;
  end
  else
    Selected := 0;
end;
{$F+}

{ ADDRESS: ENGLISH 0x000c044f }
{ ADDRESS: ERWEITERT 0x000c044f }
{ ADDRESS: MAIN 0x000c044f }
procedure TOptionsTrack1SelectionToggle.Activate;
begin
  SelectMusicTrack(1, Selected);
end;

{ ADDRESS: ENGLISH 0x000c0464 }
{ ADDRESS: ERWEITERT 0x000c0464 }
{ ADDRESS: MAIN 0x000c0464 }
procedure TOptionsTrack2SelectionToggle.Activate;
begin
  SelectMusicTrack(2, Selected);
end;

{ ADDRESS: ENGLISH 0x000c0479 }
{ ADDRESS: ERWEITERT 0x000c0479 }
{ ADDRESS: MAIN 0x000c0479 }
procedure TOptionsTrack3SelectionToggle.Activate;
begin
  SelectMusicTrack(3, Selected);
end;

{ ADDRESS: ENGLISH 0x000c048e }
{ ADDRESS: ERWEITERT 0x000c048e }
{ ADDRESS: MAIN 0x000c048e }
procedure TOptionsTrack4SelectionToggle.Activate;
begin
  SelectMusicTrack(4, Selected);
end;

{ ADDRESS: ENGLISH 0x000c04a3 }
{ ADDRESS: ERWEITERT 0x000c04a3 }
{ ADDRESS: MAIN 0x000c04a3 }
procedure TOptionsTrack5SelectionToggle.Activate;
begin
  SelectMusicTrack(5, Selected);
end;

{ ADDRESS: ENGLISH 0x000c04b8 }
{ ADDRESS: ERWEITERT 0x000c04b8 }
{ ADDRESS: MAIN 0x000c04b8 }
procedure TOptionsTrack6SelectionToggle.Activate;
begin
  SelectMusicTrack(6, Selected);
end;

{ ADDRESS: ENGLISH 0x000c04cd }
{ ADDRESS: ERWEITERT 0x000c04cd }
{ ADDRESS: MAIN 0x000c04cd }
procedure TOptionsTrack7SelectionToggle.Activate;
begin
  SelectMusicTrack(7, Selected);
end;

{ ADDRESS: ENGLISH 0x000c04e2 }
{ ADDRESS: ERWEITERT 0x000c04e2 }
{ ADDRESS: MAIN 0x000c04e2 }
procedure TOptionsMidiVolumeSlider.Activate;
begin
  SetMidiOutputVolume(Value);
end;

{ ADDRESS: ENGLISH 0x000c04f9 }
{ ADDRESS: ERWEITERT 0x000c04f9 }
{ ADDRESS: MAIN 0x000c04f9 }
procedure TOptionsSoundEffectsEnabledToggle.Activate;
begin
  GameFeatureFlags[FeatureSoundEffects] := Selected;
end;

{ ADDRESS: ENGLISH 0x000c050b }
{ ADDRESS: ERWEITERT 0x000c050b }
{ ADDRESS: MAIN 0x000c050b }
procedure TOptionsWaveVolumeSlider.Activate;
begin
  SetWaveOutputVolume(Value);
end;

{ ADDRESS: ENGLISH 0x000c0522 }
{ ADDRESS: ERWEITERT 0x000c0522 }
{ ADDRESS: MAIN 0x000c0522 }
procedure TOptionsNewsAudioEnabledToggle.Activate;
begin
  NewsAudioAndPauseFlags[NewsAudioEnabledFlag] := Selected;
end;

{ ADDRESS: ENGLISH 0x000c0534 }
{ ADDRESS: ERWEITERT 0x000c0534 }
{ ADDRESS: MAIN 0x000c0534 }
procedure TOptionsNewsVolumeSlider.Activate;
begin
  MAP.NewsVolume := Value;
end;

{ ADDRESS: ENGLISH 0x000c054d }
{ ADDRESS: ERWEITERT 0x000c054d }
{ ADDRESS: MAIN 0x000c054d }
procedure TOptionsNewsCategory0EnabledToggle.Activate;
begin
  NewsCategoryFlags01[0] := Selected;
end;

{ ADDRESS: ENGLISH 0x000c055f }
{ ADDRESS: ERWEITERT 0x000c055f }
{ ADDRESS: MAIN 0x000c055f }
procedure TOptionsNewsCategory1EnabledToggle.Activate;
begin
  NewsCategoryFlags01[1] := Selected;
end;

{ ADDRESS: ENGLISH 0x000c0571 }
{ ADDRESS: ERWEITERT 0x000c0571 }
{ ADDRESS: MAIN 0x000c0571 }
procedure TOptionsNewsCategory2EnabledToggle.Activate;
begin
  NewsCategoryFlags23[0] := Selected;
end;

{ ADDRESS: ENGLISH 0x000c0583 }
{ ADDRESS: ERWEITERT 0x000c0583 }
{ ADDRESS: MAIN 0x000c0583 }
procedure TOptionsNewsCategory3EnabledToggle.Activate;
begin
  NewsCategoryFlags23[1] := Selected;
end;

{ ADDRESS: ENGLISH 0x000c0595 }
{ ADDRESS: ERWEITERT 0x000c0595 }
{ ADDRESS: MAIN 0x000c0595 }
procedure TOptionsAutoFinanceDisplayToggle.Activate;
begin
  GameFeatureFlags[FeatureAutoFinanceDisplay] := Selected;
end;

{ ADDRESS: ENGLISH 0x000c05a7 }
{ ADDRESS: ERWEITERT 0x000c05a7 }
{ ADDRESS: MAIN 0x000c05a7 }
procedure TOptionsAuctionStartPromptToggle.Activate;
begin
  GameFeatureFlags[FeatureAuctionStartPrompt] := Selected;
end;

{ ADDRESS: ENGLISH 0x000c05b9 }
{ ADDRESS: ERWEITERT 0x000c05b9 }
{ ADDRESS: MAIN 0x000c05b9 }
procedure TOptionsContextHintsEnabledToggle.Activate;
begin
  GameFeatureFlags[FeatureContextHints] := Selected;
end;

{ ADDRESS: ENGLISH 0x000c05cb }
{ ADDRESS: ERWEITERT 0x000c05cb }
{ ADDRESS: MAIN 0x000c05cb }
procedure TOptionsAnimationsEnabledToggle.Activate;
begin
{$IFDEF PLUS}
  if LanMatch then Exit;
{$ENDIF}
  DATEN.ActorProcessingOptions.AnimationsEnabled := Selected;
  if DATEN.ActorProcessingOptions.AnimationsEnabled <> 0 then
    ANIM.ShowFilteredActorKinds
  else
    ANIM.HideFilteredActorKinds;
  if DATEN.ActorProcessingOptions.AnimationsEnabled <> 0 then
    ANIM.RenderAnimationFrame
  else
  begin
    SCHIRM.THauptschirm(MAP.MainScreenFormPtr).RedrawMainMap;
    SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Refresh;
  end;
end;

{ ADDRESS: ENGLISH 0x000c0619 }
{ ADDRESS: ERWEITERT 0x000c0619 }
{ ADDRESS: MAIN 0x000c0619 }
procedure TOptionsGameSpeedSlider.Activate;
begin
  DATEN.GameSpeedPeriod := 100 - Value;
end;

{ ADDRESS: ENGLISH 0x000c0637 }
{ ADDRESS: ERWEITERT 0x000c0637 }
{ ADDRESS: MAIN 0x000c0637 }
procedure TOptionsDisastersEnabledToggle.Activate;
begin
  GameFeatureFlags[FeatureDisasters] := Selected;
  if Selected = 0 then
    PlayerRatingPenaltyFlag := 1;
end;

{ ADDRESS: ENGLISH 0x000c0656 }
{ ADDRESS: ERWEITERT 0x000c0656 }
{ ADDRESS: MAIN 0x000c0656 }
procedure TOptionsOwnershipOverlayToggle.Activate;
begin
  DATEN.MapOverlayFlags[MapOverlayOwnership] := 1;
  DATEN.MapOverlayFlags[MapOverlayRating] := 0;
  with TOptionenform(MAP.OptionsFormSlot.FormPtr) do
  begin
    RatingOverlayToggle.ClearSelection(bild);
    NoOverlayToggle.ClearSelection(bild);
  end;
  SCHIRM.THauptschirm(MAP.MainScreenFormPtr).RedrawMainMap;
  SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Refresh;
end;

{ ADDRESS: ENGLISH 0x000c06ba }
{ ADDRESS: ERWEITERT 0x000c06ba }
{ ADDRESS: MAIN 0x000c06ba }
procedure TOptionsRatingOverlayToggle.Activate;
begin
  DATEN.MapOverlayFlags[MapOverlayOwnership] := 0;
  DATEN.MapOverlayFlags[MapOverlayRating] := 1;
  with TOptionenform(MAP.OptionsFormSlot.FormPtr) do
  begin
    OwnershipOverlayToggle.ClearSelection(bild);
    NoOverlayToggle.ClearSelection(bild);
  end;
  SCHIRM.THauptschirm(MAP.MainScreenFormPtr).RedrawMainMap;
  SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Refresh;
end;

{ ADDRESS: ENGLISH 0x000c071e }
{ ADDRESS: ERWEITERT 0x000c071e }
{ ADDRESS: MAIN 0x000c071e }
procedure TOptionsNoOverlayToggle.Activate;
begin
  DATEN.MapOverlayFlags[MapOverlayOwnership] := 0;
  DATEN.MapOverlayFlags[MapOverlayRating] := 0;
  with TOptionenform(MAP.OptionsFormSlot.FormPtr) do
  begin
    OwnershipOverlayToggle.ClearSelection(bild);
    RatingOverlayToggle.ClearSelection(bild);
  end;
  SCHIRM.THauptschirm(MAP.MainScreenFormPtr).RedrawMainMap;
  SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Refresh;
end;

{ ADDRESS: ENGLISH 0x000c0782 }
{ ADDRESS: ERWEITERT 0x000c0782 }
{ ADDRESS: MAIN 0x000c0782 }
procedure TOptionenform.FormShow(Sender: TObject);
begin
end;

{ ADDRESS: ENGLISH 0x000c0789 }
{ ADDRESS: ERWEITERT 0x000c0789 }
{ ADDRESS: MAIN 0x000c0789 }
procedure TOptionenform.ShowOptionsWindow;
begin
  DATEN.SaveAndDisableOtherWindows(DATEN.WindowIndexOptions);
  HELP.THelpform(MAP.ContextHintFormSlot.FormPointer).CollapseControlHeight;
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
  SoundEffectsEnabledToggle.Selected := DATEN.GameFeatureFlags[FeatureSoundEffects];
  WaveVolumeSlider.Minimum := 0;
  WaveVolumeSlider.Maximum := 100;
  if DATEN.GameFeatureFlags[FeatureWaveAudioAvailable] <> 0 then
    WaveVolumeSlider.Value := MAP.WaveEffectsVolume
  else
    WaveVolumeSlider.Value := WaveVolumeSlider.Minimum;
  NewsAudioEnabledToggle.Selected := DATEN.NewsAudioAndPauseFlags[NewsAudioEnabledFlag];
  NewsVolumeSlider.Minimum := 0;
  NewsVolumeSlider.Maximum := 100;
  NewsVolumeSlider.Value := MAP.NewsVolume;
  NewsCategory0EnabledToggle.Selected := DATEN.NewsCategoryFlags01[0];
  NewsCategory1EnabledToggle.Selected := DATEN.NewsCategoryFlags01[1];
  NewsCategory2EnabledToggle.Selected := DATEN.NewsCategoryFlags23[0];
  NewsCategory3EnabledToggle.Selected := DATEN.NewsCategoryFlags23[1];
  AutoFinanceDisplayToggle.Selected := DATEN.GameFeatureFlags[FeatureAutoFinanceDisplay];
  AuctionStartPromptToggle.Selected := DATEN.GameFeatureFlags[FeatureAuctionStartPrompt];
  ContextHintsEnabledToggle.Selected := DATEN.GameFeatureFlags[FeatureContextHints];
  AnimationsEnabledToggle.Selected := DATEN.ActorProcessingOptions.AnimationsEnabled;
  GameSpeedSlider.Value := 100 - DATEN.GameSpeedPeriod;
  GameSpeedSlider.Minimum := 80;
  GameSpeedSlider.Maximum := 99;
  DisastersEnabledToggle.Selected := DATEN.GameFeatureFlags[FeatureDisasters];
  OwnershipOverlayToggle.Selected := DATEN.MapOverlayFlags[MapOverlayOwnership];
  RatingOverlayToggle.Selected := DATEN.MapOverlayFlags[MapOverlayRating];
  NoOverlayToggle.Selected :=
    Ord((DATEN.MapOverlayFlags[MapOverlayOwnership] = 0) and (DATEN.MapOverlayFlags[MapOverlayRating] = 0));
{$IFDEF PLUS}
  LogicalCanvas(bild).Draw(0, 0, BackgroundBitmap);
{$ELSE}
  bild.Canvas.Draw(0, 0, BackgroundBitmap);
{$ENDIF}
  CloseButton.Enable(bild);
  DoneButton.Enable(bild);
  ScoresButton.Enable(bild);
  CreditsButton.Enable(bild);
  MusicEnabledToggle.Enable(bild);
  Track1EnabledToggle.Enable(bild);
  Track2EnabledToggle.Enable(bild);
  Track3EnabledToggle.Enable(bild);
  Track4EnabledToggle.Enable(bild);
  Track5EnabledToggle.Enable(bild);
  Track6EnabledToggle.Enable(bild);
  Track7EnabledToggle.Enable(bild);
  Track1SelectionToggle.Enable(bild);
  Track2SelectionToggle.Enable(bild);
  Track3SelectionToggle.Enable(bild);
  Track4SelectionToggle.Enable(bild);
  Track5SelectionToggle.Enable(bild);
  Track6SelectionToggle.Enable(bild);
  Track7SelectionToggle.Enable(bild);
  MidiVolumeSlider.Enable(bild);
  SoundEffectsEnabledToggle.Enable(bild);
  WaveVolumeSlider.Enable(bild);
  NewsAudioEnabledToggle.Enable(bild);
  NewsVolumeSlider.Enable(bild);
  NewsCategory0EnabledToggle.Enable(bild);
  NewsCategory1EnabledToggle.Enable(bild);
  NewsCategory2EnabledToggle.Enable(bild);
  NewsCategory3EnabledToggle.Enable(bild);
  AutoFinanceDisplayToggle.Enable(bild);
{$IFDEF PLUS}
  { A LAN game has no auctions or disasters, its guest shows the host's figures, and the host's game keeps the time. }
  if not LanMatch then
{$ENDIF}
  AuctionStartPromptToggle.Enable(bild);
  ContextHintsEnabledToggle.Enable(bild);
{$IFDEF PLUS}
  if not LanMatch then
{$ENDIF}
  AnimationsEnabledToggle.Enable(bild);
{$IFDEF PLUS}
  if not LanGuest then
{$ENDIF}
  GameSpeedSlider.Enable(bild);
{$IFDEF PLUS}
  if not LanMatch then
{$ENDIF}
  DisastersEnabledToggle.Enable(bild);
  OwnershipOverlayToggle.Enable(bild);
  RatingOverlayToggle.Enable(bild);
  NoOverlayToggle.Enable(bild);
  HeaderLabel.Enable(bild);
  MusicVolumeLabel.Enable(bild);
  WaveVolumeLabel.Enable(bild);
  NewsVolumeLabel.Enable(bild);
{$IFDEF PLUS}
  if not LanGuest then
{$ENDIF}
  GameSpeedLabel.Enable(bild);
  NewsCategoryLabel.Enable(bild);
  OverlayLabel.Enable(bild);
  AutomaticActionsLabel.Enable(bild);
  Show;
end;

{ ADDRESS: ENGLISH 0x000c0e79 }
{ ADDRESS: ERWEITERT 0x000c0e79 }
{ ADDRESS: MAIN 0x000c0e79 }
procedure TOptionenform.FormHide(Sender: TObject);
begin
end;

{ ADDRESS: ENGLISH 0x000c0e80 }
{ ADDRESS: ERWEITERT 0x000c0e80 }
{ ADDRESS: MAIN 0x000c0e80 }
procedure TOptionenform.CloseOptionsWindow;
begin
  Hide;
  DATEN.RestoreWindowEnabledStates;
  DeactivateModeButton(ModeButtonOptions);
  ReleaseOptionsBitmaps;
  SCHIRM.ResumeMainAnimationTimer;
  TForm(MAP.MainScreenFormPtr).SetFocus;
  Close;
end;

{ ADDRESS: ENGLISH 0x000c0ed0 }
{ ADDRESS: ERWEITERT 0x000c0ed0 }
{ ADDRESS: MAIN 0x000c0ed0 }
procedure TOptionenform.LoadOptionsText;
var
  OptionsFile: System.Text;
  CaptionText: string;
{$IFDEF PLUS}
  TrackNames: array[1..7] of string;
  TrackIndex, CharIndex: Integer;
  ValidTracks, HasVisible: Boolean;
{$ENDIF}
begin
  {$I-}
  System.Assign(OptionsFile, MAP.TextDirectory + 'Optionen.txt');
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
  RatingOverlayToggle.Text := CaptionText;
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
  DisastersEnabledToggle.Text := CaptionText;
  System.ReadLn(OptionsFile, CaptionText);
  DoneButton.Text := CaptionText;
  System.ReadLn(OptionsFile, CaptionText);
  ScoresButton.Text := CaptionText;
  System.ReadLn(OptionsFile, CaptionText);
  CreditsButton.Text := CaptionText;
{$IFDEF PLUS}
  { Free-data Optionen.txt appends exactly 7 non-empty track names after line 26.
    Retail German Optionen.txt has a blank line 27 followed by leftover dev strings;
    keep the built-in track names unless all 7 lines are non-empty and nothing non-empty follows. }
  ValidTracks := True;
  for TrackIndex := 1 to 7 do
    if System.Eof(OptionsFile) then
      ValidTracks := False
    else
    begin
      System.ReadLn(OptionsFile, TrackNames[TrackIndex]);
      HasVisible := False;
      for CharIndex := 1 to Length(TrackNames[TrackIndex]) do
        if TrackNames[TrackIndex][CharIndex] > ' ' then HasVisible := True;
      if not HasVisible then ValidTracks := False;
    end;
  while ValidTracks and not System.Eof(OptionsFile) do
  begin
    System.ReadLn(OptionsFile, CaptionText);
    for CharIndex := 1 to Length(CaptionText) do
      if CaptionText[CharIndex] > ' ' then ValidTracks := False;
  end;
  if ValidTracks then
  begin
    Track1EnabledToggle.Text := TrackNames[1];
    Track2EnabledToggle.Text := TrackNames[2];
    Track3EnabledToggle.Text := TrackNames[3];
    Track4EnabledToggle.Text := TrackNames[4];
    Track5EnabledToggle.Text := TrackNames[5];
    Track6EnabledToggle.Text := TrackNames[6];
    Track7EnabledToggle.Text := TrackNames[7];
  end;
{$ENDIF}
  System.Close(OptionsFile);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x000c14f1 }
{ ADDRESS: ERWEITERT 0x000c14f1 }
{ ADDRESS: MAIN 0x000c14f1 }
procedure TOptionenform.InitializeOptionsWindow;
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
    @MAP.SharedButtonBitmaps[MAP.SharedBitmapClose],
    @MAP.SharedButtonBitmaps[MAP.SharedBitmapClosePressed], '', GFX.FontBody, 0, 0, 16, 16);
  PNativeOptionsDoneButton(@DoneButton)^.Initialize(
    @ButtonBitmap, @ButtonPressedBitmap, '', GFX.FontBody, 179, 344, 150, 22);
  PNativeOptionsScoresButton(@ScoresButton)^.Initialize(
    @SmallButtonBitmap, @SmallButtonPressedBitmap, '', GFX.FontBody, 179, 318, 70, 22);
  PNativeOptionsCreditsButton(@CreditsButton)^.Initialize(
    @SmallButtonBitmap, @SmallButtonPressedBitmap, '', GFX.FontBody, 259, 318, 70, 22);
  PNativeOptionsMusicEnabledToggle(@MusicEnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 12, 24, 122, 16);
  PNativeOptionsTrack1EnabledToggle(@Track1EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, 'Anotrian', GFX.TextAlignLeft, GFX.FontBody, 12, 44, 122, 16);
  PNativeOptionsTrack2EnabledToggle(@Track2EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, 'Dub''o''What?', GFX.TextAlignLeft, GFX.FontBody, 12, 62, 122, 16);
  PNativeOptionsTrack3EnabledToggle(@Track3EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, 'Floatin''', GFX.TextAlignLeft, GFX.FontBody, 12, 80, 122, 16);
  PNativeOptionsTrack4EnabledToggle(@Track4EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, 'Samba do...', GFX.TextAlignLeft, GFX.FontBody, 12, 98, 122, 16);
  PNativeOptionsTrack5EnabledToggle(@Track5EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, 'Ukanchi', GFX.TextAlignLeft, GFX.FontBody, 12, 116, 122, 16);
  PNativeOptionsTrack6EnabledToggle(@Track6EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, 'Cuban Memories', GFX.TextAlignLeft, GFX.FontBody, 12, 134, 122, 16);
  PNativeOptionsTrack7EnabledToggle(@Track7EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, 'Holiday Island', GFX.TextAlignLeft, GFX.FontBody, 12, 152, 122, 16);
  PNativeOptionsTrack1SelectionToggle(@Track1SelectionToggle)^.Initialize(
    @SelectionBitmap, @SelectedSelectionBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 146, 44, 16, 16);
  PNativeOptionsTrack2SelectionToggle(@Track2SelectionToggle)^.Initialize(
    @SelectionBitmap, @SelectedSelectionBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 146, 62, 16, 16);
  PNativeOptionsTrack3SelectionToggle(@Track3SelectionToggle)^.Initialize(
    @SelectionBitmap, @SelectedSelectionBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 146, 80, 16, 16);
  PNativeOptionsTrack4SelectionToggle(@Track4SelectionToggle)^.Initialize(
    @SelectionBitmap, @SelectedSelectionBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 146, 98, 16, 16);
  PNativeOptionsTrack5SelectionToggle(@Track5SelectionToggle)^.Initialize(
    @SelectionBitmap, @SelectedSelectionBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 146, 116, 16, 16);
  PNativeOptionsTrack6SelectionToggle(@Track6SelectionToggle)^.Initialize(
    @SelectionBitmap, @SelectedSelectionBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 146, 134, 16, 16);
  PNativeOptionsTrack7SelectionToggle(@Track7SelectionToggle)^.Initialize(
    @SelectionBitmap, @SelectedSelectionBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 146, 152, 16, 16);
  PNativeOptionsMidiVolumeSlider(@MidiVolumeSlider)^.Initialize(
    @SliderDecreaseBitmap, @SliderIncreaseBitmap, @SliderDecreasePressedBitmap, @SliderIncreasePressedBitmap,
    @SliderThumbBitmap, @SliderTrackBitmap, 12, 190, 151, 16);
  PNativeOptionsSoundEffectsEnabledToggle(@SoundEffectsEnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 12, 215, 122, 16);
  PNativeOptionsWaveVolumeSlider(@WaveVolumeSlider)^.Initialize(
    @SliderDecreaseBitmap, @SliderIncreaseBitmap, @SliderDecreasePressedBitmap, @SliderIncreasePressedBitmap,
    @SliderThumbBitmap, @SliderTrackBitmap, 12, 251, 151, 16);
  PNativeOptionsNewsAudioEnabledToggle(@NewsAudioEnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 12, 275, 122, 16);
  PNativeOptionsNewsVolumeSlider(@NewsVolumeSlider)^.Initialize(
    @SliderDecreaseBitmap, @SliderIncreaseBitmap, @SliderDecreasePressedBitmap, @SliderIncreasePressedBitmap,
    @SliderThumbBitmap, @SliderTrackBitmap, 12, 311, 151, 16);
  PNativeOptionsNewsCategory0EnabledToggle(@NewsCategory0EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 179, 42, 122, 16);
  PNativeOptionsNewsCategory1EnabledToggle(@NewsCategory1EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 179, 60, 122, 16);
  PNativeOptionsNewsCategory2EnabledToggle(@NewsCategory2EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 179, 78, 122, 16);
  PNativeOptionsNewsCategory3EnabledToggle(@NewsCategory3EnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 179, 96, 122, 16);
  PNativeOptionsAutoFinanceDisplayToggle(@AutoFinanceDisplayToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 179, 217, 122, 16);
  PNativeOptionsAuctionStartPromptToggle(@AuctionStartPromptToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 179, 235, 122, 16);
  PNativeOptionsContextHintsEnabledToggle(@ContextHintsEnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 179, 253, 122, 16);
  PNativeOptionsAnimationsEnabledToggle(@AnimationsEnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 179, 271, 122, 16);
  PNativeOptionsGameSpeedSlider(@GameSpeedSlider)^.Initialize(
    @SliderDecreaseBitmap, @SliderIncreaseBitmap, @SliderDecreasePressedBitmap, @SliderIncreasePressedBitmap,
    @SliderThumbBitmap, @SliderTrackBitmap, 12, 353, 151, 16);
  PNativeOptionsDisastersEnabledToggle(@DisastersEnabledToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 179, 295, 122, 16);
  PNativeOptionsOwnershipOverlayToggle(@OwnershipOverlayToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 179, 139, 122, 16);
  PNativeOptionsRatingOverlayToggle(@RatingOverlayToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 179, 157, 122, 16);
  PNativeOptionsNoOverlayToggle(@NoOverlayToggle)^.Initialize(
    @ToggleBitmap, @ToggleSelectedBitmap, '', GFX.TextAlignLeft, GFX.FontBody, 179, 175, 122, 16);
  DATEN.PNativeTextLabel(@HeaderLabel)^.Initialize('', GFX.TextAlignCenter, GFX.FontTitle, 16, 0, 326, 16);
  DATEN.PNativeTextLabel(@MusicVolumeLabel)^.Initialize('', GFX.TextAlignLeft, GFX.FontBody, 24, 172, 150, 16);
  DATEN.PNativeTextLabel(@WaveVolumeLabel)^.Initialize('', GFX.TextAlignLeft, GFX.FontBody, 24, 233, 150, 16);
  DATEN.PNativeTextLabel(@NewsVolumeLabel)^.Initialize('', GFX.TextAlignLeft, GFX.FontBody, 24, 293, 150, 16);
  DATEN.PNativeTextLabel(@GameSpeedLabel)^.Initialize('', GFX.TextAlignLeft, GFX.FontBody, 24, 335, 150, 16);
  DATEN.PNativeTextLabel(@NewsCategoryLabel)^.Initialize('', GFX.TextAlignLeft, GFX.FontBody, 179, 23, 150, 16);
  DATEN.PNativeTextLabel(@OverlayLabel)^.Initialize('', GFX.TextAlignLeft, GFX.FontBody, 179, 120, 150, 16);
  DATEN.PNativeTextLabel(@AutomaticActionsLabel)^.Initialize('', GFX.TextAlignLeft, GFX.FontBody, 179, 198, 150, 16);
  Height := 377;
  Width := 342;
  bild.Height := 377;
  bild.Width := 342;
  bild.Top := 0;
  bild.Left := 0;
{$IFDEF PLUS}
  Top := (Integer(MAP.DisplayHeight) - Height) div 2;
{$ELSE}
  Top := 0;
{$ENDIF}
  Left := (Integer(MAP.DisplayWidth) - Width) div 2;
{$IFDEF PLUS}
  PrepareScaledBitmap(bild);
  ScalePanel(Self, bild);
{$ENDIF}
  LoadOptionsText;
end;

{ ADDRESS: ENGLISH 0x000c231c }
{ ADDRESS: ERWEITERT 0x000c231c }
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

{ ADDRESS: ENGLISH 0x000c2404 }
{ ADDRESS: ERWEITERT 0x000c2404 }
{ ADDRESS: MAIN 0x000c2404 }
procedure TOptionenform.bildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  Drag.Active := 0;
  if CloseButton.HandleMouseDown(X, Y, bild) or DoneButton.HandleMouseDown(X, Y, bild) or
    ScoresButton.HandleMouseDown(X, Y, bild) or CreditsButton.HandleMouseDown(X, Y, bild) or
    Boolean(MusicEnabledToggle.ToggleAtPoint(X, Y, bild)) or
    Boolean(Track1EnabledToggle.ToggleAtPoint(X, Y, bild)) or
    Boolean(Track2EnabledToggle.ToggleAtPoint(X, Y, bild)) or
    Boolean(Track3EnabledToggle.ToggleAtPoint(X, Y, bild)) or
    Boolean(Track4EnabledToggle.ToggleAtPoint(X, Y, bild)) or
    Boolean(Track5EnabledToggle.ToggleAtPoint(X, Y, bild)) or
    Boolean(Track6EnabledToggle.ToggleAtPoint(X, Y, bild)) or
    Boolean(Track7EnabledToggle.ToggleAtPoint(X, Y, bild)) or
    Track1SelectionToggle.SelectAtPoint(X, Y, bild) or
    Track2SelectionToggle.SelectAtPoint(X, Y, bild) or
    Track3SelectionToggle.SelectAtPoint(X, Y, bild) or
    Track4SelectionToggle.SelectAtPoint(X, Y, bild) or
    Track5SelectionToggle.SelectAtPoint(X, Y, bild) or
    Track6SelectionToggle.SelectAtPoint(X, Y, bild) or
    Track7SelectionToggle.SelectAtPoint(X, Y, bild) or
    MidiVolumeSlider.HandleMouseDown(X, Y, bild) or
    Boolean(SoundEffectsEnabledToggle.ToggleAtPoint(X, Y, bild)) or
    WaveVolumeSlider.HandleMouseDown(X, Y, bild) or
    Boolean(NewsAudioEnabledToggle.ToggleAtPoint(X, Y, bild)) or
    NewsVolumeSlider.HandleMouseDown(X, Y, bild) or
    Boolean(NewsCategory0EnabledToggle.ToggleAtPoint(X, Y, bild)) or
    Boolean(NewsCategory1EnabledToggle.ToggleAtPoint(X, Y, bild)) or
    Boolean(NewsCategory2EnabledToggle.ToggleAtPoint(X, Y, bild)) or
    Boolean(NewsCategory3EnabledToggle.ToggleAtPoint(X, Y, bild)) or
    Boolean(AutoFinanceDisplayToggle.ToggleAtPoint(X, Y, bild)) or
    Boolean(AuctionStartPromptToggle.ToggleAtPoint(X, Y, bild)) or
    Boolean(ContextHintsEnabledToggle.ToggleAtPoint(X, Y, bild)) or
    Boolean(AnimationsEnabledToggle.ToggleAtPoint(X, Y, bild)) or
    GameSpeedSlider.HandleMouseDown(X, Y, bild) or
    Boolean(DisastersEnabledToggle.ToggleAtPoint(X, Y, bild)) or
    OwnershipOverlayToggle.SelectAtPoint(X, Y, bild) or
    RatingOverlayToggle.SelectAtPoint(X, Y, bild) or
    NoOverlayToggle.SelectAtPoint(X, Y, bild) then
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
      Height := 16{$IFDEF PLUS} * UIScale{$ENDIF};
    end;
    Drag.Latched := Ord(ssDouble in Shift);
  end;
end;

{ ADDRESS: ENGLISH 0x000c29f0 }
{ ADDRESS: ERWEITERT 0x000c29f0 }
{ ADDRESS: MAIN 0x000c29f0 }
procedure TOptionenform.bildMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if MidiVolumeSlider.HandleMouseMove(X, Y, bild) or
    WaveVolumeSlider.HandleMouseMove(X, Y, bild) or
    NewsVolumeSlider.HandleMouseMove(X, Y, bild) or
    GameSpeedSlider.HandleMouseMove(X, Y, bild) then
    bild.Refresh
  else if Drag.Active <> 0 then
    if ssLeft in Shift then
    begin
      GetCursorPos(PPoint(@Drag.CurrentX)^);
      Left := GFX.MinInt32(Integer(MAP.DisplayWidth) - Width, GFX.MaxInt32(0, Drag.CurrentX - Drag.OriginX));
      Top := GFX.MinInt32(Integer(MAP.DisplayHeight) - Height, GFX.MaxInt32(0, Drag.CurrentY - Drag.OriginY));
    end;
end;

{ ADDRESS: ENGLISH 0x000c2b17 }
{ ADDRESS: ERWEITERT 0x000c2b17 }
{ ADDRESS: MAIN 0x000c2b17 }
procedure TOptionenform.bildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if CloseButton.HandleMouseUp(X, Y, bild) or DoneButton.HandleMouseUp(X, Y, bild) or
    ScoresButton.HandleMouseUp(X, Y, bild) or CreditsButton.HandleMouseUp(X, Y, bild) or
    MidiVolumeSlider.HandleMouseUp(X, Y, bild) or
    WaveVolumeSlider.HandleMouseUp(X, Y, bild) or
    NewsVolumeSlider.HandleMouseUp(X, Y, bild) or
    GameSpeedSlider.HandleMouseUp(X, Y, bild) then
    bild.Refresh
  else if (Drag.Active <> 0) and (Drag.Latched = 0) then
    Height := Drag.SavedHeight;
end;

{ ADDRESS: ENGLISH 0x000c2c72 }
{ ADDRESS: ERWEITERT 0x000c2c72 }
{ ADDRESS: MAIN 0x000c2c72 }
procedure TOptionenform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Shift = []) or (Shift = [ssShift]) then
    case Key of
      { kept: this label order is the native compare order; sorting the labels changes the generated code. }
      VK_ESCAPE, VK_RETURN: CloseButton.Activate;
      VK_SPACE: CreditsButton.Activate;
      Ord('T'): ScoresButton.Activate;
      Ord('M'): MusicEnabledToggle.Toggle(bild);
      Ord('1'): Track1EnabledToggle.Toggle(bild);
      Ord('2'): Track2EnabledToggle.Toggle(bild);
      Ord('3'): Track3EnabledToggle.Toggle(bild);
      Ord('4'): Track4EnabledToggle.Toggle(bild);
      Ord('5'): Track5EnabledToggle.Toggle(bild);
      Ord('6'): Track6EnabledToggle.Toggle(bild);
      Ord('7'): Track7EnabledToggle.Toggle(bild);
      VK_NUMPAD1: Track1SelectionToggle.Select(bild);
      VK_NUMPAD2: Track2SelectionToggle.Select(bild);
      VK_NUMPAD3: Track3SelectionToggle.Select(bild);
      VK_NUMPAD4: Track4SelectionToggle.Select(bild);
      VK_NUMPAD5: Track5SelectionToggle.Select(bild);
      VK_NUMPAD6: Track6SelectionToggle.Select(bild);
      VK_NUMPAD7: Track7SelectionToggle.Select(bild);
      VK_LEFT:
        begin
          MidiVolumeSlider.Value := GFX.MaxInt32(MidiVolumeSlider.Value - 1, MidiVolumeSlider.Minimum);
          MidiVolumeSlider.Activate;
          MidiVolumeSlider.Draw(bild);
        end;
      VK_RIGHT:
        begin
          MidiVolumeSlider.Value := GFX.MinInt32(MidiVolumeSlider.Value + 1, MidiVolumeSlider.Maximum);
          MidiVolumeSlider.Activate;
          MidiVolumeSlider.Draw(bild);
        end;
      Ord('G'): SoundEffectsEnabledToggle.Toggle(bild);
      Ord('S'): NewsAudioEnabledToggle.Toggle(bild);
      VK_F1: NewsCategory0EnabledToggle.Toggle(bild);
      VK_F2: NewsCategory1EnabledToggle.Toggle(bild);
      VK_F3: NewsCategory2EnabledToggle.Toggle(bild);
      VK_F4: NewsCategory3EnabledToggle.Toggle(bild);
      VK_F5: OwnershipOverlayToggle.Select(bild);
      VK_F6: RatingOverlayToggle.Select(bild);
      VK_F7: NoOverlayToggle.Select(bild);
      VK_F9: AutoFinanceDisplayToggle.Toggle(bild);
      VK_F10: AuctionStartPromptToggle.Toggle(bild);
      VK_F11: ContextHintsEnabledToggle.Toggle(bild);
      VK_F12: AnimationsEnabledToggle.Toggle(bild);
      { kept: this label order is the native compare order; sorting the labels changes the generated code. }
      UIBASE.VkOemMinus, VK_SUBTRACT:
        begin
          GameSpeedSlider.Value := GFX.MaxInt32(GameSpeedSlider.Value - 1, GameSpeedSlider.Minimum);
          GameSpeedSlider.Activate;
          GameSpeedSlider.Draw(bild);
        end;
      { kept: this label order is the native compare order; sorting the labels changes the generated code. }
      UIBASE.VkOemPlus, VK_ADD:
        begin
          GameSpeedSlider.Value := GFX.MinInt32(GameSpeedSlider.Value + 1, GameSpeedSlider.Maximum);
          GameSpeedSlider.Activate;
          GameSpeedSlider.Draw(bild);
        end;
      Ord('K'): DisastersEnabledToggle.Toggle(bild);
    end
  else if Shift = [ssCtrl] then
    case Key of
      VK_LEFT:
        begin
          WaveVolumeSlider.Value := GFX.MaxInt32(WaveVolumeSlider.Value - 1, WaveVolumeSlider.Minimum);
          WaveVolumeSlider.Activate;
          WaveVolumeSlider.Draw(bild);
        end;
      VK_RIGHT:
        begin
          WaveVolumeSlider.Value := GFX.MinInt32(WaveVolumeSlider.Value + 1, WaveVolumeSlider.Maximum);
          WaveVolumeSlider.Activate;
          WaveVolumeSlider.Draw(bild);
        end;
    end
  else if Shift = [ssAlt] then
    case Key of
      VK_LEFT:
        begin
          NewsVolumeSlider.Value := GFX.MaxInt32(NewsVolumeSlider.Value - 1, NewsVolumeSlider.Minimum);
          NewsVolumeSlider.Activate;
          NewsVolumeSlider.Draw(bild);
        end;
      VK_RIGHT:
        begin
          NewsVolumeSlider.Value := GFX.MinInt32(NewsVolumeSlider.Value + 1, NewsVolumeSlider.Maximum);
          NewsVolumeSlider.Activate;
          NewsVolumeSlider.Draw(bild);
        end;
      VK_F4:
        begin
          Key := MAP.KeyConsumed;
          CloseButton.Activate;
        end;
    end;
  bild.Refresh;
end;

{ ADDRESS: ENGLISH 0x000c33cb }
{ ADDRESS: ERWEITERT 0x000c33cb }
{ ADDRESS: MAIN 0x000c33cb }
procedure TOptionenform.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;
end.
