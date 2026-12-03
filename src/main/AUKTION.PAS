unit Auktion;
{ Reconstructed scaffold, holiday.exe code segment 5 (15943 bytes).
  This is form unit for TAuktionsform; the original kept its forms inside the segment's own  unit
  (docs/tree.md).
  Evidence: form TAuktionsform, 6 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

uses WinTypes, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils;

type
  TStrings5 = array[0..11] of string[30];
  PStrings5 = ^TStrings5;
  TState5 = packed record
    Prefix: array[0..5] of Byte;
    Form: Pointer;
    Gap6548: Word;
    Amounts: array[0..0] of LongInt;
    Gap654E: array[0..31] of Byte;
    Selector: Integer;
    Gap6570: array[0..43] of Byte;
    Snapshot: LongInt;
    Gap65A0: array[0..15] of Byte;
    Texts: PStrings5;
  end;
  TStateC5 = packed record
    Form: Pointer;
    B65C4: TBitmap;
    Gap65C8: LongInt;
    B65CC: TBitmap;
    Gap65D0: Word;
    P65D2: Pointer;
  end;
  TState735 = packed record
    Prefix: array[0..7] of Byte;
    P7356, P735A, P735E: Pointer;
  end;
  TBounds5 = packed record
    Left, Top, Right, Bottom: Integer;
  end;
  TBoundsArray5 = array[0..14] of TBounds5;
  TAuctionBounds5 = array[0..6] of TBounds5;
  PAuctionBounds5 = ^TAuctionBounds5;
  PBoundsArray5 = ^TBoundsArray5;

  PString5 = ^string;
  PByte5 = ^Byte;
  TPointValue5 = packed record
    case Byte of
      0: (X,Y:Integer);
      1: (Value:Pointer);
  end;
  TAuctionState5 = packed record
    Prefix: array[0..5] of Byte;
    Form: Pointer;                         {6544}
    Bidder: Integer;                            {6548}
    Amounts: array[0..8] of LongInt;            {654A..656D}
    Selector: Integer;                         {656E}
    B6570, B6574, B6578, B657C, B6580: Graphics.TBitmap;
    H6584, H6586, H6588, H658A, H658C: Word;
    H658E: Word;
    B6590: Graphics.TBitmap;
    H6594: Word;
    W6596: Word;
    B6598, B6599: Byte;
    B659A,Gap659B:Byte;
    Snapshot: LongInt;                         {659C}
    Phase: Integer;                            {65A0}
    Ticks, Limit, TickStamp: LongInt;           {65A2,65A6,65AA}
    Active: Boolean;                           {65AE}
    Gap65AF: Byte;
    Texts: PStrings5;                          {65B0}
    W65B4, W65B6: Word;
    B65B8, B65B9: Boolean;
    B65BA:ShortInt;
    Gap65BB:Byte;
  end;
  TLabels5 = array[0..1] of string[20];
  PLabels5 = ^TLabels5;
  TSaboState5 = packed record
    Form:Pointer;
    B65C4,B65C8,B65CC:Graphics.TBitmap;
    Pressed,Gap65D1:Byte;
    Labels:PLabels5;
  end;
  TR7352 = packed record
    Prefix:array[0..3] of Byte;
    Currency,P7356,P735A,P735E:PString5;
  end;
  TSaboItem5 = packed record
    Name:string[20];
    ImageName:string[12];
    Description,Description2:string;
    Cost:LongInt;
    Values:array[0..5] of Integer;
  end;
  TSaboItems5 = array[0..8] of TSaboItem5;
  PSaboItems5 = ^TSaboItems5;
  TBuildingNames5 = array[0..0] of string[38];
  PBuildingNames5 = ^TBuildingNames5;
  TActorMap5 = packed record
    Prefix:array[0..2] of Byte;
    Values:array[0..8] of Byte;
  end;
  TPlayerNames5 = array[0..8] of string;
  TTableViews5 = packed record
    Prefix:array[0..$53] of Byte;
    R1654:array[0..6] of TBounds5;
    P168C:array[0..6] of TPoint;
    P16A8:array[0..3] of TPoint;
    R16B8:array[0..14] of TBounds5;
    Order1730:array[0..9] of Byte;
    Order173A:array[0..8] of Byte;
  end;
  PRecord6536 = ^TRecord6536;
  TRecord6536 = packed record
    case Byte of
      0:(Prefix200:array[0..$1FF] of Byte;
         L200,L204:LongInt;
         Gap208:array[0..$2B] of Byte;
         W234:Word);
      1:(PrefixW200:array[0..$1FF] of Byte;
         W200,Gap202,W204,W206:Word);
  end;
  TWordPair5 = array[0..1] of Word;
  PWordPair5 = ^TWordPair5;

procedure CloseAuctionWindow;
procedure ScheduleAuction(Selector,Amount:LongInt);
procedure Proc5_190D(A0, A1, A2, A3: Word);
procedure Proc5_1940(A0, A1, A2, A3: Word);
procedure Proc5_1973(A0, A1, A2, A3: Word);
procedure Proc5_1B77(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc5_1C4D(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc5_1CE0(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc5_1E23(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc5_2208(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure LoadAuctionTextResources;
procedure FreeAuctionTextResources;
procedure ReadAuctionState(var F: file);
procedure WriteAuctionState(var F: file);
procedure Proc5_26E4(A0, A1, A2, A3, A4, A5, A6: Word);
var
  Pad3D9E: array[0..17] of Byte;
  W3DB0: Word;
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

uses WinProcs, DATEN, BAUMENU, SCHIRM, ENDE, SABOTAGE, GFX, INFOBOXU, KOMPASS, MONITOR, LADEN,
  GELDMENU, SEG15, ANIM, SOUND, BAUEN, MAP;

{$F-}
{ ADDRESS: MAIN 0x000501d4 }
function PointInAuctionRegion(X,Y:Integer;I:ShortInt):Boolean;
begin
 PointInAuctionRegion:=GFX.PointWithinBounds(X,Y,
 PAuctionBounds5(@SCHIRM.Data1600[$54])^[I].Left,
 PAuctionBounds5(@SCHIRM.Data1600[$54])^[I].Top,
 PAuctionBounds5(@SCHIRM.Data1600[$54])^[I].Right,
 PAuctionBounds5(@SCHIRM.Data1600[$54])^[I].Bottom);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00050221 }
procedure DrawAuctionAnimationFrame;
var Tables:TTableViews5 absolute SCHIRM.Data1600;
A: TAuctionState5 absolute MAP.Pad653E;
begin
A.H6594 := A.B6590.Canvas.Handle;
A.H6588 := TAuktionsform(A.Form).AuktionsImage.Canvas.Handle;
if A.TickStamp + 800 < LongInt(GetTickCount) then
 WinProcs.BitBlt(A.H6588, 240, 77, 20, 18, A.H6594, 0, 0, $00CC0020)
else
 WinProcs.BitBlt(A.H6588, 240, 77, 20, 18, A.H6594, Random(7) * 20, 0, $00CC0020);
if Random(20) = 1 then
 WinProcs.BitBlt(A.H6588, 237, 53, 24, 8, A.H6594, (Random(4) + 1) * 24, 18, $00CC0020)
else
 WinProcs.BitBlt(A.H6588, 237, 53, 24, 8, A.H6594, 0, 18, $00CC0020);
if Random(20) = 1 then
 WinProcs.BitBlt(A.H6588, 234, 37, 32, 15, A.H6594, (Random(4) + 1) * 32, 26, $00CC0020)
else
 WinProcs.BitBlt(A.H6588, 234, 37, 32, 15, A.H6594, 0, 26, $00CC0020);
if A.B65B8 = True then begin
 WinProcs.BitBlt(A.H6588, 194, 124, 54, 34, A.H6594, Tables.P168C[A.W65B4].X, Tables.P168C[A.W65B4].Y, $00CC0020);
 Inc(A.W65B4);
if A.W65B4 = 5 then SOUND.PlaySoundEffect(20);
if A.W65B4 = 7 then begin A.W65B4 := 0; A.B65B8 := False; end;
end else
 WinProcs.BitBlt(A.H6588, 194, 124, 54, 34, A.H6594, Tables.P168C[0].X, Tables.P168C[0].Y, $00CC0020);
if A.B65B9 = True then begin
 WinProcs.BitBlt(A.H6588, 282, 149, 52, 30, A.H6594, Tables.P16A8[A.W65B6].X, Tables.P16A8[A.W65B6].Y, $00CC0020);
 Inc(A.W65B6);
if A.W65B6 = 4 then begin A.W65B6 := 0; A.B65B9 := False; end;
end else
 WinProcs.BitBlt(A.H6588, 282, 149, 52, 30, A.H6594, Tables.P16A8[0].X, Tables.P16A8[0].Y, $00CC0020);
TAuktionsform(A.Form).AuktionsImage.Refresh;
end;
{$F+}

{ ADDRESS: MAIN 0x00050476 }
procedure CloseAuctionWindow;
var A: TAuctionState5 absolute MAP.Pad653E;
begin
TAuktionsform(A.Form).Timer1.Tag := 1;
TAuktionsform(A.Form).Timer3.Enabled := False;
TAuktionsform(A.Form).ClientWidth := 0;
TAuktionsform(A.Form).ClientHeight := 0;
TAuktionsform(A.Form).AuktionsImage.Width := 0;
TAuktionsform(A.Form).AuktionsImage.Height := 0;
TAuktionsform(A.Form).knopfimage.Width := 0;
TAuktionsform(A.Form).knopfimage.Height := 0;
TAuktionsform(A.Form).leiste.Width := 0;
TAuktionsform(A.Form).leiste.Height := 0;
TAuktionsform(A.Form).AuktionsImage.Visible := False;
TAuktionsform(A.Form).leiste.Visible := False;
TAuktionsform(A.Form).knopfimage.Visible := False;
TAuktionsform(A.Form).Visible := False;
TForm(MAP.MainScreenFormPtr).Show;
A.B6574.Free;
A.B6570.Free;
A.B6590.Free;
SCHIRM.ResumeMainAnimationTimer;
DATEN.RestoreWindowEnabledStates;
end;

{$F-}
{ ADDRESS: MAIN 0x000505a3 }
procedure DrawAuctionBidPanel(Bidder: Integer);
var Tables:TTableViews5 absolute SCHIRM.Data1600;
Names:TPlayerNames5 absolute DATEN.Buf0902;
A: TAuctionState5 absolute MAP.Pad653E;
R: TR7352 absolute MAP.Pad734E;
begin
if TAuktionsform(A.Form).Timer1.Enabled then Exit;
A.H658C := A.B657C.Canvas.Handle;
A.H658A := TAuktionsform(A.Form).knopfimage.Canvas.Handle;
WinProcs.BitBlt(A.H658A, Tables.R1654[2].Left, Tables.R1654[2].Top, $154, $41, A.H658C, 0, 0, $00CC0020);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 200, 35, 100, 0, 1, A.Texts^[0]);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 200, 46, 100, 0, 1, A.Texts^[1]);
if (DATEN.Pair0060[3] <> 0) and not A.Active then begin
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 200, 6, 100, 0, 1, A.Texts^[0]);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 200, 17, 100, 0, 1, A.Texts^[11]);
end else begin
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 200, 6, 100, 0, 1,
  GFX.FormatScaledInteger(A.Amounts[0] div 20) + ' ' +
  R.Currency^);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 200, 17, 100, 0, 1, A.Texts^[2]);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 46, 8, 128, 0, 1, A.Texts^[3]);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 46, 20, 128, 0, 1, GFX.FormatScaledInteger(A.Amounts[0]) + ' ' +
  R.Currency^);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 46, 32, 128, 0, 1, A.Texts^[4] + ' ' + Names[Bidder]);
