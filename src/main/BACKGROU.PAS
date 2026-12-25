unit Backgrou;
{ Pascal reconstruction of German code segment 0 (16333 bytes).
  Role: form THintergrund (component count 5).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
{$IFDEF HD_WIN32}
{$DEFINE FILM_END_CHECK}
{$ENDIF}
{$IFDEF FREE_DATA}
{$DEFINE FILM_END_CHECK}
{$ENDIF}
interface

uses MPlayer, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, Dialogs;

{$IFDEF HD_WIN32}
function IsMidiPlayerOpen: Boolean;
function TryOpenMidiPlayer: Boolean;
procedure PlayOpenMidiPlayer;
procedure CloseOpenMidiPlayer;
{$ENDIF}

{$IFDEF FILM_END_CHECK}
function AVIPlaybackFinished(Player: TMediaPlayer): Boolean;
{$ENDIF}

{$IFNDEF ENGLISH}
procedure WriteStateHook(var StateFile: file);
procedure ReadStateHook(var StateFile: file);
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
uses {$IFDEF HD}HDVIEW, {$ENDIF}
  STATEIO, DUMMY, HELP, DATEN, MIDIPLAY, BAUMENU, SCHIRM, ENDE, TIMEEVNT, AUKTION, WASNUN,
  PAUSE, SABOTAGE, GFX, INFOBOXU, GAMELOAD, DATMENU, KOMPASS, MONITOR, DARSTELL, START, LADEN,
  WAVEFX, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, SOUND, BAUEN, MAP, UEMAP2, UIBASE;
{$ELSE}
uses STATEIO, DUMMY, DATEN, BAUMENU, SCHIRM, ENDE, AUKTION, SABOTAGE, GFX, INFOBOXU, DATMENU,
  KOMPASS, MONITOR, DARSTELL, START, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU,
  WASNUN, PAUSE, HELP, SOUND, BAUEN, MAP, UEMAP2, UIBASE;
{$ENDIF}

{$IFDEF HD_WIN32}
var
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
    THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Close;
  except
    on EMCIDeviceError do ;
  end;
end;

function TryOpenMidiPlayer: Boolean;
begin
  CloseOpenMidiPlayer;
  with THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer do
    try
      Open;
      MidiPlayerOpen := Error = 0;
    except
      on EMCIDeviceError do MidiPlayerOpen := False;
    end;
  Result := MidiPlayerOpen;
{$IFNDEF HD} { KeepMusicPlaying tries another track }
  if not Result then DATEN.MusicOptionsView.Enabled := 0;
{$ENDIF}
end;

procedure PlayOpenMidiPlayer;
begin
  if not MidiPlayerOpen then Exit;
  with THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer do
    try
      Play;
      if Error = 0 then Exit;
    except
      on EMCIDeviceError do ;
    end;
  CloseOpenMidiPlayer;
{$IFNDEF HD}
  DATEN.MusicOptionsView.Enabled := 0;
{$ENDIF}
end;
{$ENDIF}

{$IFDEF FILM_END_CHECK}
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
  RemoveBuildMenuChoice(111, BuildMenuFormPtr^);
  RemoveBuildMenuChoice(113, BuildMenuFormPtr^);
  RemoveBuildMenuChoice(121, BuildMenuFormPtr^);
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x00020201 }
{ ADDRESS: MAIN 0x000021a0 }
procedure RemoveScenarioBuildingChoices;
begin
  RemoveBuildMenuChoice(111, BuildMenuFormPtr^);
  RemoveBuildMenuChoice(113, BuildMenuFormPtr^);
  RemoveBuildMenuChoice(121, BuildMenuFormPtr^);
  RemoveBuildMenuChoice(126, BuildMenuFormPtr^);
  RemoveBuildMenuChoice(37, BuildMenuFormPtr^);
  RemoveBuildMenuChoice(60, BuildMenuFormPtr^);
  RemoveBuildMenuChoice(30, BuildMenuFormPtr^);
  RemoveBuildMenuChoice(29, BuildMenuFormPtr^);
  RemoveBuildMenuChoice(125, BuildMenuFormPtr^);
  RemoveBuildMenuChoice(35, BuildMenuFormPtr^);
  RemoveBuildMenuChoice(108, BuildMenuFormPtr^);
  RemoveBuildMenuChoice(110, BuildMenuFormPtr^);
