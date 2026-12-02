{ ADDRESS: MAIN 0x00000043 }
program HOLIDAY;
{ Reconstructed from original/holiday.exe. Native main at 0:0043 contains
  the module guard, title, eighteen CreateForm calls, background setup and Run.
  The form streams come from the tracked asset-free model and local resources.
  DATAVAL supplies the initialized game-data backing; no retention loaders run.
  Delphi 1 requires the uses list to fit its source line limit. }
uses Forms, WinProcs, STATEIO, BACKGROU, DUMMY, ABRECHNE, DATEN, BAUMENU, SCHIRM, ENDE, AUKTION,
  SABOTAGE, GFX, INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL, START, LADEN, OPTIONEN, HIGHSCOR,
  SCHLUSS, GELDMENU, SEG15, UBERMENU, CREDIT, WASNUN, PAUSE, HELP, ANIM, EREIGN, OBJEKT, SOUND,
  BAUEN, MAP, UEMAP2, SEG24;
{$R *.RES}

type
  PPointer0=^Pointer;
  TModuleState=packed record
    Module:Word;
  end;
{ Native module word at DS:4A82, the first MapShift22 byte. }
var ModuleState:TModuleState absolute MAP.MapShift22;

begin
  ModuleState.Module:=GetModuleHandle(PChar(@DATEN.D0040));
  if(ModuleState.Module=0)or(GetModuleUsage(ModuleState.Module)<=1)then
  begin
    Application.Title := 'Holiday Island';
    Application.CreateForm(THintergrund, MAP.P6456);
    STATEIO.LoadAndValidateInstallationPaths;
    Application.CreateForm(TAuktionsform, PPointer0(@MAP.Pad653E[6])^);
    Application.CreateForm(TBaumenue, MAP.P6516);
    Application.CreateForm(TDateimenue, PPointer0(@MAP.Pad6600)^);
    Application.CreateForm(TDummyForm, MAP.G6624);
    Application.CreateForm(TEndeform, MAP.P6612);
    Application.CreateForm(TGeldmenuform, MAP.G6F04);
    Application.CreateForm(THelpform, PPointer0(@MAP.TileAnchorB[$FC])^);
    Application.CreateForm(Thighscoreform, MAP.G6EE0);
    Application.CreateForm(TInfobox2, MAP.P65FC);
    Application.CreateForm(TKompassform, MAP.G6620);
    Application.CreateForm(TLadenForm, MAP.G6ED0);
    Application.CreateForm(TFernseher, MAP.G6628);
    Application.CreateForm(TSabowin, PPointer0(@MAP.Pad65C0)^);
    Application.CreateForm(THauptschirm, MAP.P6532);
    Application.CreateForm(TSchlussform, PPointer0(@MAP.Pad1751[4])^);
    Application.CreateForm(Tumenuform, PPointer0(@MAP.MenuWindowOffset)^);
    Application.CreateForm(TUebersichtsmap2, MAP.G723A);
    Application.Run;
  end;
end.
