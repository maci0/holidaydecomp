# Overview map layers

Generated from [`data/world/overview-layers.json`](../../data/world/overview-layers.json). Do not edit.

[Atlas](../../README.md) / [world](README.md) / [Holiday Island](../app/holiday-island.md) / [World and map](world-overview.md) / [Overview map window](overview-window.md)

Select, deselect and repaint the map overlays while toggling the separate terrain rendering style.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/overview-layers) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/overview-layers)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 3 (Component) | 6 | 48 | `Window.LayerIndex` |

![Overview map layers](../../svg/world/overview-layers.svg)

```mermaid
stateDiagram-v2
    state "Terrain" as s0
    state "Ownership" as s1
    state "Structures" as s2
    state "Coarse values" as s3
    state "Structure classes" as s4
    state "Tile ratings" as s5
    [*] --> s0
    s1 --> s0: select [control == 16]
    s1 --> s2: select [control == 17]
    s1 --> s3: select [control == 18]
    s1 --> s4: select [control == 19]
    s1 --> s5: select [control == 20]
    s1 --> s1: select [control == 10]
    s1 --> s1: toggle-relief [inside && relief]
    s1 --> s1: toggle-relief [inside && !relief]
    s2 --> s1: select [control == 16]
    s2 --> s0: select [control == 17]
    s2 --> s3: select [control == 18]
    s2 --> s4: select [control == 19]
    s2 --> s5: select [control == 20]
    s2 --> s2: select [control == 10]
    s2 --> s2: toggle-relief [inside && relief]
    s2 --> s2: toggle-relief [inside && !relief]
    s3 --> s1: select [control == 16]
    s3 --> s2: select [control == 17]
    s3 --> s0: select [control == 18]
    s3 --> s4: select [control == 19]
    s3 --> s5: select [control == 20]
    s3 --> s3: select [control == 10]
    s3 --> s3: toggle-relief [inside && relief]
    s3 --> s3: toggle-relief [inside && !relief]
    s4 --> s1: select [control == 16]
    s4 --> s2: select [control == 17]
    s4 --> s3: select [control == 18]
    s4 --> s0: select [control == 19]
    s4 --> s5: select [control == 20]
    s4 --> s4: select [control == 10]
    s4 --> s4: toggle-relief [inside && relief]
    s4 --> s4: toggle-relief [inside && !relief]
    s5 --> s1: select [control == 16]
    s5 --> s2: select [control == 17]
    s5 --> s3: select [control == 18]
    s5 --> s4: select [control == 19]
    s5 --> s0: select [control == 20]
    s5 --> s5: select [control == 10]
    s5 --> s5: toggle-relief [inside && relief]
    s5 --> s5: toggle-relief [inside && !relief]
    s0 --> s1: select [control == 16]
    s0 --> s2: select [control == 17]
    s0 --> s3: select [control == 18]
    s0 --> s4: select [control == 19]
    s0 --> s5: select [control == 20]
    s0 --> s0: select [control == 10]
    s0 --> s0: toggle-relief [inside && relief]
    s0 --> s0: toggle-relief [inside && !relief]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Terrain | `5` | initial | Show terrain when no overlay button is selected. |  |
| Ownership | `0` | normal | Show the ownership overlay on the island. |  |
| Structures | `1` | normal | Draw placed structures in the island overview. |  |
| Coarse values | `2` | normal | Draw the map’s coarse values overlay. |  |
| Structure classes | `3` | normal | Draw the structure classification overlay. |  |
| Tile ratings | `4` | normal | Draw the per-tile rating overlay. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ownership | select | `control == 16` | Terrain | Deselect ownership and restore the terrain display. | `selectedControl = 10` | `RedrawWholeOverview` | [`UEMAP2.PAS:1558`](../../../../src/main/UEMAP2.PAS#L1558) |
| 1 | Ownership | select | `control == 17` | Structures | Select the structures overlay and repaint the overview. | `selectedControl = 17` | `RedrawWholeOverview` | [`UEMAP2.PAS:1566`](../../../../src/main/UEMAP2.PAS#L1566) |
| 2 | Ownership | select | `control == 18` | Coarse values | Select the coarse values overlay and repaint the overview. | `selectedControl = 18` | `RedrawWholeOverview` | [`UEMAP2.PAS:1567`](../../../../src/main/UEMAP2.PAS#L1567) |
| 3 | Ownership | select | `control == 19` | Structure classes | Select the structure classes overlay and repaint the overview. | `selectedControl = 19` | `RedrawWholeOverview` | [`UEMAP2.PAS:1568`](../../../../src/main/UEMAP2.PAS#L1568) |
| 4 | Ownership | select | `control == 20` | Tile ratings | Select the tile ratings overlay and repaint the overview. | `selectedControl = 20` | `RedrawWholeOverview` | [`UEMAP2.PAS:1569`](../../../../src/main/UEMAP2.PAS#L1569) |
| 5 | Ownership | select | `control == 10` | Ownership | Control 10 refreshes the display and preserves the current layer. |  | `RedrawWholeOverview` | [`UEMAP2.PAS:1555`](../../../../src/main/UEMAP2.PAS#L1555) |
| 6 | Ownership | toggle-relief | `inside && relief` | Ownership | Switch to the slope rendering style for layers that support it. | `relief = 0` | `RedrawWholeOverview` | [`UEMAP2.PAS:1039`](../../../../src/main/UEMAP2.PAS#L1039) |
| 7 | Ownership | toggle-relief | `inside && !relief` | Ownership | Switch to the relief rendering style for layers that support it. | `relief = 1` | `RedrawWholeOverview` | [`UEMAP2.PAS:1041`](../../../../src/main/UEMAP2.PAS#L1041) |
| 8 | Structures | select | `control == 16` | Ownership | Select the ownership overlay and repaint the overview. | `selectedControl = 16` | `RedrawWholeOverview` | [`UEMAP2.PAS:1565`](../../../../src/main/UEMAP2.PAS#L1565) |
| 9 | Structures | select | `control == 17` | Terrain | Deselect structures and restore the terrain display. | `selectedControl = 10` | `RedrawWholeOverview` | [`UEMAP2.PAS:1558`](../../../../src/main/UEMAP2.PAS#L1558) |
| 10 | Structures | select | `control == 18` | Coarse values | Select the coarse values overlay and repaint the overview. | `selectedControl = 18` | `RedrawWholeOverview` | [`UEMAP2.PAS:1567`](../../../../src/main/UEMAP2.PAS#L1567) |
| 11 | Structures | select | `control == 19` | Structure classes | Select the structure classes overlay and repaint the overview. | `selectedControl = 19` | `RedrawWholeOverview` | [`UEMAP2.PAS:1568`](../../../../src/main/UEMAP2.PAS#L1568) |
| 12 | Structures | select | `control == 20` | Tile ratings | Select the tile ratings overlay and repaint the overview. | `selectedControl = 20` | `RedrawWholeOverview` | [`UEMAP2.PAS:1569`](../../../../src/main/UEMAP2.PAS#L1569) |
| 13 | Structures | select | `control == 10` | Structures | Control 10 refreshes the display and preserves the current layer. |  | `RedrawWholeOverview` | [`UEMAP2.PAS:1555`](../../../../src/main/UEMAP2.PAS#L1555) |
| 14 | Structures | toggle-relief | `inside && relief` | Structures | Switch to the slope rendering style for layers that support it. | `relief = 0` | `RedrawWholeOverview` | [`UEMAP2.PAS:1039`](../../../../src/main/UEMAP2.PAS#L1039) |
| 15 | Structures | toggle-relief | `inside && !relief` | Structures | Switch to the relief rendering style for layers that support it. | `relief = 1` | `RedrawWholeOverview` | [`UEMAP2.PAS:1041`](../../../../src/main/UEMAP2.PAS#L1041) |
| 16 | Coarse values | select | `control == 16` | Ownership | Select the ownership overlay and repaint the overview. | `selectedControl = 16` | `RedrawWholeOverview` | [`UEMAP2.PAS:1565`](../../../../src/main/UEMAP2.PAS#L1565) |
| 17 | Coarse values | select | `control == 17` | Structures | Select the structures overlay and repaint the overview. | `selectedControl = 17` | `RedrawWholeOverview` | [`UEMAP2.PAS:1566`](../../../../src/main/UEMAP2.PAS#L1566) |
| 18 | Coarse values | select | `control == 18` | Terrain | Deselect coarse values and restore the terrain display. | `selectedControl = 10` | `RedrawWholeOverview` | [`UEMAP2.PAS:1558`](../../../../src/main/UEMAP2.PAS#L1558) |
| 19 | Coarse values | select | `control == 19` | Structure classes | Select the structure classes overlay and repaint the overview. | `selectedControl = 19` | `RedrawWholeOverview` | [`UEMAP2.PAS:1568`](../../../../src/main/UEMAP2.PAS#L1568) |
| 20 | Coarse values | select | `control == 20` | Tile ratings | Select the tile ratings overlay and repaint the overview. | `selectedControl = 20` | `RedrawWholeOverview` | [`UEMAP2.PAS:1569`](../../../../src/main/UEMAP2.PAS#L1569) |
| 21 | Coarse values | select | `control == 10` | Coarse values | Control 10 refreshes the display and preserves the current layer. |  | `RedrawWholeOverview` | [`UEMAP2.PAS:1555`](../../../../src/main/UEMAP2.PAS#L1555) |
| 22 | Coarse values | toggle-relief | `inside && relief` | Coarse values | Switch to the slope rendering style for layers that support it. | `relief = 0` | `RedrawWholeOverview` | [`UEMAP2.PAS:1039`](../../../../src/main/UEMAP2.PAS#L1039) |
| 23 | Coarse values | toggle-relief | `inside && !relief` | Coarse values | Switch to the relief rendering style for layers that support it. | `relief = 1` | `RedrawWholeOverview` | [`UEMAP2.PAS:1041`](../../../../src/main/UEMAP2.PAS#L1041) |
| 24 | Structure classes | select | `control == 16` | Ownership | Select the ownership overlay and repaint the overview. | `selectedControl = 16` | `RedrawWholeOverview` | [`UEMAP2.PAS:1565`](../../../../src/main/UEMAP2.PAS#L1565) |
| 25 | Structure classes | select | `control == 17` | Structures | Select the structures overlay and repaint the overview. | `selectedControl = 17` | `RedrawWholeOverview` | [`UEMAP2.PAS:1566`](../../../../src/main/UEMAP2.PAS#L1566) |
| 26 | Structure classes | select | `control == 18` | Coarse values | Select the coarse values overlay and repaint the overview. | `selectedControl = 18` | `RedrawWholeOverview` | [`UEMAP2.PAS:1567`](../../../../src/main/UEMAP2.PAS#L1567) |
| 27 | Structure classes | select | `control == 19` | Terrain | Deselect structure classes and restore the terrain display. | `selectedControl = 10` | `RedrawWholeOverview` | [`UEMAP2.PAS:1558`](../../../../src/main/UEMAP2.PAS#L1558) |
| 28 | Structure classes | select | `control == 20` | Tile ratings | Select the tile ratings overlay and repaint the overview. | `selectedControl = 20` | `RedrawWholeOverview` | [`UEMAP2.PAS:1569`](../../../../src/main/UEMAP2.PAS#L1569) |
| 29 | Structure classes | select | `control == 10` | Structure classes | Control 10 refreshes the display and preserves the current layer. |  | `RedrawWholeOverview` | [`UEMAP2.PAS:1555`](../../../../src/main/UEMAP2.PAS#L1555) |
| 30 | Structure classes | toggle-relief | `inside && relief` | Structure classes | Switch to the slope rendering style for layers that support it. | `relief = 0` | `RedrawWholeOverview` | [`UEMAP2.PAS:1039`](../../../../src/main/UEMAP2.PAS#L1039) |
| 31 | Structure classes | toggle-relief | `inside && !relief` | Structure classes | Switch to the relief rendering style for layers that support it. | `relief = 1` | `RedrawWholeOverview` | [`UEMAP2.PAS:1041`](../../../../src/main/UEMAP2.PAS#L1041) |
| 32 | Tile ratings | select | `control == 16` | Ownership | Select the ownership overlay and repaint the overview. | `selectedControl = 16` | `RedrawWholeOverview` | [`UEMAP2.PAS:1565`](../../../../src/main/UEMAP2.PAS#L1565) |
| 33 | Tile ratings | select | `control == 17` | Structures | Select the structures overlay and repaint the overview. | `selectedControl = 17` | `RedrawWholeOverview` | [`UEMAP2.PAS:1566`](../../../../src/main/UEMAP2.PAS#L1566) |
| 34 | Tile ratings | select | `control == 18` | Coarse values | Select the coarse values overlay and repaint the overview. | `selectedControl = 18` | `RedrawWholeOverview` | [`UEMAP2.PAS:1567`](../../../../src/main/UEMAP2.PAS#L1567) |
| 35 | Tile ratings | select | `control == 19` | Structure classes | Select the structure classes overlay and repaint the overview. | `selectedControl = 19` | `RedrawWholeOverview` | [`UEMAP2.PAS:1568`](../../../../src/main/UEMAP2.PAS#L1568) |
| 36 | Tile ratings | select | `control == 20` | Terrain | Deselect tile ratings and restore the terrain display. | `selectedControl = 10` | `RedrawWholeOverview` | [`UEMAP2.PAS:1558`](../../../../src/main/UEMAP2.PAS#L1558) |
| 37 | Tile ratings | select | `control == 10` | Tile ratings | Control 10 refreshes the display and preserves the current layer. |  | `RedrawWholeOverview` | [`UEMAP2.PAS:1555`](../../../../src/main/UEMAP2.PAS#L1555) |
| 38 | Tile ratings | toggle-relief | `inside && relief` | Tile ratings | Switch to the slope rendering style for layers that support it. | `relief = 0` | `RedrawWholeOverview` | [`UEMAP2.PAS:1039`](../../../../src/main/UEMAP2.PAS#L1039) |
| 39 | Tile ratings | toggle-relief | `inside && !relief` | Tile ratings | Switch to the relief rendering style for layers that support it. | `relief = 1` | `RedrawWholeOverview` | [`UEMAP2.PAS:1041`](../../../../src/main/UEMAP2.PAS#L1041) |
| 40 | Terrain | select | `control == 16` | Ownership | Select the ownership overlay and repaint the overview. | `selectedControl = 16` | `RedrawWholeOverview` | [`UEMAP2.PAS:1565`](../../../../src/main/UEMAP2.PAS#L1565) |
| 41 | Terrain | select | `control == 17` | Structures | Select the structures overlay and repaint the overview. | `selectedControl = 17` | `RedrawWholeOverview` | [`UEMAP2.PAS:1566`](../../../../src/main/UEMAP2.PAS#L1566) |
| 42 | Terrain | select | `control == 18` | Coarse values | Select the coarse values overlay and repaint the overview. | `selectedControl = 18` | `RedrawWholeOverview` | [`UEMAP2.PAS:1567`](../../../../src/main/UEMAP2.PAS#L1567) |
| 43 | Terrain | select | `control == 19` | Structure classes | Select the structure classes overlay and repaint the overview. | `selectedControl = 19` | `RedrawWholeOverview` | [`UEMAP2.PAS:1568`](../../../../src/main/UEMAP2.PAS#L1568) |
| 44 | Terrain | select | `control == 20` | Tile ratings | Select the tile ratings overlay and repaint the overview. | `selectedControl = 20` | `RedrawWholeOverview` | [`UEMAP2.PAS:1569`](../../../../src/main/UEMAP2.PAS#L1569) |
| 45 | Terrain | select | `control == 10` | Terrain | Control 10 refreshes the display and preserves the current layer. |  | `RedrawWholeOverview` | [`UEMAP2.PAS:1555`](../../../../src/main/UEMAP2.PAS#L1555) |
| 46 | Terrain | toggle-relief | `inside && relief` | Terrain | Switch to the slope rendering style for layers that support it. | `relief = 0` | `RedrawWholeOverview` | [`UEMAP2.PAS:1039`](../../../../src/main/UEMAP2.PAS#L1039) |
| 47 | Terrain | toggle-relief | `inside && !relief` | Terrain | Switch to the relief rendering style for layers that support it. | `relief = 1` | `RedrawWholeOverview` | [`UEMAP2.PAS:1041`](../../../../src/main/UEMAP2.PAS#L1041) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `select` | Select | Run the layer selection routine after a validated menu click or refresh. |
| `toggle-relief` | Toggle relief | Release the left button on the rendering toggle after pressing it. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `control` | input | int | 16 | 10 = Refresh, 16 = ownership, 17 = structures, 18 = coarse-values, 19 = structure-classes, 20 = tile-ratings | Control passed into SelectOverviewLayer. Use 16 through 20 to select an overlay or 10 to refresh the current one. |
| `selectedControl` | output | int | 10 |  | Stored selection control. Ten indicates the terrain display. |
| `inside` | input | bool | 1 |  | Whether the toggle release lands within its 16 by 16 bounds. |
| `relief` | internal | bool | 1 |  | ReliefEnabled selects relief when set and slopes when clear. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TUebersichtsmap2.InitializeOverviewWindow` | Object Pascal source |  | [`UEMAP2.PAS`](../../../../src/main/UEMAP2.PAS) |
| `TUebersichtsmap2.SelectOverviewLayer` | Object Pascal source |  | [`UEMAP2.PAS`](../../../../src/main/UEMAP2.PAS) |
| `TUebersichtsmap2.DrawOverviewPixelsForActiveLayer` | Object Pascal source |  | [`UEMAP2.PAS`](../../../../src/main/UEMAP2.PAS) |
| `TUebersichtsmap2.MenubildMouseUp` | Object Pascal source |  | [`UEMAP2.PAS`](../../../../src/main/UEMAP2.PAS) |
| `TUebersichtsmap2.UmschaltbildMouseUp` | Object Pascal source |  | [`UEMAP2.PAS`](../../../../src/main/UEMAP2.PAS) |

## Notes

- The layer selection event assumes a qualified menu release. The relief release assumes PressedControl = 4. A release outside the bounds changes no modeled state.
- Ownership, structures, and terrain have distinct relief and slope drawing routines. Coarse values, structure classes and tile ratings share their renderers across both styles. Saved window state can change the initialized fields.
