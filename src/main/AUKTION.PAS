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
  TAuctionCaptions = array[0..AuctionCaptionCount - 1] of string[30];
  PAuctionCaptions = ^TAuctionCaptions;

  TAuctionRegionBounds = packed record
    Left, Top, Right, Bottom: SmallInt;
  end;

  PShortString = ^string;
  PByteValue = ^Byte;
  TPackedMapPointArgument = packed record
    case Byte of
      0: (X, Y: SmallInt);
      1: (Value: Pointer);
  end;
  TAuctionCanvasHandle = {$IFDEF HD_WIN32}HDC{$ELSE}Word{$ENDIF};
  TAuctionSpritePosition = packed record X, Y: SmallInt; end;
  TAuctionStateView = packed record
    Prefix: array[0..5] of Byte;
    Form: Pointer;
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
  TAuctionBidderSeatMap = packed record
    Prefix: array[0..2] of Byte;
    OwnerPaletteIndices: array[0..8] of Byte;
  end;
  TAuctionSabotageTablesView = packed record
    Prefix: array[0..83] of Byte;
    AuctionRegions: array[0..6] of TAuctionRegionBounds;
    StageSpritePositions: array[0..6] of TAuctionSpritePosition;
    SideSpritePositions: array[0..3] of TAuctionSpritePosition;
    SabotageControlBounds: array[0..14] of TAuctionRegionBounds;
    SabotageKeyboardOrder: array[0..9] of Byte;
    SabotageRowToItem: array[0..SabotageActionCount - 1] of Byte;
  end;

procedure CloseAuctionWindow;
procedure ScheduleAuction(Selector, Amount: LongInt);
procedure LoadAuctionTextResources;
procedure FreeAuctionTextResources;
procedure ReadAuctionState(var StateFile: file);
procedure WriteAuctionState(var StateFile: file);
var
  UnusedAuctionBytesBeforeWord: array[0..17] of Byte;
  UnusedAuctionWord: Word;
  UnusedAuctionBytesAfterWord: array[0..27] of Byte;

type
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

implementation

{$IFDEF ENGLISH}
uses {$IFDEF HD}HDVIEW, {$ENDIF}
  WINPROCS, DATEN, BAUMENU, SCHIRM, ENDE, WASNUN, SABOTAGE, GFX, INFOBOXU, KOMPASS, MONITOR,
  LADEN, WAVEFX, GELDMENU, WORLDOBJ, ANIM, SOUND, BAUEN, MAP;
{$ELSE}
uses WinProcs, DATEN, BAUMENU, SCHIRM, ENDE, SABOTAGE, GFX, INFOBOXU, KOMPASS, MONITOR, LADEN,
  GELDMENU, WORLDOBJ, ANIM, SOUND, BAUEN, MAP;
{$ENDIF}

const
  AuctionStateViewSizeCheck = 1 div Ord(SizeOf(TAuctionStateView) = SizeOf(MAP.TAuctionDecisionView));
var
  Tables: TAuctionSabotageTablesView absolute SCHIRM.Data1600;
  Auction: TAuctionStateView absolute MAP.AuctionStateStorage;
  DragOffset: TPoint absolute MAP.WindowDragOffset;

{$F-}
{ ADDRESS: MAIN 0x000501d4 }
function PointInAuctionRegion(X, Y: Integer; RegionIndex: ShortInt): Boolean;
begin
  PointInAuctionRegion := GFX.PointWithinBounds(X, Y,
    Tables.AuctionRegions[RegionIndex].Left,
    Tables.AuctionRegions[RegionIndex].Top,
    Tables.AuctionRegions[RegionIndex].Right,
    Tables.AuctionRegions[RegionIndex].Bottom);
end;

{ ADDRESS: MAIN 0x00050221 }
procedure DrawAuctionAnimationFrame;
begin
  Auction.AnimationBitmapDC := Auction.AuctionAnimationBitmap.Canvas.Handle;
  Auction.AuctionImageDC := TAuktionsform(Auction.Form).AuktionsImage.Canvas.Handle;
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
      Tables.StageSpritePositions[Auction.StageSpriteFrame].X,
      Tables.StageSpritePositions[Auction.StageSpriteFrame].Y, SRCCOPY);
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
    WinProcs.BitBlt(Auction.AuctionImageDC, 194, 124, 54, 34, Auction.AnimationBitmapDC, Tables.StageSpritePositions[0].X,
      Tables.StageSpritePositions[0].Y, SRCCOPY);
  if Auction.SideSpriteAnimating = True then
  begin
    WinProcs.BitBlt(Auction.AuctionImageDC, 282, 149, 52, 30, Auction.AnimationBitmapDC,
      Tables.SideSpritePositions[Auction.SideSpriteFrame].X, Tables.SideSpritePositions[Auction.SideSpriteFrame].Y, SRCCOPY);
    Inc(Auction.SideSpriteFrame);
    if Auction.SideSpriteFrame = 4 then
    begin
      Auction.SideSpriteFrame := 0;
      Auction.SideSpriteAnimating := False;
    end;
  end
  else
    WinProcs.BitBlt(Auction.AuctionImageDC, 282, 149, 52, 30, Auction.AnimationBitmapDC, Tables.SideSpritePositions[0].X,
      Tables.SideSpritePositions[0].Y, SRCCOPY);
  TAuktionsform(Auction.Form).AuktionsImage.Refresh;
