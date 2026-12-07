unit Monitor;
{ Pascal reconstruction of German code segment 9 (16016 bytes).
  Role: form TFernseher (component count 5).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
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
  TSharedMonitorPlane = array[0..89] of string;
  PSharedMonitorPlane = ^TSharedMonitorPlane;
  TNewsQueueEntry = packed record
    Stamp: LongInt; FirstNameIndex, SecondNameIndex: Word; FirstAmount, SecondAmount: LongInt;
    TemplateCode: Integer; Kind: Word; DateText: string;
    case Boolean of
      False: (EventPoint, PreviousViewportOrigin: LongInt);
      True: (EventX, EventY, PreviousViewportX, PreviousViewportY: Word);
  end;
  TSharedNewsPlayback = packed record SpriteCanvasHandle: Word; Phase: LongInt; end;
  TSharedMonitorHandles = packed record Source, Dest, Back: Word; end;
  TSharedMonitorBounds = packed record AMin, BMin, AMax, BMax: Integer; end;
  TSharedMonitorControlBounds = packed record
    Pad: array[0..81] of Byte;
    Rows: array[0..6] of TSharedMonitorBounds;
  end;
  { Shared 9:0x0A54 / 9:0x1FFD record, 0x11c = 20 + 256 + 8 = 284 bytes.
    Ten Words at 0x00..0x12, $FFFF empty at 0x00/0x02, a short string at
    0x14..0x113 and position values at 0x114..0x11b. Callers initialize it.
    1FFD clears the header and FillChars the 255-byte field. It never reads
    the array: es:[di + ...] stores and four es:[di] VMT reads through
    0x6650, 0x666c, 0x6666 and 0x6658 bypass 0x663a.
    0A54 tail writes: rel 0x1a0, 0x1a5, 0x1cd, 0x1d2, 0x2e8, 0x2ed, 0x304, 0x309.
    Reads: rel 0x18b, 0x190, 0x1b8, 0x1bd, 0x344, 0x355, 0x469, 0x47a,
    0x58e, 0x59f, 0x6b3, 0x6c4. Each sees native loader zero or a prior
    0A54 store. Neither body touches the final string byte at 0x113.
    1FFD must clear the header before 0A54 tests 0x00/0x02 for $FFFF at
    rel 0x1e/0x25. Its sole caller is GFX 6:0x36E5. The 46 0A54 sites are
    in DATEN, AUKTION and SOUND. }
  TNewsQueueStorage = array[0..25] of TNewsQueueEntry;
  PNewsQueueStorage = ^TNewsQueueStorage;
  TTVDragStateView = packed record
    UnknownPrefix: array[0..29] of Byte;
    WindowLeft, WindowTop, WindowWidth, WindowHeight: Integer;
    UnknownControlFields: array[0..361] of Byte;
    Dragging: Byte;
    Anchor, Cursor: TPoint;
    ExpandedHeight: Integer;
    Collapsed: Byte;
  end;
  PTVDragStateView = ^TTVDragStateView;

procedure CloseNewsMonitor;
procedure QueueNewsMessage(MessageKind, FirstNameIndex, SecondNameIndex: Word; FirstAmount, SecondAmount, EventPosition:
  LongInt; CenterOnEvent: Boolean);
procedure ShowNewsEntry(Index: Word);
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
procedure LoadSavedGame(FileName: string);
procedure SaveGameToFile(FileName: string);
procedure SaveTerrainMapToFile(FileName: string);
procedure LoadBuildingPositions;
procedure LoadBuildingNumbers;
procedure LoadGroupPositions;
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
  UnresolvedMonitorSpanFirstWord: Word;
  Pad3D96: array[0..5] of Byte;
  UnresolvedMonitorSpanLastWord: Word;

type
  TFernseher = class(TForm)
    tvimage: TImage;
    tvleiimage: TImage;
    MediaPlayer1: TMediaPlayer;
    Panel1: TPanel;
    MediaPlayer2: TMediaPlayer;
  private
    { shortcut: opaque private storage; name fields as accesses are recovered. }
    UnrecoveredState: array[0..11] of Byte;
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
uses WINPROCS, STATEIO, SESSION, DUMMY, HELP, ABRECHNE, BACKGROU, DATEN, MIDIPLAY, COMMONTX,
  BAUMENU, MAPTOOLS, SCHIRM, ENDE, TIMEEVNT, AUKTION, WASNUN, PAUSE, SABOTAGE, GFX, INFOBOXU,
  DATMENU, KOMPASS, DARSTELL, LADEN, WAVEFX, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, ANIM,
  OBJEKT, SOUND, BAUEN, MAP, UEMAP2, UIBASE;
{$ELSE}
uses WinProcs, STATEIO, BACKGROU, DUMMY, ABRECHNE, DATEN, BAUMENU, SCHIRM, ENDE, AUKTION, SABOTAGE,
  GFX, INFOBOXU, DATMENU, KOMPASS, DARSTELL, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ,
  UBERMENU, WASNUN, PAUSE, HELP, ANIM, OBJEKT, SOUND, BAUEN, MAP, UEMAP2, UIBASE;
{$ENDIF}

{$F-}
{ ADDRESS: MAIN 0x000901bd }
procedure PlayMonitorVideo(FileName: string);
type
  TNewsPlaybackView = TSharedNewsPlayback;
  PShortString = ^string;
var
  SavedTimer, SavedEnabled: Boolean;
  TV: TFernseher absolute MAP.MonitorFormPtr;
  Main: THauptschirm absolute MAP.MainScreenFormPtr;
  Other: TForm absolute MAP.InfoBoxFormPtr;
  App: TApplication absolute Forms.Application;
  Playback: TNewsPlaybackView absolute MAP.NewsPlaybackStateBytes;
begin
  if TV.Visible then
  begin

{$IFDEF ENGLISH}
WAVEFX.DeactivateWaveMixer
{$ELSE}
SOUND.DeactivateWaveMixer
{$ENDIF}
;
    SavedTimer := Main.AnimationsTimer.Enabled;
    Main.AnimationsTimer.Enabled := False;
    SavedEnabled := Main.Enabled;
    Main.Enabled := True;
    Main.SetFocus;
    Main.Enabled := SavedEnabled;
    App.ProcessMessages;
    Playback.Phase := 1;
    TV.Panel1.Height := 0;
    TV.Panel1.Show;
    Other.SetFocus;
    TV.Panel1.Left := 9;
    TV.Panel1.Top := 25;
    TV.Panel1.Width := 332;
    MAP.NewsVideoPlaying := 1;
    TV.MediaPlayer1.FileName := PShortString(@MAP.MovieDirectoryView.Directory)^ + FileName;
    TV.MediaPlayer1.Open;
    TV.MediaPlayer1.Play;
    App.ProcessMessages;
    TV.Panel1.Height := 256;
    Main.AnimationsTimer.Enabled := SavedTimer;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x0009034f }
procedure StopMonitorVideo;
type
  TNewsPlaybackView = TSharedNewsPlayback;
var
  Playback: TNewsPlaybackView absolute MAP.NewsPlaybackStateBytes;
  TV: TFernseher absolute MAP.MonitorFormPtr;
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
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000903c5 }
function FormatNewsMessage(Index: Word): string;
type
  PShortString = ^string;
  TMonitorUnused = packed record
    Pad0: array[0..3] of Byte;
    UnusedFirstWord: Word;
    Pad6: array[0..1] of Byte;
    UnusedSecondWord: Word;
    PadA: array[0..2] of Byte;
    UnusedTrailingByte: Byte;
    PadE: array[0..1] of Byte;
  end;
var
  FormattedMessage: string;
  TemplateCharIndex: Integer;
  Unused: TMonitorUnused;
  Queue: PNewsQueueStorage absolute MAP.NewsQueuePtr;
  Texts: array[0..2] of PSharedMonitorPlane absolute MAP.NewsTemplateTablePtrs;
