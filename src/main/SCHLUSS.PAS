unit Schluss;
{ Pascal reconstruction of German code segment 13 (13061 bytes).
  Role: form TSchlussform (component count 6), plus the region, region-child and placement lists
  and the region state that saved games read and write.
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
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
const
  FirstRegionChildNodeBytes = 44;
  SecondRegionChildNodeBytes = 27;
  PlacementNodeBytes = 13;
type
  TRegionTilePoint = packed record
    TileX, TileY: SmallInt;
  end;
  PFirstRegionChildNode = ^TFirstRegionChildNode;
  TFirstRegionChildNode = packed record
    Kind, WeightedTargetPercent, DistanceLookupValue: Byte;
    case Byte of
      0: (TileX, TileY: SmallInt; Condition: Byte; Next: PFirstRegionChildNode;
          RequestedQuantity: LongInt;
          OccupiedGuests: SmallInt;
          Fee: LongInt;
          ValueRatioScore: Byte;
          TilePositions: array[1..5] of LongInt;
          TileCount: Byte);
      1: (UnsignedX, UnsignedY: Word;
          ConditionUnsigned: Byte;
          NextUnsigned: PFirstRegionChildNode;
          RequestedQuantityUnsigned: LongInt;
          UnsignedOccupiedGuests: Word;
          FeeUnsigned: LongInt;
          ValueRatioScoreUnsigned: Byte;
          TileCoordinates: array[1..5] of TRegionTilePoint);
      2: (PackedPosition: LongInt);
  end;
  PSecondRegionChildNode = ^TSecondRegionChildNode;
  TSecondRegionChildNode = packed record
    Kind, WeightedTargetPercent, DistanceLookupValue: Byte;
    case Byte of
      0: (TileX, TileY: SmallInt; Condition: Byte; Next: PSecondRegionChildNode;
          AllocatedQuantity, RequestedQuantity: LongInt;
          ValueBand, AllocatedPercent: Byte;
          Price: LongInt;
          ValueRatioScore: Byte);
      1: (UnsignedX, UnsignedY: Word);
      2: (PackedPosition: LongInt);
  end;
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
  FirstRegionChildNodeSizeCheck = 1 div Ord(SizeOf(TFirstRegionChildNode) = FirstRegionChildNodeBytes);
  SecondRegionChildNodeSizeCheck = 1 div Ord(SizeOf(TSecondRegionChildNode) = SecondRegionChildNodeBytes);
  PlacementNodeSizeCheck = 1 div Ord(SizeOf(TPlacementNode) = PlacementNodeBytes);
type
  PRegionChildReference = ^TRegionChildReference;
  TRegionChildReference = packed record
    case Byte of
      0: (Child: PRegionChildCoordinatesView; Next: PRegionChildReference);
      1: (FirstChild: PFirstRegionChildNode);
      2: (SecondChild: PSecondRegionChildNode);
  end;
  PRegionState = ^TRegionState;
  TRegionState = packed record
    RegionId: SmallInt;
    ClassNineOrTenTileCount, TileCountBalancePercent, CompositePercent: Byte;
    BandCompositePercents: array[0..9] of Byte;
    WeightedMeanPercent: Byte;
    BandScoreInputs: array[0..9] of Byte;
    RequestedTotal, AllowedTotal: LongInt;
    case Boolean of
      False:
        (CapacityBoard: DATEN.TRegionStatistics;
          GuestBoard: DATEN.TRegionStatistics;
          DemandBoard: DATEN.TRegionStatistics;
          AllocatedDemandBoard: DATEN.TRegionStatistics;
          LandTileCount, PalmAndFootprintCount, SecondaryRegionCount: Word;
          FirstChildReferences: PRegionChildReference;
          SecondChildReferences: PRegionChildReference;
          Next: PRegionState);
      True:
        (Boards: array[0..3] of DATEN.TRegionStatistics);
  end;
const
  RegionStateSizeCheck = 1 div Ord(SizeOf(TRegionState) = 868);
procedure ResetFirstRegionChildList;
procedure ResetSecondRegionChildList;
procedure ResetPlacementList;
procedure ResetFirstRegionChildReferences(var Head: PRegionChildReference);
procedure ResetSecondRegionChildReferences(var Head: PRegionChildReference);
procedure AddFirstRegionChild(CellX, CellY, StructureKind: Byte);
procedure AddSecondRegionChild(CellX, CellY, StructureKind: Byte);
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
    Bitmaps: array[0..3] of TBitmap;
    SummaryButtons: array[1..5] of DATEN.TButtonCallbacks;
    SummaryLabels: array[1..8] of DATEN.TLabelCallbacks;
    MusicWasEnabled, MovieExitMode, FilmPlaying, MusicActive: Byte;
  public
    procedure LoadEndingText;
    procedure InitializeEndingWindow;
    procedure FreeEndingWindowBitmaps;
    procedure PlayQuitMovie;
    procedure ShowQuitMovie;
    procedure ShowGameOutcomeMovie;
    procedure ShowEndingSummary;
    procedure CloseEndingWindow;
    procedure FinishEndingMovie;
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
uses {$IFDEF PLUS}PLUSVIEW, LANGAME, {$ENDIF}
  HELP, ABRECHNE, MIDIPLAY, BAUMENU, SCHIRM, ENDE, WASNUN, PAUSE, GFX, GAMELOAD, DATMENU,
  MONITOR, WAVEFX, HIGHSCOR, GELDMENU, SOUND, MAP{$IFDEF WIN32}, BACKGROU{$ENDIF};
{$ELSE}
uses ABRECHNE, BAUMENU, SCHIRM, ENDE, GFX, DATMENU, MONITOR, HIGHSCOR, GELDMENU, WASNUN, PAUSE,
  HELP, SOUND, MAP{$IFDEF WIN32}, BACKGROU{$ENDIF};
{$ENDIF}

var
  EndingWindow: TSchlussform absolute MAP.EndingFormPtr;
  Score: DATEN.TEndingScoreStateView absolute DATEN.EndingScoreState;
  RegionHead: PRegionState absolute MAP.RegionHeadOffset;
  PlacementHead: PPlacementNode absolute MAP.PlacementHeadOffset;
  FirstChildCoordsHead: PRegionChildCoordinatesView absolute MAP.FirstRegionChildHeadOffset;
  SecondChildCoordsHead: PRegionChildCoordinatesView absolute MAP.SecondRegionChildHeadOffset;

{ ADDRESS: MAIN 0x000d0180 }
procedure TEndingResumeButton.Activate;
begin
  EndingWindow.CloseEndingWindow;
  TControl(MAP.MainScreenFormPtr).BringToFront;
  SCHIRM.ResumeMainAnimationTimer;
  if EndingWindow.MusicWasEnabled <> 0 then
    StartMusicPlayback;
end;

{ ADDRESS: MAIN 0x000d01b3 }
procedure TEndingScoresButton.Activate;
begin
  TControl(MAP.HighscoreFormPtr).Enabled := True;
  EndingWindow.Enabled := False;
  HIGHSCOR.Thighscoreform(MAP.HighscoreFormPtr).ShowHighScoreWindow;
end;

{ ADDRESS: MAIN 0x000d01df }
procedure TEndingQuitButton.Activate;
begin
  EndingWindow.Bild.Hide;
  EndingWindow.PlayQuitMovie;
end;

{ ADDRESS: MAIN 0x000d0201 }
procedure TEndingStartMenuButton.Activate;
begin
  EndingWindow.CloseEndingWindow;
  DATEN.ReturnToStartMenu;
end;

{ ADDRESS: MAIN 0x000d0218 }
procedure TEndingCloseButton.Activate;
begin
  EndingWindow.Bild.Hide;
  EndingWindow.PlayQuitMovie;
end;

{$I-}
{ ADDRESS: ENGLISH 0x000e0294 }
{ ADDRESS: MAIN 0x000d0288 }
procedure TSchlussform.LoadEndingText;
var
  CaptionFile: System.Text;
  TextLine: string;

{$F-}
  { ADDRESS: ENGLISH 0x000e023a }
  { ADDRESS: MAIN 0x000d023a }
  procedure SkipEndingTextLines(Stream: Pointer; LineCount: Word);
  type
    PText = ^TextFile;
  var
    LineIndex: Word;
  begin
    for LineIndex := 1 to LineCount do
      ReadLn(PText(Stream)^);
  end;
{$F+}

begin
  System.Assign(CaptionFile,
{$IFDEF ENGLISH}
    MAP.UpgradeDirectoryPath +
{$ELSE}
    MAP.TextDirectory +
{$ENDIF}
    'Schluss.txt');
  Reset(CaptionFile);
  ReadLn(CaptionFile, TextLine);
  SummaryLabels[1].Text := TextLine;
  ReadLn(CaptionFile, TextLine);
  SummaryLabels[2].Text := TextLine;
  if (DATEN.EndingFinanceColorState[DATEN.ScenarioWonFlag] <> 0) and
    (DATEN.ScenarioStateFlags[DATEN.ScenarioCheatUsedFlag] = 0) then
  begin
    ReadLn(CaptionFile, TextLine);
    SummaryLabels[3].Text := TextLine;
    ReadLn(CaptionFile);
  end
  else
  begin
    ReadLn(CaptionFile);
    ReadLn(CaptionFile, TextLine);
    SummaryLabels[3].Text := TextLine;
  end;
  if DATEN.ScenarioStateFlags[DATEN.ScenarioCheatUsedFlag] <> 0 then
  begin
    ReadLn(CaptionFile, TextLine);
    SummaryLabels[4].Text := TextLine;
    {$IFDEF PLUS}
    if MAP.GermanRetailMedia then SkipEndingTextLines(@CaptionFile, 16)
    else SkipEndingTextLines(@CaptionFile, 28);
{$ELSE}
    SkipEndingTextLines(@CaptionFile, {$IFDEF ENGLISH}28{$ELSE}16{$ENDIF});
{$ENDIF}
  end
  else
  begin
    ReadLn(CaptionFile);
    if DATEN.EndingFinanceColorState[DATEN.ScenarioWonFlag] = 0 then
      {$IFDEF PLUS}
    if MAP.GermanRetailMedia then SkipEndingTextLines(@CaptionFile, 8)
    else SkipEndingTextLines(@CaptionFile, 14);
{$ELSE}
    SkipEndingTextLines(@CaptionFile, {$IFDEF ENGLISH}14{$ELSE}8{$ENDIF});
{$ENDIF}
{$IFDEF ENGLISH}
{$IFDEF PLUS}
  if MAP.GermanRetailMedia then
  begin
    case ShortInt(DATEN.ScenarioStateFlags[DATEN.ActiveScenarioIndexFlag]) of
      DATEN.ScenarioRetirement:
        begin
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 7);
        end;
      DATEN.ScenarioTutorial:
        begin
          ReadLn(CaptionFile);
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 6);
        end;
      DATEN.ScenarioMoney:
        begin
          SkipEndingTextLines(@CaptionFile, 2);
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 5);
        end;
      DATEN.ScenarioGuests:
        begin
          SkipEndingTextLines(@CaptionFile, 3);
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 4);
        end;
      DATEN.ScenarioKing:
        begin
          SkipEndingTextLines(@CaptionFile, 4);
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 3);
        end;
      DATEN.ScenarioLuxury:
        begin
          SkipEndingTextLines(@CaptionFile, 5);
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 2);
        end;
      DATEN.ScenarioSurfer:
        begin
          SkipEndingTextLines(@CaptionFile, 6);
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 1);
        end;
      DATEN.ScenarioEco:
        begin
          SkipEndingTextLines(@CaptionFile, 7);
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
        end;
    end;
  end
  else
{$ENDIF}
  begin
    case ShortInt(DATEN.ScenarioStateFlags[DATEN.ActiveScenarioIndexFlag]) of
      DATEN.ScenarioRetirement:
        begin
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 13);
        end;
      DATEN.ScenarioTutorial:
        begin
          ReadLn(CaptionFile);
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 12);
        end;
      DATEN.ScenarioMoney:
        begin
          SkipEndingTextLines(@CaptionFile, 2);
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 11);
        end;
      DATEN.ScenarioGuests:
        begin
          SkipEndingTextLines(@CaptionFile, 3);
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 10);
        end;
      DATEN.ScenarioKing:
        begin
          SkipEndingTextLines(@CaptionFile, 4);
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 9);
        end;
      DATEN.ScenarioLuxury:
        begin
          SkipEndingTextLines(@CaptionFile, 5);
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 8);
        end;
      DATEN.ScenarioSurfer:
        begin
          SkipEndingTextLines(@CaptionFile, 6);
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 7);
        end;
      DATEN.ScenarioEco:
        begin
          SkipEndingTextLines(@CaptionFile, 7);
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 6);
        end;
      DATEN.ScenarioEastFrisia:
        begin
          SkipEndingTextLines(@CaptionFile, 8);
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 5);
        end;
      DATEN.ScenarioCamper:
        begin
          SkipEndingTextLines(@CaptionFile, 9);
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 4);
        end;
      DATEN.ScenarioBedAndBreakfast:
        begin
          SkipEndingTextLines(@CaptionFile, 10);
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 3);
        end;
      DATEN.ScenarioPrMiracle:
        begin
          SkipEndingTextLines(@CaptionFile, 11);
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 2);
        end;
      DATEN.ScenarioHurry:
        begin
          SkipEndingTextLines(@CaptionFile, 12);
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 1);
        end;
      DATEN.ScenarioChallenge:
        begin
          SkipEndingTextLines(@CaptionFile, 13);
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
        end;
    end;
  end;
{$ELSE}
    case ShortInt(DATEN.ScenarioStateFlags[DATEN.ActiveScenarioIndexFlag]) of
      DATEN.ScenarioRetirement:
        begin
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 7);
        end;
      DATEN.ScenarioTutorial:
        begin
          ReadLn(CaptionFile);
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 6);
        end;
      DATEN.ScenarioMoney:
        begin
          SkipEndingTextLines(@CaptionFile, 2);
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 5);
        end;
      DATEN.ScenarioGuests:
        begin
          SkipEndingTextLines(@CaptionFile, 3);
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 4);
        end;
      DATEN.ScenarioKing:
        begin
          SkipEndingTextLines(@CaptionFile, 4);
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 3);
        end;
      DATEN.ScenarioLuxury:
        begin
          SkipEndingTextLines(@CaptionFile, 5);
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 2);
        end;
      DATEN.ScenarioSurfer:
        begin
          SkipEndingTextLines(@CaptionFile, 6);
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
          SkipEndingTextLines(@CaptionFile, 1);
        end;
      DATEN.ScenarioEco:
        begin
          SkipEndingTextLines(@CaptionFile, 7);
          ReadLn(CaptionFile, TextLine);
          SummaryLabels[4].Text := TextLine;
        end;
    end;
{$ENDIF}
    if DATEN.EndingFinanceColorState[DATEN.ScenarioWonFlag] <> 0 then
      {$IFDEF PLUS}
    if MAP.GermanRetailMedia then SkipEndingTextLines(@CaptionFile, 8)
    else SkipEndingTextLines(@CaptionFile, 14);
{$ELSE}
    SkipEndingTextLines(@CaptionFile, {$IFDEF ENGLISH}14{$ELSE}8{$ENDIF});
{$ENDIF}
  end;
  ReadLn(CaptionFile, TextLine);
  SummaryLabels[5].Text := TextLine + ' ' + GFX.FormatScaledInteger(ABRECHNE.ComputeActorNetWorth(1));
  ReadLn(CaptionFile, TextLine);
  SummaryLabels[5].Text := SummaryLabels[5].Text + ' ' + TextLine;
  ReadLn(CaptionFile, TextLine);
  SummaryLabels[6].Text := TextLine + ' ' +
    IntToStr(GELDMENU.TGeldmenuform(MAP.FinanceMenuFormPtr).SumRecentFinanceHistory(1));
  ReadLn(CaptionFile, TextLine);
  SummaryLabels[6].Text := SummaryLabels[6].Text + ' ' + TextLine;
  ReadLn(CaptionFile, TextLine);
  SummaryLabels[7].Text := TextLine + ' ' + IntToStr(Score.RatingScore);
  ReadLn(CaptionFile, TextLine);
  SummaryLabels[7].Text := SummaryLabels[7].Text + ' ' + TextLine;
  ReadLn(CaptionFile, TextLine);
  SummaryLabels[8].Text := TextLine;
  ReadLn(CaptionFile, TextLine);
  SummaryButtons[1].Text := TextLine;
  ReadLn(CaptionFile, TextLine);
  SummaryButtons[2].Text := TextLine;
  ReadLn(CaptionFile, TextLine);
  SummaryButtons[3].Text := TextLine;
  ReadLn(CaptionFile, TextLine);
  SummaryButtons[4].Text := TextLine;
  System.Close(CaptionFile);
