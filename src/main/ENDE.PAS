unit Ende;
{ Reconstructed Pascal unit for German code segment 4 (16212 bytes).
  Role: form TEndeform (component count 1).
  Native RTTI and form streams preserve published class members.
  Source ownership and language partitions: docs/source-layout.md. }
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
    { shortcut: opaque private storage; name fields as accesses are recovered. }
    UnrecoveredState: array[0..0] of Byte;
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
uses WINPROCS, WINTYPES, HELP, ABRECHNE, BAUMENU, TIMEEVNT, AUKTION, WASNUN, PAUSE, SABOTAGE, GFX,
  INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL, LADEN, WAVEFX, HIGHSCOR, SCHLUSS, GELDMENU,
  WORLDOBJ, UBERMENU, ANIM, EREIGN, SOUND, MAP, UEMAP2;
{$ELSE}
uses WinProcs, WinTypes, ABRECHNE, BAUMENU, AUKTION, SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS,
  MONITOR, DARSTELL, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, WASNUN, PAUSE, HELP,
  ANIM, EREIGN, SOUND, MAP, UEMAP2;
{$ENDIF}

{$F-}
{ ADDRESS: MAIN 0x0004347d }
function PointInEndMenuRegion(X, Y: Integer; RegionIndex: ShortInt): Boolean;
type
  TEndMenuBounds = packed record
    Left, Top, Right, Bottom: Integer;
  end;
  TEndMenuBoundsRows = array[0..7] of TEndMenuBounds;
  PEndMenuBoundsRows = ^TEndMenuBoundsRows;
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
type
  TEndMenuImageView = packed record
    SkippedBeforeImage: array[0..379] of Byte;
    Image: TImage;
  end;
  PEndMenuImageView = ^TEndMenuImageView;
  TEndMenuBounds = packed record
    Left, Top, Right, Bottom: Integer;
  end;
  TEndMenuBoundsRows = array[0..7] of TEndMenuBounds;
  PEndMenuBoundsRows = ^TEndMenuBoundsRows;
  PEndMenuBitmapSlot = ^Pointer;
var Src, Dest: Word;
begin
  Src := Graphics.TBitmap(PEndMenuBitmapSlot(@MAP.EndMenuResources.BackgroundBitmapPtr)^).Canvas.Handle;
  Dest := PEndMenuImageView(Window)^.Image.Canvas.Handle;
  WinProcs.BitBlt(Dest,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Left,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Top,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Right -
      PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Left + 1,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Bottom -
      PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Top + 1,
    Src,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Left,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Top, SRCCOPY);
end;

{ ADDRESS: MAIN 0x00043588 }
procedure DrawPressedEndMenuButtonCaption(ButtonIndex: ShortInt; Caption: string; Window: Pointer);
type
  TEndMenuImageView = packed record
    SkippedBeforeImage: array[0..379] of Byte;
    Image: Pointer;
  end;
  PEndMenuImageView = ^TEndMenuImageView;
  TEndMenuBounds = packed record
    Left, Top, Right, Bottom: Integer;
  end;
  TEndMenuBoundsRows = array[0..7] of TEndMenuBounds;
  PEndMenuBoundsRows = ^TEndMenuBoundsRows;
begin
  GFX.DrawBitmapText(PEndMenuImageView(Window)^.Image, 9,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Left + 3,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Top + 2,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Right -
      PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Left,
    1, 1, Caption);
end;

{ ADDRESS: MAIN 0x00043603 }
procedure DrawReleasedEndMenuButtonCaption(ButtonIndex: ShortInt; Caption: string; Window: Pointer);
type
  TEndMenuImageView = packed record
    SkippedBeforeImage: array[0..379] of Byte;
    Image: Pointer;
  end;
  PEndMenuImageView = ^TEndMenuImageView;
  TEndMenuBounds = packed record
    Left, Top, Right, Bottom: Integer;
  end;
  TEndMenuBoundsRows = array[0..7] of TEndMenuBounds;
  PEndMenuBoundsRows = ^TEndMenuBoundsRows;
