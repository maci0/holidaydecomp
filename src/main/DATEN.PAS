unit DATEN;
{ Pascal reconstruction of German code segment 2 (16195 bytes).
  Role: MoDatyp/Namen/ereignis/holiday.mid, font tables.
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses MPlayer, Controls, Forms, SysUtils, UIBASE;

const
{$IFDEF ENGLISH}
  CommonMenuCaptionCount = 25;
  FileMenuBoundsCount = 23;
{$ELSE}
  CommonMenuCaptionCount = 24;
  FileMenuBoundsCount = 21;
{$ENDIF}
  EndMenuBoundsOffset = FileMenuBoundsCount * 8;
  ContextHintCount = 35;
  TileDistanceNotFound = $FFFF;
type
  TCommonMenuCaptions = array[0..CommonMenuCaptionCount - 1] of string;
  PCommonMenuCaptions = ^TCommonMenuCaptions;
  TContextHintRows = array[0..ContextHintCount - 1] of string[30];
  PContextHintRows = ^TContextHintRows;
  TFacingRotationTables = packed record
    NextFacing, PreviousFacing: array[0..3] of Byte;
  end;
const
  FacingRotationTablesSizeCheck = 1 div Ord(SizeOf(TFacingRotationTables) = 8);
type
  TMusicOptionsState = packed record
    UnresolvedSavedByte, Enabled: Byte;
  end;
const
  MusicOptionsStateSizeCheck = 1 div Ord(SizeOf(TMusicOptionsState) = 2);
type
  TTerrainEventFlags = packed record
    StormSurgeActive, EarthquakeActive, OilSpillActive: Byte;
  end;
const
  TerrainEventFlagsSizeCheck = 1 div Ord(SizeOf(TTerrainEventFlags) = 3);
type
  TSessionLabelView = packed record
    UnresolvedPrefixBytes: array[0..1] of Byte;
    Text: string;
  end;
const
  SessionLabelViewSizeCheck = 1 div Ord(SizeOf(TSessionLabelView) = 258);
type
  TEndingScoreStateView = packed record
    RatingScore: LongInt;
    HasRecordedHighScore, UnresolvedTailByte: Byte;
  end;
const
  EndingScoreStateSizeCheck = 1 div Ord(SizeOf(TEndingScoreStateView) = 6);
type
  { Callback providers for shared native control tables. }
  TLabelCallbacks = object(UIBASE.TTextLabel)
    procedure Draw(C: Pointer); virtual;
  end;
  TToggleCallbacks = object(UIBASE.TBitmapToggle)
    procedure Draw(C: Pointer); virtual;
    procedure OnStateChange; virtual;
  end;
  TAlternateToggleCallbacks = object(UIBASE.TBitmapToggle)
    procedure Draw(C: Pointer); virtual;
    procedure OnStateChange; virtual;
  end;
  TTextInputCallbacks = object(UIBASE.TTextInput)
    procedure Draw(C: Pointer); virtual;
  end;
  TListCallbacks = object(UIBASE.TBitmapList)
    procedure Draw(C: Pointer); virtual;
    procedure OnSelectionChange; virtual;
  end;
  TExtendedToggleCallbacks = object(UIBASE.TExtendedBitmapToggle)
    procedure Draw(C: Pointer); virtual;
    procedure OnStateChange; virtual;
  end;
{$IFDEF ENGLISH}
  { Scenario selectors use the native narrow caption inset; no fields added. }
  TScenarioToggleCallbacks = object(UIBASE.TExtendedBitmapToggle)
    procedure Draw(C: Pointer); virtual;
    procedure OnStateChange; virtual;
  end;
{$ENDIF}
  TSliderCallbacks = object(UIBASE.TBitmapSlider)
    procedure OnArrowPress; virtual;
    procedure OnRelease; virtual;
    procedure OnPageStep; virtual;
  end;
  TButtonCallbacks = object(UIBASE.TBitmapButton)
    procedure Draw(C: Pointer); virtual;
    function HandleMouseDown(PointerX, PointerY: Word; C: Pointer): Boolean; virtual;
    function HandleMouseUp(PointerX, PointerY: Word; C: Pointer): Boolean; virtual;
  end;
  TRegionStatisticsRow = packed record
    Total: LongInt;
    Bands: array[0..9] of LongInt;
  end;
  TRegionStatistics = packed record
    case Boolean of
      False: (Total: LongInt; Bands: array[0..9] of LongInt;
        CategoryRows: array[0..2] of TRegionStatisticsRow; CategoryValues: array[3..9] of LongInt);
      True: (Groups: array[-1..2] of TRegionStatisticsRow; Details: array[3..9] of LongInt);
  end;
  PRegionStatistics = ^TRegionStatistics;
  PWordValue = ^Word;
{$IFNDEF ENGLISH}
procedure LoadEconomyLabelsAndPlayerNames;
{$ENDIF}
{$IFNDEF ENGLISH}
procedure InitializeEconomyAndWindowTable;
{$ENDIF}
{$IFNDEF ENGLISH}
procedure FreeEconomyModelBuffers;
{$ENDIF}
{$IFNDEF ENGLISH}
procedure WriteEconomyAndWindowStates(var StateFile: file);
{$ENDIF}
{$IFNDEF ENGLISH}
procedure ReadEconomyAndWindowStates(var StateFile: file);
{$ENDIF}
{$IFNDEF ENGLISH}
procedure ResetSessionFlags;
{$ENDIF}
function ComputePlayerRatingScore(ReservedInput: Word): LongInt;
procedure PlacePalmTree(TileY, TileX: Word);
procedure PlaceTouristTile(TileY, TileX: Word; UnusedOwner: Byte);
procedure ClearMiddleTileAtPosition(Position: LongInt);
procedure UpdatePalmTreeGrowth;
procedure RepairBuilding(Item: Pointer; Actor: Byte);
procedure PayForConstructionSpeedup(ConstructionItem: Pointer; Actor: Byte);
function StepPriceUp(Price: LongInt; Kind: Byte): LongInt;
function StepPriceDown(Price: LongInt): LongInt;
function StepFeeUp(Fee: LongInt): LongInt;
function StepFeeDown(Fee: LongInt): LongInt;
function FindClearRegionTileDistance(MaxRadius, MinX, MinY, MaxX, MaxY: SmallInt; FoundX, FoundY: PWordValue): Word;
function FindClearFlatWaterTileDistance(MaxRadius, MinX, MinY, MaxX, MaxY: SmallInt; FoundX, FoundY: PWordValue): Word;
function AddRegionStatistics(Left, Right: TRegionStatistics): TRegionStatistics;
procedure ClearRegionStatistics(Statistics: PRegionStatistics);
function GetTileStatisticsCategory(TileKind: Byte): Byte;
procedure SetMapOrientation(Orientation: Byte);
procedure ReturnToStartMenu;
procedure RestoreMainMapScrollbarBackgrounds;
procedure RefreshGameWindowState;
procedure ApplyAudioAndRefreshWindows;
procedure SaveAndDisableOtherWindows(KeepEnabledIndex: Word);
procedure RestoreWindowEnabledStates;
procedure EnableGameWindowsIfUnblocked;
procedure RestoreAndFocusGameWindows;
{$IFNDEF ENGLISH}
procedure ActivateModeButton(ButtonIndex: ShortInt);
{$ENDIF}
{$IFNDEF ENGLISH}
procedure DeactivateModeButton(ButtonIndex: ShortInt);
{$ENDIF}
{$IFNDEF ENGLISH}
procedure RefreshModeButtonBar;
{$ENDIF}
{$IFNDEF ENGLISH}
procedure RedrawModeButtons;
{$ENDIF}
{$IFNDEF ENGLISH}
procedure RestoreBuildOrDefaultMode;
{$ENDIF}
{$IFNDEF ENGLISH}
procedure DeactivateModeAndSelectDefault(PreviousButtonIndex: Byte);
{$ENDIF}
{$IFNDEF ENGLISH}
procedure HandleModeButtonClick;
{$ENDIF}
{$IFNDEF ENGLISH}
procedure ToggleSelectedModeButton;
{$ENDIF}
{$IFNDEF ENGLISH}
procedure ResetModeButtonStates;
{$ENDIF}
{$IFNDEF ENGLISH}
procedure WriteModeButtonStates(var StateFile: file);
{$ENDIF}
{$IFNDEF ENGLISH}
procedure ReadModeButtonStates(var StateFile: file);
{$ENDIF}
{$IFNDEF ENGLISH}
procedure ArmTimedEvent(EventIndex: Word; FirstNamePair, Unused2, EventData, Unused4: LongInt; PositionY, PositionX: Word);
{$ENDIF}
{$IFNDEF ENGLISH}
procedure AdvanceTimedEvents;
{$ENDIF}
{$IFNDEF ENGLISH}
procedure LoadTimedEventsFromFile(FilePath: string);
{$ENDIF}
{$IFNDEF ENGLISH}
procedure AllocateAndLoadTimedEvents;
{$ENDIF}
{$IFNDEF ENGLISH}
procedure FreeTimedEventsTable;
{$ENDIF}
{$IFNDEF ENGLISH}
procedure ReadTimedEventsState(var StateFile: file);
{$ENDIF}
{$IFNDEF ENGLISH}
procedure WriteTimedEventsState(var StateFile: file);
{$ENDIF}

{$I DATEN.INC}

implementation

{$IFDEF ENGLISH}
uses DIALOGS, SESSION, DUMMY, HELP, ABRECHNE, BACKGROU, MIDIPLAY, BAUMENU, SCHIRM, ENDE, TIMEEVNT,
  AUKTION, WASNUN, PAUSE, SABOTAGE, GFX, INFOBOXU, GAMELOAD, DATMENU, KOMPASS, MONITOR, DARSTELL,
  START, LADEN, WAVEFX, OPTIONEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, ANIM, SOUND,
  MAP, UEMAP2;
{$ELSE}
uses BACKGROU, DUMMY, ABRECHNE, BAUMENU, SCHIRM, ENDE, AUKTION, SABOTAGE, GFX, INFOBOXU, DATMENU,
  KOMPASS, MONITOR, DARSTELL, START, LADEN, OPTIONEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ,
  UBERMENU, WASNUN, PAUSE, HELP, ANIM, SOUND, MAP, UEMAP2;
{$ENDIF}

type
  PPointerSlot = ^Pointer;
  TBuildMenuStatusByteView = BAUMENU.TBuildMenuState;
  PBuildMenuStatusByteView = ^TBuildMenuStatusByteView;
  TSessionMainState = SCHIRM.TMainWindowStateView;
  PSessionMainState = ^TSessionMainState;
  TSessionMoneyState = GELDMENU.TFinanceWindowStateView;
  PSessionMoneyState = ^TSessionMoneyState;
  TSessionDrawObj = packed record
    Native: UIBASE.TBitmapControlCallView;
    Tail: array[0..259] of Byte;
  end;
  TSessionBuild = BAUMENU.TBuildMenuState;
  PSessionBuild = ^TSessionBuild;
  TSessionEnableState = INFOBOXU.TInfoBoxState;
  PSessionEnableState = ^TSessionEnableState;

{$IFNDEF ENGLISH}
{$F-}
{ ADDRESS: MAIN 0x0002000e }
procedure LoadEconomyModelData;
type
  PByteValue = ^Byte;
var
  DataFile: Text;
  C: Char;
  EntryIndex, ColumnIndex: Integer;
  DecayIndex: ShortInt;
begin
  {$I-}
  AssignFile(DataFile, MAP.GameDataDirectory+'MoDatyp.dat');
  Reset(DataFile);
  ReadLn(DataFile);
  ReadLn(DataFile, C);
  case C of
    'E':MAP.LocaleMode := 2;
    'A':MAP.LocaleMode := 1;
    'F':MAP.LocaleMode := 3;
  else MAP.LocaleMode := 0;
  end;
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.CoarseMapEffectExtent);
  ReadLn(DataFile);
  ReadLn(DataFile, PByteValue(@MAP.StructureOverviewPadding)^);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.FinanceTerms.RepairCostFactor);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.FinanceTerms.CompanyChargeMultiplier);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.FinanceTerms.AILoanStep);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.FinanceTerms.LoanLimit);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.FinanceTerms.LoanChargeFactor);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.FinanceTerms.InitialFunds);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.TerrainRaiseToOneCost);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.TerrainRaiseAboveOneCost);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.TerrainLowerToZeroCost);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.TerrainLowerAboveZeroCost);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.ConstructionCosts.DemolitionPerTile);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.ConstructionCosts.LinePlacementPerTile);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.PalmRemovalCost);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.EconomyModelState.Statistics.UnevenGroundCost);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.EconomyModelState.Statistics.FixedCharge);
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.EconomyModelState.Statistics.StatisticsDivisor);
  ReadLn(DataFile);
  for EntryIndex := 0 to 9 do
  begin
    for ColumnIndex := 0 to 9 do Read(DataFile, MAP.EconomyModelState.Statistics.StatisticsMatrix^[EntryIndex, ColumnIndex]);
    ReadLn(DataFile);
  end;
  ReadLn(DataFile);
  ReadLn(DataFile, MAP.EconomyModelState.RoadConnectionDivisor);
  ReadLn(DataFile);
  for EntryIndex := -1 to 4 do Read(DataFile, MAP.EconomyModelState.RoadConnectionConversions[EntryIndex]);
  ReadLn(DataFile);
  ReadLn(DataFile);
  for DecayIndex := 0 to 2 do Read(DataFile, MAP.EconomyModelState.DecayProbabilities[DecayIndex]);
  ReadLn(DataFile);
  CloseFile(DataFile);
  {$I+}
