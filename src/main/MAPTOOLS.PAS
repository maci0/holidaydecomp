unit MAPTOOLS;
{$F+}
interface
procedure ApplySelectedMapTool;
procedure WriteMapToolsStateHook(var StateFile: file);
procedure ReadMapToolsStateHook(var StateFile: file);

implementation
uses WinTypes, ExtCtrls, Graphics, Controls, Forms, Classes, SysUtils, WinProcs,
  {$IFDEF EXPANDED}SESSION, {$ENDIF}DATEN, BAUMENU, MAPCURS, SCHIRM, ENDE, AUKTION, SABOTAGE, GFX, INFOBOXU,
  KOMPASS, MONITOR, LADEN, {$IFDEF EXPANDED}WAVEFX, {$ENDIF}GELDMENU, WORLDOBJ, ANIM, SOUND,
  {$IFNDEF EXPANDED}WAVEFX, {$ENDIF}BAUEN, MAP, UIBASE;

{$F-}
{ ADDRESS: ENGLISH 0x00033bbb }
{ ADDRESS: ERWEITERT 0x00033bbb }
{ ADDRESS: MAIN 0x00053a68 }
procedure TryLowerTerrainAtCursor(Actor: Byte);
var
  Cost: LongInt;
  EditResult: Word;
  CursorCell: GFX.TSignedMapPoint;
begin
  MAPCURS.ReadCursorMapCellAbovePointer(CursorCell);
  case Byte(DATEN.MapFacing) of
    0: EditResult := MAP.LowerTerrainVertexWithCost(CursorCell.X, CursorCell.Y, Actor, Cost);
    1: EditResult := MAP.LowerTerrainVertexWithCost(CursorCell.X - 1, CursorCell.Y, Actor, Cost);
    2: EditResult := MAP.LowerTerrainVertexWithCost(CursorCell.X - 1, CursorCell.Y - 1, Actor, Cost);
    3: EditResult := MAP.LowerTerrainVertexWithCost(CursorCell.X, CursorCell.Y - 1, Actor, Cost);
  end;
  MAP.Slots^[0].Kind := MAP.EmptyActorKind;
  if EditResult = MAP.StatusSuccess then
  begin
    WORLDOBJ.AdjustActorBalance(-Cost, Actor);
    GELDMENU.TGeldmenuform(MAP.FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountPeriodLast, -Cost);
    GELDMENU.TGeldmenuform(MAP.FinanceMenuFormPtr).RefreshFinanceTotalsIfVisible;
    ANIM.SpawnFloatingValueIndicator(LongInt(CursorCell), Cost);
    PlaySoundEffect(SoundKlong);
  end
  else if EditResult = MAP.StatusBuildingInWay then
    GFX.ShowTileStatusMessage(MAP.BlockedTileY, MAP.BlockedTileX)
  else
    GFX.ShowStatusMessage(EditResult);
end;

{ ADDRESS: ENGLISH 0x00033ccf }
{ ADDRESS: ERWEITERT 0x00033ccf }
{ ADDRESS: MAIN 0x00053b7c }
procedure TryRaiseTerrainAtCursor(Actor: Byte);
var
  Cost: LongInt;
  EditResult: Word;
  CursorCell: GFX.TSignedMapPoint;