case A.Phase of
1: GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 46, 44, 128, 0, 1, A.Texts^[5]);
2: GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 46, 44, 128, 0, 1, A.Texts^[6]);
3: GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 46, 44, 128, 0, 1, A.Texts^[7]);
end;
end;
TAuktionsform(A.Form).knopfimage.Refresh;
end;
{$F+}

{ ADDRESS: MAIN 0x000508ac }
procedure ScheduleAuction(Selector,Amount:LongInt);
var S5:TState5 absolute MAP.Pad653E;
 Unused:Word;
begin
 S5.Amounts[0]:=Amount;
 S5.Snapshot:=S5.Amounts[0];
 S5.Selector:=Integer(Selector);
 TAuktionsform(S5.Form).Timer2.Enabled:=True;
end;

{$F-}
{ ADDRESS: MAIN 0x000508e7 }
procedure SettleWinningAuctionBid;
var A: TAuctionState5 absolute MAP.Pad653E;
DateValue: LongInt;
Long5530:LongInt absolute MAP.ViewportOriginX;
Record6536: PRecord6536 absolute MAP.Pad6536;
begin
SEG15.AdjustActorBalance(-A.Amounts[0],Byte(A.Bidder));
if A.Bidder = 1 then begin
 GELDMENU.AddFinanceAccountValue($67,-A.Amounts[0],@GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
 GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
end;
DateValue := Long5530;
case A.Selector of
7: begin
 MONITOR.QueueNewsMessage(37,A.Bidder,0,A.Amounts[0],0,
  DateValue,False);
SOUND.DispatchBuildingChoiceForActor(113, Byte(A.Bidder));
end;
85: begin
 MONITOR.QueueNewsMessage(86,A.Bidder,0,A.Amounts[0],0,
  DateValue,False);
SOUND.DispatchBuildingChoiceForActor(121, Byte(A.Bidder));
end;
10: begin
 MONITOR.QueueNewsMessage(11,A.Bidder,0,A.Amounts[0],0,
  DateValue,False);
SOUND.DispatchBuildingChoiceForActor(30, Byte(A.Bidder));
end;
1: begin
 MONITOR.QueueNewsMessage(2,A.Bidder,0,A.Amounts[0],0,
  DateValue,False);
SOUND.DispatchBuildingChoiceForActor(29, Byte(A.Bidder));
end;
6: begin
 MONITOR.QueueNewsMessage(39,A.Bidder,0,A.Amounts[0],0,
  DateValue,False);
end;
8: begin
 MONITOR.QueueNewsMessage(40,A.Bidder,0,A.Amounts[0],0,
  DateValue,False);
SOUND.DispatchBuildingChoiceForActor(111, Byte(A.Bidder));
end;
13: begin
 MONITOR.QueueNewsMessage(14,A.Bidder,0,A.Amounts[0],0,
  DateValue,False);
SOUND.DispatchBuildingChoiceForActor(60, Byte(A.Bidder));
end;
16: begin
 MONITOR.QueueNewsMessage(17,A.Bidder,0,A.Amounts[0],0,
  DateValue,False);
SOUND.DispatchBuildingChoiceForActor(35, Byte(A.Bidder));
end;
21: begin
 MONITOR.QueueNewsMessage(41,Record6536^.W200,A.Bidder,A.Amounts[0],0,
  Record6536^.L204,True);
 SOUND.SetBuildingFootprintOwner(Record6536^.L204,Byte(A.Bidder));
 SEG15.AdjustActorBalance(A.Amounts[0],Byte(Record6536^.W200));
end;
22: begin
 MONITOR.QueueNewsMessage(42,Record6536^.W234,A.Bidder,A.Amounts[0],0,
  DateValue,False);
 SOUND.ReplaceActorOwnershipGridValue(Byte(Record6536^.W234),Byte(A.Bidder));
end;
60: begin
 MONITOR.QueueNewsMessage(61,A.Bidder,0,A.Amounts[0],0,
  DateValue,False);
SOUND.DispatchBuildingChoiceForActor(110, Byte(A.Bidder));
end;
51: begin
 MONITOR.QueueNewsMessage(52,A.Bidder,0,A.Amounts[0],0,
  DateValue,False);
SOUND.DispatchBuildingChoiceForActor(108, Byte(A.Bidder));
end;
19: begin
 MONITOR.QueueNewsMessage(20,A.Bidder,0,A.Amounts[0],0,
  DateValue,False);
SOUND.DispatchBuildingChoiceForActor(37, Byte(A.Bidder));
end;
57: begin
 MONITOR.QueueNewsMessage(58,A.Bidder,0,A.Amounts[0],0,
  DateValue,False);
SOUND.DispatchBuildingChoiceForActor(126, Byte(A.Bidder));
end;
54: begin
 MONITOR.QueueNewsMessage(55,A.Bidder,0,A.Amounts[0],0,
  DateValue,False);
SOUND.DispatchBuildingChoiceForActor(125, Byte(A.Bidder));
end;
end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00050c82 }
procedure ResolveAuctionWithComputerBid;
var A: TAuctionState5 absolute MAP.Pad653E;
Record6536: PRecord6536 absolute MAP.Pad6536;
N: Integer;
Offer,Bidder: LongInt;
begin
if GFX.MaxInt32(A.Amounts[2], GFX.MaxInt32(A.Amounts[3], GFX.MaxInt32(A.Amounts[4],
  GFX.MaxInt32(A.Amounts[5],
  GFX.MaxInt32(A.Amounts[6], GFX.MaxInt32(A.Amounts[7], A.Amounts[8])))))) > A.Amounts[0] then begin
 for N := 0 to 100 do begin
  Offer := A.Amounts[0] + (A.Amounts[0] div 20) * LongInt(Random(20));
  Bidder := Random(7) + 2;
  if A.Amounts[Integer(Bidder)] > Offer then begin
   N := 100;
   A.Bidder := Integer(Bidder);
   A.Amounts[0] := Offer;
   SettleWinningAuctionBid;
  end;
 end;
