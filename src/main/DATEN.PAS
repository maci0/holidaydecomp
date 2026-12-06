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
  TileDistanceNotFound = $FFFF;
type
  TCommonMenuCaptions = array[0..CommonMenuCaptionCount - 1] of string;
  PCommonMenuCaptions = ^TCommonMenuCaptions;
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
    LowTerrainDamageActive, RandomTileDamageActive, Kind43To45AreaEffectActive: Byte;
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
    procedure Draw(C:Pointer);virtual;
  end;
  TToggleCallbacks = object(UIBASE.TBitmapToggle)
    procedure Draw(C:Pointer);virtual;
    procedure OnStateChange;virtual;
  end;
  TAlternateToggleCallbacks = object(UIBASE.TBitmapToggle)
    procedure Draw(C:Pointer);virtual;
    procedure OnStateChange;virtual;
  end;
  TTextInputCallbacks = object(UIBASE.TTextInput)
    procedure Draw(C:Pointer);virtual;
  end;
  TListCallbacks = object(UIBASE.TBitmapList)
    procedure Draw(C:Pointer);virtual;
    procedure OnSelectionChange;virtual;
  end;
  TExtendedToggleCallbacks = object(UIBASE.TExtendedBitmapToggle)
    procedure Draw(C:Pointer);virtual;
    procedure OnStateChange;virtual;
  end;
{$IFDEF ENGLISH}
  { Scenario selectors use the native narrow caption inset; no fields added. }
  TScenarioToggleCallbacks = object(UIBASE.TExtendedBitmapToggle)
    procedure Draw(C:Pointer);virtual;
    procedure OnStateChange;virtual;
  end;
{$ENDIF}
  TSliderCallbacks = object(UIBASE.TBitmapSlider)
    procedure OnArrowPress;virtual;
    procedure OnRelease;virtual;
    procedure OnPageStep;virtual;
  end;
  TButtonCallbacks = object(UIBASE.TBitmapButton)
    procedure Draw(C:Pointer);virtual;
    function HandleMouseDown(PointerX,PointerY:Word;C:Pointer):Boolean;virtual;
    function HandleMouseUp(PointerX,PointerY:Word;C:Pointer):Boolean;virtual;
  end;
  TRegionStatisticsRow = packed record
    Pair: LongInt;
    Cells: array[0..9] of LongInt;
  end;
  TRegionStatistics = packed record
    Head: LongInt;
    Mid: array[0..9] of LongInt;
    Rows: array[0..2] of TRegionStatisticsRow;
    Tail: array[3..9] of LongInt;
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
procedure WriteEconomyAndWindowStates(var StateFile:file);
{$ENDIF}
{$IFNDEF ENGLISH}
procedure ReadEconomyAndWindowStates(var StateFile:file);
{$ENDIF}
{$IFNDEF ENGLISH}
procedure ResetSessionFlags;
{$ENDIF}
function ComputePlayerRatingScore(ReservedInput: Word): LongInt;
procedure SetTileKind12(X, Y: Word);
procedure SetTileKind36(X, Y: Word; UnusedOwner: Byte);
procedure ClearMiddleTileAtPosition(Position: LongInt);
procedure UpdateRandomType12Tiles;
procedure PurchaseItem(Item: Pointer; Actor: Byte);
procedure PayForConstructionSpeedup(ConstructionItem: Pointer; Actor: Byte);
function StepPriceUp(N: LongInt;Kind: Byte): LongInt;
function StepPriceDown(Price: LongInt): LongInt;
function StepFeeUp(N: LongInt): LongInt;
function StepFeeDown(N: LongInt): LongInt;
function FindClearRegionTileDistance(MaxRadius, Top, Left, Bottom, Right: SmallInt; FoundRow, FoundColumn: PWordValue): Word;
function FindClearType2TileDistance(MaxRadius, Top, Left, Bottom, Right: SmallInt; FoundRow, FoundColumn: PWordValue): Word;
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

{$IFNDEF ENGLISH}
{$F-}
{ ADDRESS: MAIN 0x0002000e }
procedure LoadEconomyModelData;
type
 PByteValue=^Byte;
 TGrid=array[0..9,0..9]of Integer;
 PGrid=^TGrid;
var F:Text;C:Char;I,J:Integer;K:ShortInt;
begin
 {$I-}
 AssignFile(F,MAP.GameDataDirectory+'MoDatyp.dat');
 Reset(F);
 ReadLn(F);
 ReadLn(F,C);
 case C of
  'E':MAP.LocaleMode:=2;
  'A':MAP.LocaleMode:=1;
  'F':MAP.LocaleMode:=3;
 else MAP.LocaleMode:=0;
 end;
 ReadLn(F);
 ReadLn(F,MAP.CoarseMapEffectExtent);
 ReadLn(F);
 ReadLn(F,PByteValue(@MAP.StructureOverviewPadding)^);
 ReadLn(F);
 ReadLn(F,MAP.FinanceTerms.RepairCostFactor);
 ReadLn(F);
 ReadLn(F,MAP.FinanceTerms.CompanyChargeMultiplier);
 ReadLn(F);
 ReadLn(F,MAP.FinanceTerms.AILoanStep);
 ReadLn(F);
 ReadLn(F,MAP.FinanceTerms.LoanLimit);
 ReadLn(F);
 ReadLn(F,MAP.FinanceTerms.LoanChargeFactor);
 ReadLn(F);
 ReadLn(F,MAP.FinanceTerms.InitialFunds);
 ReadLn(F);
 ReadLn(F,MAP.TerrainRaiseToOneCost);
 ReadLn(F);
 ReadLn(F,MAP.TerrainRaiseAboveOneCost);
 ReadLn(F);
 ReadLn(F,MAP.TerrainLowerToZeroCost);
 ReadLn(F);
 ReadLn(F,MAP.TerrainLowerAboveZeroCost);
 ReadLn(F);
 ReadLn(F,MAP.ConstructionCosts.DemolitionPerTile);
 ReadLn(F);
 ReadLn(F,MAP.ConstructionCosts.LinePlacementPerTile);
 ReadLn(F);
 ReadLn(F,MAP.TerrainEditKind12RemovalCost);
 ReadLn(F);
 ReadLn(F,MAP.EconomyStatistics.UnevenGroundCost);
 ReadLn(F);
 ReadLn(F,MAP.EconomyStatistics.FixedCharge);
 ReadLn(F);
 ReadLn(F,MAP.EconomyStatistics.StatisticsDivisor);
 ReadLn(F);
 for I:=0 to 9 do
 begin
  for J:=0 to 9 do Read(F,PGrid(MAP.EconomyStatistics.StatisticsMatrix)^[I,J]);
  ReadLn(F);
 end;
 ReadLn(F);
 ReadLn(F,MAP.EconomyModelState.RoadConnectionDivisor);
 ReadLn(F);
 for I:=-1 to 4 do Read(F,MAP.EconomyModelState.RoadConnectionConversions[I]);
 ReadLn(F);
 ReadLn(F);
 for K:=0 to 2 do Read(F,MAP.EconomyModelState.DecayProbabilities[K]);
 ReadLn(F);
 CloseFile(F);
 {$I+}
end;
{$F+}

{ ADDRESS: MAIN 0x00020414 }
procedure LoadEconomyLabelsAndPlayerNames;
type
 TSessionPath=string[144];PSessionPath=^TSessionPath;
 TSessionNames=array[0..0]of string[20];PSessionNames=^TSessionNames;
 PPointerSlot=^Pointer;
var F:Text;I,N:Integer;Names:array[0..50]of string[12];Line:string;J,Step:Integer;
begin
 {$I-}
 AssignFile(F,PSessionPath(@MAP.TextFilesDirectory)^+'MoDatyp.txt');
 Reset(F);
 ReadLn(F);
 for I:=0 to 7 do
  ReadLn(F,PSessionNames(MAP.WindowUiState.AdvertisingCaptionsPtr)^[I]);
 ReadLn(F);
 for I:=0 to 5 do
  ReadLn(F,PSessionNames(MAP.WindowUiState.RenovationCaptionsPtr)^[I]);
 CloseFile(F);
 AssignFile(F,PSessionPath(@MAP.TextFilesDirectory)^+'Namen.txt');
 Reset(F);
 ReadLn(F,Line);
 TileOwnerDisplayNames[0]:=Line;
 ReadLn(F,Line);
 TileOwnerDisplayNames[1]:=Line;
 I:=0;
 repeat
  ReadLn(F,Line);
  Names[I]:=Line;
  Inc(I);
 until Line='';
 N:=I-1;
 CloseFile(F);
 Step:=PlayerNameSelectionStrides[Random(10)];
 I:=Random(N);
 for J:=2 to 8 do
 begin
  TileOwnerDisplayNames[J]:=Names[I];
  I:=(I+Step)mod N;
 end;
 for I:=0 to 7 do PlayerNames[I]:=TileOwnerDisplayNames[I+1];
 {$I+}
end;

{ ADDRESS: MAIN 0x0002064a }
procedure InitializeEconomyAndWindowTable;
type
 PPointerSlot=^Pointer;
 TStatisticsMatrix = array[0..9, 0..9] of SmallInt;
 TAdvertisingCaptions = array[0..7] of String[20];
 TRenovationCaptions = array[0..5] of String[20];
begin
 GetMem(MAP.EconomyStatistics.StatisticsMatrix,SizeOf(TStatisticsMatrix));
 GetMem(MAP.WindowUiState.AdvertisingCaptionsPtr,SizeOf(TAdvertisingCaptions));
 GetMem(MAP.WindowUiState.RenovationCaptionsPtr,SizeOf(TRenovationCaptions));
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
type
  PPointerSlot = ^Pointer;
  TStatisticsMatrix = array[0..9, 0..9] of SmallInt;
  TAdvertisingCaptions = array[0..7] of String[20];
  TRenovationCaptions = array[0..5] of String[20];
