unit Auktion;
{ Reconstructed Pascal unit for German code segment 5 (15943 bytes).
  Role: form TAuktionsform (component count 6).
  Native RTTI and form streams preserve published class members.
  Source ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses WinTypes, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils;

type
  TAuctionCaptions = array[0..11] of string[30];
  PAuctionCaptions = ^TAuctionCaptions;
  TAuctionSchedulingView = packed record
    Prefix: array[0..5] of Byte;
    Form: Pointer;
    Gap6548: Word;
    Amounts: array[0..0] of LongInt;
    Gap654E: array[0..31] of Byte;
    Selector: Integer;
    Gap6570: array[0..43] of Byte;
    Snapshot: LongInt;
    Gap65A0: array[0..15] of Byte;
    Texts: PAuctionCaptions;
  end;
  TSabotageCleanupView = packed record
    Form: Pointer;
    BackgroundBitmap: TBitmap;
    Gap65C8: LongInt;
    PressedButtonBitmap: TBitmap;
    Gap65D0: Word;
    DetailLabels: Pointer;
  end;
  TSabotageCaptionCleanupView = packed record
    Prefix: array[0..7] of Byte;
    SabotageHeadingText, SabotageCancelButtonText, SabotageApplyButtonText: Pointer;
  end;
  TAuctionRegionBounds = packed record
    Left, Top, Right, Bottom: Integer;
  end;
  TAuctionRegionTable = array[0..6] of TAuctionRegionBounds;
  PAuctionRegionTable = ^TAuctionRegionTable;

  PShortString = ^string;
  PByteValue = ^Byte;
  TPackedMapPointArgument = packed record
    case Byte of
      0: (X,Y:Integer);
      1: (Value:Pointer);
  end;
  TAuctionStateView = packed record
    Prefix: array[0..5] of Byte;
    Form: Pointer;                         {6544}
    Bidder: Integer;                            {6548}
    Amounts: array[0..8] of LongInt;            {654A..656D}
    Selector: Integer;                         {656E}
    WorkBitmap, AuctionBackgroundBitmap, TitleStripWorkBitmap, AuctionPanelBitmap, ButtonStripWorkBitmap: Graphics.TBitmap;
    WorkBitmapDC, BackgroundCopyDC, AuctionImageDC, TransferBlitDC, PanelBitmapDC: Word;
    BlitSourceDC: Word;
    AuctionAnimationBitmap: Graphics.TBitmap;
    AnimationBitmapDC: Word;
    BidderSeat: Word;
    UnresolvedSavedByte, PressedRegion: Byte;
    DoubleClickFlag,Gap659B:Byte;
    Snapshot: LongInt;                         {659C}
    Phase: Integer;                            {65A0}
    Ticks, Limit, TickStamp: LongInt;           {65A2,65A6,65AA}
    Active: Boolean;                           {65AE}
    Gap65AF: Byte;
    Texts: PAuctionCaptions;                          {65B0}
    StageSpriteFrame, SideSpriteFrame: Word;
    StageSpriteAnimating, SideSpriteAnimating: Boolean;
    SelectedSabotageItem:ShortInt;
    Gap65BB:Byte;
  end;
  TSabotageDetailLabels = array[0..1] of string[20];
  PSabotageDetailLabels = ^TSabotageDetailLabels;
  TSabotageWindowView = packed record
    Form:Pointer;
    BackgroundBitmap,PreviewBitmap,PressedButtonBitmap:Graphics.TBitmap;
    PressedControlIndex,Gap65D1:Byte;
    DetailLabels:PSabotageDetailLabels;
  end;
  TAuctionSabotageCaptionView = packed record
    Prefix:array[0..3] of Byte;
    Currency,SabotageHeadingText,SabotageCancelButtonText,SabotageApplyButtonText:PShortString;
  end;
  TSabotageListEntry = packed record
    Name:string[20];
    ImageName:string[12];
    Description,Description2:string;
    Cost:LongInt;
    Values:array[0..5] of Integer;
  end;
  TSabotageListEntries = array[0..8] of TSabotageListEntry;
  PSabotageListEntries = ^TSabotageListEntries;
  TAuctionItemBitmapNames = array[0..0] of string[38];
  PAuctionItemBitmapNames = ^TAuctionItemBitmapNames;
  TAuctionBidderSeatMap = packed record
    Prefix:array[0..2] of Byte;
    Values:array[0..8] of Byte;
  end;
  TAuctionBidderNames = array[0..8] of string;
  TAuctionSabotageTablesView = packed record
    Prefix:array[0..$53] of Byte;
    AuctionRegions:array[0..6] of TAuctionRegionBounds;
    StageSpritePositions:array[0..6] of TPoint;
    SideSpritePositions:array[0..3] of TPoint;
    SabotageControlBounds:array[0..14] of TAuctionRegionBounds;
    SabotageKeyboardOrder:array[0..9] of Byte;
    SabotageRowToItem:array[0..8] of Byte;
  end;
  PAuctionSettlementEventView = ^TAuctionSettlementEventView;
  TAuctionSettlementEventView = packed record
    case Byte of
      0:(Prefix200:array[0..$1FF] of Byte;
         ScheduleGateValue,BuildingPosition:LongInt;
         Gap208:array[0..$2B] of Byte;
         LiquidationOwner:Word);
      1:(PrefixW200:array[0..$1FF] of Byte;
         PreviousBuildingOwner,Gap202,PositionLowWord,PositionHighWord:Word);
  end;

procedure CloseAuctionWindow;
procedure ScheduleAuction(Selector,Amount:LongInt);
procedure LoadAuctionTextResources;
procedure FreeAuctionTextResources;
procedure ReadAuctionState(var F: file);
procedure WriteAuctionState(var F: file);
var
  Pad3D9E: array[0..17] of Byte;
  UnresolvedAuctionWord: Word;
  Pad3DB2: array[0..27] of Byte;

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
uses WINPROCS, DATEN, BAUMENU, SCHIRM, ENDE, WASNUN, SABOTAGE, GFX, INFOBOXU, KOMPASS, MONITOR,
  LADEN, WAVEFX, GELDMENU, WORLDOBJ, ANIM, SOUND, BAUEN, MAP;
{$ELSE}
uses WinProcs, DATEN, BAUMENU, SCHIRM, ENDE, SABOTAGE, GFX, INFOBOXU, KOMPASS, MONITOR, LADEN,
  GELDMENU, WORLDOBJ, ANIM, SOUND, BAUEN, MAP;
{$ENDIF}


{$F-}
{ ADDRESS: MAIN 0x000501d4 }
function PointInAuctionRegion(X,Y:Integer;I:ShortInt):Boolean;
begin
 PointInAuctionRegion:=GFX.PointWithinBounds(X,Y,
 PAuctionRegionTable(@SCHIRM.Data1600[$54])^[I].Left,
 PAuctionRegionTable(@SCHIRM.Data1600[$54])^[I].Top,
 PAuctionRegionTable(@SCHIRM.Data1600[$54])^[I].Right,
 PAuctionRegionTable(@SCHIRM.Data1600[$54])^[I].Bottom);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00050221 }
