unit Ende;
{ Pascal reconstruction of German code segment 4 (16212 bytes).
  Role: form TEndeform (component count 1).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses ExtCtrls, Graphics, Controls, Forms, Classes, DATEN, UIBASE, SCHIRM;

procedure RestoreEndMenuButtonBackground(ButtonIndex: ShortInt; Window: Pointer);
procedure DrawPressedEndMenuButtonCaption(ButtonIndex: ShortInt; Caption: string; Window: Pointer);
procedure DrawReleasedEndMenuButtonCaption(ButtonIndex: ShortInt; Caption: string; Window: Pointer);
procedure RestoreReleasedEndMenuButton(ButtonIndex: ShortInt; Window: Pointer);
procedure DrawPressedEndMenuButton(ButtonIndex: ShortInt; Window: Pointer);
procedure DrawEndMenuCaptions(Window: Pointer);
{$IFNDEF ENGLISH}
procedure InitializeCommonTextResources;
procedure ReleaseCommonTextResources;
procedure WriteStateHook(var StateFile: file);
procedure ReadStateHook(var StateFile: file);
{$ENDIF}

type
  TEndeform = class(TForm)
    EndeImage: TImage;
  private
    QuitInProgress: Byte;
  published
    procedure FormShow(Sender: TObject);
    procedure FormHide(Sender: TObject);
    procedure EndeImageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure EndeImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure EndeImageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

implementation

{$IFDEF ENGLISH}
uses {$IFDEF HD}HDVIEW, {$ENDIF}
  WINPROCS, WINTYPES, HELP, ABRECHNE, BAUMENU, TIMEEVNT, AUKTION, WASNUN, PAUSE, SABOTAGE, GFX,
  INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL, LADEN, WAVEFX, HIGHSCOR, SCHLUSS, GELDMENU,
  WORLDOBJ, UBERMENU, ANIM, EREIGN, SOUND, MAP, UEMAP2;
{$ELSE}
uses WinProcs, WinTypes, ABRECHNE, BAUMENU, AUKTION, SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS,
  MONITOR, DARSTELL, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, WASNUN, PAUSE, HELP,
  ANIM, EREIGN, SOUND, MAP, UEMAP2;
{$ENDIF}

type
  TEndMenuBounds = packed record
    Left, Top, Right, Bottom: SmallInt;
  end;
  TEndMenuBoundsRows = array[0..7] of TEndMenuBounds;
  PEndMenuBoundsRows = ^TEndMenuBoundsRows;

{$IFDEF HD_WIN32}
  PIntegerValue = ^SmallInt;
var
  { Win32 links the native prefixes and continuation separately. }
  FileEndMenuBoundsBytes: array[0..DATEN.EndMenuBoundsOffset + SizeOf(TEndMenuBoundsRows) - 1] of Byte;
{$ENDIF}

{$F-}
{ ADDRESS: MAIN 0x0004347d }
function PointInEndMenuRegion(X, Y: Integer; RegionIndex: ShortInt): Boolean;
begin
  PointInEndMenuRegion := GFX.PointWithinBounds(X, Y,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[RegionIndex].Left,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[RegionIndex].Top,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[RegionIndex].Right,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[RegionIndex].Bottom);
end;
{$F+}

{ ADDRESS: MAIN 0x000434ca }
procedure RestoreEndMenuButtonBackground(ButtonIndex: ShortInt; Window: Pointer);
var
  SourceDC, DestinationDC: HDC;
begin
  SourceDC := Graphics.TBitmap(MAP.EndMenuResources.BackgroundBitmapPtr).Canvas.Handle;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(TEndeform(Window).EndeImage).Handle;
{$ELSE}
  DestinationDC := TEndeform(Window).EndeImage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Left,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Top,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Right -
      PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Left + 1,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Bottom -
      PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Top + 1,
    SourceDC,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Left,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Top, SRCCOPY);
end;

{ ADDRESS: MAIN 0x00043588 }
procedure DrawPressedEndMenuButtonCaption(ButtonIndex: ShortInt; Caption: string; Window: Pointer);
begin
  {$IFDEF HD}GFX.DrawSingleLineBitmapText{$ELSE}GFX.DrawBitmapText{$ENDIF}(TEndeform(Window).EndeImage, 9,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Left + 3,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Top + 2,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Right -
      PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Left{$IFDEF HD} - 4{$ENDIF},
    1, TextAlignCenter, Caption);
end;