begin
  FreeMem(MAP.EconomyStatistics.StatisticsMatrix, SizeOf(TStatisticsMatrix));
  FreeMem(MAP.WindowUiState.AdvertisingCaptionsPtr, SizeOf(TAdvertisingCaptions));
  FreeMem(MAP.WindowUiState.RenovationCaptionsPtr, SizeOf(TRenovationCaptions));
end;

{$F-}
{ ADDRESS: MAIN 0x00020799 }
procedure WriteWindowStates(var StateFile:file);
type TWindowStateView=packed record
 Pad:array[0..29]of Byte;
 Left,Top,Width,Height:Integer;
 Pad26:array[0..2]of Byte;
 Visible,Enabled:Byte;
 end;PWindowStateView=^TWindowStateView;
 TWindowStateTable=array[0..16]of PWindowStateView;PWindowStateTable=^TWindowStateTable;
var WindowIndex:ShortInt;GeometryValue:Integer;SavedFlag:Byte;
begin
 for WindowIndex:=0 to 16 do
  if WindowIndex<>2 then
  begin
   with PWindowStateTable(@MAP.WindowUiState.References)^[WindowIndex]^ do
   begin
   GeometryValue:=0;SavedFlag:=0;
   if(WindowIndex<>11)and(WindowIndex<>10)then GeometryValue:=Top;
   {$I-} BlockWrite(StateFile,GeometryValue,2); {$I+}
   if(WindowIndex<>11)and(WindowIndex<>10)then GeometryValue:=Left;
   {$I-} BlockWrite(StateFile,GeometryValue,2); {$I+}
   if(WindowIndex<>11)and(WindowIndex<>10)then GeometryValue:=Width;
   {$I-} BlockWrite(StateFile,GeometryValue,2); {$I+}
   if(WindowIndex<>11)and(WindowIndex<>10)then GeometryValue:=Height;
   {$I-} BlockWrite(StateFile,GeometryValue,2); {$I+}
   if(WindowIndex<>11)and(WindowIndex<>10)then SavedFlag:=Visible;
   {$I-} BlockWrite(StateFile,SavedFlag,1); {$I+}
   if(WindowIndex<>11)and(WindowIndex<>10)then SavedFlag:=Enabled;
   {$I-} BlockWrite(StateFile,SavedFlag,1); {$I+}
   end;
  end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000208d7 }
procedure RestoreWindowStates(var StateFile:file);
type
 TStateWindows=array[0..16]of TForm;PStateWindows=^TStateWindows;
 PWindowPointer=^Pointer;
var WindowIndex:ShortInt;SavedFlag:Byte;GeometryValue:Integer;UnusedSlot:Pointer;
begin
 for WindowIndex:=0 to 16 do
  if WindowIndex<>2 then
  begin
   with PStateWindows(@MAP.WindowUiState.References)^[WindowIndex] do
   begin
   {$I-} BlockRead(StateFile,GeometryValue,2); {$I+}
   if not(WindowIndex in WindowGeometryRestoreExclusions) then Top:=GeometryValue;
   {$I-} BlockRead(StateFile,GeometryValue,2); {$I+}
   if not(WindowIndex in WindowGeometryRestoreExclusions) then Left:=GeometryValue;
   {$I-} BlockRead(StateFile,GeometryValue,2); {$I+}
   if not(WindowIndex in WindowGeometryRestoreExclusions) then Width:=GeometryValue;
   {$I-} BlockRead(StateFile,GeometryValue,2); {$I+}
   if not(WindowIndex in WindowGeometryRestoreExclusions) then Height:=GeometryValue;
   if(WindowIndex<>11)and(WindowIndex<>10)then
   begin
    Top:=GFX.MinInt32(LongInt(Top),LongInt(Integer(MAP.DisplayHeight))-
      GFX.MaxInt32(LongInt(Height),16));
    Left:=GFX.MinInt32(LongInt(Left),LongInt(Integer(MAP.DisplayWidth)-Width));
   end;
   {$I-} BlockRead(StateFile,SavedFlag,1); {$I+}
   if(WindowIndex<>11)and(WindowIndex<>10)then
    if(SavedFlag<>0)and(WindowIndex<>2)and(WindowIndex<>9)and(WindowIndex<>15)then Show
    else if WindowIndex=15 then
    begin
     if Visible then
     begin
      UBERMENU.HideMenu(@Byte(PWindowPointer(@MAP.MenuWindowOffset)^^));
      UBERMENU.ReleaseMenuResources(@Byte(PWindowPointer(@MAP.MenuWindowOffset)^^));
     end;
    end
    else if WindowIndex=9 then
     if Visible then MONITOR.CloseNewsMonitor;
   {$I-} BlockRead(StateFile,SavedFlag,1); {$I+}
   if(WindowIndex<>11)and(WindowIndex<>10)then Enabled:=Boolean(SavedFlag);
   end;
  end;
end;
{$F+}

{ ADDRESS: MAIN 0x00020b02 }
procedure WriteEconomyAndWindowStates(var StateFile:file);
type
 PPointerSlot=^Pointer;
 TStatisticsMatrix=array[0..9,0..9]of SmallInt;
 TConstructionActorValues=array[2..8,0..12]of LongInt;
begin
 {$I-}
 BlockWrite(StateFile,PlayerRatingPenaltyFlag,1);
 BlockWrite(StateFile,DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex],1);
 BlockWrite(StateFile,DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex],1);
 BlockWrite(StateFile,UnresolvedEconomySaveBytes,8);
 BlockWrite(StateFile,MAP.CoarseMapEffectExtent,1);
 BlockWrite(StateFile,MAP.StructureOverviewPadding,1);
 BlockWrite(StateFile,MAP.FinanceTerms.RepairCostFactor,4);
 BlockWrite(StateFile,MAP.FinanceTerms.CompanyChargeMultiplier,4);
 BlockWrite(StateFile,MAP.FinanceTerms.AILoanStep,4);
 BlockWrite(StateFile,MAP.FinanceTerms.LoanLimit,4);
 BlockWrite(StateFile,MAP.FinanceTerms.LoanChargeFactor,4);
 BlockWrite(StateFile,MAP.FinanceTerms.InitialFunds,4);
 BlockWrite(StateFile,MAP.TerrainRaiseToOneCost,4);
 BlockWrite(StateFile,MAP.TerrainRaiseAboveOneCost,4);
 BlockWrite(StateFile,MAP.TerrainLowerToZeroCost,4);
 BlockWrite(StateFile,MAP.TerrainLowerAboveZeroCost,4);
 BlockWrite(StateFile,MAP.ConstructionCosts.DemolitionPerTile,4);
 BlockWrite(StateFile,MAP.TerrainEditKind12RemovalCost,4);
 BlockWrite(StateFile,MAP.EconomyStatistics.UnevenGroundCost,4);
 BlockWrite(StateFile,MAP.EconomyStatistics.FixedCharge,4);
 BlockWrite(StateFile,MAP.EconomyStatistics.StatisticsDivisor,4);
 BlockWrite(StateFile,MAP.EconomyStatistics.StatisticsMatrix^,SizeOf(TStatisticsMatrix));
 BlockWrite(StateFile,MAP.EconomyModelState.RoadConnectionDivisor,1);
 BlockWrite(StateFile,MAP.EconomyModelState.RoadConnectionConversions,6);
 BlockWrite(StateFile,MAP.EconomyModelState.DecayProbabilities,3);
 BlockWrite(StateFile,PPointerSlot(@MAP.AICategoryCosts.Table)^^,SizeOf(TConstructionActorValues));
 BlockWrite(StateFile,MAP.WindowUiStateStorage,SizeOf(MAP.WindowUiState.EnabledStates));
 {$I+}
 WriteWindowStates(StateFile);
end;

{ ADDRESS: MAIN 0x00020d4c }
procedure ReadEconomyAndWindowStates(var StateFile:file);
type
 PPointerSlot=^Pointer;
 TStatisticsMatrix=array[0..9,0..9]of SmallInt;
 TConstructionActorValues=array[2..8,0..12]of LongInt;
begin
 {$I-}
 BlockRead(StateFile,PlayerRatingPenaltyFlag,1);
 BlockRead(StateFile,DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex],1);
 BlockRead(StateFile,DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex],1);
 BlockRead(StateFile,UnresolvedEconomySaveBytes,8);
 BlockRead(StateFile,MAP.CoarseMapEffectExtent,1);
 BlockRead(StateFile,MAP.StructureOverviewPadding,1);
 BlockRead(StateFile,MAP.FinanceTerms.RepairCostFactor,4);
 BlockRead(StateFile,MAP.FinanceTerms.CompanyChargeMultiplier,4);
 BlockRead(StateFile,MAP.FinanceTerms.AILoanStep,4);
 BlockRead(StateFile,MAP.FinanceTerms.LoanLimit,4);
 BlockRead(StateFile,MAP.FinanceTerms.LoanChargeFactor,4);
 BlockRead(StateFile,MAP.FinanceTerms.InitialFunds,4);
 BlockRead(StateFile,MAP.TerrainRaiseToOneCost,4);
 BlockRead(StateFile,MAP.TerrainRaiseAboveOneCost,4);
 BlockRead(StateFile,MAP.TerrainLowerToZeroCost,4);
 BlockRead(StateFile,MAP.TerrainLowerAboveZeroCost,4);
 BlockRead(StateFile,MAP.ConstructionCosts.DemolitionPerTile,4);
 BlockRead(StateFile,MAP.TerrainEditKind12RemovalCost,4);
 BlockRead(StateFile,MAP.EconomyStatistics.UnevenGroundCost,4);
 BlockRead(StateFile,MAP.EconomyStatistics.FixedCharge,4);
 BlockRead(StateFile,MAP.EconomyStatistics.StatisticsDivisor,4);
 BlockRead(StateFile,MAP.EconomyStatistics.StatisticsMatrix^,SizeOf(TStatisticsMatrix));
 BlockRead(StateFile,MAP.EconomyModelState.RoadConnectionDivisor,1);
 BlockRead(StateFile,MAP.EconomyModelState.RoadConnectionConversions,6);
 BlockRead(StateFile,MAP.EconomyModelState.DecayProbabilities,3);
 BlockRead(StateFile,PPointerSlot(@MAP.AICategoryCosts.Table)^^,SizeOf(TConstructionActorValues));
 BlockRead(StateFile,MAP.WindowUiStateStorage,SizeOf(MAP.WindowUiState.EnabledStates));
 {$I+}
 RestoreWindowStates(StateFile);
