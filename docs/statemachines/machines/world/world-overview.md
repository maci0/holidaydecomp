# World and map

Generated from [`data/world/world-overview.json`](../../data/world/world-overview.json). Do not edit.

[Atlas](../../README.md) / [world](README.md) / [Holiday Island](../app/holiday-island.md)

Follow the entry points for terrain generation, live map tool use, computer opponents, and the overview window.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/world-overview) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/world-overview)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| dispatcher | 1 (Slice overview) | 7 | 12 |  |

![World and map](../../svg/world/world-overview.svg)

```mermaid
stateDiagram-v2
    direction LR
    state "Entry points" as s0
    state "Terrain generation" as s1
    state "Map tool dispatch en" as s2
    state "AI planning" as s3
    state "Overview window" as s4
    state "Oil spill picking" as s5
    state "Sabotage target selection" as s6
    [*] --> s0
    s0 --> s1: initialize-terrain
    s0 --> s2: apply-map-tool
    s0 --> s3: run-ai-task
    s0 --> s4: open-overview
    s1 --> s0: return
    s2 --> s0: return
    s3 --> s0: return
    s4 --> s0: return
    s0 --> s5: begin-oil-spill
    s5 --> s0: return
    s0 --> s6: request-sabotage
    s6 --> s0: return
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Entry points |  | initial | Choose one of the source-backed world operation entry points. |  |
| Terrain generation |  | normal | Terrain setup runs during map initialization. | [Terrain generation](terrain-generation.md) |
| Map tool dispatch en |  | normal | World tools are applied from the main map interaction. | [Map tool dispatch (MAPTOOLS)](map-tool-dispatch-en.md) |
| AI planning |  | normal | The accounting phase can advance one computer opponent. | [Computer company AI task planner](ai-planning.md) |
| Overview window |  | normal | Main mode button five opens the overview window. | [Overview map window](overview-window.md) |
| Oil spill picking |  | normal | A terrain event triggers coastal oil placement and later cleanup. | [Oil spill location and cleanup](oil-spill-picking.md) |
| Sabotage target selection |  | normal | A sabotage tool request submits the selection and hovered tile. | [Sabotage target selection](sabotage-target-selection.md) |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Entry points | initialize-terrain |  | Terrain generation | Terrain setup runs during map initialization. |  | `InitializeMapTerrain` | [`GAMELOAD.PAS:285`](../../../../src/main/GAMELOAD.PAS#L285) |
| 1 | Entry points | apply-map-tool |  | Map tool dispatch en | World tools are applied from the main map interaction. |  | `ApplySelectedMapTool` | [`SCHIRM.PAS:895`](../../../../src/main/SCHIRM.PAS#L895) |
| 2 | Entry points | run-ai-task |  | AI planning | The accounting phase can advance one computer opponent. |  | `StepNextActorTask` | [`ABRECHNE.PAS:1982`](../../../../src/main/ABRECHNE.PAS#L1982) |
| 3 | Entry points | open-overview |  | Overview window | Main mode button five opens the overview window. |  | `ActivateOverviewWindow` | [`SESSION.PAS:543`](../../../../src/main/SESSION.PAS#L543) |
| 4 | Terrain generation | return |  | Entry points | Return to the atlas entry points after inspecting this world operation. |  |  | [`GAMELOAD.PAS:285`](../../../../src/main/GAMELOAD.PAS#L285) |
| 5 | Map tool dispatch en | return |  | Entry points | Return to the atlas entry points after inspecting this world operation. |  |  | [`SCHIRM.PAS:895`](../../../../src/main/SCHIRM.PAS#L895) |
| 6 | AI planning | return |  | Entry points | Return to the atlas entry points after inspecting this world operation. |  |  | [`ABRECHNE.PAS:1982`](../../../../src/main/ABRECHNE.PAS#L1982) |
| 7 | Overview window | return |  | Entry points | Return to the atlas entry points after inspecting this world operation. |  |  | [`SESSION.PAS:543`](../../../../src/main/SESSION.PAS#L543) |
| 8 | Entry points | begin-oil-spill |  | Oil spill picking | A terrain event triggers coastal oil placement and later cleanup. |  | `BeginOilSpill` | [`TIMEEVNT.PAS:91`](../../../../src/main/TIMEEVNT.PAS#L91) |
| 9 | Oil spill picking | return |  | Entry points | Return to the atlas operation selection after inspecting the operation. |  |  | [`TIMEEVNT.PAS:91`](../../../../src/main/TIMEEVNT.PAS#L91) |
| 10 | Entry points | request-sabotage |  | Sabotage target selection | A sabotage tool request submits the selection and hovered tile. |  | `RequestSabotageAtTile` | [`MAPTOOLS.PAS:173`](../../../../src/main/MAPTOOLS.PAS#L173) |
| 11 | Sabotage target selection | return |  | Entry points | Return to the atlas operation selection after inspecting the operation. |  |  | [`MAPTOOLS.PAS:173`](../../../../src/main/MAPTOOLS.PAS#L173) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `initialize-terrain` | Initialize terrain | Invoke terrain initialization through the busy-cursor wrapper. |
| `apply-map-tool` | Apply map tool | Deal with a left-only click on the main map in the English build. |
| `run-ai-task` | Run ai task | Reach the accounting fallback with actor updates enabled. |
| `open-overview` | Open overview | Activate the overview from the English session toolbar. |
| `return` | Return | Resume browsing after inspecting a world operation. |
| `begin-oil-spill` | Begin oil spill | A terrain event triggers coastal oil placement and later cleanup. |
| `request-sabotage` | Request sabotage | A sabotage tool request submits the selection and hovered tile. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `GenerateMapWithBusyCursor` | Object Pascal source |  | [`GAMELOAD.PAS`](../../../../src/main/GAMELOAD.PAS) |
| `THauptschirm.HauptbildMouseDown` | Object Pascal source |  | [`SCHIRM.PAS`](../../../../src/main/SCHIRM.PAS) |
| `RunAccountingPhase` | Object Pascal source |  | [`ABRECHNE.PAS`](../../../../src/main/ABRECHNE.PAS) |
| `ToggleSelectedModeButton` | Object Pascal source |  | [`SESSION.PAS`](../../../../src/main/SESSION.PAS) |
| `ToggleSelectedModeButton` | Object Pascal source |  | [`DATEN.PAS`](../../../../src/main/DATEN.PAS) |
| `AdvanceTimedEvents` | Object Pascal source |  | [`TIMEEVNT.PAS`](../../../../src/main/TIMEEVNT.PAS) |
| `RequestSelectedSabotageAtCursor` | Object Pascal source |  | [`MAPTOOLS.PAS`](../../../../src/main/MAPTOOLS.PAS) |

## Sub-machines

- [Computer company AI task planner](ai-planning.md) · Run one persistent company task step, with a loan check, randomized redevelopment, and counted waits.
- [Map tool dispatch (MAPTOOLS)](map-tool-dispatch-en.md) · Route one map action through the active tool selector in the shared MAPTOOLS unit.
- [Oil spill location and cleanup](oil-spill-picking.md) · Sample a coastal site, advance a short water-only random walk, and keep the resulting location for oil spill effects and cleanup.
- [Overview map window](overview-window.md) · Open the overview around the current main-map camera and return focus to the main map when closing it.
- [Sabotage target selection](sabotage-target-selection.md) · Check the requested tile and action requirements, then pass an eligible request to the paid attempt procedure.
- [Terrain generation](terrain-generation.md) · Set up blank terrain for a supplied map or build a new landscape in ordered passes.

## Notes

- The states are atlas navigation through independent game call sites. They do not imply a fixed runtime ordering. The German overview activation is in DATEN.PAS:1737; both retail builds call MAPTOOLS.ApplySelectedMapTool. In multiplayer the main-map click can queue the tool for the host. The REACH support unit is unlinked from the retail program.
