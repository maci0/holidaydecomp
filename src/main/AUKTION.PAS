unit AUKTION;
{ Reconstructed scaffold, holiday.exe code segment 5 (15943 bytes).
  This is unit holding TAuktionsform, TSabowin; the original kept its forms inside the segment's
  own  unit (docs/tree.md).
  Evidence: form TAuktionsform (6 components), form TSabowin (1 components).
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

procedure Proc5_0476;
procedure Proc5_08AC(Selector,Amount:LongInt);
procedure Proc5_190D(A0, A1, A2, A3: Word);
procedure Proc5_1940(A0, A1, A2, A3: Word);
procedure Proc5_1973(A0, A1, A2, A3: Word);
procedure Proc5_1B77(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc5_1C4D(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc5_1CE0(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc5_1E23(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc5_2208(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc5_2449;
procedure Proc5_24F1;
procedure Proc5_2506(var F: file);
procedure Proc5_25F4(var F: file);
procedure Proc5_26E4(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc5_2B24(A0, A1, A2, A3, A4: Word);
procedure Proc5_2B9F(A0, A1, A2, A3, A4: Word);
procedure Proc5_2C18(A0, A1, A2: Word);
procedure Proc5_2C62(A0, A1, A2: Word);
procedure Proc5_2D67(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc5_2ECC(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc5_2F4E(A0, A1, A2, A3, A4, A5, A6, A7: Word);
procedure Proc5_3079(A0, A1: Word);
procedure Proc5_33D0(A0, A1, A2: Word);
procedure Proc5_34A2(A0, A1, A2, A3: Word);
procedure Proc5_35EE(A0, A1, A2, A3: Word);
procedure Proc5_361F;
procedure Proc5_38F8;
procedure Proc5_394C(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc5_3DD0;
procedure Proc5_3E3A(A0, A1: Word);
procedure Proc5_3E41(A0, A1: Word);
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
  TSabowin = class(TForm)
    Saboimage: TImage;
  published
    procedure FormShow(Sender: TObject);
    procedure FormHide(Sender: TObject);
    procedure SaboimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure SaboimageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure SaboimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure Schreibaufpressedbutton(I: ShortInt; S: string);
    procedure Schreibaufunpressedbutton(I: ShortInt; S: string);
    procedure Malbuttonunpressed(I: ShortInt);
    procedure ErneuerFenster(I: ShortInt);
    procedure Malbuttonpressed(I: ShortInt);
    procedure Textefestlegen;
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

implementation

uses DATEN, BAUFEN, DATWIN, GFX, KOMPASS, HAUS, GELD, SEG15, ANIM, SOUND, BAUEN, MAP, DATAVAL,
  WinProcs;

{$F-}
{ ADDRESS: MAIN 0x000501d4 }
function Proc5_01D4(X,Y:Integer;I:ShortInt):Boolean;
begin
 Proc5_01D4:=GFX.Proc6_1517(X,Y,
 PAuctionBounds5(@DATAVAL.Data1600[$54])^[I].Left,
 PAuctionBounds5(@DATAVAL.Data1600[$54])^[I].Top,
 PAuctionBounds5(@DATAVAL.Data1600[$54])^[I].Right,
 PAuctionBounds5(@DATAVAL.Data1600[$54])^[I].Bottom);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00050221 }
procedure Proc5_0221;
var Tables:TTableViews5 absolute DATAVAL.Data1600;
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
if A.W65B4 = 5 then SOUND.Proc20_30B6(20);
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
procedure Proc5_0476;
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
TForm(MAP.P6532).Show;
A.B6574.Free;
A.B6570.Free;
A.B6590.Free;
DATWIN.Proc4_24B7;
DATEN.Proc2_29CC;
end;

{$F-}
{ ADDRESS: MAIN 0x000505a3 }
procedure Proc5_05A3(Bidder: Integer);
var Tables:TTableViews5 absolute DATAVAL.Data1600;
Names:TPlayerNames5 absolute DATAVAL.Buf0902;
A: TAuctionState5 absolute MAP.Pad653E;
R: TR7352 absolute MAP.Pad734E;
begin
if TAuktionsform(A.Form).Timer1.Enabled then Exit;
A.H658C := A.B657C.Canvas.Handle;
A.H658A := TAuktionsform(A.Form).knopfimage.Canvas.Handle;
WinProcs.BitBlt(A.H658A, Tables.R1654[2].Left, Tables.R1654[2].Top, $154, $41, A.H658C, 0, 0, $00CC0020);
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 200, 35, 100, 0, 1, A.Texts^[0]);
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 200, 46, 100, 0, 1, A.Texts^[1]);
if (DATAVAL.Pair0060[3] <> 0) and not A.Active then begin
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 200, 6, 100, 0, 1, A.Texts^[0]);
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 200, 17, 100, 0, 1, A.Texts^[11]);
end else begin
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 200, 6, 100, 0, 1, GFX.Proc6_11A0(A.Amounts[0] div 20) + ' ' +
  R.Currency^);
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 200, 17, 100, 0, 1, A.Texts^[2]);
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 46, 8, 128, 0, 1, A.Texts^[3]);
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 46, 20, 128, 0, 1, GFX.Proc6_11A0(A.Amounts[0]) + ' ' +
  R.Currency^);
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 46, 32, 128, 0, 1, A.Texts^[4] + ' ' + Names[Bidder]);
case A.Phase of
1: GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 46, 44, 128, 0, 1, A.Texts^[5]);
2: GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 46, 44, 128, 0, 1, A.Texts^[6]);
3: GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 46, 44, 128, 0, 1, A.Texts^[7]);
end;
end;
TAuktionsform(A.Form).knopfimage.Refresh;
end;
{$F+}

{ ADDRESS: MAIN 0x000508ac }
procedure Proc5_08AC(Selector,Amount:LongInt);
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
procedure Proc5_08E7;
var A: TAuctionState5 absolute MAP.Pad653E;
DateValue: LongInt;
DateWords:TWordPair5 absolute DateValue;
Long5530:LongInt absolute MAP.W5530;
Record6536: PRecord6536 absolute MAP.Pad6536;
begin
DateValue := -A.Amounts[0];
SEG15.Proc15_01E7(DateWords[1],DateWords[0],Byte(A.Bidder));
if A.Bidder = 1 then begin
 GELD.Proc14_1419($67,-A.Amounts[0],@GELD.PFar14L(MAP.G6F04)^);
 GELD.Proc14_2617(GELD.PFar14L(MAP.G6F04)^);