end else if A.Selector = 22 then
 SOUND.ClearActorOwnedMapObjects(Byte(Record6536^.W234));
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00050dde }
procedure BeginAuction(Selector, Amount: LongInt);
var Tables:TTableViews5 absolute SCHIRM.Data1600;
A: TAuctionState5 absolute MAP.Pad653E;
R: TR7352 absolute MAP.Pad734E;
Record6536: PRecord6536 absolute MAP.Pad6536;
BuildingNames: PBuildingNames5 absolute MAP.G6630;
begin
BAUEN.InitializeAuctionBidLimits(Amount);
if (Selector = 21) and (Record6536^.L200 = 1) then begin
 ResolveAuctionWithComputerBid;
end else begin
TAuktionsform(A.Form).Timer1.Tag := 0;
TAuktionsform(A.Form).Top := (Integer(MAP.W54FE) - 235) div 2;
TAuktionsform(A.Form).Left := (Integer(MAP.W54FC) - 340) div 2;
TAuktionsform(A.Form).ClientWidth := 340;
TAuktionsform(A.Form).ClientHeight := 316;
TAuktionsform(A.Form).AuktionsImage.Top := 16;
TAuktionsform(A.Form).AuktionsImage.Left := 0;
TAuktionsform(A.Form).knopfimage.Top := 251;
TAuktionsform(A.Form).knopfimage.Left := 0;
TAuktionsform(A.Form).leiste.Top := 0;
TAuktionsform(A.Form).leiste.Left := 0;
TAuktionsform(A.Form).AuktionsImage.Width := 340;
TAuktionsform(A.Form).AuktionsImage.Height := 235;
TAuktionsform(A.Form).knopfimage.Width := 340;
TAuktionsform(A.Form).knopfimage.Height := 65;
TAuktionsform(A.Form).leiste.Width := 340;
TAuktionsform(A.Form).leiste.Height := 16;
A.B6570 := Graphics.TBitmap.Create;
A.B6570.LoadFromFile(PString5(@MAP.G4F98)^ + 'auktbild.BMP');
A.H6584 := A.B6570.Canvas.Handle;
A.H6586 := TAuktionsform(A.Form).AuktionsImage.Canvas.Handle;
WinProcs.BitBlt(A.H6586, 0, 0, 340, 235, A.H6584, 0, 0, $00CC0020);
A.B6570.Free;
A.B6570 := Graphics.TBitmap.Create;
A.B6570.LoadFromFile(PString5(@MAP.G4F98)^ + 'auktleis.BMP');
A.H6584 := A.B6570.Canvas.Handle;
A.H6586 := TAuktionsform(A.Form).leiste.Canvas.Handle;
WinProcs.BitBlt(A.H6586, 0, 0, 340, 16, A.H6584, 0, 0, $00CC0020);
A.B6570.Free;
GFX.DrawBitmapText(TAuktionsform(A.Form).leiste, 10, 0, 1, Tables.R1654[5].Right - Tables.R1654[5].Left, 0, 1,
  A.Texts^[10]);
