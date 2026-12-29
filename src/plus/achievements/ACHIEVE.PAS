unit ACHIEVE;
{ Local achievements engine, toast banner, and viewer window for Holiday Island Plus.
  Observes game state on a lightweight timer plus news/LAN callbacks so retail units need no extra ifdefs. }
interface

uses ACHSTORE;

procedure InitAchievements;
procedure ShutdownAchievements;
procedure OnSessionRelease;
procedure ResetBaseline;
procedure DisableViewer;
procedure RestoreViewer;
procedure EnableViewer;
procedure ToggleAchievementWindow;

procedure OnPalmPlanted(Actor: Byte);
procedure OnRushOrder(Actor: Byte);
procedure OnSabotageSuccess(Actor: Byte; Kind: ShortInt);
procedure OnNews(Kind, FirstName, SecondName: Word);
procedure OnLanOutcome(Coop: Boolean; Outcome: Byte);

implementation

uses Windows, Messages, Classes, Controls, ExtCtrls, Forms, Graphics, StdCtrls, SysUtils,
  ABRECHNE, AUKTION, DATEN, GELDMENU, GFX, LANSTATE, MAP, PLUSVIEW, SCHIRM, SCHLUSS, WORLDOBJ;

const
  PollIntervalMs = 250;
  ToastDurationMs = 4500;
  ToastWidth = 286;
  ToastHeight = 56;
  ToastMargin = 8;

  FnvOffsetBasis = $811C9DC5;
  FnvPrime = $01000193;
  HighScoreThreshold = 80;
  NetWorthMillion = 1000000;
  NetWorthTenMillion = 10000000;
  NetWorthHundredMillion = 100000000;
  FiveStarRatingThreshold = 95;
  MaxAdvertisingLevel = 7;
  CrowdPleaserTourists = 5000;
  TourismBoomTourists = 50000;
  EcoGuardianScore = 80;
  EcoGuardianTourists = 1000;
  ThreeWondersGoal = 3;

  KindZoo = 69;
  KindWaterPark = 70;
  KindCasino = 73;
  KindTheatre = 75;

  { BGR color constants }
  ColCardBg = $001C1914;
  ColCardBorder = $0042A8E8;
  ColRowBg = $00221E18;
  ColRowAlt = $001B1813;
  ColRowUnlocked = $001E281B;
  ColHeaderBg = $0015120E;
  ColBarTrack = $00342F28;
  ColGold = $0042B4F0;
  ColGoldDim = $00306E96;
  ColGreen = $0060D878;
  ColText = $00F0ECE4;
  ColMuted = $00A8A094;
  ColLockedDesc = $007C756A;
  ColLockedMeta = $006A645B;
  ColBadgeBg = $00322D25;

type
  TAchievementFilter = (afAll, afUnlocked, afLocked);

  TAchievementWatcher = class(TComponent)
  private
    Timer: TTimer;
    PollTicks: Integer;
    HaveBaseline: Boolean;
    LastScenario: ShortInt;
    LastYear: Word;
    LastScenarioWon, LastDisaster: Byte;
    LastLoan, LastBalance: LongInt;
    LastTerrainHash: LongWord;
    LastOwnedTiles: Integer;
    LastPlacementCount, LastDamagedCount, LastFullCount: Integer;
    procedure ResetBaseline;
    procedure OnPoll(Sender: TObject);
  public
    constructor CreateWatcher(AOwner: TComponent);
    destructor Destroy; override;
  end;

  TAchievementToast = class(TCustomControl)
  private
    Timer: TTimer;
    Buffer: Graphics.TBitmap;
    FontKicker, FontTitle, FontDesc, FontBadge: HFONT;
    Queue: array[0..AchievementCount - 1] of TAchievementId;
    QueueHead, QueueCount: Integer;
    CurrentId: TAchievementId;
    Showing, FDirty: Boolean;
    procedure EnsureResources;
    procedure RenderCard;
    procedure ShowNext;
    procedure OnHideTimer(Sender: TObject);
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure WMNCHitTest(var Message: TWMNCHitTest); message WM_NCHITTEST;
  protected
    procedure Paint; override;
  public
    procedure Enqueue(Id: TAchievementId);
    procedure ClearToast;
    destructor Destroy; override;
  end;

  TAchievementHeader = class(TCustomControl)
  private
    FontTitle, FontSub: HFONT;
    procedure EnsureFonts;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    procedure Paint; override;
  public
    destructor Destroy; override;
  end;

  TAchievementForm = class(TForm)
  private
    Header: TAchievementHeader;
    FilterButtons: array[TAchievementFilter] of TButton;
    CloseButton: TButton;
    ListBox: TListBox;
    Filter: TAchievementFilter;
    VisibleIds: array[0..AchievementCount - 1] of TAchievementId;
    VisibleCount: Integer;
    FontTitle, FontDesc, FontMeta: HFONT;
    procedure EnsureFonts;
    procedure ApplyLocalization;
    procedure RebuildList;
    procedure FilterClick(Sender: TObject);
    procedure CloseClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormHide(Sender: TObject);
    procedure ListDrawItem(Control: TWinControl; Index: Integer; Rect: TRect; State: TOwnerDrawState);
  public
    constructor CreateViewer(AOwner: TComponent);
    destructor Destroy; override;
    procedure RefreshView;
  end;

var
  Initialized: Boolean;
  ViewerSavedEnabled: Boolean;
  StorePath: AnsiString;
  Progress: TAchievementProgress;
  Watcher: TAchievementWatcher;
  Toast: TAchievementToast;
  Viewer: TAchievementForm;

function IsGerman: Boolean;
begin
  Result := MAP.LocaleMode = MAP.LocaleGerman;
end;

function AchievementTitle(Id: TAchievementId): AnsiString;
begin
  if IsGerman then Result := Achievements[Id].TitleDe
  else Result := Achievements[Id].TitleEn;
end;

function AchievementDesc(Id: TAchievementId): AnsiString;
begin
  if IsGerman then Result := Achievements[Id].DescDe
  else Result := Achievements[Id].DescEn;
end;

function CategoryName(Cat: TAchievementCategory): AnsiString;
begin
  if IsGerman then Result := CategoryNamesDe[Cat]
  else Result := CategoryNamesEn[Cat];
