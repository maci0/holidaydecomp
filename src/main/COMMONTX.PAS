unit COMMONTX;
{$F+}
interface
procedure InitializeCommonTextResources;
procedure ReleaseCommonTextResources;
procedure WriteCommonTextStateHook(var StateFile: file);
procedure ReadCommonTextStateHook(var StateFile: file);

implementation
uses EXTCTRLS, GRAPHICS, CONTROLS, FORMS, CLASSES, WINPROCS, WINTYPES, HELP, ABRECHNE, DATEN,
  BAUMENU, SCHIRM, ENDE, TIMEEVNT, AUKTION, WASNUN, PAUSE, SABOTAGE, GFX, INFOBOXU, DATMENU,
  KOMPASS, MONITOR, DARSTELL, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, ANIM, EREIGN,
  SOUND, MAP, UEMAP2, UIBASE;

{$F-}
{ ADDRESS: ENGLISH 0x00023e42 }
procedure LoadCommonTextResources;
var
  CaptionFile: Text;
  CaptionIndex: ShortInt;
  UnusedFrameByte: Byte;
  HintIndex: ShortInt;
begin
  {$I-}
  Assign(CaptionFile, MAP.UpgradeDirectoryPath + 'Sonstige.txt');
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
procedure ReleaseCommonTextResources;
begin
  FreeMem(UnusedTextBuffer, SizeOf(MAP.TUnusedTextBuffer));
  FreeMem(MAP.SharedTextPointers.CommonCaptionsPtr, SizeOf(MAP.TCommonMenuCaptions));
  FreeMem(MAP.SharedTextPointers.CurrencyTextPtr, SizeOf(string));
  FreeMem(ContextHints, SizeOf(DATEN.TContextHintRows));
end;

procedure WriteCommonTextStateHook(var StateFile: file);
begin
end;

procedure ReadCommonTextStateHook(var StateFile: file);
begin
end;
end.