A.B6570 := Graphics.TBitmap.Create;
A.B6570.LoadFromFile(PString5(@MAP.G4F98)^ + 'auktfens.BMP');
A.H6584 := A.B6570.Canvas.Handle;
A.H6586 := TAuktionsform(A.Form).knopfimage.Canvas.Handle;
WinProcs.BitBlt(A.H6586, 0, 0, 340, 65, A.H6584, 0, 0, $00CC0020);
A.B6570.Free;
A.B6590 := Graphics.TBitmap.Create;
A.B6590.LoadFromFile(PString5(@MAP.G4F98)^ + 'auktanim.BMP');
A.B6570 := Graphics.TBitmap.Create;
A.B6570.LoadFromFile(PString5(@MAP.G4F98)^ + BuildingNames^[Integer(Selector)]);
A.H6584 := A.B6570.Canvas.Handle;
A.H6586 := TAuktionsform(A.Form).AuktionsImage.Canvas.Handle;
WinProcs.BitBlt(A.H6586, 54, 42, 125, 125, A.H6584, 0, 0, $00CC0020);
A.B6570.Free;
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 46, 8, 128, 0, 1, A.Texts^[8]);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 46, 22, 128, 0, 1, GFX.FormatScaledInteger(A.Amounts[0]) + ' ' +
  R.Currency^);