procedure DrawAuctionAnimationFrame;
var Tables:TAuctionSabotageTablesView absolute SCHIRM.Data1600;
Auction: TAuctionStateView absolute MAP.AuctionStateStorage;
begin
Auction.AnimationBitmapDC := Auction.AuctionAnimationBitmap.Canvas.Handle;
Auction.AuctionImageDC := TAuktionsform(Auction.Form).AuktionsImage.Canvas.Handle;
if Auction.TickStamp + 800 < LongInt(GetTickCount) then
 WinProcs.BitBlt(Auction.AuctionImageDC, 240, 77, 20, 18, Auction.AnimationBitmapDC, 0, 0, $00CC0020)
else
 WinProcs.BitBlt(Auction.AuctionImageDC, 240, 77, 20, 18, Auction.AnimationBitmapDC, Random(7) * 20, 0, $00CC0020);
if Random(20) = 1 then
 WinProcs.BitBlt(Auction.AuctionImageDC, 237, 53, 24, 8, Auction.AnimationBitmapDC, (Random(4) + 1) * 24, 18, $00CC0020)
else
 WinProcs.BitBlt(Auction.AuctionImageDC, 237, 53, 24, 8, Auction.AnimationBitmapDC, 0, 18, $00CC0020);
if Random(20) = 1 then
 WinProcs.BitBlt(Auction.AuctionImageDC, 234, 37, 32, 15, Auction.AnimationBitmapDC, (Random(4) + 1) * 32, 26, $00CC0020)
else
 WinProcs.BitBlt(Auction.AuctionImageDC, 234, 37, 32, 15, Auction.AnimationBitmapDC, 0, 26, $00CC0020);
if Auction.StageSpriteAnimating = True then begin
 WinProcs.BitBlt(Auction.AuctionImageDC, 194, 124, 54, 34, Auction.AnimationBitmapDC,
   Tables.StageSpritePositions[Auction.StageSpriteFrame].X, Tables.StageSpritePositions[Auction.StageSpriteFrame].Y,
   $00CC0020);
 Inc(Auction.StageSpriteFrame);
if Auction.StageSpriteFrame = 5 then
{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(20);
if Auction.StageSpriteFrame = 7 then begin Auction.StageSpriteFrame := 0; Auction.StageSpriteAnimating := False; end;
end else
 WinProcs.BitBlt(Auction.AuctionImageDC, 194, 124, 54, 34, Auction.AnimationBitmapDC, Tables.StageSpritePositions[0].X,
   Tables.StageSpritePositions[0].Y, $00CC0020);
if Auction.SideSpriteAnimating = True then begin
 WinProcs.BitBlt(Auction.AuctionImageDC, 282, 149, 52, 30, Auction.AnimationBitmapDC,
   Tables.SideSpritePositions[Auction.SideSpriteFrame].X, Tables.SideSpritePositions[Auction.SideSpriteFrame].Y,
   $00CC0020);
 Inc(Auction.SideSpriteFrame);
if Auction.SideSpriteFrame = 4 then begin Auction.SideSpriteFrame := 0; Auction.SideSpriteAnimating := False; end;
end else
 WinProcs.BitBlt(Auction.AuctionImageDC, 282, 149, 52, 30, Auction.AnimationBitmapDC, Tables.SideSpritePositions[0].X,
   Tables.SideSpritePositions[0].Y, $00CC0020);
TAuktionsform(Auction.Form).AuktionsImage.Refresh;
end;
{$F+}

{ ADDRESS: MAIN 0x00050476 }
procedure CloseAuctionWindow;
var Auction: TAuctionStateView absolute MAP.AuctionStateStorage;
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
var Tables:TAuctionSabotageTablesView absolute SCHIRM.Data1600;
Names:TAuctionBidderNames absolute DATEN.TileOwnerNamesFirstBytes;
Auction: TAuctionStateView absolute MAP.AuctionStateStorage;
R: TAuctionSabotageCaptionView absolute MAP.SharedTextPointerStorage;
begin
if TAuktionsform(Auction.Form).Timer1.Enabled then Exit;
Auction.PanelBitmapDC := Auction.AuctionPanelBitmap.Canvas.Handle;
Auction.TransferBlitDC := TAuktionsform(Auction.Form).knopfimage.Canvas.Handle;
WinProcs.BitBlt(Auction.TransferBlitDC, Tables.AuctionRegions[2].Left, Tables.AuctionRegions[2].Top, $154, $41,
  Auction.PanelBitmapDC, 0, 0, $00CC0020);
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 35, 100, 0, 1, Auction.Texts^[0]);
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 46, 100, 0, 1, Auction.Texts^[1]);
if (DATEN.GameFeatureFlags[3] <> 0) and not Auction.Active then begin
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 6, 100, 0, 1, Auction.Texts^[0]);
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 17, 100, 0, 1, Auction.Texts^[11]);
end else begin
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 6, 100, 0, 1,
  GFX.FormatScaledInteger(Auction.Amounts[0] div 20) + ' ' +
  R.Currency^);
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 17, 100, 0, 1, Auction.Texts^[2]);
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 46, 8, 128, 0, 1, Auction.Texts^[3]);
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 46, 20, 128, 0, 1,
  GFX.FormatScaledInteger(Auction.Amounts[0]) + ' ' +
  R.Currency^);
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 46, 32, 128, 0, 1, Auction.Texts^[4] + ' ' + Names[Bidder]);
case Auction.Phase of
1: GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 46, 44, 128, 0, 1, Auction.Texts^[5]);
2: GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 46, 44, 128, 0, 1, Auction.Texts^[6]);
3: GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 46, 44, 128, 0, 1, Auction.Texts^[7]);
end;
end;
TAuktionsform(Auction.Form).knopfimage.Refresh;
end;
{$F+}

