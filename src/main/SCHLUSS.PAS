unit Schluss;
{ Pascal reconstruction of German code segment 13 (13061 bytes).
  Role: form TSchlussform (component count 6), plus the region, region-child and placement lists
  and the region state that saved games read and write.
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

uses MPlayer, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, OPTIONEN, DATEN, UIBASE;

type
  TEndingResumeButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  TEndingScoresButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  TEndingQuitButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  TEndingStartMenuButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  TEndingCloseButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;
  TMidiPlaylistNamesView = packed record
    Prefix: array[0..469] of Byte;
    TrackFileNames: array[0..6] of string[12];
  end;
  PRegionChildCoordinatesView = ^TRegionChildCoordinatesView;
  TRegionChildCoordinatesView = packed record
    StructureKind, WeightedTargetPercent, DistanceLookupValue: Byte;
    case Boolean of
      False: (X, Y: Word; Condition: Byte; Next: PRegionChildCoordinatesView);
      True: (SignedX, SignedY: SmallInt);
  end;
  PRegionChildReference = ^TRegionChildReference;
  TRegionChildReference = packed record
    Child: PRegionChildCoordinatesView;
    Next: PRegionChildReference;
  end;
const
  FirstRegionChildNodeBytes = 44;
  SecondRegionChildNodeBytes = 27;
  PlacementNodeBytes = 13;
type
  PPlacementNode = ^TPlacementNode;
  TPlacementNode = packed record
    UnreadPrefixByte: Byte;
    case Boolean of
      False:
        (CellX, CellY: SmallInt;
          case Boolean of
            False: (TicksRemaining: Word; Kind, CategoryIndex: Byte; Next: PPlacementNode);
            True: (SignedTicksRemaining: SmallInt; ReservedKind: Byte; SignedCategoryIndex: ShortInt));
      True: (PackedPosition: LongInt);
  end;
const
  PlacementNodeSizeCheck = 1 div Ord(SizeOf(TPlacementNode) = PlacementNodeBytes);
type
  PRegionState = ^TRegionState;
  TRegionState = packed record
    RegionId: SmallInt;
    ClassNineOrTenTileCount, TileCountBalancePercent, CompositePercent: Byte;
    BandCompositePercents: array[0..9] of Byte;
    WeightedMeanPercent: Byte;
    BandScoreInputs: array[0..9] of Byte;
    RequestedTotal, AllowedTotal: LongInt;
    Board0: DATEN.TRegionStatistics;
    Board1: DATEN.TRegionStatistics;
    Board2: DATEN.TRegionStatistics;
    Board3: DATEN.TRegionStatistics;
    LandTileCount, PalmAndFootprintCount, SecondaryRegionCount: Word;
    FirstChildReferences: PRegionChildReference;
    SecondChildReferences: PRegionChildReference;
    Next: PRegionState;
  end;
  PPointerSlot = ^Pointer;
  TEndingBitmapView = packed record
    Pad: array[1..VclFormBytes + 24] of Byte;
    SummaryBitmap: TObject;
    MovieFrameBitmap: TObject;
    SummaryButtonBitmap: TObject;
    PressedSummaryButtonBitmap: TObject;
  end;
  PEndingBitmapView = ^TEndingBitmapView;
  TEndingSummaryButtonView = packed record
    Dispatch: OPTIONEN.TControlDispatchView;
    Pressed: Byte;
    NormalBitmap, PressedBitmap: Pointer;
    Text: string;
    FontIndex: Word;
  end;
  TEndingSummaryLabelView = packed record
    Dispatch: OPTIONEN.TControlDispatchView;
    Text: string;
    TextAlignment, FontIndex: Word;
  end;
  TEndingWindowView = packed record
    FormFields: array[1..VclFormBytes] of Byte;
    Bild: TImage;
    Panel1: TPanel;
    Filmplayer: TMediaPlayer;
    Timer1: TTimer;
    MusikPlayer: TMediaPlayer;
    Image1: TImage;
    Bitmaps: array[0..3] of TBitmap;
    SummaryButtons: array[1..5] of TEndingSummaryButtonView;
    SummaryLabels: array[1..8] of TEndingSummaryLabelView;
    MusicWasEnabled, MovieExitMode, FilmPlaying, MusicActive: Byte;
  end;
  PEndingWindowView = ^TEndingWindowView;
procedure LoadEndingText(var Window: TEndingWindowView);
procedure InitializeEndingWindow(var Window: TEndingWindowView);
procedure FreeEndingWindowBitmaps(var BitmapView: TEndingBitmapView);
procedure PlayQuitMovie(var WindowView: TEndingWindowView);
procedure ShowQuitMovie(EndingForm: Pointer);
procedure ShowGameOutcomeMovie(var WindowView: TEndingWindowView);
procedure ShowEndingSummary(var WindowView: TEndingWindowView);
procedure CloseEndingWindow(var WindowView: TEndingWindowView);
procedure FinishEndingMovie(var WindowView: TEndingWindowView);
procedure ResetFirstRegionChildList;
procedure ResetSecondRegionChildList;
procedure ResetPlacementList;
procedure ResetFirstRegionChildReferences(var Head: PRegionChildReference);
procedure ResetSecondRegionChildReferences(var Head: PRegionChildReference);
procedure AddFirstRegionChild(TileX, TileY, StructureKind: Byte);
procedure AddSecondRegionChild(TileX, TileY, StructureKind: Byte);
procedure AddPlacementNode(TileX, TileY, StructureKind, PlacementCategoryIndex: Byte);
procedure PrependFirstRegionChildReference(var Head: PRegionChildReference; ChildNode: PRegionChildCoordinatesView);
procedure PrependSecondRegionChildReference(var Head: PRegionChildReference; ChildNode: PRegionChildCoordinatesView);
procedure AppendFirstRegionChildReferences(var Head: PRegionChildReference; SourceHead: PRegionChildReference);
procedure AppendSecondRegionChildReferences(var Head: PRegionChildReference; SourceHead: PRegionChildReference);
procedure RemoveFirstRegionChildAtTile(TileX, TileY: Byte);
procedure RemoveSecondRegionChildAtTile(TileX, TileY: Byte);
procedure RemovePlacementNode(Placement: Pointer);
procedure RemoveFirstRegionChildReference(var Head: PRegionChildReference; ChildNode: PRegionChildCoordinatesView);
procedure RemoveSecondRegionChildReference(var Head: PRegionChildReference; ChildNode: PRegionChildCoordinatesView);
procedure FreeFirstRegionChildList;
procedure FreeSecondRegionChildList;
procedure FreePlacementList;
procedure FreeFirstRegionChildReferences(var Head: PRegionChildReference);
procedure FreeSecondRegionChildReferences(var Head: PRegionChildReference);
function FindRegionById(RegionId: Word): PRegionState;
function CreateRegion: Word;
function MergeRegions(TargetId, SourceId: Word): Word;
procedure RemoveRegionAndCompactIds(RegionId: Word);
procedure InitializeRegionList;
procedure FreeRegionList;
procedure ReadRegionState(var StateFile: file);
procedure WriteRegionState(var StateFile: file);

type
  TSchlussform = class(TForm)
    Bild: TImage;
    Panel1: TPanel;
    Filmplayer: TMediaPlayer;
    Timer1: TTimer;
    MusikPlayer: TMediaPlayer;
    Image1: TImage;
  private
    EndingBitmaps: array[0..3] of TBitmap;
    SummaryButtons: array[1..5] of TEndingSummaryButtonView;
{$IFDEF HD_WIN32}
    SummaryLabelsAndFlags: array[1..8 * SizeOf(TEndingSummaryLabelView) + 4] of Byte;
{$ELSE}
    SummaryLabelsAndFlags: array[0..2171] of Byte;
{$ENDIF}
  published
    procedure BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure Timer1Timer(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure Panel1Click(Sender: TObject);
  end;

{$I SCHLUSS.INC}

implementation

{$IFDEF ENGLISH}
uses {$IFDEF HD}HDVIEW, {$ENDIF}{$IFDEF MULTIPLAYER}LANGAME, {$ENDIF}
  HELP, ABRECHNE, MIDIPLAY, BAUMENU, SCHIRM, ENDE, WASNUN, PAUSE, GFX, GAMELOAD, DATMENU,
  MONITOR, WAVEFX, HIGHSCOR, GELDMENU, SOUND, MAP{$IFDEF FILM_END_CHECK}, BACKGROU{$ENDIF};
{$ELSE}
uses ABRECHNE, BAUMENU, SCHIRM, ENDE, GFX, DATMENU, MONITOR, HIGHSCOR, GELDMENU, WASNUN, PAUSE,
  HELP, SOUND, MAP{$IFDEF FILM_END_CHECK}, BACKGROU{$ENDIF};
{$ENDIF}

var
  EndingWindow: TSchlussform absolute MAP.EndingFormPtr;

{ ADDRESS: MAIN 0x000d0180 }
procedure TEndingResumeButton.Activate;
begin
  CloseEndingWindow(PEndingWindowView(EndingWindow)^);
  TControl(MAP.MainScreenFormPtr).BringToFront;
  SCHIRM.ResumeMainAnimationTimer;
  if PEndingWindowView(EndingWindow)^.MusicWasEnabled <> 0 then
    {$IFDEF ENGLISH}MIDIPLAY{$ELSE}BAUMENU{$ENDIF}.StartMusicPlayback;
end;

{ ADDRESS: MAIN 0x000d01b3 }
procedure TEndingScoresButton.Activate;
begin
  TControl(MAP.HighscoreFormPtr).Enabled := True;
  EndingWindow.Enabled := False;
  HIGHSCOR.ShowHighScoreWindow(DATMENU.PHighScoreFormView(MAP.HighscoreFormPtr)^);
end;

{ ADDRESS: MAIN 0x000d01df }
procedure TEndingQuitButton.Activate;
begin
  EndingWindow.Bild.Hide;
  PlayQuitMovie(PEndingWindowView(EndingWindow)^);
end;

{ ADDRESS: MAIN 0x000d0201 }
procedure TEndingStartMenuButton.Activate;
begin
  CloseEndingWindow(PEndingWindowView(EndingWindow)^);
  DATEN.ReturnToStartMenu;
end;

{ ADDRESS: MAIN 0x000d0218 }
procedure TEndingCloseButton.Activate;
begin
  EndingWindow.Bild.Hide;
  PlayQuitMovie(PEndingWindowView(EndingWindow)^);
end;

{$I-}
{ ADDRESS: ENGLISH 0x000e0294 }
{ ADDRESS: MAIN 0x000d0288 }
procedure LoadEndingText(var Window: TEndingWindowView);
var
  CaptionFile: Text;
  TextLine: string;
  Score: DATEN.TEndingScoreStateView absolute DATEN.EndingScoreState;

{$F-}
  { ADDRESS: ENGLISH 0x000e023a }
  { ADDRESS: MAIN 0x000d023a }
  procedure SkipEndingTextLines(Stream: Pointer; LineCount: Word);
  type
    PText = ^Text;
  var
    LineIndex: Word;
  begin
    for LineIndex := 1 to LineCount do
      ReadLn(PText(Stream)^);
  end;
{$F+}

begin
  Assign(CaptionFile,
{$IFDEF ENGLISH}
    MAP.UpgradeDirectoryPath +
{$ELSE}
    PString(@MAP.TextFilesDirectory)^ +
{$ENDIF}
    'Schluss.txt');
  Reset(CaptionFile);
  ReadLn(CaptionFile, TextLine);
  Window.SummaryLabels[1].Text := TextLine;
  ReadLn(CaptionFile, TextLine);
  Window.SummaryLabels[2].Text := TextLine;
  if (DATEN.EndingFinanceColorState[1] <> 0) and (DATEN.ScenarioStateFlags[1] = 0) then
  begin
    ReadLn(CaptionFile, TextLine);
    Window.SummaryLabels[3].Text := TextLine;
    ReadLn(CaptionFile);
  end
  else
  begin
    ReadLn(CaptionFile);
    ReadLn(CaptionFile, TextLine);
    Window.SummaryLabels[3].Text := TextLine;
  end;
  if DATEN.ScenarioStateFlags[1] <> 0 then
  begin
    ReadLn(CaptionFile, TextLine);
    Window.SummaryLabels[4].Text := TextLine;
    {$IFDEF HD_WIN32}
    if MAP.GermanRetailMedia then SkipEndingTextLines(@CaptionFile, 16)
    else SkipEndingTextLines(@CaptionFile, 28);
{$ELSE}
    SkipEndingTextLines(@CaptionFile, {$IFDEF ENGLISH}28{$ELSE}16{$ENDIF});
{$ENDIF}
  end
  else
  begin
    ReadLn(CaptionFile);
    if DATEN.EndingFinanceColorState[1] = 0 then
      {$IFDEF HD_WIN32}
    if MAP.GermanRetailMedia then SkipEndingTextLines(@CaptionFile, 8)
    else SkipEndingTextLines(@CaptionFile, 14);
{$ELSE}
    SkipEndingTextLines(@CaptionFile, {$IFDEF ENGLISH}14{$ELSE}8{$ENDIF});
{$ENDIF}
{$IFDEF ENGLISH}
{$IFDEF HD_WIN32}
  if MAP.GermanRetailMedia then
  begin
    case ShortInt(DATEN.ScenarioStateFlags[0]) of
      0:
        begin
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 7);
        end;
      7:
        begin
          ReadLn(CaptionFile);
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 6);
        end;
      1:
        begin
          SkipEndingTextLines(@CaptionFile, 2);
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 5);
        end;
      2:
        begin
          SkipEndingTextLines(@CaptionFile, 3);
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 4);
        end;
      3:
        begin
          SkipEndingTextLines(@CaptionFile, 4);
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 3);
        end;
      4:
        begin
          SkipEndingTextLines(@CaptionFile, 5);
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 2);
        end;
      5:
        begin
          SkipEndingTextLines(@CaptionFile, 6);
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 1);
        end;
      6:
        begin
          SkipEndingTextLines(@CaptionFile, 7);
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
        end;
    end;
  end
  else
  begin
{$ENDIF}
    case ShortInt(DATEN.ScenarioStateFlags[0]) of
      0:
        begin
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 13);
        end;
      7:
        begin
          ReadLn(CaptionFile);
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 12);
        end;
      1:
        begin
          SkipEndingTextLines(@CaptionFile, 2);
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 11);
        end;
      2:
        begin
          SkipEndingTextLines(@CaptionFile, 3);
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 10);
        end;
      3:
        begin
          SkipEndingTextLines(@CaptionFile, 4);
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 9);
        end;
      4:
        begin
          SkipEndingTextLines(@CaptionFile, 5);
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 8);
        end;
      5:
        begin
          SkipEndingTextLines(@CaptionFile, 6);
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 7);
        end;
      6:
        begin
          SkipEndingTextLines(@CaptionFile, 7);
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 6);
        end;
      8:
        begin
          SkipEndingTextLines(@CaptionFile, 8);
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 5);
        end;
      9:
        begin
          SkipEndingTextLines(@CaptionFile, 9);
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 4);
        end;
      10:
        begin
          SkipEndingTextLines(@CaptionFile, 10);
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 3);
        end;
      11:
        begin
          SkipEndingTextLines(@CaptionFile, 11);
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 2);
        end;
      12:
        begin
          SkipEndingTextLines(@CaptionFile, 12);
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 1);
        end;
      13:
        begin
          SkipEndingTextLines(@CaptionFile, 13);
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
        end;
    end;
{$IFDEF HD_WIN32}
  end;
{$ENDIF}
{$ELSE}
    case ShortInt(DATEN.ScenarioStateFlags[0]) of
      0:
        begin
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 7);
        end;
      7:
        begin
          ReadLn(CaptionFile);
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 6);
        end;
      1:
        begin
          SkipEndingTextLines(@CaptionFile, 2);
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 5);
        end;
      2:
        begin
          SkipEndingTextLines(@CaptionFile, 3);
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 4);
        end;
      3:
        begin
          SkipEndingTextLines(@CaptionFile, 4);
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 3);
        end;
      4:
        begin
          SkipEndingTextLines(@CaptionFile, 5);
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 2);
        end;
      5:
        begin
          SkipEndingTextLines(@CaptionFile, 6);
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 1);
        end;
      6:
        begin
          SkipEndingTextLines(@CaptionFile, 7);
          ReadLn(CaptionFile, TextLine);
          Window.SummaryLabels[4].Text := TextLine;
        end;
    end;
{$ENDIF}
    if DATEN.EndingFinanceColorState[1] <> 0 then
      {$IFDEF HD_WIN32}
    if MAP.GermanRetailMedia then SkipEndingTextLines(@CaptionFile, 8)
    else SkipEndingTextLines(@CaptionFile, 14);
{$ELSE}
    SkipEndingTextLines(@CaptionFile, {$IFDEF ENGLISH}14{$ELSE}8{$ENDIF});
{$ENDIF}
  end;
  ReadLn(CaptionFile, TextLine);
  Window.SummaryLabels[5].Text := TextLine + ' ' + GFX.FormatScaledInteger(ABRECHNE.ComputeActorNetWorth(1));
  ReadLn(CaptionFile, TextLine);
  Window.SummaryLabels[5].Text := Window.SummaryLabels[5].Text + ' ' + TextLine;
  ReadLn(CaptionFile, TextLine);
  Window.SummaryLabels[6].Text := TextLine + ' ' +
    IntToStr(GELDMENU.SumRecentFinanceHistory(1, GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^));
  ReadLn(CaptionFile, TextLine);
  Window.SummaryLabels[6].Text := Window.SummaryLabels[6].Text + ' ' + TextLine;
  ReadLn(CaptionFile, TextLine);
  Window.SummaryLabels[7].Text := TextLine + ' ' + IntToStr(Score.RatingScore);
  ReadLn(CaptionFile, TextLine);
  Window.SummaryLabels[7].Text := Window.SummaryLabels[7].Text + ' ' + TextLine;
  ReadLn(CaptionFile, TextLine);
  Window.SummaryLabels[8].Text := TextLine;
  ReadLn(CaptionFile, TextLine);
  Window.SummaryButtons[1].Text := TextLine;
  ReadLn(CaptionFile, TextLine);
  Window.SummaryButtons[2].Text := TextLine;
  ReadLn(CaptionFile, TextLine);
  Window.SummaryButtons[3].Text := TextLine;
  ReadLn(CaptionFile, TextLine);
  Window.SummaryButtons[4].Text := TextLine;
  Close(CaptionFile);
