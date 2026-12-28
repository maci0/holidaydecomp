unit Wasnun;
{ Pascal reconstruction of German code segment 8 (16070 bytes).
  Role: form TWasNunForm (component count 1).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

{$IFDEF EXPANDED}
uses WinTypes, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, UIBASE;
{$ELSE}
uses DATMENU, WinTypes, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN,
  UIBASE;
{$ENDIF}

type
  TWasNunForm = class(TForm)
    Bild: TImage;
  private
    ProgressPercent: Word;
    ProgressMessageText: string;
    ProgressMessageBuffer: Pointer;
    ProgressBackgroundBitmap, ProgressPercentBaseBitmap, ProgressPercentOverlayBitmap: TBitmap;
    ProgressIndicator: UIBASE.TBitmapPercentIndicator;
  public
    procedure LoadProgressMessages;
    procedure InitializeProgressWindow;
    procedure FreeProgressMessageBuffer;
    procedure ShowProgressMessage(MessageIndex: ShortInt);
    procedure UpdateProgressPercent(Percent: Word);
    procedure DrawProgressWindow(MessageText: string; Percent: Word);
    procedure ShowProgressWindow;
    procedure HideProgressWindow;
  end;

implementation

{$IFDEF EXPANDED}
uses {$IFDEF PLUS}PLUSVIEW, {$ENDIF}
  WINPROCS, DIALOGS, BACKGROU, DATEN, SCHIRM, ENDE, PAUSE, GFX, DATMENU, MONITOR, SOUND, MAP;
{$ELSE}
uses WinProcs, Dialogs, BACKGROU, SCHIRM, ENDE, GFX, MONITOR, PAUSE, SOUND, MAP;
{$ENDIF}

{ ADDRESS: ENGLISH 0x0005374a }
{ ADDRESS: ERWEITERT 0x0005374a }
{ ADDRESS: MAIN 0x000834af }
procedure TWasNunForm.LoadProgressMessages;
var
  MessageIndex: ShortInt;
  MessageFile: System.Text;
  MessageText: string;
begin
  {$I-}
  System.Assign(MessageFile, MAP.TextDirectory + 'WasNun.txt');
  Reset(MessageFile);
  for MessageIndex := 0 to 3 do
  begin
    ReadLn(MessageFile, MessageText);
    PProgressMessageTable(ProgressMessageBuffer)^[MessageIndex] := MessageText;
  end;
  System.Close(MessageFile);
  {$I+}
end;

{ ADDRESS: ENGLISH 0x000537fa }
{ ADDRESS: ERWEITERT 0x000537fa }
{ ADDRESS: MAIN 0x0008355f }
procedure TWasNunForm.InitializeProgressWindow;
begin
  GetMem(ProgressMessageBuffer, SizeOf(TProgressMessageTable));
  LoadProgressMessages;
  ProgressBackgroundBitmap := Graphics.TBitmap.Create;
  ProgressPercentBaseBitmap := Graphics.TBitmap.Create;
  ProgressPercentOverlayBitmap := Graphics.TBitmap.Create;
  ProgressBackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'WasNun.bmp');
  ProgressPercentBaseBitmap.LoadFromFile(MAP.BitmapDirectory + 'Prozent.bmp');
  ProgressPercentOverlayBitmap.LoadFromFile(MAP.BitmapDirectory + 'Prozentp.bmp');
  UIBASE.PNativeProgressPercentIndicator(@ProgressIndicator)^.Initialize(
    @ProgressPercentBaseBitmap, @ProgressPercentOverlayBitmap, 50, 60, 100, 20);
  ProgressMessageText := '';
  ProgressPercent := 0;
  with Bild do
  begin
    Height := 100;
    Width := 200;
    Top := 0;
    Left := 0;
  end;
{$IFDEF PLUS}
  Caption := Application.Title;
  PrepareScaledBitmap(Bild);
  ScaleImage(Bild);
{$ENDIF}
  Height := Bild.Height;
  Width := Bild.Width;
  Top := (Integer(MAP.DisplayHeight) - Height) div 2;
  Left := (Integer(MAP.DisplayWidth) - Width) div 2;
