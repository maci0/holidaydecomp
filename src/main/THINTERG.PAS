unit THINTERG;
{ Reconstructed scaffold, holiday.exe code segment 0 (16333 bytes).
  Curated form unit; original file name and unit boundary are not recovered.
  Evidence: form THintergrund, 5 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. FormCreate, FormClose, and two event forwarders are recovered;
  other method bodies remain stubs. AppOnActivate takes Sender: TObject. }
{$F+}
interface

uses MPlayer, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, Dialogs;

procedure Proc0_0043;
procedure Proc0_0243(var A0: file);
procedure Proc0_032E(var A0: file);
procedure Proc0_0C6A(var A0:file);
procedure Proc0_17BC;
procedure Proc0_1E9B;
procedure Proc0_1EA0;
procedure Proc0_21A0;
procedure Proc0_2241(A0, A1, A2, A3: Word);
procedure Proc0_2254(A0, A1, A2, A3: Word);
procedure Proc0_2466(A0, A1, A2, A3: Word);
procedure Proc0_3938(A0, A1, A2, A3, A4, A5, A6: Word);
procedure Proc0_39B7(A0, A1, A2, A3: Word);
procedure Proc0_3A36(A0, A1, A2, A3: Word);
procedure Proc0_3A4D(A0, A1, A2, A3: Word);
procedure Proc0_3A77(A0, A1, A2, A3: Word);
procedure Proc0_3A8E(A0, A1, A2, A3, A4, A5: Word);
procedure Proc0_3AFF(A0, A1: Word);
procedure Proc0_3B06(A0, A1: Word);
procedure Proc0_3C01(var A0);
procedure Proc0_3CEC(var A0);
procedure Proc0_3D0C(A0, A1, A2, A3, A4, A5, A6: Word);
function Proc0_3D54(A0: Word; A1, A2: Integer): Word;
function Proc0_3D9E(A0: LongInt): Boolean;
function Proc0_3DC9(A0, A1: Integer): Integer;
function Proc0_3E0D(A0, A1: Integer): Integer;
function Far0E60(A0, A1: Word; A2: Pointer; var A3): Pointer;
procedure Far1B39(A0: Pointer);
procedure Far16BE(A0: Pointer; A1: string);
procedure Far15E7S(A0: string; A1: Pointer; A2: Word);
function Far08E1(A0: string): Byte;
function Far08E1B: Byte;
function Far07BF(A0: string; A1, A2, A3, A4: Word): Integer;
procedure Far093;
procedure Far0625(A0: Pointer; A1: string);
procedure Far06AC(A0: Pointer);
procedure Far0A31(A0, A1: Pointer; A2: Word);
procedure Far08EF;
procedure Far070B(A0: Pointer);
function Proc0_3E51(A0, A1: Integer): Word;
function Proc0_3E8D(A0, A1: Integer): Integer;
function Proc0_3ED1(A0, A1: Integer): Integer;
function Proc0_3F15(A0, A1: Integer): Integer;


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

uses DATEN, BAUFEN, DATWIN, AUKTION, GFX, KOMPASS, HIGHSCOR, HAUS, DARSTELL, START, SCHLUSS, GELD,
  SEG15, MENU, SOUND, BAUEN, MAP, UEBERMAP, DataVal;

{ ADDRESS: MAIN 0x00000043 }
procedure Proc0_0043;
begin
end;

{ ADDRESS: MAIN 0x00000243 }
procedure Proc0_0243;
begin
 {$I-}
 BlockWrite(A0,MAP.Map0^,$F619);
 BlockWrite(A0,MAP.MapTileA^,$F619);
 BlockWrite(A0,MAP.MapTileMid^,$F619);
 BlockWrite(A0,MAP.MapTileC^,$F619);
 BlockWrite(A0,MAP.G5510^,$F619);
 BlockWrite(A0,MAP.G5514^,$F619);
 BlockWrite(A0,MAP.G5518^,$F619);
 BlockWrite(A0,MAP.G5524^,$3E04);
 BlockWrite(A0,MAP.HalfMap^,$F714);
 BlockWrite(A0,MAP.W552C,2);
 {$I+}