end;
{$F+}

{ ADDRESS: MAIN 0x00050476 }
procedure CloseAuctionWindow;
begin
  TAuktionsform(Auction.Form).Timer1.Tag := 1;
  TAuktionsform(Auction.Form).Timer3.Enabled := False;
  TAuktionsform(Auction.Form).ClientWidth := 0;
  TAuktionsform(Auction.Form).ClientHeight := 0;
  TAuktionsform(Auction.Form).AuktionsImage.Width := 0;
  TAuktionsform(Auction.Form).AuktionsImage.Height := 0;
  TAuktionsform(Auction.Form).knopfimage.Width := 0;
  TAuktionsform(Auction.Form).knopfimage.Height := 0;
  TAuktionsform(Auction.Form).leiste.Width := 0;
  TAuktionsform(Auction.Form).leiste.Height := 0;
  TAuktionsform(Auction.Form).AuktionsImage.Visible := False;
  TAuktionsform(Auction.Form).leiste.Visible := False;
  TAuktionsform(Auction.Form).knopfimage.Visible := False;
  TAuktionsform(Auction.Form).Visible := False;
  TForm(MAP.MainScreenFormPtr).Show;
  Auction.AuctionBackgroundBitmap.Free;
  Auction.WorkBitmap.Free;
  Auction.AuctionAnimationBitmap.Free;
  SCHIRM.ResumeMainAnimationTimer;
  DATEN.RestoreWindowEnabledStates;
end;

{$F-}
{ ADDRESS: MAIN 0x000505a3 }
procedure DrawAuctionBidPanel(Bidder: Integer);
begin
  if TAuktionsform(Auction.Form).Timer1.Enabled then Exit;
  Auction.PanelBitmapDC := Auction.AuctionPanelBitmap.Canvas.Handle;
{$IFDEF HD}
  Auction.TransferBlitDC := LogicalCanvas(TAuktionsform(Auction.Form).knopfimage).Handle;
{$ELSE}
  Auction.TransferBlitDC := TAuktionsform(Auction.Form).knopfimage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(Auction.TransferBlitDC, Tables.AuctionRegions[2].Left, Tables.AuctionRegions[2].Top, 340, 65,
    Auction.PanelBitmapDC, 0, 0, SRCCOPY);
  GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 35, 100, 0, TextAlignCenter, Auction.Texts^[0]);
  GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 46, 100, 0, TextAlignCenter, Auction.Texts^[1]);
  if (DATEN.GameFeatureFlags[DATEN.FeatureAuctionStartPrompt] <> 0) and not Auction.Active then
  begin
    GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 6, 100, 0, TextAlignCenter, Auction.Texts^[0]);
    GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 17, 100, 0, TextAlignCenter, Auction.Texts^[11]);
  end
  else
  begin
    GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 6, 100, 0, TextAlignCenter,
      GFX.FormatScaledInteger(Auction.Amounts[0] div 20) + ' ' +
        PShortString(MAP.SharedTextPointers.CurrencyTextPtr)^);
    GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 17, 100, 0, TextAlignCenter, Auction.Texts^[2]);
    GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 46, 8, 128, 0, TextAlignCenter, Auction.Texts^[3]);
    GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 46, 20, 128, 0, TextAlignCenter,
      GFX.FormatScaledInteger(Auction.Amounts[0]) + ' ' +
        PShortString(MAP.SharedTextPointers.CurrencyTextPtr)^);
    GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 46, 32, 128, 0, TextAlignCenter,
      Auction.Texts^[4] + ' ' + DATEN.TileOwnerDisplayNames[Bidder]);
    case Auction.Phase of
      1: GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 46, 44, 128, 0, TextAlignCenter, Auction.Texts^[5]);
      2: GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 46, 44, 128, 0, TextAlignCenter, Auction.Texts^[6]);
      3: GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 46, 44, 128, 0, TextAlignCenter, Auction.Texts^[7]);
    end;
  end;
  TAuktionsform(Auction.Form).knopfimage.Refresh;
end;
{$F+}

{ ADDRESS: MAIN 0x000508ac }
procedure ScheduleAuction(Selector, Amount: LongInt);
var
  UnusedFrameWord: Word;
begin
{$IFDEF MULTIPLAYER}
  if LanMatch then Exit;
{$ENDIF}
  Auction.Amounts[0] := Amount;
  Auction.LastBidAmount := Auction.Amounts[0];
  Auction.Selector := Integer(Selector);
  TAuktionsform(Auction.Form).Timer2.Enabled := True;
end;