end;
{$I+}

const
  SummaryBitmapSlot = 0;

{ ADDRESS: MAIN 0x000d09a5 }
procedure TSchlussform.InitializeEndingWindow;
const
  MovieFrameBitmapSlot = 1;
  SummaryButtonBitmapSlot = 2;
  PressedSummaryButtonBitmapSlot = 3;
begin
  MusicActive := 0;
  Bitmaps[SummaryBitmapSlot] := TBitmap.Create;
  Bitmaps[MovieFrameBitmapSlot] := TBitmap.Create;
  Bitmaps[SummaryButtonBitmapSlot] := TBitmap.Create;
  Bitmaps[PressedSummaryButtonBitmapSlot] := TBitmap.Create;
  Bitmaps[MovieFrameBitmapSlot].LoadFromFile(MAP.BitmapDirectory + 'schlrahm.bmp');
  Bitmaps[SummaryButtonBitmapSlot].LoadFromFile(MAP.BitmapDirectory + 'schlkn.bmp');
  Bitmaps[PressedSummaryButtonBitmapSlot].LoadFromFile(MAP.BitmapDirectory + 'schlknpr.bmp');
  PNativeEndingResumeButton(@SummaryButtons[1])^.Initialize(
    @Bitmaps[SummaryButtonBitmapSlot], @Bitmaps[PressedSummaryButtonBitmapSlot], '', 9, 15, 294, 90, 22);
  PNativeEndingScoresButton(@SummaryButtons[2])^.Initialize(
    @Bitmaps[SummaryButtonBitmapSlot], @Bitmaps[PressedSummaryButtonBitmapSlot], '', 9, 119, 294, 90, 22);
  PNativeEndingQuitButton(@SummaryButtons[3])^.Initialize(
    @Bitmaps[SummaryButtonBitmapSlot], @Bitmaps[PressedSummaryButtonBitmapSlot], '', 9, 223, 294, 90, 22);
  PNativeEndingStartMenuButton(@SummaryButtons[4])^.Initialize(
    @Bitmaps[SummaryButtonBitmapSlot], @Bitmaps[PressedSummaryButtonBitmapSlot], '', 9, 327, 294, 90, 22);
  PNativeEndingCloseButton(@SummaryButtons[5])^.Initialize(
    @MAP.SharedButtonBitmaps[MAP.SharedBitmapClose],
    @MAP.SharedButtonBitmaps[MAP.SharedBitmapClosePressed], '', 9, 0, 0, 16, 16);
  DATEN.PNativeTextLabel(@SummaryLabels[1])^.Initialize('', 1, 1, 16, 0, 416, 16);
  DATEN.PNativeTextLabel(@SummaryLabels[2])^.Initialize('', 1, 9, 16, 32, 400, 32);
  DATEN.PNativeTextLabel(@SummaryLabels[3])^.Initialize('', 1, 9, 16, 74, 400, 32);
  DATEN.PNativeTextLabel(@SummaryLabels[4])^.Initialize('', 1, 9, 16, 116, 400, 32);
  DATEN.PNativeTextLabel(@SummaryLabels[5])^.Initialize('', 1, 9, 16, 158, 400, 32);
  DATEN.PNativeTextLabel(@SummaryLabels[6])^.Initialize('', 1, 9, 16, 200, 400, 32);
  DATEN.PNativeTextLabel(@SummaryLabels[7])^.Initialize('', 1, 9, 16, 242, 400, 16);
  DATEN.PNativeTextLabel(@SummaryLabels[8])^.Initialize('', 1, 9, 16, 268, 400, 16);
  Height := 330;
  Width := 442;
  with Bild do
  begin
    Height := 320;
    Width := 432;
    Left := 0;
    Top := 0;
  end;
  with Image1 do
  begin
    Height := 330;
    Width := 442;
    Left := 0;
    Top := 0;
    Canvas.Draw(0, 0, Bitmaps[MovieFrameBitmapSlot]);
  end;
  with Panel1 do
  begin
    Height := 320;
    Width := 432;
    Left := 5;
    Top := 5;
  end;
  Top := (Integer(MAP.DisplayHeight) - Height) div 2;
  Left := (Integer(MAP.DisplayWidth) - Width) div 2;
  Enabled := True;
  LoadEndingText;
  Timer1.Enabled := True;