end;
{$I+}

const
  SummaryBitmapSlot = 0;

{ ADDRESS: MAIN 0x000d09a5 }
procedure InitializeEndingWindow(var Window: TEndingWindowView);
const
  MovieFrameBitmapSlot = 1;
  SummaryButtonBitmapSlot = 2;
  PressedSummaryButtonBitmapSlot = 3;
begin
  Window.MusicActive := 0;
  Window.Bitmaps[SummaryBitmapSlot] := TBitmap.Create;
  Window.Bitmaps[MovieFrameBitmapSlot] := TBitmap.Create;
  Window.Bitmaps[SummaryButtonBitmapSlot] := TBitmap.Create;
  Window.Bitmaps[PressedSummaryButtonBitmapSlot] := TBitmap.Create;
  Window.Bitmaps[MovieFrameBitmapSlot].LoadFromFile(MAP.BitmapDirectory + 'schlrahm.bmp');
  Window.Bitmaps[SummaryButtonBitmapSlot].LoadFromFile(MAP.BitmapDirectory + 'schlkn.bmp');
  Window.Bitmaps[PressedSummaryButtonBitmapSlot].LoadFromFile(MAP.BitmapDirectory + 'schlknpr.bmp');
  PNativeEndingResumeButton(@Window.SummaryButtons[1])^.Initialize(
    @Window.Bitmaps[SummaryButtonBitmapSlot], @Window.Bitmaps[PressedSummaryButtonBitmapSlot], '', 9, 15, 294, 90, 22);
  PNativeEndingScoresButton(@Window.SummaryButtons[2])^.Initialize(
    @Window.Bitmaps[SummaryButtonBitmapSlot], @Window.Bitmaps[PressedSummaryButtonBitmapSlot], '', 9, 119, 294, 90, 22);
  PNativeEndingQuitButton(@Window.SummaryButtons[3])^.Initialize(
    @Window.Bitmaps[SummaryButtonBitmapSlot], @Window.Bitmaps[PressedSummaryButtonBitmapSlot], '', 9, 223, 294, 90, 22);
  PNativeEndingStartMenuButton(@Window.SummaryButtons[4])^.Initialize(
    @Window.Bitmaps[SummaryButtonBitmapSlot], @Window.Bitmaps[PressedSummaryButtonBitmapSlot], '', 9, 327, 294, 90, 22);
  PNativeEndingCloseButton(@Window.SummaryButtons[5])^.Initialize(
    @MAP.SharedButtonBitmaps[0], @MAP.SharedButtonBitmaps[1], '', 9, 0, 0, 16, 16);
  DATEN.PNativeTextLabel(@Window.SummaryLabels[1])^.Initialize('', 1, 1, 16, 0, 416, 16);
  DATEN.PNativeTextLabel(@Window.SummaryLabels[2])^.Initialize('', 1, 9, 16, 32, 400, 32);
  DATEN.PNativeTextLabel(@Window.SummaryLabels[3])^.Initialize('', 1, 9, 16, 74, 400, 32);
  DATEN.PNativeTextLabel(@Window.SummaryLabels[4])^.Initialize('', 1, 9, 16, 116, 400, 32);
  DATEN.PNativeTextLabel(@Window.SummaryLabels[5])^.Initialize('', 1, 9, 16, 158, 400, 32);
  DATEN.PNativeTextLabel(@Window.SummaryLabels[6])^.Initialize('', 1, 9, 16, 200, 400, 32);
  DATEN.PNativeTextLabel(@Window.SummaryLabels[7])^.Initialize('', 1, 9, 16, 242, 400, 16);
  DATEN.PNativeTextLabel(@Window.SummaryLabels[8])^.Initialize('', 1, 9, 16, 268, 400, 16);
  TControl(@Window).Height := 330;
  TControl(@Window).Width := 442;
  with Window.Bild do
  begin
    Height := 320;
    Width := 432;
    Left := 0;
    Top := 0;
  end;
  with Window.Image1 do
  begin
    Height := 330;
    Width := 442;
    Left := 0;
    Top := 0;
    Canvas.Draw(0, 0, Window.Bitmaps[MovieFrameBitmapSlot]);
  end;
  with Window.Panel1 do
  begin
    Height := 320;
    Width := 432;
    Left := 5;
    Top := 5;
  end;
  TControl(@Window).Top := (Integer(MAP.DisplayHeight) - TControl(@Window).Height) div 2;
  TControl(@Window).Left := (Integer(MAP.DisplayWidth) - TControl(@Window).Width) div 2;
  TControl(@Window).Enabled := True;
  LoadEndingText(Window);
  Window.Timer1.Enabled := True;
