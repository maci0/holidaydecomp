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
  LodgingNodeBytes = 44;
  FacilityNodeBytes = 27;
  PlacementNodeBytes = 13;
type
  TRegionTilePoint = packed record
    TileX, TileY: SmallInt;
  end;
  PLodgingNode = ^TLodgingNode;
  TLodgingNode = packed record
    Kind, WeightedTargetPercent, DistanceLookupValue: Byte;
    case Byte of
      0: (TileX, TileY: SmallInt; Condition: Byte; Next: PLodgingNode;
          RequestedQuantity: LongInt;
          OccupiedGuests: SmallInt;
          Fee: LongInt;
          ValueRatioScore: Byte;
          TilePositions: array[1..5] of LongInt;
          TileCount: Byte);
      1: (UnsignedX, UnsignedY: Word;
          ConditionUnsigned: Byte;
          NextUnsigned: PLodgingNode;
          RequestedQuantityUnsigned: LongInt;
          UnsignedOccupiedGuests: Word;
          FeeUnsigned: LongInt;
          ValueRatioScoreUnsigned: Byte;
          TileCoordinates: array[1..5] of TRegionTilePoint);
      2: (PackedPosition: LongInt);
  end;
  PFacilityNode = ^TFacilityNode;
  TFacilityNode = packed record
    Kind, WeightedTargetPercent, DistanceLookupValue: Byte;
    case Byte of
      0: (TileX, TileY: SmallInt; Condition: Byte; Next: PFacilityNode;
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
  LodgingNodeSizeCheck = 1 div Ord(SizeOf(TLodgingNode) = LodgingNodeBytes);
  FacilityNodeSizeCheck = 1 div Ord(SizeOf(TFacilityNode) = FacilityNodeBytes);
  PlacementNodeSizeCheck = 1 div Ord(SizeOf(TPlacementNode) = PlacementNodeBytes);
type
  PRegionChildReference = ^TRegionChildReference;
  TRegionChildReference = packed record
    case Byte of
      0: (Child: PRegionChildCoordinatesView; Next: PRegionChildReference);
      1: (LodgingNode: PLodgingNode);
      2: (FacilityNode: PFacilityNode);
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
          LodgingReferences: PRegionChildReference;
          FacilityReferences: PRegionChildReference;
          Next: PRegionState);
      True:
        (Boards: array[0..3] of DATEN.TRegionStatistics);
  end;
const
  RegionStateSizeCheck = 1 div Ord(SizeOf(TRegionState) = 868);
procedure ResetLodgingList;
procedure ResetFacilityList;
procedure ResetPlacementList;
procedure ResetLodgingReferences(var Head: PRegionChildReference);
procedure ResetFacilityReferences(var Head: PRegionChildReference);
procedure AddLodgingNode(CellX, CellY, StructureKind: Byte);
procedure AddFacilityNode(CellX, CellY, StructureKind: Byte);
procedure AddPlacementNode(TileX, TileY, StructureKind, PlacementCategoryIndex: Byte);
procedure PrependLodgingReference(var Head: PRegionChildReference; ChildNode: PRegionChildCoordinatesView);
procedure PrependFacilityReference(var Head: PRegionChildReference; ChildNode: PRegionChildCoordinatesView);
procedure AppendLodgingReferences(var Head: PRegionChildReference; SourceHead: PRegionChildReference);
procedure AppendFacilityReferences(var Head: PRegionChildReference; SourceHead: PRegionChildReference);
procedure RemoveLodgingNodeAtTile(TileX, TileY: Byte);
procedure RemoveFacilityNodeAtTile(TileX, TileY: Byte);
procedure RemovePlacementNode(Placement: Pointer);
procedure RemoveLodgingReference(var Head: PRegionChildReference; ChildNode: PRegionChildCoordinatesView);
procedure RemoveFacilityReference(var Head: PRegionChildReference; ChildNode: PRegionChildCoordinatesView);
procedure FreeLodgingList;
procedure FreeFacilityList;
procedure FreePlacementList;
procedure FreeLodgingReferences(var Head: PRegionChildReference);
procedure FreeFacilityReferences(var Head: PRegionChildReference);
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