end;

{ ADDRESS: MAIN 0x000d0e1a }
procedure TSchlussform.FreeEndingWindowBitmaps;
begin
  Bitmaps[2].Free;
  Bitmaps[3].Free;
  Bitmaps[0].Free;
  Bitmaps[1].Free;
end;

{$IFDEF WIN32}
procedure FinishQuit(WindowView: TSchlussform);
begin
  WindowView.Panel1.Hide;
  WindowView.CloseEndingWindow;
  ReleaseGameSession;
  Application.Terminate;
end;
{$ENDIF}

{ ADDRESS: MAIN 0x000d0e68 }
procedure TSchlussform.PlayQuitMovie;
{$IFDEF WIN32}
var
  MovieOpen: Boolean;
{$ENDIF}
begin
  Height := 330;
  Width := 442;
  Image1.Show;
  FilmPlaying := 0;
  MovieExitMode := 1;
  Application.ProcessMessages;
  TForm(MAP.DummyFormPtr).SetFocus;
  TControl(MAP.DummyFormPtr).Enabled := True;
  DeactivateWaveMixer;
  Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABEnde.avi';
{$IFDEF WIN32}
  MovieOpen := False;
  with Filmplayer do
    try
      Open;
      MovieOpen := Error = 0;
      if MovieOpen then
      begin
        Play;
        FilmPlaying := Ord(Error = 0);
      end;
    except
      on EMCIDeviceError do FilmPlaying := 0;
    end;
  if FilmPlaying = 0 then
  begin
    if MovieOpen then Filmplayer.Close;
    FinishQuit(Self);
    Exit;
  end;
{$ELSE}
  Filmplayer.Open;
  Filmplayer.Play;
  FilmPlaying := 1;
{$ENDIF}
  Application.ProcessMessages;
  Panel1.Show;
  Panel1.BringToFront;