end;

{ ADDRESS: MAIN 0x0000032e }
procedure Proc0_032E(var A0: file);
begin
  BlockWrite(A0, Pair0066[1], 1);
  BlockWrite(A0, G009E, 2);
  BlockWrite(A0, P6330, 4);
  BlockWrite(A0, P6334, 4);
  BlockWrite(A0, P6338view, 4);
  BlockWrite(A0, Data0000_004E[6], 1);
  BlockWrite(A0, Data0000_004E[7], 1);
  BlockWrite(A0, Pair0056[1], 1);
  BlockWrite(A0, Pair0058, 1);
  BlockWrite(A0, Pair0058[1], 1);
  BlockWrite(A0, Pair005A, 1);
  BlockWrite(A0, Pair005A[1], 1);
  BlockWrite(A0, Pair0060[1], 1);
  BlockWrite(A0, Pair0060, 1);
  BlockWrite(A0, Pair005C, 1);
  BlockWrite(A0, Pair005C[1], 1);
  BlockWrite(A0, Pair005E, 1);
  BlockWrite(A0, Pair005E[1], 1);
  BlockWrite(A0, Pair0060[3], 1);
  BlockWrite(A0, Pair0060[4], 1);
  BlockWrite(A0, Pair0060[5], 1);
  BlockWrite(A0, Pair0066, 1);
  BlockWrite(A0, Pair0070[4], 8);
  BlockWrite(A0, Pred7c, 1);
  BlockWrite(A0, Pair0086, 1);
  BlockWrite(A0, Pair0086[1], 1);
  BlockWrite(A0, Pair008A, 2);
  BlockWrite(A0, Pair008E, 2);
  BlockWrite(A0, Pair0090, 2);
  BlockWrite(A0, Pair0092, 2);
  BlockWrite(A0, Pair0094, 2);
  BlockWrite(A0, G0096, 4);
  BlockWrite(A0, G009A, 2);
  BlockWrite(A0, Pair00A2, 2);
  BlockWrite(A0, Pair00A4, 2);
  BlockWrite(A0, Pair00A4[2], 1);
  BlockWrite(A0, Buf0102, 2048);
  BlockWrite(A0, Buf0902, 2304);
  BlockWrite(A0, B54FA, 1);
  BlockWrite(A0, Map0^, $F619);
  BlockWrite(A0, MapTileA^, $F619);
  BlockWrite(A0, MapTileMid^, $F619);
  BlockWrite(A0, MapTileC^, $F619);
  BlockWrite(A0, G5510^, $F619);
  BlockWrite(A0, G5514^, $F619);
  BlockWrite(A0, G5518^, $F619);
  BlockWrite(A0, MapTile1^, $F619);
  BlockWrite(A0, MapTile2^, $F619);
  BlockWrite(A0, G5524^, $3E04);
  BlockWrite(A0, HalfMap^, $F714);
  BlockWrite(A0, W552C, 2);
  BlockWrite(A0, Pad552E, 1);
  BlockWrite(A0, W5530, 4);
  BlockWrite(A0, W5534, 2);
  BlockWrite(A0, Pad5536, 2684);
  BlockWrite(A0, W5FB2, 1);
  BlockWrite(A0, W5FB4, 2);
  BlockWrite(A0, W5FB6, 2);
  BlockWrite(A0, W5FB8, 2);
  BlockWrite(A0, W5FBA, 2);
  BlockWrite(A0, W5FBC, 2);
  BlockWrite(A0, W5FBE, 1);
  BlockWrite(A0, P6042, 4);
  BlockWrite(A0, P6046, 4);
  BlockWrite(A0, P604C, 4);
  BlockWrite(A0, P6050, 4);
  BlockWrite(A0, B6054, 1);
  BlockWrite(A0, W6056, 2);
  BlockWrite(A0, Pad6058, 2);
  BlockWrite(A0, W605A, 4);
  BlockWrite(A0, W605E, 2);
  BlockWrite(A0, W6062, 2);
  BlockWrite(A0, W6064, 2);
  BlockWrite(A0, W6066, 2);
  BlockWrite(A0, W6068, 2);
  BlockWrite(A0, W606A, 2);
  BlockWrite(A0, W606C, 2);
  BlockWrite(A0, W606E, 2);
  BlockWrite(A0, W6070, 2);
  BlockWrite(A0, W6072, 2);
  BlockWrite(A0, W6074, 2);
  BlockWrite(A0, W6076, 2);
  BlockWrite(A0, Pad6078, 2);
  BlockWrite(A0, W607A, 2);
  BlockWrite(A0, W607C, 2);
  BlockWrite(A0, W607E, 2);
  BlockWrite(A0, B6080, 1);
  BlockWrite(A0, B6081, 1);
  BlockWrite(A0, Pad6082, 1);
  BlockWrite(A0, W6084, 2);
  BlockWrite(A0, W6086, 2);
  BlockWrite(A0, W6088, 2);
  BlockWrite(A0, W608A, 1);
  BlockWrite(A0, Pad608C, 2);
  BlockWrite(A0, W608E, 2);
  BlockWrite(A0, G6090, 671);
  BlockWrite(A0, Pair0056, 1);
  BlockWrite(A0, Pair12AA[18], 2);
  BlockWrite(A0, G12BE, 2);
  BlockWrite(A0, Data0000_008C, 2);
  BlockWrite(A0, G6344, 4);
  BlockWrite(A0, P6348, 4);
  BlockWrite(A0, G634C, 1);
  BlockWrite(A0, W5530, 4);
  BlockWrite(A0, W5534, 2);
  BlockWrite(A0, W5FBA, 2);
  BlockWrite(A0, W5FBC, 2);
  BlockWrite(A0, G006E, 1);
  BlockWrite(A0, Pair006E[1], 1);
  BlockWrite(A0, Pair0070[1], 1);
  BlockWrite(A0, Pair0070[2], 1);
