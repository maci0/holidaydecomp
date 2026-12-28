unit Pause;
{ Pascal reconstruction of German code segment 8 (16070 bytes).
  Role: form TPauseform (component count 1).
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
  TPauseform = class(TForm)
    Pausebild: TImage;
  private
    PauseBitmap: TBitmap;
  public
    procedure ShowPauseWindow;
    procedure ClosePauseWindow;
  published
    procedure PausebildClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  end;

implementation

{$IFDEF EXPANDED}
uses {$IFDEF PLUS}PLUSVIEW, {$ENDIF}
  WINPROCS, DIALOGS, SESSION, MODEBAR, HELP, BACKGROU, DATEN, SCHIRM, ENDE, SABOTAGE, GFX, DATMENU,
  MONITOR, SOUND, MAP, UIBASE;
{$ELSE}
uses WinProcs, Dialogs, BACKGROU, MODEBAR, SCHIRM, ENDE, GFX, MONITOR, HELP, SOUND, MAP;
{$ENDIF}

{ ADDRESS: ENGLISH 0x00053ce0 }
{ ADDRESS: ERWEITERT 0x00053ce0 }
{ ADDRESS: MAIN 0x00083a45 }
procedure TPauseform.ShowPauseWindow;
var
  SourceDC, DestinationDC: HDC;
begin
  SCHIRM.PauseMainAnimationTimer;
  HELP.THelpform(MAP.ContextHintFormSlot.FormPointer).CollapseControlHeight;
  DATEN.SaveAndDisableOtherWindows(DATEN.WindowIndexPause);
  ClientHeight := 210;
  ClientWidth := 350;
  Top := Integer(MAP.DisplayHeight) div 2 - 105;
  Left := Integer(MAP.DisplayWidth) div 2 - 175;
  Pausebild.Top := 0;
  Pausebild.Left := 0;
  Pausebild.Height := 210;
  Pausebild.Width := 350;
  PauseBitmap := Graphics.TBitmap.Create;
  PauseBitmap.LoadFromFile(MAP.BitmapDirectory + 'Pause1.BMP');
  SourceDC := PauseBitmap.Canvas.Handle;
  DestinationDC := Pausebild.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, 0, 0, ClientWidth, ClientHeight,
    SourceDC, 0, 0, SRCCOPY);
{$IFDEF PLUS}
  ScalePanel(Self, Pausebild);
{$ENDIF}
  Show;
end;

{ ADDRESS: ENGLISH 0x00053e47 }
{ ADDRESS: ERWEITERT 0x00053e47 }
{ ADDRESS: MAIN 0x00083bac }
procedure TPauseform.ClosePauseWindow;
begin
  Hide;
  DeactivateModeButton(ModeButtonPause);
  DATEN.RestoreWindowEnabledStates;
  PauseBitmap.Free;
  TWinControl(MAP.MainScreenFormPtr).SetFocus;
  SCHIRM.ResumeMainAnimationTimer;
  Close;
end;

{ ADDRESS: ENGLISH 0x00053e8f }
{ ADDRESS: ERWEITERT 0x00053e8f }
{ ADDRESS: MAIN 0x00083bf4 }
procedure TPauseform.PausebildClick(Sender: TObject);
begin
  ClosePauseWindow;
end;

{ ADDRESS: ENGLISH 0x00053ea0 }
{ ADDRESS: ERWEITERT 0x00053ea0 }
{ ADDRESS: MAIN 0x00083c05 }
procedure TPauseform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  ClosePauseWindow;
end;

{ ADDRESS: ENGLISH 0x00053eb1 }
{ ADDRESS: ERWEITERT 0x00053eb1 }
{ ADDRESS: MAIN 0x00083c16 }
procedure TPauseform.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;
end.