{ ADDRESS: MAIN 0x000508ac }
procedure ScheduleAuction(Selector,Amount:LongInt);
var Auction:TAuctionSchedulingView absolute MAP.AuctionStateStorage;
 Unused:Word;
begin
 Auction.Amounts[0]:=Amount;
 Auction.Snapshot:=Auction.Amounts[0];
 Auction.Selector:=Integer(Selector);
 TAuktionsform(Auction.Form).Timer2.Enabled:=True;
end;

{$F-}
{ ADDRESS: MAIN 0x000508e7 }
procedure SettleWinningAuctionBid;
var Auction: TAuctionStateView absolute MAP.AuctionStateStorage;
DateValue: LongInt;
Long5530:LongInt absolute MAP.ViewportOriginX;
SettlementEvent: PAuctionSettlementEventView absolute MAP.TimedEventTableStorage;
begin
WORLDOBJ.AdjustActorBalance(-Auction.Amounts[0],Byte(Auction.Bidder));
if Auction.Bidder = 1 then begin
 GELDMENU.AddFinanceAccountValue($67,-Auction.Amounts[0],@GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
 GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
end;
DateValue := Long5530;
case Auction.Selector of
7: begin
 MONITOR.QueueNewsMessage(37,Auction.Bidder,0,Auction.Amounts[0],0,
  DateValue,False);
SOUND.DispatchBuildingChoiceForActor(113, Byte(Auction.Bidder));
end;
85: begin
 MONITOR.QueueNewsMessage(86,Auction.Bidder,0,Auction.Amounts[0],0,
  DateValue,False);
SOUND.DispatchBuildingChoiceForActor(121, Byte(Auction.Bidder));
end;
10: begin
 MONITOR.QueueNewsMessage(11,Auction.Bidder,0,Auction.Amounts[0],0,
  DateValue,False);
SOUND.DispatchBuildingChoiceForActor(30, Byte(Auction.Bidder));
end;
1: begin
 MONITOR.QueueNewsMessage(2,Auction.Bidder,0,Auction.Amounts[0],0,
  DateValue,False);
SOUND.DispatchBuildingChoiceForActor(29, Byte(Auction.Bidder));
end;
6: begin
 MONITOR.QueueNewsMessage(39,Auction.Bidder,0,Auction.Amounts[0],0,
  DateValue,False);
end;
8: begin
 MONITOR.QueueNewsMessage(40,Auction.Bidder,0,Auction.Amounts[0],0,
  DateValue,False);
SOUND.DispatchBuildingChoiceForActor(111, Byte(Auction.Bidder));
end;
13: begin
 MONITOR.QueueNewsMessage(14,Auction.Bidder,0,Auction.Amounts[0],0,
  DateValue,False);
SOUND.DispatchBuildingChoiceForActor(60, Byte(Auction.Bidder));
end;
16: begin
 MONITOR.QueueNewsMessage(17,Auction.Bidder,0,Auction.Amounts[0],0,
  DateValue,False);
SOUND.DispatchBuildingChoiceForActor(35, Byte(Auction.Bidder));
end;
21: begin
 MONITOR.QueueNewsMessage(41,SettlementEvent^.PreviousBuildingOwner,Auction.Bidder,Auction.Amounts[0],0,
  SettlementEvent^.BuildingPosition,True);
 SOUND.SetBuildingFootprintOwner(SettlementEvent^.BuildingPosition,Byte(Auction.Bidder));
 WORLDOBJ.AdjustActorBalance(Auction.Amounts[0],Byte(SettlementEvent^.PreviousBuildingOwner));
end;
22: begin
 MONITOR.QueueNewsMessage(42,SettlementEvent^.LiquidationOwner,Auction.Bidder,Auction.Amounts[0],0,
  DateValue,False);
 SOUND.ReplaceActorOwnershipGridValue(Byte(SettlementEvent^.LiquidationOwner),Byte(Auction.Bidder));
end;
60: begin
 MONITOR.QueueNewsMessage(61,Auction.Bidder,0,Auction.Amounts[0],0,
  DateValue,False);
SOUND.DispatchBuildingChoiceForActor(110, Byte(Auction.Bidder));
end;
51: begin
 MONITOR.QueueNewsMessage(52,Auction.Bidder,0,Auction.Amounts[0],0,
  DateValue,False);
SOUND.DispatchBuildingChoiceForActor(108, Byte(Auction.Bidder));
end;
19: begin
 MONITOR.QueueNewsMessage(20,Auction.Bidder,0,Auction.Amounts[0],0,
  DateValue,False);
SOUND.DispatchBuildingChoiceForActor(37, Byte(Auction.Bidder));
end;
57: begin
 MONITOR.QueueNewsMessage(58,Auction.Bidder,0,Auction.Amounts[0],0,
  DateValue,False);
SOUND.DispatchBuildingChoiceForActor(126, Byte(Auction.Bidder));
end;
54: begin
 MONITOR.QueueNewsMessage(55,Auction.Bidder,0,Auction.Amounts[0],0,
  DateValue,False);
SOUND.DispatchBuildingChoiceForActor(125, Byte(Auction.Bidder));
end;
end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00050c82 }
procedure ResolveAuctionWithComputerBid;
var Auction: TAuctionStateView absolute MAP.AuctionStateStorage;
SettlementEvent: PAuctionSettlementEventView absolute MAP.TimedEventTableStorage;
N: Integer;
Offer,Bidder: LongInt;
begin
if GFX.MaxInt32(Auction.Amounts[2], GFX.MaxInt32(Auction.Amounts[3], GFX.MaxInt32(Auction.Amounts[4],
  GFX.MaxInt32(Auction.Amounts[5],
  GFX.MaxInt32(Auction.Amounts[6], GFX.MaxInt32(Auction.Amounts[7], Auction.Amounts[8])))))) > Auction.Amounts[0] then
    begin
 for N := 0 to 100 do begin
  Offer := Auction.Amounts[0] + (Auction.Amounts[0] div 20) * LongInt(Random(20));
  Bidder := Random(7) + 2;
  if Auction.Amounts[Integer(Bidder)] > Offer then begin
   N := 100;
   Auction.Bidder := Integer(Bidder);
   Auction.Amounts[0] := Offer;
   SettleWinningAuctionBid;
  end;
 end;