begin
  TemplateCharIndex := 1;
  Unused.UnusedTrailingByte := 0;
  FormattedMessage := '';
  Unused.UnusedSecondWord := 0;
  Unused.UnusedFirstWord := 0;
  repeat
    case Texts[Queue^[Index].TemplateCode mod 3]^[Queue^[Index].TemplateCode div 3][TemplateCharIndex] of
      '&':
        begin
          Inc(TemplateCharIndex);
          case Texts[Queue^[Index].TemplateCode mod 3]^[Queue^[Index].TemplateCode div 3][TemplateCharIndex] of
            '1': begin
              FormattedMessage := FormattedMessage + DATEN.TileOwnerDisplayNames[Queue^[Index].FirstNameIndex];
              Inc(TemplateCharIndex);
            end;
            '2': begin
              FormattedMessage := FormattedMessage + DATEN.TileOwnerDisplayNames[Queue^[Index].SecondNameIndex];
              Inc(TemplateCharIndex);
            end;
          end;
          FormattedMessage := FormattedMessage + ' ';
        end;
      '}':
        begin
          Inc(TemplateCharIndex);
          case Texts[Queue^[Index].TemplateCode mod 3]^[Queue^[Index].TemplateCode div 3][TemplateCharIndex] of
            '1': begin FormattedMessage := FormattedMessage + GFX.FormatScaledInteger(Queue^[Index].FirstAmount);
              Inc(TemplateCharIndex); end;
            '2': begin FormattedMessage := FormattedMessage + GFX.FormatScaledInteger(Queue^[Index].SecondAmount);
              Inc(TemplateCharIndex); end;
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
      FormattedMessage := FormattedMessage + Texts[Queue^[Index].TemplateCode mod 3]^[Queue^[Index].TemplateCode div 3][
        TemplateCharIndex];
    end;
    Inc(TemplateCharIndex);
  until Texts[Queue^[Index].TemplateCode mod 3]^[Queue^[Index].TemplateCode div 3][TemplateCharIndex] = '*';
  FormatNewsMessage := FormattedMessage;
end;
{$F+}

{ ADDRESS: MAIN 0x0009077a }
procedure CloseNewsMonitor;
var
  TV: TFernseher absolute MAP.MonitorFormPtr;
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

{$IFDEF ENGLISH}
SESSION.DeactivateModeButton
{$ELSE}
DATEN.DeactivateModeButton
{$ENDIF}
(3);
    if MAP.NewsVideoPlaying <> 0 then
      StopMonitorVideo;
    if MAP.NewsSpeechOpen = 1 then
    begin
      TV.MediaPlayer2.Close;

{$IFDEF ENGLISH}
WAVEFX.ActivateWaveMixer
{$ELSE}
SOUND.ActivateWaveMixer
{$ENDIF}
;

{$IFDEF ENGLISH}
WAVEFX.SetWaveOutputVolume
{$ELSE}
SOUND.SetWaveOutputVolume
{$ENDIF}
(MAP.WaveEffectsVolume);
      MAP.NewsSpeechOpen := 0;
    end;
    TV.Hide;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(14);
    Main.Show;
  end;
  DATEN.NewsAudioAndPauseFlags[1] := 0;
  if DATEN.GameFeatureFlags[1] <> 0 then
  begin

{$IFDEF ENGLISH}
WAVEFX.ActivateWaveMixer
{$ELSE}
SOUND.ActivateWaveMixer
{$ENDIF}
;

{$IFDEF ENGLISH}
WAVEFX.SetWaveOutputVolume
{$ELSE}
SOUND.SetWaveOutputVolume
{$ENDIF}
(MAP.WaveEffectsVolume);
  end;
end;

{$F-}
{ ADDRESS: MAIN 0x0009087f }
procedure DrawNewsEntry(Index: Word);
type
  TMonitorHandles = TSharedMonitorHandles;
  TMonitorMarkerPos = TSharedMonitorControlBounds;
var
  TV: TFernseher absolute MAP.MonitorFormPtr;
  Back: Graphics.TBitmap absolute MAP.NewsWindowBackgroundBitmap;
  Photo: Graphics.TBitmap absolute MAP.NewsEntryPhotoPtrStorage;
  Marker: Graphics.TBitmap absolute MAP.NewsButtonStripBitmap;
  Handles: TMonitorHandles absolute MAP.NewsCanvasHandleBytes;
  MarkerHandle: Word absolute MAP.NewsButtonStripCanvasHandleStorage;
  MarkerPos: TMonitorMarkerPos absolute KOMPASS.Data1A00_0000;
  Queue: PNewsQueueStorage absolute MAP.NewsQueuePtr;
  Names: PSharedMonitorMediaNames absolute MAP.NewsMediaNamesPtr;
begin
  MAP.NewsQueueEmptyFlag := 0;
  Handles.Back := Back.Canvas.Handle;
  Handles.Dest := TV.tvimage.Canvas.Handle;
  WinProcs.BitBlt(Handles.Dest, 0, 0, 352, 319, Handles.Back, 0, 0, SRCCOPY);
  Photo := Graphics.TBitmap.Create;
  Photo.LoadFromFile(MAP.BitmapDirectory + Names^[Queue^[Index].Kind].Image);
  Handles.Source := Photo.Canvas.Handle;
  Handles.Dest := TV.tvimage.Canvas.Handle;
  WinProcs.BitBlt(Handles.Dest, 54, 72, 125, 125, Handles.Source, 0, 0, SRCCOPY);
  Photo.Free;
  if MAP.NewsCenterOnEvent = 1 then
  begin
    MarkerHandle := Marker.Canvas.Handle;
    WinProcs.BitBlt(Handles.Dest, MarkerPos.Rows[1].AMin, MarkerPos.Rows[1].BMin,
      32, 32, MarkerHandle, 0, 0, SRCCOPY);
  end;
  GFX.DrawBitmapText(Pointer(TV.tvimage), 9, 192, 38, 135, 0, 1, Queue^[Index].DateText);
  GFX.DrawBitmapText(Pointer(TV.tvimage), 10, 24, 214, 305, 0, 1, FormatNewsMessage(Index));
  TV.tvimage.Refresh;
end;
{$F+}

{ ADDRESS: MAIN 0x00090a54 }
procedure QueueNewsMessage(MessageKind, FirstNameIndex, SecondNameIndex: Word; FirstAmount, SecondAmount, EventPosition:
  LongInt; CenterOnEvent: Boolean);
var
  Unused, ShiftIndex, SlotIndex: Integer;
  Queue: PNewsQueueStorage absolute MAP.NewsQueuePtr;
  Names: PSharedMonitorMediaNames absolute MAP.NewsMediaNamesPtr;
  TV: TFernseher absolute MAP.MonitorFormPtr;
  Main: THauptschirm absolute MAP.MainScreenFormPtr;
  Stamp: LongInt absolute MAP.EventClockStorage;
