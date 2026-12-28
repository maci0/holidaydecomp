unit Dummy;
{ Pascal reconstruction of German code segment 0 (16333 bytes).
  Role: form TDummyForm (component count 1).
  Published members follow native RTTI and form streams.
  Ownership and language partitions: docs/source-layout.md. }
{$F+}
interface

uses MPlayer, Buttons, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, Dialogs;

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
    CloseBitmap: TBitmap;
  public
    procedure InitializeDummyCloseImage;
    procedure ReleaseDummyCloseImage;
  published
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  end;

implementation

{$IFDEF EXPANDED}
uses HELP, ABRECHNE, BACKGROU, DATEN, BAUMENU, SCHIRM, ENDE, AUKTION, WASNUN, PAUSE, SABOTAGE, GFX,
  INFOBOXU, DATMENU, KOMPASS, MONITOR, DARSTELL, START, LADEN, HIGHSCOR, SCHLUSS, GELDMENU,
  WORLDOBJ, UBERMENU, SOUND, BAUEN, MAP, UEMAP2;
{$ELSE}
uses BACKGROU, ABRECHNE, DATEN, BAUMENU, SCHIRM, ENDE, AUKTION, SABOTAGE, GFX, INFOBOXU, DATMENU,
  KOMPASS, MONITOR, DARSTELL, START, LADEN, HIGHSCOR, SCHLUSS, GELDMENU, WORLDOBJ, UBERMENU,
  WASNUN, PAUSE, HELP, SOUND, BAUEN, MAP, UEMAP2;
{$ENDIF}

{ ADDRESS: ENGLISH 0x000039ca }
{ ADDRESS: ERWEITERT 0x000039ca }
{ ADDRESS: MAIN 0x00003c01 }
procedure TDummyForm.InitializeDummyCloseImage;
begin
  CloseBitmap := TBitmap.Create;
  CloseBitmap.LoadFromFile(MAP.BitmapDirectory + 'close.bmp');
  with Bild do
  begin
    Height := 16;
    Width := 16;
    Top := 0;
    Left := 0;
    Canvas.Draw(0, 0, CloseBitmap);
  end;
  Height := 0;
  Width := 16;
  Top := 0;
  Left := 0;
  Show;
end;

{ ADDRESS: ENGLISH 0x00003ab5 }
{ ADDRESS: ERWEITERT 0x00003ab5 }
{ ADDRESS: MAIN 0x00003cec }
procedure TDummyForm.ReleaseDummyCloseImage;
begin
  CloseBitmap.Free;
  Hide;
end;

{ ADDRESS: ENGLISH 0x00003ad5 }
{ ADDRESS: ERWEITERT 0x00003ad5 }
{ ADDRESS: MAIN 0x00003d0c }
procedure TDummyForm.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if TControl(MAP.EndingFormPtr).Visible then
    SCHLUSS.TSchlussform(MAP.EndingFormPtr).FormKeyDown(Sender, Key, Shift)
  else
    BACKGROU.THintergrund(MAP.BackgroundFormPtr).FormKeyDown(Sender, Key, Shift);
end;

{ ADDRESS: ENGLISH 0x00003b1d }
{ ADDRESS: ERWEITERT 0x00003b1d }
{ ADDRESS: MAIN 0x00003d54 }
function ReadBoundedActorTileState(LayerIndex: Word; TileY, TileX: Integer): Word;
type
  TActorTileStateLayers = array[0..1] of MAP.PTileByteGrid;
  PActorTileStateLayers = ^TActorTileStateLayers;
begin
  if (TileX > 0) and (TileX < MAP.LastMapTileIndex) and (TileY > 0) and (TileY < MAP.LastMapTileIndex) then
    ReadBoundedActorTileState := PActorTileStateLayers(@MAP.PrimaryActorTileStateMap)^[LayerIndex]^[TileX, TileY]
  else
    ReadBoundedActorTileState := 0;
end;