end;

{ ADDRESS: MAIN 0x00000c6a }
procedure Proc0_0C6A(var A0:file);
begin
 {$I-}
 BlockRead(A0,DataVal.D0054[$13],1);
 BlockRead(A0,DataVal.D009E,2);
 BlockRead(A0,MAP.P6330,4);
 BlockRead(A0,MAP.P6334,4);
 BlockRead(A0,MAP.L6338,4);
 BlockRead(A0,DataVal.D0054[$0],1);
 BlockRead(A0,DataVal.D0054[$1],1);
 BlockRead(A0,DataVal.D0054[$3],1);
 BlockRead(A0,DataVal.D0054[$4],1);
 BlockRead(A0,DataVal.D0054[$5],1);
 BlockRead(A0,DataVal.D0054[$6],1);
 BlockRead(A0,DataVal.D0054[$7],1);
 BlockRead(A0,DataVal.D0054[$D],1);
 BlockRead(A0,DataVal.D0054[$C],1);
 BlockRead(A0,DataVal.D0054[$8],1);
 BlockRead(A0,DataVal.D0054[$9],1);
 BlockRead(A0,DataVal.D0054[$A],1);
 BlockRead(A0,DataVal.D0054[$B],1);
 BlockRead(A0,DataVal.D0054[$F],1);
 BlockRead(A0,DataVal.D0054[$10],1);
 BlockRead(A0,DataVal.D0054[$11],1);
 BlockRead(A0,DataVal.D0054[$12],1);
 BlockRead(A0,DataVal.D0074,8);
 BlockRead(A0,DataVal.D007C,1);
 BlockRead(A0,DataVal.D0086[0],1);
 BlockRead(A0,DataVal.D0086[1],1);
 BlockRead(A0,DataVal.D008A,2);
 BlockRead(A0,DataVal.D008E,2);
 BlockRead(A0,DataVal.D0090,2);
 BlockRead(A0,DataVal.D0092,2);
 BlockRead(A0,DataVal.D0094,2);
 BlockRead(A0,DataVal.D0096,4);
 BlockRead(A0,DataVal.D009A,2);
 BlockRead(A0,DataVal.D00A2,2);
 BlockRead(A0,DataVal.D00A4[0],2);
 BlockRead(A0,DataVal.D00A4[2],1);
 BlockRead(A0,DataVal.D0102,2048);
 BlockRead(A0,DataVal.D0902,2304);
 BlockRead(A0,MAP.B54FA,1);
 BlockRead(A0,MAP.Map0^,63001);
 BlockRead(A0,MAP.MapTileA^,63001);
 BlockRead(A0,MAP.MapTileMid^,63001);
 BlockRead(A0,MAP.MapTileC^,63001);
 BlockRead(A0,MAP.G5510^,63001);
 BlockRead(A0,MAP.G5514^,63001);
 BlockRead(A0,MAP.G5518^,63001);
 BlockRead(A0,MAP.MapTile1^,63001);
 BlockRead(A0,MAP.MapTile2^,63001);
 BlockRead(A0,MAP.G5524^,15876);
 BlockRead(A0,MAP.HalfMap^,63252);
 BlockRead(A0,MAP.W552C,2);
 BlockRead(A0,MAP.Pad552E,1);
 BlockRead(A0,MAP.W5530,4);
 BlockRead(A0,MAP.W5534,2);
 BlockRead(A0,MAP.Pad5536,2684);
 BlockRead(A0,MAP.W5FB2,1);
 BlockRead(A0,MAP.W5FB4,2);
 BlockRead(A0,MAP.W5FB6,2);
 BlockRead(A0,MAP.W5FB8,2);
 BlockRead(A0,MAP.W5FBA,2);
 BlockRead(A0,MAP.W5FBC,2);
 BlockRead(A0,MAP.W5FBE,1);
 BlockRead(A0,MAP.P6042,4);
 BlockRead(A0,MAP.P6046,4);
 BlockRead(A0,MAP.P604C,4);
 BlockRead(A0,MAP.P6050,4);
 BlockRead(A0,MAP.B6054,1);
 BlockRead(A0,MAP.W6056,2);
 BlockRead(A0,MAP.Pad6058,2);
 BlockRead(A0,MAP.W605A,4);
 BlockRead(A0,MAP.W605E,2);
 BlockRead(A0,MAP.W6062,2);
 BlockRead(A0,MAP.W6064,2);
 BlockRead(A0,MAP.W6066,2);
 BlockRead(A0,MAP.W6068,2);
 BlockRead(A0,MAP.W606A,2);
 BlockRead(A0,MAP.W606C,2);
 BlockRead(A0,MAP.W606E,2);
 BlockRead(A0,MAP.W6070,2);
 BlockRead(A0,MAP.W6072,2);
 BlockRead(A0,MAP.W6074,2);
 BlockRead(A0,MAP.W6076,2);
 BlockRead(A0,MAP.Pad6078,2);
 BlockRead(A0,MAP.W607A,2);
 BlockRead(A0,MAP.W607C,2);
 BlockRead(A0,MAP.W607E,2);
 BlockRead(A0,MAP.B6080,1);
 BlockRead(A0,MAP.B6081,1);
 BlockRead(A0,MAP.Pad6082,1);
 BlockRead(A0,MAP.W6084,2);
 BlockRead(A0,MAP.W6086,2);
 BlockRead(A0,MAP.W6088,2);
 BlockRead(A0,MAP.W608A,1);
 BlockRead(A0,MAP.Pad608C,2);
 BlockRead(A0,MAP.W608E,2);
 BlockRead(A0,MAP.G6090,671);
 BlockRead(A0,DataVal.D0054[$2],1);
 BlockRead(A0,DataVal.D12BC,2);
 BlockRead(A0,DataVal.D12BE,2);
 BlockRead(A0,DataVal.D008C,2);
 BlockRead(A0,MAP.G6344,4);
 BlockRead(A0,MAP.P6348,4);
 BlockRead(A0,MAP.G634C,1);
 BlockRead(A0,MAP.W5530,4);
 BlockRead(A0,MAP.W5534,2);
 BlockRead(A0,MAP.W5FBA,2);
 BlockRead(A0,MAP.W5FBC,2);
 BlockRead(A0,DataVal.D0054[$1A],1);
 BlockRead(A0,DataVal.D0054[$1B],1);
 BlockRead(A0,DataVal.D0054[$1D],1);
 BlockRead(A0,DataVal.D0054[$1E],1);
 {$I+}
