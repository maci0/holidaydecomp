unit Monitor;
{ Pascal reconstruction of German code segment 9 (16016 bytes).
  Role: form TFernseher (component count 5): the news monitor, saved-game load and save, terrain map
  save, session option setup, and the building, ground position, graphic, ground number, road, river, price, name,
  sabotage text and message table loaders.
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface
uses WinTypes, MPlayer, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, UIBASE;
type
  TSharedMonitorMediaName = UIBASE.TSharedMonitorMediaName;
  TSharedMonitorMediaNames = UIBASE.TSharedMonitorMediaNames;
  PSharedMonitorMediaNames = UIBASE.PSharedMonitorMediaNames;
  TSharedMonitorHeader = UIBASE.TSharedMonitorHeader;
  PSharedMonitorHeader = UIBASE.PSharedMonitorHeader;
  TSharedMonitorTemplateTable = UIBASE.TSharedMonitorTemplateTable;
  PSharedMonitorTemplateTable = UIBASE.PSharedMonitorTemplateTable;
  TNewsQueueEntry = UIBASE.TNewsQueueEntry;
  TSharedMonitorBounds = packed record MinX, MinY, MaxX, MaxY: SmallInt; end;
  TNewsQueueStorage = UIBASE.TNewsQueueStorage;
  PNewsQueueStorage = UIBASE.PNewsQueueStorage;
const
  NewsCategoryByMessageKind: array[0..89] of Word = (
    0, 0, 0, 255, 2, 4, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 255, 255,
    255, 0, 0, 4, 0, 0, 0, 4, 4, 3, 3, 2, 2, 2, 0, 0, 0, 0,
    0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 2, 2, 2, 1, 1, 1, 1, 1,
    1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 4, 4, 4);
  MonitorControlBounds: array[0..6] of TSharedMonitorBounds = (
    (MinX: 0; MinY: 0; MaxX: 352; MaxY: 319),
    (MinX: 107; MinY: 278; MaxX: 139; MaxY: 310),
    (MinX: 143; MinY: 278; MaxX: 175; MaxY: 310),
    (MinX: 179; MinY: 278; MaxX: 211; MaxY: 310),
    (MinX: 215; MinY: 278; MaxX: 247; MaxY: 310),
    (MinX: 0; MinY: 0; MaxX: 16; MaxY: 16),
    (MinX: 16; MinY: 0; MaxX: 352; MaxY: 16));
procedure CloseNewsMonitor;
procedure QueueNewsMessage(MessageKind, FirstNameIndex, SecondNameIndex: Word;
  FirstAmount, SecondAmount, EventPoint: LongInt; CenterOnEvent: Boolean);
procedure ShowNewsEntry(NewsIndex: Word);
procedure HandleMonitorImageMouseDown(X, Y: Integer);
procedure HandleMonitorImageMouseUp(X, Y: Integer);
procedure HandleMonitorTitleMouseDown(X, Y: Integer);
procedure HandleMonitorTitleMouseUp(X, Y: Integer);
procedure UpdateNewsMonitorPlayback;
procedure LoadNewsMonitorResources;
procedure FreeNewsMonitorResources;
procedure WriteNewsMonitorState(var StateFile: file);
procedure ReadNewsMonitorState(var StateFile: file);
procedure InitializeSessionOptions;
procedure LoadSavedGame(FileName: {$IFDEF PLUS}AnsiString; ForLan: Boolean = False{$ELSE}string{$ENDIF});
procedure SaveGameToFile(FileName: string);
{$IFDEF PLUS}
{ With a backslash. The same for every installed game, so each finds the LAN saves of the others. }
function LanSaveFolder: AnsiString;
{ '' if there is none. }
function NewestLanSave: AnsiString;
function IsLanSave(const FileName: AnsiString): Boolean;
procedure SaveLanGame(const FileName: AnsiString);
{ Saves the game under a name of its own if the last time was long enough ago. Call it only between two ticks. }
procedure AutoSave;
procedure RestartAutoSave;
{$ENDIF}
procedure SaveTerrainMapToFile(FileName: string);
procedure LoadBuildingPositions;
procedure LoadBuildingNumbers;
procedure LoadGroundPositions;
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
type
  TFernseher = class(TForm)
    tvimage: TImage;
    tvleiimage: TImage;
    MediaPlayer1: TMediaPlayer;
    Panel1: TPanel;
    MediaPlayer2: TMediaPlayer;
  private
    TitleDragging: Byte;
    TitleDragAnchor, TitleDragCursor: WinTypes.TPoint;
    TitleExpandedHeight: Integer;
    TitleCollapsed: Byte;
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
{$IFDEF EXPANDED}
uses {$IFDEF PLUS}ACHIEVE, PLUSVIEW, LANGAME, LANSTATE, {$ENDIF}
  WINPROCS, STATEIO, SESSION, MODEBAR, DUMMY, HELP, ABRECHNE, BACKGROU, DATEN, MIDIPLAY, COMMONTX,
  BAUMENU, MAPCURS, MAPTOOLS, SCHIRM, ENDE, TIMEEVNT, AUKTION, WASNUN, PAUSE, SABOTAGE, GFX, INFOBOXU,
  DATMENU, KOMPASS, DARSTELL, LADEN, WAVEFX, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, ANIM,
  OBJEKT, SOUND, BAUEN, MAP, UEMAP2;
{$ELSE}
uses WinProcs, STATEIO, BACKGROU, DUMMY, ABRECHNE, SESSION, DATEN, MODEBAR, TIMEEVNT, BAUMENU,
  MIDIPLAY, MAPCURS, SCHIRM, ENDE, COMMONTX, AUKTION, SABOTAGE, MAPTOOLS, GFX, INFOBOXU, DATMENU,
  KOMPASS, DARSTELL, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, WASNUN, PAUSE, HELP,
  ANIM, OBJEKT, SOUND, WAVEFX, BAUEN, MAP, UEMAP2;
{$ENDIF}
const
  LastNewsQueueIndex = 25;
  LastNewsMessageKind = 89;
  MonitorRegionJumpToEvent = 1;
  MonitorRegionPreviousNews = 2;
  MonitorRegionNextNews = 3;
  MonitorRegionCloseButton = 4;
  MonitorRegionTitleClose = 5;
  MonitorRegionTitleBar = 6;
  NewsPlaybackIdle = 0;
  NewsPlaybackVideoPlaying = 1;
  NewsPlaybackVideoStopped = 2;
  NewsPlaybackManualBrowse = 3;
  MonitorWindowWidth = 352;
  MonitorWindowHeight = 335;
  MonitorTitleBarHeight = 16;
  MonitorImageHeight = 319;
var
  TV: TFernseher absolute MAP.MonitorFormPtr;
  Main: THauptschirm absolute MAP.MainScreenFormPtr;
{$IFDEF PLUS}
  LastAutoSave: LongWord;
{$ENDIF}

{$F-}
{ ADDRESS: ENGLISH 0x000901bd }
{ ADDRESS: ERWEITERT 0x000901bd }
{ ADDRESS: MAIN 0x000901bd }
procedure PlayMonitorVideo(FileName: string);
var
  SavedTimerEnabled, SavedMainEnabled: Boolean;
{$IFDEF PLUS}
  VideoDestination: TRect;
{$ENDIF}
  InfoBox: TForm absolute MAP.InfoBoxFormPtr;
begin
  if TV.Visible then
  begin
    DeactivateWaveMixer;
    SavedTimerEnabled := Main.AnimationsTimer.Enabled;
    Main.AnimationsTimer.Enabled := False;
    SavedMainEnabled := Main.Enabled;
    Main.Enabled := True;
    Main.SetFocus;
    Main.Enabled := SavedMainEnabled;
    Application.ProcessMessages;
    MAP.NewsPlaybackPhase := NewsPlaybackVideoPlaying;
    TV.Panel1.Height := 0;
    TV.Panel1.Show;
    InfoBox.SetFocus;
{$IFDEF PLUS}
    TV.Panel1.Left := 9 * UIScale;
    TV.Panel1.Top := 25 * UIScale;
    TV.Panel1.Width := 332 * UIScale;
{$ELSE}
    TV.Panel1.Left := 9;
    TV.Panel1.Top := 25;
    TV.Panel1.Width := 332;
{$ENDIF}
    MAP.NewsVideoPlaying := 1;
    TV.MediaPlayer1.FileName := MAP.MovieDirectory + FileName;
    TV.MediaPlayer1.Open;
{$IFDEF PLUS}
    SetRect(VideoDestination, 0, 0, TV.Panel1.Width, 256 * UIScale);
    TV.MediaPlayer1.DisplayRect := VideoDestination;
{$ENDIF}
    TV.MediaPlayer1.Play;
    Application.ProcessMessages;
    TV.Panel1.Height := 256{$IFDEF PLUS} * UIScale{$ENDIF};
    Main.AnimationsTimer.Enabled := SavedTimerEnabled;
  end;
end;

{ ADDRESS: ENGLISH 0x0009034f }
{ ADDRESS: ERWEITERT 0x0009034f }
{ ADDRESS: MAIN 0x0009034f }
procedure StopMonitorVideo;
begin
  MAP.NewsPlaybackPhase := NewsPlaybackVideoStopped;
  TV.Panel1.Hide;
  TV.MediaPlayer1.Eject;
  MAP.NewsVideoPlaying := 0;
  TV.MediaPlayer1.Close;
  if MAP.NewsSpeechOpen = 1 then
  begin
    TV.MediaPlayer2.Close;
    ActivateWaveMixer;
    SetWaveOutputVolume(MAP.WaveEffectsVolume);
    MAP.NewsSpeechOpen := 0;
  end;
end;

{ ADDRESS: ENGLISH 0x000903c5 }
{ ADDRESS: ERWEITERT 0x000903c5 }
{ ADDRESS: MAIN 0x000903c5 }
function FormatNewsMessage(NewsIndex: Word): string;
type
  TMonitorUnused = packed record
    UnusedBytes0: array[0..3] of Byte;
    UnusedFirstWord: Word;
    UnusedBytes6: array[0..1] of Byte;
    UnusedSecondWord: Word;
    UnusedBytesA: array[0..2] of Byte;
    UnusedTrailingByte: Byte;
    UnusedBytesE: array[0..1] of Byte;
  end;
var
  FormattedMessage: string;
  TemplateCharIndex: Integer;
  Unused: TMonitorUnused;
begin
  TemplateCharIndex := 1;
  Unused.UnusedTrailingByte := 0;
  FormattedMessage := '';
  Unused.UnusedSecondWord := 0;
  Unused.UnusedFirstWord := 0;
  repeat
    case MAP.NewsTemplateTablePtrs[MAP.NewsQueuePtr^[NewsIndex].TemplateCode mod 3]^[MAP.NewsQueuePtr^[
      NewsIndex].TemplateCode div 3][TemplateCharIndex] of
      '&':
        begin
          Inc(TemplateCharIndex);
          case MAP.NewsTemplateTablePtrs[MAP.NewsQueuePtr^[NewsIndex].TemplateCode mod 3]^[MAP.NewsQueuePtr^[
            NewsIndex].TemplateCode div 3][TemplateCharIndex] of
            '1':
              begin
                FormattedMessage := FormattedMessage + DATEN.TileOwnerDisplayNames[MAP.NewsQueuePtr^[
                  NewsIndex].FirstNameIndex];
                Inc(TemplateCharIndex);
              end;
            '2':
              begin
                FormattedMessage := FormattedMessage + DATEN.TileOwnerDisplayNames[MAP.NewsQueuePtr^[
                  NewsIndex].SecondNameIndex];
                Inc(TemplateCharIndex);
              end;
          end;
          FormattedMessage := FormattedMessage + ' ';
        end;
      '}':
        begin
          Inc(TemplateCharIndex);
          case MAP.NewsTemplateTablePtrs[MAP.NewsQueuePtr^[NewsIndex].TemplateCode mod 3]^[MAP.NewsQueuePtr^[
            NewsIndex].TemplateCode div 3][TemplateCharIndex] of
            '1':
              begin
                FormattedMessage := FormattedMessage + GFX.FormatScaledInteger(MAP.NewsQueuePtr^[NewsIndex].FirstAmount);
                Inc(TemplateCharIndex);
              end;
            '2':
              begin
                FormattedMessage := FormattedMessage + GFX.FormatScaledInteger(MAP.NewsQueuePtr^[NewsIndex].SecondAmount);
                Inc(TemplateCharIndex);
              end;
          end;
          FormattedMessage := FormattedMessage + ' ';
        end;
      '$':
        begin
          Inc(TemplateCharIndex);
          FormattedMessage := FormattedMessage + MAP.SharedTextPointers.CurrencyTextPtr^;
          FormattedMessage := FormattedMessage + ' ';
        end;
    else
      FormattedMessage := FormattedMessage +
        MAP.NewsTemplateTablePtrs[MAP.NewsQueuePtr^[NewsIndex].TemplateCode mod 3]^[MAP.NewsQueuePtr^[
          NewsIndex].TemplateCode div 3][TemplateCharIndex];
    end;
    Inc(TemplateCharIndex);
  until MAP.NewsTemplateTablePtrs[MAP.NewsQueuePtr^[NewsIndex].TemplateCode mod 3]^[MAP.NewsQueuePtr^[
    NewsIndex].TemplateCode div 3][TemplateCharIndex] = '*';
  FormatNewsMessage := FormattedMessage;
end;
{$F+}

{ ADDRESS: ENGLISH 0x0009077a }
{ ADDRESS: ERWEITERT 0x0009077a }
{ ADDRESS: MAIN 0x0009077a }
procedure CloseNewsMonitor;
begin
  if TV.Visible then
  begin
    MAP.NewsWindowLeft := TV.Left;
    MAP.NewsWindowTop := TV.Top;
    TV.ClientWidth := 0;
    TV.ClientHeight := 0;
    TV.tvleiimage.Height := 0;
    TV.tvleiimage.Width := 0;
    TV.tvimage.Height := 0;
    TV.tvimage.Width := 0;
    DeactivateModeButton(ModeButtonNewsMonitor);
    if MAP.NewsVideoPlaying <> 0 then
      StopMonitorVideo;
    if MAP.NewsSpeechOpen = 1 then
    begin
      TV.MediaPlayer2.Close;
      ActivateWaveMixer;
      SetWaveOutputVolume(MAP.WaveEffectsVolume);
      MAP.NewsSpeechOpen := 0;
    end;
    TV.Hide;
    PlaySoundEffect(SoundWindowClose);
    Main.Show;
  end;
  DATEN.NewsAudioAndPauseFlags[DATEN.GamePausedForNewsFlag] := 0;
  if DATEN.GameFeatureFlags[DATEN.FeatureSoundEffects] <> 0 then
  begin
    ActivateWaveMixer;
    SetWaveOutputVolume(MAP.WaveEffectsVolume);
  end;
end;

{$F-}
{ ADDRESS: ENGLISH 0x0009087f }
{ ADDRESS: ERWEITERT 0x0009087f }
{ ADDRESS: MAIN 0x0009087f }
procedure DrawNewsEntry(NewsIndex: Word);
begin
  MAP.NewsQueueEmptyFlag := 0;
  MAP.NewsBackCanvasHandle := MAP.NewsWindowBackgroundBitmap.Canvas.Handle;
{$IFDEF PLUS}
  MAP.NewsDestCanvasHandle := LogicalCanvas(TV.tvimage).Handle;
{$ELSE}
  MAP.NewsDestCanvasHandle := TV.tvimage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(MAP.NewsDestCanvasHandle, 0, 0, MonitorWindowWidth, MonitorImageHeight,
    MAP.NewsBackCanvasHandle, 0, 0, SRCCOPY);
  MAP.NewsEntryPhotoPtr := Graphics.TBitmap.Create;
  MAP.NewsEntryPhotoPtr.LoadFromFile(MAP.BitmapDirectory + MAP.NewsMediaNamesPtr^[MAP.NewsQueuePtr^[NewsIndex].Kind].Image);
  MAP.NewsSourceCanvasHandle := MAP.NewsEntryPhotoPtr.Canvas.Handle;
{$IFDEF PLUS}
  MAP.NewsDestCanvasHandle := LogicalCanvas(TV.tvimage).Handle;
{$ELSE}
  MAP.NewsDestCanvasHandle := TV.tvimage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(MAP.NewsDestCanvasHandle, 54, 72, 125, 125, MAP.NewsSourceCanvasHandle, 0, 0, SRCCOPY);
  MAP.NewsEntryPhotoPtr.Free;
  if MAP.NewsCenterOnEvent = 1 then
  begin
    MAP.NewsButtonStripCanvasHandle := MAP.NewsButtonStripBitmap.Canvas.Handle;
    WinProcs.BitBlt(MAP.NewsDestCanvasHandle, MonitorControlBounds[MonitorRegionJumpToEvent].MinX,
      MonitorControlBounds[MonitorRegionJumpToEvent].MinY, 32, 32, MAP.NewsButtonStripCanvasHandle, 0, 0, SRCCOPY);
  end;
  GFX.DrawBitmapText(TV.tvimage, GFX.FontBody, 192, 38, 135, 0, TextAlignCenter, MAP.NewsQueuePtr^[NewsIndex].DateText);
  GFX.DrawBitmapText(TV.tvimage, GFX.FontHighlight, 24, 214, 305, 0, TextAlignCenter, FormatNewsMessage(NewsIndex));
  TV.tvimage.Refresh;
end;
{$F+}

{ ADDRESS: ENGLISH 0x00090a54 }
{ ADDRESS: ERWEITERT 0x00090a54 }
{ ADDRESS: MAIN 0x00090a54 }
procedure QueueNewsMessage(MessageKind, FirstNameIndex, SecondNameIndex: Word;
  FirstAmount, SecondAmount, EventPoint: LongInt; CenterOnEvent: Boolean);
var
  UnusedFrameWord, ShiftIndex, SlotIndex: Integer;
begin
{$IFDEF PLUS}
  ACHIEVE.OnNews(MessageKind, FirstNameIndex, SecondNameIndex); if LanMatch then
  begin
    LANGAME.PassNewsOn(MessageKind, FirstNameIndex, SecondNameIndex, FirstAmount, SecondAmount, EventPoint);
    CenterOnEvent := False; { the player may be building somewhere else }
  end;
{$ENDIF}
  MAP.NewsQueueEmptyFlag := 0;
  for SlotIndex := 0 to LastNewsQueueIndex do
    if (MAP.NewsQueuePtr^[SlotIndex].Stamp = -1) or (SlotIndex = LastNewsQueueIndex) then
    begin
      MAP.SelectedNewsIndex := SlotIndex;
      MAP.LatestNewsSlotIndex := SlotIndex;
      if SlotIndex = LastNewsQueueIndex then
        for ShiftIndex := 0 to LastNewsQueueIndex - 1 do
        begin
          MAP.NewsQueuePtr^[ShiftIndex].Stamp := MAP.NewsQueuePtr^[ShiftIndex + 1].Stamp;
          MAP.NewsQueuePtr^[ShiftIndex].FirstNameIndex := MAP.NewsQueuePtr^[ShiftIndex + 1].FirstNameIndex;
          MAP.NewsQueuePtr^[ShiftIndex].SecondNameIndex := MAP.NewsQueuePtr^[ShiftIndex + 1].SecondNameIndex;
          MAP.NewsQueuePtr^[ShiftIndex].FirstAmount := MAP.NewsQueuePtr^[ShiftIndex + 1].FirstAmount;
          MAP.NewsQueuePtr^[ShiftIndex].SecondAmount := MAP.NewsQueuePtr^[ShiftIndex + 1].SecondAmount;
          MAP.NewsQueuePtr^[ShiftIndex].TemplateCode := MAP.NewsQueuePtr^[ShiftIndex + 1].TemplateCode;
          MAP.NewsQueuePtr^[ShiftIndex].Kind := MAP.NewsQueuePtr^[ShiftIndex + 1].Kind;
          MAP.NewsQueuePtr^[ShiftIndex].DateText := MAP.NewsQueuePtr^[ShiftIndex + 1].DateText;
          MAP.NewsQueuePtr^[ShiftIndex].EventPoint := MAP.NewsQueuePtr^[ShiftIndex + 1].EventPoint;
          MAP.NewsQueuePtr^[ShiftIndex].PreviousViewportOrigin := MAP.NewsQueuePtr^[ShiftIndex + 1].PreviousViewportOrigin;
        end;
{$IFDEF WIN32}
      Break;
{$ELSE}
      SlotIndex := LastNewsQueueIndex;
{$ENDIF}
    end;
  MAP.NewsCenterOnEvent := Ord(CenterOnEvent);
  MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].Stamp := MAP.EventClock;
  MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].FirstNameIndex := FirstNameIndex;
  MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].SecondNameIndex := SecondNameIndex;
  MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].FirstAmount := FirstAmount;
  MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].SecondAmount := SecondAmount;
  MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].TemplateCode := Integer(MessageKind * 3) + LongInt(Random(3));
  MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].Kind := MessageKind;
  MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].DateText := GFX.PCalendarState(MAP.GameCalendar)^.FormatDate;
  MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].PreviousViewportOrigin := MAP.PackedViewportOrigin;
  MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].EventPoint := EventPoint;
{$IFDEF PLUS}
  if LanDialogOpen then Exit; { the news button shows it later }
{$ENDIF}
  case NewsCategoryByMessageKind[MessageKind] of
    0:
      if DATEN.NewsCategoryFlags01[0] <> 0 then
      begin
        if CenterOnEvent then
        begin
          Main.RecenterMainMapViewport(
            MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].EventX, MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].EventY);
          Main.Hauptbild.Refresh;
        end;
        ShowNewsEntry(MAP.SelectedNewsIndex);
        MAP.NewsAutoPlaybackActive := 1;
        if (DATEN.NewsAudioAndPauseFlags[DATEN.NewsAudioEnabledFlag] <> 0) and
          (MAP.NewsMediaNamesPtr^[MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].Kind].Sound <> 'kein') then
        begin
          TV.MediaPlayer2.FileName := MAP.SpeechDirectoryPaths[MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].TemplateCode mod 3] +
            MAP.NewsMediaNamesPtr^[MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].Kind].Sound;
          TV.MediaPlayer2.Open;
          MAP.NewsSpeechOpen := 1;
        end
        else
          MAP.NewsSpeechOpen := 0;
        PlaySoundEffect(SoundNews);
        MAP.NewsPlaybackStartTick := WinProcs.GetTickCount;
      end;
    1:
      if DATEN.NewsCategoryFlags01[1] <> 0 then
      begin
        if CenterOnEvent then
        begin
          Main.RecenterMainMapViewport(
            MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].EventX, MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].EventY);
          Main.Hauptbild.Refresh;
        end;
        ShowNewsEntry(MAP.SelectedNewsIndex);
        MAP.NewsAutoPlaybackActive := 1;
        if (DATEN.NewsAudioAndPauseFlags[DATEN.NewsAudioEnabledFlag] <> 0) and
          (MAP.NewsMediaNamesPtr^[MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].Kind].Sound <> 'kein') then
        begin
          TV.MediaPlayer2.FileName := MAP.SpeechDirectoryPaths[MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].TemplateCode mod 3] +
            MAP.NewsMediaNamesPtr^[MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].Kind].Sound;
          TV.MediaPlayer2.Open;
          MAP.NewsSpeechOpen := 1;
        end
        else
          MAP.NewsSpeechOpen := 0;
        PlaySoundEffect(SoundNews);
        MAP.NewsPlaybackStartTick := WinProcs.GetTickCount;
      end;
    2:
      if DATEN.NewsCategoryFlags23[0] <> 0 then
      begin
        if CenterOnEvent then
        begin
          Main.RecenterMainMapViewport(
            MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].EventX, MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].EventY);
          Main.Hauptbild.Refresh;
        end;
        ShowNewsEntry(MAP.SelectedNewsIndex);
        MAP.NewsAutoPlaybackActive := 1;
        if (DATEN.NewsAudioAndPauseFlags[DATEN.NewsAudioEnabledFlag] <> 0) and
          (MAP.NewsMediaNamesPtr^[MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].Kind].Sound <> 'kein') then
        begin
          TV.MediaPlayer2.FileName := MAP.SpeechDirectoryPaths[MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].TemplateCode mod 3] +
            MAP.NewsMediaNamesPtr^[MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].Kind].Sound;
          TV.MediaPlayer2.Open;
          MAP.NewsSpeechOpen := 1;
        end
        else
          MAP.NewsSpeechOpen := 0;
        PlaySoundEffect(SoundNews);
        MAP.NewsPlaybackStartTick := WinProcs.GetTickCount;
      end;
    3:
      if DATEN.NewsCategoryFlags23[1] <> 0 then
      begin
        if CenterOnEvent then
        begin
          Main.RecenterMainMapViewport(
            MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].EventX, MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].EventY);
          Main.Hauptbild.Refresh;
        end;
        ShowNewsEntry(MAP.SelectedNewsIndex);
        MAP.NewsAutoPlaybackActive := 1;
        if (DATEN.NewsAudioAndPauseFlags[DATEN.NewsAudioEnabledFlag] <> 0) and
          (MAP.NewsMediaNamesPtr^[MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].Kind].Sound <> 'kein') then
        begin
          TV.MediaPlayer2.FileName := MAP.SpeechDirectoryPaths[MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].TemplateCode mod 3] +
            MAP.NewsMediaNamesPtr^[MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].Kind].Sound;
          TV.MediaPlayer2.Open;
          MAP.NewsSpeechOpen := 1;
        end
        else
          MAP.NewsSpeechOpen := 0;
        PlaySoundEffect(SoundNews);
        MAP.NewsPlaybackStartTick := WinProcs.GetTickCount;
      end;
    4:
      begin
        ShowNewsEntry(MAP.SelectedNewsIndex);
        MAP.NewsAutoPlaybackActive := 1;
        if (DATEN.NewsAudioAndPauseFlags[DATEN.NewsAudioEnabledFlag] <> 0) and
          (MAP.NewsMediaNamesPtr^[MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].Kind].Sound <> 'kein') then
        begin
          TV.MediaPlayer2.FileName := MAP.SpeechDirectoryPaths[MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].TemplateCode mod 3] +
            MAP.NewsMediaNamesPtr^[MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].Kind].Sound;
          TV.MediaPlayer2.Open;
          MAP.NewsSpeechOpen := 1;
        end
        else
          MAP.NewsSpeechOpen := 0;
        PlaySoundEffect(SoundNews);
        MAP.NewsPlaybackStartTick := WinProcs.GetTickCount;
      end;
  end;
