unit Auktion;
{ Pascal reconstruction of German code segment 5 (15943 bytes).
  Role: form TAuktionsform (component count 6).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses WinTypes, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, UIBASE;

const
  AuctionCaptionCount = 12;
  SabotageActionCount = 9;
  SabotageAllowedBuildingCount = 6;
type
  TAuktionsform = class;
  TAuctionCaptions = UIBASE.TAuctionCaptions;
  PAuctionCaptions = UIBASE.PAuctionCaptions;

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
  AuctionForm: TAuktionsform absolute MAP.AuctionDecisions;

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
  MAP.AuctionDecisions.AnimationBitmapDC := MAP.AuctionDecisions.AuctionAnimationBitmapPtr.Canvas.Handle;
  MAP.AuctionDecisions.AuctionImageDC := AuctionForm.AuktionsImage.Canvas.Handle;
  if MAP.AuctionDecisions.TickStamp + 800 < GetTickCount then
    WinProcs.BitBlt(MAP.AuctionDecisions.AuctionImageDC, 240, 77, 20, 18, MAP.AuctionDecisions.AnimationBitmapDC, 0, 0,
      SRCCOPY)
  else
    WinProcs.BitBlt(MAP.AuctionDecisions.AuctionImageDC, 240, 77, 20, 18, MAP.AuctionDecisions.AnimationBitmapDC,
      Random(7) * 20, 0, SRCCOPY);
  if Random(20) = 1 then
    WinProcs.BitBlt(MAP.AuctionDecisions.AuctionImageDC, 237, 53, 24, 8, MAP.AuctionDecisions.AnimationBitmapDC,
      (Random(4) + 1) * 24, 18, SRCCOPY)
  else
    WinProcs.BitBlt(MAP.AuctionDecisions.AuctionImageDC, 237, 53, 24, 8, MAP.AuctionDecisions.AnimationBitmapDC, 0, 18,
      SRCCOPY);
  if Random(20) = 1 then
    WinProcs.BitBlt(MAP.AuctionDecisions.AuctionImageDC, 234, 37, 32, 15, MAP.AuctionDecisions.AnimationBitmapDC,
      (Random(4) + 1) * 32, 26, SRCCOPY)
  else
    WinProcs.BitBlt(MAP.AuctionDecisions.AuctionImageDC, 234, 37, 32, 15, MAP.AuctionDecisions.AnimationBitmapDC, 0, 26,
      SRCCOPY);
  if MAP.AuctionDecisions.StageSpriteAnimating = True then
  begin
    WinProcs.BitBlt(MAP.AuctionDecisions.AuctionImageDC, 194, 124, 54, 34, MAP.AuctionDecisions.AnimationBitmapDC,
      AuctionStageSpritePositions[MAP.AuctionDecisions.StageSpriteFrame].X,
      AuctionStageSpritePositions[MAP.AuctionDecisions.StageSpriteFrame].Y, SRCCOPY);
    Inc(MAP.AuctionDecisions.StageSpriteFrame);
    if MAP.AuctionDecisions.StageSpriteFrame = 5 then
      PlaySoundEffect(SoundAuctionGavel);
    if MAP.AuctionDecisions.StageSpriteFrame = 7 then
    begin
      MAP.AuctionDecisions.StageSpriteFrame := 0;
      MAP.AuctionDecisions.StageSpriteAnimating := False;
    end;
  end
  else
    WinProcs.BitBlt(MAP.AuctionDecisions.AuctionImageDC, 194, 124, 54, 34, MAP.AuctionDecisions.AnimationBitmapDC,
      AuctionStageSpritePositions[0].X,
      AuctionStageSpritePositions[0].Y, SRCCOPY);
  if MAP.AuctionDecisions.SideSpriteAnimating = True then
  begin
    WinProcs.BitBlt(MAP.AuctionDecisions.AuctionImageDC, 282, 149, 52, 30, MAP.AuctionDecisions.AnimationBitmapDC,
      AuctionSideSpritePositions[MAP.AuctionDecisions.SideSpriteFrame].X,
        AuctionSideSpritePositions[MAP.AuctionDecisions.SideSpriteFrame].Y, SRCCOPY);
    Inc(MAP.AuctionDecisions.SideSpriteFrame);
    if MAP.AuctionDecisions.SideSpriteFrame = 4 then
    begin
      MAP.AuctionDecisions.SideSpriteFrame := 0;
      MAP.AuctionDecisions.SideSpriteAnimating := False;
    end;
  end
  else
    WinProcs.BitBlt(MAP.AuctionDecisions.AuctionImageDC, 282, 149, 52, 30, MAP.AuctionDecisions.AnimationBitmapDC,
      AuctionSideSpritePositions[0].X,
      AuctionSideSpritePositions[0].Y, SRCCOPY);
  AuctionForm.AuktionsImage.Refresh;
end;
{$F+}

{ ADDRESS: ENGLISH 0x000513b4 }
{ ADDRESS: ERWEITERT 0x000513b4 }
{ ADDRESS: MAIN 0x00050476 }
procedure CloseAuctionWindow;
begin
  AuctionForm.Timer1.Tag := 1;
  AuctionForm.Timer3.Enabled := False;
  AuctionForm.ClientWidth := 0;
  AuctionForm.ClientHeight := 0;
  AuctionForm.AuktionsImage.Width := 0;
  AuctionForm.AuktionsImage.Height := 0;
  AuctionForm.knopfimage.Width := 0;
  AuctionForm.knopfimage.Height := 0;
  AuctionForm.leiste.Width := 0;
  AuctionForm.leiste.Height := 0;
  AuctionForm.AuktionsImage.Visible := False;
  AuctionForm.leiste.Visible := False;
  AuctionForm.knopfimage.Visible := False;
  AuctionForm.Visible := False;
  TForm(MAP.MainScreenFormPtr).Show;
  MAP.AuctionDecisions.AuctionBackgroundBitmapPtr.Free;
  MAP.AuctionDecisions.WorkBitmapPtr.Free;
  MAP.AuctionDecisions.AuctionAnimationBitmapPtr.Free;
  SCHIRM.ResumeMainAnimationTimer;
  DATEN.RestoreWindowEnabledStates;
end;

{$F-}
{ ADDRESS: ENGLISH 0x000514e1 }
{ ADDRESS: ERWEITERT 0x000514e1 }
{ ADDRESS: MAIN 0x000505a3 }
procedure DrawAuctionBidPanel(Bidder: Integer);
begin
  if AuctionForm.Timer1.Enabled then Exit;
  MAP.AuctionDecisions.PanelBitmapDC := MAP.AuctionDecisions.AuctionPanelBitmapPtr.Canvas.Handle;
{$IFDEF PLUS}
  MAP.AuctionDecisions.TransferBlitDC := LogicalCanvas(AuctionForm.knopfimage).Handle;
{$ELSE}
  MAP.AuctionDecisions.TransferBlitDC := AuctionForm.knopfimage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(MAP.AuctionDecisions.TransferBlitDC, AuctionRegions[AuctionRegionBidPanel].Left,
    AuctionRegions[AuctionRegionBidPanel].Top, AuctionWindowWidth, AuctionPanelHeight,
    MAP.AuctionDecisions.PanelBitmapDC, 0, 0, SRCCOPY);
  GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 200, 35, 100, 0, TextAlignCenter,
    MAP.AuctionDecisions.TextsPtr^[0]);
  GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 200, 46, 100, 0, TextAlignCenter,
    MAP.AuctionDecisions.TextsPtr^[1]);
  if (DATEN.GameFeatureFlags[DATEN.FeatureAuctionStartPrompt] <> 0) and not MAP.AuctionDecisions.Active then
  begin
    GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 200, 6, 100, 0, TextAlignCenter,
      MAP.AuctionDecisions.TextsPtr^[0]);
    GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 200, 17, 100, 0, TextAlignCenter,
      MAP.AuctionDecisions.TextsPtr^[11]);
  end
  else
  begin
    GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 200, 6, 100, 0, TextAlignCenter,
      GFX.FormatScaledInteger(MAP.AuctionDecisions.Amounts[0] div 20) + ' ' +
        MAP.SharedTextPointers.CurrencyTextPtr^);
    GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 200, 17, 100, 0, TextAlignCenter,
      MAP.AuctionDecisions.TextsPtr^[2]);
    GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 46, 8, 128, 0, TextAlignCenter,
      MAP.AuctionDecisions.TextsPtr^[3]);
    GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 46, 20, 128, 0, TextAlignCenter,
      GFX.FormatScaledInteger(MAP.AuctionDecisions.Amounts[0]) + ' ' +
        MAP.SharedTextPointers.CurrencyTextPtr^);
    GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 46, 32, 128, 0, TextAlignCenter,
      MAP.AuctionDecisions.TextsPtr^[4] + ' ' + DATEN.TileOwnerDisplayNames[Bidder]);
    case MAP.AuctionDecisions.Phase of
      AuctionPhaseGoingOnce:
        GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 46, 44, 128, 0, TextAlignCenter,
          MAP.AuctionDecisions.TextsPtr^[5]);
      AuctionPhaseGoingTwice:
        GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 46, 44, 128, 0, TextAlignCenter,
          MAP.AuctionDecisions.TextsPtr^[6]);
      AuctionPhaseSold:
        GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 46, 44, 128, 0, TextAlignCenter,
          MAP.AuctionDecisions.TextsPtr^[7]);
    end;
  end;
  AuctionForm.knopfimage.Refresh;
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
  MAP.AuctionDecisions.Amounts[0] := Amount;
  MAP.AuctionDecisions.LastBidAmount := MAP.AuctionDecisions.Amounts[0];
  MAP.AuctionDecisions.SignedSelector := Integer(Selector);
  AuctionForm.Timer2.Enabled := True;