end;
{$F+}

{ ADDRESS: MAIN 0x00020414 }
procedure LoadEconomyLabelsAndPlayerNames;
type
  TSessionPath = string[144];
  PSessionPath = ^TSessionPath;
  TAdvertisingCaptions = MAP.TAdvertisingCaptions;
  PAdvertisingCaptions = ^TAdvertisingCaptions;
  TRenovationCaptions = MAP.TRenovationCaptions;
  PRenovationCaptions = ^TRenovationCaptions;
var
  DataFile: Text;
  EntryIndex, NameCount: Integer;
  Names: array[0..50] of string[12];
  Line: string;
  ActorIndex, Step: Integer;
begin
  {$I-}
  AssignFile(DataFile, PSessionPath(@MAP.TextFilesDirectory)^+'MoDatyp.txt');
  Reset(DataFile);
  ReadLn(DataFile);
  for EntryIndex := 0 to 7 do
    ReadLn(DataFile, PAdvertisingCaptions(MAP.WindowUiState.AdvertisingCaptionsPtr)^[EntryIndex]);
  ReadLn(DataFile);
  for EntryIndex := 0 to 5 do
    ReadLn(DataFile, PRenovationCaptions(MAP.WindowUiState.RenovationCaptionsPtr)^[EntryIndex]);
  CloseFile(DataFile);
  AssignFile(DataFile, PSessionPath(@MAP.TextFilesDirectory)^+'Namen.txt');
  Reset(DataFile);
  ReadLn(DataFile, Line);
  TileOwnerDisplayNames[0] := Line;
  ReadLn(DataFile, Line);
  TileOwnerDisplayNames[1] := Line;
  EntryIndex := 0;
  repeat
    ReadLn(DataFile, Line);
    Names[EntryIndex] := Line;
    Inc(EntryIndex);
  until Line='';
  NameCount := EntryIndex-1;
  CloseFile(DataFile);
  Step := PlayerNameSelectionStrides[Random(10)];
  EntryIndex := Random(NameCount);
  for ActorIndex := 2 to 8 do
  begin
    TileOwnerDisplayNames[ActorIndex] := Names[EntryIndex];
    EntryIndex := (EntryIndex+Step) mod NameCount;
  end;
  for EntryIndex := 0 to 7 do PlayerNames[EntryIndex] := TileOwnerDisplayNames[EntryIndex+1];
  {$I+}
end;

{ ADDRESS: MAIN 0x0002064a }
procedure InitializeEconomyAndWindowTable;
begin
  GetMem(MAP.EconomyModelState.Statistics.StatisticsMatrix, SizeOf(MAP.TEconomyStatisticsMatrix));
  GetMem(MAP.WindowUiState.AdvertisingCaptionsPtr, SizeOf(MAP.TAdvertisingCaptions));
  GetMem(MAP.WindowUiState.RenovationCaptionsPtr, SizeOf(MAP.TRenovationCaptions));
  LoadEconomyModelData;
  LoadEconomyLabelsAndPlayerNames;
  MAP.WindowUiState.References[0] := MAP.AuctionDecisions.FormPtr;
  MAP.WindowUiState.References[1] := PPointerSlot(@MAP.BuildMenuFormPtr)^;
  MAP.WindowUiState.References[2] := PPointerSlot(@MAP.FileMenuState.FormPtr)^;
  MAP.WindowUiState.References[3] := PPointerSlot(@MAP.EndFormPtr)^;
  MAP.WindowUiState.References[4] := PPointerSlot(@MAP.FinanceMenuFormPtr)^;
  MAP.WindowUiState.References[5] := MAP.ContextHintFormSlot.FormPointer;
  MAP.WindowUiState.References[6] := PPointerSlot(@MAP.HighscoreFormPtr)^;
  MAP.WindowUiState.References[7] := PPointerSlot(@MAP.InfoBoxFormPtr)^;
  MAP.WindowUiState.References[8] := PPointerSlot(@MAP.CompassFormPtr)^;
  MAP.WindowUiState.References[9] := PPointerSlot(@MAP.MonitorFormPtr)^;
  MAP.WindowUiState.References[10] := nil;
  MAP.WindowUiState.References[11] := nil;
  MAP.WindowUiState.References[12] := PPointerSlot(@MAP.SabotageWindowStorage[0])^;
  MAP.WindowUiState.References[13] := PPointerSlot(@MAP.MainScreenFormPtr)^;
  MAP.WindowUiState.References[14] := MAP.EndingFormPtr;
  MAP.WindowUiState.References[15] := PPointerSlot(@MAP.MenuWindowOffset)^;
  MAP.WindowUiState.References[16] := PPointerSlot(@MAP.OverviewMapFormPtr)^;
end;

{ ADDRESS: MAIN 0x00020765 }
procedure FreeEconomyModelBuffers;
begin
  FreeMem(MAP.EconomyModelState.Statistics.StatisticsMatrix, SizeOf(MAP.TEconomyStatisticsMatrix));
  FreeMem(MAP.WindowUiState.AdvertisingCaptionsPtr, SizeOf(MAP.TAdvertisingCaptions));
  FreeMem(MAP.WindowUiState.RenovationCaptionsPtr, SizeOf(MAP.TRenovationCaptions));
end;

{$F-}
{ ADDRESS: MAIN 0x00020799 }
procedure WriteWindowStates(var StateFile: file);
type
  TWindowStateView = packed record
    Pad: array[0..29] of Byte;
    Left, Top, Width, Height: Integer;
    Pad26: array[0..2] of Byte;
    Visible, Enabled: Byte;
  end;
  PWindowStateView = ^TWindowStateView;
  TWindowStateTable = array[0..16] of PWindowStateView;
  PWindowStateTable = ^TWindowStateTable;
var
  WindowIndex: ShortInt;
  GeometryValue: Integer;
  SavedFlag: Byte;
begin
  for WindowIndex := 0 to 16 do
    if WindowIndex <> 2 then
    begin
      with PWindowStateTable(@MAP.WindowUiState.References)^[WindowIndex]^ do
      begin
        GeometryValue := 0;
        SavedFlag := 0;
        if (WindowIndex <> 11) and (WindowIndex <> 10) then GeometryValue := Top;
        {$I-} BlockWrite(StateFile, GeometryValue, 2); {$I+}
        if (WindowIndex <> 11) and (WindowIndex <> 10) then GeometryValue := Left;
        {$I-} BlockWrite(StateFile, GeometryValue, 2); {$I+}
        if (WindowIndex <> 11) and (WindowIndex <> 10) then GeometryValue := Width;
        {$I-} BlockWrite(StateFile, GeometryValue, 2); {$I+}
        if (WindowIndex <> 11) and (WindowIndex <> 10) then GeometryValue := Height;
        {$I-} BlockWrite(StateFile, GeometryValue, 2); {$I+}
        if (WindowIndex <> 11) and (WindowIndex <> 10) then SavedFlag := Visible;
        {$I-} BlockWrite(StateFile, SavedFlag, 1); {$I+}
        if (WindowIndex <> 11) and (WindowIndex <> 10) then SavedFlag := Enabled;
        {$I-} BlockWrite(StateFile, SavedFlag, 1); {$I+}
      end;
    end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000208d7 }
procedure RestoreWindowStates(var StateFile: file);
type
  TStateWindows = array[0..16] of TForm;
  PStateWindows = ^TStateWindows;
  PWindowPointer = ^Pointer;
var
  WindowIndex: ShortInt;
  SavedFlag: Byte;
  GeometryValue: Integer;
  UnusedSlot: Pointer;
begin
  for WindowIndex := 0 to 16 do
    if WindowIndex <> 2 then
    begin
      with PStateWindows(@MAP.WindowUiState.References)^[WindowIndex] do
      begin
        {$I-} BlockRead(StateFile, GeometryValue, 2); {$I+}
        if not (WindowIndex in WindowGeometryRestoreExclusions) then Top := GeometryValue;
        {$I-} BlockRead(StateFile, GeometryValue, 2); {$I+}
        if not (WindowIndex in WindowGeometryRestoreExclusions) then Left := GeometryValue;
        {$I-} BlockRead(StateFile, GeometryValue, 2); {$I+}
        if not (WindowIndex in WindowGeometryRestoreExclusions) then Width := GeometryValue;
        {$I-} BlockRead(StateFile, GeometryValue, 2); {$I+}
        if not (WindowIndex in WindowGeometryRestoreExclusions) then Height := GeometryValue;
        if (WindowIndex <> 11) and (WindowIndex <> 10) then
        begin
          Top := GFX.MinInt32(LongInt(Top), LongInt(Integer(MAP.DisplayHeight))-
              GFX.MaxInt32(LongInt(Height), 16));
          Left := GFX.MinInt32(LongInt(Left), LongInt(Integer(MAP.DisplayWidth)-Width));
        end;
        {$I-} BlockRead(StateFile, SavedFlag, 1); {$I+}
        if (WindowIndex <> 11) and (WindowIndex <> 10) then
          if (SavedFlag <> 0) and (WindowIndex <> 2) and (WindowIndex <> 9) and (WindowIndex <> 15) then Show
          else if WindowIndex = 15 then
          begin
            if Visible then
            begin
              UBERMENU.HideMenu(@Byte(PWindowPointer(@MAP.MenuWindowOffset)^^));
              UBERMENU.ReleaseMenuResources(@Byte(PWindowPointer(@MAP.MenuWindowOffset)^^));
            end;
          end
          else if WindowIndex = 9 then
            if Visible then MONITOR.CloseNewsMonitor;
        {$I-} BlockRead(StateFile, SavedFlag, 1); {$I+}
        if (WindowIndex <> 11) and (WindowIndex <> 10) then Enabled := Boolean(SavedFlag);
      end;
    end;
