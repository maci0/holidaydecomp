# Animated actor slot

Generated from [`data/objects/actor-slot-lifecycle.json`](../../data/objects/actor-slot-lifecycle.json). Do not edit.

[Atlas](../../README.md) / [objects](README.md) / [Holiday Island](../app/holiday-island.md) / [Island objects and events](objects-overview.md)

One slot of the animated actor table that holds the island's tourists, traffic, boats, whales, floating money numbers and effects. Kind 0 means free. Spawning writes a kind, AdvanceEventActors steps every slot each frame through AdvanceActorSlotState and AdvanceActorEventState, and RemoveActorSlot frees it and clears its tile reservations.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/actor-slot-lifecycle) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/actor-slot-lifecycle)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| lifecycle | 2 (Feature) | 6 | 13 | `MAP.Slots^[ActorIndex].Kind (0 = free)` |

![Animated actor slot](../../svg/objects/actor-slot-lifecycle.svg)

```mermaid
stateDiagram-v2
    state "Free (Kind 0)" as s0
    state "Floating value (Kind 1)" as s1
    state "Timed effect" as s2
    state "Whale" as s3
    state "Plane" as s4
    state "Road vehicle" as s5
    state "any state" as any_state
    [*] --> s0
    s0 --> s1: spawn-indicator
    s0 --> s2: spawn-effect
    s0 --> s3: spawn-whale
    s1 --> s0: frame [offset_y - 1 == 0]
    s1 --> s1: frame
    s2 --> s0: frame [counter + 1 ≥ limit]
    s2 --> s2: frame
    s3 --> s0: whale-gone
    s0 --> s4: spawn-plane
    s0 --> s5: spawn-vehicle
    s4 --> s0: plane-gone
    s5 --> s0: vehicle-gone
    any_state --> s0: remove
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Free (Kind 0) |  | initial | The slot is unused and can be taken by the next spawn. |  |
| Floating value (Kind 1) |  | normal | A money amount floats up from a map position. |  |
| Timed effect |  | normal | An effect counts frames up to its limit and then frees itself; explosion and demolition sprites follow the counter. |  |
| Whale |  | normal | A whale swims and dives; detailed in the whale machine. | [Whale actor](whale-actor.md) |
| Plane |  | normal | An aircraft flying, landing, parked or taking off; detailed in the plane machine. | [Plane landing, parking and take-off (runway soap)](plane-landing.md) |
| Road vehicle |  | normal | A car or bus on the roads; detailed in the road traffic machine. | [Road vehicle step (kinds 17..22)](road-traffic-step.md) |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Free (Kind 0) | spawn-indicator |  | Floating value (Kind 1) | The first free slot between the reserved slots and ActorSlotHighWaterStart takes the indicator. | `kind = 1`<br>`offset_y = 15` |  | [`ANIM.PAS:218`](../../../../src/main/ANIM.PAS#L218) |
| 1 | Free (Kind 0) | spawn-effect |  | Timed effect | A spawn picks a free slot below 1400 in the high-water range. | `kind = 2`<br>`counter = 0` | `SpawnActorAtPosition` | [`ANIM.PAS:262`](../../../../src/main/ANIM.PAS#L262) |
| 2 | Free (Kind 0) | spawn-whale |  | Whale | A whale spawn takes a free slot. | `kind = 3`<br>`counter = 0` | `SpawnActorAtPosition` | [`ANIM.PAS:262`](../../../../src/main/ANIM.PAS#L262) |
| 3 | Floating value (Kind 1) | frame | `offset_y - 1 == 0` | Free (Kind 0) | The number has risen 15 pixels and disappears. This runs even with animations off. | `offset_y = 0`<br>`kind = 0` | `RemoveActorSlot` | [`OBJEKT.PAS:1550`](../../../../src/main/OBJEKT.PAS#L1550) |
| 4 | Floating value (Kind 1) | frame |  | Floating value (Kind 1) | The number rises one pixel. | `offset_y = offset_y - 1` |  | [`OBJEKT.PAS:1549`](../../../../src/main/OBJEKT.PAS#L1549) |
| 5 | Timed effect | frame | `counter + 1 >= limit` | Free (Kind 0) | The effect has played all its frames. | `counter = counter + 1`<br>`kind = 0` | `RemoveActorSlot` | [`OBJEKT.PAS:1532`](../../../../src/main/OBJEKT.PAS#L1532) |
| 6 | Timed effect | frame |  | Timed effect | Next effect frame. | `counter = counter + 1` |  | [`OBJEKT.PAS:1529`](../../../../src/main/OBJEKT.PAS#L1529) |
| 7 | Whale | whale-gone |  | Free (Kind 0) | The whale machine removed the slot. | `kind = 0` |  | [`OBJEKT.PAS:682`](../../../../src/main/OBJEKT.PAS#L682) |
| 8 | Free (Kind 0) | spawn-plane |  | Plane | With animations on, a plane takes the first free slot in 1400..1500; its shadow uses index + 100. | `kind = 4` | `SpawnActorAtPosition` | [`ANIM.PAS:862`](../../../../src/main/ANIM.PAS#L862) |
| 9 | Free (Kind 0) | spawn-vehicle |  | Road vehicle | A vehicle spawn takes a free slot in the high-water range. | `kind = 5` | `SpawnActorAtPosition` | [`ANIM.PAS:262`](../../../../src/main/ANIM.PAS#L262) |
| 10 | Plane | plane-gone |  | Free (Kind 0) | RemoveActorSlot clears both the plane and its shadow slot. | `kind = 0` |  | [`ANIM.PAS:1056`](../../../../src/main/ANIM.PAS#L1056) |
| 11 | Road vehicle | vehicle-gone |  | Free (Kind 0) | RemoveActorSlot lowers the origin tile counter and clears the transition tile layers. | `kind = 0` |  | [`ANIM.PAS:1069`](../../../../src/main/ANIM.PAS#L1069) |
| 12 | any state | remove |  | Free (Kind 0) | Removal releases tile reservations (origin counters for traffic, tile state maps otherwise) and sets Kind to 0. | `kind = 0`<br>`counter = 0`<br>`offset_y = 0` | `RemoveActorSlot` | [`ANIM.PAS:1094`](../../../../src/main/ANIM.PAS#L1094) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `spawn-indicator` | SpawnFloatingValueIndicator | A cost or income is shown as a number rising from a map position. |
| `spawn-effect` | SpawnActorAtPosition (timed effect kind) | An explosion, demolition dust, tennis players or similar timed effect appears. |
| `spawn-whale` | SpawnActorAtPosition (whale) | A whale surfaces in open water. |
| `frame` | AdvanceEventActors | One animation frame; each slot past LastReservedActorSlot is advanced (SCHIRM.PAS:1416). |
| `whale-gone` | Whale removed | The whale child machine removed its slot. |
| `spawn-plane` | SpawnActorAtPosition (kinds 7..9) | An aircraft and its shadow slot at index + 100 appear on the approach to an airport. |
| `spawn-vehicle` | SpawnActorAtPosition (kinds 17..22) | A road vehicle appears on an island road, linked to its origin tile. |
| `vehicle-gone` | Vehicle removed | The road vehicle exploded, vanished, or was cleared with its origin. |
| `plane-gone` | Plane removed | The plane crashed or was removed together with its shadow slot. |
| `remove` | RemoveActorSlot | Other game code removes the actor, for example when the tile under it is demolished. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `animations_enabled` | input | bool | 1 |  | DATEN.ActorProcessingOptions.AnimationsEnabled: the animation option. When off, the first kind switch in AdvanceActorSlotState is skipped. |
| `offset_y` | output | int | 0 | 0.. | Slot PixelOffsetY. A floating value indicator starts at 15 and rises one pixel per frame. |
| `counter` | output | int | 0 | 0.. | Slot KindSpecificCounter: frames the effect has played. |
| `limit` | input | int | 12 | 1.. | Slot KindSpecificLimit: frames before an effect removes itself. |
| `kind` | output | int | 0 | 0 = free, 1 = floating value indicator | Slot Kind. 0 free, 1 floating value, other values name the actor type. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `SpawnFloatingValueIndicator` | Object Pascal source |  | [`ANIM.PAS`](../../../../src/main/ANIM.PAS) |
| `SpawnActorAtPosition` | Object Pascal source |  | [`ANIM.PAS`](../../../../src/main/ANIM.PAS) |
| `RemoveActorSlot` | Object Pascal source |  | [`ANIM.PAS`](../../../../src/main/ANIM.PAS) |
| `AdvanceActorSlotState` | Object Pascal source |  | [`OBJEKT.PAS`](../../../../src/main/OBJEKT.PAS) |
| `AdvanceEventActors` | Object Pascal source |  | [`EREIGN.PAS`](../../../../src/main/EREIGN.PAS) |

## Sub-machines

- [Plane landing, parking and take-off (runway soap)](plane-landing.md) · An aircraft actor (kinds 7, 8, 9 with its shadow at slot + 100) flying to an island airport. It circles through approach selectors 0..24, lands if the event site gate is free, rolls to its stand, waits about 100 frames and climbs out to the nearest map corner. A runway soaped by sabotage makes the landing plane skid off the runway end, explode and demolish the tile ahead.
- [Road vehicle step (kinds 17..22)](road-traffic-step.md) · A car, bus or other road vehicle on the island roads. Each frame AdvanceEventActors reads the StepAction of the vehicle's frame table row (KindSpecificState, KindSpecificValue): animate, check the lane and try to advance, turn at a junction, or end a path segment. A vehicle whose road vanished explodes; a blocked vehicle honks and has a 1 in 100 chance to vanish.
- [Whale actor](whale-actor.md) · A whale in the sea off the island. It animates through a 28 frame cycle; at the start of each cycle it tries to move one tile in the direction set by the map facing, and it disappears when its lifetime runs out or the next tile is not free deep water inside the map.

## Notes

- kind values 2 and 3 in the simulator are placeholders for 'some timed effect kind' and 'MAP.WhaleActorKind', and 4 and 5 for kinds 7..9 and 17..22; the real kind numbers are table constants.
- Explosion, demolition and kinds 42, 70 advance in the second switch of AdvanceActorSlotState (OBJEKT.PAS:1512), outside the AnimationsEnabled test; tennis (OBJEKT.PAS:664) and the whale are inside it and freeze when animations are off.
- Kinds 43..45 loop their counter instead of being removed (OBJEKT.PAS:1557).
- Vehicles of kinds 7, 8, 9 and the helicopter use a paired slot at index + 100, freed together (ANIM.PAS:1056). Road traffic kinds 17..22 run their own frame table in AdvanceEventActors (EREIGN.PAS:1934); see plane-landing and road-traffic-step.
- The experimental HD_WIN32 build exits the slot search with Break where retail sets the loop variable to the end (ANIM.PAS:227). The experimental MULTIPLAYER build skips AdvanceEventActors on LAN guests (SCHIRM.PAS:1416).