end;

{ ADDRESS: MAIN 0x000017bc }
procedure Proc0_17BC;
type PWord2=^Word;
 TPath2=string[144];PPath2=^TPath2;
 TCDPaths2=array[0..2]of TPath2;PCDPaths2=^TCDPaths2;
const
 MsgMissing='Bitte starten Sie zun'#228'chst SETUP.EXE von der HOLIDAY ISLAND CD.';
 MsgFiles='Bitte legen Sie die HOLIDAY ISLAND CD in das CD-Rom Laufwerk und starten Sie HOLIDAY ISLAND neu.';
var F:Text;S:string;
begin
 if not FileExists('setup.dat')then
 begin
  THintergrund(MAP.P6456).Timer1.Enabled:=False;
  if MessageDlg(MsgMissing,mtInformation,[mbOK],0)=mrOK then Halt(0) else Halt(0);
 end;
 {$I-}
 AssignFile(F,'setup.dat');
 Reset(F);
 ReadLn(F,S);
 PPath2(@MAP.Pad4D50)^:=S;
 PPath2(@MAP.G4DE2)^:=PPath2(@MAP.Pad4D50)^+'Data\';
 PPath2(@MAP.AuktionTxt)^:=PPath2(@MAP.Pad4D50)^+'Texte\';
 PPath2(@MAP.TileAnchorA[$2C])^:='Maps\';
 PPath2(@MAP.TileAnchorA[$BE])^:=PPath2(@MAP.Pad4D50)^+'Szenario\';
 PPath2(@MAP.TileAnchorA[$150])^:='Sound\';
 PPath2(@MAP.Pad4E8C[$7A])^:='Musik\';
 ReadLn(F,S);
 if S='0' then
 begin
  PCDPaths2(@MAP.TileAnchorA[$274])^[0]:='spradeu1\';
  PCDPaths2(@MAP.TileAnchorA[$274])^[1]:='spradeu2\';
  PCDPaths2(@MAP.TileAnchorA[$274])^[2]:='spradeu3\';
 end
 else
 begin
  PCDPaths2(@MAP.TileAnchorA[$274])^[0]:=PPath2(@MAP.Pad4D50)^+'spradeu1\';
  PCDPaths2(@MAP.TileAnchorA[$274])^[1]:=PPath2(@MAP.Pad4D50)^+'spradeu2\';
  PCDPaths2(@MAP.TileAnchorA[$274])^[2]:=PPath2(@MAP.Pad4D50)^+'spradeu3\';
 end;
 ReadLn(F,S);
 if S='0' then PPath2(@MAP.G4F98)^:='Grafik\'
 else PPath2(@MAP.G4F98)^:=PPath2(@MAP.Pad4D50)^+'Grafik\';
 ReadLn(F,S);
 if S='L' then PPath2(@MAP.Pad4F9C[$8E])^:=PPath2(@MAP.Pad4D50)^+'Filmlo\'
 else PPath2(@MAP.Pad4F9C[$8E])^:=PPath2(@MAP.Pad4D50)^+'Filmhi\';
 ReadLn(F,S);
 DataVal.D0062:=Ord(S<>'N');
 MAP.Pad54DC[0]:=0;
 if DataVal.D0062<>0 then
  if S='L' then
  begin
   PPath2(@MAP.TileAnchorA[$150])^:='SoundLo\';
   MAP.Pad54DC[0]:=1;
  end;
 CloseFile(F);
 {$I+}
 if not(
  FileExists(PPath2(@MAP.G4DE2)^+'Modatyp.dat') and
  FileExists(PPath2(@MAP.Pad4F9C[$8E])^+'abende.avi') and
  FileExists(PPath2(@MAP.Pad4F9C[$8E])^+'abgeld.avi') and
  FileExists(PPath2(@MAP.Pad4F9C[$8E])^+'abking.avi') and
  FileExists(PPath2(@MAP.Pad4F9C[$8E])^+'ableute.avi') and
  FileExists(PPath2(@MAP.Pad4F9C[$8E])^+'abluxus.avi') and
  FileExists(PPath2(@MAP.Pad4F9C[$8E])^+'aboeko.avi') and
  FileExists(PPath2(@MAP.Pad4F9C[$8E])^+'abpleite.avi') and
  FileExists(PPath2(@MAP.Pad4F9C[$8E])^+'absurfer.avi') and
  FileExists(PPath2(@MAP.Pad4F9C[$8E])^+'haitauch.avi') and
  FileExists(PPath2(@MAP.Pad4F9C[$8E])^+'miss.avi') and
  FileExists(PPath2(@MAP.Pad4F9C[$8E])^+'oel.avi') and
  FileExists(PPath2(@MAP.Pad4F9C[$8E])^+'piranhas.avi') and
  FileExists(PPath2(@MAP.Pad4F9C[$8E])^+'pleite.avi') and
  FileExists(PPath2(@MAP.Pad4F9C[$8E])^+'ratten.avi') and
  FileExists(PPath2(@MAP.Pad4F9C[$8E])^+'saufbier.avi') and
  FileExists(PPath2(@MAP.Pad4F9C[$8E])^+'spreng.avi') and
  FileExists(PPath2(@MAP.Pad4F9C[$8E])^+'stink.avi') and
  FileExists(PPath2(@MAP.Pad4F9C[$8E])^+'surfwm.avi') and
  FileExists(PPath2(@MAP.Pad4F9C[$8E])^+'tennis.avi') and
  FileExists(PPath2(@MAP.Pad4F9C[$8E])^+'tuschel.avi') and
  FileExists(PPath2(@MAP.Pad4F9C[$8E])^+'abrente.avi'))then
 begin
  THintergrund(MAP.P6456).Timer1.Enabled:=False;
  if MessageDlg(MsgFiles,mtInformation,[mbOK],0)=mrOK then Halt(0) else Halt(0);
 end;
 PWord2(@MAP.Pad6058)^:=0;