end;

{ ADDRESS: MAIN 0x00020f96 }
procedure ResetSessionFlags;
begin
  UnresolvedEconomySaveBytes[0] := 0;
  PlayerRatingPenaltyFlag := 0;
  MapOrientationSetFlag := 0;
end;

{$ENDIF}
{ ADDRESS: MAIN 0x00020faa }
function ComputePlayerRatingScore(ReservedInput: Word): LongInt;
type
 TSessionMoney=GELDMENU.TFinanceWindowStateView;
 PSessionMoney=^TSessionMoney;
 TRatingStatusView=packed record Pad:array[0..47]of Byte;Value:Byte;end;
 PRatingStatusView=^TRatingStatusView;
var Score:LongInt;
begin
 Score:=GFX.MinInt32(100,GFX.MaxInt32(0,
   (GFX.MinInt32(100,GFX.MaxInt32(0,LongInt(PRatingStatusView(MAP.ActorStatusPtr)^.Value)))+
    GFX.MinInt32(100,GFX.MaxInt32(0,
      GELDMENU.SumRecentFinanceHistory(1,PSessionMoney(MAP.FinanceMenuFormPtr)^) div 1800))+
    GFX.MinInt32(100,GFX.MaxInt32(0,ABRECHNE.ComputeActorNetWorth(1) div 90000)))div 3));
 if PlayerRatingPenaltyFlag<>0 then
  Score:=GFX.MaxInt32(Score div 2,GFX.MaxInt32(0,Score-10));
 case EconomyDifficulty of
  0:Score:=GFX.MaxInt32(Score div 2,GFX.MaxInt32(0,Score-20));
  1:Score:=GFX.MaxInt32(Score div 2,GFX.MaxInt32(0,Score-10));
 end;
 ComputePlayerRatingScore:=Score;
end;

{ ADDRESS: MAIN 0x00021129 }
procedure SetTileKind12;
type
 TRegionCounterView=packed record Pad:array[0..851]of Byte;Count:Word;end;
 PRegionCounterView=^TRegionCounterView;
 TTileScaleView=packed record Pad:array[0..203]of Byte;Scale:Word;end;
 PTileScaleView=^TTileScaleView;
var Region:Pointer;
begin
 Region:=SCHLUSS.FindRegionById(GFX.GetRegionIdAtCell(Y,X));
 Inc(PRegionCounterView(Region)^.Count);
 MAP.StructureTileKindMap^[Y,X]:=12;
 GFX.ApplyTileCoarseMapEffect(Y,X,12,0);
 MAP.TileVisualVariantMap^[Y,X]:=
  MAP.TileVisualVariantMap^[Y,X]*PTileScaleView(MAP.TileRenderDefinitionsPtr)^.Scale+8;
 DARSTELL.RedrawMapRect(Y,X,1,1);
 UEMAP2.RefreshOverviewChangedArea(Y,X,1,1,@MAP.OverviewMapFormPtr^);
end;

{ ADDRESS: MAIN 0x000211cd }
procedure SetTileKind36;
type
  TKind36VariantsView = packed record
    Pad: array[0..575] of Byte;
    VariantCount: Word;
  end;
  PKind36VariantsView = ^TKind36VariantsView;
begin
  MAP.StructureTileKindMap^[Y, X] := 36;
  MAP.TileVisualVariantMap^[Y, X] := Random(PKind36VariantsView(MAP.TileRenderDefinitionsPtr)
    ^.VariantCount);
  DARSTELL.RedrawMapRect(Y, X, 1, 1);
  UEMAP2.RefreshOverviewChangedArea(Y, X, 1, 1, @MAP.OverviewMapFormPtr^);
end;

{ ADDRESS: MAIN 0x0002122f }
procedure ClearMiddleTileAtPosition;
type TSessionInput = packed record Lo, Hi: Word; end;
var XY: TSessionInput absolute Position;
begin
  MAP.StructureTileKindMap^[XY.Lo, XY.Hi] := 255;
  MAP.TileVisualVariantMap^[XY.Lo, XY.Hi] := Random(1);
  MAP.TileOwnerIdMap^[XY.Lo, XY.Hi] := 0;
  DARSTELL.RedrawMapRect(XY.Lo, XY.Hi, 1, 1);
  UEMAP2.RefreshOverviewPlacementArea(XY.Lo, XY.Hi, 1, 1, @MAP.OverviewMapFormPtr^);
end;

{ ADDRESS: MAIN 0x0002129e }
procedure UpdateRandomType12Tiles;
type
 TSessionScale=packed record Pad:array[0..203]of Byte;Scale:Integer;end;
 PSessionScale=^TSessionScale;
 TSignedMapPoint=packed record X,Y:Integer;end;
var Row,Col,I:Integer;P:TSignedMapPoint;
begin
 for I:=1 to 30 do
 begin
  Row:=Random(250);
  Col:=Random(250);
  if MAP.StructureTileKindMap^[Row,Col]=12 then
  begin
   case Integer(MAP.TileVisualVariantMap^[Row,Col]) mod PSessionScale(MAP.TileRenderDefinitionsPtr)
     ^.Scale of
    8:Inc(MAP.TileVisualVariantMap^[Row,Col]);
    9:MAP.TileVisualVariantMap^[Row,Col]:=MAP.TileVisualVariantMap^[Row,Col]-9+Random(8);
   else
    if Random(100)<60 then
    begin
     MAP.TileVisualVariantMap^[Row,Col]:=Integer(MAP.TileVisualVariantMap^[Row,Col]) div PSessionScale(
       MAP.TileRenderDefinitionsPtr)^.Scale;
     MAP.StructureTileKindMap^[Row,Col]:=255;
     GFX.ApplyTileCoarseMapEffectAndRedraw(Row,Col,12,1);
    end;
   end;
   DARSTELL.RedrawMapRect(Row,Col,1,1);
  end
  else if MAP.StructureTileKindMap^[Row,Col]=255 then
   if MAP.TerrainBaseKindMap^[Row,Col] in CoarseEffectTerrainKinds then
    if Random(100)<30 then
    begin
     P.X:=Row;P.Y:=Col;
     SetTileKind12(P.Y,P.X);
    end;
 end;
end;

{ ADDRESS: MAIN 0x00021432 }
procedure TButtonCallbacks.Draw;
type
 TCaptionControlView=packed record
  Top,Left,Width,Height:Integer;
  Pad:array[0..2]of Byte;
  Pressed:Byte;
  NormalBitmap,PressedBitmap:Pointer;
  Text:string;
  FontIndex:Word;
 end;
var R:TCaptionControlView absolute Self;
begin
 inherited Draw(C);
 if R.Pressed<>0 then
  GFX.DrawBitmapText(C,R.FontIndex,R.Left+1,
       (R.Height-14) div 2+R.Top+1,
       R.Width,0,1,R.Text)
 else
  GFX.DrawBitmapText(C,R.FontIndex,R.Left,
       (R.Height-14) div 2+R.Top,
       R.Width,0,1,R.Text);
end;

{ ADDRESS: MAIN 0x000214c1 }
function TButtonCallbacks.HandleMouseDown;
begin
 if inherited HandleMouseDown(PointerX,PointerY,C)then
 begin

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
  HandleMouseDown:=True;
 end
 else HandleMouseDown:=False;
end;

{ ADDRESS: MAIN 0x000214f7 }
function TButtonCallbacks.HandleMouseUp;
begin
 if inherited HandleMouseUp(PointerX,PointerY,C)then
 begin

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
  HandleMouseUp:=True;
 end
 else HandleMouseUp:=False;
end;

{ ADDRESS: MAIN 0x0002152d }
procedure TLabelCallbacks.Draw;
type
 TCaptionControlView=packed record
  Top,Left,Width,Height:Integer;
  Pad:array[0..2]of Byte;
  Text:string;
  TextAlignment,FontIndex:Word;
 end;
var R:TCaptionControlView absolute Self;
begin
 inherited Draw(C);
 GFX.DrawBitmapText(C,R.FontIndex,R.Left,R.Top+2,
      R.Width,0,R.TextAlignment,R.Text);
end;

{ ADDRESS: MAIN 0x00021572 }
procedure TToggleCallbacks.Draw;
type
 TCaptionControlView=packed record
  Top,Left,Width,Height:Integer;
  Pad:array[0..2]of Byte;
  Text:string;
  TextAlignment,FontIndex:Word;
  Selected:Byte;
  NormalBitmap,SelectedBitmap:Pointer;
  SelectedFontIndex:Word;
 end;
var R:TCaptionControlView absolute Self;
begin
 inherited Draw(C);
 GFX.DrawBitmapText(C,R.FontIndex,R.Left+R.Height+16,
      (R.Height-12) div 2+R.Top,
      R.Width-R.Height-3,0,R.TextAlignment,R.Text);
end;

{ ADDRESS: MAIN 0x000215d2 }
procedure TToggleCallbacks.OnStateChange;
begin
  inherited OnStateChange;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(9);
end;

{ ADDRESS: ENGLISH 0x00022446 }
{ ADDRESS: MAIN 0x000215ea }
procedure TExtendedToggleCallbacks.Draw;
type
 TCaptionControlView=packed record
  Top,Left,Width,Height:Integer;
  Pad:array[0..2]of Byte;
  Text:string;
  TextAlignment,FontIndex:Word;
  Selected:Byte;
  NormalBitmap,SelectedBitmap:Pointer;
  SelectedFontIndex:Word;
 end;
var R:TCaptionControlView absolute Self;
begin
 inherited Draw(C);
 if R.Selected<>0 then
 GFX.DrawBitmapText(C,R.SelectedFontIndex,R.Left+R.Height+16,
      (R.Height-12) div 2+R.Top,
      R.Width-R.Height-3,0,R.TextAlignment,R.Text)
 else
 GFX.DrawBitmapText(C,R.FontIndex,R.Left+R.Height+16,
      (R.Height-12) div 2+R.Top,
      R.Width-R.Height-3,0,R.TextAlignment,R.Text);