end;

{ ADDRESS: MAIN 0x000d0f52 }
procedure TSchlussform.ShowQuitMovie;
begin
{$IFDEF PLUS}
  LANGAME.StopLanGame;
{$ENDIF}
  SCHIRM.PauseMainAnimationTimer;
  CloseNewsMonitor;
  DATEN.SaveAndDisableOtherWindows(DATEN.WindowIndexEnding);
  Application.ProcessMessages;
  InitializeEndingWindow;
  Show;
  PlayQuitMovie;
end;

{ ADDRESS: ENGLISH 0x000e128d }
{ ADDRESS: MAIN 0x000d1016 }
procedure TSchlussform.ShowGameOutcomeMovie;
begin
  Image1.Show;
  FilmPlaying := 0;
  MovieExitMode := 0;
  SCHIRM.PauseMainAnimationTimer;
  MusicWasEnabled := DATEN.MusicOptionsView.Enabled;
  StopMusicPlayback;
  HELP.THelpform(MAP.ContextHintFormSlot.FormPointer).CollapseControlHeight;
  CloseNewsMonitor;
  DATEN.SaveAndDisableOtherWindows(DATEN.WindowIndexEnding);
  InitializeEndingWindow;
  Show;
  Application.ProcessMessages;
  TForm(MAP.DummyFormPtr).SetFocus;
  TControl(MAP.DummyFormPtr).Enabled := True;
  if (DATEN.EndingFinanceColorState[DATEN.ScenarioWonFlag] <> 0) and
    (DATEN.ScenarioStateFlags[DATEN.ScenarioCheatUsedFlag] = 0) then
  begin
    MusikPlayer.FileName := MAP.MusicDirectoryView.Directory + 'gewonn.mid';
    case ShortInt(DATEN.ScenarioStateFlags[DATEN.ActiveScenarioIndexFlag]) of
      DATEN.ScenarioRetirement: Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABrente.avi';
      DATEN.ScenarioMoney: Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABgeld.avi';
      DATEN.ScenarioKing: Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABking.avi';
      DATEN.ScenarioGuests: Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABleute.avi';
      DATEN.ScenarioEco: Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABoeko.avi';
      DATEN.ScenarioSurfer: Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABsurfer.avi';
      DATEN.ScenarioLuxury: Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABluxus.avi';
    end;
{$IFDEF ENGLISH}
    { Keep unreferenced English short-string pool entries. The last encodes
      the twelve native tail bytes. }
    if False then
    begin
      Filmplayer.FileName := 'ABluxus.avi';
      Filmplayer.FileName := 'ABoeko.avi';
      Filmplayer.FileName := 'ABrente.avi';
      Filmplayer.FileName := 'ABgeld.avi';
      Filmplayer.FileName := 'ABleute.avi';
      Filmplayer.FileName := 'ABking.avi';
      Filmplayer.FileName := #0#2#0#152#9#2#0#3#24#2#198;
    end;
    case ShortInt(DATEN.ScenarioStateFlags[DATEN.ActiveScenarioIndexFlag]) of
      DATEN.ScenarioEastFrisia: Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABFries.avi';
      DATEN.ScenarioCamper: Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABCamper.avi';
      DATEN.ScenarioBedAndBreakfast: Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABBBonly.avi';
      DATEN.ScenarioPrMiracle: Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABPRWund.avi';
      DATEN.ScenarioHurry: Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABHurry.avi';
      DATEN.ScenarioChallenge: Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABChalle.avi';
    end;
{$ENDIF}
  end
  else
  begin
    MusikPlayer.FileName := MAP.MusicDirectoryView.Directory + 'pleite.mid';
    Filmplayer.FileName := MAP.MovieDirectoryView.Directory + 'ABPleite.avi';
  end;
  DeactivateWaveMixer;
  MusikPlayer.Open;
  MusikPlayer.Play;
  MusicActive := 1;
  Filmplayer.Open;
  Filmplayer.Play;
  FilmPlaying := 1;
  Application.ProcessMessages;
  Panel1.Show;
  Panel1.BringToFront;