end;

{ ADDRESS: MAIN 0x00001e9b }
procedure Proc0_1E9B;
begin
end;

{ ADDRESS: MAIN 0x00001ea0 }
procedure Proc0_1EA0;
type
  PLong11 = ^LongInt;
begin
  Data0000_004E[6] := 1;
  Data0000_004E[7] := 1;
  G0056 := 1;
  Pair0056[1] := 1;
  G0058 := 0;
  Pair0058[1] := 1;
  Pair005A[0] := 0;
  Pair005A[1] := 1;
  G005C := 1;
  Pair005C[1] := 1;
  G005E := 1;
  Pair005E[1] := 1;
  Pair0060[0] := 1;
  Pair0060[1] := 1;
  Pair0060[3] := 1;
  Pair0060[4] := 1;
  Pair0060[5] := 1;
  Pair0066[1] := 0;
  PLong11(@Pair0068[0])^ := 0;
  Pair0068[4] := 0;
  G006E := 0;
  Pair006E[1] := 0;
  Pair0070[0] := 0;
  Pair0070[1] := 0;
  Pair0070[2] := 0;
  Pair0070[4] := 1;
  Pair0070[5] := 2;
  Pair0070[6] := 3;
  Pair0070[7] := 4;
  Pair0070[8] := 5;
  Pair0070[9] := 6;
  Pair0070[10] := 7;
  Pair0070[11] := 8;
  Pred7c := 0;
  G0086 := 0;
  Pair0086[1] := 0;
  Data0000_0088[0] := 0;
  G008A := 1;
  G008E := 2;
  G0090 := 2;
  G0092 := 5;
  PWord11(@Data0000_008C)^ := 0;
  PWord11(@Pair0094[0])^ := $14;
  PLong11(@Pair0096)^ := 4;
  PWord11(@Pair009A)^ := 0;
  PWord11(@Pair009C)^ := 0;
  G009E := 0;
  Data0000_00A0[0] := 0;
  PWord11(@Pair00A2)^ := $14;
  PWord11(@Pair00A4[0])^ := 1;
  Pair00A4[2] := 0;
  PLong11(@Pair00A4[4])^ := 8;
  PLong11(@Pair12AA[18])^ := $01950270;