begin
  MAPCURS.ReadCursorMapCellAbovePointer(CursorCell);
  case Byte(DATEN.MapFacing) of
    0: EditResult := MAP.RaiseTerrainVertexWithCost(CursorCell.X, CursorCell.Y, Actor, Cost);
    1: EditResult := MAP.RaiseTerrainVertexWithCost(CursorCell.X - 1, CursorCell.Y, Actor, Cost);
    2: EditResult := MAP.RaiseTerrainVertexWithCost(CursorCell.X - 1, CursorCell.Y - 1, Actor, Cost);
    3: EditResult := MAP.RaiseTerrainVertexWithCost(CursorCell.X, CursorCell.Y - 1, Actor, Cost);
  end;
  MAP.Slots^[0].Kind := MAP.EmptyActorKind;
  if EditResult = MAP.StatusSuccess then
  begin
    WORLDOBJ.AdjustActorBalance(-Cost, Actor);
    GELDMENU.TGeldmenuform(MAP.FinanceMenuFormPtr).AddFinanceAccountValue(FinanceAccountPeriodLast, -Cost);
    GELDMENU.TGeldmenuform(MAP.FinanceMenuFormPtr).RefreshFinanceTotalsIfVisible;
    ANIM.SpawnFloatingValueIndicator(LongInt(CursorCell), Cost);
    PlaySoundEffect(SoundKlong);
  end
  else if EditResult = MAP.StatusBuildingInWay then
    GFX.ShowTileStatusMessage(MAP.BlockedTileY, MAP.BlockedTileX)
  else
    GFX.ShowStatusMessage(EditResult);
end;

{ ADDRESS: ENGLISH 0x00033de3 }
{ ADDRESS: ERWEITERT 0x00033de3 }
{ ADDRESS: MAIN 0x00053c90 }
procedure DemolishAtCursor(Actor: Byte);
var
  CursorCell: GFX.TSignedMapPoint;
begin
  MAPCURS.ReadCursorMapCell(CursorCell);
  WORLDOBJ.DemolishTileOrBuilding(LongInt(CursorCell), Actor);
end;

{ ADDRESS: ENGLISH 0x00033e04 }
{ ADDRESS: ERWEITERT 0x00033e04 }
{ ADDRESS: MAIN 0x00053cb1 }
procedure TryConstructionAtCursor(Actor: Byte);
var
  CursorCell: GFX.TSignedMapPoint;
  PlacementResult: Word;
  Cost: LongInt;
begin
  MAPCURS.ReadCursorMapCell(CursorCell);
  PlacementResult :=
    GFX.ValidateTilePlacement(CursorCell.X, CursorCell.Y, MAP.SelectedConstructionKindByte, Actor, Cost);
  if PlacementResult = MAP.StatusSuccess then
  begin
    PlaySoundEffect(SoundKlong);
    WORLDOBJ.PlaceConstruction(LongInt(CursorCell), MAP.SelectedConstructionKindByte, Actor,
      WORLDOBJ.DirectConstructionCategory, Cost);
  end
  else if PlacementResult = MAP.StatusBuildingInWay then
    GFX.ShowTileStatusMessage(MAP.BlockedTileY, MAP.BlockedTileX)
  else
    GFX.ShowStatusMessage(PlacementResult);
end;

{ ADDRESS: ENGLISH 0x00033e78 }
{ ADDRESS: ERWEITERT 0x00033e78 }
{ ADDRESS: MAIN 0x00053d25 }
procedure TryConstructionForMapTool9;
begin
  TryConstructionAtCursor(ActiveCompany);
end;

{ ADDRESS: ENGLISH 0x00033e82 }
{ ADDRESS: ERWEITERT 0x00033e82 }
{ ADDRESS: MAIN 0x00053d2f }
procedure TryConstructionForMapTool10;
begin
  TryConstructionAtCursor(ActiveCompany);
end;

{ ADDRESS: ENGLISH 0x00033e8c }
{ ADDRESS: ERWEITERT 0x00033e8c }
{ ADDRESS: MAIN 0x00053d39 }
procedure TryConstructionForMapTool11;
begin
  TryConstructionAtCursor(ActiveCompany);
end;

{ ADDRESS: ENGLISH 0x00033e96 }
{ ADDRESS: ERWEITERT 0x00033e96 }
{ ADDRESS: MAIN 0x00053d43 }
procedure TryConstructionForMapTool12;
begin
  TryConstructionAtCursor(ActiveCompany);
end;

{ ADDRESS: ENGLISH 0x00033ea0 }
{ ADDRESS: ERWEITERT 0x00033ea0 }
{ ADDRESS: MAIN 0x00053d4d }
procedure TryConstructionForMapTool13;
begin
  TryConstructionAtCursor(ActiveCompany);
end;

