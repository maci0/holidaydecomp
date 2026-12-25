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
  TCreditWindowStateView = packed record
    FormFields: array[1..VclFormBytes] of Byte;
    Image: TImage;
    BackgroundBitmap, ButtonBitmap, PressedButtonBitmap: Graphics.TBitmap;
    CloseButton, CornerCloseButton: TCreditCloseButton;
  end;
  PCreditWindowStateView = ^TCreditWindowStateView;

procedure ShowCredits(var Window);
procedure CloseCredits(CreditWindowPtr: Pointer);

type
  TCreditform = class(TForm)
    Bild: TImage;
  private
    CreditBackgroundBitmap, CreditButtonBitmap, CreditPressedButtonBitmap: Graphics.TBitmap;
    CreditCloseButton, CreditCornerCloseButton: TCreditCloseButton;
  published
    procedure BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  end;

{$I CREDIT.INC}

implementation

{$IFDEF ENGLISH}
uses {$IFDEF HD}HDVIEW, {$ENDIF}
  WINPROCS, WINTYPES, WASNUN, INFOBOXU, KOMPASS, LADEN, OPTIONEN, ANIM, OBJEKT, MAP;
{$ELSE}
uses WinProcs, WinTypes, INFOBOXU, KOMPASS, LADEN, OPTIONEN, WASNUN, OBJEKT, MAP;
{$ENDIF}

{ ADDRESS: MAIN 0x00063c0f }
procedure TCreditCloseButton.Activate;
begin
  CloseCredits(@PByteValue(MAP.MapWorkspacePointers[MAP.CreditWindowSlot])^);
end;

{ ADDRESS: MAIN 0x00063c42 }
procedure ShowCredits(var Window);
const
  CreditWindowSizeCheck = 1 div Ord(SizeOf(TCreditWindowStateView) = VclFormBytes + 572 + 2 * ControlExtraBytes);
begin
  TCreditform(@Window).CreditBackgroundBitmap := Graphics.TBitmap.Create;
  TCreditform(@Window).CreditButtonBitmap := Graphics.TBitmap.Create;
  TCreditform(@Window).CreditPressedButtonBitmap := Graphics.TBitmap.Create;
{$IFDEF ENGLISH}
{$IFDEF HD_WIN32}
  if MAP.GermanRetailMedia then
  begin
  TCreditform(@Window).CreditBackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'credits.bmp');
  end
  else
  begin
{$ENDIF}
  TCreditform(@Window).CreditBackgroundBitmap.LoadFromFile(MAP.UpgradeDirectoryPath + 'credits.bmp');
{$IFDEF HD_WIN32}
  end;
{$ENDIF}
{$ELSE}
  TCreditform(@Window).CreditBackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'credits.bmp');
{$ENDIF}
  TCreditform(@Window).CreditButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'stkn.bmp');
  TCreditform(@Window).CreditPressedButtonBitmap.LoadFromFile(MAP.BitmapDirectory + 'stknpr.bmp');
  PNativeCreditCloseButton(@TCreditform(@Window).CreditCloseButton)^.Initialize(
    @TCreditform(@Window).CreditButtonBitmap, @TCreditform(@Window).CreditPressedButtonBitmap,
    DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[13], 9, 248, 452, 144, 22);
  PNativeCreditCloseButton(@TCreditform(@Window).CreditCornerCloseButton)^.Initialize(
    @MAP.SharedButtonBitmaps[0], @MAP.SharedButtonBitmaps[1], '', 9, 0, 0, 16, 16);
  TCreditform(@Window).Bild.Height := 480;
  TCreditform(@Window).Bild.Width := 640;
  TCreditform(@Window).Bild.Top := 0;
  TCreditform(@Window).Bild.Left := 0;
  TCreditform(@Window).Bild.Canvas.Draw(0, 0, TCreditform(@Window).CreditBackgroundBitmap);
  TForm(@Window).Height := 480;
  TForm(@Window).Width := 640;
  TForm(@Window).Top := (Integer(MAP.DisplayHeight) - 480) div 2;
  TForm(@Window).Left := (Integer(MAP.DisplayWidth) - 640) div 2;
  TCreditform(@Window).CreditCornerCloseButton.Enable(TCreditform(@Window).Bild);
{$IFDEF HD}
  ScalePanel(TForm(@Window), TCreditform(@Window).Bild);
{$IFDEF HD_WIN32}
  OwnPanel(TForm(@Window));
{$ENDIF}
{$ENDIF}
  TControl(MAP.OptionsFormSlot.FormPtr).Enabled := False;
  TForm(@Window).Show;
end;

{ ADDRESS: MAIN 0x00063e6f }
procedure CloseCredits(CreditWindowPtr: Pointer);
begin
  TCreditform(CreditWindowPtr).Hide;
  TControl(MAP.OptionsFormSlot.FormPtr).Enabled := True;
  TCreditform(CreditWindowPtr).CreditBackgroundBitmap.Free;
  TCreditform(CreditWindowPtr).CreditButtonBitmap.Free;
  TCreditform(CreditWindowPtr).CreditPressedButtonBitmap.Free;
  TCreditform(CreditWindowPtr).Close;
end;

{ ADDRESS: MAIN 0x00063ec4 }
procedure TCreditform.BildMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if CreditCornerCloseButton.HandleMouseDown(X, Y, Bild) or
    CreditCloseButton.HandleMouseDown(X, Y, Bild) then
    Bild.Refresh;
end;

{ ADDRESS: MAIN 0x00063f22 }
procedure TCreditform.BildMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if CreditCornerCloseButton.HandleMouseUp(X, Y, Bild) or
    CreditCloseButton.HandleMouseUp(X, Y, Bild) then
    Bild.Refresh;
end;

{ ADDRESS: MAIN 0x00063f80 }
procedure TCreditform.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;
end.