end;
DateValue := Long5530;
case A.Selector of
7: begin
 HAUS.Proc9_0A54(37,A.Bidder,0,PWordPair5(@A.Amounts[0])^[1],PWordPair5(@A.Amounts[0])^[0],0,0,DateWords[1],
  DateWords[0],0);
SOUND.Proc20_0691(113, Byte(A.Bidder));
end;
85: begin
 HAUS.Proc9_0A54(86,A.Bidder,0,PWordPair5(@A.Amounts[0])^[1],PWordPair5(@A.Amounts[0])^[0],0,0,DateWords[1],
  DateWords[0],0);
SOUND.Proc20_0691(121, Byte(A.Bidder));
end;
10: begin
 HAUS.Proc9_0A54(11,A.Bidder,0,PWordPair5(@A.Amounts[0])^[1],PWordPair5(@A.Amounts[0])^[0],0,0,DateWords[1],
  DateWords[0],0);
SOUND.Proc20_0691(30, Byte(A.Bidder));
end;
1: begin
 HAUS.Proc9_0A54(2,A.Bidder,0,PWordPair5(@A.Amounts[0])^[1],PWordPair5(@A.Amounts[0])^[0],0,0,DateWords[1],
  DateWords[0],0);
SOUND.Proc20_0691(29, Byte(A.Bidder));
end;
6: begin
 HAUS.Proc9_0A54(39,A.Bidder,0,PWordPair5(@A.Amounts[0])^[1],PWordPair5(@A.Amounts[0])^[0],0,0,DateWords[1],
  DateWords[0],0);
end;
8: begin
 HAUS.Proc9_0A54(40,A.Bidder,0,PWordPair5(@A.Amounts[0])^[1],PWordPair5(@A.Amounts[0])^[0],0,0,DateWords[1],
  DateWords[0],0);
SOUND.Proc20_0691(111, Byte(A.Bidder));
end;
13: begin
 HAUS.Proc9_0A54(14,A.Bidder,0,PWordPair5(@A.Amounts[0])^[1],PWordPair5(@A.Amounts[0])^[0],0,0,DateWords[1],
  DateWords[0],0);
SOUND.Proc20_0691(60, Byte(A.Bidder));
end;
16: begin
 HAUS.Proc9_0A54(17,A.Bidder,0,PWordPair5(@A.Amounts[0])^[1],PWordPair5(@A.Amounts[0])^[0],0,0,DateWords[1],
  DateWords[0],0);
SOUND.Proc20_0691(35, Byte(A.Bidder));
end;
21: begin
 HAUS.Proc9_0A54(41,Record6536^.W200,A.Bidder,PWordPair5(@A.Amounts[0])^[1],PWordPair5(@A.Amounts[0])^[0],0,0,
  Record6536^.W206,Record6536^.W204,1);
 SOUND.Proc20_03CA(Record6536^.W206,Record6536^.W204,Byte(A.Bidder));
 SEG15.Proc15_01E7(PWordPair5(@A.Amounts[0])^[1],PWordPair5(@A.Amounts[0])^[0],Byte(Record6536^.W200));
end;
22: begin
 HAUS.Proc9_0A54(42,Record6536^.W234,A.Bidder,PWordPair5(@A.Amounts[0])^[1],PWordPair5(@A.Amounts[0])^[0],0,0,
  DateWords[1],DateWords[0],0);
 SOUND.Proc20_0346(Byte(Record6536^.W234),Byte(A.Bidder));
end;
60: begin
 HAUS.Proc9_0A54(61,A.Bidder,0,PWordPair5(@A.Amounts[0])^[1],PWordPair5(@A.Amounts[0])^[0],0,0,DateWords[1],
  DateWords[0],0);
SOUND.Proc20_0691(110, Byte(A.Bidder));
end;
51: begin
 HAUS.Proc9_0A54(52,A.Bidder,0,PWordPair5(@A.Amounts[0])^[1],PWordPair5(@A.Amounts[0])^[0],0,0,DateWords[1],
  DateWords[0],0);
SOUND.Proc20_0691(108, Byte(A.Bidder));
end;
19: begin
 HAUS.Proc9_0A54(20,A.Bidder,0,PWordPair5(@A.Amounts[0])^[1],PWordPair5(@A.Amounts[0])^[0],0,0,DateWords[1],
  DateWords[0],0);
SOUND.Proc20_0691(37, Byte(A.Bidder));
end;
57: begin
 HAUS.Proc9_0A54(58,A.Bidder,0,PWordPair5(@A.Amounts[0])^[1],PWordPair5(@A.Amounts[0])^[0],0,0,DateWords[1],
  DateWords[0],0);
SOUND.Proc20_0691(126, Byte(A.Bidder));
end;
54: begin
 HAUS.Proc9_0A54(55,A.Bidder,0,PWordPair5(@A.Amounts[0])^[1],PWordPair5(@A.Amounts[0])^[0],0,0,DateWords[1],
  DateWords[0],0);
SOUND.Proc20_0691(125, Byte(A.Bidder));
end;
end;
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00050c82 }
procedure Proc5_0C82;
var A: TAuctionState5 absolute MAP.Pad653E;
Record6536: PRecord6536 absolute MAP.Pad6536;
N: Integer;
Offer,Bidder: LongInt;
begin
if GFX.Proc6_0F19(A.Amounts[2], GFX.Proc6_0F19(A.Amounts[3], GFX.Proc6_0F19(A.Amounts[4],
  GFX.Proc6_0F19(A.Amounts[5],
  GFX.Proc6_0F19(A.Amounts[6], GFX.Proc6_0F19(A.Amounts[7], A.Amounts[8])))))) > A.Amounts[0] then begin
 for N := 0 to 100 do begin
  Offer := A.Amounts[0] + (A.Amounts[0] div 20) * LongInt(Random(20));
  Bidder := Random(7) + 2;
  if A.Amounts[Integer(Bidder)] > Offer then begin
   N := 100;
   A.Bidder := Integer(Bidder);
   A.Amounts[0] := Offer;
   Proc5_08E7;
  end;
 end;