end;

{ ADDRESS: ENGLISH 0x000224f9 }
{ ADDRESS: MAIN 0x0002169d }
procedure TExtendedToggleCallbacks.OnStateChange;
begin
  inherited OnStateChange;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(9);
end;

{$IFDEF ENGLISH}
{ ADDRESS: ENGLISH 0x00022511 }
procedure TScenarioToggleCallbacks.Draw;
type
 TCaptionControlView=packed record
  Top,Left,Width,Height:Integer;
  Pad:array[0..2]of Byte;
  Text:string;
  TextAlignment,FontIndex:Word;
  Selected:Byte;
  NormalBitmap,SelectedBitmap:Pointer;
  SelectedFontIndex:Word;
 end;
var R:TCaptionControlView absolute Self;
begin
 inherited Draw(C);
 if R.Selected<>0 then
 GFX.DrawBitmapText(C,R.SelectedFontIndex,R.Left+R.Height+5,
      (R.Height-12) div 2+R.Top,
      R.Width-R.Height-3,0,R.TextAlignment,R.Text)
 else
 GFX.DrawBitmapText(C,R.FontIndex,R.Left+R.Height+5,
      (R.Height-12) div 2+R.Top,
      R.Width-R.Height-3,0,R.TextAlignment,R.Text);
end;
{$ENDIF}

{$IFDEF ENGLISH}
{ ADDRESS: ENGLISH 0x000225c4 }
procedure TScenarioToggleCallbacks.OnStateChange;
begin
  inherited OnStateChange;

WAVEFX.PlaySoundEffect
(9);
end;
{$ENDIF}

{ ADDRESS: MAIN 0x000216b5 }
procedure TAlternateToggleCallbacks.Draw;
type
 TCaptionControlView=packed record
  Top,Left,Width,Height:Integer;
  Pad:array[0..2]of Byte;
  Text:string;
  TextAlignment,FontIndex:Word;
  Selected:Byte;
  NormalBitmap,SelectedBitmap:Pointer;
  SelectedFontIndex:Word;
 end;
var R:TCaptionControlView absolute Self;
begin
 inherited Draw(C);
 GFX.DrawBitmapText(C,R.FontIndex,R.Left+R.Height+16,
      (R.Height-12) div 2+R.Top,
      R.Width-R.Height-3,0,R.TextAlignment,R.Text);
end;

{ ADDRESS: MAIN 0x00021715 }
procedure TAlternateToggleCallbacks.OnStateChange;
begin
  inherited OnStateChange;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(9);
end;

{ ADDRESS: MAIN 0x0002172f }
procedure TTextInputCallbacks.Draw;
type
 TCaptionControlView=packed record
  Top,Left,Width,Height:Integer;
  Pad:array[0..2]of Byte;
  InactiveFontIndex,ActiveFontIndex:Word;
  Focused,UnknownStateByte:Byte;
  Text:string;
  Cursor:Byte;
 end;
var R:TCaptionControlView absolute Self;S:string;
begin
 inherited Draw(C);
 if R.Focused<>0 then
 begin
  S:=R.Text;
  Insert('|',S,R.Cursor+1);
  GFX.DrawBitmapText(C,R.ActiveFontIndex,R.Left,
    (R.Height-12)div 2+R.Top,R.Width,0,1,S);
 end
 else
  GFX.DrawBitmapText(C,R.InactiveFontIndex,R.Left,
    (R.Height-12)div 2+R.Top,R.Width,0,1,R.Text);
end;

{ ADDRESS: MAIN 0x000217f0 }
procedure TSliderCallbacks.OnArrowPress;
begin
  inherited OnArrowPress;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
end;

{ ADDRESS: MAIN 0x00021808 }
procedure TSliderCallbacks.OnRelease;
begin
  inherited OnRelease;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
end;

{ ADDRESS: MAIN 0x00021820 }
procedure TSliderCallbacks.OnPageStep;
begin
  inherited OnPageStep;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(9);
end;

{ ADDRESS: MAIN 0x00021838 }
procedure TListCallbacks.Draw;
type
  { One element suffices to scale by the 256-byte record-string size.
    A lower bound of 1 gives base + (Idx-1)*256 via native shl 8 then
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
  R:TListItemsView absolute Self;
  Idx: Integer;
  G: Word;
begin
  inherited Draw(C);
  G := 0;
  for Idx := R.FirstVisibleIndex to
            Integer(MinInt32(LongInt(R.FirstVisibleIndex + R.VisibleCapacity - 1),
                               LongInt(R.ItemCount))) do
  begin
    if Idx = R.SelectedIndex then
      DrawBitmapText(C, R.SelectedFontIndex, R.Left,
                 G * R.RowHeight + R.Top,
                 R.Width, 0, 1, PStrVec(R.Items)^[Idx])
    else
      DrawBitmapText(C, R.NormalFontIndex, R.Left,
                 G * R.RowHeight + R.Top,
                 R.Width, 0, 1, PStrVec(R.Items)^[Idx]);
    Inc(G);
  end;
end;

{ ADDRESS: MAIN 0x00021919 }
procedure TListCallbacks.OnSelectionChange;
begin
  inherited OnSelectionChange;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(9);
end;

{ ADDRESS: MAIN 0x00021931 }
procedure PurchaseItem(Item: Pointer; Actor: Byte);
type
 TItemPurchaseView=packed record
  Kind:Byte;Reserved:array[0..1]of Byte;Position:LongInt;PriceCode:Byte;
 end;
 PItemPurchaseView=^TItemPurchaseView;
begin
 with PItemPurchaseView(Item)^ do
  if WORLDOBJ.GetActorBalance(Actor)>=ABRECHNE.ComputeBuildingRepairCost(Kind,PriceCode)then
  begin
   WORLDOBJ.AdjustActorBalance(-ABRECHNE.ComputeBuildingRepairCost(Kind,PriceCode),Actor);
   if Actor=1 then
   begin
    GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast,-ABRECHNE.ComputeBuildingRepairCost(Kind,PriceCode),
      @GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
    ANIM.SpawnFloatingValueIndicator(Position,ABRECHNE.ComputeBuildingRepairCost(Kind,PriceCode));
   end;
   PriceCode:=127;
  end
  else if Actor=1 then GFX.ShowStatusMessage(14);
end;

{ ADDRESS: MAIN 0x000219f1 }
procedure PayForConstructionSpeedup;
type
 TConstructionItemView=packed record UnresolvedPrefixByte:Byte;Position:LongInt;TicksRemaining:SmallInt;Kind:Byte;end;
 PConstructionItemView=^TConstructionItemView;
 TConstructionCountdownRule=packed record InitialCountdown:SmallInt;Pad:array[0..17]of Byte;end;
 TConstructionCountdownRules=array[0..0]of TConstructionCountdownRule;
 PConstructionCountdownRules=^TConstructionCountdownRules;
const SpeedupPrice = 5000;
begin
 if WORLDOBJ.GetActorBalance(Actor)>=SpeedupPrice then
 begin
  with PConstructionItemView(ConstructionItem)^ do
  begin
  TicksRemaining:=GFX.MinInt32(LongInt(TicksRemaining),GFX.MaxInt32(LongInt(TicksRemaining-10),
    GFX.ClampNonNegative(LongInt((TicksRemaining-PConstructionCountdownRules(MAP.BuildingAttributesPtr)^[Kind]
      .InitialCountdown div 4)div 2))+
    LongInt(PConstructionCountdownRules(MAP.BuildingAttributesPtr)^[Kind].InitialCountdown div 4)));
  WORLDOBJ.AdjustActorBalance(-SpeedupPrice,Actor);
  if Actor=1 then
  begin
   GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast,-SpeedupPrice,
     @GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
   ANIM.SpawnFloatingValueIndicator(Position,SpeedupPrice);
  end;
  end;
 end
 else if Actor=1 then GFX.ShowStatusMessage(14);
end;

{ ADDRESS: MAIN 0x00021ae2 }
function StepPriceUp(N: LongInt;Kind: Byte): LongInt;
type
 TSessionItem=packed record Pad:array[0..9]of Byte;Kind:Integer;Tail:array[0..7]of Byte;end;
 TSessionItems=array[0..0]of TSessionItem;PSessionItems=^TSessionItems;
 TSessionValue=packed record Pad:array[0..7]of Byte;Value:LongInt;Tail:array[0..3]of Byte;end;
 TSessionValues=array[0..0]of TSessionValue;PSessionValues=^TSessionValues;
var R:LongInt;
begin
 if N<640 then R:=N+40
 else if N<2560 then R:=N+160
 else if N<10240 then R:=N+640
 else if N<40960 then R:=N+2560
 else if N<163840 then R:=N+10240
 else R:=GFX.MinInt32(1000000,N+40960);
 case PSessionItems(MAP.BuildingAttributesPtr)^[Kind].Kind of
  9,10,11:R:=GFX.MinInt32(R,PSessionValues(MAP.BuildingPricesPtr)^[Kind].Value);
 else
  if Kind in BasePriceCappedBuildingKinds then
   R:=GFX.MinInt32(R,PSessionValues(MAP.BuildingPricesPtr)^[Kind].Value)
  else R:=GFX.MinInt32(R,PSessionValues(MAP.BuildingPricesPtr)^[Kind].Value*3);
 end;
 StepPriceUp:=R;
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
function StepFeeUp(N: LongInt): LongInt;
begin
  if N < 80 then
    StepFeeUp := N + 4
  else if N < 200 then
    StepFeeUp := N + 8
  else if N < 400 then
    StepFeeUp := N + 20
  else if N <= 1560 then
    StepFeeUp := N + 40
  else
    StepFeeUp := 1600;
end;

{ ADDRESS: MAIN 0x00021e05 }
function StepFeeDown(N: LongInt): LongInt;
begin
  if N > 400 then
    StepFeeDown := N - 40
  else if N > 200 then
    StepFeeDown := N - 20
  else if N > 80 then
    StepFeeDown := N - 8
  else if N >= 4 then
    StepFeeDown := N - 4
  else
    StepFeeDown := 0;
end;

{$F-}
{ ADDRESS: MAIN 0x00021ea5 }
function AreMapTileLayersClear(Row, Column: Word): Boolean;
begin
  if IsValidMapPoint(Row, Column) then
    AreMapTileLayersClear := (MAP.PrimaryActorTileStateMap^[Row, Column] = 255) and
      (MAP.SecondaryActorTileStateMap^[Row, Column] = 255)
  else
    AreMapTileLayersClear := False;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00021efa }
