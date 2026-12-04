unit Ende;
{ Reconstructed scaffold, holiday.exe code segment 4 (16212 bytes).
  This is form unit for TEndeform; the original kept its forms inside the segment's own  unit
  (docs/tree.md).
  Evidence: form TEndeform, 1 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

uses ExtCtrls, Graphics, Controls, Forms, Classes, DATEN, SEG24, SCHIRM;

procedure RestoreEndMenuButtonBackground(A0: ShortInt; A1: Pointer);
procedure DrawPressedEndMenuButtonCaption(A0: ShortInt; A1: string; A2: Pointer);
procedure DrawReleasedEndMenuButtonCaption(A0: ShortInt; A1: string; A2: Pointer);
procedure RestoreReleasedEndMenuButton(A0: ShortInt; A1: Pointer);
procedure DrawPressedEndMenuButton(A0: ShortInt; A1: Pointer);
procedure DrawEndMenuCaptions(A0: Pointer);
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
{$IFDEF ENGLISH}
uses WINPROCS, WINTYPES, HELP, ABRECHNE, BAUMENU, TIMEEVNT, AUKTION, WASNUN, PAUSE, SABOTAGE, GFX,
  INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL, LADEN, WAVEFX, HIGHSCOR, SCHLUSS, GELDMENU, SEG15,
  UBERMENU, ANIM, EREIGN, SOUND, MAP, UEMAP2;
{$ELSE}
uses WinProcs, WinTypes, ABRECHNE, BAUMENU, TIMEEVNT, AUKTION, SABOTAGE, GFX, INFOBOXU, DATMENU,
  KOMPASS, MONITOR, DARSTELL, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, SEG15, UBERMENU, WASNUN, PAUSE,
  HELP, ANIM, EREIGN, SOUND, MAP, UEMAP2;
{$ENDIF}

{$ELSE}
uses WinProcs, WinTypes, ABRECHNE, BAUMENU, AUKTION, SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS,
  MONITOR, DARSTELL, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, SEG15, UBERMENU, WASNUN, PAUSE, HELP,
  ANIM, EREIGN, SOUND, MAP, UEMAP2;
{$ENDIF}

{$F-}
{ ADDRESS: MAIN 0x0004347d }
function PointInEndMenuRegion(A0, A1: Integer; A2: ShortInt): Boolean;
type
  TBounds347D = packed record
    AMin, BMin, AMax, BMax: Integer;
  end;
  TBoundsRows347D = array[0..7] of TBounds347D;
  PBoundsRows347D = ^TBoundsRows347D;
begin
  PointInEndMenuRegion := GFX.PointWithinBounds(A0, A1,
    PBoundsRows347D(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[A2].AMin,
    PBoundsRows347D(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[A2].BMin,
    PBoundsRows347D(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[A2].AMax,
    PBoundsRows347D(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[A2].BMax);
end;
{$F+}

{ ADDRESS: MAIN 0x000434ca }
procedure RestoreEndMenuButtonBackground(A0: ShortInt; A1: Pointer);
type
  TView34CA = packed record
    Pad: array[0..$17B] of Byte;
    Image: TImage;
  end;
  PView34CA = ^TView34CA;
  TBounds34CA = packed record
    AMin, BMin, AMax, BMax: Integer;
  end;
  TBoundsRows34CA = array[0..7] of TBounds34CA;
  PBoundsRows34CA = ^TBoundsRows34CA;
  PPointer34CA = ^Pointer;
var Src, Dest: Word;
begin
  Src := Graphics.TBitmap(PPointer34CA(@MAP.Pad6616[0])^).Canvas.Handle;
  Dest := PView34CA(A1)^.Image.Canvas.Handle;
  WinProcs.BitBlt(Dest,
    PBoundsRows34CA(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[A0].AMin,
    PBoundsRows34CA(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[A0].BMin,
    PBoundsRows34CA(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[A0].AMax -
      PBoundsRows34CA(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[A0].AMin + 1,
    PBoundsRows34CA(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[A0].BMax -
      PBoundsRows34CA(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[A0].BMin + 1,
    Src,
    PBoundsRows34CA(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[A0].AMin,
    PBoundsRows34CA(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[A0].BMin, $00CC0020);
end;

{ ADDRESS: MAIN 0x00043588 }
procedure DrawPressedEndMenuButtonCaption(A0: ShortInt; A1: string; A2: Pointer);
type
  TView3588 = packed record
    Pad: array[0..$17B] of Byte;
    Image: Pointer;
  end;
  PView3588 = ^TView3588;
  TBounds3588 = packed record
    AMin, BMin, AMax, BMax: Integer;
  end;
  TBoundsRows3588 = array[0..7] of TBounds3588;
  PBoundsRows3588 = ^TBoundsRows3588;
begin
  GFX.DrawBitmapText(PView3588(A2)^.Image, 9,
    PBoundsRows3588(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[A0].AMin + 3,
    PBoundsRows3588(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[A0].BMin + 2,
    PBoundsRows3588(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[A0].AMax -
      PBoundsRows3588(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[A0].AMin,
    1, 1, A1);
end;

{ ADDRESS: MAIN 0x00043603 }
procedure DrawReleasedEndMenuButtonCaption(A0: ShortInt; A1: string; A2: Pointer);
type
  TView3603 = packed record
    Pad: array[0..$17B] of Byte;
    Image: Pointer;
  end;
  PView3603 = ^TView3603;
  TBounds3603 = packed record
    AMin, BMin, AMax, BMax: Integer;
  end;
  TBoundsRows3603 = array[0..7] of TBounds3603;
  PBoundsRows3603 = ^TBoundsRows3603;
begin
  GFX.DrawBitmapText(PView3603(A2)^.Image, 9,
    PBoundsRows3603(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[A0].AMin + 2,
    PBoundsRows3603(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[A0].BMin + 1,
    PBoundsRows3603(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[A0].AMax -
      PBoundsRows3603(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[A0].AMin,
    1, 1, A1);
end;

{ ADDRESS: MAIN 0x0004367c }
procedure RestoreReleasedEndMenuButton(A0: ShortInt; A1: Pointer);
type
  PPointer367C = ^Pointer;
  TTexts367C = DATEN.TCommonMenuCaptions;
  PTexts367C = DATEN.PCommonMenuCaptions;
begin
  RestoreEndMenuButtonBackground(A0, @A1^);
  case A0 of
  6:
    DrawReleasedEndMenuButtonCaption(A0, PTexts367C(PPointer367C(@MAP.Pad734E[0])^)^[3], @A1^);
  4:
    DrawReleasedEndMenuButtonCaption(A0, PTexts367C(PPointer367C(@MAP.Pad734E[0])^)^[4], @A1^);
  end;
end;

{ ADDRESS: MAIN 0x000436ce }
procedure DrawPressedEndMenuButton(A0: ShortInt; A1: Pointer);
type
  TView36CE = packed record
    Pad: array[0..$17B] of Byte;
    Image: TImage;
  end;
  PView36CE = ^TView36CE;
  TBounds36CE = packed record
    AMin, BMin, AMax, BMax: Integer;
  end;
  TBoundsRows36CE = array[0..7] of TBounds36CE;
  PBoundsRows36CE = ^TBoundsRows36CE;
  TTexts36CE = DATEN.TCommonMenuCaptions;
  PTexts36CE = DATEN.PCommonMenuCaptions;
  PPointer36CE = ^Pointer;
var Src, Dest: Word;
begin
  Dest := PView36CE(A1)^.Image.Canvas.Handle;
  { Native callers supply 1/4/6; other source handles are undefined. }
  case A0 of
  1: Src := Graphics.TBitmap(MAP.ShutdownObjects[1]).Canvas.Handle;
  6, 4: Src := Graphics.TBitmap(PPointer36CE(@MAP.Pad6616[4])^).Canvas.Handle;
  end;
  WinProcs.BitBlt(Dest,
    PBoundsRows36CE(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[A0].AMin,
    PBoundsRows36CE(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[A0].BMin,
    PBoundsRows36CE(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[A0].AMax -
      PBoundsRows36CE(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[A0].AMin + 1,
    PBoundsRows36CE(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[A0].BMax -
      PBoundsRows36CE(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[A0].BMin + 1,
    Src, 0, 0, $00CC0020);
  case A0 of
  6: DrawPressedEndMenuButtonCaption(A0, PTexts36CE(PPointer36CE(@MAP.Pad734E[0])^)^[3], @A1^);
  4: DrawPressedEndMenuButtonCaption(A0, PTexts36CE(PPointer36CE(@MAP.Pad734E[0])^)^[4], @A1^);
  end;
end;

{ ADDRESS: MAIN 0x000437dd }
procedure TEndeform.EndeImageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  PPoint37DD = ^TPoint;
  PReceiver37DD = ^Byte;
begin
  if Button = mbLeft then
  begin
    if PointInEndMenuRegion(X, Y, 1) then
    begin
      MAP.Pad6616[8] := 1;
      DrawPressedEndMenuButton(1, @PReceiver37DD(Self)^);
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
      MAP.Pad6616[8] := 5;
      DrawPressedEndMenuButton(4, @PReceiver37DD(Self)^);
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
      MAP.Pad6616[8] := 7;
      DrawPressedEndMenuButton(6, @PReceiver37DD(Self)^);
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
      MAP.Pad6616[8] := 2;
      WinProcs.GetCursorPos(PPoint37DD(@MAP.P6046)^);
      PPoint37DD(@MAP.P6046)^.X := PPoint37DD(@MAP.P6046)^.X - Left;
      PPoint37DD(@MAP.P6046)^.Y := PPoint37DD(@MAP.P6046)^.Y - Top;
      Height := $10;
    end;
  end;
end;

{ ADDRESS: MAIN 0x000438d4 }
procedure TEndeform.EndeImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
type
  PPoint38D4 = ^TPoint;
begin
  if (MAP.Pad6616[8] = 2) and (ssLeft in Shift) then
  begin
    WinProcs.GetCursorPos(PPoint38D4(@MAP.P6042)^);
    TControl(Self).Left := Integer(GFX.MinInt32(
      LongInt(Integer(MAP.W54FC) - TControl(Self).Width),
      GFX.MaxInt32(0, LongInt(PPoint38D4(@MAP.P6042)^.X - PPoint38D4(@MAP.P6046)^.X))));
    TControl(Self).Top := Integer(GFX.MinInt32(
      LongInt(Integer(MAP.W54FE) - TControl(Self).Height),
      GFX.MaxInt32(0, LongInt(PPoint38D4(@MAP.P6042)^.Y - PPoint38D4(@MAP.P6046)^.Y))));
  end;
end;

{ ADDRESS: MAIN 0x0004395f }
procedure TEndeform.EndeImageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
type
  PPointer395F = ^Pointer;
  TRoot395F = string;
  PRoot395F = ^TRoot395F;
  PReceiver395F = ^Byte;
  PHeight395F = ^Integer;
begin
  if Button = mbLeft then
  begin
    if MAP.Pad6616[8] = 1 then
    begin
      RestoreReleasedEndMenuButton(1, @PReceiver395F(Self)^);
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
    else if MAP.Pad6616[8] = 5 then
    begin
      RestoreReleasedEndMenuButton(4, @PReceiver395F(Self)^);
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
    else if MAP.Pad6616[8] = 7 then
    begin
      RestoreReleasedEndMenuButton(6, @PReceiver395F(Self)^);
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
        PRec6612(Self)^.B180 := 1;
        Application.ProcessMessages;
        MONITOR.SaveGameToFile(PRoot395F(@MAP.TileAnchorA[$2C])^ + 'Last.map');
        SCHLUSS.ShowQuitMovie(@Byte(PPointer395F(@MAP.EndingMusicStateView[4])^^));
        PRec6612(Self)^.B180 := 0;
      end;
    end
    else if MAP.Pad6616[8] = 2 then
      Height := PHeight395F(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 6])^ + 1;
    MAP.Pad6616[8] := 0;
  end;
end;

{ ADDRESS: MAIN 0x00043aad }
procedure DrawEndMenuCaptions(A0: Pointer);
type
  TView3AAD = packed record
    Pad: array[0..$17B] of Byte;
    Image: Pointer;
  end;
  PView3AAD = ^TView3AAD;
  TBounds3AAD = packed record
    AMin, BMin, AMax, BMax: Integer;
  end;
  TBoundsRows3AAD = array[0..7] of TBounds3AAD;
  PBoundsRows3AAD = ^TBoundsRows3AAD;
  TTexts3AAD = DATEN.TCommonMenuCaptions;
  PTexts3AAD = DATEN.PCommonMenuCaptions;
  PPointer3AAD = ^Pointer;
begin
  DrawReleasedEndMenuButtonCaption(6, PTexts3AAD(PPointer3AAD(@MAP.Pad734E[0])^)^[3], @A0^);
  DrawReleasedEndMenuButtonCaption(4, PTexts3AAD(PPointer3AAD(@MAP.Pad734E[0])^)^[4], @A0^);
  GFX.DrawBitmapText(PView3AAD(A0)^.Image, 1,
    PBoundsRows3AAD(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[2].AMin,
    PBoundsRows3AAD(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[2].BMin + 1,
    PBoundsRows3AAD(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[2].AMax -
      PBoundsRows3AAD(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[2].AMin,
    1, 1, PTexts3AAD(PPointer3AAD(@MAP.Pad734E[0])^)^[1]);
  GFX.DrawBitmapText(PView3AAD(A0)^.Image, 7,
    PBoundsRows3AAD(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[3].AMin,
    PBoundsRows3AAD(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[3].BMin,
    PBoundsRows3AAD(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[3].AMax -
      PBoundsRows3AAD(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset])^[3].AMin,
    1, 1, PTexts3AAD(PPointer3AAD(@MAP.Pad734E[0])^)^[2]);
end;

{ ADDRESS: MAIN 0x00043b5f }
procedure TEndeform.FormShow;
type
  TEndMenuBitmap = Graphics.TBitmap;
  PEndMenuBitmap = ^TEndMenuBitmap;
  TBitmapDirectoryPath = string;
  PBitmapDirectoryPath = ^TBitmapDirectoryPath;
  PEndMenuExtent = ^Integer;
  PEndMenuReceiverByte = ^Byte;
var Src, Dest: Word;
begin
  PauseMainAnimationTimer;
  DATEN.SaveAndDisableOtherWindows(3);
  Enabled := True;
  Top := (Integer(MAP.W54FE) - PEndMenuExtent(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 6])^) div 2;
  Left := (Integer(MAP.W54FC) - PEndMenuExtent(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 4])^) div 2;
  Width := PEndMenuExtent(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 4])^ + 1;
  Height := PEndMenuExtent(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 6])^ + 1;
  EndeImage.Top := 0;
  EndeImage.Left := 0;
  EndeImage.Width := PEndMenuExtent(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 4])^ + 1;
  EndeImage.Height := PEndMenuExtent(@FileEndMenuBoundsBytes[DATEN.EndMenuBoundsOffset + 6])^ + 1;
  PEndMenuBitmap(@MAP.Pad6616[0])^ := Graphics.TBitmap.Create;
  PEndMenuBitmap(@MAP.Pad6616[0])^.LoadFromFile(PBitmapDirectoryPath(@MAP.G4F98[0])^ + 'Exitform.BMP');
  PEndMenuBitmap(@MAP.Pad6616[4])^ := Graphics.TBitmap.Create;
  PEndMenuBitmap(@MAP.Pad6616[4])^.LoadFromFile(PBitmapDirectoryPath(@MAP.G4F98[0])^ + 'BilButPr.BMP');
  Src := PEndMenuBitmap(@MAP.Pad6616[0])^.Canvas.Handle;
  Dest := EndeImage.Canvas.Handle;
  WinProcs.BitBlt(Dest, 0, 0, Width, Height, Src, 0, 0, $00CC0020);
  DrawEndMenuCaptions(@PEndMenuReceiverByte(Self)^);
  EndeImage.Refresh;
end;

{ ADDRESS: MAIN 0x00043d05 }
procedure TEndeform.FormHide;
type
  PObject3D05 = ^TObject;
begin
  PObject3D05(@MAP.Pad6616[0])^.Free;
  PObject3D05(@MAP.Pad6616[4])^.Free;
  DATEN.RestoreWindowEnabledStates;
end;

{ ADDRESS: MAIN 0x00043d30 }
procedure TEndeform.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
type
  PPointer3D30 = ^Pointer;
  TRoot3D30 = string;
  PRoot3D30 = ^TRoot3D30;
begin
  case Key of
  $20, $1B:
    if PRec6612(Self)^.B180 = 0 then
    begin
      Hide;
      ResumeMainAnimationTimer;
    end;
  $0D:
    begin
      Hide;
      PRec6612(Self)^.B180 := 1;
      Application.ProcessMessages;
      MONITOR.SaveGameToFile(PRoot3D30(@MAP.TileAnchorA[$2C])^ + 'Last.map');
      SCHLUSS.ShowQuitMovie(@Byte(PPointer3D30(@MAP.EndingMusicStateView[4])^^));
      PRec6612(Self)^.B180 := 0;
    end;
  end;
end;

{$IFNDEF ENGLISH}
{$F-}
{ ADDRESS: MAIN 0x00043dc4 }
procedure LoadCommonTextResources;
{$I-}
type
  PLong3DC4 = ^LongInt;
  PPointer3DC4 = ^Pointer;
  TRoot3DC4 = string;
  PRoot3DC4 = ^TRoot3DC4;
  TTextTable3DC4 = DATEN.TCommonMenuCaptions;
  PTextTable3DC4 = DATEN.PCommonMenuCaptions;
  TShortRows3DC4 = array[0..34] of string[30];
  PShortRows3DC4 = ^TShortRows3DC4;
var
  F: Text;
  I: ShortInt;
  Reserved: Byte; { Preserve the native gap before the second counter. }
  J: ShortInt;
begin
{$IFDEF ENGLISH}
  Assign(F, PRoot3DC4(@MAP.UpgradeDirectoryPath)^ + 'Sonstige.txt');
{$ELSE}
  Assign(F, PRoot3DC4(@MAP.AuktionTxt[0])^ + 'Sonstige.txt');
{$ENDIF}
  Reset(F);
  ReadLn(F);
  ReadLn(F, PLong3DC4(@MAP.TileAnchorB[$100])^);
  for I := 0 to DATEN.CommonMenuCaptionCount - 1 do
  begin
    ReadLn(F);
    ReadLn(F, PTextTable3DC4(PPointer3DC4(@MAP.Pad734E[0])^)^[I]);
  end;
  ReadLn(F);
  for J := 0 to 34 do
    ReadLn(F, PShortRows3DC4(ContextHints)^[J]);
  Close(F);
end;
{$I+}
{$F+}

{ ADDRESS: MAIN 0x00043ea6 }
procedure InitializeCommonTextResources;
type
  PPointer3EA6 = ^Pointer;
  TText3EA6 = string;
  PText3EA6 = ^TText3EA6;
  TTextTable3EA6 = DATEN.TCommonMenuCaptions;
  PTextTable3EA6 = DATEN.PCommonMenuCaptions;
begin
  GetMem(PPointer3EA6(@MAP.Pad734E[0])^, SizeOf(DATEN.TCommonMenuCaptions));
  GetMem(PPointer3EA6(@MAP.Pad734E[4])^, $100);
  GetMem(UnresolvedBuffer, $4C8);
  GetMem(ContextHints, $43D);
  LoadCommonTextResources;
  PText3EA6(PPointer3EA6(@MAP.Pad734E[4])^)^ :=
    PTextTable3EA6(PPointer3EA6(@MAP.Pad734E[0])^)^[5];
end;

{ ADDRESS: MAIN 0x00043f02 }
procedure ReleaseCommonTextResources;
type PPointer3F02 = ^Pointer;
begin
  FreeMem(UnresolvedBuffer, $4C8);
  FreeMem(PPointer3F02(@MAP.Pad734E[0])^, SizeOf(DATEN.TCommonMenuCaptions));
  FreeMem(PPointer3F02(@MAP.Pad734E[4])^, $100);
  FreeMem(ContextHints, $43D);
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
