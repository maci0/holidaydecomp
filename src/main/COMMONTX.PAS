unit COMMONTX;
{$F+}
interface
procedure InitializeCommonTextResources;
procedure ReleaseCommonTextResources;
procedure WriteStateHook(var StateFile: file);
procedure ReadStateHook(var StateFile: file);

implementation
{$IFDEF ENGLISH}
uses EXTCTRLS, GRAPHICS, CONTROLS, FORMS, CLASSES, WINPROCS, WINTYPES, HELP, ABRECHNE, DATEN,
  BAUMENU, SCHIRM, ENDE, TIMEEVNT, AUKTION, WASNUN, PAUSE, SABOTAGE, GFX, INFOBOXU, DATMENU,
  KOMPASS, MONITOR, DARSTELL, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, SEG15, UBERMENU, ANIM, EREIGN,
  SOUND, MAP, UEMAP2, SEG24;
{$ELSE}
uses ENDE, MAP, ExtCtrls, Graphics, Controls, Forms, Classes, DATEN, SEG24, SCHIRM, WinProcs,
  WinTypes, ABRECHNE, BAUMENU, TIMEEVNT, AUKTION, SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS,
  MONITOR, DARSTELL, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, SEG15, UBERMENU, WASNUN, PAUSE, HELP,
  ANIM, EREIGN, SOUND, UEMAP2;
{$ENDIF}

{$F-}
{ ADDRESS: ENGLISH 0x00023e42 }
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

{ ADDRESS: ENGLISH 0x00023f24 }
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

{ ADDRESS: ENGLISH 0x00023f80 }
procedure ReleaseCommonTextResources;
type PPointer3F02 = ^Pointer;
begin
  FreeMem(UnresolvedBuffer, $4C8);
  FreeMem(PPointer3F02(@MAP.Pad734E[0])^, SizeOf(DATEN.TCommonMenuCaptions));
  FreeMem(PPointer3F02(@MAP.Pad734E[4])^, $100);
  FreeMem(ContextHints, $43D);
end;

procedure WriteStateHook;
begin
end;

procedure ReadStateHook;
begin
end;
end.