end else if A.Selector = 22 then
 SOUND.Proc20_09EA(Byte(Record6536^.W234));
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00050dde }
procedure Proc5_0DDE(Selector, Amount: LongInt);
var Tables:TTableViews5 absolute DATAVAL.Data1600;
A: TAuctionState5 absolute MAP.Pad653E;
R: TR7352 absolute MAP.Pad734E;
Record6536: PRecord6536 absolute MAP.Pad6536;
BuildingNames: PBuildingNames5 absolute MAP.G6630;
AmountWords:TWordPair5 absolute Amount;
begin
BAUEN.Proc21_0373(AmountWords[1],AmountWords[0]);
if (Selector = 21) and (Record6536^.L200 = 1) then begin
 Proc5_0C82;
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
GFX.Proc6_23D3(TAuktionsform(A.Form).leiste, 10, 0, 1, Tables.R1654[5].Right - Tables.R1654[5].Left, 0, 1,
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
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 46, 8, 128, 0, 1, A.Texts^[8]);
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 46, 22, 128, 0, 1, GFX.Proc6_11A0(A.Amounts[0]) + ' ' +
  R.Currency^);
if DATAVAL.Pair0060[3] <> 0 then begin
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 200, 6, 100, 0, 1, A.Texts^[0]);
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 200, 17, 100, 0, 1, A.Texts^[11]);
A.Active := False;
end else begin
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 200, 6, 100, 0, 1, GFX.Proc6_11A0(A.Amounts[0] div 20) + ' ' +
  R.Currency^);
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 200, 17, 100, 0, 1, A.Texts^[2]);
A.Active := True;
end;
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 200, 35, 100, 0, 1, A.Texts^[0]);
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 200, 46, 100, 0, 1, A.Texts^[1]);
KOMPASS.Proc7_1EE0(@MAP.P65FC^);
HAUS.Proc9_077A;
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
DATWIN.Proc4_24A0;
DATEN.Proc2_2970(0);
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
procedure Proc5_15EF(Bidder: Integer);
var ActorMap:TActorMap5 absolute DATAVAL.Pair0070;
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
Proc5_05A3(Bidder);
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
Proc5_05A3(Bidder);
TAuktionsform(A.Form).Timer3.Enabled := True;
end;
{$F+}

procedure Proc5_190D;
begin
end;

procedure Proc5_1940;
begin
end;

procedure Proc5_1973;
begin
end;

procedure Proc5_1B77;
begin
end;

procedure Proc5_1C4D;
begin
end;

procedure Proc5_1CE0;
begin
end;

procedure Proc5_1E23;
begin
end;

procedure Proc5_2208;
begin
end;

{$I-}
{ ADDRESS: MAIN 0x00052449 }
procedure Proc5_2449;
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
procedure Proc5_24F1;
var S5:TState5 absolute MAP.Pad653E;
begin
 FreeMem(S5.Texts, $174);
end;

{$I-}
{ ADDRESS: MAIN 0x00052506 }
procedure Proc5_2506(var F: file);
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
procedure Proc5_25F4(var F: file);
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

{$F-}
{ ADDRESS: MAIN 0x00052ad7 }
function Proc5_2AD7(X,Y:Integer;I:ShortInt):Boolean;
begin
 Proc5_2AD7:=GFX.Proc6_1517(X,Y,
 PBoundsArray5(@DATAVAL.Data1600[$B8])^[I].Left,
 PBoundsArray5(@DATAVAL.Data1600[$B8])^[I].Top,
 PBoundsArray5(@DATAVAL.Data1600[$B8])^[I].Right,
 PBoundsArray5(@DATAVAL.Data1600[$B8])^[I].Bottom);
end;
{$F+}

procedure Proc5_2B24;
begin
end;

procedure Proc5_2B9F;
begin
end;

procedure Proc5_2C18;
begin
end;

procedure Proc5_2C62;
begin
end;

procedure Proc5_2D67;
begin
end;

procedure Proc5_2ECC;
begin
end;

procedure Proc5_2F4E;
begin
end;

procedure Proc5_3079;
begin
end;

procedure Proc5_33D0;
begin
end;

procedure Proc5_34A2;
begin
end;

procedure Proc5_35EE;
begin
end;

{$I-}
{ ADDRESS: MAIN 0x0005361f }
procedure Proc5_361F;
var C: TSaboState5 absolute MAP.Pad65C0;
A:TAuctionState5 absolute MAP.Pad653E;
R: TR7352 absolute MAP.Pad734E;
Items:PSaboItems5 absolute MAP.G65BC;
J:Integer;
F:Text;
I:ShortInt;
Temp:string;
K:Integer;
Flags:array[0..0] of Byte absolute MAP.B54FA;
begin
GetMem(R.P7356,$100);
GetMem(R.P735A,$100);
GetMem(R.P735E,$100);
GetMem(Items,$13C2);
GetMem(C.Labels,$2A);
Assign(F,PString5(@MAP.AuktionTxt)^ + 'sabotage.txt');
Reset(F);
ReadLn(F,Temp); C.Labels^[0] := Temp;
ReadLn(F,Temp); C.Labels^[1] := Temp;
for I := 0 to 8 do begin
 if not EOF(F) then begin
  ReadLn(F,Temp); Items^[I].Name := Temp;
  ReadLn(F,Temp); Items^[I].ImageName := Temp;
  ReadLn(F,Temp); Items^[I].Description := Temp;
  ReadLn(F,Temp); Items^[I].Description2 := Temp;
  ReadLn(F,Temp); Items^[I].Cost := StrToInt(Temp);
  ReadLn(F,Temp);
  for K := 0 to 5 do begin
   Items^[I].Values[K] := Integer(StrToInt(Copy(Temp,1,5)));
   Delete(Temp,1,5);
  end;
 end else Halt(0);
end;
Close(F);
HAUS.Proc9_375E;
for J := 0 to 0 do Flags[J] := 0;
A.B65BA := 0;
end;
{$I+}

{ ADDRESS: MAIN 0x000538f8 }
procedure Proc5_38F8;
var C5:TStateC5 absolute MAP.Pad65C0;
 R735:TState735 absolute MAP.Pad734E;
begin
 FreeMem(R735.P7356,$100);
 FreeMem(R735.P735A,$100);
 FreeMem(R735.P735E,$100);
 FreeMem(MAP.G65BC,$13C2);
 FreeMem(C5.P65D2,$2A);
end;

procedure Proc5_394C;
begin
end;