end;

{ ADDRESS: MAIN 0x000d0e1a }
procedure FreeEndingWindowBitmaps(var BitmapView: TEndingBitmapView);
begin
  BitmapView.SummaryButtonBitmap.Free;
  BitmapView.PressedSummaryButtonBitmap.Free;
  BitmapView.SummaryBitmap.Free;
  BitmapView.MovieFrameBitmap.Free;
end;

{$IFDEF HD_WIN32}
procedure FinishQuit(var WindowView: TEndingWindowView);
begin
  WindowView.Panel1.Hide;
  CloseEndingWindow(WindowView);
  {$IFDEF ENGLISH}GAMELOAD{$ELSE}GFX{$ENDIF}.ReleaseGameSession;
  Application.Terminate;
end;
{$ENDIF}

{ ADDRESS: MAIN 0x000d0e68 }
procedure PlayQuitMovie(var WindowView: TEndingWindowView);
{$IFDEF HD_WIN32}
var
  MovieOpen: Boolean;
{$ENDIF}
begin
  TControl(@WindowView).Height := 330;
  TControl(@WindowView).Width := 442;
  WindowView.Image1.Show;
  WindowView.FilmPlaying := 0;
  WindowView.MovieExitMode := 1;
  Application.ProcessMessages;
  TForm(MAP.DummyFormPtr).SetFocus;
  TControl(MAP.DummyFormPtr).Enabled := True;
  DeactivateWaveMixer;
  WindowView.Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABEnde.avi';
{$IFDEF HD_WIN32}
  MovieOpen := False;
  with WindowView.Filmplayer do
    try
      Open;
      MovieOpen := Error = 0;
      if MovieOpen then
      begin
        Play;
        WindowView.FilmPlaying := Ord(Error = 0);
      end;
    except
      on EMCIDeviceError do WindowView.FilmPlaying := 0;
    end;
  if WindowView.FilmPlaying = 0 then
  begin
    if MovieOpen then WindowView.Filmplayer.Close;
    FinishQuit(WindowView);
    Exit;
  end;
{$ELSE}
  WindowView.Filmplayer.Open;
  WindowView.Filmplayer.Play;
  WindowView.FilmPlaying := 1;
{$ENDIF}
  Application.ProcessMessages;
  WindowView.Panel1.Show;
  WindowView.Panel1.BringToFront;
end;

{ ADDRESS: MAIN 0x000d0f52 }
procedure ShowQuitMovie(EndingForm: Pointer);
begin
{$IFDEF MULTIPLAYER}
  LANGAME.StopLanGame;
{$ENDIF}
  SCHIRM.PauseMainAnimationTimer;
  MONITOR.CloseNewsMonitor;
  DATEN.SaveAndDisableOtherWindows(14);
  Application.ProcessMessages;
  InitializeEndingWindow(PEndingWindowView(EndingForm)^);
  TSchlussform(EndingForm).Show;
  PlayQuitMovie(PEndingWindowView(EndingForm)^);