{ ADDRESS: ENGLISH 0x00033eaa }
{ ADDRESS: ERWEITERT 0x00033eaa }
{ ADDRESS: MAIN 0x00053d57 }
procedure TryConstructionForMapTool14;
begin
  TryConstructionAtCursor(ActiveCompany);
end;

{ ADDRESS: ENGLISH 0x00033eb4 }
{ ADDRESS: ERWEITERT 0x00033eb4 }
{ ADDRESS: MAIN 0x00053d61 }
procedure TryConstructionForMapTool15;
begin
  TryConstructionAtCursor(ActiveCompany);
end;

{ ADDRESS: ENGLISH 0x00033ebe }
{ ADDRESS: ERWEITERT 0x00033ebe }
{ ADDRESS: MAIN 0x00053d6b }
procedure TryConstructionForMapTool17;
begin
  TryConstructionAtCursor(ActiveCompany);
end;

{ ADDRESS: ENGLISH 0x00033ec8 }
{ ADDRESS: ERWEITERT 0x00033ec8 }
{ ADDRESS: MAIN 0x00053d75 }
procedure TryAirportConstructionAtCursor;
begin
  TryConstructionAtCursor(ActiveCompany);
end;

{ ADDRESS: ENGLISH 0x00033ed2 }
{ ADDRESS: ERWEITERT 0x00033ed2 }
{ ADDRESS: MAIN 0x00053d7f }
procedure TryHarborConstructionAtCursor;
begin
  TryConstructionAtCursor(ActiveCompany);
end;

{ ADDRESS: ENGLISH 0x00033edc }
{ ADDRESS: ERWEITERT 0x00033edc }
{ ADDRESS: MAIN 0x00053d89 }
procedure TryUtilityConstructionAtCursor;
begin
  TryConstructionAtCursor(ActiveCompany);
end;

{ ADDRESS: ENGLISH 0x00033ee6 }
{ ADDRESS: ERWEITERT 0x00033ee6 }
{ ADDRESS: MAIN 0x00053d93 }
procedure RequestSelectedSabotageAtCursor;
begin
  MAPCURS.UpdateHoveredMapTile;
  SOUND.RequestSabotageAtTile(ActiveCompany, MAP.AuctionDecisions.SelectedSabotageItem,
    MAP.HoveredTileY, MAP.HoveredTileX);
end;
{$F+}

{ ADDRESS: ENGLISH 0x00033f23 }
{ ADDRESS: ERWEITERT 0x00033f23 }
{ ADDRESS: MAIN 0x00053dd0 }
procedure ApplySelectedMapTool;
begin
  case MAP.ActiveMapToolMode of
    MapToolRaiseTerrain: TryRaiseTerrainAtCursor(ActiveCompany);
    MapToolLowerTerrain: TryLowerTerrainAtCursor(ActiveCompany);
    MapToolDemolish: DemolishAtCursor(ActiveCompany);
    MapToolFirstBuild: TryConstructionForMapTool9;
    10: TryConstructionForMapTool10;
    11: TryConstructionForMapTool11;
    12: TryConstructionForMapTool12;
    13: TryConstructionForMapTool13;
    14: TryConstructionForMapTool14;
    15: TryConstructionForMapTool15;
    MapToolConstructionLine: ;
    17: TryConstructionForMapTool17;
    MapToolAirport: TryAirportConstructionAtCursor;
    MapToolHarbor: TryHarborConstructionAtCursor;
    MapToolUtility: TryUtilityConstructionAtCursor;
    MapToolSabotage: RequestSelectedSabotageAtCursor;
  end;
end;

{ ADDRESS: ENGLISH 0x00033f8d }
{ ADDRESS: ERWEITERT 0x00033f8d }
{ ADDRESS: MAIN 0x00053e3a }
procedure WriteMapToolsStateHook(var StateFile: file);
begin
end;

{ ADDRESS: ENGLISH 0x00033f94 }
{ ADDRESS: ERWEITERT 0x00033f94 }
{ ADDRESS: MAIN 0x00053e41 }
procedure ReadMapToolsStateHook(var StateFile: file);
begin
end;
end.
