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
  CaptionFile: Text;
  CaptionIndex: ShortInt;
  UnusedFrameByte: Byte;
  HintIndex: ShortInt;
{$IFDEF HD_WIN32}
  CaptionCount: Integer;
{$ENDIF}
begin
  {$I-}
{$IFDEF ENGLISH}
  Assign(CaptionFile, MAP.UpgradeDirectoryPath + 'Sonstige.txt');
{$ELSE}
  Assign(CaptionFile, PCommonTextPath(@MAP.TextFilesDirectory[0])^ + 'Sonstige.txt');
{$ENDIF}
  Reset(CaptionFile);
  ReadLn(CaptionFile);
  ReadLn(CaptionFile, MAP.CurrencyDisplayState.Factor);
{$IFDEF HD_WIN32}
  CaptionCount := DATEN.CommonMenuCaptionCount;
  if MAP.GermanRetailMedia then
  begin
    Dec(CaptionCount);
    DATEN.PCommonMenuCaptions(MAP.SharedTextPointers.CommonCaptionsPtr)^[CaptionCount] := '';
  end;
  for CaptionIndex := 0 to CaptionCount - 1 do
{$ELSE}
  for CaptionIndex := 0 to DATEN.CommonMenuCaptionCount - 1 do
{$ENDIF}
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

type
  TUnusedTextBuffer = array[0..1223] of Byte;

{ ADDRESS: ENGLISH 0x00023f24 }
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

{ ADDRESS: ENGLISH 0x00023f80 }
procedure ReleaseCommonTextResources;
begin
  FreeMem(UnusedTextBuffer, SizeOf(TUnusedTextBuffer));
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