end;

{ ADDRESS: ENGLISH 0x000e128d }
{ ADDRESS: MAIN 0x000d1016 }
procedure ShowGameOutcomeMovie(var WindowView: TEndingWindowView);
begin
  WindowView.Image1.Show;
  WindowView.FilmPlaying := 0;
  WindowView.MovieExitMode := 0;
  SCHIRM.PauseMainAnimationTimer;
  WindowView.MusicWasEnabled := DATEN.MusicOptionsView.Enabled;
  {$IFDEF ENGLISH}MIDIPLAY{$ELSE}BAUMENU{$ENDIF}.StopMusicPlayback;
  HELP.CollapseControlHeight(TControl(@DATMENU.PByteValue(MAP.ContextHintFormSlot.FormPointer)^));
  MONITOR.CloseNewsMonitor;
  DATEN.SaveAndDisableOtherWindows(14);
  InitializeEndingWindow(WindowView);
  TSchlussform(@WindowView).Show;
  Application.ProcessMessages;
  TForm(MAP.DummyFormPtr).SetFocus;
  TControl(MAP.DummyFormPtr).Enabled := True;
  if (DATEN.EndingFinanceColorState[1] <> 0) and (DATEN.ScenarioStateFlags[1] = 0) then
  begin
    WindowView.MusikPlayer.FileName := MAP.MusicDirectoryView.Directory + 'gewonn.mid';
    case ShortInt(DATEN.ScenarioStateFlags[0]) of
      0: WindowView.Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABrente.avi';
      1: WindowView.Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABgeld.avi';
      3: WindowView.Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABking.avi';
      2: WindowView.Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABleute.avi';
      6: WindowView.Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABoeko.avi';
      5: WindowView.Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABsurfer.avi';
      4: WindowView.Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABluxus.avi';
    end;
{$IFDEF ENGLISH}
    { Keep unreferenced English short-string pool entries. The last encodes
      the twelve native tail bytes. }
    if False then
    begin
      WindowView.Filmplayer.FileName := 'ABluxus.avi';
      WindowView.Filmplayer.FileName := 'ABoeko.avi';
      WindowView.Filmplayer.FileName := 'ABrente.avi';
      WindowView.Filmplayer.FileName := 'ABgeld.avi';
      WindowView.Filmplayer.FileName := 'ABleute.avi';
      WindowView.Filmplayer.FileName := 'ABking.avi';
      WindowView.Filmplayer.FileName := #0#2#0#152#9#2#0#3#24#2#198;
    end;
    case ShortInt(DATEN.ScenarioStateFlags[0]) of
      8: WindowView.Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABFries.avi';
      9: WindowView.Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABCamper.avi';
      10: WindowView.Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABBBonly.avi';
      11: WindowView.Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABPRWund.avi';
      12: WindowView.Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABHurry.avi';
      13: WindowView.Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABChalle.avi';
    end;
{$ENDIF}
  end
  else
  begin
    WindowView.MusikPlayer.FileName := MAP.MusicDirectoryView.Directory + 'pleite.mid';
    WindowView.Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABPleite.avi';
  end;
  DeactivateWaveMixer;
  WindowView.MusikPlayer.Open;
  WindowView.MusikPlayer.Play;
  WindowView.MusicActive := 1;
  WindowView.Filmplayer.Open;
  WindowView.Filmplayer.Play;
  WindowView.FilmPlaying := 1;
  Application.ProcessMessages;
  WindowView.Panel1.Show;
  WindowView.Panel1.BringToFront;
end;

{ ADDRESS: MAIN 0x000d1340 }
procedure ShowEndingSummary(var WindowView: TEndingWindowView);
var
  Score: DATEN.TEndingScoreStateView absolute DATEN.EndingScoreState;
begin
  WindowView.Image1.Hide;
  TControl(@WindowView).Height := 320;
  TControl(@WindowView).Width := 432;
{$IFDEF HD}
  WindowView.Bild.Width := 432;
  WindowView.Bild.Height := 320;
  PrepareScaledBitmap(WindowView.Bild);
  ScalePanel(TForm(@WindowView), WindowView.Bild);
{$ENDIF}
  TControl(@WindowView).Top := (Integer(MAP.DisplayHeight) - TControl(@WindowView).Height) div 2;
  TControl(@WindowView).Left := (Integer(MAP.DisplayWidth) - TControl(@WindowView).Width) div 2;
  WindowView.Bitmaps[SummaryBitmapSlot].LoadFromFile(MAP.BitmapDirectory + 'schluss.bmp');
{$IFDEF HD}
  LogicalCanvas(WindowView.Bild).Draw(0, 0, WindowView.Bitmaps[SummaryBitmapSlot]);
{$ELSE}
  WindowView.Bild.Canvas.Draw(0, 0, WindowView.Bitmaps[SummaryBitmapSlot]);
{$ENDIF}
  if (DATEN.EndingFinanceColorState[1] <> 0) and (DATEN.ScenarioStateFlags[1] = 0) then
    WindowView.SummaryButtons[1].Dispatch.Enable(WindowView.Bild);
  WindowView.SummaryButtons[2].Dispatch.Enable(WindowView.Bild);
  WindowView.SummaryButtons[3].Dispatch.Enable(WindowView.Bild);
  WindowView.SummaryButtons[4].Dispatch.Enable(WindowView.Bild);
  WindowView.SummaryButtons[5].Dispatch.Enable(WindowView.Bild);
  WindowView.SummaryLabels[1].Dispatch.Enable(WindowView.Bild);
  WindowView.SummaryLabels[2].Dispatch.Enable(WindowView.Bild);
  WindowView.SummaryLabels[3].Dispatch.Enable(WindowView.Bild);
  WindowView.SummaryLabels[4].Dispatch.Enable(WindowView.Bild);
  WindowView.SummaryLabels[5].Dispatch.Enable(WindowView.Bild);
  WindowView.SummaryLabels[6].Dispatch.Enable(WindowView.Bild);
  WindowView.SummaryLabels[7].Dispatch.Enable(WindowView.Bild);
  if Score.HasRecordedHighScore <> 0 then
    WindowView.SummaryLabels[8].Dispatch.Enable(WindowView.Bild);
  WindowView.Bild.Show;
  WindowView.Bild.Enabled := True;
  TControl(@WindowView).Enabled := True;
  TForm(@WindowView).SetFocus;
end;

{ ADDRESS: MAIN 0x000d1593 }
procedure CloseEndingWindow(var WindowView: TEndingWindowView);
begin
  TForm(@WindowView).Hide;
  WindowView.Timer1.Enabled := False;
  if WindowView.MusicActive <> 0 then
  begin
    WindowView.MusikPlayer.Stop;
    WindowView.MusikPlayer.Eject;
    WindowView.MusikPlayer.Close;
    WindowView.MusicActive := 0;
  end;
  DATEN.RestoreWindowEnabledStates;
  EndingWindow.Bild.Hide;
  FreeEndingWindowBitmaps(PEndingBitmapView(EndingWindow)^);
end;

{ ADDRESS: MAIN 0x000d1613 }
procedure TSchlussform.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if SummaryButtons[1].Dispatch.HandleMouseDown(X, Y, Bild) or
    SummaryButtons[2].Dispatch.HandleMouseDown(X, Y, Bild) or
    SummaryButtons[3].Dispatch.HandleMouseDown(X, Y, Bild) or
    SummaryButtons[4].Dispatch.HandleMouseDown(X, Y, Bild) or
    SummaryButtons[5].Dispatch.HandleMouseDown(X, Y, Bild) then
    Bild.Refresh;
end;

{ ADDRESS: MAIN 0x000d16e0 }
procedure TSchlussform.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if SummaryButtons[1].Dispatch.HandleMouseUp(X, Y, Bild) or
    SummaryButtons[2].Dispatch.HandleMouseUp(X, Y, Bild) or
    SummaryButtons[3].Dispatch.HandleMouseUp(X, Y, Bild) or
    SummaryButtons[4].Dispatch.HandleMouseUp(X, Y, Bild) or
    SummaryButtons[5].Dispatch.HandleMouseUp(X, Y, Bild) then
    Bild.Refresh;
end;