end else if Auction.Selector = 22 then
 SOUND.ClearActorOwnedMapObjects(Byte(SettlementEvent^.LiquidationOwner));
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00050dde }
procedure BeginAuction(Selector, Amount: LongInt);
var Tables:TAuctionSabotageTablesView absolute SCHIRM.Data1600;
Auction: TAuctionStateView absolute MAP.AuctionStateStorage;
R: TAuctionSabotageCaptionView absolute MAP.SharedTextPointerStorage;
SettlementEvent: PAuctionSettlementEventView absolute MAP.TimedEventTableStorage;
BuildingNames: PAuctionItemBitmapNames absolute MAP.NewsMediaNamesPtr;
begin
BAUEN.InitializeAuctionBidLimits(Amount);
if (Selector = 21) and (SettlementEvent^.ScheduleGateValue = 1) then begin
 ResolveAuctionWithComputerBid;
end else begin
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
Auction.WorkBitmap := Graphics.TBitmap.Create;
Auction.WorkBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktbild.BMP');
Auction.WorkBitmapDC := Auction.WorkBitmap.Canvas.Handle;
Auction.BackgroundCopyDC := TAuktionsform(Auction.Form).AuktionsImage.Canvas.Handle;
WinProcs.BitBlt(Auction.BackgroundCopyDC, 0, 0, 340, 235, Auction.WorkBitmapDC, 0, 0, $00CC0020);
Auction.WorkBitmap.Free;
Auction.WorkBitmap := Graphics.TBitmap.Create;
Auction.WorkBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktleis.BMP');
Auction.WorkBitmapDC := Auction.WorkBitmap.Canvas.Handle;
Auction.BackgroundCopyDC := TAuktionsform(Auction.Form).leiste.Canvas.Handle;
WinProcs.BitBlt(Auction.BackgroundCopyDC, 0, 0, 340, 16, Auction.WorkBitmapDC, 0, 0, $00CC0020);
Auction.WorkBitmap.Free;
GFX.DrawBitmapText(TAuktionsform(Auction.Form).leiste, 10, 0, 1, Tables.AuctionRegions[5].Right -
  Tables.AuctionRegions[5].Left, 0, 1,
  Auction.Texts^[10]);
Auction.WorkBitmap := Graphics.TBitmap.Create;
Auction.WorkBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktfens.BMP');
Auction.WorkBitmapDC := Auction.WorkBitmap.Canvas.Handle;
Auction.BackgroundCopyDC := TAuktionsform(Auction.Form).knopfimage.Canvas.Handle;
WinProcs.BitBlt(Auction.BackgroundCopyDC, 0, 0, 340, 65, Auction.WorkBitmapDC, 0, 0, $00CC0020);
Auction.WorkBitmap.Free;
Auction.AuctionAnimationBitmap := Graphics.TBitmap.Create;
Auction.AuctionAnimationBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktanim.BMP');
Auction.WorkBitmap := Graphics.TBitmap.Create;
Auction.WorkBitmap.LoadFromFile(MAP.BitmapDirectory + BuildingNames^[Integer(Selector)]);
Auction.WorkBitmapDC := Auction.WorkBitmap.Canvas.Handle;
Auction.BackgroundCopyDC := TAuktionsform(Auction.Form).AuktionsImage.Canvas.Handle;
WinProcs.BitBlt(Auction.BackgroundCopyDC, 54, 42, 125, 125, Auction.WorkBitmapDC, 0, 0, $00CC0020);
Auction.WorkBitmap.Free;
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 46, 8, 128, 0, 1, Auction.Texts^[8]);
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 46, 22, 128, 0, 1,
  GFX.FormatScaledInteger(Auction.Amounts[0]) + ' ' +
  R.Currency^);