end;

{ ADDRESS: MAIN 0x000021a0 }
procedure Proc0_21A0;
begin
  Proc3_26B9($6F, P6516^);
  Proc3_26B9($71, P6516^);
  Proc3_26B9($79, P6516^);
  Proc3_26B9($7E, P6516^);
  Proc3_26B9($25, P6516^);
  Proc3_26B9($3C, P6516^);
  Proc3_26B9($1E, P6516^);
  Proc3_26B9($1D, P6516^);
  Proc3_26B9($7D, P6516^);
  Proc3_26B9($23, P6516^);
  Proc3_26B9($6C, P6516^);
  Proc3_26B9($6E, P6516^);
end;

procedure Proc0_2241;
begin
end;

procedure Proc0_2254;
begin
end;

procedure Proc0_2466;
begin
end;

procedure Proc0_3938;
begin
end;

procedure Proc0_39B7;
begin
end;

procedure Proc0_3A36;
begin
end;

procedure Proc0_3A4D;
begin
end;

procedure Proc0_3A77;
begin
end;

procedure Proc0_3A8E;
begin
end;

{ ADDRESS: MAIN 0x00003aff }
procedure Proc0_3AFF;
begin
end;

{ ADDRESS: MAIN 0x00003b06 }
procedure Proc0_3B06;
begin
end;

