unit Pause;
{ Reconstructed scaffold, holiday.exe code segment 8 (16070 bytes).
  This is form unit for TPauseform; the original kept its forms inside the segment's own  unit
  (docs/tree.md).
  Evidence: form TPauseform, 1 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

{$IFDEF ENGLISH}
uses DATVIEWS, WinTypes, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils;
{$ELSE}
uses DATMENU, WinTypes, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN,
  SEG24;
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
{$IFDEF ENGLISH}
uses WINPROCS, DIALOGS, SESSION, HELP, BACKGROU, DATEN, SCHIRM, ENDE, SABOTAGE, GFX, DATMENU,
  MONITOR, SOUND, MAP, SEG24;
{$ELSE}
uses WinProcs, Dialogs, SESSION, BACKGROU, SCHIRM, ENDE, GFX, MONITOR, HELP, SOUND, MAP;
{$ENDIF}

{$ELSE}
uses WinProcs, Dialogs, BACKGROU, SCHIRM, ENDE, GFX, MONITOR, HELP, SOUND, MAP;
{$ENDIF}

{ ADDRESS: MAIN 0x00083a45 }
procedure ShowPauseWindow(PauseWindow:Pointer);
var SourceDC,DestDC:HDC;
begin
 SCHIRM.PauseMainAnimationTimer;
 HELP.CollapseControlHeight(TControl(@PByte8(PPointer8(@MAP.TileAnchorB[$FC])^)^));
 DATEN.SaveAndDisableOtherWindows(11);
 TForm(PauseWindow).ClientHeight:=210;
 TForm(PauseWindow).ClientWidth:=350;
 TForm(PauseWindow).Top:=Integer(MAP.W54FE) div 2-105;
 TForm(PauseWindow).Left:=Integer(MAP.W54FC) div 2-175;
 PBitmapForm8(PauseWindow)^.Image.Top:=0;
 PBitmapForm8(PauseWindow)^.Image.Left:=0;
 PBitmapForm8(PauseWindow)^.Image.Height:=210;
 PBitmapForm8(PauseWindow)^.Image.Width:=350;
 PBitmapForm8(PauseWindow)^.Bitmap:=TBitmap.Create;
 PBitmapForm8(PauseWindow)^.Bitmap.LoadFromFile(PString8(@MAP.G4F98)^+'Pause1.BMP');
 SourceDC:=PBitmapForm8(PauseWindow)^.Bitmap.Canvas.Handle;
 DestDC:=PBitmapForm8(PauseWindow)^.Image.Canvas.Handle;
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
  TObject(PBlk8(PauseWindow)^.F180).Free;
  TWinControl(MAP.MainScreenFormPtr).SetFocus;
  SCHIRM.ResumeMainAnimationTimer;
  TForm(PauseWindow).Close;
end;

{ ADDRESS: MAIN 0x00083bf4 }
procedure TPauseform.PausebildClick(Sender: TObject);
begin
  ClosePauseWindow(@PByte8(Self)^);
end;

{ ADDRESS: MAIN 0x00083c05 }
procedure TPauseform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  ClosePauseWindow(@PByte8(Self)^);
end;

{ ADDRESS: MAIN 0x00083c16 }
procedure TPauseform.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;
end.