end;

{ ADDRESS: ENGLISH 0x000912e9 }
{ ADDRESS: ERWEITERT 0x000912e9 }
{ ADDRESS: MAIN 0x000912e9 }
procedure ShowNewsEntry(NewsIndex: Word);
var
  Base, FootprintTile: TMapPoint;
  StructureKind, OffsetX, OffsetY: Integer;
begin
  if MAP.NewsQueueEmptyFlag = 0 then
  begin
    TV.Panel1.Hide;
    DATEN.NewsAudioAndPauseFlags[DATEN.GamePausedForNewsFlag] := 1;
    MAP.NewsAutoPlaybackActive := 0;
    ActivateModeButton(ModeButtonNewsMonitor);
    MAP.NewsSpeechStarted := 0;
    MAP.NewsPlaybackPhase := NewsPlaybackIdle;
    TV.Top := Integer(MAP.NewsWindowTop);
    TV.Left := Integer(MAP.NewsWindowLeft);
    if MAP.NewsQueuePtr^[NewsIndex].Kind = MAP.NewsBuildingAuction then
    begin
      GFX.NormalizeMapPoint(MAP.NewsQueuePtr^[NewsIndex].EventPoint, Base);
      StructureKind := DUMMY.ReadBoundedStructureTileKind(Integer(Base.X), Integer(Base.Y));
      for OffsetX := 0 to GFX.PMultiTileFootprintTable(MAP.TileRenderDefinitionsPtr)^[StructureKind].Width - 1 do
        for OffsetY := 0 to GFX.PMultiTileFootprintTable(MAP.TileRenderDefinitionsPtr)^[StructureKind].Height - 1 do
        begin
          FootprintTile.X := Integer(Base.X) + OffsetX;
          FootprintTile.Y := Integer(Base.Y) + OffsetY;
          ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@FootprintTile)^, MAP.LongTileHighlightActorKind);
        end;
      TV.Left := 0;
    end;
{$IFDEF PLUS}
    TV.ClientWidth := MonitorWindowWidth * UIScale;
    TV.ClientHeight := MonitorWindowHeight * UIScale;
{$ELSE}
    TV.ClientWidth := MonitorWindowWidth;
    TV.ClientHeight := MonitorWindowHeight;
{$ENDIF}
    TV.tvimage.Top := MonitorTitleBarHeight;
    TV.tvimage.Left := 0;
    TV.tvleiimage.Width := MonitorWindowWidth;
    TV.tvleiimage.Height := MonitorTitleBarHeight;
    TV.tvleiimage.Top := 0;
    TV.tvleiimage.Left := 0;
    TV.tvimage.Width := MonitorWindowWidth;
    TV.tvimage.Height := MonitorImageHeight;
{$IFDEF PLUS}
    PrepareScaledBitmap(TV.tvleiimage);
    ScaleChild(TV.tvleiimage);
    PrepareScaledBitmap(TV.tvimage);
    ScaleChild(TV.tvimage);
{$ENDIF}
    DrawNewsEntry(NewsIndex);
    MAP.NewsSourceCanvasHandle := MAP.NewsTitleBackgroundBitmap.Canvas.Handle;
{$IFDEF PLUS}
    MAP.NewsDestCanvasHandle := LogicalCanvas(TV.tvleiimage).Handle;
{$ELSE}
    MAP.NewsDestCanvasHandle := TV.tvleiimage.Canvas.Handle;
{$ENDIF}
    WinProcs.BitBlt(MAP.NewsDestCanvasHandle, 0, 0, MonitorWindowWidth, MonitorTitleBarHeight,
      MAP.NewsSourceCanvasHandle, 0, 0, SRCCOPY);
    GFX.DrawBitmapText(TV.tvleiimage, GFX.FontHighlight, 0, 0,
      MonitorControlBounds[MonitorRegionTitleBar].MaxX - MonitorControlBounds[MonitorRegionTitleBar].MinX,
      0, TextAlignCenter, MAP.NewsTitleTextPtr^);
    MAP.NewsButtonStripCanvasHandle := MAP.NewsButtonStripBitmap.Canvas.Handle;
    INFOBOXU.TInfobox2(MAP.InfoBoxFormPtr).HideInfoBox;
    TV.Enabled := True;
    TV.Show;
{$IFDEF PLUS}
    RaiseGamePanel(TV, TControl(MAP.MainScreenFormPtr));
{$ENDIF}
    PlaySoundEffect(SoundWindowOpen);
    MAP.NewsPlaybackStartTick := WinProcs.GetTickCount;
  end
  else
    DeactivateModeButton(ModeButtonNewsMonitor);