{$IFDEF EXPANDED}
uses {$IFDEF PLUS}PLUSVIEW, LANGAME, {$ENDIF}
  HELP, ABRECHNE, MIDIPLAY, BAUMENU, SCHIRM, ENDE, WASNUN, PAUSE, GFX, GAMELOAD, DATMENU,
  MONITOR, WAVEFX, HIGHSCOR, GELDMENU, SOUND, MAP{$IFDEF WIN32}, BACKGROU{$ENDIF};
{$ELSE}
uses ABRECHNE, BAUMENU, MIDIPLAY, SCHIRM, ENDE, GFX, GAMELOAD, DATMENU, MONITOR, HIGHSCOR, GELDMENU, WASNUN,
  PAUSE, HELP, SOUND, WAVEFX, MAP{$IFDEF WIN32}, BACKGROU{$ENDIF};
{$ENDIF}

var
  EndingWindow: TSchlussform absolute MAP.EndingFormPtr;
  Score: DATEN.TEndingScoreStateView absolute DATEN.EndingScoreState;
  RegionHead: PRegionState absolute MAP.RegionHeadOffset;
  PlacementHead: PPlacementNode absolute MAP.PlacementHeadOffset;
  LodgingCoordsHead: PRegionChildCoordinatesView absolute MAP.LodgingHeadOffset;
  FacilityCoordsHead: PRegionChildCoordinatesView absolute MAP.FacilityHeadOffset;

{ ADDRESS: ENGLISH 0x000e0180 }
{ ADDRESS: ERWEITERT 0x000e0180 }
{ ADDRESS: MAIN 0x000d0180 }
procedure TEndingResumeButton.Activate;
begin
  EndingWindow.CloseEndingWindow;
  TControl(MAP.MainScreenFormPtr).BringToFront;
  SCHIRM.ResumeMainAnimationTimer;
  if EndingWindow.MusicWasEnabled <> 0 then
    StartMusicPlayback;
end;

{ ADDRESS: ENGLISH 0x000e01b3 }
{ ADDRESS: ERWEITERT 0x000e01b3 }
{ ADDRESS: MAIN 0x000d01b3 }
procedure TEndingScoresButton.Activate;
begin
  TControl(MAP.HighscoreFormPtr).Enabled := True;
  EndingWindow.Enabled := False;
  HIGHSCOR.Thighscoreform(MAP.HighscoreFormPtr).ShowHighScoreWindow;
end;

{ ADDRESS: ENGLISH 0x000e01df }
{ ADDRESS: ERWEITERT 0x000e01df }
{ ADDRESS: MAIN 0x000d01df }
procedure TEndingQuitButton.Activate;
begin
  EndingWindow.Bild.Hide;
  EndingWindow.PlayQuitMovie;
end;

{ ADDRESS: ENGLISH 0x000e0201 }
{ ADDRESS: ERWEITERT 0x000e0201 }
{ ADDRESS: MAIN 0x000d0201 }
procedure TEndingStartMenuButton.Activate;
begin
  EndingWindow.CloseEndingWindow;
  DATEN.ReturnToStartMenu;
end;

{ ADDRESS: ENGLISH 0x000e0218 }
{ ADDRESS: ERWEITERT 0x000e0218 }
{ ADDRESS: MAIN 0x000d0218 }
procedure TEndingCloseButton.Activate;
begin
  EndingWindow.Bild.Hide;
  EndingWindow.PlayQuitMovie;
end;

{$I-}
{ ADDRESS: ENGLISH 0x000e0294 }
{ ADDRESS: ERWEITERT 0x000e0294 }
{ ADDRESS: MAIN 0x000d0288 }
procedure TSchlussform.LoadEndingText;
var
  CaptionFile: System.Text;
  TextLine: string;