{$F-}
{ ADDRESS: MAIN 0x00053a68 }
procedure Proc5_3A68(Actor:Byte);
var Cost:LongInt;
CostWords:array[0..1] of Word absolute Cost;
Flag:Word;
Delta:LongInt;
DeltaWords:TWordPair5 absolute Delta;
P:TPoint;
begin
BAUFEN.Proc3_3DAD(P);
case Byte(DATAVAL.Pred7c) of
 0: Flag := MAP.Proc22_1907(P.X,P.Y,Actor,Cost);
 1: Flag := MAP.Proc22_1907(P.X - 1,P.Y,Actor,Cost);
 2: Flag := MAP.Proc22_1907(P.X - 1,P.Y - 1,Actor,Cost);
 3: Flag := MAP.Proc22_1907(P.X,P.Y - 1,Actor,Cost);
end;
MAP.Slots^[0].Pad[19] := 0;
if Flag = 0 then begin
 Delta := -Cost;
SEG15.Proc15_01E7(DeltaWords[1],DeltaWords[0],Actor);
 GELD.Proc14_1419($6A,-Cost,@GELD.PFar14L(MAP.G6F04)^);
 GELD.Proc14_2617(GELD.PFar14L(MAP.G6F04)^);
 ANIM.Proc17_0153(P.Y,P.X,CostWords[1],CostWords[0]);
 SOUND.Proc20_30B6(31);
end else if Flag = 1 then GFX.Proc6_235A(MAP.W64BC,MAP.W64BA)
else GFX.Proc6_232D(Flag);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053b7c }
procedure Proc5_3B7C(Actor:Byte);
var Cost:LongInt;
CostWords:array[0..1] of Word absolute Cost;
Flag:Word;
Delta:LongInt;
DeltaWords:TWordPair5 absolute Delta;
P:TPoint;
begin
BAUFEN.Proc3_3DAD(P);
case Byte(DATAVAL.Pred7c) of
 0: Flag := MAP.Proc22_069F(P.X,P.Y,Actor,Cost);
 1: Flag := MAP.Proc22_069F(P.X - 1,P.Y,Actor,Cost);
 2: Flag := MAP.Proc22_069F(P.X - 1,P.Y - 1,Actor,Cost);
 3: Flag := MAP.Proc22_069F(P.X,P.Y - 1,Actor,Cost);
end;
MAP.Slots^[0].Pad[19] := 0;
if Flag = 0 then begin
 Delta := -Cost;
SEG15.Proc15_01E7(DeltaWords[1],DeltaWords[0],Actor);
 GELD.Proc14_1419($6A,-Cost,@GELD.PFar14L(MAP.G6F04)^);
 GELD.Proc14_2617(GELD.PFar14L(MAP.G6F04)^);
 ANIM.Proc17_0153(P.Y,P.X,CostWords[1],CostWords[0]);
 SOUND.Proc20_30B6(31);
end else if Flag = 1 then GFX.Proc6_235A(MAP.W64BC,MAP.W64BA)
else GFX.Proc6_232D(Flag);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053c90 }
procedure Proc5_3C90(Actor:Byte);
var P:TPointValue5;
begin
BAUFEN.Proc3_3D8D(P);
SEG15.Proc15_280B(P.Value,Actor);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053cb1 }
procedure Proc5_3CB1(Actor:Byte);
var P:TPoint;
Flag:Word;
Cost:LongInt;
CostWords:TWordPair5 absolute Cost;
Mode6058:Byte absolute MAP.Pad6058;
begin
BAUFEN.Proc3_3D8D(P);
Flag := GFX.Proc6_04E3(P.X,P.Y,Mode6058,Actor,Cost);
if Flag = 0 then begin
 SOUND.Proc20_30B6(31);
 SEG15.Proc15_1D21(P.Y,P.X,Mode6058,Actor,11,CostWords[1],CostWords[0]);
end else if Flag = 1 then GFX.Proc6_235A(MAP.W64BC,MAP.W64BA)
else GFX.Proc6_232D(Flag);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d25 }
procedure Proc5_3D25;
begin
  Proc5_3CB1(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d2f }
procedure Proc5_3D2F;
begin
  Proc5_3CB1(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d39 }
procedure Proc5_3D39;
begin
  Proc5_3CB1(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d43 }
procedure Proc5_3D43;
begin
  Proc5_3CB1(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d4d }
procedure Proc5_3D4D;
begin
  Proc5_3CB1(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d57 }
procedure Proc5_3D57;
begin
  Proc5_3CB1(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d61 }
procedure Proc5_3D61;
begin
  Proc5_3CB1(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d6b }
procedure Proc5_3D6B;
begin
  Proc5_3CB1(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d75 }
procedure Proc5_3D75;
begin
  Proc5_3CB1(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d7f }
procedure Proc5_3D7F;
begin
  Proc5_3CB1(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d89 }
procedure Proc5_3D89;
begin
  Proc5_3CB1(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d93 }
procedure Proc5_3D93;
var A: TAuctionState5 absolute MAP.Pad653E;
begin
BAUFEN.Proc3_39B3;
SOUND.Proc20_1F65(1,A.B65BA,MAP.W605C,MAP.W605A);
end;
{$F+}

{ ADDRESS: MAIN 0x00053dd0 }
procedure Proc5_3DD0;
begin
case MAP.W6056 of
 6: Proc5_3B7C(1);
 7: Proc5_3A68(1);
 8: Proc5_3C90(1);
 9: Proc5_3D25;
 10: Proc5_3D2F;
 11: Proc5_3D39;
 12: Proc5_3D43;
 13: Proc5_3D4D;
 14: Proc5_3D57;
 15: Proc5_3D61;
 16: begin end;
 17: Proc5_3D6B;
 18: Proc5_3D75;
 19: Proc5_3D7F;
 20: Proc5_3D89;
 21: Proc5_3D93;
end;
end;

{ ADDRESS: MAIN 0x00053e3a }
procedure Proc5_3E3A;
begin
end;

{ ADDRESS: MAIN 0x00053e41 }
procedure Proc5_3E41(A0, A1: Word);
begin
end;

{ ADDRESS: MAIN 0x0005190d }
procedure TAuktionsform.Timer1Timer(Sender: TObject);
var S5:TState5 absolute MAP.Pad653E;
begin
 TAuktionsform(S5.Form).Timer1.Enabled:=False;
 if Timer1.Tag=0 then Proc5_0476;
 Proc5_08E7;
end;