{ ADDRESS: MAIN 0x00043603 }
procedure DrawReleasedEndMenuButtonCaption(ButtonIndex: ShortInt; Caption: string; Window: Pointer);
begin
  {$IFDEF HD}GFX.DrawSingleLineBitmapText{$ELSE}GFX.DrawBitmapText{$ENDIF}(TEndeform(Window).EndeImage, 9,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Left + 2,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Top + 1,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Right -
      PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Left{$IFDEF HD} - 4{$ENDIF},
    1, TextAlignCenter, Caption);
end;

{ ADDRESS: MAIN 0x0004367c }
procedure RestoreReleasedEndMenuButton(ButtonIndex: ShortInt; Window: Pointer);
begin
  RestoreEndMenuButtonBackground(ButtonIndex, @Window^);
  case ButtonIndex of
    6:
      DrawReleasedEndMenuButtonCaption(ButtonIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[3], @Window^);
    4:
      DrawReleasedEndMenuButtonCaption(ButtonIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[4], @Window^);
  end;
end;

{ ADDRESS: MAIN 0x000436ce }
procedure DrawPressedEndMenuButton(ButtonIndex: ShortInt; Window: Pointer);
var
  SourceDC, DestinationDC: HDC;
begin
{$IFDEF HD}
  DestinationDC := LogicalCanvas(TEndeform(Window).EndeImage).Handle;
{$ELSE}
  DestinationDC := TEndeform(Window).EndeImage.Canvas.Handle;
{$ENDIF}
  { Native callers supply 1/4/6; other source handles are undefined. }
  case ButtonIndex of
    1: SourceDC := Graphics.TBitmap(MAP.SharedButtonBitmaps[1]).Canvas.Handle;
    { kept: this label order is the native compare order; sorting the labels changes the generated code. }
    6, 4: SourceDC := Graphics.TBitmap(MAP.EndMenuResources.PressedButtonsBitmapPtr).Canvas.Handle;
  end;
  WinProcs.BitBlt(DestinationDC,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Left,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Top,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Right -
      PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Left + 1,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Bottom -
      PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Top + 1, SourceDC, 0, 0, SRCCOPY);
  case ButtonIndex of
    6:
      DrawPressedEndMenuButtonCaption(ButtonIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[3], @Window^);
    4:
      DrawPressedEndMenuButtonCaption(ButtonIndex,
        DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[4], @Window^);
  end;
end;

type
  TUnusedTextBuffer = array[0..1223] of Byte;

{ ADDRESS: MAIN 0x000437dd }
procedure TEndeform.EndeImageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
    if PointInEndMenuRegion(X, Y, 1) then
    begin
      MAP.EndMenuResources.PressedControlId := 1;
      DrawPressedEndMenuButton(1, @PByteValue(Self)^);
      EndeImage.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if PointInEndMenuRegion(X, Y, 5) then
    begin
      MAP.EndMenuResources.PressedControlId := 5;
      DrawPressedEndMenuButton(4, @PByteValue(Self)^);
      EndeImage.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if PointInEndMenuRegion(X, Y, 7) then
    begin
      MAP.EndMenuResources.PressedControlId := 7;
      DrawPressedEndMenuButton(6, @PByteValue(Self)^);
      EndeImage.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if PointInEndMenuRegion(X, Y, 2) then
    begin
      MAP.EndMenuResources.PressedControlId := 2;
      WinProcs.GetCursorPos(PPoint(@MAP.WindowDragOffset)^);
      PPoint(@MAP.WindowDragOffset)^.X := PPoint(@MAP.WindowDragOffset)^.X - Left;
      PPoint(@MAP.WindowDragOffset)^.Y := PPoint(@MAP.WindowDragOffset)^.Y - Top;
      Height := 16{$IFDEF HD} * UIScale{$ENDIF};
    end;
end;

{ ADDRESS: MAIN 0x000438d4 }
procedure TEndeform.EndeImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  if (MAP.EndMenuResources.PressedControlId = 2) and (ssLeft in Shift) then
  begin
    WinProcs.GetCursorPos(PPoint(@MAP.WindowDragCursor)^);
    Left := Integer(GFX.MinInt32(LongInt(Integer(MAP.DisplayWidth) - Width),
        GFX.MaxInt32(0, LongInt(PPoint(@MAP.WindowDragCursor)^.X - PPoint(@MAP.WindowDragOffset)^.X))));
    Top := Integer(GFX.MinInt32(LongInt(Integer(MAP.DisplayHeight) - Height),
        GFX.MaxInt32(0, LongInt(PPoint(@MAP.WindowDragCursor)^.Y - PPoint(@MAP.WindowDragOffset)^.Y))));
  end;
end;

