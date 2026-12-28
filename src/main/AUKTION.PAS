unit Auktion;
{ Pascal reconstruction of German code segment 5 (15943 bytes).
  Role: form TAuktionsform (component count 6).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses WinTypes, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils;

const
  AuctionCaptionCount = 12;
  SabotageActionCount = 9;
  SabotageAllowedBuildingCount = 6;
type
  TAuktionsform = class;
  TAuctionCaptions = array[0..AuctionCaptionCount - 1] of string[30];
  PAuctionCaptions = ^TAuctionCaptions;

  TAuctionRegionBounds = packed record
    Left, Top, Right, Bottom: SmallInt;
  end;

  TPackedMapPointArgument = packed record
    case Byte of
      0: (X, Y: SmallInt);
      1: (Value: Pointer);
  end;
  TAuctionCanvasHandle = HDC;
  TAuctionSpritePosition = packed record X, Y: SmallInt; end;
  TAuctionStateView = packed record
    Prefix: array[0..5] of Byte;
    Form: TAuktionsform;
    Bidder: SmallInt;
    Amounts: array[0..8] of LongInt;
    Selector: SmallInt;
    WorkBitmap, AuctionBackgroundBitmap, TitleStripWorkBitmap, AuctionPanelBitmap, ButtonStripWorkBitmap: Graphics.TBitmap;
    WorkBitmapDC, BackgroundCopyDC, AuctionImageDC, TransferBlitDC, PanelBitmapDC: TAuctionCanvasHandle;
    BlitSourceDC: TAuctionCanvasHandle;
    AuctionAnimationBitmap: Graphics.TBitmap;
    AnimationBitmapDC: TAuctionCanvasHandle;
    BidderSeat: Word;
    SavedOnlyByte, PressedRegion: Byte;
    TitleCollapsed, UnusedAfterTitleCollapsed: Byte;
    LastBidAmount: LongInt;
    Phase: SmallInt;
    Ticks, Limit, TickStamp: LongInt;
    Active: Boolean;
    UnusedAfterActive: Byte;
    Texts: PAuctionCaptions;
    StageSpriteFrame, SideSpriteFrame: Word;
    StageSpriteAnimating, SideSpriteAnimating: Boolean;
    SelectedSabotageItem: ShortInt;
    UnusedAfterSelectedSabotageItem: Byte;
  end;
  TSabotageDetailLabels = array[0..1] of string[20];
  PSabotageDetailLabels = ^TSabotageDetailLabels;
  TSabotageWindowView = packed record
    Form: Pointer;
    BackgroundBitmap, PreviewBitmap, PressedButtonBitmap: Graphics.TBitmap;
    PressedControlIndex, UnusedAfterPressedControlIndex: Byte;
    DetailLabels: PSabotageDetailLabels;
  end;
  TSabotageListEntry = packed record
    Name: string[20];
    ImageName: string[12];
    Description, UsableOnText: string;
    Cost: LongInt;
    AllowedBuildingKinds: array[0..SabotageAllowedBuildingCount - 1] of SmallInt;
  end;
  TSabotageListEntries = array[0..SabotageActionCount - 1] of TSabotageListEntry;
  PSabotageListEntries = ^TSabotageListEntries;
  TAuktionsform = class(TForm)
    AuktionsImage: TImage;
    Timer1: TTimer;
    Timer2: TTimer;
    Timer3: TTimer;
    leiste: TImage;
    knopfimage: TImage;
  published
    procedure Timer1Timer(Sender: TObject);
    procedure Timer2Timer(Sender: TObject);
    procedure Timer3Timer(Sender: TObject);
    procedure leisteMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure leisteMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure leisteMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure knopfimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure knopfimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

const
  AuctionRegions: array[0..6] of TAuctionRegionBounds = (
    (Left: 0; Top: 0; Right: 340; Bottom: 335),
    (Left: 0; Top: 0; Right: 340; Bottom: 235),
    (Left: 0; Top: 0; Right: 340; Bottom: 65),
    (Left: 197; Top: 7; Right: 300; Bottom: 33),
    (Left: 197; Top: 35; Right: 300; Bottom: 61),
    (Left: 16; Top: 0; Right: 340; Bottom: 16),
    (Left: 0; Top: 0; Right: 16; Bottom: 16));
  AuctionStageSpritePositions: array[0..6] of TAuctionSpritePosition = (
    (X: 0; Y: 41), (X: 54; Y: 41), (X: 108; Y: 41),
    (X: 0; Y: 75), (X: 54; Y: 75), (X: 108; Y: 75),
    (X: 0; Y: 109));
  AuctionSideSpritePositions: array[0..3] of TAuctionSpritePosition = (
    (X: 54; Y: 109), (X: 106; Y: 109), (X: 0; Y: 143), (X: 52; Y: 143));

procedure CloseAuctionWindow;
procedure ScheduleAuction(Selector, Amount: LongInt);
procedure LoadAuctionTextResources;
procedure FreeAuctionTextResources;
procedure ReadAuctionState(var StateFile: file);
procedure WriteAuctionState(var StateFile: file);

implementation

{$IFDEF EXPANDED}
uses {$IFDEF PLUS}PLUSVIEW, {$ENDIF}
  WINPROCS, DATEN, BAUMENU, SCHIRM, ENDE, WASNUN, SABOTAGE, GFX, INFOBOXU, KOMPASS, MONITOR,
  LADEN, WAVEFX, GELDMENU, WORLDOBJ, ANIM, SOUND, BAUEN, MAP;
{$ELSE}
uses WinProcs, DATEN, BAUMENU, SCHIRM, ENDE, SABOTAGE, GFX, INFOBOXU, KOMPASS, MONITOR, LADEN,
  GELDMENU, WORLDOBJ, ANIM, SOUND, WAVEFX, BAUEN, MAP;
{$ENDIF}

const
  AuctionStateViewSizeCheck = 1 div Ord(SizeOf(TAuctionStateView) = SizeOf(MAP.TAuctionDecisionView));
  AuctionRegionBidPanel = 2;
  AuctionRegionBidButton = 3;
  AuctionRegionWithdrawButton = 4;
  AuctionRegionTitleBar = 5;
  AuctionRegionCloseButton = 6;
  AuctionPhaseBidPlaced = 0;
  AuctionPhaseGoingOnce = 1;
  AuctionPhaseGoingTwice = 2;
  AuctionPhaseSold = 3;
  AuctionPhaseWaiting = 255;
  AuctionWindowWidth = 340;
  AuctionWindowHeight = 316;
  AuctionTitleBarHeight = 16;
  AuctionImageHeight = 235;
  AuctionPanelHeight = 65;
var
  Auction: TAuctionStateView absolute MAP.AuctionStateStorage;
  DragOffset: TPoint absolute MAP.WindowDragOffset;

{$F-}
{ ADDRESS: ENGLISH 0x00051112 }
{ ADDRESS: ERWEITERT 0x00051112 }
{ ADDRESS: MAIN 0x000501d4 }
function PointInAuctionRegion(X, Y: Integer; RegionIndex: ShortInt): Boolean;
begin
  PointInAuctionRegion := GFX.PointWithinBounds(X, Y,
    AuctionRegions[RegionIndex].Left,
    AuctionRegions[RegionIndex].Top,
    AuctionRegions[RegionIndex].Right,
    AuctionRegions[RegionIndex].Bottom);
end;

{ ADDRESS: ENGLISH 0x0005115f }
{ ADDRESS: ERWEITERT 0x0005115f }
{ ADDRESS: MAIN 0x00050221 }
procedure DrawAuctionAnimationFrame;
begin
  Auction.AnimationBitmapDC := Auction.AuctionAnimationBitmap.Canvas.Handle;
  Auction.AuctionImageDC := Auction.Form.AuktionsImage.Canvas.Handle;
  if Auction.TickStamp + 800 < GetTickCount then
    WinProcs.BitBlt(Auction.AuctionImageDC, 240, 77, 20, 18, Auction.AnimationBitmapDC, 0, 0, SRCCOPY)
  else
    WinProcs.BitBlt(Auction.AuctionImageDC, 240, 77, 20, 18, Auction.AnimationBitmapDC, Random(7) * 20, 0, SRCCOPY);
  if Random(20) = 1 then
    WinProcs.BitBlt(Auction.AuctionImageDC, 237, 53, 24, 8, Auction.AnimationBitmapDC, (Random(4) + 1) * 24, 18, SRCCOPY)
  else
    WinProcs.BitBlt(Auction.AuctionImageDC, 237, 53, 24, 8, Auction.AnimationBitmapDC, 0, 18, SRCCOPY);
  if Random(20) = 1 then
    WinProcs.BitBlt(Auction.AuctionImageDC, 234, 37, 32, 15, Auction.AnimationBitmapDC, (Random(4) + 1) * 32, 26, SRCCOPY)
  else
    WinProcs.BitBlt(Auction.AuctionImageDC, 234, 37, 32, 15, Auction.AnimationBitmapDC, 0, 26, SRCCOPY);
  if Auction.StageSpriteAnimating = True then
  begin
    WinProcs.BitBlt(Auction.AuctionImageDC, 194, 124, 54, 34, Auction.AnimationBitmapDC,
      AuctionStageSpritePositions[Auction.StageSpriteFrame].X,
      AuctionStageSpritePositions[Auction.StageSpriteFrame].Y, SRCCOPY);
    Inc(Auction.StageSpriteFrame);
    if Auction.StageSpriteFrame = 5 then
      PlaySoundEffect(SoundAuctionGavel);
    if Auction.StageSpriteFrame = 7 then
    begin
      Auction.StageSpriteFrame := 0;
      Auction.StageSpriteAnimating := False;
    end;
  end
  else
    WinProcs.BitBlt(Auction.AuctionImageDC, 194, 124, 54, 34, Auction.AnimationBitmapDC, AuctionStageSpritePositions[0].X,
      AuctionStageSpritePositions[0].Y, SRCCOPY);
  if Auction.SideSpriteAnimating = True then
  begin
    WinProcs.BitBlt(Auction.AuctionImageDC, 282, 149, 52, 30, Auction.AnimationBitmapDC,
      AuctionSideSpritePositions[Auction.SideSpriteFrame].X, AuctionSideSpritePositions[Auction.SideSpriteFrame].Y, SRCCOPY);
    Inc(Auction.SideSpriteFrame);
    if Auction.SideSpriteFrame = 4 then
    begin
      Auction.SideSpriteFrame := 0;
      Auction.SideSpriteAnimating := False;
    end;
  end
  else
    WinProcs.BitBlt(Auction.AuctionImageDC, 282, 149, 52, 30, Auction.AnimationBitmapDC, AuctionSideSpritePositions[0].X,
      AuctionSideSpritePositions[0].Y, SRCCOPY);
  Auction.Form.AuktionsImage.Refresh;
end;
{$F+}

{ ADDRESS: ENGLISH 0x000513b4 }
{ ADDRESS: ERWEITERT 0x000513b4 }
{ ADDRESS: MAIN 0x00050476 }
procedure CloseAuctionWindow;
begin
  Auction.Form.Timer1.Tag := 1;
  Auction.Form.Timer3.Enabled := False;
  Auction.Form.ClientWidth := 0;
  Auction.Form.ClientHeight := 0;
  Auction.Form.AuktionsImage.Width := 0;
  Auction.Form.AuktionsImage.Height := 0;
  Auction.Form.knopfimage.Width := 0;
  Auction.Form.knopfimage.Height := 0;
  Auction.Form.leiste.Width := 0;
  Auction.Form.leiste.Height := 0;
  Auction.Form.AuktionsImage.Visible := False;
  Auction.Form.leiste.Visible := False;
  Auction.Form.knopfimage.Visible := False;
  Auction.Form.Visible := False;
  TForm(MAP.MainScreenFormPtr).Show;
  Auction.AuctionBackgroundBitmap.Free;
  Auction.WorkBitmap.Free;
  Auction.AuctionAnimationBitmap.Free;
  SCHIRM.ResumeMainAnimationTimer;
  DATEN.RestoreWindowEnabledStates;
end;

{$F-}
{ ADDRESS: ENGLISH 0x000514e1 }
{ ADDRESS: ERWEITERT 0x000514e1 }
{ ADDRESS: MAIN 0x000505a3 }
procedure DrawAuctionBidPanel(Bidder: Integer);
begin
  if Auction.Form.Timer1.Enabled then Exit;
  Auction.PanelBitmapDC := Auction.AuctionPanelBitmap.Canvas.Handle;
{$IFDEF PLUS}
  Auction.TransferBlitDC := LogicalCanvas(Auction.Form.knopfimage).Handle;
{$ELSE}
  Auction.TransferBlitDC := Auction.Form.knopfimage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(Auction.TransferBlitDC, AuctionRegions[AuctionRegionBidPanel].Left,
    AuctionRegions[AuctionRegionBidPanel].Top, AuctionWindowWidth, AuctionPanelHeight,
    Auction.PanelBitmapDC, 0, 0, SRCCOPY);
  GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 200, 35, 100, 0, TextAlignCenter, Auction.Texts^[0]);
  GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 200, 46, 100, 0, TextAlignCenter, Auction.Texts^[1]);
  if (DATEN.GameFeatureFlags[DATEN.FeatureAuctionStartPrompt] <> 0) and not Auction.Active then
  begin
    GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 200, 6, 100, 0, TextAlignCenter, Auction.Texts^[0]);
    GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 200, 17, 100, 0, TextAlignCenter, Auction.Texts^[11]);
  end
  else
  begin
    GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 200, 6, 100, 0, TextAlignCenter,
      GFX.FormatScaledInteger(Auction.Amounts[0] div 20) + ' ' +
        MAP.SharedTextPointers.CurrencyTextPtr^);
    GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 200, 17, 100, 0, TextAlignCenter, Auction.Texts^[2]);
    GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 46, 8, 128, 0, TextAlignCenter, Auction.Texts^[3]);
    GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 46, 20, 128, 0, TextAlignCenter,
      GFX.FormatScaledInteger(Auction.Amounts[0]) + ' ' +
        MAP.SharedTextPointers.CurrencyTextPtr^);
    GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 46, 32, 128, 0, TextAlignCenter,
      Auction.Texts^[4] + ' ' + DATEN.TileOwnerDisplayNames[Bidder]);
    case Auction.Phase of
      AuctionPhaseGoingOnce:
        GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 46, 44, 128, 0, TextAlignCenter, Auction.Texts^[5]);
      AuctionPhaseGoingTwice:
        GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 46, 44, 128, 0, TextAlignCenter, Auction.Texts^[6]);
      AuctionPhaseSold:
        GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 46, 44, 128, 0, TextAlignCenter, Auction.Texts^[7]);
    end;
  end;
  Auction.Form.knopfimage.Refresh;