end;

{ ADDRESS: MAIN 0x000d1340 }
procedure TSchlussform.ShowEndingSummary;
begin
  Image1.Hide;
  Height := 320;
  Width := 432;
{$IFDEF PLUS}
  Bild.Width := 432;
  Bild.Height := 320;
  PrepareScaledBitmap(Bild);
  ScalePanel(Self, Bild);
{$ENDIF}
  Top := (Integer(MAP.DisplayHeight) - Height) div 2;
  Left := (Integer(MAP.DisplayWidth) - Width) div 2;
  Bitmaps[SummaryBitmapSlot].LoadFromFile(MAP.BitmapDirectory + 'schluss.bmp');
{$IFDEF PLUS}
  LogicalCanvas(Bild).Draw(0, 0, Bitmaps[SummaryBitmapSlot]);
{$ELSE}
  Bild.Canvas.Draw(0, 0, Bitmaps[SummaryBitmapSlot]);
{$ENDIF}
  if (DATEN.EndingFinanceColorState[DATEN.ScenarioWonFlag] <> 0) and
    (DATEN.ScenarioStateFlags[DATEN.ScenarioCheatUsedFlag] = 0) then
    SummaryButtons[1].Enable(Bild);
  SummaryButtons[2].Enable(Bild);
  SummaryButtons[3].Enable(Bild);
  SummaryButtons[4].Enable(Bild);
  SummaryButtons[5].Enable(Bild);
  SummaryLabels[1].Enable(Bild);
  SummaryLabels[2].Enable(Bild);
  SummaryLabels[3].Enable(Bild);
  SummaryLabels[4].Enable(Bild);
  SummaryLabels[5].Enable(Bild);
  SummaryLabels[6].Enable(Bild);
  SummaryLabels[7].Enable(Bild);
  if Score.HasRecordedHighScore <> 0 then
    SummaryLabels[8].Enable(Bild);
  Bild.Show;
  Bild.Enabled := True;
  Enabled := True;
  SetFocus;
