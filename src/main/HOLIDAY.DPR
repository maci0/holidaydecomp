{ ADDRESS: MAIN 0x00000043 }
program HOLIDAY;
{ Reconstructed from original/holiday.exe.  The program links 26 units, in
  the order their code segments appear in the image (segments 0-24); the
  VCL follows (segments 25-33) and the linked data segment is 34.
  The title string is the one embedded in segment 0.  Delphi 1 rejects a
  source line longer than 126 characters (Error 11), hence the wrapped uses.
  `$R *.RES` links the form streams tools/dfm_pack.py packed into HOLIDAY.RES
  and POOLS holds the recovered string constants of tools/gen_pools.py.
  TABLES writes the program's jump tables back as constants (tools/gen_tables.py)
  and DATAVAL the data segment's initialised bytes (tools/gen_data.py).
  REACH is a stand-in unit: the original's own units reach far more VCL and RTL
  code than a scaffold can, and naming that API is what closes the library gap
  (docs/segment-map.md).  Its own code is not the original's; the library code
  it pulls in is. }
uses Forms, WinProcs, THINTERG, TDUMMYFO, ABRECHNE, DATEN, BAUFEN, DATWIN, AUKTION, GFX, KOMPASS,
  HIGHSCOR, HAUS, DARSTELL, START, OPTION, SCHLUSS, GELD, SEG15, MENU, ANIM, EREIGN, OBJEKT, SOUND,
  BAUEN, MAP, UEBERMAP, SEG24, POOLS, TABLES, DATAVAL, REACH;
{$R *.RES}

type
  PPointer0=^Pointer;
  TModuleState=packed record
    Pad:array[0..$BE7]of Byte;Module:Word;
  end;
{ Native module word is $6C before G4AEE, inside MapShift22. }
var ModuleState:TModuleState absolute MAP.MapShift22;

begin
  ModuleState.Module:=GetModuleHandle(PChar(@DataVal.D0040));
  if(ModuleState.Module=0)or(GetModuleUsage(ModuleState.Module)<=1)then
  begin
    LoadPools;
    LoadTables;
    LoadData;
    Application.Title := 'Holiday Island';
    Application.CreateForm(THintergrund, MAP.P6456);
    THINTERG.Proc0_17BC;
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
    Application.CreateForm(Tumenuform, PPointer0(@MAP.G6FB4)^);
    Application.CreateForm(TUebersichtsmap2, MAP.G723A);
    Application.Run;
  end;
end.
