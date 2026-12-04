unit Backgrou;
{ Reconstructed scaffold, holiday.exe code segment 0 (16333 bytes).
  Curated form unit; original file name and unit boundary are not recovered.
  Evidence: form THintergrund, 5 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. FormCreate, FormClose, and two event forwarders are recovered;
  other method bodies remain stubs. AppOnActivate takes Sender: TObject. }
{$F+}
interface

uses MPlayer, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, Dialogs;

{$IFNDEF ENGLISH}
procedure WriteStateHook(var StateFile: file);
{$ENDIF}
{$IFNDEF ENGLISH}
procedure ReadStateHook(var StateFile: file);
{$ENDIF}


type
  THintergrund = class(TForm)
    FilmMediaPlayer: TMediaPlayer;
    backgroundimage: TImage;
    Timer1: TTimer;
    MusikMediaPlayer: TMediaPlayer;
    FilmPanel: TPanel;
  private
    { shortcut: opaque private storage; name fields as accesses are recovered. }
    UnrecoveredState: array[0..1] of Byte;
  published
    procedure AppOnActivate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FilmPanelClick(Sender: TObject);
    procedure backgroundimageClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  end;

const ShutdownObjectCount = 9;
{ ShutdownObjects (nine shutdown references) now lives in MAP's DGROUP row so it
  lands at its original 0x54B8; reconstruction choice per close-handler-codegen.md. }

implementation

{$IFDEF ENGLISH}
uses STATEIO, DUMMY, HELP, DATEN, MIDIPLAY, BAUMENU, SCHIRM, ENDE, TIMEEVNT, AUKTION, WASNUN,
  PAUSE, SABOTAGE, GFX, INFOBOXU, GAMELOAD, DATMENU, KOMPASS, MONITOR, DARSTELL, START, LADEN,
  WAVEFX, HIGHSCOR, SCHLUSS, GELDMENU, SEG15, UBERMENU, SOUND, BAUEN, MAP, UEMAP2, SEG24;
{$ELSE}
uses STATEIO, DUMMY, DATEN, BAUMENU, SCHIRM, ENDE, AUKTION, SABOTAGE, GFX, INFOBOXU, DATMENU,
  KOMPASS, MONITOR, DARSTELL, START, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, SEG15, UBERMENU, WASNUN,
  PAUSE, HELP, SOUND, BAUEN, MAP, UEMAP2, SEG24;
{$ENDIF}







{$F-}
{$IFDEF ENGLISH}
{ ADDRESS: ENGLISH 0x000201d5 }
procedure RemoveScenario11BuildingChoices;
begin
  RemoveBuildMenuChoice($6F, BuildMenuFormPtr^);
  RemoveBuildMenuChoice($71, BuildMenuFormPtr^);
  RemoveBuildMenuChoice($79, BuildMenuFormPtr^);
end;
{$ENDIF}
{ ADDRESS: ENGLISH 0x00020201 }
{ ADDRESS: MAIN 0x000021a0 }
procedure RemoveScenarioBuildingChoices;
begin
  RemoveBuildMenuChoice($6F, BuildMenuFormPtr^);
  RemoveBuildMenuChoice($71, BuildMenuFormPtr^);
  RemoveBuildMenuChoice($79, BuildMenuFormPtr^);
  RemoveBuildMenuChoice($7E, BuildMenuFormPtr^);
  RemoveBuildMenuChoice($25, BuildMenuFormPtr^);
  RemoveBuildMenuChoice($3C, BuildMenuFormPtr^);
  RemoveBuildMenuChoice($1E, BuildMenuFormPtr^);
  RemoveBuildMenuChoice($1D, BuildMenuFormPtr^);
  RemoveBuildMenuChoice($7D, BuildMenuFormPtr^);
  RemoveBuildMenuChoice($23, BuildMenuFormPtr^);
  RemoveBuildMenuChoice($6C, BuildMenuFormPtr^);
  RemoveBuildMenuChoice($6E, BuildMenuFormPtr^);
end;
{$F+}

{ ADDRESS: MAIN 0x00002241 }
procedure THintergrund.AppOnActivate;
begin
  if DATEN.D00A0 <> 0 then
    DATEN.RestoreAndFocusGameWindows;
end;

{ ADDRESS: MAIN 0x00002254 }
procedure THintergrund.FormShow;
begin
  if DATEN.D1320 <> 0 then
  begin
    FilmPanel.Hide;
    backgroundimage.Hide;
    Timer1.Interval := 1;
{$IFDEF ENGLISH}
    Timer1.Tag := 110;
{$ELSE}
    Timer1.Tag := 100;
{$ENDIF}
    Timer1.Enabled := True;
    DATEN.D1320 := 0;
  end;
end;

{ ADDRESS: ENGLISH 0x00020591 }
{ ADDRESS: MAIN 0x00002466 }
procedure THintergrund.Timer1Timer(Sender: TObject);
type
 PPointer2=^Pointer;PLong2=^LongInt;PString2=^string;
 TPath2=string[144];PPath2=^TPath2;
 TStartInit2=START.TStartWindowStateView;PStartInit2=^TStartInit2;
 TCopy8=packed record Bytes:array[0..7]of Byte;end;PCopy8=^TCopy8;
 TOptionWords2=SEG24.TOptionWords;
{$IFDEF ENGLISH}
 TStartOptions2=packed record
  Pad:array[0..$3B18]of Byte;Name:string[255];
  Gap:array[0..$2D]of Byte;Options:TOptionWords2;
 end;
{$ELSE}
 TStartOptions2=packed record
  Pad:array[0..$3474]of Byte;Name:string[255];
  Gap:array[0..$2D]of Byte;Options:TOptionWords2;
 end;
{$ENDIF}
 PStartOptions2=^TStartOptions2;
 TPlayerFlags2=packed record Pad:array[0..$7E]of Byte;Disabled:array[0..8]of Byte;end;
 PPlayerFlags2=^TPlayerFlags2;
var I:Integer;
begin
{$IFDEF ENGLISH}
 case Word(Timer1.Tag)of
  100:begin

