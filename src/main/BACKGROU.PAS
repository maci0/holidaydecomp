unit Backgrou;
{ Pascal reconstruction of German code segment 0 (16333 bytes).
  Role: form THintergrund (component count 5).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses MPlayer, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, Dialogs;

{$IFDEF WIN32}
function IsMidiPlayerOpen: Boolean;
function TryOpenMidiPlayer: Boolean;
procedure PlayOpenMidiPlayer;
procedure CloseOpenMidiPlayer;
function AVIPlaybackFinished(Player: TMediaPlayer): Boolean;
{$ENDIF}

{$IFNDEF EXPANDED}
procedure WriteSessionStateHook(var StateFile: file);
procedure ReadSessionStateHook(var StateFile: file);
{$ENDIF}

type
  THintergrund = class(TForm)
    FilmMediaPlayer: TMediaPlayer;
    backgroundimage: TImage;
    Timer1: TTimer;
    MusikMediaPlayer: TMediaPlayer;
    FilmPanel: TPanel;
  private
    LoadMapFlag: Byte;
    ScenarioModeFlag: Boolean;
  published
    procedure AppOnActivate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FilmPanelClick(Sender: TObject);
    procedure backgroundimageClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  end;

const
  SharedButtonBitmapCount = 9;
{ MAP.SharedButtonBitmaps holds the nine close and file-list button bitmaps loaded at startup
  (DS:0x54B8); the windows draw their buttons from it and FormClose frees it. }

implementation

{$IFDEF EXPANDED}
uses {$IFDEF PLUS}PLUSVIEW, {$ENDIF}
  STATEIO, DUMMY, HELP, DATEN, MIDIPLAY, BAUMENU, SCHIRM, ENDE, TIMEEVNT, AUKTION, WASNUN,
  PAUSE, SABOTAGE, GFX, INFOBOXU, GAMELOAD, DATMENU, KOMPASS, MONITOR, DARSTELL, START, LADEN,
  WAVEFX, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, SOUND, BAUEN, MAP, UEMAP2, UIBASE;
{$ELSE}
uses STATEIO, DUMMY, DATEN, TIMEEVNT, BAUMENU, SCHIRM, ENDE, AUKTION, SABOTAGE, GFX, GAMELOAD, INFOBOXU,
  DATMENU, KOMPASS, MONITOR, DARSTELL, START, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ,
  UBERMENU, WASNUN, PAUSE, HELP, SOUND, WAVEFX, BAUEN, MAP, UEMAP2, UIBASE;
{$ENDIF}

var
  BuildMenuForm: TBaumenue absolute MAP.BuildMenuFormPtr;

{$IFDEF WIN32}
var
  BackgroundForm: THintergrund absolute MAP.BackgroundFormPtr;
  MidiPlayerOpen: Boolean;

function IsMidiPlayerOpen: Boolean;
begin
  Result := MidiPlayerOpen;
end;

procedure CloseOpenMidiPlayer;
begin
  if not MidiPlayerOpen then Exit;
  MidiPlayerOpen := False;
  try
    BackgroundForm.MusikMediaPlayer.Close;
  except
    on EMCIDeviceError do ;
  end;
end;

function TryOpenMidiPlayer: Boolean;
begin
  CloseOpenMidiPlayer;
  with BackgroundForm.MusikMediaPlayer do
    try
      Open;
      MidiPlayerOpen := Error = 0;
    except
      on EMCIDeviceError do MidiPlayerOpen := False;
    end;
  Result := MidiPlayerOpen;
{$IFNDEF PLUS} { KeepMusicPlaying tries another track }
  if not Result then DATEN.MusicOptionsView.Enabled := 0;
{$ENDIF}
end;

procedure PlayOpenMidiPlayer;
begin
  if not MidiPlayerOpen then Exit;
  with BackgroundForm.MusikMediaPlayer do
    try
      Play;
      if Error = 0 then Exit;
    except
      on EMCIDeviceError do ;
    end;
  CloseOpenMidiPlayer;
{$IFNDEF PLUS}
  DATEN.MusicOptionsView.Enabled := 0;
{$ENDIF}
end;

function AVIPlaybackFinished(Player: TMediaPlayer): Boolean;
var
  Position, MediaLength: LongInt;
begin
  Position := Player.Position;
  MediaLength := Player.Length;
  { AVI drivers may stop at the last frame index instead of the frame count. }
  AVIPlaybackFinished := (Position = MediaLength) or ((Position = MediaLength - 1) and (Player.Mode = mpStopped));
end;
{$ENDIF}

{$F-}
{$IFDEF EXPANDED}
{ ADDRESS: ENGLISH 0x000201d5 }
{ ADDRESS: ERWEITERT 0x000201d5 }
procedure RemoveEventVenueBuildingChoices;
begin
  BuildMenuForm.RemoveBuildMenuChoice(MAP.TennisArenaIdleTileKind);
  BuildMenuForm.RemoveBuildMenuChoice(MAP.FirstSurfVenueIdleTileKind);
  BuildMenuForm.RemoveBuildMenuChoice(MAP.FirstMissHolidayIdleTileKind);
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x00020201 }
{ ADDRESS: ERWEITERT 0x00020201 }
{ ADDRESS: MAIN 0x000021a0 }
procedure RemoveScenarioBuildingChoices;
begin
  BuildMenuForm.RemoveBuildMenuChoice(MAP.TennisArenaIdleTileKind);
  BuildMenuForm.RemoveBuildMenuChoice(MAP.FirstSurfVenueIdleTileKind);
  BuildMenuForm.RemoveBuildMenuChoice(MAP.FirstMissHolidayIdleTileKind);
  BuildMenuForm.RemoveBuildMenuChoice(MAP.BrandenburgGateTileKind);
  BuildMenuForm.RemoveBuildMenuChoice(MAP.LeaningTowerTileKind);
  BuildMenuForm.RemoveBuildMenuChoice(MAP.EiffelTowerTileKind);
  BuildMenuForm.RemoveBuildMenuChoice(MAP.StonehengeTileKind);
  BuildMenuForm.RemoveBuildMenuChoice(MAP.EasterStatuesTileKind);
  BuildMenuForm.RemoveBuildMenuChoice(MAP.PyramidTileKind);
  BuildMenuForm.RemoveBuildMenuChoice(MAP.StatueOfLibertyTileKind);
  BuildMenuForm.RemoveBuildMenuChoice(MAP.SphinxTileKind);
  BuildMenuForm.RemoveBuildMenuChoice(MAP.BigBenTileKind);
