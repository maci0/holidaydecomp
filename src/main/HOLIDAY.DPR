{ ADDRESS: MAIN 0x00000043 }
program HOLIDAY;
{ Source: original/holiday.exe, main 0:0043. Module guard, title, eighteen
  CreateForm calls, background setup and Run. Form streams use the tracked
  asset-free model and local resources. DATAVAL backs initialized game data.
  No retention loaders run. Keep the uses list within Delphi 1's line limit. }
{$IFDEF ENGLISH}
uses Forms, WinProcs, STATEIO, SESSION, DUMMY, HELP, ABRECHNE, BACKGROU, DATEN, MIDIPLAY, COMMONTX,
  BAUMENU, MAPTOOLS, SCHIRM, ENDE, TIMEEVNT, AUKTION, WASNUN, PAUSE, SABOTAGE, GFX, INFOBOXU,
  GAMELOAD, DATMENU, KOMPASS, MONITOR, DARSTELL, START, LADEN, WAVEFX, OPTIONEN, HIGHSCOR, SCHLUSS,
  GELDMENU, WORLDOBJ, UBERMENU, CREDIT, ANIM, EREIGN, OBJEKT, SOUND, BAUEN, MAP, UEMAP2, UIBASE
  {$IFDEF HD_WIN32}, SPANDATA{$ENDIF}{$IFDEF HD}, HDVIEW{$ENDIF}{$IFDEF MULTIPLAYER}, LANGAME{$ENDIF};
{$ELSE}
uses Forms, WinProcs, STATEIO, BACKGROU, DUMMY, ABRECHNE, DATEN, BAUMENU, SCHIRM, ENDE, AUKTION,
  SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL, START, LADEN, OPTIONEN, HIGHSCOR,
  SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, CREDIT, WASNUN, PAUSE, HELP, ANIM, EREIGN, OBJEKT, SOUND,
  BAUEN, MAP, UEMAP2, UIBASE{$IFDEF HD_WIN32}, SPANDATA{$ENDIF};
{$ENDIF}
{$IFDEF ENGLISH}
{$R HOLIDAYE.RES}
{$ELSE}
{$R *.RES}
{$ENDIF}

const
  { SEM_FAILCRITICALERRORS or SEM_NOOPENFILEERRORBOX }
  ErrorModeNoCriticalOrOpenFileBox = $8001;

type
  PPointerSlot = ^Pointer;
{$IFDEF HD_WIN32}
var
  InstanceLock: THandle;
  SavedErrorMode: UINT;
  FormIndex: Integer;
{$ELSE}
  TModuleState = packed record
    Module: Word;
  end;
{ The module word and accounting prefix retain their target-specific storage views. }
{$IFDEF ENGLISH}
var
  ModuleState: TModuleState absolute MAP.ModuleHandleWord;
  SavedErrorMode: Word absolute MAP.ProgramAndAccountingStorage;
{$IFDEF BILINGUAL}
  FormIndex: Integer;
{$ENDIF}
{$ELSE}
var
  ModuleState: TModuleState absolute MAP.ProgramAndAccountingStorage;
{$ENDIF}

{$ENDIF}
begin
{$IFDEF MULTIPLAYER}
  STATEIO.ConfigureBilingualLaunch;
{$ENDIF}
{$IFDEF HD_WIN32}
{$IFDEF MULTIPLAYER}
  if LanGuest then InstanceLock := CreateMutex(nil, False, 'Holiday Island Plus LAN Guest')
  else
{$ENDIF}
  InstanceLock := CreateMutex(nil, False, 'Holiday Island'{$IFDEF HD} + ' Plus'{$ENDIF});
  if InstanceLock = 0 then Halt;
  if GetLastError = ERROR_ALREADY_EXISTS then
  begin
    CloseHandle(InstanceLock);
    Halt;
  end;
  SavedErrorMode := SetErrorMode(ErrorModeNoCriticalOrOpenFileBox);
  try
{$ELSE}
{$IFDEF ENGLISH}
  SavedErrorMode := SetErrorMode(ErrorModeNoCriticalOrOpenFileBox);
{$ENDIF}
  ModuleState.Module := GetModuleHandle(PChar(@DATEN.GameModuleNameChars));
  if (ModuleState.Module = 0) or (GetModuleUsage(ModuleState.Module) <= 1) then
  begin
{$ENDIF}
{$IFDEF HD}
    Application.Title := 'Holiday Island Plus';
{$IFDEF MULTIPLAYER}
    if LanGuest then Application.Title := 'Holiday Island LAN - Guest';
{$ENDIF}
{$ELSE}
    Application.Title := 'Holiday Island';
{$ENDIF}
{$IFDEF BILINGUAL}
{$IFNDEF MULTIPLAYER}
    STATEIO.ConfigureBilingualLaunch;
{$ENDIF}
{$ENDIF}
    Application.CreateForm(THintergrund, MAP.BackgroundFormPtr);
    STATEIO.LoadAndValidateInstallationPaths;
    Application.CreateForm(TAuktionsform, MAP.AuctionDecisions.FormPtr);
    Application.CreateForm(TBaumenue, MAP.BuildMenuFormPtr);
    Application.CreateForm(TDateimenue, PPointerSlot(@MAP.FileMenuState.FormPtr)^);
    Application.CreateForm(TDummyForm, MAP.DummyFormPtr);
    Application.CreateForm(TEndeform, MAP.EndFormPtr);
    Application.CreateForm(TGeldmenuform, MAP.FinanceMenuFormPtr);
    Application.CreateForm(THelpform, MAP.ContextHintFormSlot.FormPointer);
    Application.CreateForm(Thighscoreform, MAP.HighscoreFormPtr);
    Application.CreateForm(TInfobox2, MAP.InfoBoxFormPtr);
    Application.CreateForm(TKompassform, MAP.CompassFormPtr);
    Application.CreateForm(TLadenForm, MAP.LoadGameFormPtr);
    Application.CreateForm(TFernseher, MAP.MonitorFormPtr);
    Application.CreateForm(TSabowin, PPointerSlot(@MAP.SabotageWindowStorage)^);
    Application.CreateForm(THauptschirm, MAP.MainScreenFormPtr);
    Application.CreateForm(TSchlussform, MAP.EndingFormPtr);
    Application.CreateForm(Tumenuform, PPointerSlot(@MAP.MenuWindowOffset)^);
    Application.CreateForm(TUebersichtsmap2, MAP.OverviewMapFormPtr);
{$IFDEF BILINGUAL}
{$IFDEF MULTIPLAYER}
    if LanGuest and (MAP.LocaleMode = 0) then Application.Title := 'Holiday Island LAN - Gast';
{$ENDIF}
    for FormIndex := 0 to Screen.FormCount - 1 do
      Screen.Forms[FormIndex].Caption := Application.Title;
{$ENDIF}
{$IFDEF HD}
{$IFDEF HD_WIN32}
    HDVIEW.OwnPanels(TForm(MAP.MainScreenFormPtr), [MAP.BackgroundFormPtr, MAP.DummyFormPtr, MAP.EndingFormPtr]);
    HDVIEW.ListOneWindow;
{$ENDIF}
{$ENDIF}
    Application.Run;
{$IFDEF HD_WIN32}
  finally
{$IFDEF MULTIPLAYER}
    LANGAME.StopLanGame;
{$ENDIF}
    SetErrorMode(SavedErrorMode);
    CloseHandle(InstanceLock);
{$ELSE}
{$IFDEF ENGLISH}
    SetErrorMode(SavedErrorMode);
{$ENDIF}
{$ENDIF}
  end;
end.