{$F-}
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
    7:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsSurfChampionshipSponsored, Auction.Bidder, 0, Auction.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(113, Byte(Auction.Bidder));
      end;
    85:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsMissHolidaySponsored, Auction.Bidder, 0, Auction.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(121, Byte(Auction.Bidder));
      end;
    10:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsStonehengeHandedOver, Auction.Bidder, 0, Auction.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(30, Byte(Auction.Bidder));
      end;
    1:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsEasterStatuesAuctioned, Auction.Bidder, 0, Auction.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(29, Byte(Auction.Bidder));
      end;
    6: MONITOR.QueueNewsMessage(MAP.NewsEarthquakeOver, Auction.Bidder, 0, Auction.Amounts[0], 0, ViewportPosition, False);
    8:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsIslandOpenSigned, Auction.Bidder, 0, Auction.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(111, Byte(Auction.Bidder));
      end;
    13:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsEiffelTowerDismantling, Auction.Bidder, 0, Auction.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(60, Byte(Auction.Bidder));
      end;
    16:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsStatueOfLibertySold, Auction.Bidder, 0, Auction.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(35, Byte(Auction.Bidder));
      end;
    21:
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
    22:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsResortBoughtOut,
          MAP.TimedEventTablePtr^[MAP.ActorLiquidationEventIndex].FirstNameIndex,
          Auction.Bidder, Auction.Amounts[0], 0, ViewportPosition, False);
        SOUND.ReplaceActorOwnershipGridValue(Byte(MAP.TimedEventTablePtr^[MAP.ActorLiquidationEventIndex].FirstNameIndex),
          Byte(Auction.Bidder));
      end;
    60:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsBigBenSold, Auction.Bidder, 0, Auction.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(110, Byte(Auction.Bidder));
      end;
    51:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsSphinxSold, Auction.Bidder, 0, Auction.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(108, Byte(Auction.Bidder));
      end;
    19:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsLeaningTowerSold, Auction.Bidder, 0, Auction.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(37, Byte(Auction.Bidder));
      end;
    57:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsBrandenburgGateSold, Auction.Bidder, 0, Auction.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(126, Byte(Auction.Bidder));
      end;
    54:
      begin
        MONITOR.QueueNewsMessage(MAP.NewsPyramidSold, Auction.Bidder, 0, Auction.Amounts[0], 0,
          ViewportPosition, False);
        SOUND.DispatchBuildingChoiceForActor(125, Byte(Auction.Bidder));
      end;
  end;
end;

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
{$IFNDEF HD_WIN32}
        Attempt := 100;
{$ENDIF}
        Auction.Bidder := Integer(Bidder);
        Auction.Amounts[0] := Offer;
        SettleWinningAuctionBid;
{$IFDEF HD_WIN32}
        Break;
{$ENDIF}
      end;
    end
  else if Auction.Selector = 22 then
    SOUND.ClearActorOwnedMapObjects(Byte(MAP.TimedEventTablePtr^[MAP.ActorLiquidationEventIndex].FirstNameIndex));
end;

{ ADDRESS: MAIN 0x00050dde }
procedure BeginAuction(Selector, Amount: LongInt);
var
  MediaNames: MONITOR.PSharedMonitorMediaNames absolute MAP.NewsMediaNamesPtr;
