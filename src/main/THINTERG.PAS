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
type
 PPointer2=^Pointer;PLong2=^LongInt;PString2=^string;
 TPath2=string[144];PPath2=^TPath2;
 TStartInit2=START.TRecP;PStartInit2=^TStartInit2;
 TOptionWords2=DataVal.TOptionWords;
 TStartOptions2=packed record
  Pad:array[0..$3474]of Byte;Name:string[255];
  Gap:array[0..$2D]of Byte;Options:TOptionWords2;
 end;
 PStartOptions2=^TStartOptions2;
 TPlayerFlags2=packed record Pad:array[0..$7E]of Byte;Disabled:array[0..8]of Byte;end;
 PPlayerFlags2=^TPlayerFlags2;
 TWords2=packed record Lo,Hi:Word;end;
 TRead2=procedure(S:string);
 TReadView2=packed record case Boolean of
 False:(Address:Pointer);True:(Invoke:TRead2);end;
{ shortcut: retain the reviewed string ABI until HAUS.Proc9_2A19 is typed. }
var I:Integer;Reader:TReadView2;
begin
 Reader.Address:=@HAUS.Proc9_2A19;
 case Word(Timer1.Tag)of
  100:begin
   GFX.Proc6_38A3;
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
   SOUND.Proc20_2518;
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
   if FilmMediaPlayer.Error=0 then FilmMediaPlayer.Rewind;
   FilmMediaPlayer.Close;
   FilmPanel.Hide;
   Enabled:=False;
   backgroundimage.Enabled:=False;
   GFX.Proc6_2B7E;
   GFX.Proc6_2B19;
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
   PPointer2(@MAP.Pad66CA)^:=Pointer(START.TStartform.Create(Application));
   START.Proc11_27E6(PStartInit2(PPointer2(@MAP.Pad66CA)^)^);
   SOUND.Proc20_254F;
   START.Proc11_1A30(Seg(PPointer2(@MAP.Pad66CA)^^),Ofs(PPointer2(@MAP.Pad66CA)^^));
  end;
  700:begin
   Timer1.Enabled:=False;
   Enabled:=False;
   GFX.Proc6_390E;
   HAUS.Proc9_2D72(Seg(MAP.TileAnchorA[$1E2]),Ofs(MAP.TileAnchorA[$1E2]));
   START.Proc11_1A30(Seg(PPointer2(@MAP.Pad66CA)^^),Ofs(PPointer2(@MAP.Pad66CA)^^));
  end;
  1000:begin
   START.Proc11_3B61(Seg(PPointer2(@MAP.Pad66CA)^^),Ofs(PPointer2(@MAP.Pad66CA)^^));
   if UnrecoveredState[1]<>0 then
   begin
    PString2(@MAP.Pad634E[8])^:=PStartOptions2(PPointer2(@MAP.Pad66CA)^)^.Name;
    Move(DataVal.D0074,MAP.Pad634E,8);
    DataVal.D1330:=PStartOptions2(PPointer2(@MAP.Pad66CA)^)^.Options;
   end;
   TObject(PPointer2(@MAP.Pad66CA)^).Free;
   Timer1.Tag:=1111;
   Timer1.Interval:=1;
  end;
  1111:begin
   Timer1.Tag:=1113;
   Timer1.Interval:=200;
   Enabled:=True;
   SOUND.Proc20_2518;
   backgroundimage.Enabled:=True;
   FilmPanel.Enabled:=True;
   TForm(MAP.G6624).SetFocus;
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
   if FilmMediaPlayer.Error=0 then FilmMediaPlayer.Rewind;
   FilmMediaPlayer.Close;
   FilmPanel.Hide;
   Enabled:=False;
   backgroundimage.Enabled:=False;
   SOUND.Proc20_254F;
   GFX.Proc6_2B7E;
   GFX.Proc6_2B19;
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
   MAP.G71F2[15]:=Pointer(HIGHSCOR.TWasNunForm.Create(Self));
   HIGHSCOR.Proc8_38A1(Seg(MAP.G71F2[15]^),Ofs(MAP.G71F2[15]^));
   Enabled:=False;
   Timer1.Tag:=1210;
   Timer1.Interval:=10;
  end;
  1210:begin
   Timer1.Enabled:=False;
   Timer1.Tag:=1220;
   Timer1.Interval:=10;
   GFX.Proc6_390E;
   Timer1.Enabled:=True;
  end;
  1220:begin
   Timer1.Enabled:=False;
   Timer1.Tag:=1225;
   Timer1.Interval:=200;
   HIGHSCOR.Proc8_3748(2,HIGHSCOR.PRec8(MAP.G71F2[15]));
   GFX.Proc6_3932;
   Timer1.Tag:=1500;
   Timer1.Interval:=2;
   Timer1.Enabled:=True;
  end;
  1225:;
  1500:begin
   DATWIN.Proc4_2501(Seg(MAP.P6532^),Ofs(MAP.P6532^));
   Timer1.Enabled:=False;
   if UnrecoveredState[0]<>0 then
   begin
    HIGHSCOR.Proc8_3748(0,HIGHSCOR.PRec8(MAP.G71F2[15]));
    HIGHSCOR.Proc8_376E(100,MAP.G71F2[15]);
    DATEN.Proc2_26EA;
    HIGHSCOR.Proc8_376E(100,MAP.G71F2[15]);
    Reader.Invoke(PPath2(@MAP.TileAnchorA[$2C])^+DataVal.D1322);
    DATEN.Proc2_2820;
   end;
   if UnrecoveredState[1]<>0 then
   begin
    HIGHSCOR.Proc8_3748(0,HIGHSCOR.PRec8(MAP.G71F2[15]));
    HIGHSCOR.Proc8_376E(100,MAP.G71F2[15]);
    DATEN.Proc2_26EA;
    case DataVal.D0054[$1A]of
     1:Reader.Invoke(PPath2(@MAP.TileAnchorA[$BE])^+'Geld.his');
     2:Reader.Invoke(PPath2(@MAP.TileAnchorA[$BE])^+'Urlauber.his');
     3:Reader.Invoke(PPath2(@MAP.TileAnchorA[$BE])^+'Koenig.his');
     4:Reader.Invoke(PPath2(@MAP.TileAnchorA[$BE])^+'Luxus.his');
     5:Reader.Invoke(PPath2(@MAP.TileAnchorA[$BE])^+'Surfer.his');
     6:Reader.Invoke(PPath2(@MAP.TileAnchorA[$BE])^+'Oeko.his');
    end;
    DataVal.D0902[1]:=PString2(@MAP.Pad634E[8])^;
    Move(MAP.Pad634E,DataVal.D0074,8);
    DataVal.D008C:=DataVal.D1330.W0;
    case DataVal.D008C of
     0:begin
      PLong2(@MAP.Pad64C2[$C])^:=PLong2(@MAP.Pad64C2[$C])^*2;
      PLong2(@MAP.Pad64C2[$14])^:=PLong2(@MAP.Pad64C2[$C])^ div 2;
      DataVal.D0054[$11]:=0;
      DataVal.D133C:=1;
     end;
     1:begin
      PLong2(@MAP.Pad64C2[$C])^:=PLong2(@MAP.Pad64C2[$C])^;
      PLong2(@MAP.Pad64C2[$14])^:=PLong2(@MAP.Pad64C2[$C])^ div 2;
      DataVal.D0054[$11]:=1;
      DataVal.D133C:=0;
     end;
     2:begin
      PLong2(@MAP.Pad64C2[$C])^:=PLong2(@MAP.Pad64C2[$C])^ div 2;
      PLong2(@MAP.Pad64C2[$14])^:=PLong2(@MAP.Pad64C2[$C])^ div 2;
      DataVal.D0054[$11]:=1;
      DataVal.D133C:=0;
     end;
    end;
    PLong2(@MAP.Pad64C2[$10])^:=6;
    PLong2(@MAP.Pad6F30)^:=PLong2(@MAP.Pad64C2[$14])^;
    SEG15.Proc15_0466(TWords2(PLong2(@MAP.Pad64C2[$14])^).Hi,
     TWords2(PLong2(@MAP.Pad64C2[$14])^).Lo,1);
    case DataVal.D0054[$1A]of
     1:begin
      DataVal.D1478[0]:=1;
      DATEN.Proc2_36F8(PPath2(@MAP.G4DE2)^+'ereign1.dat');
      Proc0_21A0;
     end;
     2:begin
      DataVal.D1478[0]:=3;
      DATEN.Proc2_36F8(PPath2(@MAP.G4DE2)^+'ereign2.dat');
     end;
     3:begin
      DataVal.D1478[0]:=7;
      DATEN.Proc2_36F8(PPath2(@MAP.G4DE2)^+'ereign3.dat');
     end;
     4:begin
      DataVal.D1478[0]:=2;
      DATEN.Proc2_36F8(PPath2(@MAP.G4DE2)^+'ereign4.dat');
      Proc0_21A0;
     end;
     5:begin
      DataVal.D1478[0]:=3;
      DATEN.Proc2_36F8(PPath2(@MAP.G4DE2)^+'ereign5.dat');
     end;
     6:begin
      DataVal.D1478[0]:=0;
      DATEN.Proc2_36F8(PPath2(@MAP.G4DE2)^+'ereign6.dat');
      Proc0_21A0;
     end;
    end;
    DataVal.D1478[1]:=DataVal.D1478[0]+1;
    for I:=1 to DataVal.D1478[1] do PPlayerFlags2(MAP.G6F24)^.Disabled[I]:=0;
    for I:=DataVal.D1478[1]+1 to 8 do PPlayerFlags2(MAP.G6F24)^.Disabled[I]:=1;
    GELD.Proc14_2653(GELD.PFar14L(MAP.G6F04));
    DataVal.D0054[$12]:=1;
    DataVal.D0054[$7]:=1;
    BAUEN.Proc21_0002;
    DATEN.Proc2_2820;
   end;
   HIGHSCOR.Proc8_376E(100,MAP.G71F2[15]);
   HIGHSCOR.Proc8_390F(HIGHSCOR.PRec8(MAP.G71F2[15]));
   TObject(MAP.G71F2[15]).Free;
   DATWIN.Proc4_283B(Seg(MAP.P6532^),Ofs(MAP.P6532^));
  end;
 end;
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
