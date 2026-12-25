unit Pause;
{ Pascal reconstruction of German code segment 8 (16070 bytes).
  Role: form TPauseform (component count 1).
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

procedure ShowPauseWindow(PauseWindow: Pointer);
procedure ClosePauseWindow(PauseWindow: Pointer);

type
  TPauseform = class(TForm)
    Pausebild: TImage;
  private
    PauseBitmap: TBitmap;
  published
    procedure PausebildClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  end;

implementation

{$IFDEF ENGLISH}
uses {$IFDEF HD}HDVIEW, {$ENDIF}
  WINPROCS, DIALOGS, SESSION, HELP, BACKGROU, DATEN, SCHIRM, ENDE, SABOTAGE, GFX, DATMENU,
  MONITOR, SOUND, MAP, UIBASE;
{$ELSE}
uses WinProcs, Dialogs, BACKGROU, SCHIRM, ENDE, GFX, MONITOR, HELP, SOUND, MAP;
{$ENDIF}

{ ADDRESS: MAIN 0x00083a45 }
procedure ShowPauseWindow(PauseWindow: Pointer);
var
  SourceDC, DestinationDC: HDC;
begin
  SCHIRM.PauseMainAnimationTimer;
  HELP.CollapseControlHeight(TControl(@PByteValue(MAP.ContextHintFormSlot.FormPointer)^));
  DATEN.SaveAndDisableOtherWindows(11);
  TForm(PauseWindow).ClientHeight := 210;
  TForm(PauseWindow).ClientWidth := 350;
  TForm(PauseWindow).Top := Integer(MAP.DisplayHeight) div 2 - 105;
  TForm(PauseWindow).Left := Integer(MAP.DisplayWidth) div 2 - 175;
  TPauseform(PauseWindow).Pausebild.Top := 0;
  TPauseform(PauseWindow).Pausebild.Left := 0;
  TPauseform(PauseWindow).Pausebild.Height := 210;
  TPauseform(PauseWindow).Pausebild.Width := 350;
  TPauseform(PauseWindow).PauseBitmap := Graphics.TBitmap.Create;
  TPauseform(PauseWindow).PauseBitmap.LoadFromFile(MAP.BitmapDirectory + 'Pause1.BMP');
  SourceDC := TPauseform(PauseWindow).PauseBitmap.Canvas.Handle;
  DestinationDC := TPauseform(PauseWindow).Pausebild.Canvas.Handle;
  WinProcs.BitBlt(DestinationDC, 0, 0, TForm(PauseWindow).ClientWidth, TForm(PauseWindow).ClientHeight,
    SourceDC, 0, 0, SRCCOPY);
{$IFDEF HD}
  ScalePanel(TForm(PauseWindow), TPauseform(PauseWindow).Pausebild);
{$IFDEF HD_WIN32}
  OwnPanel(TForm(PauseWindow));
{$ENDIF}
{$ENDIF}
  TForm(PauseWindow).Show;
end;

{ ADDRESS: MAIN 0x00083bac }
procedure ClosePauseWindow(PauseWindow: Pointer);
begin
  TForm(PauseWindow).Hide;
  {$IFDEF ENGLISH}SESSION{$ELSE}DATEN{$ENDIF}.DeactivateModeButton(ModeButtonPause);
  DATEN.RestoreWindowEnabledStates;
  TPauseform(PauseWindow).PauseBitmap.Free;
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