{$F-}
  { ADDRESS: ENGLISH 0x000e023a }
  { ADDRESS: ERWEITERT 0x000e023a }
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
{$IFDEF EXPANDED}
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
    SkipEndingTextLines(@CaptionFile, {$IFDEF EXPANDED}28{$ELSE}16{$ENDIF});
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
    SkipEndingTextLines(@CaptionFile, {$IFDEF EXPANDED}14{$ELSE}8{$ENDIF});
{$ENDIF}
{$IFDEF EXPANDED}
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
    SkipEndingTextLines(@CaptionFile, {$IFDEF EXPANDED}14{$ELSE}8{$ENDIF});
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
  MovieFrameBitmapSlot = 1;
  SummaryButtonBitmapSlot = 2;
  PressedSummaryButtonBitmapSlot = 3;

{ ADDRESS: ENGLISH 0x000e0b73 }
{ ADDRESS: ERWEITERT 0x000e0b73 }
{ ADDRESS: MAIN 0x000d09a5 }
procedure TSchlussform.InitializeEndingWindow;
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
    @Bitmaps[SummaryButtonBitmapSlot], @Bitmaps[PressedSummaryButtonBitmapSlot], '', GFX.FontBody, 15, 294, 90, 22);
  PNativeEndingScoresButton(@SummaryButtons[2])^.Initialize(
    @Bitmaps[SummaryButtonBitmapSlot], @Bitmaps[PressedSummaryButtonBitmapSlot], '', GFX.FontBody, 119, 294, 90, 22);
  PNativeEndingQuitButton(@SummaryButtons[3])^.Initialize(
    @Bitmaps[SummaryButtonBitmapSlot], @Bitmaps[PressedSummaryButtonBitmapSlot], '', GFX.FontBody, 223, 294, 90, 22);
  PNativeEndingStartMenuButton(@SummaryButtons[4])^.Initialize(
    @Bitmaps[SummaryButtonBitmapSlot], @Bitmaps[PressedSummaryButtonBitmapSlot], '', GFX.FontBody, 327, 294, 90, 22);
  PNativeEndingCloseButton(@SummaryButtons[5])^.Initialize(
    @MAP.SharedButtonBitmaps[MAP.SharedBitmapClose],
    @MAP.SharedButtonBitmaps[MAP.SharedBitmapClosePressed], '', GFX.FontBody, 0, 0, 16, 16);
  DATEN.PNativeTextLabel(@SummaryLabels[1])^.Initialize('', GFX.TextAlignCenter, GFX.FontTitle, 16, 0, 416, 16);
  DATEN.PNativeTextLabel(@SummaryLabels[2])^.Initialize('', GFX.TextAlignCenter, GFX.FontBody, 16, 32, 400, 32);
  DATEN.PNativeTextLabel(@SummaryLabels[3])^.Initialize('', GFX.TextAlignCenter, GFX.FontBody, 16, 74, 400, 32);
  DATEN.PNativeTextLabel(@SummaryLabels[4])^.Initialize('', GFX.TextAlignCenter, GFX.FontBody, 16, 116, 400, 32);
  DATEN.PNativeTextLabel(@SummaryLabels[5])^.Initialize('', GFX.TextAlignCenter, GFX.FontBody, 16, 158, 400, 32);
  DATEN.PNativeTextLabel(@SummaryLabels[6])^.Initialize('', GFX.TextAlignCenter, GFX.FontBody, 16, 200, 400, 32);
  DATEN.PNativeTextLabel(@SummaryLabels[7])^.Initialize('', GFX.TextAlignCenter, GFX.FontBody, 16, 242, 400, 16);
  DATEN.PNativeTextLabel(@SummaryLabels[8])^.Initialize('', GFX.TextAlignCenter, GFX.FontBody, 16, 268, 400, 16);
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

{ ADDRESS: ENGLISH 0x000e0fe8 }
{ ADDRESS: ERWEITERT 0x000e0fe8 }
{ ADDRESS: MAIN 0x000d0e1a }
procedure TSchlussform.FreeEndingWindowBitmaps;
begin
  Bitmaps[SummaryButtonBitmapSlot].Free;
  Bitmaps[PressedSummaryButtonBitmapSlot].Free;
  Bitmaps[SummaryBitmapSlot].Free;
  Bitmaps[MovieFrameBitmapSlot].Free;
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

