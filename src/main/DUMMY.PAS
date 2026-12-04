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



procedure InitializeDummyCloseImage(var FormStorage);
procedure ReleaseDummyCloseImage(var FormStorage);
function ReadBoundedActorTileState(LayerIndex: Word; TileY, TileX: Integer): Word;
function RandomRollBelowThreshold(Threshold: LongInt): Boolean;
function ReadBoundedStructureTileKind(TileX, TileY: Integer): Integer;
function ReadBoundedTerrainBaseKind(TileX, TileY: Integer): Integer;
function ReadBoundedMaxCellHeight(TileX, TileY: Integer): Word;
function ReadBoundedTerrainSlopeKind(TileX, TileY: Integer): Integer;
function ReadBoundedTileVisualVariant(TileX, TileY: Integer): Integer;
function ReadBoundedTileOwnerId(TileX, TileY: Integer): Integer;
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

{$IFDEF ENGLISH}
uses HELP, ABRECHNE, BACKGROU, DATEN, BAUMENU, SCHIRM, ENDE, AUKTION, WASNUN, PAUSE, SABOTAGE, GFX,
  INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL, START, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, SEG15,
  UBERMENU, SOUND, BAUEN, MAP, UEMAP2;
{$ELSE}
uses BACKGROU, ABRECHNE, DATEN, BAUMENU, SCHIRM, ENDE, AUKTION, SABOTAGE, GFX, INFOBOXU, DATMENU,
  KOMPASS, MONITOR, DARSTELL, START, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, SEG15, UBERMENU, WASNUN,
  PAUSE, HELP, SOUND, BAUEN, MAP, UEMAP2;
{$ENDIF}


{ ADDRESS: MAIN 0x00003c01 }
procedure InitializeDummyCloseImage(var FormStorage);
type
  PCloseImageSetupView = ^TCloseImageSetupView;
  TCloseImageSetupView = packed record
    Pad: array[0..$17B] of Byte;   { 0x00 .. 0x17b }
    Image: Pointer;                   { 0x17c .. 0x17f }
    CloseBitmap: TBitmap;                  { 0x180 .. 0x183 }
  end;
type PClosePath0 = ^string;
begin
  PCloseImageSetupView(@FormStorage)^.CloseBitmap := TBitmap.Create;
  PCloseImageSetupView(@FormStorage)^.CloseBitmap.LoadFromFile(MAP.BitmapDirectory + 'close.bmp');
  with TImage(PCloseImageSetupView(@FormStorage)^.Image) do begin
    Height := 16;
    Width := 16;
    Top := 0;
    Left := 0;
    Canvas.Draw(0, 0, PCloseImageSetupView(@FormStorage)^.CloseBitmap);
  end;
  TForm(@FormStorage).Height := 0;
  TForm(@FormStorage).Width := 16;
  TForm(@FormStorage).Top := 0;
  TForm(@FormStorage).Left := 0;
  TForm(@FormStorage).Show;
end;
{ ADDRESS: MAIN 0x00003cec }
procedure ReleaseDummyCloseImage(var FormStorage);
type
  TCloseBitmapReleaseView = packed record
    Pad: array[0..$17F] of Byte;
    CloseBitmap: TObject;
  end;
  PCloseBitmapReleaseView = ^TCloseBitmapReleaseView;
begin
  PCloseBitmapReleaseView(@FormStorage)^.CloseBitmap.Free;
  TForm(@FormStorage).Hide;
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
{ ADDRESS: MAIN 0x00003d54 }
function ReadBoundedActorTileState(LayerIndex: Word; TileY, TileX: Integer): Word;
const
  MapEdgeIndex = 250;
type
  TActorTileStateLayers = array[0..0] of MAP.PGrid22;
  PActorTileStateLayers = ^TActorTileStateLayers;
begin
  if (TileX > 0) and (TileX < MapEdgeIndex) and (TileY > 0) and (TileY < MapEdgeIndex) then
    ReadBoundedActorTileState := PActorTileStateLayers(@MAP.PrimaryActorTileStateMap)^[LayerIndex]^[TileX, TileY]
  else ReadBoundedActorTileState := 0;
end;
{ ADDRESS: MAIN 0x00003d9e }
function RandomRollBelowThreshold(Threshold: LongInt): Boolean;
const
  RollRange = 65000;
var
  UnusedStackBytes: array[0..7] of Byte;
begin
  RandomRollBelowThreshold := LongInt(Random(RollRange) + 1) < Threshold;
end;
{ ADDRESS: MAIN 0x00003dc9 }
function ReadBoundedStructureTileKind(TileX, TileY: Integer): Integer;
const
  MapEdgeIndex = 250;
begin
  if (TileX > 0) and (TileX < MapEdgeIndex) and (TileY > 0) and (TileY < MapEdgeIndex) then
    ReadBoundedStructureTileKind := StructureTileKindMap^[TileX, TileY]
  else ReadBoundedStructureTileKind := 255;
end;
{ ADDRESS: MAIN 0x00003e0d }
function ReadBoundedTerrainBaseKind(TileX, TileY: Integer): Integer;
const
  MapEdgeIndex = 250;
begin
  if (TileX > 0) and (TileX < MapEdgeIndex) and (TileY > 0) and (TileY < MapEdgeIndex) then
    ReadBoundedTerrainBaseKind := TerrainBaseKindMap^[TileX, TileY]
  else ReadBoundedTerrainBaseKind := 2;
end;
{ ADDRESS: MAIN 0x00003e51 }
function ReadBoundedMaxCellHeight(TileX, TileY: Integer): Word;
const
  MapEdgeIndex = 250;
begin
  if (TileX > 0) and (TileX < MapEdgeIndex) and (TileY > 0) and (TileY < MapEdgeIndex) then
    ReadBoundedMaxCellHeight := GFX.GetMaxCellHeight(TileX, TileY)
  else ReadBoundedMaxCellHeight := 0;
end;
{ ADDRESS: MAIN 0x00003e8d }
function ReadBoundedTerrainSlopeKind(TileX, TileY: Integer): Integer;
const
  MapEdgeIndex = 250;
begin
  if (TileX > 0) and (TileX < MapEdgeIndex) and (TileY > 0) and (TileY < MapEdgeIndex) then
    ReadBoundedTerrainSlopeKind := TerrainSlopeKindMap^[TileX, TileY]
  else ReadBoundedTerrainSlopeKind := 16;
end;
{ ADDRESS: MAIN 0x00003ed1 }
function ReadBoundedTileVisualVariant(TileX, TileY: Integer): Integer;
const
  MapEdgeIndex = 250;
begin
  if (TileX > 0) and (TileX < MapEdgeIndex) and (TileY > 0) and (TileY < MapEdgeIndex) then
    ReadBoundedTileVisualVariant := TileVisualVariantMap^[TileX, TileY]
  else ReadBoundedTileVisualVariant := 0;
end;
{ ADDRESS: MAIN 0x00003f15 }
function ReadBoundedTileOwnerId(TileX, TileY: Integer): Integer;
const
  MapEdgeIndex = 250;
begin
  if (TileX > 0) and (TileX < MapEdgeIndex) and (TileY > 0) and (TileY < MapEdgeIndex) then
    ReadBoundedTileOwnerId := TileOwnerIdMap^[TileX, TileY]
  else ReadBoundedTileOwnerId := 0;
end;
end.