{ ADDRESS: MAIN 0x000d17ad }
procedure FinishEndingMovie(var WindowView: TEndingWindowView);
begin
  if WindowView.FilmPlaying <> 0 then
  begin
    WindowView.FilmPlaying := 0;
    case WindowView.MovieExitMode of
      0:
        begin
          WindowView.Filmplayer.Stop;
          WindowView.Filmplayer.Eject;
          WindowView.Filmplayer.Close;
          WindowView.Panel1.Hide;
          ShowEndingSummary(WindowView);
        end;
      1:
        begin
{$IFDEF HD_WIN32}
          WindowView.Filmplayer.Close;
          FinishQuit(WindowView);
          Exit;
{$ELSE}
          WindowView.Filmplayer.Stop;
          WindowView.Filmplayer.Eject;
          WindowView.Filmplayer.Close;
          WindowView.Panel1.Hide;
          CloseEndingWindow(PEndingWindowView(EndingWindow)^);
          {$IFDEF ENGLISH}GAMELOAD{$ELSE}GFX{$ENDIF}.ReleaseGameSession;
          Halt(0);
{$ENDIF}
        end;
    end;
    ActivateWaveMixer;
  end;
end;

{ ADDRESS: MAIN 0x000d187f }
procedure TSchlussform.Timer1Timer(Sender: TObject);
begin
{$IFDEF FILM_END_CHECK}
  if (PEndingWindowView(Self)^.FilmPlaying <> 0) and AVIPlaybackFinished(Filmplayer) then
{$ELSE}
  if (PEndingWindowView(Self)^.FilmPlaying <> 0) and (Filmplayer.Length = Filmplayer.Position) then
{$ENDIF}
    FinishEndingMovie(PEndingWindowView(Self)^);
  if (PEndingWindowView(Self)^.MusicActive <> 0) and (MusikPlayer.Length = MusikPlayer.Position) then
  begin
    if MusikPlayer.FileName <> MAP.MusicDirectoryView.Directory + 'endeloop.mid' then
    begin
      MusikPlayer.Eject;
      MusikPlayer.FileName := MAP.MusicDirectoryView.Directory + 'endeloop.mid';
      MusikPlayer.Open;
    end;
    MusikPlayer.Play;
  end;
end;

{ ADDRESS: MAIN 0x000d198a }
procedure TSchlussform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  FinishEndingMovie(PEndingWindowView(Self)^);
end;

{ ADDRESS: MAIN 0x000d199b }
procedure TSchlussform.Panel1Click(Sender: TObject);
begin
  FinishEndingMovie(PEndingWindowView(Self)^);
end;

{ ADDRESS: MAIN 0x000d19ac }
procedure ResetFirstRegionChildList;
var
  Head: Pointer absolute MAP.FirstRegionChildHeadOffset;
begin
  Head := nil;
  MAP.FirstRegionChildCount := 0;
end;

{ ADDRESS: MAIN 0x000d19be }
procedure ResetSecondRegionChildList;
var
  Head: Pointer absolute MAP.SecondRegionChildHeadOffset;
begin
  Head := nil;
  MAP.SecondRegionChildCount := 0;
end;

{ ADDRESS: MAIN 0x000d19d0 }
procedure ResetPlacementList;
var
  Head: Pointer absolute MAP.PlacementHeadOffset;
begin
  Head := nil;
  MAP.PlacementNodeCount := 0;
end;

{ ADDRESS: MAIN 0x000d19e2 }
procedure ResetFirstRegionChildReferences(var Head: PRegionChildReference);
begin
  Head := nil;
end;

{ ADDRESS: MAIN 0x000d19f5 }
procedure ResetSecondRegionChildReferences(var Head: PRegionChildReference);
begin
  Head := nil;
end;

{ ADDRESS: MAIN 0x000d1a08 }
procedure AddFirstRegionChild(TileX, TileY, StructureKind: Byte);
type
  PFirstRegionChild = ^TFirstRegionChild;
  TFirstRegionChild = packed record
    Kind, WeightedTargetPercent, DistanceLookupValue: Byte;
    CellX, CellY: SmallInt;
    Condition: Byte;
    Next: PFirstRegionChild;
    RequestedCount: LongInt;
    ClassZeroCount: Word;
    Fee: LongInt;
    ValueRatioScore: Byte;
    TouristTilePositions: array[1..5] of GFX.TMapPoint;
    TouristTileCount: Byte;
  end;
var
  Head: PFirstRegionChild absolute MAP.FirstRegionChildHeadOffset;
  Node: PFirstRegionChild;
  Parent: PRegionState;
begin
  GetMem(Node, SizeOf(TFirstRegionChild));
  with Node^ do
  begin
    CellX := TileX;
    CellY := TileY;
    Condition := 127;
    Kind := StructureKind;
    Fee := GFX.PBuildingPriceTable(MAP.BuildingPricesPtr)^[Kind].RevenueRate;
    ValueRatioScore := 80;
    TouristTileCount := 0;
    WeightedTargetPercent := GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[Kind].BaseScore.LowByte;
    ClassZeroCount := 0;
    RequestedCount := 0;
    DistanceLookupValue := MAP.EconomyModelState.RoadConnectionConversions[{$IFDEF HD_WIN32}SmallInt{$ENDIF}
      (GFX.FindEligibleRegionTileDistance(CellX, CellY,
        GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Width + CellX - 1,
        GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Height + CellY - 1))];
    Next := Head;
  end;
  Head := Node;
  Inc(MAP.FirstRegionChildCount);
  Parent := FindRegionById(GFX.GetRegionIdAtCell(Head^.CellX, Head^.CellY));
  PrependFirstRegionChildReference(Parent^.FirstChildReferences, PRegionChildCoordinatesView(Head));
end;

{ ADDRESS: MAIN 0x000d1b3e }
procedure AddSecondRegionChild(TileX, TileY, StructureKind: Byte);
type
  PSecondRegionChild = ^TSecondRegionChild;
  TSecondRegionChild = packed record
    Kind, WeightedTargetPercent, DistanceLookupValue: Byte;
    CellX, CellY: SmallInt;
    Condition: Byte;
    Next: PSecondRegionChild;
    AllocatedCount, RequestedCount: LongInt;
    ValueBand, AllocatedPercent: Byte;
    Price: LongInt;
    ValueRatioScore: Byte;
  end;
var
  Head: PSecondRegionChild absolute MAP.SecondRegionChildHeadOffset;
  Node: PSecondRegionChild;
  Parent: PRegionState;
begin
  GetMem(Node, SizeOf(TSecondRegionChild));
  with Node^ do
  begin
    Kind := StructureKind;
    CellX := TileX;
    CellY := TileY;
    DistanceLookupValue := MAP.EconomyModelState.RoadConnectionConversions[{$IFDEF HD_WIN32}SmallInt{$ENDIF}
      (GFX.FindEligibleRegionTileDistance(CellX, CellY,
        GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Width + CellX - 1,
        GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Height + CellY - 1))];
    Condition := 127;
    Next := Head;
    WeightedTargetPercent := GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[Kind].BaseScore.LowByte;
    AllocatedCount := 0;
    RequestedCount := 0;
    ValueBand := 0;
    AllocatedPercent := 0;
    Price := GFX.PBuildingPriceTable(MAP.BuildingPricesPtr)^[Kind].RevenueRate;
    ValueRatioScore := 0;
  end;
  Head := Node;
  Inc(MAP.SecondRegionChildCount);
  Parent := FindRegionById(GFX.GetRegionIdAtCell(Head^.CellX, Head^.CellY));
  PrependSecondRegionChildReference(Parent^.SecondChildReferences, PRegionChildCoordinatesView(Head));
end;

{ ADDRESS: MAIN 0x000d1c7d }
procedure AddPlacementNode(TileX, TileY, StructureKind, PlacementCategoryIndex: Byte);
var
  Head: PPlacementNode absolute MAP.PlacementHeadOffset;
  Node: PPlacementNode;
begin
  GetMem(Node, SizeOf(TPlacementNode));
  with Node^ do
  begin
    CellX := TileX;
    CellY := TileY;
    if DATEN.EndingFinanceColorState[0] <> 0 then
      TicksRemaining := 1
    else
      TicksRemaining := Word(GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[StructureKind].InitialCountdown);
    Kind := StructureKind;
    CategoryIndex := PlacementCategoryIndex;
    Next := Head;
  end;
  Head := Node;
  Inc(MAP.PlacementNodeCount);
end;

{ ADDRESS: MAIN 0x000d1d05 }
procedure PrependFirstRegionChildReference(var Head: PRegionChildReference; ChildNode: PRegionChildCoordinatesView);
var
  Node: PRegionChildReference;
begin
  GetMem(Node, SizeOf(TRegionChildReference));
  with Node^ do
  begin
    Child := ChildNode;
    Next := Head;
  end;
  Head := Node;
end;