end;
{$F+}

{ ADDRESS: ENGLISH 0x000517ea }
{ ADDRESS: ERWEITERT 0x000517ea }
{ ADDRESS: MAIN 0x000508ac }
procedure ScheduleAuction(Selector, Amount: LongInt);
var
  UnusedFrameWord: Word;
begin
{$IFDEF PLUS}
  if LanMatch then Exit;
{$ENDIF}
  Auction.Amounts[0] := Amount;
  Auction.LastBidAmount := Auction.Amounts[0];
  Auction.Selector := Integer(Selector);
  Auction.Form.Timer2.Enabled := True;
end;

{$F-}
{ ADDRESS: ENGLISH 0x00051825 }
{ ADDRESS: ERWEITERT 0x00051825 }
{ ADDRESS: MAIN 0x000508e7 }
procedure SettleWinningAuctionBid;
var
  ViewportPosition: LongInt;
begin
  WORLDOBJ.AdjustActorBalance(-Auction.Amounts[0], Byte(Auction.Bidder));
  if Auction.Bidder = 1 then
  begin
    GELDMENU.TGeldmenuform(MAP.FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountInvestments, -Auction.Amounts[0]);
    GELDMENU.TGeldmenuform(MAP.FinanceMenuFormPtr).RefreshFinanceTotalsIfVisible;
  end;
  ViewportPosition := MAP.PackedViewportOrigin;
  case Auction.Selector of
    MAP.NewsSurfChampionshipAuction:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsSurfChampionshipSponsored, Auction.Bidder, 0, Auction.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(MAP.FirstSurfVenueIdleTileKind, Byte(Auction.Bidder));
      end;
    MAP.NewsMissHolidayAuction:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsMissHolidaySponsored, Auction.Bidder, 0, Auction.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(MAP.FirstMissHolidayIdleTileKind, Byte(Auction.Bidder));
      end;
    MAP.NewsStonehengeAuction:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsStonehengeHandedOver, Auction.Bidder, 0, Auction.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(MAP.StonehengeTileKind, Byte(Auction.Bidder));
      end;
    MAP.NewsEasterStatuesAuction:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsEasterStatuesAuctioned, Auction.Bidder, 0, Auction.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(MAP.EasterStatuesTileKind, Byte(Auction.Bidder));
      end;
    MAP.NewsEarthquake:
      MONITOR.QueueNewsMessage(MAP.NewsEarthquakeOver, Auction.Bidder, 0, Auction.Amounts[0], 0, ViewportPosition, False);
    MAP.NewsIslandOpenAuction:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsIslandOpenSigned, Auction.Bidder, 0, Auction.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(MAP.TennisArenaIdleTileKind, Byte(Auction.Bidder));
      end;
    MAP.NewsEiffelTowerAuction:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsEiffelTowerDismantling, Auction.Bidder, 0, Auction.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(MAP.EiffelTowerTileKind, Byte(Auction.Bidder));
      end;
    MAP.NewsStatueOfLibertyAuction:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsStatueOfLibertySold, Auction.Bidder, 0, Auction.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(MAP.StatueOfLibertyTileKind, Byte(Auction.Bidder));
      end;
    MAP.NewsBuildingAuction:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsResortChangedOwner,
          MAP.TimedEventTablePtr^[MAP.BuildingAuctionEventIndex].FirstNameIndex,
          Auction.Bidder, Auction.Amounts[0], 0,
          MAP.TimedEventTablePtr^[MAP.BuildingAuctionEventIndex].PackedPosition, True);
        SOUND.SetBuildingFootprintOwner(MAP.TimedEventTablePtr^[MAP.BuildingAuctionEventIndex].PackedPosition,
          Byte(Auction.Bidder));
        WORLDOBJ.AdjustActorBalance(Auction.Amounts[0],
          Byte(MAP.TimedEventTablePtr^[MAP.BuildingAuctionEventIndex].FirstNameIndex));
      end;
    MAP.NewsActorLiquidationAuction:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsResortBoughtOut,
          MAP.TimedEventTablePtr^[MAP.ActorLiquidationEventIndex].FirstNameIndex,
          Auction.Bidder, Auction.Amounts[0], 0, ViewportPosition, False);
        SOUND.ReplaceActorOwnershipGridValue(Byte(MAP.TimedEventTablePtr^[MAP.ActorLiquidationEventIndex].FirstNameIndex),
          Byte(Auction.Bidder));
      end;
    MAP.NewsBigBenAuction:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsBigBenSold, Auction.Bidder, 0, Auction.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(MAP.BigBenTileKind, Byte(Auction.Bidder));
      end;
    MAP.NewsSphinxAuction:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsSphinxSold, Auction.Bidder, 0, Auction.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(MAP.SphinxTileKind, Byte(Auction.Bidder));
      end;
    MAP.NewsLeaningTowerAuction:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsLeaningTowerSold, Auction.Bidder, 0, Auction.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(MAP.LeaningTowerTileKind, Byte(Auction.Bidder));
      end;
    MAP.NewsBrandenburgGateAuction:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsBrandenburgGateSold, Auction.Bidder, 0, Auction.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(MAP.BrandenburgGateTileKind, Byte(Auction.Bidder));
      end;
    MAP.NewsPyramidAuction:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsPyramidSold, Auction.Bidder, 0, Auction.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(MAP.PyramidTileKind, Byte(Auction.Bidder));
      end;
  end;
