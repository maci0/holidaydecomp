unit highscor;
{ Reconstructed scaffold, holiday.exe code segment 8 (16070 bytes).
  This is form unit for Thighscoreform; the original kept its forms inside the segment's own  unit
  (docs/tree.md).
  Evidence: form Thighscoreform, 1 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

uses DATMENU, WinTypes, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN,
  SEG24;

type
  THighScoreCategory1Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory2Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory3Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory4Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory5Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory6Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCategory0Toggle = object(DATEN.TExtendedToggleCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreCloseButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreBackButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;
  THighScoreClearButton = object(DATEN.TButtonCallbacks)
    procedure Activate;virtual;
  end;

procedure Proc8_1853(P: Pointer);
procedure HideHighScoreWindow(var Window: TBlk8);
procedure Proc8_1BDF(S0, S1, S2: string; Score: LongInt; P: Pointer);
procedure RedrawHighScoreRows(Window: Pointer);
procedure Proc8_24A8(P: Pointer);
procedure Proc8_2517(P: Pointer);
procedure Proc8_2579(var P:TBlk8);
procedure Proc8_284C(P: Pointer);
procedure InitializeHighScoreWindow(var Window:TBlk8);
procedure Proc8_310A(P: PBlk8);
procedure Proc8_315C(P: Pointer);
procedure Proc8_3183(P: Pointer);


type
  Thighscoreform = class(TForm)
    Bild: TImage;
  private
    { shortcut: opaque private storage; name fields as accesses are recovered. }
    UnrecoveredState: array[0..2828] of Byte;
  published
    procedure BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
  end;

{$I HIGHSCOR.INC}

implementation

uses WinProcs, Dialogs, BACKGROU, SCHIRM, ENDE, GFX, MONITOR, SCHLUSS, SOUND, MAP;

{ ADDRESS: MAIN 0x00081853 }
procedure Proc8_1853;
var TempScore:LongInt; TempText:string; Pass,I:Integer; C:ShortInt;
begin
  for C := 0 to 6 do
    for Pass := 0 to 9 do
      for I := 0 to 8 do
        if PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I,C].L2A <
          PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I+1,C].L2A then begin
          TempScore := PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I,C].L2A;
          PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I,C].L2A := PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I+1,C].L2A;
          PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I+1,C].L2A := TempScore;
          TempText := PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I,C].F00;
          PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I,C].F00 := PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I+1,C].F00;
          PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I+1,C].F00 := TempText;
          TempText := PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I,C].F2E;
          PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I,C].F2E := PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I+1,C].F2E;
          PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I+1,C].F2E := TempText;
          TempText := PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I,C].F15;
          PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I,C].F15 := PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I+1,C].F15;
          PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I+1,C].F15 := TempText;
        end;
  Proc8_2517(@PByte8(HighscoreFormPtr)^);
end;

{ ADDRESS: MAIN 0x00081b5c }
procedure HideHighScoreWindow(var Window: TBlk8);
begin
  TControl(PPointer8(@MAP.Pad1751[4])^).Enabled := True;
  if Window.BC8C <> 0 then begin
    Window.BC8C := 0;
    TControl(PPointer8(@MAP.Pad6ED4[8])^).Enabled := True;
  end;
  TControl(HighscoreFormPtr).Enabled := False;
  TForm(@Window).Hide;
end;

{ ADDRESS: MAIN 0x00081ba5 }
procedure THighScoreBackButton.Activate;
begin
  HideHighScoreWindow(PBlk8(HighscoreFormPtr)^);
  Proc8_310A(PBlk8(@PByte8(HighscoreFormPtr)^));
end;

{ ADDRESS: MAIN 0x00081bc2 }
procedure THighScoreCloseButton.Activate;
begin
  HideHighScoreWindow(PBlk8(HighscoreFormPtr)^);
  Proc8_310A(PBlk8(@PByte8(HighscoreFormPtr)^));
