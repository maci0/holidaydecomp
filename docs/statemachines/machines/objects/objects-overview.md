# Island objects and events

Generated from [`data/objects/objects-overview.json`](../../data/objects/objects-overview.json). Do not edit.

[Atlas](../../README.md) / [objects](README.md) / [Holiday Island](../app/holiday-island.md)

Map of the things that live on the island map: animated actors, timed island events and disasters, buildings under construction, company loans, the map click tools and the sabotage window.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/objects-overview) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/objects-overview)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| dispatcher | 1 (Slice overview) | 7 | 12 |  |

![Island objects and events](../../svg/objects/objects-overview.svg)

```mermaid
stateDiagram-v2
    direction LR
    state "Island unchanged" as s0
    state "Timed island event (ereignis.dat row)" as s1
    state "Company bank loan" as s2
    state "Construction site to finished building" as s3
    state "Sabotage window (TSabowin)" as s4
    state "Map click tool dispatch (German build)" as s5
    state "Animated actor slot" as s6
    [*] --> s0
    s0 --> s1: to-timed-event-row
    s1 --> s0: done
    s0 --> s2: to-company-loan
    s2 --> s0: done
    s0 --> s3: to-construction-placement
    s3 --> s0: done
    s0 --> s4: to-sabotage-window
    s4 --> s0: done
    s0 --> s5: to-map-tool-dispatch
    s5 --> s0: done
    s0 --> s6: to-actor-slot-lifecycle
    s6 --> s0: done
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Island unchanged |  | initial | No object, event or tool machine is active. |  |
| Timed island event (ereignis.dat row) |  | normal | One row of the timed event table loaded from ereignis.dat: auctions, news items, building offers and island disasters. | [Timed island event (ereignis.dat row)](timed-event-row.md) |
| Company bank loan |  | normal | A holiday company's bank loan. | [Company bank loan](company-loan.md) |
| Construction site to finished building |  | normal | A building placed on the island. | [Construction site to finished building](construction-placement.md) |
| Sabotage window (TSabowin) |  | normal | The German build's sabotage dialog. | [Sabotage window (TSabowin)](sabotage-window.md) |
| Map click tool dispatch (German build) |  | normal | ApplySelectedMapTool routes a click on the island map by MAP.ActiveMapToolMode: raise or lower terrain, demolish, place one of the build kinds, or send the selected sabotage to the hovered tile. | [Map click tool dispatch (German build)](map-tool-dispatch.md) |
| Animated actor slot |  | normal | One slot of the animated actor table that holds the island's tourists, traffic, boats, whales, floating money numbers and effects. | [Animated actor slot](actor-slot-lifecycle.md) |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Island unchanged | to-timed-event-row |  | Timed island event (ereignis.dat row) | Enter Timed island event (ereignis.dat row). |  |  | [`TIMEEVNT.PAS:44`](../../../../src/main/TIMEEVNT.PAS#L44) |
| 1 | Timed island event (ereignis.dat row) | done |  | Island unchanged | Timed island event (ereignis.dat row) finished its step. |  |  | [`TIMEEVNT.PAS:44`](../../../../src/main/TIMEEVNT.PAS#L44) |
| 2 | Island unchanged | to-company-loan |  | Company bank loan | Enter Company bank loan. |  |  | [`WORLDOBJ.PAS:244`](../../../../src/main/WORLDOBJ.PAS#L244) |
| 3 | Company bank loan | done |  | Island unchanged | Company bank loan finished its step. |  |  | [`WORLDOBJ.PAS:244`](../../../../src/main/WORLDOBJ.PAS#L244) |
| 4 | Island unchanged | to-construction-placement |  | Construction site to finished building | Enter Construction site to finished building. |  |  | [`WORLDOBJ.PAS:909`](../../../../src/main/WORLDOBJ.PAS#L909) |
| 5 | Construction site to finished building | done |  | Island unchanged | Construction site to finished building finished its step. |  |  | [`WORLDOBJ.PAS:909`](../../../../src/main/WORLDOBJ.PAS#L909) |
| 6 | Island unchanged | to-sabotage-window |  | Sabotage window (TSabowin) | Enter Sabotage window (TSabowin). |  |  | [`SABOTAGE.PAS:335`](../../../../src/main/SABOTAGE.PAS#L335) |
| 7 | Sabotage window (TSabowin) | done |  | Island unchanged | Sabotage window (TSabowin) finished its step. |  |  | [`SABOTAGE.PAS:335`](../../../../src/main/SABOTAGE.PAS#L335) |
| 8 | Island unchanged | to-map-tool-dispatch |  | Map click tool dispatch (German build) | Enter Map click tool dispatch (German build). |  |  | [`SABOTAGE.PAS:654`](../../../../src/main/SABOTAGE.PAS#L654) |
| 9 | Map click tool dispatch (German build) | done |  | Island unchanged | Map click tool dispatch (German build) finished its step. |  |  | [`SABOTAGE.PAS:654`](../../../../src/main/SABOTAGE.PAS#L654) |
| 10 | Island unchanged | to-actor-slot-lifecycle |  | Animated actor slot | Enter Animated actor slot. |  |  | [`ANIM.PAS:218`](../../../../src/main/ANIM.PAS#L218) |
| 11 | Animated actor slot | done |  | Island unchanged | Animated actor slot finished its step. |  |  | [`ANIM.PAS:218`](../../../../src/main/ANIM.PAS#L218) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `to-timed-event-row` | Timed island event (ereignis.dat row) | One row of the timed event table loaded from ereignis.dat: auctions, news items, building offers and island disasters. |
| `to-company-loan` | Company bank loan | A holiday company's bank loan. |
| `to-construction-placement` | Construction site to finished building | A building placed on the island. |
| `to-sabotage-window` | Sabotage window (TSabowin) | The German build's sabotage dialog. |
| `to-map-tool-dispatch` | Map click tool dispatch (German build) | ApplySelectedMapTool routes a click on the island map by MAP.ActiveMapToolMode: raise or lower terrain, demolish, place one of the build kinds, or send the selected sabotage to the hovered tile. |
| `to-actor-slot-lifecycle` | Animated actor slot | One slot of the animated actor table that holds the island's tourists, traffic, boats, whales, floating money numbers and effects. |
| `done` | Part finished | The active part has done its work and returns to the code that called it. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `AdvanceEventActors` | Object Pascal source |  | [`EREIGN.PAS`](../../../../src/main/EREIGN.PAS) |
| `AdvanceTimedEvents` | Object Pascal source |  | [`TIMEEVNT.PAS`](../../../../src/main/TIMEEVNT.PAS) |
| `PlaceConstruction` | Object Pascal source |  | [`WORLDOBJ.PAS`](../../../../src/main/WORLDOBJ.PAS) |
| `ApplySelectedMapTool` | Object Pascal source |  | [`SABOTAGE.PAS`](../../../../src/main/SABOTAGE.PAS) |

## Sub-machines

- [Animated actor slot](actor-slot-lifecycle.md) · One slot of the animated actor table that holds the island's tourists, traffic, boats, whales, floating money numbers and effects. Kind 0 means free. Spawning writes a kind, AdvanceEventActors steps every slot each frame through AdvanceActorSlotState and AdvanceActorEventState, and RemoveActorSlot frees it and clears its tile reservations.
- [Company bank loan](company-loan.md) · A holiday company's bank loan. The player (finance window) or the AI takes or repays one AILoanStep at a time; the loan is capped by FinanceTerms.LoanLimit and the per-period interest charge is recomputed from the balance after every change.
- [Construction site to finished building](construction-placement.md) · A building placed on the island. PlaceConstruction pays for it and turns its footprint into construction site tiles with a pending placement node; when the node's time is up (ABRECHNE.PAS:2105) CompleteTimedPlacement writes the real building tiles, removes the builder actors and frees the node. Palm trees skip the construction site.
- [Map click tool dispatch (German build)](map-tool-dispatch.md) · ApplySelectedMapTool routes a click on the island map by MAP.ActiveMapToolMode: raise or lower terrain, demolish, place one of the build kinds, or send the selected sabotage to the hovered tile. Terrain edits charge the cost and show it as a floating number.
- [Sabotage window (TSabowin)](sabotage-window.md) · The German build's sabotage dialog. The player picks an act of sabotage from the list and presses Apply, which hides the window and switches the map cursor to tool 21 so the next click targets a rival's tile. Close, Cancel, Escape, Space and Alt+F4 return to tool 22. The title bar drags the window.
- [Timed island event (ereignis.dat row)](timed-event-row.md) · One row of the timed event table loaded from ereignis.dat: auctions, news items, building offers and island disasters. Each game tick AdvanceTimedEvents either rolls to start a waiting row inside its tick window or counts a running row towards its completion tick.

## Notes

- This is a map of the parts below it. Parts can be active at the same time in the game; the map follows one at a time.
- Retail editions: German and English. TIMEEVNT is English-only and the SABOTAGE map tools are German-only; HD, HD_WIN32 and MULTIPLAYER branches belong to the experimental builds.