end;

{ ADDRESS: ENGLISH 0x00051bc0 }
{ ADDRESS: ERWEITERT 0x00051bc0 }
{ ADDRESS: MAIN 0x00050c82 }
procedure ResolveAuctionWithComputerBid;
var
  Attempt: Integer;
  Offer, Bidder: LongInt;
begin
  if GFX.MaxInt32(Auction.Amounts[2], GFX.MaxInt32(Auction.Amounts[3], GFX.MaxInt32(Auction.Amounts[4],
          GFX.MaxInt32(Auction.Amounts[5], GFX.MaxInt32(Auction.Amounts[6],
              GFX.MaxInt32(Auction.Amounts[7], Auction.Amounts[8])))))) > Auction.Amounts[0] then
    for Attempt := 0 to 100 do
    begin
      Offer := Auction.Amounts[0] + (Auction.Amounts[0] div 20) * LongInt(Random(20));
      Bidder := Random(7) + 2;
      if Auction.Amounts[Integer(Bidder)] > Offer then
      begin
{$IFNDEF WIN32}
        Attempt := 100;
{$ENDIF}
        Auction.Bidder := Integer(Bidder);
        Auction.Amounts[0] := Offer;
        SettleWinningAuctionBid;
{$IFDEF WIN32}
        Break;
{$ENDIF}
      end;
    end
  else if Auction.Selector = MAP.NewsActorLiquidationAuction then
    SOUND.ClearActorOwnedMapObjects(Byte(MAP.TimedEventTablePtr^[MAP.ActorLiquidationEventIndex].FirstNameIndex));