function IsRegionTileClear(RegionId, Row, Column: Word): Boolean;
begin
  IsRegionTileClear := (GetRegionTileRangeFlag(RegionId, Row, Column) <> 0) and
    AreMapTileLayersClear(Row, Column);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00021f2d }
function IsClearType2Tile(Row, Column: Word): Boolean;
begin
  if IsValidMapPoint(Row, Column) then
    IsClearType2Tile := (MAP.TerrainBaseKindMap^[Row, Column] = 2) and
      (MAP.TerrainSlopeKindMap^[Row, Column] = 16) and AreMapTileLayersClear(Row, Column)
  else
    IsClearType2Tile := False;
end;
{$F+}

{ ADDRESS: MAIN 0x00021f8f }
function FindClearRegionTileDistance(MaxRadius, Top, Left, Bottom, Right: SmallInt; FoundRow, FoundColumn: PWordValue): Word;
var
  RegionId, Row, Column, Radius: SmallInt;
  Found: Byte;
begin
  RegionId := GetRegionIdAtCell(Top, Left);
  Found := 0;
  Radius := 1;
  while (Found = 0) and (Radius <= MaxRadius) do
  begin
    Row := Top - Radius;
    while (Found = 0) and (Bottom + Radius >= Row) do
    begin
      if Found = 0 then
      begin
        Column := Left - Radius;
        if IsRegionTileClear(RegionId, Row, Column) then
        begin
          Found := 1;
          FindClearRegionTileDistance := Radius;
        end;
      end;
      if Found = 0 then
      begin
        Column := Right + Radius;
        if IsRegionTileClear(RegionId, Row, Column) then
        begin
          Found := 1;
          FindClearRegionTileDistance := Radius;
        end;
      end;
      if Found = 0 then
        Inc(Row);
    end;
    if Found = 0 then
      Column := Left - Radius + 1;
    while (Found = 0) and (Right + Radius - 1 >= Column) do
    begin
      if Found = 0 then
      begin
        Row := Top - Radius;
        if IsRegionTileClear(RegionId, Row, Column) then
        begin
          Found := 1;
          FindClearRegionTileDistance := Radius;
        end;
      end;
      if Found = 0 then
      begin
        Row := Bottom + Radius;
        if IsRegionTileClear(RegionId, Row, Column) then
        begin
          Found := 1;
          FindClearRegionTileDistance := Radius;
        end;
      end;
      if Found = 0 then
        Inc(Column);
      end;
    Inc(Radius);
  end;
  if Found = 0 then
    FindClearRegionTileDistance := TileDistanceNotFound
  else
  begin
    FoundRow^ := Row;
    FoundColumn^ := Column;
  end;
end;

{ ADDRESS: MAIN 0x000220e0 }
function FindClearType2TileDistance(MaxRadius, Top, Left, Bottom, Right: SmallInt; FoundRow, FoundColumn: PWordValue): Word;
var
  RegionId, Row, Column, Radius: SmallInt;
  Found: Byte;
begin
  RegionId := GetRegionIdAtCell(Top, Left);
  Found := 0;
  Radius := 1;
  while (Found = 0) and (Radius <= MaxRadius) do
  begin
    Row := Top - Radius;
    while (Found = 0) and (Bottom + Radius >= Row) do
    begin
      if Found = 0 then
      begin
        Column := Left - Radius;
        if IsClearType2Tile(Row, Column) then
        begin
          Found := 1;
          FindClearType2TileDistance := Radius;
        end;
      end;
      if Found = 0 then
      begin
        Column := Right + Radius;
        if IsClearType2Tile(Row, Column) then
        begin
          Found := 1;
          FindClearType2TileDistance := Radius;
        end;
      end;
      if Found = 0 then
        Inc(Row);
    end;
    if Found = 0 then
      Column := Left - Radius + 1;
    while (Found = 0) and (Right + Radius - 1 >= Column) do
    begin
      if Found = 0 then
      begin
        Row := Top - Radius;
        if IsClearType2Tile(Row, Column) then
        begin
          Found := 1;
          FindClearType2TileDistance := Radius;
        end;
      end;
      if Found = 0 then
      begin
        Row := Bottom + Radius;
        if IsClearType2Tile(Row, Column) then
        begin
          Found := 1;
          FindClearType2TileDistance := Radius;
        end;
      end;
      if Found = 0 then
        Inc(Column);
    end;
    Inc(Radius);
  end;
  if Found = 0 then
    FindClearType2TileDistance := TileDistanceNotFound
  else
  begin
    FoundRow^ := Row;
    FoundColumn^ := Column;
  end;
end;

{ ADDRESS: MAIN 0x00022225 }
function AddRegionStatistics(Left, Right: TRegionStatistics): TRegionStatistics;
var
  Cell: Byte;
  Row: ShortInt;
begin
  Left.Head := Left.Head + Right.Head;
  for Cell := 0 to 9 do Left.Mid[Cell] := Left.Mid[Cell] + Right.Mid[Cell];
  for Row := 0 to 2 do
  begin
    Left.Rows[Row].Pair := Left.Rows[Row].Pair + Right.Rows[Row].Pair;
    for Cell := 0 to 9 do
      Left.Rows[Row].Cells[Cell] := Left.Rows[Row].Cells[Cell] + Right.Rows[Row].Cells[Cell];
  end;
  for Row := 3 to 9 do Left.Tail[Row] := Left.Tail[Row] + Right.Tail[Row];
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
    Head := 0;
    for Cell := 0 to 9 do
      Mid[Cell] := 0;
    for Row := 0 to 2 do
    begin
      Rows[Row].Pair := 0;
      for Cell := 0 to 9 do
        Rows[Row].Cells[Cell] := 0;
    end;
    for Row := 3 to 9 do
      Tail[Row] := 0;
  end;
end;

{ ADDRESS: MAIN 0x00022493 }
function GetTileStatisticsCategory(TileKind: Byte): Byte;
type
 TTileClassView=packed record Pad:array[0..9]of Byte;ClassIndex:Integer;Tail:array[0..7]of Byte;end;
 TTileClassViews=array[0..255]of TTileClassView;
 PTileClassViews=^TTileClassViews;
begin
 case ClassCategories[PTileClassViews(MAP.BuildingAttributesPtr)^[Byte(TileKind)].ClassIndex] of
  1..2:
   if (PTileClassViews(MAP.BuildingAttributesPtr)^[Byte(TileKind)].ClassIndex >= 2) and
      (PTileClassViews(MAP.BuildingAttributesPtr)^[Byte(TileKind)].ClassIndex <= 10) then
     GetTileStatisticsCategory:=GFX.ClassSlotIndices[PTileClassViews(MAP.BuildingAttributesPtr)^[Byte(TileKind)].ClassIndex]
   else if PTileClassViews(MAP.BuildingAttributesPtr)^[Byte(TileKind)].ClassIndex = 11 then
     case Byte(TileKind) of
      28:GetTileStatisticsCategory:=9;
      32:GetTileStatisticsCategory:=7;
      33:GetTileStatisticsCategory:=8;
     else GetTileStatisticsCategory:=10;
     end
   else GetTileStatisticsCategory:=10;
 else GetTileStatisticsCategory:=10;
 end;
end;

{ ADDRESS: MAIN 0x0002254d }
procedure SetMapOrientation;
type
 TSessionMapState=SCHIRM.TMainWindowStateView;
 PSessionMapState=^TSessionMapState;
 TBuildMenuStatusByteView=packed record Pad:array[0..509]of Byte;BuildMenuOpenedFlag:Byte;end;
 PBuildMenuStatusByteView=^TBuildMenuStatusByteView;
 TSessionImage=packed record Pad:array[0..395]of Byte;Image:TControl;end;
 PSessionImage=^TSessionImage;
