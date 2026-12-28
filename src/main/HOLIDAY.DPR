{ ADDRESS: ENGLISH 0x00000043 }
{ ADDRESS: ERWEITERT 0x00000043 }
{ ADDRESS: MAIN 0x00000043 }
program HOLIDAY;
{ Source: original/holiday.exe, main 0:0043. Module guard, title, eighteen
  CreateForm calls, background setup and Run. Form streams use the tracked
  asset-free model and local resources. Owner data includes back initialized
  game data. Keep the uses list within Delphi 1's line limit. }
{$IFDEF EXPANDED}
uses Forms, WinProcs, STATEIO, SESSION, MODEBAR, DUMMY, HELP, ABRECHNE, BACKGROU, DATEN, MIDIPLAY, COMMONTX,
  BAUMENU, MAPCURS, MAPTOOLS, SCHIRM, ENDE, TIMEEVNT, AUKTION, WASNUN, PAUSE, SABOTAGE, GFX, INFOBOXU,
  GAMELOAD, DATMENU, KOMPASS, MONITOR, DARSTELL, START, LADEN, WAVEFX, OPTIONEN, HIGHSCOR, SCHLUSS,
  GELDMENU, WORLDOBJ, UBERMENU, ANIM, EREIGN, OBJEKT, CREDIT, SOUND, BAUEN, MAP, UEMAP2, UIBASE
  {$IFDEF WIN32}, SPANDATA{$ENDIF}{$IFDEF PLUS}, PLUSVIEW, LANGAME, ACHIEVE{$ENDIF};
{$IFDEF ENGLISH}{$R HOLIDAYE.RES}{$ELSE}{$R HOLIDAYX.RES}{$ENDIF}
{$ELSE}
uses Forms, WinProcs, STATEIO, BACKGROU, DUMMY, ABRECHNE, SESSION, DATEN, MODEBAR, TIMEEVNT, BAUMENU, MIDIPLAY, MAPCURS,
  SCHIRM, ENDE, COMMONTX, AUKTION, SABOTAGE, MAPTOOLS, GFX, GAMELOAD, INFOBOXU, DATMENU, KOMPASS, MONITOR,
  DARSTELL, START, LADEN, OPTIONEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, ANIM, EREIGN,
  OBJEKT, CREDIT, WASNUN, PAUSE, HELP, SOUND, WAVEFX, BAUEN, MAP, UEMAP2, UIBASE{$IFDEF WIN32}, SPANDATA{$ENDIF};
{$R *.RES}
{$ENDIF}

const
  { SEM_FAILCRITICALERRORS or SEM_NOOPENFILEERRORBOX }
  ErrorModeNoCriticalOrOpenFileBox = $8001;

{$IFDEF WIN32}
var
  InstanceLock: THandle;
  SavedErrorMode: UINT;
{$IFDEF PLUS}
  FormIndex: Integer;
{$ENDIF}
{$ELSE}
type
  TModuleState = packed record
    Module: Word;
  end;
{ The module word and accounting prefix retain their target-specific storage views. }
var
{$IFDEF EXPANDED}
  ModuleState: TModuleState absolute MAP.ModuleHandleWord;
  SavedErrorMode: Word absolute MAP.ProgramAndAccountingStorage;
{$ELSE}
  ModuleState: TModuleState absolute MAP.ProgramAndAccountingStorage;
{$ENDIF}
{$ENDIF}
begin
{$IFDEF WIN32}
{$IFDEF PLUS}
  STATEIO.ConfigureBilingualLaunch;
  if LanGuest then InstanceLock := CreateMutex(nil, False, 'Holiday Island Plus LAN Guest')
  else InstanceLock := CreateMutex(nil, False, 'Holiday Island Plus');
{$ELSE}
  InstanceLock := CreateMutex(nil, False, 'Holiday Island');
{$ENDIF}
  if InstanceLock = 0 then Halt;
  if GetLastError = ERROR_ALREADY_EXISTS then
  begin
    CloseHandle(InstanceLock);
    Halt;
  end;
  SavedErrorMode := SetErrorMode(ErrorModeNoCriticalOrOpenFileBox);
  try
{$ELSE}
{$IFDEF EXPANDED}
  SavedErrorMode := SetErrorMode(ErrorModeNoCriticalOrOpenFileBox);
{$ENDIF}
  ModuleState.Module := GetModuleHandle(PChar(@DATEN.GameModuleNameChars));
  if (ModuleState.Module = 0) or (GetModuleUsage(ModuleState.Module) <= 1) then
  begin
{$ENDIF}
{$IFDEF PLUS}
    Application.Title := 'Holiday Island Plus';
    if LanGuest then Application.Title := 'Holiday Island LAN - Guest';
{$ELSE}
    Application.Title := 'Holiday Island';
{$ENDIF}
    Application.CreateForm(THintergrund, MAP.BackgroundFormPtr);
    STATEIO.LoadAndValidateInstallationPaths;
    Application.CreateForm(TAuktionsform, MAP.AuctionDecisions.FormPtr);
    Application.CreateForm(TBaumenue, MAP.BuildMenuFormPtr);
    Application.CreateForm(TDateimenue, MAP.FileMenuState.FormPtr);
    Application.CreateForm(TDummyForm, MAP.DummyFormPtr);
    Application.CreateForm(TEndeform, MAP.EndFormPtr);
    Application.CreateForm(TGeldmenuform, MAP.FinanceMenuFormPtr);
    Application.CreateForm(THelpform, MAP.ContextHintFormSlot.FormPointer);
    Application.CreateForm(Thighscoreform, MAP.HighscoreFormPtr);
    Application.CreateForm(TInfobox2, MAP.InfoBoxFormPtr);
    Application.CreateForm(TKompassform, MAP.CompassFormPtr);
    Application.CreateForm(TLadenForm, MAP.LoadGameFormPtr);
    Application.CreateForm(TFernseher, MAP.MonitorFormPtr);
    Application.CreateForm(TSabowin, MAP.SabotageFormPtr);
    Application.CreateForm(THauptschirm, MAP.MainScreenFormPtr);
    Application.CreateForm(TSchlussform, MAP.EndingFormPtr);
    Application.CreateForm(Tumenuform, MAP.MenuFormPtr);
    Application.CreateForm(TUebersichtsmap2, MAP.OverviewMapFormPtr);
{$IFDEF PLUS}
    if LanGuest and (MAP.LocaleMode = MAP.LocaleGerman) then Application.Title := 'Holiday Island LAN - Gast';
    for FormIndex := 0 to Screen.FormCount - 1 do
      Screen.Forms[FormIndex].Caption := Application.Title;
    PLUSVIEW.OwnPanels(TForm(MAP.MainScreenFormPtr), TForm(MAP.BackgroundFormPtr), [MAP.DummyFormPtr, MAP.EndingFormPtr]);
    PLUSVIEW.ListOneWindow; ACHIEVE.InitAchievements;
{$ENDIF}
    Application.Run;
{$IFDEF WIN32}
  finally
{$IFDEF PLUS}
    ACHIEVE.ShutdownAchievements; LANGAME.StopLanGame;
{$ENDIF}
    SetErrorMode(SavedErrorMode);
    CloseHandle(InstanceLock);
{$ELSE}
{$IFDEF EXPANDED}
    SetErrorMode(SavedErrorMode);
{$ENDIF}
{$ENDIF}
  end;
end.
