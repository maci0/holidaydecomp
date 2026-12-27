unit Ende;
{ Pascal reconstruction of German code segment 4 (16212 bytes).
  Role: form TEndeform (component count 1).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses ExtCtrls, Graphics, Controls, Forms, Classes, DATEN, UIBASE, SCHIRM;

{$IFNDEF ENGLISH}
procedure InitializeCommonTextResources;
procedure ReleaseCommonTextResources;
procedure WriteCommonTextStateHook(var StateFile: file);
procedure ReadCommonTextStateHook(var StateFile: file);
{$ENDIF}

type
  TEndeform = class(TForm)
    EndeImage: TImage;
  public
    QuitInProgress: Byte;
    procedure RestoreEndMenuButtonBackground(ButtonIndex: ShortInt);
    procedure DrawPressedEndMenuButtonCaption(ButtonIndex: ShortInt; Caption: string);
    procedure DrawReleasedEndMenuButtonCaption(ButtonIndex: ShortInt; Caption: string);
    procedure RestoreReleasedEndMenuButton(ButtonIndex: ShortInt);
    procedure DrawPressedEndMenuButton(ButtonIndex: ShortInt);
    procedure DrawEndMenuCaptions;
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
uses {$IFDEF PLUS}PLUSVIEW, {$ENDIF}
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
  TFileAndEndMenuBounds = packed record
    FileMenuPrefix: array[0..DATEN.EndMenuBoundsOffset - 1] of Byte;
    Rows: TEndMenuBoundsRows;
  end;

var
{$IFDEF WIN32}
  { Win32 links the native prefixes and continuation separately. }
  FileEndMenuBoundsBytes: array[0..DATEN.EndMenuBoundsOffset + SizeOf(TEndMenuBoundsRows) - 1] of Byte;
{$ENDIF}
  EndMenuBounds: TFileAndEndMenuBounds absolute FileEndMenuBoundsBytes;
  DragOffset: TPoint absolute MAP.WindowDragOffset;

{$F-}
{ ADDRESS: MAIN 0x0004347d }
function PointInEndMenuRegion(X, Y: Integer; RegionIndex: ShortInt): Boolean;
begin
  PointInEndMenuRegion := GFX.PointWithinBounds(X, Y,
    EndMenuBounds.Rows[RegionIndex].Left,
    EndMenuBounds.Rows[RegionIndex].Top,
    EndMenuBounds.Rows[RegionIndex].Right,
    EndMenuBounds.Rows[RegionIndex].Bottom);
end;
{$F+}

{ ADDRESS: MAIN 0x000434ca }
procedure TEndeform.RestoreEndMenuButtonBackground(ButtonIndex: ShortInt);
var
  SourceDC, DestinationDC: HDC;
begin
  SourceDC := Graphics.TBitmap(MAP.EndMenuResources.BackgroundBitmapPtr).Canvas.Handle;
{$IFDEF PLUS}
  DestinationDC := LogicalCanvas(EndeImage).Handle;
{$ELSE}
  DestinationDC := EndeImage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC,
    EndMenuBounds.Rows[ButtonIndex].Left,
    EndMenuBounds.Rows[ButtonIndex].Top,
    EndMenuBounds.Rows[ButtonIndex].Right -
      EndMenuBounds.Rows[ButtonIndex].Left + 1,
    EndMenuBounds.Rows[ButtonIndex].Bottom -
      EndMenuBounds.Rows[ButtonIndex].Top + 1,
    SourceDC,
    EndMenuBounds.Rows[ButtonIndex].Left,
    EndMenuBounds.Rows[ButtonIndex].Top, SRCCOPY);
end;

{$IFDEF PLUS}
procedure DrawBitmapText(Image: Pointer; FontIndex: Word; Left, Top, Width: Integer;
  RefreshAfterDraw: Byte; TextAlignment: Word; Text: string);
begin
  GFX.DrawSingleLineBitmapText(Image, FontIndex, Left, Top, Width, RefreshAfterDraw, TextAlignment, Text);
end;
{$ENDIF}

{ ADDRESS: MAIN 0x00043588 }
procedure TEndeform.DrawPressedEndMenuButtonCaption(ButtonIndex: ShortInt; Caption: string);
begin
  DrawBitmapText(EndeImage, GFX.FontBody,
    EndMenuBounds.Rows[ButtonIndex].Left + 3,
    EndMenuBounds.Rows[ButtonIndex].Top + 2,
    EndMenuBounds.Rows[ButtonIndex].Right -
      EndMenuBounds.Rows[ButtonIndex].Left{$IFDEF PLUS} - 4{$ENDIF},
    1, TextAlignCenter, Caption);
end;