end;

{$F-}
{ ADDRESS: ENGLISH 0x00051825 }
{ ADDRESS: ERWEITERT 0x00051825 }
{ ADDRESS: MAIN 0x000508e7 }
procedure SettleWinningAuctionBid;
var
  ViewportPosition: LongInt;
begin
  WORLDOBJ.AdjustActorBalance(-MAP.AuctionDecisions.Amounts[0], Byte(MAP.AuctionDecisions.Bidder));
  if MAP.AuctionDecisions.Bidder = 1 then
  begin
    GELDMENU.TGeldmenuform(MAP.FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountInvestments,
      -MAP.AuctionDecisions.Amounts[0]);
    GELDMENU.TGeldmenuform(MAP.FinanceMenuFormPtr).RefreshFinanceTotalsIfVisible;
  end;
  ViewportPosition := MAP.PackedViewportOrigin;
  case MAP.AuctionDecisions.SignedSelector of
    MAP.NewsSurfChampionshipAuction:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsSurfChampionshipSponsored, MAP.AuctionDecisions.Bidder, 0,
          MAP.AuctionDecisions.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(MAP.FirstSurfVenueIdleTileKind, Byte(MAP.AuctionDecisions.Bidder));
      end;
    MAP.NewsMissHolidayAuction:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsMissHolidaySponsored, MAP.AuctionDecisions.Bidder, 0,
          MAP.AuctionDecisions.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(MAP.FirstMissHolidayIdleTileKind, Byte(MAP.AuctionDecisions.Bidder));
      end;
    MAP.NewsStonehengeAuction:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsStonehengeHandedOver, MAP.AuctionDecisions.Bidder, 0,
          MAP.AuctionDecisions.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(MAP.StonehengeTileKind, Byte(MAP.AuctionDecisions.Bidder));
      end;
    MAP.NewsEasterStatuesAuction:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsEasterStatuesAuctioned, MAP.AuctionDecisions.Bidder, 0,
          MAP.AuctionDecisions.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(MAP.EasterStatuesTileKind, Byte(MAP.AuctionDecisions.Bidder));
      end;
    MAP.NewsEarthquake:
      MONITOR.QueueNewsMessage(MAP.NewsEarthquakeOver, MAP.AuctionDecisions.Bidder, 0, MAP.AuctionDecisions.Amounts[0],
        0, ViewportPosition, False);
    MAP.NewsIslandOpenAuction:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsIslandOpenSigned, MAP.AuctionDecisions.Bidder, 0,
          MAP.AuctionDecisions.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(MAP.TennisArenaIdleTileKind, Byte(MAP.AuctionDecisions.Bidder));
      end;
    MAP.NewsEiffelTowerAuction:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsEiffelTowerDismantling, MAP.AuctionDecisions.Bidder, 0,
          MAP.AuctionDecisions.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(MAP.EiffelTowerTileKind, Byte(MAP.AuctionDecisions.Bidder));
      end;
    MAP.NewsStatueOfLibertyAuction:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsStatueOfLibertySold, MAP.AuctionDecisions.Bidder, 0,
          MAP.AuctionDecisions.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(MAP.StatueOfLibertyTileKind, Byte(MAP.AuctionDecisions.Bidder));
      end;
    MAP.NewsBuildingAuction:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsResortChangedOwner,
          MAP.TimedEventTablePtr^[MAP.BuildingAuctionEventIndex].FirstNameIndex,
          MAP.AuctionDecisions.Bidder, MAP.AuctionDecisions.Amounts[0], 0,
          MAP.TimedEventTablePtr^[MAP.BuildingAuctionEventIndex].PackedPosition, True);
        SOUND.SetBuildingFootprintOwner(MAP.TimedEventTablePtr^[MAP.BuildingAuctionEventIndex].PackedPosition,
          Byte(MAP.AuctionDecisions.Bidder));
        WORLDOBJ.AdjustActorBalance(MAP.AuctionDecisions.Amounts[0],
          Byte(MAP.TimedEventTablePtr^[MAP.BuildingAuctionEventIndex].FirstNameIndex));
      end;
    MAP.NewsActorLiquidationAuction:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsResortBoughtOut,
          MAP.TimedEventTablePtr^[MAP.ActorLiquidationEventIndex].FirstNameIndex,
          MAP.AuctionDecisions.Bidder, MAP.AuctionDecisions.Amounts[0], 0, ViewportPosition, False);
        SOUND.ReplaceActorOwnershipGridValue(Byte(MAP.TimedEventTablePtr^[MAP.ActorLiquidationEventIndex].FirstNameIndex),
          Byte(MAP.AuctionDecisions.Bidder));
      end;
    MAP.NewsBigBenAuction:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsBigBenSold, MAP.AuctionDecisions.Bidder, 0, MAP.AuctionDecisions.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(MAP.BigBenTileKind, Byte(MAP.AuctionDecisions.Bidder));
      end;
    MAP.NewsSphinxAuction:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsSphinxSold, MAP.AuctionDecisions.Bidder, 0, MAP.AuctionDecisions.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(MAP.SphinxTileKind, Byte(MAP.AuctionDecisions.Bidder));
      end;
    MAP.NewsLeaningTowerAuction:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsLeaningTowerSold, MAP.AuctionDecisions.Bidder, 0,
          MAP.AuctionDecisions.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(MAP.LeaningTowerTileKind, Byte(MAP.AuctionDecisions.Bidder));
      end;
    MAP.NewsBrandenburgGateAuction:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsBrandenburgGateSold, MAP.AuctionDecisions.Bidder, 0,
          MAP.AuctionDecisions.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(MAP.BrandenburgGateTileKind, Byte(MAP.AuctionDecisions.Bidder));
      end;
    MAP.NewsPyramidAuction:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsPyramidSold, MAP.AuctionDecisions.Bidder, 0, MAP.AuctionDecisions.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(MAP.PyramidTileKind, Byte(MAP.AuctionDecisions.Bidder));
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
  if GFX.MaxInt32(MAP.AuctionDecisions.Amounts[2], GFX.MaxInt32(MAP.AuctionDecisions.Amounts[3],
    GFX.MaxInt32(MAP.AuctionDecisions.Amounts[4],
          GFX.MaxInt32(MAP.AuctionDecisions.Amounts[5], GFX.MaxInt32(MAP.AuctionDecisions.Amounts[6],
              GFX.MaxInt32(MAP.AuctionDecisions.Amounts[7],
                MAP.AuctionDecisions.Amounts[8])))))) > MAP.AuctionDecisions.Amounts[0] then
    for Attempt := 0 to 100 do
    begin
      Offer := MAP.AuctionDecisions.Amounts[0] + (MAP.AuctionDecisions.Amounts[0] div 20) * LongInt(Random(20));
      Bidder := Random(7) + 2;
      if MAP.AuctionDecisions.Amounts[Integer(Bidder)] > Offer then
      begin
{$IFNDEF WIN32}
        Attempt := 100;
{$ENDIF}
        MAP.AuctionDecisions.Bidder := Integer(Bidder);
        MAP.AuctionDecisions.Amounts[0] := Offer;
        SettleWinningAuctionBid;
{$IFDEF WIN32}
        Break;
{$ENDIF}
      end;
    end
  else if MAP.AuctionDecisions.SignedSelector = MAP.NewsActorLiquidationAuction then
    SOUND.ClearActorOwnedMapObjects(Byte(MAP.TimedEventTablePtr^[MAP.ActorLiquidationEventIndex].FirstNameIndex));