end;

function MakeFont(HeightPx, Weight: Integer): HFONT;
begin
  Result := CreateFont(-HeightPx, 0, 0, 0, Weight, 0, 0, 0, DEFAULT_CHARSET,
    OUT_TT_ONLY_PRECIS, CLIP_DEFAULT_PRECIS, ANTIALIASED_QUALITY,
    DEFAULT_PITCH or FF_SWISS, 'Tahoma');
end;

procedure FillSolid(DC: HDC; const R: TRect; Color: TColorRef);
var
  Brush: HBRUSH;
begin
  Brush := CreateSolidBrush(Color);
  if Brush <> 0 then
  begin
    FillRect(DC, R, Brush);
    DeleteObject(Brush);
  end;
end;

procedure FrameSolid(DC: HDC; const R: TRect; Color: TColorRef);
var
  Brush: HBRUSH;
begin
  Brush := CreateSolidBrush(Color);
  if Brush <> 0 then
  begin
    FrameRect(DC, R, Brush);
    DeleteObject(Brush);
  end;
end;

procedure DrawTextBox(DC: HDC; Font: HFONT; Color: TColorRef; const R: TRect; const Text: AnsiString; Flags: UINT);
var
  OldFont: HFONT;
  Box: TRect;
begin
  Box := R;
  OldFont := SelectObject(DC, Font);
  SetBkMode(DC, TRANSPARENT);
  SetTextColor(DC, Color);
  DrawText(DC, PChar(Text), Length(Text), Box, Flags);
  SelectObject(DC, OldFont);
end;

function CanEarnBase: Boolean;
begin
  Result := Initialized and PLUSVIEW.AchievementsEnabled and
    (DATEN.ScenarioStateFlags.CheatUsed = 0) and
    (DATEN.OwnerColorState.EndingAndFinanceFlags[DATEN.FreeBuildModeFlag] = 0);
end;

function CanEarnFor(Actor: Byte): Boolean;
begin
  Result := CanEarnBase and (Actor = DATEN.ActiveCompany) and
    (not DATEN.LanMatch or (not DATEN.LanGuest and not DATEN.LanCoop and not GFX.ActsForGuest));
end;

procedure EnsureToast;
var
  MainForm: SCHIRM.THauptschirm;
  MapImage: TImage;
  W, H, LeftPos, TopPos: Integer;
begin
  if MAP.MainScreenFormPtr = nil then Exit;
  MainForm := SCHIRM.THauptschirm(MAP.MainScreenFormPtr);
  MapImage := MainForm.Hauptbild;
  if MapImage = nil then Exit;
  W := ToastWidth * UIScale;
  H := ToastHeight * UIScale;
  if W > MapImage.Width - 2 * ToastMargin * UIScale then
    W := MapImage.Width - 2 * ToastMargin * UIScale;
  if W < 160 then W := 160;
  LeftPos := MapImage.Left + MapImage.Width - W - ToastMargin * UIScale;
  TopPos := MapImage.Top + MapImage.Height - H - ToastMargin * UIScale;
  if LeftPos < MapImage.Left then LeftPos := MapImage.Left;
  if TopPos < MapImage.Top then TopPos := MapImage.Top;
  if Toast = nil then
  begin
    Toast := TAchievementToast.Create(MapImage.Owner);
    Toast.Visible := False;
    Toast.ControlStyle := Toast.ControlStyle + [csOpaque];
    Toast.SetBounds(LeftPos, TopPos, W, H);
    Toast.Parent := MapImage.Parent;
    Toast.Timer := TTimer.Create(Toast);
    Toast.Timer.Enabled := False;
    Toast.Timer.Interval := ToastDurationMs;
    Toast.Timer.OnTimer := Toast.OnHideTimer;
  end
  else
    Toast.SetBounds(LeftPos, TopPos, W, H);
end;

procedure Unlock(Id: TAchievementId);
begin
  if not MarkUnlocked(Progress, Id, '') then Exit;
  SaveProgress(StorePath, Progress);
  EnsureToast;
  if Toast <> nil then Toast.Enqueue(Id);
  if (Viewer <> nil) and Viewer.Visible then Viewer.RefreshView;
end;

{$IFOPT Q+}{$DEFINE ACHIEVE_RESTORE_Q}{$Q-}{$ENDIF}
function HashTerrainHeightMap: LongWord;
var
  P: PByte;
  I: Integer;
begin
  Result := FnvOffsetBasis;
  if MAP.TerrainHeightMap = nil then Exit;
  P := PByte(MAP.TerrainHeightMap);
  for I := 0 to MAP.TerrainGridBytes - 1 do
  begin
    Result := (Result xor P^) * FnvPrime;
    Inc(P);
  end;
end;
{$IFDEF ACHIEVE_RESTORE_Q}{$UNDEF ACHIEVE_RESTORE_Q}{$Q+}{$ENDIF}

function ComputeEcoScore: LongInt;
var
  WeightedSum, TotalWeight: LongInt;
  Cursor: SCHLUSS.PRegionState;
begin
  Result := 0;
  WeightedSum := 0;
  TotalWeight := 0;
  Cursor := SCHLUSS.PRegionState(MAP.RegionHeadOffset);
  while Cursor <> nil do
  begin
    with Cursor^ do
    begin
      WeightedSum := WeightedSum + LongInt(CompositePercent) * LandTileCount;
      TotalWeight := TotalWeight + LandTileCount;
    end;
    Cursor := Cursor^.Next;
  end;
  if TotalWeight > 0 then Result := (WeightedSum + TotalWeight div 2) div TotalWeight;
end;

procedure CountNodes(Company: Byte; out Placements, Damaged, FullCond: Integer);
var
  PlacementNode: SCHLUSS.PPlacementNode;
  LodgingNode: SCHLUSS.PLodgingNode;
  FacilityNode: SCHLUSS.PFacilityNode;