{ ADDRESS: MAIN 0x00051940 }
procedure TAuktionsform.Timer2Timer(Sender: TObject);
var S5:TState5 absolute MAP.Pad653E;
begin
 if MAP.B662D=0 then begin
  TAuktionsform(S5.Form).Timer2.Enabled:=False;
  Proc5_0DDE(LongInt(S5.Selector),S5.Amounts[0]);
 end;
end;

{ ADDRESS: MAIN 0x00051973 }
procedure TAuktionsform.Timer3Timer(Sender: TObject);
var Tables:TTableViews5 absolute DATAVAL.Data1600;
Names:TPlayerNames5 absolute DATAVAL.Buf0902;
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
            1: SOUND.Proc20_30B6($1A);
            2: SOUND.Proc20_30B6($1B);
            3: SOUND.Proc20_30B6($1C);
          end;
          A.B65B8 := True;
          Proc5_05A3(A.Bidder);
          A.Limit := 0;
          A.Ticks := 0;
          if A.Phase = 3 then begin
            A.H658C := A.B657C.Canvas.Handle;
            A.H658A := TAuktionsform(A.Form).knopfimage.Canvas.Handle;
            BitBlt(A.H658A,
              Tables.R1654[2].Left,
              Tables.R1654[2].Top,
              $154, $41, A.H658C, 0, 0, SRCCOPY);
            GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, $2E, 10, $80, 1, 1,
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
              Proc5_15EF(Integer(N));
    end;
    if TAuktionsform(A.Form).AuktionsImage.Visible = True then Proc5_0221;
  end;
end;

{ ADDRESS: MAIN 0x00051b77 }
procedure TAuktionsform.leisteMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var A: TAuctionState5 absolute MAP.Pad653E;
DragOrigin:TPoint absolute MAP.P6046;
begin
if Proc5_01D4(X,Y,6) then begin
 A.B6599 := 6;
 A.H658E := Graphics.TBitmap(MAP.ShutdownObjects[1]).Canvas.Handle;
 A.H658A := TAuktionsform(A.Form).leiste.Canvas.Handle;
 WinProcs.BitBlt(A.H658A, 0, 0, 16, 16, A.H658E, 0, 0, $00CC0020);
 TAuktionsform(A.Form).leiste.Refresh;
 Proc5_0C82;
end;
if Proc5_01D4(X,Y,5) then begin
 A.B6599 := 5;
 GetCursorPos(DragOrigin);
 DragOrigin.X := DragOrigin.X - TAuktionsform(A.Form).Left;
 DragOrigin.Y := DragOrigin.Y - TAuktionsform(A.Form).Top;
 TAuktionsform(A.Form).ClientHeight := 16;
 A.B659A := Byte(ssDouble in Shift);
end;
end;

{ ADDRESS: MAIN 0x00051c4d }
procedure TAuktionsform.leisteMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var A: TAuctionState5 absolute MAP.Pad653E;
CursorPoint: TPoint absolute MAP.P6042;
DragOrigin: TPoint absolute MAP.P6046;
begin
if (A.B6599 = 5) and (ssLeft in Shift) then begin
 GetCursorPos(CursorPoint);
 TAuktionsform(A.Form).Left := Integer(GFX.Proc6_0F53(
   LongInt(Integer(MAP.W54FC) - TAuktionsform(A.Form).Width),
   GFX.Proc6_0F19(0, LongInt(CursorPoint.X - DragOrigin.X))));
 TAuktionsform(A.Form).Top := Integer(GFX.Proc6_0F53(
   LongInt(Integer(MAP.W54FE) - TAuktionsform(A.Form).Height),
   GFX.Proc6_0F19(0, LongInt(CursorPoint.Y - DragOrigin.Y))));
end;
end;

{ ADDRESS: MAIN 0x00051ce0 }
procedure TAuktionsform.leisteMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var Tables:TTableViews5 absolute DATAVAL.Data1600;
A: TAuctionState5 absolute MAP.Pad653E;
begin
if (A.B6599 = 5) and (A.B659A = 0) then TAuktionsform(A.Form).ClientHeight := 316;
if Proc5_01D4(X,Y,6) and (A.B6599 = 6) and (Timer1.Tag = 0) then Proc5_0476;
A.B6578 := Graphics.TBitmap.Create;
A.B6578.LoadFromFile(PString5(@MAP.G4F98)^ + 'auktleis.BMP');
A.H658A := A.B6578.Canvas.Handle;
A.H6586 := TAuktionsform(A.Form).leiste.Canvas.Handle;
WinProcs.BitBlt(A.H6586, 0, 0, 340, 16, A.H658A, 0, 0, $00CC0020);
A.B6578.Free;
GFX.Proc6_23D3(TAuktionsform(A.Form).leiste, 10, 0, 0, Tables.R1654[5].Right - Tables.R1654[5].Left, 0, 1,
  A.Texts^[10]);
TAuktionsform(A.Form).leiste.Refresh;
A.B6599 := 0;
end;

{ ADDRESS: MAIN 0x00051e23 }
procedure TAuktionsform.knopfimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var Tables:TTableViews5 absolute DATAVAL.Data1600;
A: TAuctionState5 absolute MAP.Pad653E;
R: TR7352 absolute MAP.Pad734E;
begin
if TAuktionsform(A.Form).Timer1.Enabled then Exit;
if (DATAVAL.Pair0060[3] <> 0) and not A.Active then begin
 if Proc5_01D4(X,Y,3) then begin
 A.B6599 := 3;
A.B6580 := Graphics.TBitmap.Create;
A.B6580.LoadFromFile(PString5(@MAP.G4F98)^ + 'auktknop.BMP');
A.H658E := A.B6580.Canvas.Handle;
A.H658A := TAuktionsform(A.Form).knopfimage.Canvas.Handle;
WinProcs.BitBlt(A.H658A, Tables.R1654[3].Left, Tables.R1654[3].Top, 102, 26, A.H658E, 0, 0, $00CC0020);
A.B6580.Free;
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 201, 6, 100, 0, 1, A.Texts^[0]);
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 201, 18, 100, 0, 1, A.Texts^[11]);
TAuktionsform(A.Form).knopfimage.Refresh;
end;
end else if Proc5_01D4(X,Y,3) then begin
if A.Amounts[0] div 20 + A.Amounts[0] <= A.Amounts[1] then begin
 A.B6599 := 3;