begin
  BAUEN.InitializeAuctionBidLimits(Amount);
  if (Selector = 21) and (MAP.TimedEventTablePtr^[MAP.BuildingAuctionEventIndex].FirstNamePair = 1) then
    ResolveAuctionWithComputerBid
  else
  begin
    TAuktionsform(Auction.Form).Timer1.Tag := 0;
    TAuktionsform(Auction.Form).Top := (Integer(MAP.DisplayHeight) - 235) div 2;
    TAuktionsform(Auction.Form).Left := (Integer(MAP.DisplayWidth) - 340) div 2;
    TAuktionsform(Auction.Form).ClientWidth := 340;
    TAuktionsform(Auction.Form).ClientHeight := 316;
    TAuktionsform(Auction.Form).AuktionsImage.Top := 16;
    TAuktionsform(Auction.Form).AuktionsImage.Left := 0;
    TAuktionsform(Auction.Form).knopfimage.Top := 251;
    TAuktionsform(Auction.Form).knopfimage.Left := 0;
    TAuktionsform(Auction.Form).leiste.Top := 0;
    TAuktionsform(Auction.Form).leiste.Left := 0;
    TAuktionsform(Auction.Form).AuktionsImage.Width := 340;
    TAuktionsform(Auction.Form).AuktionsImage.Height := 235;
    TAuktionsform(Auction.Form).knopfimage.Width := 340;
    TAuktionsform(Auction.Form).knopfimage.Height := 65;
    TAuktionsform(Auction.Form).leiste.Width := 340;
    TAuktionsform(Auction.Form).leiste.Height := 16;
{$IFDEF HD}
    with TAuktionsform(Auction.Form) do
    begin
      ScaleChild(AuktionsImage);
      PrepareScaledBitmap(knopfimage);
      ScaleChild(knopfimage);
      PrepareScaledBitmap(leiste);
      ScaleChild(leiste);
      SetBounds((Screen.Width - 340 * UIScale) div 2, (Screen.Height - 316 * UIScale) div 2, 340 * UIScale, 316 * UIScale);
    end;
{$ENDIF}
    Auction.WorkBitmap := Graphics.TBitmap.Create;
    Auction.WorkBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktbild.BMP');
    Auction.WorkBitmapDC := Auction.WorkBitmap.Canvas.Handle;
    Auction.BackgroundCopyDC := TAuktionsform(Auction.Form).AuktionsImage.Canvas.Handle;
    WinProcs.BitBlt(Auction.BackgroundCopyDC, 0, 0, 340, 235, Auction.WorkBitmapDC, 0, 0, SRCCOPY);
    Auction.WorkBitmap.Free;
    Auction.WorkBitmap := Graphics.TBitmap.Create;
    Auction.WorkBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktleis.BMP');
    Auction.WorkBitmapDC := Auction.WorkBitmap.Canvas.Handle;
{$IFDEF HD}
    Auction.BackgroundCopyDC := LogicalCanvas(TAuktionsform(Auction.Form).leiste).Handle;
{$ELSE}
    Auction.BackgroundCopyDC := TAuktionsform(Auction.Form).leiste.Canvas.Handle;
{$ENDIF}
    WinProcs.BitBlt(Auction.BackgroundCopyDC, 0, 0, 340, 16, Auction.WorkBitmapDC, 0, 0, SRCCOPY);
    Auction.WorkBitmap.Free;
    GFX.DrawBitmapText(TAuktionsform(Auction.Form).leiste, 10, 0, 1,
      Tables.AuctionRegions[5].Right - Tables.AuctionRegions[5].Left, 0, TextAlignCenter, Auction.Texts^[10]);
    Auction.WorkBitmap := Graphics.TBitmap.Create;
    Auction.WorkBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktfens.BMP');
    Auction.WorkBitmapDC := Auction.WorkBitmap.Canvas.Handle;
{$IFDEF HD}
    Auction.BackgroundCopyDC := LogicalCanvas(TAuktionsform(Auction.Form).knopfimage).Handle;
{$ELSE}
    Auction.BackgroundCopyDC := TAuktionsform(Auction.Form).knopfimage.Canvas.Handle;
{$ENDIF}
    WinProcs.BitBlt(Auction.BackgroundCopyDC, 0, 0, 340, 65, Auction.WorkBitmapDC, 0, 0, SRCCOPY);
    Auction.WorkBitmap.Free;
    Auction.AuctionAnimationBitmap := Graphics.TBitmap.Create;
    Auction.AuctionAnimationBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktanim.BMP');
    Auction.WorkBitmap := Graphics.TBitmap.Create;
    Auction.WorkBitmap.LoadFromFile(MAP.BitmapDirectory + MediaNames^[Integer(Selector)].Image);
    Auction.WorkBitmapDC := Auction.WorkBitmap.Canvas.Handle;
    Auction.BackgroundCopyDC := TAuktionsform(Auction.Form).AuktionsImage.Canvas.Handle;
    WinProcs.BitBlt(Auction.BackgroundCopyDC, 54, 42, 125, 125, Auction.WorkBitmapDC, 0, 0, SRCCOPY);
    Auction.WorkBitmap.Free;
    GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 46, 8, 128, 0, TextAlignCenter, Auction.Texts^[8]);
    GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 46, 22, 128, 0, TextAlignCenter,
      GFX.FormatScaledInteger(Auction.Amounts[0]) + ' ' +
        PShortString(MAP.SharedTextPointers.CurrencyTextPtr)^);
    if DATEN.GameFeatureFlags[DATEN.FeatureAuctionStartPrompt] <> 0 then
    begin
      GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 6, 100, 0, TextAlignCenter, Auction.Texts^[0]);
      GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 17, 100, 0, TextAlignCenter, Auction.Texts^[11]);
      Auction.Active := False;
    end
    else
    begin
      GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 6, 100, 0, TextAlignCenter,
        GFX.FormatScaledInteger(Auction.Amounts[0] div 20) + ' ' +
          PShortString(MAP.SharedTextPointers.CurrencyTextPtr)^);
      GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 17, 100, 0, TextAlignCenter, Auction.Texts^[2]);
      Auction.Active := True;
    end;
    GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 35, 100, 0, TextAlignCenter, Auction.Texts^[0]);
    GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 46, 100, 0, TextAlignCenter, Auction.Texts^[1]);
    INFOBOXU.TInfobox2(MAP.InfoBoxFormPtr).HideInfoBox;
    MONITOR.CloseNewsMonitor;
    TAuktionsform(Auction.Form).AuktionsImage.Enabled := True;
    TAuktionsform(Auction.Form).knopfimage.Enabled := True;
    TAuktionsform(Auction.Form).leiste.Enabled := True;
    TAuktionsform(Auction.Form).Enabled := True;
    TAuktionsform(Auction.Form).AuktionsImage.Visible := True;
    TAuktionsform(Auction.Form).knopfimage.Visible := True;
    TAuktionsform(Auction.Form).leiste.Visible := True;
    TAuktionsform(Auction.Form).Visible := True;
    TAuktionsform(Auction.Form).Show;
    TAuktionsform(Auction.Form).AuktionsImage.Refresh;
    TAuktionsform(Auction.Form).knopfimage.Refresh;
    TAuktionsform(Auction.Form).leiste.Refresh;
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
    Auction.Phase := 255;
    SCHIRM.PauseMainAnimationTimer;
    DATEN.SaveAndDisableOtherWindows(0);
    Auction.PressedRegion := 0;
    TAuktionsform(Auction.Form).Timer3.Enabled := True;
    Auction.Limit := 0;
    Auction.Ticks := 0;
    Auction.TickStamp := 0;
  end;
