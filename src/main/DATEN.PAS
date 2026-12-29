unit DATEN;
{ Pascal reconstruction of German code segment 2 (16195 bytes).
  Role: data tables, font loaders, window enable state and map queries.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses MPlayer, Controls, Forms, SysUtils, UIBASE;

{$IFDEF PLUS}
const
  LocalCompanyCount = 2;
var
  LanMatch, LanGuest: Boolean;
  LanCoop: Boolean; { both players run company 1; otherwise the guest has company 2 }
  LanActsForGuest: Boolean; { the host carries out what the guest did }
  LanDialogOpen: Boolean; { the other windows wait for a dialog while the game goes on }
  LanNames: array[1..2] of string[16]; { of the host's and the guest's player }
  ActiveCompany, LanOutcome: Byte;
  LanResumeFile: AnsiString;
  LanPlayerName: string[16]; { from the command line, may be empty }
{ The players' companies are the first ones. }
function HumanCompanies: Byte;
function IsHumanCompany(Actor: Byte): Boolean;
function LanCompanyName(Actor: Byte): string;
{ Only what the game can show, at most as long as LanPlayerName. }
function CleanPlayerName(const Name: string): string;
{$ELSE}
const
  ActiveCompany = 1;
{$ENDIF}

const
{$IFDEF EXPANDED}
  CommonMenuCaptionCount = 25;
  FileMenuBoundsCount = 23;
{$ELSE}
  CommonMenuCaptionCount = 24;
  FileMenuBoundsCount = 21;
{$ENDIF}
  ContextHintCount = 35;
  TileDistanceNotFound = $FFFF;
  EconomyDifficultyEasy = 0;
  EconomyDifficultyNormal = 1;
  EconomyDifficultyHard = 2;
  ScenarioRetirement = 0;
  ScenarioMoney = 1;
  ScenarioGuests = 2;
  ScenarioKing = 3;
  ScenarioLuxury = 4;
  ScenarioSurfer = 5;
  ScenarioEco = 6;
  ScenarioTutorial = 7;
  ScenarioEastFrisia = 8;
  ScenarioCamper = 9;
  ScenarioBedAndBreakfast = 10;
  ScenarioPrMiracle = 11;
  ScenarioHurry = 12;
  ScenarioChallenge = 13;
  FreeBuildModeFlag = 0;
  ScenarioWonFlag = 1;
  FinanceAutoCompensationFlag = 2;
  WindowIndexAuction = 0;
  WindowIndexBuildMenu = 1;
  WindowIndexFileMenu = 2;
  WindowIndexEndMenu = 3;
  WindowIndexFinanceMenu = 4;
  WindowIndexContextHint = 5;
  WindowIndexHighScore = 6;
  WindowIndexInfoBox = 7;
  WindowIndexCompass = 8;
  WindowIndexMonitor = 9;
  WindowIndexOptions = 10;
  WindowIndexPause = 11;
  WindowIndexSabotage = 12;
  WindowIndexMainScreen = 13;
  WindowIndexEnding = 14;
  WindowIndexMenu = 15;
  WindowIndexOverviewMap = 16;
  ArmedStartThreshold = $3FFFC;
  EventTextFieldWidth = 10;
  TimedEventImmediateAuction = 0;
  TimedEventDelayedAuction = 1;
  TimedEventDisaster = 2;
  TimedEventRepeatingAuction = 3;
  TimedEventNewsOnly = 4;
  TimedEventRepeatingUrgentAuction = 5;
  TimedEventUnlockBuilding = 6;
  StartupStageInitResources = 100;
  StartupStageConfigureDisplay = 110;
  StartupStageBeforeIntro = 300;
  StartupStageStartIntroMovie = 400;
  StartupStagePollIntroMovie = 410;
  StartupStageStopIntroMovie = 420;
  StartupStageOpenTitleMidi = 422;
  StartupStagePlayTitleMidi = 424;
  StartupStageShowTitleSplash = 430;
  StartupStageWaitTitleSplash = 440;
  StartupStageLoadMenuBackdrop = 450;
  StartupStageOpenStartMenu = 500;
  StartupStageGenerateCustomMap = 700;
  StartupStageFinishStartMenu = 1000;
  StartupStageStartTitleMovie = 1111;
  StartupStagePollTitleMovie = 1113;
  StartupStageStopTitleMovie = 1120;
  StartupStageReloadMenuBackdrop = 1130;
  StartupStageShowMenuBackdrop = 1140;
  StartupStageShowProgress = 1200;
  StartupStageGenerateTerrain = 1210;
  StartupStageLoadGameResources = 1220;
  StartupStageIdleBeforeSession = 1225;
  StartupStageEnterGame = 1500;
type
  TStateWindows = array[0..16] of TForm;
  PStateWindows = ^TStateWindows;
{$IFDEF WIN32}
  TWindowStateTable = TStateWindows;
{$ELSE}
  TWindowStateView = packed record
    LeadingFormFields: array[0..29] of Byte;
    Left, Top, Width, Height: Integer;
    FieldsBeforeVisible: array[0..2] of Byte;
    Visible, Enabled: Byte;
  end;
  PWindowStateView = ^TWindowStateView;
  TWindowStateTable = array[0..16] of PWindowStateView;
{$ENDIF}
  PWindowStateTable = ^TWindowStateTable;
  TContextHintRows = array[0..ContextHintCount - 1] of string[30];
  PContextHintRows = ^TContextHintRows;
  TFacingRotationTables = packed record
    NextFacing, PreviousFacing: array[0..3] of Byte;
  end;
const
  FacingRotationTablesSizeCheck = 1 div Ord(SizeOf(TFacingRotationTables) = 8);
type
  TAccountingScoreState = packed record
    ScoreInput: ShortInt;
    UnusedTailByte: Byte;
  end;
  TActorProcessingOptions = packed record
    ActorUpdatesEnabled, AnimationsEnabled: Byte;
  end;
  TActorUpdateFlags = packed record
    ActorFrameEnabled: ShortInt;
    RivalTaskUpdatesEnabled: Byte;
  end;
  TMapOverlayFlags = packed record
    OwnershipOverlay: ShortInt;
    RatingOverlay: Byte;
  end;
  TMusicOptionsState = packed record
    SavedOnlyByte, Enabled: Byte;
  end;
  TNewsCategoryFlags01 = packed record
    Category0: ShortInt;
    Category1: Byte;
  end;
  TNewsCategoryFlags23 = packed record
    Category2: ShortInt;
    Category3: Byte;
  end;
  TGameFeatureFlags = packed record
    ContextHints, SoundEffects, WaveAudioAvailable, AuctionStartPrompt,
    AutoFinanceDisplay, Disasters: Byte;
  end;
  TNewsAudioAndPauseFlags = packed record
    AudioEnabled, PausedForNews: Byte;
  end;
  TScenarioStateFlags = packed record
    ActiveScenarioIndex: ShortInt;
    CheatUsed: Byte;
  end;
  TActorCountState = packed record
    ComputerOpponentCount, LastConfiguredActorIndex: Byte;
  end;
const
  AccountingScoreStateSizeCheck = 1 div Ord(SizeOf(TAccountingScoreState) = 2);
  ActorUpdateFlagsSizeCheck = 1 div Ord(SizeOf(TActorUpdateFlags) = 2);
  MapOverlayFlagsSizeCheck = 1 div Ord(SizeOf(TMapOverlayFlags) = 2);
  MusicOptionsStateSizeCheck = 1 div Ord(SizeOf(TMusicOptionsState) = 2);
  NewsCategoryFlags01SizeCheck = 1 div Ord(SizeOf(TNewsCategoryFlags01) = 2);
  NewsCategoryFlags23SizeCheck = 1 div Ord(SizeOf(TNewsCategoryFlags23) = 2);
  GameFeatureFlagsSizeCheck = 1 div Ord(SizeOf(TGameFeatureFlags) = 6);
  NewsAudioAndPauseFlagsSizeCheck = 1 div Ord(SizeOf(TNewsAudioAndPauseFlags) = 2);
  ScenarioStateFlagsSizeCheck = 1 div Ord(SizeOf(TScenarioStateFlags) = 2);
  ActorCountStateSizeCheck = 1 div Ord(SizeOf(TActorCountState) = 2);
type
  TTerrainEventFlags = packed record
    StormSurgeActive, EarthquakeActive, OilSpillActive: Byte;
  end;
const
  TerrainEventFlagsSizeCheck = 1 div Ord(SizeOf(TTerrainEventFlags) = 3);
type
  { The flags and the owner colors are one table: element 3 is the color of owner 0. }
  TOwnerColorState = packed record
    case Byte of
      0: (EndingAndFinanceFlags: array[0..3] of Byte;
          PlayerColorOrder: array[0..7] of Byte);
      1: (PalettePrefix: array[0..2] of Byte;
          PaletteIndices: array[0..8] of Byte);
  end;
const
  OwnerColorStateSizeCheck = 1 div Ord(SizeOf(TOwnerColorState) = 12);
type
  TEndingScoreStateView = packed record
    RatingScore: LongInt;
    HasRecordedHighScore, UnusedTailByte: Byte;
  end;
const
  EndingScoreStateSizeCheck = 1 div Ord(SizeOf(TEndingScoreStateView) = 6);
type
  { Callback providers for shared native control tables. }
  TLabelCallbacks = object(UIBASE.TTextLabel)
    procedure Draw(Image: Pointer); virtual;
  end;
  TToggleCallbacks = object(UIBASE.TBitmapToggle)
    procedure Draw(Image: Pointer); virtual;
    procedure OnStateChange; virtual;
  end;
  TAlternateToggleCallbacks = object(UIBASE.TBitmapToggle)
    procedure Draw(Image: Pointer); virtual;
    procedure OnStateChange; virtual;
  end;
  TTextInputCallbacks = object(UIBASE.TTextInput)
    procedure Draw(Image: Pointer); virtual;
  end;
  TListCallbacks = object(UIBASE.TBitmapList)
    procedure Draw(Image: Pointer); virtual;
    procedure OnSelectionChange; virtual;
  end;
  TExtendedToggleCallbacks = object(UIBASE.TExtendedBitmapToggle)
    procedure Draw(Image: Pointer); virtual;
    procedure OnStateChange; virtual;
  end;
{$IFDEF EXPANDED}
  { Scenario selectors use the native narrow caption inset; no fields added. }
  TScenarioToggleCallbacks = object(UIBASE.TExtendedBitmapToggle)
    procedure Draw(Image: Pointer); virtual;
    procedure OnStateChange; virtual;
  end;
{$ENDIF}
  TSliderCallbacks = object(UIBASE.TBitmapSlider)
    procedure OnArrowPress; virtual;
    procedure OnRelease; virtual;
    procedure OnPageStep; virtual;
  end;
  TButtonCallbacks = object(UIBASE.TBitmapButton)
    procedure Draw(Image: Pointer); virtual;
    function HandleMouseDown(PointerX, PointerY: Word; Image: Pointer): Boolean; virtual;
    function HandleMouseUp(PointerX, PointerY: Word; Image: Pointer): Boolean; virtual;
  end;
  TRegionStatisticsRow = UIBASE.TRegionStatisticsRow;
  PRegionStatisticsRow = UIBASE.PRegionStatisticsRow;
  TRegionStatistics = UIBASE.TRegionStatistics;
  PRegionStatistics = UIBASE.PRegionStatistics;
  TGlobalStatistics = UIBASE.TGlobalStatistics;
  PGlobalStatistics = UIBASE.PGlobalStatistics;
  PWordValue = ^Word;
function ComputePlayerRatingScore(ActorIndex: Word): LongInt;
procedure PlacePalmTree(TileY, TileX: Word);
procedure PlaceTouristTile(TileY, TileX: Word; OwnerIndex: Byte);
procedure ClearTouristTileAtPosition(Position: LongInt);
procedure UpdatePalmTreeGrowth;
procedure RepairBuilding(Item: Pointer; Actor: Byte);
procedure PayForConstructionSpeedup(ConstructionItem: Pointer; Actor: Byte);
function StepPriceUp(Price: LongInt; Kind: Byte): LongInt;
function StepPriceDown(Price: LongInt): LongInt;
function StepFeeUp(Fee: LongInt): LongInt;
function StepFeeDown(Fee: LongInt): LongInt;
function FindClearRegionRoadTileDistance(MaxRadius, MinX, MinY, MaxX, MaxY: SmallInt; FoundX, FoundY: PWordValue): Word;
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

{$I DATEN.INC}

implementation

{$IFDEF EXPANDED}
uses {$IFDEF PLUS}ACHIEVE, {$ENDIF}
  DIALOGS, SESSION, MODEBAR, DUMMY, HELP, ABRECHNE, BACKGROU, MIDIPLAY, BAUMENU, SCHIRM, ENDE, TIMEEVNT,
  AUKTION, WASNUN, PAUSE, SABOTAGE, GFX, INFOBOXU, GAMELOAD, DATMENU, KOMPASS, MONITOR, DARSTELL,
  START, LADEN, WAVEFX, OPTIONEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, ANIM, SOUND,
  MAP, UEMAP2;
{$ELSE}
uses BACKGROU, DUMMY, ABRECHNE, MODEBAR, TIMEEVNT, BAUMENU, MIDIPLAY, MAPCURS, SCHIRM, ENDE,
  AUKTION, SABOTAGE, GFX, GAMELOAD, INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL, START, LADEN,
  OPTIONEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, WASNUN, PAUSE, HELP, ANIM, SOUND,
  WAVEFX, MAP, UEMAP2;
{$ENDIF}

type
  TSessionControlTable = array[0..16] of TControl;
  PSessionControlTable = ^TSessionControlTable;

var
  BuildMenuForm: BAUMENU.TBaumenue absolute MAP.BuildMenuFormPtr;
  MainScreenForm: SCHIRM.THauptschirm absolute MAP.MainScreenFormPtr;
  FinanceMenuForm: GELDMENU.TGeldmenuform absolute MAP.FinanceMenuFormPtr;
  OverviewMapForm: UEMAP2.TUebersichtsmap2 absolute MAP.OverviewMapFormPtr;
  BackgroundForm: BACKGROU.THintergrund absolute MAP.BackgroundFormPtr;

{$IFDEF PLUS}
function HumanCompanies: Byte;
begin
  HumanCompanies := 1 + Ord(LanMatch and not LanCoop);
end;

function IsHumanCompany(Actor: Byte): Boolean;
begin
  IsHumanCompany := (Actor >= 1) and (Actor <= HumanCompanies);
end;

function LanCompanyName(Actor: Byte): string;
begin
  if MAP.LocaleMode = MAP.LocaleGerman then LanCompanyName := 'Spieler ' + IntToStr(Actor)
  else LanCompanyName := 'Player ' + IntToStr(Actor);
end;

function CleanPlayerName(const Name: string): string;
var
  I: Integer;
begin
  Result := '';
  for I := 1 to Length(Name) do
    if (Name[I] >= ' ') and (Name[I] <> #127) then Result := Result + Name[I];
  Result := Trim(Copy(Trim(Result), 1, SizeOf(LanPlayerName) - 1));
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x00021e06 }
{ ADDRESS: ERWEITERT 0x00021e18 }
{ ADDRESS: MAIN 0x00020faa }
function ComputePlayerRatingScore(ActorIndex: Word): LongInt;
var
  Score: LongInt;
begin
  Score := GFX.MinInt32(100, GFX.MaxInt32(0,
    (GFX.MinInt32(100, GFX.MaxInt32(0, LongInt(MAP.ActorStatusPtr^.Ratings[1]))) +
      GFX.MinInt32(100, GFX.MaxInt32(0,
          FinanceMenuForm.SumRecentFinanceHistory(1) div 1800)) +
      GFX.MinInt32(100, GFX.MaxInt32(0, ABRECHNE.ComputeActorNetWorth(1) div 90000))) div 3));
  if PlayerRatingPenaltyFlag <> 0 then
    Score := GFX.MaxInt32(Score div 2, GFX.MaxInt32(0, Score - 10));
  case EconomyDifficulty of
    EconomyDifficultyEasy: Score := GFX.MaxInt32(Score div 2, GFX.MaxInt32(0, Score - 20));
    EconomyDifficultyNormal: Score := GFX.MaxInt32(Score div 2, GFX.MaxInt32(0, Score - 10));
  end;
  ComputePlayerRatingScore := Score;
end;

{ ADDRESS: ENGLISH 0x00021f85 }
{ ADDRESS: ERWEITERT 0x00021f97 }
{ ADDRESS: MAIN 0x00021129 }
procedure PlacePalmTree(TileY, TileX: Word);
var
  Region: Pointer;
begin
  Region := SCHLUSS.FindRegionById(GFX.GetRegionIdAtCell(TileX, TileY));
  Inc(SCHLUSS.PRegionState(Region)^.PalmAndFootprintCount);
  MAP.StructureTileKindMap^[TileX, TileY] := MAP.PalmTreeTileKind;
  GFX.ApplyTileCoarseMapEffect(TileX, TileY, MAP.PalmTreeTileKind, 0);
  MAP.TileVisualVariantMap^[TileX, TileY] :=
    MAP.TileVisualVariantMap^[TileX, TileY] *
    Word(GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[MAP.PalmTreeTileKind].FramePeriod) + 8;
  DARSTELL.RedrawMapRect(TileX, TileY, 1, 1);
  OverviewMapForm.RefreshOverviewChangedArea(
    TileX, TileY, {$IFDEF WIN32}TileX, TileY{$ELSE}1, 1{$ENDIF});
end;

{ ADDRESS: ENGLISH 0x00022029 }
{ ADDRESS: ERWEITERT 0x0002203b }
{ ADDRESS: MAIN 0x000211cd }
procedure PlaceTouristTile(TileY, TileX: Word; OwnerIndex: Byte);
begin
  MAP.StructureTileKindMap^[TileX, TileY] := MAP.TouristTileKind;
  MAP.TileVisualVariantMap^[TileX, TileY] :=
    Random(GFX.PFootprintViews(MAP.TileRenderDefinitionsPtr)^[MAP.TouristTileKind].VariantCount);
  DARSTELL.RedrawMapRect(TileX, TileY, 1, 1);
  OverviewMapForm.RefreshOverviewChangedArea(
    TileX, TileY, {$IFDEF WIN32}TileX, TileY{$ELSE}1, 1{$ENDIF});
end;

{ ADDRESS: ENGLISH 0x0002208b }
{ ADDRESS: ERWEITERT 0x0002209d }
{ ADDRESS: MAIN 0x0002122f }
procedure ClearTouristTileAtPosition(Position: LongInt);
begin
  MAP.StructureTileKindMap^[GFX.TMapPoint(Position).X, GFX.TMapPoint(Position).Y] :=
    MAP.EmptyStructureTileKind;
  MAP.TileVisualVariantMap^[GFX.TMapPoint(Position).X, GFX.TMapPoint(Position).Y] := Random(1);
  MAP.TileOwnerIdMap^[GFX.TMapPoint(Position).X, GFX.TMapPoint(Position).Y] := 0;
  DARSTELL.RedrawMapRect(GFX.TMapPoint(Position).X, GFX.TMapPoint(Position).Y, 1, 1);
  OverviewMapForm.RefreshOverviewPlacementArea(
    GFX.TMapPoint(Position).X, GFX.TMapPoint(Position).Y,
    {$IFDEF WIN32}GFX.TMapPoint(Position).X, GFX.TMapPoint(Position).Y{$ELSE}1, 1{$ENDIF});
end;

{ ADDRESS: ENGLISH 0x000220fa }
{ ADDRESS: ERWEITERT 0x0002210c }
{ ADDRESS: MAIN 0x0002129e }
procedure UpdatePalmTreeGrowth;
var
  TileX, TileY, SampleIndex: Integer;
  PalmTile: GFX.TSignedMapPoint;
begin
  for SampleIndex := 1 to 30 do
  begin
    TileX := Random(MAP.LastMapTileIndex);
    TileY := Random(MAP.LastMapTileIndex);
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
          MAP.StructureTileKindMap^[TileX, TileY] := MAP.EmptyStructureTileKind;
          GFX.ApplyTileCoarseMapEffectAndRedraw(TileX, TileY, MAP.PalmTreeTileKind, 1);
        end;
      end;
      DARSTELL.RedrawMapRect(TileX, TileY, 1, 1);
    end
    else if MAP.StructureTileKindMap^[TileX, TileY] = MAP.EmptyStructureTileKind then
      if MAP.TerrainBaseKindMap^[TileX, TileY] in PalmGrowthTerrainKinds then
        if Random(100) < 30 then
        begin
          PalmTile.X := TileX;
          PalmTile.Y := TileY;
          PlacePalmTree(PalmTile.Y, PalmTile.X);
        end;
  end;
end;

{ ADDRESS: ENGLISH 0x0002228e }
{ ADDRESS: ERWEITERT 0x000222a0 }
{ ADDRESS: MAIN 0x00021432 }
procedure TButtonCallbacks.Draw(Image: Pointer);
begin
  inherited Draw(Image);
  if Pressed <> 0 then
    GFX.DrawBitmapText(Image, FontIndex, Left + 1, (Height - 14) div 2 + Top + 1, Width, 0, TextAlignCenter, Text)
  else
    GFX.DrawBitmapText(Image, FontIndex, Left, (Height - 14) div 2 + Top, Width, 0, TextAlignCenter, Text);
end;

{ ADDRESS: ENGLISH 0x0002231d }
{ ADDRESS: ERWEITERT 0x0002232f }
{ ADDRESS: MAIN 0x000214c1 }
function TButtonCallbacks.HandleMouseDown(PointerX, PointerY: Word; Image: Pointer): Boolean;
begin
  if inherited HandleMouseDown(PointerX, PointerY, Image) then
  begin
    PlaySoundEffect(SoundButtonHigh);
    HandleMouseDown := True;
  end
  else
    HandleMouseDown := False;
end;

{ ADDRESS: ENGLISH 0x00022353 }
{ ADDRESS: ERWEITERT 0x00022365 }
{ ADDRESS: MAIN 0x000214f7 }
function TButtonCallbacks.HandleMouseUp(PointerX, PointerY: Word; Image: Pointer): Boolean;
begin
  if inherited HandleMouseUp(PointerX, PointerY, Image) then
  begin
    PlaySoundEffect(SoundButtonLow);
    HandleMouseUp := True;
  end
  else
    HandleMouseUp := False;
end;

{ ADDRESS: ENGLISH 0x00022389 }
{ ADDRESS: ERWEITERT 0x0002239b }
{ ADDRESS: MAIN 0x0002152d }
procedure TLabelCallbacks.Draw(Image: Pointer);
begin
  inherited Draw(Image);
  GFX.DrawBitmapText(Image, FontIndex, Left, Top + 2, Width, 0, TextAlignment, Text);
end;

{ ADDRESS: ENGLISH 0x000223ce }
{ ADDRESS: ERWEITERT 0x000223e0 }
{ ADDRESS: MAIN 0x00021572 }
procedure TToggleCallbacks.Draw(Image: Pointer);
begin
  inherited Draw(Image);
  GFX.DrawBitmapText(Image, FontIndex, Left + Height + 16, (Height - 12) div 2 + Top,
    Width - Height - 3, 0, TextAlignment, Text);
end;

{ ADDRESS: ENGLISH 0x0002242e }
{ ADDRESS: ERWEITERT 0x00022440 }
{ ADDRESS: MAIN 0x000215d2 }
procedure TToggleCallbacks.OnStateChange;
begin
  inherited OnStateChange;
  PlaySoundEffect(SoundButtonMid);
end;

{ ADDRESS: ENGLISH 0x00022446 }
{ ADDRESS: ERWEITERT 0x00022458 }
{ ADDRESS: MAIN 0x000215ea }
procedure TExtendedToggleCallbacks.Draw(Image: Pointer);
begin
  inherited Draw(Image);
  if Selected <> 0 then
    GFX.DrawBitmapText(Image, SelectedFontIndex, Left + Height + 16, (Height - 12) div 2 + Top,
      Width - Height - 3, 0, TextAlignment, Text)
  else
    GFX.DrawBitmapText(Image, FontIndex, Left + Height + 16, (Height - 12) div 2 + Top,
      Width - Height - 3, 0, TextAlignment, Text);
end;

{ ADDRESS: ENGLISH 0x000224f9 }
{ ADDRESS: ERWEITERT 0x0002250b }
{ ADDRESS: MAIN 0x0002169d }
procedure TExtendedToggleCallbacks.OnStateChange;
begin
  inherited OnStateChange;
  PlaySoundEffect(SoundButtonMid);
end;

{$IFDEF EXPANDED}
{ ADDRESS: ENGLISH 0x00022511 }
{ ADDRESS: ERWEITERT 0x00022523 }
procedure TScenarioToggleCallbacks.Draw(Image: Pointer);
begin
  inherited Draw(Image);
  if Selected <> 0 then
    GFX.DrawBitmapText(Image, SelectedFontIndex, Left + Height + 5, (Height - 12) div 2 + Top,
      Width - Height - 3, 0, TextAlignment, Text)
  else
    GFX.DrawBitmapText(Image, FontIndex, Left + Height + 5, (Height - 12) div 2 + Top,
      Width - Height - 3, 0, TextAlignment, Text);
end;

{ ADDRESS: ENGLISH 0x000225c4 }
{ ADDRESS: ERWEITERT 0x000225d6 }
procedure TScenarioToggleCallbacks.OnStateChange;
begin
  inherited OnStateChange;
  PlaySoundEffect(SoundButtonMid);
end;
{$ENDIF}

{ ADDRESS: ENGLISH 0x000225dc }
{ ADDRESS: ERWEITERT 0x000225ee }
{ ADDRESS: MAIN 0x000216b5 }
procedure TAlternateToggleCallbacks.Draw(Image: Pointer);
begin
  inherited Draw(Image);
  GFX.DrawBitmapText(Image, FontIndex, Left + Height + 16, (Height - 12) div 2 + Top,
    Width - Height - 3, 0, TextAlignment, Text);
end;

{ ADDRESS: ENGLISH 0x0002263c }
{ ADDRESS: ERWEITERT 0x0002264e }
{ ADDRESS: MAIN 0x00021715 }
procedure TAlternateToggleCallbacks.OnStateChange;
begin
  inherited OnStateChange;
  PlaySoundEffect(SoundButtonMid);
end;

{ ADDRESS: ENGLISH 0x00022656 }
{ ADDRESS: ERWEITERT 0x00022668 }
{ ADDRESS: MAIN 0x0002172f }
procedure TTextInputCallbacks.Draw(Image: Pointer);
var
  DisplayText: string;
begin
  inherited Draw(Image);
  if Focused <> 0 then
  begin
    DisplayText := Text;
    Insert('|', DisplayText, Cursor + 1);
    GFX.DrawBitmapText(Image, ActiveFontIndex, Left, (Height - 12) div 2 + Top, Width, 0, TextAlignCenter, DisplayText);
  end
  else
    GFX.DrawBitmapText(Image, InactiveFontIndex, Left, (Height - 12) div 2 + Top, Width, 0, TextAlignCenter, Text);
end;

{ ADDRESS: ENGLISH 0x00022717 }
{ ADDRESS: ERWEITERT 0x00022729 }
{ ADDRESS: MAIN 0x000217f0 }
procedure TSliderCallbacks.OnArrowPress;
begin
  inherited OnArrowPress;
  PlaySoundEffect(SoundButtonHigh);
end;

{ ADDRESS: ENGLISH 0x0002272f }
{ ADDRESS: ERWEITERT 0x00022741 }
{ ADDRESS: MAIN 0x00021808 }
procedure TSliderCallbacks.OnRelease;
begin
  inherited OnRelease;
  PlaySoundEffect(SoundButtonLow);
end;

{ ADDRESS: ENGLISH 0x00022747 }
{ ADDRESS: ERWEITERT 0x00022759 }
{ ADDRESS: MAIN 0x00021820 }
procedure TSliderCallbacks.OnPageStep;
begin
  inherited OnPageStep;
  PlaySoundEffect(SoundButtonMid);
end;

{ ADDRESS: ENGLISH 0x0002275f }
{ ADDRESS: ERWEITERT 0x00022771 }
{ ADDRESS: MAIN 0x00021838 }
procedure TListCallbacks.Draw(Image: Pointer);
type
  { One element suffices to scale by the 256-byte record-string size.
    A lower bound of 1 gives base + (ItemIndex-1)*256 via native shl 8 then
    add $FF00, without a dec before shifting. }
  TStrVec = array[1..1] of string;
  PStrVec = ^TStrVec;
var
  ItemIndex: Integer;
  VisibleRow: Word;
begin
  inherited Draw(Image);
  VisibleRow := 0;
  for ItemIndex := FirstVisibleIndex to
    Integer(MinInt32(LongInt(FirstVisibleIndex + VisibleCapacity - 1), LongInt(ItemCount))) do
  begin
    if ItemIndex = SelectedIndex then
      DrawBitmapText(Image, Word(SelectedFontIndex), Left,
        VisibleRow * Word(RowHeight) + Word(Top),
        Width, 0, TextAlignCenter, PStrVec(Items)^[ItemIndex])
    else
      DrawBitmapText(Image, Word(NormalFontIndex), Left,
        VisibleRow * Word(RowHeight) + Word(Top),
        Width, 0, TextAlignCenter, PStrVec(Items)^[ItemIndex]);
    Inc(VisibleRow);
  end;
end;

{ ADDRESS: ENGLISH 0x00022840 }
{ ADDRESS: ERWEITERT 0x00022852 }
{ ADDRESS: MAIN 0x00021919 }
procedure TListCallbacks.OnSelectionChange;
begin
  inherited OnSelectionChange;
  PlaySoundEffect(SoundButtonMid);
end;

{ ADDRESS: ENGLISH 0x00022858 }
{ ADDRESS: ERWEITERT 0x0002286a }
{ ADDRESS: MAIN 0x00021931 }
procedure RepairBuilding(Item: Pointer; Actor: Byte);
type
  TRepairItemView = packed record
    Kind: Byte;
    Reserved: array[0..1] of Byte;
    Position: LongInt;
    Condition: Byte;
  end;
  PRepairItemView = ^TRepairItemView;
begin
  with PRepairItemView(Item)^ do
    if WORLDOBJ.GetActorBalance(Actor) >= ABRECHNE.ComputeBuildingRepairCost(Kind, Condition) then
    begin
      WORLDOBJ.AdjustActorBalance(-ABRECHNE.ComputeBuildingRepairCost(Kind, Condition), Actor);
      if Actor = ActiveCompany then
      begin
        FinanceMenuForm.AddFinanceAccountValue(
          FinanceAccountPeriodLast, -ABRECHNE.ComputeBuildingRepairCost(Kind, Condition));
        ANIM.SpawnFloatingValueIndicator(Position, ABRECHNE.ComputeBuildingRepairCost(Kind, Condition));
      end;
      Condition := MAP.FullBuildingCondition;
    end
    else if Actor = ActiveCompany then
      GFX.ShowStatusMessage(MAP.StatusPlayerCannotAfford);
end;

{ ADDRESS: ENGLISH 0x00022918 }
{ ADDRESS: ERWEITERT 0x0002292a }
{ ADDRESS: MAIN 0x000219f1 }
procedure PayForConstructionSpeedup(ConstructionItem: Pointer; Actor: Byte);
const
  SpeedupPrice = 5000;
begin
  if WORLDOBJ.GetActorBalance(Actor) >= SpeedupPrice then
    with SCHLUSS.PPlacementNode(ConstructionItem)^ do
    begin
      SignedTicksRemaining :=
        GFX.MinInt32(LongInt(SignedTicksRemaining),
          GFX.MaxInt32(LongInt(SignedTicksRemaining - 10),
            GFX.ClampNonNegative(LongInt((SignedTicksRemaining -
                  MAP.BuildingAttributesPtr^[Kind].InitialCountdown div 4) div 2)) +
              LongInt(MAP.BuildingAttributesPtr^[Kind].InitialCountdown div 4)));
      WORLDOBJ.AdjustActorBalance(-SpeedupPrice, Actor);
{$IFDEF PLUS}
      ACHIEVE.OnRushOrder(Actor);
{$ENDIF}
      if Actor = ActiveCompany then
      begin
        FinanceMenuForm.AddFinanceAccountValue(FinanceAccountPeriodLast, -SpeedupPrice);
        ANIM.SpawnFloatingValueIndicator(PackedPosition, SpeedupPrice);
      end;
    end
  else if Actor = ActiveCompany then
    GFX.ShowStatusMessage(MAP.StatusPlayerCannotAfford);
end;

{ ADDRESS: ENGLISH 0x00022a09 }
{ ADDRESS: ERWEITERT 0x00022a1b }
{ ADDRESS: MAIN 0x00021ae2 }
function StepPriceUp(Price: LongInt; Kind: Byte): LongInt;
var
  SteppedPrice: LongInt;
begin
  if Price < 640 then
    SteppedPrice := Price + 40
  else if Price < 2560 then
    SteppedPrice := Price + 160
  else if Price < 10240 then
    SteppedPrice := Price + 640
  else if Price < 40960 then
    SteppedPrice := Price + 2560
  else if Price < 163840 then
    SteppedPrice := Price + 10240
  else
    SteppedPrice := GFX.MinInt32(1000000, Price + 40960);
  case MAP.BuildingAttributesPtr^[Kind].ClassID of
    MAP.AirportBuildingClassId, MAP.HarborBuildingClassId, MAP.UtilityBuildingClassId:
      SteppedPrice := GFX.MinInt32(SteppedPrice, MAP.BuildingPricesPtr^[Kind].RevenueRate);
  else
    if Kind in RevenueRateCappedBuildingKinds then
      SteppedPrice := GFX.MinInt32(SteppedPrice, MAP.BuildingPricesPtr^[Kind].RevenueRate)
    else
      SteppedPrice := GFX.MinInt32(SteppedPrice, MAP.BuildingPricesPtr^[Kind].RevenueRate * 3);
  end;
  StepPriceUp := SteppedPrice;
end;

{ ADDRESS: ENGLISH 0x00022bad }
{ ADDRESS: ERWEITERT 0x00022bbf }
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

{ ADDRESS: ENGLISH 0x00022c89 }
{ ADDRESS: ERWEITERT 0x00022c9b }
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

{ ADDRESS: ENGLISH 0x00022d2c }
{ ADDRESS: ERWEITERT 0x00022d3e }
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
{ ADDRESS: ENGLISH 0x00022dcc }
{ ADDRESS: ERWEITERT 0x00022dde }
{ ADDRESS: MAIN 0x00021ea5 }
function AreMapTileLayersClear(TileX, TileY: Word): Boolean;
begin
  if IsValidMapPoint(TileX, TileY) then
    AreMapTileLayersClear := (MAP.PrimaryActorTileStateMap^[TileX, TileY] = EmptyActorTileState) and
      (MAP.SecondaryActorTileStateMap^[TileX, TileY] = EmptyActorTileState)
  else
    AreMapTileLayersClear := False;
end;

{ ADDRESS: ENGLISH 0x00022e21 }
{ ADDRESS: ERWEITERT 0x00022e33 }
{ ADDRESS: MAIN 0x00021efa }
function IsClearRegionRoadTile(RegionId, TileX, TileY: Word): Boolean;
begin
  IsClearRegionRoadTile := (GetRegionRoadOrBridgeFlag(RegionId, TileX, TileY) <> 0) and AreMapTileLayersClear(TileX, TileY);
end;

{ ADDRESS: ENGLISH 0x00022e54 }
{ ADDRESS: ERWEITERT 0x00022e66 }
{ ADDRESS: MAIN 0x00021f2d }
function IsClearFlatWaterTile(TileX, TileY: Word): Boolean;
begin
  if IsValidMapPoint(TileX, TileY) then
    IsClearFlatWaterTile := (MAP.TerrainBaseKindMap^[TileX, TileY] = MAP.WaterTerrainKind) and
      (MAP.TerrainSlopeKindMap^[TileX, TileY] = MAP.FlatTerrainSlopeKind) and AreMapTileLayersClear(TileX, TileY)
  else
    IsClearFlatWaterTile := False;
end;
{$F+}

{ ADDRESS: ENGLISH 0x00022eb6 }
{ ADDRESS: ERWEITERT 0x00022ec8 }
{ ADDRESS: MAIN 0x00021f8f }
function FindClearRegionRoadTileDistance(MaxRadius, MinX, MinY, MaxX, MaxY: SmallInt; FoundX, FoundY: PWordValue): Word;
var
  RegionId, TileX, TileY, Radius: SmallInt;
  Found: Byte;
begin
  RegionId := GetRegionIdAtCell(MinX, MinY);
  Found := 0;
  Radius := 1;
  { kept: each inner loop's first "if Found = 0" test is always true; dropping it changes the generated code. }
  while (Found = 0) and (Radius <= MaxRadius) do
  begin
    TileX := MinX - Radius;
    while (Found = 0) and (MaxX + Radius >= TileX) do
    begin
      if Found = 0 then
      begin
        TileY := MinY - Radius;
        if IsClearRegionRoadTile(RegionId, TileX, TileY) then
        begin
          Found := 1;
          FindClearRegionRoadTileDistance := Radius;
        end;
      end;
      if Found = 0 then
      begin
        TileY := MaxY + Radius;
        if IsClearRegionRoadTile(RegionId, TileX, TileY) then
        begin
          Found := 1;
          FindClearRegionRoadTileDistance := Radius;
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
        if IsClearRegionRoadTile(RegionId, TileX, TileY) then
        begin
          Found := 1;
          FindClearRegionRoadTileDistance := Radius;
        end;
      end;
      if Found = 0 then
      begin
        TileX := MaxX + Radius;
        if IsClearRegionRoadTile(RegionId, TileX, TileY) then
        begin
          Found := 1;
          FindClearRegionRoadTileDistance := Radius;
        end;
      end;
      if Found = 0 then
        Inc(TileY);
    end;
    Inc(Radius);
  end;
  if Found = 0 then
    FindClearRegionRoadTileDistance := TileDistanceNotFound
  else
  begin
    FoundX^ := TileX;
    FoundY^ := TileY;
  end;
end;

{ ADDRESS: ENGLISH 0x00023007 }
{ ADDRESS: ERWEITERT 0x00023019 }
{ ADDRESS: MAIN 0x000220e0 }
function FindClearFlatWaterTileDistance(MaxRadius, MinX, MinY, MaxX, MaxY: SmallInt; FoundX, FoundY: PWordValue): Word;
var
  RegionId, TileX, TileY, Radius: SmallInt;
  Found: Byte;
begin
  RegionId := GetRegionIdAtCell(MinX, MinY);
  Found := 0;
  Radius := 1;
  { kept: each inner loop's first "if Found = 0" test is always true; dropping it changes the generated code. }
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

{ ADDRESS: ENGLISH 0x0002314c }
{ ADDRESS: ERWEITERT 0x0002315e }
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

{ ADDRESS: ENGLISH 0x000232fd }
{ ADDRESS: ERWEITERT 0x0002330f }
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

const
  StatsCategoryPowerPlant = 7;
  StatsCategorySewagePlant = 8;
  StatsCategoryNone = 10;

{ ADDRESS: ENGLISH 0x000233ba }
{ ADDRESS: ERWEITERT 0x000233cc }
{ ADDRESS: MAIN 0x00022493 }
function GetTileStatisticsCategory(TileKind: Byte): Byte;
begin
  case ClassCategories[MAP.BuildingAttributesPtr^[TileKind].ClassID] of
    1..2:
      if (MAP.BuildingAttributesPtr^[TileKind].ClassID >= 2) and
        (MAP.BuildingAttributesPtr^[TileKind].ClassID <= MAP.HarborBuildingClassId) then
        GetTileStatisticsCategory :=
          ClassSlotIndices[MAP.BuildingAttributesPtr^[TileKind].ClassID]
      else if MAP.BuildingAttributesPtr^[TileKind].ClassID = MAP.UtilityBuildingClassId then
        case TileKind of
          28: GetTileStatisticsCategory := 9;
          MAP.PowerPlantTileKind: GetTileStatisticsCategory := StatsCategoryPowerPlant;
          MAP.SewagePlantTileKind: GetTileStatisticsCategory := StatsCategorySewagePlant;
        else
          GetTileStatisticsCategory := StatsCategoryNone;
        end
      else
        GetTileStatisticsCategory := StatsCategoryNone;
  else
    GetTileStatisticsCategory := StatsCategoryNone;
  end;
end;

{ ADDRESS: ENGLISH 0x00023474 }
{ ADDRESS: ERWEITERT 0x00023486 }
{ ADDRESS: MAIN 0x0002254d }
procedure SetMapOrientation(Orientation: Byte);
begin
  ANIM.ClearToolPreviewActors;
  OverviewMapForm.EraseOverviewViewportOutline;
  MapFacing := ShortInt(Orientation);
  MainScreenForm.SetScrollCoordinatesFromViewportOrigin;
  MapOrientationSetFlag := 1;
  MainScreenForm.RefreshMainMapScrollbars;
  MainScreenForm.RedrawMainMap;
  ANIM.RenderAnimationFrame;
  OverviewMapForm.DrawOverviewViewportOutline;
  OverviewMapForm.MapBild.Refresh;
  if BuildMenuForm.ActiveToolLayoutShown <> 0 then
    BuildMenuForm.RefreshSelectedBuildingPreview;
end;

{ ADDRESS: ENGLISH 0x00023582 }
{ ADDRESS: ERWEITERT 0x00023594 }
{ ADDRESS: MAIN 0x000225dc }
procedure ReturnToStartMenu;
var
  WindowIndex: ShortInt;
{$IFDEF EXPANDED}
  RequiredMediaPresent: Boolean;
  MessageText: string;
{$ENDIF}
begin
  MONITOR.SaveGameToFile(MAP.MapDirectory + 'Last.map');
{$IFDEF PLUS}
  if LanGuest then
  begin
    Application.Terminate;
    Exit;
  end;
{$ENDIF}
  for WindowIndex := WindowIndexAuction to WindowIndexOverviewMap do
    if (WindowIndex <> WindowIndexPause) and (WindowIndex <> WindowIndexOptions) then
      PStateWindows(@MAP.WindowUiState.References)^[WindowIndex].Hide;
  ReleaseGameSession;
  TControl(MAP.BackgroundFormPtr).Refresh;
{$IFDEF EXPANDED}
  repeat
    RequiredMediaPresent := True;
    if not FileExists(MAP.MovieDirectory + 'surfwm.avi') then
    begin
      RequiredMediaPresent := False;
      case {$IFDEF PLUS}MAP.LocaleMode{$ELSE}Byte(MAP.BuildLocale){$ENDIF} of
        MAP.LocaleGerman: MessageText := 'Bitte legen Sie die HOLIDAY ISLAND CD in das CD-Rom Laufwerk.';
        MAP.LocaleFrench: MessageText := 'Please put the HOLIDAY ISLAND CD in the CD-Rom Drive.';
        MAP.LocaleAmerican, MAP.LocaleBritish: MessageText := 'Please put the HOLIDAY ISLAND CD in the CD-Rom Drive.';
      end;
      if Dialogs.MessageDlg(MessageText, Dialogs.mtInformation, [Dialogs.mbOK, Dialogs.mbCancel], 0) = Controls.mrCancel then
        Halt(0);
    end;
  until RequiredMediaPresent;
{$ENDIF}
  MONITOR.InitializeSessionOptions;
{$IFDEF PLUS}
  TControl(MAP.BackgroundFormPtr).Show;
{$ENDIF}
  InitializeGameResources;
  BackgroundForm.MusikMediaPlayer.FileName := MAP.MusicDirectory + 'holiday.mid';
{$IFDEF WIN32}
  if BACKGROU.TryOpenMidiPlayer then BACKGROU.PlayOpenMidiPlayer;
{$ELSE}
  BackgroundForm.MusikMediaPlayer.Open;
  BackgroundForm.MusikMediaPlayer.Play;
{$ENDIF}
{$IFDEF EXPANDED}
  TControl(MAP.BackgroundFormPtr).Enabled := False;
  BackgroundForm.backgroundimage.Enabled := False;
{$ELSE}
  TControl(MAP.BackgroundFormPtr).Enabled := True;
{$ENDIF}
  MAP.StartFormPtr := Pointer(START.TStartform.Create(Application));
  START.TStartform(MAP.StartFormPtr).InitializeStartWindow;
  START.TStartform(MAP.StartFormPtr).ShowStartWindow;
  TControl(MAP.StartFormPtr).Enabled := True;
end;

{ ADDRESS: ENGLISH 0x00023744 }
{ ADDRESS: ERWEITERT 0x00023756 }
{ ADDRESS: MAIN 0x000226ea }
procedure RestoreMainMapScrollbarBackgrounds;
begin
  MainScreenForm.RestoreMapScrollbarBackgrounds;
end;

{ ADDRESS: ENGLISH 0x00023754 }
{ ADDRESS: ERWEITERT 0x00023766 }
{ ADDRESS: MAIN 0x000226fa }
procedure RefreshGameWindowState;
begin
{$IFDEF WIN32}
  if MusicOptionsView.Enabled = 0 then BACKGROU.CloseOpenMidiPlayer
  else BACKGROU.TryOpenMidiPlayer;
{$ELSE}
  if MusicOptionsView.Enabled = 0 then
    BackgroundForm.MusikMediaPlayer.Close
  else
    BackgroundForm.MusikMediaPlayer.Open;
{$ENDIF}
  OverviewMapForm.ResetOverviewToLargeLayout;
  if BuildMenuForm.ActiveToolLayoutShown <> 0 then
    BuildMenuForm.RefreshBuildMenuForActiveTool;
  if TControl(MAP.CompassFormPtr).Height > 0 then
    KOMPASS.TKompassform(MAP.CompassFormPtr).RefreshCompassModeSelection;
  if FinanceMenuForm.FinanceValueToggle.Selected <>
    OwnerColorState.EndingAndFinanceFlags[FinanceAutoCompensationFlag] then
    FinanceMenuForm.FinanceValueToggle.Toggle(
      FinanceMenuForm.BildImage);
  FinanceMenuForm.RefreshFinanceSelection;
  MainScreenForm.SetScrollCoordinatesFromViewportOrigin;
  MainScreenForm.RefreshMainMapScrollbars;
  MainScreenForm.RedrawMainMap;
  WORLDOBJ.AdjustActorBalance(0, 1);
  GFX.DrawRightInfoText(GFX.PCalendarState(MAP.GameCalendar)^.FormatDate);
  DeactivateModeButton(ModeButtonNewsMonitor);
  RefreshModeButtonBar;
  MainScreenForm.Hauptbild.Refresh;
  MainScreenForm.MainCompassToggle.Draw(
    MainScreenForm.eckimage);
  TControl(MAP.MainScreenFormPtr).BringToFront;
end;

{ ADDRESS: ENGLISH 0x0002387a }
{ ADDRESS: ERWEITERT 0x0002388c }
{ ADDRESS: MAIN 0x00022820 }
procedure ApplyAudioAndRefreshWindows;
begin
{$IFDEF WIN32}
  if MusicOptionsView.Enabled = 0 then BACKGROU.CloseOpenMidiPlayer
  else if not BACKGROU.IsMidiPlayerOpen then
    if BACKGROU.TryOpenMidiPlayer then BACKGROU.PlayOpenMidiPlayer;
{$ENDIF}
  SetMidiOutputVolume(MAP.MidiVolumePercent);
  SetWaveOutputVolume(MAP.WaveEffectsVolume);
{$IFNDEF WIN32}
  if MusicOptionsView.Enabled = 0 then
  begin
    BackgroundForm.MusikMediaPlayer.Stop;
    BackgroundForm.MusikMediaPlayer.Close;
  end;
{$ENDIF}
  OverviewMapForm.ResetOverviewToLargeLayout;
  if BuildMenuForm.ActiveToolLayoutShown <> 0 then
    BuildMenuForm.RefreshBuildMenuForActiveTool;
  if TControl(MAP.CompassFormPtr).Height > 0 then
    KOMPASS.TKompassform(MAP.CompassFormPtr).RefreshCompassModeSelection;
  if FinanceMenuForm.FinanceValueToggle.Selected <>
    OwnerColorState.EndingAndFinanceFlags[FinanceAutoCompensationFlag] then
    FinanceMenuForm.FinanceValueToggle.Toggle(
      FinanceMenuForm.BildImage);
  FinanceMenuForm.RefreshFinanceSelection;
  MainScreenForm.SetScrollCoordinatesFromViewportOrigin;
  MainScreenForm.RefreshMainMapScrollbars;
  MainScreenForm.RedrawMainMap;
  WORLDOBJ.AdjustActorBalance(0, 1);
  GFX.DrawRightInfoText(GFX.PCalendarState(MAP.GameCalendar)^.FormatDate);
  DeactivateModeButton(ModeButtonNewsMonitor);
  RefreshModeButtonBar;
  MainScreenForm.Hauptbild.Refresh;
  TControl(MAP.MainScreenFormPtr).Enabled := True;
  MainScreenForm.MainCompassToggle.Draw(
    MainScreenForm.eckimage);
  TControl(MAP.MainScreenFormPtr).BringToFront;
  RestoreWindowEnabledStates;
end;

{ ADDRESS: ENGLISH 0x000239ca }
{ ADDRESS: ERWEITERT 0x000239dc }
{ ADDRESS: MAIN 0x00022970 }
procedure SaveAndDisableOtherWindows(KeepEnabledIndex: Word);
var
  WindowIndex: ShortInt;
begin
{$IFDEF PLUS}
  LanDialogOpen := LanMatch and (KeepEnabledIndex <> WindowIndexInfoBox); { a building's details are no dialog }
  ACHIEVE.DisableViewer;
{$ENDIF}
  for WindowIndex := WindowIndexAuction to WindowIndexOverviewMap do
    if (WindowIndex <> WindowIndexPause) and (WindowIndex <> WindowIndexOptions) then
    begin
      MAP.WindowUiState.EnabledStates[WindowIndex] :=
        Byte(PSessionControlTable(@MAP.WindowUiState.References)^[WindowIndex].Enabled);
      if WindowIndex <> ShortInt(KeepEnabledIndex) then
        PSessionControlTable(@MAP.WindowUiState.References)^[WindowIndex].Enabled := False;
    end;
end;

{ ADDRESS: ENGLISH 0x00023a26 }
{ ADDRESS: ERWEITERT 0x00023a38 }
{ ADDRESS: MAIN 0x000229cc }
procedure RestoreWindowEnabledStates;
var
  WindowIndex: ShortInt;
begin
{$IFDEF PLUS}
  LanDialogOpen := False;
  ACHIEVE.RestoreViewer;
{$ENDIF}
  for WindowIndex := WindowIndexAuction to WindowIndexOverviewMap do
    if (WindowIndex <> WindowIndexPause) and (WindowIndex <> WindowIndexOptions) then
      PSessionControlTable(@MAP.WindowUiState.References)^[WindowIndex].Enabled :=
        Boolean(MAP.WindowUiState.EnabledStates[WindowIndex]);
end;

{ ADDRESS: ENGLISH 0x00023a66 }
{ ADDRESS: ERWEITERT 0x00023a78 }
{ ADDRESS: MAIN 0x00022a0c }
procedure EnableGameWindowsIfUnblocked;
var
  WindowIndex: ShortInt;
begin
{$IFDEF PLUS}
  if LanDialogOpen then Exit;
{$ENDIF}
  if (INFOBOXU.TInfobox2(MAP.InfoBoxFormPtr).InfoBoxActive = 0) and not TControl(MAP.EndingFormPtr).Visible then
  begin
    for WindowIndex := WindowIndexAuction to WindowIndexOverviewMap do
      if (WindowIndex <> WindowIndexPause) and (WindowIndex <> WindowIndexOptions) then
        PSessionControlTable(@MAP.WindowUiState.References)^[WindowIndex].Enabled := True;
{$IFDEF PLUS}
    ACHIEVE.EnableViewer;
{$ENDIF}
  end;
end;

{ ADDRESS: ENGLISH 0x00023ab4 }
{ ADDRESS: ERWEITERT 0x00023ac6 }
{ ADDRESS: MAIN 0x00022a5a }
procedure RestoreAndFocusGameWindows;
var
  WindowIndex: ShortInt;
begin
  if (INFOBOXU.TInfobox2(MAP.InfoBoxFormPtr).InfoBoxActive = 0) and not TControl(MAP.EndingFormPtr).Visible then
  begin
    Application.Restore;
    Application.ProcessMessages;
    for WindowIndex := WindowIndexAuction to WindowIndexOverviewMap do
      if (WindowIndex <> WindowIndexPause) and (WindowIndex <> WindowIndexOptions) then
        PSessionControlTable(@MAP.WindowUiState.References)^[WindowIndex].BringToFront;
    PSessionControlTable(@MAP.WindowUiState.References)^[WindowIndexMainScreen].BringToFront;
{$IFDEF PLUS}
    { The two dialogs that the game's window would cover while it waits for them. }
    for WindowIndex := Screen.FormCount - 1 downto 0 do
      with Screen.Forms[WindowIndex] do
        if Visible and ((Screen.Forms[WindowIndex] is TOptionenform) or (Screen.Forms[WindowIndex] is TPauseform)) then
          BringToFront;
{$ENDIF}
  end;
end;

end.