end;

{$F-}
{ ADDRESS: ENGLISH 0x00091599 }
{ ADDRESS: ERWEITERT 0x00091599 }
{ ADDRESS: MAIN 0x00091599 }
function IsMonitorControlHit(X, Y: Integer; Region: ShortInt): Boolean;
begin
  IsMonitorControlHit := PointWithinBounds(X, Y,
    MonitorControlBounds[Region].MinX, MonitorControlBounds[Region].MinY,
    MonitorControlBounds[Region].MaxX, MonitorControlBounds[Region].MaxY);
end;
{$F+}

{ ADDRESS: ENGLISH 0x000915e6 }
{ ADDRESS: ERWEITERT 0x000915e6 }
{ ADDRESS: MAIN 0x000915e6 }
procedure HandleMonitorImageMouseDown(X, Y: Integer);
begin
  if MAP.NewsVideoPlaying = 1 then
    StopMonitorVideo;
  if MAP.NewsSpeechOpen = 1 then
  begin
    TV.MediaPlayer2.Close;
    ActivateWaveMixer;
    SetWaveOutputVolume(MAP.WaveEffectsVolume);
    MAP.NewsSpeechOpen := 0;
  end;
  MAP.NewsButtonStripCanvasHandle := MAP.NewsButtonStripBitmap.Canvas.Handle;
{$IFDEF PLUS}
  MAP.NewsDestCanvasHandle := LogicalCanvas(TV.tvimage).Handle;
{$ELSE}
  MAP.NewsDestCanvasHandle := TV.tvimage.Canvas.Handle;
{$ENDIF}
  MAP.NewsMonitorCloseRequested := 0;
  if IsMonitorControlHit(X, Y, MonitorRegionPreviousNews) and (MAP.NewsMonitorInputReady = 1) then
  begin
    MAP.NewsPressedRegion := MonitorRegionPreviousNews;
    WinProcs.BitBlt(MAP.NewsDestCanvasHandle, MonitorControlBounds[MonitorRegionPreviousNews].MinX,
      MonitorControlBounds[MonitorRegionPreviousNews].MinY, 32, 32, MAP.NewsButtonStripCanvasHandle, 36, 0, SRCCOPY);
    TV.tvimage.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end;
  if IsMonitorControlHit(X, Y, MonitorRegionNextNews) and (MAP.NewsMonitorInputReady = 1) then
  begin
    MAP.NewsPressedRegion := MonitorRegionNextNews;
    WinProcs.BitBlt(MAP.NewsDestCanvasHandle, MonitorControlBounds[MonitorRegionNextNews].MinX,
      MonitorControlBounds[MonitorRegionNextNews].MinY, 32, 32, MAP.NewsButtonStripCanvasHandle, 72, 0, SRCCOPY);
    TV.tvimage.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end;
  if IsMonitorControlHit(X, Y, MonitorRegionJumpToEvent) and (MAP.NewsMonitorInputReady = 1) then
  begin
    MAP.NewsPressedRegion := MonitorRegionJumpToEvent;
    TV.tvimage.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end;
  if IsMonitorControlHit(X, Y, MonitorRegionCloseButton) and (MAP.NewsMonitorInputReady = 1) then
  begin
    MAP.NewsPressedRegion := MonitorRegionCloseButton;
    WinProcs.BitBlt(MAP.NewsDestCanvasHandle, MonitorControlBounds[MonitorRegionCloseButton].MinX,
      MonitorControlBounds[MonitorRegionCloseButton].MinY, 32, 32, MAP.NewsButtonStripCanvasHandle, 108, 0, SRCCOPY);
    TV.tvimage.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end;
  MAP.NewsMonitorInputReady := 0;