end;

{ ADDRESS: ENGLISH 0x00051d1c }
{ ADDRESS: ERWEITERT 0x00051d1c }
{ ADDRESS: MAIN 0x00050dde }
procedure BeginAuction(Selector, Amount: LongInt);
begin
  BAUEN.InitializeAuctionBidLimits(Amount);
  if (Selector = MAP.NewsBuildingAuction) and (MAP.TimedEventTablePtr^[MAP.BuildingAuctionEventIndex].FirstNamePair = 1) then
    ResolveAuctionWithComputerBid
  else
  begin
    AuctionForm.Timer1.Tag := 0;
    AuctionForm.Top := (MAP.DisplayHeight - AuctionImageHeight) div 2;
    AuctionForm.Left := (MAP.DisplayWidth - AuctionWindowWidth) div 2;
    AuctionForm.ClientWidth := AuctionWindowWidth;
    AuctionForm.ClientHeight := AuctionWindowHeight;
    AuctionForm.AuktionsImage.Top := AuctionTitleBarHeight;
    AuctionForm.AuktionsImage.Left := 0;
    AuctionForm.knopfimage.Top := AuctionTitleBarHeight + AuctionImageHeight;
    AuctionForm.knopfimage.Left := 0;
    AuctionForm.leiste.Top := 0;
    AuctionForm.leiste.Left := 0;
    AuctionForm.AuktionsImage.Width := AuctionWindowWidth;
    AuctionForm.AuktionsImage.Height := AuctionImageHeight;
    AuctionForm.knopfimage.Width := AuctionWindowWidth;
    AuctionForm.knopfimage.Height := AuctionPanelHeight;
    AuctionForm.leiste.Width := AuctionWindowWidth;
    AuctionForm.leiste.Height := AuctionTitleBarHeight;
{$IFDEF PLUS}
    with AuctionForm do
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
    MAP.AuctionDecisions.WorkBitmapPtr := Graphics.TBitmap.Create;
    MAP.AuctionDecisions.WorkBitmapPtr.LoadFromFile(MAP.BitmapDirectory + 'auktbild.BMP');
    MAP.AuctionDecisions.WorkBitmapDC := MAP.AuctionDecisions.WorkBitmapPtr.Canvas.Handle;
    MAP.AuctionDecisions.BackgroundCopyDC := AuctionForm.AuktionsImage.Canvas.Handle;
    WinProcs.BitBlt(MAP.AuctionDecisions.BackgroundCopyDC, 0, 0, AuctionWindowWidth, AuctionImageHeight,
      MAP.AuctionDecisions.WorkBitmapDC, 0, 0, SRCCOPY);
    MAP.AuctionDecisions.WorkBitmapPtr.Free;
    MAP.AuctionDecisions.WorkBitmapPtr := Graphics.TBitmap.Create;
    MAP.AuctionDecisions.WorkBitmapPtr.LoadFromFile(MAP.BitmapDirectory + 'auktleis.BMP');
    MAP.AuctionDecisions.WorkBitmapDC := MAP.AuctionDecisions.WorkBitmapPtr.Canvas.Handle;
{$IFDEF PLUS}
    MAP.AuctionDecisions.BackgroundCopyDC := LogicalCanvas(AuctionForm.leiste).Handle;
{$ELSE}
    MAP.AuctionDecisions.BackgroundCopyDC := AuctionForm.leiste.Canvas.Handle;
{$ENDIF}
    WinProcs.BitBlt(MAP.AuctionDecisions.BackgroundCopyDC, 0, 0, AuctionWindowWidth, AuctionTitleBarHeight,
      MAP.AuctionDecisions.WorkBitmapDC, 0, 0, SRCCOPY);
    MAP.AuctionDecisions.WorkBitmapPtr.Free;
    GFX.DrawBitmapText(AuctionForm.leiste, GFX.FontHighlight, 0, 1,
      AuctionRegions[AuctionRegionTitleBar].Right - AuctionRegions[AuctionRegionTitleBar].Left,
      0, TextAlignCenter, MAP.AuctionDecisions.TextsPtr^[10]);
    MAP.AuctionDecisions.WorkBitmapPtr := Graphics.TBitmap.Create;
    MAP.AuctionDecisions.WorkBitmapPtr.LoadFromFile(MAP.BitmapDirectory + 'auktfens.BMP');
    MAP.AuctionDecisions.WorkBitmapDC := MAP.AuctionDecisions.WorkBitmapPtr.Canvas.Handle;
{$IFDEF PLUS}
    MAP.AuctionDecisions.BackgroundCopyDC := LogicalCanvas(AuctionForm.knopfimage).Handle;
{$ELSE}
    MAP.AuctionDecisions.BackgroundCopyDC := AuctionForm.knopfimage.Canvas.Handle;
{$ENDIF}
    WinProcs.BitBlt(MAP.AuctionDecisions.BackgroundCopyDC, 0, 0, AuctionWindowWidth, AuctionPanelHeight,
      MAP.AuctionDecisions.WorkBitmapDC, 0, 0, SRCCOPY);
    MAP.AuctionDecisions.WorkBitmapPtr.Free;
    MAP.AuctionDecisions.AuctionAnimationBitmapPtr := Graphics.TBitmap.Create;
    MAP.AuctionDecisions.AuctionAnimationBitmapPtr.LoadFromFile(MAP.BitmapDirectory + 'auktanim.BMP');
    MAP.AuctionDecisions.WorkBitmapPtr := Graphics.TBitmap.Create;
    MAP.AuctionDecisions.WorkBitmapPtr.LoadFromFile(MAP.BitmapDirectory + MAP.NewsMediaNamesPtr^[Integer(Selector)].Image);
    MAP.AuctionDecisions.WorkBitmapDC := MAP.AuctionDecisions.WorkBitmapPtr.Canvas.Handle;
    MAP.AuctionDecisions.BackgroundCopyDC := AuctionForm.AuktionsImage.Canvas.Handle;
    WinProcs.BitBlt(MAP.AuctionDecisions.BackgroundCopyDC, 54, 42, 125, 125, MAP.AuctionDecisions.WorkBitmapDC, 0, 0,
      SRCCOPY);
    MAP.AuctionDecisions.WorkBitmapPtr.Free;
    GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 46, 8, 128, 0, TextAlignCenter,
      MAP.AuctionDecisions.TextsPtr^[8]);
    GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 46, 22, 128, 0, TextAlignCenter,
      GFX.FormatScaledInteger(MAP.AuctionDecisions.Amounts[0]) + ' ' +
        MAP.SharedTextPointers.CurrencyTextPtr^);
    if DATEN.GameFeatureFlags[DATEN.FeatureAuctionStartPrompt] <> 0 then
    begin
      GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 200, 6, 100, 0, TextAlignCenter,
        MAP.AuctionDecisions.TextsPtr^[0]);
      GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 200, 17, 100, 0, TextAlignCenter,
        MAP.AuctionDecisions.TextsPtr^[11]);
      MAP.AuctionDecisions.Active := False;
    end
    else
    begin
      GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 200, 6, 100, 0, TextAlignCenter,
        GFX.FormatScaledInteger(MAP.AuctionDecisions.Amounts[0] div 20) + ' ' +
          MAP.SharedTextPointers.CurrencyTextPtr^);
      GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 200, 17, 100, 0, TextAlignCenter,
        MAP.AuctionDecisions.TextsPtr^[2]);
      MAP.AuctionDecisions.Active := True;
    end;
    GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 200, 35, 100, 0, TextAlignCenter,
      MAP.AuctionDecisions.TextsPtr^[0]);
    GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 200, 46, 100, 0, TextAlignCenter,
      MAP.AuctionDecisions.TextsPtr^[1]);
    INFOBOXU.TInfobox2(MAP.InfoBoxFormPtr).HideInfoBox;
    MONITOR.CloseNewsMonitor;
    AuctionForm.AuktionsImage.Enabled := True;
    AuctionForm.knopfimage.Enabled := True;
    AuctionForm.leiste.Enabled := True;
    AuctionForm.Enabled := True;
    AuctionForm.AuktionsImage.Visible := True;
    AuctionForm.knopfimage.Visible := True;
    AuctionForm.leiste.Visible := True;
    AuctionForm.Visible := True;
    AuctionForm.Show;
    AuctionForm.AuktionsImage.Refresh;
    AuctionForm.knopfimage.Refresh;
    AuctionForm.leiste.Refresh;
    MAP.AuctionDecisions.AuctionBackgroundBitmapPtr := Graphics.TBitmap.Create;
    MAP.AuctionDecisions.AuctionBackgroundBitmapPtr.LoadFromFile(MAP.BitmapDirectory + 'auktbild.BMP');
    MAP.AuctionDecisions.BackgroundCopyDC := MAP.AuctionDecisions.AuctionBackgroundBitmapPtr.Canvas.Handle;
    MAP.AuctionDecisions.WorkBitmapPtr := Graphics.TBitmap.Create;
    MAP.AuctionDecisions.WorkBitmapPtr.LoadFromFile(MAP.BitmapDirectory + 'aukthand.BMP');
    MAP.AuctionDecisions.WorkBitmapDC := MAP.AuctionDecisions.WorkBitmapPtr.Canvas.Handle;
    MAP.AuctionDecisions.AuctionPanelBitmapPtr := Graphics.TBitmap.Create;
    MAP.AuctionDecisions.AuctionPanelBitmapPtr.LoadFromFile(MAP.BitmapDirectory + 'auktfens.BMP');
    MAP.AuctionDecisions.BidderSeat := 1;
    MAP.AuctionDecisions.Bidder := 0;
    MAP.AuctionDecisions.Phase := AuctionPhaseWaiting;
    SCHIRM.PauseMainAnimationTimer;
    DATEN.SaveAndDisableOtherWindows(DATEN.WindowIndexAuction);
    MAP.AuctionDecisions.PressedRegion := 0;
    AuctionForm.Timer3.Enabled := True;
    MAP.AuctionDecisions.Limit := 0;
    MAP.AuctionDecisions.Ticks := 0;
    MAP.AuctionDecisions.TickStamp := 0;
  end;