{ ADDRESS: ENGLISH 0x000e1036 }
{ ADDRESS: ERWEITERT 0x000e1036 }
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

{ ADDRESS: ENGLISH 0x000e1120 }
{ ADDRESS: ERWEITERT 0x000e1120 }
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
{ ADDRESS: ERWEITERT 0x000e128d }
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
{$IFDEF EXPANDED}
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

{ ADDRESS: ENGLISH 0x000e16fa }
{ ADDRESS: ERWEITERT 0x000e16fa }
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

{ ADDRESS: ENGLISH 0x000e194d }
{ ADDRESS: ERWEITERT 0x000e194d }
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

{ ADDRESS: ENGLISH 0x000e19cd }
{ ADDRESS: ERWEITERT 0x000e19cd }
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

{ ADDRESS: ENGLISH 0x000e1a9a }
{ ADDRESS: ERWEITERT 0x000e1a9a }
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

{ ADDRESS: ENGLISH 0x000e1b67 }
{ ADDRESS: ERWEITERT 0x000e1b67 }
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

{ ADDRESS: ENGLISH 0x000e1c39 }
{ ADDRESS: ERWEITERT 0x000e1c39 }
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

{ ADDRESS: ENGLISH 0x000e1d44 }
{ ADDRESS: ERWEITERT 0x000e1d44 }
{ ADDRESS: MAIN 0x000d198a }
procedure TSchlussform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  FinishEndingMovie;
end;

{ ADDRESS: ENGLISH 0x000e1d55 }
{ ADDRESS: ERWEITERT 0x000e1d55 }
{ ADDRESS: MAIN 0x000d199b }
procedure TSchlussform.Panel1Click(Sender: TObject);
begin
  FinishEndingMovie;
end;

{ ADDRESS: ENGLISH 0x000e1d66 }
{ ADDRESS: ERWEITERT 0x000e1d66 }
{ ADDRESS: MAIN 0x000d19ac }
procedure ResetLodgingList;
var
  Head: Pointer absolute MAP.LodgingHeadOffset;
begin
  Head := nil;
  MAP.LodgingCount := 0;
end;

{ ADDRESS: ENGLISH 0x000e1d78 }
{ ADDRESS: ERWEITERT 0x000e1d78 }
{ ADDRESS: MAIN 0x000d19be }
procedure ResetFacilityList;
var
  Head: Pointer absolute MAP.FacilityHeadOffset;
begin
  Head := nil;
  MAP.FacilityCount := 0;
end;

{ ADDRESS: ENGLISH 0x000e1d8a }
{ ADDRESS: ERWEITERT 0x000e1d8a }
{ ADDRESS: MAIN 0x000d19d0 }
procedure ResetPlacementList;
var
  Head: Pointer absolute MAP.PlacementHeadOffset;
begin
  Head := nil;
  MAP.PlacementNodeCount := 0;
end;

{ ADDRESS: ENGLISH 0x000e1d9c }
{ ADDRESS: ERWEITERT 0x000e1d9c }
{ ADDRESS: MAIN 0x000d19e2 }
procedure ResetLodgingReferences(var Head: PRegionChildReference);
begin
  Head := nil;
end;

{ ADDRESS: ENGLISH 0x000e1daf }
{ ADDRESS: ERWEITERT 0x000e1daf }
{ ADDRESS: MAIN 0x000d19f5 }
procedure ResetFacilityReferences(var Head: PRegionChildReference);
begin
  Head := nil;
end;

{ ADDRESS: ENGLISH 0x000e1dc2 }
{ ADDRESS: ERWEITERT 0x000e1dc2 }
{ ADDRESS: MAIN 0x000d1a08 }
procedure AddLodgingNode(CellX, CellY, StructureKind: Byte);
var
  Head: PLodgingNode absolute MAP.LodgingHeadOffset;
  Node: PLodgingNode;
  Parent: PRegionState;
