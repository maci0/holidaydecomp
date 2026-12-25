# objects state machines

Generated. Do not edit.

[Atlas](../../README.md) · [Coverage](../../coverage.md)

11 machines, 52 states, 130 transitions. 6 of 6 source files ruled on.

## Hierarchy

- [Island objects and events](objects-overview.md) (dispatcher, level 1, 7 states)
  - [Animated actor slot](actor-slot-lifecycle.md) (lifecycle, level 2, 6 states)
    - [Plane landing, parking and take-off (runway soap)](plane-landing.md) (fsm, level 3, 8 states)
    - [Road vehicle step (kinds 17..22)](road-traffic-step.md) (fsm, level 3, 5 states)
    - [Whale actor](whale-actor.md) (fsm, level 3, 2 states)
  - [Company bank loan](company-loan.md) (fsm, level 2, 2 states)
  - [Construction site to finished building](construction-placement.md) (lifecycle, level 2, 4 states)
  - [Map click tool dispatch (German build)](map-tool-dispatch.md) (dispatcher, level 2, 4 states)
  - [Sabotage window (TSabowin)](sabotage-window.md) (fsm, level 2, 7 states)
  - [Timed island event (ereignis.dat row)](timed-event-row.md) (fsm, level 2, 3 states)
    - [Island disaster (storm surge, earthquake, oil spill)](island-disaster.md) (flags, level 3, 4 states)

## All machines

| Machine | Kind | Level | States | Transitions | Evidence | Summary |
| --- | --- | ---: | ---: | ---: | --- | --- |
| [Animated actor slot](actor-slot-lifecycle.md) | lifecycle | 2 | 6 | 13 | source | One slot of the animated actor table that holds the island's tourists, traffic, boats, whales, floating money numbers and effects. Kind 0 means free. Spawning writes a kind, AdvanceEventActors steps every slot each frame through AdvanceActorSlotState and AdvanceActorEventState, and RemoveActorSlot frees it and clears its tile reservations. |
| [Company bank loan](company-loan.md) | fsm | 2 | 2 | 5 | source | A holiday company's bank loan. The player (finance window) or the AI takes or repays one AILoanStep at a time; the loan is capped by FinanceTerms.LoanLimit and the per-period interest charge is recomputed from the balance after every change. |
| [Construction site to finished building](construction-placement.md) | lifecycle | 2 | 4 | 6 | source | A building placed on the island. PlaceConstruction pays for it and turns its footprint into construction site tiles with a pending placement node; when the node's time is up (ABRECHNE.PAS:2141) CompleteTimedPlacement writes the real building tiles, removes the builder actors and frees the node. Palm trees skip the construction site. |
| [Island disaster (storm surge, earthquake, oil spill)](island-disaster.md) | flags | 3 | 4 | 6 | source | The TerrainEventFlags raised when a kind 2 timed event starts and cleared when it completes. Storm surge redraws the map, the earthquake saves and later restores the main and news window positions (the screen shakes in between), and the oil spill starts and finishes its sound. |
| [Island objects and events](objects-overview.md) | dispatcher | 1 | 7 | 12 | source | Map of the things that live on the island map: animated actors, timed island events and disasters, buildings under construction, company loans, the map click tools and the sabotage window. |
| [Map click tool dispatch (German build)](map-tool-dispatch.md) | dispatcher | 2 | 4 | 13 | source | ApplySelectedMapTool routes a click on the island map by MAP.ActiveMapToolMode: raise or lower terrain, demolish, place one of the build kinds, or send the selected sabotage to the hovered tile. Terrain edits charge the cost and show it as a floating number. |
| [Plane landing, parking and take-off (runway soap)](plane-landing.md) | fsm | 3 | 8 | 20 | source | An aircraft actor (kinds 7, 8, 9 with its shadow at slot + 100) flying to an island airport. It circles through approach selectors 0..24, lands if the event site gate is free, rolls to its stand, waits about 100 frames and climbs out to the nearest map corner. A runway soaped by sabotage makes the landing plane skid off the runway end, explode and demolish the tile ahead. |
| [Road vehicle step (kinds 17..22)](road-traffic-step.md) | fsm | 3 | 5 | 13 | source | A car, bus or other road vehicle on the island roads. Each frame AdvanceEventActors reads the StepAction of the vehicle's frame table row (KindSpecificState, KindSpecificValue): animate, check the lane and try to advance, turn at a junction, or end a path segment. A vehicle whose road vanished explodes; a blocked vehicle honks and has a 1 in 100 chance to vanish. |
| [Sabotage window (TSabowin)](sabotage-window.md) | fsm | 2 | 7 | 20 | source | The German build's sabotage dialog. The player picks an act of sabotage from the list and presses Apply, which hides the window and switches the map cursor to tool 21 so the next click targets a rival's tile. Close, Cancel, Escape, Space and Alt+F4 return to tool 22. The title bar drags the window. |
| [Timed island event (ereignis.dat row)](timed-event-row.md) | fsm | 2 | 3 | 17 | source | One row of the timed event table loaded from ereignis.dat: auctions, news items, building offers and island disasters. Each game tick AdvanceTimedEvents either rolls to start a waiting row inside its tick window or counts a running row towards its completion tick. |
| [Whale actor](whale-actor.md) | fsm | 3 | 2 | 5 | source | A whale in the sea off the island. It animates through a 28 frame cycle; at the start of each cycle it tries to move one tile in the direction set by the map facing, and it disappears when its lifetime runs out or the next tile is not free deep water inside the map. |
