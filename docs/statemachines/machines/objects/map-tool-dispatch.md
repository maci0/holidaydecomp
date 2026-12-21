# Map click tool dispatch (German build)

Generated from [`data/objects/map-tool-dispatch.json`](../../data/objects/map-tool-dispatch.json). Do not edit.

[Atlas](../../README.md) / [objects](README.md) / [Holiday Island](../app/holiday-island.md) / [Island objects and events](objects-overview.md)

ApplySelectedMapTool routes a click on the island map by MAP.ActiveMapToolMode: raise or lower terrain, demolish, place one of the build kinds, or send the selected sabotage to the hovered tile. Terrain edits charge the cost and show it as a floating number.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/map-tool-dispatch) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/map-tool-dispatch)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| dispatcher | 2 (Feature) | 4 | 13 | `MAP.ActiveMapToolMode` |

![Map click tool dispatch (German build)](../../svg/objects/map-tool-dispatch.svg)

```mermaid
stateDiagram-v2
    direction LR
    state "Waiting for a click" as s0
    state "Terrain edit" as s1
    state "Build check" as s2
    state "Edit outcome" as s3
    [*] --> s0
    s0 --> s1: click [mode == 6]
    s0 --> s1: click [mode == 7]
    s0 --> s0: click [mode == 8]
    s0 --> s2: click [(mode ≥ 9 && mode ≤ 15) || (mode ≥ 17 && mod…]
    s0 --> s0: click [mode == 21]
    s0 --> s0: click
    s1 --> s3
    s2 --> s0: [result == 0]
    s2 --> s0: [result == 1]
    s2 --> s0
    s3 --> s0: [result == 0]
    s3 --> s0: [result == 1]
    s3 --> s0
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Waiting for a click |  | initial | No map tool action is running. |  |
| Terrain edit |  | normal | Raise or lower a vertex under the cursor, adjusted for the map facing. |  |
| Build check |  | normal | ValidateTilePlacement tests the selected construction kind at the cursor cell. |  |
| Edit outcome |  | choice | Charge on success, or report why the edit failed. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Waiting for a click | click | `mode == 6` | Terrain edit | The raise tool lifts the vertex under the cursor. |  | `TryRaiseTerrainAtCursor` `MAP.RaiseTerrainVertexWithCost` | [`SABOTAGE.PAS:654`](../../../../src/main/SABOTAGE.PAS#L654) |
| 1 | Waiting for a click | click | `mode == 7` | Terrain edit | The lower tool sinks the vertex under the cursor. |  | `TryLowerTerrainAtCursor` `MAP.LowerTerrainVertexWithCost` | [`SABOTAGE.PAS:655`](../../../../src/main/SABOTAGE.PAS#L655) |
| 2 | Waiting for a click | click | `mode == 8` | Waiting for a click | Demolish whatever is at the cursor cell for company 1. |  | `DemolishAtCursor` `WORLDOBJ.DemolishTileOrBuilding` | [`SABOTAGE.PAS:656`](../../../../src/main/SABOTAGE.PAS#L656) |
| 3 | Waiting for a click | click | `(mode >= 9 && mode <= 15) \|\| (mode >= 17 && mode <= 20)` | Build check | Any build tool; all of them call TryConstructionAtCursor(1) with the selected kind. |  | `TryConstructionAtCursor` `GFX.ValidateTilePlacement` | [`SABOTAGE.PAS:657`](../../../../src/main/SABOTAGE.PAS#L657) |
| 4 | Waiting for a click | click | `mode == 21` | Waiting for a click | Sabotage tool: ask the sabotage logic to act on the hovered tile. |  | `RequestSelectedSabotageAtCursor` `SOUND.RequestSabotageAtTile` | [`SABOTAGE.PAS:669`](../../../../src/main/SABOTAGE.PAS#L669) |
| 5 | Waiting for a click | click |  | Waiting for a click | Mode 16 has an empty case arm; other modes have none. |  |  | [`SABOTAGE.PAS:664`](../../../../src/main/SABOTAGE.PAS#L664) |
| 6 | Terrain edit | automatic |  | Edit outcome | The edit result is evaluated. |  |  | [`SABOTAGE.PAS:502`](../../../../src/main/SABOTAGE.PAS#L502) |
| 7 | Build check | automatic | `result == 0` | Waiting for a click | Placement accepted: sound 31 and the construction is placed in category 11. |  | `WORLDOBJ.PlaceConstruction` | [`SABOTAGE.PAS:568`](../../../../src/main/SABOTAGE.PAS#L568) |
| 8 | Build check | automatic | `result == 1` | Waiting for a click | A building is in the way: its tile is reported. |  | `GFX.ShowTileStatusMessage` | [`SABOTAGE.PAS:571`](../../../../src/main/SABOTAGE.PAS#L571) |
| 9 | Build check | automatic |  | Waiting for a click | Other rejection: a status text is shown. |  | `GFX.ShowStatusMessage` | [`SABOTAGE.PAS:573`](../../../../src/main/SABOTAGE.PAS#L573) |
| 10 | Edit outcome | automatic | `result == 0` | Waiting for a click | Terrain changed: cost charged, booked and shown, sound 31. | `balance = balance - cost` | `WORLDOBJ.AdjustActorBalance` `GELDMENU.AddFinanceAccountValue` `ANIM.SpawnFloatingValueIndicator` | [`SABOTAGE.PAS:504`](../../../../src/main/SABOTAGE.PAS#L504) |
| 11 | Edit outcome | automatic | `result == 1` | Waiting for a click | A building blocks the vertex. |  | `GFX.ShowTileStatusMessage` | [`SABOTAGE.PAS:512`](../../../../src/main/SABOTAGE.PAS#L512) |
| 12 | Edit outcome | automatic |  | Waiting for a click | Other failure, shown as a status message. |  | `GFX.ShowStatusMessage` | [`SABOTAGE.PAS:514`](../../../../src/main/SABOTAGE.PAS#L514) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `click` | ApplySelectedMapTool | The player clicks the island map with a tool selected (SCHIRM.PAS:935). |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `mode` | input | int | 9 | 6 = raise terrain, 7 = lower terrain, 8 = demolish, 9 = build (9..15, 17..20), 16 = no action, 21 = sabotage target, 22 = default pointer, no action | MAP.ActiveMapToolMode at the click. |
| `result` | input | int | 0 | 0 = success, 1 = MAP.StatusBuildingInWay (symbolic), 2 = other status message | Status word from the terrain edit or ValidateTilePlacement: 0 success, StatusBuildingInWay names the blocking tile, anything else is a status text. |
| `cost` | input | int | 500 | 0.. | Cost returned by the terrain or placement check. |
| `balance` | output | int | 100000 |  | Company 1 cash after the click. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `ApplySelectedMapTool` | Object Pascal source |  | [`SABOTAGE.PAS`](../../../../src/main/SABOTAGE.PAS) |
| `TryRaiseTerrainAtCursor` | Object Pascal source |  | [`SABOTAGE.PAS`](../../../../src/main/SABOTAGE.PAS) |
| `TryLowerTerrainAtCursor` | Object Pascal source |  | [`SABOTAGE.PAS`](../../../../src/main/SABOTAGE.PAS) |
| `DemolishAtCursor` | Object Pascal source |  | [`SABOTAGE.PAS`](../../../../src/main/SABOTAGE.PAS) |
| `TryConstructionAtCursor` | Object Pascal source |  | [`SABOTAGE.PAS`](../../../../src/main/SABOTAGE.PAS) |
| `RequestSelectedSabotageAtCursor` | Object Pascal source |  | [`SABOTAGE.PAS`](../../../../src/main/SABOTAGE.PAS) |

## Notes

- German retail only ({$IFNDEF ENGLISH}, SABOTAGE.PAS:485). The English build dispatches through MAPTOOLS.ApplySelectedMapTool (SCHIRM.PAS:935), outside this slice.
- The actor is always 1, the human company, in every handler.
- The placement branch passes the cost into PlaceConstruction, which charges it (construction-placement); the simulator does not subtract it here.
- result values 1 and 2 are symbolic stand-ins; MAP.StatusBuildingInWay's numeric value is not used.