begin
  GetMem(Node, SizeOf(TLodgingNode));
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
  Inc(MAP.LodgingCount);
  Parent := FindRegionById(GFX.GetRegionIdAtCell(Head^.TileX, Head^.TileY));
  PrependLodgingReference(Parent^.LodgingReferences, PRegionChildCoordinatesView(Head));
end;

{ ADDRESS: ENGLISH 0x000e1ef8 }
{ ADDRESS: ERWEITERT 0x000e1ef8 }
{ ADDRESS: MAIN 0x000d1b3e }
procedure AddFacilityNode(CellX, CellY, StructureKind: Byte);
var
  Head: PFacilityNode absolute MAP.FacilityHeadOffset;
  Node: PFacilityNode;
  Parent: PRegionState;
begin
  GetMem(Node, SizeOf(TFacilityNode));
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
  Inc(MAP.FacilityCount);
  Parent := FindRegionById(GFX.GetRegionIdAtCell(Head^.TileX, Head^.TileY));
  PrependFacilityReference(Parent^.FacilityReferences, PRegionChildCoordinatesView(Head));
end;

{ ADDRESS: ENGLISH 0x000e2037 }
{ ADDRESS: ERWEITERT 0x000e2037 }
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

{ ADDRESS: ENGLISH 0x000e20bf }
{ ADDRESS: ERWEITERT 0x000e20bf }
{ ADDRESS: MAIN 0x000d1d05 }
procedure PrependLodgingReference(var Head: PRegionChildReference; ChildNode: PRegionChildCoordinatesView);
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

{ ADDRESS: ENGLISH 0x000e210f }
{ ADDRESS: ERWEITERT 0x000e210f }
{ ADDRESS: MAIN 0x000d1d55 }
procedure PrependFacilityReference(var Head: PRegionChildReference; ChildNode: PRegionChildCoordinatesView);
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

{ ADDRESS: ENGLISH 0x000e215f }
{ ADDRESS: ERWEITERT 0x000e215f }
{ ADDRESS: MAIN 0x000d1da5 }
procedure AppendLodgingReferences(var Head: PRegionChildReference; SourceHead: PRegionChildReference);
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

{ ADDRESS: ENGLISH 0x000e21c3 }
{ ADDRESS: ERWEITERT 0x000e21c3 }
{ ADDRESS: MAIN 0x000d1e09 }
procedure AppendFacilityReferences(var Head: PRegionChildReference; SourceHead: PRegionChildReference);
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

{ ADDRESS: ENGLISH 0x000e2227 }
{ ADDRESS: ERWEITERT 0x000e2227 }
{ ADDRESS: MAIN 0x000d1e6d }
procedure RemoveLodgingNodeAtTile(TileX, TileY: Byte);
var
  Current, Prev: PRegionChildCoordinatesView;
  Found: Boolean;
  Parent: PRegionState;
begin
  if LodgingCoordsHead = nil then Exit;
  Current := LodgingCoordsHead;
  Prev := LodgingCoordsHead;
  Found := False;
  if (TileX = LodgingCoordsHead^.X) and (TileY = LodgingCoordsHead^.Y) then
  begin
    Parent := FindRegionById(GFX.GetRegionIdAtCell(LodgingCoordsHead^.X, LodgingCoordsHead^.Y));
    RemoveLodgingReference(Parent^.LodgingReferences, LodgingCoordsHead);
    LodgingCoordsHead := LodgingCoordsHead^.Next;
    FreeMem(Current, LodgingNodeBytes);
    Found := True;
    Dec(MAP.LodgingCount);
  end
  else
  begin
    Current := LodgingCoordsHead^.Next;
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
      RemoveLodgingReference(Parent^.LodgingReferences, Current);
      Prev^.Next := Current^.Next;
      FreeMem(Current, LodgingNodeBytes);
      Dec(MAP.LodgingCount);
    end;
  end;
end;

{ ADDRESS: ENGLISH 0x000e239a }
{ ADDRESS: ERWEITERT 0x000e239a }
{ ADDRESS: MAIN 0x000d1fe0 }
procedure RemoveFacilityNodeAtTile(TileX, TileY: Byte);
var
  Current, Prev: PRegionChildCoordinatesView;
  Found: Boolean;
  Parent: PRegionState;
