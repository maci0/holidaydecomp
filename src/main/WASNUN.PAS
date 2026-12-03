unit Wasnun;
{ Reconstructed scaffold, holiday.exe code segment 8 (16070 bytes).
  This is form unit for TWasNunForm; the original kept its forms inside the segment's own  unit
  (docs/tree.md).
  Evidence: form TWasNunForm, 1 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Recovered free bodies are listed in the
  implementation; the other bodies are not recovered. }
{$F+}
interface

uses DATMENU, WinTypes, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN,
  SEG24;

procedure LoadProgressMessages(P: PRec8);
procedure InitializeProgressWindow(var P: TRec8);
procedure FreeProgressMessageBuffer(P: PRec8);
procedure ShowProgressMessage(A0: ShortInt; A1: PRec8);
procedure UpdateProgressPercent(A0: Word; A1: Pointer);
procedure DrawProgressWindow(A0: string; A1: Word; var A2: TRec8);
procedure Far15E7(A0, A1: Pointer; A2: Word);
function Far0E60(A0, A1: Word; A2: Pointer; var A3): Pointer;
procedure Far1B39(A0: Pointer);
procedure ShowProgressWindow(var P: TRec8);
procedure HideProgressWindow(P: PRec8);


type
  TWasNunForm = class(TForm)
    Bild: TImage;
  private
    { shortcut: opaque private storage; name fields as accesses are recovered. }
    UnrecoveredState: array[0..296] of Byte;
  end;

implementation

uses WinProcs, Dialogs, BACKGROU, SCHIRM, ENDE, GFX, MONITOR, PAUSE, SOUND, MAP;

procedure Far15E7(A0, A1: Pointer; A2: Word);
begin
end;

function Far0E60(A0, A1: Word; A2: Pointer; var A3): Pointer;
begin
end;

procedure Far1B39(A0: Pointer);
begin
end;

{ ADDRESS: MAIN 0x000834af }
procedure LoadProgressMessages(P: PRec8);
var
  I: ShortInt;
  F: Text;
  S: string;
begin
  {$I-}
  Assign(F, PString8(@MAP.AuktionTxt)^ + 'WasNun.txt');
  Reset(F);
  for I := 0 to 3 do begin
    ReadLn(F, S);
    PGrid8(P^.Buf)^[I] := S;
  end;
  Close(F);
  {$I+}
end;

{ ADDRESS: MAIN 0x0008355f }
procedure InitializeProgressWindow(var P: TRec8);
begin
 GetMem(P.Buf,$400);
 LoadProgressMessages(@P);
 P.P286:=TBitmap.Create;
 P.Bitmap28A:=TBitmap.Create;
 P.Bitmap28E:=TBitmap.Create;
 TBitmap(P.P286).LoadFromFile(PString8(@MAP.G4F98)^+'WasNun.bmp');
 TBitmap(P.Bitmap28A).LoadFromFile(PString8(@MAP.G4F98)^+'Prozent.bmp');
 TBitmap(P.Bitmap28E).LoadFromFile(PString8(@MAP.G4F98)^+'Prozentp.bmp');
 SEG24.PNativeProgressPercentIndicator(@P.Sub292)^.Initialize(@P.Bitmap28A,@P.Bitmap28E,50,60,100,20);
 P.F182:='';
 P.W180:=0;
 with TImage(P.F17C) do begin Height:=100;Width:=200;Top:=0;Left:=0;end;
 TForm(@P).Height:=TImage(P.F17C).Height;
 TForm(@P).Width:=TImage(P.F17C).Width;
 TForm(@P).Top:=(Integer(MAP.W54FE)-TForm(@P).Height) div 2;
 TForm(@P).Left:=(Integer(MAP.W54FC)-TForm(@P).Width) div 2;
end;

{ ADDRESS: MAIN 0x0008372c }
procedure FreeProgressMessageBuffer(P: PRec8);
begin
  FreeMem(P^.Buf, $400);
end;

{ ADDRESS: MAIN 0x00083748 }
procedure ShowProgressMessage(A0: ShortInt; A1: PRec8);
begin
  DrawProgressWindow(PGrid8(A1^.Buf)^[A0], 0, A1^);
end;

{ ADDRESS: MAIN 0x0008376e }
procedure UpdateProgressPercent(A0: Word; A1: Pointer);
var
  Saved: LongInt;
begin
  DrawProgressWindow(PRec8(A1)^.F182, A0, PRec8(A1)^);
  Saved := BACKGROU.THintergrund(MAP.BackgroundFormPtr).Timer1.Tag;
  BACKGROU.THintergrund(MAP.BackgroundFormPtr).Timer1.Tag := 0;
  Application.ProcessMessages;
  BACKGROU.THintergrund(MAP.BackgroundFormPtr).Timer1.Tag := Saved;
end;

{ ADDRESS: MAIN 0x000837d8 }
procedure DrawProgressWindow(A0: string; A1: Word; var A2: TRec8);
begin
  A2.W180 := A1;
  A2.F182 := A0;
  TImage(A2.F17C).Canvas.Draw(0, 0, TBitmap(A2.P286));
  A2.L2A5 := Integer(A2.W180);
  PScrollVmt8(@A2.Sub292)^.Draw(A2.F17C);
  DrawBitmapText(A2.F17C, 9, 0, $15, A2.W22, 1, 1, A2.F182);
  TImage(A2.F17C).Refresh;
end;

{ ADDRESS: MAIN 0x000838a1 }
procedure ShowProgressWindow(var P: TRec8);
begin
 InitializeProgressWindow(P);
 TImage(P.F17C).Canvas.Draw(0,0,TBitmap(P.P286));
 PScrollVmt8(@P.Sub292)^.Show(Pointer(P.F17C));
 DrawProgressWindow('',0,P);
 TForm(@P).Show;
end;

{ ADDRESS: MAIN 0x0008390f }
procedure HideProgressWindow(P: PRec8);
begin
  TForm(P).Hide;
  FreeProgressMessageBuffer(@P^);
end;
end.