end;
{$F+}

{$IFDEF WIN32}
{ A window manager may raise the clicked picture over an open dialog. }
procedure RaiseDialogsOverPicture;
var
  Index: Integer;
begin
  if Screen.ActiveCustomForm <> TForm(MAP.BackgroundFormPtr) then Exit;
  for Index := Screen.FormCount - 1 downto 0 do
    if Screen.Forms[Index].Visible and (Screen.Forms[Index].Parent = nil) and
      (Screen.Forms[Index] <> TForm(MAP.BackgroundFormPtr)) and
      (Screen.Forms[Index] <> TForm(MAP.DummyFormPtr)) then Screen.Forms[Index].BringToFront;
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x000202a2 }
{ ADDRESS: ERWEITERT 0x000202a2 }
{ ADDRESS: MAIN 0x00002241 }
procedure THintergrund.AppOnActivate(Sender: TObject);
begin
  if DATEN.RestoreGameWindowsOnActivate <> 0 then
    DATEN.RestoreAndFocusGameWindows{$IFDEF WIN32}
  else RaiseDialogsOverPicture{$ENDIF};
end;

{ ADDRESS: ENGLISH 0x000202b5 }
{ ADDRESS: ERWEITERT 0x000202b5 }
{ ADDRESS: MAIN 0x00002254 }
procedure THintergrund.FormShow(Sender: TObject);
begin
  if DATEN.DeferBackgroundShowToTimer <> 0 then
  begin
    FilmPanel.Hide;
    backgroundimage.Hide;
    Timer1.Interval := 1;
    Timer1.Tag := {$IFDEF EXPANDED}DATEN.StartupStageConfigureDisplay{$ELSE}DATEN.StartupStageInitResources{$ENDIF};
    Timer1.Enabled := True;
    DATEN.DeferBackgroundShowToTimer := 0;
  end;
end;

{ ADDRESS: ENGLISH 0x00020591 }
{ ADDRESS: ERWEITERT 0x00020591 }
{ ADDRESS: MAIN 0x00002466 }
procedure THintergrund.Timer1Timer(Sender: TObject);
type
  TPlayerColorOrderCopy = packed record Bytes: array[0..7] of Byte; end;
  PPlayerColorOrderCopy = ^TPlayerColorOrderCopy;
var
  ActorIndex: Integer;