begin
  if FacilityCoordsHead = nil then Exit;
  Current := FacilityCoordsHead;
  Prev := FacilityCoordsHead;
  Found := False;
  if (TileX = FacilityCoordsHead^.X) and (TileY = FacilityCoordsHead^.Y) then
  begin
    Parent := FindRegionById(GFX.GetRegionIdAtCell(FacilityCoordsHead^.X, FacilityCoordsHead^.Y));
    RemoveFacilityReference(Parent^.FacilityReferences, FacilityCoordsHead);
    FacilityCoordsHead := FacilityCoordsHead^.Next;
    FreeMem(Current, FacilityNodeBytes);
    Found := True;
    Dec(MAP.FacilityCount);
  end
  else
  begin
    Current := FacilityCoordsHead^.Next;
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
      RemoveFacilityReference(Parent^.FacilityReferences, Current);
      Prev^.Next := Current^.Next;
      FreeMem(Current, FacilityNodeBytes);
      Dec(MAP.FacilityCount);
    end;
  end;
end;

{ ADDRESS: ENGLISH 0x000e250d }
{ ADDRESS: ERWEITERT 0x000e250d }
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

{ ADDRESS: ENGLISH 0x000e25fd }
{ ADDRESS: ERWEITERT 0x000e25fd }
{ ADDRESS: MAIN 0x000d2243 }
procedure RemoveLodgingReference(var Head: PRegionChildReference; ChildNode: PRegionChildCoordinatesView);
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

{ ADDRESS: ENGLISH 0x000e26f6 }
{ ADDRESS: ERWEITERT 0x000e26f6 }
{ ADDRESS: MAIN 0x000d233c }
procedure RemoveFacilityReference(var Head: PRegionChildReference; ChildNode: PRegionChildCoordinatesView);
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

{ ADDRESS: ENGLISH 0x000e27ef }
{ ADDRESS: ERWEITERT 0x000e27ef }
{ ADDRESS: MAIN 0x000d2435 }
procedure FreeLodgingList;
var
  Next: PRegionChildCoordinatesView;
begin
  while LodgingCoordsHead <> nil do
  begin
    Next := LodgingCoordsHead^.Next;
    FreeMem(LodgingCoordsHead, LodgingNodeBytes);
    LodgingCoordsHead := Next;
  end;
  MAP.LodgingCount := 0;
end;

{ ADDRESS: ENGLISH 0x000e2833 }
{ ADDRESS: ERWEITERT 0x000e2833 }
{ ADDRESS: MAIN 0x000d2479 }
procedure FreeFacilityList;
var
  Next: PRegionChildCoordinatesView;
begin
  while FacilityCoordsHead <> nil do
  begin
    Next := FacilityCoordsHead^.Next;
    FreeMem(FacilityCoordsHead, FacilityNodeBytes);
    FacilityCoordsHead := Next;
  end;
  MAP.FacilityCount := 0;
end;

{ ADDRESS: ENGLISH 0x000e2877 }
{ ADDRESS: ERWEITERT 0x000e2877 }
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

{ ADDRESS: ENGLISH 0x000e28bb }
{ ADDRESS: ERWEITERT 0x000e28bb }
{ ADDRESS: MAIN 0x000d2501 }
procedure FreeLodgingReferences(var Head: PRegionChildReference);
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

{ ADDRESS: ENGLISH 0x000e2903 }
{ ADDRESS: ERWEITERT 0x000e2903 }
{ ADDRESS: MAIN 0x000d2549 }
procedure FreeFacilityReferences(var Head: PRegionChildReference);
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

{ ADDRESS: ENGLISH 0x000e294b }
{ ADDRESS: ERWEITERT 0x000e294b }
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
{ ADDRESS: ENGLISH 0x000e29b7 }
{ ADDRESS: ERWEITERT 0x000e29b7 }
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