A.B6580 := Graphics.TBitmap.Create;
A.B6580.LoadFromFile(PString5(@MAP.G4F98)^ + 'auktknop.BMP');
A.H658E := A.B6580.Canvas.Handle;
A.H658A := TAuktionsform(A.Form).knopfimage.Canvas.Handle;
WinProcs.BitBlt(A.H658A, Tables.R1654[3].Left, Tables.R1654[3].Top, 102, 26, A.H658E, 0, 0, $00CC0020);
A.B6580.Free;
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 201, 6, 100, 0, 1, GFX.Proc6_11A0(A.Amounts[0] div 20) + ' ' +
  R.Currency^);
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 201, 18, 100, 0, 1, A.Texts^[2]);
TAuktionsform(A.Form).knopfimage.Refresh;
end else GFX.Proc6_232D(14);
end;
if Proc5_01D4(X,Y,4) then begin
 A.B6599 := 4;
A.B6580 := Graphics.TBitmap.Create;
A.B6580.LoadFromFile(PString5(@MAP.G4F98)^ + 'auktknop.BMP');
A.H658E := A.B6580.Canvas.Handle;
A.H658A := TAuktionsform(A.Form).knopfimage.Canvas.Handle;
WinProcs.BitBlt(A.H658A, Tables.R1654[4].Left, Tables.R1654[4].Top, 102, 26, A.H658E, 0, 0, $00CC0020);
A.B6580.Free;
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 201, 35, 100, 0, 1, A.Texts^[0]);
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 201, 46, 100, 0, 1, A.Texts^[1]);
TAuktionsform(A.Form).knopfimage.Refresh;
Proc5_0C82;
end;
end;

{ ADDRESS: MAIN 0x00052208 }
procedure TAuktionsform.knopfimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var Tables:TTableViews5 absolute DATAVAL.Data1600;
A: TAuctionState5 absolute MAP.Pad653E;
R: TR7352 absolute MAP.Pad734E;
begin
if (DATAVAL.Pair0060[3] <> 0) and not A.Active then begin
 if Proc5_01D4(X,Y,3) and (A.B6599 = 3) then begin
 A.Active := True;
A.H658C := A.B657C.Canvas.Handle;
A.H658A := TAuktionsform(A.Form).knopfimage.Canvas.Handle;
WinProcs.BitBlt(A.H658A, Tables.R1654[2].Left, Tables.R1654[2].Top, 340, 65, A.H658C, 0, 0, $00CC0020);
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 46, 8, 128, 0, 1, A.Texts^[8]);
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 46, 22, 128, 0, 1, GFX.Proc6_11A0(A.Amounts[0]) + ' ' +
  R.Currency^);
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 200, 6, 100, 0, 1, GFX.Proc6_11A0(A.Amounts[0] div 20) + ' ' +
  R.Currency^);
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 200, 17, 100, 0, 1, A.Texts^[2]);
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 200, 35, 100, 0, 1, A.Texts^[0]);
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 200, 46, 100, 0, 1, A.Texts^[1]);
TAuktionsform(A.Form).knopfimage.Refresh;
 end;
end else if Proc5_01D4(X,Y,3) and (A.B6599 = 3) then Proc5_15EF(1);
if Proc5_01D4(X,Y,4) and (A.B6599 = 4) and (Timer1.Tag = 0) then Proc5_0476;
A.B6599 := 0;
end;

{ ADDRESS: MAIN 0x000526e4 }
procedure TAuktionsform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var Tables:TTableViews5 absolute DATAVAL.Data1600;
A: TAuctionState5 absolute MAP.Pad653E;
R: TR7352 absolute MAP.Pad734E;
begin
if (Shift = []) or (Shift = [ssShift]) then begin
 case Key of
 $1B,$20: begin Proc5_0476; Proc5_0C82; end;
 $0D: if (DATAVAL.Pair0060[3] <> 0) and not A.Active then begin
  A.Active := True;
A.H658C := A.B657C.Canvas.Handle;
A.H658A := TAuktionsform(A.Form).knopfimage.Canvas.Handle;
WinProcs.BitBlt(A.H658A, Tables.R1654[2].Left, Tables.R1654[2].Top, 340, 65, A.H658C, 0, 0, $00CC0020);
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 46, 8, 128, 0, 1, A.Texts^[8]);
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 46, 22, 128, 0, 1, GFX.Proc6_11A0(A.Amounts[0]) + ' ' +
  R.Currency^);
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 200, 6, 100, 0, 1, GFX.Proc6_11A0(A.Amounts[0] div 20) + ' ' +
  R.Currency^);
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 200, 17, 100, 0, 1, A.Texts^[2]);
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 200, 35, 100, 0, 1, A.Texts^[0]);
GFX.Proc6_23D3(TAuktionsform(A.Form).knopfimage, 10, 200, 46, 100, 0, 1, A.Texts^[1]);
TAuktionsform(A.Form).knopfimage.Refresh;
 end else Proc5_15EF(1);
 end;
end else if (Shift = [ssAlt]) and (Key = $73) then begin
 Proc5_0476; Proc5_0C82;
end;
end;

{ ADDRESS: MAIN 0x000534a2 }
procedure TSabowin.FormShow;
var Tables:TTableViews5 absolute DATAVAL.Data1600;
C: TSaboState5 absolute MAP.Pad65C0;
Src,Dest:Word;
begin
TSabowin(C.Form).Saboimage.ClientWidth := Tables.R16B8[0].Right;
TSabowin(C.Form).Saboimage.ClientHeight := Tables.R16B8[0].Bottom;
TSabowin(C.Form).ClientWidth := Tables.R16B8[0].Right;
TSabowin(C.Form).ClientHeight := Tables.R16B8[0].Bottom;
C.B65C4 := Graphics.TBitmap.Create;
C.B65C4.LoadFromFile(PString5(@MAP.G4F98)^ + 'samenu.bmp');
C.B65CC := Graphics.TBitmap.Create;
C.B65CC.LoadFromFile(PString5(@MAP.G4F98)^ + 'sabupr.BMP');
Src := C.B65C4.Canvas.Handle;
Dest := Saboimage.Canvas.Handle;
WinProcs.BitBlt(Dest, Tables.R16B8[0].Left, Tables.R16B8[0].Top, Tables.R16B8[0].Right - Tables.R16B8[0].Left,
  Tables.R16B8[0].Bottom -
  Tables.R16B8[0].Top, Src, 0, 0, $00CC0020);
Textefestlegen;
Saboimage.Refresh;
SOUND.Proc20_30B6(13);
end;

