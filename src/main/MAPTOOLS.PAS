unit MAPTOOLS;
{$F+}
interface
procedure ApplySelectedMapTool;
procedure WriteStateHook(var StateFile: file);
procedure ReadStateHook(var StateFile: file);

implementation
{$IFDEF ENGLISH}
uses WINTYPES, EXTCTRLS, GRAPHICS, CONTROLS, FORMS, CLASSES, SYSUTILS, WINPROCS, SESSION, DATEN,
  BAUMENU, SCHIRM, ENDE, AUKTION, SABOTAGE, GFX, INFOBOXU, KOMPASS, MONITOR, LADEN, WAVEFX,
  GELDMENU, WORLDOBJ, ANIM, SOUND, BAUEN, MAP;
{$ELSE}
uses SABOTAGE, WinTypes, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, AUKTION, WinProcs,
  SESSION, DATEN, BAUMENU, SCHIRM, ENDE, GFX, INFOBOXU, KOMPASS, MONITOR, LADEN, GELDMENU,
  WORLDOBJ, ANIM, SOUND, BAUEN, MAP;
{$ENDIF}

{$F-}
procedure TryLowerTerrainAtCursor(Actor: Byte);
var
  Cost: LongInt;
  EditResult: Word;
  CursorCell: GFX.TSignedMapPoint;
begin
  BAUMENU.ReadCursorMapCellAbovePointer(CursorCell);
  case Byte(DATEN.MapFacing) of
    0: EditResult := MAP.LowerTerrainVertexWithCost(CursorCell.X, CursorCell.Y, Actor, Cost);
    1: EditResult := MAP.LowerTerrainVertexWithCost(CursorCell.X - 1, CursorCell.Y, Actor, Cost);
    2: EditResult := MAP.LowerTerrainVertexWithCost(CursorCell.X - 1, CursorCell.Y - 1, Actor, Cost);
    3: EditResult := MAP.LowerTerrainVertexWithCost(CursorCell.X, CursorCell.Y - 1, Actor, Cost);
  end;
  MAP.Slots^[0].Kind := 0;
  if EditResult = 0 then
  begin
    WORLDOBJ.AdjustActorBalance(-Cost, Actor);
    GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast, -Cost,
      @GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
    GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
    ANIM.SpawnFloatingValueIndicator(LongInt(CursorCell), Cost);
    PlaySoundEffect(SoundKlong);
  end
  else if EditResult = MAP.StatusBuildingInWay then
    GFX.ShowTileStatusMessage(MAP.BlockedTileY, MAP.BlockedTileX)
  else
    GFX.ShowStatusMessage(EditResult);
end;

procedure TryRaiseTerrainAtCursor(Actor: Byte);
var
  Cost: LongInt;
  EditResult: Word;
  CursorCell: GFX.TSignedMapPoint;
begin
  BAUMENU.ReadCursorMapCellAbovePointer(CursorCell);
  case Byte(DATEN.MapFacing) of
    0: EditResult := MAP.RaiseTerrainVertexWithCost(CursorCell.X, CursorCell.Y, Actor, Cost);
    1: EditResult := MAP.RaiseTerrainVertexWithCost(CursorCell.X - 1, CursorCell.Y, Actor, Cost);
    2: EditResult := MAP.RaiseTerrainVertexWithCost(CursorCell.X - 1, CursorCell.Y - 1, Actor, Cost);
    3: EditResult := MAP.RaiseTerrainVertexWithCost(CursorCell.X, CursorCell.Y - 1, Actor, Cost);
  end;
  MAP.Slots^[0].Kind := 0;
  if EditResult = 0 then
  begin
    WORLDOBJ.AdjustActorBalance(-Cost, Actor);
    GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast, -Cost,
      @GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
    GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
    ANIM.SpawnFloatingValueIndicator(LongInt(CursorCell), Cost);
    PlaySoundEffect(SoundKlong);
  end
  else if EditResult = MAP.StatusBuildingInWay then
    GFX.ShowTileStatusMessage(MAP.BlockedTileY, MAP.BlockedTileX)
  else
    GFX.ShowStatusMessage(EditResult);