end;

{ ADDRESS: ENGLISH 0x00091794 }
{ ADDRESS: ERWEITERT 0x00091794 }
{ ADDRESS: MAIN 0x00091794 }
procedure HandleMonitorImageMouseUp(X, Y: Integer);
begin
  if IsMonitorControlHit(X, Y, MonitorRegionPreviousNews) and (MAP.NewsMonitorInputReady = 0) and
    (MAP.NewsPressedRegion = MonitorRegionPreviousNews) then
  begin
    if Integer(MAP.SelectedNewsIndex) > 0 then
      Dec(MAP.SelectedNewsIndex)
    else
      MAP.SelectedNewsIndex := 0;
    MAP.NewsPlaybackPhase := NewsPlaybackManualBrowse;
    DrawNewsEntry(MAP.SelectedNewsIndex);
    PlaySoundEffect(SoundButtonLow);
  end;
  if IsMonitorControlHit(X, Y, MonitorRegionNextNews) and (MAP.NewsMonitorInputReady = 0) and
    (MAP.NewsPressedRegion = MonitorRegionNextNews) then
  begin
    if Integer(MAP.SelectedNewsIndex) < Integer(MAP.LatestNewsSlotIndex) then
      Inc(MAP.SelectedNewsIndex)
    else
      MAP.SelectedNewsIndex := MAP.LatestNewsSlotIndex;
    MAP.NewsPlaybackPhase := NewsPlaybackManualBrowse;
    DrawNewsEntry(MAP.SelectedNewsIndex);
    PlaySoundEffect(SoundButtonLow);
  end;
  if IsMonitorControlHit(X, Y, MonitorRegionJumpToEvent) and (MAP.NewsMonitorInputReady = 0) and
    (MAP.NewsPressedRegion = MonitorRegionJumpToEvent) then
  begin
    if MAP.NewsCenterOnEvent = 1 then
    begin
      MAP.NewsCenterOnEvent := 0;
      Main.RecenterMainMapViewport(
        MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].PreviousViewportX,
        MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].PreviousViewportY);
      Main.Hauptbild.Refresh;
      PlaySoundEffect(SoundButtonLow);
    end
    else
    begin
      MAP.NewsCenterOnEvent := 1;
      Main.RecenterMainMapViewport(
        MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].EventX, MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].EventY);
      Main.Hauptbild.Refresh;
      PlaySoundEffect(SoundButtonLow);
    end;
  end;
  if IsMonitorControlHit(X, Y, MonitorRegionCloseButton) and (MAP.NewsMonitorInputReady = 0) and
    (MAP.NewsPressedRegion = MonitorRegionCloseButton) then
  begin
    MAP.NewsMonitorCloseRequested := 1;
    PlaySoundEffect(SoundButtonLow);
  end;
  MAP.NewsMonitorInputReady := 1;
  if MAP.NewsMonitorCloseRequested = 1 then
    CloseNewsMonitor;
  if MAP.NewsMonitorCloseRequested = 0 then
    DrawNewsEntry(MAP.SelectedNewsIndex);
end;

{ ADDRESS: ENGLISH 0x00091939 }
{ ADDRESS: ERWEITERT 0x00091939 }
{ ADDRESS: MAIN 0x00091939 }
procedure HandleMonitorTitleMouseDown(X, Y: Integer);
begin
  if MAP.NewsVideoPlaying = 1 then
    StopMonitorVideo;
  if MAP.NewsSpeechOpen = 1 then
  begin
    TV.MediaPlayer2.Close;
    ActivateWaveMixer;
    SetWaveOutputVolume(MAP.WaveEffectsVolume);
    MAP.NewsSpeechOpen := 0;
  end;
  if IsMonitorControlHit(X, Y, MonitorRegionTitleClose) and (MAP.NewsMonitorInputReady = 1) then
  begin
    MAP.NewsPressedRegion := MonitorRegionTitleClose;
    MAP.NewsSourceCanvasHandle :=
      Graphics.TBitmap(MAP.SharedButtonBitmaps[MAP.SharedBitmapClosePressed]).Canvas.Handle;
{$IFDEF PLUS}
    MAP.NewsDestCanvasHandle := LogicalCanvas(TV.tvleiimage).Handle;
{$ELSE}
    MAP.NewsDestCanvasHandle := TV.tvleiimage.Canvas.Handle;
{$ENDIF}
    WinProcs.BitBlt(MAP.NewsDestCanvasHandle, 0, 0, MonitorTitleBarHeight, MonitorTitleBarHeight,
      MAP.NewsSourceCanvasHandle, 0, 0, SRCCOPY);
    TV.tvleiimage.Refresh;
  end;
  if IsMonitorControlHit(X, Y, MonitorRegionTitleBar) and (MAP.NewsMonitorInputReady = 1) then
  begin
    MAP.NewsPressedRegion := MonitorRegionTitleBar;
    WinProcs.GetCursorPos(MAP.WindowDragOffset);
    MAP.WindowDragOffset.X := MAP.WindowDragOffset.X - TV.Left;
    MAP.WindowDragOffset.Y := MAP.WindowDragOffset.Y - TV.Top;
{$IFDEF PLUS}
    TV.ClientHeight := MonitorTitleBarHeight * UIScale;
{$ELSE}
    TV.ClientHeight := MonitorTitleBarHeight;
{$ENDIF}
  end;
  MAP.NewsMonitorInputReady := 0;
end;

{ ADDRESS: ENGLISH 0x00091a4b }
{ ADDRESS: ERWEITERT 0x00091a4b }
{ ADDRESS: MAIN 0x00091a4b }
procedure HandleMonitorTitleMouseUp(X, Y: Integer);
begin
  if IsMonitorControlHit(X, Y, MonitorRegionTitleClose) and (MAP.NewsMonitorInputReady = 0) and
    (MAP.NewsPressedRegion = MonitorRegionTitleClose) then
    MAP.NewsMonitorCloseRequested := 1;
  if MAP.NewsPressedRegion = MonitorRegionTitleBar then
    TV.ClientHeight := MonitorWindowHeight{$IFDEF PLUS} * UIScale{$ENDIF};
  if MAP.NewsMonitorCloseRequested = 1 then
    CloseNewsMonitor;
  MAP.NewsSourceCanvasHandle := MAP.NewsTitleBackgroundBitmap.Canvas.Handle;
{$IFDEF PLUS}
  MAP.NewsDestCanvasHandle := LogicalCanvas(TV.tvleiimage).Handle;
{$ELSE}
  MAP.NewsDestCanvasHandle := TV.tvleiimage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(MAP.NewsDestCanvasHandle, 0, 0, MonitorWindowWidth, MonitorTitleBarHeight,
    MAP.NewsSourceCanvasHandle, 0, 0, SRCCOPY);
  GFX.DrawBitmapText(TV.tvleiimage, GFX.FontHighlight, 0, 0,
    MonitorControlBounds[MonitorRegionTitleBar].MaxX - MonitorControlBounds[MonitorRegionTitleBar].MinX,
    0, TextAlignCenter, MAP.NewsTitleTextPtr^);
  TV.tvleiimage.Refresh;
  if MAP.NewsMonitorCloseRequested = 0 then
    DrawNewsEntry(MAP.SelectedNewsIndex);
  MAP.NewsMonitorInputReady := 1;
end;