begin
  GFX.DrawBitmapText(PEndMenuImageView(Window)^.Image, 9,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Left + 2,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Top + 1,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Right -
      PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Left,
    1, 1, Caption);
end;

{ ADDRESS: MAIN 0x0004367c }
procedure RestoreReleasedEndMenuButton(ButtonIndex: ShortInt; Window: Pointer);
type
  TEndMenuCaptions = DATEN.TCommonMenuCaptions;
  PEndMenuCaptions = DATEN.PCommonMenuCaptions;
begin
  RestoreEndMenuButtonBackground(ButtonIndex, @Window^);
  case ButtonIndex of
  6:
    DrawReleasedEndMenuButtonCaption(ButtonIndex, PEndMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[3], @Window^);
  4:
    DrawReleasedEndMenuButtonCaption(ButtonIndex, PEndMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[4], @Window^);
  end;
end;

{ ADDRESS: MAIN 0x000436ce }
procedure DrawPressedEndMenuButton(ButtonIndex: ShortInt; Window: Pointer);
type
  TEndMenuImageView = packed record
    SkippedBeforeImage: array[0..379] of Byte;
    Image: TImage;
  end;
  PEndMenuImageView = ^TEndMenuImageView;
  TEndMenuBounds = packed record
    Left, Top, Right, Bottom: Integer;
  end;
  TEndMenuBoundsRows = array[0..7] of TEndMenuBounds;
  PEndMenuBoundsRows = ^TEndMenuBoundsRows;
  TEndMenuCaptions = DATEN.TCommonMenuCaptions;
  PEndMenuCaptions = DATEN.PCommonMenuCaptions;
  PEndMenuPointerSlot = ^Pointer;
var Src, Dest: Word;
begin
  Dest := PEndMenuImageView(Window)^.Image.Canvas.Handle;
  { Native callers supply 1/4/6; other source handles are undefined. }
  case ButtonIndex of
  1: Src := Graphics.TBitmap(MAP.ShutdownObjects[1]).Canvas.Handle;
  6, 4: Src := Graphics.TBitmap(PEndMenuPointerSlot(@MAP.EndMenuResources.PressedButtonsBitmapPtr)^).Canvas.Handle;
  end;
  WinProcs.BitBlt(Dest,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Left,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Top,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Right -
      PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Left + 1,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Bottom -
      PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[ButtonIndex].Top + 1,
    Src, 0, 0, SRCCOPY);
  case ButtonIndex of
  6: DrawPressedEndMenuButtonCaption(ButtonIndex, PEndMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[3], @Window^);
  4: DrawPressedEndMenuButtonCaption(ButtonIndex, PEndMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[4], @Window^);
  end;
end;

{ ADDRESS: MAIN 0x000437dd }
procedure TEndeform.EndeImageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  PCursorPoint = ^TPoint;
  PEndMenuReceiver = ^Byte;
begin
  if Button = mbLeft then
  begin
    if PointInEndMenuRegion(X, Y, 1) then
    begin
      MAP.EndMenuResources.PressedControlId := 1;
      DrawPressedEndMenuButton(1, @PEndMenuReceiver(Self)^);
      EndeImage.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else if PointInEndMenuRegion(X, Y, 5) then
    begin
      MAP.EndMenuResources.PressedControlId := 5;
      DrawPressedEndMenuButton(4, @PEndMenuReceiver(Self)^);
      EndeImage.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else if PointInEndMenuRegion(X, Y, 7) then
    begin
      MAP.EndMenuResources.PressedControlId := 7;
      DrawPressedEndMenuButton(6, @PEndMenuReceiver(Self)^);
      EndeImage.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(8);
    end
    else if PointInEndMenuRegion(X, Y, 2) then
    begin
      MAP.EndMenuResources.PressedControlId := 2;
      WinProcs.GetCursorPos(PCursorPoint(@MAP.WindowDragOffset)^);
      PCursorPoint(@MAP.WindowDragOffset)^.X := PCursorPoint(@MAP.WindowDragOffset)^.X - Left;
      PCursorPoint(@MAP.WindowDragOffset)^.Y := PCursorPoint(@MAP.WindowDragOffset)^.Y - Top;
      Height := 16;
    end;
  end;