end;

{ ADDRESS: MAIN 0x000d1593 }
procedure TSchlussform.CloseEndingWindow;
begin
  Hide;
  Timer1.Enabled := False;
  if MusicActive <> 0 then
  begin
    MusikPlayer.Stop;
    MusikPlayer.Eject;
    MusikPlayer.Close;
    MusicActive := 0;
  end;
  DATEN.RestoreWindowEnabledStates;
  EndingWindow.Bild.Hide;
  EndingWindow.FreeEndingWindowBitmaps;
end;

{ ADDRESS: MAIN 0x000d1613 }
procedure TSchlussform.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if SummaryButtons[1].HandleMouseDown(X, Y, Bild) or
    SummaryButtons[2].HandleMouseDown(X, Y, Bild) or
    SummaryButtons[3].HandleMouseDown(X, Y, Bild) or
    SummaryButtons[4].HandleMouseDown(X, Y, Bild) or
    SummaryButtons[5].HandleMouseDown(X, Y, Bild) then
    Bild.Refresh;
end;

{ ADDRESS: MAIN 0x000d16e0 }
procedure TSchlussform.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if SummaryButtons[1].HandleMouseUp(X, Y, Bild) or
    SummaryButtons[2].HandleMouseUp(X, Y, Bild) or
    SummaryButtons[3].HandleMouseUp(X, Y, Bild) or
    SummaryButtons[4].HandleMouseUp(X, Y, Bild) or
    SummaryButtons[5].HandleMouseUp(X, Y, Bild) then
    Bild.Refresh;
end;

{ ADDRESS: MAIN 0x000d17ad }
procedure TSchlussform.FinishEndingMovie;
begin
  if FilmPlaying <> 0 then
  begin
    FilmPlaying := 0;
    case MovieExitMode of
      0:
        begin
          Filmplayer.Stop;
          Filmplayer.Eject;
          Filmplayer.Close;
          Panel1.Hide;
          ShowEndingSummary;
        end;
      1:
        begin
{$IFDEF WIN32}
          Filmplayer.Close;
          FinishQuit(Self);
          Exit;
{$ELSE}
          Filmplayer.Stop;
          Filmplayer.Eject;
          Filmplayer.Close;
          Panel1.Hide;
          EndingWindow.CloseEndingWindow;
          ReleaseGameSession;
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
{$IFDEF WIN32}
  if (FilmPlaying <> 0) and AVIPlaybackFinished(Filmplayer) then
{$ELSE}
  if (FilmPlaying <> 0) and (Filmplayer.Length = Filmplayer.Position) then
{$ENDIF}
    FinishEndingMovie;
  if (MusicActive <> 0) and (MusikPlayer.Length = MusikPlayer.Position) then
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
  FinishEndingMovie;
end;

{ ADDRESS: MAIN 0x000d199b }
procedure TSchlussform.Panel1Click(Sender: TObject);
begin
  FinishEndingMovie;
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
procedure AddFirstRegionChild(CellX, CellY, StructureKind: Byte);
var
  Head: PFirstRegionChildNode absolute MAP.FirstRegionChildHeadOffset;
  Node: PFirstRegionChildNode;
  Parent: PRegionState;
begin
  GetMem(Node, SizeOf(TFirstRegionChildNode));
  with Node^ do
  begin
    TileX := CellX;
    TileY := CellY;
    Condition := MAP.FullBuildingCondition;
    Kind := StructureKind;
    Fee := GFX.PBuildingPriceTable(MAP.BuildingPricesPtr)^[Kind].RevenueRate;
    ValueRatioScore := 80;
    TileCount := 0;
    WeightedTargetPercent := GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[Kind].BaseScore.LowByte;
    UnsignedOccupiedGuests := 0;
    RequestedQuantity := 0;
    DistanceLookupValue := MAP.EconomyModelState.RoadConnectionConversions[SmallInt
      (GFX.FindEligibleRegionTileDistance(TileX, TileY,
        GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Width + TileX - 1,
        GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Height + TileY - 1))];
    Next := Head;
  end;
  Head := Node;
  Inc(MAP.FirstRegionChildCount);
  Parent := FindRegionById(GFX.GetRegionIdAtCell(Head^.TileX, Head^.TileY));
  PrependFirstRegionChildReference(Parent^.FirstChildReferences, PRegionChildCoordinatesView(Head));
end;

{ ADDRESS: MAIN 0x000d1b3e }
procedure AddSecondRegionChild(CellX, CellY, StructureKind: Byte);
var
  Head: PSecondRegionChildNode absolute MAP.SecondRegionChildHeadOffset;
  Node: PSecondRegionChildNode;
  Parent: PRegionState;