end;

{ ADDRESS: ENGLISH 0x0005252d }
{ ADDRESS: ERWEITERT 0x0005252d }
{ ADDRESS: MAIN 0x000515ef }
procedure RaiseAuctionBid(Bidder: Integer);
var
  Stamp: LongInt;
  SpriteY: Integer;
begin
  AuctionForm.Timer3.Enabled := False;
  MAP.AuctionDecisions.BidderSeat := DATEN.OwnerColorState.PaletteIndices[Bidder];
  MAP.AuctionDecisions.Phase := AuctionPhaseBidPlaced;
  MAP.AuctionDecisions.Amounts[0] := MAP.AuctionDecisions.Amounts[0] div 20 + MAP.AuctionDecisions.Amounts[0];
  MAP.AuctionDecisions.LastBidAmount := MAP.AuctionDecisions.Amounts[0];
  MAP.AuctionDecisions.Bidder := Bidder;
  DrawAuctionBidPanel(Bidder);
  { kept: the loop below stores these again before any read; dropping them changes the generated code. }
  MAP.AuctionDecisions.WorkBitmapDC := MAP.AuctionDecisions.WorkBitmapPtr.Canvas.Handle;
  MAP.AuctionDecisions.BackgroundCopyDC := MAP.AuctionDecisions.AuctionBackgroundBitmapPtr.Canvas.Handle;
  MAP.AuctionDecisions.AuctionImageDC := AuctionForm.AuktionsImage.Canvas.Handle;
  Stamp := GetTickCount;
  SpriteY := AuctionImageHeight;
  while SpriteY > 167 do
  begin
    MAP.AuctionDecisions.WorkBitmapDC := MAP.AuctionDecisions.WorkBitmapPtr.Canvas.Handle;
    MAP.AuctionDecisions.BackgroundCopyDC := MAP.AuctionDecisions.AuctionBackgroundBitmapPtr.Canvas.Handle;
    MAP.AuctionDecisions.AuctionImageDC := AuctionForm.AuktionsImage.Canvas.Handle;
    WinProcs.BitBlt(MAP.AuctionDecisions.AuctionImageDC, MAP.AuctionDecisions.BidderSeat * 40 - 20, 167, 24, 68,
      MAP.AuctionDecisions.BackgroundCopyDC,
      MAP.AuctionDecisions.BidderSeat * 40 - 20, 167, SRCCOPY);
    WinProcs.BitBlt(MAP.AuctionDecisions.AuctionImageDC, MAP.AuctionDecisions.BidderSeat * 40 - 20, SpriteY, 24, 68,
      MAP.AuctionDecisions.WorkBitmapDC, 0, 0, SRCAND);
    WinProcs.BitBlt(MAP.AuctionDecisions.AuctionImageDC, MAP.AuctionDecisions.BidderSeat * 40 - 20, SpriteY, 24, 68,
      MAP.AuctionDecisions.WorkBitmapDC,
      MAP.AuctionDecisions.BidderSeat * 24, 0, SRCINVERT);
    AuctionForm.AuktionsImage.Refresh;
    repeat until Stamp + 25 <= GetTickCount;
    Stamp := GetTickCount;
    SpriteY := SpriteY - 4;
  end;
  SpriteY := 167;
  while SpriteY < 238 do
  begin
    MAP.AuctionDecisions.WorkBitmapDC := MAP.AuctionDecisions.WorkBitmapPtr.Canvas.Handle;
    MAP.AuctionDecisions.BackgroundCopyDC := MAP.AuctionDecisions.AuctionBackgroundBitmapPtr.Canvas.Handle;
    MAP.AuctionDecisions.AuctionImageDC := AuctionForm.AuktionsImage.Canvas.Handle;
    WinProcs.BitBlt(MAP.AuctionDecisions.AuctionImageDC, MAP.AuctionDecisions.BidderSeat * 40 - 20, 167, 24, 68,
      MAP.AuctionDecisions.BackgroundCopyDC,
      MAP.AuctionDecisions.BidderSeat * 40 - 20, 167, SRCCOPY);
    WinProcs.BitBlt(MAP.AuctionDecisions.AuctionImageDC, MAP.AuctionDecisions.BidderSeat * 40 - 20, SpriteY, 24, 68,
      MAP.AuctionDecisions.WorkBitmapDC, 0, 0, SRCAND);
    WinProcs.BitBlt(MAP.AuctionDecisions.AuctionImageDC, MAP.AuctionDecisions.BidderSeat * 40 - 20, SpriteY, 24, 68,
      MAP.AuctionDecisions.WorkBitmapDC,
      MAP.AuctionDecisions.BidderSeat * 24, 0, SRCINVERT);
    AuctionForm.AuktionsImage.Refresh;
    repeat until Stamp + 25 <= GetTickCount;
    Stamp := GetTickCount;
    SpriteY := SpriteY + 4;
  end;
  DrawAuctionBidPanel(Bidder);
  AuctionForm.Timer3.Enabled := True;