end;
{$F+}

{ ADDRESS: MAIN 0x00020b02 }
procedure WriteEconomyAndWindowStates(var StateFile: file);
begin
  {$I-}
  BlockWrite(StateFile, PlayerRatingPenaltyFlag, 1);
  BlockWrite(StateFile, DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex], 1);
  BlockWrite(StateFile, DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex], 1);
  BlockWrite(StateFile, RenovationPeriods, 8);
  BlockWrite(StateFile, MAP.CoarseMapEffectExtent, 1);
  BlockWrite(StateFile, MAP.StructureOverviewPadding, 1);
  BlockWrite(StateFile, MAP.FinanceTerms.RepairCostFactor, 4);
  BlockWrite(StateFile, MAP.FinanceTerms.CompanyChargeMultiplier, 4);
  BlockWrite(StateFile, MAP.FinanceTerms.AILoanStep, 4);
  BlockWrite(StateFile, MAP.FinanceTerms.LoanLimit, 4);
  BlockWrite(StateFile, MAP.FinanceTerms.LoanChargeFactor, 4);
  BlockWrite(StateFile, MAP.FinanceTerms.InitialFunds, 4);
  BlockWrite(StateFile, MAP.TerrainRaiseToOneCost, 4);
  BlockWrite(StateFile, MAP.TerrainRaiseAboveOneCost, 4);
  BlockWrite(StateFile, MAP.TerrainLowerToZeroCost, 4);
  BlockWrite(StateFile, MAP.TerrainLowerAboveZeroCost, 4);
  BlockWrite(StateFile, MAP.ConstructionCosts.DemolitionPerTile, 4);
  BlockWrite(StateFile, MAP.PalmRemovalCost, 4);
  BlockWrite(StateFile, MAP.EconomyModelState.Statistics.UnevenGroundCost, 4);
  BlockWrite(StateFile, MAP.EconomyModelState.Statistics.FixedCharge, 4);
  BlockWrite(StateFile, MAP.EconomyModelState.Statistics.StatisticsDivisor, 4);
  BlockWrite(StateFile, MAP.EconomyModelState.Statistics.StatisticsMatrix^, SizeOf(MAP.TEconomyStatisticsMatrix));
  BlockWrite(StateFile, MAP.EconomyModelState.RoadConnectionDivisor, 1);
  BlockWrite(StateFile, MAP.EconomyModelState.RoadConnectionConversions, 6);
  BlockWrite(StateFile, MAP.EconomyModelState.DecayProbabilities, 3);
  BlockWrite(StateFile, MAP.EconomyModelState.CategoryCosts^, SizeOf(MAP.TAICategoryCostTable));
  BlockWrite(StateFile, MAP.WindowUiStateStorage, SizeOf(MAP.WindowUiState.EnabledStates));
  {$I+}
  WriteWindowStates(StateFile);
end;

{ ADDRESS: MAIN 0x00020d4c }
procedure ReadEconomyAndWindowStates(var StateFile: file);
begin
  {$I-}
  BlockRead(StateFile, PlayerRatingPenaltyFlag, 1);
  BlockRead(StateFile, DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex], 1);
  BlockRead(StateFile, DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex], 1);
  BlockRead(StateFile, RenovationPeriods, 8);
  BlockRead(StateFile, MAP.CoarseMapEffectExtent, 1);
  BlockRead(StateFile, MAP.StructureOverviewPadding, 1);
  BlockRead(StateFile, MAP.FinanceTerms.RepairCostFactor, 4);
  BlockRead(StateFile, MAP.FinanceTerms.CompanyChargeMultiplier, 4);
  BlockRead(StateFile, MAP.FinanceTerms.AILoanStep, 4);
  BlockRead(StateFile, MAP.FinanceTerms.LoanLimit, 4);
  BlockRead(StateFile, MAP.FinanceTerms.LoanChargeFactor, 4);
  BlockRead(StateFile, MAP.FinanceTerms.InitialFunds, 4);
  BlockRead(StateFile, MAP.TerrainRaiseToOneCost, 4);
  BlockRead(StateFile, MAP.TerrainRaiseAboveOneCost, 4);
  BlockRead(StateFile, MAP.TerrainLowerToZeroCost, 4);
  BlockRead(StateFile, MAP.TerrainLowerAboveZeroCost, 4);
  BlockRead(StateFile, MAP.ConstructionCosts.DemolitionPerTile, 4);
  BlockRead(StateFile, MAP.PalmRemovalCost, 4);
  BlockRead(StateFile, MAP.EconomyModelState.Statistics.UnevenGroundCost, 4);
  BlockRead(StateFile, MAP.EconomyModelState.Statistics.FixedCharge, 4);
  BlockRead(StateFile, MAP.EconomyModelState.Statistics.StatisticsDivisor, 4);
  BlockRead(StateFile, MAP.EconomyModelState.Statistics.StatisticsMatrix^, SizeOf(MAP.TEconomyStatisticsMatrix));
  BlockRead(StateFile, MAP.EconomyModelState.RoadConnectionDivisor, 1);
  BlockRead(StateFile, MAP.EconomyModelState.RoadConnectionConversions, 6);
  BlockRead(StateFile, MAP.EconomyModelState.DecayProbabilities, 3);
  BlockRead(StateFile, MAP.EconomyModelState.CategoryCosts^, SizeOf(MAP.TAICategoryCostTable));
  BlockRead(StateFile, MAP.WindowUiStateStorage, SizeOf(MAP.WindowUiState.EnabledStates));
  {$I+}
  RestoreWindowStates(StateFile);
end;

{ ADDRESS: MAIN 0x00020f96 }
procedure ResetSessionFlags;
begin
  RenovationPeriods[0] := 0;
  PlayerRatingPenaltyFlag := 0;
  MapOrientationSetFlag := 0;
end;

{$ENDIF}
{ ADDRESS: MAIN 0x00020faa }
function ComputePlayerRatingScore(ReservedInput: Word): LongInt;
type
  TSessionMoney = GELDMENU.TFinanceWindowStateView;
  PSessionMoney = ^TSessionMoney;
var
  Score: LongInt;
begin
  Score := GFX.MinInt32(100, GFX.MaxInt32(0,
      (GFX.MinInt32(100, GFX.MaxInt32(0, LongInt(MAP.ActorStatusPtr^.Ratings[1])))+
        GFX.MinInt32(100, GFX.MaxInt32(0,
            GELDMENU.SumRecentFinanceHistory(1, PSessionMoney(MAP.FinanceMenuFormPtr)^) div 1800))+
        GFX.MinInt32(100, GFX.MaxInt32(0, ABRECHNE.ComputeActorNetWorth(1) div 90000))) div 3));
  if PlayerRatingPenaltyFlag <> 0 then
    Score := GFX.MaxInt32(Score div 2, GFX.MaxInt32(0, Score-10));
  case EconomyDifficulty of
    0:Score := GFX.MaxInt32(Score div 2, GFX.MaxInt32(0, Score-20));
    1:Score := GFX.MaxInt32(Score div 2, GFX.MaxInt32(0, Score-10));
  end;
  ComputePlayerRatingScore := Score;
end;

{ ADDRESS: MAIN 0x00021129 }
procedure PlacePalmTree;
var
  Region: Pointer;
begin
  Region := SCHLUSS.FindRegionById(GFX.GetRegionIdAtCell(TileX, TileY));
  Inc(SCHLUSS.PRegionState(Region)^.PalmAndFootprintCount);
  MAP.StructureTileKindMap^[TileX, TileY] := MAP.PalmTreeTileKind;
  GFX.ApplyTileCoarseMapEffect(TileX, TileY, MAP.PalmTreeTileKind, 0);
  MAP.TileVisualVariantMap^[TileX, TileY] :=
    MAP.TileVisualVariantMap^[TileX,
    TileY]*Word(GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[MAP.PalmTreeTileKind].FramePeriod)+8;
  DARSTELL.RedrawMapRect(TileX, TileY, 1, 1);
  UEMAP2.RefreshOverviewChangedArea(TileX, TileY, 1, 1, @MAP.OverviewMapFormPtr^);
end;

{ ADDRESS: MAIN 0x000211cd }
procedure PlaceTouristTile;
begin
  MAP.StructureTileKindMap^[TileX, TileY] := MAP.TouristTileKind;
  MAP.TileVisualVariantMap^[TileX, TileY] :=
    Random(GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[MAP.TouristTileKind].VariantCount);
  DARSTELL.RedrawMapRect(TileX, TileY, 1, 1);
  UEMAP2.RefreshOverviewChangedArea(TileX, TileY, 1, 1, @MAP.OverviewMapFormPtr^);
end;

{ ADDRESS: MAIN 0x0002122f }
procedure ClearMiddleTileAtPosition;
type
  TSessionInput = packed record Lo, Hi: Word; end;
var
  XY: TSessionInput absolute Position;
begin
  MAP.StructureTileKindMap^[XY.Lo, XY.Hi] := 255;
  MAP.TileVisualVariantMap^[XY.Lo, XY.Hi] := Random(1);
  MAP.TileOwnerIdMap^[XY.Lo, XY.Hi] := 0;
  DARSTELL.RedrawMapRect(XY.Lo, XY.Hi, 1, 1);
  UEMAP2.RefreshOverviewPlacementArea(XY.Lo, XY.Hi, 1, 1, @MAP.OverviewMapFormPtr^);
end;

{ ADDRESS: MAIN 0x0002129e }
procedure UpdatePalmTreeGrowth;
type
  TSignedMapPoint = packed record X, Y: Integer; end;
var
  TileX, TileY, SampleIndex: Integer;
  P: TSignedMapPoint;
begin
  for SampleIndex := 1 to 30 do
  begin
    TileX := Random(250);
    TileY := Random(250);
    if MAP.StructureTileKindMap^[TileX, TileY] = MAP.PalmTreeTileKind then
    begin
      case Integer(MAP.TileVisualVariantMap^[TileX, TileY]) mod
        GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[MAP.PalmTreeTileKind].FramePeriod of
        8: Inc(MAP.TileVisualVariantMap^[TileX, TileY]);
        9: MAP.TileVisualVariantMap^[TileX, TileY] := MAP.TileVisualVariantMap^[TileX, TileY] - 9 + Random(8);
      else
        if Random(100) < 60 then
        begin
          MAP.TileVisualVariantMap^[TileX, TileY] := Integer(MAP.TileVisualVariantMap^[TileX, TileY]) div
            GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[MAP.PalmTreeTileKind].FramePeriod;
          MAP.StructureTileKindMap^[TileX, TileY] := 255;
          GFX.ApplyTileCoarseMapEffectAndRedraw(TileX, TileY, MAP.PalmTreeTileKind, 1);
        end;
      end;
      DARSTELL.RedrawMapRect(TileX, TileY, 1, 1);
    end
    else if MAP.StructureTileKindMap^[TileX, TileY] = 255 then
      if MAP.TerrainBaseKindMap^[TileX, TileY] in CoarseEffectTerrainKinds then
        if Random(100) < 30 then
        begin
          P.X := TileX;
          P.Y := TileY;
          PlacePalmTree(P.Y, P.X);
        end;
  end;
end;

{ ADDRESS: MAIN 0x00021432 }
procedure TButtonCallbacks.Draw;
var
  Button: UIBASE.TBitmapButton absolute Self;