{ ADDRESS: MAIN 0x0004395f }
procedure TEndeform.EndeImageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
  begin
    if MAP.EndMenuResources.PressedControlId = 1 then
    begin
      RestoreReleasedEndMenuButton(1, @PByteValue(Self)^);
      EndeImage.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if PointInEndMenuRegion(X, Y, 1) then
      begin
        Hide;
        ResumeMainAnimationTimer;
      end;
    end
    else if MAP.EndMenuResources.PressedControlId = 5 then
    begin
      RestoreReleasedEndMenuButton(4, @PByteValue(Self)^);
      EndeImage.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if PointInEndMenuRegion(X, Y, 5) then
      begin
        Hide;
        ResumeMainAnimationTimer;
      end;
    end
    else if MAP.EndMenuResources.PressedControlId = 7 then
    begin
      RestoreReleasedEndMenuButton(6, @PByteValue(Self)^);
      EndeImage.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if PointInEndMenuRegion(X, Y, 7) then
      begin
        Hide;
        QuitInProgress := 1;
        Application.ProcessMessages;
        SaveGameToFile(MAP.MapScenarioSoundPaths.MapDirectory + 'Last.map');
        SCHLUSS.ShowQuitMovie(@Byte(MAP.EndingFormPtr^));
        QuitInProgress := 0;
      end;
    end
    else if MAP.EndMenuResources.PressedControlId = 2 then
      { +6 is region 0 Bottom. }
{$IFDEF HD}
      Height := (PIntegerValue(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 6])^ + 1) * UIScale;
{$ELSE}
      Height := PIntegerValue(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 6])^ + 1;
{$ENDIF}
    MAP.EndMenuResources.PressedControlId := 0;
  end;
end;

{ ADDRESS: MAIN 0x00043aad }
procedure DrawEndMenuCaptions(Window: Pointer);
begin
  DrawReleasedEndMenuButtonCaption(6, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[3], @Window^);
  DrawReleasedEndMenuButtonCaption(4, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[4], @Window^);
  {$IFDEF HD}GFX.DrawSingleLineBitmapText{$ELSE}GFX.DrawBitmapText{$ENDIF}(TEndeform(Window).EndeImage, 1,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[2].Left,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[2].Top + 1,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[2].Right -
      PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[2].Left,
    1, TextAlignCenter, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[1]);
  GFX.DrawBitmapText(TEndeform(Window).EndeImage, 7,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[3].Left,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[3].Top,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[3].Right -
      PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[3].Left,
    1, TextAlignCenter, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[2]);
end;

{ ADDRESS: MAIN 0x00043b5f }
procedure TEndeform.FormShow(Sender: TObject);
type
  TEndMenuBitmap = Graphics.TBitmap;
  PEndMenuBitmap = ^TEndMenuBitmap;
var
  SourceDC, DestinationDC: HDC;
begin
  PauseMainAnimationTimer;
  DATEN.SaveAndDisableOtherWindows(3);
  Enabled := True;
{$IFDEF HD_WIN32}
  Move(DATMENU.FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset], FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset],
    SizeOf(TEndMenuBoundsRows) - SizeOf(EndMenuBoundsContinuationBytes));
  Move(EndMenuBoundsContinuationBytes, FileEndMenuBoundsBytes[SizeOf(DATMENU.FileEndMenuBoundsBytes)],
    SizeOf(EndMenuBoundsContinuationBytes));
{$ENDIF}
  { +4 and +6 are region 0 Right and Bottom. }
  Top := (Integer(MAP.DisplayHeight) - PIntegerValue(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 6])^) div 2;
  Left := (Integer(MAP.DisplayWidth) - PIntegerValue(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 4])^) div 2;
  Width := PIntegerValue(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 4])^ + 1;
  Height := PIntegerValue(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 6])^ + 1;
  EndeImage.Top := 0;
  EndeImage.Left := 0;
  EndeImage.Width := PIntegerValue(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 4])^ + 1;
  EndeImage.Height := PIntegerValue(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 6])^ + 1;
  PEndMenuBitmap(@MAP.EndMenuResources.BackgroundBitmapPtr)^ := Graphics.TBitmap.Create;
  PEndMenuBitmap(@MAP.EndMenuResources.BackgroundBitmapPtr)^.LoadFromFile(MAP.BitmapDirectory + 'Exitform.BMP');
  PEndMenuBitmap(@MAP.EndMenuResources.PressedButtonsBitmapPtr)^ := Graphics.TBitmap.Create;
  PEndMenuBitmap(@MAP.EndMenuResources.PressedButtonsBitmapPtr)^.LoadFromFile(MAP.BitmapDirectory + 'BilButPr.BMP');
  SourceDC := PEndMenuBitmap(@MAP.EndMenuResources.BackgroundBitmapPtr)^.Canvas.Handle;
{$IFDEF HD}
  DestinationDC := LogicalCanvas(EndeImage).Handle;
{$ELSE}
  DestinationDC := EndeImage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC, 0, 0, Width, Height, SourceDC, 0, 0, SRCCOPY);
{$IFDEF HD}
  PrepareScaledBitmap(EndeImage);
  ScalePanel(Self, EndeImage);
{$ENDIF}
  DrawEndMenuCaptions(@PByteValue(Self)^);
  EndeImage.Refresh;