{ ADDRESS: ENGLISH 0x00091b3e }
{ ADDRESS: ERWEITERT 0x00091b3e }
{ ADDRESS: MAIN 0x00091b3e }
procedure UpdateNewsMonitorPlayback;
begin
  if MAP.NewsAutoPlaybackActive = 1 then
  begin
    if (WinProcs.GetTickCount - MAP.NewsPlaybackStartTick >= 3000) and (MAP.NewsSpeechStarted = 0) then
      if MAP.NewsMediaNamesPtr^[MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].Kind].Sound <> 'kein' then
      begin
        if MAP.NewsSpeechOpen = 1 then
        begin
          DeactivateWaveMixer;
          ApplyNewsVolume(MAP.NewsVolume);
          TV.MediaPlayer2.Play;
        end;
        MAP.NewsSpeechStarted := 1;
        MAP.NewsSpeechStateByte := 0;
      end;
{$IFDEF PLUS}
    MAP.NewsBackCanvasHandle := LogicalCanvas(TV.tvimage).Handle;
{$ELSE}
    MAP.NewsBackCanvasHandle := TV.tvimage.Canvas.Handle;
{$ENDIF}
    MAP.NewsAnimationCanvasHandle := MAP.NewsAnimationBitmap.Canvas.Handle;
    if MAP.NewsSpeechOpen = 1 then
      if MAP.NewsSpeechStarted <> 0 then
        if TV.MediaPlayer2.Length <> TV.MediaPlayer2.Position then
        begin
          WinProcs.BitBlt(MAP.NewsBackCanvasHandle, 242, 117, 40, 16,
            MAP.NewsAnimationCanvasHandle, Random(5) * 40, 0, SRCCOPY);
          WinProcs.BitBlt(MAP.NewsBackCanvasHandle, 243, 91, 40, 20,
            MAP.NewsAnimationCanvasHandle, 0, 16, SRCCOPY);
          if Random(20) = 1 then
            WinProcs.BitBlt(MAP.NewsBackCanvasHandle, 243, 91, 40, 20,
              MAP.NewsAnimationCanvasHandle, (Random(3) + 1) * 40, 16, SRCCOPY);
          TV.tvimage.Refresh;
        end
        else
        begin
          WinProcs.BitBlt(MAP.NewsBackCanvasHandle, 242, 117, 40, 16,
            MAP.NewsAnimationCanvasHandle, 0, 0, SRCCOPY);
          WinProcs.BitBlt(MAP.NewsBackCanvasHandle, 243, 91, 40, 20,
            MAP.NewsAnimationCanvasHandle, 0, 16, SRCCOPY);
          TV.tvimage.Refresh;
        end
      else
      begin
        WinProcs.BitBlt(MAP.NewsBackCanvasHandle, 242, 117, 40, 16,
          MAP.NewsAnimationCanvasHandle, 0, 0, SRCCOPY);
        WinProcs.BitBlt(MAP.NewsBackCanvasHandle, 243, 91, 40, 20,
          MAP.NewsAnimationCanvasHandle, 0, 16, SRCCOPY);
        TV.tvimage.Refresh;
      end
    else
    begin
      WinProcs.BitBlt(MAP.NewsBackCanvasHandle, 242, 117, 40, 16,
        MAP.NewsAnimationCanvasHandle, 0, 0, SRCCOPY);
      WinProcs.BitBlt(MAP.NewsBackCanvasHandle, 243, 91, 40, 20,
        MAP.NewsAnimationCanvasHandle, 0, 16, SRCCOPY);
      TV.tvimage.Refresh;
    end;
    if MAP.NewsSpeechOpen = 1 then
    begin
      if TV.MediaPlayer2.Length = TV.MediaPlayer2.Position then
      begin
        if MAP.NewsMediaNamesPtr^[MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].Kind].Video <> 'kein' then
        begin
          if MAP.NewsPlaybackPhase = NewsPlaybackIdle then
            PlayMonitorVideo(MAP.NewsMediaNamesPtr^[MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].Kind].Video);
          { kept: the inner test repeats "NewsVideoPlaying = 1"; dropping it changes the generated code. }
          if (MAP.NewsPlaybackPhase <> NewsPlaybackVideoStopped) and
            (MAP.NewsPlaybackPhase <> NewsPlaybackManualBrowse) and (MAP.NewsVideoPlaying = 1) then
{$IFDEF WIN32}
            if (MAP.NewsVideoPlaying = 1) and AVIPlaybackFinished(TV.MediaPlayer1) then
{$ELSE}
            if (TV.MediaPlayer1.Length = TV.MediaPlayer1.Position) and (MAP.NewsVideoPlaying = 1) then
{$ENDIF}
            begin
              StopMonitorVideo;
              CloseNewsMonitor;
            end;
        end
        else
          CloseNewsMonitor;
      end;
    end
    else if WinProcs.GetTickCount - MAP.NewsPlaybackStartTick >= 6000 then
    begin
      if MAP.NewsMediaNamesPtr^[MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].Kind].Video <> 'kein' then
      begin
        if MAP.NewsPlaybackPhase = NewsPlaybackIdle then
          PlayMonitorVideo(MAP.NewsMediaNamesPtr^[MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].Kind].Video);
        { kept: the inner test repeats "NewsVideoPlaying = 1"; dropping it changes the generated code. }
        if (MAP.NewsPlaybackPhase <> NewsPlaybackVideoStopped) and
          (MAP.NewsPlaybackPhase <> NewsPlaybackManualBrowse) and (MAP.NewsVideoPlaying = 1) then
{$IFDEF WIN32}
          if (MAP.NewsVideoPlaying = 1) and AVIPlaybackFinished(TV.MediaPlayer1) then
{$ELSE}
          if (TV.MediaPlayer1.Length = TV.MediaPlayer1.Position) and (MAP.NewsVideoPlaying = 1) then
{$ENDIF}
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

{ ADDRESS: ENGLISH 0x00091ffd }
{ ADDRESS: ERWEITERT 0x00091ffd }
{ ADDRESS: MAIN 0x00091ffd }
procedure LoadNewsMonitorResources;
var
  UnusedFrameBytes: array[0..127] of Byte;
  EntryIndex, TemplateIndex: Word;
  Line: string;
  DataFile: Text;
begin
  {$I-}
  for EntryIndex := 0 to 2 do GetMem(MAP.NewsTemplateTablePtrs[EntryIndex], SizeOf(TSharedMonitorTemplateTable));
  GetMem(MAP.NewsTitleTextPtr, SizeOf(TSharedMonitorHeader));
  Assign(DataFile, MAP.TextDirectory + 'nachrich.txt');
  Reset(DataFile);
  ReadLn(DataFile, Line);
  MAP.NewsTitleTextPtr^ := Line;
  for EntryIndex := 0 to LastNewsMessageKind do
    for TemplateIndex := 0 to 2 do
    begin
      ReadLn(DataFile, Line);
      MAP.NewsTemplateTablePtrs[TemplateIndex]^[EntryIndex] := Line;
    end;
  Close(DataFile);
  GetMem(MAP.NewsMediaNamesPtr, SizeOf(TSharedMonitorMediaNames));
  GetMem(MAP.NewsQueuePtr, SizeOf(TNewsQueueStorage));
  Assign(DataFile, MAP.GameDataDirectory + 'filename.dat');
  Reset(DataFile);
  for EntryIndex := 0 to LastNewsMessageKind do
  begin
    ReadLn(DataFile, Line);
{$IFDEF WIN32}
    { DOS ignored the blanks before some extensions; Win32 looks for them. }
    while Pos(' .', Line) > 0 do Delete(Line, Pos(' .', Line), 1);
{$ENDIF}
    MAP.NewsMediaNamesPtr^[EntryIndex].Image := Line;
  end;
  Close(DataFile);
  Assign(DataFile, MAP.GameDataDirectory + 'filmname.dat');
  Reset(DataFile);
  for EntryIndex := 0 to LastNewsMessageKind do
  begin
    ReadLn(DataFile, Line);
    MAP.NewsMediaNamesPtr^[EntryIndex].Video := Line;
  end;
  Close(DataFile);
  Assign(DataFile, MAP.GameDataDirectory + 'sounname.dat');
  Reset(DataFile);
  for EntryIndex := 0 to LastNewsMessageKind do
  begin
    ReadLn(DataFile, Line);
    MAP.NewsMediaNamesPtr^[EntryIndex].Sound := Line;
  end;
  Close(DataFile);
  for EntryIndex := 0 to LastNewsQueueIndex do
  begin
    MAP.NewsQueuePtr^[EntryIndex].Stamp := -1;
    MAP.NewsQueuePtr^[EntryIndex].FirstNameIndex := 0;
    MAP.NewsQueuePtr^[EntryIndex].SecondNameIndex := 0;
    MAP.NewsQueuePtr^[EntryIndex].FirstAmount := 0;
    MAP.NewsQueuePtr^[EntryIndex].SecondAmount := 0;
    MAP.NewsQueuePtr^[EntryIndex].TemplateCode := 0;
    MAP.NewsQueuePtr^[EntryIndex].Kind := 0;
    MAP.NewsQueuePtr^[EntryIndex].DateText := 'kein Datum';
  end;
  MAP.NewsWindowTop := (MAP.DisplayHeight - 334) div 2;
  MAP.NewsWindowLeft := (MAP.DisplayWidth - MonitorWindowWidth) div 2;
  MAP.NewsQueueEmptyFlag := 1;
  MAP.NewsMonitorInputReady := 1;
  MAP.NewsMonitorCloseRequested := 0;
  MAP.LatestNewsSlotIndex := 0;
  MAP.SelectedNewsIndex := 0;
  MAP.NewsWindowBackgroundBitmap := Graphics.TBitmap.Create;
  MAP.NewsWindowBackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'tvbild.BMP');
  MAP.NewsAnimationBitmap := Graphics.TBitmap.Create;
  MAP.NewsAnimationBitmap.LoadFromFile(MAP.BitmapDirectory + 'tvanim.BMP');
  MAP.NewsButtonStripBitmap := Graphics.TBitmap.Create;
  MAP.NewsButtonStripBitmap.LoadFromFile(MAP.BitmapDirectory + 'tvknopf.BMP');
  MAP.NewsTitleBackgroundBitmap := Graphics.TBitmap.Create;
  MAP.NewsTitleBackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'tvleis.BMP');
  {$I+}
end;

{ ADDRESS: ENGLISH 0x0009249d }
{ ADDRESS: ERWEITERT 0x0009249d }
{ ADDRESS: MAIN 0x0009249d }
procedure FreeNewsMonitorResources;
var
  TemplateIndex: Word;
begin
  for TemplateIndex := 0 to 2 do
    FreeMem(MAP.NewsTemplateTablePtrs[TemplateIndex], SizeOf(TSharedMonitorTemplateTable));
  FreeMem(MAP.NewsMediaNamesPtr, SizeOf(TSharedMonitorMediaNames));
  FreeMem(MAP.NewsQueuePtr, SizeOf(TNewsQueueStorage));
  FreeMem(MAP.NewsTitleTextPtr, SizeOf(TSharedMonitorHeader));
  MAP.NewsWindowBackgroundBitmap.Free;
  MAP.NewsTitleBackgroundBitmap.Free;
  MAP.NewsButtonStripBitmap.Free;
  MAP.NewsAnimationBitmap.Free;
end;

{ ADDRESS: ENGLISH 0x00092524 }
{ ADDRESS: ERWEITERT 0x00092524 }
{ ADDRESS: MAIN 0x00092524 }
procedure WriteNewsMonitorState(var StateFile: file);
begin
  {$I-}
  BlockWrite(StateFile, MAP.LatestNewsSlotIndex, 2);
  BlockWrite(StateFile, MAP.NewsQueueEmptyFlag, 1);
  BlockWrite(StateFile, MAP.SelectedNewsIndex, 2);
  BlockWrite(StateFile, MAP.NewsQueuePtr^, SizeOf(TNewsQueueStorage));
  { Four bytes: NewsWindowLeft then NewsWindowTop. }
{$IFDEF WIN32}
  BlockWrite(StateFile, MAP.NewsWindowLeft, 2);
  BlockWrite(StateFile, MAP.NewsWindowTop, 2);
{$ELSE}
  BlockWrite(StateFile, MAP.NewsWindowLeft, 4);
{$ENDIF}
  BlockWrite(StateFile, MAP.NewsCenterOnEvent, 1);
  BlockWrite(StateFile, MAP.NewsPressedRegion, 1);
  BlockWrite(StateFile, MAP.NewsMonitorCloseRequested, 1);
  BlockWrite(StateFile, MAP.NewsMonitorInputReady, 1);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x000925ea }
{ ADDRESS: ERWEITERT 0x000925ea }
{ ADDRESS: MAIN 0x000925ea }
procedure ReadNewsMonitorState(var StateFile: file);
begin
  {$I-}
  BlockRead(StateFile, MAP.LatestNewsSlotIndex, 2);
  BlockRead(StateFile, MAP.NewsQueueEmptyFlag, 1);
  BlockRead(StateFile, MAP.SelectedNewsIndex, 2);
  BlockRead(StateFile, MAP.NewsQueuePtr^, SizeOf(TNewsQueueStorage));
  { Four bytes: NewsWindowLeft then NewsWindowTop. }
{$IFDEF WIN32}
  BlockRead(StateFile, MAP.NewsWindowLeft, 2);
  BlockRead(StateFile, MAP.NewsWindowTop, 2);
{$ELSE}
  BlockRead(StateFile, MAP.NewsWindowLeft, 4);
{$ENDIF}
  BlockRead(StateFile, MAP.NewsCenterOnEvent, 1);
  BlockRead(StateFile, MAP.NewsPressedRegion, 1);
  BlockRead(StateFile, MAP.NewsMonitorCloseRequested, 1);
  BlockRead(StateFile, MAP.NewsMonitorInputReady, 1);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x000926b0 }
{ ADDRESS: ERWEITERT 0x000926b0 }
{ ADDRESS: MAIN 0x000926b0 }
procedure TFernseher.FormShow(Sender: TObject);
begin
end;