{ ADDRESS: MAIN 0x000d1d55 }
procedure PrependSecondRegionChildReference(var Head: PRegionChildReference; ChildNode: PRegionChildCoordinatesView);
var
  Node: PRegionChildReference;
begin
  GetMem(Node, SizeOf(TRegionChildReference));
  with Node^ do
  begin
    Child := ChildNode;
    Next := Head;
  end;
  Head := Node;
end;

{ ADDRESS: MAIN 0x000d1da5 }
procedure AppendFirstRegionChildReferences(var Head: PRegionChildReference; SourceHead: PRegionChildReference);
var
  Tail: PRegionChildReference;
begin
  if Head = nil then
    Head := SourceHead
  else
  begin
    Tail := Head;
    while Tail^.Next <> nil do
      Tail := Tail^.Next;
    Tail^.Next := SourceHead;
  end;
end;

{ ADDRESS: MAIN 0x000d1e09 }
procedure AppendSecondRegionChildReferences(var Head: PRegionChildReference; SourceHead: PRegionChildReference);
var
  Tail: PRegionChildReference;
begin
  if Head = nil then
    Head := SourceHead
  else
  begin
    Tail := Head;
    while Tail^.Next <> nil do
      Tail := Tail^.Next;
    Tail^.Next := SourceHead;
  end;
end;

{ ADDRESS: MAIN 0x000d1e6d }
procedure RemoveFirstRegionChildAtTile(TileX, TileY: Byte);
var
  Head: PRegionChildCoordinatesView absolute MAP.FirstRegionChildHeadOffset;
  Current, Prev: PRegionChildCoordinatesView;
  Found: Boolean;
  Parent: PRegionState;
begin
  if Head = nil then Exit;
  Current := Head;
  Prev := Head;
  Found := False;
  if (TileX = Head^.X) and (TileY = Head^.Y) then
  begin
    Parent := FindRegionById(GFX.GetRegionIdAtCell(Head^.X, Head^.Y));
    RemoveFirstRegionChildReference(Parent^.FirstChildReferences, Head);
    Head := Head^.Next;
    FreeMem(Current, FirstRegionChildNodeBytes);
    Found := True;
    Dec(MAP.FirstRegionChildCount);
  end
  else
  begin
    Current := Head^.Next;
    while (Current <> nil) and not Found do
      if (TileX = Current^.X) and (TileY = Current^.Y) then
        Found := True
      else
      begin
        Prev := Current;
        Current := Current^.Next;
      end;
    if Found then
    begin
      Parent := FindRegionById(GFX.GetRegionIdAtCell(Current^.X, Current^.Y));
      RemoveFirstRegionChildReference(Parent^.FirstChildReferences, Current);
      Prev^.Next := Current^.Next;
      FreeMem(Current, FirstRegionChildNodeBytes);
      Dec(MAP.FirstRegionChildCount);
    end;
  end;
end;

{ ADDRESS: MAIN 0x000d1fe0 }
procedure RemoveSecondRegionChildAtTile(TileX, TileY: Byte);
var
  Head: PRegionChildCoordinatesView absolute MAP.SecondRegionChildHeadOffset;
  Current, Prev: PRegionChildCoordinatesView;
  Found: Boolean;
  Parent: PRegionState;
begin
  if Head = nil then Exit;
  Current := Head;
  Prev := Head;
  Found := False;
  if (TileX = Head^.X) and (TileY = Head^.Y) then
  begin
    Parent := FindRegionById(GFX.GetRegionIdAtCell(Head^.X, Head^.Y));
    RemoveSecondRegionChildReference(Parent^.SecondChildReferences, Head);
    Head := Head^.Next;
    FreeMem(Current, SecondRegionChildNodeBytes);
    Found := True;
    Dec(MAP.SecondRegionChildCount);
  end
  else
  begin
    Current := Head^.Next;
    while (Current <> nil) and not Found do
      if (TileX = Current^.X) and (TileY = Current^.Y) then
        Found := True
      else
      begin
        Prev := Current;
        Current := Current^.Next;
      end;
    if Found then
    begin
      Parent := FindRegionById(GFX.GetRegionIdAtCell(Current^.X, Current^.Y));
      RemoveSecondRegionChildReference(Parent^.SecondChildReferences, Current);
      Prev^.Next := Current^.Next;
      FreeMem(Current, SecondRegionChildNodeBytes);
      Dec(MAP.SecondRegionChildCount);
    end;
  end;
end;

{ ADDRESS: MAIN 0x000d2153 }
procedure RemovePlacementNode(Placement: Pointer);
var
  Head: PPlacementNode absolute MAP.PlacementHeadOffset;
  Current, Prev: PPlacementNode;
  Found: Boolean;
begin
  if Head <> nil then
  begin
    Current := Head;
    Prev := Head;
    Found := False;
    if Head = PPlacementNode(Placement) then
    begin
      Head := Head^.Next;
      FreeMem(Current, PlacementNodeBytes);
      Found := True;
      Dec(MAP.PlacementNodeCount);
    end
    else
    begin
      Current := Head^.Next;
      while (Current <> nil) and not Found do
        if Current = PPlacementNode(Placement) then
          Found := True
        else
        begin
          Prev := Current;
          Current := Current^.Next;
        end;
      if Found then
      begin
        Prev^.Next := Current^.Next;
        FreeMem(Current, PlacementNodeBytes);
        Dec(MAP.PlacementNodeCount);
      end;
    end;
  end;
end;

{ ADDRESS: MAIN 0x000d2243 }
procedure RemoveFirstRegionChildReference(var Head: PRegionChildReference; ChildNode: PRegionChildCoordinatesView);
var
  Node: PRegionChildReference;
  Prev: PRegionChildReference;
  Found: Boolean;
begin
  if Head <> nil then
  begin
    Node := Head;
    Prev := Head;
    Found := False;
    if Head^.Child = ChildNode then
    begin
      Head := Head^.Next;
      FreeMem(Node, SizeOf(TRegionChildReference));
      Found := True;
    end
    else
    begin
      Node := Head^.Next;
      while (Node <> nil) and not Found do
        if Node^.Child = ChildNode then
          Found := True
        else
        begin
          Prev := Node;
          Node := Node^.Next;
        end;
      if Found then
      begin
        Prev^.Next := Node^.Next;
        FreeMem(Node, SizeOf(TRegionChildReference));
      end;
    end;
  end;
end;

{ ADDRESS: MAIN 0x000d233c }
procedure RemoveSecondRegionChildReference(var Head: PRegionChildReference; ChildNode: PRegionChildCoordinatesView);
var
  Node: PRegionChildReference;
  Prev: PRegionChildReference;
  Found: Boolean;
begin
  if Head <> nil then
  begin
    Node := Head;
    Prev := Head;
    Found := False;
    if Head^.Child = ChildNode then
    begin
      Head := Head^.Next;
      FreeMem(Node, SizeOf(TRegionChildReference));
      Found := True;
    end
    else
    begin
      Node := Head^.Next;
      while (Node <> nil) and not Found do
        if Node^.Child = ChildNode then
          Found := True
        else
        begin
          Prev := Node;
          Node := Node^.Next;
        end;
      if Found then
      begin
        Prev^.Next := Node^.Next;
        FreeMem(Node, SizeOf(TRegionChildReference));
      end;
    end;
  end;
end;

{ ADDRESS: MAIN 0x000d2435 }
procedure FreeFirstRegionChildList;
var
  Head: PRegionChildCoordinatesView absolute MAP.FirstRegionChildHeadOffset;
  Next: PRegionChildCoordinatesView;
begin
  while Head <> nil do
  begin
    Next := Head^.Next;
    FreeMem(Head, FirstRegionChildNodeBytes);
    Head := Next;
  end;
  MAP.FirstRegionChildCount := 0;
end;

{ ADDRESS: MAIN 0x000d2479 }
procedure FreeSecondRegionChildList;
var
  Head: PRegionChildCoordinatesView absolute MAP.SecondRegionChildHeadOffset;
  Next: PRegionChildCoordinatesView;
begin
  while Head <> nil do
  begin
    Next := Head^.Next;
    FreeMem(Head, SecondRegionChildNodeBytes);
    Head := Next;
  end;
  MAP.SecondRegionChildCount := 0;
end;

{ ADDRESS: MAIN 0x000d24bd }
procedure FreePlacementList;
var
  Head: PPlacementNode absolute MAP.PlacementHeadOffset;
  Next: PPlacementNode;
begin
  while Head <> nil do
  begin
    Next := Head^.Next;
    FreeMem(Head, PlacementNodeBytes);
    Head := Next;
  end;
  MAP.PlacementNodeCount := 0;
end;

{ ADDRESS: MAIN 0x000d2501 }
procedure FreeFirstRegionChildReferences(var Head: PRegionChildReference);
var
  Next: PRegionChildReference;
