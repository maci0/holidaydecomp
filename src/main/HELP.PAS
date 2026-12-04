unit Help;
{ Reconstructed scaffold, holiday.exe code segment 8 (16070 bytes).
  This is form unit for THelpform; the original kept its forms inside the segment's own  unit
  (docs/tree.md).
  Evidence: form THelpform, 1 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Recovered free bodies are listed in the
  implementation; the other bodies are not recovered. }
{$F+}
interface

{$IFDEF ENGLISH}
uses DATVIEWS, WinTypes, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils;
{$ELSE}
uses DATMENU, WinTypes, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN,
  UIBASE;
{$ENDIF}


procedure InitializeContextHintWindow(P: PBitmapForm8);
procedure ReleaseContextHintBitmap(P: PScoreBitmapView);
procedure ShowContextHint(X, Y: Integer; Kind: ShortInt; var P: TBitmapForm8);
procedure CollapseControlHeight(const Control:TControl);


type
  THelpform = class(TForm)
    Bild: TImage;
  private
    { shortcut: opaque private storage; name fields as accesses are recovered. }
    UnrecoveredState: array[0..4] of Byte;
  end;

implementation

{$IFDEF ENGLISH}
uses WINPROCS, DIALOGS, ABRECHNE, BACKGROU, DATEN, SCHIRM, ENDE, GFX, DATMENU, MONITOR, ANIM,
  SOUND, MAP, UIBASE;
{$ELSE}
uses WinProcs, Dialogs, BACKGROU, SCHIRM, ENDE, GFX, MONITOR, ANIM, SOUND, MAP;
{$ENDIF}


{ ADDRESS: MAIN 0x00083d02 }
procedure InitializeContextHintWindow(P: PBitmapForm8);
begin
 P^.Bitmap:=TBitmap.Create;
 P^.Bitmap.LoadFromFile(MAP.BitmapDirectory + 'Help.bmp');
 with P^.Image do begin
  Top:=0;
  Left:=0;
  Width:=150;
  Height:=16;
 end;
 TForm(P).Width:=150;
 TForm(P).Height:=0;
 TForm(P).Show;
end;

{ ADDRESS: MAIN 0x00083db1 }
procedure ReleaseContextHintBitmap(P: PScoreBitmapView);
begin
  TObject(P^.PrimaryBitmap).Free;
end;

{ ADDRESS: MAIN 0x00083dc7 }
procedure ShowContextHint(X,Y:Integer;Kind:ShortInt;var P:TBitmapForm8);
begin
 if (TForm(@P).Height=0) or (P.Flag<>Kind) then begin
 P.Flag:=Kind;
 P.Image.Canvas.Draw(0,0,P.Bitmap);
 GFX.DrawBitmapText(PMenuImageView(@P)^.Image,9,0,1,150,1,1,PContextHintRows(MAP.ContextHints)^[Kind]);
 TForm(@P).Top:=Integer(GFX.MinInt32(LongInt(Y),LongInt(Integer(MAP.DisplayHeight)-16)));
 TForm(@P).Left:=Integer(GFX.MinInt32(LongInt(X),LongInt(Integer(MAP.DisplayWidth)-TForm(@P).Width)));
 TForm(@P).Enabled:=False;
 TForm(@P).Height:=16;
 TControl(@P).BringToFront;
 end;
 PWordValue(@DATEN.UnresolvedHelpSettingBytes)^:=10;
end;

{ ADDRESS: MAIN 0x00083ead }
procedure CollapseControlHeight(const Control:TControl);
begin
  if Control.Height<>0 then Control.Height:=0;
end;

end.