end;
{$F+}

{ ADDRESS: ENGLISH 0x0005284b }
{ ADDRESS: ERWEITERT 0x0005284b }
{ ADDRESS: MAIN 0x0005190d }
procedure TAuktionsform.Timer1Timer(Sender: TObject);
begin
  AuctionForm.Timer1.Enabled := False;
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
    AuctionForm.Timer2.Enabled := False;
    BeginAuction(LongInt(MAP.AuctionDecisions.SignedSelector), MAP.AuctionDecisions.Amounts[0]);
  end;
end;

{ ADDRESS: ENGLISH 0x000528b1 }
{ ADDRESS: ERWEITERT 0x000528b1 }
{ ADDRESS: MAIN 0x00051973 }
procedure TAuktionsform.Timer3Timer(Sender: TObject);
var
  Bidder, UnusedFrameLong: LongInt;
begin
  if MAP.AuctionDecisions.Active then
  begin
    Inc(MAP.AuctionDecisions.Ticks);
    if MAP.AuctionDecisions.Phase <> AuctionPhaseWaiting then
      if MAP.AuctionDecisions.Ticks > MAP.AuctionDecisions.Limit + 10 then
      begin
        if Random(20) = 1 then
        begin
          Inc(MAP.AuctionDecisions.Phase);
          MAP.AuctionDecisions.TickStamp := GetTickCount;
          case MAP.AuctionDecisions.Phase of
            AuctionPhaseGoingOnce: PlaySoundEffect(SoundAuctionGoingOnce);
            AuctionPhaseGoingTwice: PlaySoundEffect(SoundAuctionGoingTwice);
            AuctionPhaseSold: PlaySoundEffect(SoundAuctionSold);
          end;
          MAP.AuctionDecisions.StageSpriteAnimating := True;
          DrawAuctionBidPanel(MAP.AuctionDecisions.Bidder);
          MAP.AuctionDecisions.Limit := 0;
          MAP.AuctionDecisions.Ticks := 0;
          if MAP.AuctionDecisions.Phase = AuctionPhaseSold then
          begin
            MAP.AuctionDecisions.PanelBitmapDC := MAP.AuctionDecisions.AuctionPanelBitmapPtr.Canvas.Handle;
{$IFDEF PLUS}
            MAP.AuctionDecisions.TransferBlitDC := LogicalCanvas(AuctionForm.knopfimage).Handle;
{$ELSE}
            MAP.AuctionDecisions.TransferBlitDC := AuctionForm.knopfimage.Canvas.Handle;
{$ENDIF}
            WinProcs.BitBlt(MAP.AuctionDecisions.TransferBlitDC, AuctionRegions[AuctionRegionBidPanel].Left,
              AuctionRegions[AuctionRegionBidPanel].Top, AuctionWindowWidth, AuctionPanelHeight,
              MAP.AuctionDecisions.PanelBitmapDC, 0, 0, SRCCOPY);
            GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 46, 10, 128, 1, TextAlignCenter,
              DATEN.TileOwnerDisplayNames[MAP.AuctionDecisions.Bidder] + ' ' + MAP.AuctionDecisions.TextsPtr^[9]);
            AuctionForm.Timer1.Enabled := True;
          end;
        end;
        if Random(15) = 1 then
          if not MAP.AuctionDecisions.StageSpriteAnimating then MAP.AuctionDecisions.SideSpriteAnimating := True;
      end;
    if not AuctionForm.Timer1.Enabled then
    begin
      Bidder := Random(7) + 2;
      if LongInt(MAP.AuctionDecisions.Bidder) <> Bidder then
        if MAP.AuctionDecisions.PressedRegion = 0 then
          if Random(30) = 1 then
            if MAP.AuctionDecisions.Amounts[Integer(Bidder)] > MAP.AuctionDecisions.Amounts[0] then
              RaiseAuctionBid(Integer(Bidder));
    end;
    if AuctionForm.AuktionsImage.Visible = True then DrawAuctionAnimationFrame;
  end;
