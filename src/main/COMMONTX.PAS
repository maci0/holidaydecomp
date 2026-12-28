unit COMMONTX;
{$F+}
interface
procedure InitializeCommonTextResources;
procedure ReleaseCommonTextResources;
procedure WriteCommonTextStateHook(var StateFile: file);
procedure ReadCommonTextStateHook(var StateFile: file);

implementation
{$IFDEF EXPANDED}
uses ExtCtrls, Graphics, Controls, Forms, Classes, WinProcs, WinTypes, HELP, ABRECHNE, DATEN,
  BAUMENU, SCHIRM, ENDE, TIMEEVNT, AUKTION, WASNUN, PAUSE, SABOTAGE, GFX, INFOBOXU, DATMENU,
  KOMPASS, MONITOR, DARSTELL, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, ANIM, EREIGN,
  SOUND, MAP, UEMAP2, UIBASE;
{$ELSE}
uses ExtCtrls, Graphics, Controls, Forms, Classes, WinProcs, WinTypes, ABRECHNE, DATEN, BAUMENU,
  SCHIRM, ENDE, AUKTION, SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL, LADEN,
  HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, WASNUN, PAUSE, HELP, ANIM, EREIGN, SOUND, MAP,
  UEMAP2, UIBASE;
{$ENDIF}

{$F-}
{ ADDRESS: ENGLISH 0x00023e42 }
{ ADDRESS: ERWEITERT 0x00023e54 }
{ ADDRESS: MAIN 0x00043dc4 }
procedure LoadCommonTextResources;
var
  CaptionFile: Text;
  CaptionIndex: ShortInt;
  UnusedFrameByte: Byte;
  HintIndex: ShortInt;
begin
  {$I-}
  Assign(CaptionFile, {$IFDEF EXPANDED}MAP.UpgradeDirectoryPath{$ELSE}MAP.TextDirectory{$ENDIF} + 'Sonstige.txt');
  Reset(CaptionFile);
  ReadLn(CaptionFile);
  ReadLn(CaptionFile, MAP.CurrencyDisplayState.Factor);
{$IFDEF PLUS}
  if MAP.GermanRetailMedia then
    MAP.SharedTextPointers.CommonCaptionsPtr^[DATEN.CommonMenuCaptionCount - 1] := '';
  for CaptionIndex := 0 to DATEN.CommonMenuCaptionCount - 1 - Ord(MAP.GermanRetailMedia) do
{$ELSE}
  for CaptionIndex := 0 to DATEN.CommonMenuCaptionCount - 1 do
{$ENDIF}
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

{ ADDRESS: ENGLISH 0x00023f24 }
{ ADDRESS: ERWEITERT 0x00023f36 }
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

{ ADDRESS: ENGLISH 0x00023f80 }
{ ADDRESS: ERWEITERT 0x00023f92 }
{ ADDRESS: MAIN 0x00043f02 }
procedure ReleaseCommonTextResources;
begin
  FreeMem(UnusedTextBuffer, SizeOf(MAP.TUnusedTextBuffer));
  FreeMem(MAP.SharedTextPointers.CommonCaptionsPtr, SizeOf(MAP.TCommonMenuCaptions));
  FreeMem(MAP.SharedTextPointers.CurrencyTextPtr, SizeOf(string));
  FreeMem(ContextHints, SizeOf(DATEN.TContextHintRows));
end;

{ ADDRESS: ENGLISH 0x00023fc5 }
{ ADDRESS: ERWEITERT 0x00023fd7 }
{ ADDRESS: MAIN 0x00043f47 }
procedure WriteCommonTextStateHook(var StateFile: file);
begin
end;

{ ADDRESS: ENGLISH 0x00023fcc }
{ ADDRESS: ERWEITERT 0x00023fde }
{ ADDRESS: MAIN 0x00043f4e }
procedure ReadCommonTextStateHook(var StateFile: file);
begin
end;
end.