begin
  inherited Draw(C);
  if Button.Pressed <> 0 then
    GFX.DrawBitmapText(C, Button.FontIndex, Button.Left+1,
              (Button.Height-14) div 2+Button.Top+1,
              Button.Width, 0, 1, Button.Text)
  else
    GFX.DrawBitmapText(C, Button.FontIndex, Button.Left,
              (Button.Height-14) div 2+Button.Top,
              Button.Width, 0, 1, Button.Text);
end;

{ ADDRESS: MAIN 0x000214c1 }
function TButtonCallbacks.HandleMouseDown;
begin
  if inherited HandleMouseDown(PointerX, PointerY, C) then
  begin
    {$IFDEF ENGLISH}WAVEFX{$ELSE}SOUND{$ENDIF}.PlaySoundEffect(8);
    HandleMouseDown := True;
  end
  else HandleMouseDown := False;
end;

{ ADDRESS: MAIN 0x000214f7 }
function TButtonCallbacks.HandleMouseUp;
begin
  if inherited HandleMouseUp(PointerX, PointerY, C) then
  begin
    {$IFDEF ENGLISH}WAVEFX{$ELSE}SOUND{$ENDIF}.PlaySoundEffect(10);
    HandleMouseUp := True;
  end
  else HandleMouseUp := False;
end;

{ ADDRESS: MAIN 0x0002152d }
procedure TLabelCallbacks.Draw;
var
  LabelView: UIBASE.TTextLabel absolute Self;
begin
  inherited Draw(C);
  GFX.DrawBitmapText(C, LabelView.FontIndex, LabelView.Left, LabelView.Top+2,
            LabelView.Width, 0, LabelView.TextAlignment, LabelView.Text);
end;

{ ADDRESS: MAIN 0x00021572 }
procedure TToggleCallbacks.Draw;
var
  Toggle: UIBASE.TBitmapToggle absolute Self;
begin
  inherited Draw(C);
  GFX.DrawBitmapText(C, Toggle.FontIndex, Toggle.Left+Toggle.Height+16,
            (Toggle.Height-12) div 2+Toggle.Top,
            Toggle.Width-Toggle.Height-3, 0, Toggle.TextAlignment, Toggle.Text);
end;

{ ADDRESS: MAIN 0x000215d2 }
procedure TToggleCallbacks.OnStateChange;
begin
  inherited OnStateChange;
  {$IFDEF ENGLISH}WAVEFX{$ELSE}SOUND{$ENDIF}.PlaySoundEffect(9);
end;

{ ADDRESS: ENGLISH 0x00022446 }
{ ADDRESS: MAIN 0x000215ea }
procedure TExtendedToggleCallbacks.Draw;
var
  Toggle: UIBASE.TExtendedBitmapToggle absolute Self;
begin
  inherited Draw(C);
  if Toggle.Selected <> 0 then
    GFX.DrawBitmapText(C, Toggle.SelectedFontIndex, Toggle.Left+Toggle.Height+16,
              (Toggle.Height-12) div 2+Toggle.Top,
              Toggle.Width-Toggle.Height-3, 0, Toggle.TextAlignment, Toggle.Text)
  else
    GFX.DrawBitmapText(C, Toggle.FontIndex, Toggle.Left+Toggle.Height+16,
              (Toggle.Height-12) div 2+Toggle.Top,
              Toggle.Width-Toggle.Height-3, 0, Toggle.TextAlignment, Toggle.Text);
end;

{ ADDRESS: ENGLISH 0x000224f9 }
{ ADDRESS: MAIN 0x0002169d }
procedure TExtendedToggleCallbacks.OnStateChange;
begin
  inherited OnStateChange;
  {$IFDEF ENGLISH}WAVEFX{$ELSE}SOUND{$ENDIF}.PlaySoundEffect(9);
end;

{$IFDEF ENGLISH}
{ ADDRESS: ENGLISH 0x00022511 }
procedure TScenarioToggleCallbacks.Draw;
var
  Toggle: UIBASE.TExtendedBitmapToggle absolute Self;
begin
  inherited Draw(C);
  if Toggle.Selected <> 0 then
    GFX.DrawBitmapText(C, Toggle.SelectedFontIndex, Toggle.Left + Toggle.Height + 5,
      (Toggle.Height - 12) div 2 + Toggle.Top,
      Toggle.Width - Toggle.Height - 3, 0, Toggle.TextAlignment, Toggle.Text)
  else
    GFX.DrawBitmapText(C, Toggle.FontIndex, Toggle.Left + Toggle.Height + 5,
      (Toggle.Height - 12) div 2 + Toggle.Top,
      Toggle.Width - Toggle.Height - 3, 0, Toggle.TextAlignment, Toggle.Text);
end;
{$ENDIF}

{$IFDEF ENGLISH}
{ ADDRESS: ENGLISH 0x000225c4 }
procedure TScenarioToggleCallbacks.OnStateChange;
begin
  inherited OnStateChange;
  WAVEFX.PlaySoundEffect(9);
end;
{$ENDIF}

{ ADDRESS: MAIN 0x000216b5 }
procedure TAlternateToggleCallbacks.Draw;
var
  Toggle: UIBASE.TBitmapToggle absolute Self;
begin
  inherited Draw(C);
  GFX.DrawBitmapText(C, Toggle.FontIndex, Toggle.Left+Toggle.Height+16,
            (Toggle.Height-12) div 2+Toggle.Top,
            Toggle.Width-Toggle.Height-3, 0, Toggle.TextAlignment, Toggle.Text);
end;

{ ADDRESS: MAIN 0x00021715 }
procedure TAlternateToggleCallbacks.OnStateChange;
begin
  inherited OnStateChange;
  {$IFDEF ENGLISH}WAVEFX{$ELSE}SOUND{$ENDIF}.PlaySoundEffect(9);
end;

{ ADDRESS: MAIN 0x0002172f }
procedure TTextInputCallbacks.Draw;
var
  InputView: UIBASE.TTextInputCallView absolute Self;
  DisplayText: string;
begin
  inherited Draw(C);
  if InputView.Focused <> 0 then
  begin
    DisplayText := InputView.Text;
    Insert('|', DisplayText, InputView.Cursor+1);
    GFX.DrawBitmapText(C, InputView.ActiveFontIndex, InputView.Left,
        (InputView.Height-12) div 2+InputView.Top, InputView.Width, 0, 1, DisplayText);
  end
  else
    GFX.DrawBitmapText(C, InputView.InactiveFontIndex, InputView.Left,
        (InputView.Height-12) div 2+InputView.Top, InputView.Width, 0, 1, InputView.Text);
end;

{ ADDRESS: MAIN 0x000217f0 }
procedure TSliderCallbacks.OnArrowPress;
begin
  inherited OnArrowPress;
  {$IFDEF ENGLISH}WAVEFX{$ELSE}SOUND{$ENDIF}.PlaySoundEffect(8);
end;

{ ADDRESS: MAIN 0x00021808 }
procedure TSliderCallbacks.OnRelease;
begin
  inherited OnRelease;
  {$IFDEF ENGLISH}WAVEFX{$ELSE}SOUND{$ENDIF}.PlaySoundEffect(10);
end;

{ ADDRESS: MAIN 0x00021820 }
procedure TSliderCallbacks.OnPageStep;
begin
  inherited OnPageStep;
  {$IFDEF ENGLISH}WAVEFX{$ELSE}SOUND{$ENDIF}.PlaySoundEffect(9);
end;

{ ADDRESS: MAIN 0x00021838 }
procedure TListCallbacks.Draw;
type
  { One element suffices to scale by the 256-byte record-string size.
    A lower bound of 1 gives base + (ItemIndex-1)*256 via native shl 8 then
    add $FF00, without a dec before shifting. }
  TStrVec = array[1..1] of string;
  PStrVec = ^TStrVec;
  TListItemsView = packed record
    Top, Left, Width: Word;
    Pad06: array[0..8] of Byte;
    NormalFontIndex, SelectedFontIndex, RowHeight: Word;
    VisibleCapacity: Integer;
    Items: Pointer;
    SelectedIndex: Integer;
    ItemCount, FirstVisibleIndex: Integer;
  end;
var
  ListState: TListItemsView absolute Self;
  ItemIndex: Integer;
  VisibleRow: Word;
begin
  inherited Draw(C);
  VisibleRow := 0;
  for ItemIndex := ListState.FirstVisibleIndex to
            Integer(MinInt32(LongInt(ListState.FirstVisibleIndex + ListState.VisibleCapacity - 1),
                               LongInt(ListState.ItemCount))) do
  begin
    if ItemIndex = ListState.SelectedIndex then
      DrawBitmapText(C, ListState.SelectedFontIndex, ListState.Left,
                 VisibleRow * ListState.RowHeight + ListState.Top,
                 ListState.Width, 0, 1, PStrVec(ListState.Items)^[ItemIndex])
    else
      DrawBitmapText(C, ListState.NormalFontIndex, ListState.Left,
                 VisibleRow * ListState.RowHeight + ListState.Top,
                 ListState.Width, 0, 1, PStrVec(ListState.Items)^[ItemIndex]);
    Inc(VisibleRow);
  end;
end;

{ ADDRESS: MAIN 0x00021919 }
procedure TListCallbacks.OnSelectionChange;
begin
  inherited OnSelectionChange;
  {$IFDEF ENGLISH}WAVEFX{$ELSE}SOUND{$ENDIF}.PlaySoundEffect(9);
end;

{ ADDRESS: MAIN 0x00021931 }
procedure RepairBuilding(Item: Pointer; Actor: Byte);
type
  TItemPurchaseView = packed record
    Kind: Byte;
    Reserved: array[0..1] of Byte;
    Position: LongInt;
    Condition: Byte;
  end;
  PItemPurchaseView = ^TItemPurchaseView;
begin
  with PItemPurchaseView(Item)^ do
    if WORLDOBJ.GetActorBalance(Actor) >= ABRECHNE.ComputeBuildingRepairCost(Kind, Condition) then
    begin
      WORLDOBJ.AdjustActorBalance(-ABRECHNE.ComputeBuildingRepairCost(Kind, Condition), Actor);
      if Actor = 1 then
      begin
        GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast, -ABRECHNE.ComputeBuildingRepairCost(Kind, Condition),
            @GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
        ANIM.SpawnFloatingValueIndicator(Position, ABRECHNE.ComputeBuildingRepairCost(Kind, Condition));
      end;
      Condition := 127;
    end
    else if Actor = 1 then GFX.ShowStatusMessage(MAP.StatusPlayerCannotAfford);
end;

{ ADDRESS: MAIN 0x000219f1 }
procedure PayForConstructionSpeedup;
type
  PConstructionItemView = SCHLUSS.PPlacementNode;

const
  SpeedupPrice = 5000;
begin
  if WORLDOBJ.GetActorBalance(Actor) >= SpeedupPrice then
  begin
    with PConstructionItemView(ConstructionItem)^ do
    begin
      SignedTicksRemaining :=
        GFX.MinInt32(LongInt(SignedTicksRemaining),
        GFX.MaxInt32(LongInt(SignedTicksRemaining-10),
        GFX.ClampNonNegative(LongInt((SignedTicksRemaining-GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[
        Kind].InitialCountdown div 4)
        div 2))+ LongInt(GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[Kind].InitialCountdown div 4)));
      WORLDOBJ.AdjustActorBalance(-SpeedupPrice, Actor);
      if Actor = 1 then
      begin
        GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast, -SpeedupPrice,
            @GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
        ANIM.SpawnFloatingValueIndicator(PackedPosition, SpeedupPrice);
      end;
    end;
  end
  else if Actor = 1 then GFX.ShowStatusMessage(MAP.StatusPlayerCannotAfford);