if DATEN.Pair0060[3] <> 0 then begin
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 200, 6, 100, 0, 1, A.Texts^[0]);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 200, 17, 100, 0, 1, A.Texts^[11]);
A.Active := False;
end else begin
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 200, 6, 100, 0, 1,
  GFX.FormatScaledInteger(A.Amounts[0] div 20) + ' ' +
  R.Currency^);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 200, 17, 100, 0, 1, A.Texts^[2]);
A.Active := True;
end;
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 200, 35, 100, 0, 1, A.Texts^[0]);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 200, 46, 100, 0, 1, A.Texts^[1]);
INFOBOXU.HideInfoBox(@MAP.InfoBoxFormPtr^);
MONITOR.CloseNewsMonitor;
TAuktionsform(A.Form).AuktionsImage.Enabled := True;
TAuktionsform(A.Form).knopfimage.Enabled := True;
TAuktionsform(A.Form).leiste.Enabled := True;
TAuktionsform(A.Form).Enabled := True;
TAuktionsform(A.Form).AuktionsImage.Visible := True;
TAuktionsform(A.Form).knopfimage.Visible := True;
TAuktionsform(A.Form).leiste.Visible := True;
TAuktionsform(A.Form).Visible := True;
TAuktionsform(A.Form).Show;
TAuktionsform(A.Form).AuktionsImage.Refresh;
TAuktionsform(A.Form).knopfimage.Refresh;
TAuktionsform(A.Form).leiste.Refresh;
A.B6574 := Graphics.TBitmap.Create;
A.B6574.LoadFromFile(PString5(@MAP.G4F98)^ + 'auktbild.BMP');
A.H6586 := A.B6574.Canvas.Handle;
A.B6570 := Graphics.TBitmap.Create;
A.B6570.LoadFromFile(PString5(@MAP.G4F98)^ + 'aukthand.BMP');
A.H6584 := A.B6570.Canvas.Handle;
A.B657C := Graphics.TBitmap.Create;
A.B657C.LoadFromFile(PString5(@MAP.G4F98)^ + 'auktfens.BMP');
A.W6596 := 1;
A.Bidder := 0;
A.Phase := $FF;
SCHIRM.PauseMainAnimationTimer;
DATEN.SaveAndDisableOtherWindows(0);
A.B6599 := 0;
TAuktionsform(A.Form).Timer3.Enabled := True;
A.Limit := 0;
A.Ticks := 0;
A.TickStamp := 0;
end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x000515ef }
procedure RaiseAuctionBid(Bidder: Integer);
var ActorMap:TActorMap5 absolute DATEN.Pair0070;
A: TAuctionState5 absolute MAP.Pad653E;
Stamp: LongInt;
Y: Integer;
begin
TAuktionsform(A.Form).Timer3.Enabled := False;
A.W6596 := ActorMap.Values[Bidder];
A.Phase := 0;
A.Amounts[0] := A.Amounts[0] div 20 + A.Amounts[0];
A.Snapshot := A.Amounts[0];
A.Bidder := Bidder;
DrawAuctionBidPanel(Bidder);
A.H6584 := A.B6570.Canvas.Handle;
A.H6586 := A.B6574.Canvas.Handle;
A.H6588 := TAuktionsform(A.Form).AuktionsImage.Canvas.Handle;
Stamp := GetTickCount;
Y := $EB;
while Y > $A7 do begin
 A.H6584 := A.B6570.Canvas.Handle;
 A.H6586 := A.B6574.Canvas.Handle;
 A.H6588 := TAuktionsform(A.Form).AuktionsImage.Canvas.Handle;