begin
  ANIM.ClearInitialActorSlotKinds;
  UEMAP2.EraseOverviewViewportOutline(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
  MapFacing := ShortInt(Orientation);
  SCHIRM.SetScrollCoordinatesFromViewportOrigin(PSessionMapState(MAP.MainScreenFormPtr)^);
  MapOrientationSetFlag := 1;
  SCHIRM.RefreshMainMapScrollbars(PSessionMapState(MAP.MainScreenFormPtr)^);
  SCHIRM.RedrawMainMap(@PSessionMapState(MAP.MainScreenFormPtr)^);
  ANIM.RenderAnimationFrame;
  UEMAP2.DrawOverviewViewportOutline(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
  PSessionImage(MAP.OverviewMapFormPtr)^.Image.Refresh;
  if PBuildMenuStatusByteView(MAP.BuildMenuFormPtr)^.BuildMenuOpenedFlag <> 0 then
    BAUMENU.RefreshSelectedBuildingPreview(MAP.BuildMenuFormPtr^);
end;

{ ADDRESS: ENGLISH 0x00023582 }
{ ADDRESS: MAIN 0x000225dc }
procedure ReturnToStartMenu;
type
 PPointerSlot=^Pointer;
 TSessionStartRec=START.TStartWindowStateView;
 PSessionStartRec=^TSessionStartRec;
 TSessionControlTable=array[0..16]of TForm;
 PSessionControlTable=^TSessionControlTable;
{$IFDEF ENGLISH}
var I:ShortInt;RequiredMediaPresent:Boolean;MessageText:string;
{$ELSE}
var I:ShortInt;
{$ENDIF}
begin
 MONITOR.SaveGameToFile(MAP.MapScenarioSoundPaths.MapDirectory+'Last.map');
 for I:=0 to 16 do
  if(I<>11)and(I<>10)then PSessionControlTable(@MAP.WindowUiState.References)^[I].Hide;

{$IFDEF ENGLISH}
GAMELOAD.ReleaseGameSession
{$ELSE}
GFX.ReleaseGameSession
{$ENDIF}
;
 TControl(MAP.BackgroundFormPtr).Refresh;
{$IFDEF ENGLISH}
 repeat
  RequiredMediaPresent:=True;
  if not FileExists(MAP.MovieDirectoryView.Directory+'surfwm.avi')then
  begin
   RequiredMediaPresent:=False;
   case Byte(1) of
    0:MessageText:='Bitte legen Sie die HOLIDAY ISLAND CD in das CD-Rom Laufwerk.';
    3:MessageText:='Please put the HOLIDAY ISLAND CD in the CD-Rom Drive.';
    1,2:MessageText:='Please put the HOLIDAY ISLAND CD in the CD-Rom Drive.';
   end;
   if Dialogs.MessageDlg(MessageText,Dialogs.mtInformation,[Dialogs.mbOK,Dialogs.mbCancel],0)=Controls.mrCancel then Halt(0);
  end;
 until RequiredMediaPresent;
{$ENDIF}
 MONITOR.InitializeSessionOptions;

{$IFDEF ENGLISH}
GAMELOAD.InitializeGameResources
{$ELSE}
GFX.InitializeGameResources
{$ENDIF}
;
 BACKGROU.THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.FileName:=MAP.MusicDirectoryView.Directory+'holiday.mid';
 BACKGROU.THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Open;
 BACKGROU.THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Play;
{$IFDEF ENGLISH}
 TControl(MAP.BackgroundFormPtr).Enabled:=False;
 BACKGROU.THintergrund(MAP.BackgroundFormPtr).backgroundimage.Enabled:=False;
{$ELSE}
 TControl(MAP.BackgroundFormPtr).Enabled:=True;
{$ENDIF}
 PPointerSlot(@MAP.StartFormPtr)^:=Pointer(START.TStartform.Create(Application));
 START.InitializeStartWindow(PSessionStartRec(PPointerSlot(@MAP.StartFormPtr)^)^);
 START.ShowStartWindow(START.PStartModeControlsView(PPointerSlot(@MAP.StartFormPtr)^)^);
 TControl(PPointerSlot(@MAP.StartFormPtr)^).Enabled:=True;
end;

{ ADDRESS: MAIN 0x000226ea }
procedure RestoreMainMapScrollbarBackgrounds;
begin
  SCHIRM.RestoreMapScrollbarBackgrounds(@MAP.MainScreenFormPtr^);
end;

{ ADDRESS: MAIN 0x000226fa }
procedure RefreshGameWindowState;
type
 TSessionMainState=SCHIRM.TMainWindowStateView;
 PSessionMainState=^TSessionMainState;
 TSessionMoneyState=GELDMENU.TFinanceWindowStateView;
 PSessionMoneyState=^TSessionMoneyState;
 TSessionDrawObj=packed record Native:UIBASE.TBitmapControlCallView;Tail:array[0..259]of Byte;end;
 TSessionMain=packed record
  Pad:array[0..387]of Byte;Image:TControl;
  Pad188:array[0..19]of Byte;DC:Pointer;
  Pad1A0:array[0..619]of Byte;DrawObj:TSessionDrawObj;
 end;
 PSessionMain=^TSessionMain;
 TSessionMoney=packed record
  Pad:array[0..383]of Byte;DC:Pointer;
  Pad184:array[0..1298]of Byte;ToggleObj:TSessionDrawObj;Flag:Byte;
 end;
 PSessionMoney=^TSessionMoney;
 TSessionBuild=packed record Pad:array[0..509]of Byte;Active:Byte;end;
 PSessionBuild=^TSessionBuild;
begin
 if MusicOptionsView.Enabled=0 then
  BACKGROU.THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Close
 else BACKGROU.THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Open;
 UEMAP2.ResetOverviewToLargeLayout(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
 if PSessionBuild(MAP.BuildMenuFormPtr)^.Active<>0 then
  BAUMENU.RefreshBuildMenuForActiveTool(BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));
 if TControl(MAP.CompassFormPtr).Height>0 then
  KOMPASS.RefreshCompassModeSelection(INFOBOXU.TCompassStateView(MAP.CompassFormPtr^));
 if PSessionMoney(MAP.FinanceMenuFormPtr)^.Flag<>FinanceToggleSelection then
  UIBASE.ToggleBitmapSelection(PSessionMoney(MAP.FinanceMenuFormPtr)^.DC,PSessionMoney(MAP.FinanceMenuFormPtr)^.ToggleObj);
 GELDMENU.RefreshFinanceSelection(PSessionMoneyState(MAP.FinanceMenuFormPtr)^);
 SCHIRM.SetScrollCoordinatesFromViewportOrigin(PSessionMainState(MAP.MainScreenFormPtr)^);
 SCHIRM.RefreshMainMapScrollbars(PSessionMainState(MAP.MainScreenFormPtr)^);
 SCHIRM.RedrawMainMap(@PSessionMain(MAP.MainScreenFormPtr)^);
 WORLDOBJ.AdjustActorBalance(0,1);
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
 TSessionMainState=SCHIRM.TMainWindowStateView;
 PSessionMainState=^TSessionMainState;
 TSessionMoneyState=GELDMENU.TFinanceWindowStateView;
 PSessionMoneyState=^TSessionMoneyState;
 TSessionDrawObj=packed record Native:UIBASE.TBitmapControlCallView;Tail:array[0..259]of Byte;end;
 TSessionMain=packed record
  Pad:array[0..387]of Byte;Image:TControl;
  Pad188:array[0..19]of Byte;DC:Pointer;
  Pad1A0:array[0..619]of Byte;DrawObj:TSessionDrawObj;
 end;
 PSessionMain=^TSessionMain;
 TSessionMoney=packed record
  Pad:array[0..383]of Byte;DC:Pointer;
  Pad184:array[0..1298]of Byte;ToggleObj:TSessionDrawObj;Flag:Byte;
 end;
 PSessionMoney=^TSessionMoney;
 TSessionBuild=packed record Pad:array[0..509]of Byte;Active:Byte;end;
 PSessionBuild=^TSessionBuild;
begin

{$IFDEF ENGLISH}
MIDIPLAY.SetMidiOutputVolume
{$ELSE}
BAUMENU.SetMidiOutputVolume
{$ENDIF}
(LongInt(MAP.MidiVolumeBits));

{$IFDEF ENGLISH}
WAVEFX.SetWaveOutputVolume
{$ELSE}
SOUND.SetWaveOutputVolume
{$ENDIF}
(MAP.WaveEffectsVolume);
 if MusicOptionsView.Enabled=0 then
 begin
  BACKGROU.THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Stop;
  BACKGROU.THintergrund(MAP.BackgroundFormPtr).MusikMediaPlayer.Close;
 end;
 UEMAP2.ResetOverviewToLargeLayout(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
 if PSessionBuild(MAP.BuildMenuFormPtr)^.Active<>0 then
  BAUMENU.RefreshBuildMenuForActiveTool(BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));
 if TControl(MAP.CompassFormPtr).Height>0 then
  KOMPASS.RefreshCompassModeSelection(INFOBOXU.TCompassStateView(MAP.CompassFormPtr^));
 if PSessionMoney(MAP.FinanceMenuFormPtr)^.Flag<>FinanceToggleSelection then
  UIBASE.ToggleBitmapSelection(PSessionMoney(MAP.FinanceMenuFormPtr)^.DC,PSessionMoney(MAP.FinanceMenuFormPtr)^.ToggleObj);
 GELDMENU.RefreshFinanceSelection(PSessionMoneyState(MAP.FinanceMenuFormPtr)^);
 SCHIRM.SetScrollCoordinatesFromViewportOrigin(PSessionMainState(MAP.MainScreenFormPtr)^);
 SCHIRM.RefreshMainMapScrollbars(PSessionMainState(MAP.MainScreenFormPtr)^);
 SCHIRM.RedrawMainMap(@PSessionMain(MAP.MainScreenFormPtr)^);
 WORLDOBJ.AdjustActorBalance(0,1);
 GFX.DrawRightInfoText(GFX.FormatCalendarDate(GFX.PCalendarTextView(MAP.GameCalendar)^));
 DeactivateModeButton(3);
 RefreshModeButtonBar;
 PSessionMain(MAP.MainScreenFormPtr)^.Image.Refresh;
 TControl(MAP.MainScreenFormPtr).Enabled:=True;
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
  I: ShortInt;
begin
  for I := 0 to 16 do
    if (I <> 11) and (I <> 10) then
      PSessionControlTable(@MAP.WindowUiState.References)^[I].Enabled := Boolean(MAP.WindowUiState.EnabledStates[I]);
end;

{ ADDRESS: MAIN 0x00022a0c }
procedure EnableGameWindowsIfUnblocked;
type
  TSessionEnableState = packed record
    Pad: array[0..485] of Byte;
    InfoBoxActive: Byte;
  end;
  PSessionEnableState = ^TSessionEnableState;
  TSessionControlTable = array[0..16] of TControl;
  PSessionControlTable = ^TSessionControlTable;
var
  I: ShortInt;
begin
  if (PSessionEnableState(MAP.InfoBoxFormPtr)^.InfoBoxActive = 0) and
     not TControl(MAP.EndingFormPtr).Visible then
    for I := 0 to 16 do
      if (I <> 11) and (I <> 10) then
        PSessionControlTable(@MAP.WindowUiState.References)^[I].Enabled := True;
end;

{ ADDRESS: MAIN 0x00022a5a }
procedure RestoreAndFocusGameWindows;
type
  TSessionEnableState = packed record
    Pad: array[0..485] of Byte;
    InfoBoxActive: Byte;
  end;
  PSessionEnableState = ^TSessionEnableState;
  TSessionControlTable = array[0..16] of TControl;
  PSessionControlTable = ^TSessionControlTable;
var
  I: ShortInt;
begin
  if (PSessionEnableState(MAP.InfoBoxFormPtr)^.InfoBoxActive = 0) and
     not TControl(MAP.EndingFormPtr).Visible then
  begin
    Application.Restore;
    Application.ProcessMessages;
    for I := 0 to 16 do
      if (I <> 11) and (I <> 10) then
        PSessionControlTable(@MAP.WindowUiState.References)^[I].BringToFront;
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
var I: ShortInt;
begin
  for I := 0 to 22 do
    if MAP.ModeButtonStates[I] <> 0 then
      DARSTELL.DrawActiveModeButton(I)
    else DARSTELL.DrawInactiveModeButtons(I);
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
procedure SetMappedModeFlag(ModeIndex: Word);
begin
  ActivateModeButton(ModeActivationButtonIndices[ModeIndex]);
end;
{$F+}

{ ADDRESS: MAIN 0x00022b60 }
procedure RestoreBuildOrDefaultMode;
type
 TBuildMenuStatusByteView=packed record Pad:array[0..509]of Byte;BuildMenuOpenedFlag:Byte;end;
 PBuildMenuStatusByteView=^TBuildMenuStatusByteView;
begin
 if Byte(MAP.ActiveMapToolMode) in [9..15,17..20] then
 begin
   if PBuildMenuStatusByteView(MAP.BuildMenuFormPtr)^.BuildMenuOpenedFlag<>0 then
   begin
    MAP.ActiveMapToolMode:=22;
    ActivateModeButton(22);
    BAUMENU.TBaumenue(MAP.BuildMenuFormPtr).CollapseBuildMenu;
   end
   else
   begin
    BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));
    SetMappedModeFlag(MAP.ActiveMapToolMode);
   end;
 end
 else
  begin
   MAP.ActiveMapToolMode:=22;
   ActivateModeButton(22);
  end;
 MAP.DragPreviewActiveFlag:=0;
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
type
 PPointerSlot=^Pointer;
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
type
 PPointerSlot=^Pointer;
 TSessionBytes=array[0..0]of Byte;
 PSessionBytes=^TSessionBytes;
 TSessionWordPair=packed record Lo,Hi:Word;end;
 PSessionWordPair=^TSessionWordPair;