end;

{ ADDRESS: MAIN 0x00021ae2 }
function StepPriceUp(Price: LongInt; Kind: Byte): LongInt;
var
  SteppedPrice: LongInt;
begin
  if Price < 640 then SteppedPrice := Price+40
  else if Price < 2560 then SteppedPrice := Price+160
  else if Price < 10240 then SteppedPrice := Price+640
  else if Price < 40960 then SteppedPrice := Price+2560
  else if Price < 163840 then SteppedPrice := Price+10240
  else SteppedPrice := GFX.MinInt32(1000000, Price+40960);
  case SmallInt(GFX.PPlacementTileRuleTable(MAP.BuildingAttributesPtr)^[Kind].ClassID) of
    9, 10, 11:SteppedPrice := GFX.MinInt32(SteppedPrice, GFX.PBuildingPriceTable(MAP.BuildingPricesPtr)^[Kind].RevenueRate);
  else
    if Kind in BasePriceCappedBuildingKinds then
      SteppedPrice := GFX.MinInt32(SteppedPrice, GFX.PBuildingPriceTable(MAP.BuildingPricesPtr)^[Kind].RevenueRate)
    else SteppedPrice := GFX.MinInt32(SteppedPrice, GFX.PBuildingPriceTable(MAP.BuildingPricesPtr)^[Kind].RevenueRate*3);
  end;
  StepPriceUp := SteppedPrice;
end;

{ ADDRESS: MAIN 0x00021c86 }
function StepPriceDown(Price: LongInt): LongInt;
begin
  if Price > 163840 then
    StepPriceDown := Price - 40960
  else if Price > 40960 then
    StepPriceDown := Price - 10240
  else if Price > 10240 then
    StepPriceDown := Price - 2560
  else if Price > 2560 then
    StepPriceDown := Price - 640
  else if Price > 640 then
    StepPriceDown := Price - 160
  else
    StepPriceDown := MaxInt32(0, Price - 40);
end;

{ ADDRESS: MAIN 0x00021d62 }
function StepFeeUp(Fee: LongInt): LongInt;
begin
  if Fee < 80 then
    StepFeeUp := Fee + 4
  else if Fee < 200 then
    StepFeeUp := Fee + 8
  else if Fee < 400 then
    StepFeeUp := Fee + 20
  else if Fee <= 1560 then
    StepFeeUp := Fee + 40
  else
    StepFeeUp := 1600;
end;

{ ADDRESS: MAIN 0x00021e05 }
function StepFeeDown(Fee: LongInt): LongInt;
begin
  if Fee > 400 then
    StepFeeDown := Fee - 40
  else if Fee > 200 then
    StepFeeDown := Fee - 20
  else if Fee > 80 then
    StepFeeDown := Fee - 8
  else if Fee >= 4 then
    StepFeeDown := Fee - 4
  else
    StepFeeDown := 0;
end;

{$F-}
{ ADDRESS: MAIN 0x00021ea5 }
function AreMapTileLayersClear(TileX, TileY: Word): Boolean;
begin
  if IsValidMapPoint(TileX, TileY) then
    AreMapTileLayersClear := (MAP.PrimaryActorTileStateMap^[TileX, TileY] = 255) and
      (MAP.SecondaryActorTileStateMap^[TileX, TileY] = 255)
  else
    AreMapTileLayersClear := False;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00021efa }
function IsRegionTileClear(RegionId, TileX, TileY: Word): Boolean;
begin
  IsRegionTileClear := (GetRegionTileRangeFlag(RegionId, TileX, TileY) <> 0) and
    AreMapTileLayersClear(TileX, TileY);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00021f2d }
function IsClearFlatWaterTile(TileX, TileY: Word): Boolean;
begin
  if IsValidMapPoint(TileX, TileY) then
    IsClearFlatWaterTile := (MAP.TerrainBaseKindMap^[TileX, TileY] = MAP.WaterTerrainKind) and
      (MAP.TerrainSlopeKindMap^[TileX, TileY] = 16) and AreMapTileLayersClear(TileX, TileY)
  else
    IsClearFlatWaterTile := False;
end;
{$F+}

{ ADDRESS: MAIN 0x00021f8f }
function FindClearRegionTileDistance(MaxRadius, MinX, MinY, MaxX, MaxY: SmallInt; FoundX, FoundY: PWordValue): Word;
var
  RegionId, TileX, TileY, Radius: SmallInt;
  Found: Byte;
begin
  RegionId := GetRegionIdAtCell(MinX, MinY);
  Found := 0;
  Radius := 1;
  while (Found = 0) and (Radius <= MaxRadius) do
  begin
    TileX := MinX - Radius;
    while (Found = 0) and (MaxX + Radius >= TileX) do
    begin
      if Found = 0 then
      begin
        TileY := MinY - Radius;
        if IsRegionTileClear(RegionId, TileX, TileY) then
        begin
          Found := 1;
          FindClearRegionTileDistance := Radius;
        end;
      end;
      if Found = 0 then
      begin
        TileY := MaxY + Radius;
        if IsRegionTileClear(RegionId, TileX, TileY) then
        begin
          Found := 1;
          FindClearRegionTileDistance := Radius;
        end;
      end;
      if Found = 0 then
        Inc(TileX);
    end;
    if Found = 0 then
      TileY := MinY - Radius + 1;
    while (Found = 0) and (MaxY + Radius - 1 >= TileY) do
    begin
      if Found = 0 then
      begin
        TileX := MinX - Radius;
        if IsRegionTileClear(RegionId, TileX, TileY) then
        begin
          Found := 1;
          FindClearRegionTileDistance := Radius;
        end;
      end;
      if Found = 0 then
      begin
        TileX := MaxX + Radius;
        if IsRegionTileClear(RegionId, TileX, TileY) then
        begin
          Found := 1;
          FindClearRegionTileDistance := Radius;
        end;
      end;
      if Found = 0 then
        Inc(TileY);
    end;
    Inc(Radius);
  end;
  if Found = 0 then
    FindClearRegionTileDistance := TileDistanceNotFound
  else
  begin
    FoundX^ := TileX;
    FoundY^ := TileY;
  end;
end;

{ ADDRESS: MAIN 0x000220e0 }
function FindClearFlatWaterTileDistance(MaxRadius, MinX, MinY, MaxX, MaxY: SmallInt; FoundX, FoundY: PWordValue): Word;
var
  RegionId, TileX, TileY, Radius: SmallInt;
  Found: Byte;
begin
  RegionId := GetRegionIdAtCell(MinX, MinY);
  Found := 0;
  Radius := 1;
  while (Found = 0) and (Radius <= MaxRadius) do
  begin
    TileX := MinX - Radius;
    while (Found = 0) and (MaxX + Radius >= TileX) do
    begin
      if Found = 0 then
      begin
        TileY := MinY - Radius;
        if IsClearFlatWaterTile(TileX, TileY) then
        begin
          Found := 1;
          FindClearFlatWaterTileDistance := Radius;
        end;
      end;
      if Found = 0 then
      begin
        TileY := MaxY + Radius;
        if IsClearFlatWaterTile(TileX, TileY) then
        begin
          Found := 1;
          FindClearFlatWaterTileDistance := Radius;
        end;
      end;
      if Found = 0 then
        Inc(TileX);
    end;
    if Found = 0 then
      TileY := MinY - Radius + 1;
    while (Found = 0) and (MaxY + Radius - 1 >= TileY) do
    begin
      if Found = 0 then
      begin
        TileX := MinX - Radius;
        if IsClearFlatWaterTile(TileX, TileY) then
        begin
          Found := 1;
          FindClearFlatWaterTileDistance := Radius;
        end;
      end;
      if Found = 0 then
      begin
        TileX := MaxX + Radius;
        if IsClearFlatWaterTile(TileX, TileY) then
        begin
          Found := 1;
          FindClearFlatWaterTileDistance := Radius;
        end;
      end;
      if Found = 0 then
        Inc(TileY);
    end;
    Inc(Radius);
  end;
  if Found = 0 then
    FindClearFlatWaterTileDistance := TileDistanceNotFound
  else
  begin
    FoundX^ := TileX;
    FoundY^ := TileY;
  end;
end;

{ ADDRESS: MAIN 0x00022225 }
function AddRegionStatistics(Left, Right: TRegionStatistics): TRegionStatistics;
var
  Cell: Byte;
  Row: ShortInt;
begin
  Left.Total := Left.Total + Right.Total;
  for Cell := 0 to 9 do Left.Bands[Cell] := Left.Bands[Cell] + Right.Bands[Cell];
  for Row := 0 to 2 do
  begin
    Left.CategoryRows[Row].Total := Left.CategoryRows[Row].Total + Right.CategoryRows[Row].Total;
    for Cell := 0 to 9 do
      Left.CategoryRows[Row].Bands[Cell] := Left.CategoryRows[Row].Bands[Cell] + Right.CategoryRows[Row].Bands[Cell];
  end;
  for Row := 3 to 9 do Left.CategoryValues[Row] := Left.CategoryValues[Row] + Right.CategoryValues[Row];
  AddRegionStatistics := Left;
end;

{ ADDRESS: MAIN 0x000223d6 }
procedure ClearRegionStatistics(Statistics: PRegionStatistics);
var
  Cell: Byte;
  Row: ShortInt;
begin
  with Statistics^ do
  begin
    Total := 0;
    for Cell := 0 to 9 do
      Bands[Cell] := 0;
    for Row := 0 to 2 do
    begin
      CategoryRows[Row].Total := 0;
      for Cell := 0 to 9 do
        CategoryRows[Row].Bands[Cell] := 0;
    end;
    for Row := 3 to 9 do
      CategoryValues[Row] := 0;
  end;
end;

{ ADDRESS: MAIN 0x00022493 }
function GetTileStatisticsCategory(TileKind: Byte): Byte;
type
  PTileClassViews = GFX.PPlacementTileRuleTable;
begin
  case ClassCategories[SmallInt(PTileClassViews(MAP.BuildingAttributesPtr)^[Byte(TileKind)].ClassID)] of
    1..2:
      if (SmallInt(PTileClassViews(MAP.BuildingAttributesPtr)^[Byte(TileKind)].ClassID) >= 2)
        and (SmallInt(PTileClassViews(MAP.BuildingAttributesPtr)^[Byte(TileKind)].ClassID) <= 10) then
        GetTileStatisticsCategory :=
          GFX.ClassSlotIndices[SmallInt(PTileClassViews(MAP.BuildingAttributesPtr)^[Byte(TileKind)].ClassID)]
      else if SmallInt(PTileClassViews(MAP.BuildingAttributesPtr)^[Byte(TileKind)].ClassID) = 11 then
        case Byte(TileKind) of
          28:GetTileStatisticsCategory := 9;
          32:GetTileStatisticsCategory := 7;
          33:GetTileStatisticsCategory := 8;
        else GetTileStatisticsCategory := 10;
        end
      else GetTileStatisticsCategory := 10;
  else GetTileStatisticsCategory := 10;
  end;
end;

{ ADDRESS: MAIN 0x0002254d }
procedure SetMapOrientation;
type
  TSessionMapState = SCHIRM.TMainWindowStateView;
  PSessionMapState = ^TSessionMapState;
  PSessionImage = SCHIRM.POverviewRefreshTargetView;