begin
  Placements := 0;
  Damaged := 0;
  FullCond := 0;
  if MAP.TileOwnerIdMap = nil then Exit;
  PlacementNode := SCHLUSS.PPlacementNode(MAP.PlacementHeadOffset);
  while PlacementNode <> nil do
  begin
    with PlacementNode^ do
      if (CellX >= 0) and (CellX <= MAP.LastMapTileIndex) and (CellY >= 0) and (CellY <= MAP.LastMapTileIndex) and
        (MAP.TileOwnerIdMap^[CellX, CellY] = Company) then
        Inc(Placements);
    PlacementNode := PlacementNode^.Next;
  end;
  LodgingNode := SCHLUSS.PLodgingNode(MAP.LodgingHeadOffset);
  while LodgingNode <> nil do
  begin
    with LodgingNode^ do
      if (TileX >= 0) and (TileX <= MAP.LastMapTileIndex) and (TileY >= 0) and (TileY <= MAP.LastMapTileIndex) and
        (MAP.TileOwnerIdMap^[TileX, TileY] = Company) then
        if Condition >= MAP.FullBuildingCondition then Inc(FullCond) else Inc(Damaged);
    LodgingNode := LodgingNode^.Next;
  end;
  FacilityNode := SCHLUSS.PFacilityNode(MAP.FacilityHeadOffset);
  while FacilityNode <> nil do
  begin
    with FacilityNode^ do
      if (TileX >= 0) and (TileX <= MAP.LastMapTileIndex) and (TileY >= 0) and (TileY <= MAP.LastMapTileIndex) and
        (MAP.TileOwnerIdMap^[TileX, TileY] = Company) then
        if Condition >= MAP.FullBuildingCondition then Inc(FullCond) else Inc(Damaged);
    FacilityNode := FacilityNode^.Next;
  end;
end;

procedure RecordScenarioWin;
var
  Id: TAchievementId;
begin
  if DATEN.LanMatch then Exit;
  if ScenarioAchievement(DATEN.ScenarioStateFlags.ActiveScenarioIndex, Id) then Unlock(Id);
  if (DATEN.ScenarioStateFlags.ActiveScenarioIndex <> DATEN.ScenarioTutorial) and
    (DATEN.EconomyDifficulty = DATEN.EconomyDifficultyHard) then
    Unlock(achHardVictory);
  if DATEN.EndingScoreState.RatingScore >= HighScoreThreshold then
    Unlock(achHighScorer);
end;

procedure ScanEconomyAndMap(Company: Byte; out OwnedTiles: Integer; CheckMilestones: Boolean);
var
  Actor: Byte;
  NetWorth, Tourists, EcoScore: LongInt;
  X, Y: Integer;
  Kind, Terrain: Byte;
  HasPower, HasSewage, HasZoo, HasWaterPark, HasTheatre, HasBridge: Boolean;
  HasAirport, HasJumbo, HasHarbor, HasLuxury, HasCasino: Boolean;
  WondersOwned: set of Byte;
  WonderCount: Integer;
begin
  OwnedTiles := 0;
  HasPower := False;
  HasSewage := False;
  HasZoo := False;
  HasWaterPark := False;
  HasTheatre := False;
  HasBridge := False;
  HasAirport := False;
  HasJumbo := False;
  HasHarbor := False;
  HasLuxury := False;
  HasCasino := False;
  WondersOwned := [];

  for Y := 0 to MAP.LastMapTileIndex do
    for X := 0 to MAP.LastMapTileIndex do
    begin
      Kind := MAP.StructureTileKindMap^[X, Y];
      if MAP.TileOwnerIdMap^[X, Y] = Company then
      begin
        if (Kind <> MAP.EmptyStructureTileKind) and (Kind <> MAP.PalmTreeTileKind) and
          (Kind <> MAP.TouristTileKind) then
        begin
          Inc(OwnedTiles);
          if CheckMilestones then
          begin
            if Kind = MAP.PowerPlantTileKind then HasPower := True
            else if Kind = MAP.SewagePlantTileKind then HasSewage := True
            else if Kind = KindZoo then HasZoo := True
            else if Kind = KindWaterPark then HasWaterPark := True
            else if Kind = KindTheatre then HasTheatre := True
            else if Kind = KindCasino then HasCasino := True;
            if IsAirportKind(Kind) then HasAirport := True;
            if IsJumboAirportKind(Kind) then HasJumbo := True;
            if IsHarborKind(Kind) then HasHarbor := True;
            if IsLuxuryHotelKind(Kind) then HasLuxury := True;
            if IsBridgeKind(Kind) then HasBridge := True;
            if IsWorldWonderKind(Kind) then Include(WondersOwned, Kind);
          end;
        end;
        if CheckMilestones then
        begin
          Terrain := MAP.TerrainBaseKindMap^[X, Y];
          if ((Terrain >= MAP.FirstRiverBridgeTerrainKind) and (Terrain <= MAP.LastRiverBridgeTerrainKind)) or
            ((Terrain >= MAP.FirstBridgeSpanTerrainKind) and (Terrain <= MAP.LastBridgeSpanTerrainKind)) then
            HasBridge := True;
        end;
      end;
    end;

  if not CheckMilestones then Exit;

  NetWorth := ABRECHNE.ComputeActorNetWorth(Company);
  if NetWorth >= NetWorthMillion then Unlock(achMillionaire);
  if NetWorth >= NetWorthTenMillion then Unlock(achTenMillionaire);
  if NetWorth >= NetWorthHundredMillion then Unlock(achHundredMillionaire);

  if MAP.ActorStatusPtr^.Ratings[Company] >= FiveStarRatingThreshold then Unlock(achFiveStarReputation);
  if MAP.ActorStatusPtr^.AdvertisingLevels[Company] >= MaxAdvertisingLevel then Unlock(achGlobalCampaign);

  Tourists := GELDMENU.TGeldmenuform(MAP.FinanceMenuFormPtr).SumRecentFinanceHistory(Company);
  if Tourists >= CrowdPleaserTourists then Unlock(achCrowdPleaser);
  if Tourists >= TourismBoomTourists then Unlock(achTourismBoom);
  EcoScore := ComputeEcoScore;
  if (EcoScore > EcoGuardianScore) and (Tourists >= EcoGuardianTourists) then Unlock(achEcoGuardian);

  if (not DATEN.LanMatch) and (MAP.ActorStatusPtr^.BankruptcyEventIssuedBytes[Company] = 0) then
    for Actor := 2 to DATEN.ActorCountState.LastConfiguredActorIndex do
      if MAP.ActorStatusPtr^.BankruptcyEventIssuedBytes[Actor] <> 0 then
      begin
        Unlock(achRivalBankrupt);
        Break;
      end;

  if HasAirport then Unlock(achOpenSkies);
  if HasJumbo then Unlock(achJumboHub);
  if HasHarbor then Unlock(achHarborMaster);
  if HasLuxury then Unlock(achGrandHotelier);
  if HasCasino then Unlock(achHighRoller);
  if HasPower and HasSewage then Unlock(achGreenInfrastructure);
  if HasBridge then Unlock(achOceanCrossing);
  if HasZoo and HasWaterPark and HasTheatre then Unlock(achThemeParkMogul);

  if WondersOwned <> [] then
  begin
    WonderCount := 0;
    for Kind := 0 to 255 do
      if Kind in WondersOwned then Inc(WonderCount);
    if WonderCount >= ThreeWondersGoal then Unlock(achThreeWonders);
  end;