end;

{ ADDRESS: MAIN 0x000515ef }
procedure RaiseAuctionBid(Bidder: Integer);
var
  BidderSeatMap: TAuctionBidderSeatMap absolute DATEN.EndingFinanceColorState;
  Stamp: LongInt;
  SpriteY: Integer;
begin
  TAuktionsform(Auction.Form).Timer3.Enabled := False;
  Auction.BidderSeat := BidderSeatMap.OwnerPaletteIndices[Bidder];
  Auction.Phase := 0;
  Auction.Amounts[0] := Auction.Amounts[0] div 20 + Auction.Amounts[0];
  Auction.LastBidAmount := Auction.Amounts[0];
  Auction.Bidder := Bidder;
  DrawAuctionBidPanel(Bidder);
  { kept: the loop below stores these again before any read; dropping them changes the generated code. }
  Auction.WorkBitmapDC := Auction.WorkBitmap.Canvas.Handle;
  Auction.BackgroundCopyDC := Auction.AuctionBackgroundBitmap.Canvas.Handle;
  Auction.AuctionImageDC := TAuktionsform(Auction.Form).AuktionsImage.Canvas.Handle;
  Stamp := GetTickCount;
  SpriteY := 235;
  while SpriteY > 167 do
  begin
    Auction.WorkBitmapDC := Auction.WorkBitmap.Canvas.Handle;
    Auction.BackgroundCopyDC := Auction.AuctionBackgroundBitmap.Canvas.Handle;
    Auction.AuctionImageDC := TAuktionsform(Auction.Form).AuktionsImage.Canvas.Handle;
    WinProcs.BitBlt(Auction.AuctionImageDC, Auction.BidderSeat * 40 - 20, 167, 24, 68, Auction.BackgroundCopyDC,
      Auction.BidderSeat * 40 - 20, 167, SRCCOPY);
    WinProcs.BitBlt(Auction.AuctionImageDC, Auction.BidderSeat * 40 - 20, SpriteY, 24, 68, Auction.WorkBitmapDC, 0, 0, SRCAND);
    WinProcs.BitBlt(Auction.AuctionImageDC, Auction.BidderSeat * 40 - 20, SpriteY, 24, 68, Auction.WorkBitmapDC,
      Auction.BidderSeat * 24, 0, SRCINVERT);
    TAuktionsform(Auction.Form).AuktionsImage.Refresh;
    repeat until Stamp + 25 <= GetTickCount;
    Stamp := GetTickCount;
    SpriteY := SpriteY - 4;
  end;
  SpriteY := 167;
  while SpriteY < 238 do
  begin
    Auction.WorkBitmapDC := Auction.WorkBitmap.Canvas.Handle;
    Auction.BackgroundCopyDC := Auction.AuctionBackgroundBitmap.Canvas.Handle;
    Auction.AuctionImageDC := TAuktionsform(Auction.Form).AuktionsImage.Canvas.Handle;
    WinProcs.BitBlt(Auction.AuctionImageDC, Auction.BidderSeat * 40 - 20, 167, 24, 68, Auction.BackgroundCopyDC,
      Auction.BidderSeat * 40 - 20, 167, SRCCOPY);
    WinProcs.BitBlt(Auction.AuctionImageDC, Auction.BidderSeat * 40 - 20, SpriteY, 24, 68, Auction.WorkBitmapDC, 0, 0, SRCAND);
    WinProcs.BitBlt(Auction.AuctionImageDC, Auction.BidderSeat * 40 - 20, SpriteY, 24, 68, Auction.WorkBitmapDC,
      Auction.BidderSeat * 24, 0, SRCINVERT);
    TAuktionsform(Auction.Form).AuktionsImage.Refresh;
    repeat until Stamp + 25 <= GetTickCount;
    Stamp := GetTickCount;
    SpriteY := SpriteY + 4;
  end;
  DrawAuctionBidPanel(Bidder);
  TAuktionsform(Auction.Form).Timer3.Enabled := True;
end;
{$F+}

{ ADDRESS: MAIN 0x0005190d }
procedure TAuktionsform.Timer1Timer(Sender: TObject);
begin
  TAuktionsform(Auction.Form).Timer1.Enabled := False;
  if Timer1.Tag = 0 then CloseAuctionWindow;
  SettleWinningAuctionBid;
end;

{ ADDRESS: MAIN 0x00051940 }
procedure TAuktionsform.Timer2Timer(Sender: TObject);
begin
  if MAP.NewsSpeechOpen = 0 then
  begin
    TAuktionsform(Auction.Form).Timer2.Enabled := False;
    BeginAuction(LongInt(Auction.Selector), Auction.Amounts[0]);
  end;
end;

{ ADDRESS: MAIN 0x00051973 }
procedure TAuktionsform.Timer3Timer(Sender: TObject);
var
  Bidder, UnusedFrameLong: LongInt;