if DATEN.GameFeatureFlags[3] <> 0 then begin
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 6, 100, 0, 1, Auction.Texts^[0]);
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 17, 100, 0, 1, Auction.Texts^[11]);
Auction.Active := False;
end else begin
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 6, 100, 0, 1,
  GFX.FormatScaledInteger(Auction.Amounts[0] div 20) + ' ' +
  R.Currency^);
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 17, 100, 0, 1, Auction.Texts^[2]);
Auction.Active := True;
end;
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 35, 100, 0, 1, Auction.Texts^[0]);
GFX.DrawBitmapText(TAuktionsform(Auction.Form).knopfimage, 10, 200, 46, 100, 0, 1, Auction.Texts^[1]);
INFOBOXU.HideInfoBox(@MAP.InfoBoxFormPtr^);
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
Auction.Phase := $FF;
SCHIRM.PauseMainAnimationTimer;
DATEN.SaveAndDisableOtherWindows(0);
Auction.PressedRegion := 0;
TAuktionsform(Auction.Form).Timer3.Enabled := True;
Auction.Limit := 0;
Auction.Ticks := 0;
Auction.TickStamp := 0;
end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000515ef }
procedure RaiseAuctionBid(Bidder: Integer);
var ActorMap:TAuctionBidderSeatMap absolute DATEN.EndingFinanceColorState;
Auction: TAuctionStateView absolute MAP.AuctionStateStorage;
Stamp: LongInt;
Y: Integer;
begin
TAuktionsform(Auction.Form).Timer3.Enabled := False;
Auction.BidderSeat := ActorMap.Values[Bidder];
Auction.Phase := 0;
Auction.Amounts[0] := Auction.Amounts[0] div 20 + Auction.Amounts[0];
Auction.Snapshot := Auction.Amounts[0];
Auction.Bidder := Bidder;
DrawAuctionBidPanel(Bidder);
Auction.WorkBitmapDC := Auction.WorkBitmap.Canvas.Handle;
Auction.BackgroundCopyDC := Auction.AuctionBackgroundBitmap.Canvas.Handle;
Auction.AuctionImageDC := TAuktionsform(Auction.Form).AuktionsImage.Canvas.Handle;
Stamp := GetTickCount;
Y := $EB;
while Y > $A7 do begin
 Auction.WorkBitmapDC := Auction.WorkBitmap.Canvas.Handle;
 Auction.BackgroundCopyDC := Auction.AuctionBackgroundBitmap.Canvas.Handle;
 Auction.AuctionImageDC := TAuktionsform(Auction.Form).AuktionsImage.Canvas.Handle;
WinProcs.BitBlt(Auction.AuctionImageDC, Auction.BidderSeat * 40 - 20, $A7, 24, 68, Auction.BackgroundCopyDC,
  Auction.BidderSeat * 40 - 20, $A7, $00CC0020);
WinProcs.BitBlt(Auction.AuctionImageDC, Auction.BidderSeat * 40 - 20, Y, 24, 68, Auction.WorkBitmapDC, 0, 0, $008800C6);
WinProcs.BitBlt(Auction.AuctionImageDC, Auction.BidderSeat * 40 - 20, Y, 24, 68, Auction.WorkBitmapDC,
  Auction.BidderSeat * 24, 0, $00660046);
TAuktionsform(Auction.Form).AuktionsImage.Refresh;
repeat until Stamp + 25 <= LongInt(GetTickCount);
Stamp := GetTickCount;
Y := Y - 4;
end;
Y := $A7;
while Y < $EE do begin
 Auction.WorkBitmapDC := Auction.WorkBitmap.Canvas.Handle;
 Auction.BackgroundCopyDC := Auction.AuctionBackgroundBitmap.Canvas.Handle;
 Auction.AuctionImageDC := TAuktionsform(Auction.Form).AuktionsImage.Canvas.Handle;
WinProcs.BitBlt(Auction.AuctionImageDC, Auction.BidderSeat * 40 - 20, $A7, 24, 68, Auction.BackgroundCopyDC,
  Auction.BidderSeat * 40 - 20, $A7, $00CC0020);
WinProcs.BitBlt(Auction.AuctionImageDC, Auction.BidderSeat * 40 - 20, Y, 24, 68, Auction.WorkBitmapDC, 0, 0, $008800C6);
WinProcs.BitBlt(Auction.AuctionImageDC, Auction.BidderSeat * 40 - 20, Y, 24, 68, Auction.WorkBitmapDC,
  Auction.BidderSeat * 24, 0, $00660046);
TAuktionsform(Auction.Form).AuktionsImage.Refresh;
repeat until Stamp + 25 <= LongInt(GetTickCount);
Stamp := GetTickCount;
Y := Y + 4;
end;
DrawAuctionBidPanel(Bidder);
TAuktionsform(Auction.Form).Timer3.Enabled := True;
end;
{$F+}