end;

{ TAchievementWatcher }

constructor TAchievementWatcher.CreateWatcher(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Timer := TTimer.Create(Self);
  Timer.Interval := PollIntervalMs;
  Timer.OnTimer := OnPoll;
  Timer.Enabled := True;
end;

destructor TAchievementWatcher.Destroy;
begin
  if Watcher = Self then Watcher := nil;
  inherited Destroy;
end;

procedure TAchievementWatcher.ResetBaseline;
begin
  HaveBaseline := False;
end;

procedure TAchievementWatcher.OnPoll(Sender: TObject);
var
  MainForm: TForm;
  Calendar: GFX.PCalendarState;
  Company, ScenarioWon, Disaster: Byte;
  Year: Word;
  Loan, Balance: LongInt;
  TerrainHash: LongWord;
  OwnedTiles, Placements, Damaged, FullCond: Integer;
  Jumped, DoFull: Boolean;
begin
  if not PLUSVIEW.AchievementsEnabled then
  begin
    ResetBaseline;
    Exit;
  end;
  if (MAP.MainScreenFormPtr = nil) or (MAP.GameCalendar = nil) or
    (MAP.StructureTileKindMap = nil) or (MAP.TileOwnerIdMap = nil) or
    (MAP.TerrainBaseKindMap = nil) or (MAP.TerrainHeightMap = nil) or
    (MAP.ActorStatusPtr = nil) or (MAP.FinanceMenuFormPtr = nil) then
  begin
    ResetBaseline;
    Exit;
  end;
  MainForm := TForm(MAP.MainScreenFormPtr);
  if not MainForm.Visible then
  begin
    ResetBaseline;
    Exit;
  end;

  Company := DATEN.ActiveCompany;
  if not CanEarnFor(Company) then
  begin
    ResetBaseline;
    Exit;
  end;

  Calendar := GFX.PCalendarState(MAP.GameCalendar);
  Year := Calendar^.GetYear;
  ScenarioWon := DATEN.OwnerColorState.EndingAndFinanceFlags[DATEN.ScenarioWonFlag];
  Disaster := DATEN.TerrainEventFlags.StormSurgeActive or
    DATEN.TerrainEventFlags.EarthquakeActive or DATEN.TerrainEventFlags.OilSpillActive;
  Loan := WORLDOBJ.GetActorLoanBalance(Company);
  Balance := WORLDOBJ.GetActorBalance(Company);
  TerrainHash := HashTerrainHeightMap;
  CountNodes(Company, Placements, Damaged, FullCond);

  Inc(PollTicks);
  DoFull := (not HaveBaseline) or ((PollTicks and 3) = 0);
  ScanEconomyAndMap(Company, OwnedTiles, DoFull);

  Jumped := (not HaveBaseline) or (DATEN.ScenarioStateFlags.ActiveScenarioIndex <> LastScenario) or
    (Year < LastYear) or (Year > LastYear + 1);

  if not Jumped then
  begin
    if (OwnedTiles > LastOwnedTiles) or (Placements > LastPlacementCount) then
      Unlock(achFirstBuild);

    if (TerrainHash <> LastTerrainHash) and (LastDisaster = 0) and (Disaster = 0) and
      ((MAP.ActiveMapToolMode = MAP.MapToolRaiseTerrain) or (MAP.ActiveMapToolMode = MAP.MapToolLowerTerrain)) and
      (Balance < LastBalance) then
      Unlock(achIslandArchitect);

    if (Damaged < LastDamagedCount) and (FullCond > LastFullCount) and (Balance < LastBalance) then
      Unlock(achFreshCoat);

    if (LastLoan > 0) and (Loan = 0) then
      Unlock(achDebtFree);

    if (LastDisaster <> 0) and (Disaster = 0) and (not DATEN.LanMatch) and
      (MAP.ActorStatusPtr^.BankruptcyEventIssuedBytes[Company] = 0) then
      Unlock(achWeatherTheStorm);

    if (LastScenarioWon = 0) and (ScenarioWon <> 0) then
      RecordScenarioWin;
  end;

  HaveBaseline := True;
  LastScenario := DATEN.ScenarioStateFlags.ActiveScenarioIndex;
  LastYear := Year;
  LastScenarioWon := ScenarioWon;
  LastDisaster := Disaster;
  LastLoan := Loan;
  LastBalance := Balance;
  LastTerrainHash := TerrainHash;
  LastOwnedTiles := OwnedTiles;
  LastPlacementCount := Placements;
  LastDamagedCount := Damaged;
  LastFullCount := FullCond;
end;

{ TAchievementToast }

destructor TAchievementToast.Destroy;
begin
  if Toast = Self then Toast := nil;
  if FontKicker <> 0 then DeleteObject(FontKicker);
  if FontTitle <> 0 then DeleteObject(FontTitle);
  if FontDesc <> 0 then DeleteObject(FontDesc);
  if FontBadge <> 0 then DeleteObject(FontBadge);
  if Buffer <> nil then Buffer.Free;
  inherited Destroy;
end;

procedure TAchievementToast.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

procedure TAchievementToast.WMNCHitTest(var Message: TWMNCHitTest);
begin
  Message.Result := HTTRANSPARENT;
end;

procedure TAchievementToast.EnsureResources;
begin
  if Buffer = nil then
  begin
    Buffer := Graphics.TBitmap.Create;
    Buffer.PixelFormat := pf24bit;
  end;
  if (Buffer.Width <> Width) or (Buffer.Height <> Height) then
  begin
    Buffer.Width := Width;
    Buffer.Height := Height;
    FDirty := True;
  end;
  if FontKicker = 0 then FontKicker := MakeFont(9 * UIScale, FW_BOLD);
  if FontTitle = 0 then FontTitle := MakeFont(12 * UIScale, FW_BOLD);
  if FontDesc = 0 then FontDesc := MakeFont(10 * UIScale, FW_NORMAL);
  if FontBadge = 0 then FontBadge := MakeFont(11 * UIScale, FW_BOLD);
end;

procedure TAchievementToast.RenderCard;
var
  DC: HDC;
  Outer, Inner, CircleRect, TextRect: TRect;
  Brush, OldBrush: HBRUSH;
  Pen, OldPen: HPEN;
  Margin, MedSize, TextLeft: Integer;
  Kicker, TitleText, DescText, PtsText: AnsiString;
begin
  EnsureResources;
  DC := Buffer.Canvas.Handle;
  Outer := Classes.Rect(0, 0, Width, Height);
  FillSolid(DC, Outer, ColCardBg);
  FrameSolid(DC, Outer, ColCardBorder);
  Inner := Classes.Rect(1, 1, Width - 1, Height - 1);
  if UIScale > 1 then FrameSolid(DC, Inner, ColCardBorder);

  Margin := 8 * UIScale;
  MedSize := 34 * UIScale;
  CircleRect := Classes.Rect(Margin, (Height - MedSize) div 2, Margin + MedSize, (Height + MedSize) div 2);
  Brush := CreateSolidBrush(ColGold);
  Pen := CreatePen(PS_SOLID, UIScale, ColText);
  OldBrush := SelectObject(DC, Brush);
  OldPen := SelectObject(DC, Pen);
  Ellipse(DC, CircleRect.Left, CircleRect.Top, CircleRect.Right, CircleRect.Bottom);
  SelectObject(DC, OldBrush);
  SelectObject(DC, OldPen);
  DeleteObject(Brush);
  DeleteObject(Pen);

  PtsText := '+' + IntToStr(Achievements[CurrentId].Points);
  DrawTextBox(DC, FontBadge, ColCardBg, CircleRect, PtsText,
    DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);

  TextLeft := CircleRect.Right + Margin;
  Kicker := PLUSVIEW.LocalText('ACHIEVEMENT UNLOCKED', 'ERFOLG FREIGESCHALTET');
  TitleText := AchievementTitle(CurrentId);
  DescText := AchievementDesc(CurrentId);

  TextRect := Classes.Rect(TextLeft, 5 * UIScale, Width - Margin, 17 * UIScale);
  DrawTextBox(DC, FontKicker, ColGold, TextRect, Kicker,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);

  TextRect := Classes.Rect(TextLeft, 17 * UIScale, Width - Margin, 34 * UIScale);
  DrawTextBox(DC, FontTitle, ColText, TextRect, TitleText,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);

  TextRect := Classes.Rect(TextLeft, 34 * UIScale, Width - Margin, Height - 4 * UIScale);
  DrawTextBox(DC, FontDesc, ColMuted, TextRect, DescText,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);
  FDirty := False;
end;

procedure TAchievementToast.Paint;
begin
  if not Showing then Exit;
  EnsureResources;
  if FDirty then RenderCard;
  BitBlt(Canvas.Handle, 0, 0, Width, Height, Buffer.Canvas.Handle, 0, 0, SRCCOPY);
end;

procedure TAchievementToast.ShowNext;
begin
  if QueueCount <= 0 then
  begin
    Showing := False;
    Timer.Enabled := False;
    Visible := False;
    Exit;
  end;
  CurrentId := Queue[QueueHead];
  QueueHead := (QueueHead + 1) mod AchievementCount;
  Dec(QueueCount);
  Showing := True;
  FDirty := True;
  Visible := True;
  BringToFront;
  Invalidate;
  Timer.Enabled := False;
  Timer.Enabled := True;
end;

procedure TAchievementToast.OnHideTimer(Sender: TObject);
begin
  ShowNext;
end;

procedure TAchievementToast.Enqueue(Id: TAchievementId);
var
  Slot: Integer;
begin
  if QueueCount >= AchievementCount then Exit;
  Slot := (QueueHead + QueueCount) mod AchievementCount;
  Queue[Slot] := Id;
  Inc(QueueCount);
  if not Showing then ShowNext;
end;

procedure TAchievementToast.ClearToast;
begin
  QueueHead := 0;
  QueueCount := 0;
  Showing := False;
  if Timer <> nil then Timer.Enabled := False;
  Visible := False;
end;

{ TAchievementHeader }

destructor TAchievementHeader.Destroy;
begin
  if FontTitle <> 0 then DeleteObject(FontTitle);
  if FontSub <> 0 then DeleteObject(FontSub);
  inherited Destroy;
end;

procedure TAchievementHeader.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

procedure TAchievementHeader.EnsureFonts;
begin
  if FontTitle = 0 then FontTitle := MakeFont(16 * UIScale, FW_BOLD);
  if FontSub = 0 then FontSub := MakeFont(11 * UIScale, FW_NORMAL);
end;

procedure TAchievementHeader.Paint;
var
  DC: HDC;
  R, Bar, FillBar: TRect;
  Margin, Done, Pts, FillW: Integer;
  TitleText, SubText: AnsiString;
begin
  EnsureFonts;
  DC := Canvas.Handle;
  R := Classes.Rect(0, 0, Width, Height);
  FillSolid(DC, R, ColHeaderBg);
  Margin := 12 * UIScale;
  Done := UnlockedCount(Progress);
  Pts := UnlockedPoints(Progress);

  TitleText := PLUSVIEW.LocalText('Achievements', 'Erfolge');
  if IsGerman then
    SubText := Format('%d / %d freigeschaltet   -   %d / %d Punkte',
      [Done, AchievementCount, Pts, TotalAchievementPoints])
  else
    SubText := Format('%d / %d unlocked   -   %d / %d pts',
      [Done, AchievementCount, Pts, TotalAchievementPoints]);

  DrawTextBox(DC, FontTitle, ColGold,
    Classes.Rect(Margin, 6 * UIScale, Width - Margin, 28 * UIScale), TitleText,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);

  DrawTextBox(DC, FontSub, ColText,
    Classes.Rect(Margin, 28 * UIScale, Width - Margin, 44 * UIScale), SubText,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);

  Bar := Classes.Rect(Margin, 48 * UIScale, Width - Margin, 56 * UIScale);
  FillSolid(DC, Bar, ColBarTrack);
  FillW := ((Bar.Right - Bar.Left) * Done) div AchievementCount;
  if FillW > 0 then
  begin
    FillBar := Classes.Rect(Bar.Left, Bar.Top, Bar.Left + FillW, Bar.Bottom);
    FillSolid(DC, FillBar, ColGold);
  end;
  FrameSolid(DC, Bar, ColGoldDim);
end;

{ TAchievementForm }

constructor TAchievementForm.CreateViewer(AOwner: TComponent);
var
  F: TAchievementFilter;
  W, H, Margin, BtnW, BtnH, TopBarY: Integer;
begin
  inherited CreateNew(AOwner);
  BorderStyle := bsDialog;
  Position := poScreenCenter;
  KeyPreview := True;
  Color := ColHeaderBg;
  OnKeyDown := FormKeyDown;
  OnHide := FormHide;

  W := 560 * UIScale;
  H := 440 * UIScale;
  if W > Screen.Width - 40 then W := Screen.Width - 40;
  if H > Screen.Height - 60 then H := Screen.Height - 60;
  ClientWidth := W;
  ClientHeight := H;

  Header := TAchievementHeader.Create(Self);
  Header.Parent := Self;
  Header.SetBounds(0, 0, W, 64 * UIScale);

  Margin := 12 * UIScale;
  BtnW := 96 * UIScale;
  BtnH := 24 * UIScale;
  TopBarY := 68 * UIScale;

  for F := Low(TAchievementFilter) to High(TAchievementFilter) do
  begin
    FilterButtons[F] := TButton.Create(Self);
    FilterButtons[F].Parent := Self;
    FilterButtons[F].Tag := Ord(F);
    FilterButtons[F].SetBounds(Margin + Ord(F) * (BtnW + 6 * UIScale), TopBarY, BtnW, BtnH);
    FilterButtons[F].OnClick := FilterClick;
    FilterButtons[F].Font.Size := 8 * UIScale;
  end;

  CloseButton := TButton.Create(Self);
  CloseButton.Parent := Self;
  CloseButton.SetBounds(W - Margin - BtnW, TopBarY, BtnW, BtnH);
  CloseButton.OnClick := CloseClick;
  CloseButton.Font.Size := 8 * UIScale;

  ListBox := TListBox.Create(Self);
  ListBox.Parent := Self;
  ListBox.SetBounds(Margin, TopBarY + BtnH + 8 * UIScale, W - 2 * Margin,
    H - (TopBarY + BtnH + 8 * UIScale + Margin));
  ListBox.Style := lbOwnerDrawFixed;
  ListBox.ItemHeight := 48 * UIScale;
  ListBox.Color := ColRowBg;
  ListBox.BorderStyle := bsSingle;
  ListBox.OnDrawItem := ListDrawItem;

  Filter := afAll;
  ApplyLocalization;
  RebuildList;
end;

destructor TAchievementForm.Destroy;
begin
  if Viewer = Self then Viewer := nil;
  if FontTitle <> 0 then DeleteObject(FontTitle);
  if FontDesc <> 0 then DeleteObject(FontDesc);
  if FontMeta <> 0 then DeleteObject(FontMeta);
  inherited Destroy;
end;

procedure TAchievementForm.EnsureFonts;
begin
  if FontTitle = 0 then FontTitle := MakeFont(12 * UIScale, FW_BOLD);
  if FontDesc = 0 then FontDesc := MakeFont(10 * UIScale, FW_NORMAL);
  if FontMeta = 0 then FontMeta := MakeFont(9 * UIScale, FW_BOLD);
end;

procedure TAchievementForm.ApplyLocalization;
var
  Done, LeftCount: Integer;
begin
  Done := UnlockedCount(Progress);
  LeftCount := AchievementCount - Done;
  Caption := PLUSVIEW.LocalText('Holiday Island Plus - Achievements', 'Holiday Island Plus - Erfolge');
  FilterButtons[afAll].Caption := Format(PLUSVIEW.LocalText('All (%d)', 'Alle (%d)'), [AchievementCount]);
  FilterButtons[afUnlocked].Caption := Format(PLUSVIEW.LocalText('Unlocked (%d)', 'Erreicht (%d)'), [Done]);
  FilterButtons[afLocked].Caption := Format(PLUSVIEW.LocalText('Locked (%d)', 'Offen (%d)'), [LeftCount]);
  CloseButton.Caption := PLUSVIEW.LocalText('Close', 'Schlie'#223'en');
end;

procedure TAchievementForm.RebuildList;
var
  Id: TAchievementId;
  IncludeItem: Boolean;
  I: Integer;
begin
  VisibleCount := 0;
  for Id := Low(TAchievementId) to High(TAchievementId) do
  begin
    IncludeItem := False;
    case Filter of
      afAll: IncludeItem := True;
      afUnlocked: IncludeItem := Progress.Unlocked[Id];
      afLocked: IncludeItem := not Progress.Unlocked[Id];
    end;
    if IncludeItem then
    begin
      VisibleIds[VisibleCount] := Id;
      Inc(VisibleCount);
    end;
  end;
  ListBox.Items.BeginUpdate;
  try
    ListBox.Items.Clear;
    for I := 0 to VisibleCount - 1 do
      ListBox.Items.Add(AchievementTitle(VisibleIds[I]));
  finally
    ListBox.Items.EndUpdate;
  end;
end;

procedure TAchievementForm.RefreshView;
begin
  ApplyLocalization;
  RebuildList;
  Header.Invalidate;
  ListBox.Invalidate;
end;

procedure TAchievementForm.FilterClick(Sender: TObject);
begin
  Filter := TAchievementFilter(TButton(Sender).Tag);
  RebuildList;
end;

procedure TAchievementForm.CloseClick(Sender: TObject);
begin
  Hide;
end;

procedure TAchievementForm.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_ESCAPE) or (Key = VK_SPACE) or ((Shift = []) and (Key = Ord('E'))) then
  begin
    Key := 0;
    Hide;
  end;
end;

procedure TAchievementForm.FormHide(Sender: TObject);
begin
  if MAP.MainScreenFormPtr <> nil then
  begin
    TForm(MAP.MainScreenFormPtr).ActiveControl := nil;
    if TForm(MAP.MainScreenFormPtr).Visible and TForm(MAP.MainScreenFormPtr).Enabled then
      TForm(MAP.MainScreenFormPtr).SetFocus;
  end;
end;

procedure TAchievementForm.ListDrawItem(Control: TWinControl; Index: Integer; Rect: TRect; State: TOwnerDrawState);
var
  DC: HDC;
  Id: TAchievementId;
  Unlocked: Boolean;
  Margin, MedSize, TextLeft, RightW: Integer;
  BgColor, TitleColor, DescColor: TColorRef;
  CircleRect, TextRect, RightRect: TRect;
  Brush, OldBrush: HBRUSH;
  Pen, OldPen: HPEN;
  PtsText, MetaText: AnsiString;
begin
  if (Index < 0) or (Index >= VisibleCount) then Exit;
  EnsureFonts;
  Id := VisibleIds[Index];
  Unlocked := Progress.Unlocked[Id];
  DC := ListBox.Canvas.Handle;

  if Unlocked then BgColor := ColRowUnlocked
  else if Odd(Index) then BgColor := ColRowAlt
  else BgColor := ColRowBg;
  FillSolid(DC, Rect, BgColor);

  Margin := 8 * UIScale;
  MedSize := 28 * UIScale;
  CircleRect := Classes.Rect(Rect.Left + Margin,
    Rect.Top + (Rect.Bottom - Rect.Top - MedSize) div 2,
    Rect.Left + Margin + MedSize,
    Rect.Top + (Rect.Bottom - Rect.Top + MedSize) div 2);

  if Unlocked then
  begin
    Brush := CreateSolidBrush(ColGold);
    Pen := CreatePen(PS_SOLID, UIScale, ColText);
  end
  else
  begin
    Brush := CreateSolidBrush(ColBadgeBg);
    Pen := CreatePen(PS_SOLID, UIScale, ColMuted);
  end;
  OldBrush := SelectObject(DC, Brush);
  OldPen := SelectObject(DC, Pen);
  Ellipse(DC, CircleRect.Left, CircleRect.Top, CircleRect.Right, CircleRect.Bottom);
  SelectObject(DC, OldBrush);
  SelectObject(DC, OldPen);
  DeleteObject(Brush);
  DeleteObject(Pen);

  PtsText := IntToStr(Achievements[Id].Points);
  if Unlocked then TitleColor := ColCardBg else TitleColor := ColMuted;
  DrawTextBox(DC, FontMeta, TitleColor, CircleRect, PtsText,
    DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);

  RightW := 130 * UIScale;
  TextLeft := CircleRect.Right + Margin;

  if Unlocked then
  begin
    TitleColor := ColText;
    DescColor := ColMuted;
  end
  else
  begin
    TitleColor := ColMuted;
    DescColor := ColLockedDesc;
  end;

  TextRect := Classes.Rect(TextLeft, Rect.Top + 6 * UIScale, Rect.Right - RightW - Margin, Rect.Top + 24 * UIScale);
  DrawTextBox(DC, FontTitle, TitleColor, TextRect, AchievementTitle(Id),
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);

  TextRect := Classes.Rect(TextLeft, Rect.Top + 24 * UIScale, Rect.Right - RightW - Margin, Rect.Bottom - 4 * UIScale);
  DrawTextBox(DC, FontDesc, DescColor, TextRect, AchievementDesc(Id),
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);

  RightRect :=
    Classes.Rect(Rect.Right - RightW - Margin, Rect.Top + 6 * UIScale, Rect.Right - Margin, Rect.Top + 22 * UIScale);
  DrawTextBox(DC, FontMeta, ColGoldDim, RightRect, CategoryName(Achievements[Id].Category),
    DT_RIGHT or DT_VCENTER or DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOPREFIX);

  RightRect :=
    Classes.Rect(Rect.Right - RightW - Margin, Rect.Top + 24 * UIScale, Rect.Right - Margin, Rect.Bottom - 4 * UIScale);
  if Unlocked then
    MetaText := Copy(Progress.UnlockedAt[Id], 1, 10)
  else
    MetaText := PLUSVIEW.LocalText('Locked', 'Offen');
  if Unlocked then TitleColor := ColGreen else TitleColor := ColLockedMeta;
  DrawTextBox(DC, FontMeta, TitleColor, RightRect, MetaText,
    DT_RIGHT or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);

  FillSolid(DC, Classes.Rect(Rect.Left, Rect.Bottom - 1, Rect.Right, Rect.Bottom), ColHeaderBg);
end;

{ Public lifecycle & event callbacks }

procedure InitAchievements;
begin
  if Initialized or not PLUSVIEW.AchievementsEnabled then Exit;
  StorePath := DefaultStorePath;
  LoadProgress(StorePath, Progress);
  Initialized := True;
  if (Watcher = nil) and (MAP.MainScreenFormPtr <> nil) then
    Watcher := TAchievementWatcher.CreateWatcher(TComponent(MAP.MainScreenFormPtr));
end;

procedure ShutdownAchievements;
begin
  if Watcher <> nil then
  begin
    Watcher.Free;
    Watcher := nil;
  end;
  if Viewer <> nil then
  begin
    Viewer.Free;
    Viewer := nil;
  end;
  if Toast <> nil then
  begin
    Toast.Free;
    Toast := nil;
  end;
  Initialized := False;
end;

procedure OnSessionRelease;
begin
  if Watcher <> nil then Watcher.ResetBaseline;
  if (Viewer <> nil) and Viewer.Visible then Viewer.Hide;
  if Toast <> nil then Toast.ClearToast;
end;

procedure ResetBaseline;
begin
  if Watcher <> nil then Watcher.ResetBaseline;
end;

procedure DisableViewer;
begin
  if Viewer <> nil then
  begin
    ViewerSavedEnabled := Viewer.Enabled;
    Viewer.Enabled := False;
  end;
end;

procedure RestoreViewer;
begin
  if Viewer <> nil then Viewer.Enabled := ViewerSavedEnabled;
end;

procedure EnableViewer;
begin
  if Viewer <> nil then Viewer.Enabled := True;
end;

procedure ToggleAchievementWindow;
var
  MainForm: TForm;
begin
  if not PLUSVIEW.AchievementsEnabled then Exit;
  if not Initialized then InitAchievements;
  if MAP.MainScreenFormPtr = nil then Exit;
  MainForm := TForm(MAP.MainScreenFormPtr);
  if not MainForm.Visible or not MainForm.Enabled then Exit;
  if Viewer = nil then Viewer := TAchievementForm.CreateViewer(MainForm);
  if Viewer.Visible then
    Viewer.Hide
  else
  begin
    Viewer.RefreshView;
    Viewer.Left := MainForm.Left + (MainForm.Width - Viewer.Width) div 2;
    Viewer.Top := MainForm.Top + (MainForm.Height - Viewer.Height) div 2;
    if Viewer.Left < 0 then Viewer.Left := 0;
    if Viewer.Top < 0 then Viewer.Top := 0;
    Viewer.Show;
    Viewer.BringToFront;
  end;
end;

procedure OnPalmPlanted(Actor: Byte);
begin
  if not CanEarnFor(Actor) then Exit;
  Inc(Progress.PalmsPlanted);
  if Progress.PalmsPlanted >= PalmGoal then
    Unlock(achPalmPlanter)
  else
    SaveProgress(StorePath, Progress);
end;

procedure OnRushOrder(Actor: Byte);
begin
  if CanEarnFor(Actor) then Unlock(achRushOrder);
end;

procedure RecordSabotageKind(Kind: ShortInt);
var
  Bit: Word;
begin
  Unlock(achDirtyTricks);
  if (Kind >= 0) and (Kind < AUKTION.SabotageActionCount) then
  begin
    Bit := Word(1) shl Kind;
    if (Progress.SabotageKindsMask and Bit) = 0 then
    begin
      Progress.SabotageKindsMask := Progress.SabotageKindsMask or Bit;
      if CountBits(Progress.SabotageKindsMask) >= MasterSaboteurGoal then
        Unlock(achMasterSaboteur)
      else
        SaveProgress(StorePath, Progress);
    end;
  end;
end;

procedure OnSabotageSuccess(Actor: Byte; Kind: ShortInt);
begin
  if CanEarnFor(Actor) then RecordSabotageKind(Kind);
end;

procedure RecordEventBit(Bit: Word);
begin
  Unlock(achGoingOnce);
  Unlock(achEventPromoter);
  if (Progress.EventsHostedMask and Bit) = 0 then
  begin
    Progress.EventsHostedMask := Progress.EventsHostedMask or Bit;
    if (Progress.EventsHostedMask and AllSpecialEventsMask) = AllSpecialEventsMask then
      Unlock(achGrandSlamHost)
    else
      SaveProgress(StorePath, Progress);
  end;
end;

procedure OnNews(Kind, FirstName, SecondName: Word);
begin
  if not CanEarnBase then Exit;
  case Kind of
    { World wonder auctions (FirstName = winner) }
    MAP.NewsEasterStatuesAuctioned,
    MAP.NewsStonehengeHandedOver,
    MAP.NewsEiffelTowerDismantling,
    MAP.NewsStatueOfLibertySold,
    MAP.NewsLeaningTowerSold,
    MAP.NewsSphinxSold,
    MAP.NewsPyramidSold,
    MAP.NewsBrandenburgGateSold,
    MAP.NewsBigBenSold:
      if CanEarnFor(Byte(FirstName)) then
      begin
        Unlock(achGoingOnce);
        Unlock(achWorldWonder);
      end;

    { Special event auctions (FirstName = sponsor) }
    MAP.NewsSurfChampionshipSponsored:
      if CanEarnFor(Byte(FirstName)) then RecordEventBit(EventBitSurfChampionship);
    MAP.NewsIslandOpenSigned:
      if CanEarnFor(Byte(FirstName)) then RecordEventBit(EventBitIslandOpen);
    MAP.NewsMissHolidaySponsored:
      if CanEarnFor(Byte(FirstName)) then RecordEventBit(EventBitMissHoliday);

    { Auction selector 6 (FirstName = bidder > 0; disaster end passes 0) }
    MAP.NewsEarthquakeOver:
      if (FirstName > 0) and CanEarnFor(Byte(FirstName)) then Unlock(achGoingOnce);

    { Rival building / resort buyouts (SecondName = buyer) }
    MAP.NewsResortChangedOwner,
    MAP.NewsResortBoughtOut:
      if CanEarnFor(Byte(SecondName)) then
      begin
        Unlock(achGoingOnce);
        Unlock(achHostileTakeover);
      end;

    { Detected sabotage (FirstName = initiator); successful sabotage runs via OnSabotageSuccess }
    MAP.NewsPiranhaSabotageThwarted,
    MAP.NewsHotelierBehindSabotage,
    MAP.NewsBombAttackThwarted,
    MAP.NewsStinkBombsSolved,
    MAP.NewsSaboteurArrested,
    MAP.NewsRunwaySoapRemoved,
    MAP.NewsBriberyUncovered,
    MAP.NewsHotelierSuspected,
    MAP.NewsRoadSabotageThwarted:
      if CanEarnFor(Byte(FirstName)) then Unlock(achRedHanded);
  end;
end;

procedure OnLanOutcome(Coop: Boolean; Outcome: Byte);
var
  Won: Boolean;
begin
  if not CanEarnBase then Exit;
  if not DATEN.LanMatch then Exit;
  if Coop then
    Won := Outcome = LANSTATE.LanCoopWon
  else
    Won := Outcome = DATEN.ActiveCompany;
  if Won then Unlock(achIslandTogether);
end;

end.