begin
 if MAP.MainMenuItemIndex<>23 then
 begin

SOUND.PlaySoundEffect
(9);
  if MAP.ModeButtonStates[ShortInt(MAP.MainMenuItemIndex)]=1 then
  begin
   DeactivateModeButton(ShortInt(MAP.MainMenuItemIndex));
   case ShortInt(MAP.MainMenuItemIndex)of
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
    17:begin RestoreBuildOrDefaultMode;
MAP.DragPreviewActiveFlag:=0;
end;
    18:RestoreBuildOrDefaultMode;
    19:RestoreBuildOrDefaultMode;
    20:RestoreBuildOrDefaultMode;
    21:begin TForm(PPointerSlot(@MAP.SabotageWindowStorage)^).Hide;
RestoreBuildOrDefaultMode;
end;
    22:begin ActivateModeButton(22);
MAP.ActiveMapToolMode:=22;
end;
   end;
  end
  else
  begin
   ActivateModeButton(ShortInt(MAP.MainMenuItemIndex));
   if (ShortInt(MAP.MainMenuItemIndex)>=6)and(ShortInt(MAP.MainMenuItemIndex)<=22)then DeactivateMappedModeButton(
    MAP.ActiveMapToolMode);
   case ShortInt(MAP.MainMenuItemIndex)of
    0:TForm(PPointerSlot(@MAP.FileMenuState.FormPtr)^).Show;
    1:begin MAP.MapWorkspacePointers[MAP.PauseWindowSlot]:=Pointer(PAUSE.TPauseform.Create(Application));
PAUSE.ShowPauseWindow(@Byte(MAP.MapWorkspacePointers[MAP.PauseWindowSlot]^));
end;
    2:begin PPointerSlot(@MAP.OptionsFormSlot.FormPtr)^:=Pointer(OPTIONEN.TOptionenform.Create(Application));
OPTIONEN.TOptionenform(PPointerSlot(@MAP.OptionsFormSlot.FormPtr)^).ShowOptionsWindow;
end;
    3:begin MAP.NewsCenterOnEvent:=0;
MONITOR.ShowNewsEntry(MAP.SelectedNewsIndex);
end;
    4:GELDMENU.OpenFinanceView(0,GELDMENU.PFinanceInteractionView(MAP.FinanceMenuFormPtr)^);
    5:UEMAP2.ActivateOverviewWindow(UEMAP2.POverviewWindowView(MAP.OverviewMapFormPtr)^);
    6:MAP.ActiveMapToolMode:=6;
    7:MAP.ActiveMapToolMode:=7;
    8:MAP.ActiveMapToolMode:=8;
    9:begin MAP.ActiveMapToolMode:=9;
BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));
end;
    10:begin MAP.ActiveMapToolMode:=10;
BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));
end;
    11:begin MAP.ActiveMapToolMode:=11;
BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));
end;
    12:begin MAP.ActiveMapToolMode:=12;
BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));
end;
    13:begin MAP.ActiveMapToolMode:=13;
BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));
end;
    14:begin MAP.ActiveMapToolMode:=14;
BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));
end;
    15:begin MAP.ActiveMapToolMode:=15;
BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));
end;
    16:begin MAP.ActiveMapToolMode:=16;
MAP.DragPreviewStartX:=MAP.HoveredTileX;
MAP.DragPreviewStartY:=MAP.HoveredTileY;
PSessionWordPair(@MAP.DragPreviewEndCoordBits)^.Lo:=MAP.HoveredTileX;
PSessionWordPair(@MAP.DragPreviewEndCoordBits)^.Hi:=MAP.HoveredTileY;
MAP.SelectedConstructionKindWord:=1;
end;
    17:begin MAP.ActiveMapToolMode:=17;
BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));
end;
    18:begin MAP.ActiveMapToolMode:=18;
BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));
end;
    19:begin MAP.ActiveMapToolMode:=19;
BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));
end;
    20:begin MAP.ActiveMapToolMode:=20;
BAUMENU.ShowBuildMenuForActiveTool(BAUMENU.TBuildMenuHit(MAP.BuildMenuFormPtr^));
end;
    21:begin MAP.ActiveMapToolMode:=21;
TForm(PPointerSlot(@MAP.SabotageWindowStorage)^).Show;
end;
    22:MAP.ActiveMapToolMode:=22;
   end;
  end;
 end;
end;

{ ADDRESS: MAIN 0x00022fa9 }
procedure ResetModeButtonStates;
var
  I: ShortInt;
begin
  for I := 0 to 23 do MAP.ModeButtonStates[I] := 0;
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
procedure ArmTimedEvent(EventIndex: Word; FirstNamePair, Unused2, EventData, Unused4: LongInt; PositionY, PositionX:
  Word);
type
  TArmedEventView = packed record
    ElapsedTicks: LongInt;
    Pad04: array[0..15] of Byte;
    Data: LongInt;
    Pad18: array[0..19] of Byte;
    NameWordPair, PackedPosition: LongInt;
  end;
  TArmedEventTable = array[0..40] of TArmedEventView;
  PArmedEventTable = ^TArmedEventTable;
  PPackedPosition = ^LongInt;
const ArmedElapsedTicks = $3FFFC;
begin
  PArmedEventTable(MAP.TimedEventTablePtr)^[ShortInt(EventIndex)].ElapsedTicks := ArmedElapsedTicks;
  PArmedEventTable(MAP.TimedEventTablePtr)^[ShortInt(EventIndex)].Data := EventData;
  PArmedEventTable(MAP.TimedEventTablePtr)^[ShortInt(EventIndex)].NameWordPair := FirstNamePair;
  PArmedEventTable(MAP.TimedEventTablePtr)^[ShortInt(EventIndex)].PackedPosition := PPackedPosition(@PositionX)^;
end;

{ ADDRESS: MAIN 0x00023084 }
procedure AdvanceTimedEvents;
type
  PLongValue = ^LongInt;
  TEventWordPair = packed record
    Lo, Hi: Word;
  end;
  TTimedEventRecord = packed record
    StartThreshold, FirstStartTick, LastStartTick, ElapsedTicks, CompletionTick: LongInt;
    Data, StartMessage, EndMessage, Unknown20: TEventWordPair;
    Sound: Byte;
    Pad25: array[0..2] of Byte;
    Kind, Unknown2A, FirstNameIndex, Unknown2E: Word;
    Position: TEventWordPair;
  end;
  TTimedEventTable = array[0..40] of TTimedEventRecord;
  PTimedEventTable = ^TTimedEventTable;
var
  Index: ShortInt;
  Position: TEventWordPair;
  Events: PTimedEventTable absolute MAP.TimedEventTableStorage;
  CurrentTick: LongInt absolute MAP.EventClockStorage;
