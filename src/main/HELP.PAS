unit Help;
{ Pascal reconstruction of German code segment 8 (16070 bytes).
  Role: form THelpform (component count 1).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

{$IFDEF ENGLISH}
uses DATVIEWS, WinTypes, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils;
{$ELSE}
uses DATMENU, WinTypes, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN,
  UIBASE;
{$ENDIF}

procedure CollapseControlHeight(const Control: TControl);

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
  end;

implementation

{$IFDEF ENGLISH}
uses {$IFDEF HD}HDVIEW, {$ENDIF}
  WINPROCS, DIALOGS, ABRECHNE, BACKGROU, DATEN, SCHIRM, ENDE, GFX, DATMENU, MONITOR, ANIM,
  SOUND, MAP, UIBASE;
{$ELSE}
uses WinProcs, Dialogs, BACKGROU, SCHIRM, ENDE, GFX, MONITOR, ANIM, SOUND, MAP;
{$ENDIF}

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
{$IFDEF HD}
  PrepareScaledBitmap(Bild);
  ScaleImage(Bild);
  Width := Bild.Width;
{$ENDIF}
  Height := 0;
  Show;
end;

{ ADDRESS: MAIN 0x00083db1 }
procedure THelpform.ReleaseContextHintBitmap;
begin
  HintBitmap.Free;
end;

{ ADDRESS: MAIN 0x00083dc7 }
procedure THelpform.ShowContextHint(X, Y: Integer; Kind: ShortInt);
begin
  if (Height = 0) or (HintKind <> Kind) then
  begin
    HintKind := Kind;
{$IFDEF HD}
    LogicalCanvas(Bild).Draw(0, 0, HintBitmap);
{$ELSE}
    Bild.Canvas.Draw(0, 0, HintBitmap);
{$ENDIF}
    GFX.DrawBitmapText(Bild, 9, 0, 1, 150, 1, TextAlignCenter,
      DATEN.PContextHintRows(MAP.ContextHints)^[Kind]);
    Top := Integer(GFX.MinInt32(LongInt(Y), LongInt(Integer(MAP.DisplayHeight) -
      {$IFDEF HD}Bild.Height{$ELSE}16{$ENDIF})));
    Left := Integer(GFX.MinInt32(LongInt(X), LongInt(Integer(MAP.DisplayWidth) - Width)));
    Enabled := False;
    Height := {$IFDEF HD}Bild.Height{$ELSE}16{$ENDIF};
    BringToFront;
  end;
  DATEN.UnusedHelpSetting := 10;
end;

{ ADDRESS: MAIN 0x00083ead }
procedure CollapseControlHeight(const Control: TControl);
begin
  if Control.Height <> 0 then Control.Height := 0;
end;
end.