{ ADDRESS: MAIN 0x00043603 }
procedure TEndeform.DrawReleasedEndMenuButtonCaption(ButtonIndex: ShortInt; Caption: string);
begin
  DrawBitmapText(EndeImage, GFX.FontBody,
    EndMenuBounds.Rows[ButtonIndex].Left + 2,
    EndMenuBounds.Rows[ButtonIndex].Top + 1,
    EndMenuBounds.Rows[ButtonIndex].Right -
      EndMenuBounds.Rows[ButtonIndex].Left{$IFDEF PLUS} - 4{$ENDIF},
    1, TextAlignCenter, Caption);
end;

const
  EndMenuRegionWindow = 0;
  EndMenuRegionClose = 1;
  EndMenuRegionTitleBar = 2;
  EndMenuRegionPrompt = 3;
  EndMenuRegionCancel = 4;
  EndMenuRegionCancelHit = 5;
  EndMenuRegionConfirm = 6;
  EndMenuRegionConfirmHit = 7;

{ ADDRESS: MAIN 0x0004367c }
procedure TEndeform.RestoreReleasedEndMenuButton(ButtonIndex: ShortInt);
begin
  RestoreEndMenuButtonBackground(ButtonIndex);
  case ButtonIndex of
    EndMenuRegionConfirm:
      DrawReleasedEndMenuButtonCaption(ButtonIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionConfirm]);
    EndMenuRegionCancel:
      DrawReleasedEndMenuButtonCaption(ButtonIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionCancel]);
  end;
end;

{ ADDRESS: MAIN 0x000436ce }
procedure TEndeform.DrawPressedEndMenuButton(ButtonIndex: ShortInt);
var
  SourceDC, DestinationDC: HDC;
begin
{$IFDEF PLUS}
  DestinationDC := LogicalCanvas(EndeImage).Handle;
{$ELSE}
  DestinationDC := EndeImage.Canvas.Handle;
{$ENDIF}
  { Native callers supply 1/4/6; other source handles are undefined. }
  case ButtonIndex of
    EndMenuRegionClose: SourceDC := Graphics.TBitmap(MAP.SharedButtonBitmaps[MAP.SharedBitmapClosePressed]).Canvas.Handle;
    { kept: this label order is the native compare order; sorting the labels changes the generated code. }
    EndMenuRegionConfirm, EndMenuRegionCancel:
      SourceDC := Graphics.TBitmap(MAP.EndMenuResources.PressedButtonsBitmapPtr).Canvas.Handle;
  end;
  WinProcs.BitBlt(DestinationDC,
    EndMenuBounds.Rows[ButtonIndex].Left,
    EndMenuBounds.Rows[ButtonIndex].Top,
    EndMenuBounds.Rows[ButtonIndex].Right -
      EndMenuBounds.Rows[ButtonIndex].Left + 1,
    EndMenuBounds.Rows[ButtonIndex].Bottom -
      EndMenuBounds.Rows[ButtonIndex].Top + 1, SourceDC, 0, 0, SRCCOPY);
  case ButtonIndex of
    EndMenuRegionConfirm:
      DrawPressedEndMenuButtonCaption(ButtonIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionConfirm]);
    EndMenuRegionCancel:
      DrawPressedEndMenuButtonCaption(ButtonIndex,
        MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionCancel]);
  end;
end;

{ ADDRESS: MAIN 0x000437dd }
procedure TEndeform.EndeImageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
    if PointInEndMenuRegion(X, Y, EndMenuRegionClose) then
    begin
      MAP.EndMenuResources.PressedControlId := EndMenuRegionClose;
      DrawPressedEndMenuButton(EndMenuRegionClose);
      EndeImage.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if PointInEndMenuRegion(X, Y, EndMenuRegionCancelHit) then
    begin
      MAP.EndMenuResources.PressedControlId := EndMenuRegionCancelHit;
      DrawPressedEndMenuButton(EndMenuRegionCancel);
      EndeImage.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if PointInEndMenuRegion(X, Y, EndMenuRegionConfirmHit) then
    begin
      MAP.EndMenuResources.PressedControlId := EndMenuRegionConfirmHit;
      DrawPressedEndMenuButton(EndMenuRegionConfirm);
      EndeImage.Refresh;
      PlaySoundEffect(SoundButtonHigh);
    end
    else if PointInEndMenuRegion(X, Y, EndMenuRegionTitleBar) then
    begin
      MAP.EndMenuResources.PressedControlId := EndMenuRegionTitleBar;
      WinProcs.GetCursorPos(DragOffset);
      DragOffset.X := DragOffset.X - Left;
      DragOffset.Y := DragOffset.Y - Top;
      Height := 16{$IFDEF PLUS} * UIScale{$ENDIF};
    end;
end;