end;

{ ADDRESS: ENGLISH 0x00052ab5 }
{ ADDRESS: ERWEITERT 0x00052ab5 }
{ ADDRESS: MAIN 0x00051b77 }
procedure TAuktionsform.leisteMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if PointInAuctionRegion(X, Y, AuctionRegionCloseButton) then
  begin
    MAP.AuctionDecisions.PressedRegion := AuctionRegionCloseButton;
    MAP.AuctionDecisions.BlitSourceDC := MAP.SharedButtonBitmaps[MAP.SharedBitmapClosePressed].Canvas.Handle;
{$IFDEF PLUS}
    MAP.AuctionDecisions.TransferBlitDC := LogicalCanvas(AuctionForm.leiste).Handle;
{$ELSE}
    MAP.AuctionDecisions.TransferBlitDC := AuctionForm.leiste.Canvas.Handle;
{$ENDIF}
    WinProcs.BitBlt(MAP.AuctionDecisions.TransferBlitDC, 0, 0, AuctionTitleBarHeight, AuctionTitleBarHeight,
      MAP.AuctionDecisions.BlitSourceDC, 0, 0, SRCCOPY);
    AuctionForm.leiste.Refresh;
    ResolveAuctionWithComputerBid;
  end;
  if PointInAuctionRegion(X, Y, AuctionRegionTitleBar) then
  begin
    MAP.AuctionDecisions.PressedRegion := AuctionRegionTitleBar;
    GetCursorPos(MAP.WindowDragOffset);
    MAP.WindowDragOffset.X := MAP.WindowDragOffset.X - AuctionForm.Left;
    MAP.WindowDragOffset.Y := MAP.WindowDragOffset.Y - AuctionForm.Top;
    AuctionForm.ClientHeight := AuctionTitleBarHeight{$IFDEF PLUS} * UIScale{$ENDIF};
    MAP.AuctionDecisions.TitleCollapsed := Byte(ssDouble in Shift);
  end;
end;

{ ADDRESS: ENGLISH 0x00052b8b }
{ ADDRESS: ERWEITERT 0x00052b8b }
{ ADDRESS: MAIN 0x00051c4d }
procedure TAuktionsform.leisteMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if (MAP.AuctionDecisions.PressedRegion = AuctionRegionTitleBar) and (ssLeft in Shift) then
  begin
    GetCursorPos(MAP.WindowDragCursor);
    AuctionForm.Left := Integer(GFX.MinInt32(
      LongInt(MAP.DisplayWidth - AuctionForm.Width),
      GFX.MaxInt32(0, LongInt(MAP.WindowDragCursor.X - MAP.WindowDragOffset.X))));
    AuctionForm.Top := Integer(GFX.MinInt32(
      LongInt(MAP.DisplayHeight - AuctionForm.Height),
      GFX.MaxInt32(0, LongInt(MAP.WindowDragCursor.Y - MAP.WindowDragOffset.Y))));
  end;
end;

{ ADDRESS: ENGLISH 0x00052c1e }
{ ADDRESS: ERWEITERT 0x00052c1e }
{ ADDRESS: MAIN 0x00051ce0 }
procedure TAuktionsform.leisteMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (MAP.AuctionDecisions.PressedRegion = AuctionRegionTitleBar) and (MAP.AuctionDecisions.TitleCollapsed = 0) then
    AuctionForm.ClientHeight := AuctionWindowHeight{$IFDEF PLUS} * UIScale{$ENDIF};
  if PointInAuctionRegion(X, Y, AuctionRegionCloseButton) and (MAP.AuctionDecisions.PressedRegion =
    AuctionRegionCloseButton) and
    (Timer1.Tag = 0) then CloseAuctionWindow;
  MAP.AuctionDecisions.TitleStripWorkBitmapPtr := Graphics.TBitmap.Create;
  MAP.AuctionDecisions.TitleStripWorkBitmapPtr.LoadFromFile(MAP.BitmapDirectory + 'auktleis.BMP');
  MAP.AuctionDecisions.TransferBlitDC := MAP.AuctionDecisions.TitleStripWorkBitmapPtr.Canvas.Handle;
{$IFDEF PLUS}
  MAP.AuctionDecisions.BackgroundCopyDC := LogicalCanvas(AuctionForm.leiste).Handle;
{$ELSE}
  MAP.AuctionDecisions.BackgroundCopyDC := AuctionForm.leiste.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(MAP.AuctionDecisions.BackgroundCopyDC, 0, 0, AuctionWindowWidth, AuctionTitleBarHeight,
    MAP.AuctionDecisions.TransferBlitDC, 0, 0, SRCCOPY);
  MAP.AuctionDecisions.TitleStripWorkBitmapPtr.Free;
  GFX.DrawBitmapText(AuctionForm.leiste, GFX.FontHighlight, 0, 0,
    AuctionRegions[AuctionRegionTitleBar].Right - AuctionRegions[AuctionRegionTitleBar].Left,
    0, TextAlignCenter, MAP.AuctionDecisions.TextsPtr^[10]);
  AuctionForm.leiste.Refresh;
  MAP.AuctionDecisions.PressedRegion := 0;
end;

