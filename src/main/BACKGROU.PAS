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

{$IFNDEF ENGLISH}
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

{$IFDEF ENGLISH}
uses {$IFDEF PLUS}PLUSVIEW, {$ENDIF}
  STATEIO, DUMMY, HELP, DATEN, MIDIPLAY, BAUMENU, SCHIRM, ENDE, TIMEEVNT, AUKTION, WASNUN,
  PAUSE, SABOTAGE, GFX, INFOBOXU, GAMELOAD, DATMENU, KOMPASS, MONITOR, DARSTELL, START, LADEN,
  WAVEFX, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, SOUND, BAUEN, MAP, UEMAP2, UIBASE;
{$ELSE}
uses STATEIO, DUMMY, DATEN, BAUMENU, SCHIRM, ENDE, AUKTION, SABOTAGE, GFX, INFOBOXU, DATMENU,
  KOMPASS, MONITOR, DARSTELL, START, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU,
  WASNUN, PAUSE, HELP, SOUND, BAUEN, MAP, UEMAP2, UIBASE;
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
{$IFDEF ENGLISH}
{ ADDRESS: ENGLISH 0x000201d5 }
procedure RemoveEventVenueBuildingChoices;
begin
  BuildMenuForm.RemoveBuildMenuChoice(111);
  BuildMenuForm.RemoveBuildMenuChoice(113);
  BuildMenuForm.RemoveBuildMenuChoice(121);
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x00020201 }
{ ADDRESS: MAIN 0x000021a0 }
procedure RemoveScenarioBuildingChoices;
begin
  BuildMenuForm.RemoveBuildMenuChoice(111);
  BuildMenuForm.RemoveBuildMenuChoice(113);
  BuildMenuForm.RemoveBuildMenuChoice(121);
  BuildMenuForm.RemoveBuildMenuChoice(126);
  BuildMenuForm.RemoveBuildMenuChoice(37);
  BuildMenuForm.RemoveBuildMenuChoice(60);
  BuildMenuForm.RemoveBuildMenuChoice(30);
  BuildMenuForm.RemoveBuildMenuChoice(29);
  BuildMenuForm.RemoveBuildMenuChoice(125);
  BuildMenuForm.RemoveBuildMenuChoice(35);
  BuildMenuForm.RemoveBuildMenuChoice(108);
  BuildMenuForm.RemoveBuildMenuChoice(110);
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

{ ADDRESS: MAIN 0x00002241 }
procedure THintergrund.AppOnActivate(Sender: TObject);
begin
  if DATEN.RestoreGameWindowsOnActivate <> 0 then
    DATEN.RestoreAndFocusGameWindows{$IFDEF WIN32}
  else RaiseDialogsOverPicture{$ENDIF};
end;

{ ADDRESS: MAIN 0x00002254 }
procedure THintergrund.FormShow(Sender: TObject);
begin
  if DATEN.DeferBackgroundShowToTimer <> 0 then
  begin
    FilmPanel.Hide;
    backgroundimage.Hide;
    Timer1.Interval := 1;
    Timer1.Tag := {$IFDEF ENGLISH}110{$ELSE}100{$ENDIF};
    Timer1.Enabled := True;
    DATEN.DeferBackgroundShowToTimer := 0;
  end;
end;

{ ADDRESS: ENGLISH 0x00020591 }
{ ADDRESS: MAIN 0x00002466 }
procedure THintergrund.Timer1Timer(Sender: TObject);
type
  TPlayerColorOrderCopy = packed record Bytes: array[0..7] of Byte; end;
  PPlayerColorOrderCopy = ^TPlayerColorOrderCopy;
var
  ActorIndex: Integer;