begin
  ANIM.ClearToolPreviewActors;
  UEMAP2.EraseOverviewViewportOutline(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
  MapFacing := ShortInt(Orientation);
  SCHIRM.SetScrollCoordinatesFromViewportOrigin(PSessionMapState(MAP.MainScreenFormPtr)^);
  MapOrientationSetFlag := 1;
  SCHIRM.RefreshMainMapScrollbars(PSessionMapState(MAP.MainScreenFormPtr)^);
  SCHIRM.RedrawMainMap(@PSessionMapState(MAP.MainScreenFormPtr)^);
  ANIM.RenderAnimationFrame;
  UEMAP2.DrawOverviewViewportOutline(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
  TControl(PSessionImage(MAP.OverviewMapFormPtr)^.RefreshControl).Refresh;
  if PBuildMenuStatusByteView(MAP.BuildMenuFormPtr)^.ActiveToolLayoutShown <> 0 then
    BAUMENU.RefreshSelectedBuildingPreview(MAP.BuildMenuFormPtr^);
end;

{ ADDRESS: ENGLISH 0x00023582 }
{ ADDRESS: MAIN 0x000225dc }
procedure ReturnToStartMenu;
type
  TSessionStartRec = START.TStartWindowStateView;
  PSessionStartRec = ^TSessionStartRec;
  TSessionControlTable = array[0..16] of TForm;
  PSessionControlTable = ^TSessionControlTable;
{$IFDEF ENGLISH}
var
  WindowIndex: ShortInt;
  RequiredMediaPresent: Boolean;
  MessageText: string;
{$ELSE}
var
  WindowIndex: ShortInt;
{$ENDIF}
begin
  MONITOR.SaveGameToFile(MAP.MapScenarioSoundPaths.MapDirectory + 'Last.map');
  for WindowIndex := 0 to 16 do
    if (WindowIndex <> 11) and (WindowIndex <> 10) then PSessionControlTable(@MAP.WindowUiState.References)^[WindowIndex].Hide;
  {$IFDEF ENGLISH}GAMELOAD{$ELSE}GFX{$ENDIF}.ReleaseGameSession;
  TControl(MAP.BackgroundFormPtr).Refresh;
{$IFDEF ENGLISH}
  repeat
    RequiredMediaPresent := True;
    if not FileExists(MAP.MovieDirectoryView.Directory + 'surfwm.avi') then
    begin
      RequiredMediaPresent := False;
      case Byte(1) of
        0: MessageText := 'Bitte legen Sie die HOLIDAY ISLAND CD in das CD-Rom Laufwerk.';
        3: MessageText := 'Please put the HOLIDAY ISLAND CD in the CD-Rom Drive.';
        1, 2: MessageText := 'Please put the HOLIDAY ISLAND CD in the CD-Rom Drive.';
      end;
      if Dialogs.MessageDlg(MessageText, Dialogs.mtInformation, [Dialogs.mbOK, Dialogs.mbCancel], 0) = Controls.mrCancel then
        Halt(0);
    end;
  until RequiredMediaPresent;
{$ENDIF}
  MONITOR.InitializeSessionOptions;
  {$IFDEF ENGLISH}GAMELOAD{$ELSE}GFX{$ENDIF}.InitializeGameResources;
  BACKGROU.THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.FileName := MAP.MusicDirectoryView.Directory + 'holiday.mid';
  BACKGROU.THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Open;
  BACKGROU.THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Play;
{$IFDEF ENGLISH}
  TControl(MAP.BackgroundFormPtr).Enabled := False;
  BACKGROU.THintergrund(MAP.BackgroundFormPtr).backgroundimage.Enabled := False;
{$ELSE}
  TControl(MAP.BackgroundFormPtr).Enabled := True;
{$ENDIF}
  PPointerSlot(@MAP.StartFormPtr)^ := Pointer(START.TStartform.Create(Application));
  START.InitializeStartWindow(PSessionStartRec(PPointerSlot(@MAP.StartFormPtr)^)^);
  START.ShowStartWindow(START.PStartModeControlsView(PPointerSlot(@MAP.StartFormPtr)^)^);
  TControl(PPointerSlot(@MAP.StartFormPtr)^).Enabled := True;
end;

{ ADDRESS: MAIN 0x000226ea }
procedure RestoreMainMapScrollbarBackgrounds;
begin
  SCHIRM.RestoreMapScrollbarBackgrounds(@MAP.MainScreenFormPtr^);
end;

{ ADDRESS: MAIN 0x000226fa }
procedure RefreshGameWindowState;
type
  TSessionMain = packed record
    Pad: array[0..387] of Byte;
    Image: TControl;
    Pad188: array[0..19] of Byte;
    DC: Pointer;
    Pad1A0: array[0..619] of Byte;
    DrawObj: TSessionDrawObj;
  end;
  PSessionMain = ^TSessionMain;
  TSessionMoney = packed record
    Pad: array[0..383] of Byte;
    DC: Pointer;
    Pad184: array[0..1298] of Byte;
    ToggleObj: TSessionDrawObj;
    Flag: Byte;
  end;
  PSessionMoney = ^TSessionMoney;
begin
  if MusicOptionsView.Enabled = 0 then
    BACKGROU.THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Close
  else BACKGROU.THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Open;
  UEMAP2.ResetOverviewToLargeLayout(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
  if PSessionBuild(MAP.BuildMenuFormPtr)^.ActiveToolLayoutShown <> 0 then
    BAUMENU.RefreshBuildMenuForActiveTool(BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
  if TControl(MAP.CompassFormPtr).Height > 0 then
    KOMPASS.RefreshCompassModeSelection(INFOBOXU.TCompassStateView(MAP.CompassFormPtr^));
  if PSessionMoney(MAP.FinanceMenuFormPtr)^.Flag <> FinanceToggleSelection then
    UIBASE.ToggleBitmapSelection(PSessionMoney(MAP.FinanceMenuFormPtr)^.DC, PSessionMoney(MAP.FinanceMenuFormPtr)^.ToggleObj);
  GELDMENU.RefreshFinanceSelection(PSessionMoneyState(MAP.FinanceMenuFormPtr)^);
  SCHIRM.SetScrollCoordinatesFromViewportOrigin(PSessionMainState(MAP.MainScreenFormPtr)^);
  SCHIRM.RefreshMainMapScrollbars(PSessionMainState(MAP.MainScreenFormPtr)^);
  SCHIRM.RedrawMainMap(@PSessionMain(MAP.MainScreenFormPtr)^);
  WORLDOBJ.AdjustActorBalance(0, 1);
  GFX.DrawRightInfoText(GFX.FormatCalendarDate(GFX.PCalendarTextView(MAP.GameCalendar)^));
  DeactivateModeButton(3);
  RefreshModeButtonBar;
  PSessionMain(MAP.MainScreenFormPtr)^.Image.Refresh;
  PSessionMain(MAP.MainScreenFormPtr)^.DrawObj.Native.Draw(PSessionMain(MAP.MainScreenFormPtr)^.DC);
  TControl(MAP.MainScreenFormPtr).BringToFront;
end;

{ ADDRESS: MAIN 0x00022820 }
procedure ApplyAudioAndRefreshWindows;
type
  TSessionMain = packed record
    Pad: array[0..387] of Byte;
    Image: TControl;
    Pad188: array[0..19] of Byte;
    DC: Pointer;
    Pad1A0: array[0..619] of Byte;
    DrawObj: TSessionDrawObj;
  end;
  PSessionMain = ^TSessionMain;
  TSessionMoney = packed record
    Pad: array[0..383] of Byte;
    DC: Pointer;
    Pad184: array[0..1298] of Byte;
    ToggleObj: TSessionDrawObj;
    Flag: Byte;
  end;
  PSessionMoney = ^TSessionMoney;
begin
  {$IFDEF ENGLISH}MIDIPLAY{$ELSE}BAUMENU{$ENDIF}.SetMidiOutputVolume(MAP.MidiVolumePercent);
  {$IFDEF ENGLISH}WAVEFX{$ELSE}SOUND{$ENDIF}.SetWaveOutputVolume(MAP.WaveEffectsVolume);
  if MusicOptionsView.Enabled = 0 then
  begin
    BACKGROU.THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Stop;
    BACKGROU.THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Close;
  end;
  UEMAP2.ResetOverviewToLargeLayout(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
  if PSessionBuild(MAP.BuildMenuFormPtr)^.ActiveToolLayoutShown <> 0 then
    BAUMENU.RefreshBuildMenuForActiveTool(BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
  if TControl(MAP.CompassFormPtr).Height > 0 then
    KOMPASS.RefreshCompassModeSelection(INFOBOXU.TCompassStateView(MAP.CompassFormPtr^));
  if PSessionMoney(MAP.FinanceMenuFormPtr)^.Flag <> FinanceToggleSelection then
    UIBASE.ToggleBitmapSelection(PSessionMoney(MAP.FinanceMenuFormPtr)^.DC, PSessionMoney(MAP.FinanceMenuFormPtr)^.ToggleObj);
  GELDMENU.RefreshFinanceSelection(PSessionMoneyState(MAP.FinanceMenuFormPtr)^);
  SCHIRM.SetScrollCoordinatesFromViewportOrigin(PSessionMainState(MAP.MainScreenFormPtr)^);
  SCHIRM.RefreshMainMapScrollbars(PSessionMainState(MAP.MainScreenFormPtr)^);
  SCHIRM.RedrawMainMap(@PSessionMain(MAP.MainScreenFormPtr)^);
  WORLDOBJ.AdjustActorBalance(0, 1);
  GFX.DrawRightInfoText(GFX.FormatCalendarDate(GFX.PCalendarTextView(MAP.GameCalendar)^));
  DeactivateModeButton(3);
  RefreshModeButtonBar;
  PSessionMain(MAP.MainScreenFormPtr)^.Image.Refresh;
  TControl(MAP.MainScreenFormPtr).Enabled := True;
  PSessionMain(MAP.MainScreenFormPtr)^.DrawObj.Native.Draw(PSessionMain(MAP.MainScreenFormPtr)^.DC);
  TControl(MAP.MainScreenFormPtr).BringToFront;
  RestoreWindowEnabledStates;
end;

{ ADDRESS: MAIN 0x00022970 }
procedure SaveAndDisableOtherWindows;
type
  TSessionControlTable = array[0..16] of TControl;
  PSessionControlTable = ^TSessionControlTable;
var
  WindowIndex: ShortInt;
begin
  for WindowIndex := 0 to 16 do
    if (WindowIndex <> 11) and (WindowIndex <> 10) then
    begin
      MAP.WindowUiState.EnabledStates[WindowIndex] :=
        Byte(PSessionControlTable(@MAP.WindowUiState.References)^[WindowIndex].Enabled);
      if WindowIndex <> ShortInt(KeepEnabledIndex) then
        PSessionControlTable(@MAP.WindowUiState.References)^[WindowIndex].Enabled := False;
    end;
end;

{ ADDRESS: MAIN 0x000229cc }
procedure RestoreWindowEnabledStates;
type
  TSessionControlTable = array[0..16] of TControl;
  PSessionControlTable = ^TSessionControlTable;
var
  WindowIndex: ShortInt;
begin
  for WindowIndex := 0 to 16 do
    if (WindowIndex <> 11) and (WindowIndex <> 10) then
      PSessionControlTable(@MAP.WindowUiState.References)^[WindowIndex].Enabled :=
        Boolean(MAP.WindowUiState.EnabledStates[WindowIndex]);
end;

{ ADDRESS: MAIN 0x00022a0c }
procedure EnableGameWindowsIfUnblocked;
type
  TSessionControlTable = array[0..16] of TControl;
  PSessionControlTable = ^TSessionControlTable;
var
  WindowIndex: ShortInt;
begin
  if (PSessionEnableState(MAP.InfoBoxFormPtr)^.InfoBoxActive = 0) and
     not TControl(MAP.EndingFormPtr).Visible then
    for WindowIndex := 0 to 16 do
      if (WindowIndex <> 11) and (WindowIndex <> 10) then
        PSessionControlTable(@MAP.WindowUiState.References)^[WindowIndex].Enabled := True;
end;

{ ADDRESS: MAIN 0x00022a5a }
procedure RestoreAndFocusGameWindows;
type
  TSessionControlTable = array[0..16] of TControl;
  PSessionControlTable = ^TSessionControlTable;
var
  WindowIndex: ShortInt;
begin
  if (PSessionEnableState(MAP.InfoBoxFormPtr)^.InfoBoxActive = 0) and
     not TControl(MAP.EndingFormPtr).Visible then
  begin
    Application.Restore;
    Application.ProcessMessages;
    for WindowIndex := 0 to 16 do
      if (WindowIndex <> 11) and (WindowIndex <> 10) then
        PSessionControlTable(@MAP.WindowUiState.References)^[WindowIndex].BringToFront;
    PSessionControlTable(@MAP.WindowUiState.References)^[13].BringToFront;
  end;
end;

{$IFNDEF ENGLISH}
{ ADDRESS: MAIN 0x00022ac7 }
procedure ActivateModeButton;
begin
  MAP.ModeButtonStates[ButtonIndex] := 1;
  RefreshModeButtonBar;
end;

{ ADDRESS: MAIN 0x00022ade }
procedure DeactivateModeButton;
begin
  MAP.ModeButtonStates[ButtonIndex] := 0;
  RefreshModeButtonBar;
end;

{ ADDRESS: MAIN 0x00022af5 }
procedure RefreshModeButtonBar;
var
  ButtonIndex: ShortInt;
begin
  for ButtonIndex := 0 to 22 do
    if MAP.ModeButtonStates[ButtonIndex] <> 0 then
      DARSTELL.DrawActiveModeButton(ButtonIndex)
    else DARSTELL.DrawInactiveModeButtons(ButtonIndex);
  SCHIRM.THauptschirm(MAP.MainScreenFormPtr).ButtonImage.Refresh;
end;

{ ADDRESS: MAIN 0x00022b3b }
procedure RedrawModeButtons;
begin
  DARSTELL.DrawInactiveModeButtons(23);
  RefreshModeButtonBar;
end;

{$F-}
{ ADDRESS: MAIN 0x00022b4c }
procedure ActivateMappedModeButton(ModeIndex: Word);
begin
  ActivateModeButton(ModeActivationButtonIndices[ModeIndex]);
end;
{$F+}

{ ADDRESS: MAIN 0x00022b60 }
procedure RestoreBuildOrDefaultMode;
begin
  if Byte(MAP.ActiveMapToolMode) in [9..15, 17..20] then
  begin
    if PBuildMenuStatusByteView(MAP.BuildMenuFormPtr)^.ActiveToolLayoutShown <> 0 then
    begin
      MAP.ActiveMapToolMode := 22;
      ActivateModeButton(22);
      BAUMENU.TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
    end
    else
    begin
      BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
      ActivateMappedModeButton(MAP.ActiveMapToolMode);
    end;
  end
  else
  begin
    MAP.ActiveMapToolMode := 22;
    ActivateModeButton(22);
  end;
  MAP.DragPreviewActiveFlag := 0;
end;

{ ADDRESS: MAIN 0x00022bc4 }
procedure DeactivateModeAndSelectDefault;
begin
  MAP.ActiveMapToolMode := 22;
  DeactivateModeButton(ShortInt(PreviousButtonIndex));
  ActivateModeButton(22);
end;

{$F-}
{ ADDRESS: MAIN 0x00022be1 }
procedure DeactivateMappedModeButton(ModeIndex: Word);
begin
  DeactivateModeButton(ModeDeactivationButtonIndices[ModeIndex]);
  if ModeDeactivationButtonIndices[ModeIndex] = 21 then
    TForm(PPointerSlot(@MAP.SabotageWindowStorage)^).Hide;
  if TControl(MAP.BuildMenuFormPtr).Visible then
    BAUMENU.TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
end;
{$F+}

{ ADDRESS: MAIN 0x00022c20 }
procedure HandleModeButtonClick;
begin
  BAUMENU.UpdateHoveredMainMenuItem;
  ToggleSelectedModeButton;
end;

{ ADDRESS: MAIN 0x00022c8b }
procedure ToggleSelectedModeButton;
begin
  if MAP.MainMenuItemIndex <> 23 then
  begin
    SOUND.PlaySoundEffect(9);
    if MAP.ModeButtonStates[ShortInt(MAP.MainMenuItemIndex)] = 1 then
    begin
      DeactivateModeButton(ShortInt(MAP.MainMenuItemIndex));
      case ShortInt(MAP.MainMenuItemIndex) of
        0:TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Hide;
        1:PAUSE.ClosePauseWindow(@MAP.MapWorkspacePointers[MAP.PauseWindowSlot]^);
        2:OPTIONEN.TOptionenform(PPointerSlot(@MAP.OptionsFormSlot.FormPtr)^).CloseOptionsWindow;
        3:MONITOR.CloseNewsMonitor;
        4:GELDMENU.CloseFinanceWindow(@GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
        5:UEMAP2.CloseOverviewWindow(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
        6:RestoreBuildOrDefaultMode;
        7:RestoreBuildOrDefaultMode;
        8:RestoreBuildOrDefaultMode;
        9:RestoreBuildOrDefaultMode;
        10:RestoreBuildOrDefaultMode;
        11:RestoreBuildOrDefaultMode;
        12:RestoreBuildOrDefaultMode;
        13:RestoreBuildOrDefaultMode;
        14:RestoreBuildOrDefaultMode;
        15:RestoreBuildOrDefaultMode;
        16:RestoreBuildOrDefaultMode;
        17:
          begin
            RestoreBuildOrDefaultMode;
            MAP.DragPreviewActiveFlag := 0;
          end;
        18:RestoreBuildOrDefaultMode;
        19:RestoreBuildOrDefaultMode;
        20:RestoreBuildOrDefaultMode;
        21:
          begin
            TForm(PPointerSlot(@MAP.SabotageWindowStorage)^).Hide;
            RestoreBuildOrDefaultMode;
          end;
        22:
          begin
            ActivateModeButton(22);
            MAP.ActiveMapToolMode := 22;
          end;
      end;
    end
    else
    begin
      ActivateModeButton(ShortInt(MAP.MainMenuItemIndex));
      if (ShortInt(MAP.MainMenuItemIndex) >= 6) and (ShortInt(MAP.MainMenuItemIndex) <= 22) then
        DeactivateMappedModeButton(MAP.ActiveMapToolMode);
      case ShortInt(MAP.MainMenuItemIndex) of
        0:TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Show;
        1:
          begin
            MAP.MapWorkspacePointers[MAP.PauseWindowSlot] := Pointer(PAUSE.TPauseform.Create(Application));
            PAUSE.ShowPauseWindow(@Byte(MAP.MapWorkspacePointers[MAP.PauseWindowSlot]^));
          end;
        2:
          begin
            PPointerSlot(@MAP.OptionsFormSlot.FormPtr)^ := Pointer(OPTIONEN.TOptionenform.Create(Application));
            OPTIONEN.TOptionenform(PPointerSlot(@MAP.OptionsFormSlot.FormPtr)^).ShowOptionsWindow;
          end;
        3:
          begin
            MAP.NewsCenterOnEvent := 0;
            MONITOR.ShowNewsEntry(MAP.SelectedNewsIndex);
          end;
        4:GELDMENU.OpenFinanceView(0, GELDMENU.PFinanceInteractionView(MAP.FinanceMenuFormPtr)^);
        5:UEMAP2.ActivateOverviewWindow(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
        6:MAP.ActiveMapToolMode := 6;
        7:MAP.ActiveMapToolMode := 7;
        8:MAP.ActiveMapToolMode := 8;
        9:
          begin
            MAP.ActiveMapToolMode := 9;
            BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
          end;
        10:
          begin
            MAP.ActiveMapToolMode := 10;
            BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
          end;
        11:
          begin
            MAP.ActiveMapToolMode := 11;
            BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
          end;
        12:
          begin
            MAP.ActiveMapToolMode := 12;
            BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
          end;
        13:
          begin
            MAP.ActiveMapToolMode := 13;
            BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
          end;
        14:
          begin
            MAP.ActiveMapToolMode := 14;
            BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
          end;
        15:
          begin
            MAP.ActiveMapToolMode := 15;
            BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
          end;
        16:
          begin
            MAP.ActiveMapToolMode := 16;
            MAP.DragPreviewStartX := MAP.HoveredTileX;
            MAP.DragPreviewStartY := MAP.HoveredTileY;
            MAP.DragPreviewEnd.X := MAP.HoveredTileX;
            MAP.DragPreviewEnd.Y := MAP.HoveredTileY;
            MAP.SelectedConstructionKindWord := 1;
          end;
        17:
          begin
            MAP.ActiveMapToolMode := 17;
            BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
          end;
        18:
          begin
            MAP.ActiveMapToolMode := 18;
            BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
          end;
        19:
          begin
            MAP.ActiveMapToolMode := 19;
            BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
          end;
        20:
          begin
            MAP.ActiveMapToolMode := 20;
            BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuState(MAP.BuildMenuFormPtr^));
          end;
        21:
          begin
            MAP.ActiveMapToolMode := 21;
            TForm(PPointerSlot(@MAP.SabotageWindowStorage)^).Show;
          end;
        22:MAP.ActiveMapToolMode := 22;
      end;
    end;
  end;
end;

{ ADDRESS: MAIN 0x00022fa9 }
procedure ResetModeButtonStates;
var
  ButtonIndex: ShortInt;
begin
  for ButtonIndex := 0 to 23 do MAP.ModeButtonStates[ButtonIndex] := 0;
  MAP.ModeButtonStates[22] := 1;
end;

{ ADDRESS: MAIN 0x00022fce }
procedure WriteModeButtonStates(var StateFile: file);
begin
  {$I-}
  BlockWrite(StateFile, MAP.ModeButtonStates, SizeOf(MAP.ModeButtonStates));
  {$I+}
end;

{ ADDRESS: MAIN 0x00022fea }
procedure ReadModeButtonStates(var StateFile: file);
begin
  {$I-}
  BlockRead(StateFile, MAP.ModeButtonStates, SizeOf(MAP.ModeButtonStates));
  {$I+}
end;

{$ENDIF}
{$IFNDEF ENGLISH}
{ ADDRESS: MAIN 0x00023006 }
procedure ArmTimedEvent(EventIndex: Word; FirstNamePair, Unused2, EventData, Unused4: LongInt;
  PositionY, PositionX: Word);
type
  PPackedPosition = ^LongInt;
const
  ArmedStartThreshold = $3FFFC;
begin
  MAP.TimedEventTablePtr^[ShortInt(EventIndex)].StartThreshold := ArmedStartThreshold;
  MAP.TimedEventTablePtr^[ShortInt(EventIndex)].Data := EventData;
  MAP.TimedEventTablePtr^[ShortInt(EventIndex)].FirstNamePair := FirstNamePair;
  MAP.TimedEventTablePtr^[ShortInt(EventIndex)].PackedPosition := PPackedPosition(@PositionX)^;
end;

{ ADDRESS: MAIN 0x00023084 }
procedure AdvanceTimedEvents;
var
  Index: ShortInt;
  Position: MAP.TTimedEventWordPair;
begin
  Inc(MAP.EventClockStorage);
  for Index := 0 to MAP.TimedEventCount - 1 do
    if MAP.TimedEventTablePtr^[Index].ElapsedTicks = 0 then
    begin
      if (MAP.TimedEventTablePtr^[Index].FirstStartTick <= MAP.EventClockStorage) and
            (MAP.TimedEventTablePtr^[Index].LastStartTick >= MAP.EventClockStorage) then
        if DUMMY.RandomRollBelowThreshold(MAP.TimedEventTablePtr^[Index].StartThreshold) = True then
        begin
          MAP.TimedEventTablePtr^[Index].StartThreshold := 0;
          Position.Value := MAP.PackedViewportOrigin;
          case MAP.TimedEventTablePtr^[Index].Kind of
            0:
              begin
                MONITOR.QueueNewsMessage(MAP.TimedEventTablePtr^[Index].StartMessage.Lo,
                  MAP.TimedEventTablePtr^[Index].FirstNameIndex, 0, MAP.TimedEventTablePtr^[Index].Data,
                  0, Position.Value, False);
                AUKTION.ScheduleAuction(MAP.TimedEventTablePtr^[Index].StartMessage.Value,
                  MAP.TimedEventTablePtr^[Index].Data);
              end;
            1:
              begin
                MONITOR.QueueNewsMessage(MAP.TimedEventTablePtr^[Index].StartMessage.Lo,
                  MAP.TimedEventTablePtr^[Index].FirstNameIndex, 0, MAP.TimedEventTablePtr^[Index].Data,
                  0, Position.Value, False);
                MAP.TimedEventTablePtr^[Index].ElapsedTicks := 1;
              end;
            2:if GameFeatureFlags[5] <> 0 then
              begin
                MAP.TimedEventTablePtr^[Index].ElapsedTicks := 1;
                case MAP.TimedEventTablePtr^[Index].StartMessage.Lo of
                  MAP.NewsStormSurge:
                    begin
                      TerrainEventFlags.StormSurgeActive := 1;
                      SOUND.ApplyStormSurge;
                      SCHIRM.RedrawMainMap(@MAP.MainScreenFormPtr^);
                    end;
                  MAP.NewsEarthquake:
                    begin
                      TerrainEventFlags.EarthquakeActive := 1;
                      SOUND.BeginEarthquake;
                      MAP.AuctionDecisions.SavedMainWindowPosition.Left := TForm(MAP.MainScreenFormPtr).Left;
                      MAP.AuctionDecisions.SavedMainWindowPosition.Top := TForm(MAP.MainScreenFormPtr).Top;
                    end;
                  MAP.NewsOilSpill:
                    begin
                      TerrainEventFlags.OilSpillActive := 1;
                      SOUND.BeginOilSpill(Position);
                    end;
                end;
                MONITOR.QueueNewsMessage(MAP.TimedEventTablePtr^[Index].StartMessage.Lo,
                  MAP.TimedEventTablePtr^[Index].FirstNameIndex, 0, MAP.TimedEventTablePtr^[Index].Data,
                  0, Position.Value, False);
              end;
            3:
              begin
                Position := MAP.TimedEventTablePtr^[Index].Position;
                MONITOR.QueueNewsMessage(MAP.TimedEventTablePtr^[Index].StartMessage.Lo,
                  MAP.TimedEventTablePtr^[Index].FirstNameIndex, 0, MAP.TimedEventTablePtr^[Index].Data,
                  0, Position.Value, False);
                MAP.TimedEventTablePtr^[Index].ElapsedTicks := 1;
              end;
            4:
              begin
                MONITOR.QueueNewsMessage(MAP.TimedEventTablePtr^[Index].StartMessage.Lo,
                  MAP.TimedEventTablePtr^[Index].FirstNameIndex, 0, MAP.TimedEventTablePtr^[Index].Data,
                  0, Position.Value, False);
              end;
            5:
              begin
                Position := MAP.TimedEventTablePtr^[Index].Position;
                MONITOR.QueueNewsMessage(MAP.TimedEventTablePtr^[Index].StartMessage.Lo,
                  MAP.TimedEventTablePtr^[Index].FirstNameIndex, 0, MAP.TimedEventTablePtr^[Index].Data,
                  0, Position.Value, True);
                MAP.TimedEventTablePtr^[Index].ElapsedTicks := 1;
              end;
            6:
              begin
                MONITOR.QueueNewsMessage(MAP.TimedEventTablePtr^[Index].StartMessage.Lo, 0, 0, 0,
                  0, Position.Value, False);
                SOUND.DispatchBuildingChoiceForActor(MAP.TimedEventTablePtr^[Index].BuildingKind, 0);
              end;
          end;
        end;
    end
    else
    begin
      Inc(MAP.TimedEventTablePtr^[Index].ElapsedTicks);
      if MAP.TimedEventTablePtr^[Index].ElapsedTicks = MAP.TimedEventTablePtr^[Index].CompletionTick then
        case MAP.TimedEventTablePtr^[Index].Kind of
          1:
            begin
              MONITOR.QueueNewsMessage(MAP.TimedEventTablePtr^[Index].EndMessage.Lo, 0, 0, 0,
                0, MAP.PackedViewportOrigin, False);
              AUKTION.ScheduleAuction(MAP.TimedEventTablePtr^[Index].EndMessage.Value,
                MAP.TimedEventTablePtr^[Index].Data);
            end;
          2:if (TerrainEventFlags.StormSurgeActive <> 0) or
                    (TerrainEventFlags.EarthquakeActive <> 0) or
                    (TerrainEventFlags.OilSpillActive <> 0) then
            begin
              MONITOR.QueueNewsMessage(MAP.TimedEventTablePtr^[Index].EndMessage.Lo, 0, 0, 0,
                0, MAP.PackedViewportOrigin, False);
              case MAP.TimedEventTablePtr^[Index].StartMessage.Lo of
                MAP.NewsStormSurge:
                  begin
                    TerrainEventFlags.StormSurgeActive := 0;
                    SOUND.CreditStormSurgeCompensation;
                    SCHIRM.RedrawMainMap(@MAP.MainScreenFormPtr^);
                  end;
                MAP.NewsEarthquake:
                  begin
                    TerrainEventFlags.EarthquakeActive := 0;
                    SOUND.CreditEarthquakeCompensation;
                    TForm(MAP.MainScreenFormPtr).Left := MAP.AuctionDecisions.SavedMainWindowPosition.Left;
                    TForm(MAP.MainScreenFormPtr).Top := MAP.AuctionDecisions.SavedMainWindowPosition.Top;
                    TForm(MAP.MonitorFormPtr).Top := Integer(MAP.NewsWindowTop);
                    TForm(MAP.MonitorFormPtr).Left := Integer(MAP.NewsWindowLeft);
                  end;
                MAP.NewsOilSpill:
                  begin
                    TerrainEventFlags.OilSpillActive := 0;
                    SOUND.FinishOilSpill;
                  end;
              end;
            end;
          3:
            begin
              AUKTION.ScheduleAuction(MAP.TimedEventTablePtr^[Index].StartMessage.Value,
                MAP.TimedEventTablePtr^[Index].Data);
              MAP.TimedEventTablePtr^[Index].ElapsedTicks := 0;
            end;
          5:
            begin
              AUKTION.ScheduleAuction(MAP.TimedEventTablePtr^[Index].StartMessage.Value,
                MAP.TimedEventTablePtr^[Index].Data);
              MAP.TimedEventTablePtr^[Index].ElapsedTicks := 0;
            end;
        end;
    end;
end;

{ ADDRESS: MAIN 0x000236f8 }
procedure LoadTimedEventsFromFile;
const
  EventTextFieldWidth = 10;
var
  EventFile: Text;
  EventIndex: ShortInt;
  RowText: string;
begin
  {$I-}
  AssignFile(EventFile, FilePath);
  Reset(EventFile);
  for EventIndex := 0 to MAP.TimedEventCount - 1 do
  begin
    if not Eof(EventFile) then
      ReadLn(EventFile, RowText)
    else
      Halt(0);
    MAP.TimedEventTablePtr^[EventIndex].StartThreshold := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].FirstStartTick := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].LastStartTick := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].ElapsedTicks := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].CompletionTick := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].Data := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].StartMessage.Value := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].EndMessage.Value := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].UnresolvedMessage.Value := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].Values[9] := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].Values[10] := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].FirstNamePair := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
  end;
  CloseFile(EventFile);
  {$I+}