end;

{ ADDRESS: ENGLISH 0x00051d1c }
{ ADDRESS: ERWEITERT 0x00051d1c }
{ ADDRESS: MAIN 0x00050dde }
procedure BeginAuction(Selector, Amount: LongInt);
var
  MediaNames: MONITOR.PSharedMonitorMediaNames absolute MAP.NewsMediaNamesPtr;
begin
  BAUEN.InitializeAuctionBidLimits(Amount);
  if (Selector = MAP.NewsBuildingAuction) and (MAP.TimedEventTablePtr^[MAP.BuildingAuctionEventIndex].FirstNamePair = 1) then
    ResolveAuctionWithComputerBid
  else
  begin
    Auction.Form.Timer1.Tag := 0;
    Auction.Form.Top := (Integer(MAP.DisplayHeight) - AuctionImageHeight) div 2;
    Auction.Form.Left := (Integer(MAP.DisplayWidth) - AuctionWindowWidth) div 2;
    Auction.Form.ClientWidth := AuctionWindowWidth;
    Auction.Form.ClientHeight := AuctionWindowHeight;
    Auction.Form.AuktionsImage.Top := AuctionTitleBarHeight;
    Auction.Form.AuktionsImage.Left := 0;
    Auction.Form.knopfimage.Top := AuctionTitleBarHeight + AuctionImageHeight;
    Auction.Form.knopfimage.Left := 0;
    Auction.Form.leiste.Top := 0;
    Auction.Form.leiste.Left := 0;
    Auction.Form.AuktionsImage.Width := AuctionWindowWidth;
    Auction.Form.AuktionsImage.Height := AuctionImageHeight;
    Auction.Form.knopfimage.Width := AuctionWindowWidth;
    Auction.Form.knopfimage.Height := AuctionPanelHeight;
    Auction.Form.leiste.Width := AuctionWindowWidth;
    Auction.Form.leiste.Height := AuctionTitleBarHeight;
{$IFDEF PLUS}
    with Auction.Form do
    begin
      ScaleChild(AuktionsImage);
      PrepareScaledBitmap(knopfimage);
      ScaleChild(knopfimage);
      PrepareScaledBitmap(leiste);
      ScaleChild(leiste);
      SetBounds((Screen.Width - AuctionWindowWidth * UIScale) div 2,
        (Screen.Height - AuctionWindowHeight * UIScale) div 2,
        AuctionWindowWidth * UIScale, AuctionWindowHeight * UIScale);
    end;
{$ENDIF}
    Auction.WorkBitmap := Graphics.TBitmap.Create;
    Auction.WorkBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktbild.BMP');
    Auction.WorkBitmapDC := Auction.WorkBitmap.Canvas.Handle;
    Auction.BackgroundCopyDC := Auction.Form.AuktionsImage.Canvas.Handle;
    WinProcs.BitBlt(Auction.BackgroundCopyDC, 0, 0, AuctionWindowWidth, AuctionImageHeight,
      Auction.WorkBitmapDC, 0, 0, SRCCOPY);
    Auction.WorkBitmap.Free;
    Auction.WorkBitmap := Graphics.TBitmap.Create;
    Auction.WorkBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktleis.BMP');
    Auction.WorkBitmapDC := Auction.WorkBitmap.Canvas.Handle;
{$IFDEF PLUS}
    Auction.BackgroundCopyDC := LogicalCanvas(Auction.Form.leiste).Handle;
{$ELSE}
    Auction.BackgroundCopyDC := Auction.Form.leiste.Canvas.Handle;
{$ENDIF}
    WinProcs.BitBlt(Auction.BackgroundCopyDC, 0, 0, AuctionWindowWidth, AuctionTitleBarHeight,
      Auction.WorkBitmapDC, 0, 0, SRCCOPY);
    Auction.WorkBitmap.Free;
    GFX.DrawBitmapText(Auction.Form.leiste, GFX.FontHighlight, 0, 1,
      AuctionRegions[AuctionRegionTitleBar].Right - AuctionRegions[AuctionRegionTitleBar].Left,
      0, TextAlignCenter, Auction.Texts^[10]);
    Auction.WorkBitmap := Graphics.TBitmap.Create;
    Auction.WorkBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktfens.BMP');
    Auction.WorkBitmapDC := Auction.WorkBitmap.Canvas.Handle;
{$IFDEF PLUS}
    Auction.BackgroundCopyDC := LogicalCanvas(Auction.Form.knopfimage).Handle;
{$ELSE}
    Auction.BackgroundCopyDC := Auction.Form.knopfimage.Canvas.Handle;
{$ENDIF}
    WinProcs.BitBlt(Auction.BackgroundCopyDC, 0, 0, AuctionWindowWidth, AuctionPanelHeight,
      Auction.WorkBitmapDC, 0, 0, SRCCOPY);
    Auction.WorkBitmap.Free;
    Auction.AuctionAnimationBitmap := Graphics.TBitmap.Create;
    Auction.AuctionAnimationBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktanim.BMP');
    Auction.WorkBitmap := Graphics.TBitmap.Create;
    Auction.WorkBitmap.LoadFromFile(MAP.BitmapDirectory + MediaNames^[Integer(Selector)].Image);
    Auction.WorkBitmapDC := Auction.WorkBitmap.Canvas.Handle;
    Auction.BackgroundCopyDC := Auction.Form.AuktionsImage.Canvas.Handle;
    WinProcs.BitBlt(Auction.BackgroundCopyDC, 54, 42, 125, 125, Auction.WorkBitmapDC, 0, 0, SRCCOPY);
    Auction.WorkBitmap.Free;
    GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 46, 8, 128, 0, TextAlignCenter, Auction.Texts^[8]);
    GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 46, 22, 128, 0, TextAlignCenter,
      GFX.FormatScaledInteger(Auction.Amounts[0]) + ' ' +
        MAP.SharedTextPointers.CurrencyTextPtr^);
    if DATEN.GameFeatureFlags[DATEN.FeatureAuctionStartPrompt] <> 0 then
    begin
      GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 200, 6, 100, 0, TextAlignCenter, Auction.Texts^[0]);
      GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 200, 17, 100, 0, TextAlignCenter, Auction.Texts^[11]);
      Auction.Active := False;
    end
    else
    begin
      GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 200, 6, 100, 0, TextAlignCenter,
        GFX.FormatScaledInteger(Auction.Amounts[0] div 20) + ' ' +
          MAP.SharedTextPointers.CurrencyTextPtr^);
      GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 200, 17, 100, 0, TextAlignCenter, Auction.Texts^[2]);
      Auction.Active := True;
    end;
    GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 200, 35, 100, 0, TextAlignCenter, Auction.Texts^[0]);
    GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 200, 46, 100, 0, TextAlignCenter, Auction.Texts^[1]);
    INFOBOXU.TInfobox2(MAP.InfoBoxFormPtr).HideInfoBox;
    MONITOR.CloseNewsMonitor;
    Auction.Form.AuktionsImage.Enabled := True;
    Auction.Form.knopfimage.Enabled := True;
    Auction.Form.leiste.Enabled := True;
    Auction.Form.Enabled := True;
    Auction.Form.AuktionsImage.Visible := True;
    Auction.Form.knopfimage.Visible := True;
    Auction.Form.leiste.Visible := True;
    Auction.Form.Visible := True;
    Auction.Form.Show;
    Auction.Form.AuktionsImage.Refresh;
    Auction.Form.knopfimage.Refresh;
    Auction.Form.leiste.Refresh;
    Auction.AuctionBackgroundBitmap := Graphics.TBitmap.Create;
    Auction.AuctionBackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktbild.BMP');
    Auction.BackgroundCopyDC := Auction.AuctionBackgroundBitmap.Canvas.Handle;
    Auction.WorkBitmap := Graphics.TBitmap.Create;
    Auction.WorkBitmap.LoadFromFile(MAP.BitmapDirectory + 'aukthand.BMP');
    Auction.WorkBitmapDC := Auction.WorkBitmap.Canvas.Handle;
    Auction.AuctionPanelBitmap := Graphics.TBitmap.Create;
    Auction.AuctionPanelBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktfens.BMP');
    Auction.BidderSeat := 1;
    Auction.Bidder := 0;
    Auction.Phase := AuctionPhaseWaiting;
    SCHIRM.PauseMainAnimationTimer;
    DATEN.SaveAndDisableOtherWindows(DATEN.WindowIndexAuction);
    Auction.PressedRegion := 0;
    Auction.Form.Timer3.Enabled := True;
    Auction.Limit := 0;
    Auction.Ticks := 0;
    Auction.TickStamp := 0;
  end;