begin
  while Head <> nil do
  begin
    Next := Head^.Next;
    FreeMem(Head, SizeOf(TRegionChildReference));
    Head := Next;
  end;
end;

{ ADDRESS: MAIN 0x000d2549 }
procedure FreeSecondRegionChildReferences(var Head: PRegionChildReference);
var
  Next: PRegionChildReference;
begin
  while Head <> nil do
  begin
    Next := Head^.Next;
    FreeMem(Head, SizeOf(TRegionChildReference));
    Head := Next;
  end;
end;

{ ADDRESS: MAIN 0x000d2591 }
function FindRegionById(RegionId: Word): PRegionState;
var
  Head: PRegionState absolute MAP.RegionHeadOffset;
  Current: PRegionState;
  Found: Boolean;
begin
  Found := False;
  Current := Head;
  while not Found and (Current <> nil) do
    if LongInt(Current^.RegionId) = LongInt(RegionId) then
      Found := True
    else
      Current := Current^.Next;
  FindRegionById := Current;
end;

{$F-}
{ ADDRESS: MAIN 0x000d25fd }
procedure CountRegionLandAndPalmTiles;
var
  TileX, TileY: Byte;
  RegionId: Word;
  Region: PRegionState;
begin
  for TileY := 0 to MAP.LastMapTileIndex do
    for TileX := 0 to MAP.LastMapTileIndex do
    begin
      RegionId := GFX.GetRegionIdAtCell(TileX, TileY);
      if (RegionId > 0) and (MAP.TerrainHeightMap^[TileX, TileY] > 0) then
      begin
        Region := FindRegionById(RegionId);
        Inc(Region^.LandTileCount);
        if MAP.StructureTileKindMap^[TileX, TileY] = MAP.PalmTreeTileKind then
          Inc(Region^.PalmAndFootprintCount);
      end;
    end;
end;
{$F+}

{ ADDRESS: MAIN 0x000d2698 }
function CreateRegion: Word;
var
  Head: PRegionState absolute MAP.RegionHeadOffset;
  BandIndex: Word;
  Node: PRegionState;
begin
  Inc(MAP.HighestRegionId);
  GetMem(Node, SizeOf(TRegionState));
  Node^.Next := Head;
  Head := Node;
  with Head^ do
  begin
    RegionId := MAP.HighestRegionId;
    ClassNineOrTenTileCount := 0;
    RequestedTotal := 0;
    AllowedTotal := 0;
    DATEN.ClearRegionStatistics(@Board1);
    DATEN.ClearRegionStatistics(@Board0);
    DATEN.ClearRegionStatistics(@Board2);
    DATEN.ClearRegionStatistics(@Board3);
    SecondaryRegionCount := 0;
    PalmAndFootprintCount := 0;
    LandTileCount := 1;
    ResetFirstRegionChildReferences(FirstChildReferences);
    ResetSecondRegionChildReferences(SecondChildReferences);
    TileCountBalancePercent := 50;
    CompositePercent := 50;
    WeightedMeanPercent := 50;
    for BandIndex := 0 to 9 do
    begin
      BandCompositePercents[BandIndex] := 50;
      BandScoreInputs[BandIndex] := 50;
    end;
  end;
  CreateRegion := MAP.HighestRegionId;
end;

{ ADDRESS: MAIN 0x000d27a5 }
function MergeRegions(TargetId, SourceId: Word): Word;
var
  HalfX, TileY: Byte;
  SourceRegion, TargetRegion: PRegionState;
  BandIndex: Word;
begin
  if TargetId = 0 then
    MergeRegions := SourceId
  else if (SourceId = 0) or (SourceId = TargetId) then
    MergeRegions := TargetId
  else
  begin
    SourceRegion := FindRegionById(SourceId);
    TargetRegion := FindRegionById(TargetId);
    with TargetRegion^ do
    begin
      ClassNineOrTenTileCount := ClassNineOrTenTileCount + SourceRegion^.ClassNineOrTenTileCount;
      RequestedTotal := RequestedTotal + SourceRegion^.RequestedTotal;
      AllowedTotal := AllowedTotal + SourceRegion^.AllowedTotal;
      Board1 := DATEN.AddRegionStatistics(Board1, SourceRegion^.Board1);
      Board0 := DATEN.AddRegionStatistics(Board0, SourceRegion^.Board0);
      Board2 := DATEN.AddRegionStatistics(Board2, SourceRegion^.Board2);
      Board3 := DATEN.AddRegionStatistics(Board3, SourceRegion^.Board3);
      SecondaryRegionCount := SecondaryRegionCount + SourceRegion^.SecondaryRegionCount;
      PalmAndFootprintCount := PalmAndFootprintCount + SourceRegion^.PalmAndFootprintCount;
      LandTileCount := LandTileCount + SourceRegion^.LandTileCount;
      AppendFirstRegionChildReferences(FirstChildReferences, SourceRegion^.FirstChildReferences);
      AppendSecondRegionChildReferences(SecondChildReferences, SourceRegion^.SecondChildReferences);
      TileCountBalancePercent := 50;
      CompositePercent := 50;
      WeightedMeanPercent := 50;
      for BandIndex := 0 to 9 do
      begin
        BandCompositePercents[BandIndex] := 50;
        BandScoreInputs[BandIndex] := 50;
      end;
    end;
    for HalfX := 0 to MAP.LastHalfTileIndex do
      for TileY := 0 to MAP.LastMapTileIndex do
        if MAP.TileRegionIdHalfMap^[HalfX, TileY] = SourceId then
          MAP.TileRegionIdHalfMap^[HalfX, TileY] := TargetId;
    RemoveRegionAndCompactIds(SourceId);
    MergeRegions := TargetRegion^.RegionId;
  end;
end;

{ ADDRESS: MAIN 0x000d2a2b }
procedure RemoveRegionAndCompactIds(RegionId: Word);
var
  Head: PRegionState absolute MAP.RegionHeadOffset;
  Node, Prev, Next, NewHead: PRegionState;
  HalfX, TileY: Word;
begin
  if MAP.HighestRegionId = RegionId then
  begin
    Node := Head^.Next;
    FreeMem(Head, SizeOf(TRegionState));
    Head := Node;
  end
  else
  begin
    if RegionId + 1 = MAP.HighestRegionId then
    begin
      Node := Head^.Next;
      Head^.Next := Node^.Next;
      FreeMem(Node, SizeOf(TRegionState));
      Head^.RegionId := RegionId;
    end
    else
    begin
      Prev := FindRegionById(RegionId + 1);
      Node := Prev^.Next;
      Next := Node^.Next;
      NewHead := Head^.Next;
      Prev^.Next := Head;
      Head^.Next := Next;
      Head := NewHead;
      FreeMem(Node, SizeOf(TRegionState));
      Prev^.Next^.RegionId := RegionId;
    end;
    for HalfX := 0 to MAP.LastHalfTileIndex do
      for TileY := 0 to MAP.LastMapTileIndex do
        if MAP.TileRegionIdHalfMap^[HalfX, TileY] = MAP.HighestRegionId then
          MAP.TileRegionIdHalfMap^[HalfX, TileY] := RegionId;
  end;
  Dec(MAP.HighestRegionId);
end;

{ ADDRESS: MAIN 0x000d2bba }
procedure InitializeRegionList;
var
  Head: PRegionState absolute MAP.RegionHeadOffset;
  RegionIndex, BandIndex: Integer;
  Node: PRegionState;
begin
  Head := nil;
  for RegionIndex := 1 to MAP.HighestRegionId do
  begin
    GetMem(Node, SizeOf(TRegionState));
    Node^.Next := Head;
    Head := Node;
    with Head^ do
    begin
      RegionId := RegionIndex;
      ClassNineOrTenTileCount := 0;
      RequestedTotal := 0;
      AllowedTotal := 0;
      DATEN.ClearRegionStatistics(@Board1);
      DATEN.ClearRegionStatistics(@Board0);
      DATEN.ClearRegionStatistics(@Board2);
      DATEN.ClearRegionStatistics(@Board3);
      SecondaryRegionCount := 0;
      PalmAndFootprintCount := 0;
      LandTileCount := 0;
      ResetFirstRegionChildReferences(FirstChildReferences);
      ResetSecondRegionChildReferences(SecondChildReferences);
      TileCountBalancePercent := 50;
      CompositePercent := 50;
      WeightedMeanPercent := 50;
      for BandIndex := 0 to 9 do
      begin
        BandCompositePercents[BandIndex] := 50;
        BandScoreInputs[BandIndex] := 50;
      end;
    end;
  end;
  CountRegionLandAndPalmTiles;
