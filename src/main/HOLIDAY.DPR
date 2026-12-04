{ ADDRESS: MAIN 0x00000043 }
program HOLIDAY;
{ Reconstructed from original/holiday.exe. Native main at 0:0043 contains
  the module guard, title, eighteen CreateForm calls, background setup and Run.
  The form streams come from the tracked asset-free model and local resources.
  DATAVAL supplies the initialized game-data backing; no retention loaders run.
  Delphi 1 requires the uses list to fit its source line limit. }
{$IFDEF ENGLISH}
uses Forms, WinProcs, STATEIO, SESSION, DUMMY, HELP, ABRECHNE, BACKGROU, DATEN, MIDIPLAY, COMMONTX,
  BAUMENU, MAPTOOLS, SCHIRM, ENDE, TIMEEVNT, AUKTION, WASNUN, PAUSE, SABOTAGE, GFX, INFOBOXU,
  GAMELOAD, DATMENU, KOMPASS, MONITOR, DARSTELL, START, LADEN, WAVEFX, OPTIONEN, HIGHSCOR, SCHLUSS,
  GELDMENU, WORLDOBJ, UBERMENU, CREDIT, ANIM, EREIGN, OBJEKT, SOUND, BAUEN, MAP, UEMAP2, UIBASE;
{$ELSE}
uses Forms, WinProcs, STATEIO, BACKGROU, DUMMY, ABRECHNE, DATEN, BAUMENU, SCHIRM, ENDE, AUKTION,
  SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL, START, LADEN, OPTIONEN, HIGHSCOR,
  SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU, CREDIT, WASNUN, PAUSE, HELP, ANIM, EREIGN, OBJEKT, SOUND,
  BAUEN, MAP, UEMAP2, UIBASE;
{$ENDIF}
{$IFDEF ENGLISH}
{$R HOLIDAYE.RES}
{$ELSE}
{$R *.RES}
{$ENDIF}

type
  PPointerSlot=^Pointer;
  TModuleState=packed record
    Module:Word;
  end;
{ The module word and accounting prefix retain their target-specific storage views. }
{$IFDEF ENGLISH}
var ModuleState:TModuleState absolute MAP.ModuleHandleWord;
    SavedErrorMode:Word absolute MAP.ProgramAndAccountingStorage;
{$ELSE}
var ModuleState:TModuleState absolute MAP.ProgramAndAccountingStorage;
{$ENDIF}

begin
{$IFDEF ENGLISH}
  SavedErrorMode:=SetErrorMode($8001);
{$ENDIF}
  ModuleState.Module:=GetModuleHandle(PChar(@DATEN.GameModuleNameChars));
  if(ModuleState.Module=0)or(GetModuleUsage(ModuleState.Module)<=1)then
  begin
    Application.Title := 'Holiday Island';
    Application.CreateForm(THintergrund, MAP.BackgroundFormPtr);
    STATEIO.LoadAndValidateInstallationPaths;
    Application.CreateForm(TAuktionsform, PPointerSlot(@MAP.AuctionStateStorage[6])^);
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
    Application.CreateForm(TSchlussform, PPointerSlot(@MAP.EndingMusicStateView[4])^);
    Application.CreateForm(Tumenuform, PPointerSlot(@MAP.MenuWindowOffset)^);
    Application.CreateForm(TUebersichtsmap2, MAP.OverviewMapFormPtr);
    Application.Run;
{$IFDEF ENGLISH}
    SetErrorMode(SavedErrorMode);
{$ENDIF}
  end;
end.
