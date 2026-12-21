# Whale actor

Generated from [`data/objects/whale-actor.json`](../../data/objects/whale-actor.json). Do not edit.

[Atlas](../../README.md) / [objects](README.md) / [Holiday Island](../app/holiday-island.md) / [Island objects and events](objects-overview.md) / [Animated actor slot](actor-slot-lifecycle.md)

A whale in the sea off the island. It animates through a 28 frame cycle; at the start of each cycle it tries to move one tile in the direction set by the map facing, and it disappears when its lifetime runs out or the next tile is not free deep water inside the map.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/whale-actor) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/whale-actor)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 3 (Component) | 2 | 5 | `Slot KindSpecificCounter (frame in life)` |

![Whale actor](../../svg/objects/whale-actor.svg)

```mermaid
stateDiagram-v2
    state "Swimming" as s0
    state "Gone" as s1
    [*] --> s0
    s0 --> s0: frame [!animations_enabled]
    s0 --> s1: frame [counter + 1 ≥ limit]
    s0 --> s0: frame [(counter + 1) % 28 == 0 && probe_inside && prob…]
    s0 --> s1: frame [(counter + 1) % 28 == 0]
    s0 --> s0: frame
    s1 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Swimming |  | initial | The whale animates; its tile in PrimaryActorTileStateMap holds WhaleActorKind. |  |
| Gone |  | final | The slot was removed, the tile state cleared to 255 and the whale count lowered. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Swimming | frame | `!animations_enabled` | Swimming | Animations off: the whale does not advance. |  |  | [`OBJEKT.PAS:662`](../../../../src/main/OBJEKT.PAS#L662) |
| 1 | Swimming | frame | `counter + 1 >= limit` | Gone | Its lifetime is over. | `counter = counter + 1`<br>`whale_count = whale_count - 1` | `RemoveActorSlot` | [`OBJEKT.PAS:682`](../../../../src/main/OBJEKT.PAS#L682) |
| 2 | Swimming | frame | `(counter + 1) % 28 == 0 && probe_inside && probe_open_water` | Swimming | Start of a cycle with open water ahead: the whale moves one tile and splashes if on screen. | `counter = counter + 1`<br>`moves = moves + 1` | `IsPackedPositionVisible` `PlaySoundEffect` | [`OBJEKT.PAS:706`](../../../../src/main/OBJEKT.PAS#L706) |
| 3 | Swimming | frame | `(counter + 1) % 28 == 0` | Gone | Start of a cycle but the tile ahead is land, shallow, occupied or off the map: the whale dives away. | `counter = counter + 1`<br>`whale_count = whale_count - 1` | `RemoveActorSlot` | [`OBJEKT.PAS:713`](../../../../src/main/OBJEKT.PAS#L713) |
| 4 | Swimming | frame |  | Swimming | Mid-cycle frame: the sprite follows the counter. | `counter = counter + 1` |  | [`OBJEKT.PAS:689`](../../../../src/main/OBJEKT.PAS#L689) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `frame` | AdvanceActorSlotState (whale) | One animation frame for this slot. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `animations_enabled` | input | bool | 1 |  | DATEN.ActorProcessingOptions.AnimationsEnabled; when off the whale is frozen. |
| `counter` | output | int | 0 | 0.. | KindSpecificCounter: frames since the whale appeared. |
| `limit` | input | int | 280 | 1.. | KindSpecificLimit: frames the whale lives. |
| `probe_inside` | input | bool | 1 |  | The probe tile is strictly inside 1..LastMapTileIndex-1. |
| `probe_open_water` | input | bool | 1 |  | The probe tile is WaterTerrainKind with slope kind 16 and no actor in the primary tile state map. |
| `visible` | input | bool | 1 |  | IsPackedPositionVisible for the whale: the splash sound only plays on screen. |
| `moves` | output | int | 0 | 0.. | Tiles moved so far (simulator counter, not a game field). |
| `whale_count` | output | int | 1 | 0.. | SpawnedWhaleCount, decremented when a whale is removed. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `AdvanceActorSlotState` | Object Pascal source |  | [`OBJEKT.PAS`](../../../../src/main/OBJEKT.PAS) |

## Notes

- The probe direction is Rotations.Steps[DATEN.MapFacing], so the whale's heading depends on the current view rotation (OBJEKT.PAS:693).
- On removal the code clears the tile state after RemoveActorSlot, using the slot's tile fields that RemoveActorSlot leaves intact (OBJEKT.PAS:684).