end;
{$F+}

{$IFDEF HD_WIN32}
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
    DATEN.RestoreAndFocusGameWindows{$IFDEF HD_WIN32}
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
  PPointerSlot = ^Pointer;
  TPlayerColorOrderCopy = packed record Bytes: array[0..7] of Byte; end;
  PPlayerColorOrderCopy = ^TPlayerColorOrderCopy;
{$IFDEF ENGLISH}
  TStartFormPlayerSetupView = packed record
    FormAndControlsBeforeNameInput: array[0..$3B18] of Byte;
    PlayerDisplayName: string[255];
    InputTailAndLeadingSliderFields: array[0..45] of Byte;
    EconomyLevelSliderValue: UIBASE.TOptionWords;
  end;
{$ELSE}
  TStartFormPlayerSetupView = packed record
    FormAndControlsBeforeNameInput: array[0..$3474] of Byte;
    PlayerDisplayName: string[255];
    InputTailAndLeadingSliderFields: array[0..45] of Byte;
    EconomyLevelSliderValue: UIBASE.TOptionWords;
  end;
{$ENDIF}
  PStartFormPlayerSetupView = ^TStartFormPlayerSetupView;
var
  ActorIndex: Integer;
begin
{$IFDEF ENGLISH}
  case Word(Timer1.Tag) of
    100:
      begin
        GAMELOAD.InitializeGameResources;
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
        Timer1.Tag := 422;
        Timer1.Interval := 1;
      end;
    110:
      begin
        DeactivateWaveMixer;
{$IFDEF HD}
        WindowState := wsNormal;
        MAP.DisplayWidth := Screen.Width;
        MAP.DisplayHeight := Screen.Height;
        SetBounds((Screen.Width - HDVIEW.WindowWidth) div 2, (Screen.Height - HDVIEW.WindowHeight) div 2,
          HDVIEW.WindowWidth, HDVIEW.WindowHeight);
        backgroundimage.Stretch := True;
{$ENDIF}
        FilmPanel.Height := 320;
        FilmPanel.Width := 432;
        FilmPanel.Top := (Height - FilmPanel.Height) div 2;
        FilmPanel.Left := (Width - FilmPanel.Width) div 2;
{$IFNDEF HD}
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
{$ENDIF}
{$IFDEF HD}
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
{$ELSE}
        backgroundimage.Width := MAP.DisplayWidth;
        backgroundimage.Height := MAP.DisplayHeight;
        backgroundimage.Top := 0;
        backgroundimage.Left := 0;
{$ENDIF}
{$IFDEF BILINGUAL}
        if SkipIntro then
        begin
          FilmPanel.Hide;
          Enabled := False;
          backgroundimage.Enabled := False;
          Timer1.Tag := 100;
        end
        else Timer1.Tag := 300;
{$ELSE}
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
{$IFDEF FILM_END_CHECK}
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
        Timer1.Interval := 10;
        Timer1.Tag := 100;
      end;
    422:
      begin
        MusikMediaPlayer.FileName := MAP.MusicDirectoryView.Directory + 'holiday.mid';
{$IFDEF HD_WIN32}
        TryOpenMidiPlayer;
{$ELSE}
        MusikMediaPlayer.Open;
{$ENDIF}
        Timer1.Interval := 1;
        Timer1.Tag := 424;
      end;
    424:
      begin
{$IFDEF HD_WIN32}
        PlayOpenMidiPlayer;
{$ELSE}
        if MusikMediaPlayer.Error = 0 then MusikMediaPlayer.Play;
{$ENDIF}
        Timer1.Interval := 1000;
        Timer1.Tag := 430;
{$IFDEF BILINGUAL}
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
{$IFDEF HD}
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
{$IFDEF HD}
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
{$IFDEF MULTIPLAYER}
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
        START.InitializeStartWindow(START.PStartWindowStateView(MAP.StartFormPtr)^);
        ActivateWaveMixer;
        START.ShowStartWindow(START.PStartModeControlsView(MAP.StartFormPtr)^);
      end;
    700:
      begin
        Timer1.Enabled := False;
        Enabled := False;
        GAMELOAD.GenerateMapWithBusyCursor;
        SaveTerrainMapToFile(MAP.PendingGeneratedMapFileName);
        START.ShowStartWindow(START.PStartModeControlsView(MAP.StartFormPtr)^);
      end;
    1000:
      begin
        START.ReleaseStartWindowBitmaps(@START.TStartWindowStateView(MAP.StartFormPtr^));
        if Byte(ScenarioModeFlag) <> 0 then
        begin
{$IFDEF HD_WIN32}
          MAP.PlayerSetupSnapshot.PlayerDisplayName := START.PStartWindowStateView(MAP.StartFormPtr)^.PlayerNameInput.Text;
{$ELSE}
          MAP.PlayerSetupSnapshot.PlayerDisplayName := PStartFormPlayerSetupView(MAP.StartFormPtr)^.PlayerDisplayName;
{$ENDIF}
          PPlayerColorOrderCopy(@MAP.PlayerSetupSnapshot.PlayerColorOrder)^ :=
            PPlayerColorOrderCopy(@DATEN.OwnerColorState.PlayerColorOrder)^;
{$IFDEF HD_WIN32}
          DATEN.StartMenuEconomyLevelSnapshot :=
            UIBASE.TOptionWords(START.PStartWindowStateView(MAP.StartFormPtr)^.EconomyLevelSlider.Value);
{$ELSE}
          DATEN.StartMenuEconomyLevelSnapshot := PStartFormPlayerSetupView(MAP.StartFormPtr)^.EconomyLevelSliderValue;
{$ENDIF}
        end;
        TObject(MAP.StartFormPtr).Free;
        Timer1.Tag := 1111;
{$IFDEF BILINGUAL}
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
{$IFDEF FILM_END_CHECK}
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
{$IFDEF HD}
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
        WASNUN.ShowProgressWindow(DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
        Enabled := False;
        Timer1.Tag := 1210;
        Timer1.Interval := 10;
      end;
    1210:
      begin
        Timer1.Enabled := False;
        Timer1.Tag := 1220;
        Timer1.Interval := 10;
        GAMELOAD.GenerateMapWithBusyCursor;
        Timer1.Enabled := True;
      end;
    1220:
      begin
        Timer1.Enabled := False;
        Timer1.Tag := 1225;
        Timer1.Interval := 200;
        WASNUN.ShowProgressMessage(2, @DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
        GAMELOAD.LoadGameResources;
        Timer1.Tag := 1500;
        Timer1.Interval := 2;
        Timer1.Enabled := True;
      end;
    1225: ;
    1500:
      begin
        SCHIRM.InitializeMainWindowControls(SCHIRM.TMainWindowStateView(MAP.MainScreenFormPtr^));
        Timer1.Enabled := False;
{$IFDEF MULTIPLAYER}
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
          WASNUN.ShowProgressMessage(0, @DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
          WASNUN.UpdateProgressPercent(100, @DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
          DATEN.RestoreMainMapScrollbarBackgrounds;
          WASNUN.UpdateProgressPercent(100, @DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
          LoadSavedGame(MAP.MapScenarioSoundPaths.MapDirectory + DATEN.SelectedMapFileName);
          DATEN.ApplyAudioAndRefreshWindows;
        end;
        if Byte(ScenarioModeFlag) <> 0 then
        begin
          WASNUN.ShowProgressMessage(0, @DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
          WASNUN.UpdateProgressPercent(100, @DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
          DATEN.RestoreMainMapScrollbarBackgrounds;
          case ShortInt(DATEN.ScenarioStateFlags[0]) of
            1: LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory + 'Geld.his');
            2: LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory + 'Urlauber.his');
            3: LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory + 'Koenig.his');
            4: LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory + 'Luxus.his');
            5: LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory + 'Surfer.his');
            6: LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory + 'Oeko.his');
            8: LoadSavedGame(MAP.UpgradeDirectoryPath + 'Weltwund.his');
            9: LoadSavedGame(MAP.UpgradeDirectoryPath + 'Camper.his');
            10: LoadSavedGame(MAP.UpgradeDirectoryPath + 'BBonly.his');
            11: LoadSavedGame(MAP.UpgradeDirectoryPath + 'PRWunder.his');
            12: LoadSavedGame(MAP.UpgradeDirectoryPath + 'Hurryup.his');
            13: LoadSavedGame(MAP.UpgradeDirectoryPath + 'Challeng.his');
          end;
          DATEN.TileOwnerDisplayNames[1] := MAP.PlayerSetupSnapshot.PlayerDisplayName;
          PPlayerColorOrderCopy(@DATEN.OwnerColorState.PlayerColorOrder)^ :=
            PPlayerColorOrderCopy(@MAP.PlayerSetupSnapshot.PlayerColorOrder)^;
          DATEN.EconomyDifficulty := DATEN.StartMenuEconomyLevelSnapshot.EconomyDifficulty;
          case DATEN.EconomyDifficulty of
            0:
              begin
                MAP.FinanceTerms.LoanLimit := MAP.FinanceTerms.LoanLimit * 2;
                MAP.FinanceTerms.InitialFunds := MAP.FinanceTerms.LoanLimit div 2;
                DATEN.GameFeatureFlags[5] := 0;
                DATEN.PlayerRatingPenaltyFlag := 1;
              end;
            1:
              begin
                { The self-assignment is kept: dropping it changes the generated code. }
                MAP.FinanceTerms.LoanLimit := MAP.FinanceTerms.LoanLimit;
                MAP.FinanceTerms.InitialFunds := MAP.FinanceTerms.LoanLimit div 2;
                DATEN.GameFeatureFlags[5] := 1;
                DATEN.PlayerRatingPenaltyFlag := 0;
              end;
            2:
              begin
                MAP.FinanceTerms.LoanLimit := MAP.FinanceTerms.LoanLimit div 2;
                MAP.FinanceTerms.InitialFunds := MAP.FinanceTerms.LoanLimit div 2;
                DATEN.GameFeatureFlags[5] := 1;
                DATEN.PlayerRatingPenaltyFlag := 0;
              end;
          end;
          MAP.FinanceTerms.LoanChargeFactor := 6;
          MAP.ActorLedgerAndWave.Balances[1] := MAP.FinanceTerms.InitialFunds;
          WORLDOBJ.SetActorLoanBalance(MAP.FinanceTerms.InitialFunds, 1);
          case ShortInt(DATEN.ScenarioStateFlags[0]) of
            1:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 1;
                TIMEEVNT.LoadTimedEventsFromFile(MAP.GameDataDirectory + 'ereign1.dat');
                RemoveScenarioBuildingChoices;
              end;
            2:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 3;
                TIMEEVNT.LoadTimedEventsFromFile(MAP.GameDataDirectory + 'ereign2.dat');
              end;
            3:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 7;
                TIMEEVNT.LoadTimedEventsFromFile(MAP.GameDataDirectory + 'ereign3.dat');
              end;
            4:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 2;
                TIMEEVNT.LoadTimedEventsFromFile(MAP.GameDataDirectory + 'ereign4.dat');
                RemoveScenarioBuildingChoices;
              end;
            5:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 3;
                TIMEEVNT.LoadTimedEventsFromFile(MAP.GameDataDirectory + 'ereign5.dat');
              end;
            6:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 0;
                TIMEEVNT.LoadTimedEventsFromFile(MAP.GameDataDirectory + 'ereign6.dat');
                RemoveScenarioBuildingChoices;
              end;
            8:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 4;
                TIMEEVNT.LoadTimedEventsFromFile(MAP.UpgradeDirectoryPath + 'ereign7.dat');
                RemoveScenarioBuildingChoices;
              end;
            9:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 3;
                TIMEEVNT.LoadTimedEventsFromFile(MAP.UpgradeDirectoryPath + 'ereign8.dat');
              end;
            10:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 7;
                TIMEEVNT.LoadTimedEventsFromFile(MAP.UpgradeDirectoryPath + 'ereign9.dat');
                BAUEN.SetScenario10BuildingChoiceCount;
              end;
            11:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 4;
                TIMEEVNT.LoadTimedEventsFromFile(MAP.UpgradeDirectoryPath + 'ereign10.dat');
                RemoveEventVenueBuildingChoices;
              end;
            12:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 0;
                TIMEEVNT.LoadTimedEventsFromFile(MAP.UpgradeDirectoryPath + 'ereign11.dat');
                RemoveScenarioBuildingChoices;
                BAUMENU.ResetBuildMode14Scroll(BAUMENU.PBuildMenuState(MAP.BuildMenuFormPtr)^);
              end;
            13:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 5;
                TIMEEVNT.LoadTimedEventsFromFile(MAP.UpgradeDirectoryPath + 'ereign12.dat');
                RemoveScenarioBuildingChoices;
              end;
          end;
          DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] := DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] + 1;
          for ActorIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
            MAP.ActorStatusPtr^.BankruptcyEventIssuedBytes[ActorIndex] := 0;
          for ActorIndex := DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] + 1 to 8 do
            MAP.ActorStatusPtr^.BankruptcyEventIssuedBytes[ActorIndex] := 1;
          GELDMENU.ClearFinanceAccountValues(@GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
          DATEN.NewsAudioAndPauseFlags[0] := 1;
          DATEN.MusicOptionsView.Enabled := 1;
          case ShortInt(DATEN.ScenarioStateFlags[0]) of
            1, 2, 3, 4, 5, 6, 7, 8, 11, 13: BAUEN.InitializeActorBuildSeeds;
          end;
          DATEN.ApplyAudioAndRefreshWindows;
        end;
        WASNUN.UpdateProgressPercent(100, @DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
        WASNUN.HideProgressWindow(@DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
        TObject(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).Free;
        SCHIRM.ActivateMainWindowAfterStartup(@SCHIRM.TMainWindowStateView(MAP.MainScreenFormPtr^));
      end;
  end;
{$ELSE}
  case Word(Timer1.Tag) of
    100:
      begin
        GFX.InitializeGameResources;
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
        DeactivateWaveMixer;
        Timer1.Tag := 110;
        Timer1.Interval := 1;
      end;
    110:
      begin
        FilmPanel.Height := 320;
        FilmPanel.Width := 432;
        FilmPanel.Top := (Height - FilmPanel.Height) div 2;
        FilmPanel.Left := (Width - FilmPanel.Width) div 2;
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
{$IFDEF FILM_END_CHECK}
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
        GFX.ReleaseFontResources;
        GFX.InitializeFontResources;
        Timer1.Interval := 10;
        Timer1.Tag := 422;
      end;
    422:
      begin
        MusikMediaPlayer.FileName := MAP.MusicDirectoryView.Directory + 'holiday.mid';
{$IFDEF HD_WIN32}
        TryOpenMidiPlayer;
{$ELSE}
        MusikMediaPlayer.Open;
{$ENDIF}
        Timer1.Interval := 1;
        Timer1.Tag := 424;
      end;
    424:
      begin
{$IFDEF HD_WIN32}
        PlayOpenMidiPlayer;
{$ELSE}
        if MusikMediaPlayer.Error = 0 then MusikMediaPlayer.Play;
{$ENDIF}
        Timer1.Interval := 1000;
        Timer1.Tag := 430;
      end;
    430:
      begin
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
        Timer1.Interval := 1;
        Timer1.Tag := 500;
      end;
    500:
      begin
        Timer1.Enabled := False;
        Enabled := False;
        MAP.StartFormPtr := Pointer(START.TStartform.Create(Application));
        START.InitializeStartWindow(START.PStartWindowStateView(MAP.StartFormPtr)^);
        ActivateWaveMixer;
        START.ShowStartWindow(START.PStartModeControlsView(MAP.StartFormPtr)^);
      end;
    700:
      begin
        Timer1.Enabled := False;
        Enabled := False;
        GFX.GenerateMapWithBusyCursor;
        SaveTerrainMapToFile(MAP.PendingGeneratedMapFileName);
        START.ShowStartWindow(START.PStartModeControlsView(MAP.StartFormPtr)^);
      end;
    1000:
      begin
        START.ReleaseStartWindowBitmaps(@START.TStartWindowStateView(MAP.StartFormPtr^));
        if Byte(ScenarioModeFlag) <> 0 then
        begin
{$IFDEF HD_WIN32}
          MAP.PlayerSetupSnapshot.PlayerDisplayName := START.PStartWindowStateView(MAP.StartFormPtr)^.PlayerNameInput.Text;
{$ELSE}
          MAP.PlayerSetupSnapshot.PlayerDisplayName := PStartFormPlayerSetupView(MAP.StartFormPtr)^.PlayerDisplayName;
{$ENDIF}
          PPlayerColorOrderCopy(@MAP.PlayerSetupSnapshot.PlayerColorOrder)^ :=
            PPlayerColorOrderCopy(@DATEN.OwnerColorState.PlayerColorOrder)^;
{$IFDEF HD_WIN32}
          DATEN.StartMenuEconomyLevelSnapshot :=
            UIBASE.TOptionWords(START.PStartWindowStateView(MAP.StartFormPtr)^.EconomyLevelSlider.Value);
{$ELSE}
          DATEN.StartMenuEconomyLevelSnapshot := PStartFormPlayerSetupView(MAP.StartFormPtr)^.EconomyLevelSliderValue;
{$ENDIF}
        end;
        TObject(MAP.StartFormPtr).Free;
        Timer1.Tag := 1111;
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
{$IFDEF FILM_END_CHECK}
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
        WASNUN.ShowProgressWindow(DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
        Enabled := False;
        Timer1.Tag := 1210;
        Timer1.Interval := 10;
      end;
    1210:
      begin
        Timer1.Enabled := False;
        Timer1.Tag := 1220;
        Timer1.Interval := 10;
        GFX.GenerateMapWithBusyCursor;
        Timer1.Enabled := True;
      end;
    1220:
      begin
        Timer1.Enabled := False;
        Timer1.Tag := 1225;
        Timer1.Interval := 200;
        WASNUN.ShowProgressMessage(2, @DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
        GFX.LoadGameResources;
        Timer1.Tag := 1500;
        Timer1.Interval := 2;
        Timer1.Enabled := True;
      end;
    1225: ;
    1500:
      begin
        SCHIRM.InitializeMainWindowControls(SCHIRM.TMainWindowStateView(MAP.MainScreenFormPtr^));
        Timer1.Enabled := False;
        if LoadMapFlag <> 0 then
        begin
          WASNUN.ShowProgressMessage(0, @DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
          WASNUN.UpdateProgressPercent(100, @DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
          DATEN.RestoreMainMapScrollbarBackgrounds;
          WASNUN.UpdateProgressPercent(100, @DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
          LoadSavedGame(MAP.MapScenarioSoundPaths.MapDirectory + DATEN.SelectedMapFileName);
          DATEN.ApplyAudioAndRefreshWindows;
        end;
        if Byte(ScenarioModeFlag) <> 0 then
        begin
          WASNUN.ShowProgressMessage(0, @DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
          WASNUN.UpdateProgressPercent(100, @DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
          DATEN.RestoreMainMapScrollbarBackgrounds;
          case ShortInt(DATEN.ScenarioStateFlags[0]) of
            1: LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory + 'Geld.his');
            2: LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory + 'Urlauber.his');
            3: LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory + 'Koenig.his');
            4: LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory + 'Luxus.his');
            5: LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory + 'Surfer.his');
            6: LoadSavedGame(MAP.MapScenarioSoundPaths.ScenarioDirectory + 'Oeko.his');
          end;
          DATEN.TileOwnerDisplayNames[1] := MAP.PlayerSetupSnapshot.PlayerDisplayName;
          PPlayerColorOrderCopy(@DATEN.OwnerColorState.PlayerColorOrder)^ :=
            PPlayerColorOrderCopy(@MAP.PlayerSetupSnapshot.PlayerColorOrder)^;
          DATEN.EconomyDifficulty := DATEN.StartMenuEconomyLevelSnapshot.EconomyDifficulty;
          case DATEN.EconomyDifficulty of
            0:
              begin
                MAP.FinanceTerms.LoanLimit := MAP.FinanceTerms.LoanLimit * 2;
                MAP.FinanceTerms.InitialFunds := MAP.FinanceTerms.LoanLimit div 2;
                DATEN.GameFeatureFlags[5] := 0;
                DATEN.PlayerRatingPenaltyFlag := 1;
              end;
            1:
              begin
                { The self-assignment is kept: dropping it changes the generated code. }
                MAP.FinanceTerms.LoanLimit := MAP.FinanceTerms.LoanLimit;
                MAP.FinanceTerms.InitialFunds := MAP.FinanceTerms.LoanLimit div 2;
                DATEN.GameFeatureFlags[5] := 1;
                DATEN.PlayerRatingPenaltyFlag := 0;
              end;
            2:
              begin
                MAP.FinanceTerms.LoanLimit := MAP.FinanceTerms.LoanLimit div 2;
                MAP.FinanceTerms.InitialFunds := MAP.FinanceTerms.LoanLimit div 2;
                DATEN.GameFeatureFlags[5] := 1;
                DATEN.PlayerRatingPenaltyFlag := 0;
              end;
          end;
          MAP.FinanceTerms.LoanChargeFactor := 6;
          MAP.ActorLedgerAndWave.Balances[1] := MAP.FinanceTerms.InitialFunds;
          WORLDOBJ.SetActorLoanBalance(MAP.FinanceTerms.InitialFunds, 1);
          case ShortInt(DATEN.ScenarioStateFlags[0]) of
            1:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 1;
                DATEN.LoadTimedEventsFromFile(MAP.GameDataDirectory + 'ereign1.dat');
                RemoveScenarioBuildingChoices;
              end;
            2:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 3;
                DATEN.LoadTimedEventsFromFile(MAP.GameDataDirectory + 'ereign2.dat');
              end;
            3:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 7;
                DATEN.LoadTimedEventsFromFile(MAP.GameDataDirectory + 'ereign3.dat');
              end;
            4:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 2;
                DATEN.LoadTimedEventsFromFile(MAP.GameDataDirectory + 'ereign4.dat');
                RemoveScenarioBuildingChoices;
              end;
            5:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 3;
                DATEN.LoadTimedEventsFromFile(MAP.GameDataDirectory + 'ereign5.dat');
              end;
            6:
              begin
                DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] := 0;
                DATEN.LoadTimedEventsFromFile(MAP.GameDataDirectory + 'ereign6.dat');
                RemoveScenarioBuildingChoices;
              end;
          end;
          DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] := DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex] + 1;
          for ActorIndex := 1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do
            MAP.ActorStatusPtr^.BankruptcyEventIssuedBytes[ActorIndex] := 0;
          for ActorIndex := DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] + 1 to 8 do
            MAP.ActorStatusPtr^.BankruptcyEventIssuedBytes[ActorIndex] := 1;
          GELDMENU.ClearFinanceAccountValues(@GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
          DATEN.NewsAudioAndPauseFlags[0] := 1;
          DATEN.MusicOptionsView.Enabled := 1;
          BAUEN.InitializeActorBuildSeeds;
          DATEN.ApplyAudioAndRefreshWindows;
        end;
        WASNUN.UpdateProgressPercent(100, @DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
        WASNUN.HideProgressWindow(@DATMENU.TProgressWindowView(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
        TObject(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).Free;
        SCHIRM.ActivateMainWindowAfterStartup(@SCHIRM.TMainWindowStateView(MAP.MainScreenFormPtr^));
      end;
  end;
{$ENDIF}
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
procedure WriteStateHook(var StateFile: file);
begin
end;

{ ADDRESS: MAIN 0x00003b06 }
procedure ReadStateHook(var StateFile: file);
begin
end;
{$ENDIF}
end.