{$IFDEF ENGLISH}
GAMELOAD.InitializeGameResources
{$ELSE}
GFX.InitializeGameResources
{$ENDIF}
;
   MAP.ShutdownObjects[0]:=TBitmap.Create;
   MAP.ShutdownObjects[1]:=TBitmap.Create;
   MAP.ShutdownObjects[2]:=TBitmap.Create;
   MAP.ShutdownObjects[3]:=TBitmap.Create;
   MAP.ShutdownObjects[4]:=TBitmap.Create;
   MAP.ShutdownObjects[5]:=TBitmap.Create;
   MAP.ShutdownObjects[6]:=TBitmap.Create;
   MAP.ShutdownObjects[7]:=TBitmap.Create;
   MAP.ShutdownObjects[8]:=TBitmap.Create;
   TBitmap(MAP.ShutdownObjects[0]).LoadFromFile(PPath2(@MAP.G4F98)^+'close.bmp');
   TBitmap(MAP.ShutdownObjects[1]).LoadFromFile(PPath2(@MAP.G4F98)^+'closepre.bmp');
   TBitmap(MAP.ShutdownObjects[2]).LoadFromFile(PPath2(@MAP.G4F98)^+'datB1.bmp');
   TBitmap(MAP.ShutdownObjects[3]).LoadFromFile(PPath2(@MAP.G4F98)^+'datB1pr.bmp');
   TBitmap(MAP.ShutdownObjects[4]).LoadFromFile(PPath2(@MAP.G4F98)^+'datListe.bmp');
   TBitmap(MAP.ShutdownObjects[5]).LoadFromFile(PPath2(@MAP.G4F98)^+'datDow.bmp');
   TBitmap(MAP.ShutdownObjects[6]).LoadFromFile(PPath2(@MAP.G4F98)^+'datDowPr.bmp');
   TBitmap(MAP.ShutdownObjects[7]).LoadFromFile(PPath2(@MAP.G4F98)^+'datUp.bmp');
   TBitmap(MAP.ShutdownObjects[8]).LoadFromFile(PPath2(@MAP.G4F98)^+'datUpPr.bmp');
   Timer1.Tag:=422;
   Timer1.Interval:=1;
  end;
  110:begin

{$IFDEF ENGLISH}
WAVEFX.DeactivateWaveMixer
{$ELSE}
SOUND.DeactivateWaveMixer
{$ENDIF}
;
   FilmPanel.Height:=320;
   FilmPanel.Width:=432;
   FilmPanel.Top:=(Height-FilmPanel.Height)div 2;
   FilmPanel.Left:=(Width-FilmPanel.Width)div 2;
   if(Height>=580)and(Width>=780)and(Height<=620)and(Width<=820)then
   begin MAP.W54FC:=800;MAP.W54FE:=600;end
   else if(Height>=460)and(Width>=620)and(Height<=500)and(Width<=660)then
   begin MAP.W54FC:=640;MAP.W54FE:=480;end
   else if(Width>=1004)and(Width<=1044)and(Height>=748)and(Height<=788)then
   begin MAP.W54FC:=1024;MAP.W54FE:=768;end
   else if(Width>=1132)and(Width<=1172)and(Height>=850)and(Height<=890)then
   begin MAP.W54FC:=1152;MAP.W54FE:=870;end
   else if(Width>=1260)and(Width<=1300)and(Height>=1004)and(Height<=1044)then
   begin MAP.W54FC:=1280;MAP.W54FE:=1024;end
   else begin MAP.W54FC:=Width;MAP.W54FE:=Height;end;
   backgroundimage.Width:=MAP.W54FC;
   backgroundimage.Height:=MAP.W54FE;
   backgroundimage.Top:=0;
   backgroundimage.Left:=0;
   Timer1.Tag:=300;
   Timer1.Interval:=1;
  end;
  300:begin
   Timer1.Tag:=400;
   Timer1.Interval:=1;
  end;
  400:begin
   Timer1.Tag:=410;
   Timer1.Interval:=200;
   Enabled:=True;
   backgroundimage.Enabled:=True;
   FilmPanel.Enabled:=True;
   FilmPanel.Show;
   FilmPanel.BringToFront;
   FilmMediaPlayer.FileName:=PPath2(@MAP.Pad4F9C[$8E])^+'sunflow.avi';
   if FilmMediaPlayer.Error=0 then FilmMediaPlayer.Open;
   if FilmMediaPlayer.Error=0 then FilmMediaPlayer.Play
   else Timer1.Tag:=420;
  end;
  410:begin
   if FilmMediaPlayer.Position=FilmMediaPlayer.Length then
   begin Timer1.Tag:=420;Timer1.Interval:=1;end;
  end;
  420:begin
   if FilmMediaPlayer.Error=0 then FilmMediaPlayer.Stop;
   FilmMediaPlayer.Close;
   FilmPanel.Hide;
   Enabled:=False;
   backgroundimage.Enabled:=False;
   Timer1.Interval:=10;
   Timer1.Tag:=100;
  end;
  422:begin
   MusikMediaPlayer.FileName:=PPath2(@MAP.Pad4E8C[$7A])^+'holiday.mid';
   MusikMediaPlayer.Open;
   Timer1.Interval:=1;
   Timer1.Tag:=424;
  end;
  424:begin
   if MusikMediaPlayer.Error=0 then MusikMediaPlayer.Play;
   Timer1.Interval:=1000;
   Timer1.Tag:=430;
  end;
  430:begin
   if (MAP.W54FC=800)and(MAP.W54FE=600)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'tit80x60.BMP')
   else if (MAP.W54FC=640)and(MAP.W54FE=480)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'tit64x48.BMP')
   else if (MAP.W54FC=1024)and(MAP.W54FE=768)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'tit10x76.BMP')
   else if (MAP.W54FC=1152)and(MAP.W54FE=870)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'tit11x87.BMP')
   else if (MAP.W54FC=1280)and(MAP.W54FE=1024)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'tit12x10.BMP');
   Timer1.Interval:=1;
   Timer1.Tag:=440;
  end;
  440:begin
   backgroundimage.Show;
   Timer1.Interval:=3000;
   Timer1.Tag:=450;
  end;
  450:begin
   if (MAP.W54FC=800)and(MAP.W54FE=600)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'bck80x60.BMP')
   else if (MAP.W54FC=640)and(MAP.W54FE=480)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'bck64x48.BMP')
   else if (MAP.W54FC=1024)and(MAP.W54FE=768)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'bck10x76.BMP')
   else if (MAP.W54FC=1152)and(MAP.W54FE=870)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'bck11x87.BMP')
   else if (MAP.W54FC=1280)and(MAP.W54FE=1024)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'bck12x10.BMP');
   Timer1.Interval:=1;
   Timer1.Tag:=500;
  end;
  500:begin
   Timer1.Enabled:=False;
   Enabled:=False;
   PPointer2(@MAP.StartFormPtr)^:=Pointer(START.TStartform.Create(Application));
   START.InitializeStartWindow(PStartInit2(PPointer2(@MAP.StartFormPtr)^)^);