end;

{ ADDRESS: MAIN 0x00081bdf }
procedure Proc8_1BDF(S0, S1, S2: string; Score: LongInt; P: Pointer);
begin
  G6EE8 := DATEN.Pair006E[0];
  PScoreTable8(PPointer8(@MAP.Pad174C)^)^[9, ShortInt(G6EE8)].L2A := Score;
  PScoreTable8(PPointer8(@MAP.Pad174C)^)^[9, ShortInt(G6EE8)].F00 := S0;
  PScoreTable8(PPointer8(@MAP.Pad174C)^)^[9, ShortInt(G6EE8)].F15 := S1;
  PScoreTable8(PPointer8(@MAP.Pad174C)^)^[9, ShortInt(G6EE8)].F2E := S2;
  Proc8_1853(@PByte8(P)^);
end;

{ ADDRESS: MAIN 0x00081ca7 }
procedure THighScoreClearButton.Activate;
var I: Integer;
begin
  for I := 0 to 9 do begin
    PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I, ShortInt(G6EE8)].L2A := 0;
    PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I, ShortInt(G6EE8)].F00 := '';
    PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I, ShortInt(G6EE8)].F15 := '';
    PScoreTable8(PPointer8(@MAP.Pad174C)^)^[I, ShortInt(G6EE8)].F2E := '';
  end;
  Proc8_2517(@PByte8(HighscoreFormPtr)^);
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
end;

{ ADDRESS: MAIN 0x00081d49 }
procedure RedrawHighScoreRows(Window:Pointer);
var ReservedDC:Word; RowIndex:Integer;
begin
 WinProcs.BitBlt(TImage(POuter8(Window)^.F17C).Canvas.Handle,0,$30,$280,$A0,
  TBitmap(PBlk8(Window)^.FC88).Canvas.Handle,0,$30,$00CC0020);
 for RowIndex:=0 to 9 do begin
  if RowIndex<>9 then GFX.DrawBitmapText(POuter8(Window)^.F17C,9,0,RowIndex*16+$30,$80,0,1,IntToStr(RowIndex+1))
  else GFX.DrawBitmapText(POuter8(Window)^.F17C,9,0,RowIndex*16+$30,$80,0,1,'...');
  GFX.DrawBitmapText(POuter8(Window)^.F17C,9,$80,RowIndex*16+$30,$80,0,1,
   PScoreTable8(PPointer8(@MAP.Pad174C)^)^[RowIndex,ShortInt(MAP.G6EE8)].F00);
  GFX.DrawBitmapText(POuter8(Window)^.F17C,9,$100,RowIndex*16+$30,$80,0,1,
   PScoreTable8(PPointer8(@MAP.Pad174C)^)^[RowIndex,ShortInt(MAP.G6EE8)].F15);
  GFX.DrawBitmapText(POuter8(Window)^.F17C,9,$180,RowIndex*16+$30,$80,0,1,
   IntToStr(PScoreTable8(PPointer8(@MAP.Pad174C)^)^[RowIndex,ShortInt(MAP.G6EE8)].L2A));
  GFX.DrawBitmapText(POuter8(Window)^.F17C,9,$200,RowIndex*16+$30,$80,0,1,
   PScoreTable8(PPointer8(@MAP.Pad174C)^)^[RowIndex,ShortInt(MAP.G6EE8)].F2E);
 end;
end;

{ ADDRESS: MAIN 0x00081f38 }
procedure THighScoreCategory1Toggle.Activate;
begin
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[1])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[2])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[3])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[4])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[5])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[6])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  G6EE8 := 1;
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
end;

{ ADDRESS: MAIN 0x00081ffd }
procedure THighScoreCategory2Toggle.Activate;
begin
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[0])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[2])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[3])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[4])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[5])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[6])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  G6EE8 := 2;
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
end;