begin
  if Auction.Active then
  begin
    Inc(Auction.Ticks);
    if Auction.Phase <> 255 then
      if Auction.Ticks > Auction.Limit + 10 then
      begin
        if Random(20) = 1 then
        begin
          Inc(Auction.Phase);
          Auction.TickStamp := GetTickCount;
          case Auction.Phase of
            1: PlaySoundEffect(SoundAuctionGoingOnce);
            2: PlaySoundEffect(SoundAuctionGoingTwice);
            3: PlaySoundEffect(SoundAuctionSold);
          end;
          Auction.StageSpriteAnimating := True;
          DrawAuctionBidPanel(Auction.Bidder);
          Auction.Limit := 0;
          Auction.Ticks := 0;
          if Auction.Phase = 3 then
          begin
            Auction.PanelBitmapDC := Auction.AuctionPanelBitmap.Canvas.Handle;
{$IFDEF HD}
            Auction.TransferBlitDC := LogicalCanvas(TAuktionsform(Auction.Form).knopfimage).Handle;
{$ELSE}
            Auction.TransferBlitDC := TAuktionsform(Auction.Form).knopfimage.Canvas.Handle;
{$ENDIF}
            WinProcs.BitBlt(Auction.TransferBlitDC, Tables.AuctionRegions[2].Left, Tables.AuctionRegions[2].Top, 340, 65,
              Auction.PanelBitmapDC, 0, 0, SRCCOPY);
            GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 46, 10, 128, 1, TextAlignCenter,
              DATEN.TileOwnerDisplayNames[Auction.Bidder] + ' ' + Auction.Texts^[9]);
            TAuktionsform(Auction.Form).Timer1.Enabled := True;
          end;
        end;
        if Random(15) = 1 then
          if not Auction.StageSpriteAnimating then Auction.SideSpriteAnimating := True;
      end;
    if not TAuktionsform(Auction.Form).Timer1.Enabled then
    begin
      Bidder := Random(7) + 2;
      if LongInt(Auction.Bidder) <> Bidder then
        if Auction.PressedRegion = 0 then
          if Random(30) = 1 then
            if Auction.Amounts[Integer(Bidder)] > Auction.Amounts[0] then
              RaiseAuctionBid(Integer(Bidder));
    end;
    if TAuktionsform(Auction.Form).AuktionsImage.Visible = True then DrawAuctionAnimationFrame;
  end;
end;

{ ADDRESS: MAIN 0x00051b77 }
procedure TAuktionsform.leisteMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if PointInAuctionRegion(X, Y, 6) then
  begin
    Auction.PressedRegion := 6;
    Auction.BlitSourceDC := Graphics.TBitmap(MAP.SharedButtonBitmaps[1]).Canvas.Handle;
{$IFDEF HD}
    Auction.TransferBlitDC := LogicalCanvas(TAuktionsform(Auction.Form).leiste).Handle;
{$ELSE}
    Auction.TransferBlitDC := TAuktionsform(Auction.Form).leiste.Canvas.Handle;
{$ENDIF}
    WinProcs.BitBlt(Auction.TransferBlitDC, 0, 0, 16, 16, Auction.BlitSourceDC, 0, 0, SRCCOPY);
    TAuktionsform(Auction.Form).leiste.Refresh;
    ResolveAuctionWithComputerBid;
  end;
  if PointInAuctionRegion(X, Y, 5) then
  begin
    Auction.PressedRegion := 5;
    GetCursorPos(DragOffset);
    DragOffset.X := DragOffset.X - TAuktionsform(Auction.Form).Left;
    DragOffset.Y := DragOffset.Y - TAuktionsform(Auction.Form).Top;
    TAuktionsform(Auction.Form).ClientHeight := 16{$IFDEF HD} * UIScale{$ENDIF};
    Auction.TitleCollapsed := Byte(ssDouble in Shift);
  end;
end;

{ ADDRESS: MAIN 0x00051c4d }
procedure TAuktionsform.leisteMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  CursorPoint: TPoint absolute MAP.WindowDragCursor;
begin
  if (Auction.PressedRegion = 5) and (ssLeft in Shift) then
  begin
    GetCursorPos(CursorPoint);
    TAuktionsform(Auction.Form).Left := Integer(GFX.MinInt32(
      LongInt(Integer(MAP.DisplayWidth) - TAuktionsform(Auction.Form).Width),
      GFX.MaxInt32(0, LongInt(CursorPoint.X - DragOffset.X))));
    TAuktionsform(Auction.Form).Top := Integer(GFX.MinInt32(
      LongInt(Integer(MAP.DisplayHeight) - TAuktionsform(Auction.Form).Height),
      GFX.MaxInt32(0, LongInt(CursorPoint.Y - DragOffset.Y))));
  end;
end;