{ ADDRESS: ENGLISH 0x00003b67 }
{ ADDRESS: ERWEITERT 0x00003b67 }
{ ADDRESS: MAIN 0x00003d9e }
function RandomRollBelowThreshold(Threshold: LongInt): Boolean;
const
  RollRange = 65000;
var
  UnusedFrameBytes: array[0..7] of Byte;
begin
  RandomRollBelowThreshold := LongInt(Random(RollRange) + 1) < Threshold;
end;

{ ADDRESS: ENGLISH 0x00003b92 }
{ ADDRESS: ERWEITERT 0x00003b92 }
{ ADDRESS: MAIN 0x00003dc9 }
function ReadBoundedStructureTileKind(TileX, TileY: Integer): Integer;
begin
  if (TileX > 0) and (TileX < MAP.LastMapTileIndex) and (TileY > 0) and (TileY < MAP.LastMapTileIndex) then
    ReadBoundedStructureTileKind := StructureTileKindMap^[TileX, TileY]
  else
    ReadBoundedStructureTileKind := EmptyStructureTileKind;
end;

{ ADDRESS: ENGLISH 0x00003bd6 }
{ ADDRESS: ERWEITERT 0x00003bd6 }
{ ADDRESS: MAIN 0x00003e0d }
function ReadBoundedTerrainBaseKind(TileX, TileY: Integer): Integer;
begin
  if (TileX > 0) and (TileX < MAP.LastMapTileIndex) and (TileY > 0) and (TileY < MAP.LastMapTileIndex) then
    ReadBoundedTerrainBaseKind := TerrainBaseKindMap^[TileX, TileY]
  else
    ReadBoundedTerrainBaseKind := WaterTerrainKind;
end;

{ ADDRESS: ENGLISH 0x00003c1a }
{ ADDRESS: ERWEITERT 0x00003c1a }
{ ADDRESS: MAIN 0x00003e51 }
function ReadBoundedMaxCellHeight(TileX, TileY: Integer): Word;
begin
  if (TileX > 0) and (TileX < MAP.LastMapTileIndex) and (TileY > 0) and (TileY < MAP.LastMapTileIndex) then
    ReadBoundedMaxCellHeight := GFX.GetMaxCellHeight(TileX, TileY)
  else
    ReadBoundedMaxCellHeight := 0;
end;

{ ADDRESS: ENGLISH 0x00003c56 }
{ ADDRESS: ERWEITERT 0x00003c56 }
{ ADDRESS: MAIN 0x00003e8d }
function ReadBoundedTerrainSlopeKind(TileX, TileY: Integer): Integer;
begin
  if (TileX > 0) and (TileX < MAP.LastMapTileIndex) and (TileY > 0) and (TileY < MAP.LastMapTileIndex) then
    ReadBoundedTerrainSlopeKind := TerrainSlopeKindMap^[TileX, TileY]
  else
    ReadBoundedTerrainSlopeKind := FlatTerrainSlopeKind;
end;

{ ADDRESS: ENGLISH 0x00003c9a }
{ ADDRESS: ERWEITERT 0x00003c9a }
{ ADDRESS: MAIN 0x00003ed1 }
function ReadBoundedTileVisualVariant(TileX, TileY: Integer): Integer;
begin
  if (TileX > 0) and (TileX < MAP.LastMapTileIndex) and (TileY > 0) and (TileY < MAP.LastMapTileIndex) then
    ReadBoundedTileVisualVariant := TileVisualVariantMap^[TileX, TileY]
  else
    ReadBoundedTileVisualVariant := 0;
end;

{ ADDRESS: ENGLISH 0x00003cde }
{ ADDRESS: ERWEITERT 0x00003cde }
{ ADDRESS: MAIN 0x00003f15 }
function ReadBoundedTileOwnerId(TileX, TileY: Integer): Integer;
begin
  if (TileX > 0) and (TileX < MAP.LastMapTileIndex) and (TileY > 0) and (TileY < MAP.LastMapTileIndex) then
    ReadBoundedTileOwnerId := TileOwnerIdMap^[TileX, TileY]
  else
    ReadBoundedTileOwnerId := 0;
end;
end.