begin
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
      SlotIndex := 25;
    end;
  MAP.NewsCenterOnEvent := Ord(CenterOnEvent);
  Queue^[MAP.SelectedNewsIndex].Stamp := Stamp;
  Queue^[MAP.SelectedNewsIndex].FirstNameIndex := FirstNameIndex;
  Queue^[MAP.SelectedNewsIndex].SecondNameIndex := SecondNameIndex;
  Queue^[MAP.SelectedNewsIndex].FirstAmount := FirstAmount;
  Queue^[MAP.SelectedNewsIndex].SecondAmount := SecondAmount;
  Queue^[MAP.SelectedNewsIndex].TemplateCode := Integer(MessageKind * 3) + LongInt(Random(3));
  Queue^[MAP.SelectedNewsIndex].Kind := MessageKind;
  Queue^[MAP.SelectedNewsIndex].DateText := GFX.FormatCalendarDate(GFX.PCalendarTextView(MAP.GameCalendar)^);
  Queue^[MAP.SelectedNewsIndex].PreviousViewportOrigin := MAP.PackedViewportOrigin;
  Queue^[MAP.SelectedNewsIndex].EventPoint := EventPosition;
  case KOMPASS.NewsCategoryByMessageKind[MessageKind] of
    0:
      if DATEN.NewsCategoryFlags01[0] <> 0 then
      begin
        if CenterOnEvent then
        begin
          SCHIRM.RecenterMainMapViewport(Queue^[MAP.SelectedNewsIndex].EventX,
            Queue^[MAP.SelectedNewsIndex].EventY, @SCHIRM.TMainWindowStateView(
            MAP.MainScreenFormPtr^));
          Main.Hauptbild.Refresh;
        end;
        ShowNewsEntry(MAP.SelectedNewsIndex);
        MAP.NewsAutoPlaybackActive := 1;
        if (DATEN.NewsAudioAndPauseFlags[0] <> 0) and (Names^[Queue^[MAP.SelectedNewsIndex].Kind].Sound <> 'kein') then
        begin
          TV.MediaPlayer2.FileName := MAP.SpeechDirectoryPaths[Queue^[MAP.SelectedNewsIndex].TemplateCode mod 3] +
            Names^[Queue^[MAP.SelectedNewsIndex].Kind].Sound;
          TV.MediaPlayer2.Open;
          MAP.NewsSpeechOpen := 1;
        end
        else
          MAP.NewsSpeechOpen := 0;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(36);
        MAP.NewsPlaybackStartTick := WinProcs.GetTickCount;
      end;
    1:
      if DATEN.NewsCategoryFlags01[1] <> 0 then
      begin
        if CenterOnEvent then
        begin
          SCHIRM.RecenterMainMapViewport(Queue^[MAP.SelectedNewsIndex].EventX,
            Queue^[MAP.SelectedNewsIndex].EventY, @SCHIRM.TMainWindowStateView(
            MAP.MainScreenFormPtr^));
          Main.Hauptbild.Refresh;
        end;
        ShowNewsEntry(MAP.SelectedNewsIndex);
        MAP.NewsAutoPlaybackActive := 1;
        if (DATEN.NewsAudioAndPauseFlags[0] <> 0) and (Names^[Queue^[MAP.SelectedNewsIndex].Kind].Sound <> 'kein') then
        begin
          TV.MediaPlayer2.FileName := MAP.SpeechDirectoryPaths[Queue^[MAP.SelectedNewsIndex].TemplateCode mod 3] +
            Names^[Queue^[MAP.SelectedNewsIndex].Kind].Sound;
          TV.MediaPlayer2.Open;
          MAP.NewsSpeechOpen := 1;
        end
        else
          MAP.NewsSpeechOpen := 0;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(36);
        MAP.NewsPlaybackStartTick := WinProcs.GetTickCount;
      end;
    2:
      if DATEN.NewsCategoryFlags23[0] <> 0 then
      begin
        if CenterOnEvent then
        begin
          SCHIRM.RecenterMainMapViewport(Queue^[MAP.SelectedNewsIndex].EventX,
            Queue^[MAP.SelectedNewsIndex].EventY, @SCHIRM.TMainWindowStateView(
            MAP.MainScreenFormPtr^));
          Main.Hauptbild.Refresh;
        end;
        ShowNewsEntry(MAP.SelectedNewsIndex);
        MAP.NewsAutoPlaybackActive := 1;
        if (DATEN.NewsAudioAndPauseFlags[0] <> 0) and (Names^[Queue^[MAP.SelectedNewsIndex].Kind].Sound <> 'kein') then
        begin
          TV.MediaPlayer2.FileName := MAP.SpeechDirectoryPaths[Queue^[MAP.SelectedNewsIndex].TemplateCode mod 3] +
            Names^[Queue^[MAP.SelectedNewsIndex].Kind].Sound;
          TV.MediaPlayer2.Open;
          MAP.NewsSpeechOpen := 1;
        end
        else
          MAP.NewsSpeechOpen := 0;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(36);
        MAP.NewsPlaybackStartTick := WinProcs.GetTickCount;
      end;
    3:
      if DATEN.NewsCategoryFlags23[1] <> 0 then
      begin
        if CenterOnEvent then
        begin
          SCHIRM.RecenterMainMapViewport(Queue^[MAP.SelectedNewsIndex].EventX,
            Queue^[MAP.SelectedNewsIndex].EventY, @SCHIRM.TMainWindowStateView(
            MAP.MainScreenFormPtr^));
          Main.Hauptbild.Refresh;
        end;
        ShowNewsEntry(MAP.SelectedNewsIndex);
        MAP.NewsAutoPlaybackActive := 1;
        if (DATEN.NewsAudioAndPauseFlags[0] <> 0) and (Names^[Queue^[MAP.SelectedNewsIndex].Kind].Sound <> 'kein') then
        begin
          TV.MediaPlayer2.FileName := MAP.SpeechDirectoryPaths[Queue^[MAP.SelectedNewsIndex].TemplateCode mod 3] +
            Names^[Queue^[MAP.SelectedNewsIndex].Kind].Sound;
          TV.MediaPlayer2.Open;
          MAP.NewsSpeechOpen := 1;
        end
        else
          MAP.NewsSpeechOpen := 0;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(36);
        MAP.NewsPlaybackStartTick := WinProcs.GetTickCount;
      end;
    4:
      begin
        ShowNewsEntry(MAP.SelectedNewsIndex);
        MAP.NewsAutoPlaybackActive := 1;
        if (DATEN.NewsAudioAndPauseFlags[0] <> 0) and (Names^[Queue^[MAP.SelectedNewsIndex].Kind].Sound <> 'kein') then
        begin
          TV.MediaPlayer2.FileName := MAP.SpeechDirectoryPaths[Queue^[MAP.SelectedNewsIndex].TemplateCode mod 3] +
            Names^[Queue^[MAP.SelectedNewsIndex].Kind].Sound;
          TV.MediaPlayer2.Open;
          MAP.NewsSpeechOpen := 1;
        end
        else
          MAP.NewsSpeechOpen := 0;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(36);
        MAP.NewsPlaybackStartTick := WinProcs.GetTickCount;
      end;
  end;
end;


{ ADDRESS: MAIN 0x000912e9 }
procedure ShowNewsEntry(Index: Word);
type
  TNewsPlaybackView = TSharedNewsPlayback;
  TMonitorHandles = TSharedMonitorHandles;
  TMonitorLabelBounds = TSharedMonitorControlBounds;
var
  Base, Pos: TMapPoint;
  Kind, OffsetX, OffsetY: Integer;
  TV: TFernseher absolute MAP.MonitorFormPtr;
  Queue: PNewsQueueStorage absolute MAP.NewsQueuePtr;
  Playback: TNewsPlaybackView absolute MAP.NewsPlaybackStateBytes;
  Back: Graphics.TBitmap absolute MAP.NewsTitleBackgroundBitmap;
  Marker: Graphics.TBitmap absolute MAP.NewsButtonStripBitmap;
  MarkerHandle: Word absolute MAP.NewsButtonStripCanvasHandleStorage;
  Handles: TMonitorHandles absolute MAP.NewsCanvasHandleBytes;
  Bounds: TMonitorLabelBounds absolute KOMPASS.Data1A00_0000;
begin
  if MAP.NewsQueueEmptyFlag = 0 then
  begin
    TV.Panel1.Hide;
    DATEN.NewsAudioAndPauseFlags[1] := 1;
    MAP.NewsAutoPlaybackActive := 0;