end;

{ ADDRESS: ENGLISH 0x0005252d }
{ ADDRESS: ERWEITERT 0x0005252d }
{ ADDRESS: MAIN 0x000515ef }
procedure RaiseAuctionBid(Bidder: Integer);
var
  BidderSeatMap: DATEN.TOwnerPaletteIndicesView absolute DATEN.EndingFinanceColorState;
  Stamp: LongInt;
  SpriteY: Integer;
begin
  Auction.Form.Timer3.Enabled := False;
  Auction.BidderSeat := BidderSeatMap.Values[Bidder];
  Auction.Phase := AuctionPhaseBidPlaced;
  Auction.Amounts[0] := Auction.Amounts[0] div 20 + Auction.Amounts[0];
  Auction.LastBidAmount := Auction.Amounts[0];
  Auction.Bidder := Bidder;
  DrawAuctionBidPanel(Bidder);
  { kept: the loop below stores these again before any read; dropping them changes the generated code. }
  Auction.WorkBitmapDC := Auction.WorkBitmap.Canvas.Handle;
  Auction.BackgroundCopyDC := Auction.AuctionBackgroundBitmap.Canvas.Handle;
  Auction.AuctionImageDC := Auction.Form.AuktionsImage.Canvas.Handle;
  Stamp := GetTickCount;
  SpriteY := AuctionImageHeight;
  while SpriteY > 167 do
  begin
    Auction.WorkBitmapDC := Auction.WorkBitmap.Canvas.Handle;
    Auction.BackgroundCopyDC := Auction.AuctionBackgroundBitmap.Canvas.Handle;
    Auction.AuctionImageDC := Auction.Form.AuktionsImage.Canvas.Handle;
    WinProcs.BitBlt(Auction.AuctionImageDC, Auction.BidderSeat * 40 - 20, 167, 24, 68, Auction.BackgroundCopyDC,
      Auction.BidderSeat * 40 - 20, 167, SRCCOPY);
    WinProcs.BitBlt(Auction.AuctionImageDC, Auction.BidderSeat * 40 - 20, SpriteY, 24, 68,
      Auction.WorkBitmapDC, 0, 0, SRCAND);
    WinProcs.BitBlt(Auction.AuctionImageDC, Auction.BidderSeat * 40 - 20, SpriteY, 24, 68, Auction.WorkBitmapDC,
      Auction.BidderSeat * 24, 0, SRCINVERT);
    Auction.Form.AuktionsImage.Refresh;
    repeat until Stamp + 25 <= GetTickCount;
    Stamp := GetTickCount;
    SpriteY := SpriteY - 4;
  end;
  SpriteY := 167;
  while SpriteY < 238 do
  begin
    Auction.WorkBitmapDC := Auction.WorkBitmap.Canvas.Handle;
    Auction.BackgroundCopyDC := Auction.AuctionBackgroundBitmap.Canvas.Handle;
    Auction.AuctionImageDC := Auction.Form.AuktionsImage.Canvas.Handle;
    WinProcs.BitBlt(Auction.AuctionImageDC, Auction.BidderSeat * 40 - 20, 167, 24, 68, Auction.BackgroundCopyDC,
      Auction.BidderSeat * 40 - 20, 167, SRCCOPY);
    WinProcs.BitBlt(Auction.AuctionImageDC, Auction.BidderSeat * 40 - 20, SpriteY, 24, 68,
      Auction.WorkBitmapDC, 0, 0, SRCAND);
    WinProcs.BitBlt(Auction.AuctionImageDC, Auction.BidderSeat * 40 - 20, SpriteY, 24, 68, Auction.WorkBitmapDC,
      Auction.BidderSeat * 24, 0, SRCINVERT);
    Auction.Form.AuktionsImage.Refresh;
    repeat until Stamp + 25 <= GetTickCount;
    Stamp := GetTickCount;
    SpriteY := SpriteY + 4;
  end;
  DrawAuctionBidPanel(Bidder);
  Auction.Form.Timer3.Enabled := True;
end;
{$F+}