WinProcs.BitBlt(A.H6588, A.W6596 * 40 - 20, $A7, 24, 68, A.H6586, A.W6596 * 40 - 20, $A7, $00CC0020);
WinProcs.BitBlt(A.H6588, A.W6596 * 40 - 20, Y, 24, 68, A.H6584, 0, 0, $008800C6);
WinProcs.BitBlt(A.H6588, A.W6596 * 40 - 20, Y, 24, 68, A.H6584, A.W6596 * 24, 0, $00660046);
TAuktionsform(A.Form).AuktionsImage.Refresh;
repeat until Stamp + 25 <= LongInt(GetTickCount);
Stamp := GetTickCount;
Y := Y - 4;
end;
Y := $A7;
while Y < $EE do begin
 A.H6584 := A.B6570.Canvas.Handle;
 A.H6586 := A.B6574.Canvas.Handle;
 A.H6588 := TAuktionsform(A.Form).AuktionsImage.Canvas.Handle;
WinProcs.BitBlt(A.H6588, A.W6596 * 40 - 20, $A7, 24, 68, A.H6586, A.W6596 * 40 - 20, $A7, $00CC0020);
WinProcs.BitBlt(A.H6588, A.W6596 * 40 - 20, Y, 24, 68, A.H6584, 0, 0, $008800C6);
WinProcs.BitBlt(A.H6588, A.W6596 * 40 - 20, Y, 24, 68, A.H6584, A.W6596 * 24, 0, $00660046);
TAuktionsform(A.Form).AuktionsImage.Refresh;
repeat until Stamp + 25 <= LongInt(GetTickCount);
Stamp := GetTickCount;
Y := Y + 4;
end;
DrawAuctionBidPanel(Bidder);
TAuktionsform(A.Form).Timer3.Enabled := True;
end;
{$F+}

procedure Proc5_190D;
begin
end;

{ ADDRESS: MAIN 0x0005190d }
procedure TAuktionsform.Timer1Timer(Sender: TObject);
var S5:TState5 absolute MAP.Pad653E;
begin
 TAuktionsform(S5.Form).Timer1.Enabled:=False;
 if Timer1.Tag=0 then CloseAuctionWindow;
 SettleWinningAuctionBid;
end;

procedure Proc5_1940;
begin
end;

{ ADDRESS: MAIN 0x00051940 }
procedure TAuktionsform.Timer2Timer(Sender: TObject);
var S5:TState5 absolute MAP.Pad653E;
begin
 if MAP.B662D=0 then begin
  TAuktionsform(S5.Form).Timer2.Enabled:=False;
  BeginAuction(LongInt(S5.Selector),S5.Amounts[0]);
 end;
end;

procedure Proc5_1973;
begin
end;

{ ADDRESS: MAIN 0x00051973 }
procedure TAuktionsform.Timer3Timer(Sender: TObject);
var Tables:TTableViews5 absolute SCHIRM.Data1600;
Names:TPlayerNames5 absolute DATEN.Buf0902;
A:TAuctionState5 absolute MAP.Pad653E;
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
            1: SOUND.PlaySoundEffect($1A);
            2: SOUND.PlaySoundEffect($1B);
            3: SOUND.PlaySoundEffect($1C);
          end;
          A.B65B8 := True;
          DrawAuctionBidPanel(A.Bidder);
          A.Limit := 0;
          A.Ticks := 0;
          if A.Phase = 3 then begin
            A.H658C := A.B657C.Canvas.Handle;
            A.H658A := TAuktionsform(A.Form).knopfimage.Canvas.Handle;
            BitBlt(A.H658A,
              Tables.R1654[2].Left,
              Tables.R1654[2].Top,
              $154, $41, A.H658C, 0, 0, SRCCOPY);
            GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, $2E, 10, $80, 1, 1,
              Names[A.Bidder]
              + ' ' + A.Texts^[9]);
            TAuktionsform(A.Form).Timer1.Enabled := True;
          end;
        end;
        if Random(15) = 1 then
          if not A.B65B8 then A.B65B9 := True;
      end;
    if not TAuktionsform(A.Form).Timer1.Enabled then begin
      N := Random(7) + 2;
      if LongInt(A.Bidder) <> N then
        if A.B6599 = 0 then
          if Random(30) = 1 then
            if A.Amounts[Integer(N)] > A.Amounts[0] then
              RaiseAuctionBid(Integer(N));
    end;
    if TAuktionsform(A.Form).AuktionsImage.Visible = True then DrawAuctionAnimationFrame;
  end;
end;

procedure Proc5_1B77;
begin
end;

{ ADDRESS: MAIN 0x00051b77 }
procedure TAuktionsform.leisteMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var A: TAuctionState5 absolute MAP.Pad653E;
DragOrigin:TPoint absolute MAP.P6046;
begin
if PointInAuctionRegion(X,Y,6) then begin
 A.B6599 := 6;
 A.H658E := Graphics.TBitmap(MAP.ShutdownObjects[1]).Canvas.Handle;
 A.H658A := TAuktionsform(A.Form).leiste.Canvas.Handle;
 WinProcs.BitBlt(A.H658A, 0, 0, 16, 16, A.H658E, 0, 0, $00CC0020);
 TAuktionsform(A.Form).leiste.Refresh;
 ResolveAuctionWithComputerBid;
end;
if PointInAuctionRegion(X,Y,5) then begin
 A.B6599 := 5;
 GetCursorPos(DragOrigin);
 DragOrigin.X := DragOrigin.X - TAuktionsform(A.Form).Left;
 DragOrigin.Y := DragOrigin.Y - TAuktionsform(A.Form).Top;
 TAuktionsform(A.Form).ClientHeight := 16;
 A.B659A := Byte(ssDouble in Shift);