{ ADDRESS: ENGLISH 0x000926f6 }
{ ADDRESS: ERWEITERT 0x000926f6 }
{ ADDRESS: MAIN 0x000926f6 }
procedure TFernseher.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);

{$F-}
  { ADDRESS: ENGLISH 0x000926b7 }
  { ADDRESS: ERWEITERT 0x000926b7 }
  { ADDRESS: MAIN 0x000926b7 }
  procedure StopTV;
  begin
    if MAP.NewsVideoPlaying = 1 then
    begin
      StopMonitorVideo;
      if MAP.NewsSpeechOpen = 1 then
      begin
        TV.MediaPlayer2.Close;
        ActivateWaveMixer;
        SetWaveOutputVolume(MAP.WaveEffectsVolume);
        MAP.NewsSpeechOpen := 0;
      end;
    end;
  end;
{$F+}

begin
  if (Shift = []) or (Shift = [ssShift]) then
  begin
    case Key of
      VK_ESCAPE, VK_SPACE:
        begin
          StopTV;
          CloseNewsMonitor;
        end;
      VK_LEFT:
        begin
          StopTV;
          if Integer(MAP.SelectedNewsIndex) > 0 then
            Dec(MAP.SelectedNewsIndex)
          else
            MAP.SelectedNewsIndex := 0;
          MAP.NewsPlaybackPhase := NewsPlaybackManualBrowse;
          DrawNewsEntry(MAP.SelectedNewsIndex);
          PlaySoundEffect(SoundButtonMid);
        end;
      VK_RIGHT:
        begin
          StopTV;
          if Integer(MAP.SelectedNewsIndex) < Integer(MAP.LatestNewsSlotIndex) then
            Inc(MAP.SelectedNewsIndex)
          else
            MAP.SelectedNewsIndex := MAP.LatestNewsSlotIndex;
          MAP.NewsPlaybackPhase := NewsPlaybackManualBrowse;
          DrawNewsEntry(MAP.SelectedNewsIndex);
          PlaySoundEffect(SoundButtonMid);
        end;
      VK_RETURN:
        begin
          StopTV;
          if MAP.NewsCenterOnEvent = 1 then
          begin
            MAP.NewsCenterOnEvent := 0;
            DrawNewsEntry(MAP.SelectedNewsIndex);
            Main.RecenterMainMapViewport(
              MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].PreviousViewportX,
              MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].PreviousViewportY);
            Main.Hauptbild.Refresh;
            PlaySoundEffect(SoundButtonMid);
          end
          else
          begin
            MAP.NewsCenterOnEvent := 1;
            DrawNewsEntry(MAP.SelectedNewsIndex);
            Main.RecenterMainMapViewport(
              MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].EventX, MAP.NewsQueuePtr^[MAP.SelectedNewsIndex].EventY);
            Main.Hauptbild.Refresh;
            PlaySoundEffect(SoundButtonMid);
          end;
        end;
    end;
  end
  else if Shift = [ssAlt] then
    if Key = VK_F4 then
    begin
      Key := MAP.KeyConsumed;
      CloseNewsMonitor;
    end;
end;

{ ADDRESS: ENGLISH 0x0009286b }
{ ADDRESS: ERWEITERT 0x0009286b }
{ ADDRESS: MAIN 0x0009286b }
procedure TFernseher.tvimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  HandleMonitorImageMouseDown(X, Y);
end;

{ ADDRESS: ENGLISH 0x0009287d }
{ ADDRESS: ERWEITERT 0x0009287d }
{ ADDRESS: MAIN 0x0009287d }
procedure TFernseher.tvimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  HandleMonitorImageMouseUp(X, Y);
end;

{ ADDRESS: ENGLISH 0x0009288f }
{ ADDRESS: ERWEITERT 0x0009288f }
{ ADDRESS: MAIN 0x0009288f }
procedure TFernseher.tvleiimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  TitleDragging := 0;
  if (X >= 16) and (X <= Width) and (Y >= 0) and (Y < 16) then
  begin
    TitleDragging := 1;
    WinProcs.GetCursorPos(TitleDragAnchor);
    TitleDragAnchor.X := TitleDragAnchor.X - Left;
    TitleDragAnchor.Y := TitleDragAnchor.Y - Top;
    if TitleCollapsed = 0 then
    begin
      TitleExpandedHeight := Height;
      Height := 16{$IFDEF PLUS} * UIScale{$ENDIF};
    end;
    TitleCollapsed := Byte(ssDouble in Shift);
  end
  else
    HandleMonitorTitleMouseDown(X, Y);
end;

{ ADDRESS: ENGLISH 0x00092922 }
{ ADDRESS: ERWEITERT 0x00092922 }
{ ADDRESS: MAIN 0x00092922 }
procedure TFernseher.tvleiimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if TitleDragging <> 0 then
  begin
    if TitleCollapsed = 0 then
      Height := TitleExpandedHeight;
  end
  else
    HandleMonitorTitleMouseUp(X, Y);
end;

{ ADDRESS: ENGLISH 0x00092955 }
{ ADDRESS: ERWEITERT 0x00092955 }
{ ADDRESS: MAIN 0x00092955 }
procedure TFernseher.tvleiimageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if TitleDragging <> 0 then
    if ssLeft in Shift then
    begin
      WinProcs.GetCursorPos(TitleDragCursor);
      Left := Integer(MinInt32(LongInt(MAP.DisplayWidth - Width),
        MaxInt32(0, LongInt(TitleDragCursor.X - TitleDragAnchor.X))));
      Top := Integer(MinInt32(LongInt(MAP.DisplayHeight - Height),
        MaxInt32(0, LongInt(TitleDragCursor.Y - TitleDragAnchor.Y))));
    end;
end;

{ ADDRESS: ENGLISH 0x000929e2 }
{ ADDRESS: ERWEITERT 0x000929e2 }
{ ADDRESS: MAIN 0x000929e2 }
procedure TFernseher.FormHide(Sender: TObject);
begin
  if MAP.NewsVideoPlaying <> 0 then StopMonitorVideo;
  ActivateWaveMixer;
  SetWaveOutputVolume(MAP.WaveEffectsVolume);
end;

{ ADDRESS: ENGLISH 0x00092a05 }
{ ADDRESS: ERWEITERT 0x00092a05 }
{ ADDRESS: MAIN 0x00092a05 }
procedure InitializeSessionOptions;
begin
  STATEIO.InitializeGameOptions;
  ResetSessionFlags;
  ANIM.ClearMissHolidayActorSpawned;
end;

{$IFDEF PLUS}
procedure CheckSaveName(const FileName: AnsiString);
begin
  if (CompareText(ExtractFileExt(FileName), '.lan') <> 0) or (Length(ExpandFileName(FileName)) > 255) then
    raise EInOutError.Create('Use a .lan filename with a path no longer than 255 characters.');
end;

{$ENDIF}

{$IFDEF WIN32}
procedure OpenSaveRead(var StateFile: file; const FileName: AnsiString);
var
  SavedMode: Byte;
begin
  IOResult;
  AssignFile(StateFile, FileName);
  SavedMode := FileMode;
  FileMode := fmOpenRead or fmShareDenyWrite;
  try
    Reset(StateFile, 1);
  finally
    FileMode := SavedMode;
  end;
end;

{$ENDIF}

{$IFDEF PLUS}
{ Until 0.30.0 each game kept its LAN saves in its own Maps folder. The launcher installs games side by side. }
procedure CopyOldLanSaves(const Folder: AnsiString);
var
  Game, Save: TSearchRec;
  Maps: AnsiString;
begin
  if FindFirst('..\*', faDirectory, Game) <> 0 then Exit;
  repeat
    Maps := '..\' + Game.Name + '\Maps\';
    if (Game.Name <> '.') and (Game.Name <> '..') and (FindFirst(Maps + '*.lan', faAnyFile, Save) = 0) then
    begin
      repeat
        if not CopyFile(PChar(Maps + Save.Name), PChar(Folder + Save.Name), True) then
          CopyFile(PChar(Maps + Save.Name),
            PChar(Folder + ChangeFileExt(Save.Name, '') + ' (' + Game.Name + ').lan'), True);
      until FindNext(Save) <> 0;
      SysUtils.FindClose(Save);
    end;
  until FindNext(Game) <> 0;
  SysUtils.FindClose(Game);
end;

function LanSaveFolder: AnsiString;
begin
  Result := SysUtils.GetEnvironmentVariable('APPDATA');
  if Result <> '' then
  begin
    Result := Result + '\Holiday Island\Saves\';
    if DirectoryExists(Result) then Exit;
    if ForceDirectories(Result) then
    begin
      CopyOldLanSaves(Result);
      Exit;
    end;
  end;
  Result := ExpandFileName(MAP.MapDirectory);
end;

function NewestLanSave: AnsiString;
var
  Search: TSearchRec;
  Folder: AnsiString;
  NewestTime: Integer;
begin
  Result := '';
  NewestTime := 0;
  Folder := LanSaveFolder;
  if FindFirst(Folder + '*.lan', faAnyFile, Search) <> 0 then Exit;
  repeat
    if Search.Time > NewestTime then
    begin
      Result := Folder + Search.Name;
      NewestTime := Search.Time;
    end;
  until FindNext(Search) <> 0;
  SysUtils.FindClose(Search);
end;

function IsLanSave(const FileName: AnsiString): Boolean;
var
  StateFile: file;
begin
  Result := False;
  try
    CheckSaveName(FileName);
    OpenSaveRead(StateFile, FileName);
    try
      Result := LANSTATE.CheckLanSave(StateFile);
    finally
      CloseFile(StateFile);
    end;
  except
    on EInOutError do Result := False;
  end;
end;
{$ENDIF}