{ ADDRESS: MAIN 0x00003c01 }
procedure Proc0_3C01(var A0);
type
  PC3 = ^TC3;
  TC3 = packed record
    Pad: array[0..$17B] of Byte;   { 0x00 .. 0x17b }
    P17C: Pointer;                   { 0x17c .. 0x17f }
    F180: TThing23;                  { 0x180 .. 0x183 }
  end;
var
  Buf: string;
begin
  PC3(@A0)^.F180 := Far535A(1, Ptr($3C13, $083F));
  Far15CD(@Buf, @G4F98);
  Far164C(#9'close.bmp');
  PC3(@A0)^.F180.Slot12;
  UEBERMAP.Far17E1($10, PC3(@A0)^.P17C);
  Far17BF($10, PC3(@A0)^.P17C);
  Far179D(0, PC3(@A0)^.P17C);
  Far177B(0, PC3(@A0)^.P17C);
  Far1B39(Far0E60(0, 0, PC3(@A0)^.F180, PC3(@A0)^.P17C^));
  UEBERMAP.Far17E1(0, @A0);
  Far17BF($10, @A0);
  Far179D(0, @A0);
  Far177B(0, @A0);
  Far56E1(@A0);
end;

{ ADDRESS: MAIN 0x00003cec }
procedure Proc0_3CEC(var A0);
type
  TFreeView0 = packed record
    Pad: array[0..$17F] of Byte;
    F180: TObject;
  end;
  PFreeView0 = ^TFreeView0;
begin
  PFreeView0(@A0)^.F180.Free;
  TForm(@A0).Hide;
end;

procedure Proc0_3D0C;
begin
end;

{ ADDRESS: MAIN 0x00003d54 }
function Proc0_3D54(A0: Word; A1, A2: Integer): Word;
type
  TGridPointers0 = array[0..0] of MAP.PGrid22;
  PGridPointers0 = ^TGridPointers0;
begin
  if (A2 > 0) and (A2 < 250) and (A1 > 0) and (A1 < 250) then
    Proc0_3D54 := PGridPointers0(@MAP.MapTile1)^[A0]^[A2, A1]
  else Proc0_3D54 := 0;
end;

{ ADDRESS: MAIN 0x00003d9e }
function Proc0_3D9E(A0: LongInt): Boolean;
var
  Reserved: array[0..7] of Byte;
begin
  Proc0_3D9E := LongInt(Random(65000) + 1) < A0;
end;

{ ADDRESS: MAIN 0x00003dc9 }
function Proc0_3DC9(A0, A1: Integer): Integer;
begin
  if (A0 > 0) and (A0 < 250) and (A1 > 0) and (A1 < 250) then
    Proc0_3DC9 := MapTileMid^[A0, A1]
  else Proc0_3DC9 := 255;
end;

{ ADDRESS: MAIN 0x00003e0d }
function Proc0_3E0D(A0, A1: Integer): Integer;
begin
  if (A0 > 0) and (A0 < 250) and (A1 > 0) and (A1 < 250) then
    Proc0_3E0D := MapTileA^[A0, A1]
  else Proc0_3E0D := 2;
end;

function Far0E60(A0, A1: Word; A2: Pointer; var A3): Pointer;
begin
end;

procedure Far1B39(A0: Pointer);
begin
end;

procedure Far16BE(A0: Pointer; A1: string);
begin
end;

procedure Far15E7S(A0: string; A1: Pointer; A2: Word);
begin
end;

function Far08E1(A0: string): Byte;
begin
end;

function Far08E1B: Byte;
begin
end;

function Far07BF(A0: string; A1, A2, A3, A4: Word): Integer;
begin
end;

procedure Far093;
begin
end;

procedure Far0625(A0: Pointer; A1: string);
begin
end;

procedure Far06AC(A0: Pointer);
begin
end;

procedure Far0A31(A0, A1: Pointer; A2: Word);
begin
end;

procedure Far08EF;
begin
end;

procedure Far070B(A0: Pointer);
begin
end;

{ ADDRESS: MAIN 0x00003e51 }
function Proc0_3E51(A0, A1: Integer): Word;
begin
  if (A0 > 0) and (A0 < 250) and (A1 > 0) and (A1 < 250) then
    Proc0_3E51 := GFX.Proc6_1FDB(A0, A1)
  else Proc0_3E51 := 0;
end;

{ ADDRESS: MAIN 0x00003e8d }
function Proc0_3E8D(A0, A1: Integer): Integer;
begin
  if (A0 > 0) and (A0 < 250) and (A1 > 0) and (A1 < 250) then
    Proc0_3E8D := MapTileC^[A0, A1]
  else Proc0_3E8D := 16;
end;

{ ADDRESS: MAIN 0x00003ed1 }
function Proc0_3ED1(A0, A1: Integer): Integer;
begin
  if (A0 > 0) and (A0 < 250) and (A1 > 0) and (A1 < 250) then
    Proc0_3ED1 := G5510^[A0, A1]
  else Proc0_3ED1 := 0;
end;

{ ADDRESS: MAIN 0x00003f15 }
function Proc0_3F15(A0, A1: Integer): Integer;
begin
  if (A0 > 0) and (A0 < 250) and (A1 > 0) and (A1 < 250) then
    Proc0_3F15 := G5514^[A0, A1]
  else Proc0_3F15 := 0;
end;

{ ADDRESS: MAIN 0x00002241 }
procedure THintergrund.AppOnActivate;
begin
  if DataVal.D00A0 <> 0 then
    DATEN.Proc2_2A5A;
end;

{ ADDRESS: MAIN 0x00002254 }
procedure THintergrund.FormShow;
begin
  if DataVal.D1320 <> 0 then
  begin
    FilmPanel.Hide;
    backgroundimage.Hide;
    Timer1.Interval := 1;
    Timer1.Tag := 100;
    Timer1.Enabled := True;
    DataVal.D1320 := 0;
  end;
end;

{ ADDRESS: MAIN 0x00002466 }
procedure THintergrund.Timer1Timer(Sender: TObject);
begin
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
{ Synthetic CallersInit0 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  genuine startup is HOLIDAY.DPR LoadPools/LoadTables/LoadData/
  CreateForm/Run. Dummy nil arguments must never run. }
end.
