unit Wasnun;
{ Pascal reconstruction of German code segment 8 (16070 bytes).
  Role: form TWasNunForm (component count 1).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

{$IFDEF ENGLISH}
uses DATVIEWS, WinTypes, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils{$IFDEF HD_WIN32}, UIBASE{$ENDIF};
{$ELSE}
uses DATMENU, WinTypes, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, DATEN,
  UIBASE;
{$ENDIF}

procedure LoadProgressMessages(Window: PProgressWindowView);
procedure InitializeProgressWindow(var Window: TProgressWindowView);
procedure FreeProgressMessageBuffer(Window: PProgressWindowView);
procedure ShowProgressMessage(MessageIndex: ShortInt; Window: PProgressWindowView);
procedure UpdateProgressPercent(Percent: Word; Window: Pointer);
procedure DrawProgressWindow(MessageText: string; Percent: Word; var Window: TProgressWindowView);
procedure ShowProgressWindow(var Window: TProgressWindowView);
procedure HideProgressWindow(Window: PProgressWindowView);

type
  TWasNunForm = class(TForm)
    Bild: TImage;
  private
    ProgressPercent: Word;
    ProgressMessageText: string;
    ProgressMessageBuffer: Pointer;
    ProgressBackgroundBitmap, ProgressPercentBaseBitmap, ProgressPercentOverlayBitmap: TBitmap;
{$IFDEF HD_WIN32}
    ProgressIndicator: UIBASE.TBitmapPercentIndicator;
{$ELSE}
    ProgressIndicator: TProgressIndicatorPrefix;
    ProgressIndicatorPercent: LongInt;
{$ENDIF}
  end;

implementation

{$IFDEF ENGLISH}
uses {$IFDEF HD}HDVIEW, {$ENDIF}
  WINPROCS, DIALOGS, BACKGROU, DATEN, SCHIRM, ENDE, PAUSE, GFX, DATMENU, MONITOR, SOUND, MAP
  {$IFNDEF HD_WIN32}, UIBASE{$ENDIF};
{$ELSE}
uses WinProcs, Dialogs, BACKGROU, SCHIRM, ENDE, GFX, MONITOR, PAUSE, SOUND, MAP;
{$ENDIF}

{ ADDRESS: MAIN 0x000834af }
procedure LoadProgressMessages(Window: PProgressWindowView);
var
  MessageIndex: ShortInt;
  MessageFile: Text;
  MessageText: string;
begin
  {$I-}
  Assign(MessageFile, PShortString(@MAP.TextFilesDirectory)^ + 'WasNun.txt');
  Reset(MessageFile);
  for MessageIndex := 0 to 3 do
  begin
    ReadLn(MessageFile, MessageText);
    PProgressMessageTable(TWasNunForm(Window).ProgressMessageBuffer)^[MessageIndex] := MessageText;
  end;
  Close(MessageFile);
  {$I+}
end;

{ ADDRESS: MAIN 0x0008355f }
procedure InitializeProgressWindow(var Window: TProgressWindowView);
begin
  GetMem(TWasNunForm(@Window).ProgressMessageBuffer, SizeOf(TProgressMessageTable));
  LoadProgressMessages(@Window);
  TWasNunForm(@Window).ProgressBackgroundBitmap := Graphics.TBitmap.Create;
  TWasNunForm(@Window).ProgressPercentBaseBitmap := Graphics.TBitmap.Create;
  TWasNunForm(@Window).ProgressPercentOverlayBitmap := Graphics.TBitmap.Create;
  TWasNunForm(@Window).ProgressBackgroundBitmap.LoadFromFile(MAP.BitmapDirectory + 'WasNun.bmp');
  TWasNunForm(@Window).ProgressPercentBaseBitmap.LoadFromFile(MAP.BitmapDirectory + 'Prozent.bmp');
  TWasNunForm(@Window).ProgressPercentOverlayBitmap.LoadFromFile(MAP.BitmapDirectory + 'Prozentp.bmp');
  UIBASE.PNativeProgressPercentIndicator(@TWasNunForm(@Window).ProgressIndicator)^.Initialize(
    @TWasNunForm(@Window).ProgressPercentBaseBitmap,
    @TWasNunForm(@Window).ProgressPercentOverlayBitmap, 50, 60, 100, 20);
  TWasNunForm(@Window).ProgressMessageText := '';
  TWasNunForm(@Window).ProgressPercent := 0;
  with TWasNunForm(@Window).Bild do
  begin
    Height := 100;
    Width := 200;
    Top := 0;
    Left := 0;
  end;
{$IFDEF HD}
  TForm(@Window).Caption := Application.Title;
  PrepareScaledBitmap(TWasNunForm(@Window).Bild);
  ScaleImage(TWasNunForm(@Window).Bild);
{$ENDIF}
  TForm(@Window).Height := TWasNunForm(@Window).Bild.Height;
  TForm(@Window).Width := TWasNunForm(@Window).Bild.Width;
  TForm(@Window).Top := (Integer(MAP.DisplayHeight) - TForm(@Window).Height) div 2;
  TForm(@Window).Left := (Integer(MAP.DisplayWidth) - TForm(@Window).Width) div 2;
end;

{ ADDRESS: MAIN 0x0008372c }
procedure FreeProgressMessageBuffer(Window: PProgressWindowView);
begin
  FreeMem(TWasNunForm(Window).ProgressMessageBuffer, SizeOf(TProgressMessageTable));
end;

{ ADDRESS: MAIN 0x00083748 }
procedure ShowProgressMessage(MessageIndex: ShortInt; Window: PProgressWindowView);
begin
  DrawProgressWindow(PProgressMessageTable(TWasNunForm(Window).ProgressMessageBuffer)^[MessageIndex], 0, Window^);
end;

{ ADDRESS: MAIN 0x0008376e }
procedure UpdateProgressPercent(Percent: Word; Window: Pointer);
var
  SavedTimerTag: LongInt;
begin
  DrawProgressWindow(TWasNunForm(Window).ProgressMessageText, Percent, PProgressWindowView(Window)^);
  SavedTimerTag := BACKGROU.THintergrund(MAP.BackgroundFormPtr).Timer1.Tag;
  BACKGROU.THintergrund(MAP.BackgroundFormPtr).Timer1.Tag := 0;
  Application.ProcessMessages;
  BACKGROU.THintergrund(MAP.BackgroundFormPtr).Timer1.Tag := SavedTimerTag;
end;

{ ADDRESS: MAIN 0x000837d8 }
procedure DrawProgressWindow(MessageText: string; Percent: Word; var Window: TProgressWindowView);
begin
  TWasNunForm(@Window).ProgressPercent := Percent;
  TWasNunForm(@Window).ProgressMessageText := MessageText;
{$IFDEF HD}
  LogicalCanvas(TWasNunForm(@Window).Bild).Draw(0, 0, TWasNunForm(@Window).ProgressBackgroundBitmap);
{$ELSE}
  TWasNunForm(@Window).Bild.Canvas.Draw(0, 0, TWasNunForm(@Window).ProgressBackgroundBitmap);
{$ENDIF}
{$IFDEF HD_WIN32}
  TWasNunForm(@Window).ProgressIndicator.Percent := Percent;
  TWasNunForm(@Window).ProgressIndicator.Draw(TWasNunForm(@Window).Bild);
  DrawBitmapText(TWasNunForm(@Window).Bild, 9, 0, 21, TWasNunForm(@Window).ProgressBackgroundBitmap.Width,
    1, TextAlignCenter, TWasNunForm(@Window).ProgressMessageText);
{$ELSE}
  TWasNunForm(@Window).ProgressIndicatorPercent := Integer(TWasNunForm(@Window).ProgressPercent);
  PMenuControlDispatchView(@TWasNunForm(@Window).ProgressIndicator)^.Draw(TWasNunForm(@Window).Bild);
{$IFDEF HD}
  DrawBitmapText(TWasNunForm(@Window).Bild, 9, 0, 21, TWasNunForm(@Window).ProgressBackgroundBitmap.Width,
    1, TextAlignCenter, TWasNunForm(@Window).ProgressMessageText);
{$ELSE}
  DrawBitmapText(TWasNunForm(@Window).Bild, 9, 0, 21, Window.MessageDrawWidth, 1, TextAlignCenter,
    TWasNunForm(@Window).ProgressMessageText);
{$ENDIF}
{$ENDIF}
  TWasNunForm(@Window).Bild.Refresh;
end;

{ ADDRESS: MAIN 0x000838a1 }
procedure ShowProgressWindow(var Window: TProgressWindowView);
begin
  InitializeProgressWindow(Window);
{$IFDEF HD}
  LogicalCanvas(TWasNunForm(@Window).Bild).Draw(0, 0, TWasNunForm(@Window).ProgressBackgroundBitmap);
{$ELSE}
  TWasNunForm(@Window).Bild.Canvas.Draw(0, 0, TWasNunForm(@Window).ProgressBackgroundBitmap);
{$ENDIF}
{$IFDEF HD_WIN32}
  TWasNunForm(@Window).ProgressIndicator.Enable(TWasNunForm(@Window).Bild);
{$ELSE}
  PMenuControlDispatchView(@TWasNunForm(@Window).ProgressIndicator)^.Enable(TWasNunForm(@Window).Bild);
{$ENDIF}
  DrawProgressWindow('', 0, Window);
  TForm(@Window).Show;
end;

{ ADDRESS: MAIN 0x0008390f }
procedure HideProgressWindow(Window: PProgressWindowView);
begin
  TForm(Window).Hide;
  FreeProgressMessageBuffer(@Window^);
end;
end.