begin
  GetMem(Node, SizeOf(TSecondRegionChildNode));
  with Node^ do
  begin
    Kind := StructureKind;
    TileX := CellX;
    TileY := CellY;
    DistanceLookupValue := MAP.EconomyModelState.RoadConnectionConversions[SmallInt
      (GFX.FindEligibleRegionTileDistance(TileX, TileY,
        GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Width + TileX - 1,
        GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[Kind].Height + TileY - 1))];
    Condition := MAP.FullBuildingCondition;
    Next := Head;
    WeightedTargetPercent := GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[Kind].BaseScore.LowByte;
    AllocatedQuantity := 0;
    RequestedQuantity := 0;
    ValueBand := 0;
    AllocatedPercent := 0;
    Price := GFX.PBuildingPriceTable(MAP.BuildingPricesPtr)^[Kind].RevenueRate;
    ValueRatioScore := 0;
  end;
  Head := Node;
  Inc(MAP.SecondRegionChildCount);
  Parent := FindRegionById(GFX.GetRegionIdAtCell(Head^.TileX, Head^.TileY));
  PrependSecondRegionChildReference(Parent^.SecondChildReferences, PRegionChildCoordinatesView(Head));
end;

{ ADDRESS: MAIN 0x000d1c7d }
procedure AddPlacementNode(TileX, TileY, StructureKind, PlacementCategoryIndex: Byte);
var
  Node: PPlacementNode;
begin
  GetMem(Node, SizeOf(TPlacementNode));
  with Node^ do
  begin
    CellX := TileX;
    CellY := TileY;
    if DATEN.EndingFinanceColorState[DATEN.FreeBuildModeFlag] <> 0 then
      TicksRemaining := 1
    else
      TicksRemaining := Word(GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[StructureKind].InitialCountdown);
    Kind := StructureKind;
    CategoryIndex := PlacementCategoryIndex;
    Next := PlacementHead;
  end;
  PlacementHead := Node;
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
  Current, Prev: PRegionChildCoordinatesView;
  Found: Boolean;
  Parent: PRegionState;
begin
  if FirstChildCoordsHead = nil then Exit;
  Current := FirstChildCoordsHead;
  Prev := FirstChildCoordsHead;
  Found := False;
  if (TileX = FirstChildCoordsHead^.X) and (TileY = FirstChildCoordsHead^.Y) then
  begin
    Parent := FindRegionById(GFX.GetRegionIdAtCell(FirstChildCoordsHead^.X, FirstChildCoordsHead^.Y));
    RemoveFirstRegionChildReference(Parent^.FirstChildReferences, FirstChildCoordsHead);
    FirstChildCoordsHead := FirstChildCoordsHead^.Next;
    FreeMem(Current, FirstRegionChildNodeBytes);
    Found := True;
    Dec(MAP.FirstRegionChildCount);
  end
  else
  begin
    Current := FirstChildCoordsHead^.Next;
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
  Current, Prev: PRegionChildCoordinatesView;
  Found: Boolean;
  Parent: PRegionState;
begin
  if SecondChildCoordsHead = nil then Exit;
  Current := SecondChildCoordsHead;
  Prev := SecondChildCoordsHead;
  Found := False;
  if (TileX = SecondChildCoordsHead^.X) and (TileY = SecondChildCoordsHead^.Y) then
  begin
    Parent := FindRegionById(GFX.GetRegionIdAtCell(SecondChildCoordsHead^.X, SecondChildCoordsHead^.Y));
    RemoveSecondRegionChildReference(Parent^.SecondChildReferences, SecondChildCoordsHead);
    SecondChildCoordsHead := SecondChildCoordsHead^.Next;
    FreeMem(Current, SecondRegionChildNodeBytes);
    Found := True;
    Dec(MAP.SecondRegionChildCount);
  end
  else
  begin
    Current := SecondChildCoordsHead^.Next;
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
  Current, Prev: PPlacementNode;
  Found: Boolean;
begin
  if PlacementHead <> nil then
  begin
    Current := PlacementHead;
    Prev := PlacementHead;
    Found := False;
    if PlacementHead = PPlacementNode(Placement) then
    begin
      PlacementHead := PlacementHead^.Next;
      FreeMem(Current, PlacementNodeBytes);
      Found := True;
      Dec(MAP.PlacementNodeCount);
    end
    else
    begin
      Current := PlacementHead^.Next;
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
  Next: PRegionChildCoordinatesView;
begin
  while FirstChildCoordsHead <> nil do
  begin
    Next := FirstChildCoordsHead^.Next;
    FreeMem(FirstChildCoordsHead, FirstRegionChildNodeBytes);
    FirstChildCoordsHead := Next;
  end;
  MAP.FirstRegionChildCount := 0;
end;

{ ADDRESS: MAIN 0x000d2479 }
procedure FreeSecondRegionChildList;
var
  Next: PRegionChildCoordinatesView;
begin
  while SecondChildCoordsHead <> nil do
  begin
    Next := SecondChildCoordsHead^.Next;
    FreeMem(SecondChildCoordsHead, SecondRegionChildNodeBytes);
    SecondChildCoordsHead := Next;
  end;
  MAP.SecondRegionChildCount := 0;
end;

{ ADDRESS: MAIN 0x000d24bd }
procedure FreePlacementList;
var
  Next: PPlacementNode;
begin
  while PlacementHead <> nil do
  begin
    Next := PlacementHead^.Next;
    FreeMem(PlacementHead, PlacementNodeBytes);
    PlacementHead := Next;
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
  Current: PRegionState;
  Found: Boolean;
begin
  Found := False;
  Current := RegionHead;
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
  BandIndex: Word;
  Node: PRegionState;