end;

{ ADDRESS: MAIN 0x000d2ce9 }
procedure FreeRegionList;
var
  Head: PRegionState absolute MAP.RegionHeadOffset;
  Next: PRegionState;
begin
  while Head <> nil do
  begin
    Next := Head^.Next;
    FreeFirstRegionChildReferences(Head^.FirstChildReferences);
    FreeSecondRegionChildReferences(Head^.SecondChildReferences);
    FreeMem(Head, SizeOf(TRegionState));
    Head := Next;
  end;
end;

{$F-}
{ ADDRESS: MAIN 0x000d2d49 }
procedure RebuildRegionChildReferences;
var
  FirstHead: PRegionChildCoordinatesView absolute MAP.FirstRegionChildHeadOffset;
  SecondHead: PRegionChildCoordinatesView absolute MAP.SecondRegionChildHeadOffset;
  FirstChild, SecondChild: PRegionChildCoordinatesView;
  Parent: PRegionState;
begin
  FirstChild := FirstHead;
  while FirstChild <> nil do
  begin
    Parent := FindRegionById(GFX.GetRegionIdAtCell(FirstChild^.SignedX, FirstChild^.SignedY));
    PrependFirstRegionChildReference(Parent^.FirstChildReferences, FirstChild);
    FirstChild := FirstChild^.Next;
  end;
  SecondChild := SecondHead;
  while SecondChild <> nil do
  begin
    Parent := FindRegionById(GFX.GetRegionIdAtCell(SecondChild^.SignedX, SecondChild^.SignedY));
    PrependSecondRegionChildReference(Parent^.SecondChildReferences, SecondChild);
    SecondChild := SecondChild^.Next;
  end;
end;

{ ADDRESS: MAIN 0x000d2e05 }
procedure ReadFirstRegionChildren(var StateFile: file);
var
  Head: PRegionChildCoordinatesView absolute MAP.FirstRegionChildHeadOffset;
  NodeIndex: Word;
  Node, Current: PRegionChildCoordinatesView;
begin
  {$I-}
  FreeFirstRegionChildList;
  BlockRead(StateFile, MAP.FirstRegionChildCount, 2);
  if MAP.FirstRegionChildCount > 0 then
  begin
    GetMem(Head, FirstRegionChildNodeBytes);
    BlockRead(StateFile, Head^, FirstRegionChildNodeBytes);
  end;
  Current := Head;
  for NodeIndex := 2 to MAP.FirstRegionChildCount do
  begin
    GetMem(Node, FirstRegionChildNodeBytes);
    BlockRead(StateFile, Node^, FirstRegionChildNodeBytes);
    Current^.Next := Node;
    Current := Node;
  end;
  {$I+}
end;

{ ADDRESS: MAIN 0x000d2ebc }
procedure ReadSecondRegionChildren(var StateFile: file);
var
  Head: PRegionChildCoordinatesView absolute MAP.SecondRegionChildHeadOffset;
  NodeIndex: Word;
  Node, Current: PRegionChildCoordinatesView;
begin
  {$I-}
  FreeSecondRegionChildList;
  BlockRead(StateFile, MAP.SecondRegionChildCount, 2);
  if MAP.SecondRegionChildCount > 0 then
  begin
    GetMem(Head, SecondRegionChildNodeBytes);
    BlockRead(StateFile, Head^, SecondRegionChildNodeBytes);
  end;
  Current := Head;
  for NodeIndex := 2 to MAP.SecondRegionChildCount do
  begin
    GetMem(Node, SecondRegionChildNodeBytes);
    BlockRead(StateFile, Node^, SecondRegionChildNodeBytes);
    Current^.Next := Node;
    Current := Node;
  end;
  {$I+}
end;

{ ADDRESS: MAIN 0x000d2f73 }
procedure WriteFirstRegionChildren(var StateFile: file);
var
  Head: PRegionChildCoordinatesView absolute MAP.FirstRegionChildHeadOffset;
  NodeIndex: Word;
  Current: PRegionChildCoordinatesView;
begin
  {$I-}
  Current := Head;
  BlockWrite(StateFile, MAP.FirstRegionChildCount, 2);
  for NodeIndex := 1 to MAP.FirstRegionChildCount do
  begin
    BlockWrite(StateFile, Current^, FirstRegionChildNodeBytes);
    Current := Current^.Next;
  end;
  {$I+}
end;

{ ADDRESS: MAIN 0x000d2fe1 }
procedure WriteSecondRegionChildren(var StateFile: file);
var
  Head: PRegionChildCoordinatesView absolute MAP.SecondRegionChildHeadOffset;
  NodeIndex: Word;
  Current: PRegionChildCoordinatesView;
begin
  {$I-}
  Current := Head;
  BlockWrite(StateFile, MAP.SecondRegionChildCount, 2);
  for NodeIndex := 1 to MAP.SecondRegionChildCount do
  begin
    BlockWrite(StateFile, Current^, SecondRegionChildNodeBytes);
    Current := Current^.Next;
  end;
  {$I+}
end;

{ ADDRESS: MAIN 0x000d304f }
procedure ReadPlacementNodes(var StateFile: file);
var
  Head: PPlacementNode absolute MAP.PlacementHeadOffset;
  NodeIndex: Word;
  Node: PPlacementNode;
begin
  {$I-}
  FreePlacementList;
  BlockRead(StateFile, MAP.PlacementNodeCount, 2);
  for NodeIndex := 1 to MAP.PlacementNodeCount do
  begin
    GetMem(Node, PlacementNodeBytes);
    BlockRead(StateFile, Node^, PlacementNodeBytes);
    Node^.Next := Head;
    Head := Node;
  end;
  {$I+}
end;

{ ADDRESS: MAIN 0x000d30d0 }
procedure WritePlacementNodes(var StateFile: file);
var
  Head: PPlacementNode absolute MAP.PlacementHeadOffset;
  NodeIndex: Word;
  Current: PPlacementNode;
begin
  {$I-}
  Current := Head;
  BlockWrite(StateFile, MAP.PlacementNodeCount, 2);
  for NodeIndex := 1 to MAP.PlacementNodeCount do
  begin
    BlockWrite(StateFile, Current^, PlacementNodeBytes);
    Current := Current^.Next;
  end;
  {$I+}
end;

{ ADDRESS: MAIN 0x000d313e }
procedure ReadRegionNodes(var StateFile: file);
var
  Head: PRegionState absolute MAP.RegionHeadOffset;
  NodeIndex: Word;
  Node, Current: PRegionState;
begin
  {$I-}
  FreeRegionList;
  BlockRead(StateFile, MAP.HighestRegionId, 2);
  if MAP.HighestRegionId > 0 then
  begin
    GetMem(Head, SizeOf(TRegionState));
    BlockRead(StateFile, Head^, SizeOf(TRegionState));
    ResetFirstRegionChildReferences(Head^.FirstChildReferences);
    ResetSecondRegionChildReferences(Head^.SecondChildReferences);
  end;
  Current := Head;
  for NodeIndex := 2 to MAP.HighestRegionId do
  begin
    GetMem(Node, SizeOf(TRegionState));
    BlockRead(StateFile, Node^, SizeOf(TRegionState));
    ResetFirstRegionChildReferences(Node^.FirstChildReferences);
    ResetSecondRegionChildReferences(Node^.SecondChildReferences);
    Current^.Next := Node;
    Current := Node;
  end;
  Current^.Next := nil;
  {$I+}
end;

{ ADDRESS: MAIN 0x000d3244 }
procedure WriteRegionNodes(var StateFile: file);
var
  Head: PRegionState absolute MAP.RegionHeadOffset;
  NodeIndex: Word;
  Current: PRegionState;
begin
  {$I-}
  BlockWrite(StateFile, MAP.HighestRegionId, 2);
  Current := Head;
  for NodeIndex := 1 to MAP.HighestRegionId do
  begin
    BlockWrite(StateFile, Current^, SizeOf(TRegionState));
    Current := Current^.Next;
  end;
  {$I+}
end;
{$F+}

{ ADDRESS: MAIN 0x000d32b5 }
procedure ReadRegionState(var StateFile: file);
begin
  ReadRegionNodes(StateFile);
  ReadFirstRegionChildren(StateFile);
  ReadSecondRegionChildren(StateFile);
  ReadPlacementNodes(StateFile);
  RebuildRegionChildReferences;
end;

{ ADDRESS: MAIN 0x000d32df }
procedure WriteRegionState(var StateFile: file);
begin
  WriteRegionNodes(StateFile);
  WriteFirstRegionChildren(StateFile);
  WriteSecondRegionChildren(StateFile);
  WritePlacementNodes(StateFile);
end;
end.
