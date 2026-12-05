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
procedure TryLowerTerrainAtCursor(Actor:Byte);
var Cost:LongInt;
Flag:Word;
P:TPoint;
begin
BAUMENU.ReadCursorMapCellAbovePointer(P);
case Byte(DATEN.MapFacing) of
 0: Flag := MAP.LowerTerrainVertexWithCost(P.X,P.Y,Actor,Cost);
 1: Flag := MAP.LowerTerrainVertexWithCost(P.X - 1,P.Y,Actor,Cost);
 2: Flag := MAP.LowerTerrainVertexWithCost(P.X - 1,P.Y - 1,Actor,Cost);
 3: Flag := MAP.LowerTerrainVertexWithCost(P.X,P.Y - 1,Actor,Cost);
end;
MAP.Slots^[0].Kind := 0;
if Flag = 0 then begin
 WORLDOBJ.AdjustActorBalance(-Cost,Actor);
 GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast,-Cost,@GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
 GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
 ANIM.SpawnFloatingValueIndicator(LongInt(P),Cost);

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(31);
end else if Flag = 1 then GFX.ShowTileStatusMessage(MAP.BlockedTileY,MAP.BlockedTileX)
else GFX.ShowStatusMessage(Flag);
end;
{$F+}

{$F-}
procedure TryRaiseTerrainAtCursor(Actor:Byte);
var Cost:LongInt;
Flag:Word;
P:TPoint;
begin
BAUMENU.ReadCursorMapCellAbovePointer(P);
case Byte(DATEN.MapFacing) of
 0: Flag := MAP.RaiseTerrainVertexWithCost(P.X,P.Y,Actor,Cost);
 1: Flag := MAP.RaiseTerrainVertexWithCost(P.X - 1,P.Y,Actor,Cost);
 2: Flag := MAP.RaiseTerrainVertexWithCost(P.X - 1,P.Y - 1,Actor,Cost);
 3: Flag := MAP.RaiseTerrainVertexWithCost(P.X,P.Y - 1,Actor,Cost);
end;
MAP.Slots^[0].Kind := 0;
if Flag = 0 then begin
 WORLDOBJ.AdjustActorBalance(-Cost,Actor);
 GELDMENU.AddFinanceAccountValue(FinanceAccountPeriodLast,-Cost,@GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
 GELDMENU.RefreshFinanceTotalsIfVisible(GELDMENU.PFinanceWindowStateView(MAP.FinanceMenuFormPtr)^);
 ANIM.SpawnFloatingValueIndicator(LongInt(P),Cost);

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(31);
end else if Flag = 1 then GFX.ShowTileStatusMessage(MAP.BlockedTileY,MAP.BlockedTileX)
else GFX.ShowStatusMessage(Flag);
end;
{$F+}

{$F-}
procedure DemolishAtCursor(Actor:Byte);
var P:TPackedMapPointArgument;
begin
BAUMENU.ReadCursorMapCell(P);
WORLDOBJ.DemolishTileOrBuilding(P.Value,Actor);
end;
{$F+}

{$F-}
procedure TryConstructionAtCursor(Actor:Byte);
var P:TPoint;
PlacementResult:Word;
Cost:LongInt;
SelectedConstructionKind:Byte absolute MAP.SelectedConstructionKindStorage;
begin
BAUMENU.ReadCursorMapCell(P);
PlacementResult := GFX.ValidateTilePlacement(P.X,P.Y,SelectedConstructionKind,Actor,Cost);
if PlacementResult = 0 then begin

{$IFDEF ENGLISH}
WAVEFX.PlaySoundEffect
{$ELSE}
SOUND.PlaySoundEffect
{$ENDIF}
(31);
 WORLDOBJ.PlaceConstruction(LongInt(P),SelectedConstructionKind,Actor,11,Cost);
end else if PlacementResult = 1 then GFX.ShowTileStatusMessage(MAP.BlockedTileY,MAP.BlockedTileX)
else GFX.ShowStatusMessage(PlacementResult);
end;
{$F+}

{$F-}
procedure TryConstructionForMapTool9;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
procedure TryConstructionForMapTool10;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
procedure TryConstructionForMapTool11;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
procedure TryConstructionForMapTool12;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
procedure TryConstructionForMapTool13;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
procedure TryConstructionForMapTool14;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
procedure TryConstructionForMapTool15;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
procedure TryConstructionForMapTool17;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
procedure TryConstructionForMapTool18;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
procedure TryConstructionForMapTool19;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
procedure TryConstructionForMapTool20;
begin
  TryConstructionAtCursor(1);
end;
{$F+}

{$F-}
procedure RequestSelectedSabotageAtCursor;
var A: TAuctionStateView absolute MAP.AuctionStateStorage;
begin
BAUMENU.UpdateHoveredMapTile;
SOUND.RequestSabotageAtTile(1,A.SelectedSabotageItem,MAP.HoveredTileY,MAP.HoveredTileX);
end;
{$F+}

procedure ApplySelectedMapTool;
begin
case MAP.ActiveMapToolMode of
 6: TryRaiseTerrainAtCursor(1);
 7: TryLowerTerrainAtCursor(1);
 8: DemolishAtCursor(1);
 9: TryConstructionForMapTool9;
 10: TryConstructionForMapTool10;
 11: TryConstructionForMapTool11;
 12: TryConstructionForMapTool12;
 13: TryConstructionForMapTool13;
 14: TryConstructionForMapTool14;
 15: TryConstructionForMapTool15;
 16: begin end;
 17: TryConstructionForMapTool17;
 18: TryConstructionForMapTool18;
 19: TryConstructionForMapTool19;
 20: TryConstructionForMapTool20;
 21: RequestSelectedSabotageAtCursor;
end;
end;

procedure WriteStateHook;
begin
end;

procedure ReadStateHook(var StateFile: file);
begin
end;
end.