{ ADDRESS: MAIN 0x000535ee }
procedure TSabowin.FormHide;
var C5: TStateC5 absolute MAP.Pad65C0;
begin
  SOUND.Proc20_30B6($E);
  C5.B65C4.Free;
  C5.B65CC.Free;
end;

{ ADDRESS: MAIN 0x00052d67 }
procedure TSabowin.SaboimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var Tables:TTableViews5 absolute DATAVAL.Data1600;
C: TSaboState5 absolute MAP.Pad65C0;
A:TAuctionState5 absolute MAP.Pad653E;
DragOrigin:TPoint absolute MAP.P6046;
begin
C.Pressed := 0;
if Button <> mbLeft then Exit;
if Proc5_2AD7(X,Y,2) then begin
 C.Pressed := 2; Malbuttonpressed(2); Saboimage.Refresh; SOUND.Proc20_30B6(8);
end else if Proc5_2AD7(X,Y,4) then begin
 C.Pressed := 4; Malbuttonpressed(4); Saboimage.Refresh; SOUND.Proc20_30B6(8);
end else if Proc5_2AD7(X,Y,6) then begin
 C.Pressed := 6; Malbuttonpressed(6); Saboimage.Refresh; SOUND.Proc20_30B6(8);
end else if Proc5_2AD7(X,Y,1) then begin
 C.Pressed := 1;
 GetCursorPos(DragOrigin);
 DragOrigin.X := DragOrigin.X - TSabowin(C.Form).Left;
 DragOrigin.Y := DragOrigin.Y - TSabowin(C.Form).Top;
 TSabowin(C.Form).ClientHeight := 16;
end else if Proc5_2AD7(X,Y,12) then begin
 C.Pressed := 12;
 if (Y - Tables.R16B8[12].Top) div 14 <= 8 then begin
  A.B65BA := Tables.Order173A[(Y - Tables.R16B8[12].Top) div 14];
  Textefestlegen;
  Saboimage.Refresh;
 end;
 SOUND.Proc20_30B6(9);
end;
end;

{ ADDRESS: MAIN 0x00052ecc }
procedure TSabowin.SaboimageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var C: TSaboState5 absolute MAP.Pad65C0;
CursorPoint: TPoint absolute MAP.P6042;
DragOrigin: TPoint absolute MAP.P6046;
begin
if (C.Pressed = 1) and (ssLeft in Shift) then begin
 GetCursorPos(CursorPoint);
 Self.Left := Integer(GFX.Proc6_0F53(
   LongInt(Integer(MAP.W54FC) - Self.Width),
   GFX.Proc6_0F19(0, LongInt(CursorPoint.X - DragOrigin.X))));
 Self.Top := Integer(GFX.Proc6_0F53(
   LongInt(Integer(MAP.W54FE) - Self.Height),
   GFX.Proc6_0F19(0, LongInt(CursorPoint.Y - DragOrigin.Y))));
end;
end;

{ ADDRESS: MAIN 0x00052f4e }
procedure TSabowin.SaboimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var Tables:TTableViews5 absolute DATAVAL.Data1600;
C: TSaboState5 absolute MAP.Pad65C0;
begin
if Button <> mbLeft then Exit;
if C.Pressed = 2 then begin
 Malbuttonunpressed(2); Saboimage.Refresh; SOUND.Proc20_30B6(10);
 if Proc5_2AD7(X,Y,2) then begin TSabowin(C.Form).Hide;
DATEN.Proc2_2ADE(21);
DATEN.Proc2_2AC7(22);
MAP.W6056 := 22; end;
end else if C.Pressed = 4 then begin
 Malbuttonunpressed(4); Saboimage.Refresh; SOUND.Proc20_30B6(10);
 if Proc5_2AD7(X,Y,4) then begin TSabowin(C.Form).Hide;
DATEN.Proc2_2ADE(21);
DATEN.Proc2_2AC7(22);
MAP.W6056 := 22; end;
end else if C.Pressed = 6 then begin
 Malbuttonunpressed(6); Saboimage.Refresh; SOUND.Proc20_30B6(10);
 MAP.W6056 := 21;
 MAP.B54FA := 1;
 if Proc5_2AD7(X,Y,6) then TSabowin(C.Form).Hide;
end else if C.Pressed = 1 then TSabowin(C.Form).ClientHeight := Tables.R16B8[0].Bottom;
end;

{ ADDRESS: MAIN 0x00052b24 }
procedure TSabowin.Schreibaufpressedbutton(I: ShortInt; S: string);
var Tables:TTableViews5 absolute DATAVAL.Data1600;
begin
GFX.Proc6_23D3(Saboimage, 9, Tables.R16B8[I].Left + 3, Tables.R16B8[I].Top + 2, Tables.R16B8[I].Right -
  Tables.R16B8[I].Left, 1, 1, S);
end;

{ ADDRESS: MAIN 0x00052b9f }
procedure TSabowin.Schreibaufunpressedbutton(I: ShortInt; S: string);
var Tables:TTableViews5 absolute DATAVAL.Data1600;
begin
GFX.Proc6_23D3(Saboimage, 9, Tables.R16B8[I].Left + 2, Tables.R16B8[I].Top + 1, Tables.R16B8[I].Right -
  Tables.R16B8[I].Left, 1, 1, S);
end;

{ ADDRESS: MAIN 0x00052c18 }
procedure TSabowin.Malbuttonunpressed(I: ShortInt);
var R: TR7352 absolute MAP.Pad734E;
begin
ErneuerFenster(I);
case I of
 4: Schreibaufunpressedbutton(I, R.P735A^);
 6: Schreibaufunpressedbutton(I, R.P735E^);
end;
end;

{ ADDRESS: MAIN 0x000533d0 }
procedure TSabowin.ErneuerFenster(I: ShortInt);
var Tables:TTableViews5 absolute DATAVAL.Data1600;
C: TSaboState5 absolute MAP.Pad65C0;
Src,Dest: Word;
begin
Src := C.B65C4.Canvas.Handle;
Dest := Saboimage.Canvas.Handle;
WinProcs.BitBlt(Dest, Tables.R16B8[I].Left, Tables.R16B8[I].Top, Tables.R16B8[I].Right - Tables.R16B8[I].Left,
  Tables.R16B8[I].Bottom -
  Tables.R16B8[I].Top, Src, Tables.R16B8[I].Left, Tables.R16B8[I].Top, $00CC0020);
end;