end;

{ ADDRESS: MAIN 0x000438d4 }
procedure TEndeform.EndeImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
type
  PCursorPoint = ^TPoint;
begin
  if (MAP.EndMenuResources.PressedControlId = 2) and (ssLeft in Shift) then
  begin
    WinProcs.GetCursorPos(PCursorPoint(@MAP.WindowDragCursor)^);
    TControl(Self).Left := Integer(GFX.MinInt32(
      LongInt(Integer(MAP.DisplayWidth) - TControl(Self).Width),
      GFX.MaxInt32(0, LongInt(PCursorPoint(@MAP.WindowDragCursor)^.X - PCursorPoint(@MAP.WindowDragOffset)^.X))));
    TControl(Self).Top := Integer(GFX.MinInt32(
      LongInt(Integer(MAP.DisplayHeight) - TControl(Self).Height),
      GFX.MaxInt32(0, LongInt(PCursorPoint(@MAP.WindowDragCursor)^.Y - PCursorPoint(@MAP.WindowDragOffset)^.Y))));
  end;
end;

{ ADDRESS: MAIN 0x0004395f }
procedure TEndeform.EndeImageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  PEndingFormSlot = ^Pointer;
  TSaveDirectory = string;
  PSaveDirectory = ^TSaveDirectory;
  PEndMenuReceiver = ^Byte;
  PEndMenuHeight = ^Integer;
begin
  if Button = mbLeft then
  begin
    if MAP.EndMenuResources.PressedControlId = 1 then
    begin
      RestoreReleasedEndMenuButton(1, @PEndMenuReceiver(Self)^);
      EndeImage.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
      if PointInEndMenuRegion(X, Y, 1) then
      begin
        Hide;
        ResumeMainAnimationTimer;
      end;
    end
    else if MAP.EndMenuResources.PressedControlId = 5 then
    begin
      RestoreReleasedEndMenuButton(4, @PEndMenuReceiver(Self)^);
      EndeImage.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
      if PointInEndMenuRegion(X, Y, 5) then
      begin
        Hide;
        ResumeMainAnimationTimer;
      end;
    end
    else if MAP.EndMenuResources.PressedControlId = 7 then
    begin
      RestoreReleasedEndMenuButton(6, @PEndMenuReceiver(Self)^);
      EndeImage.Refresh;

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(10);
      if PointInEndMenuRegion(X, Y, 7) then
      begin
        Hide;
        PEndMenuQuitStateView(Self)^.QuitInProgress := 1;
        Application.ProcessMessages;
        MONITOR.SaveGameToFile(PSaveDirectory(@MAP.MapScenarioSoundPaths.MapDirectory)^ + 'Last.map');
        SCHLUSS.ShowQuitMovie(@Byte(PEndingFormSlot(@MAP.EndingFormPtr)^^));
        PEndMenuQuitStateView(Self)^.QuitInProgress := 0;
      end;
    end
    else if MAP.EndMenuResources.PressedControlId = 2 then
      Height := PEndMenuHeight(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 6])^ + 1;
    MAP.EndMenuResources.PressedControlId := 0;
  end;
end;

{ ADDRESS: MAIN 0x00043aad }
procedure DrawEndMenuCaptions(Window: Pointer);
type
  TEndMenuImageView = packed record
    SkippedBeforeImage: array[0..379] of Byte;
    Image: Pointer;
  end;
  PEndMenuImageView = ^TEndMenuImageView;
  TEndMenuBounds = packed record
    Left, Top, Right, Bottom: Integer;
  end;
  TEndMenuBoundsRows = array[0..7] of TEndMenuBounds;
  PEndMenuBoundsRows = ^TEndMenuBoundsRows;
  TEndMenuCaptions = DATEN.TCommonMenuCaptions;
  PEndMenuCaptions = DATEN.PCommonMenuCaptions;