end;

{ ADDRESS: MAIN 0x00043d05 }
procedure TEndeform.FormHide(Sender: TObject);
begin
  TObject(MAP.EndMenuResources.BackgroundBitmapPtr).Free;
  TObject(MAP.EndMenuResources.PressedButtonsBitmapPtr).Free;
  DATEN.RestoreWindowEnabledStates;
end;

{ ADDRESS: MAIN 0x00043d30 }
procedure TEndeform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  case Key of
    { kept: this label order is the native compare order; sorting the labels changes the generated code. }
    VK_SPACE, VK_ESCAPE:
      if QuitInProgress = 0 then
      begin
        Hide;
        ResumeMainAnimationTimer;
      end;
    VK_RETURN:
      begin
        Hide;
        QuitInProgress := 1;
        Application.ProcessMessages;
        SaveGameToFile(MAP.MapScenarioSoundPaths.MapDirectory + 'Last.map');
        SCHLUSS.ShowQuitMovie(@Byte(MAP.EndingFormPtr^));
        QuitInProgress := 0;
      end;
  end;
end;

{$IFNDEF ENGLISH}
{$F-}
{ ADDRESS: MAIN 0x00043dc4 }
procedure LoadCommonTextResources;
type
  TCommonTextPath = string;
  PCommonTextPath = ^TCommonTextPath;
var
  CaptionFile: Text;
  CaptionIndex: ShortInt;
  UnusedFrameByte: Byte;
  HintIndex: ShortInt;
begin
  {$I-}
  Assign(CaptionFile, PCommonTextPath(@MAP.TextFilesDirectory[0])^ + 'Sonstige.txt');
  Reset(CaptionFile);
  ReadLn(CaptionFile);
  ReadLn(CaptionFile, MAP.CurrencyDisplayState.Factor);
  for CaptionIndex := 0 to DATEN.CommonMenuCaptionCount - 1 do
  begin
    ReadLn(CaptionFile);
    ReadLn(CaptionFile, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[CaptionIndex]);
  end;
  ReadLn(CaptionFile);
  for HintIndex := 0 to DATEN.ContextHintCount - 1 do
    ReadLn(CaptionFile, DATEN.PContextHintRows(ContextHints)^[HintIndex]);
  Close(CaptionFile);
  {$I+}
end;
{$F+}

{ ADDRESS: MAIN 0x00043ea6 }
procedure InitializeCommonTextResources;
type
  TCurrencyText = string;
  PCurrencyText = ^TCurrencyText;
begin
  GetMem(MAP.SharedTextPointers.CommonCaptionsPtr, SizeOf(DATEN.TCommonMenuCaptions));
  GetMem(MAP.SharedTextPointers.CurrencyTextPtr, SizeOf(string));
  GetMem(UnusedTextBuffer, SizeOf(TUnusedTextBuffer));
  GetMem(ContextHints, SizeOf(DATEN.TContextHintRows));
  LoadCommonTextResources;
  PCurrencyText(MAP.SharedTextPointers.CurrencyTextPtr)^ :=
    DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[5];
end;

{ ADDRESS: MAIN 0x00043f02 }
procedure ReleaseCommonTextResources;
begin
  FreeMem(UnusedTextBuffer, SizeOf(TUnusedTextBuffer));
  FreeMem(MAP.SharedTextPointers.CommonCaptionsPtr, SizeOf(DATEN.TCommonMenuCaptions));
  FreeMem(MAP.SharedTextPointers.CurrencyTextPtr, SizeOf(string));
  FreeMem(ContextHints, SizeOf(DATEN.TContextHintRows));
end;

{ ADDRESS: MAIN 0x00043f47 }
procedure WriteStateHook(var StateFile: file);
begin
end;

{ ADDRESS: MAIN 0x00043f4e }
procedure ReadStateHook(var StateFile: file);
begin
end;
{$ENDIF}
end.