begin
  case Word(Timer1.Tag) of
    DATEN.StartupStageInitResources:
      begin
        InitializeGameResources;
        MAP.SharedButtonBitmaps[MAP.SharedBitmapClose] := TBitmap.Create;
        MAP.SharedButtonBitmaps[MAP.SharedBitmapClosePressed] := TBitmap.Create;
        MAP.SharedButtonBitmaps[MAP.SharedBitmapButton] := TBitmap.Create;
        MAP.SharedButtonBitmaps[MAP.SharedBitmapButtonPressed] := TBitmap.Create;
        MAP.SharedButtonBitmaps[MAP.SharedBitmapList] := TBitmap.Create;
        MAP.SharedButtonBitmaps[MAP.SharedBitmapScrollDown] := TBitmap.Create;
        MAP.SharedButtonBitmaps[MAP.SharedBitmapScrollDownPressed] := TBitmap.Create;
        MAP.SharedButtonBitmaps[MAP.SharedBitmapScrollUp] := TBitmap.Create;
        MAP.SharedButtonBitmaps[MAP.SharedBitmapScrollUpPressed] := TBitmap.Create;
        TBitmap(MAP.SharedButtonBitmaps[MAP.SharedBitmapClose]).LoadFromFile(MAP.BitmapDirectory + 'close.bmp');
        TBitmap(MAP.SharedButtonBitmaps[MAP.SharedBitmapClosePressed]).LoadFromFile(
          MAP.BitmapDirectory + 'closepre.bmp');
        TBitmap(MAP.SharedButtonBitmaps[MAP.SharedBitmapButton]).LoadFromFile(MAP.BitmapDirectory + 'datB1.bmp');
        TBitmap(MAP.SharedButtonBitmaps[MAP.SharedBitmapButtonPressed]).LoadFromFile(
          MAP.BitmapDirectory + 'datB1pr.bmp');
        TBitmap(MAP.SharedButtonBitmaps[MAP.SharedBitmapList]).LoadFromFile(MAP.BitmapDirectory + 'datListe.bmp');
        TBitmap(MAP.SharedButtonBitmaps[MAP.SharedBitmapScrollDown]).LoadFromFile(MAP.BitmapDirectory + 'datDow.bmp');
        TBitmap(MAP.SharedButtonBitmaps[MAP.SharedBitmapScrollDownPressed]).LoadFromFile(
          MAP.BitmapDirectory + 'datDowPr.bmp');
        TBitmap(MAP.SharedButtonBitmaps[MAP.SharedBitmapScrollUp]).LoadFromFile(MAP.BitmapDirectory + 'datUp.bmp');
        TBitmap(MAP.SharedButtonBitmaps[MAP.SharedBitmapScrollUpPressed]).LoadFromFile(
          MAP.BitmapDirectory + 'datUpPr.bmp');
{$IFNDEF EXPANDED}
        DeactivateWaveMixer;
{$ENDIF}
        Timer1.Tag := {$IFDEF EXPANDED}DATEN.StartupStageOpenTitleMidi{$ELSE}DATEN.StartupStageConfigureDisplay{$ENDIF};
        Timer1.Interval := 1;
      end;
    DATEN.StartupStageConfigureDisplay:
      begin
{$IFDEF EXPANDED}
        DeactivateWaveMixer;
{$ENDIF}
{$IFDEF PLUS}
        WindowState := wsNormal;
        MAP.DisplayWidth := Screen.Width;
        MAP.DisplayHeight := Screen.Height;
        SetBounds((Screen.Width - PLUSVIEW.WindowWidth) div 2, (Screen.Height - PLUSVIEW.WindowHeight) div 2,
          PLUSVIEW.WindowWidth, PLUSVIEW.WindowHeight);
        backgroundimage.Stretch := True;
{$ENDIF}
        FilmPanel.Height := 320;
        FilmPanel.Width := 432;
        FilmPanel.Top := (Height - FilmPanel.Height) div 2;
        FilmPanel.Left := (Width - FilmPanel.Width) div 2;
{$IFDEF PLUS}
        if LongInt(Width) * 4 > LongInt(Height) * 5 then
        begin
          backgroundimage.Height := Height;
          backgroundimage.Width := LongInt(Height) * 5 div 4;
        end
        else
        begin
          backgroundimage.Width := Width;
          backgroundimage.Height := LongInt(Width) * 4 div 5;
        end;
        backgroundimage.Left := (Width - backgroundimage.Width) div 2;
        backgroundimage.Top := (Height - backgroundimage.Height) div 2;
        if SkipIntro then
        begin
          FilmPanel.Hide;
          Enabled := False;
          backgroundimage.Enabled := False;
          Timer1.Tag := DATEN.StartupStageInitResources;
        end
        else Timer1.Tag := DATEN.StartupStageBeforeIntro;
{$ELSE}
        if (Height >= 580) and (Width >= 780) and (Height <= 620) and (Width <= 820) then
        begin
          MAP.DisplayWidth := 800;
          MAP.DisplayHeight := 600;
        end
        else if (Height >= 460) and (Width >= 620) and (Height <= 500) and (Width <= 660) then
        begin
          MAP.DisplayWidth := 640;
          MAP.DisplayHeight := 480;
        end
        else if (Width >= 1004) and (Width <= 1044) and (Height >= 748) and (Height <= 788) then
        begin
          MAP.DisplayWidth := 1024;
          MAP.DisplayHeight := 768;
        end
        else if (Width >= 1132) and (Width <= 1172) and (Height >= 850) and (Height <= 890) then
        begin
          MAP.DisplayWidth := 1152;
          MAP.DisplayHeight := 870;
        end
        else if (Width >= 1260) and (Width <= 1300) and (Height >= 1004) and (Height <= 1044) then
        begin
          MAP.DisplayWidth := 1280;
          MAP.DisplayHeight := 1024;
        end
        else
        begin
          MAP.DisplayWidth := Width;
          MAP.DisplayHeight := Height;
        end;
        backgroundimage.Width := MAP.DisplayWidth;
        backgroundimage.Height := MAP.DisplayHeight;
        backgroundimage.Top := 0;
        backgroundimage.Left := 0;
        Timer1.Tag := DATEN.StartupStageBeforeIntro;
{$ENDIF}
        Timer1.Interval := 1;
      end;
    DATEN.StartupStageBeforeIntro:
      begin
        Timer1.Tag := DATEN.StartupStageStartIntroMovie;
        Timer1.Interval := 1;
      end;
    DATEN.StartupStageStartIntroMovie:
      begin
        Timer1.Tag := DATEN.StartupStagePollIntroMovie;
        Timer1.Interval := 200;
        Enabled := True;
        backgroundimage.Enabled := True;
        FilmPanel.Enabled := True;
        FilmPanel.Show;
        FilmPanel.BringToFront;
        FilmMediaPlayer.FileName := MAP.MovieDirectoryView.Directory + 'sunflow.avi';
        if FilmMediaPlayer.Error = 0 then FilmMediaPlayer.Open;
        if FilmMediaPlayer.Error = 0 then
          FilmMediaPlayer.Play
        else
          Timer1.Tag := DATEN.StartupStageStopIntroMovie;
      end;
    DATEN.StartupStagePollIntroMovie:
{$IFDEF WIN32}
      if AVIPlaybackFinished(FilmMediaPlayer) then
{$ELSE}
      if FilmMediaPlayer.Position = FilmMediaPlayer.Length then
{$ENDIF}
      begin
        Timer1.Tag := DATEN.StartupStageStopIntroMovie;
        Timer1.Interval := 1;
      end;
    DATEN.StartupStageStopIntroMovie:
      begin
        if FilmMediaPlayer.Error = 0 then FilmMediaPlayer.Stop;
        FilmMediaPlayer.Close;
        FilmPanel.Hide;
        Enabled := False;
        backgroundimage.Enabled := False;
{$IFNDEF EXPANDED}
        GFX.ReleaseFontResources;
        GFX.InitializeFontResources;
{$ENDIF}
        Timer1.Interval := 10;
        Timer1.Tag := {$IFDEF EXPANDED}DATEN.StartupStageInitResources{$ELSE}DATEN.StartupStageOpenTitleMidi{$ENDIF};
      end;
    DATEN.StartupStageOpenTitleMidi:
      begin
        MusikMediaPlayer.FileName := MAP.MusicDirectoryView.Directory + 'holiday.mid';
{$IFDEF WIN32}
        TryOpenMidiPlayer;
{$ELSE}
        MusikMediaPlayer.Open;
{$ENDIF}
        Timer1.Interval := 1;
        Timer1.Tag := DATEN.StartupStagePlayTitleMidi;
      end;
    DATEN.StartupStagePlayTitleMidi:
      begin
{$IFDEF WIN32}
        PlayOpenMidiPlayer;
{$ELSE}
        if MusikMediaPlayer.Error = 0 then MusikMediaPlayer.Play;
{$ENDIF}
        Timer1.Interval := 1000;
        Timer1.Tag := DATEN.StartupStageShowTitleSplash;
{$IFDEF PLUS}
        if SkipIntro then
        begin
          Timer1.Tag := DATEN.StartupStageLoadMenuBackdrop;
          Timer1.Interval := 1;
          backgroundimage.Show;
        end;
{$ENDIF}
      end;
    DATEN.StartupStageShowTitleSplash:
      begin
{$IFDEF PLUS}
        backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory + 'tit12x10.BMP');
{$ELSE}
        if (MAP.DisplayWidth = 800) and (MAP.DisplayHeight = 600) then
          backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory + 'tit80x60.BMP')
        else if (MAP.DisplayWidth = 640) and (MAP.DisplayHeight = 480) then
          backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory + 'tit64x48.BMP')
        else if (MAP.DisplayWidth = 1024) and (MAP.DisplayHeight = 768) then
          backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory + 'tit10x76.BMP')
        else if (MAP.DisplayWidth = 1152) and (MAP.DisplayHeight = 870) then
          backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory + 'tit11x87.BMP')
        else if (MAP.DisplayWidth = 1280) and (MAP.DisplayHeight = 1024) then
          backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory + 'tit12x10.BMP');
{$ENDIF}
        Timer1.Interval := 1;
        Timer1.Tag := DATEN.StartupStageWaitTitleSplash;
      end;
    DATEN.StartupStageWaitTitleSplash:
      begin
        backgroundimage.Show;
        Timer1.Interval := 3000;
        Timer1.Tag := DATEN.StartupStageLoadMenuBackdrop;
      end;
    DATEN.StartupStageLoadMenuBackdrop:
      begin
{$IFDEF PLUS}
        backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory + 'bck12x10.BMP');
{$ELSE}
        if (MAP.DisplayWidth = 800) and (MAP.DisplayHeight = 600) then
          backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory + 'bck80x60.BMP')
        else if (MAP.DisplayWidth = 640) and (MAP.DisplayHeight = 480) then
          backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory + 'bck64x48.BMP')
        else if (MAP.DisplayWidth = 1024) and (MAP.DisplayHeight = 768) then
          backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory + 'bck10x76.BMP')
        else if (MAP.DisplayWidth = 1152) and (MAP.DisplayHeight = 870) then
          backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory + 'bck11x87.BMP')
        else if (MAP.DisplayWidth = 1280) and (MAP.DisplayHeight = 1024) then
          backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory + 'bck12x10.BMP');
{$ENDIF}
        Timer1.Interval := 1;
        Timer1.Tag := DATEN.StartupStageOpenStartMenu;
      end;
    DATEN.StartupStageOpenStartMenu:
      begin
        Timer1.Enabled := False;
        Enabled := False;
{$IFDEF PLUS}
        if LanGuest then
        begin
          START.InitializeLanCompanies;
          ActivateWaveMixer;
          LoadMapFlag := 0;
          ScenarioModeFlag := False;
          Timer1.Tag := DATEN.StartupStageShowProgress;
          Timer1.Interval := 1;
          Timer1.Enabled := True;
          Exit;
        end;
{$ENDIF}
        MAP.StartFormPtr := Pointer(START.TStartform.Create(Application));
        START.TStartform(MAP.StartFormPtr).InitializeStartWindow;
        ActivateWaveMixer;
        START.TStartform(MAP.StartFormPtr).ShowStartWindow;
      end;
    DATEN.StartupStageGenerateCustomMap:
      begin
        Timer1.Enabled := False;
        Enabled := False;
        GenerateMapWithBusyCursor;
        SaveTerrainMapToFile(MAP.PendingGeneratedMapFileName);
        START.TStartform(MAP.StartFormPtr).ShowStartWindow;
      end;
    DATEN.StartupStageFinishStartMenu:
      begin
        START.TStartform(MAP.StartFormPtr).ReleaseStartWindowBitmaps;
        if Byte(ScenarioModeFlag) <> 0 then
        begin
          MAP.PlayerSetupSnapshot.PlayerDisplayName := START.TStartform(MAP.StartFormPtr).PlayerNameInput.Text;
          PPlayerColorOrderCopy(@MAP.PlayerSetupSnapshot.PlayerColorOrder)^ :=
            PPlayerColorOrderCopy(@DATEN.OwnerColorState.PlayerColorOrder)^;
          DATEN.StartMenuEconomyLevelSnapshot :=
            UIBASE.TOptionWords(START.TStartform(MAP.StartFormPtr).EconomyLevelSlider.Value);
        end;
        TObject(MAP.StartFormPtr).Free;
        Timer1.Tag := DATEN.StartupStageStartTitleMovie;
{$IFDEF PLUS}
        if SkipIntro then Timer1.Tag := DATEN.StartupStageShowProgress;
{$ENDIF}
        Timer1.Interval := 1;
      end;
    DATEN.StartupStageStartTitleMovie:
      begin
        Timer1.Tag := DATEN.StartupStagePollTitleMovie;
        Timer1.Interval := 200;
        Enabled := True;
        DeactivateWaveMixer;
        backgroundimage.Enabled := True;
        FilmPanel.Enabled := True;
        TForm(MAP.DummyFormPtr).SetFocus;
        FilmMediaPlayer.FileName := MAP.MovieDirectoryView.Directory + 'titel.avi';
        FilmMediaPlayer.Open;
        if FilmMediaPlayer.Error = 0 then
          FilmMediaPlayer.Play
        else
          Timer1.Tag := DATEN.StartupStageStopTitleMovie;
        Application.ProcessMessages;
        FilmPanel.Show;
        FilmPanel.BringToFront;
      end;
    DATEN.StartupStagePollTitleMovie:
{$IFDEF WIN32}
      if AVIPlaybackFinished(FilmMediaPlayer) then
{$ELSE}
      if FilmMediaPlayer.Position = FilmMediaPlayer.Length then
{$ENDIF}
      begin
        Timer1.Tag := DATEN.StartupStageStopTitleMovie;
        Timer1.Interval := 1;
      end;
    DATEN.StartupStageStopTitleMovie:
      begin
        if FilmMediaPlayer.Error = 0 then FilmMediaPlayer.Stop;
        FilmMediaPlayer.Close;
        FilmPanel.Hide;
        Enabled := False;
        backgroundimage.Enabled := False;
        ActivateWaveMixer;
        GFX.ReleaseFontResources;
        GFX.InitializeFontResources;
        Timer1.Interval := 10;
        Timer1.Tag := DATEN.StartupStageShowProgress;
      end;
    DATEN.StartupStageReloadMenuBackdrop:
      begin
{$IFDEF PLUS}
        backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory + 'bck12x10.BMP');
{$ELSE}
        if (MAP.DisplayWidth = 800) and (MAP.DisplayHeight = 600) then
          backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory + 'bck80x60.BMP')
        else if (MAP.DisplayWidth = 640) and (MAP.DisplayHeight = 480) then
          backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory + 'bck64x48.BMP')
        else if (MAP.DisplayWidth = 1024) and (MAP.DisplayHeight = 768) then
          backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory + 'bck10x76.BMP')
        else if (MAP.DisplayWidth = 1152) and (MAP.DisplayHeight = 870) then
          backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory + 'bck11x87.BMP')
        else if (MAP.DisplayWidth = 1280) and (MAP.DisplayHeight = 1024) then
          backgroundimage.Picture.LoadFromFile(MAP.BitmapDirectory + 'bck12x10.BMP');
{$ENDIF}
        Timer1.Interval := 10;
        Timer1.Tag := DATEN.StartupStageShowMenuBackdrop;
      end;
    DATEN.StartupStageShowMenuBackdrop:
      begin
        backgroundimage.Show;
        Timer1.Interval := 10;
        Timer1.Tag := DATEN.StartupStageShowProgress;
      end;
    DATEN.StartupStageShowProgress:
      begin
        MAP.MapWorkspacePointers[MAP.TerrainProgressSlot] := Pointer(WASNUN.TWasNunForm.Create(Self));
        WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).ShowProgressWindow;
        Enabled := False;
        Timer1.Tag := DATEN.StartupStageGenerateTerrain;
        Timer1.Interval := 10;
      end;
    DATEN.StartupStageGenerateTerrain:
      begin
        Timer1.Enabled := False;
        Timer1.Tag := DATEN.StartupStageLoadGameResources;
        Timer1.Interval := 10;
        GenerateMapWithBusyCursor;
        Timer1.Enabled := True;
      end;
    DATEN.StartupStageLoadGameResources:
      begin
        Timer1.Enabled := False;
        Timer1.Tag := DATEN.StartupStageIdleBeforeSession;
        Timer1.Interval := 200;
        WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).ShowProgressMessage(2);
        LoadGameResources;
        Timer1.Tag := DATEN.StartupStageEnterGame;
        Timer1.Interval := 2;
        Timer1.Enabled := True;
      end;
    DATEN.StartupStageIdleBeforeSession: ;
    DATEN.StartupStageEnterGame:
      begin
        SCHIRM.THauptschirm(MAP.MainScreenFormPtr).InitializeMainWindowControls;
        Timer1.Enabled := False;
{$IFDEF PLUS}
        if LanMatch and (LanResumeFile <> '') then
        begin
          try
            DATEN.RestoreMainMapScrollbarBackgrounds;
            LoadSavedGame(LanResumeFile, True);
            LanResumeFile := '';
            DATEN.ApplyAudioAndRefreshWindows;
          except
            on E: Exception do
            begin
              MessageDlg(E.Message, mtError, [mbOK], 0);
              Application.Terminate;
              Exit;
            end;
          end;
        end;
{$ENDIF}
        if LoadMapFlag <> 0 then
        begin
          WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).ShowProgressMessage(0);
          WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(100);
          DATEN.RestoreMainMapScrollbarBackgrounds;
          WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(100);
          LoadSavedGame(MAP.MapScenarioSoundPaths.MapDirectory + DATEN.SelectedMapFileName);
          DATEN.ApplyAudioAndRefreshWindows;
        end;
        if Byte(ScenarioModeFlag) <> 0 then
        begin
          WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).ShowProgressMessage(0);
          WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(100);
          DATEN.RestoreMainMapScrollbarBackgrounds;
          case ShortInt(DATEN.ScenarioStateFlags[DATEN.ActiveScenarioIndexFlag]) of
            DATEN.ScenarioMoney: LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory + 'Geld.his');
            DATEN.ScenarioGuests: LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory + 'Urlauber.his');
            DATEN.ScenarioKing: LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory + 'Koenig.his');
            DATEN.ScenarioLuxury: LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory + 'Luxus.his');
            DATEN.ScenarioSurfer: LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory + 'Surfer.his');
            DATEN.ScenarioEco: LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory + 'Oeko.his');
{$IFDEF EXPANDED}
            DATEN.ScenarioEastFrisia: LoadSavedGame(MAP.UpgradeDirectoryPath + 'Weltwund.his');
            DATEN.ScenarioCamper: LoadSavedGame(MAP.UpgradeDirectoryPath + 'Camper.his');
            DATEN.ScenarioBedAndBreakfast: LoadSavedGame(MAP.UpgradeDirectoryPath + 'BBonly.his');
            DATEN.ScenarioPrMiracle: LoadSavedGame(MAP.UpgradeDirectoryPath + 'PRWunder.his');
            DATEN.ScenarioHurry: LoadSavedGame(MAP.UpgradeDirectoryPath + 'Hurryup.his');
            DATEN.ScenarioChallenge: LoadSavedGame(MAP.UpgradeDirectoryPath + 'Challeng.his');
{$ENDIF}
          end;
          DATEN.TileOwnerDisplayNames[1] := MAP.PlayerSetupSnapshot.PlayerDisplayName;
          PPlayerColorOrderCopy(@DATEN.OwnerColorState.PlayerColorOrder)^ :=
            PPlayerColorOrderCopy(@MAP.PlayerSetupSnapshot.PlayerColorOrder)^;
          DATEN.EconomyDifficulty := DATEN.StartMenuEconomyLevelSnapshot.EconomyDifficulty;
          case DATEN.EconomyDifficulty of
            DATEN.EconomyDifficultyEasy:
              begin
                MAP.FinanceTerms.LoanLimit := MAP.FinanceTerms.LoanLimit * 2;
                MAP.FinanceTerms.InitialFunds := MAP.FinanceTerms.LoanLimit div 2;
                DATEN.GameFeatureFlags[DATEN.FeatureDisasters] := 0;
                DATEN.PlayerRatingPenaltyFlag := 1;
              end;
            DATEN.EconomyDifficultyNormal:
              begin
                { The self-assignment is kept: dropping it changes the generated code. }
                MAP.FinanceTerms.LoanLimit := MAP.FinanceTerms.LoanLimit;
                MAP.FinanceTerms.InitialFunds := MAP.FinanceTerms.LoanLimit div 2;
                DATEN.GameFeatureFlags[DATEN.FeatureDisasters] := 1;
                DATEN.PlayerRatingPenaltyFlag := 0;
              end;
            DATEN.EconomyDifficultyHard:
              begin
                MAP.FinanceTerms.LoanLimit := MAP.FinanceTerms.LoanLimit div 2;
                MAP.FinanceTerms.InitialFunds := MAP.FinanceTerms.LoanLimit div 2;
                DATEN.GameFeatureFlags[DATEN.FeatureDisasters] := 1;
                DATEN.PlayerRatingPenaltyFlag := 0;
              end;
          end;
          MAP.FinanceTerms.LoanChargeFactor := 6;
          MAP.ActorLedgerAndWave.Balances[1] := MAP.FinanceTerms.InitialFunds;
          WORLDOBJ.SetActorLoanBalance(MAP.FinanceTerms.InitialFunds, 1);
          case ShortInt(DATEN.ScenarioStateFlags[DATEN.ActiveScenarioIndexFlag]) of
            DATEN.ScenarioMoney:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 1;
                TIMEEVNT.LoadTimedEventsFromFile(MAP.GameDataDirectory + 'ereign1.dat');
                RemoveScenarioBuildingChoices;
              end;
            DATEN.ScenarioGuests:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 3;
                TIMEEVNT.LoadTimedEventsFromFile(MAP.GameDataDirectory + 'ereign2.dat');
              end;
            DATEN.ScenarioKing:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 7;
                TIMEEVNT.LoadTimedEventsFromFile(MAP.GameDataDirectory + 'ereign3.dat');
              end;
            DATEN.ScenarioLuxury:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 2;
                TIMEEVNT.LoadTimedEventsFromFile(MAP.GameDataDirectory + 'ereign4.dat');
                RemoveScenarioBuildingChoices;
              end;
            DATEN.ScenarioSurfer:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 3;
                TIMEEVNT.LoadTimedEventsFromFile(MAP.GameDataDirectory + 'ereign5.dat');
              end;
            DATEN.ScenarioEco:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 0;
                TIMEEVNT.LoadTimedEventsFromFile(MAP.GameDataDirectory + 'ereign6.dat');
                RemoveScenarioBuildingChoices;
{$IFDEF ERWEITERT}
                DATEN.EndingFinanceColorState[DATEN.FinanceAutoCompensationFlag] := 0;
                MAP.ActorStatusPtr^.AdvertisingLevels[1] := 0;
                DATEN.RenovationPeriods[0] := 0;
{$ENDIF}
              end;
{$IFDEF EXPANDED}
            DATEN.ScenarioEastFrisia:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 4;
                TIMEEVNT.LoadTimedEventsFromFile(MAP.UpgradeDirectoryPath + 'ereign7.dat');
                RemoveScenarioBuildingChoices;
              end;
            DATEN.ScenarioCamper:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 3;
                TIMEEVNT.LoadTimedEventsFromFile(MAP.UpgradeDirectoryPath + 'ereign8.dat');
              end;
            DATEN.ScenarioBedAndBreakfast:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 7;
                TIMEEVNT.LoadTimedEventsFromFile(MAP.UpgradeDirectoryPath + 'ereign9.dat');
                BAUEN.SetScenario10BuildingChoiceCount;
              end;
            DATEN.ScenarioPrMiracle:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 4;
                TIMEEVNT.LoadTimedEventsFromFile(MAP.UpgradeDirectoryPath + 'ereign10.dat');
                RemoveEventVenueBuildingChoices;
              end;
            DATEN.ScenarioHurry:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 0;
                TIMEEVNT.LoadTimedEventsFromFile(MAP.UpgradeDirectoryPath + 'ereign11.dat');
                RemoveScenarioBuildingChoices;
                BuildMenuForm.ResetBuildMode14Scroll;
              end;
            DATEN.ScenarioChallenge:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 5;
                TIMEEVNT.LoadTimedEventsFromFile(MAP.UpgradeDirectoryPath + 'ereign12.dat');
                RemoveScenarioBuildingChoices;
              end;
{$ENDIF}
          end;
          DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] :=
            DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] + 1;
          for ActorIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
            MAP.ActorStatusPtr^.BankruptcyEventIssuedBytes[ActorIndex] := 0;
          for ActorIndex := DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] + 1 to 8 do
            MAP.ActorStatusPtr^.BankruptcyEventIssuedBytes[ActorIndex] := 1;
          GELDMENU.TGeldmenuform(MAP.FinanceMenuFormPtr).ClearFinanceAccountValues;
          DATEN.NewsAudioAndPauseFlags[DATEN.NewsAudioEnabledFlag] := 1;
          DATEN.MusicOptionsView.Enabled := 1;
{$IFDEF EXPANDED}
          case ShortInt(DATEN.ScenarioStateFlags[DATEN.ActiveScenarioIndexFlag]) of
            DATEN.ScenarioMoney, DATEN.ScenarioGuests, DATEN.ScenarioKing,
            DATEN.ScenarioLuxury, DATEN.ScenarioSurfer, DATEN.ScenarioEco,
            DATEN.ScenarioTutorial, DATEN.ScenarioEastFrisia,
            DATEN.ScenarioPrMiracle, DATEN.ScenarioChallenge:
              BAUEN.InitializeActorBuildSeeds;
          end;
{$ELSE}
          BAUEN.InitializeActorBuildSeeds;
{$ENDIF}
          DATEN.ApplyAudioAndRefreshWindows;
        end;
        WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).UpdateProgressPercent(100);
        WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).HideProgressWindow;
        TObject(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).Free;
        SCHIRM.THauptschirm(MAP.MainScreenFormPtr).ActivateMainWindowAfterStartup;
      end;
  end;