begin
  case Word(Timer1.Tag) of
    100:
      begin
        InitializeGameResources;
        MAP.SharedButtonBitmaps[0] := TBitmap.Create;
        MAP.SharedButtonBitmaps[1] := TBitmap.Create;
        MAP.SharedButtonBitmaps[2] := TBitmap.Create;
        MAP.SharedButtonBitmaps[3] := TBitmap.Create;
        MAP.SharedButtonBitmaps[4] := TBitmap.Create;
        MAP.SharedButtonBitmaps[5] := TBitmap.Create;
        MAP.SharedButtonBitmaps[6] := TBitmap.Create;
        MAP.SharedButtonBitmaps[7] := TBitmap.Create;
        MAP.SharedButtonBitmaps[8] := TBitmap.Create;
        TBitmap(MAP.SharedButtonBitmaps[0]).LoadFromFile(MAP.BitmapDirectory + 'close.bmp');
        TBitmap(MAP.SharedButtonBitmaps[1]).LoadFromFile(MAP.BitmapDirectory + 'closepre.bmp');
        TBitmap(MAP.SharedButtonBitmaps[2]).LoadFromFile(MAP.BitmapDirectory + 'datB1.bmp');
        TBitmap(MAP.SharedButtonBitmaps[3]).LoadFromFile(MAP.BitmapDirectory + 'datB1pr.bmp');
        TBitmap(MAP.SharedButtonBitmaps[4]).LoadFromFile(MAP.BitmapDirectory + 'datListe.bmp');
        TBitmap(MAP.SharedButtonBitmaps[5]).LoadFromFile(MAP.BitmapDirectory + 'datDow.bmp');
        TBitmap(MAP.SharedButtonBitmaps[6]).LoadFromFile(MAP.BitmapDirectory + 'datDowPr.bmp');
        TBitmap(MAP.SharedButtonBitmaps[7]).LoadFromFile(MAP.BitmapDirectory + 'datUp.bmp');
        TBitmap(MAP.SharedButtonBitmaps[8]).LoadFromFile(MAP.BitmapDirectory + 'datUpPr.bmp');
{$IFNDEF ENGLISH}
        DeactivateWaveMixer;
{$ENDIF}
        Timer1.Tag := {$IFDEF ENGLISH}422{$ELSE}110{$ENDIF};
        Timer1.Interval := 1;
      end;
    110:
      begin
{$IFDEF ENGLISH}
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
          Timer1.Tag := 100;
        end
        else Timer1.Tag := 300;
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
        Timer1.Tag := 300;
{$ENDIF}
        Timer1.Interval := 1;
      end;
    300:
      begin
        Timer1.Tag := 400;
        Timer1.Interval := 1;
      end;
    400:
      begin
        Timer1.Tag := 410;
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
          Timer1.Tag := 420;
      end;
    410:
{$IFDEF WIN32}
      if AVIPlaybackFinished(FilmMediaPlayer) then
{$ELSE}
      if FilmMediaPlayer.Position = FilmMediaPlayer.Length then
{$ENDIF}
      begin
        Timer1.Tag := 420;
        Timer1.Interval := 1;
      end;
    420:
      begin
        if FilmMediaPlayer.Error = 0 then FilmMediaPlayer.Stop;
        FilmMediaPlayer.Close;
        FilmPanel.Hide;
        Enabled := False;
        backgroundimage.Enabled := False;
{$IFNDEF ENGLISH}
        GFX.ReleaseFontResources;
        GFX.InitializeFontResources;
{$ENDIF}
        Timer1.Interval := 10;
        Timer1.Tag := {$IFDEF ENGLISH}100{$ELSE}422{$ENDIF};
      end;
    422:
      begin
        MusikMediaPlayer.FileName := MAP.MusicDirectoryView.Directory + 'holiday.mid';
{$IFDEF WIN32}
        TryOpenMidiPlayer;
{$ELSE}
        MusikMediaPlayer.Open;
{$ENDIF}
        Timer1.Interval := 1;
        Timer1.Tag := 424;
      end;
    424:
      begin
{$IFDEF WIN32}
        PlayOpenMidiPlayer;
{$ELSE}
        if MusikMediaPlayer.Error = 0 then MusikMediaPlayer.Play;
{$ENDIF}
        Timer1.Interval := 1000;
        Timer1.Tag := 430;
{$IFDEF PLUS}
        if SkipIntro then
        begin
          Timer1.Tag := 450;
          Timer1.Interval := 1;
          backgroundimage.Show;
        end;
{$ENDIF}
      end;
    430:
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
        Timer1.Tag := 440;
      end;
    440:
      begin
        backgroundimage.Show;
        Timer1.Interval := 3000;
        Timer1.Tag := 450;
      end;
    450:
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
        Timer1.Tag := 500;
      end;
    500:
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
          Timer1.Tag := 1200;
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
    700:
      begin
        Timer1.Enabled := False;
        Enabled := False;
        GenerateMapWithBusyCursor;
        SaveTerrainMapToFile(MAP.PendingGeneratedMapFileName);
        START.TStartform(MAP.StartFormPtr).ShowStartWindow;
      end;
    1000:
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
        Timer1.Tag := 1111;
{$IFDEF PLUS}
        if SkipIntro then Timer1.Tag := 1200;
{$ENDIF}
        Timer1.Interval := 1;
      end;
    1111:
      begin
        Timer1.Tag := 1113;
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
          Timer1.Tag := 1120;
        Application.ProcessMessages;
        FilmPanel.Show;
        FilmPanel.BringToFront;
      end;
    1113:
{$IFDEF WIN32}
      if AVIPlaybackFinished(FilmMediaPlayer) then
{$ELSE}
      if FilmMediaPlayer.Position = FilmMediaPlayer.Length then
{$ENDIF}
      begin
        Timer1.Tag := 1120;
        Timer1.Interval := 1;
      end;
    1120:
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
        Timer1.Tag := 1200;
      end;
    1130:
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
        Timer1.Tag := 1140;
      end;
    1140:
      begin
        backgroundimage.Show;
        Timer1.Interval := 10;
        Timer1.Tag := 1200;
      end;
    1200:
      begin
        MAP.MapWorkspacePointers[MAP.TerrainProgressSlot] := Pointer(WASNUN.TWasNunForm.Create(Self));
        WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).ShowProgressWindow;
        Enabled := False;
        Timer1.Tag := 1210;
        Timer1.Interval := 10;
      end;
    1210:
      begin
        Timer1.Enabled := False;
        Timer1.Tag := 1220;
        Timer1.Interval := 10;
        GenerateMapWithBusyCursor;
        Timer1.Enabled := True;
      end;
    1220:
      begin
        Timer1.Enabled := False;
        Timer1.Tag := 1225;
        Timer1.Interval := 200;
        WASNUN.TWasNunForm(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).ShowProgressMessage(2);
        LoadGameResources;
        Timer1.Tag := 1500;
        Timer1.Interval := 2;
        Timer1.Enabled := True;
      end;
    1225: ;
    1500:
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
{$IFDEF ENGLISH}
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
                LoadTimedEventsFromFile(MAP.GameDataDirectory + 'ereign1.dat');
                RemoveScenarioBuildingChoices;
              end;
            DATEN.ScenarioGuests:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 3;
                LoadTimedEventsFromFile(MAP.GameDataDirectory + 'ereign2.dat');
              end;
            DATEN.ScenarioKing:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 7;
                LoadTimedEventsFromFile(MAP.GameDataDirectory + 'ereign3.dat');
              end;
            DATEN.ScenarioLuxury:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 2;
                LoadTimedEventsFromFile(MAP.GameDataDirectory + 'ereign4.dat');
                RemoveScenarioBuildingChoices;
              end;
            DATEN.ScenarioSurfer:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 3;
                LoadTimedEventsFromFile(MAP.GameDataDirectory + 'ereign5.dat');
              end;
            DATEN.ScenarioEco:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 0;
                LoadTimedEventsFromFile(MAP.GameDataDirectory + 'ereign6.dat');
                RemoveScenarioBuildingChoices;
              end;
{$IFDEF ENGLISH}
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
          DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] := DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] + 1;
          for ActorIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
            MAP.ActorStatusPtr^.BankruptcyEventIssuedBytes[ActorIndex] := 0;
          for ActorIndex := DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] + 1 to 8 do
            MAP.ActorStatusPtr^.BankruptcyEventIssuedBytes[ActorIndex] := 1;
          GELDMENU.TGeldmenuform(MAP.FinanceMenuFormPtr).ClearFinanceAccountValues;
          DATEN.NewsAudioAndPauseFlags[DATEN.NewsAudioEnabledFlag] := 1;
          DATEN.MusicOptionsView.Enabled := 1;
{$IFDEF ENGLISH}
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

