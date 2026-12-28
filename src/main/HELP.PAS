unit Help;
{ Pascal reconstruction of German code segment 8 (16070 bytes).
  Role: form THelpform (component count 1).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

{$IFDEF EXPANDED}
uses WinTypes, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils;
{$ELSE}
uses DATMENU, WinTypes, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN,
  UIBASE;
{$ENDIF}

type
  THelpform = class(TForm)
    Bild: TImage;
  private
    HintBitmap: TBitmap;
    HintKind: ShortInt;
  public
    procedure InitializeContextHintWindow;
    procedure ReleaseContextHintBitmap;
    procedure ShowContextHint(X, Y: Integer; Kind: ShortInt);
    procedure CollapseControlHeight;
  end;

implementation

{$IFDEF EXPANDED}
uses {$IFDEF PLUS}PLUSVIEW, {$ENDIF}
  WINPROCS, DIALOGS, ABRECHNE, BACKGROU, DATEN, SCHIRM, ENDE, GFX, DATMENU, MONITOR, ANIM,
  SOUND, MAP, UIBASE;
{$ELSE}
uses WinProcs, Dialogs, BACKGROU, SCHIRM, ENDE, GFX, MONITOR, ANIM, SOUND, MAP;
{$ENDIF}

{ ADDRESS: ENGLISH 0x00003e00 }
{ ADDRESS: ERWEITERT 0x00003e00 }
{ ADDRESS: MAIN 0x00083d02 }
procedure THelpform.InitializeContextHintWindow;
begin
  HintBitmap := Graphics.TBitmap.Create;
  HintBitmap.LoadFromFile(MAP.BitmapDirectory + 'Help.bmp');
  with Bild do
  begin
    Top := 0;
    Left := 0;
    Width := 150;
    Height := 16;
  end;
  Width := 150;
{$IFDEF PLUS}
  PrepareScaledBitmap(Bild);
  ScaleImage(Bild);
  Width := Bild.Width;
{$ENDIF}
  Height := 0;
  Show;
end;

{ ADDRESS: ENGLISH 0x00003eaf }
{ ADDRESS: ERWEITERT 0x00003eaf }
{ ADDRESS: MAIN 0x00083db1 }
procedure THelpform.ReleaseContextHintBitmap;
begin
  HintBitmap.Free;
end;

{ ADDRESS: ENGLISH 0x00003ec5 }
{ ADDRESS: ERWEITERT 0x00003ec5 }
{ ADDRESS: MAIN 0x00083dc7 }
procedure THelpform.ShowContextHint(X, Y: Integer; Kind: ShortInt);
begin
  if (Height = 0) or (HintKind <> Kind) then
  begin
    HintKind := Kind;
{$IFDEF PLUS}
    LogicalCanvas(Bild).Draw(0, 0, HintBitmap);
{$ELSE}
    Bild.Canvas.Draw(0, 0, HintBitmap);
{$ENDIF}
    GFX.DrawBitmapText(Bild, GFX.FontBody, 0, 1, 150, 1, TextAlignCenter,
      DATEN.PContextHintRows(MAP.ContextHints)^[Kind]);
    Top := Integer(GFX.MinInt32(LongInt(Y), LongInt(Integer(MAP.DisplayHeight) -
      {$IFDEF PLUS}Bild.Height{$ELSE}16{$ENDIF})));
    Left := Integer(GFX.MinInt32(LongInt(X), LongInt(Integer(MAP.DisplayWidth) - Width)));
    Enabled := False;
    Height := {$IFDEF PLUS}Bild.Height{$ELSE}16{$ENDIF};
    BringToFront;
  end;
  DATEN.UnusedHelpSetting := 10;
end;

{ ADDRESS: ENGLISH 0x00003fab }
{ ADDRESS: ERWEITERT 0x00003fab }
{ ADDRESS: MAIN 0x00083ead }
procedure THelpform.CollapseControlHeight;
begin
  if Height <> 0 then Height := 0;
end;
end.