{ ADDRESS: ENGLISH 0x0005284b }
{ ADDRESS: ERWEITERT 0x0005284b }
{ ADDRESS: MAIN 0x0005190d }
procedure TAuktionsform.Timer1Timer(Sender: TObject);
begin
  Auction.Form.Timer1.Enabled := False;
  if Timer1.Tag = 0 then CloseAuctionWindow;
  SettleWinningAuctionBid;
end;

{ ADDRESS: ENGLISH 0x0005287e }
{ ADDRESS: ERWEITERT 0x0005287e }
{ ADDRESS: MAIN 0x00051940 }
procedure TAuktionsform.Timer2Timer(Sender: TObject);
begin
  if MAP.NewsSpeechOpen = 0 then
  begin
    Auction.Form.Timer2.Enabled := False;
    BeginAuction(LongInt(Auction.Selector), Auction.Amounts[0]);
  end;
end;

{ ADDRESS: ENGLISH 0x000528b1 }
{ ADDRESS: ERWEITERT 0x000528b1 }
{ ADDRESS: MAIN 0x00051973 }
procedure TAuktionsform.Timer3Timer(Sender: TObject);
var
  Bidder, UnusedFrameLong: LongInt;
begin
  if Auction.Active then
  begin
    Inc(Auction.Ticks);
    if Auction.Phase <> AuctionPhaseWaiting then
      if Auction.Ticks > Auction.Limit + 10 then
      begin
        if Random(20) = 1 then
        begin
          Inc(Auction.Phase);
          Auction.TickStamp := GetTickCount;
          case Auction.Phase of
            AuctionPhaseGoingOnce: PlaySoundEffect(SoundAuctionGoingOnce);
            AuctionPhaseGoingTwice: PlaySoundEffect(SoundAuctionGoingTwice);
            AuctionPhaseSold: PlaySoundEffect(SoundAuctionSold);
          end;
          Auction.StageSpriteAnimating := True;
          DrawAuctionBidPanel(Auction.Bidder);
          Auction.Limit := 0;
          Auction.Ticks := 0;
          if Auction.Phase = AuctionPhaseSold then
          begin
            Auction.PanelBitmapDC := Auction.AuctionPanelBitmap.Canvas.Handle;
{$IFDEF PLUS}
            Auction.TransferBlitDC := LogicalCanvas(Auction.Form.knopfimage).Handle;
{$ELSE}
            Auction.TransferBlitDC := Auction.Form.knopfimage.Canvas.Handle;
{$ENDIF}
            WinProcs.BitBlt(Auction.TransferBlitDC, AuctionRegions[AuctionRegionBidPanel].Left,
              AuctionRegions[AuctionRegionBidPanel].Top, AuctionWindowWidth, AuctionPanelHeight,
              Auction.PanelBitmapDC, 0, 0, SRCCOPY);
            GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 46, 10, 128, 1, TextAlignCenter,
              DATEN.TileOwnerDisplayNames[Auction.Bidder] + ' ' + Auction.Texts^[9]);
            Auction.Form.Timer1.Enabled := True;
          end;
        end;
        if Random(15) = 1 then
          if not Auction.StageSpriteAnimating then Auction.SideSpriteAnimating := True;
      end;
    if not Auction.Form.Timer1.Enabled then
    begin
      Bidder := Random(7) + 2;
      if LongInt(Auction.Bidder) <> Bidder then
        if Auction.PressedRegion = 0 then
          if Random(30) = 1 then
            if Auction.Amounts[Integer(Bidder)] > Auction.Amounts[0] then
              RaiseAuctionBid(Integer(Bidder));
    end;
    if Auction.Form.AuktionsImage.Visible = True then DrawAuctionAnimationFrame;
  end;
end;

{ ADDRESS: ENGLISH 0x00052ab5 }
{ ADDRESS: ERWEITERT 0x00052ab5 }
{ ADDRESS: MAIN 0x00051b77 }
procedure TAuktionsform.leisteMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if PointInAuctionRegion(X, Y, AuctionRegionCloseButton) then
  begin
    Auction.PressedRegion := AuctionRegionCloseButton;
    Auction.BlitSourceDC := Graphics.TBitmap(MAP.SharedButtonBitmaps[MAP.SharedBitmapClosePressed]).Canvas.Handle;
{$IFDEF PLUS}
    Auction.TransferBlitDC := LogicalCanvas(Auction.Form.leiste).Handle;
{$ELSE}
    Auction.TransferBlitDC := Auction.Form.leiste.Canvas.Handle;
{$ENDIF}
    WinProcs.BitBlt(Auction.TransferBlitDC, 0, 0, AuctionTitleBarHeight, AuctionTitleBarHeight,
      Auction.BlitSourceDC, 0, 0, SRCCOPY);
    Auction.Form.leiste.Refresh;
    ResolveAuctionWithComputerBid;
  end;
  if PointInAuctionRegion(X, Y, AuctionRegionTitleBar) then
  begin
    Auction.PressedRegion := AuctionRegionTitleBar;
    GetCursorPos(DragOffset);
    DragOffset.X := DragOffset.X - Auction.Form.Left;
    DragOffset.Y := DragOffset.Y - Auction.Form.Top;
    Auction.Form.ClientHeight := AuctionTitleBarHeight{$IFDEF PLUS} * UIScale{$ENDIF};
    Auction.TitleCollapsed := Byte(ssDouble in Shift);
  end;
end;

{ ADDRESS: ENGLISH 0x00052b8b }
{ ADDRESS: ERWEITERT 0x00052b8b }
{ ADDRESS: MAIN 0x00051c4d }
procedure TAuktionsform.leisteMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  CursorPoint: TPoint absolute MAP.WindowDragCursor;
begin
  if (Auction.PressedRegion = AuctionRegionTitleBar) and (ssLeft in Shift) then
  begin
    GetCursorPos(CursorPoint);
    Auction.Form.Left := Integer(GFX.MinInt32(
      LongInt(Integer(MAP.DisplayWidth) - Auction.Form.Width),
      GFX.MaxInt32(0, LongInt(CursorPoint.X - DragOffset.X))));
    Auction.Form.Top := Integer(GFX.MinInt32(
      LongInt(Integer(MAP.DisplayHeight) - Auction.Form.Height),
      GFX.MaxInt32(0, LongInt(CursorPoint.Y - DragOffset.Y))));
  end;
end;