begin
 Inc(CurrentTick);
 for Index := 0 to 40 do
  if Events^[Index].ElapsedTicks = 0 then
  begin
   if (Events^[Index].FirstStartTick <= CurrentTick) and
      (Events^[Index].LastStartTick >= CurrentTick)then
    if DUMMY.RandomRollBelowThreshold(Events^[Index].StartThreshold) = True then
    begin
     Events^[Index].StartThreshold := 0;
     PLongValue(@Position)^ := PLongValue(@MAP.ViewportOriginX)^;
     case Events^[Index].Kind of
      0:begin
       MONITOR.QueueNewsMessage(Events^[Index].StartMessage.Lo ,
   Events^[Index].FirstNameIndex , 0 , LongInt(Events^[Index].Data) ,
   0 , LongInt(Position) , False);
       AUKTION.ScheduleAuction(LongInt(Events^[Index].StartMessage),
   LongInt(Events^[Index].Data));
      end;
      1:begin
       MONITOR.QueueNewsMessage(Events^[Index].StartMessage.Lo ,
   Events^[Index].FirstNameIndex , 0 , LongInt(Events^[Index].Data) ,
   0 , LongInt(Position) , False);
       Events^[Index].ElapsedTicks := 1;
      end;
      2:if GameFeatureFlags[5] <> 0 then
       begin
        Events^[Index].ElapsedTicks := 1;
        case Events^[Index].StartMessage.Lo of
         43:begin
          TerrainEventFlags.LowTerrainDamageActive := 1;
          SOUND.ApplyLowTerrainDamage;
          SCHIRM.RedrawMainMap(@MAP.MainScreenFormPtr^);
         end;
         6:begin
          TerrainEventFlags.RandomTileDamageActive := 1;
          SOUND.InitializeRandomTileDamageEvent;
          MAP.AuctionDecisions.SavedMainWindowPosition.Left := TForm(MAP.MainScreenFormPtr).Left;
          MAP.AuctionDecisions.SavedMainWindowPosition.Top := TForm(MAP.MainScreenFormPtr).Top;
         end;
         5:begin
          TerrainEventFlags.Kind43To45AreaEffectActive := 1;
          SOUND.BeginKind43To45AreaEffect(Position);
         end;
        end;
        MONITOR.QueueNewsMessage(Events^[Index].StartMessage.Lo ,
   Events^[Index].FirstNameIndex , 0 , LongInt(Events^[Index].Data) ,
   0 , LongInt(Position) , False);
       end;
      3:begin
       Position := Events^[Index].Position;
       MONITOR.QueueNewsMessage(Events^[Index].StartMessage.Lo ,
   Events^[Index].FirstNameIndex , 0 , LongInt(Events^[Index].Data) ,
   0 , LongInt(Position) , False);
       Events^[Index].ElapsedTicks := 1;
      end;
      4:begin
       MONITOR.QueueNewsMessage(Events^[Index].StartMessage.Lo ,
   Events^[Index].FirstNameIndex , 0 , LongInt(Events^[Index].Data) ,
   0 , LongInt(Position) , False);
      end;
      5:begin
       Position := Events^[Index].Position;
       MONITOR.QueueNewsMessage(Events^[Index].StartMessage.Lo ,
   Events^[Index].FirstNameIndex , 0 , LongInt(Events^[Index].Data) ,
   0 , LongInt(Position) , True);
       Events^[Index].ElapsedTicks := 1;
      end;
      6:begin
       MONITOR.QueueNewsMessage(Events^[Index].StartMessage.Lo , 0 , 0 , 0 ,
   0 , LongInt(Position) , False);
       SOUND.DispatchBuildingChoiceForActor(Events^[Index].Sound , 0);
      end;
     end;
    end;
  end
  else
  begin
   Inc(Events^[Index].ElapsedTicks);
   if Events^[Index].ElapsedTicks = Events^[Index].CompletionTick then
    case Events^[Index].Kind of
     1:begin
      MONITOR.QueueNewsMessage(Events^[Index].EndMessage.Lo , 0 , 0 , 0 ,
   0 , PLongValue(@MAP.ViewportOriginX)^ , False);
      AUKTION.ScheduleAuction(LongInt(Events^[Index].EndMessage),
   LongInt(Events^[Index].Data));
     end;
     2:if(TerrainEventFlags.LowTerrainDamageActive <> 0) or
          (TerrainEventFlags.RandomTileDamageActive <> 0) or
          (TerrainEventFlags.Kind43To45AreaEffectActive <> 0)then
      begin
       MONITOR.QueueNewsMessage(Events^[Index].EndMessage.Lo , 0 , 0 , 0 ,
   0 , PLongValue(@MAP.ViewportOriginX)^ , False);
       case Events^[Index].StartMessage.Lo of
        43:begin
         TerrainEventFlags.LowTerrainDamageActive := 0;
         SOUND.CreditLowTerrainDamageCompensation;
         SCHIRM.RedrawMainMap(@MAP.MainScreenFormPtr^);
        end;
        6:begin
         TerrainEventFlags.RandomTileDamageActive := 0;
         SOUND.CreditRandomTileDamageCompensation;
         TForm(MAP.MainScreenFormPtr).Left := MAP.AuctionDecisions.SavedMainWindowPosition.Left;
         TForm(MAP.MainScreenFormPtr).Top := MAP.AuctionDecisions.SavedMainWindowPosition.Top;
         TForm(MAP.MonitorFormPtr).Top := Integer(MAP.NewsWindowTop);
         TForm(MAP.MonitorFormPtr).Left := Integer(MAP.NewsWindowLeft);
        end;
        5:begin
         TerrainEventFlags.Kind43To45AreaEffectActive := 0;
         SOUND.FinishKind43To45AreaEffect;
        end;
       end;
      end;
     3:begin
      AUKTION.ScheduleAuction(LongInt(Events^[Index].StartMessage),
   LongInt(Events^[Index].Data));
      Events^[Index].ElapsedTicks := 0;
     end;
     5:begin
      AUKTION.ScheduleAuction(LongInt(Events^[Index].StartMessage),
   LongInt(Events^[Index].Data));
      Events^[Index].ElapsedTicks := 0;
     end;
    end;
  end;
end;

{ ADDRESS: MAIN 0x000236f8 }
procedure LoadTimedEventsFromFile;
type
 TEventTextRow=packed record Values:array[0..12]of LongInt;end;
 TEventTextRows=array[0..40]of TEventTextRow;
 PEventTextRows=^TEventTextRows;
const EventTextFieldWidth = 10;
var EventFile:Text;EventIndex:ShortInt;RowText:string;
begin
 {$I-}
 AssignFile(EventFile,FilePath);
 Reset(EventFile);
 for EventIndex:=0 to 40 do
 begin
  if not Eof(EventFile) then ReadLn(EventFile,RowText) else Halt(0);
  PEventTextRows(MAP.TimedEventTablePtr)^[EventIndex].Values[0]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(MAP.TimedEventTablePtr)^[EventIndex].Values[1]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(MAP.TimedEventTablePtr)^[EventIndex].Values[2]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(MAP.TimedEventTablePtr)^[EventIndex].Values[3]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(MAP.TimedEventTablePtr)^[EventIndex].Values[4]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(MAP.TimedEventTablePtr)^[EventIndex].Values[5]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(MAP.TimedEventTablePtr)^[EventIndex].Values[6]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(MAP.TimedEventTablePtr)^[EventIndex].Values[7]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(MAP.TimedEventTablePtr)^[EventIndex].Values[8]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(MAP.TimedEventTablePtr)^[EventIndex].Values[9]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(MAP.TimedEventTablePtr)^[EventIndex].Values[10]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(MAP.TimedEventTablePtr)^[EventIndex].Values[11]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
 end;
 CloseFile(EventFile);
 {$I+}
end;

{ ADDRESS: MAIN 0x00023ab4 }
procedure AllocateAndLoadTimedEvents;
type
 TEventTextRow=packed record Values:array[0..12]of LongInt;end;
 TEventTextRows=array[0..40]of TEventTextRow;
 PEventTextRows=^TEventTextRows;
 PShortString=^string;
const EventTextFieldWidth = 10; TimedEventTableBytes = 2132;
var EventFile:Text;EventIndex:ShortInt;RowText:string;
begin
 {$I-}
 MAP.EventClockStorage:=nil;
 GetMem(MAP.TimedEventTablePtr,TimedEventTableBytes);
 AssignFile(EventFile,MAP.GameDataDirectory+'ereignis.dat');
 Reset(EventFile);
 for EventIndex:=0 to 40 do
 begin
  if not Eof(EventFile) then ReadLn(EventFile,RowText) else Halt(0);
  PEventTextRows(MAP.TimedEventTablePtr)^[EventIndex].Values[0]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(MAP.TimedEventTablePtr)^[EventIndex].Values[1]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(MAP.TimedEventTablePtr)^[EventIndex].Values[2]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(MAP.TimedEventTablePtr)^[EventIndex].Values[3]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(MAP.TimedEventTablePtr)^[EventIndex].Values[4]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(MAP.TimedEventTablePtr)^[EventIndex].Values[5]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(MAP.TimedEventTablePtr)^[EventIndex].Values[6]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(MAP.TimedEventTablePtr)^[EventIndex].Values[7]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(MAP.TimedEventTablePtr)^[EventIndex].Values[8]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(MAP.TimedEventTablePtr)^[EventIndex].Values[9]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(MAP.TimedEventTablePtr)^[EventIndex].Values[10]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
  PEventTextRows(MAP.TimedEventTablePtr)^[EventIndex].Values[11]:=StrToInt(Copy(RowText,1,EventTextFieldWidth));
  Delete(RowText,1,EventTextFieldWidth);
 end;
 CloseFile(EventFile);
 {$I+}
end;

{ ADDRESS: MAIN 0x00023e75 }
procedure FreeTimedEventsTable;
const TimedEventTableBytes = 2132;
begin
  FreeMem(MAP.TimedEventTablePtr, TimedEventTableBytes);
end;

{ ADDRESS: MAIN 0x00023e8a }
procedure ReadTimedEventsState(var StateFile: file);
const TimedEventTableBytes = 2132;
begin
  {$I-}
  BlockRead(StateFile, MAP.TimedEventTablePtr^, TimedEventTableBytes);
  BlockRead(StateFile, MAP.EventClockStorage, 4);
  BlockRead(StateFile, MAP.AuctionDecisions.UnresolvedTimedEventWord, 2);
  BlockRead(StateFile, MAP.AuctionDecisions.SavedMainWindowPosition, 4);
  {$I+}
end;

{ ADDRESS: MAIN 0x00023ee7 }
procedure WriteTimedEventsState(var StateFile: file);
const TimedEventTableBytes = 2132;
begin
  {$I-}
  BlockWrite(StateFile, MAP.TimedEventTablePtr^, TimedEventTableBytes);
  BlockWrite(StateFile, MAP.EventClockStorage, 4);
  BlockWrite(StateFile, MAP.AuctionDecisions.UnresolvedTimedEventWord, 2);
  BlockWrite(StateFile, MAP.AuctionDecisions.SavedMainWindowPosition, 4);
  {$I+}
end;
{$ENDIF}
end.