end;
end;

procedure Proc5_1C4D;
begin
end;

{ ADDRESS: MAIN 0x00051c4d }
procedure TAuktionsform.leisteMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var A: TAuctionState5 absolute MAP.Pad653E;
CursorPoint: TPoint absolute MAP.P6042;
DragOrigin: TPoint absolute MAP.P6046;
begin
if (A.B6599 = 5) and (ssLeft in Shift) then begin
 GetCursorPos(CursorPoint);
 TAuktionsform(A.Form).Left := Integer(GFX.MinInt32(
   LongInt(Integer(MAP.W54FC) - TAuktionsform(A.Form).Width),
   GFX.MaxInt32(0, LongInt(CursorPoint.X - DragOrigin.X))));
 TAuktionsform(A.Form).Top := Integer(GFX.MinInt32(
   LongInt(Integer(MAP.W54FE) - TAuktionsform(A.Form).Height),
   GFX.MaxInt32(0, LongInt(CursorPoint.Y - DragOrigin.Y))));
end;
end;

procedure Proc5_1CE0;
begin
end;

{ ADDRESS: MAIN 0x00051ce0 }
procedure TAuktionsform.leisteMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var Tables:TTableViews5 absolute SCHIRM.Data1600;
A: TAuctionState5 absolute MAP.Pad653E;
begin
if (A.B6599 = 5) and (A.B659A = 0) then TAuktionsform(A.Form).ClientHeight := 316;
if PointInAuctionRegion(X,Y,6) and (A.B6599 = 6) and (Timer1.Tag = 0) then CloseAuctionWindow;
A.B6578 := Graphics.TBitmap.Create;
A.B6578.LoadFromFile(PString5(@MAP.G4F98)^ + 'auktleis.BMP');
A.H658A := A.B6578.Canvas.Handle;
A.H6586 := TAuktionsform(A.Form).leiste.Canvas.Handle;
WinProcs.BitBlt(A.H6586, 0, 0, 340, 16, A.H658A, 0, 0, $00CC0020);
A.B6578.Free;
GFX.DrawBitmapText(TAuktionsform(A.Form).leiste, 10, 0, 0, Tables.R1654[5].Right - Tables.R1654[5].Left, 0, 1,
  A.Texts^[10]);
TAuktionsform(A.Form).leiste.Refresh;
A.B6599 := 0;
end;

procedure Proc5_1E23;
begin
end;

{ ADDRESS: MAIN 0x00051e23 }
procedure TAuktionsform.knopfimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var Tables:TTableViews5 absolute SCHIRM.Data1600;
A: TAuctionState5 absolute MAP.Pad653E;
R: TR7352 absolute MAP.Pad734E;
begin
if TAuktionsform(A.Form).Timer1.Enabled then Exit;
if (DATEN.Pair0060[3] <> 0) and not A.Active then begin
 if PointInAuctionRegion(X,Y,3) then begin
 A.B6599 := 3;
A.B6580 := Graphics.TBitmap.Create;
A.B6580.LoadFromFile(PString5(@MAP.G4F98)^ + 'auktknop.BMP');
A.H658E := A.B6580.Canvas.Handle;
A.H658A := TAuktionsform(A.Form).knopfimage.Canvas.Handle;
WinProcs.BitBlt(A.H658A, Tables.R1654[3].Left, Tables.R1654[3].Top, 102, 26, A.H658E, 0, 0, $00CC0020);
A.B6580.Free;
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 201, 6, 100, 0, 1, A.Texts^[0]);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 201, 18, 100, 0, 1, A.Texts^[11]);
TAuktionsform(A.Form).knopfimage.Refresh;
end;
end else if PointInAuctionRegion(X,Y,3) then begin
if A.Amounts[0] div 20 + A.Amounts[0] <= A.Amounts[1] then begin
 A.B6599 := 3;
A.B6580 := Graphics.TBitmap.Create;
A.B6580.LoadFromFile(PString5(@MAP.G4F98)^ + 'auktknop.BMP');
A.H658E := A.B6580.Canvas.Handle;
A.H658A := TAuktionsform(A.Form).knopfimage.Canvas.Handle;
WinProcs.BitBlt(A.H658A, Tables.R1654[3].Left, Tables.R1654[3].Top, 102, 26, A.H658E, 0, 0, $00CC0020);
A.B6580.Free;
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 201, 6, 100, 0, 1,
  GFX.FormatScaledInteger(A.Amounts[0] div 20) + ' ' +
  R.Currency^);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 201, 18, 100, 0, 1, A.Texts^[2]);
TAuktionsform(A.Form).knopfimage.Refresh;
end else GFX.ShowStatusMessage(14);
end;
if PointInAuctionRegion(X,Y,4) then begin
 A.B6599 := 4;
