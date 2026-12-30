unit Credit;
{ Pascal reconstruction of German code segment 6 (16269 bytes).
  Role: form TCreditform (component count 1).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, GFX, DATEN, UIBASE;

type
  TCreditCloseButton = object(DATEN.TButtonCallbacks)
    procedure Activate; virtual;
  end;

  TCreditform = class(TForm)
    Bild: TImage;
  private
    CreditBackgroundBitmap, CreditButtonBitmap, CreditPressedButtonBitmap: Graphics.TBitmap;
    CreditCloseButton, CreditCornerCloseButton: TCreditCloseButton;
  public
    procedure ShowCredits;
    procedure CloseCredits;
  published
    procedure BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  end;

const
  CreditCloseButtonVMTAnchor: packed record end = ();
type
  PNativeCreditCloseButton = ^TNativeCreditCloseButton;
  TNativeCreditCloseButton = object(TCreditCloseButton) end;

var
  CreditCloseButtonVMT: UIBASE.TControlVMT7 absolute CreditCloseButtonVMTAnchor;

implementation

{$IFDEF EXPANDED}
uses {$IFDEF PLUS}PLUSVIEW, {$ENDIF}
  WINPROCS, WINTYPES, WASNUN, INFOBOXU, KOMPASS, LADEN, OPTIONEN, ANIM, OBJEKT, SOUND, MAP;
{$ELSE}
uses WinProcs, WinTypes, INFOBOXU, KOMPASS, LADEN, OPTIONEN, WASNUN, OBJEKT, MAP;
{$ENDIF}

{ ADDRESS: ENGLISH 0x000738f2 }
{ ADDRESS: ERWEITERT 0x000738f2 }
{ ADDRESS: MAIN 0x00063c0f }
procedure TCreditCloseButton.Activate;
begin
  TCreditform(MAP.CreditFormPtr).CloseCredits;
end;

{ ADDRESS: ENGLISH 0x00073925 }
{ ADDRESS: ERWEITERT 0x00073925 }
{ ADDRESS: MAIN 0x00063c42 }
procedure TCreditform.ShowCredits;
begin
  CreditBackgroundBitmap := Graphics.TBitmap.Create;
  CreditButtonBitmap := Graphics.TBitmap.Create;
  CreditPressedButtonBitmap := Graphics.TBitmap.Create;
{$IFDEF PLUS}
  if MAP.GermanRetailMedia then
    CreditBackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'credits.bmp')
  else
    CreditBackgroundBitmap.LoadFromFile(MAP.UpgradeDirectoryPath + 'credits.bmp');
{$ELSE}
  CreditBackgroundBitmap.LoadFromFile(
    {$IFDEF EXPANDED}MAP.UpgradeDirectoryPath{$ELSE}MAP.BitmapDirectory{$ENDIF} + 'credits.bmp');
{$ENDIF}
  CreditButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'stkn.bmp');
  CreditPressedButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'stknpr.bmp');
  PNativeCreditCloseButton(@CreditCloseButton)^.Initialize(
    @CreditButtonBitmap, @CreditPressedButtonBitmap,
    MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionClose], GFX.FontBody, 248, 452, 144, 22);
  PNativeCreditCloseButton(@CreditCornerCloseButton)^.Initialize(
    @MAP.SharedButtonBitmaps[MAP.SharedBitmapClose],
    @MAP.SharedButtonBitmaps[MAP.SharedBitmapClosePressed], '', GFX.FontBody, 0, 0, 16, 16);
  Bild.Height := 480;
  Bild.Width := 640;
  Bild.Top := 0;
  Bild.Left := 0;
  Bild.Canvas.Draw(0, 0, CreditBackgroundBitmap);
  Height := 480;
  Width := 640;
  Top := (MAP.DisplayHeight - 480) div 2;
  Left := (MAP.DisplayWidth - 640) div 2;
  CreditCornerCloseButton.Enable(Bild);
{$IFDEF PLUS}
  ScalePanel(Self, Bild);
{$ENDIF}
  MAP.OptionsFormPtr.Enabled := False;
  Show;
end;

{ ADDRESS: ENGLISH 0x00073b52 }
{ ADDRESS: ERWEITERT 0x00073b52 }
{ ADDRESS: MAIN 0x00063e6f }
procedure TCreditform.CloseCredits;
begin
  Hide;
  MAP.OptionsFormPtr.Enabled := True;
  CreditBackgroundBitmap.Free;
  CreditButtonBitmap.Free;
  CreditPressedButtonBitmap.Free;
  Close;
end;

{ ADDRESS: ENGLISH 0x00073ba7 }
{ ADDRESS: ERWEITERT 0x00073ba7 }
{ ADDRESS: MAIN 0x00063ec4 }
procedure TCreditform.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if CreditCornerCloseButton.HandleMouseDown(X, Y, Bild) or
    CreditCloseButton.HandleMouseDown(X, Y, Bild) then
    Bild.Refresh;
end;

{ ADDRESS: ENGLISH 0x00073c05 }
{ ADDRESS: ERWEITERT 0x00073c05 }
{ ADDRESS: MAIN 0x00063f22 }
procedure TCreditform.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if CreditCornerCloseButton.HandleMouseUp(X, Y, Bild) or
    CreditCloseButton.HandleMouseUp(X, Y, Bild) then
    Bild.Refresh;
end;

{ ADDRESS: ENGLISH 0x00073c63 }
{ ADDRESS: ERWEITERT 0x00073c63 }
{ ADDRESS: MAIN 0x00063f80 }
procedure TCreditform.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;
end.