{$IFDEF ENGLISH}
WAVEFX.ActivateWaveMixer
{$ELSE}
SOUND.ActivateWaveMixer
{$ENDIF}
;
   START.ShowStartWindow(START.PStartModeControlsView(PPointer2(@MAP.StartFormPtr)^)^);
  end;
  700:begin
   Timer1.Enabled:=False;
   Enabled:=False;

{$IFDEF ENGLISH}
GAMELOAD.GenerateMapWithBusyCursor
{$ELSE}
GFX.GenerateMapWithBusyCursor
{$ENDIF}
;
   MONITOR.SaveTerrainMapToFile(PPath2(@MAP.PendingGeneratedMapFileName)^);
   START.ShowStartWindow(START.PStartModeControlsView(PPointer2(@MAP.StartFormPtr)^)^);
  end;
  1000:begin
   START.ReleaseStartWindowBitmaps(@START.TStartWindowStateView(PPointer2(@MAP.StartFormPtr)^^));
   if UnrecoveredState[1]<>0 then
   begin
    PString2(@MAP.Pad634E[8])^:=PStartOptions2(PPointer2(@MAP.StartFormPtr)^)^.Name;
    PCopy8(@MAP.Pad634E)^:=PCopy8(@DATEN.D0074)^;
    DATEN.StartMenuEconomyLevelSnapshot:=PStartOptions2(PPointer2(@MAP.StartFormPtr)^)^.Options;
   end;
   TObject(PPointer2(@MAP.StartFormPtr)^).Free;
   Timer1.Tag:=1111;
   Timer1.Interval:=1;
  end;
  1111:begin
   Timer1.Tag:=1113;
   Timer1.Interval:=200;
   Enabled:=True;

{$IFDEF ENGLISH}
WAVEFX.DeactivateWaveMixer
{$ELSE}
SOUND.DeactivateWaveMixer
{$ENDIF}
;
   backgroundimage.Enabled:=True;
   FilmPanel.Enabled:=True;
   TForm(MAP.DummyFormPtr).SetFocus;
   FilmMediaPlayer.FileName:=PPath2(@MAP.Pad4F9C[$8E])^+'titel.avi';
   FilmMediaPlayer.Open;
   if FilmMediaPlayer.Error=0 then FilmMediaPlayer.Play
   else Timer1.Tag:=1120;
   Application.ProcessMessages;
   FilmPanel.Show;
   FilmPanel.BringToFront;
  end;
  1113:begin
   if FilmMediaPlayer.Position=FilmMediaPlayer.Length then
   begin Timer1.Tag:=1120;Timer1.Interval:=1;end;
  end;
  1120:begin
   if FilmMediaPlayer.Error=0 then FilmMediaPlayer.Stop;
   FilmMediaPlayer.Close;
   FilmPanel.Hide;
   Enabled:=False;
   backgroundimage.Enabled:=False;