{ ADDRESS: MAIN 0x00003938 }
procedure THintergrund.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  Timer1.Interval := 1;
  if Timer1.Tag = 1113 then Timer1.Tag := 1120;
  if Timer1.Tag = 410 then
  begin
    Timer1.Interval := 1;
    Timer1.Tag := 420;
  end;
end;

{ ADDRESS: MAIN 0x000039b7 }
procedure THintergrund.FilmPanelClick(Sender: TObject);
begin
  if Timer1.Tag = 1113 then
  begin
    Timer1.Interval := 1;
    Timer1.Tag := 1120;
  end;
  if Timer1.Tag = 410 then
  begin
    Timer1.Interval := 1;
    Timer1.Tag := 420;
  end;
end;

{ ADDRESS: MAIN 0x00003a36 }
procedure THintergrund.backgroundimageClick(Sender: TObject);
begin
  FilmPanelClick(Sender);
end;

{ ADDRESS: MAIN 0x00003a4d }
procedure THintergrund.FormCreate(Sender: TObject);
begin
  Application.OnActivate := AppOnActivate;
end;

{ ADDRESS: MAIN 0x00003a77 }
procedure THintergrund.FormActivate(Sender: TObject);
begin
  AppOnActivate(Sender);
end;

{ ADDRESS: MAIN 0x00003a8e }
procedure THintergrund.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  SharedButtonBitmaps[0].Free;
  SharedButtonBitmaps[1].Free;
  SharedButtonBitmaps[2].Free;
  SharedButtonBitmaps[3].Free;
  SharedButtonBitmaps[4].Free;
  SharedButtonBitmaps[5].Free;
  SharedButtonBitmaps[6].Free;
  SharedButtonBitmaps[7].Free;
  SharedButtonBitmaps[8].Free;
  Action := caFree;
end;

{$IFNDEF ENGLISH}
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