A.B6580 := Graphics.TBitmap.Create;
A.B6580.LoadFromFile(PString5(@MAP.G4F98)^ + 'auktknop.BMP');
A.H658E := A.B6580.Canvas.Handle;
A.H658A := TAuktionsform(A.Form).knopfimage.Canvas.Handle;
WinProcs.BitBlt(A.H658A, Tables.R1654[4].Left, Tables.R1654[4].Top, 102, 26, A.H658E, 0, 0, $00CC0020);
A.B6580.Free;
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 201, 35, 100, 0, 1, A.Texts^[0]);
GFX.DrawBitmapText(TAuktionsform(A.Form).knopfimage, 10, 201, 46, 100, 0, 1, A.Texts^[1]);
TAuktionsform(A.Form).knopfimage.Refresh;
ResolveAuctionWithComputerBid;
end;
end;

procedure Proc5_2208;
begin
end;

{ ADDRESS: MAIN 0x00052208 }
procedure TAuktionsform.knopfimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var Tables:TTableViews5 absolute SCHIRM.Data1600;
A: TAuctionState5 absolute MAP.Pad653E;
R: TR7352 absolute MAP.Pad734E;
begin
if (DATEN.Pair0060[3] <> 0) and not A.Active then begin
 if PointInAuctionRegion(X,Y,3) and (A.B6599 = 3) then begin
 A.Active := True;
A.H658C := A.B657C.Canvas.Handle;
A.H658A := TAuktionsform(A.Form).knopfimage.Canvas.Handle;
WinProcs.BitBlt(A.H658A, Tables.R1654[2].Left, Tables.R1654[2].Top, 340, 65, A.H658C, 0, 0, $00CC0020);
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
end else if PointInAuctionRegion(X,Y,3) and (A.B6599 = 3) then RaiseAuctionBid(1);
if PointInAuctionRegion(X,Y,4) and (A.B6599 = 4) and (Timer1.Tag = 0) then CloseAuctionWindow;
A.B6599 := 0;
end;

{$I-}
{ ADDRESS: MAIN 0x00052449 }
procedure LoadAuctionTextResources;
var A: TAuctionState5 absolute MAP.Pad653E;
I: ShortInt;
Temp: string;
F: Text;
begin
GetMem(A.Texts, $174);
Assign(F, PString5(@MAP.AuktionTxt)^ + 'auktion.txt');
Reset(F);
for I := 0 to 11 do begin
 ReadLn(F, Temp);
 A.Texts^[I] := Temp;
end;
Close(F);
A.B65B8 := False;
A.B65B9 := False;
A.W65B4 := 0;
A.W65B6 := 0;
end;
{$I+}

{ ADDRESS: MAIN 0x000524f1 }
procedure FreeAuctionTextResources;
var S5:TState5 absolute MAP.Pad653E;
begin
 FreeMem(S5.Texts, $174);
end;

{$I-}
{ ADDRESS: MAIN 0x00052506 }
procedure ReadAuctionState(var F: file);
var A: TAuctionState5 absolute MAP.Pad653E;
begin
BlockRead(F, A.Bidder, 2);
BlockRead(F, A.Amounts[0], 4);
BlockRead(F, A.W6596, 2);
BlockRead(F, A.Selector, 2);
BlockRead(F, A.B6598, 1);
BlockRead(F, A.B6599, 1);
BlockRead(F, A.B659A, 1);
BlockRead(F, A.Snapshot, 4);
BlockRead(F, A.Phase, 2);
BlockRead(F, A.Ticks, 4);
BlockRead(F, A.Limit, 4);
end;
{$I+}

{$I-}
{ ADDRESS: MAIN 0x000525f4 }
procedure WriteAuctionState(var F: file);
var A: TAuctionState5 absolute MAP.Pad653E;
begin
BlockWrite(F, A.Bidder, 2);
BlockWrite(F, A.Amounts[0], 4);
BlockWrite(F, A.W6596, 2);
BlockWrite(F, A.Selector, 2);
BlockWrite(F, A.B6598, 1);
BlockWrite(F, A.B6599, 1);
BlockWrite(F, A.B659A, 1);
BlockWrite(F, A.Snapshot, 4);
BlockWrite(F, A.Phase, 2);
BlockWrite(F, A.Ticks, 4);
BlockWrite(F, A.Limit, 4);
end;
{$I+}

procedure Proc5_26E4;
begin
end;

{ ADDRESS: MAIN 0x000526e4 }
procedure TAuktionsform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var Tables:TTableViews5 absolute SCHIRM.Data1600;
A: TAuctionState5 absolute MAP.Pad653E;
R: TR7352 absolute MAP.Pad734E;
begin
if (Shift = []) or (Shift = [ssShift]) then begin
 case Key of
 $1B,$20: begin CloseAuctionWindow; ResolveAuctionWithComputerBid; end;
 $0D: if (DATEN.Pair0060[3] <> 0) and not A.Active then begin
  A.Active := True;
A.H658C := A.B657C.Canvas.Handle;
A.H658A := TAuktionsform(A.Form).knopfimage.Canvas.Handle;
WinProcs.BitBlt(A.H658A, Tables.R1654[2].Left, Tables.R1654[2].Top, 340, 65, A.H658C, 0, 0, $00CC0020);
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
 end;
end else if (Shift = [ssAlt]) and (Key = $73) then begin
 CloseAuctionWindow; ResolveAuctionWithComputerBid;
end;
end;
{ Synthetic CallersInit5 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  native startup is HOLIDAY.DPR module guard/CreateForm/Run.
  Dummy nil arguments must never run. }
end.