{ ADDRESS: ENGLISH 0x000e2a52 }
{ ADDRESS: ERWEITERT 0x000e2a52 }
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
    ResetLodgingReferences(LodgingReferences);
    ResetFacilityReferences(FacilityReferences);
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

{ ADDRESS: ENGLISH 0x000e2b5f }
{ ADDRESS: ERWEITERT 0x000e2b5f }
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
      AppendLodgingReferences(LodgingReferences, SourceRegion^.LodgingReferences);
      AppendFacilityReferences(FacilityReferences, SourceRegion^.FacilityReferences);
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

{ ADDRESS: ENGLISH 0x000e2de5 }
{ ADDRESS: ERWEITERT 0x000e2de5 }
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

{ ADDRESS: ENGLISH 0x000e2f74 }
{ ADDRESS: ERWEITERT 0x000e2f74 }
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
      ResetLodgingReferences(LodgingReferences);
      ResetFacilityReferences(FacilityReferences);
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

{ ADDRESS: ENGLISH 0x000e30a3 }
{ ADDRESS: ERWEITERT 0x000e30a3 }
{ ADDRESS: MAIN 0x000d2ce9 }
procedure FreeRegionList;
var
  Next: PRegionState;
begin
  while RegionHead <> nil do
  begin
    Next := RegionHead^.Next;
    FreeLodgingReferences(RegionHead^.LodgingReferences);
    FreeFacilityReferences(RegionHead^.FacilityReferences);
    FreeMem(RegionHead, SizeOf(TRegionState));
    RegionHead := Next;
  end;
end;

{$F-}
{ ADDRESS: ENGLISH 0x000e3103 }
{ ADDRESS: ERWEITERT 0x000e3103 }
{ ADDRESS: MAIN 0x000d2d49 }
procedure RebuildRegionChildReferences;
var
  LodgingNode, FacilityNode: PRegionChildCoordinatesView;
  Parent: PRegionState;
begin
  LodgingNode := LodgingCoordsHead;
  while LodgingNode <> nil do
  begin
    Parent := FindRegionById(GFX.GetRegionIdAtCell(LodgingNode^.SignedX, LodgingNode^.SignedY));
    PrependLodgingReference(Parent^.LodgingReferences, LodgingNode);
    LodgingNode := LodgingNode^.Next;
  end;
  FacilityNode := FacilityCoordsHead;
  while FacilityNode <> nil do
  begin
    Parent := FindRegionById(GFX.GetRegionIdAtCell(FacilityNode^.SignedX, FacilityNode^.SignedY));
    PrependFacilityReference(Parent^.FacilityReferences, FacilityNode);
    FacilityNode := FacilityNode^.Next;
  end;
end;

{ ADDRESS: ENGLISH 0x000e31bf }
{ ADDRESS: ERWEITERT 0x000e31bf }
{ ADDRESS: MAIN 0x000d2e05 }
procedure ReadLodgingNodes(var StateFile: file);
var
  NodeIndex: Word;
  Node, Current: PRegionChildCoordinatesView;
begin
  {$I-}
  FreeLodgingList;
  BlockRead(StateFile, MAP.LodgingCount, 2);
  if MAP.LodgingCount > 0 then
  begin
    GetMem(LodgingCoordsHead, LodgingNodeBytes);
    BlockRead(StateFile, LodgingCoordsHead^, LodgingNodeBytes);
  end;
  Current := LodgingCoordsHead;
  for NodeIndex := 2 to MAP.LodgingCount do
  begin
    GetMem(Node, LodgingNodeBytes);
    BlockRead(StateFile, Node^, LodgingNodeBytes);
    Current^.Next := Node;
    Current := Node;
  end;
  {$I+}
end;

{ ADDRESS: ENGLISH 0x000e3276 }
{ ADDRESS: ERWEITERT 0x000e3276 }
{ ADDRESS: MAIN 0x000d2ebc }
procedure ReadFacilityNodes(var StateFile: file);
var
  NodeIndex: Word;
  Node, Current: PRegionChildCoordinatesView;