{ ADDRESS: ENGLISH 0x00052c1e }
{ ADDRESS: ERWEITERT 0x00052c1e }
{ ADDRESS: MAIN 0x00051ce0 }
procedure TAuktionsform.leisteMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (Auction.PressedRegion = AuctionRegionTitleBar) and (Auction.TitleCollapsed = 0) then
    Auction.Form.ClientHeight := AuctionWindowHeight{$IFDEF PLUS} * UIScale{$ENDIF};
  if PointInAuctionRegion(X, Y, AuctionRegionCloseButton) and (Auction.PressedRegion = AuctionRegionCloseButton) and
    (Timer1.Tag = 0) then CloseAuctionWindow;
  Auction.TitleStripWorkBitmap := Graphics.TBitmap.Create;
  Auction.TitleStripWorkBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktleis.BMP');
  Auction.TransferBlitDC := Auction.TitleStripWorkBitmap.Canvas.Handle;
{$IFDEF PLUS}
  Auction.BackgroundCopyDC := LogicalCanvas(Auction.Form.leiste).Handle;
{$ELSE}
  Auction.BackgroundCopyDC := Auction.Form.leiste.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(Auction.BackgroundCopyDC, 0, 0, AuctionWindowWidth, AuctionTitleBarHeight,
    Auction.TransferBlitDC, 0, 0, SRCCOPY);
  Auction.TitleStripWorkBitmap.Free;
  GFX.DrawBitmapText(Auction.Form.leiste, GFX.FontHighlight, 0, 0,
    AuctionRegions[AuctionRegionTitleBar].Right - AuctionRegions[AuctionRegionTitleBar].Left,
    0, TextAlignCenter, Auction.Texts^[10]);
  Auction.Form.leiste.Refresh;
  Auction.PressedRegion := 0;
end;

{ ADDRESS: ENGLISH 0x00052d61 }
{ ADDRESS: ERWEITERT 0x00052d61 }
{ ADDRESS: MAIN 0x00051e23 }
procedure TAuktionsform.knopfimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Auction.Form.Timer1.Enabled then Exit;
  if (DATEN.GameFeatureFlags[DATEN.FeatureAuctionStartPrompt] <> 0) and not Auction.Active then
  begin
    if PointInAuctionRegion(X, Y, AuctionRegionBidButton) then
    begin
      Auction.PressedRegion := AuctionRegionBidButton;
      Auction.ButtonStripWorkBitmap := Graphics.TBitmap.Create;
      Auction.ButtonStripWorkBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktknop.BMP');
      Auction.BlitSourceDC := Auction.ButtonStripWorkBitmap.Canvas.Handle;
{$IFDEF PLUS}
      Auction.TransferBlitDC := LogicalCanvas(Auction.Form.knopfimage).Handle;
{$ELSE}
      Auction.TransferBlitDC := Auction.Form.knopfimage.Canvas.Handle;
{$ENDIF}
      WinProcs.BitBlt(Auction.TransferBlitDC, AuctionRegions[AuctionRegionBidButton].Left,
        AuctionRegions[AuctionRegionBidButton].Top, 102, 26,
        Auction.BlitSourceDC, 0, 0, SRCCOPY);
      Auction.ButtonStripWorkBitmap.Free;
      GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 201, 6, 100, 0, TextAlignCenter, Auction.Texts^[0]);
      GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 201, 18, 100, 0, TextAlignCenter, Auction.Texts^[11]);
      Auction.Form.knopfimage.Refresh;
    end;
  end
  else if PointInAuctionRegion(X, Y, AuctionRegionBidButton) then
    if Auction.Amounts[0] div 20 + Auction.Amounts[0] <= Auction.Amounts[1] then
    begin
      Auction.PressedRegion := AuctionRegionBidButton;
      Auction.ButtonStripWorkBitmap := Graphics.TBitmap.Create;
      Auction.ButtonStripWorkBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktknop.BMP');
      Auction.BlitSourceDC := Auction.ButtonStripWorkBitmap.Canvas.Handle;
{$IFDEF PLUS}
      Auction.TransferBlitDC := LogicalCanvas(Auction.Form.knopfimage).Handle;
{$ELSE}
      Auction.TransferBlitDC := Auction.Form.knopfimage.Canvas.Handle;
{$ENDIF}
      WinProcs.BitBlt(Auction.TransferBlitDC, AuctionRegions[AuctionRegionBidButton].Left,
        AuctionRegions[AuctionRegionBidButton].Top, 102, 26,
        Auction.BlitSourceDC, 0, 0, SRCCOPY);
      Auction.ButtonStripWorkBitmap.Free;
      GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 201, 6, 100, 0, TextAlignCenter,
        GFX.FormatScaledInteger(Auction.Amounts[0] div 20) + ' ' +
          MAP.SharedTextPointers.CurrencyTextPtr^);
      GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 201, 18, 100, 0, TextAlignCenter, Auction.Texts^[2]);
      Auction.Form.knopfimage.Refresh;
    end
    else
      GFX.ShowStatusMessage(MAP.StatusPlayerCannotAfford);
  if PointInAuctionRegion(X, Y, AuctionRegionWithdrawButton) then
  begin
    Auction.PressedRegion := AuctionRegionWithdrawButton;
    Auction.ButtonStripWorkBitmap := Graphics.TBitmap.Create;
    Auction.ButtonStripWorkBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktknop.BMP');
    Auction.BlitSourceDC := Auction.ButtonStripWorkBitmap.Canvas.Handle;
{$IFDEF PLUS}
    Auction.TransferBlitDC := LogicalCanvas(Auction.Form.knopfimage).Handle;
{$ELSE}
    Auction.TransferBlitDC := Auction.Form.knopfimage.Canvas.Handle;
{$ENDIF}
    WinProcs.BitBlt(Auction.TransferBlitDC, AuctionRegions[AuctionRegionWithdrawButton].Left,
      AuctionRegions[AuctionRegionWithdrawButton].Top, 102, 26,
      Auction.BlitSourceDC, 0, 0, SRCCOPY);
    Auction.ButtonStripWorkBitmap.Free;
    GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 201, 35, 100, 0, TextAlignCenter, Auction.Texts^[0]);
    GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 201, 46, 100, 0, TextAlignCenter, Auction.Texts^[1]);
    Auction.Form.knopfimage.Refresh;
    ResolveAuctionWithComputerBid;
  end;
end;