{ ADDRESS: MAIN 0x00051ce0 }
procedure TAuktionsform.leisteMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (Auction.PressedRegion = 5) and (Auction.TitleCollapsed = 0) then
    TAuktionsform(Auction.Form).ClientHeight := 316{$IFDEF HD} * UIScale{$ENDIF};
  if PointInAuctionRegion(X, Y, 6) and (Auction.PressedRegion = 6) and (Timer1.Tag = 0) then CloseAuctionWindow;
  Auction.TitleStripWorkBitmap := Graphics.TBitmap.Create;
  Auction.TitleStripWorkBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktleis.BMP');
  Auction.TransferBlitDC := Auction.TitleStripWorkBitmap.Canvas.Handle;
{$IFDEF HD}
  Auction.BackgroundCopyDC := LogicalCanvas(TAuktionsform(Auction.Form).leiste).Handle;
{$ELSE}
  Auction.BackgroundCopyDC := TAuktionsform(Auction.Form).leiste.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(Auction.BackgroundCopyDC, 0, 0, 340, 16, Auction.TransferBlitDC, 0, 0, SRCCOPY);
  Auction.TitleStripWorkBitmap.Free;
  GFX.DrawBitmapText(TAuktionsform(Auction.Form).leiste, 10, 0, 0,
    Tables.AuctionRegions[5].Right - Tables.AuctionRegions[5].Left, 0, TextAlignCenter, Auction.Texts^[10]);
  TAuktionsform(Auction.Form).leiste.Refresh;
  Auction.PressedRegion := 0;
end;

{ ADDRESS: MAIN 0x00051e23 }
procedure TAuktionsform.knopfimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if TAuktionsform(Auction.Form).Timer1.Enabled then Exit;
  if (DATEN.GameFeatureFlags[DATEN.FeatureAuctionStartPrompt] <> 0) and not Auction.Active then
  begin
    if PointInAuctionRegion(X, Y, 3) then
    begin
      Auction.PressedRegion := 3;
      Auction.ButtonStripWorkBitmap := Graphics.TBitmap.Create;
      Auction.ButtonStripWorkBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktknop.BMP');
      Auction.BlitSourceDC := Auction.ButtonStripWorkBitmap.Canvas.Handle;
{$IFDEF HD}
      Auction.TransferBlitDC := LogicalCanvas(TAuktionsform(Auction.Form).knopfimage).Handle;
{$ELSE}
      Auction.TransferBlitDC := TAuktionsform(Auction.Form).knopfimage.Canvas.Handle;
{$ENDIF}
      WinProcs.BitBlt(Auction.TransferBlitDC, Tables.AuctionRegions[3].Left, Tables.AuctionRegions[3].Top, 102, 26,
        Auction.BlitSourceDC, 0, 0, SRCCOPY);
      Auction.ButtonStripWorkBitmap.Free;
      GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 201, 6, 100, 0, TextAlignCenter, Auction.Texts^[0]);
      GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 201, 18, 100, 0, TextAlignCenter, Auction.Texts^[11]);
      TAuktionsform(Auction.Form).knopfimage.Refresh;
    end;
  end
  else if PointInAuctionRegion(X, Y, 3) then
    if Auction.Amounts[0] div 20 + Auction.Amounts[0] <= Auction.Amounts[1] then
    begin
      Auction.PressedRegion := 3;
      Auction.ButtonStripWorkBitmap := Graphics.TBitmap.Create;
      Auction.ButtonStripWorkBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktknop.BMP');
      Auction.BlitSourceDC := Auction.ButtonStripWorkBitmap.Canvas.Handle;
{$IFDEF HD}
      Auction.TransferBlitDC := LogicalCanvas(TAuktionsform(Auction.Form).knopfimage).Handle;
{$ELSE}
      Auction.TransferBlitDC := TAuktionsform(Auction.Form).knopfimage.Canvas.Handle;
{$ENDIF}
      WinProcs.BitBlt(Auction.TransferBlitDC, Tables.AuctionRegions[3].Left, Tables.AuctionRegions[3].Top, 102, 26,
        Auction.BlitSourceDC, 0, 0, SRCCOPY);
      Auction.ButtonStripWorkBitmap.Free;
      GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 201, 6, 100, 0, TextAlignCenter,
        GFX.FormatScaledInteger(Auction.Amounts[0] div 20) + ' ' +
          PShortString(MAP.SharedTextPointers.CurrencyTextPtr)^);
      GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 201, 18, 100, 0, TextAlignCenter, Auction.Texts^[2]);
      TAuktionsform(Auction.Form).knopfimage.Refresh;
    end
    else
      GFX.ShowStatusMessage(MAP.StatusPlayerCannotAfford);
  if PointInAuctionRegion(X, Y, 4) then
  begin
    Auction.PressedRegion := 4;
    Auction.ButtonStripWorkBitmap := Graphics.TBitmap.Create;
    Auction.ButtonStripWorkBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktknop.BMP');
    Auction.BlitSourceDC := Auction.ButtonStripWorkBitmap.Canvas.Handle;
{$IFDEF HD}
    Auction.TransferBlitDC := LogicalCanvas(TAuktionsform(Auction.Form).knopfimage).Handle;
{$ELSE}
    Auction.TransferBlitDC := TAuktionsform(Auction.Form).knopfimage.Canvas.Handle;
{$ENDIF}
    WinProcs.BitBlt(Auction.TransferBlitDC, Tables.AuctionRegions[4].Left, Tables.AuctionRegions[4].Top, 102, 26,
      Auction.BlitSourceDC, 0, 0, SRCCOPY);
    Auction.ButtonStripWorkBitmap.Free;
    GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 201, 35, 100, 0, TextAlignCenter, Auction.Texts^[0]);
    GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 201, 46, 100, 0, TextAlignCenter, Auction.Texts^[1]);
    TAuktionsform(Auction.Form).knopfimage.Refresh;
    ResolveAuctionWithComputerBid;
  end;