begin
  DrawReleasedEndMenuButtonCaption(6, PEndMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[3], @Window^);
  DrawReleasedEndMenuButtonCaption(4, PEndMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[4], @Window^);
  GFX.DrawBitmapText(PEndMenuImageView(Window)^.Image, 1,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[2].Left,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[2].Top + 1,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[2].Right -
      PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[2].Left,
    1, 1, PEndMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[1]);
  GFX.DrawBitmapText(PEndMenuImageView(Window)^.Image, 7,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[3].Left,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[3].Top,
    PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[3].Right -
      PEndMenuBoundsRows(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[3].Left,
    1, 1, PEndMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[2]);
end;

{ ADDRESS: MAIN 0x00043b5f }
procedure TEndeform.FormShow;
type
  TEndMenuBitmap = Graphics.TBitmap;
  PEndMenuBitmap = ^TEndMenuBitmap;
  TBitmapDirectoryPath = string;
  PEndMenuExtent = ^Integer;
  PEndMenuReceiverByte = ^Byte;
var Src, Dest: Word;
begin
  PauseMainAnimationTimer;
  DATEN.SaveAndDisableOtherWindows(3);
  Enabled := True;
  Top := (Integer(MAP.DisplayHeight) - PEndMenuExtent(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 6])^) div 2;
  Left := (Integer(MAP.DisplayWidth) - PEndMenuExtent(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 4])^) div 2;
  Width := PEndMenuExtent(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 4])^ + 1;
  Height := PEndMenuExtent(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 6])^ + 1;
  EndeImage.Top := 0;
  EndeImage.Left := 0;
  EndeImage.Width := PEndMenuExtent(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 4])^ + 1;
  EndeImage.Height := PEndMenuExtent(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 6])^ + 1;
  PEndMenuBitmap(@MAP.EndMenuResources.BackgroundBitmapPtr)^ := Graphics.TBitmap.Create;
  PEndMenuBitmap(@MAP.EndMenuResources.BackgroundBitmapPtr)^.LoadFromFile(MAP.BitmapDirectory + 'Exitform.BMP');
  PEndMenuBitmap(@MAP.EndMenuResources.PressedButtonsBitmapPtr)^ := Graphics.TBitmap.Create;
  PEndMenuBitmap(@MAP.EndMenuResources.PressedButtonsBitmapPtr)^.LoadFromFile(MAP.BitmapDirectory + 'BilButPr.BMP');
  Src := PEndMenuBitmap(@MAP.EndMenuResources.BackgroundBitmapPtr)^.Canvas.Handle;
  Dest := EndeImage.Canvas.Handle;
  WinProcs.BitBlt(Dest, 0, 0, Width, Height, Src, 0, 0, SRCCOPY);
  DrawEndMenuCaptions(@PEndMenuReceiverByte(Self)^);
  EndeImage.Refresh;
end;

{ ADDRESS: MAIN 0x00043d05 }
procedure TEndeform.FormHide;
type
  PEndMenuBitmapObjectSlot = ^TObject;
begin
  PEndMenuBitmapObjectSlot(@MAP.EndMenuResources.BackgroundBitmapPtr)^.Free;
  PEndMenuBitmapObjectSlot(@MAP.EndMenuResources.PressedButtonsBitmapPtr)^.Free;
  DATEN.RestoreWindowEnabledStates;
end;

{ ADDRESS: MAIN 0x00043d30 }
procedure TEndeform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
type
  PEndingFormSlot = ^Pointer;
  TSaveDirectory = string;
  PSaveDirectory = ^TSaveDirectory;