{ ADDRESS: MAIN 0x000438d4 }
procedure TEndeform.EndeImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  CursorPos: TPoint absolute MAP.WindowDragCursor;
begin
  if (MAP.EndMenuResources.PressedControlId = EndMenuRegionTitleBar) and (ssLeft in Shift) then
  begin
    WinProcs.GetCursorPos(CursorPos);
    Left := Integer(GFX.MinInt32(LongInt(Integer(MAP.DisplayWidth) - Width),
        GFX.MaxInt32(0, LongInt(CursorPos.X - DragOffset.X))));
    Top := Integer(GFX.MinInt32(LongInt(Integer(MAP.DisplayHeight) - Height),
        GFX.MaxInt32(0, LongInt(CursorPos.Y - DragOffset.Y))));
  end;
end;

{ ADDRESS: MAIN 0x0004395f }
procedure TEndeform.EndeImageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
  begin
    if MAP.EndMenuResources.PressedControlId = EndMenuRegionClose then
    begin
      RestoreReleasedEndMenuButton(EndMenuRegionClose);
      EndeImage.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if PointInEndMenuRegion(X, Y, EndMenuRegionClose) then
      begin
        Hide;
        ResumeMainAnimationTimer;
      end;
    end
    else if MAP.EndMenuResources.PressedControlId = EndMenuRegionCancelHit then
    begin
      RestoreReleasedEndMenuButton(EndMenuRegionCancel);
      EndeImage.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if PointInEndMenuRegion(X, Y, EndMenuRegionCancelHit) then
      begin
        Hide;
        ResumeMainAnimationTimer;
      end;
    end
    else if MAP.EndMenuResources.PressedControlId = EndMenuRegionConfirmHit then
    begin
      RestoreReleasedEndMenuButton(EndMenuRegionConfirm);
      EndeImage.Refresh;
      PlaySoundEffect(SoundButtonLow);
      if PointInEndMenuRegion(X, Y, EndMenuRegionConfirmHit) then
      begin
        Hide;
        QuitInProgress := 1;
        Application.ProcessMessages;
        SaveGameToFile(MAP.MapScenarioSoundPaths.MapDirectory + 'Last.map');
        SCHLUSS.TSchlussform(MAP.EndingFormPtr).ShowQuitMovie;
        QuitInProgress := 0;
      end;
    end
    else if MAP.EndMenuResources.PressedControlId = EndMenuRegionTitleBar then
{$IFDEF PLUS}
      Height := (EndMenuBounds.Rows[EndMenuRegionWindow].Bottom + 1) * UIScale;
{$ELSE}
      Height := EndMenuBounds.Rows[EndMenuRegionWindow].Bottom + 1;
{$ENDIF}
    MAP.EndMenuResources.PressedControlId := 0;
  end;
end;

{ ADDRESS: MAIN 0x00043aad }
procedure TEndeform.DrawEndMenuCaptions;
begin
  DrawReleasedEndMenuButtonCaption(EndMenuRegionConfirm,
    MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionConfirm]);
  DrawReleasedEndMenuButtonCaption(EndMenuRegionCancel,
    MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionCancel]);
  DrawBitmapText(EndeImage, GFX.FontTitle,
    EndMenuBounds.Rows[EndMenuRegionTitleBar].Left,
    EndMenuBounds.Rows[EndMenuRegionTitleBar].Top + 1,
    EndMenuBounds.Rows[EndMenuRegionTitleBar].Right -
      EndMenuBounds.Rows[EndMenuRegionTitleBar].Left,
    1, TextAlignCenter, MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionEndTitle]);
  GFX.DrawBitmapText(EndeImage, GFX.FontPrompt,
    EndMenuBounds.Rows[EndMenuRegionPrompt].Left,
    EndMenuBounds.Rows[EndMenuRegionPrompt].Top,
    EndMenuBounds.Rows[EndMenuRegionPrompt].Right -
      EndMenuBounds.Rows[EndMenuRegionPrompt].Left,
    1, TextAlignCenter, MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionEndPrompt]);
end;

{ ADDRESS: MAIN 0x00043b5f }
procedure TEndeform.FormShow(Sender: TObject);
var
  SourceDC, DestinationDC: HDC;