{ ADDRESS: MAIN 0x0005190d }
procedure TAuktionsform.Timer1Timer(Sender: TObject);
var Auction:TAuctionSchedulingView absolute MAP.AuctionStateStorage;
begin
 TAuktionsform(Auction.Form).Timer1.Enabled:=False;
 if Timer1.Tag=0 then CloseAuctionWindow;
 SettleWinningAuctionBid;
end;

{ ADDRESS: MAIN 0x00051940 }
procedure TAuktionsform.Timer2Timer(Sender: TObject);
var Auction:TAuctionSchedulingView absolute MAP.AuctionStateStorage;
begin
 if MAP.NewsSpeechOpen=0 then begin
  TAuktionsform(Auction.Form).Timer2.Enabled:=False;
  BeginAuction(LongInt(Auction.Selector),Auction.Amounts[0]);
 end;
end;

{ ADDRESS: MAIN 0x00051973 }
procedure TAuktionsform.Timer3Timer(Sender: TObject);
var Tables:TAuctionSabotageTablesView absolute SCHIRM.Data1600;
Names:TAuctionBidderNames absolute DATEN.TileOwnerNamesFirstBytes;
A:TAuctionStateView absolute MAP.AuctionStateStorage;
  N, Unused: LongInt;
begin
  if A.Active then begin
    Inc(A.Ticks);
    if A.Phase <> $FF then
      if A.Ticks > A.Limit + 10 then begin
        if Random(20) = 1 then begin
          Inc(A.Phase);
          A.TickStamp := GetTickCount;
          case A.Phase of
            1:
{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
($1A);
            2:
{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
($1B);
            3:
{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
($1C);
          end;
          A.StageSpriteAnimating := True;
          DrawAuctionBidPanel(A.Bidder);
          A.Limit := 0;
          A.Ticks := 0;
          if A.Phase = 3 then begin
            A.PanelBitmapDC := A.AuctionPanelBitmap.Canvas.Handle;
            A.TransferBlitDC := TAuktionsform(A.Form).knopfimage.Canvas.Handle;
            BitBlt(A.TransferBlitDC,
              Tables.AuctionRegions[2].Left,
              Tables.AuctionRegions[2].Top,
              $154, $41, A.PanelBitmapDC, 0, 0, SRCCOPY);
            GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, $2E, 10, $80, 1, 1,
              Names[A.Bidder]
              + ' ' + A.Texts^[9]);
            TAuktionsform(A.Form).Timer1.Enabled := True;
          end;
        end;
        if Random(15) = 1 then
          if not A.StageSpriteAnimating then A.SideSpriteAnimating := True;
      end;
    if not TAuktionsform(A.Form).Timer1.Enabled then begin
      N := Random(7) + 2;
      if LongInt(A.Bidder) <> N then
        if A.PressedRegion = 0 then
          if Random(30) = 1 then
            if A.Amounts[Integer(N)] > A.Amounts[0] then
              RaiseAuctionBid(Integer(N));
    end;
    if TAuktionsform(A.Form).AuktionsImage.Visible = True then DrawAuctionAnimationFrame;
  end;
end;

{ ADDRESS: MAIN 0x00051b77 }
procedure TAuktionsform.leisteMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var A: TAuctionStateView absolute MAP.AuctionStateStorage;
DragOrigin:TPoint absolute MAP.WindowDragOffset;
begin
if PointInAuctionRegion(X,Y,6) then begin
 A.PressedRegion := 6;
 A.BlitSourceDC := Graphics.TBitmap(MAP.ShutdownObjects[1]).Canvas.Handle;
 A.TransferBlitDC := TAuktionsform(A.Form).leiste.Canvas.Handle;
 WinProcs.BitBlt(A.TransferBlitDC, 0, 0, 16, 16, A.BlitSourceDC, 0, 0, $00CC0020);
 TAuktionsform(A.Form).leiste.Refresh;
 ResolveAuctionWithComputerBid;
end;
if PointInAuctionRegion(X,Y,5) then begin
 A.PressedRegion := 5;
 GetCursorPos(DragOrigin);
 DragOrigin.X := DragOrigin.X - TAuktionsform(A.Form).Left;
 DragOrigin.Y := DragOrigin.Y - TAuktionsform(A.Form).Top;
 TAuktionsform(A.Form).ClientHeight := 16;
 A.DoubleClickFlag := Byte(ssDouble in Shift);
end;
end;

{ ADDRESS: MAIN 0x00051c4d }
procedure TAuktionsform.leisteMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var A: TAuctionStateView absolute MAP.AuctionStateStorage;
CursorPoint: TPoint absolute MAP.WindowDragCursor;
DragOrigin: TPoint absolute MAP.WindowDragOffset;
begin
if (A.PressedRegion = 5) and (ssLeft in Shift) then begin
 GetCursorPos(CursorPoint);
 TAuktionsform(A.Form).Left := Integer(GFX.MinInt32(
   LongInt(Integer(MAP.DisplayWidth) - TAuktionsform(A.Form).Width),
   GFX.MaxInt32(0, LongInt(CursorPoint.X - DragOrigin.X))));
 TAuktionsform(A.Form).Top := Integer(GFX.MinInt32(
   LongInt(Integer(MAP.DisplayHeight) - TAuktionsform(A.Form).Height),
   GFX.MaxInt32(0, LongInt(CursorPoint.Y - DragOrigin.Y))));
end;
end;

{ ADDRESS: MAIN 0x00051ce0 }
procedure TAuktionsform.leisteMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var Tables:TAuctionSabotageTablesView absolute SCHIRM.Data1600;
A: TAuctionStateView absolute MAP.AuctionStateStorage;
begin
if (A.PressedRegion = 5) and (A.DoubleClickFlag = 0) then TAuktionsform(A.Form).ClientHeight := 316;
if PointInAuctionRegion(X,Y,6) and (A.PressedRegion = 6) and (Timer1.Tag = 0) then CloseAuctionWindow;
A.TitleStripWorkBitmap := Graphics.TBitmap.Create;
A.TitleStripWorkBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktleis.BMP');
A.TransferBlitDC := A.TitleStripWorkBitmap.Canvas.Handle;
A.BackgroundCopyDC := TAuktionsform(A.Form).leiste.Canvas.Handle;
WinProcs.BitBlt(A.BackgroundCopyDC, 0, 0, 340, 16, A.TransferBlitDC, 0, 0, $00CC0020);
A.TitleStripWorkBitmap.Free;
GFX.DrawBitmapText(TAuktionsform(A.Form).leiste, 10, 0, 0, Tables.AuctionRegions[5].Right -
  Tables.AuctionRegions[5].Left, 0, 1,
  A.Texts^[10]);
TAuktionsform(A.Form).leiste.Refresh;
A.PressedRegion := 0;
end;

{ ADDRESS: MAIN 0x00051e23 }
procedure TAuktionsform.knopfimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var Tables:TAuctionSabotageTablesView absolute SCHIRM.Data1600;
A: TAuctionStateView absolute MAP.AuctionStateStorage;
R: TAuctionSabotageCaptionView absolute MAP.SharedTextPointerStorage;
begin
if TAuktionsform(A.Form).Timer1.Enabled then Exit;
if (DATEN.GameFeatureFlags[3] <> 0) and not A.Active then begin
 if PointInAuctionRegion(X,Y,3) then begin
 A.PressedRegion := 3;
A.ButtonStripWorkBitmap := Graphics.TBitmap.Create;
A.ButtonStripWorkBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktknop.BMP');
A.BlitSourceDC := A.ButtonStripWorkBitmap.Canvas.Handle;
A.TransferBlitDC := TAuktionsform(A.Form).knopfimage.Canvas.Handle;
WinProcs.BitBlt(A.TransferBlitDC, Tables.AuctionRegions[3].Left, Tables.AuctionRegions[3].Top, 102, 26,
  A.BlitSourceDC, 0, 0, $00CC0020);
A.ButtonStripWorkBitmap.Free;
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 201, 6, 100, 0, 1, A.Texts^[0]);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 201, 18, 100, 0, 1, A.Texts^[11]);
TAuktionsform(A.Form).knopfimage.Refresh;
end;
end else if PointInAuctionRegion(X,Y,3) then begin
if A.Amounts[0] div 20 + A.Amounts[0] <= A.Amounts[1] then begin
 A.PressedRegion := 3;
