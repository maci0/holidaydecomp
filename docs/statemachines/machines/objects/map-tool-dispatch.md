# Map click tool dispatch

Generated from [`data/objects/map-tool-dispatch.json`](../../data/objects/map-tool-dispatch.json). Do not edit.

[Atlas](../../README.md) / [objects](README.md) / [Holiday Island](../app/holiday-island.md) / [Island objects and events](objects-overview.md)

ApplySelectedMapTool routes a click on the island map by MAP.ActiveMapToolMode: raise or lower terrain, demolish, place one of the build kinds, or send the selected sabotage to the hovered tile. Terrain edits charge the cost and show it as a floating number.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/map-tool-dispatch) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/map-tool-dispatch)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| dispatcher | 2 (Feature) | 4 | 13 | `MAP.ActiveMapToolMode` |

![Map click tool dispatch](../../svg/objects/map-tool-dispatch.svg)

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
| 0 | Waiting for a click | click | `mode == 6` | Terrain edit | The raise tool lifts the vertex under the cursor. |  | `TryRaiseTerrainAtCursor` `MAP.RaiseTerrainVertexWithCost` | [`MAPTOOLS.PAS:219`](../../../../src/main/MAPTOOLS.PAS#L219) |
| 1 | Waiting for a click | click | `mode == 7` | Terrain edit | The lower tool sinks the vertex under the cursor. |  | `TryLowerTerrainAtCursor` `MAP.LowerTerrainVertexWithCost` | [`MAPTOOLS.PAS:220`](../../../../src/main/MAPTOOLS.PAS#L220) |
| 2 | Waiting for a click | click | `mode == 8` | Waiting for a click | Demolish whatever is at the cursor cell for company 1. |  | `DemolishAtCursor` `WORLDOBJ.DemolishTileOrBuilding` | [`MAPTOOLS.PAS:221`](../../../../src/main/MAPTOOLS.PAS#L221) |
| 3 | Waiting for a click | click | `(mode >= 9 && mode <= 15) \|\| (mode >= 17 && mode <= 20)` | Build check | Any build tool; all of them call TryConstructionAtCursor(1) with the selected kind. |  | `TryConstructionAtCursor` `GFX.ValidateTilePlacement` | [`MAPTOOLS.PAS:222`](../../../../src/main/MAPTOOLS.PAS#L222) |
| 4 | Waiting for a click | click | `mode == 21` | Waiting for a click | Sabotage tool: ask the sabotage logic to act on the hovered tile. |  | `RequestSelectedSabotageAtCursor` `SOUND.RequestSabotageAtTile` | [`MAPTOOLS.PAS:234`](../../../../src/main/MAPTOOLS.PAS#L234) |
| 5 | Waiting for a click | click |  | Waiting for a click | Mode 16 has an empty case arm; other modes have none. |  |  | [`MAPTOOLS.PAS:229`](../../../../src/main/MAPTOOLS.PAS#L229) |
| 6 | Terrain edit | automatic |  | Edit outcome | The edit result is evaluated. |  |  | [`MAPTOOLS.PAS:32`](../../../../src/main/MAPTOOLS.PAS#L32) |
| 7 | Build check | automatic | `result == 0` | Waiting for a click | Placement accepted: sound 31 and the construction is placed in category 11. |  | `WORLDOBJ.PlaceConstruction` | [`MAPTOOLS.PAS:100`](../../../../src/main/MAPTOOLS.PAS#L100) |
| 8 | Build check | automatic | `result == 1` | Waiting for a click | A building is in the way: its tile is reported. |  | `GFX.ShowTileStatusMessage` | [`MAPTOOLS.PAS:106`](../../../../src/main/MAPTOOLS.PAS#L106) |
| 9 | Build check | automatic |  | Waiting for a click | Other rejection: a status text is shown. |  | `GFX.ShowStatusMessage` | [`MAPTOOLS.PAS:108`](../../../../src/main/MAPTOOLS.PAS#L108) |
| 10 | Edit outcome | automatic | `result == 0` | Waiting for a click | Terrain changed: cost charged, booked and shown, sound 31. | `balance = balance - cost` | `WORLDOBJ.AdjustActorBalance` `GELDMENU.AddFinanceAccountValue` `ANIM.SpawnFloatingValueIndicator` | [`MAPTOOLS.PAS:34`](../../../../src/main/MAPTOOLS.PAS#L34) |
| 11 | Edit outcome | automatic | `result == 1` | Waiting for a click | A building blocks the vertex. |  | `GFX.ShowTileStatusMessage` | [`MAPTOOLS.PAS:41`](../../../../src/main/MAPTOOLS.PAS#L41) |
| 12 | Edit outcome | automatic |  | Waiting for a click | Other failure, shown as a status message. |  | `GFX.ShowStatusMessage` | [`MAPTOOLS.PAS:43`](../../../../src/main/MAPTOOLS.PAS#L43) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `click` | ApplySelectedMapTool | The player clicks the island map with a tool selected (SCHIRM.PAS:968). |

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
| `ApplySelectedMapTool` | Object Pascal source |  | [`MAPTOOLS.PAS`](../../../../src/main/MAPTOOLS.PAS) |
| `TryRaiseTerrainAtCursor` | Object Pascal source |  | [`MAPTOOLS.PAS`](../../../../src/main/MAPTOOLS.PAS) |
| `TryLowerTerrainAtCursor` | Object Pascal source |  | [`MAPTOOLS.PAS`](../../../../src/main/MAPTOOLS.PAS) |
| `DemolishAtCursor` | Object Pascal source |  | [`MAPTOOLS.PAS`](../../../../src/main/MAPTOOLS.PAS) |
| `TryConstructionAtCursor` | Object Pascal source |  | [`MAPTOOLS.PAS`](../../../../src/main/MAPTOOLS.PAS) |
| `RequestSelectedSabotageAtCursor` | Object Pascal source |  | [`MAPTOOLS.PAS`](../../../../src/main/MAPTOOLS.PAS) |

## Notes

- The retail editions share MAPTOOLS.ApplySelectedMapTool (SCHIRM.PAS:968).
- The actor is always 1, the human company, in every handler.
- The placement branch passes the cost into PlaceConstruction, which charges it (construction-placement); the simulator does not subtract it here.
- result values 1 and 2 are symbolic stand-ins; MAP.StatusBuildingInWay's numeric value is not used.
