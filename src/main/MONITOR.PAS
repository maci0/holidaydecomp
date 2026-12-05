unit Monitor;
{ Reconstructed Pascal unit for German code segment 9 (16016 bytes).
  Role: form TFernseher (component count 5).
  Native RTTI and form streams preserve published class members.
  Source ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses WinTypes, MPlayer, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils;

type
  PWordValue = ^Word;

  PPointerSlot = ^Pointer;
  { 9:0x0A54 and 9:0x1FFD share this record: 0x11c = 284 bytes, ten header Words at 0x00..0x12 with 0x00
    and 0x02 the $FFFF empty sentinel, a 255-byte field at 0x14, one pad byte at 0x113, then the eight
    tail bytes 0x114..0x11b, so 20 + 255 + 1 + 8 = 284. Initialisation is per caller and not per type.
    1FFD clears only 0x00..0x12 and FillChars 0x14 for 255 bytes, and never reads the array at all:
    every es:[di + ...] in that body is a store, and its four es:[di] reads are the VMT loads through
    0x6650, 0x666c, 0x6666 and 0x6658, not through 0x663a. 0A54 writes the tail at rel 0x1a0, 0x1a5,
    0x1cd, 0x1d2, 0x2e8, 0x2ed, 0x304 and 0x309 and reads it at rel 0x18b, 0x190, 0x1b8, 0x1bd, 0x344,
    0x355, 0x469, 0x47a, 0x58e, 0x59f, 0x6b3 and 0x6c4, so the split is safe: 0x113 is touched by
    neither body, and every tail read in 0A54 sees either loader zero or a value 0A54 itself stored on
    an earlier call, which is the state the original also has. The one ordering that does matter is the
    head: 0A54 tests 0x00 and 0x02 against $FFFF at rel 0x1e and 0x25, so 1FFD's clear must already have
    run. It does, because 1FFD's only caller is GFX 6:0x36E5 while 0A54's 46 sites sit in DATEN, AUKTION
    and SOUND. }
  TMonitorWordPair = array[0..1] of Word;
  TNewsTimestamp = packed record
    case Byte of
      0: (Words: TMonitorWordPair);
      1: (Value: LongInt);
  end;
  TNewsQueueStorageEntry = packed record
    Timestamp: TNewsTimestamp;
    FirstNameIndex, SecondNameIndex: Integer;
    FirstAmountBits: Pointer;
    SecondAmountBits: Pointer;
    TemplateCode, MessageKind: Integer;
    DateTextBytes: array[0..254] of Byte;
    Pad113: Byte;
    EventPositionBits: Pointer;
    ReturnViewportOriginBits: Pointer;
  end;
  TNewsQueueStorage = array[0..25] of TNewsQueueStorageEntry;
  PNewsQueueStorage = ^TNewsQueueStorage;
  TTVDragStateView = packed record
    UnknownPrefix: array[0..$1D] of Byte;
    WindowLeft, WindowTop, WindowWidth, WindowHeight: Integer;
    UnknownControlFields: array[0..$169] of Byte;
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
procedure WriteNewsMonitorState(var F: file);
procedure ReadNewsMonitorState(var F: file);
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
  TNewsPlaybackView = packed record Pad: Word; Phase: LongInt; end;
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
  TNewsPlaybackView = packed record
    Pad: Word;
    Phase: LongInt;
  end;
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
  TNewsEntryView = packed record
    Stamp: LongInt;
    FirstNameIndex, SecondNameIndex: Word;
    FirstAmount, SecondAmount: LongInt;
    TemplateCode: Integer;
    Kind: Word;
    Tail: array[0..263] of Byte;
  end;
  TNewsQueueView = array[0..25] of TNewsEntryView;
  PNewsQueueView = ^TNewsQueueView;
  TMonitorText = array[0..89, 0..255] of Char;
  PMonitorText = ^TMonitorText;
  TMonitorNames = array[0..8] of string;
  PShortString = ^string;
  TMonitorCurrencyView = packed record Pad: array[0..3] of Byte; Text: PShortString; end;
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
  Queue: PNewsQueueView absolute MAP.NewsQueuePtr;
  Texts: array[0..2] of PMonitorText absolute MAP.NewsTemplateTablePtrs;
  Names: TMonitorNames absolute DATEN.TileOwnerNamesFirstBytes;
  Currency: TMonitorCurrencyView absolute MAP.SharedTextPointerStorage;
begin
  TemplateCharIndex := 1;
  Unused.UnusedTrailingByte := 0;
  FormattedMessage := '';
  Unused.UnusedSecondWord := 0;
  Unused.UnusedFirstWord := 0;
  repeat
    case Texts[Queue^[Index].TemplateCode mod 3]^[Queue^[Index].TemplateCode div 3, TemplateCharIndex] of
      '&':
        begin
          Inc(TemplateCharIndex);
          case Texts[Queue^[Index].TemplateCode mod 3]^[Queue^[Index].TemplateCode div 3, TemplateCharIndex] of
            '1': begin FormattedMessage := FormattedMessage + Names[Queue^[Index].FirstNameIndex]; Inc(TemplateCharIndex);
              end;
            '2': begin FormattedMessage := FormattedMessage + Names[Queue^[Index].SecondNameIndex]; Inc(TemplateCharIndex)
              ; end;
          end;
          FormattedMessage := FormattedMessage + ' ';
        end;
      '}':
        begin
          Inc(TemplateCharIndex);
          case Texts[Queue^[Index].TemplateCode mod 3]^[Queue^[Index].TemplateCode div 3, TemplateCharIndex] of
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
          FormattedMessage := FormattedMessage + Currency.Text^;
          FormattedMessage := FormattedMessage + ' ';
        end;
    else
      FormattedMessage := FormattedMessage + Texts[Queue^[Index].TemplateCode mod 3]^[Queue^[Index].TemplateCode div 3,
        TemplateCharIndex];
    end;
    Inc(TemplateCharIndex);
  until Texts[Queue^[Index].TemplateCode mod 3]^[Queue^[Index].TemplateCode div 3, TemplateCharIndex] = '*';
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
  TNewsEntryView = packed record
    Stamp: LongInt;
    FirstNameIndex, SecondNameIndex: Word;
    FirstAmount, SecondAmount: LongInt;
    TemplateCode: Integer;
    Kind: Word;
    DateText: string;
    EventX, EventY, PreviousViewportX, PreviousViewportY: Word;
  end;
  TNewsQueueView = array[0..25] of TNewsEntryView;
  PNewsQueueView = ^TNewsQueueView;
  TMonitorMediaName = packed record Image, Video, Sound: string[12]; end;
  TMonitorMediaNames = array[0..89] of TMonitorMediaName;
  PMonitorMediaNames = ^TMonitorMediaNames;
  TMonitorHandles = packed record Source, Dest, Back: Word; end;
  TMonitorMarkerPos = packed record Pad: array[0..89] of Byte; X, Y: Integer; end;
  PShortString = ^string;
var
  TV: TFernseher absolute MAP.MonitorFormPtr;
  Back: Graphics.TBitmap absolute MAP.NewsWindowBackgroundBitmap;
  Photo: Graphics.TBitmap absolute MAP.NewsEntryPhotoPtrStorage;
  Marker: Graphics.TBitmap absolute MAP.NewsButtonStripBitmap;
  Handles: TMonitorHandles absolute MAP.NewsCanvasHandleBytes;
  MarkerHandle: Word absolute MAP.NewsButtonStripCanvasHandleStorage;
  MarkerPos: TMonitorMarkerPos absolute KOMPASS.Data1A00_0000;
  Queue: PNewsQueueView absolute MAP.NewsQueuePtr;
  Names: PMonitorMediaNames absolute MAP.NewsMediaNamesPtr;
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
    WinProcs.BitBlt(Handles.Dest, MarkerPos.X, MarkerPos.Y, 32, 32, MarkerHandle, 0, 0, SRCCOPY);
  end;
  GFX.DrawBitmapText(Pointer(TV.tvimage), 9, 192, 38, 135, 0, 1, Queue^[Index].DateText);
  GFX.DrawBitmapText(Pointer(TV.tvimage), 10, 24, 214, 305, 0, 1, FormatNewsMessage(Index));
  TV.tvimage.Refresh;
end;
{$F+}

{ ADDRESS: MAIN 0x00090a54 }
procedure QueueNewsMessage(MessageKind, FirstNameIndex, SecondNameIndex: Word; FirstAmount, SecondAmount, EventPosition:
  LongInt; CenterOnEvent: Boolean);
type
  TNewsEntryView = packed record
    Stamp: LongInt; FirstNameIndex, SecondNameIndex: Word; FirstAmount, SecondAmount: LongInt;
    TemplateCode: Integer; Kind: Word; DateText: string; EventPoint, PreviousViewportOrigin: LongInt;
  end;
  TNewsQueueView = array[0..25] of TNewsEntryView;
  PNewsQueueView = ^TNewsQueueView;
  TMonitorMediaName = packed record Image, Video, Sound: string[12]; end;
  TMonitorMediaNames = array[0..89] of TMonitorMediaName;
  PMonitorMediaNames = ^TMonitorMediaNames;
  TMonitorCoord = packed record X, Y: Word; end;
  TMonitorCategories = packed record
    Kind: array[0..89] of Word;
  end;
var
  Unused, ShiftIndex, SlotIndex: Integer;
  Queue: PNewsQueueView absolute MAP.NewsQueuePtr;
  Names: PMonitorMediaNames absolute MAP.NewsMediaNamesPtr;
  TV: TFernseher absolute MAP.MonitorFormPtr;
  Main: THauptschirm absolute MAP.MainScreenFormPtr;
  Stamp: LongInt absolute MAP.EventClockStorage;
  Coord: LongInt absolute MAP.ViewportOriginX;
  Ticks: LongInt absolute MAP.NewsPlaybackStartTickLowWord;
  Categories: TMonitorCategories absolute KOMPASS.NewsCategoryByMessageKind;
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
  Queue^[MAP.SelectedNewsIndex].PreviousViewportOrigin := Coord;
  Queue^[MAP.SelectedNewsIndex].EventPoint := EventPosition;
  case Categories.Kind[MessageKind] of
    0:
      if DATEN.NewsCategoryFlags01[0] <> 0 then
      begin
        if CenterOnEvent then
        begin
          SCHIRM.RecenterMainMapViewport(TMonitorCoord(Queue^[MAP.SelectedNewsIndex].EventPoint).X,
            TMonitorCoord(Queue^[MAP.SelectedNewsIndex].EventPoint).Y, @SCHIRM.TMainWindowStateView(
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
        Ticks := WinProcs.GetTickCount;
      end;
    1:
      if DATEN.NewsCategoryFlags01[1] <> 0 then
      begin
        if CenterOnEvent then
        begin
          SCHIRM.RecenterMainMapViewport(TMonitorCoord(Queue^[MAP.SelectedNewsIndex].EventPoint).X,
            TMonitorCoord(Queue^[MAP.SelectedNewsIndex].EventPoint).Y, @SCHIRM.TMainWindowStateView(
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
        Ticks := WinProcs.GetTickCount;
      end;
    2:
      if DATEN.NewsCategoryFlags23[0] <> 0 then
      begin
        if CenterOnEvent then
        begin
          SCHIRM.RecenterMainMapViewport(TMonitorCoord(Queue^[MAP.SelectedNewsIndex].EventPoint).X,
            TMonitorCoord(Queue^[MAP.SelectedNewsIndex].EventPoint).Y, @SCHIRM.TMainWindowStateView(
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
        Ticks := WinProcs.GetTickCount;
      end;
    3:
      if DATEN.NewsCategoryFlags23[1] <> 0 then
      begin
        if CenterOnEvent then
        begin
          SCHIRM.RecenterMainMapViewport(TMonitorCoord(Queue^[MAP.SelectedNewsIndex].EventPoint).X,
            TMonitorCoord(Queue^[MAP.SelectedNewsIndex].EventPoint).Y, @SCHIRM.TMainWindowStateView(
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
        Ticks := WinProcs.GetTickCount;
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
        Ticks := WinProcs.GetTickCount;
      end;
  end;
end;


{ ADDRESS: MAIN 0x000912e9 }
procedure ShowNewsEntry(Index: Word);
type
  TNewsEntryView = packed record
    Pad0: array[0..17] of Byte;
    Kind: Word;
    DateText: string;
    EventX, EventY, PreviousViewportX, PreviousViewportY: Word;
  end;
  TNewsQueueView = array[0..25] of TNewsEntryView;
  PNewsQueueView = ^TNewsQueueView;
  PIntegerValue = ^Integer;
  TNewsPlaybackView = packed record Pad: Word; Phase: LongInt; end;
  TMonitorHandles = packed record Source, Dest, Back: Word; end;
  TMonitorLabelBounds = packed record Pad: array[0..129] of Byte; Left, Top, Right, Bottom: Integer; end;
  TMonitorLabelText = string[30];
  PMonitorLabelText = ^TMonitorLabelText;
var
  Base, Pos: TMapPoint;
  Kind, I, J: Integer;
  TV: TFernseher absolute MAP.MonitorFormPtr;
  Queue: PNewsQueueView absolute MAP.NewsQueuePtr;
  Playback: TNewsPlaybackView absolute MAP.NewsPlaybackStateBytes;
  Back: Graphics.TBitmap absolute MAP.NewsTitleBackgroundBitmap;
  Marker: Graphics.TBitmap absolute MAP.NewsButtonStripBitmap;
  MarkerHandle: Word absolute MAP.NewsButtonStripCanvasHandleStorage;
  Handles: TMonitorHandles absolute MAP.NewsCanvasHandleBytes;
  Bounds: TMonitorLabelBounds absolute KOMPASS.Data1A00_0000;
  Ticks: LongInt absolute MAP.NewsPlaybackStartTickLowWord;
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
      GFX.NormalizeMapPoint(MAP.PLongIntValue(@Queue^[Index].EventX)^, Base);
      Kind := DUMMY.ReadBoundedStructureTileKind(Integer(Base.X), Integer(Base.Y));
      for I := 0 to GFX.PMultiTileFootprintTable(MAP.TileRenderDefinitionsPtr)^[Kind].Width - 1 do
        for J := 0 to GFX.PMultiTileFootprintTable(MAP.TileRenderDefinitionsPtr)^[Kind].Height - 1 do
        begin
          Pos.X := Integer(Base.X) + I;
          Pos.Y := Integer(Base.Y) + J;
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
    GFX.DrawBitmapText(Pointer(TV.tvleiimage), 10, 0, 0, Bounds.Right - Bounds.Left,
      0, 1, PMonitorLabelText(MAP.NewsTitleTextPtr)^);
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
    Ticks := WinProcs.GetTickCount;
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
  TMonitorBounds = packed record
    AMin, BMin, AMax, BMax: Integer;
  end;
  TMonitorControlBoundsView = packed record
    Pad: array[0..81] of Byte;
    Rows: array[0..6] of TMonitorBounds;
  end;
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
  TMonitorBoundsEntry = packed record AX, AY, BX, BY: Integer; end;
  TMonitorBounds = packed record
    Pad: array[0..81] of Byte;
    Rows: array[0..6] of TMonitorBoundsEntry;
  end;
  TMonitorHandles = packed record Source, Dest, Back: Word; end;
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
    WinProcs.BitBlt(Handles.Dest, Bounds.Rows[2].AX, Bounds.Rows[2].AY,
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
    WinProcs.BitBlt(Handles.Dest, Bounds.Rows[3].AX, Bounds.Rows[3].AY,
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
    WinProcs.BitBlt(Handles.Dest, Bounds.Rows[4].AX, Bounds.Rows[4].AY,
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
  TNewsEntryView = packed record Pad: array[0..275] of Byte; EventX, EventY, PreviousViewportX, PreviousViewportY: Word; end;
  TNewsQueueView = array[0..25] of TNewsEntryView;
  PNewsQueueView = ^TNewsQueueView;
  TNewsPlaybackView = packed record Pad: Word; Phase: LongInt; end;
var
  Queue: PNewsQueueView absolute MAP.NewsQueuePtr;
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
  TMonitorHandles = packed record Source, Dest, Back: Word; end;
  TMonitorLabelBounds = packed record
    Pad: array[0..129] of Byte;
    Left, Top, Right, Bottom: Integer;
  end;
  TMonitorLabelText = string[30];
  PMonitorLabelText = ^TMonitorLabelText;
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
  GFX.DrawBitmapText(Pointer(TV.tvleiimage), 10, 0, 0, Bounds.Right - Bounds.Left,
    0, 1, PMonitorLabelText(MAP.NewsTitleTextPtr)^);
  TV.tvleiimage.Refresh;
  if MAP.NewsMonitorCloseRequested = 0 then
    DrawNewsEntry(MAP.SelectedNewsIndex);
  MAP.NewsMonitorInputReady := 1;
end;

{ ADDRESS: MAIN 0x00091b3e }
procedure UpdateNewsMonitorPlayback;
type
  TNewsEntryView = packed record
    Pad0: array[0..17] of Byte; Kind: Word; DateText: string;
    EventX, EventY, PreviousViewportX, PreviousViewportY: Word;
  end;
  TNewsQueueView = array[0..25] of TNewsEntryView;
  PNewsQueueView = ^TNewsQueueView;
  TMonitorMediaName = packed record Image, Video, Sound: string[12]; end;
  TMonitorMediaNames = array[0..89] of TMonitorMediaName;
  PMonitorMediaNames = ^TMonitorMediaNames;
  TMonitorHandles = packed record Source, Dest, Back: Word; end;
  TNewsPlaybackView = packed record SpriteCanvasHandle: Word; Phase: LongInt; end;
  TMonitorFarWords = packed record Offset, Selector: Word; end;
var
  TV: TFernseher absolute MAP.MonitorFormPtr;
  Queue: PNewsQueueView absolute MAP.NewsQueuePtr;
  Names: PMonitorMediaNames absolute MAP.NewsMediaNamesPtr;
  Ticks: LongInt absolute MAP.NewsPlaybackStartTickLowWord;
  Handles: TMonitorHandles absolute MAP.NewsCanvasHandleBytes;
  Playback: TNewsPlaybackView absolute MAP.NewsPlaybackStateBytes;
  Sprite: Graphics.TBitmap absolute MAP.NewsAnimationBitmap;
  Mixer: TMonitorFarWords absolute MAP.NewsVolume;
begin
  if MAP.NewsAutoPlaybackActive = 1 then
  begin
    if (WinProcs.GetTickCount - Ticks >= 3000) and (MAP.NewsSpeechStartStateBytes[0] = 0) then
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
    else if WinProcs.GetTickCount - Ticks >= 6000 then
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
  PLongIntValue = ^LongInt;
  TMonitorHeader = string[30];
  PMonitorHeader = ^TMonitorHeader;
  TMonitorPlane = array[0..89] of string;
  PMonitorPlane = ^TMonitorPlane;
  TMonitorNameRow = packed record
    FileName, FilmName, SoundName: string[12];
  end;
  TMonitorNameRows = array[0..89] of TMonitorNameRow;
  PMonitorNameRows = ^TMonitorNameRows;
var
  Unused128: array[0..127] of Byte;
  I, J: Word;
  Line: string;
  F: Text;
  ScreenHeight: Integer absolute MAP.DisplayHeight;
  ScreenWidth: Integer absolute MAP.DisplayWidth;
  Templates: array[0..2] of PMonitorPlane absolute MAP.NewsTemplateTablePtrs;
  MonitorBackground: Graphics.TBitmap absolute MAP.NewsWindowBackgroundBitmap;
  PresenterAnimation: Graphics.TBitmap absolute MAP.NewsAnimationBitmap;
  MonitorButtonStrip: Graphics.TBitmap absolute MAP.NewsButtonStripBitmap;
  MonitorTitleBackground: Graphics.TBitmap absolute MAP.NewsTitleBackgroundBitmap;
begin
  for I := 0 to 2 do GetMem(Templates[I], SizeOf(TMonitorPlane));
  GetMem(MAP.NewsTitleTextPtr, SizeOf(TMonitorHeader));
  Assign(F, PShortString(@MAP.TextFilesDirectory)^ + 'nachrich.txt');
  Reset(F);
  ReadLn(F, Line);
  PMonitorHeader(MAP.NewsTitleTextPtr)^ := Line;
  for I := 0 to 89 do
    for J := 0 to 2 do
    begin
      ReadLn(F, Line);
      Templates[J]^[I] := Line;
    end;
  Close(F);
  GetMem(MAP.NewsMediaNamesPtr, SizeOf(TMonitorNameRows));
  GetMem(MAP.NewsQueuePtr, SizeOf(TNewsQueueStorage));
  Assign(F, MAP.GameDataDirectory + 'filename.dat');
  Reset(F);
  for I := 0 to 89 do
  begin
    ReadLn(F, Line);
    PMonitorNameRows(MAP.NewsMediaNamesPtr)^[I].FileName := Line;
  end;
  Close(F);
  Assign(F, MAP.GameDataDirectory + 'filmname.dat');
  Reset(F);
  for I := 0 to 89 do
  begin
    ReadLn(F, Line);
    PMonitorNameRows(MAP.NewsMediaNamesPtr)^[I].FilmName := Line;
  end;
  Close(F);
  Assign(F, MAP.GameDataDirectory + 'sounname.dat');
  Reset(F);
  for I := 0 to 89 do
  begin
    ReadLn(F, Line);
    PMonitorNameRows(MAP.NewsMediaNamesPtr)^[I].SoundName := Line;
  end;
  Close(F);
  for I := 0 to 25 do
  begin
    PNewsQueueStorage(MAP.NewsQueuePtr)^[I].Timestamp.Value := -1;
    PNewsQueueStorage(MAP.NewsQueuePtr)^[I].FirstNameIndex := 0;
    PNewsQueueStorage(MAP.NewsQueuePtr)^[I].SecondNameIndex := 0;
    PNewsQueueStorage(MAP.NewsQueuePtr)^[I].FirstAmountBits := nil;
    PNewsQueueStorage(MAP.NewsQueuePtr)^[I].SecondAmountBits := nil;
    PNewsQueueStorage(MAP.NewsQueuePtr)^[I].TemplateCode := 0;
    PNewsQueueStorage(MAP.NewsQueuePtr)^[I].MessageKind := 0;
    PShortString(@PNewsQueueStorage(MAP.NewsQueuePtr)^[I].DateTextBytes)^ := 'kein Datum';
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
type
  TMonitorHeader = string[30];
  TMonitorPlane = array[0..89] of string;
  TMonitorNameRow = packed record
    FileName, FilmName, SoundName: string[12];
  end;
  TMonitorNameRows = array[0..89] of TMonitorNameRow;
var
  I: Word;
begin
  for I := 0 to 2 do
    FreeMem(MAP.NewsTemplateTablePtrs[I], SizeOf(TMonitorPlane));
  FreeMem(MAP.NewsMediaNamesPtr, SizeOf(TMonitorNameRows));
  FreeMem(MAP.NewsQueuePtr, SizeOf(TNewsQueueStorage));
  FreeMem(MAP.NewsTitleTextPtr, SizeOf(TMonitorHeader));
  TObject(MAP.NewsWindowBackgroundBitmap).Free;
  TObject(MAP.NewsTitleBackgroundBitmap).Free;
  TObject(MAP.NewsButtonStripBitmap).Free;
  TObject(MAP.NewsAnimationBitmap).Free;
end;

{ ADDRESS: MAIN 0x00092524 }
procedure WriteNewsMonitorState(var F: file);
{$I-}
begin
  BlockWrite(F, MAP.LatestNewsSlotIndex, 2);
  BlockWrite(F, MAP.NewsQueueEmptyFlag, 1);
  BlockWrite(F, MAP.SelectedNewsIndex, 2);
  BlockWrite(F, PNewsQueueStorage(MAP.NewsQueuePtr)^, SizeOf(TNewsQueueStorage));
  BlockWrite(F, MAP.NewsWindowLeft, 4);
  BlockWrite(F, MAP.NewsCenterOnEvent, 1);
  BlockWrite(F, MAP.NewsPressedRegionStorage[0], 1);
  BlockWrite(F, MAP.NewsMonitorCloseRequested, 1);
  BlockWrite(F, MAP.NewsMonitorInputReady, 1);
end;
{$I+}

{ ADDRESS: MAIN 0x000925ea }
procedure ReadNewsMonitorState(var F: file);
{$I-}
begin
  BlockRead(F, MAP.LatestNewsSlotIndex, 2);
  BlockRead(F, MAP.NewsQueueEmptyFlag, 1);
  BlockRead(F, MAP.SelectedNewsIndex, 2);
  BlockRead(F, PNewsQueueStorage(MAP.NewsQueuePtr)^, SizeOf(TNewsQueueStorage));
  BlockRead(F, MAP.NewsWindowLeft, 4);
  BlockRead(F, MAP.NewsCenterOnEvent, 1);
  BlockRead(F, MAP.NewsPressedRegionStorage[0], 1);
  BlockRead(F, MAP.NewsMonitorCloseRequested, 1);
  BlockRead(F, MAP.NewsMonitorInputReady, 1);
end;
{$I+}


{ ADDRESS: MAIN 0x000926b0 }
procedure TFernseher.FormShow;
begin
end;

{ ADDRESS: MAIN 0x000926f6 }
procedure TFernseher.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
type
  TNewsEntryView = packed record
    Pad: array[0..275] of Byte;
    EventX, EventY, PreviousViewportX, PreviousViewportY: Word;
  end;
  TNewsQueueView = array[0..25] of TNewsEntryView;
  PNewsQueueView = ^TNewsQueueView;
  TNewsPlaybackView = packed record Pad: Word; Phase: LongInt; end;
var
  Queue: PNewsQueueView absolute MAP.NewsQueuePtr;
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
  F: file;
  Header: array[0..255] of Byte;
begin
  Assign(F, FileName);
  Reset(F, 1);
  BlockRead(F, Header, 6);
  STATEIO.ReadCoreGameState(F);
  SCHLUSS.ReadRegionState(F);

{$IFDEF ENGLISH}
SESSION.ReadEconomyAndWindowStates
{$ELSE}
DATEN.ReadEconomyAndWindowStates
{$ENDIF}
(F);
  ABRECHNE.ReadAccountingStateFromFile(F);
  ANIM.ReadAnimationState(F);
  AUKTION.ReadAuctionState(F);
  BAUMENU.ReadBuildMenuState(F, BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));

{$IFDEF ENGLISH}
MAPTOOLS.ReadStateHook
{$ELSE}
SABOTAGE.ReadStateHook
{$ENDIF}
(F);

{$IFDEF ENGLISH}
SESSION.ReadModeButtonStates
{$ELSE}
DATEN.ReadModeButtonStates
{$ENDIF}
(F);
  BAUEN.ReadBuildState(F);
  DARSTELL.ReadRenderState(F);
  DATMENU.ReadStateHook(F);

{$IFDEF ENGLISH}
TIMEEVNT.ReadTimedEventsState
{$ELSE}
DATEN.ReadTimedEventsState
{$ENDIF}
(F);
  GELDMENU.ReadFinanceWindowState(F, GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
  GFX.ReadGameCalendar(F);
  BAUMENU.ReadCursorState(F);

{$IFDEF ENGLISH}
MIDIPLAY.ReadStateHook
{$ELSE}
BAUMENU.ReadStateHook
{$ENDIF}
(F);
  MONITOR.ReadNewsMonitorState(F);

{$IFDEF ENGLISH}
SESSION.ReadStateHook
{$ELSE}
BACKGROU.ReadStateHook
{$ENDIF}
(F);
  SCHIRM.ReadMainWindowState(F, PMonitorStateFile(MAP.MainScreenFormPtr)^);

{$IFDEF ENGLISH}
WAVEFX.ReadStateHook
{$ELSE}
SOUND.ReadStateHook
{$ENDIF}
(F);
  WORLDOBJ.ReadFinanceAndStatisticsState(@F);
  UBERMENU.ReadConstructionDragState(F);

{$IFDEF ENGLISH}
COMMONTX.ReadStateHook
{$ELSE}
ENDE.ReadStateHook
{$ENDIF}
(F);
  UEMAP2.ReadOverviewWindowState(F, UEMAP2.TOverviewWindowView(MAP.OverviewMapFormPtr^));
  SOUND.ReadSoundEventState(F);
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x00092bae }
procedure SaveGameToFile(FileName: string);
{$I-}
type
  PMonitorStateFile = ^TMainWindowStateView;
var
  F: file;
begin
  Assign(F, FileName);
  Rewrite(F, 1);
  BlockWrite(F, DATEN.GameSaveVersionBytes, 6);
  STATEIO.WriteCoreGameState(F);
  SCHLUSS.WriteRegionState(F);

{$IFDEF ENGLISH}
SESSION.WriteEconomyAndWindowStates
{$ELSE}
DATEN.WriteEconomyAndWindowStates
{$ENDIF}
(F);
  ABRECHNE.WriteAccountingStateToFile(F);
  ANIM.WriteAnimationState(F);
  AUKTION.WriteAuctionState(F);
  BAUMENU.WriteBuildMenuState(F, BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));

{$IFDEF ENGLISH}
MAPTOOLS.WriteStateHook
{$ELSE}
SABOTAGE.WriteStateHook
{$ENDIF}
(F);

{$IFDEF ENGLISH}
SESSION.WriteModeButtonStates
{$ELSE}
DATEN.WriteModeButtonStates
{$ENDIF}
(F);
  BAUEN.WriteBuildState(F);
  DARSTELL.WriteRenderState(F);
  DATMENU.WriteStateHook(F);
  Close(F);
  Reset(F, 1);
  Seek(F, FileSize(F));

{$IFDEF ENGLISH}
TIMEEVNT.WriteTimedEventsState
{$ELSE}
DATEN.WriteTimedEventsState
{$ENDIF}
(F);
  GELDMENU.WriteFinanceWindowState(F, GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
  GFX.WriteGameCalendar(F);
  BAUMENU.WriteCursorState(F);

{$IFDEF ENGLISH}
MIDIPLAY.WriteStateHook
{$ELSE}
BAUMENU.WriteStateHook
{$ENDIF}
(F);
  MONITOR.WriteNewsMonitorState(F);

{$IFDEF ENGLISH}
SESSION.WriteStateHook
{$ELSE}
BACKGROU.WriteStateHook
{$ENDIF}
(F);
  SCHIRM.WriteMainWindowState(F, PMonitorStateFile(MAP.MainScreenFormPtr)^);

{$IFDEF ENGLISH}
WAVEFX.WriteStateHook
{$ELSE}
SOUND.WriteStateHook
{$ENDIF}
(F);
  WORLDOBJ.WriteFinanceAndStatisticsState(@F);
  UBERMENU.WriteConstructionDragState(F);

{$IFDEF ENGLISH}
COMMONTX.WriteStateHook
{$ELSE}
ENDE.WriteStateHook
{$ENDIF}
(F);
  UEMAP2.WriteOverviewWindowState(F, POverviewWindowView(MAP.OverviewMapFormPtr)^);
  SOUND.WriteSoundEventState(F);
  Close(F);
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
  F: file;
  { Logical $2e00..$31d6 spans adjacent DATAVAL chunks; no second storage. }
  Headers: TMonitorMapHeaders absolute SCHLUSS.Data2E00;
begin
  Assign(F, FileName);
  Rewrite(F, 1);
  BlockWrite(F, Headers.BeforeMap, SizeOf(TMonitorMapHeader));
  STATEIO.WriteTerrainSnapshot(F);
  BlockWrite(F, Headers.AfterMap, SizeOf(TMonitorMapHeader));
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x00092dff }
procedure LoadBuildingPositions;
{$I-}
type
  PShortString = ^string;
  TBuildingPositionRows = array[0..672, 0..11] of Word;
  PBuildingPositionRows = ^TBuildingPositionRows;
var
  I: Integer;
  J: ShortInt;
  F: Text;
  S: string;
  Rows: PBuildingPositionRows absolute MAP.BuildingPositionPointerStorage;
begin
  Assign(F, MAP.GameDataDirectory + 'Hauspos.dat');
  Reset(F);
  for I := 0 to 672 do
  begin
    if not Eof(F) then
      ReadLn(F, S);
    for J := 0 to 11 do
    begin
      Rows^[I, J] := StrToInt(Copy(S, 1, 5));
      Delete(S, 1, 5);
    end;
  end;
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x00092ed8 }
procedure LoadBuildingNumbers;
{$I-}
type
  PShortString = ^string;
  TBuildingNumberRows = array[0..126, 0..7] of Word;
  PBuildingNumberRows = ^TBuildingNumberRows;
var
  I: Integer;
  J: ShortInt;
  F: Text;
  S: string;
  Rows: PBuildingNumberRows absolute MAP.TileRenderDefinitionsPtr;
begin
  Assign(F, MAP.GameDataDirectory + 'HausNr.dat');
  Reset(F);
  for I := 0 to 126 do
  begin
    if not Eof(F) then
      ReadLn(F, S)
    else
      Halt(0);
    for J := 0 to 7 do
    begin
      Rows^[I, J] := StrToInt(Copy(S, 1, 5));
      Delete(S, 1, 5);
    end;
  end;
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x00092fbd }
procedure LoadGroupPositions;
{$I-}
type
  PShortString = ^string;
  TGroupPositionRows = array[0..140, 0..5] of Word;
  PGroupPositionRows = ^TGroupPositionRows;
  TMonitorSlots = packed record
    Pad: array[0..5] of Byte;
    Rows: PGroupPositionRows;
  end;
var
  I: Integer;
  J: Integer;
  F: Text;
  S: string;
  Slots: TMonitorSlots absolute MAP.GraphicResourceStorage;
begin
  Assign(F, MAP.GameDataDirectory + 'grounpos.dat');
  Reset(F);
  for I := 0 to 140 do
  begin
    if not Eof(F) then
      ReadLn(F, S);
    for J := 0 to 5 do
    begin
      Slots.Rows^[I, J] := StrToInt(Copy(S, 1, 5));
      Delete(S, 1, 5);
    end;
  end;
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x00093098 }
procedure LoadGroundNumbers;
{$I-}
type
  PShortString = ^string;
  TGroundNumberRows = array[0..94, 0..1] of Word;
  PGroundNumberRows = ^TGroundNumberRows;
var
  I: Integer;
  J: ShortInt;
  F: Text;
  S: string;
  Rows: PGroundNumberRows absolute MAP.GroundNumberTablePtr;
begin
  Assign(F, MAP.GameDataDirectory + 'groundNr.dat');
  Reset(F);
  for I := 0 to 94 do
  begin
    if not Eof(F) then
      ReadLn(F, S);
    for J := 0 to 1 do
    begin
      Rows^[I, J] := StrToInt(Copy(S, 1, 5));
      Delete(S, 1, 5);
    end;
  end;
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x00093172 }
procedure LoadGraphicPositions;
{$I-}
type
  PShortString = ^string;
  TGraphicPositionRows = array[0..132, 0..5] of Word;
  PGraphicPositionRows = ^TGraphicPositionRows;
  TMonitorSlots = packed record
    Pad: array[0..1] of Byte;
    Rows: PGraphicPositionRows;
  end;
var
  I: Integer;
  J: Integer;
  F: Text;
  S: string;
  Slots: TMonitorSlots absolute MAP.GraphicResourceStorage;
begin
  Assign(F, MAP.GameDataDirectory + 'gfxpos.dat');
  Reset(F);
  for I := 0 to 132 do
  begin
    if not Eof(F) then
      ReadLn(F, S)
    else
      Halt(0);
    for J := 0 to 5 do
    begin
      Slots.Rows^[I, J] := StrToInt(Copy(S, 1, 5));
      Delete(S, 1, 5);
    end;
  end;
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x00093256 }
procedure LoadRoadPositions;
{$I-}
type
  PShortString = ^string;
  TRoadPositionRows = array[0..44, 0..5] of Word;
  PRoadPositionRows = ^TRoadPositionRows;
var
  I: Integer;
  J: Integer;
  F: Text;
  S: string;
  Rows: PRoadPositionRows absolute MAP.TerrainPositionPointerStorage;
begin
  Assign(F, MAP.GameDataDirectory + 'straspos.dat');
  Reset(F);
  for I := 0 to 44 do
  begin
    if not Eof(F) then
      ReadLn(F, S)
    else
      Halt(0);
    for J := 0 to 5 do
    begin
      Rows^[I, J] := StrToInt(Copy(S, 1, 5));
      Delete(S, 1, 5);
    end;
  end;
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x00093339 }
procedure LoadRiverPositions;
{$I-}
type
  PShortString = ^string;
  TRiverPositionRows = array[0..39, 0..5] of Word;
  PRiverPositionRows = ^TRiverPositionRows;
  TMonitorSlots = packed record
    Pad: array[0..3] of Byte;
    Rows: PRiverPositionRows;
  end;
var
  I: Integer;
  J: Integer;
  F: Text;
  S: string;
  Slots: TMonitorSlots absolute MAP.TerrainPositionPointerStorage;
begin
  Assign(F, MAP.GameDataDirectory + 'Flusspos.dat');
  Reset(F);
  for I := 0 to 39 do
  begin
    if not Eof(F) then
      ReadLn(F, S)
    else
      Halt(0);
    for J := 0 to 5 do
    begin
      Slots.Rows^[I, J] := StrToInt(Copy(S, 1, 5));
      Delete(S, 1, 5);
    end;
  end;
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x0009341c }
procedure LoadBuildingPrices;
{$I-}
type
  PShortString = ^string;
  TBuildingPriceRows = array[0..126, 0..3] of LongInt;
  PBuildingPriceRows = ^TBuildingPriceRows;
var
  I: Integer;
  J: ShortInt;
  F: Text;
  UnusedLine: string;
  Rows: PBuildingPriceRows absolute MAP.BuildingPricesPtr;
begin
{$IFDEF ENGLISH}
  Assign(F, MAP.UpgradeDirectoryPath + 'Hausprei.dat');
{$ELSE}
  Assign(F, MAP.GameDataDirectory + 'Hausprei.dat');
{$ENDIF}
  Reset(F);
  for I := 0 to 126 do
  begin
    for J := 0 to 2 do
      Read(F, Rows^[I, J]);
    Rows^[I, 3] := Rows^[I, 2];
    ReadLn(F);
  end;
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x000934ee }
procedure LoadBuildingData;
{$I-}
type
  PShortString = ^string;
  TBuildingAttributeRows = array[0..126, 0..9] of Word;
  PBuildingAttributeRows = ^TBuildingAttributeRows;
var
  I: Integer;
  J: ShortInt;
  F: Text;
  UnusedLine: string;
  Rows: PBuildingAttributeRows absolute MAP.BuildingAttributesPtr;
begin
  Assign(F, MAP.GameDataDirectory + 'Hausdata.dat');
  Reset(F);
  for I := 0 to 126 do
  begin
    for J := 0 to 9 do
      Read(F, Rows^[I, J]);
    ReadLn(F);
  end;
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x0009358f }
procedure LoadBuildingNames;
{$I-}
type
  PShortString = ^string;
  TMonitorLines = array[0..126] of string;
  PMonitorLines = ^TMonitorLines;
var
  I: Integer;
  F: Text;
  S: string;
  Done: Boolean;
  First: PMonitorLines absolute MAP.BuildingShortNamesPtr;
  Second: PMonitorLines absolute MAP.BuildingLongNamesPtr;
begin
  Assign(F, PShortString(@MAP.TextFilesDirectory)^ + 'HausName.txt');
  Reset(F);
  I := 0;
  Done := False;
  repeat
    ReadLn(F, S);
    if (S[1] = '*') and (S[2] = '*') and (S[3] = '*') then
      Done := True
    else if I <= 126 then
    begin
      First^[I] := S;
      Inc(I);
    end;
  until Done;
  I := 0;
  Done := False;
  repeat
    ReadLn(F, S);
    if ((S[1] = '*') and (S[2] = '*') and (S[3] = '*')) or (I > 126) then
      Done := True
    else
    begin
      Second^[I] := S;
      Inc(I);
    end;
  until Done;
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x000936b2 }
procedure LoadBuildingCategoryNames;
{$I-}
type
  PShortString = ^string;
  TMonitorLines = array[0..7] of string;
  PMonitorLines = ^TMonitorLines;
