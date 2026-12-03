unit Sabotage;
{ Reconstructed scaffold, holiday.exe code segment 5 (15943 bytes).
  This is form unit for TSabowin; the original kept its forms inside the segment's own  unit
  (docs/tree.md).
  Evidence: form TSabowin, 1 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

uses WinTypes, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, AUKTION;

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
procedure LoadSabotageData;
procedure FreeSabotageData;
procedure Proc5_394C(A0, A1, A2, A3, A4, A5, A6: Word);
procedure ApplySelectedMapTool;
procedure WriteStateHook(var StateFile: file);
procedure ReadStateHook(var StateFile: file);


type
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

uses WinProcs, DATEN, BAUMENU, SCHIRM, ENDE, GFX, INFOBOXU, KOMPASS, MONITOR, LADEN, GELDMENU,
  SEG15, ANIM, SOUND, BAUEN, MAP;

{$F-}
{ ADDRESS: MAIN 0x00052ad7 }
function PointInSabotageControl(X,Y:Integer;I:ShortInt):Boolean;
begin
 PointInSabotageControl:=GFX.PointWithinBounds(X,Y,
 PBoundsArray5(@SCHIRM.Data1600[$B8])^[I].Left,
 PBoundsArray5(@SCHIRM.Data1600[$B8])^[I].Top,
 PBoundsArray5(@SCHIRM.Data1600[$B8])^[I].Right,
 PBoundsArray5(@SCHIRM.Data1600[$B8])^[I].Bottom);
end;
{$F+}

procedure Proc5_2B24;
begin
end;

{ ADDRESS: MAIN 0x00052b24 }
procedure TSabowin.Schreibaufpressedbutton(I: ShortInt; S: string);
var Tables:TTableViews5 absolute SCHIRM.Data1600;
begin
GFX.DrawBitmapText(Saboimage, 9, Tables.R16B8[I].Left + 3, Tables.R16B8[I].Top + 2, Tables.R16B8[I].Right -
  Tables.R16B8[I].Left, 1, 1, S);
end;

procedure Proc5_2B9F;
begin
end;

{ ADDRESS: MAIN 0x00052b9f }
procedure TSabowin.Schreibaufunpressedbutton(I: ShortInt; S: string);
var Tables:TTableViews5 absolute SCHIRM.Data1600;
begin
GFX.DrawBitmapText(Saboimage, 9, Tables.R16B8[I].Left + 2, Tables.R16B8[I].Top + 1, Tables.R16B8[I].Right -
  Tables.R16B8[I].Left, 1, 1, S);
end;

procedure Proc5_2C18;
begin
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

procedure Proc5_2C62;
begin
end;

{ ADDRESS: MAIN 0x00052c62 }
procedure TSabowin.Malbuttonpressed(I: ShortInt);
var Tables:TTableViews5 absolute SCHIRM.Data1600;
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

procedure Proc5_2D67;
begin
end;

{ ADDRESS: MAIN 0x00052d67 }
procedure TSabowin.SaboimageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var Tables:TTableViews5 absolute SCHIRM.Data1600;
C: TSaboState5 absolute MAP.Pad65C0;
A:TAuctionState5 absolute MAP.Pad653E;
DragOrigin:TPoint absolute MAP.P6046;
begin
C.Pressed := 0;
if Button <> mbLeft then Exit;
if PointInSabotageControl(X,Y,2) then begin
 C.Pressed := 2; Malbuttonpressed(2); Saboimage.Refresh; SOUND.PlaySoundEffect(8);
end else if PointInSabotageControl(X,Y,4) then begin
 C.Pressed := 4; Malbuttonpressed(4); Saboimage.Refresh; SOUND.PlaySoundEffect(8);
end else if PointInSabotageControl(X,Y,6) then begin
 C.Pressed := 6; Malbuttonpressed(6); Saboimage.Refresh; SOUND.PlaySoundEffect(8);
end else if PointInSabotageControl(X,Y,1) then begin
 C.Pressed := 1;
 GetCursorPos(DragOrigin);
 DragOrigin.X := DragOrigin.X - TSabowin(C.Form).Left;
 DragOrigin.Y := DragOrigin.Y - TSabowin(C.Form).Top;
 TSabowin(C.Form).ClientHeight := 16;
end else if PointInSabotageControl(X,Y,12) then begin
 C.Pressed := 12;
 if (Y - Tables.R16B8[12].Top) div 14 <= 8 then begin
  A.B65BA := Tables.Order173A[(Y - Tables.R16B8[12].Top) div 14];
  Textefestlegen;
  Saboimage.Refresh;
 end;
 SOUND.PlaySoundEffect(9);
end;
end;

procedure Proc5_2ECC;
begin
end;

{ ADDRESS: MAIN 0x00052ecc }
procedure TSabowin.SaboimageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var C: TSaboState5 absolute MAP.Pad65C0;
CursorPoint: TPoint absolute MAP.P6042;
DragOrigin: TPoint absolute MAP.P6046;
begin
if (C.Pressed = 1) and (ssLeft in Shift) then begin
 GetCursorPos(CursorPoint);
 Self.Left := Integer(GFX.MinInt32(
   LongInt(Integer(MAP.W54FC) - Self.Width),
   GFX.MaxInt32(0, LongInt(CursorPoint.X - DragOrigin.X))));
 Self.Top := Integer(GFX.MinInt32(
   LongInt(Integer(MAP.W54FE) - Self.Height),
   GFX.MaxInt32(0, LongInt(CursorPoint.Y - DragOrigin.Y))));
end;
end;

procedure Proc5_2F4E;
begin
end;

{ ADDRESS: MAIN 0x00052f4e }
procedure TSabowin.SaboimageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var Tables:TTableViews5 absolute SCHIRM.Data1600;
C: TSaboState5 absolute MAP.Pad65C0;
begin
if Button <> mbLeft then Exit;
if C.Pressed = 2 then begin
 Malbuttonunpressed(2); Saboimage.Refresh; SOUND.PlaySoundEffect(10);
 if PointInSabotageControl(X,Y,2) then begin TSabowin(C.Form).Hide;
DATEN.DeactivateModeButton(21);
DATEN.ActivateModeButton(22);
MAP.ActiveMapToolMode := 22; end;
end else if C.Pressed = 4 then begin
 Malbuttonunpressed(4); Saboimage.Refresh; SOUND.PlaySoundEffect(10);
 if PointInSabotageControl(X,Y,4) then begin TSabowin(C.Form).Hide;
DATEN.DeactivateModeButton(21);
DATEN.ActivateModeButton(22);
MAP.ActiveMapToolMode := 22; end;
end else if C.Pressed = 6 then begin
 Malbuttonunpressed(6); Saboimage.Refresh; SOUND.PlaySoundEffect(10);
 MAP.ActiveMapToolMode := 21;
 MAP.B54FA := 1;
 if PointInSabotageControl(X,Y,6) then TSabowin(C.Form).Hide;
end else if C.Pressed = 1 then TSabowin(C.Form).ClientHeight := Tables.R16B8[0].Bottom;
end;

procedure Proc5_3079;
begin
end;

{ ADDRESS: MAIN 0x00053079 }
procedure TSabowin.Textefestlegen;
var Tables:TTableViews5 absolute SCHIRM.Data1600;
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
GFX.DrawBitmapText(Saboimage, 1, Tables.R16B8[1].Left, Tables.R16B8[1].Top, Tables.R16B8[1].Right -
  Tables.R16B8[1].Left, 0, 1, R.P7356^);
Row := 0;
for I := 0 to 8 do begin
 if I = A.B65BA then
 GFX.DrawBitmapText(Saboimage, 11, Tables.R16B8[12].Left, Row * 14 + Tables.R16B8[12].Top, Tables.R16B8[12].Right -
  Tables.R16B8[12].Left, 0,
  0, Items^[I].Name)
 else
 GFX.DrawBitmapText(Saboimage, 9, Tables.R16B8[12].Left, Row * 14 + Tables.R16B8[12].Top, Tables.R16B8[12].Right -
  Tables.R16B8[12].Left, 0,
  0, Items^[I].Name);
 Inc(Row);
end;
ErneuerFenster(13);
GFX.DrawBitmapText(Saboimage, 9, Tables.R16B8[13].Left, Tables.R16B8[13].Top, Tables.R16B8[13].Right -
  Tables.R16B8[13].Left, 0, 1,
  Items^[A.B65BA].Name);
ErneuerFenster(14);
GFX.DrawBitmapText(Saboimage, 9, Tables.R16B8[14].Left, Tables.R16B8[14].Top, Tables.R16B8[14].Right -
  Tables.R16B8[14].Left, 0, 1,
  Items^[A.B65BA].Description);
GFX.DrawBitmapText(Saboimage, 9, Tables.R16B8[14].Left, Tables.R16B8[14].Bottom - 56, Tables.R16B8[14].Right -
  Tables.R16B8[14].Left, 0, 1,
  C.Labels^[0]);
GFX.DrawBitmapText(Saboimage, 9, Tables.R16B8[14].Left, Tables.R16B8[14].Bottom - 42, Tables.R16B8[14].Right -
  Tables.R16B8[14].Left, 0, 1,
  Items^[A.B65BA].Description2);
GFX.DrawBitmapText(Saboimage, 9, Tables.R16B8[14].Left, Tables.R16B8[14].Bottom - 28, Tables.R16B8[14].Right -
  Tables.R16B8[14].Left, 0, 1,
  C.Labels^[1]);
GFX.DrawBitmapText(Saboimage, 9, Tables.R16B8[14].Left, Tables.R16B8[14].Bottom - 14, Tables.R16B8[14].Right -
  Tables.R16B8[14].Left, 0, 1,
  GFX.FormatScaledInteger(Items^[A.B65BA].Cost) + ' ' + R.Currency^);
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

procedure Proc5_33D0;
begin
end;

{ ADDRESS: MAIN 0x000533d0 }
procedure TSabowin.ErneuerFenster(I: ShortInt);
var Tables:TTableViews5 absolute SCHIRM.Data1600;
C: TSaboState5 absolute MAP.Pad65C0;
Src,Dest: Word;
begin
Src := C.B65C4.Canvas.Handle;
Dest := Saboimage.Canvas.Handle;
WinProcs.BitBlt(Dest, Tables.R16B8[I].Left, Tables.R16B8[I].Top, Tables.R16B8[I].Right - Tables.R16B8[I].Left,
  Tables.R16B8[I].Bottom -
  Tables.R16B8[I].Top, Src, Tables.R16B8[I].Left, Tables.R16B8[I].Top, $00CC0020);
end;

procedure Proc5_34A2;
begin
end;

{ ADDRESS: MAIN 0x000534a2 }
procedure TSabowin.FormShow;
var Tables:TTableViews5 absolute SCHIRM.Data1600;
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
SOUND.PlaySoundEffect(13);
end;

procedure Proc5_35EE;
begin
end;

{ ADDRESS: MAIN 0x000535ee }
procedure TSabowin.FormHide;
var C5: TStateC5 absolute MAP.Pad65C0;
begin
  SOUND.PlaySoundEffect($E);
  C5.B65C4.Free;
  C5.B65CC.Free;
end;

{$I-}
{ ADDRESS: MAIN 0x0005361f }
procedure LoadSabotageData;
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
MONITOR.LoadSabotageText;
for J := 0 to 0 do Flags[J] := 0;
A.B65BA := 0;
end;
{$I+}

{ ADDRESS: MAIN 0x000538f8 }
procedure FreeSabotageData;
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

{ ADDRESS: MAIN 0x0005394c }
procedure TSabowin.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var Tables:TTableViews5 absolute SCHIRM.Data1600;
C: TSaboState5 absolute MAP.Pad65C0;
A:TAuctionState5 absolute MAP.Pad653E;
begin
if (Shift = []) or (Shift = [ssShift]) then begin
 case Key of
  $1B,$20: begin TSabowin(C.Form).Hide;
DATEN.DeactivateModeButton(21);
DATEN.ActivateModeButton(22);
MAP.ActiveMapToolMode := 22; end;
  $26: if Tables.Order1730[A.B65BA] > 0 then begin
   Dec(A.B65BA); Textefestlegen; Saboimage.Refresh;
  end;
  $28: if Tables.Order1730[A.B65BA] < 8 then begin
   Inc(A.B65BA); Textefestlegen; Saboimage.Refresh;
  end;
  $0D: begin
   Malbuttonunpressed(6); Saboimage.Refresh; SOUND.PlaySoundEffect(10);
   MAP.ActiveMapToolMode := 21; MAP.B54FA := 1; TSabowin(C.Form).Hide;
  end;
 end;
end else if (Shift = [ssAlt]) and (Key = $73) then begin
 Key := $FF;
 TSabowin(C.Form).Hide;
DATEN.DeactivateModeButton(21);
DATEN.ActivateModeButton(22);
MAP.ActiveMapToolMode := 22;
end;
end;

{$F-}
{ ADDRESS: MAIN 0x00053a68 }
procedure TryLowerTerrainAtCursor(Actor:Byte);
var Cost:LongInt;
Flag:Word;
P:TPoint;
begin
BAUMENU.ReadCursorMapCellAbovePointer(P);
case Byte(DATEN.Pred7c) of
 0: Flag := MAP.LowerTerrainVertexWithCost(P.X,P.Y,Actor,Cost);
 1: Flag := MAP.LowerTerrainVertexWithCost(P.X - 1,P.Y,Actor,Cost);
 2: Flag := MAP.LowerTerrainVertexWithCost(P.X - 1,P.Y - 1,Actor,Cost);
 3: Flag := MAP.LowerTerrainVertexWithCost(P.X,P.Y - 1,Actor,Cost);
end;
MAP.Slots^[0].Kind := 0;
if Flag = 0 then begin
 SEG15.AdjustActorBalance(-Cost,Actor);
 GELDMENU.AddFinanceAccountValue($6A,-Cost,@GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
 GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
 ANIM.SpawnFloatingValueIndicator(LongInt(P),Cost);
 SOUND.PlaySoundEffect(31);
end else if Flag = 1 then GFX.ShowTileStatusMessage(MAP.W64BC,MAP.W64BA)
else GFX.ShowStatusMessage(Flag);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053b7c }
procedure TryRaiseTerrainAtCursor(Actor:Byte);
var Cost:LongInt;
Flag:Word;
P:TPoint;
begin
BAUMENU.ReadCursorMapCellAbovePointer(P);
case Byte(DATEN.Pred7c) of
 0: Flag := MAP.RaiseTerrainVertexWithCost(P.X,P.Y,Actor,Cost);
 1: Flag := MAP.RaiseTerrainVertexWithCost(P.X - 1,P.Y,Actor,Cost);
 2: Flag := MAP.RaiseTerrainVertexWithCost(P.X - 1,P.Y - 1,Actor,Cost);
 3: Flag := MAP.RaiseTerrainVertexWithCost(P.X,P.Y - 1,Actor,Cost);
end;
MAP.Slots^[0].Kind := 0;
if Flag = 0 then begin
 SEG15.AdjustActorBalance(-Cost,Actor);
 GELDMENU.AddFinanceAccountValue($6A,-Cost,@GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
 GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
 ANIM.SpawnFloatingValueIndicator(LongInt(P),Cost);
 SOUND.PlaySoundEffect(31);
end else if Flag = 1 then GFX.ShowTileStatusMessage(MAP.W64BC,MAP.W64BA)
else GFX.ShowStatusMessage(Flag);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053c90 }
procedure DemolishAtCursor(Actor:Byte);
var P:TPointValue5;
begin
BAUMENU.ReadCursorMapCell(P);
SEG15.DemolishTileOrBuilding(P.Value,Actor);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053cb1 }
procedure TryConstructionAtCursor(Actor:Byte);
var P:TPoint;
Flag:Word;
Cost:LongInt;
Mode6058:Byte absolute MAP.Pad6058;
begin
BAUMENU.ReadCursorMapCell(P);
Flag := GFX.ValidateTilePlacement(P.X,P.Y,Mode6058,Actor,Cost);
if Flag = 0 then begin
 SOUND.PlaySoundEffect(31);
 SEG15.PlaceConstruction(LongInt(P),Mode6058,Actor,11,Cost);