{ ADDRESS: ENGLISH 0x00053146 }
{ ADDRESS: ERWEITERT 0x00053146 }
{ ADDRESS: MAIN 0x00052208 }
procedure TAuktionsform.knopfimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (DATEN.GameFeatureFlags[DATEN.FeatureAuctionStartPrompt] <> 0) and not Auction.Active then
  begin
    if PointInAuctionRegion(X, Y, AuctionRegionBidButton) and (Auction.PressedRegion = AuctionRegionBidButton) then
    begin
      Auction.Active := True;
      Auction.PanelBitmapDC := Auction.AuctionPanelBitmap.Canvas.Handle;
{$IFDEF PLUS}
      Auction.TransferBlitDC := LogicalCanvas(Auction.Form.knopfimage).Handle;
{$ELSE}
      Auction.TransferBlitDC := Auction.Form.knopfimage.Canvas.Handle;
{$ENDIF}
      WinProcs.BitBlt(Auction.TransferBlitDC, AuctionRegions[AuctionRegionBidPanel].Left,
        AuctionRegions[AuctionRegionBidPanel].Top, AuctionWindowWidth, AuctionPanelHeight,
        Auction.PanelBitmapDC, 0, 0, SRCCOPY);
      GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 46, 8, 128, 0, TextAlignCenter, Auction.Texts^[8]);
      GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 46, 22, 128, 0, TextAlignCenter,
        GFX.FormatScaledInteger(Auction.Amounts[0]) + ' ' +
          MAP.SharedTextPointers.CurrencyTextPtr^);
      GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 200, 6, 100, 0, TextAlignCenter,
        GFX.FormatScaledInteger(Auction.Amounts[0] div 20) + ' ' +
          MAP.SharedTextPointers.CurrencyTextPtr^);
      GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 200, 17, 100, 0, TextAlignCenter, Auction.Texts^[2]);
      GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 200, 35, 100, 0, TextAlignCenter, Auction.Texts^[0]);
      GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 200, 46, 100, 0, TextAlignCenter, Auction.Texts^[1]);
      Auction.Form.knopfimage.Refresh;
    end;
  end
  else if PointInAuctionRegion(X, Y, AuctionRegionBidButton) and (Auction.PressedRegion = AuctionRegionBidButton) then
    RaiseAuctionBid(1);
  if PointInAuctionRegion(X, Y, AuctionRegionWithdrawButton) and (Auction.PressedRegion = AuctionRegionWithdrawButton) and
    (Timer1.Tag = 0) then CloseAuctionWindow;
  Auction.PressedRegion := 0;
end;

{ ADDRESS: ENGLISH 0x00053387 }
{ ADDRESS: ERWEITERT 0x00053387 }
{ ADDRESS: MAIN 0x00052449 }
procedure LoadAuctionTextResources;
var
  CaptionIndex: ShortInt;
  Line: string;
  DataFile: Text;
begin
  {$I-}
  GetMem(Auction.Texts, SizeOf(TAuctionCaptions));
  Assign(DataFile, MAP.TextDirectory + 'auktion.txt');
  Reset(DataFile);
  for CaptionIndex := 0 to AuctionCaptionCount - 1 do
  begin
    ReadLn(DataFile, Line);
    Auction.Texts^[CaptionIndex] := Line;
  end;
  Close(DataFile);
  Auction.StageSpriteAnimating := False;
  Auction.SideSpriteAnimating := False;
  Auction.StageSpriteFrame := 0;
  Auction.SideSpriteFrame := 0;
  {$I+}
end;

{ ADDRESS: ENGLISH 0x0005342f }
{ ADDRESS: ERWEITERT 0x0005342f }
{ ADDRESS: MAIN 0x000524f1 }
procedure FreeAuctionTextResources;
begin
  FreeMem(Auction.Texts, SizeOf(TAuctionCaptions));
end;

{ ADDRESS: ENGLISH 0x00053444 }
{ ADDRESS: ERWEITERT 0x00053444 }
{ ADDRESS: MAIN 0x00052506 }
procedure ReadAuctionState(var StateFile: file);
begin
  {$I-}
  BlockRead(StateFile, Auction.Bidder, 2);
  BlockRead(StateFile, Auction.Amounts[0], 4);
  BlockRead(StateFile, Auction.BidderSeat, 2);
  BlockRead(StateFile, Auction.Selector, 2);
  BlockRead(StateFile, Auction.SavedOnlyByte, 1);
  BlockRead(StateFile, Auction.PressedRegion, 1);
  BlockRead(StateFile, Auction.TitleCollapsed, 1);
  BlockRead(StateFile, Auction.LastBidAmount, 4);
  BlockRead(StateFile, Auction.Phase, 2);
  BlockRead(StateFile, Auction.Ticks, 4);
  BlockRead(StateFile, Auction.Limit, 4);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x00053532 }
{ ADDRESS: ERWEITERT 0x00053532 }
{ ADDRESS: MAIN 0x000525f4 }
procedure WriteAuctionState(var StateFile: file);
begin
  {$I-}
  BlockWrite(StateFile, Auction.Bidder, 2);
  BlockWrite(StateFile, Auction.Amounts[0], 4);
  BlockWrite(StateFile, Auction.BidderSeat, 2);
  BlockWrite(StateFile, Auction.Selector, 2);
  BlockWrite(StateFile, Auction.SavedOnlyByte, 1);
  BlockWrite(StateFile, Auction.PressedRegion, 1);
  BlockWrite(StateFile, Auction.TitleCollapsed, 1);
  BlockWrite(StateFile, Auction.LastBidAmount, 4);
  BlockWrite(StateFile, Auction.Phase, 2);
  BlockWrite(StateFile, Auction.Ticks, 4);
  BlockWrite(StateFile, Auction.Limit, 4);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x00053620 }
{ ADDRESS: ERWEITERT 0x00053620 }
{ ADDRESS: MAIN 0x000526e4 }
procedure TAuktionsform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Shift = []) or (Shift = [ssShift]) then
  begin
    case Key of
      VK_ESCAPE, VK_SPACE:
        begin
          CloseAuctionWindow;
          ResolveAuctionWithComputerBid;
        end;
{$IFNDEF EXPANDED}
      VK_RETURN:
        if (DATEN.GameFeatureFlags[DATEN.FeatureAuctionStartPrompt] <> 0) and not Auction.Active then
        begin
          Auction.Active := True;
          Auction.PanelBitmapDC := Auction.AuctionPanelBitmap.Canvas.Handle;
          Auction.TransferBlitDC := Auction.Form.knopfimage.Canvas.Handle;
          WinProcs.BitBlt(Auction.TransferBlitDC, AuctionRegions[AuctionRegionBidPanel].Left,
            AuctionRegions[AuctionRegionBidPanel].Top, AuctionWindowWidth, AuctionPanelHeight,
            Auction.PanelBitmapDC, 0, 0, SRCCOPY);
          GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 46, 8, 128, 0, TextAlignCenter, Auction.Texts^[8]);
          GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 46, 22, 128, 0, TextAlignCenter,
            GFX.FormatScaledInteger(Auction.Amounts[0]) + ' ' +
              MAP.SharedTextPointers.CurrencyTextPtr^);
          GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 200, 6, 100, 0, TextAlignCenter,
            GFX.FormatScaledInteger(Auction.Amounts[0] div 20) + ' ' +
              MAP.SharedTextPointers.CurrencyTextPtr^);
          GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 200, 17, 100, 0, TextAlignCenter,
            Auction.Texts^[2]);
          GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 200, 35, 100, 0, TextAlignCenter,
            Auction.Texts^[0]);
          GFX.DrawBitmapText(Auction.Form.knopfimage, GFX.FontHighlight, 200, 46, 100, 0, TextAlignCenter,
            Auction.Texts^[1]);
          Auction.Form.knopfimage.Refresh;
        end
        else
          RaiseAuctionBid(1);
{$ENDIF}
    end;
  end
  else if (Shift = [ssAlt]) and (Key = VK_F4) then
  begin
    CloseAuctionWindow;
    ResolveAuctionWithComputerBid;
  end;
end;
end.