begin
  {$I-}
  FreeFacilityList;
  BlockRead(StateFile, MAP.FacilityCount, 2);
  if MAP.FacilityCount > 0 then
  begin
    GetMem(FacilityCoordsHead, FacilityNodeBytes);
    BlockRead(StateFile, FacilityCoordsHead^, FacilityNodeBytes);
  end;
  Current := FacilityCoordsHead;
  for NodeIndex := 2 to MAP.FacilityCount do
  begin
    GetMem(Node, FacilityNodeBytes);
    BlockRead(StateFile, Node^, FacilityNodeBytes);
    Current^.Next := Node;
    Current := Node;
  end;
  {$I+}
end;

{ ADDRESS: ENGLISH 0x000e332d }
{ ADDRESS: ERWEITERT 0x000e332d }
{ ADDRESS: MAIN 0x000d2f73 }
procedure WriteLodgingNodes(var StateFile: file);
var
  NodeIndex: Word;
  Current: PRegionChildCoordinatesView;
begin
  {$I-}
  Current := LodgingCoordsHead;
  BlockWrite(StateFile, MAP.LodgingCount, 2);
  for NodeIndex := 1 to MAP.LodgingCount do
  begin
    BlockWrite(StateFile, Current^, LodgingNodeBytes);
    Current := Current^.Next;
  end;
  {$I+}
end;

{ ADDRESS: ENGLISH 0x000e339b }
{ ADDRESS: ERWEITERT 0x000e339b }
{ ADDRESS: MAIN 0x000d2fe1 }
procedure WriteFacilityNodes(var StateFile: file);
var
  NodeIndex: Word;
  Current: PRegionChildCoordinatesView;
begin
  {$I-}
  Current := FacilityCoordsHead;
  BlockWrite(StateFile, MAP.FacilityCount, 2);
  for NodeIndex := 1 to MAP.FacilityCount do
  begin
    BlockWrite(StateFile, Current^, FacilityNodeBytes);
    Current := Current^.Next;
  end;
  {$I+}
end;

{ ADDRESS: ENGLISH 0x000e3409 }
{ ADDRESS: ERWEITERT 0x000e3409 }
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

{ ADDRESS: ENGLISH 0x000e348a }
{ ADDRESS: ERWEITERT 0x000e348a }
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

{ ADDRESS: ENGLISH 0x000e34f8 }
{ ADDRESS: ERWEITERT 0x000e34f8 }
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
    ResetLodgingReferences(RegionHead^.LodgingReferences);
    ResetFacilityReferences(RegionHead^.FacilityReferences);
  end;
  Current := RegionHead;
  for NodeIndex := 2 to MAP.HighestRegionId do
  begin
    GetMem(Node, SizeOf(TRegionState));
    BlockRead(StateFile, Node^, SizeOf(TRegionState));
    ResetLodgingReferences(Node^.LodgingReferences);
    ResetFacilityReferences(Node^.FacilityReferences);
    Current^.Next := Node;
    Current := Node;
  end;
  Current^.Next := nil;
  {$I+}
end;

{ ADDRESS: ENGLISH 0x000e35fe }
{ ADDRESS: ERWEITERT 0x000e35fe }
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

{ ADDRESS: ENGLISH 0x000e366f }
{ ADDRESS: ERWEITERT 0x000e366f }
{ ADDRESS: MAIN 0x000d32b5 }
procedure ReadRegionState(var StateFile: file);
begin
  ReadRegionNodes(StateFile);
  ReadLodgingNodes(StateFile);
  ReadFacilityNodes(StateFile);
  ReadPlacementNodes(StateFile);
  RebuildRegionChildReferences;
end;

{ ADDRESS: ENGLISH 0x000e3699 }
{ ADDRESS: ERWEITERT 0x000e3699 }
{ ADDRESS: MAIN 0x000d32df }
procedure WriteRegionState(var StateFile: file);
begin
  WriteRegionNodes(StateFile);
  WriteLodgingNodes(StateFile);
  WriteFacilityNodes(StateFile);
  WritePlacementNodes(StateFile);
end;
end.