A.ButtonStripWorkBitmap := Graphics.TBitmap.Create;
A.ButtonStripWorkBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktknop.BMP');
A.BlitSourceDC := A.ButtonStripWorkBitmap.Canvas.Handle;
A.TransferBlitDC := TAuktionsform(A.Form).knopfimage.Canvas.Handle;
WinProcs.BitBlt(A.TransferBlitDC, Tables.AuctionRegions[3].Left, Tables.AuctionRegions[3].Top, 102, 26,
  A.BlitSourceDC, 0, 0, $00CC0020);
A.ButtonStripWorkBitmap.Free;
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 201, 6, 100, 0, 1,
  GFX.FormatScaledInteger(A.Amounts[0] div 20) + ' ' +
  R.Currency^);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 201, 18, 100, 0, 1, A.Texts^[2]);
TAuktionsform(A.Form).knopfimage.Refresh;
end else GFX.ShowStatusMessage(14);
end;
if PointInAuctionRegion(X,Y,4) then begin
 A.PressedRegion := 4;
A.ButtonStripWorkBitmap := Graphics.TBitmap.Create;
A.ButtonStripWorkBitmap.LoadFromFile(MAP.BitmapDirectory + 'auktknop.BMP');
A.BlitSourceDC := A.ButtonStripWorkBitmap.Canvas.Handle;
A.TransferBlitDC := TAuktionsform(A.Form).knopfimage.Canvas.Handle;
WinProcs.BitBlt(A.TransferBlitDC, Tables.AuctionRegions[4].Left, Tables.AuctionRegions[4].Top, 102, 26,
  A.BlitSourceDC, 0, 0, $00CC0020);
A.ButtonStripWorkBitmap.Free;
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 201, 35, 100, 0, 1, A.Texts^[0]);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 201, 46, 100, 0, 1, A.Texts^[1]);
TAuktionsform(A.Form).knopfimage.Refresh;
ResolveAuctionWithComputerBid;
end;
end;

{ ADDRESS: MAIN 0x00052208 }
procedure TAuktionsform.knopfimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var Tables:TAuctionSabotageTablesView absolute SCHIRM.Data1600;
A: TAuctionStateView absolute MAP.AuctionStateStorage;
R: TAuctionSabotageCaptionView absolute MAP.SharedTextPointerStorage;
begin
if (DATEN.GameFeatureFlags[3] <> 0) and not A.Active then begin
 if PointInAuctionRegion(X,Y,3) and (A.PressedRegion = 3) then begin
 A.Active := True;