{ ADDRESS: MAIN 0x000820c2 }
procedure THighScoreCategory3Toggle.Activate;
begin
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[0])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[1])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[3])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[4])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[5])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[6])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  G6EE8 := 3;
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
end;

{ ADDRESS: MAIN 0x00082187 }
procedure THighScoreCategory4Toggle.Activate;
begin
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[0])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[1])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[2])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[4])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[5])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[6])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  G6EE8 := 4;
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
end;

{ ADDRESS: MAIN 0x0008224c }
procedure THighScoreCategory5Toggle.Activate;
begin
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[0])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[1])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[2])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[3])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[5])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[6])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  G6EE8 := 5;
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
end;

{ ADDRESS: MAIN 0x00082311 }
procedure THighScoreCategory6Toggle.Activate;
begin
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[0])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[1])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[2])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[3])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[4])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[6])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  G6EE8 := 6;
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
end;

{ ADDRESS: MAIN 0x000823d6 }
procedure THighScoreCategory0Toggle.Activate;
begin
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[0])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[1])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[2])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[3])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[4])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  SEG24.PBitmapToggle(@PHLad8(HighscoreFormPtr)^.Items[5])^.ClearSelection(Pointer(PHLad8(HighscoreFormPtr)^.L17C));
  G6EE8 := 0;
  RedrawHighScoreRows(@PByte8(HighscoreFormPtr)^);
end;

{ ADDRESS: MAIN 0x000824a8 }
procedure Proc8_24A8;
var F: file; IoStatus: Integer;
begin
  {$I-}
  Assign(F, PString8(@MAP.TileAnchorA[$150])^ + 'highscor.wav');
  Reset(F, 1);
  BlockRead(F, PByte8(PPointer8(@MAP.Pad174C)^)^, $1252);
  IoStatus := IOResult;
  Close(F);
  {$I+}
end;

{ ADDRESS: MAIN 0x00082517 }
procedure Proc8_2517;
var F: file; IoStatus: Integer;
begin
  {$I-}
  Assign(F, PString8(@MAP.TileAnchorA[$150])^ + 'highscor.wav');
  Rewrite(F, 1);
  BlockWrite(F, PByte8(PPointer8(@MAP.Pad174C)^)^, $1252);
  IoStatus := IOResult;
  Close(F);
  {$I+}
end;

{ ADDRESS: MAIN 0x00082579 }
procedure Proc8_2579(var P:TBlk8);
begin
 InitializeHighScoreWindow(P);
 TForm(@P).Top:=(Integer(MAP.W54FE)-TForm(@P).Height) div 2;
 TForm(@P).Left:=(Integer(MAP.W54FC)-TForm(@P).Width) div 2;
 TImage(POuter8(@P)^.F17C).Canvas.Draw(0,0,TBitmap(P.FC88));
 PScrollVmt8(@PScoreBytes8(@P)^[$190])^.Show(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$2A6])^.Show(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$3BC])^.Show(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$4D2])^.Show(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$5EC])^.Show(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$706])^.Show(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$820])^.Show(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$93A])^.Show(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$A54])^.Show(POuter8(@P)^.F17C);
 PScrollVmt8(@PScoreBytes8(@P)^[$B6E])^.Show(POuter8(@P)^.F17C);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,1,16,0,624,0,1,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[0]);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,9,0,220,640,0,1,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[3]);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,11,0,32,128,0,1,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[11]);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,11,128,32,128,0,1,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[12]);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,11,256,32,128,0,1,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[13]);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,11,384,32,128,0,1,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[14]);
 GFX.DrawBitmapText(POuter8(@P)^.F17C,11,512,32,128,0,1,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[15]);
 RedrawHighScoreRows(@POuter8(@P)^);
 TImage(POuter8(@P)^.F17C).Refresh;
 TForm(MAP.HighscoreFormPtr).Show;
 TForm(@P).Enabled:=True;
 P.BC8C:=0;
end;