{$IFDEF ENGLISH}
SESSION.ActivateModeButton
{$ELSE}
DATEN.ActivateModeButton
{$ENDIF}
(3);
    MAP.NewsSpeechStartStateBytes[0] := 0;
    Playback.Phase := 0;
    TV.Top := Integer(MAP.NewsWindowTop);
    TV.Left := Integer(MAP.NewsWindowLeft);
    if Queue^[Index].Kind = 21 then
    begin
      GFX.NormalizeMapPoint(Queue^[Index].EventPoint, Base);
      Kind := DUMMY.ReadBoundedStructureTileKind(Integer(Base.X), Integer(Base.Y));
      for OffsetX := 0 to GFX.PMultiTileFootprintTable(MAP.TileRenderDefinitionsPtr)^[Kind].Width - 1 do
        for OffsetY := 0 to GFX.PMultiTileFootprintTable(MAP.TileRenderDefinitionsPtr)^[Kind].Height - 1 do
        begin
          Pos.X := Integer(Base.X) + OffsetX;
          Pos.Y := Integer(Base.Y) + OffsetY;
          ANIM.SpawnActorAtPosition(MAP.PLongIntValue(@Pos)^, 70);
        end;
      TV.Left := 0;
    end;
    TV.ClientWidth := 352;
    TV.ClientHeight := 335;
    TV.tvimage.Top := 16;
    TV.tvimage.Left := 0;
    TV.tvleiimage.Width := 352;
    TV.tvleiimage.Height := 16;
    TV.tvleiimage.Top := 0;
    TV.tvleiimage.Left := 0;
    TV.tvimage.Width := 352;
    TV.tvimage.Height := 319;
    DrawNewsEntry(Index);
    Handles.Source := Back.Canvas.Handle;
    Handles.Dest := TV.tvleiimage.Canvas.Handle;
    WinProcs.BitBlt(Handles.Dest, 0, 0, 352, 16, Handles.Source, 0, 0, SRCCOPY);
    GFX.DrawBitmapText(Pointer(TV.tvleiimage), 10, 0, 0, Bounds.Rows[6].AMax - Bounds.Rows[6].AMin,
      0, 1, PSharedMonitorHeader(MAP.NewsTitleTextPtr)^);
    MarkerHandle := Marker.Canvas.Handle;
    INFOBOXU.HideInfoBox(@PChar(MAP.InfoBoxFormPtr)^);
    TV.Enabled := True;
    TV.Show;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(13);
    MAP.NewsPlaybackStartTick := WinProcs.GetTickCount;
  end
  else

{$IFDEF ENGLISH}
SESSION.DeactivateModeButton
{$ELSE}
DATEN.DeactivateModeButton
{$ENDIF}
(3);
end;

{$F-}
{ ADDRESS: MAIN 0x00091599 }
function IsMonitorControlHit(X, Y: Integer; Region: ShortInt): Boolean;
type
  TMonitorControlBoundsView = TSharedMonitorControlBounds;
var
  Bounds: TMonitorControlBoundsView absolute KOMPASS.Data1A00_0000;
begin
  IsMonitorControlHit := PointWithinBounds(X, Y,
    Bounds.Rows[Region].AMin, Bounds.Rows[Region].BMin,
    Bounds.Rows[Region].AMax, Bounds.Rows[Region].BMax);
end;
{$F+}

{ ADDRESS: MAIN 0x000915e6 }
procedure HandleMonitorImageMouseDown(X, Y: Integer);
type
  TMonitorBounds = TSharedMonitorControlBounds;
  TMonitorHandles = TSharedMonitorHandles;
var
  TV: TFernseher absolute MAP.MonitorFormPtr;
  Marker: Graphics.TBitmap absolute MAP.NewsButtonStripBitmap;
  MarkerHandle: Word absolute MAP.NewsButtonStripCanvasHandleStorage;
  Handles: TMonitorHandles absolute MAP.NewsCanvasHandleBytes;
  Bounds: TMonitorBounds absolute KOMPASS.Data1A00_0000;
  Region: Byte absolute MAP.NewsPressedRegionStorage;
begin
  if MAP.NewsVideoPlaying = 1 then
    StopMonitorVideo;
  if MAP.NewsSpeechOpen = 1 then
  begin
    TV.MediaPlayer2.Close;

{$IFDEF ENGLISH}
WAVEFX.ActivateWaveMixer
{$ELSE}
SOUND.ActivateWaveMixer
{$ENDIF}
;

{$IFDEF ENGLISH}
WAVEFX.SetWaveOutputVolume
{$ELSE}
SOUND.SetWaveOutputVolume
{$ENDIF}
(MAP.WaveEffectsVolume);
    MAP.NewsSpeechOpen := 0;
  end;
  MarkerHandle := Marker.Canvas.Handle;
  Handles.Dest := TV.tvimage.Canvas.Handle;
  MAP.NewsMonitorCloseRequested := 0;
  if IsMonitorControlHit(X, Y, 2) and (MAP.NewsMonitorInputReady = 1) then
  begin
    Region := 2;
    WinProcs.BitBlt(Handles.Dest, Bounds.Rows[2].AMin, Bounds.Rows[2].BMin,
      32, 32, MarkerHandle, 36, 0, SRCCOPY);
    TV.tvimage.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
  end;
  if IsMonitorControlHit(X, Y, 3) and (MAP.NewsMonitorInputReady = 1) then
  begin
    Region := 3;
    WinProcs.BitBlt(Handles.Dest, Bounds.Rows[3].AMin, Bounds.Rows[3].BMin,
      32, 32, MarkerHandle, 72, 0, SRCCOPY);
    TV.tvimage.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
  end;
  if IsMonitorControlHit(X, Y, 1) and (MAP.NewsMonitorInputReady = 1) then
  begin
    Region := 1;
    TV.tvimage.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
  end;
  if IsMonitorControlHit(X, Y, 4) and (MAP.NewsMonitorInputReady = 1) then
  begin
    Region := 4;
    WinProcs.BitBlt(Handles.Dest, Bounds.Rows[4].AMin, Bounds.Rows[4].BMin,
      32, 32, MarkerHandle, 108, 0, SRCCOPY);
    TV.tvimage.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
  end;
  MAP.NewsMonitorInputReady := 0;
end;

{ ADDRESS: MAIN 0x00091794 }
procedure HandleMonitorImageMouseUp(X, Y: Integer);
type
  TNewsPlaybackView = TSharedNewsPlayback;
var
  Queue: PNewsQueueStorage absolute MAP.NewsQueuePtr;
  Playback: TNewsPlaybackView absolute MAP.NewsPlaybackStateBytes;
  Region: Byte absolute MAP.NewsPressedRegionStorage;