A.PanelBitmapDC := A.AuctionPanelBitmap.Canvas.Handle;
A.TransferBlitDC := TAuktionsform(A.Form).knopfimage.Canvas.Handle;
WinProcs.BitBlt(A.TransferBlitDC, Tables.AuctionRegions[2].Left, Tables.AuctionRegions[2].Top, 340, 65, A.PanelBitmapDC, 0, 0,
  $00CC0020);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 46, 8, 128, 0, 1, A.Texts^[8]);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 46, 22, 128, 0, 1, GFX.FormatScaledInteger(A.Amounts[0]) + ' ' +
  R.Currency^);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 200, 6, 100, 0, 1,
  GFX.FormatScaledInteger(A.Amounts[0] div 20) + ' ' +
  R.Currency^);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 200, 17, 100, 0, 1, A.Texts^[2]);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 200, 35, 100, 0, 1, A.Texts^[0]);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 200, 46, 100, 0, 1, A.Texts^[1]);
TAuktionsform(A.Form).knopfimage.Refresh;
 end;
end else if PointInAuctionRegion(X,Y,3) and (A.PressedRegion = 3) then RaiseAuctionBid(1);
if PointInAuctionRegion(X,Y,4) and (A.PressedRegion = 4) and (Timer1.Tag = 0) then CloseAuctionWindow;
A.PressedRegion := 0;
end;

{$I-}
{ ADDRESS: MAIN 0x00052449 }
procedure LoadAuctionTextResources;
var Auction: TAuctionStateView absolute MAP.AuctionStateStorage;
I: ShortInt;
Temp: string;
F: Text;
begin
GetMem(Auction.Texts, $174);
Assign(F, PShortString(@MAP.AuktionTxt)^ + 'auktion.txt');
Reset(F);
for I := 0 to 11 do begin
 ReadLn(F, Temp);
 Auction.Texts^[I] := Temp;
end;
Close(F);
Auction.StageSpriteAnimating := False;
Auction.SideSpriteAnimating := False;
Auction.StageSpriteFrame := 0;
Auction.SideSpriteFrame := 0;
end;
{$I+}

{ ADDRESS: MAIN 0x000524f1 }
procedure FreeAuctionTextResources;
var Auction:TAuctionSchedulingView absolute MAP.AuctionStateStorage;
begin
 FreeMem(Auction.Texts, $174);
end;

{$I-}
{ ADDRESS: MAIN 0x00052506 }
procedure ReadAuctionState(var F: file);
var A: TAuctionStateView absolute MAP.AuctionStateStorage;
begin
BlockRead(F, A.Bidder, 2);
BlockRead(F, A.Amounts[0], 4);
BlockRead(F, A.BidderSeat, 2);
BlockRead(F, A.Selector, 2);
BlockRead(F, A.UnresolvedSavedByte, 1);
BlockRead(F, A.PressedRegion, 1);
BlockRead(F, A.DoubleClickFlag, 1);
BlockRead(F, A.Snapshot, 4);
BlockRead(F, A.Phase, 2);
BlockRead(F, A.Ticks, 4);
BlockRead(F, A.Limit, 4);
end;
{$I+}

{$I-}
{ ADDRESS: MAIN 0x000525f4 }
procedure WriteAuctionState(var F: file);
var A: TAuctionStateView absolute MAP.AuctionStateStorage;
begin
BlockWrite(F, A.Bidder, 2);
BlockWrite(F, A.Amounts[0], 4);
BlockWrite(F, A.BidderSeat, 2);
BlockWrite(F, A.Selector, 2);
BlockWrite(F, A.UnresolvedSavedByte, 1);
BlockWrite(F, A.PressedRegion, 1);
BlockWrite(F, A.DoubleClickFlag, 1);
BlockWrite(F, A.Snapshot, 4);
BlockWrite(F, A.Phase, 2);
BlockWrite(F, A.Ticks, 4);
BlockWrite(F, A.Limit, 4);
end;
{$I+}

{ ADDRESS: MAIN 0x000526e4 }
procedure TAuktionsform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var Tables:TAuctionSabotageTablesView absolute SCHIRM.Data1600;
A: TAuctionStateView absolute MAP.AuctionStateStorage;
R: TAuctionSabotageCaptionView absolute MAP.SharedTextPointerStorage;
begin
if (Shift = []) or (Shift = [ssShift]) then begin
 case Key of
 $1B,$20: begin CloseAuctionWindow; ResolveAuctionWithComputerBid; end;
{$IFNDEF ENGLISH}
 $0D: if (DATEN.GameFeatureFlags[3] <> 0) and not A.Active then begin
  A.Active := True;
A.PanelBitmapDC := A.AuctionPanelBitmap.Canvas.Handle;
A.TransferBlitDC := TAuktionsform(A.Form).knopfimage.Canvas.Handle;
WinProcs.BitBlt(A.TransferBlitDC, Tables.AuctionRegions[2].Left, Tables.AuctionRegions[2].Top, 340, 65, A.PanelBitmapDC, 0, 0,
  $00CC0020);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 46, 8, 128, 0, 1, A.Texts^[8]);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 46, 22, 128, 0, 1, GFX.FormatScaledInteger(A.Amounts[0]) + ' ' +
  R.Currency^);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 200, 6, 100, 0, 1,
  GFX.FormatScaledInteger(A.Amounts[0] div 20) + ' ' +
  R.Currency^);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 200, 17, 100, 0, 1, A.Texts^[2]);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 200, 35, 100, 0, 1, A.Texts^[0]);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 200, 46, 100, 0, 1, A.Texts^[1]);
TAuktionsform(A.Form).knopfimage.Refresh;
 end else RaiseAuctionBid(1);
{$ENDIF}
 end;
end else if (Shift = [ssAlt]) and (Key = $73) then begin
 CloseAuctionWindow; ResolveAuctionWithComputerBid;
end;
end;
end.
