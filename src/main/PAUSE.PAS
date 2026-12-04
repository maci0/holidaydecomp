unit Pause;
{ Reconstructed Pascal unit for German code segment 8 (16070 bytes).
  Role: form TPauseform (component count 1).
  Native RTTI and form streams preserve published class members.
  Source ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

{$IFDEF ENGLISH}
uses DATVIEWS, WinTypes, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils;
{$ELSE}
uses DATMENU, WinTypes, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN,
  UIBASE;
{$ENDIF}


procedure ShowPauseWindow(PauseWindow: Pointer);
procedure ClosePauseWindow(PauseWindow: Pointer);


type
  TPauseform = class(TForm)
    Pausebild: TImage;
  private
    { shortcut: opaque private storage; name fields as accesses are recovered. }
    UnrecoveredState: array[0..3] of Byte;
  published
    procedure PausebildClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  end;

implementation

{$IFDEF ENGLISH}
uses WINPROCS, DIALOGS, SESSION, HELP, BACKGROU, DATEN, SCHIRM, ENDE, SABOTAGE, GFX, DATMENU,
  MONITOR, SOUND, MAP, UIBASE;
{$ELSE}
uses WinProcs, Dialogs, BACKGROU, SCHIRM, ENDE, GFX, MONITOR, HELP, SOUND, MAP;
{$ENDIF}

{ ADDRESS: MAIN 0x00083a45 }
procedure ShowPauseWindow(PauseWindow:Pointer);
var SourceDC,DestDC:HDC;
begin
 SCHIRM.PauseMainAnimationTimer;
 HELP.CollapseControlHeight(TControl(@PByteValue(MAP.ContextHintFormSlot.FormPointer)^));
 DATEN.SaveAndDisableOtherWindows(11);
 TForm(PauseWindow).ClientHeight:=210;
 TForm(PauseWindow).ClientWidth:=350;
 TForm(PauseWindow).Top:=Integer(MAP.DisplayHeight) div 2-105;
 TForm(PauseWindow).Left:=Integer(MAP.DisplayWidth) div 2-175;
 PImageBitmapFormView(PauseWindow)^.Image.Top:=0;
 PImageBitmapFormView(PauseWindow)^.Image.Left:=0;
 PImageBitmapFormView(PauseWindow)^.Image.Height:=210;
 PImageBitmapFormView(PauseWindow)^.Image.Width:=350;
 PImageBitmapFormView(PauseWindow)^.Bitmap:=TBitmap.Create;
 PImageBitmapFormView(PauseWindow)^.Bitmap.LoadFromFile(MAP.BitmapDirectory+'Pause1.BMP');
 SourceDC:=PImageBitmapFormView(PauseWindow)^.Bitmap.Canvas.Handle;
 DestDC:=PImageBitmapFormView(PauseWindow)^.Image.Canvas.Handle;
 WinProcs.BitBlt(DestDC,0,0,TForm(PauseWindow).ClientWidth,TForm(PauseWindow).ClientHeight,SourceDC,0,0,$00CC0020);
 TForm(PauseWindow).Show;
end;

{ ADDRESS: MAIN 0x00083bac }
procedure ClosePauseWindow(PauseWindow: Pointer);
begin
  TForm(PauseWindow).Hide;

{$IFDEF ENGLISH}
SESSION.DeactivateModeButton
{$ELSE}
DATEN.DeactivateModeButton
{$ENDIF}
(1);
  DATEN.RestoreWindowEnabledStates;
  TObject(PScoreBitmapView(PauseWindow)^.PrimaryBitmap).Free;
  TWinControl(MAP.MainScreenFormPtr).SetFocus;
  SCHIRM.ResumeMainAnimationTimer;
  TForm(PauseWindow).Close;
end;

{ ADDRESS: MAIN 0x00083bf4 }
procedure TPauseform.PausebildClick(Sender: TObject);
begin
  ClosePauseWindow(@PByteValue(Self)^);
end;

{ ADDRESS: MAIN 0x00083c05 }
procedure TPauseform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  ClosePauseWindow(@PByteValue(Self)^);
end;

{ ADDRESS: MAIN 0x00083c16 }
procedure TPauseform.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;
end.