end;

procedure DemolishAtCursor(Actor: Byte);
var
  CursorCell: TPackedMapPointArgument;
begin
  BAUMENU.ReadCursorMapCell(CursorCell);
  WORLDOBJ.DemolishTileOrBuilding(CursorCell.Value, Actor);
end;

procedure TryConstructionAtCursor(Actor: Byte);
var
  CursorCell: GFX.TSignedMapPoint;
  PlacementResult: Word;
  Cost: LongInt;
begin
  BAUMENU.ReadCursorMapCell(CursorCell);
  PlacementResult := GFX.ValidateTilePlacement(CursorCell.X, CursorCell.Y, MAP.SelectedConstructionKindByte, Actor, Cost);
  if PlacementResult = 0 then
  begin
    PlaySoundEffect(SoundKlong);
    WORLDOBJ.PlaceConstruction(LongInt(CursorCell), MAP.SelectedConstructionKindByte, Actor, 11, Cost);
  end
  else if PlacementResult = MAP.StatusBuildingInWay then
    GFX.ShowTileStatusMessage(MAP.BlockedTileY, MAP.BlockedTileX)
  else
    GFX.ShowStatusMessage(PlacementResult);
end;

procedure TryConstructionForMapTool9;
begin
  TryConstructionAtCursor(ActiveCompany);
end;

procedure TryConstructionForMapTool10;
begin
  TryConstructionAtCursor(ActiveCompany);
end;

procedure TryConstructionForMapTool11;
begin
  TryConstructionAtCursor(ActiveCompany);
end;

procedure TryConstructionForMapTool12;
begin
  TryConstructionAtCursor(ActiveCompany);
end;

procedure TryConstructionForMapTool13;
begin
  TryConstructionAtCursor(ActiveCompany);
end;

procedure TryConstructionForMapTool14;
begin
  TryConstructionAtCursor(ActiveCompany);
end;

procedure TryConstructionForMapTool15;
begin
  TryConstructionAtCursor(ActiveCompany);
end;

procedure TryConstructionForMapTool17;
begin
  TryConstructionAtCursor(ActiveCompany);
end;

procedure TryConstructionForMapTool18;
begin
  TryConstructionAtCursor(ActiveCompany);
end;

procedure TryConstructionForMapTool19;
begin
  TryConstructionAtCursor(ActiveCompany);
end;

procedure TryConstructionForMapTool20;
begin
  TryConstructionAtCursor(ActiveCompany);
end;

procedure RequestSelectedSabotageAtCursor;
var
  SelectionState: TAuctionStateView absolute MAP.AuctionStateStorage;
begin
  BAUMENU.UpdateHoveredMapTile;
  SOUND.RequestSabotageAtTile(ActiveCompany, SelectionState.SelectedSabotageItem, MAP.HoveredTileY, MAP.HoveredTileX);
end;
{$F+}

procedure ApplySelectedMapTool;
begin
  case MAP.ActiveMapToolMode of
    MapToolRaiseTerrain: TryRaiseTerrainAtCursor(ActiveCompany);
    MapToolLowerTerrain: TryLowerTerrainAtCursor(ActiveCompany);
    MapToolDemolish: DemolishAtCursor(ActiveCompany);
    9: TryConstructionForMapTool9;
    10: TryConstructionForMapTool10;
    11: TryConstructionForMapTool11;
    12: TryConstructionForMapTool12;
    13: TryConstructionForMapTool13;
    14: TryConstructionForMapTool14;
    15: TryConstructionForMapTool15;
    MapToolConstructionLine: ;
    17: TryConstructionForMapTool17;
    18: TryConstructionForMapTool18;
    19: TryConstructionForMapTool19;
    20: TryConstructionForMapTool20;
    MapToolSabotage: RequestSelectedSabotageAtCursor;
  end;
end;

procedure WriteStateHook(var StateFile: file);
begin
end;

procedure ReadStateHook(var StateFile: file);
begin
end;
end.