begin
  if IsMonitorControlHit(X, Y, 2) and (MAP.NewsMonitorInputReady = 0) and (Region = 2) then
  begin
    if Integer(MAP.SelectedNewsIndex) > 0 then
      Dec(MAP.SelectedNewsIndex)
    else
      MAP.SelectedNewsIndex := 0;
    Playback.Phase := 3;
    DrawNewsEntry(MAP.SelectedNewsIndex);

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
  end;
  if IsMonitorControlHit(X, Y, 3) and (MAP.NewsMonitorInputReady = 0) and (Region = 3) then
  begin
    if Integer(MAP.SelectedNewsIndex) < Integer(MAP.LatestNewsSlotIndex) then
      Inc(MAP.SelectedNewsIndex)
    else
      MAP.SelectedNewsIndex := MAP.LatestNewsSlotIndex;
    Playback.Phase := 3;
    DrawNewsEntry(MAP.SelectedNewsIndex);

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
  end;
  if IsMonitorControlHit(X, Y, 1) and (MAP.NewsMonitorInputReady = 0) and (Region = 1) then
  begin
    if MAP.NewsCenterOnEvent = 1 then
    begin
      MAP.NewsCenterOnEvent := 0;
      SCHIRM.RecenterMainMapViewport(Queue^[MAP.SelectedNewsIndex].PreviousViewportX, Queue^[MAP.SelectedNewsIndex]
        .PreviousViewportY,
        @SCHIRM.TMainWindowStateView(MAP.MainScreenFormPtr^));
      TControl(SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
    end
    else
    begin
      MAP.NewsCenterOnEvent := 1;
      SCHIRM.RecenterMainMapViewport(Queue^[MAP.SelectedNewsIndex].EventX, Queue^[MAP.SelectedNewsIndex].EventY,
        @SCHIRM.TMainWindowStateView(MAP.MainScreenFormPtr^));
      TControl(SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
    end;
  end;
  if IsMonitorControlHit(X, Y, 4) and (MAP.NewsMonitorInputReady = 0) and (Region = 4) then
  begin
    MAP.NewsMonitorCloseRequested := 1;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
  end;
  MAP.NewsMonitorInputReady := 1;
  if MAP.NewsMonitorCloseRequested = 1 then
    CloseNewsMonitor;
  if MAP.NewsMonitorCloseRequested = 0 then
    DrawNewsEntry(MAP.SelectedNewsIndex);
end;

{ ADDRESS: MAIN 0x00091939 }
procedure HandleMonitorTitleMouseDown(X, Y: Integer);
type
  TMonitorCanvasHandles = packed record
    Source, Dest: Word;
    Spare: Word;
  end;
var
  TV: TFernseher absolute MAP.MonitorFormPtr;
  Pictures: array[0..8] of Graphics.TBitmap absolute MAP.ShutdownObjects;
  Handles: TMonitorCanvasHandles absolute MAP.NewsCanvasHandleBytes;
  Region: Byte absolute MAP.NewsPressedRegionStorage;
  Cursor: TPoint absolute MAP.WindowDragOffset;
begin
  if MAP.NewsVideoPlaying = 1 then
    StopMonitorVideo;
  if MAP.NewsSpeechOpen = 1 then
  begin
    TV.MediaPlayer2.Close;

{$IFDEF ENGLISH}
WAVEFX.ActivateWaveMixer
{$ELSE}
SOUND.ActivateWaveMixer
{$ENDIF}
;

{$IFDEF ENGLISH}
WAVEFX.SetWaveOutputVolume
{$ELSE}
SOUND.SetWaveOutputVolume
{$ENDIF}
(MAP.WaveEffectsVolume);
    MAP.NewsSpeechOpen := 0;
  end;
  if IsMonitorControlHit(X, Y, 5) and (MAP.NewsMonitorInputReady = 1) then
  begin
    Region := 5;
    Handles.Source := Pictures[1].Canvas.Handle;
    Handles.Dest := TV.tvleiimage.Canvas.Handle;
    WinProcs.BitBlt(Handles.Dest, 0, 0, 16, 16, Handles.Source, 0, 0, SRCCOPY);
    TV.tvleiimage.Refresh;
  end;
  if IsMonitorControlHit(X, Y, 6) and (MAP.NewsMonitorInputReady = 1) then
  begin
    Region := 6;
    WinProcs.GetCursorPos(Cursor);
    Cursor.X := Cursor.X - TV.Left;
    Cursor.Y := Cursor.Y - TV.Top;
    TV.ClientHeight := 16;
  end;
  MAP.NewsMonitorInputReady := 0;
end;

{ ADDRESS: MAIN 0x00091a4b }
procedure HandleMonitorTitleMouseUp(X, Y: Integer);
type
  TMonitorHandles = TSharedMonitorHandles;
  TMonitorLabelBounds = TSharedMonitorControlBounds;
var
  TV: TFernseher absolute MAP.MonitorFormPtr;
  Back: Graphics.TBitmap absolute MAP.NewsTitleBackgroundBitmap;
  Handles: TMonitorHandles absolute MAP.NewsCanvasHandleBytes;
  Bounds: TMonitorLabelBounds absolute KOMPASS.Data1A00_0000;
  Region: Byte absolute MAP.NewsPressedRegionStorage;
begin
  if IsMonitorControlHit(X, Y, 5) and (MAP.NewsMonitorInputReady = 0) and (Region = 5) then
    MAP.NewsMonitorCloseRequested := 1;
  if Region = 6 then
    TV.ClientHeight := 335;
  if MAP.NewsMonitorCloseRequested = 1 then
    CloseNewsMonitor;
  Handles.Source := Back.Canvas.Handle;
  Handles.Dest := TV.tvleiimage.Canvas.Handle;
  WinProcs.BitBlt(Handles.Dest, 0, 0, 352, 16, Handles.Source, 0, 0, SRCCOPY);
  GFX.DrawBitmapText(Pointer(TV.tvleiimage), 10, 0, 0, Bounds.Rows[6].AMax - Bounds.Rows[6].AMin,
    0, 1, PSharedMonitorHeader(MAP.NewsTitleTextPtr)^);
  TV.tvleiimage.Refresh;
  if MAP.NewsMonitorCloseRequested = 0 then
    DrawNewsEntry(MAP.SelectedNewsIndex);
  MAP.NewsMonitorInputReady := 1;
end;

{ ADDRESS: MAIN 0x00091b3e }
procedure UpdateNewsMonitorPlayback;
type
  TMonitorHandles = TSharedMonitorHandles;
  TNewsPlaybackView = TSharedNewsPlayback;
  TMonitorFarWords = packed record Offset, Selector: Word; end;
var
  TV: TFernseher absolute MAP.MonitorFormPtr;
  Queue: PNewsQueueStorage absolute MAP.NewsQueuePtr;
  Names: PSharedMonitorMediaNames absolute MAP.NewsMediaNamesPtr;
  Handles: TMonitorHandles absolute MAP.NewsCanvasHandleBytes;
  Playback: TNewsPlaybackView absolute MAP.NewsPlaybackStateBytes;
  Sprite: Graphics.TBitmap absolute MAP.NewsAnimationBitmap;
  Mixer: TMonitorFarWords absolute MAP.NewsVolume;
begin
  if MAP.NewsAutoPlaybackActive = 1 then
  begin
    if (WinProcs.GetTickCount - MAP.NewsPlaybackStartTick >= 3000) and (MAP.NewsSpeechStartStateBytes[0] = 0) then
      if Names^[Queue^[MAP.SelectedNewsIndex].Kind].Sound <> 'kein' then
      begin
        if MAP.NewsSpeechOpen = 1 then
        begin

{$IFDEF ENGLISH}
WAVEFX.DeactivateWaveMixer
{$ELSE}
SOUND.DeactivateWaveMixer
{$ENDIF}
;

{$IFDEF ENGLISH}
WAVEFX.ApplyNewsVolume
{$ELSE}
SOUND.ApplyNewsVolume
{$ENDIF}
(Mixer.Selector, Mixer.Offset);
          TV.MediaPlayer2.Play;
        end;
        MAP.NewsSpeechStartStateBytes[0] := 1;
        MAP.NewsSpeechStartStateBytes[1] := 0;
      end;
    Handles.Back := TV.tvimage.Canvas.Handle;
    Playback.SpriteCanvasHandle := Sprite.Canvas.Handle;
    if MAP.NewsSpeechOpen = 1 then
      if MAP.NewsSpeechStartStateBytes[0] <> 0 then
        if TV.MediaPlayer2.Length <> TV.MediaPlayer2.Position then
        begin
          WinProcs.BitBlt(Handles.Back, 242, 117, 40, 16, Playback.SpriteCanvasHandle, Random(5) * 40, 0, SRCCOPY);
          WinProcs.BitBlt(Handles.Back, 243, 91, 40, 20, Playback.SpriteCanvasHandle, 0, 16, SRCCOPY);
          if Random(20) = 1 then
            WinProcs.BitBlt(Handles.Back, 243, 91, 40, 20, Playback.SpriteCanvasHandle, (Random(3) + 1) * 40, 16,
              SRCCOPY);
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
        if Names^[Queue^[MAP.SelectedNewsIndex].Kind].Video <> 'kein' then
        begin
          if Playback.Phase = 0 then
            PlayMonitorVideo(Names^[Queue^[MAP.SelectedNewsIndex].Kind].Video);
          if (Playback.Phase <> 2) and (Playback.Phase <> 3) and (MAP.NewsVideoPlaying = 1) then
            if (TV.MediaPlayer1.Length = TV.MediaPlayer1.Position) and (MAP.NewsVideoPlaying = 1) then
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
      if Names^[Queue^[MAP.SelectedNewsIndex].Kind].Video <> 'kein' then
      begin
        if Playback.Phase = 0 then
          PlayMonitorVideo(Names^[Queue^[MAP.SelectedNewsIndex].Kind].Video);
        if (Playback.Phase <> 2) and (Playback.Phase <> 3) and (MAP.NewsVideoPlaying = 1) then
          if (TV.MediaPlayer1.Length = TV.MediaPlayer1.Position) and (MAP.NewsVideoPlaying = 1) then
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
{$I-}
type
  PShortString = ^string;
var
  Unused128: array[0..127] of Byte;
  EntryIndex, TemplateIndex: Word;
  Line: string;
  DataFile: Text;
  ScreenHeight: Integer absolute MAP.DisplayHeight;
  ScreenWidth: Integer absolute MAP.DisplayWidth;
  Templates: array[0..2] of PSharedMonitorPlane absolute MAP.NewsTemplateTablePtrs;
  MonitorBackground: Graphics.TBitmap absolute MAP.NewsWindowBackgroundBitmap;
  PresenterAnimation: Graphics.TBitmap absolute MAP.NewsAnimationBitmap;
  MonitorButtonStrip: Graphics.TBitmap absolute MAP.NewsButtonStripBitmap;
  MonitorTitleBackground: Graphics.TBitmap absolute MAP.NewsTitleBackgroundBitmap;
begin
  for EntryIndex := 0 to 2 do GetMem(Templates[EntryIndex], SizeOf(TSharedMonitorPlane));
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
end;
{$I+}

{ ADDRESS: MAIN 0x0009249d }
procedure FreeNewsMonitorResources;
var
  TemplateIndex: Word;
begin
  for TemplateIndex := 0 to 2 do
    FreeMem(MAP.NewsTemplateTablePtrs[TemplateIndex], SizeOf(TSharedMonitorPlane));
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
{$I-}
begin
  BlockWrite(StateFile, MAP.LatestNewsSlotIndex, 2);
  BlockWrite(StateFile, MAP.NewsQueueEmptyFlag, 1);
  BlockWrite(StateFile, MAP.SelectedNewsIndex, 2);
  BlockWrite(StateFile, PNewsQueueStorage(MAP.NewsQueuePtr)^, SizeOf(TNewsQueueStorage));
  BlockWrite(StateFile, MAP.NewsWindowLeft, 4);
  BlockWrite(StateFile, MAP.NewsCenterOnEvent, 1);
  BlockWrite(StateFile, MAP.NewsPressedRegionStorage[0], 1);
  BlockWrite(StateFile, MAP.NewsMonitorCloseRequested, 1);
  BlockWrite(StateFile, MAP.NewsMonitorInputReady, 1);
end;
{$I+}

{ ADDRESS: MAIN 0x000925ea }
procedure ReadNewsMonitorState(var StateFile: file);
{$I-}
begin
  BlockRead(StateFile, MAP.LatestNewsSlotIndex, 2);
  BlockRead(StateFile, MAP.NewsQueueEmptyFlag, 1);
  BlockRead(StateFile, MAP.SelectedNewsIndex, 2);
  BlockRead(StateFile, PNewsQueueStorage(MAP.NewsQueuePtr)^, SizeOf(TNewsQueueStorage));
  BlockRead(StateFile, MAP.NewsWindowLeft, 4);
  BlockRead(StateFile, MAP.NewsCenterOnEvent, 1);
  BlockRead(StateFile, MAP.NewsPressedRegionStorage[0], 1);
  BlockRead(StateFile, MAP.NewsMonitorCloseRequested, 1);
  BlockRead(StateFile, MAP.NewsMonitorInputReady, 1);
end;
{$I+}


{ ADDRESS: MAIN 0x000926b0 }
procedure TFernseher.FormShow;
begin
end;

{ ADDRESS: MAIN 0x000926f6 }
procedure TFernseher.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
type
  TNewsPlaybackView = TSharedNewsPlayback;
var
  Queue: PNewsQueueStorage absolute MAP.NewsQueuePtr;
  Playback: TNewsPlaybackView absolute MAP.NewsPlaybackStateBytes;
{$F-}
{ ADDRESS: MAIN 0x000926b7 }
procedure StopTV;
var
  TV: TFernseher absolute MAP.MonitorFormPtr;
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
      27, 32:
        begin
          StopTV;
          CloseNewsMonitor;
        end;
      37:
        begin
          StopTV;
          if Integer(MAP.SelectedNewsIndex) > 0 then
            Dec(MAP.SelectedNewsIndex)
          else
            MAP.SelectedNewsIndex := 0;
          Playback.Phase := 3;
          DrawNewsEntry(MAP.SelectedNewsIndex);

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(9);
        end;
      39:
        begin
          StopTV;
          if Integer(MAP.SelectedNewsIndex) < Integer(MAP.LatestNewsSlotIndex) then
            Inc(MAP.SelectedNewsIndex)
          else
            MAP.SelectedNewsIndex := MAP.LatestNewsSlotIndex;
          Playback.Phase := 3;
          DrawNewsEntry(MAP.SelectedNewsIndex);

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(9);
        end;
      13:
        begin
          StopTV;
          if MAP.NewsCenterOnEvent = 1 then
          begin
            MAP.NewsCenterOnEvent := 0;
            DrawNewsEntry(MAP.SelectedNewsIndex);
            SCHIRM.RecenterMainMapViewport(Queue^[MAP.SelectedNewsIndex].PreviousViewportX, Queue^[MAP.SelectedNewsIndex]
              .PreviousViewportY,
              @SCHIRM.TMainWindowStateView(MAP.MainScreenFormPtr^));
            TControl(SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(9);
          end
          else
          begin
            MAP.NewsCenterOnEvent := 1;
            DrawNewsEntry(MAP.SelectedNewsIndex);
            SCHIRM.RecenterMainMapViewport(Queue^[MAP.SelectedNewsIndex].EventX, Queue^[MAP.SelectedNewsIndex].EventY,
              @SCHIRM.TMainWindowStateView(MAP.MainScreenFormPtr^));
            TControl(SCHIRM.THauptschirm(MAP.MainScreenFormPtr).Hauptbild).Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(9);
          end;
        end;
    end;
  end
  else if Shift = [ssAlt] then
    if Key = 115 then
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
  PTVDragStateView(Self)^.Dragging := 0;
  if (X >= 16) and (X <= PTVDragStateView(Self)^.WindowWidth) and (Y >= 0) and (Y < 16) then
  begin
    PTVDragStateView(Self)^.Dragging := 1;
    WinProcs.GetCursorPos(PTVDragStateView(Self)^.Anchor);
    PTVDragStateView(Self)^.Anchor.X := PTVDragStateView(Self)^.Anchor.X - PTVDragStateView(Self)^.WindowLeft;
    PTVDragStateView(Self)^.Anchor.Y := PTVDragStateView(Self)^.Anchor.Y - PTVDragStateView(Self)^.WindowTop;
    if PTVDragStateView(Self)^.Collapsed = 0 then
    begin
      PTVDragStateView(Self)^.ExpandedHeight := PTVDragStateView(Self)^.WindowHeight;
      Height := 16;
    end;
    PTVDragStateView(Self)^.Collapsed := Byte(ssDouble in Shift);
  end
  else
    HandleMonitorTitleMouseDown(X, Y);
end;

{ ADDRESS: MAIN 0x00092922 }
procedure TFernseher.tvleiimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if PTVDragStateView(Self)^.Dragging <> 0 then
  begin
    if PTVDragStateView(Self)^.Collapsed = 0 then
      Height := PTVDragStateView(Self)^.ExpandedHeight;
  end
  else
    HandleMonitorTitleMouseUp(X, Y);
end;

{ ADDRESS: MAIN 0x00092955 }
procedure TFernseher.tvleiimageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if PTVDragStateView(Self)^.Dragging <> 0 then
    if ssLeft in Shift then
    begin
      WinProcs.GetCursorPos(PTVDragStateView(Self)^.Cursor);
      Left := Integer(MinInt32(LongInt(Integer(MAP.DisplayWidth) - Width),
        MaxInt32(0, LongInt(PTVDragStateView(Self)^.Cursor.X - PTVDragStateView(Self)^.Anchor.X))));
      Top := Integer(MinInt32(LongInt(Integer(MAP.DisplayHeight) - Height),
        MaxInt32(0, LongInt(PTVDragStateView(Self)^.Cursor.Y - PTVDragStateView(Self)^.Anchor.Y))));
    end;
end;

{ ADDRESS: MAIN 0x000929e2 }
procedure TFernseher.FormHide;
begin
  if MAP.NewsVideoPlaying <> 0 then StopMonitorVideo;
  ActivateWaveMixer;
  SetWaveOutputVolume(MAP.WaveEffectsVolume);
end;

{ ADDRESS: MAIN 0x00092a05 }
procedure InitializeSessionOptions;
begin
  STATEIO.InitializeGameOptions;

{$IFDEF ENGLISH}
SESSION.ResetSessionFlags
{$ELSE}
DATEN.ResetSessionFlags
{$ENDIF}
;
  ANIM.ClearAnimationControlFlag;
end;

{ ADDRESS: MAIN 0x00092a19 }
procedure LoadSavedGame(FileName: string);
{$I-}
type
  PMonitorStateFile = ^TMainWindowStateView;
var
  StateFile: file;
  Header: array[0..255] of Byte;
begin
  Assign(StateFile, FileName);
  Reset(StateFile, 1);
  BlockRead(StateFile, Header, 6);
  STATEIO.ReadCoreGameState(StateFile);
  SCHLUSS.ReadRegionState(StateFile);

{$IFDEF ENGLISH}
SESSION.ReadEconomyAndWindowStates
{$ELSE}
DATEN.ReadEconomyAndWindowStates
{$ENDIF}
(StateFile);
  ABRECHNE.ReadAccountingStateFromFile(StateFile);
  ANIM.ReadAnimationState(StateFile);
  AUKTION.ReadAuctionState(StateFile);
  BAUMENU.ReadBuildMenuState(StateFile, BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));

{$IFDEF ENGLISH}
MAPTOOLS.ReadStateHook
{$ELSE}
SABOTAGE.ReadStateHook
{$ENDIF}
(StateFile);

{$IFDEF ENGLISH}
SESSION.ReadModeButtonStates
{$ELSE}
DATEN.ReadModeButtonStates
{$ENDIF}
(StateFile);
  BAUEN.ReadBuildState(StateFile);
  DARSTELL.ReadRenderState(StateFile);
  DATMENU.ReadStateHook(StateFile);

{$IFDEF ENGLISH}
TIMEEVNT.ReadTimedEventsState
{$ELSE}
DATEN.ReadTimedEventsState
{$ENDIF}
(StateFile);
  GELDMENU.ReadFinanceWindowState(StateFile, GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
  GFX.ReadGameCalendar(StateFile);
  BAUMENU.ReadCursorState(StateFile);

{$IFDEF ENGLISH}
MIDIPLAY.ReadStateHook
{$ELSE}
BAUMENU.ReadStateHook
{$ENDIF}
(StateFile);
  MONITOR.ReadNewsMonitorState(StateFile);

{$IFDEF ENGLISH}
SESSION.ReadStateHook
{$ELSE}
BACKGROU.ReadStateHook
{$ENDIF}
(StateFile);
  SCHIRM.ReadMainWindowState(StateFile, PMonitorStateFile(MAP.MainScreenFormPtr)^);

{$IFDEF ENGLISH}
WAVEFX.ReadStateHook
{$ELSE}
SOUND.ReadStateHook
{$ENDIF}
(StateFile);
  WORLDOBJ.ReadFinanceAndStatisticsState(@StateFile);
  UBERMENU.ReadConstructionDragState(StateFile);

{$IFDEF ENGLISH}
COMMONTX.ReadStateHook
{$ELSE}
ENDE.ReadStateHook
{$ENDIF}
(StateFile);
  UEMAP2.ReadOverviewWindowState(StateFile, UEMAP2.TOverviewWindowView(MAP.OverviewMapFormPtr^));
  SOUND.ReadSoundEventState(StateFile);
  Close(StateFile);
end;
{$I+}

{ ADDRESS: MAIN 0x00092bae }
procedure SaveGameToFile(FileName: string);
{$I-}
type
  PMonitorStateFile = ^TMainWindowStateView;
var
  StateFile: file;
begin
  Assign(StateFile, FileName);
  Rewrite(StateFile, 1);
  BlockWrite(StateFile, DATEN.GameSaveVersionBytes, 6);
  STATEIO.WriteCoreGameState(StateFile);
  SCHLUSS.WriteRegionState(StateFile);

{$IFDEF ENGLISH}
SESSION.WriteEconomyAndWindowStates
{$ELSE}
DATEN.WriteEconomyAndWindowStates
{$ENDIF}
(StateFile);
  ABRECHNE.WriteAccountingStateToFile(StateFile);
  ANIM.WriteAnimationState(StateFile);
  AUKTION.WriteAuctionState(StateFile);
  BAUMENU.WriteBuildMenuState(StateFile, BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));

{$IFDEF ENGLISH}
MAPTOOLS.WriteStateHook
{$ELSE}
SABOTAGE.WriteStateHook
{$ENDIF}
(StateFile);

{$IFDEF ENGLISH}
SESSION.WriteModeButtonStates
{$ELSE}
DATEN.WriteModeButtonStates
{$ENDIF}
(StateFile);
  BAUEN.WriteBuildState(StateFile);
  DARSTELL.WriteRenderState(StateFile);
  DATMENU.WriteStateHook(StateFile);
  Close(StateFile);
  Reset(StateFile, 1);
  Seek(StateFile, FileSize(StateFile));

{$IFDEF ENGLISH}
TIMEEVNT.WriteTimedEventsState
{$ELSE}
DATEN.WriteTimedEventsState
{$ENDIF}
(StateFile);
  GELDMENU.WriteFinanceWindowState(StateFile, GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
  GFX.WriteGameCalendar(StateFile);
  BAUMENU.WriteCursorState(StateFile);

{$IFDEF ENGLISH}
MIDIPLAY.WriteStateHook
{$ELSE}
BAUMENU.WriteStateHook
{$ENDIF}
(StateFile);
  MONITOR.WriteNewsMonitorState(StateFile);

{$IFDEF ENGLISH}
SESSION.WriteStateHook
{$ELSE}
BACKGROU.WriteStateHook
{$ENDIF}
(StateFile);
  SCHIRM.WriteMainWindowState(StateFile, PMonitorStateFile(MAP.MainScreenFormPtr)^);

{$IFDEF ENGLISH}
WAVEFX.WriteStateHook
{$ELSE}
SOUND.WriteStateHook
{$ENDIF}
(StateFile);
  WORLDOBJ.WriteFinanceAndStatisticsState(@StateFile);
  UBERMENU.WriteConstructionDragState(StateFile);

{$IFDEF ENGLISH}
COMMONTX.WriteStateHook
{$ELSE}
ENDE.WriteStateHook
{$ENDIF}
(StateFile);
  UEMAP2.WriteOverviewWindowState(StateFile, POverviewWindowView(MAP.OverviewMapFormPtr)^);
  SOUND.WriteSoundEventState(StateFile);
  Close(StateFile);
end;
{$I+}

{ ADDRESS: MAIN 0x00092d72 }
procedure SaveTerrainMapToFile(FileName: string);
{$I-}
type
  TMonitorMapHeader = packed array[0..255] of Byte;
  TMonitorMapHeaders = packed record
    Pad2E00: array[0..469] of Byte;
    BeforeMap, AfterMap: TMonitorMapHeader;
  end;
var
  StateFile: file;
  { Logical $2e00..$31d6 spans adjacent DATAVAL chunks; no second storage. }
  Headers: TMonitorMapHeaders absolute SCHLUSS.Data2E00;
begin
  Assign(StateFile, FileName);
  Rewrite(StateFile, 1);
  BlockWrite(StateFile, Headers.BeforeMap, SizeOf(TMonitorMapHeader));
  STATEIO.WriteTerrainSnapshot(StateFile);
  BlockWrite(StateFile, Headers.AfterMap, SizeOf(TMonitorMapHeader));
  Close(StateFile);
end;
{$I+}

{ ADDRESS: MAIN 0x00092dff }
procedure LoadBuildingPositions;
{$I-}
type
  TBuildingPositionRows = MAP.TBuildingPositionWords;
  PBuildingPositionRows = ^TBuildingPositionRows;
var
  RowIndex: Integer;
  FieldIndex: ShortInt;
  DataFile: Text;
  DataLine: string;
  Rows: PBuildingPositionRows absolute MAP.BuildingPositionPointerStorage;
begin
  Assign(DataFile, MAP.GameDataDirectory + 'Hauspos.dat');
  Reset(DataFile);
  for RowIndex := 0 to 672 do
  begin
    if not Eof(DataFile) then
      ReadLn(DataFile, DataLine);
    for FieldIndex := 0 to 11 do
    begin
      Rows^[RowIndex, FieldIndex] := StrToInt(Copy(DataLine, 1, 5));
      Delete(DataLine, 1, 5);
    end;
  end;
  Close(DataFile);
end;
{$I+}

{ ADDRESS: MAIN 0x00092ed8 }
procedure LoadBuildingNumbers;
{$I-}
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
end;
{$I+}

{ ADDRESS: MAIN 0x00092fbd }
procedure LoadGroupPositions;
{$I-}
type
  TGroupPositionRows = MAP.TGroupPositionTable;
  PGroupPositionRows = ^TGroupPositionRows;
  TMonitorSlots = packed record
    Pad: array[0..5] of Byte;
    Rows: PGroupPositionRows;
  end;
var
  RowIndex: Integer;
  FieldIndex: Integer;
  DataFile: Text;
  DataLine: string;
  Slots: TMonitorSlots absolute MAP.GraphicResourceStorage;
begin
  Assign(DataFile, MAP.GameDataDirectory + 'grounpos.dat');
  Reset(DataFile);
  for RowIndex := 0 to 140 do
  begin
    if not Eof(DataFile) then
      ReadLn(DataFile, DataLine);
    for FieldIndex := 0 to 5 do
    begin
      Slots.Rows^[RowIndex, FieldIndex] := StrToInt(Copy(DataLine, 1, 5));
      Delete(DataLine, 1, 5);
    end;
  end;
  Close(DataFile);
end;
{$I+}

{ ADDRESS: MAIN 0x00093098 }
procedure LoadGroundNumbers;
{$I-}
type
  TGroundNumberRows = MAP.TGroundNumberWords;
  PGroundNumberRows = ^TGroundNumberRows;
var
  RowIndex: Integer;
  FieldIndex: ShortInt;
  DataFile: Text;
  DataLine: string;
  Rows: PGroundNumberRows absolute MAP.GroundNumberTablePtr;
begin
  Assign(DataFile, MAP.GameDataDirectory + 'groundNr.dat');
  Reset(DataFile);
  for RowIndex := 0 to 94 do
  begin
    if not Eof(DataFile) then
      ReadLn(DataFile, DataLine);
    for FieldIndex := 0 to 1 do
    begin
      Rows^[RowIndex, FieldIndex] := StrToInt(Copy(DataLine, 1, 5));
      Delete(DataLine, 1, 5);
    end;
  end;
  Close(DataFile);
end;
{$I+}

{ ADDRESS: MAIN 0x00093172 }
procedure LoadGraphicPositions;
{$I-}
type
  TGraphicPositionRows = MAP.TGraphicPositionTable;
  PGraphicPositionRows = ^TGraphicPositionRows;
  TMonitorSlots = packed record
    Pad: array[0..1] of Byte;
    Rows: PGraphicPositionRows;
  end;
var
  RowIndex: Integer;
  FieldIndex: Integer;
  DataFile: Text;
  DataLine: string;
  Slots: TMonitorSlots absolute MAP.GraphicResourceStorage;
begin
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
      Slots.Rows^[RowIndex, FieldIndex] := StrToInt(Copy(DataLine, 1, 5));
      Delete(DataLine, 1, 5);
    end;
  end;
  Close(DataFile);
end;
{$I+}

{ ADDRESS: MAIN 0x00093256 }
procedure LoadRoadPositions;
{$I-}
type
  TRoadPositionRows = MAP.TRoadPositionTable;
  PRoadPositionRows = ^TRoadPositionRows;
var
  RowIndex: Integer;
  FieldIndex: Integer;
  DataFile: Text;
  DataLine: string;
  Rows: PRoadPositionRows absolute MAP.TerrainPositionPointerStorage;
begin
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
      Rows^[RowIndex, FieldIndex] := StrToInt(Copy(DataLine, 1, 5));
      Delete(DataLine, 1, 5);
    end;
  end;
  Close(DataFile);
end;
{$I+}

{ ADDRESS: MAIN 0x00093339 }
procedure LoadRiverPositions;
{$I-}
type
  TRiverPositionRows = MAP.TRiverPositionTable;
  PRiverPositionRows = ^TRiverPositionRows;
  TMonitorSlots = packed record
    Pad: array[0..3] of Byte;
    Rows: PRiverPositionRows;
  end;
var
  RowIndex: Integer;
  FieldIndex: Integer;
  DataFile: Text;
  DataLine: string;
  Slots: TMonitorSlots absolute MAP.TerrainPositionPointerStorage;
begin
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
      Slots.Rows^[RowIndex, FieldIndex] := StrToInt(Copy(DataLine, 1, 5));
      Delete(DataLine, 1, 5);
    end;
  end;
  Close(DataFile);
end;
{$I+}

{ ADDRESS: MAIN 0x0009341c }
procedure LoadBuildingPrices;
{$I-}
type
  TBuildingPriceRows = array[0..126, 0..3] of LongInt;
  PBuildingPriceRows = ^TBuildingPriceRows;
const
  BuildingPriceRowsSizeCheck = 1 div Ord(SizeOf(TBuildingPriceRows) = SizeOf(GFX.TAllocatedBuildingPriceTable));
var
  RowIndex: Integer;
  FieldIndex: ShortInt;
  DataFile: Text;
  UnusedLine: string;
  Rows: PBuildingPriceRows absolute MAP.BuildingPricesPtr;
begin
{$IFDEF ENGLISH}
  Assign(DataFile, MAP.UpgradeDirectoryPath + 'Hausprei.dat');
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
end;
{$I+}

{ ADDRESS: MAIN 0x000934ee }
procedure LoadBuildingData;
{$I-}
type
  TBuildingAttributeRows = array[0..126, 0..9] of Word;
  PBuildingAttributeRows = ^TBuildingAttributeRows;
const
  BuildingAttributeRowsSizeCheck = 1 div Ord(SizeOf(TBuildingAttributeRows) = SizeOf(GFX.TAllocatedPlacementRuleTable));
var
  RowIndex: Integer;
  FieldIndex: ShortInt;
  DataFile: Text;
  UnusedLine: string;
  Rows: PBuildingAttributeRows absolute MAP.BuildingAttributesPtr;
begin
  Assign(DataFile, MAP.GameDataDirectory + 'Hausdata.dat');
  Reset(DataFile);
  for RowIndex := 0 to 126 do
  begin
    for FieldIndex := 0 to 9 do
      Read(DataFile, Rows^[RowIndex, FieldIndex]);
    ReadLn(DataFile);
  end;
  Close(DataFile);
end;
{$I+}

{ ADDRESS: MAIN 0x0009358f }
procedure LoadBuildingNames;
{$I-}
type
  PShortString = ^string;
var
  NameIndex: Integer;
  DataFile: Text;
  DataLine: string;
  Done: Boolean;
  ShortNames: MAP.PBuildingNameRows absolute MAP.BuildingShortNamesPtr;
  LongNames: MAP.PBuildingNameRows absolute MAP.BuildingLongNamesPtr;
begin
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
      ShortNames^[NameIndex] := DataLine;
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
      LongNames^[NameIndex] := DataLine;
      Inc(NameIndex);
    end;
  until Done;
  Close(DataFile);
end;
{$I+}

{ ADDRESS: MAIN 0x000936b2 }
procedure LoadBuildingCategoryNames;
{$I-}
type
  PShortString = ^string;
var
  CategoryIndex: Integer;
  DataFile: Text;
  DataLine: string;
  Lines: MAP.PBuildingCategoryNameRows absolute MAP.BuildingCategoryNamesPtr;
begin
  Assign(DataFile, PShortString(@MAP.TextFilesDirectory)^ + 'Auswahl.txt');
  Reset(DataFile);
  ReadLn(DataFile, DataLine);
  for CategoryIndex := 0 to 7 do
  begin
    ReadLn(DataFile, DataLine);
    Lines^[CategoryIndex] := DataLine;
  end;
  Close(DataFile);
end;
{$I+}

{ ADDRESS: MAIN 0x0009375e }
procedure LoadSabotageText;
{$I-}
type
  PShortString = ^string;
var
  DataFile: Text;
  DataLine: string;
begin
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
end;
{$I+}

{ ADDRESS: MAIN 0x0009387c }
procedure LoadErrorMessages;
{$I-}
type
  PShortString = ^string;
var
  MessageIndex: Integer;
  DataFile: Text;
  DataLine: string;
  Lines: GFX.PStatusMessageTable absolute MAP.StatusMessagesPtr;
begin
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
end;
{$I+}
end.