{ ADDRESS: ENGLISH 0x00052d61 }
{ ADDRESS: ERWEITERT 0x00052d61 }
{ ADDRESS: MAIN 0x00051e23 }
procedure TAuktionsform.knopfimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if AuctionForm.Timer1.Enabled then Exit;
  if (DATEN.GameFeatureFlags[DATEN.FeatureAuctionStartPrompt] <> 0) and not MAP.AuctionDecisions.Active then
  begin
    if PointInAuctionRegion(X, Y, AuctionRegionBidButton) then
    begin
      MAP.AuctionDecisions.PressedRegion := AuctionRegionBidButton;
      MAP.AuctionDecisions.ButtonStripWorkBitmapPtr := Graphics.TBitmap.Create;
      MAP.AuctionDecisions.ButtonStripWorkBitmapPtr.LoadFromFile(MAP.BitmapDirectory + 'auktknop.BMP');
      MAP.AuctionDecisions.BlitSourceDC := MAP.AuctionDecisions.ButtonStripWorkBitmapPtr.Canvas.Handle;
{$IFDEF PLUS}
      MAP.AuctionDecisions.TransferBlitDC := LogicalCanvas(AuctionForm.knopfimage).Handle;
{$ELSE}
      MAP.AuctionDecisions.TransferBlitDC := AuctionForm.knopfimage.Canvas.Handle;
{$ENDIF}
      WinProcs.BitBlt(MAP.AuctionDecisions.TransferBlitDC, AuctionRegions[AuctionRegionBidButton].Left,
        AuctionRegions[AuctionRegionBidButton].Top, 102, 26,
        MAP.AuctionDecisions.BlitSourceDC, 0, 0, SRCCOPY);
      MAP.AuctionDecisions.ButtonStripWorkBitmapPtr.Free;
      GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 201, 6, 100, 0, TextAlignCenter,
        MAP.AuctionDecisions.TextsPtr^[0]);
      GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 201, 18, 100, 0, TextAlignCenter,
        MAP.AuctionDecisions.TextsPtr^[11]);
      AuctionForm.knopfimage.Refresh;
    end;
  end
  else if PointInAuctionRegion(X, Y, AuctionRegionBidButton) then
    if MAP.AuctionDecisions.Amounts[0] div 20 + MAP.AuctionDecisions.Amounts[0] <= MAP.AuctionDecisions.Amounts[1] then
    begin
      MAP.AuctionDecisions.PressedRegion := AuctionRegionBidButton;
      MAP.AuctionDecisions.ButtonStripWorkBitmapPtr := Graphics.TBitmap.Create;
      MAP.AuctionDecisions.ButtonStripWorkBitmapPtr.LoadFromFile(MAP.BitmapDirectory + 'auktknop.BMP');
      MAP.AuctionDecisions.BlitSourceDC := MAP.AuctionDecisions.ButtonStripWorkBitmapPtr.Canvas.Handle;
{$IFDEF PLUS}
      MAP.AuctionDecisions.TransferBlitDC := LogicalCanvas(AuctionForm.knopfimage).Handle;
{$ELSE}
      MAP.AuctionDecisions.TransferBlitDC := AuctionForm.knopfimage.Canvas.Handle;
{$ENDIF}
      WinProcs.BitBlt(MAP.AuctionDecisions.TransferBlitDC, AuctionRegions[AuctionRegionBidButton].Left,
        AuctionRegions[AuctionRegionBidButton].Top, 102, 26,
        MAP.AuctionDecisions.BlitSourceDC, 0, 0, SRCCOPY);
      MAP.AuctionDecisions.ButtonStripWorkBitmapPtr.Free;
      GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 201, 6, 100, 0, TextAlignCenter,
        GFX.FormatScaledInteger(MAP.AuctionDecisions.Amounts[0] div 20) + ' ' +
          MAP.SharedTextPointers.CurrencyTextPtr^);
      GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 201, 18, 100, 0, TextAlignCenter,
        MAP.AuctionDecisions.TextsPtr^[2]);
      AuctionForm.knopfimage.Refresh;
    end
    else
      GFX.ShowStatusMessage(MAP.StatusPlayerCannotAfford);
  if PointInAuctionRegion(X, Y, AuctionRegionWithdrawButton) then
  begin
    MAP.AuctionDecisions.PressedRegion := AuctionRegionWithdrawButton;
    MAP.AuctionDecisions.ButtonStripWorkBitmapPtr := Graphics.TBitmap.Create;
    MAP.AuctionDecisions.ButtonStripWorkBitmapPtr.LoadFromFile(MAP.BitmapDirectory + 'auktknop.BMP');
    MAP.AuctionDecisions.BlitSourceDC := MAP.AuctionDecisions.ButtonStripWorkBitmapPtr.Canvas.Handle;
{$IFDEF PLUS}
    MAP.AuctionDecisions.TransferBlitDC := LogicalCanvas(AuctionForm.knopfimage).Handle;
{$ELSE}
    MAP.AuctionDecisions.TransferBlitDC := AuctionForm.knopfimage.Canvas.Handle;
{$ENDIF}
    WinProcs.BitBlt(MAP.AuctionDecisions.TransferBlitDC, AuctionRegions[AuctionRegionWithdrawButton].Left,
      AuctionRegions[AuctionRegionWithdrawButton].Top, 102, 26,
      MAP.AuctionDecisions.BlitSourceDC, 0, 0, SRCCOPY);
    MAP.AuctionDecisions.ButtonStripWorkBitmapPtr.Free;
    GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 201, 35, 100, 0, TextAlignCenter,
      MAP.AuctionDecisions.TextsPtr^[0]);
    GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 201, 46, 100, 0, TextAlignCenter,
      MAP.AuctionDecisions.TextsPtr^[1]);
    AuctionForm.knopfimage.Refresh;
    ResolveAuctionWithComputerBid;
  end;
end;