begin
  PauseMainAnimationTimer;
  DATEN.SaveAndDisableOtherWindows(DATEN.WindowIndexEndMenu);
  Enabled := True;
{$IFDEF WIN32}
  Move(DATMENU.FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset], FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset],
    SizeOf(TEndMenuBoundsRows) - SizeOf(EndMenuBoundsContinuationBytes));
  Move(EndMenuBoundsContinuationBytes, FileEndMenuBoundsBytes[SizeOf(DATMENU.FileEndMenuBoundsBytes)],
    SizeOf(EndMenuBoundsContinuationBytes));
{$ENDIF}
  Top := (Integer(MAP.DisplayHeight) -
    EndMenuBounds.Rows[EndMenuRegionWindow].Bottom) div 2;
  Left := (Integer(MAP.DisplayWidth) -
    EndMenuBounds.Rows[EndMenuRegionWindow].Right) div 2;
  Width := EndMenuBounds.Rows[EndMenuRegionWindow].Right + 1;
  Height := EndMenuBounds.Rows[EndMenuRegionWindow].Bottom + 1;
  EndeImage.Top := 0;
  EndeImage.Left := 0;
  EndeImage.Width := EndMenuBounds.Rows[EndMenuRegionWindow].Right + 1;
  EndeImage.Height := EndMenuBounds.Rows[EndMenuRegionWindow].Bottom + 1;
  UIBASE.PBitmapReference(@MAP.EndMenuResources.BackgroundBitmapPtr)^ := Graphics.TBitmap.Create;
  UIBASE.PBitmapReference(@MAP.EndMenuResources.BackgroundBitmapPtr)^.LoadFromFile(MAP.BitmapDirectory + 'Exitform.BMP');
  UIBASE.PBitmapReference(@MAP.EndMenuResources.PressedButtonsBitmapPtr)^ := Graphics.TBitmap.Create;
  UIBASE.PBitmapReference(@MAP.EndMenuResources.PressedButtonsBitmapPtr)^.LoadFromFile(MAP.BitmapDirectory + 'BilButPr.BMP');
  SourceDC := UIBASE.PBitmapReference(@MAP.EndMenuResources.BackgroundBitmapPtr)^.Canvas.Handle;
{$IFDEF PLUS}
  DestinationDC := LogicalCanvas(EndeImage).Handle;
{$ELSE}
  DestinationDC := EndeImage.Canvas.Handle;
{$ENDIF}
  WinProcs.BitBlt(DestinationDC, 0, 0, Width, Height, SourceDC, 0, 0, SRCCOPY);
{$IFDEF PLUS}
  PrepareScaledBitmap(EndeImage);
  ScalePanel(Self, EndeImage);
{$ENDIF}
  DrawEndMenuCaptions;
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
        SCHLUSS.TSchlussform(MAP.EndingFormPtr).ShowQuitMovie;
        QuitInProgress := 0;
      end;
  end;
end;

{$IFNDEF ENGLISH}
{$F-}
{ ADDRESS: MAIN 0x00043dc4 }
procedure LoadCommonTextResources;
var
  CaptionFile: Text;
  CaptionIndex: ShortInt;
  UnusedFrameByte: Byte;
  HintIndex: ShortInt;
begin
  {$I-}
  Assign(CaptionFile, MAP.TextDirectory + 'Sonstige.txt');
  Reset(CaptionFile);
  ReadLn(CaptionFile);
  ReadLn(CaptionFile, MAP.CurrencyDisplayState.Factor);
  for CaptionIndex := 0 to DATEN.CommonMenuCaptionCount - 1 do
  begin
    ReadLn(CaptionFile);
    ReadLn(CaptionFile, MAP.SharedTextPointers.CommonCaptionsPtr^[CaptionIndex]);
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
begin
  GetMem(MAP.SharedTextPointers.CommonCaptionsPtr, SizeOf(MAP.TCommonMenuCaptions));
  GetMem(MAP.SharedTextPointers.CurrencyTextPtr, SizeOf(string));
  GetMem(UnusedTextBuffer, SizeOf(MAP.TUnusedTextBuffer));
  GetMem(ContextHints, SizeOf(DATEN.TContextHintRows));
  LoadCommonTextResources;
  MAP.SharedTextPointers.CurrencyTextPtr^ := MAP.SharedTextPointers.CommonCaptionsPtr^[MAP.CommonCaptionCurrency];
end;

{ ADDRESS: MAIN 0x00043f02 }
procedure ReleaseCommonTextResources;
begin
  FreeMem(UnusedTextBuffer, SizeOf(MAP.TUnusedTextBuffer));
  FreeMem(MAP.SharedTextPointers.CommonCaptionsPtr, SizeOf(MAP.TCommonMenuCaptions));
  FreeMem(MAP.SharedTextPointers.CurrencyTextPtr, SizeOf(string));
  FreeMem(ContextHints, SizeOf(DATEN.TContextHintRows));
end;

{ ADDRESS: MAIN 0x00043f47 }
procedure WriteCommonTextStateHook(var StateFile: file);
begin
end;

{ ADDRESS: MAIN 0x00043f4e }
procedure ReadCommonTextStateHook(var StateFile: file);
begin
end;
{$ENDIF}
end.