end;

{ ADDRESS: MAIN 0x00023ab4 }
procedure AllocateAndLoadTimedEvents;
const
  EventTextFieldWidth = 10;
  TimedEventTableBytes = SizeOf(MAP.TTimedEventRows);
var
  EventFile: Text;
  EventIndex: ShortInt;
  RowText: string;
begin
  {$I-}
  MAP.EventClockStorage := 0;
  GetMem(MAP.TimedEventTablePtr, TimedEventTableBytes);
  AssignFile(EventFile, MAP.GameDataDirectory+'ereignis.dat');
  Reset(EventFile);
  for EventIndex := 0 to MAP.TimedEventCount - 1 do
  begin
    if not Eof(EventFile) then
      ReadLn(EventFile, RowText)
    else
      Halt(0);
    MAP.TimedEventTablePtr^[EventIndex].StartThreshold := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].FirstStartTick := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].LastStartTick := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].ElapsedTicks := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].CompletionTick := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].Data := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].StartMessage.Value := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].EndMessage.Value := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].UnresolvedMessage.Value := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].Values[9] := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].Values[10] := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
    MAP.TimedEventTablePtr^[EventIndex].FirstNamePair := StrToInt(Copy(RowText, 1, EventTextFieldWidth));
    Delete(RowText, 1, EventTextFieldWidth);
  end;
  CloseFile(EventFile);
  {$I+}
