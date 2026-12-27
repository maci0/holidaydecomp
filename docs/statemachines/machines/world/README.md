# world state machines

Generated. Do not edit.

[Atlas](../../README.md) · [Coverage](../../coverage.md)

13 machines, 84 states, 217 transitions. 4 of 4 source files ruled on.

## Hierarchy

- [World and map](world-overview.md) (dispatcher, level 1, 7 states)
  - [Computer company AI task planner](ai-planning.md) (fsm, level 2, 4 states)
    - [Computer company building](ai-building.md) (fsm, level 3, 11 states)
  - [Map tool dispatch (MAPTOOLS)](map-tool-dispatch-en.md) (dispatcher, level 2, 5 states)
    - [Cursor construction](cursor-construction.md) (sequence, level 3, 5 states)
    - [Paid terrain editing](cursor-terrain-edit.md) (sequence, level 3, 8 states)
  - [Oil spill location and cleanup](oil-spill-picking.md) (sequence, level 2, 6 states)
  - [Overview map window](overview-window.md) (lifecycle, level 2, 2 states)
    - [Overview map layers](overview-layers.md) (fsm, level 3, 6 states)
  - [Sabotage target selection](sabotage-target-selection.md) (dispatcher, level 2, 9 states)
    - [Paid sabotage attempt](sabotage-attempt.md) (sequence, level 3, 7 states)
  - [Terrain generation](terrain-generation.md) (sequence, level 2, 9 states)
    - [River generation](river-generation.md) (sequence, level 3, 5 states)

## All machines

| Machine | Kind | Level | States | Transitions | Evidence | Summary |
| --- | --- | ---: | ---: | ---: | --- | --- |
| [Computer company AI task planner](ai-planning.md) | fsm | 2 | 4 | 12 | source | Run one persistent company task step, with a loan check, randomized redevelopment, and counted waits. |
| [Computer company building](ai-building.md) | fsm | 3 | 11 | 31 | source | Step the persistent per-company building state through island selection, placement retries, and road work. |
| [Cursor construction](cursor-construction.md) | sequence | 3 | 5 | 4 | source | Validate a selected construction at the map cursor, then place it or report the precise kind of rejection. |
| [Map tool dispatch (MAPTOOLS)](map-tool-dispatch-en.md) | dispatcher | 2 | 5 | 21 | source | Route one map action through the active tool selector in the shared MAPTOOLS unit. |
| [Oil spill location and cleanup](oil-spill-picking.md) | sequence | 2 | 6 | 17 | source | Sample a coastal site, advance a short water-only random walk, and keep the resulting location for oil spill effects and cleanup. |
| [Overview map layers](overview-layers.md) | fsm | 3 | 6 | 48 | source | Select, deselect and repaint the map overlays while toggling the separate terrain rendering style. |
| [Overview map window](overview-window.md) | lifecycle | 2 | 2 | 3 | source | Open the overview around the current main-map camera and return focus to the main map when closing it. |
| [Paid sabotage attempt](sabotage-attempt.md) | sequence | 3 | 7 | 8 | source | Charge the initiator, resolve failure or detection, or attempt to reserve a slot for the action. |
| [Paid terrain editing](cursor-terrain-edit.md) | sequence | 3 | 8 | 16 | source | Adjust the target vertex for map facing, apply a raise or lower, and charge only for a successful edit. |
| [River generation](river-generation.md) | sequence | 3 | 5 | 8 | source | Place one river source and extend the channel until it reaches zero height or fails. |
| [Sabotage target selection](sabotage-target-selection.md) | dispatcher | 2 | 9 | 25 | source | Check the requested tile and action requirements, then pass an eligible request to the paid attempt procedure. |
| [Terrain generation](terrain-generation.md) | sequence | 2 | 9 | 12 | source | Set up blank terrain for a supplied map or build a new landscape in ordered passes. |
| [World and map](world-overview.md) | dispatcher | 1 | 7 | 12 | source | Follow the entry points for terrain generation, live map tool use, computer opponents, and the overview window. |
