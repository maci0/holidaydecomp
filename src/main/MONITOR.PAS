unit Monitor;
{ Pascal reconstruction of German code segment 9 (16016 bytes).
  Role: form TFernseher (component count 5): the news monitor, saved-game load and save, terrain map
  save, session option setup, and the building, ground position, graphic, ground number, road, river, price, name,
  sabotage text and message table loaders.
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
uses WinTypes, MPlayer, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils;
type
  PWordValue = ^Word;
  PPointerSlot = ^Pointer;
  TSharedMonitorMediaName = packed record Image, Video, Sound: string[12]; end;
  TSharedMonitorMediaNames = array[0..89] of TSharedMonitorMediaName;
  PSharedMonitorMediaNames = ^TSharedMonitorMediaNames;
  TSharedMonitorHeader = string[30];
  PSharedMonitorHeader = ^TSharedMonitorHeader;
  TSharedMonitorTemplateTable = array[0..89] of string;
  PSharedMonitorTemplateTable = ^TSharedMonitorTemplateTable;
  { One of the 26 news queue entries (284 bytes). LoadNewsMonitorResources marks every entry
    free (Stamp = -1, DateText 'kein Datum'). QueueNewsMessage writes the first free entry;
    when none before the last is free it shifts entries 1..25 down one and writes entry 25. }
  TNewsQueueEntry = packed record
    Stamp: LongInt;
    FirstNameIndex, SecondNameIndex: Word;
    FirstAmount, SecondAmount: LongInt;
    TemplateCode: SmallInt;
    Kind: Word;
    DateText: string;
    case Boolean of
      False: (EventPoint, PreviousViewportOrigin: LongInt);
      True: (EventX, EventY, PreviousViewportX, PreviousViewportY: Word);
  end;
  TNewsCanvasHandle = {$IFDEF HD_WIN32}HDC{$ELSE}Word{$ENDIF};
  TSharedNewsPlayback = packed record SpriteCanvasHandle: TNewsCanvasHandle; Phase: LongInt; end;
  TSharedMonitorHandles = packed record Source, Dest, Back: TNewsCanvasHandle; end;
  TSharedMonitorBounds = packed record MinX, MinY, MaxX, MaxY: SmallInt; end;
  TSharedMonitorControlBounds = packed record
    LeadingTableBytes: array[0..81] of Byte;
    Regions: array[0..6] of TSharedMonitorBounds;
  end;
  TNewsQueueStorage = array[0..25] of TNewsQueueEntry;
  PNewsQueueStorage = ^TNewsQueueStorage;
const
  NewsQueueEntrySizeCheck = 1 div Ord(SizeOf(TNewsQueueEntry) = 284);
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
procedure LoadSavedGame(FileName: {$IFDEF MULTIPLAYER}AnsiString{$ELSE}string{$ENDIF}
  {$IFDEF MULTIPLAYER}; ForLan: Boolean = False{$ENDIF});
procedure SaveGameToFile(FileName: string);
{$IFDEF MULTIPLAYER}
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
var
  UnusedMonitorSpanFirstWord: Word;
  UnusedMonitorSpanMiddleBytes: array[0..5] of Byte;
  UnusedMonitorSpanLastWord: Word;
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
{$IFDEF ENGLISH}
uses {$IFDEF HD}HDVIEW, {$ENDIF}{$IFDEF MULTIPLAYER}LANGAME, LANSTATE, {$ENDIF}
  WINPROCS, STATEIO, SESSION, DUMMY, HELP, ABRECHNE, BACKGROU, DATEN, MIDIPLAY, COMMONTX,
  BAUMENU, MAPTOOLS, SCHIRM, ENDE, TIMEEVNT, AUKTION, WASNUN, PAUSE, SABOTAGE, GFX, INFOBOXU,
  DATMENU, KOMPASS, DARSTELL, LADEN, WAVEFX, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, ANIM,
  OBJEKT, SOUND, BAUEN, MAP, UEMAP2, UIBASE;
{$ELSE}
uses WinProcs, STATEIO, BACKGROU, DUMMY, ABRECHNE, DATEN, BAUMENU, SCHIRM, ENDE, AUKTION, SABOTAGE,
  GFX, INFOBOXU, DATMENU, KOMPASS, DARSTELL, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ,
  UBERMENU, WASNUN, PAUSE, HELP, ANIM, OBJEKT, SOUND, BAUEN, MAP, UEMAP2, UIBASE;
{$ENDIF}
var
  TV: TFernseher absolute MAP.MonitorFormPtr;
  Playback: TSharedNewsPlayback absolute MAP.NewsPlaybackStateBytes;
  Queue: PNewsQueueStorage absolute MAP.NewsQueuePtr;
  ButtonStripHandle: TNewsCanvasHandle absolute MAP.NewsButtonStripCanvasHandleStorage;
  MediaNames: PSharedMonitorMediaNames absolute MAP.NewsMediaNamesPtr;
{$IFDEF MULTIPLAYER}
  LastAutoSave: LongWord;
{$ENDIF}

{$F-}
{ ADDRESS: MAIN 0x000901bd }
procedure PlayMonitorVideo(FileName: string);
var
  SavedTimerEnabled, SavedMainEnabled: Boolean;
{$IFDEF HD}
  VideoDestination: TRect;
{$ENDIF}
  Main: THauptschirm absolute MAP.MainScreenFormPtr;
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
    Playback.Phase := 1;
    TV.Panel1.Height := 0;
    TV.Panel1.Show;
    InfoBox.SetFocus;
    TV.Panel1.Left := 9{$IFDEF HD} * UIScale{$ENDIF};
    TV.Panel1.Top := 25{$IFDEF HD} * UIScale{$ENDIF};
    TV.Panel1.Width := 332{$IFDEF HD} * UIScale{$ENDIF};
    MAP.NewsVideoPlaying := 1;
    TV.MediaPlayer1.FileName := PShortString(@MAP.MovieDirectoryView.Directory)^ + FileName;
    TV.MediaPlayer1.Open;
{$IFDEF HD}
    SetRect(VideoDestination, 0, 0, TV.Panel1.Width, 256 * UIScale);
    TV.MediaPlayer1.DisplayRect := VideoDestination;
{$ENDIF}
    TV.MediaPlayer1.Play;
    Application.ProcessMessages;
    TV.Panel1.Height := 256{$IFDEF HD} * UIScale{$ENDIF};
    Main.AnimationsTimer.Enabled := SavedTimerEnabled;
  end;
end;

{ ADDRESS: MAIN 0x0009034f }
procedure StopMonitorVideo;
begin
  Playback.Phase := 2;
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
  Templates: array[0..2] of PSharedMonitorTemplateTable absolute MAP.NewsTemplateTablePtrs;
begin
  TemplateCharIndex := 1;
  Unused.UnusedTrailingByte := 0;
  FormattedMessage := '';
  Unused.UnusedSecondWord := 0;
  Unused.UnusedFirstWord := 0;
  repeat
    case Templates[Queue^[NewsIndex].TemplateCode mod 3]^[Queue^[NewsIndex].TemplateCode div 3][TemplateCharIndex] of
      '&':
        begin
          Inc(TemplateCharIndex);
          case Templates[Queue^[NewsIndex].TemplateCode mod 3]^[Queue^[NewsIndex].TemplateCode div 3][TemplateCharIndex] of
            '1':
              begin
                FormattedMessage := FormattedMessage + DATEN.TileOwnerDisplayNames[Queue^[NewsIndex].FirstNameIndex];
                Inc(TemplateCharIndex);
              end;
            '2':
              begin
                FormattedMessage := FormattedMessage + DATEN.TileOwnerDisplayNames[Queue^[NewsIndex].SecondNameIndex];
                Inc(TemplateCharIndex);
              end;
          end;
          FormattedMessage := FormattedMessage + ' ';
        end;
      '}':
        begin
          Inc(TemplateCharIndex);
          case Templates[Queue^[NewsIndex].TemplateCode mod 3]^[Queue^[NewsIndex].TemplateCode div 3][TemplateCharIndex] of
            '1':
              begin
                FormattedMessage := FormattedMessage + GFX.FormatScaledInteger(Queue^[NewsIndex].FirstAmount);
                Inc(TemplateCharIndex);
              end;
            '2':
              begin
                FormattedMessage := FormattedMessage + GFX.FormatScaledInteger(Queue^[NewsIndex].SecondAmount);
                Inc(TemplateCharIndex);
              end;
          end;
          FormattedMessage := FormattedMessage + ' ';
        end;
      '$':
        begin
          Inc(TemplateCharIndex);
          FormattedMessage := FormattedMessage + PShortString(MAP.SharedTextPointers.CurrencyTextPtr)^;
          FormattedMessage := FormattedMessage + ' ';
        end;
    else
      FormattedMessage := FormattedMessage +
        Templates[Queue^[NewsIndex].TemplateCode mod 3]^[Queue^[NewsIndex].TemplateCode div 3][TemplateCharIndex];
    end;
    Inc(TemplateCharIndex);
  until Templates[Queue^[NewsIndex].TemplateCode mod 3]^[Queue^[NewsIndex].TemplateCode div 3][TemplateCharIndex] = '*';
  FormatNewsMessage := FormattedMessage;
end;
{$F+}

{ ADDRESS: MAIN 0x0009077a }
procedure CloseNewsMonitor;
var
  Main: TForm absolute MAP.MainScreenFormPtr;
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
    {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.DeactivateModeButton(ModeButtonNewsMonitor);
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
  DATEN.NewsAudioAndPauseFlags[1] := 0;
  if DATEN.GameFeatureFlags[1] <> 0 then
  begin
    ActivateWaveMixer;
    SetWaveOutputVolume(MAP.WaveEffectsVolume);
  end;
end;

{$F-}
{ ADDRESS: MAIN 0x0009087f }
procedure DrawNewsEntry(NewsIndex: Word);
var
  WindowBackground: Graphics.TBitmap absolute MAP.NewsWindowBackgroundBitmap;
  Photo: Graphics.TBitmap absolute MAP.NewsEntryPhotoPtrStorage;
  ButtonStrip: Graphics.TBitmap absolute MAP.NewsButtonStripBitmap;
  Handles: TSharedMonitorHandles absolute MAP.NewsCanvasHandleBytes;
  Bounds: TSharedMonitorControlBounds absolute KOMPASS.Data1A00_0000;
begin
  MAP.NewsQueueEmptyFlag := 0;
  Handles.Back := WindowBackground.Canvas.Handle;
{$IFDEF HD}
  Handles.Dest := LogicalCanvas(TV.tvimage).Handle;
{$ELSE}
  Handles.Dest := TV.tvimage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(Handles.Dest, 0, 0, 352, 319, Handles.Back, 0, 0, SRCCOPY);
  Photo := Graphics.TBitmap.Create;
  Photo.LoadFromFile(MAP.BitmapDirectory + MediaNames^[Queue^[NewsIndex].Kind].Image);
  Handles.Source := Photo.Canvas.Handle;
{$IFDEF HD}
  Handles.Dest := LogicalCanvas(TV.tvimage).Handle;
{$ELSE}
  Handles.Dest := TV.tvimage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(Handles.Dest, 54, 72, 125, 125, Handles.Source, 0, 0, SRCCOPY);
  Photo.Free;
  if MAP.NewsCenterOnEvent = 1 then
  begin
    ButtonStripHandle := ButtonStrip.Canvas.Handle;
    WinProcs.BitBlt(Handles.Dest, Bounds.Regions[1].MinX, Bounds.Regions[1].MinY, 32, 32, ButtonStripHandle, 0, 0, SRCCOPY);
  end;
  GFX.DrawBitmapText(TV.tvimage, 9, 192, 38, 135, 0, TextAlignCenter, Queue^[NewsIndex].DateText);
  GFX.DrawBitmapText(TV.tvimage, 10, 24, 214, 305, 0, TextAlignCenter, FormatNewsMessage(NewsIndex));
  TV.tvimage.Refresh;
end;
{$F+}

{ ADDRESS: MAIN 0x00090a54 }
procedure QueueNewsMessage(MessageKind, FirstNameIndex, SecondNameIndex: Word;
  FirstAmount, SecondAmount, EventPoint: LongInt; CenterOnEvent: Boolean);
var
  UnusedFrameWord, ShiftIndex, SlotIndex: Integer;
  Main: THauptschirm absolute MAP.MainScreenFormPtr;
  EventClock: LongInt absolute MAP.EventClockStorage;
begin
{$IFDEF MULTIPLAYER}
  if LanMatch then
  begin
    LANGAME.PassNewsOn(MessageKind, FirstNameIndex, SecondNameIndex, FirstAmount, SecondAmount, EventPoint);
    CenterOnEvent := False; { the player may be building somewhere else }
  end;
{$ENDIF}
  MAP.NewsQueueEmptyFlag := 0;
  for SlotIndex := 0 to 25 do
    if (Queue^[SlotIndex].Stamp = -1) or (SlotIndex = 25) then
    begin
      MAP.SelectedNewsIndex := SlotIndex;
      MAP.LatestNewsSlotIndex := SlotIndex;
      if SlotIndex = 25 then
        for ShiftIndex := 0 to 24 do
        begin
          Queue^[ShiftIndex].Stamp := Queue^[ShiftIndex + 1].Stamp;
          Queue^[ShiftIndex].FirstNameIndex := Queue^[ShiftIndex + 1].FirstNameIndex;
          Queue^[ShiftIndex].SecondNameIndex := Queue^[ShiftIndex + 1].SecondNameIndex;
          Queue^[ShiftIndex].FirstAmount := Queue^[ShiftIndex + 1].FirstAmount;
          Queue^[ShiftIndex].SecondAmount := Queue^[ShiftIndex + 1].SecondAmount;
          Queue^[ShiftIndex].TemplateCode := Queue^[ShiftIndex + 1].TemplateCode;
          Queue^[ShiftIndex].Kind := Queue^[ShiftIndex + 1].Kind;
          Queue^[ShiftIndex].DateText := Queue^[ShiftIndex + 1].DateText;
          Queue^[ShiftIndex].EventPoint := Queue^[ShiftIndex + 1].EventPoint;
          Queue^[ShiftIndex].PreviousViewportOrigin := Queue^[ShiftIndex + 1].PreviousViewportOrigin;
        end;
{$IFDEF HD_WIN32}
      Break;
{$ELSE}
      SlotIndex := 25;
{$ENDIF}
    end;
  MAP.NewsCenterOnEvent := Ord(CenterOnEvent);
  Queue^[MAP.SelectedNewsIndex].Stamp := EventClock;
  Queue^[MAP.SelectedNewsIndex].FirstNameIndex := FirstNameIndex;
  Queue^[MAP.SelectedNewsIndex].SecondNameIndex := SecondNameIndex;
  Queue^[MAP.SelectedNewsIndex].FirstAmount := FirstAmount;
  Queue^[MAP.SelectedNewsIndex].SecondAmount := SecondAmount;
  Queue^[MAP.SelectedNewsIndex].TemplateCode := Integer(MessageKind * 3) + LongInt(Random(3));
  Queue^[MAP.SelectedNewsIndex].Kind := MessageKind;
  Queue^[MAP.SelectedNewsIndex].DateText := GFX.FormatCalendarDate(GFX.PCalendarTextView(MAP.GameCalendar)^);
  Queue^[MAP.SelectedNewsIndex].PreviousViewportOrigin := MAP.PackedViewportOrigin;
  Queue^[MAP.SelectedNewsIndex].EventPoint := EventPoint;
{$IFDEF MULTIPLAYER}
  if LanDialogOpen then Exit; { the news button shows it later }
{$ENDIF}
  case KOMPASS.NewsCategoryByMessageKind[MessageKind] of
    0:
      if DATEN.NewsCategoryFlags01[0] <> 0 then
      begin
        if CenterOnEvent then
        begin
          SCHIRM.RecenterMainMapViewport(Queue^[MAP.SelectedNewsIndex].EventX, Queue^[MAP.SelectedNewsIndex].EventY,
            @SCHIRM.TMainWindowStateView(MAP.MainScreenFormPtr^));
          Main.Hauptbild.Refresh;
        end;
        ShowNewsEntry(MAP.SelectedNewsIndex);
        MAP.NewsAutoPlaybackActive := 1;
        if (DATEN.NewsAudioAndPauseFlags[0] <> 0) and (MediaNames^[Queue^[MAP.SelectedNewsIndex].Kind].Sound <> 'kein') then
        begin
          TV.MediaPlayer2.FileName := MAP.SpeechDirectoryPaths[Queue^[MAP.SelectedNewsIndex].TemplateCode mod 3] +
            MediaNames^[Queue^[MAP.SelectedNewsIndex].Kind].Sound;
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
          SCHIRM.RecenterMainMapViewport(Queue^[MAP.SelectedNewsIndex].EventX, Queue^[MAP.SelectedNewsIndex].EventY,
            @SCHIRM.TMainWindowStateView(MAP.MainScreenFormPtr^));
          Main.Hauptbild.Refresh;
        end;
        ShowNewsEntry(MAP.SelectedNewsIndex);
        MAP.NewsAutoPlaybackActive := 1;
        if (DATEN.NewsAudioAndPauseFlags[0] <> 0) and (MediaNames^[Queue^[MAP.SelectedNewsIndex].Kind].Sound <> 'kein') then
        begin
          TV.MediaPlayer2.FileName := MAP.SpeechDirectoryPaths[Queue^[MAP.SelectedNewsIndex].TemplateCode mod 3] +
            MediaNames^[Queue^[MAP.SelectedNewsIndex].Kind].Sound;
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
          SCHIRM.RecenterMainMapViewport(Queue^[MAP.SelectedNewsIndex].EventX, Queue^[MAP.SelectedNewsIndex].EventY,
            @SCHIRM.TMainWindowStateView(MAP.MainScreenFormPtr^));
          Main.Hauptbild.Refresh;
        end;
        ShowNewsEntry(MAP.SelectedNewsIndex);
        MAP.NewsAutoPlaybackActive := 1;
        if (DATEN.NewsAudioAndPauseFlags[0] <> 0) and (MediaNames^[Queue^[MAP.SelectedNewsIndex].Kind].Sound <> 'kein') then
        begin
          TV.MediaPlayer2.FileName := MAP.SpeechDirectoryPaths[Queue^[MAP.SelectedNewsIndex].TemplateCode mod 3] +
            MediaNames^[Queue^[MAP.SelectedNewsIndex].Kind].Sound;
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
          SCHIRM.RecenterMainMapViewport(Queue^[MAP.SelectedNewsIndex].EventX, Queue^[MAP.SelectedNewsIndex].EventY,
            @SCHIRM.TMainWindowStateView(MAP.MainScreenFormPtr^));
          Main.Hauptbild.Refresh;
        end;
        ShowNewsEntry(MAP.SelectedNewsIndex);
        MAP.NewsAutoPlaybackActive := 1;
        if (DATEN.NewsAudioAndPauseFlags[0] <> 0) and (MediaNames^[Queue^[MAP.SelectedNewsIndex].Kind].Sound <> 'kein') then
        begin
          TV.MediaPlayer2.FileName := MAP.SpeechDirectoryPaths[Queue^[MAP.SelectedNewsIndex].TemplateCode mod 3] +
            MediaNames^[Queue^[MAP.SelectedNewsIndex].Kind].Sound;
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
        if (DATEN.NewsAudioAndPauseFlags[0] <> 0) and (MediaNames^[Queue^[MAP.SelectedNewsIndex].Kind].Sound <> 'kein') then
        begin
          TV.MediaPlayer2.FileName := MAP.SpeechDirectoryPaths[Queue^[MAP.SelectedNewsIndex].TemplateCode mod 3] +
            MediaNames^[Queue^[MAP.SelectedNewsIndex].Kind].Sound;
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

{ ADDRESS: MAIN 0x000912e9 }
procedure ShowNewsEntry(NewsIndex: Word);
var
  Base, FootprintTile: TMapPoint;
  StructureKind, OffsetX, OffsetY: Integer;
  TitleBackground: Graphics.TBitmap absolute MAP.NewsTitleBackgroundBitmap;
  ButtonStrip: Graphics.TBitmap absolute MAP.NewsButtonStripBitmap;
  Handles: TSharedMonitorHandles absolute MAP.NewsCanvasHandleBytes;
  Bounds: TSharedMonitorControlBounds absolute KOMPASS.Data1A00_0000;
begin
  if MAP.NewsQueueEmptyFlag = 0 then
  begin
    TV.Panel1.Hide;
    DATEN.NewsAudioAndPauseFlags[1] := 1;
    MAP.NewsAutoPlaybackActive := 0;
    {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.ActivateModeButton(ModeButtonNewsMonitor);
    MAP.NewsSpeechStartStateBytes[0] := 0;
    Playback.Phase := 0;
    TV.Top := Integer(MAP.NewsWindowTop);
    TV.Left := Integer(MAP.NewsWindowLeft);
    if Queue^[NewsIndex].Kind = 21 then
    begin
      GFX.NormalizeMapPoint(Queue^[NewsIndex].EventPoint, Base);
      StructureKind := DUMMY.ReadBoundedStructureTileKind(Integer(Base.X), Integer(Base.Y));
      for OffsetX := 0 to GFX.PMultiTileFootprintTable(MAP.TileRenderDefinitionsPtr)^[StructureKind].Width - 1 do
        for OffsetY := 0 to GFX.PMultiTileFootprintTable(MAP.TileRenderDefinitionsPtr)^[StructureKind].Height - 1 do
        begin
          FootprintTile.X := Integer(Base.X) + OffsetX;
          FootprintTile.Y := Integer(Base.Y) + OffsetY;
          ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@FootprintTile)^, 70);
        end;
      TV.Left := 0;
    end;
    TV.ClientWidth := 352{$IFDEF HD} * UIScale{$ENDIF};
    TV.ClientHeight := 335{$IFDEF HD} * UIScale{$ENDIF};
    TV.tvimage.Top := 16;
    TV.tvimage.Left := 0;
    TV.tvleiimage.Width := 352;
    TV.tvleiimage.Height := 16;
    TV.tvleiimage.Top := 0;
    TV.tvleiimage.Left := 0;
    TV.tvimage.Width := 352;
    TV.tvimage.Height := 319;
{$IFDEF HD}
    PrepareScaledBitmap(TV.tvleiimage);
    ScaleChild(TV.tvleiimage);
    PrepareScaledBitmap(TV.tvimage);
    ScaleChild(TV.tvimage);
{$ENDIF}
    DrawNewsEntry(NewsIndex);
    Handles.Source := TitleBackground.Canvas.Handle;
{$IFDEF HD}
    Handles.Dest := LogicalCanvas(TV.tvleiimage).Handle;
{$ELSE}
    Handles.Dest := TV.tvleiimage.Canvas.Handle;
{$ENDIF}
    WinProcs.BitBlt(Handles.Dest, 0, 0, 352, 16, Handles.Source, 0, 0, SRCCOPY);
    GFX.DrawBitmapText(TV.tvleiimage, 10, 0, 0, Bounds.Regions[6].MaxX - Bounds.Regions[6].MinX,
      0, TextAlignCenter, PSharedMonitorHeader(MAP.NewsTitleTextPtr)^);
    ButtonStripHandle := ButtonStrip.Canvas.Handle;
    INFOBOXU.TInfobox2(MAP.InfoBoxFormPtr).HideInfoBox;
    TV.Enabled := True;
    TV.Show;
{$IFDEF HD}
    RaiseGamePanel(TV, TControl(MAP.MainScreenFormPtr));
{$ENDIF}
    PlaySoundEffect(SoundWindowOpen);
    MAP.NewsPlaybackStartTick := WinProcs.GetTickCount;
  end
  else
    {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.DeactivateModeButton(ModeButtonNewsMonitor);
end;

{$F-}
{ ADDRESS: MAIN 0x00091599 }
function IsMonitorControlHit(X, Y: Integer; Region: ShortInt): Boolean;
var
  Bounds: TSharedMonitorControlBounds absolute KOMPASS.Data1A00_0000;
begin
  IsMonitorControlHit := PointWithinBounds(X, Y,
    Bounds.Regions[Region].MinX, Bounds.Regions[Region].MinY,
    Bounds.Regions[Region].MaxX, Bounds.Regions[Region].MaxY);
end;
{$F+}

{ ADDRESS: MAIN 0x000915e6 }
procedure HandleMonitorImageMouseDown(X, Y: Integer);
var
  ButtonStrip: Graphics.TBitmap absolute MAP.NewsButtonStripBitmap;
  Handles: TSharedMonitorHandles absolute MAP.NewsCanvasHandleBytes;
  Bounds: TSharedMonitorControlBounds absolute KOMPASS.Data1A00_0000;
  PressedRegion: Byte absolute MAP.NewsPressedRegionStorage;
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
  ButtonStripHandle := ButtonStrip.Canvas.Handle;
{$IFDEF HD}
  Handles.Dest := LogicalCanvas(TV.tvimage).Handle;
{$ELSE}
  Handles.Dest := TV.tvimage.Canvas.Handle;
{$ENDIF}
  MAP.NewsMonitorCloseRequested := 0;
  if IsMonitorControlHit(X, Y, 2) and (MAP.NewsMonitorInputReady = 1) then
  begin
    PressedRegion := 2;
    WinProcs.BitBlt(Handles.Dest, Bounds.Regions[2].MinX, Bounds.Regions[2].MinY, 32, 32, ButtonStripHandle, 36, 0, SRCCOPY);
    TV.tvimage.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end;
  if IsMonitorControlHit(X, Y, 3) and (MAP.NewsMonitorInputReady = 1) then
  begin
    PressedRegion := 3;
    WinProcs.BitBlt(Handles.Dest, Bounds.Regions[3].MinX, Bounds.Regions[3].MinY, 32, 32, ButtonStripHandle, 72, 0, SRCCOPY);
    TV.tvimage.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end;
  if IsMonitorControlHit(X, Y, 1) and (MAP.NewsMonitorInputReady = 1) then
  begin
    PressedRegion := 1;
    TV.tvimage.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end;
  if IsMonitorControlHit(X, Y, 4) and (MAP.NewsMonitorInputReady = 1) then
  begin
    PressedRegion := 4;
    WinProcs.BitBlt(Handles.Dest, Bounds.Regions[4].MinX, Bounds.Regions[4].MinY, 32, 32, ButtonStripHandle, 108, 0, SRCCOPY);
    TV.tvimage.Refresh;
    PlaySoundEffect(SoundButtonHigh);
  end;
  MAP.NewsMonitorInputReady := 0;
end;

{ ADDRESS: MAIN 0x00091794 }
procedure HandleMonitorImageMouseUp(X, Y: Integer);
var
  PressedRegion: Byte absolute MAP.NewsPressedRegionStorage;
begin
  if IsMonitorControlHit(X, Y, 2) and (MAP.NewsMonitorInputReady = 0) and (PressedRegion = 2) then
  begin
    if Integer(MAP.SelectedNewsIndex) > 0 then
      Dec(MAP.SelectedNewsIndex)
    else
      MAP.SelectedNewsIndex := 0;
    Playback.Phase := 3;
    DrawNewsEntry(MAP.SelectedNewsIndex);
    PlaySoundEffect(SoundButtonLow);
  end;
  if IsMonitorControlHit(X, Y, 3) and (MAP.NewsMonitorInputReady = 0) and (PressedRegion = 3) then
  begin
    if Integer(MAP.SelectedNewsIndex) < Integer(MAP.LatestNewsSlotIndex) then
      Inc(MAP.SelectedNewsIndex)
    else
      MAP.SelectedNewsIndex := MAP.LatestNewsSlotIndex;
    Playback.Phase := 3;
    DrawNewsEntry(MAP.SelectedNewsIndex);
    PlaySoundEffect(SoundButtonLow);
  end;
  if IsMonitorControlHit(X, Y, 1) and (MAP.NewsMonitorInputReady = 0) and (PressedRegion = 1) then
  begin
    if MAP.NewsCenterOnEvent = 1 then
    begin
      MAP.NewsCenterOnEvent := 0;
      SCHIRM.RecenterMainMapViewport(Queue^[MAP.SelectedNewsIndex].PreviousViewportX,
        Queue^[MAP.SelectedNewsIndex].PreviousViewportY, @SCHIRM.TMainWindowStateView(MAP.MainScreenFormPtr^));
      SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Refresh;
      PlaySoundEffect(SoundButtonLow);
    end
    else
    begin
      MAP.NewsCenterOnEvent := 1;
      SCHIRM.RecenterMainMapViewport(Queue^[MAP.SelectedNewsIndex].EventX, Queue^[MAP.SelectedNewsIndex].EventY,
        @SCHIRM.TMainWindowStateView(MAP.MainScreenFormPtr^));
      SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Refresh;
      PlaySoundEffect(SoundButtonLow);
    end;
  end;
  if IsMonitorControlHit(X, Y, 4) and (MAP.NewsMonitorInputReady = 0) and (PressedRegion = 4) then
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

{ ADDRESS: MAIN 0x00091939 }
procedure HandleMonitorTitleMouseDown(X, Y: Integer);
var
  ButtonBitmaps: array[0..8] of Graphics.TBitmap absolute MAP.SharedButtonBitmaps;
  Handles: TSharedMonitorHandles absolute MAP.NewsCanvasHandleBytes;
  PressedRegion: Byte absolute MAP.NewsPressedRegionStorage;
  DragOffset: TPoint absolute MAP.WindowDragOffset;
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
  if IsMonitorControlHit(X, Y, 5) and (MAP.NewsMonitorInputReady = 1) then
  begin
    PressedRegion := 5;
    Handles.Source := ButtonBitmaps[1].Canvas.Handle;
{$IFDEF HD}
    Handles.Dest := LogicalCanvas(TV.tvleiimage).Handle;
{$ELSE}
    Handles.Dest := TV.tvleiimage.Canvas.Handle;
{$ENDIF}
    WinProcs.BitBlt(Handles.Dest, 0, 0, 16, 16, Handles.Source, 0, 0, SRCCOPY);
    TV.tvleiimage.Refresh;
  end;
  if IsMonitorControlHit(X, Y, 6) and (MAP.NewsMonitorInputReady = 1) then
  begin
    PressedRegion := 6;
    WinProcs.GetCursorPos(DragOffset);
    DragOffset.X := DragOffset.X - TV.Left;
    DragOffset.Y := DragOffset.Y - TV.Top;
{$IFDEF HD}
    TV.ClientHeight := 16 * UIScale;
{$ELSE}
    TV.ClientHeight := 16;
{$ENDIF}
  end;
  MAP.NewsMonitorInputReady := 0;
end;

{ ADDRESS: MAIN 0x00091a4b }
procedure HandleMonitorTitleMouseUp(X, Y: Integer);
var
  TitleBackground: Graphics.TBitmap absolute MAP.NewsTitleBackgroundBitmap;
  Handles: TSharedMonitorHandles absolute MAP.NewsCanvasHandleBytes;
  Bounds: TSharedMonitorControlBounds absolute KOMPASS.Data1A00_0000;
  PressedRegion: Byte absolute MAP.NewsPressedRegionStorage;
begin
  if IsMonitorControlHit(X, Y, 5) and (MAP.NewsMonitorInputReady = 0) and (PressedRegion = 5) then
    MAP.NewsMonitorCloseRequested := 1;
{$IFDEF HD}
  if PressedRegion = 6 then
    TV.ClientHeight := 335 * UIScale;
{$ELSE}
  if PressedRegion = 6 then
    TV.ClientHeight := 335;
{$ENDIF}
  if MAP.NewsMonitorCloseRequested = 1 then
    CloseNewsMonitor;
  Handles.Source := TitleBackground.Canvas.Handle;
{$IFDEF HD}
  Handles.Dest := LogicalCanvas(TV.tvleiimage).Handle;
{$ELSE}
  Handles.Dest := TV.tvleiimage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(Handles.Dest, 0, 0, 352, 16, Handles.Source, 0, 0, SRCCOPY);
  GFX.DrawBitmapText(TV.tvleiimage, 10, 0, 0, Bounds.Regions[6].MaxX - Bounds.Regions[6].MinX,
    0, TextAlignCenter, PSharedMonitorHeader(MAP.NewsTitleTextPtr)^);
  TV.tvleiimage.Refresh;
  if MAP.NewsMonitorCloseRequested = 0 then
    DrawNewsEntry(MAP.SelectedNewsIndex);
  MAP.NewsMonitorInputReady := 1;
end;

{ ADDRESS: MAIN 0x00091b3e }
procedure UpdateNewsMonitorPlayback;
type
  TNewsVolumeWords = packed record Low, High: Word; end;
var
  Handles: TSharedMonitorHandles absolute MAP.NewsCanvasHandleBytes;
  Sprite: Graphics.TBitmap absolute MAP.NewsAnimationBitmap;
  NewsVolumeWords: TNewsVolumeWords absolute MAP.NewsVolume;
begin
  if MAP.NewsAutoPlaybackActive = 1 then
  begin
    if (WinProcs.GetTickCount - MAP.NewsPlaybackStartTick >= 3000) and (MAP.NewsSpeechStartStateBytes[0] = 0) then
      if MediaNames^[Queue^[MAP.SelectedNewsIndex].Kind].Sound <> 'kein' then
      begin
        if MAP.NewsSpeechOpen = 1 then
        begin
          DeactivateWaveMixer;
          ApplyNewsVolume(NewsVolumeWords.High, NewsVolumeWords.Low);
          TV.MediaPlayer2.Play;
        end;
        MAP.NewsSpeechStartStateBytes[0] := 1;
        MAP.NewsSpeechStartStateBytes[1] := 0;
      end;
{$IFDEF HD}
    Handles.Back := LogicalCanvas(TV.tvimage).Handle;
{$ELSE}
    Handles.Back := TV.tvimage.Canvas.Handle;
{$ENDIF}
    Playback.SpriteCanvasHandle := Sprite.Canvas.Handle;
    if MAP.NewsSpeechOpen = 1 then
      if MAP.NewsSpeechStartStateBytes[0] <> 0 then
        if TV.MediaPlayer2.Length <> TV.MediaPlayer2.Position then
        begin
          WinProcs.BitBlt(Handles.Back, 242, 117, 40, 16, Playback.SpriteCanvasHandle, Random(5) * 40, 0, SRCCOPY);
          WinProcs.BitBlt(Handles.Back, 243, 91, 40, 20, Playback.SpriteCanvasHandle, 0, 16, SRCCOPY);
          if Random(20) = 1 then
            WinProcs.BitBlt(Handles.Back, 243, 91, 40, 20, Playback.SpriteCanvasHandle, (Random(3) + 1) * 40, 16, SRCCOPY);
          TV.tvimage.Refresh;
        end
        else
        begin
          WinProcs.BitBlt(Handles.Back, 242, 117, 40, 16, Playback.SpriteCanvasHandle, 0, 0, SRCCOPY);
          WinProcs.BitBlt(Handles.Back, 243, 91, 40, 20, Playback.SpriteCanvasHandle, 0, 16, SRCCOPY);
          TV.tvimage.Refresh;
        end
      else
      begin
        WinProcs.BitBlt(Handles.Back, 242, 117, 40, 16, Playback.SpriteCanvasHandle, 0, 0, SRCCOPY);
        WinProcs.BitBlt(Handles.Back, 243, 91, 40, 20, Playback.SpriteCanvasHandle, 0, 16, SRCCOPY);
        TV.tvimage.Refresh;
      end
    else
    begin
      WinProcs.BitBlt(Handles.Back, 242, 117, 40, 16, Playback.SpriteCanvasHandle, 0, 0, SRCCOPY);
      WinProcs.BitBlt(Handles.Back, 243, 91, 40, 20, Playback.SpriteCanvasHandle, 0, 16, SRCCOPY);
      TV.tvimage.Refresh;
    end;
    if MAP.NewsSpeechOpen = 1 then
    begin
      if TV.MediaPlayer2.Length = TV.MediaPlayer2.Position then
      begin
        if MediaNames^[Queue^[MAP.SelectedNewsIndex].Kind].Video <> 'kein' then
        begin
          if Playback.Phase = 0 then
            PlayMonitorVideo(MediaNames^[Queue^[MAP.SelectedNewsIndex].Kind].Video);
          { kept: the inner test repeats "NewsVideoPlaying = 1"; dropping it changes the generated code. }
          if (Playback.Phase <> 2) and (Playback.Phase <> 3) and (MAP.NewsVideoPlaying = 1) then
{$IFDEF FILM_END_CHECK}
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
      if MediaNames^[Queue^[MAP.SelectedNewsIndex].Kind].Video <> 'kein' then
      begin
        if Playback.Phase = 0 then
          PlayMonitorVideo(MediaNames^[Queue^[MAP.SelectedNewsIndex].Kind].Video);
        { kept: the inner test repeats "NewsVideoPlaying = 1"; dropping it changes the generated code. }
        if (Playback.Phase <> 2) and (Playback.Phase <> 3) and (MAP.NewsVideoPlaying = 1) then
{$IFDEF FILM_END_CHECK}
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

{ ADDRESS: MAIN 0x00091ffd }
procedure LoadNewsMonitorResources;
var
  UnusedFrameBytes: array[0..127] of Byte;
  EntryIndex, TemplateIndex: Word;
  Line: string;
  DataFile: Text;
  ScreenHeight: SmallInt absolute MAP.DisplayHeight;
  ScreenWidth: SmallInt absolute MAP.DisplayWidth;
  Templates: array[0..2] of PSharedMonitorTemplateTable absolute MAP.NewsTemplateTablePtrs;
  MonitorBackground: Graphics.TBitmap absolute MAP.NewsWindowBackgroundBitmap;
  PresenterAnimation: Graphics.TBitmap absolute MAP.NewsAnimationBitmap;
  MonitorButtonStrip: Graphics.TBitmap absolute MAP.NewsButtonStripBitmap;
  MonitorTitleBackground: Graphics.TBitmap absolute MAP.NewsTitleBackgroundBitmap;
begin
  {$I-}
  for EntryIndex := 0 to 2 do GetMem(Templates[EntryIndex], SizeOf(TSharedMonitorTemplateTable));
  GetMem(MAP.NewsTitleTextPtr, SizeOf(TSharedMonitorHeader));
  Assign(DataFile, PShortString(@MAP.TextFilesDirectory)^ + 'nachrich.txt');
  Reset(DataFile);
  ReadLn(DataFile, Line);
  PSharedMonitorHeader(MAP.NewsTitleTextPtr)^ := Line;
  for EntryIndex := 0 to 89 do
    for TemplateIndex := 0 to 2 do
    begin
      ReadLn(DataFile, Line);
      Templates[TemplateIndex]^[EntryIndex] := Line;
    end;
  Close(DataFile);
  GetMem(MAP.NewsMediaNamesPtr, SizeOf(TSharedMonitorMediaNames));
  GetMem(MAP.NewsQueuePtr, SizeOf(TNewsQueueStorage));
  Assign(DataFile, MAP.GameDataDirectory + 'filename.dat');
  Reset(DataFile);
  for EntryIndex := 0 to 89 do
  begin
    ReadLn(DataFile, Line);
{$IFDEF HD_WIN32}
    { DOS ignored the blanks before some extensions; Win32 looks for them. }
    while Pos(' .', Line) > 0 do Delete(Line, Pos(' .', Line), 1);
{$ENDIF}
    PSharedMonitorMediaNames(MAP.NewsMediaNamesPtr)^[EntryIndex].Image := Line;
  end;
  Close(DataFile);
  Assign(DataFile, MAP.GameDataDirectory + 'filmname.dat');
  Reset(DataFile);
  for EntryIndex := 0 to 89 do
  begin
    ReadLn(DataFile, Line);
    PSharedMonitorMediaNames(MAP.NewsMediaNamesPtr)^[EntryIndex].Video := Line;
  end;
  Close(DataFile);
  Assign(DataFile, MAP.GameDataDirectory + 'sounname.dat');
  Reset(DataFile);
  for EntryIndex := 0 to 89 do
  begin
    ReadLn(DataFile, Line);
    PSharedMonitorMediaNames(MAP.NewsMediaNamesPtr)^[EntryIndex].Sound := Line;
  end;
  Close(DataFile);
  for EntryIndex := 0 to 25 do
  begin
    PNewsQueueStorage(MAP.NewsQueuePtr)^[EntryIndex].Stamp := -1;
    PNewsQueueStorage(MAP.NewsQueuePtr)^[EntryIndex].FirstNameIndex := 0;
    PNewsQueueStorage(MAP.NewsQueuePtr)^[EntryIndex].SecondNameIndex := 0;
    PNewsQueueStorage(MAP.NewsQueuePtr)^[EntryIndex].FirstAmount := 0;
    PNewsQueueStorage(MAP.NewsQueuePtr)^[EntryIndex].SecondAmount := 0;
    PNewsQueueStorage(MAP.NewsQueuePtr)^[EntryIndex].TemplateCode := 0;
    PNewsQueueStorage(MAP.NewsQueuePtr)^[EntryIndex].Kind := 0;
    PNewsQueueStorage(MAP.NewsQueuePtr)^[EntryIndex].DateText := 'kein Datum';
  end;
  MAP.NewsWindowTop := (ScreenHeight - 334) div 2;
  MAP.NewsWindowLeft := (ScreenWidth - 352) div 2;
  MAP.NewsQueueEmptyFlag := 1;
  MAP.NewsMonitorInputReady := 1;
  MAP.NewsMonitorCloseRequested := 0;
  MAP.LatestNewsSlotIndex := 0;
  MAP.SelectedNewsIndex := 0;
  MonitorBackground := Graphics.TBitmap.Create;
  MonitorBackground.LoadFromFile(MAP.BitmapDirectory + 'tvbild.BMP');
  PresenterAnimation := Graphics.TBitmap.Create;
  PresenterAnimation.LoadFromFile(MAP.BitmapDirectory + 'tvanim.BMP');
  MonitorButtonStrip := Graphics.TBitmap.Create;
  MonitorButtonStrip.LoadFromFile(MAP.BitmapDirectory + 'tvknopf.BMP');
  MonitorTitleBackground := Graphics.TBitmap.Create;
  MonitorTitleBackground.LoadFromFile(MAP.BitmapDirectory + 'tvleis.BMP');
  {$I+}
end;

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
  TObject(MAP.NewsWindowBackgroundBitmap).Free;
  TObject(MAP.NewsTitleBackgroundBitmap).Free;
  TObject(MAP.NewsButtonStripBitmap).Free;
  TObject(MAP.NewsAnimationBitmap).Free;
end;

{ ADDRESS: MAIN 0x00092524 }
procedure WriteNewsMonitorState(var StateFile: file);
begin
  {$I-}
  BlockWrite(StateFile, MAP.LatestNewsSlotIndex, 2);
  BlockWrite(StateFile, MAP.NewsQueueEmptyFlag, 1);
  BlockWrite(StateFile, MAP.SelectedNewsIndex, 2);
  BlockWrite(StateFile, PNewsQueueStorage(MAP.NewsQueuePtr)^, SizeOf(TNewsQueueStorage));
  { Four bytes: NewsWindowLeft then NewsWindowTop. }
{$IFDEF HD_WIN32}
  BlockWrite(StateFile, MAP.NewsWindowLeft, 2);
  BlockWrite(StateFile, MAP.NewsWindowTop, 2);
{$ELSE}
  BlockWrite(StateFile, MAP.NewsWindowLeft, 4);
{$ENDIF}
  BlockWrite(StateFile, MAP.NewsCenterOnEvent, 1);
  BlockWrite(StateFile, MAP.NewsPressedRegionStorage[0], 1);
  BlockWrite(StateFile, MAP.NewsMonitorCloseRequested, 1);
  BlockWrite(StateFile, MAP.NewsMonitorInputReady, 1);
  {$I+}
end;

{ ADDRESS: MAIN 0x000925ea }
procedure ReadNewsMonitorState(var StateFile: file);
begin
  {$I-}
  BlockRead(StateFile, MAP.LatestNewsSlotIndex, 2);
  BlockRead(StateFile, MAP.NewsQueueEmptyFlag, 1);
  BlockRead(StateFile, MAP.SelectedNewsIndex, 2);
  BlockRead(StateFile, PNewsQueueStorage(MAP.NewsQueuePtr)^, SizeOf(TNewsQueueStorage));
  { Four bytes: NewsWindowLeft then NewsWindowTop. }
{$IFDEF HD_WIN32}
  BlockRead(StateFile, MAP.NewsWindowLeft, 2);
  BlockRead(StateFile, MAP.NewsWindowTop, 2);
{$ELSE}
  BlockRead(StateFile, MAP.NewsWindowLeft, 4);
{$ENDIF}
  BlockRead(StateFile, MAP.NewsCenterOnEvent, 1);
  BlockRead(StateFile, MAP.NewsPressedRegionStorage[0], 1);
  BlockRead(StateFile, MAP.NewsMonitorCloseRequested, 1);
  BlockRead(StateFile, MAP.NewsMonitorInputReady, 1);
  {$I+}
end;

{ ADDRESS: MAIN 0x000926b0 }
procedure TFernseher.FormShow(Sender: TObject);
begin
end;

{ ADDRESS: MAIN 0x000926f6 }
procedure TFernseher.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);

{$F-}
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
          Playback.Phase := 3;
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
          Playback.Phase := 3;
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
            SCHIRM.RecenterMainMapViewport(Queue^[MAP.SelectedNewsIndex].PreviousViewportX,
              Queue^[MAP.SelectedNewsIndex].PreviousViewportY, @SCHIRM.TMainWindowStateView(MAP.MainScreenFormPtr^));
            SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Refresh;
            PlaySoundEffect(SoundButtonMid);
          end
          else
          begin
            MAP.NewsCenterOnEvent := 1;
            DrawNewsEntry(MAP.SelectedNewsIndex);
            SCHIRM.RecenterMainMapViewport(Queue^[MAP.SelectedNewsIndex].EventX, Queue^[MAP.SelectedNewsIndex].EventY,
              @SCHIRM.TMainWindowStateView(MAP.MainScreenFormPtr^));
            SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild.Refresh;
            PlaySoundEffect(SoundButtonMid);
          end;
        end;
    end;
  end
  else if Shift = [ssAlt] then
    if Key = VK_F4 then
    begin
      Key := 255;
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
      Height := 16{$IFDEF HD} * UIScale{$ENDIF};
    end;
    TitleCollapsed := Byte(ssDouble in Shift);
  end
  else
    HandleMonitorTitleMouseDown(X, Y);
end;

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

{ ADDRESS: MAIN 0x00092955 }
procedure TFernseher.tvleiimageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if TitleDragging <> 0 then
    if ssLeft in Shift then
    begin
      WinProcs.GetCursorPos(TitleDragCursor);
      Left := Integer(MinInt32(LongInt(Integer(MAP.DisplayWidth) - Width),
        MaxInt32(0, LongInt(TitleDragCursor.X - TitleDragAnchor.X))));
      Top := Integer(MinInt32(LongInt(Integer(MAP.DisplayHeight) - Height),
        MaxInt32(0, LongInt(TitleDragCursor.Y - TitleDragAnchor.Y))));
    end;
end;

{ ADDRESS: MAIN 0x000929e2 }
procedure TFernseher.FormHide(Sender: TObject);
begin
  if MAP.NewsVideoPlaying <> 0 then StopMonitorVideo;
  ActivateWaveMixer;
  SetWaveOutputVolume(MAP.WaveEffectsVolume);
end;

{ ADDRESS: MAIN 0x00092a05 }
procedure InitializeSessionOptions;
begin
  STATEIO.InitializeGameOptions;
  {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.ResetSessionFlags;
  ANIM.ClearMissHolidayActorSpawned;
end;

{$IFDEF MULTIPLAYER}
procedure CheckSaveName(const FileName: AnsiString);
begin
  if (CompareText(ExtractFileExt(FileName), '.lan') <> 0) or (Length(ExpandFileName(FileName)) > 255) then
    raise EInOutError.Create('Use a .lan filename with a path no longer than 255 characters.');
end;

{$ENDIF}

{$IFDEF HD_WIN32}
procedure OpenSaveRead(var StateFile: file; const FileName: {$IFDEF MULTIPLAYER}AnsiString{$ELSE}string{$ENDIF});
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

{$IFDEF MULTIPLAYER}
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
  Result := ExpandFileName(MAP.MapScenarioSoundPaths.MapDirectory);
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

{$IFDEF MULTIPLAYER}
procedure LoadSavedGame(FileName: AnsiString; ForLan: Boolean);
{$ELSE}
{ ADDRESS: MAIN 0x00092a19 }
procedure LoadSavedGame(FileName: string);
{$ENDIF}
var
  StateFile: file;
  Header: array[0..255] of Byte;
{$IFDEF MULTIPLAYER}
  Turn: TLanSavedTurn;
{$ENDIF}
begin
{$IFDEF MULTIPLAYER}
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
{$IFDEF HD_WIN32}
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
{$IFDEF MULTIPLAYER}
  end;
  try
{$ENDIF}
  STATEIO.ReadCoreGameState(StateFile);
  SCHLUSS.ReadRegionState(StateFile);
  {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.ReadEconomyAndWindowStates(StateFile);
  ABRECHNE.ReadAccountingStateFromFile(StateFile);
  ANIM.ReadAnimationState(StateFile);
  AUKTION.ReadAuctionState(StateFile);
  BAUMENU.ReadBuildMenuState(StateFile, BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
  {$IFDEF ENGLISH}MAPTOOLS{$ELSE}SABOTAGE{$ENDIF}.ReadStateHook(StateFile);
  {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.ReadModeButtonStates(StateFile);
  BAUEN.ReadBuildState(StateFile);
  DARSTELL.ReadRenderState(StateFile);
  DATMENU.ReadStateHook(StateFile);
  {$IFDEF ENGLISH}TIMEEVNT{$ELSE}DATEN{$ENDIF}.ReadTimedEventsState(StateFile);
  GELDMENU.ReadFinanceWindowState(StateFile, GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
  GFX.ReadGameCalendar(StateFile);
  BAUMENU.ReadCursorState(StateFile);
  {$IFDEF ENGLISH}MIDIPLAY{$ELSE}BAUMENU{$ENDIF}.ReadStateHook(StateFile);
  ReadNewsMonitorState(StateFile);
  {$IFDEF ENGLISH}SESSION{$ELSE}BACKGROU{$ENDIF}.ReadStateHook(StateFile);
  SCHIRM.ReadMainWindowState(StateFile, SCHIRM.PMainWindowStateView(MAP.MainScreenFormPtr)^);
  {$IFDEF ENGLISH}WAVEFX{$ELSE}SOUND{$ENDIF}.ReadStateHook(StateFile);
  WORLDOBJ.ReadFinanceAndStatisticsState(StateFile);
  UBERMENU.ReadConstructionDragState(StateFile);
  {$IFDEF ENGLISH}COMMONTX{$ELSE}ENDE{$ENDIF}.ReadStateHook(StateFile);
  UEMAP2.ReadOverviewWindowState(StateFile, POverviewWindowView(MAP.OverviewMapFormPtr)^);
  SOUND.ReadSabotageAndBuildingEventState(StateFile);
{$IFDEF MULTIPLAYER}
    if ForLan then
    begin
      {$I+}
      if IOResult <> 0 then raise EInOutError.Create('Could not read the LAN game state.');
      GELDMENU.ReadLanFinanceAccounts(StateFile);
      BlockRead(StateFile, Turn, SizeOf(Turn));
      ActiveCompany := 1;
      LanCoop := Turn.Mode = SavedCoop;
      LanOutcome := Turn.Outcome;
      GELDMENU.SelectLanFinanceCompany;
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

{$IFDEF MULTIPLAYER}
procedure WriteGameSave(FileName: AnsiString; ForLan: Boolean);
{$ELSE}
{ ADDRESS: MAIN 0x00092bae }
procedure SaveGameToFile(FileName: string);
{$ENDIF}
var
  StateFile: file;
{$IFDEF MULTIPLAYER}
  Turn: TLanSavedTurn;
{$ENDIF}
begin
  {$I-}
  Assign(StateFile, FileName);
{$IFDEF MULTIPLAYER}
  if ForLan then
  begin
    {$I+}
    Rewrite(StateFile, 1);
  end;
  {$I-}
  try
    if ForLan then BlockWrite(StateFile, LanSaveTag, SizeOf(LanSaveTag))
    else
    begin
{$ENDIF}
  Rewrite(StateFile, 1);
  BlockWrite(StateFile, DATEN.GameSaveVersionBytes, 6);
{$IFDEF MULTIPLAYER}
    end;
{$ENDIF}
  STATEIO.WriteCoreGameState(StateFile);
  SCHLUSS.WriteRegionState(StateFile);
  {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.WriteEconomyAndWindowStates(StateFile);
  ABRECHNE.WriteAccountingStateToFile(StateFile);
  ANIM.WriteAnimationState(StateFile);
  AUKTION.WriteAuctionState(StateFile);
  BAUMENU.WriteBuildMenuState(StateFile, BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
  {$IFDEF ENGLISH}MAPTOOLS{$ELSE}SABOTAGE{$ENDIF}.WriteStateHook(StateFile);
  {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.WriteModeButtonStates(StateFile);
  BAUEN.WriteBuildState(StateFile);
  DARSTELL.WriteRenderState(StateFile);
  DATMENU.WriteStateHook(StateFile);
{$IFDEF MULTIPLAYER}
  if not ForLan then
  begin
{$ENDIF}
  Close(StateFile);
  Reset(StateFile, 1);
  Seek(StateFile, FileSize(StateFile));
{$IFDEF MULTIPLAYER}
  end;
{$ENDIF}
  {$IFDEF ENGLISH}TIMEEVNT{$ELSE}DATEN{$ENDIF}.WriteTimedEventsState(StateFile);
  GELDMENU.WriteFinanceWindowState(StateFile, GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
  GFX.WriteGameCalendar(StateFile);
  BAUMENU.WriteCursorState(StateFile);
  {$IFDEF ENGLISH}MIDIPLAY{$ELSE}BAUMENU{$ENDIF}.WriteStateHook(StateFile);
  WriteNewsMonitorState(StateFile);
  {$IFDEF ENGLISH}SESSION{$ELSE}BACKGROU{$ENDIF}.WriteStateHook(StateFile);
  SCHIRM.WriteMainWindowState(StateFile, SCHIRM.PMainWindowStateView(MAP.MainScreenFormPtr)^);
  {$IFDEF ENGLISH}WAVEFX{$ELSE}SOUND{$ENDIF}.WriteStateHook(StateFile);
  WORLDOBJ.WriteFinanceAndStatisticsState(StateFile);
  UBERMENU.WriteConstructionDragState(StateFile);
  {$IFDEF ENGLISH}COMMONTX{$ELSE}ENDE{$ENDIF}.WriteStateHook(StateFile);
  UEMAP2.WriteOverviewWindowState(StateFile, POverviewWindowView(MAP.OverviewMapFormPtr)^);
  SOUND.WriteSabotageAndBuildingEventState(StateFile);
{$IFDEF MULTIPLAYER}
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

{$IFDEF MULTIPLAYER}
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
    else ReplaceSave(MAP.MapScenarioSoundPaths.MapDirectory + 'Autosave.map', False);
  except
    on Exception do
    begin
      if MAP.LocaleMode = 0 then GFX.DrawStatusText('Autosave misslungen')
      else GFX.DrawStatusText('Autosave failed');
      DATEN.StatusMessageTicks := 30;
    end;
  end;
end;
{$ENDIF}

{ ADDRESS: MAIN 0x00092d72 }
procedure SaveTerrainMapToFile(FileName: string);
type
  TMonitorMapHeader = packed array[0..255] of Byte;
  TMonitorMapHeaders = packed record
    Prefix: array[0..469] of Byte;
    BeforeMap, AfterMap: TMonitorMapHeader;
  end;
var
  StateFile: file;
  { Logical $2e00..$31d6 spans adjacent DATAVAL chunks; no second storage. }
  Headers: TMonitorMapHeaders absolute SCHLUSS.Data2E00;
begin
  {$I-}
  Assign(StateFile, FileName);
  Rewrite(StateFile, 1);
  BlockWrite(StateFile, Headers.BeforeMap, SizeOf(TMonitorMapHeader));
  STATEIO.WriteTerrainSnapshot(StateFile);
  BlockWrite(StateFile, Headers.AfterMap, SizeOf(TMonitorMapHeader));
  Close(StateFile);
  {$I+}
end;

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
{$IFDEF ENGLISH}
{$IFDEF HD_WIN32}
  if MAP.GermanRetailMedia then
  begin
  Assign(DataFile, MAP.GameDataDirectory + 'Hausprei.dat');
  end
  else
  begin
{$ENDIF}
  Assign(DataFile, MAP.UpgradeDirectoryPath + 'Hausprei.dat');
{$IFDEF HD_WIN32}
  end;
{$ENDIF}
{$ELSE}
  Assign(DataFile, MAP.GameDataDirectory + 'Hausprei.dat');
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

{ ADDRESS: MAIN 0x0009358f }
procedure LoadBuildingNames;
var
  NameIndex: Integer;
  DataFile: Text;
  DataLine: string;
  Done: Boolean;
begin
  {$I-}
  Assign(DataFile, PShortString(@MAP.TextFilesDirectory)^ + 'HausName.txt');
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

{ ADDRESS: MAIN 0x000936b2 }
procedure LoadBuildingCategoryNames;
var
  CategoryIndex: Integer;
  DataFile: Text;
  DataLine: string;
begin
  {$I-}
  Assign(DataFile, PShortString(@MAP.TextFilesDirectory)^ + 'Auswahl.txt');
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

{ ADDRESS: MAIN 0x0009375e }
procedure LoadSabotageText;
var
  DataFile: Text;
  DataLine: string;
begin
  {$I-}
  Assign(DataFile, PShortString(@MAP.TextFilesDirectory)^ + 'Sabotext.txt');
  Reset(DataFile);
  ReadLn(DataFile, DataLine);
  ReadLn(DataFile, DataLine);
  PShortString(MAP.SharedTextPointers.SabotageHeadingPtr)^ := DataLine;
  ReadLn(DataFile, DataLine);
  ReadLn(DataFile, DataLine);
  PShortString(MAP.SharedTextPointers.SabotageCancelPtr)^ := DataLine;
  ReadLn(DataFile, DataLine);
  ReadLn(DataFile, DataLine);
  PShortString(MAP.SharedTextPointers.SabotageApplyPtr)^ := DataLine;
  Close(DataFile);
  {$I+}
end;

{ ADDRESS: MAIN 0x0009387c }
procedure LoadErrorMessages;
var
  MessageIndex: Integer;
  DataFile: Text;
  DataLine: string;
  Lines: GFX.PStatusMessageTable absolute MAP.StatusMessagesPtr;
begin
  {$I-}
  Assign(DataFile, PShortString(@MAP.TextFilesDirectory)^ + 'Fehler.txt');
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