var
  I: Integer;
  F: Text;
  S: string;
  Lines: PMonitorLines absolute MAP.BuildingCategoryNamesPtr;
begin
  Assign(F, PShortString(@MAP.TextFilesDirectory)^ + 'Auswahl.txt');
  Reset(F);
  ReadLn(F, S);
  for I := 0 to 7 do
  begin
    ReadLn(F, S);
    Lines^[I] := S;
  end;
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x0009375e }
procedure LoadSabotageText;
{$I-}
type
  PShortString = ^string;
var
  F: Text;
  S: string;
begin
  Assign(F, PShortString(@MAP.TextFilesDirectory)^ + 'Sabotext.txt');
  Reset(F);
  ReadLn(F, S);
  ReadLn(F, S);
  PShortString(MAP.SharedTextPointers.SabotageHeadingPtr)^ := S;
  ReadLn(F, S);
  ReadLn(F, S);
  PShortString(MAP.SharedTextPointers.SabotageCancelPtr)^ := S;
  ReadLn(F, S);
  ReadLn(F, S);
  PShortString(MAP.SharedTextPointers.SabotageApplyPtr)^ := S;
  Close(F);
end;
{$I+}

{ ADDRESS: MAIN 0x0009387c }
procedure LoadErrorMessages;
{$I-}
type
  PShortString = ^string;
  TMonitorLines = array[1..31] of string;
  PMonitorLines = ^TMonitorLines;
var
  I: Integer;
  F: Text;
  S: string;
  Lines: PMonitorLines absolute MAP.StatusMessagesPtr;
begin
  Assign(F, PShortString(@MAP.TextFilesDirectory)^ + 'Fehler.txt');
  Reset(F);
  for I := 1 to 31 do
    if not Eof(F) then
    begin
      ReadLn(F, S);
      Delete(S, 1, 3);
      Lines^[I] := S;
    end
    else
      Halt(0);
  Close(F);
end;
{$I+}
end.