{$IFDEF PLUS}
procedure LoadSavedGame(FileName: AnsiString; ForLan: Boolean);
{$ELSE}
{ ADDRESS: ENGLISH 0x00092a19 }
{ ADDRESS: ERWEITERT 0x00092a19 }
{ ADDRESS: MAIN 0x00092a19 }
procedure LoadSavedGame(FileName: string);
{$ENDIF}
var
  StateFile: file;
  Header: array[0..255] of Byte;
{$IFDEF PLUS}
  Turn: TLanSavedTurn;
{$ENDIF}
begin
{$IFDEF PLUS}
  if ForLan then
  begin
    OpenSaveRead(StateFile, FileName);
    try
      if not LANSTATE.CheckLanSave(StateFile) then
        raise EInOutError.Create('The LAN save is damaged or uses an unsupported version.');
      BlockRead(StateFile, Header, SizeOf(LanSaveTag));
    except
      CloseFile(StateFile);
      raise;
    end;
  end
  else
  begin
{$ENDIF}
{$IFDEF WIN32}
  OpenSaveRead(StateFile, FileName);
  try
    BlockRead(StateFile, Header, 6);
  except
    CloseFile(StateFile);
    raise;
  end;
{$ELSE}
  {$I-}
  Assign(StateFile, FileName);
  Reset(StateFile, 1);
  BlockRead(StateFile, Header, 6);
{$ENDIF}
{$IFDEF PLUS}
  end;
  MAP.LanIslandSeedMode := 0;
  try
{$ENDIF}
  STATEIO.ReadCoreGameState(StateFile);
  SCHLUSS.ReadRegionState(StateFile);
  ReadEconomyAndWindowStates(StateFile);
  ABRECHNE.ReadAccountingStateFromFile(StateFile);
  ANIM.ReadAnimationState(StateFile);
  AUKTION.ReadAuctionState(StateFile);
  BAUMENU.TBaumenue(MAP.BuildMenuFormPtr).ReadBuildMenuState(StateFile);
  ReadMapToolsStateHook(StateFile);
  ReadModeButtonStates(StateFile);
  BAUEN.ReadBuildState(StateFile);
  DARSTELL.ReadRenderState(StateFile);
  DATMENU.ReadFileMenuStateHook(StateFile);
  ReadTimedEventsState(StateFile);
  GELDMENU.TGeldmenuform(MAP.FinanceMenuFormPtr).ReadFinanceWindowState(StateFile);
  GFX.ReadGameCalendar(StateFile);
  MAPCURS.ReadCursorState(StateFile);
  ReadMidiStateHook(StateFile);
  ReadNewsMonitorState(StateFile);
  ReadSessionStateHook(StateFile);
  Main.ReadMainWindowState(StateFile);
  ReadWaveFxStateHook(StateFile);
  WORLDOBJ.ReadFinanceAndStatisticsState(StateFile);
  UBERMENU.ReadConstructionDragState(StateFile);
  ReadCommonTextStateHook(StateFile);
  UEMAP2.TUebersichtsmap2(MAP.OverviewMapFormPtr).ReadOverviewWindowState(StateFile);
  SOUND.ReadSabotageAndBuildingEventState(StateFile);
{$IFDEF PLUS}
    if ForLan then
    begin
      {$I+}
      if IOResult <> 0 then raise EInOutError.Create('Could not read the LAN game state.');
      GELDMENU.ReadLanFinanceAccounts(StateFile);
      BlockRead(StateFile, Turn, SizeOf(Turn));
      ActiveCompany := 1;
      LanCoop := Turn.Mode = SavedCoop;
      LanOutcome := Turn.Outcome;
      if LanPlayerName <> '' then
        LanNames[1] := LanPlayerName
      else if LanCoop and (Pos(' & ', TileOwnerDisplayNames[1]) > 1) then
        LanNames[1] := Copy(TileOwnerDisplayNames[1], 1, Pos(' & ', TileOwnerDisplayNames[1]) - 1)
      else
        LanNames[1] := Copy(TileOwnerDisplayNames[1], 1, SizeOf(LanNames[1]) - 1);
      if LanCoop and (Pos(' & ', TileOwnerDisplayNames[1]) > 0) then
        LanNames[2] := Copy(TileOwnerDisplayNames[1], Pos(' & ', TileOwnerDisplayNames[1]) + 3, SizeOf(LanNames[2]) - 1)
      else if not LanCoop then
        LanNames[2] := Copy(TileOwnerDisplayNames[2], 1, SizeOf(LanNames[2]) - 1)
      else
        LanNames[2] := '';
      GELDMENU.SelectLanFinanceCompany;
    end;
    ACHIEVE.ResetBaseline;
  finally
    if not ForLan then
      {$I-}
      Close(StateFile)
    else
    begin
      IOResult;
      {$I+}
      CloseFile(StateFile);
    end;
  end;
{$ELSE}
  Close(StateFile);
{$ENDIF}
  {$I+}
end;

{$IFDEF PLUS}
procedure WriteGameSave(FileName: AnsiString; ForLan: Boolean);
{$ELSE}
{ ADDRESS: ENGLISH 0x00092bae }
{ ADDRESS: ERWEITERT 0x00092bae }
{ ADDRESS: MAIN 0x00092bae }
procedure SaveGameToFile(FileName: string);
{$ENDIF}
var
  StateFile: file;
{$IFDEF PLUS}
  Turn: TLanSavedTurn;
{$ENDIF}
begin
  {$I-}
  Assign(StateFile, FileName);
{$IFDEF PLUS}
  if ForLan then
  begin
    {$I+}
    Rewrite(StateFile, 1);
  end;
  {$I-}
  try
    if ForLan then BlockWrite(StateFile, LanSaveTag, SizeOf(LanSaveTag))
    else
{$ENDIF}
    begin
      Rewrite(StateFile, 1);
      BlockWrite(StateFile, DATEN.GameSaveVersionBytes, 6);
    end;
  STATEIO.WriteCoreGameState(StateFile);
  SCHLUSS.WriteRegionState(StateFile);
  WriteEconomyAndWindowStates(StateFile);
  ABRECHNE.WriteAccountingStateToFile(StateFile);
  ANIM.WriteAnimationState(StateFile);
  AUKTION.WriteAuctionState(StateFile);
  BAUMENU.TBaumenue(MAP.BuildMenuFormPtr).WriteBuildMenuState(StateFile);
  WriteMapToolsStateHook(StateFile);
  WriteModeButtonStates(StateFile);
  BAUEN.WriteBuildState(StateFile);
  DARSTELL.WriteRenderState(StateFile);
  DATMENU.WriteFileMenuStateHook(StateFile);
{$IFDEF PLUS}
  if not ForLan then
{$ENDIF}
  begin
    Close(StateFile);
    Reset(StateFile, 1);
    Seek(StateFile, FileSize(StateFile));
  end;
  WriteTimedEventsState(StateFile);
  GELDMENU.TGeldmenuform(MAP.FinanceMenuFormPtr).WriteFinanceWindowState(StateFile);
  GFX.WriteGameCalendar(StateFile);
  MAPCURS.WriteCursorState(StateFile);
  WriteMidiStateHook(StateFile);
  WriteNewsMonitorState(StateFile);
  WriteSessionStateHook(StateFile);
  Main.WriteMainWindowState(StateFile);
  WriteWaveFxStateHook(StateFile);
  WORLDOBJ.WriteFinanceAndStatisticsState(StateFile);
  UBERMENU.WriteConstructionDragState(StateFile);
  WriteCommonTextStateHook(StateFile);
  UEMAP2.TUebersichtsmap2(MAP.OverviewMapFormPtr).WriteOverviewWindowState(StateFile);
  SOUND.WriteSabotageAndBuildingEventState(StateFile);
{$IFDEF PLUS}
    if ForLan then
    begin
      {$I+}
      if IOResult <> 0 then raise EInOutError.Create('Could not write the LAN game state.');
      GELDMENU.WriteLanFinanceAccounts(StateFile);
      if LanCoop then Turn.Mode := SavedCoop else Turn.Mode := SavedVersus;
      Turn.Outcome := LanOutcome;
      BlockWrite(StateFile, Turn, SizeOf(Turn));
      LANSTATE.FinishLanSave(StateFile);
    end;
  finally
    if not ForLan then
      {$I-}
      Close(StateFile)
    else
    begin
      IOResult;
      {$I+}
      CloseFile(StateFile);
    end;
  end;
{$ELSE}
  Close(StateFile);
{$ENDIF}
  {$I+}
end;

{$IFDEF PLUS}
procedure SaveGameToFile(FileName: string);
begin
  if not LanMatch then WriteGameSave(FileName, False);
end;

{ The file changes only once the new one is complete. }
procedure ReplaceSave(const FileName: AnsiString; ForLan: Boolean);
var
  Destination, Directory: AnsiString;
  TempName: array[0..MAX_PATH - 1] of Char;
begin
  Destination := ExpandFileName(FileName);
  Directory := ExtractFilePath(Destination);
  if GetTempFileName(PChar(Directory), 'HLA', 0, TempName) = 0 then RaiseLastOSError;
  try
    if StrLen(TempName) > 255 then raise EInOutError.Create('The temporary save path is too long.');
    IOResult; { the solo save reports no errors }
    WriteGameSave(AnsiString(TempName), ForLan);
    if IOResult <> 0 then raise EInOutError.Create('Could not write the game.');
    if not MoveFileEx(TempName, PChar(Destination), MOVEFILE_REPLACE_EXISTING or MOVEFILE_WRITE_THROUGH) then
      RaiseLastOSError;
  finally
    WinProcs.DeleteFile(TempName);
  end;
end;

procedure SaveLanGame(const FileName: AnsiString);
begin
  CheckSaveName(FileName);
  ReplaceSave(FileName, True);
end;

procedure RestartAutoSave;
begin
  LastAutoSave := GetTickCount;
end;

procedure AutoSave;
begin
  if (AutoSaveMinutes = 0) or (GetTickCount - LastAutoSave < LongWord(AutoSaveMinutes) * 60000) then Exit;
  RestartAutoSave;
  try
    if LanMatch then ReplaceSave(LanSaveFolder + 'Autosave.lan', True)
    else ReplaceSave(MAP.MapDirectory + 'Autosave.map', False);
  except
    on Exception do
    begin
      if MAP.LocaleMode = MAP.LocaleGerman then GFX.DrawStatusText('Autosave misslungen')
      else GFX.DrawStatusText('Autosave failed');
      DATEN.StatusMessageTicks := 30;
    end;
  end;
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x00092d72 }
{ ADDRESS: ERWEITERT 0x00092d72 }
{ ADDRESS: MAIN 0x00092d72 }
procedure SaveTerrainMapToFile(FileName: string);
var
  StateFile: file;
begin
  {$I-}
  Assign(StateFile, FileName);
  Rewrite(StateFile, 1);
  BlockWrite(StateFile, SCHLUSS.StartMapHeaderText, SizeOf(SCHLUSS.StartMapHeaderText));
  STATEIO.WriteTerrainSnapshot(StateFile);
  BlockWrite(StateFile, SCHLUSS.StartMapFooterText, SizeOf(SCHLUSS.StartMapFooterText));
  Close(StateFile);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x00092dff }
{ ADDRESS: ERWEITERT 0x00092dff }
{ ADDRESS: MAIN 0x00092dff }
procedure LoadBuildingPositions;
var
  RowIndex: Integer;
  FieldIndex: ShortInt;
  DataFile: Text;
  DataLine: string;
begin
  {$I-}
  Assign(DataFile, MAP.GameDataDirectory + 'Hauspos.dat');
  Reset(DataFile);
  for RowIndex := 0 to 672 do
  begin
    if not Eof(DataFile) then
      ReadLn(DataFile, DataLine);
    for FieldIndex := 0 to 11 do
    begin
      MAP.BuildingPositionsPtr^[RowIndex, FieldIndex] := StrToInt(Copy(DataLine, 1, 5));
      Delete(DataLine, 1, 5);
    end;
  end;
  Close(DataFile);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x00092ed8 }
{ ADDRESS: ERWEITERT 0x00092ed8 }
{ ADDRESS: MAIN 0x00092ed8 }
procedure LoadBuildingNumbers;
type
  TBuildingNumberRows = array[0..126, 0..7] of Word;
  PBuildingNumberRows = ^TBuildingNumberRows;
const
  BuildingNumberRowsSizeCheck = 1 div Ord(SizeOf(TBuildingNumberRows) = SizeOf(GFX.TAllocatedFootprintTable));
