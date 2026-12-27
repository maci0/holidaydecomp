# Map tool dispatch (MAPTOOLS)

Generated from [`data/world/map-tool-dispatch-en.json`](../../data/world/map-tool-dispatch-en.json). Do not edit.

[Atlas](../../README.md) / [world](README.md) / [Holiday Island](../app/holiday-island.md) / [World and map](world-overview.md)

Route one map action through the active tool selector in the shared MAPTOOLS unit.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/map-tool-dispatch-en) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/map-tool-dispatch-en)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| dispatcher | 2 (Feature) | 5 | 21 |  |

![Map tool dispatch (MAPTOOLS)](../../svg/world/map-tool-dispatch-en.svg)

```mermaid
stateDiagram-v2
    direction LR
    state "Ready" as s0
    state "Route" as s1
    state "Build" as s2
    state "Terrain" as s3
    state "Returned" as s4
    [*] --> s0
    s0 --> s1: apply
    s1 --> s3: [mode == 6]
    s1 --> s3: [mode == 7]
    s1 --> s4: [mode == 8]
    s1 --> s4: [mode == 21]
    s1 --> s2: [mode == 9]
    s1 --> s2: [mode == 10]
    s1 --> s2: [mode == 11]
    s1 --> s2: [mode == 12]
    s1 --> s2: [mode == 13]
    s1 --> s2: [mode == 14]
    s1 --> s2: [mode == 15]
    s1 --> s2: [mode == 17]
    s1 --> s2: [mode == 18]
    s1 --> s2: [mode == 19]
    s1 --> s2: [mode == 20]
    s1 --> s4: [mode == 16]
    s1 --> s4: [mode ＜ 6 || mode ＞ 21]
    s2 --> s0: next
    s3 --> s0: next
    s4 --> s0: next
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Ready |  | initial | The map action is waiting for the current tool mode. |  |
| Route |  | choice | The tool dispatcher examines the selected mode. |  |
| Build |  | normal | A construction wrapper uses the selected construction kind. | [Cursor construction](cursor-construction.md) |
| Terrain |  | normal | The active company applied a raise or lower action. | [Paid terrain editing](cursor-terrain-edit.md) |
| Returned |  | normal | The selected action has finished or the mode was ignored. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ready | apply |  | Route | Read the active map tool before choosing a handler. |  |  | [`MAPTOOLS.PAS:181`](../../../../src/main/MAPTOOLS.PAS#L181) |
| 1 | Route | automatic | `mode == 6` | Terrain | Raise the selected terrain vertex. |  | `TryRaiseTerrainAtCursor` | [`MAPTOOLS.PAS:182`](../../../../src/main/MAPTOOLS.PAS#L182) |
| 2 | Route | automatic | `mode == 7` | Terrain | Lower the selected terrain vertex. |  | `TryLowerTerrainAtCursor` | [`MAPTOOLS.PAS:183`](../../../../src/main/MAPTOOLS.PAS#L183) |
| 3 | Route | automatic | `mode == 8` | Returned | Use the cursor map cell to demolish a tile or building. |  | `DemolishAtCursor` | [`MAPTOOLS.PAS:184`](../../../../src/main/MAPTOOLS.PAS#L184) |
| 4 | Route | automatic | `mode == 21` | Returned | Refresh the hovered tile and request the selected sabotage item. |  | `RequestSelectedSabotageAtCursor` | [`MAPTOOLS.PAS:197`](../../../../src/main/MAPTOOLS.PAS#L197) |
| 5 | Route | automatic | `mode == 9` | Build | Construction tool 9 delegates to the common placement routine for the active company. |  | `TryConstructionForMapTool9` | [`MAPTOOLS.PAS:185`](../../../../src/main/MAPTOOLS.PAS#L185) |
| 6 | Route | automatic | `mode == 10` | Build | Construction tool 10 delegates to the common placement routine for the active company. |  | `TryConstructionForMapTool10` | [`MAPTOOLS.PAS:186`](../../../../src/main/MAPTOOLS.PAS#L186) |
| 7 | Route | automatic | `mode == 11` | Build | Construction tool 11 delegates to the common placement routine for the active company. |  | `TryConstructionForMapTool11` | [`MAPTOOLS.PAS:187`](../../../../src/main/MAPTOOLS.PAS#L187) |
| 8 | Route | automatic | `mode == 12` | Build | Construction tool 12 delegates to the common placement routine for the active company. |  | `TryConstructionForMapTool12` | [`MAPTOOLS.PAS:188`](../../../../src/main/MAPTOOLS.PAS#L188) |
| 9 | Route | automatic | `mode == 13` | Build | Construction tool 13 delegates to the common placement routine for the active company. |  | `TryConstructionForMapTool13` | [`MAPTOOLS.PAS:189`](../../../../src/main/MAPTOOLS.PAS#L189) |
| 10 | Route | automatic | `mode == 14` | Build | Construction tool 14 delegates to the common placement routine for the active company. |  | `TryConstructionForMapTool14` | [`MAPTOOLS.PAS:190`](../../../../src/main/MAPTOOLS.PAS#L190) |
| 11 | Route | automatic | `mode == 15` | Build | Construction tool 15 delegates to the common placement routine for the active company. |  | `TryConstructionForMapTool15` | [`MAPTOOLS.PAS:191`](../../../../src/main/MAPTOOLS.PAS#L191) |
| 12 | Route | automatic | `mode == 17` | Build | Construction tool 17 delegates to the common placement routine for the active company. |  | `TryConstructionForMapTool17` | [`MAPTOOLS.PAS:193`](../../../../src/main/MAPTOOLS.PAS#L193) |
| 13 | Route | automatic | `mode == 18` | Build | Construction tool 18 delegates to the common placement routine for the active company. |  | `TryConstructionForMapTool18` | [`MAPTOOLS.PAS:194`](../../../../src/main/MAPTOOLS.PAS#L194) |
| 14 | Route | automatic | `mode == 19` | Build | Construction tool 19 delegates to the common placement routine for the active company. |  | `TryConstructionForMapTool19` | [`MAPTOOLS.PAS:195`](../../../../src/main/MAPTOOLS.PAS#L195) |
| 15 | Route | automatic | `mode == 20` | Build | Construction tool 20 delegates to the common placement routine for the active company. |  | `TryConstructionForMapTool20` | [`MAPTOOLS.PAS:196`](../../../../src/main/MAPTOOLS.PAS#L196) |
| 16 | Route | automatic | `mode == 16` | Returned | Tool 16 has an explicit empty handler. |  |  | [`MAPTOOLS.PAS:192`](../../../../src/main/MAPTOOLS.PAS#L192) |
| 17 | Route | automatic | `mode < 6 \|\| mode > 21` | Returned | Return without calling a tool for selectors outside this dispatch range. |  |  | [`MAPTOOLS.PAS:198`](../../../../src/main/MAPTOOLS.PAS#L198) |
| 18 | Build | next |  | Ready | Allow another map action after the construction routine returns. |  |  | [`MAPTOOLS.PAS:106`](../../../../src/main/MAPTOOLS.PAS#L106) |
| 19 | Terrain | next |  | Ready | Allow another map action after the terrain routine returns. |  |  | [`MAPTOOLS.PAS:71`](../../../../src/main/MAPTOOLS.PAS#L71) |
| 20 | Returned | next |  | Ready | Allow another independent dispatch after the current action returns. |  |  | [`MAPTOOLS.PAS:199`](../../../../src/main/MAPTOOLS.PAS#L199) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `apply` | Apply | Invoke the selected tool from the main map. |
| `next` | Next | Start a new independent dispatch after the current action. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `mode` | input | int | 6 | 0..255 | ActiveMapToolMode selects how the main map click is applied. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `ApplySelectedMapTool` | Object Pascal source |  | [`MAPTOOLS.PAS`](../../../../src/main/MAPTOOLS.PAS) |
| `TryConstructionAtCursor` | Object Pascal source |  | [`MAPTOOLS.PAS`](../../../../src/main/MAPTOOLS.PAS) |
| `TryRaiseTerrainAtCursor` | Object Pascal source |  | [`MAPTOOLS.PAS`](../../../../src/main/MAPTOOLS.PAS) |
| `TryLowerTerrainAtCursor` | Object Pascal source |  | [`MAPTOOLS.PAS`](../../../../src/main/MAPTOOLS.PAS) |
| `DemolishAtCursor` | Object Pascal source |  | [`MAPTOOLS.PAS`](../../../../src/main/MAPTOOLS.PAS) |
| `RequestSelectedSabotageAtCursor` | Object Pascal source |  | [`MAPTOOLS.PAS`](../../../../src/main/MAPTOOLS.PAS) |

## Sub-machines

- [Cursor construction](cursor-construction.md) · Validate a selected construction at the map cursor, then place it or report the precise kind of rejection.
- [Paid terrain editing](cursor-terrain-edit.md) · Adjust the target vertex for map facing, apply a raise or lower, and charge only for a successful edit.

## Notes

- SCHIRM.PAS:895 routes both retail builds through MAPTOOLS.ApplySelectedMapTool. The next event is a simulator reset between invocations.