end;

{ ADDRESS: MAIN 0x00052208 }
procedure TAuktionsform.knopfimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if (DATEN.GameFeatureFlags[DATEN.FeatureAuctionStartPrompt] <> 0) and not Auction.Active then
  begin
    if PointInAuctionRegion(X, Y, 3) and (Auction.PressedRegion = 3) then
    begin
      Auction.Active := True;
      Auction.PanelBitmapDC := Auction.AuctionPanelBitmap.Canvas.Handle;
{$IFDEF HD}
      Auction.TransferBlitDC := LogicalCanvas(TAuktionsform(Auction.Form).knopfimage).Handle;
{$ELSE}
      Auction.TransferBlitDC := TAuktionsform(Auction.Form).knopfimage.Canvas.Handle;
{$ENDIF}
      WinProcs.BitBlt(Auction.TransferBlitDC, Tables.AuctionRegions[2].Left, Tables.AuctionRegions[2].Top, 340, 65,
        Auction.PanelBitmapDC, 0, 0, SRCCOPY);
      GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 46, 8, 128, 0, TextAlignCenter, Auction.Texts^[8]);
      GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 46, 22, 128, 0, TextAlignCenter,
        GFX.FormatScaledInteger(Auction.Amounts[0]) + ' ' +
          PShortString(MAP.SharedTextPointers.CurrencyTextPtr)^);
      GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 6, 100, 0, TextAlignCenter,
        GFX.FormatScaledInteger(Auction.Amounts[0] div 20) + ' ' +
          PShortString(MAP.SharedTextPointers.CurrencyTextPtr)^);
      GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 17, 100, 0, TextAlignCenter, Auction.Texts^[2]);
      GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 35, 100, 0, TextAlignCenter, Auction.Texts^[0]);
      GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 46, 100, 0, TextAlignCenter, Auction.Texts^[1]);
      TAuktionsform(Auction.Form).knopfimage.Refresh;
    end;
  end
  else if PointInAuctionRegion(X, Y, 3) and (Auction.PressedRegion = 3) then
    RaiseAuctionBid(1);
  if PointInAuctionRegion(X, Y, 4) and (Auction.PressedRegion = 4) and (Timer1.Tag = 0) then CloseAuctionWindow;
  Auction.PressedRegion := 0;
end;

{ ADDRESS: MAIN 0x00052449 }
procedure LoadAuctionTextResources;
var
  CaptionIndex: ShortInt;
  Line: string;
  DataFile: Text;
begin
  {$I-}
  GetMem(Auction.Texts, SizeOf(TAuctionCaptions));
  Assign(DataFile, PShortString(@MAP.TextFilesDirectory)^ + 'auktion.txt');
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

{ ADDRESS: MAIN 0x000524f1 }
procedure FreeAuctionTextResources;
begin
  FreeMem(Auction.Texts, SizeOf(TAuctionCaptions));
end;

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
{$IFNDEF ENGLISH}
      VK_RETURN:
        if (DATEN.GameFeatureFlags[DATEN.FeatureAuctionStartPrompt] <> 0) and not Auction.Active then
        begin
          Auction.Active := True;
          Auction.PanelBitmapDC := Auction.AuctionPanelBitmap.Canvas.Handle;
{$IFDEF HD}
          Auction.TransferBlitDC := LogicalCanvas(TAuktionsform(Auction.Form).knopfimage).Handle;
{$ELSE}
          Auction.TransferBlitDC := TAuktionsform(Auction.Form).knopfimage.Canvas.Handle;
{$ENDIF}
          WinProcs.BitBlt(Auction.TransferBlitDC, Tables.AuctionRegions[2].Left, Tables.AuctionRegions[2].Top, 340, 65,
            Auction.PanelBitmapDC, 0, 0, SRCCOPY);
          GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 46, 8, 128, 0, TextAlignCenter, Auction.Texts^[8]);
          GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 46, 22, 128, 0, TextAlignCenter,
            GFX.FormatScaledInteger(Auction.Amounts[0]) + ' ' +
              PShortString(MAP.SharedTextPointers.CurrencyTextPtr)^);
          GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 6, 100, 0, TextAlignCenter,
            GFX.FormatScaledInteger(Auction.Amounts[0] div 20) + ' ' +
              PShortString(MAP.SharedTextPointers.CurrencyTextPtr)^);
          GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 17, 100, 0, TextAlignCenter, Auction.Texts^[2]);
          GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 35, 100, 0, TextAlignCenter, Auction.Texts^[0]);
          GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 46, 100, 0, TextAlignCenter, Auction.Texts^[1]);
          TAuktionsform(Auction.Form).knopfimage.Refresh;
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