end;

{ ADDRESS: MAIN 0x00023e75 }
procedure FreeTimedEventsTable;
const
  TimedEventTableBytes = SizeOf(MAP.TTimedEventRows);
begin
  FreeMem(MAP.TimedEventTablePtr, TimedEventTableBytes);
end;

{ ADDRESS: MAIN 0x00023e8a }
procedure ReadTimedEventsState(var StateFile: file);
const
  TimedEventTableBytes = SizeOf(MAP.TTimedEventRows);
begin
  {$I-}
  BlockRead(StateFile, MAP.TimedEventTablePtr^, TimedEventTableBytes);
  BlockRead(StateFile, MAP.EventClockStorage, SizeOf(MAP.EventClockStorage));
  BlockRead(StateFile, MAP.AuctionDecisions.UnresolvedTimedEventWord, SizeOf(MAP.AuctionDecisions.UnresolvedTimedEventWord));
  BlockRead(StateFile, MAP.AuctionDecisions.SavedMainWindowPosition, SizeOf(MAP.AuctionDecisions.SavedMainWindowPosition));
  {$I+}
end;

{ ADDRESS: MAIN 0x00023ee7 }
procedure WriteTimedEventsState(var StateFile: file);
const
  TimedEventTableBytes = SizeOf(MAP.TTimedEventRows);
begin
  {$I-}
  BlockWrite(StateFile, MAP.TimedEventTablePtr^, TimedEventTableBytes);
  BlockWrite(StateFile, MAP.EventClockStorage, SizeOf(MAP.EventClockStorage));
  BlockWrite(StateFile, MAP.AuctionDecisions.UnresolvedTimedEventWord, SizeOf(MAP.AuctionDecisions.UnresolvedTimedEventWord));
  BlockWrite(StateFile, MAP.AuctionDecisions.SavedMainWindowPosition, SizeOf(MAP.AuctionDecisions.SavedMainWindowPosition));
  {$I+}
end;
{$ENDIF}
end.
