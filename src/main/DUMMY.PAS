unit Dummy;
{ Reconstructed scaffold, holiday.exe code segment 0 (16333 bytes).
  This is form unit for TDummyForm; the original kept its forms inside the segment's own  unit
  (docs/tree.md).
  Evidence: form TDummyForm, 1 components.
  `uses` comes from this segment's relocation records, the class members
  from RTTI and form streams. Known close-handler bodies are recovered;
  other method bodies remain stubs. }
{$F+}
interface

uses MPlayer, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, Dialogs;



procedure Proc0_3C01(var A0);
procedure Proc0_3CEC(var A0);
function Proc0_3D54(A0: Word; A1, A2: Integer): Word;
function Proc0_3D9E(A0: LongInt): Boolean;
function Proc0_3DC9(A0, A1: Integer): Integer;
function Proc0_3E0D(A0, A1: Integer): Integer;
function Proc0_3E51(A0, A1: Integer): Word;
function Proc0_3E8D(A0, A1: Integer): Integer;
function Proc0_3ED1(A0, A1: Integer): Integer;
function Proc0_3F15(A0, A1: Integer): Integer;
type
  TDummyForm = class(TForm)
    Bild: TImage;
  private
    { shortcut: opaque private storage; name fields as accesses are recovered. }
    UnrecoveredState: array[0..3] of Byte;
  published
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

implementation

uses BACKGROU, ABRECHNE, DATEN, BAUMENU, SCHIRM, ENDE, AUKTION, SABOTAGE, GFX, INFOBOXU, DATMENU,
  KOMPASS, MONITOR, DARSTELL, START, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, SEG15, UBERMENU, WASNUN,
  PAUSE, HELP, SOUND, BAUEN, MAP, UEMAP2;

{ ADDRESS: MAIN 0x00003c01 }
procedure Proc0_3C01(var A0);
type
  PC3 = ^TC3;
  TC3 = packed record
    Pad: array[0..$17B] of Byte;   { 0x00 .. 0x17b }
    P17C: Pointer;                   { 0x17c .. 0x17f }
    F180: TBitmap;                  { 0x180 .. 0x183 }
  end;
type PClosePath0 = ^string;
begin
  PC3(@A0)^.F180 := TBitmap.Create;
  PC3(@A0)^.F180.LoadFromFile(PClosePath0(@MAP.G4F98)^ + 'close.bmp');
  with TImage(PC3(@A0)^.P17C) do begin
    Height := 16;
    Width := 16;
    Top := 0;
    Left := 0;
    Canvas.Draw(0, 0, PC3(@A0)^.F180);
  end;
  TForm(@A0).Height := 0;
  TForm(@A0).Width := 16;
  TForm(@A0).Top := 0;
  TForm(@A0).Left := 0;
  TForm(@A0).Show;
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
{ ADDRESS: MAIN 0x00003d0c }
procedure TDummyForm.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
type PPointer0 = ^Pointer;
begin
  if TControl(PPointer0(@MAP.EndingMusicStateView[4])^).Visible then
    SCHLUSS.TSchlussform(PPointer0(@MAP.EndingMusicStateView[4])^).FormKeyDown(Sender, Key, Shift)
  else
    BACKGROU.THintergrund(MAP.BackgroundFormPtr).FormKeyDown(Sender, Key, Shift);
end;
{ Synthetic CallersInit0 reachability fragment omitted:
  not executed at unit init. Recovered procedure bodies are kept;
  native startup is HOLIDAY.DPR module guard/CreateForm/Run.
  Dummy nil arguments must never run. }
{ ADDRESS: MAIN 0x00003d54 }
function Proc0_3D54(A0: Word; A1, A2: Integer): Word;
type
  TGridPointers0 = array[0..0] of MAP.PGrid22;
  PGridPointers0 = ^TGridPointers0;
begin
  if (A2 > 0) and (A2 < 250) and (A1 > 0) and (A1 < 250) then
    Proc0_3D54 := PGridPointers0(@MAP.PrimaryActorTileStateMap)^[A0]^[A2, A1]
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
    Proc0_3DC9 := StructureTileKindMap^[A0, A1]
  else Proc0_3DC9 := 255;
end;
{ ADDRESS: MAIN 0x00003e0d }
function Proc0_3E0D(A0, A1: Integer): Integer;
begin
  if (A0 > 0) and (A0 < 250) and (A1 > 0) and (A1 < 250) then
    Proc0_3E0D := TerrainBaseKindMap^[A0, A1]
  else Proc0_3E0D := 2;
end;
{ ADDRESS: MAIN 0x00003e51 }
function Proc0_3E51(A0, A1: Integer): Word;
begin
  if (A0 > 0) and (A0 < 250) and (A1 > 0) and (A1 < 250) then
    Proc0_3E51 := GFX.GetMaxCellHeight(A0, A1)
  else Proc0_3E51 := 0;
end;
{ ADDRESS: MAIN 0x00003e8d }
function Proc0_3E8D(A0, A1: Integer): Integer;
begin
  if (A0 > 0) and (A0 < 250) and (A1 > 0) and (A1 < 250) then
    Proc0_3E8D := TerrainSlopeKindMap^[A0, A1]
  else Proc0_3E8D := 16;
end;
{ ADDRESS: MAIN 0x00003ed1 }
function Proc0_3ED1(A0, A1: Integer): Integer;
begin
  if (A0 > 0) and (A0 < 250) and (A1 > 0) and (A1 < 250) then
    Proc0_3ED1 := TileVisualVariantMap^[A0, A1]
  else Proc0_3ED1 := 0;
end;
{ ADDRESS: MAIN 0x00003f15 }
function Proc0_3F15(A0, A1: Integer): Integer;
begin
  if (A0 > 0) and (A0 < 250) and (A1 > 0) and (A1 < 250) then
    Proc0_3F15 := TileOwnerIdMap^[A0, A1]
  else Proc0_3F15 := 0;
end;
end.