begin
  case Key of
  32, 27:
    if PEndMenuQuitStateView(Self)^.QuitInProgress = 0 then
    begin
      Hide;
      ResumeMainAnimationTimer;
    end;
  13:
    begin
      Hide;
      PEndMenuQuitStateView(Self)^.QuitInProgress := 1;
      Application.ProcessMessages;
      MONITOR.SaveGameToFile(PSaveDirectory(@MAP.MapScenarioSoundPaths.MapDirectory)^ + 'Last.map');
      SCHLUSS.ShowQuitMovie(@Byte(PEndingFormSlot(@MAP.EndingFormPtr)^^));
      PEndMenuQuitStateView(Self)^.QuitInProgress := 0;
    end;
  end;
end;

{$IFNDEF ENGLISH}
{$F-}
{ ADDRESS: MAIN 0x00043dc4 }
procedure LoadCommonTextResources;
{$I-}
type
  TCommonTextPath = string;
  PCommonTextPath = ^TCommonTextPath;
  TCommonCaptionTable = DATEN.TCommonMenuCaptions;
  PCommonCaptionTable = DATEN.PCommonMenuCaptions;
  TContextHintRows = array[0..34] of string[30];
  PContextHintRows = ^TContextHintRows;
var
  TextFile: Text;
  CaptionIndex: ShortInt;
  Reserved: Byte; { Preserve the native gap before the second counter. }
  HintIndex: ShortInt;
begin
  Assign(TextFile, PCommonTextPath(@MAP.TextFilesDirectory[0])^ + 'Sonstige.txt');
  Reset(TextFile);
  ReadLn(TextFile);
  ReadLn(TextFile, MAP.CurrencyDisplayState.Factor);
  for CaptionIndex := 0 to DATEN.CommonMenuCaptionCount - 1 do
  begin
    ReadLn(TextFile);
    ReadLn(TextFile, PCommonCaptionTable(MAP.SharedTextPointers.CommonCaptionsPtr)^[CaptionIndex]);
  end;
  ReadLn(TextFile);
  for HintIndex := 0 to 34 do
    ReadLn(TextFile, PContextHintRows(ContextHints)^[HintIndex]);
  Close(TextFile);
end;
{$I+}
{$F+}

{ ADDRESS: MAIN 0x00043ea6 }
procedure InitializeCommonTextResources;
type
  TCurrentCaption = string;
  PCurrentCaption = ^TCurrentCaption;
  TCommonCaptionTable = DATEN.TCommonMenuCaptions;
  PCommonCaptionTable = DATEN.PCommonMenuCaptions;
  TContextHintRows = array[0..34] of string[30];
  TUnresolvedCommonTextBuffer = array[0..1223] of Byte;
begin
  GetMem(MAP.SharedTextPointers.CommonCaptionsPtr, SizeOf(DATEN.TCommonMenuCaptions));
  GetMem(MAP.SharedTextPointers.CurrencyTextPtr, SizeOf(String));
  GetMem(UnresolvedBuffer, SizeOf(TUnresolvedCommonTextBuffer));
  GetMem(ContextHints, SizeOf(TContextHintRows));
  LoadCommonTextResources;
  PCurrentCaption(MAP.SharedTextPointers.CurrencyTextPtr)^ :=
    PCommonCaptionTable(MAP.SharedTextPointers.CommonCaptionsPtr)^[5];
end;

{ ADDRESS: MAIN 0x00043f02 }
procedure ReleaseCommonTextResources;
type
  TContextHintRows = array[0..34] of string[30];
  TUnresolvedCommonTextBuffer = array[0..1223] of Byte;
begin
  FreeMem(UnresolvedBuffer, SizeOf(TUnresolvedCommonTextBuffer));
  FreeMem(MAP.SharedTextPointers.CommonCaptionsPtr, SizeOf(DATEN.TCommonMenuCaptions));
  FreeMem(MAP.SharedTextPointers.CurrencyTextPtr, SizeOf(String));
  FreeMem(ContextHints, SizeOf(TContextHintRows));
end;

{ ADDRESS: MAIN 0x00043f47 }
procedure WriteStateHook;
begin
end;

{ ADDRESS: MAIN 0x00043f4e }
procedure ReadStateHook;
begin
end;
{$ENDIF}

end.
