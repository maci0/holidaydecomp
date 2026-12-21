# English map tool dispatch

Generated from [`data/world/map-tool-dispatch-en.json`](../../data/world/map-tool-dispatch-en.json). Do not edit.

[Atlas](../../README.md) / [world](README.md) / [Holiday Island](../app/holiday-island.md) / [World and map](world-overview.md)

Route one English-edition map action through the active tool selector.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/map-tool-dispatch-en) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/map-tool-dispatch-en)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| dispatcher | 2 (Feature) | 5 | 21 |  |

![English map tool dispatch](../../svg/world/map-tool-dispatch-en.svg)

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
| 0 | Ready | apply |  | Route | Read the active map tool before choosing a handler. |  |  | [`MAPTOOLS.PAS:171`](../../../../src/main/MAPTOOLS.PAS#L171) |
| 1 | Route | automatic | `mode == 6` | Terrain | Raise the selected terrain vertex. |  | `TryRaiseTerrainAtCursor` | [`MAPTOOLS.PAS:172`](../../../../src/main/MAPTOOLS.PAS#L172) |
| 2 | Route | automatic | `mode == 7` | Terrain | Lower the selected terrain vertex. |  | `TryLowerTerrainAtCursor` | [`MAPTOOLS.PAS:173`](../../../../src/main/MAPTOOLS.PAS#L173) |
| 3 | Route | automatic | `mode == 8` | Returned | Use the cursor map cell to demolish a tile or building. |  | `DemolishAtCursor` | [`MAPTOOLS.PAS:174`](../../../../src/main/MAPTOOLS.PAS#L174) |
| 4 | Route | automatic | `mode == 21` | Returned | Refresh the hovered tile and request the selected sabotage item. |  | `RequestSelectedSabotageAtCursor` | [`MAPTOOLS.PAS:187`](../../../../src/main/MAPTOOLS.PAS#L187) |
| 5 | Route | automatic | `mode == 9` | Build | Construction tool 9 delegates to the common placement routine for the active company. |  | `TryConstructionForMapTool9` | [`MAPTOOLS.PAS:175`](../../../../src/main/MAPTOOLS.PAS#L175) |
| 6 | Route | automatic | `mode == 10` | Build | Construction tool 10 delegates to the common placement routine for the active company. |  | `TryConstructionForMapTool10` | [`MAPTOOLS.PAS:176`](../../../../src/main/MAPTOOLS.PAS#L176) |
| 7 | Route | automatic | `mode == 11` | Build | Construction tool 11 delegates to the common placement routine for the active company. |  | `TryConstructionForMapTool11` | [`MAPTOOLS.PAS:177`](../../../../src/main/MAPTOOLS.PAS#L177) |
| 8 | Route | automatic | `mode == 12` | Build | Construction tool 12 delegates to the common placement routine for the active company. |  | `TryConstructionForMapTool12` | [`MAPTOOLS.PAS:178`](../../../../src/main/MAPTOOLS.PAS#L178) |
| 9 | Route | automatic | `mode == 13` | Build | Construction tool 13 delegates to the common placement routine for the active company. |  | `TryConstructionForMapTool13` | [`MAPTOOLS.PAS:179`](../../../../src/main/MAPTOOLS.PAS#L179) |
| 10 | Route | automatic | `mode == 14` | Build | Construction tool 14 delegates to the common placement routine for the active company. |  | `TryConstructionForMapTool14` | [`MAPTOOLS.PAS:180`](../../../../src/main/MAPTOOLS.PAS#L180) |
| 11 | Route | automatic | `mode == 15` | Build | Construction tool 15 delegates to the common placement routine for the active company. |  | `TryConstructionForMapTool15` | [`MAPTOOLS.PAS:181`](../../../../src/main/MAPTOOLS.PAS#L181) |
| 12 | Route | automatic | `mode == 17` | Build | Construction tool 17 delegates to the common placement routine for the active company. |  | `TryConstructionForMapTool17` | [`MAPTOOLS.PAS:183`](../../../../src/main/MAPTOOLS.PAS#L183) |
| 13 | Route | automatic | `mode == 18` | Build | Construction tool 18 delegates to the common placement routine for the active company. |  | `TryConstructionForMapTool18` | [`MAPTOOLS.PAS:184`](../../../../src/main/MAPTOOLS.PAS#L184) |
| 14 | Route | automatic | `mode == 19` | Build | Construction tool 19 delegates to the common placement routine for the active company. |  | `TryConstructionForMapTool19` | [`MAPTOOLS.PAS:185`](../../../../src/main/MAPTOOLS.PAS#L185) |
| 15 | Route | automatic | `mode == 20` | Build | Construction tool 20 delegates to the common placement routine for the active company. |  | `TryConstructionForMapTool20` | [`MAPTOOLS.PAS:186`](../../../../src/main/MAPTOOLS.PAS#L186) |
| 16 | Route | automatic | `mode == 16` | Returned | Tool 16 has an explicit empty handler. |  |  | [`MAPTOOLS.PAS:182`](../../../../src/main/MAPTOOLS.PAS#L182) |
| 17 | Route | automatic | `mode < 6 \|\| mode > 21` | Returned | Return without calling a tool for selectors outside this dispatch range. |  |  | [`MAPTOOLS.PAS:188`](../../../../src/main/MAPTOOLS.PAS#L188) |
| 18 | Build | next |  | Ready | Allow another map action after the construction routine returns. |  |  | [`MAPTOOLS.PAS:107`](../../../../src/main/MAPTOOLS.PAS#L107) |
| 19 | Terrain | next |  | Ready | Allow another map action after the terrain routine returns. |  |  | [`MAPTOOLS.PAS:76`](../../../../src/main/MAPTOOLS.PAS#L76) |
| 20 | Returned | next |  | Ready | Allow another independent dispatch after the current action returns. |  |  | [`MAPTOOLS.PAS:189`](../../../../src/main/MAPTOOLS.PAS#L189) |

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

- SCHIRM.PAS:935 routes the German build through SABOTAGE and the English build through MAPTOOLS. The next event is a simulator reset between invocations.