var
  RowIndex: Integer;
  FieldIndex: ShortInt;
  DataFile: Text;
  DataLine: string;
  Rows: PBuildingNumberRows absolute MAP.TileRenderDefinitionsPtr;
begin
  {$I-}
  Assign(DataFile, MAP.GameDataDirectory + 'HausNr.dat');
  Reset(DataFile);
  for RowIndex := 0 to 126 do
  begin
    if not Eof(DataFile) then
      ReadLn(DataFile, DataLine)
    else
      Halt(0);
    for FieldIndex := 0 to 7 do
    begin
      Rows^[RowIndex, FieldIndex] := StrToInt(Copy(DataLine, 1, 5));
      Delete(DataLine, 1, 5);
    end;
  end;
  Close(DataFile);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x00092fbd }
{ ADDRESS: ERWEITERT 0x00092fbd }
{ ADDRESS: MAIN 0x00092fbd }
procedure LoadGroundPositions;
var
  RowIndex: Integer;
  FieldIndex: Integer;
  DataFile: Text;
  DataLine: string;
begin
  {$I-}
  Assign(DataFile, MAP.GameDataDirectory + 'grounpos.dat');
  Reset(DataFile);
  for RowIndex := 0 to 140 do
  begin
    if not Eof(DataFile) then
      ReadLn(DataFile, DataLine);
    for FieldIndex := 0 to 5 do
    begin
      MAP.GraphicResources.GroundPositionsPtr^[RowIndex, FieldIndex] := StrToInt(Copy(DataLine, 1, 5));
      Delete(DataLine, 1, 5);
    end;
  end;
  Close(DataFile);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x00093098 }
{ ADDRESS: ERWEITERT 0x00093098 }
{ ADDRESS: MAIN 0x00093098 }
procedure LoadGroundNumbers;
var
  RowIndex: Integer;
  FieldIndex: ShortInt;
  DataFile: Text;
  DataLine: string;
begin
  {$I-}
  Assign(DataFile, MAP.GameDataDirectory + 'groundNr.dat');
  Reset(DataFile);
  for RowIndex := 0 to 94 do
  begin
    if not Eof(DataFile) then
      ReadLn(DataFile, DataLine);
    for FieldIndex := 0 to 1 do
    begin
      MAP.GroundNumberTablePtr^[RowIndex, FieldIndex] := StrToInt(Copy(DataLine, 1, 5));
      Delete(DataLine, 1, 5);
    end;
  end;
  Close(DataFile);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x00093172 }
{ ADDRESS: ERWEITERT 0x00093172 }
{ ADDRESS: MAIN 0x00093172 }
procedure LoadGraphicPositions;
var
  RowIndex: Integer;
  FieldIndex: Integer;
  DataFile: Text;
  DataLine: string;
begin
  {$I-}
  Assign(DataFile, MAP.GameDataDirectory + 'gfxpos.dat');
  Reset(DataFile);
  for RowIndex := 0 to 132 do
  begin
    if not Eof(DataFile) then
      ReadLn(DataFile, DataLine)
    else
      Halt(0);
    for FieldIndex := 0 to 5 do
    begin
      MAP.GraphicResources.GraphicPositionsPtr^[RowIndex, FieldIndex] := StrToInt(Copy(DataLine, 1, 5));
      Delete(DataLine, 1, 5);
    end;
  end;
  Close(DataFile);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x00093256 }
{ ADDRESS: ERWEITERT 0x00093256 }
{ ADDRESS: MAIN 0x00093256 }
procedure LoadRoadPositions;
var
  RowIndex: Integer;
  FieldIndex: Integer;
  DataFile: Text;
  DataLine: string;
begin
  {$I-}
  Assign(DataFile, MAP.GameDataDirectory + 'straspos.dat');
  Reset(DataFile);
  for RowIndex := 0 to 44 do
  begin
    if not Eof(DataFile) then
      ReadLn(DataFile, DataLine)
    else
      Halt(0);
    for FieldIndex := 0 to 5 do
    begin
      MAP.TerrainPositionTables.RoadPositionsPtr^[RowIndex, FieldIndex] := StrToInt(Copy(DataLine, 1, 5));
      Delete(DataLine, 1, 5);
    end;
  end;
  Close(DataFile);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x00093339 }
{ ADDRESS: ERWEITERT 0x00093339 }
{ ADDRESS: MAIN 0x00093339 }
procedure LoadRiverPositions;
var
  RowIndex: Integer;
  FieldIndex: Integer;
  DataFile: Text;
  DataLine: string;
begin
  {$I-}
  Assign(DataFile, MAP.GameDataDirectory + 'Flusspos.dat');
  Reset(DataFile);
  for RowIndex := 0 to 39 do
  begin
    if not Eof(DataFile) then
      ReadLn(DataFile, DataLine)
    else
      Halt(0);
    for FieldIndex := 0 to 5 do
    begin
      MAP.TerrainPositionTables.RiverPositionsPtr^[RowIndex, FieldIndex] := StrToInt(Copy(DataLine, 1, 5));
      Delete(DataLine, 1, 5);
    end;
  end;
  Close(DataFile);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x0009341c }
{ ADDRESS: ERWEITERT 0x0009341c }
{ ADDRESS: MAIN 0x0009341c }
procedure LoadBuildingPrices;
type
  TBuildingPriceRows = array[0..126, 0..3] of LongInt;
  PBuildingPriceRows = ^TBuildingPriceRows;
const
  BuildingPriceRowsSizeCheck = 1 div Ord(SizeOf(TBuildingPriceRows) = SizeOf(GFX.TAllocatedBuildingPriceTable));
var
  RowIndex: Integer;
  FieldIndex: ShortInt;
  DataFile: Text;
  UnusedFrameString: string;
  Rows: PBuildingPriceRows absolute MAP.BuildingPricesPtr;
begin
  {$I-}
{$IFDEF PLUS}
  if MAP.GermanRetailMedia then
    Assign(DataFile, MAP.GameDataDirectory + 'Hausprei.dat')
  else
    Assign(DataFile, MAP.UpgradeDirectoryPath + 'Hausprei.dat');
{$ELSE}
  Assign(DataFile, {$IFDEF EXPANDED}MAP.UpgradeDirectoryPath{$ELSE}MAP.GameDataDirectory{$ENDIF} + 'Hausprei.dat');
{$ENDIF}
  Reset(DataFile);
  for RowIndex := 0 to 126 do
  begin
    for FieldIndex := 0 to 2 do
      Read(DataFile, Rows^[RowIndex, FieldIndex]);
    Rows^[RowIndex, 3] := Rows^[RowIndex, 2];
    ReadLn(DataFile);
  end;
  Close(DataFile);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x000934ee }
{ ADDRESS: ERWEITERT 0x000934ee }
{ ADDRESS: MAIN 0x000934ee }
procedure LoadBuildingData;
type
  TBuildingAttributeRows = array[0..126, 0..9] of Word;
  PBuildingAttributeRows = ^TBuildingAttributeRows;
const
  BuildingAttributeRowsSizeCheck = 1 div Ord(SizeOf(TBuildingAttributeRows) = SizeOf(GFX.TAllocatedPlacementRuleTable));
var
  RowIndex: Integer;
  FieldIndex: ShortInt;
  DataFile: Text;
  UnusedFrameString: string;
  Rows: PBuildingAttributeRows absolute MAP.BuildingAttributesPtr;
begin
  {$I-}
  Assign(DataFile, MAP.GameDataDirectory + 'Hausdata.dat');
  Reset(DataFile);
  for RowIndex := 0 to 126 do
  begin
    for FieldIndex := 0 to 9 do
      Read(DataFile, Rows^[RowIndex, FieldIndex]);
    ReadLn(DataFile);
  end;
  Close(DataFile);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x0009358f }
{ ADDRESS: ERWEITERT 0x0009358f }
{ ADDRESS: MAIN 0x0009358f }
procedure LoadBuildingNames;
var
  NameIndex: Integer;
  DataFile: Text;
  DataLine: string;
  Done: Boolean;
begin
  {$I-}
  Assign(DataFile, MAP.TextDirectory + 'HausName.txt');
  Reset(DataFile);
  NameIndex := 0;
  Done := False;
  repeat
    ReadLn(DataFile, DataLine);
    if (DataLine[1] = '*') and (DataLine[2] = '*') and (DataLine[3] = '*') then
      Done := True
    else if NameIndex <= 126 then
    begin
      MAP.BuildingShortNamesPtr^[NameIndex] := DataLine;
      Inc(NameIndex);
    end;
  until Done;
  NameIndex := 0;
  Done := False;
  repeat
    ReadLn(DataFile, DataLine);
    if ((DataLine[1] = '*') and (DataLine[2] = '*') and (DataLine[3] = '*')) or (NameIndex > 126) then
      Done := True
    else
    begin
      MAP.BuildingLongNamesPtr^[NameIndex] := DataLine;
      Inc(NameIndex);
    end;
  until Done;
  Close(DataFile);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x000936b2 }
{ ADDRESS: ERWEITERT 0x000936b2 }
{ ADDRESS: MAIN 0x000936b2 }
procedure LoadBuildingCategoryNames;
var
  CategoryIndex: Integer;
  DataFile: Text;
  DataLine: string;
begin
  {$I-}
  Assign(DataFile, MAP.TextDirectory + 'Auswahl.txt');
  Reset(DataFile);
  ReadLn(DataFile, DataLine);
  for CategoryIndex := 0 to 7 do
  begin
    ReadLn(DataFile, DataLine);
    MAP.BuildingCategoryNamesPtr^[CategoryIndex] := DataLine;
  end;
  Close(DataFile);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x0009375e }
{ ADDRESS: ERWEITERT 0x0009375e }
{ ADDRESS: MAIN 0x0009375e }
procedure LoadSabotageText;
var
  DataFile: Text;
  DataLine: string;
begin
  {$I-}
  Assign(DataFile, MAP.TextDirectory + 'Sabotext.txt');
  Reset(DataFile);
  ReadLn(DataFile, DataLine);
  ReadLn(DataFile, DataLine);
  MAP.SharedTextPointers.SabotageHeadingPtr^ := DataLine;
  ReadLn(DataFile, DataLine);
  ReadLn(DataFile, DataLine);
  MAP.SharedTextPointers.SabotageCancelPtr^ := DataLine;
  ReadLn(DataFile, DataLine);
  ReadLn(DataFile, DataLine);
  MAP.SharedTextPointers.SabotageApplyPtr^ := DataLine;
  Close(DataFile);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x0009387c }
{ ADDRESS: ERWEITERT 0x0009387c }
{ ADDRESS: MAIN 0x0009387c }
procedure LoadErrorMessages;
var
  MessageIndex: Integer;
  DataFile: Text;
  DataLine: string;
  Lines: GFX.PStatusMessageTable absolute MAP.StatusMessagesPtr;
begin
  {$I-}
  Assign(DataFile, MAP.TextDirectory + 'Fehler.txt');
  Reset(DataFile);
  for MessageIndex := 1 to 31 do
    if not Eof(DataFile) then
    begin
      ReadLn(DataFile, DataLine);
      Delete(DataLine, 1, 3);
      Lines^[MessageIndex] := DataLine;
    end
    else
      Halt(0);
  Close(DataFile);
  {$I+}
end;
end.