begin
  Inc(MAP.HighestRegionId);
  GetMem(Node, SizeOf(TRegionState));
  Node^.Next := RegionHead;
  RegionHead := Node;
  with RegionHead^ do
  begin
    RegionId := MAP.HighestRegionId;
    ClassNineOrTenTileCount := 0;
    RequestedTotal := 0;
    AllowedTotal := 0;
    DATEN.ClearRegionStatistics(@GuestBoard);
    DATEN.ClearRegionStatistics(@CapacityBoard);
    DATEN.ClearRegionStatistics(@DemandBoard);
    DATEN.ClearRegionStatistics(@AllocatedDemandBoard);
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
      GuestBoard := DATEN.AddRegionStatistics(GuestBoard, SourceRegion^.GuestBoard);
      CapacityBoard := DATEN.AddRegionStatistics(CapacityBoard, SourceRegion^.CapacityBoard);
      DemandBoard := DATEN.AddRegionStatistics(DemandBoard, SourceRegion^.DemandBoard);
      AllocatedDemandBoard := DATEN.AddRegionStatistics(AllocatedDemandBoard, SourceRegion^.AllocatedDemandBoard);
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
  Node, Prev, Next, NewHead: PRegionState;
  HalfX, TileY: Word;
begin
  if MAP.HighestRegionId = RegionId then
  begin
    Node := RegionHead^.Next;
    FreeMem(RegionHead, SizeOf(TRegionState));
    RegionHead := Node;
  end
  else
  begin
    if RegionId + 1 = MAP.HighestRegionId then
    begin
      Node := RegionHead^.Next;
      RegionHead^.Next := Node^.Next;
      FreeMem(Node, SizeOf(TRegionState));
      RegionHead^.RegionId := RegionId;
    end
    else
    begin
      Prev := FindRegionById(RegionId + 1);
      Node := Prev^.Next;
      Next := Node^.Next;
      NewHead := RegionHead^.Next;
      Prev^.Next := RegionHead;
      RegionHead^.Next := Next;
      RegionHead := NewHead;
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
  RegionIndex, BandIndex: Integer;
  Node: PRegionState;
begin
  RegionHead := nil;
  for RegionIndex := 1 to MAP.HighestRegionId do
  begin
    GetMem(Node, SizeOf(TRegionState));
    Node^.Next := RegionHead;
    RegionHead := Node;
    with RegionHead^ do
    begin
      RegionId := RegionIndex;
      ClassNineOrTenTileCount := 0;
      RequestedTotal := 0;
      AllowedTotal := 0;
      DATEN.ClearRegionStatistics(@GuestBoard);
      DATEN.ClearRegionStatistics(@CapacityBoard);
      DATEN.ClearRegionStatistics(@DemandBoard);
      DATEN.ClearRegionStatistics(@AllocatedDemandBoard);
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
  Next: PRegionState;
begin
  while RegionHead <> nil do
  begin
    Next := RegionHead^.Next;
    FreeFirstRegionChildReferences(RegionHead^.FirstChildReferences);
    FreeSecondRegionChildReferences(RegionHead^.SecondChildReferences);
    FreeMem(RegionHead, SizeOf(TRegionState));
    RegionHead := Next;
  end;
end;

{$F-}
{ ADDRESS: MAIN 0x000d2d49 }
procedure RebuildRegionChildReferences;
var
  FirstChild, SecondChild: PRegionChildCoordinatesView;
  Parent: PRegionState;
begin
  FirstChild := FirstChildCoordsHead;
  while FirstChild <> nil do
  begin
    Parent := FindRegionById(GFX.GetRegionIdAtCell(FirstChild^.SignedX, FirstChild^.SignedY));
    PrependFirstRegionChildReference(Parent^.FirstChildReferences, FirstChild);
    FirstChild := FirstChild^.Next;
  end;
  SecondChild := SecondChildCoordsHead;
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
  NodeIndex: Word;
  Node, Current: PRegionChildCoordinatesView;
begin
  {$I-}
  FreeFirstRegionChildList;
  BlockRead(StateFile, MAP.FirstRegionChildCount, 2);
  if MAP.FirstRegionChildCount > 0 then
  begin
    GetMem(FirstChildCoordsHead, FirstRegionChildNodeBytes);
    BlockRead(StateFile, FirstChildCoordsHead^, FirstRegionChildNodeBytes);
  end;
  Current := FirstChildCoordsHead;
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
  NodeIndex: Word;
  Node, Current: PRegionChildCoordinatesView;
begin
  {$I-}
  FreeSecondRegionChildList;
  BlockRead(StateFile, MAP.SecondRegionChildCount, 2);
  if MAP.SecondRegionChildCount > 0 then
  begin
    GetMem(SecondChildCoordsHead, SecondRegionChildNodeBytes);
    BlockRead(StateFile, SecondChildCoordsHead^, SecondRegionChildNodeBytes);
  end;
  Current := SecondChildCoordsHead;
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
  NodeIndex: Word;
  Current: PRegionChildCoordinatesView;
begin
  {$I-}
  Current := FirstChildCoordsHead;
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
  NodeIndex: Word;
  Current: PRegionChildCoordinatesView;
begin
  {$I-}
  Current := SecondChildCoordsHead;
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
    Node^.Next := PlacementHead;
    PlacementHead := Node;
  end;
  {$I+}
end;

{ ADDRESS: MAIN 0x000d30d0 }
procedure WritePlacementNodes(var StateFile: file);
var
  NodeIndex: Word;
  Current: PPlacementNode;
begin
  {$I-}
  Current := PlacementHead;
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
  NodeIndex: Word;
  Node, Current: PRegionState;
begin
  {$I-}
  FreeRegionList;
  BlockRead(StateFile, MAP.HighestRegionId, 2);
  if MAP.HighestRegionId > 0 then
  begin
    GetMem(RegionHead, SizeOf(TRegionState));
    BlockRead(StateFile, RegionHead^, SizeOf(TRegionState));
    ResetFirstRegionChildReferences(RegionHead^.FirstChildReferences);
    ResetSecondRegionChildReferences(RegionHead^.SecondChildReferences);
  end;
  Current := RegionHead;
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
  NodeIndex: Word;
  Current: PRegionState;
begin
  {$I-}
  BlockWrite(StateFile, MAP.HighestRegionId, 2);
  Current := RegionHead;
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