{ ADDRESS: MAIN 0x0008284c }
procedure Proc8_284C(P: Pointer);
var
  F: Text;
  S: string;
  IoStatus: Integer;
begin
  {$I-}
  Assign(F, PString8(@MAP.AuktionTxt)^ + 'highscor.txt');
  Reset(F);
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[0] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[1] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[2] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[3] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[4] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[5] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[6] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[7] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[8] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[9] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[10] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[11] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[12] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[13] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[14] := S;
  ReadLn(F, S);
  PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[15] := S;
  IoStatus := IOResult;
  Close(F);
  {$I+}
end;

{ ADDRESS: MAIN 0x00082bf0 }
procedure InitializeHighScoreWindow(var Window:TBlk8);
var ReservedFrameWords:array[0..2]of Word;
begin
 Proc8_1853(@Window);
 Window.FC88:=TBitmap.Create;
 Window.F180:=TBitmap.Create;
 Window.F184:=TBitmap.Create;
 Window.F188:=TBitmap.Create;
 Window.F18C:=TBitmap.Create;
 TBitmap(Window.FC88).LoadFromFile(PString8(@MAP.G4F98)^+'highscor.bmp');
 TBitmap(Window.F180).LoadFromFile(PString8(@MAP.G4F98)^+'highbu.bmp');
 TBitmap(Window.F184).LoadFromFile(PString8(@MAP.G4F98)^+'highbupr.bmp');
 TBitmap(Window.F188).LoadFromFile(PString8(@MAP.G4F98)^+'strakn.bmp');
 TBitmap(Window.F18C).LoadFromFile(PString8(@MAP.G4F98)^+'straknpr.bmp');
 PNativeHighScoreCloseButton(@PScoreBytes8(@Window)^[$190])^.Initialize(
  @Window.F180,@Window.F184,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[1],9,528,265,100,20);
 PNativeHighScoreBackButton(@PScoreBytes8(@Window)^[$2A6])^.Initialize(
  @MAP.ShutdownObjects[0],@MAP.ShutdownObjects[1],'',9,0,0,16,16);
 PNativeHighScoreClearButton(@PScoreBytes8(@Window)^[$3BC])^.Initialize(
  @Window.F180,@Window.F184,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[2],9,421,265,
  100,20);
 PNativeHighScoreCategory1Toggle(@PScoreBytes8(@Window)^[$4D2])^.Initialize(
  @Window.F188,@Window.F18C,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[4],0,9,10,8,
  237,160,16);
 PNativeHighScoreCategory2Toggle(@PScoreBytes8(@Window)^[$5EC])^.Initialize(
  @Window.F188,@Window.F18C,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[5],0,9,10,8,
  257,160,16);
 PNativeHighScoreCategory3Toggle(@PScoreBytes8(@Window)^[$706])^.Initialize(
  @Window.F188,@Window.F18C,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[6],0,9,10,8,
  277,160,16);
 PNativeHighScoreCategory4Toggle(@PScoreBytes8(@Window)^[$820])^.Initialize(
  @Window.F188,@Window.F18C,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[7],0,9,10,
  192,237,160,16);
 PNativeHighScoreCategory5Toggle(@PScoreBytes8(@Window)^[$93A])^.Initialize(
  @Window.F188,@Window.F18C,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[8],0,9,10,
  192,257,160,16);
 PNativeHighScoreCategory6Toggle(@PScoreBytes8(@Window)^[$A54])^.Initialize(
  @Window.F188,@Window.F18C,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[9],0,9,10,
  192,277,160,16);
 PNativeHighScoreCategory0Toggle(@PScoreBytes8(@Window)^[$B6E])^.Initialize(
  @Window.F188,@Window.F18C,PFileRows8(PPointer8(@MAP.Pad1751[0])^)^[10],0,9,10,
  392,237,160,16);
 TForm(@Window).Height:=300;TForm(@Window).Width:=640;
 TImage(POuter8(@Window)^.F17C).Height:=300;
 TImage(POuter8(@Window)^.F17C).Width:=640;
 TImage(POuter8(@Window)^.F17C).Top:=0;
 TImage(POuter8(@Window)^.F17C).Left:=0;
 TForm(@Window).Top:=(Integer(MAP.W54FE)-TForm(@Window).Height) div 2;
 TForm(@Window).Left:=(Integer(MAP.W54FC)-TForm(@Window).Width) div 2;
 case DATEN.G006E of
  0:begin
   PScoreBytes8(@Window)^[$C7D]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$B6E])^.Reserved08;
  end;
  1:begin
   PScoreBytes8(@Window)^[$5E1]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$4D2])^.Reserved08;
  end;
  2:begin
   PScoreBytes8(@Window)^[$6FB]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$5EC])^.Reserved08;
  end;
  3:begin
   PScoreBytes8(@Window)^[$815]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$706])^.Reserved08;
  end;
  4:begin
   PScoreBytes8(@Window)^[$92F]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$820])^.Reserved08;
  end;
  5:begin
   PScoreBytes8(@Window)^[$A49]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$93A])^.Reserved08;
  end;
  6:begin
   PScoreBytes8(@Window)^[$B63]:=1;
   PScrollVmt8(@PScoreBytes8(@Window)^[$A54])^.Reserved08;
  end;
 end;