end;

{ ADDRESS: ENGLISH 0x000539c7 }
{ ADDRESS: ERWEITERT 0x000539c7 }
{ ADDRESS: MAIN 0x0008372c }
procedure TWasNunForm.FreeProgressMessageBuffer;
begin
  FreeMem(ProgressMessageBuffer, SizeOf(TProgressMessageTable));
end;

{ ADDRESS: ENGLISH 0x000539e3 }
{ ADDRESS: ERWEITERT 0x000539e3 }
{ ADDRESS: MAIN 0x00083748 }
procedure TWasNunForm.ShowProgressMessage(MessageIndex: ShortInt);
begin
  DrawProgressWindow(PProgressMessageTable(ProgressMessageBuffer)^[MessageIndex], 0);
end;

{ ADDRESS: ENGLISH 0x00053a09 }
{ ADDRESS: ERWEITERT 0x00053a09 }
{ ADDRESS: MAIN 0x0008376e }
procedure TWasNunForm.UpdateProgressPercent(Percent: Word);
var
  SavedTimerTag: LongInt;
begin
  DrawProgressWindow(ProgressMessageText, Percent);
  SavedTimerTag := BACKGROU.THintergrund(MAP.BackgroundFormPtr).Timer1.Tag;
  BACKGROU.THintergrund(MAP.BackgroundFormPtr).Timer1.Tag := 0;
  Application.ProcessMessages;
  BACKGROU.THintergrund(MAP.BackgroundFormPtr).Timer1.Tag := SavedTimerTag;
end;

{ ADDRESS: ENGLISH 0x00053a73 }
{ ADDRESS: ERWEITERT 0x00053a73 }
{ ADDRESS: MAIN 0x000837d8 }
procedure TWasNunForm.DrawProgressWindow(MessageText: string; Percent: Word);
begin
  ProgressPercent := Percent;
  ProgressMessageText := MessageText;
{$IFDEF PLUS}
  LogicalCanvas(Bild).Draw(0, 0, ProgressBackgroundBitmap);
{$ELSE}
  Bild.Canvas.Draw(0, 0, ProgressBackgroundBitmap);
{$ENDIF}
  UIBASE.PBitmapPercentIndicator(@ProgressIndicator)^.Percent := Integer(ProgressPercent);
  UIBASE.PBitmapPercentIndicator(@ProgressIndicator)^.Draw(Bild);
{$IFDEF PLUS}
  DrawBitmapText(Bild, GFX.FontBody, 0, 21, ProgressBackgroundBitmap.Width,
    1, TextAlignCenter, ProgressMessageText);
{$ELSE}
  DrawBitmapText(Bild, GFX.FontBody, 0, 21, Width, 1, TextAlignCenter, ProgressMessageText);
{$ENDIF}
  Bild.Refresh;
end;

{ ADDRESS: ENGLISH 0x00053b3c }
{ ADDRESS: ERWEITERT 0x00053b3c }
{ ADDRESS: MAIN 0x000838a1 }
procedure TWasNunForm.ShowProgressWindow;
begin
  InitializeProgressWindow;
{$IFDEF PLUS}
  LogicalCanvas(Bild).Draw(0, 0, ProgressBackgroundBitmap);
{$ELSE}
  Bild.Canvas.Draw(0, 0, ProgressBackgroundBitmap);
{$ENDIF}
  UIBASE.PBitmapPercentIndicator(@ProgressIndicator)^.Enable(Bild);
  DrawProgressWindow('', 0);
  Show;
end;

{ ADDRESS: ENGLISH 0x00053baa }
{ ADDRESS: ERWEITERT 0x00053baa }
{ ADDRESS: MAIN 0x0008390f }
procedure TWasNunForm.HideProgressWindow;
begin
  Hide;
  FreeProgressMessageBuffer;
end;
end.
