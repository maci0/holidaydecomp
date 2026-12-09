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

procedure InitializeContextHintWindow(HintForm: PImageBitmapFormView);
procedure ReleaseContextHintBitmap(HintForm: PImageBitmapFormView);
procedure ShowContextHint(X, Y: Integer; Kind: ShortInt; var HintForm: TImageBitmapFormView);
procedure CollapseControlHeight(const Control: TControl);

type
  THelpform = class(TForm)
    Bild: TImage;
  private
    HintBitmap: TBitmap;
    HintKind: ShortInt;
  end;

implementation

{$IFDEF ENGLISH}
uses WINPROCS, DIALOGS, ABRECHNE, BACKGROU, DATEN, SCHIRM, ENDE, GFX, DATMENU, MONITOR, ANIM,
  SOUND, MAP, UIBASE;
{$ELSE}
uses WinProcs, Dialogs, BACKGROU, SCHIRM, ENDE, GFX, MONITOR, ANIM, SOUND, MAP;
{$ENDIF}

{ ADDRESS: MAIN 0x00083d02 }
procedure InitializeContextHintWindow(HintForm: PImageBitmapFormView);
begin
  THelpform(HintForm).HintBitmap := TBitmap.Create;
  THelpform(HintForm).HintBitmap.LoadFromFile(MAP.BitmapDirectory + 'Help.bmp');
  with THelpform(HintForm).Bild do
  begin
    Top := 0;
    Left := 0;
    Width := 150;
    Height := 16;
  end;
  TForm(HintForm).Width := 150;
  TForm(HintForm).Height := 0;
  TForm(HintForm).Show;
end;

{ ADDRESS: MAIN 0x00083db1 }
procedure ReleaseContextHintBitmap(HintForm: PImageBitmapFormView);
begin
  THelpform(HintForm).HintBitmap.Free;
end;

{ ADDRESS: MAIN 0x00083dc7 }
procedure ShowContextHint(X, Y: Integer; Kind: ShortInt; var HintForm: TImageBitmapFormView);
begin
  if (TForm(@HintForm).Height = 0) or (THelpform(@HintForm).HintKind <> Kind) then
  begin
    THelpform(@HintForm).HintKind := Kind;
    THelpform(@HintForm).Bild.Canvas.Draw(0, 0, THelpform(@HintForm).HintBitmap);
    GFX.DrawBitmapText(Pointer(THelpform(@HintForm).Bild), 9, 0, 1, 150, 1, 1,
      DATEN.PContextHintRows(MAP.ContextHints)^[Kind]);
    TForm(@HintForm).Top := Integer(GFX.MinInt32(LongInt(Y), LongInt(Integer(MAP.DisplayHeight) - 16)));
    TForm(@HintForm).Left := Integer(GFX.MinInt32(LongInt(X), LongInt(Integer(MAP.DisplayWidth) - TForm(@HintForm).Width)));
    TForm(@HintForm).Enabled := False;
    TForm(@HintForm).Height := 16;
    TControl(@HintForm).BringToFront;
  end;
  DATEN.UnresolvedHelpSetting := 10;
end;

{ ADDRESS: MAIN 0x00083ead }
procedure CollapseControlHeight(const Control: TControl);
begin
  if Control.Height <> 0 then Control.Height := 0;
end;

end.