end;

{ ADDRESS: ENGLISH 0x00021c3f }
{ ADDRESS: ERWEITERT 0x00021c51 }
{ ADDRESS: MAIN 0x00003938 }
procedure THintergrund.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  Timer1.Interval := 1;
  if Timer1.Tag = DATEN.StartupStagePollTitleMovie then
    Timer1.Tag := DATEN.StartupStageStopTitleMovie;
  if Timer1.Tag = DATEN.StartupStagePollIntroMovie then
  begin
    Timer1.Interval := 1;
    Timer1.Tag := DATEN.StartupStageStopIntroMovie;
  end;
end;

{ ADDRESS: ENGLISH 0x00021cbe }
{ ADDRESS: ERWEITERT 0x00021cd0 }
{ ADDRESS: MAIN 0x000039b7 }
procedure THintergrund.FilmPanelClick(Sender: TObject);
begin
  if Timer1.Tag = DATEN.StartupStagePollTitleMovie then
  begin
    Timer1.Interval := 1;
    Timer1.Tag := DATEN.StartupStageStopTitleMovie;
  end;
  if Timer1.Tag = DATEN.StartupStagePollIntroMovie then
  begin
    Timer1.Interval := 1;
    Timer1.Tag := DATEN.StartupStageStopIntroMovie;
  end;