{ ADDRESS: MAIN 0x00052c62 }
procedure TSabowin.Malbuttonpressed(I: ShortInt);
var Tables:TTableViews5 absolute DATAVAL.Data1600;
C: TSaboState5 absolute MAP.Pad65C0;
R: TR7352 absolute MAP.Pad734E;
Src,Dest: Word;
begin
Dest := Saboimage.Canvas.Handle;
case I of
 2: Src := Graphics.TBitmap(MAP.ShutdownObjects[1]).Canvas.Handle;
 4,6: Src := C.B65CC.Canvas.Handle;
end;
WinProcs.BitBlt(Dest, Tables.R16B8[I].Left, Tables.R16B8[I].Top, Tables.R16B8[I].Right - Tables.R16B8[I].Left,
  Tables.R16B8[I].Bottom -
  Tables.R16B8[I].Top, Src, 0, 0, $00CC0020);
case I of
 4: Schreibaufpressedbutton(I,R.P735A^);
 6: Schreibaufpressedbutton(I,R.P735E^);
end;
end;

{ ADDRESS: MAIN 0x00053079 }
procedure TSabowin.Textefestlegen;
var Tables:TTableViews5 absolute DATAVAL.Data1600;
C: TSaboState5 absolute MAP.Pad65C0;
A:TAuctionState5 absolute MAP.Pad653E;
R: TR7352 absolute MAP.Pad734E;
Items:PSaboItems5 absolute MAP.G65BC;
I:ShortInt;
Row:Integer;
Src,Dest:Word;
begin
Schreibaufunpressedbutton(4,R.P735A^);
Schreibaufunpressedbutton(6,R.P735E^);
GFX.Proc6_23D3(Saboimage, 1, Tables.R16B8[1].Left, Tables.R16B8[1].Top, Tables.R16B8[1].Right -
  Tables.R16B8[1].Left, 0, 1, R.P7356^);
Row := 0;
for I := 0 to 8 do begin
 if I = A.B65BA then
 GFX.Proc6_23D3(Saboimage, 11, Tables.R16B8[12].Left, Row * 14 + Tables.R16B8[12].Top, Tables.R16B8[12].Right -
  Tables.R16B8[12].Left, 0,
  0, Items^[I].Name)
 else
 GFX.Proc6_23D3(Saboimage, 9, Tables.R16B8[12].Left, Row * 14 + Tables.R16B8[12].Top, Tables.R16B8[12].Right -
  Tables.R16B8[12].Left, 0,
  0, Items^[I].Name);
 Inc(Row);
end;
ErneuerFenster(13);
GFX.Proc6_23D3(Saboimage, 9, Tables.R16B8[13].Left, Tables.R16B8[13].Top, Tables.R16B8[13].Right -
  Tables.R16B8[13].Left, 0, 1,
  Items^[A.B65BA].Name);
ErneuerFenster(14);
GFX.Proc6_23D3(Saboimage, 9, Tables.R16B8[14].Left, Tables.R16B8[14].Top, Tables.R16B8[14].Right -
  Tables.R16B8[14].Left, 0, 1,
  Items^[A.B65BA].Description);
GFX.Proc6_23D3(Saboimage, 9, Tables.R16B8[14].Left, Tables.R16B8[14].Bottom - 56, Tables.R16B8[14].Right -
  Tables.R16B8[14].Left, 0, 1,
  C.Labels^[0]);
GFX.Proc6_23D3(Saboimage, 9, Tables.R16B8[14].Left, Tables.R16B8[14].Bottom - 42, Tables.R16B8[14].Right -
  Tables.R16B8[14].Left, 0, 1,
  Items^[A.B65BA].Description2);
GFX.Proc6_23D3(Saboimage, 9, Tables.R16B8[14].Left, Tables.R16B8[14].Bottom - 28, Tables.R16B8[14].Right -
  Tables.R16B8[14].Left, 0, 1,
  C.Labels^[1]);
GFX.Proc6_23D3(Saboimage, 9, Tables.R16B8[14].Left, Tables.R16B8[14].Bottom - 14, Tables.R16B8[14].Right -
  Tables.R16B8[14].Left, 0, 1,
  GFX.Proc6_11A0(Items^[A.B65BA].Cost) + ' ' + R.Currency^);
C.B65C8 := Graphics.TBitmap.Create;
C.B65C8.LoadFromFile(PString5(@MAP.G4F98)^ + Items^[A.B65BA].ImageName);
Src := C.B65C8.Canvas.Handle;
Dest := Saboimage.Canvas.Handle;
WinProcs.BitBlt(Dest, Tables.R16B8[3].Left, Tables.R16B8[3].Top, Tables.R16B8[3].Right - Tables.R16B8[3].Left,
  Tables.R16B8[3].Bottom -
  Tables.R16B8[3].Top, Src, 0, 0, $00CC0020);
C.B65C8.Free;
TSabowin(C.Form).Saboimage.Refresh;
end;

{ ADDRESS: MAIN 0x0005394c }
procedure TSabowin.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var Tables:TTableViews5 absolute DATAVAL.Data1600;
C: TSaboState5 absolute MAP.Pad65C0;
A:TAuctionState5 absolute MAP.Pad653E;
begin
if (Shift = []) or (Shift = [ssShift]) then begin
 case Key of
  $1B,$20: begin TSabowin(C.Form).Hide;
DATEN.Proc2_2ADE(21);
DATEN.Proc2_2AC7(22);
MAP.W6056 := 22; end;
  $26: if Tables.Order1730[A.B65BA] > 0 then begin
   Dec(A.B65BA); Textefestlegen; Saboimage.Refresh;
  end;
  $28: if Tables.Order1730[A.B65BA] < 8 then begin
   Inc(A.B65BA); Textefestlegen; Saboimage.Refresh;
  end;
  $0D: begin
   Malbuttonunpressed(6); Saboimage.Refresh; SOUND.Proc20_30B6(10);
   MAP.W6056 := 21; MAP.B54FA := 1; TSabowin(C.Form).Hide;
  end;
 end;
end else if (Shift = [ssAlt]) and (Key = $73) then begin
 Key := $FF;
 TSabowin(C.Form).Hide;
DATEN.Proc2_2ADE(21);
DATEN.Proc2_2AC7(22);
MAP.W6056 := 22;
end;
end;
{ Synthetic CallersInit5 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  genuine startup is HOLIDAY.DPR LoadPools/LoadTables/LoadData/
  CreateForm/Run. Dummy nil arguments must never run. }
end.