end;

{ ADDRESS: MAIN 0x0008310a }
procedure Proc8_310A(P: PBlk8);
begin
  TObject(P^.FC88).Free;
  TObject(P^.F180).Free;
  TObject(P^.F184).Free;
  TObject(P^.F188).Free;
  TObject(P^.F18C).Free;
end;

{ ADDRESS: MAIN 0x0008315c }
procedure Proc8_315C(P: Pointer);
begin
  FreeMem(PPointer8(@MAP.Pad1751[0])^, $1000);
  FreeMem(PPointer8(@MAP.Pad174C)^, $1252);
end;

{ ADDRESS: MAIN 0x00083183 }
procedure Proc8_3183(P: Pointer);
begin
  GetMem(PPointer8(@MAP.Pad1751[0])^, $1000);
  GetMem(PPointer8(@MAP.Pad174C)^, $1252);
  Proc8_284C(@PByte8(P)^);
  Proc8_24A8(@PByte8(P)^);
end;

{ ADDRESS: MAIN 0x000831bc }
procedure Thighscoreform.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type PButton8 = ^TBitmapButton;
begin
  if (ssLeft in Shift) and
    (PButton8(@PScoreBytes8(Self)^[$190])^.HandleMouseDown(X, Y, POuter8(Self)^.F17C) or
     PButton8(@PScoreBytes8(Self)^[$2A6])^.HandleMouseDown(X, Y, POuter8(Self)^.F17C) or
     PButton8(@PScoreBytes8(Self)^[$3BC])^.HandleMouseDown(X, Y, POuter8(Self)^.F17C) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$4D2]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$5EC]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$706]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$820]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$93A]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$A54]) or
     SEG24.SelectBitmapToggleAtPoint(X, Y, POuter8(Self)^.F17C, PScoreBytes8(Self)^[$B6E])) then
    TImage(POuter8(Self)^.F17C).Refresh;
end;

{ ADDRESS: MAIN 0x00083347 }
procedure Thighscoreform.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type PButton8 = ^TBitmapButton;
begin
  if PButton8(@PScoreBytes8(Self)^[$190])^.HandleMouseUp(X, Y, POuter8(Self)^.F17C) or
     PButton8(@PScoreBytes8(Self)^[$2A6])^.HandleMouseUp(X, Y, POuter8(Self)^.F17C) or
     PButton8(@PScoreBytes8(Self)^[$3BC])^.HandleMouseUp(X, Y, POuter8(Self)^.F17C) then
    TImage(POuter8(Self)^.F17C).Refresh;
end;
end.