{$IFDEF ENGLISH}
WAVEFX.ActivateWaveMixer
{$ELSE}
SOUND.ActivateWaveMixer
{$ENDIF}
;
   GFX.ReleaseFontResources;
   GFX.InitializeFontResources;
   Timer1.Interval:=10;
   Timer1.Tag:=1200;
  end;
  1130:begin
   if (MAP.W54FC=800)and(MAP.W54FE=600)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'bck80x60.BMP')
   else if (MAP.W54FC=640)and(MAP.W54FE=480)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'bck64x48.BMP')
   else if (MAP.W54FC=1024)and(MAP.W54FE=768)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'bck10x76.BMP')
   else if (MAP.W54FC=1152)and(MAP.W54FE=870)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'bck11x87.BMP')
   else if (MAP.W54FC=1280)and(MAP.W54FE=1024)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'bck12x10.BMP');
   Timer1.Interval:=10;
   Timer1.Tag:=1140;
  end;
  1140:begin
   backgroundimage.Show;
   Timer1.Interval:=10;
   Timer1.Tag:=1200;
  end;
  1200:begin
   MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]:=Pointer(WASNUN.TWasNunForm.Create(Self));
   WASNUN.ShowProgressWindow(DATMENU.TRec8(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
   Enabled:=False;
   Timer1.Tag:=1210;
   Timer1.Interval:=10;
  end;
  1210:begin
   Timer1.Enabled:=False;
   Timer1.Tag:=1220;
   Timer1.Interval:=10;

{$IFDEF ENGLISH}
GAMELOAD.GenerateMapWithBusyCursor
{$ELSE}
GFX.GenerateMapWithBusyCursor
{$ENDIF}
;
   Timer1.Enabled:=True;
  end;
  1220:begin
   Timer1.Enabled:=False;
   Timer1.Tag:=1225;
   Timer1.Interval:=200;
   WASNUN.ShowProgressMessage(2,@DATMENU.TRec8(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));

{$IFDEF ENGLISH}
GAMELOAD.LoadGameResources
{$ELSE}
GFX.LoadGameResources
{$ENDIF}
;
   Timer1.Tag:=1500;
   Timer1.Interval:=2;
   Timer1.Enabled:=True;
  end;
  1225:;
  1500:begin
   SCHIRM.InitializeMainWindowControls(SCHIRM.TState4(MAP.MainScreenFormPtr^));
   Timer1.Enabled:=False;
   if UnrecoveredState[0]<>0 then
   begin
    WASNUN.ShowProgressMessage(0,@DATMENU.TRec8(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
    WASNUN.UpdateProgressPercent(100,@DATMENU.TRec8(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
    DATEN.RestoreMainMapScrollbarBackgrounds;
    WASNUN.UpdateProgressPercent(100,@DATMENU.TRec8(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
    MONITOR.LoadSavedGame(PPath2(@MAP.TileAnchorA[$2C])^+DATEN.SelectedMapFileName);
    DATEN.ApplyAudioAndRefreshWindows;
   end;
   if UnrecoveredState[1]<>0 then
   begin
    WASNUN.ShowProgressMessage(0,@DATMENU.TRec8(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
    WASNUN.UpdateProgressPercent(100,@DATMENU.TRec8(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
    DATEN.RestoreMainMapScrollbarBackgrounds;
    case ShortInt(DATEN.D0054[$1A])of
     1:MONITOR.LoadSavedGame(PPath2(@MAP.TileAnchorA[$BE])^+'Geld.his');
     2:MONITOR.LoadSavedGame(PPath2(@MAP.TileAnchorA[$BE])^+'Urlauber.his');
     3:MONITOR.LoadSavedGame(PPath2(@MAP.TileAnchorA[$BE])^+'Koenig.his');
     4:MONITOR.LoadSavedGame(PPath2(@MAP.TileAnchorA[$BE])^+'Luxus.his');
     5:MONITOR.LoadSavedGame(PPath2(@MAP.TileAnchorA[$BE])^+'Surfer.his');
     6:MONITOR.LoadSavedGame(PPath2(@MAP.TileAnchorA[$BE])^+'Oeko.his');
     8:MONITOR.LoadSavedGame(PPath2(@MAP.UpgradeDirectoryPath)^+'Weltwund.his');
     9:MONITOR.LoadSavedGame(PPath2(@MAP.UpgradeDirectoryPath)^+'Camper.his');
     10:MONITOR.LoadSavedGame(PPath2(@MAP.UpgradeDirectoryPath)^+'BBonly.his');
     11:MONITOR.LoadSavedGame(PPath2(@MAP.UpgradeDirectoryPath)^+'PRWunder.his');
     12:MONITOR.LoadSavedGame(PPath2(@MAP.UpgradeDirectoryPath)^+'Hurryup.his');
     13:MONITOR.LoadSavedGame(PPath2(@MAP.UpgradeDirectoryPath)^+'Challeng.his');
    end;
    DATEN.TileOwnerDisplayNames[1]:=PString2(@MAP.Pad634E[8])^;
    PCopy8(@DATEN.D0074)^:=PCopy8(@MAP.Pad634E)^;
    DATEN.D008C:=DATEN.StartMenuEconomyLevelSnapshot.W0;
    case DATEN.D008C of
     0:begin
      PLong2(@MAP.Pad64C2[$C])^:=PLong2(@MAP.Pad64C2[$C])^*2;
      PLong2(@MAP.Pad64C2[$14])^:=PLong2(@MAP.Pad64C2[$C])^ div 2;
      DATEN.D0054[$11]:=0;
      DATEN.D133C:=1;
     end;
     1:begin
      PLong2(@MAP.Pad64C2[$C])^:=PLong2(@MAP.Pad64C2[$C])^;
      PLong2(@MAP.Pad64C2[$14])^:=PLong2(@MAP.Pad64C2[$C])^ div 2;
      DATEN.D0054[$11]:=1;
      DATEN.D133C:=0;
     end;
     2:begin
      PLong2(@MAP.Pad64C2[$C])^:=PLong2(@MAP.Pad64C2[$C])^ div 2;
      PLong2(@MAP.Pad64C2[$14])^:=PLong2(@MAP.Pad64C2[$C])^ div 2;
      DATEN.D0054[$11]:=1;
      DATEN.D133C:=0;
     end;
    end;
    PLong2(@MAP.Pad64C2[$10])^:=6;
    PLong2(@MAP.Pad6F30)^:=PLong2(@MAP.Pad64C2[$14])^;
    SEG15.SetActorLoanBalance(PLong2(@MAP.Pad64C2[$14])^,1);
    case ShortInt(DATEN.D0054[$1A])of
     1:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=1;

{$IFDEF ENGLISH}
TIMEEVNT.LoadTimedEventsFromFile
{$ELSE}
DATEN.LoadTimedEventsFromFile
{$ENDIF}
(PPath2(@MAP.G4DE2)^+'ereign1.dat');
      RemoveScenarioBuildingChoices;
     end;
     2:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=3;

{$IFDEF ENGLISH}
TIMEEVNT.LoadTimedEventsFromFile
{$ELSE}
DATEN.LoadTimedEventsFromFile
{$ENDIF}
(PPath2(@MAP.G4DE2)^+'ereign2.dat');
     end;
     3:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=7;

{$IFDEF ENGLISH}
TIMEEVNT.LoadTimedEventsFromFile
{$ELSE}
DATEN.LoadTimedEventsFromFile
{$ENDIF}
(PPath2(@MAP.G4DE2)^+'ereign3.dat');
     end;
     4:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=2;

{$IFDEF ENGLISH}
TIMEEVNT.LoadTimedEventsFromFile
{$ELSE}
DATEN.LoadTimedEventsFromFile
{$ENDIF}
(PPath2(@MAP.G4DE2)^+'ereign4.dat');
      RemoveScenarioBuildingChoices;
     end;
     5:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=3;

{$IFDEF ENGLISH}
TIMEEVNT.LoadTimedEventsFromFile
{$ELSE}
DATEN.LoadTimedEventsFromFile
{$ENDIF}
(PPath2(@MAP.G4DE2)^+'ereign5.dat');
     end;
     6:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=0;

{$IFDEF ENGLISH}
TIMEEVNT.LoadTimedEventsFromFile
{$ELSE}
DATEN.LoadTimedEventsFromFile
{$ENDIF}
(PPath2(@MAP.G4DE2)^+'ereign6.dat');
      RemoveScenarioBuildingChoices;
     end;
     8:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=4;

{$IFDEF ENGLISH}
TIMEEVNT.LoadTimedEventsFromFile
{$ELSE}
DATEN.LoadTimedEventsFromFile
{$ENDIF}
(PPath2(@MAP.UpgradeDirectoryPath)^+'ereign7.dat');
      RemoveScenarioBuildingChoices;
     end;
     9:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=3;

{$IFDEF ENGLISH}
TIMEEVNT.LoadTimedEventsFromFile
{$ELSE}
DATEN.LoadTimedEventsFromFile
{$ENDIF}
(PPath2(@MAP.UpgradeDirectoryPath)^+'ereign8.dat');
     end;
     10:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=7;

{$IFDEF ENGLISH}
TIMEEVNT.LoadTimedEventsFromFile
{$ELSE}
DATEN.LoadTimedEventsFromFile
{$ENDIF}
(PPath2(@MAP.UpgradeDirectoryPath)^+'ereign9.dat');
      BAUEN.SetScenario10BuildingChoiceCount;
     end;
     11:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=4;

{$IFDEF ENGLISH}
TIMEEVNT.LoadTimedEventsFromFile
{$ELSE}
DATEN.LoadTimedEventsFromFile
{$ENDIF}
(PPath2(@MAP.UpgradeDirectoryPath)^+'ereign10.dat');
      RemoveScenario11BuildingChoices;
     end;
     12:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=0;

{$IFDEF ENGLISH}
TIMEEVNT.LoadTimedEventsFromFile
{$ELSE}
DATEN.LoadTimedEventsFromFile
{$ENDIF}
(PPath2(@MAP.UpgradeDirectoryPath)^+'ereign11.dat');
      RemoveScenarioBuildingChoices;
      BAUMENU.ResetBuildMode14Value(BAUMENU.PBuildHit3(MAP.BuildMenuFormPtr)^);
     end;
     13:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=5;

{$IFDEF ENGLISH}
TIMEEVNT.LoadTimedEventsFromFile
{$ELSE}
DATEN.LoadTimedEventsFromFile
{$ENDIF}
(PPath2(@MAP.UpgradeDirectoryPath)^+'ereign12.dat');
      RemoveScenarioBuildingChoices;
     end;
    end;
    DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex]:=DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]+1;
    for I:=1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do PPlayerFlags2(MAP.G6F24)^.Disabled[I]:=0;
    for I:=DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex]+1 to 8 do PPlayerFlags2(MAP.G6F24)^.Disabled[I]:=1;
    GELDMENU.ClearFinanceAccountValues(@GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
    DATEN.D0054[$12]:=1;
    DATEN.D0054[$7]:=1;
    case ShortInt(DATEN.D0054[$1A])of
     1,2,3,4,5,6,7,8,11,13:BAUEN.InitializeActorBuildSeeds;
    end;
    DATEN.ApplyAudioAndRefreshWindows;
   end;
   WASNUN.UpdateProgressPercent(100,@DATMENU.TRec8(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
   WASNUN.HideProgressWindow(@DATMENU.TRec8(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
   TObject(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).Free;
   SCHIRM.ActivateMainWindowAfterStartup(@SCHIRM.TState4(MAP.MainScreenFormPtr^));
  end;
 end;
{$ELSE}
 case Word(Timer1.Tag)of
  100:begin

{$IFDEF ENGLISH}
GAMELOAD.InitializeGameResources
{$ELSE}
GFX.InitializeGameResources
{$ENDIF}
;
   MAP.ShutdownObjects[0]:=TBitmap.Create;
   MAP.ShutdownObjects[1]:=TBitmap.Create;
   MAP.ShutdownObjects[2]:=TBitmap.Create;
   MAP.ShutdownObjects[3]:=TBitmap.Create;
   MAP.ShutdownObjects[4]:=TBitmap.Create;
   MAP.ShutdownObjects[5]:=TBitmap.Create;
   MAP.ShutdownObjects[6]:=TBitmap.Create;
   MAP.ShutdownObjects[7]:=TBitmap.Create;
   MAP.ShutdownObjects[8]:=TBitmap.Create;
   TBitmap(MAP.ShutdownObjects[0]).LoadFromFile(PPath2(@MAP.G4F98)^+'close.bmp');
   TBitmap(MAP.ShutdownObjects[1]).LoadFromFile(PPath2(@MAP.G4F98)^+'closepre.bmp');
   TBitmap(MAP.ShutdownObjects[2]).LoadFromFile(PPath2(@MAP.G4F98)^+'datB1.bmp');
   TBitmap(MAP.ShutdownObjects[3]).LoadFromFile(PPath2(@MAP.G4F98)^+'datB1pr.bmp');
   TBitmap(MAP.ShutdownObjects[4]).LoadFromFile(PPath2(@MAP.G4F98)^+'datListe.bmp');
   TBitmap(MAP.ShutdownObjects[5]).LoadFromFile(PPath2(@MAP.G4F98)^+'datDow.bmp');
   TBitmap(MAP.ShutdownObjects[6]).LoadFromFile(PPath2(@MAP.G4F98)^+'datDowPr.bmp');
   TBitmap(MAP.ShutdownObjects[7]).LoadFromFile(PPath2(@MAP.G4F98)^+'datUp.bmp');
   TBitmap(MAP.ShutdownObjects[8]).LoadFromFile(PPath2(@MAP.G4F98)^+'datUpPr.bmp');

{$IFDEF ENGLISH}
WAVEFX.DeactivateWaveMixer
{$ELSE}
SOUND.DeactivateWaveMixer
{$ENDIF}
;
   Timer1.Tag:=110;
   Timer1.Interval:=1;
  end;
  110:begin
   FilmPanel.Height:=320;
   FilmPanel.Width:=432;
   FilmPanel.Top:=(Height-FilmPanel.Height)div 2;
   FilmPanel.Left:=(Width-FilmPanel.Width)div 2;
   if(Height>=580)and(Width>=780)and(Height<=620)and(Width<=820)then
   begin MAP.W54FC:=800;MAP.W54FE:=600;end
   else if(Height>=460)and(Width>=620)and(Height<=500)and(Width<=660)then
   begin MAP.W54FC:=640;MAP.W54FE:=480;end
   else if(Width>=1004)and(Width<=1044)and(Height>=748)and(Height<=788)then
   begin MAP.W54FC:=1024;MAP.W54FE:=768;end
   else if(Width>=1132)and(Width<=1172)and(Height>=850)and(Height<=890)then
   begin MAP.W54FC:=1152;MAP.W54FE:=870;end
   else if(Width>=1260)and(Width<=1300)and(Height>=1004)and(Height<=1044)then
   begin MAP.W54FC:=1280;MAP.W54FE:=1024;end
   else begin MAP.W54FC:=Width;MAP.W54FE:=Height;end;
   backgroundimage.Width:=MAP.W54FC;
   backgroundimage.Height:=MAP.W54FE;
   backgroundimage.Top:=0;
   backgroundimage.Left:=0;
   Timer1.Tag:=300;
   Timer1.Interval:=1;
  end;
  300:begin
   Timer1.Tag:=400;
   Timer1.Interval:=1;
  end;
  400:begin
   Timer1.Tag:=410;
   Timer1.Interval:=200;
   Enabled:=True;
   backgroundimage.Enabled:=True;
   FilmPanel.Enabled:=True;
   FilmPanel.Show;
   FilmPanel.BringToFront;
   FilmMediaPlayer.FileName:=PPath2(@MAP.Pad4F9C[$8E])^+'sunflow.avi';
   if FilmMediaPlayer.Error=0 then FilmMediaPlayer.Open;
   if FilmMediaPlayer.Error=0 then FilmMediaPlayer.Play
   else Timer1.Tag:=420;
  end;
  410:begin
   if FilmMediaPlayer.Position=FilmMediaPlayer.Length then
   begin Timer1.Tag:=420;Timer1.Interval:=1;end;
  end;
  420:begin
   if FilmMediaPlayer.Error=0 then FilmMediaPlayer.Stop;
   FilmMediaPlayer.Close;
   FilmPanel.Hide;
   Enabled:=False;
   backgroundimage.Enabled:=False;
   GFX.ReleaseFontResources;
   GFX.InitializeFontResources;
   Timer1.Interval:=10;
   Timer1.Tag:=422;
  end;
  422:begin
   MusikMediaPlayer.FileName:=PPath2(@MAP.Pad4E8C[$7A])^+'holiday.mid';
   MusikMediaPlayer.Open;
   Timer1.Interval:=1;
   Timer1.Tag:=424;
  end;
  424:begin
   if MusikMediaPlayer.Error=0 then MusikMediaPlayer.Play;
   Timer1.Interval:=1000;
   Timer1.Tag:=430;
  end;
  430:begin
   if (MAP.W54FC=800)and(MAP.W54FE=600)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'tit80x60.BMP')
   else if (MAP.W54FC=640)and(MAP.W54FE=480)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'tit64x48.BMP')
   else if (MAP.W54FC=1024)and(MAP.W54FE=768)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'tit10x76.BMP')
   else if (MAP.W54FC=1152)and(MAP.W54FE=870)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'tit11x87.BMP')
   else if (MAP.W54FC=1280)and(MAP.W54FE=1024)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'tit12x10.BMP');
   Timer1.Interval:=1;
   Timer1.Tag:=440;
  end;
  440:begin
   backgroundimage.Show;
   Timer1.Interval:=3000;
   Timer1.Tag:=450;
  end;
  450:begin
   if (MAP.W54FC=800)and(MAP.W54FE=600)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'bck80x60.BMP')
   else if (MAP.W54FC=640)and(MAP.W54FE=480)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'bck64x48.BMP')
   else if (MAP.W54FC=1024)and(MAP.W54FE=768)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'bck10x76.BMP')
   else if (MAP.W54FC=1152)and(MAP.W54FE=870)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'bck11x87.BMP')
   else if (MAP.W54FC=1280)and(MAP.W54FE=1024)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'bck12x10.BMP');
   Timer1.Interval:=1;
   Timer1.Tag:=500;
  end;
  500:begin
   Timer1.Enabled:=False;
   Enabled:=False;
   PPointer2(@MAP.StartFormPtr)^:=Pointer(START.TStartform.Create(Application));
   START.InitializeStartWindow(PStartInit2(PPointer2(@MAP.StartFormPtr)^)^);

{$IFDEF ENGLISH}
WAVEFX.ActivateWaveMixer
{$ELSE}
SOUND.ActivateWaveMixer
{$ENDIF}
;
   START.ShowStartWindow(START.PStartModeControlsView(PPointer2(@MAP.StartFormPtr)^)^);
  end;
  700:begin
   Timer1.Enabled:=False;
   Enabled:=False;

{$IFDEF ENGLISH}
GAMELOAD.GenerateMapWithBusyCursor
{$ELSE}
GFX.GenerateMapWithBusyCursor
{$ENDIF}
;
   MONITOR.SaveTerrainMapToFile(PPath2(@MAP.PendingGeneratedMapFileName)^);
   START.ShowStartWindow(START.PStartModeControlsView(PPointer2(@MAP.StartFormPtr)^)^);
  end;
  1000:begin
   START.ReleaseStartWindowBitmaps(@START.TStartWindowStateView(PPointer2(@MAP.StartFormPtr)^^));
   if UnrecoveredState[1]<>0 then
   begin
    PString2(@MAP.Pad634E[8])^:=PStartOptions2(PPointer2(@MAP.StartFormPtr)^)^.Name;
    PCopy8(@MAP.Pad634E)^:=PCopy8(@DATEN.D0074)^;
    DATEN.StartMenuEconomyLevelSnapshot:=PStartOptions2(PPointer2(@MAP.StartFormPtr)^)^.Options;
   end;
   TObject(PPointer2(@MAP.StartFormPtr)^).Free;
   Timer1.Tag:=1111;
   Timer1.Interval:=1;
  end;
  1111:begin
   Timer1.Tag:=1113;
   Timer1.Interval:=200;
   Enabled:=True;

{$IFDEF ENGLISH}
WAVEFX.DeactivateWaveMixer
{$ELSE}
SOUND.DeactivateWaveMixer
{$ENDIF}
;
   backgroundimage.Enabled:=True;
   FilmPanel.Enabled:=True;
   TForm(MAP.DummyFormPtr).SetFocus;
   FilmMediaPlayer.FileName:=PPath2(@MAP.Pad4F9C[$8E])^+'titel.avi';
   FilmMediaPlayer.Open;
   if FilmMediaPlayer.Error=0 then FilmMediaPlayer.Play
   else Timer1.Tag:=1120;
   Application.ProcessMessages;
   FilmPanel.Show;
   FilmPanel.BringToFront;
  end;
  1113:begin
   if FilmMediaPlayer.Position=FilmMediaPlayer.Length then
   begin Timer1.Tag:=1120;Timer1.Interval:=1;end;
  end;
  1120:begin
   if FilmMediaPlayer.Error=0 then FilmMediaPlayer.Stop;
   FilmMediaPlayer.Close;
   FilmPanel.Hide;
   Enabled:=False;
   backgroundimage.Enabled:=False;

{$IFDEF ENGLISH}
WAVEFX.ActivateWaveMixer
{$ELSE}
SOUND.ActivateWaveMixer
{$ENDIF}
;
   GFX.ReleaseFontResources;
   GFX.InitializeFontResources;
   Timer1.Interval:=10;
   Timer1.Tag:=1200;
  end;
  1130:begin
   if (MAP.W54FC=800)and(MAP.W54FE=600)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'bck80x60.BMP')
   else if (MAP.W54FC=640)and(MAP.W54FE=480)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'bck64x48.BMP')
   else if (MAP.W54FC=1024)and(MAP.W54FE=768)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'bck10x76.BMP')
   else if (MAP.W54FC=1152)and(MAP.W54FE=870)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'bck11x87.BMP')
   else if (MAP.W54FC=1280)and(MAP.W54FE=1024)then
    backgroundimage.Picture.LoadFromFile(PPath2(@MAP.G4F98)^+'bck12x10.BMP');
   Timer1.Interval:=10;
   Timer1.Tag:=1140;
  end;
  1140:begin
   backgroundimage.Show;
   Timer1.Interval:=10;
   Timer1.Tag:=1200;
  end;
  1200:begin
   MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]:=Pointer(WASNUN.TWasNunForm.Create(Self));
   WASNUN.ShowProgressWindow(DATMENU.TRec8(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
   Enabled:=False;
   Timer1.Tag:=1210;
   Timer1.Interval:=10;
  end;
  1210:begin
   Timer1.Enabled:=False;
   Timer1.Tag:=1220;
   Timer1.Interval:=10;

{$IFDEF ENGLISH}
GAMELOAD.GenerateMapWithBusyCursor
{$ELSE}
GFX.GenerateMapWithBusyCursor
{$ENDIF}
;
   Timer1.Enabled:=True;
  end;
  1220:begin
   Timer1.Enabled:=False;
   Timer1.Tag:=1225;
   Timer1.Interval:=200;
   WASNUN.ShowProgressMessage(2,@DATMENU.TRec8(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));

{$IFDEF ENGLISH}
GAMELOAD.LoadGameResources
{$ELSE}
GFX.LoadGameResources
{$ENDIF}
;
   Timer1.Tag:=1500;
   Timer1.Interval:=2;
   Timer1.Enabled:=True;
  end;
  1225:;
  1500:begin
   SCHIRM.InitializeMainWindowControls(SCHIRM.TState4(MAP.MainScreenFormPtr^));
   Timer1.Enabled:=False;
   if UnrecoveredState[0]<>0 then
   begin
    WASNUN.ShowProgressMessage(0,@DATMENU.TRec8(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
    WASNUN.UpdateProgressPercent(100,@DATMENU.TRec8(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
    DATEN.RestoreMainMapScrollbarBackgrounds;
    WASNUN.UpdateProgressPercent(100,@DATMENU.TRec8(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
    MONITOR.LoadSavedGame(PPath2(@MAP.TileAnchorA[$2C])^+DATEN.SelectedMapFileName);
    DATEN.ApplyAudioAndRefreshWindows;
   end;
   if UnrecoveredState[1]<>0 then
   begin
    WASNUN.ShowProgressMessage(0,@DATMENU.TRec8(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
    WASNUN.UpdateProgressPercent(100,@DATMENU.TRec8(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
    DATEN.RestoreMainMapScrollbarBackgrounds;
    case ShortInt(DATEN.D0054[$1A])of
     1:MONITOR.LoadSavedGame(PPath2(@MAP.TileAnchorA[$BE])^+'Geld.his');
     2:MONITOR.LoadSavedGame(PPath2(@MAP.TileAnchorA[$BE])^+'Urlauber.his');
     3:MONITOR.LoadSavedGame(PPath2(@MAP.TileAnchorA[$BE])^+'Koenig.his');
     4:MONITOR.LoadSavedGame(PPath2(@MAP.TileAnchorA[$BE])^+'Luxus.his');
     5:MONITOR.LoadSavedGame(PPath2(@MAP.TileAnchorA[$BE])^+'Surfer.his');
     6:MONITOR.LoadSavedGame(PPath2(@MAP.TileAnchorA[$BE])^+'Oeko.his');
    end;
    DATEN.TileOwnerDisplayNames[1]:=PString2(@MAP.Pad634E[8])^;
    PCopy8(@DATEN.D0074)^:=PCopy8(@MAP.Pad634E)^;
    DATEN.D008C:=DATEN.StartMenuEconomyLevelSnapshot.W0;
    case DATEN.D008C of
     0:begin
      PLong2(@MAP.Pad64C2[$C])^:=PLong2(@MAP.Pad64C2[$C])^*2;
      PLong2(@MAP.Pad64C2[$14])^:=PLong2(@MAP.Pad64C2[$C])^ div 2;
      DATEN.D0054[$11]:=0;
      DATEN.D133C:=1;
     end;
     1:begin
      PLong2(@MAP.Pad64C2[$C])^:=PLong2(@MAP.Pad64C2[$C])^;
      PLong2(@MAP.Pad64C2[$14])^:=PLong2(@MAP.Pad64C2[$C])^ div 2;
      DATEN.D0054[$11]:=1;
      DATEN.D133C:=0;
     end;
     2:begin
      PLong2(@MAP.Pad64C2[$C])^:=PLong2(@MAP.Pad64C2[$C])^ div 2;
      PLong2(@MAP.Pad64C2[$14])^:=PLong2(@MAP.Pad64C2[$C])^ div 2;
      DATEN.D0054[$11]:=1;
      DATEN.D133C:=0;
     end;
    end;
    PLong2(@MAP.Pad64C2[$10])^:=6;
    PLong2(@MAP.Pad6F30)^:=PLong2(@MAP.Pad64C2[$14])^;
    SEG15.SetActorLoanBalance(PLong2(@MAP.Pad64C2[$14])^,1);
    case ShortInt(DATEN.D0054[$1A])of
     1:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=1;

{$IFDEF ENGLISH}
TIMEEVNT.LoadTimedEventsFromFile
{$ELSE}
DATEN.LoadTimedEventsFromFile
{$ENDIF}
(PPath2(@MAP.G4DE2)^+'ereign1.dat');
      RemoveScenarioBuildingChoices;
     end;
     2:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=3;

{$IFDEF ENGLISH}
TIMEEVNT.LoadTimedEventsFromFile
{$ELSE}
DATEN.LoadTimedEventsFromFile
{$ENDIF}
(PPath2(@MAP.G4DE2)^+'ereign2.dat');
     end;
     3:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=7;

{$IFDEF ENGLISH}
TIMEEVNT.LoadTimedEventsFromFile
{$ELSE}
DATEN.LoadTimedEventsFromFile
{$ENDIF}
(PPath2(@MAP.G4DE2)^+'ereign3.dat');
     end;
     4:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=2;

{$IFDEF ENGLISH}
TIMEEVNT.LoadTimedEventsFromFile
{$ELSE}
DATEN.LoadTimedEventsFromFile
{$ENDIF}
(PPath2(@MAP.G4DE2)^+'ereign4.dat');
      RemoveScenarioBuildingChoices;
     end;
     5:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=3;

{$IFDEF ENGLISH}
TIMEEVNT.LoadTimedEventsFromFile
{$ELSE}
DATEN.LoadTimedEventsFromFile
{$ENDIF}
(PPath2(@MAP.G4DE2)^+'ereign5.dat');
     end;
     6:begin
      DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]:=0;

{$IFDEF ENGLISH}
TIMEEVNT.LoadTimedEventsFromFile
{$ELSE}
DATEN.LoadTimedEventsFromFile
{$ENDIF}
(PPath2(@MAP.G4DE2)^+'ereign6.dat');
      RemoveScenarioBuildingChoices;
     end;
    end;
    DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex]:=DATEN.ActorCountBytes[DATEN.ComputerOpponentCountIndex]+1;
    for I:=1 to DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex] do PPlayerFlags2(MAP.G6F24)^.Disabled[I]:=0;
    for I:=DATEN.ActorCountBytes[DATEN.LastConfiguredActorIndex]+1 to 8 do PPlayerFlags2(MAP.G6F24)^.Disabled[I]:=1;
    GELDMENU.ClearFinanceAccountValues(@GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
    DATEN.D0054[$12]:=1;
    DATEN.D0054[$7]:=1;
    BAUEN.InitializeActorBuildSeeds;
    DATEN.ApplyAudioAndRefreshWindows;
   end;
   WASNUN.UpdateProgressPercent(100,@DATMENU.TRec8(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
   WASNUN.HideProgressWindow(@DATMENU.TRec8(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]^));
   TObject(MAP.MapWorkspacePointers[MAP.TerrainProgressSlot]).Free;
   SCHIRM.ActivateMainWindowAfterStartup(@SCHIRM.TState4(MAP.MainScreenFormPtr^));
  end;
 end;
{$ENDIF}
end;

{ ADDRESS: MAIN 0x00003938 }
procedure THintergrund.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  Timer1.Interval := 1;
  if Timer1.Tag = $459 then Timer1.Tag := $460;
  if Timer1.Tag = $19A then
  begin
    Timer1.Interval := 1;
    Timer1.Tag := $1A4;
  end;
end;

{ ADDRESS: MAIN 0x000039b7 }
procedure THintergrund.FilmPanelClick(Sender: TObject);
begin
  if Timer1.Tag = $459 then
  begin
    Timer1.Interval := 1;
    Timer1.Tag := $460;
  end;
  if Timer1.Tag = $19A then
  begin
    Timer1.Interval := 1;
    Timer1.Tag := $1A4;
  end;
end;

{ ADDRESS: MAIN 0x00003a36 }
procedure THintergrund.backgroundimageClick(Sender: TObject);
begin
  FilmPanelClick(Sender);
end;

{ ADDRESS: MAIN 0x00003a4d }
procedure THintergrund.FormCreate;
begin
  Application.OnActivate := AppOnActivate;
end;

{ ADDRESS: MAIN 0x00003a77 }
procedure THintergrund.FormActivate;
begin
  AppOnActivate(Sender);
end;

{ ADDRESS: MAIN 0x00003a8e }
procedure THintergrund.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  ShutdownObjects[0].Free;
  ShutdownObjects[1].Free;
  ShutdownObjects[2].Free;
  ShutdownObjects[3].Free;
  ShutdownObjects[4].Free;
  ShutdownObjects[5].Free;
  ShutdownObjects[6].Free;
  ShutdownObjects[7].Free;
  ShutdownObjects[8].Free;
  Action := caFree;
end;
{$IFNDEF ENGLISH}
{ ADDRESS: MAIN 0x00003aff }
procedure WriteStateHook;
begin
end;

{ ADDRESS: MAIN 0x00003b06 }
procedure ReadStateHook;
begin
end;











{$ENDIF}
end.