end else if Flag = 1 then GFX.ShowTileStatusMessage(MAP.W64BC,MAP.W64BA)
else GFX.ShowStatusMessage(Flag);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d25 }
procedure TryConstructionForMapTool9;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d2f }
procedure TryConstructionForMapTool10;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d39 }
procedure TryConstructionForMapTool11;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d43 }
procedure TryConstructionForMapTool12;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d4d }
procedure TryConstructionForMapTool13;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d57 }
procedure TryConstructionForMapTool14;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d61 }
procedure TryConstructionForMapTool15;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d6b }
procedure TryConstructionForMapTool17;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d75 }
procedure TryConstructionForMapTool18;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d7f }
procedure TryConstructionForMapTool19;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d89 }
procedure TryConstructionForMapTool20;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
{ ADDRESS: MAIN 0x00053d93 }
procedure RequestSelectedSabotageAtCursor;
var A: TAuctionState5 absolute MAP.Pad653E;
begin
BAUMENU.UpdateHoveredMapTile;
SOUND.RequestSabotageAtTile(1,A.B65BA,MAP.HoveredTileY,MAP.HoveredTileX);
end;
{$F+}

{ ADDRESS: MAIN 0x00053dd0 }
procedure ApplySelectedMapTool;
begin
case MAP.ActiveMapToolMode of
 6: TryRaiseTerrainAtCursor(1);
 7: TryLowerTerrainAtCursor(1);
 8: DemolishAtCursor(1);
 9: TryConstructionForMapTool9;
 10: TryConstructionForMapTool10;
 11: TryConstructionForMapTool11;
 12: TryConstructionForMapTool12;
 13: TryConstructionForMapTool13;
 14: TryConstructionForMapTool14;
 15: TryConstructionForMapTool15;
 16: begin end;
 17: TryConstructionForMapTool17;
 18: TryConstructionForMapTool18;
 19: TryConstructionForMapTool19;
 20: TryConstructionForMapTool20;
 21: RequestSelectedSabotageAtCursor;
end;
end;

{ ADDRESS: MAIN 0x00053e3a }
procedure WriteStateHook;
begin
end;

{ ADDRESS: MAIN 0x00053e41 }
procedure ReadStateHook(var StateFile: file);
begin
end;
{ Synthetic CallersInit5 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  native startup is HOLIDAY.DPR module guard/CreateForm/Run.
  Dummy nil arguments must never run. }
end.