end;

{ ADDRESS: ENGLISH 0x00021d3d }
{ ADDRESS: ERWEITERT 0x00021d4f }
{ ADDRESS: MAIN 0x00003a36 }
procedure THintergrund.backgroundimageClick(Sender: TObject);
begin
  FilmPanelClick(Sender);
end;

{ ADDRESS: ENGLISH 0x00021d54 }
{ ADDRESS: ERWEITERT 0x00021d66 }
{ ADDRESS: MAIN 0x00003a4d }
procedure THintergrund.FormCreate(Sender: TObject);
begin
  Application.OnActivate := AppOnActivate;
end;

{ ADDRESS: ENGLISH 0x00021d7e }
{ ADDRESS: ERWEITERT 0x00021d90 }
{ ADDRESS: MAIN 0x00003a77 }
procedure THintergrund.FormActivate(Sender: TObject);
begin
  AppOnActivate(Sender);
end;

{ ADDRESS: ENGLISH 0x00021d95 }
{ ADDRESS: ERWEITERT 0x00021da7 }
{ ADDRESS: MAIN 0x00003a8e }
procedure THintergrund.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  SharedButtonBitmaps[MAP.SharedBitmapClose].Free;
  SharedButtonBitmaps[MAP.SharedBitmapClosePressed].Free;
  SharedButtonBitmaps[MAP.SharedBitmapButton].Free;
  SharedButtonBitmaps[MAP.SharedBitmapButtonPressed].Free;
  SharedButtonBitmaps[MAP.SharedBitmapList].Free;
  SharedButtonBitmaps[MAP.SharedBitmapScrollDown].Free;
  SharedButtonBitmaps[MAP.SharedBitmapScrollDownPressed].Free;
  SharedButtonBitmaps[MAP.SharedBitmapScrollUp].Free;
  SharedButtonBitmaps[MAP.SharedBitmapScrollUpPressed].Free;
  Action := caFree;
end;

{$IFNDEF EXPANDED}
{ ADDRESS: MAIN 0x00003aff }
procedure WriteSessionStateHook(var StateFile: file);
begin
end;

{ ADDRESS: MAIN 0x00003b06 }
procedure ReadSessionStateHook(var StateFile: file);
begin
end;
{$ENDIF}
end.