{ ADDRESS: ENGLISH 0x00053146 }
{ ADDRESS: ERWEITERT 0x00053146 }
{ ADDRESS: MAIN 0x00052208 }
procedure TAuktionsform.knopfimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (DATEN.GameFeatureFlags[DATEN.FeatureAuctionStartPrompt] <> 0) and not MAP.AuctionDecisions.Active then
  begin
    if PointInAuctionRegion(X, Y, AuctionRegionBidButton) and (MAP.AuctionDecisions.PressedRegion =
      AuctionRegionBidButton) then
    begin
      MAP.AuctionDecisions.Active := True;
      MAP.AuctionDecisions.PanelBitmapDC := MAP.AuctionDecisions.AuctionPanelBitmapPtr.Canvas.Handle;
{$IFDEF PLUS}
      MAP.AuctionDecisions.TransferBlitDC := LogicalCanvas(AuctionForm.knopfimage).Handle;
{$ELSE}
      MAP.AuctionDecisions.TransferBlitDC := AuctionForm.knopfimage.Canvas.Handle;
{$ENDIF}
      WinProcs.BitBlt(MAP.AuctionDecisions.TransferBlitDC, AuctionRegions[AuctionRegionBidPanel].Left,
        AuctionRegions[AuctionRegionBidPanel].Top, AuctionWindowWidth, AuctionPanelHeight,
        MAP.AuctionDecisions.PanelBitmapDC, 0, 0, SRCCOPY);
      GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 46, 8, 128, 0, TextAlignCenter,
        MAP.AuctionDecisions.TextsPtr^[8]);
      GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 46, 22, 128, 0, TextAlignCenter,
        GFX.FormatScaledInteger(MAP.AuctionDecisions.Amounts[0]) + ' ' +
          MAP.SharedTextPointers.CurrencyTextPtr^);
      GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 200, 6, 100, 0, TextAlignCenter,
        GFX.FormatScaledInteger(MAP.AuctionDecisions.Amounts[0] div 20) + ' ' +
          MAP.SharedTextPointers.CurrencyTextPtr^);
      GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 200, 17, 100, 0, TextAlignCenter,
        MAP.AuctionDecisions.TextsPtr^[2]);
      GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 200, 35, 100, 0, TextAlignCenter,
        MAP.AuctionDecisions.TextsPtr^[0]);
      GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 200, 46, 100, 0, TextAlignCenter,
        MAP.AuctionDecisions.TextsPtr^[1]);
      AuctionForm.knopfimage.Refresh;
    end;
  end
  else if PointInAuctionRegion(X, Y, AuctionRegionBidButton) and (MAP.AuctionDecisions.PressedRegion =
    AuctionRegionBidButton) then
    RaiseAuctionBid(1);
  if PointInAuctionRegion(X, Y, AuctionRegionWithdrawButton) and (MAP.AuctionDecisions.PressedRegion =
    AuctionRegionWithdrawButton) and
    (Timer1.Tag = 0) then CloseAuctionWindow;
  MAP.AuctionDecisions.PressedRegion := 0;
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
  GetMem(MAP.AuctionDecisions.TextsPtr, SizeOf(TAuctionCaptions));
  Assign(DataFile, MAP.TextDirectory + 'auktion.txt');
  Reset(DataFile);
  for CaptionIndex := 0 to AuctionCaptionCount - 1 do
  begin
    ReadLn(DataFile, Line);
    MAP.AuctionDecisions.TextsPtr^[CaptionIndex] := Line;
  end;
  Close(DataFile);
  MAP.AuctionDecisions.StageSpriteAnimating := False;
  MAP.AuctionDecisions.SideSpriteAnimating := False;
  MAP.AuctionDecisions.StageSpriteFrame := 0;
  MAP.AuctionDecisions.SideSpriteFrame := 0;
  {$I+}
end;

{ ADDRESS: ENGLISH 0x0005342f }
{ ADDRESS: ERWEITERT 0x0005342f }
{ ADDRESS: MAIN 0x000524f1 }
procedure FreeAuctionTextResources;
begin
  FreeMem(MAP.AuctionDecisions.TextsPtr, SizeOf(TAuctionCaptions));
end;

{ ADDRESS: ENGLISH 0x00053444 }
{ ADDRESS: ERWEITERT 0x00053444 }
{ ADDRESS: MAIN 0x00052506 }
procedure ReadAuctionState(var StateFile: file);
begin
  {$I-}
  BlockRead(StateFile, MAP.AuctionDecisions.Bidder, 2);
  BlockRead(StateFile, MAP.AuctionDecisions.Amounts[0], 4);
  BlockRead(StateFile, MAP.AuctionDecisions.BidderSeat, 2);
  BlockRead(StateFile, MAP.AuctionDecisions.SignedSelector, 2);
  BlockRead(StateFile, MAP.AuctionDecisions.SavedOnlyByte, 1);
  BlockRead(StateFile, MAP.AuctionDecisions.PressedRegion, 1);
  BlockRead(StateFile, MAP.AuctionDecisions.TitleCollapsed, 1);
  BlockRead(StateFile, MAP.AuctionDecisions.LastBidAmount, 4);
  BlockRead(StateFile, MAP.AuctionDecisions.Phase, 2);
  BlockRead(StateFile, MAP.AuctionDecisions.Ticks, 4);
  BlockRead(StateFile, MAP.AuctionDecisions.Limit, 4);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x00053532 }
{ ADDRESS: ERWEITERT 0x00053532 }
{ ADDRESS: MAIN 0x000525f4 }
procedure WriteAuctionState(var StateFile: file);
begin
  {$I-}
  BlockWrite(StateFile, MAP.AuctionDecisions.Bidder, 2);
  BlockWrite(StateFile, MAP.AuctionDecisions.Amounts[0], 4);
  BlockWrite(StateFile, MAP.AuctionDecisions.BidderSeat, 2);
  BlockWrite(StateFile, MAP.AuctionDecisions.SignedSelector, 2);
  BlockWrite(StateFile, MAP.AuctionDecisions.SavedOnlyByte, 1);
  BlockWrite(StateFile, MAP.AuctionDecisions.PressedRegion, 1);
  BlockWrite(StateFile, MAP.AuctionDecisions.TitleCollapsed, 1);
  BlockWrite(StateFile, MAP.AuctionDecisions.LastBidAmount, 4);
  BlockWrite(StateFile, MAP.AuctionDecisions.Phase, 2);
  BlockWrite(StateFile, MAP.AuctionDecisions.Ticks, 4);
  BlockWrite(StateFile, MAP.AuctionDecisions.Limit, 4);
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
        if (DATEN.GameFeatureFlags[DATEN.FeatureAuctionStartPrompt] <> 0) and not MAP.AuctionDecisions.Active then
        begin
          MAP.AuctionDecisions.Active := True;
          MAP.AuctionDecisions.PanelBitmapDC := MAP.AuctionDecisions.AuctionPanelBitmapPtr.Canvas.Handle;
          MAP.AuctionDecisions.TransferBlitDC := AuctionForm.knopfimage.Canvas.Handle;
          WinProcs.BitBlt(MAP.AuctionDecisions.TransferBlitDC, AuctionRegions[AuctionRegionBidPanel].Left,
            AuctionRegions[AuctionRegionBidPanel].Top, AuctionWindowWidth, AuctionPanelHeight,
            MAP.AuctionDecisions.PanelBitmapDC, 0, 0, SRCCOPY);
          GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 46, 8, 128, 0, TextAlignCenter,
            MAP.AuctionDecisions.TextsPtr^[8]);
          GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 46, 22, 128, 0, TextAlignCenter,
            GFX.FormatScaledInteger(MAP.AuctionDecisions.Amounts[0]) + ' ' +
              MAP.SharedTextPointers.CurrencyTextPtr^);
          GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 200, 6, 100, 0, TextAlignCenter,
            GFX.FormatScaledInteger(MAP.AuctionDecisions.Amounts[0] div 20) + ' ' +
              MAP.SharedTextPointers.CurrencyTextPtr^);
          GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 200, 17, 100, 0, TextAlignCenter,
            MAP.AuctionDecisions.TextsPtr^[2]);
          GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 200, 35, 100, 0, TextAlignCenter,
            MAP.AuctionDecisions.TextsPtr^[0]);
          GFX.DrawBitmapText(AuctionForm.knopfimage, GFX.FontHighlight, 200, 46, 100, 0, TextAlignCenter,
            MAP.AuctionDecisions.TextsPtr^[1]);
          AuctionForm.knopfimage.Refresh;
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
