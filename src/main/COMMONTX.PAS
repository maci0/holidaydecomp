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
  KOMPASS, MONITOR, DARSTELL, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, ANIM, EREIGN,
  SOUND, MAP, UEMAP2, UIBASE;
{$ELSE}
uses ENDE, MAP, ExtCtrls, Graphics, Controls, Forms, Classes, DATEN, UIBASE, SCHIRM, WinProcs,
  WinTypes, ABRECHNE, BAUMENU, TIMEEVNT, AUKTION, SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS,
  MONITOR, DARSTELL, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, WASNUN, PAUSE, HELP,
  ANIM, EREIGN, SOUND, UEMAP2;
{$ENDIF}

{$F-}
{ ADDRESS: ENGLISH 0x00023e42 }
procedure LoadCommonTextResources;
type
  TCommonTextPath = string;
  PCommonTextPath = ^TCommonTextPath;
var
  TextFile: Text;
  CaptionIndex: ShortInt;
  Reserved: Byte; { Preserve the native gap before the second counter. }
  HintIndex: ShortInt;
begin
  {$I-}
{$IFDEF ENGLISH}
  Assign(TextFile, PCommonTextPath(@MAP.UpgradeDirectoryPath)^ + 'Sonstige.txt');
{$ELSE}
  Assign(TextFile, PCommonTextPath(@MAP.TextFilesDirectory[0])^ + 'Sonstige.txt');
{$ENDIF}
  Reset(TextFile);
  ReadLn(TextFile);
  ReadLn(TextFile, MAP.CurrencyDisplayState.Factor);
  for CaptionIndex := 0 to DATEN.CommonMenuCaptionCount - 1 do
  begin
    ReadLn(TextFile);
    ReadLn(TextFile, DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[CaptionIndex]);
  end;
  ReadLn(TextFile);
  for HintIndex := 0 to DATEN.ContextHintCount - 1 do
    ReadLn(TextFile, DATEN.PContextHintRows(ContextHints)^[HintIndex]);
  Close(TextFile);
  {$I+}
end;
{$F+}

type
  TUnresolvedCommonTextBuffer = array[0..1223] of Byte;

{ ADDRESS: ENGLISH 0x00023f24 }
procedure InitializeCommonTextResources;
type
  TCurrentCaption = string;
  PCurrentCaption = ^TCurrentCaption;
begin
  GetMem(MAP.SharedTextPointers.CommonCaptionsPtr, SizeOf(DATEN.TCommonMenuCaptions));
  GetMem(MAP.SharedTextPointers.CurrencyTextPtr, SizeOf(string));
  GetMem(UnresolvedBuffer, SizeOf(TUnresolvedCommonTextBuffer));
  GetMem(ContextHints, SizeOf(DATEN.TContextHintRows));
  LoadCommonTextResources;
  PCurrentCaption(MAP.SharedTextPointers.CurrencyTextPtr)^ :=
    DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[5];
end;

{ ADDRESS: ENGLISH 0x00023f80 }
procedure ReleaseCommonTextResources;
begin
  FreeMem(UnresolvedBuffer, SizeOf(TUnresolvedCommonTextBuffer));
  FreeMem(MAP.SharedTextPointers.CommonCaptionsPtr, SizeOf(DATEN.TCommonMenuCaptions));
  FreeMem(MAP.SharedTextPointers.CurrencyTextPtr, SizeOf(string));
  FreeMem(ContextHints, SizeOf(DATEN.TContextHintRows));
end;

procedure WriteStateHook(var StateFile: file);
begin
end;

procedure ReadStateHook(var StateFile: file);
begin
end;
end.
