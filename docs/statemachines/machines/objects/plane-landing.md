# Plane landing, parking and take-off (runway soap)

Generated from [`data/objects/plane-landing.json`](../../data/objects/plane-landing.json). Do not edit.

[Atlas](../../README.md) / [objects](README.md) / [Holiday Island](../app/holiday-island.md) / [Island objects and events](objects-overview.md) / [Animated actor slot](actor-slot-lifecycle.md)

An aircraft actor (kinds 7, 8, 9 with its shadow at slot + 100) flying to an island airport. It circles through approach selectors 0..24, lands if the event site gate is free, rolls to its stand, waits about 100 frames and climbs out to the nearest map corner. A runway soaped by sabotage makes the landing plane skid off the runway end, explode and demolish the tile ahead.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/plane-landing) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/plane-landing)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 3 (Component) | 8 | 20 | `Slot KindSpecificSelector` |

![Plane landing, parking and take-off (runway soap)](../../svg/objects/plane-landing.svg)

```mermaid
stateDiagram-v2
    state "Approach (selectors 0..24)" as s0
    state "Descending (26 or 32)" as s1
    state "Rolling out (28 or 33)" as s2
    state "Parked (27 or 35)" as s3
    state "Climbing (29 or 34)" as s4
    state "Departing (30)" as s5
    state "Skidding on soap (61 or 62)" as s6
    state "Crashed" as s7
    [*] --> s0
    s0 --> s0: frame [approach_step + 1 ＜ 24]
    s0 --> s1: frame [site_match && gate_free]
    s0 --> s0: frame [site_match]
    s0 --> s5: frame
    s1 --> s1: frame [above_ground]
    s1 --> s7: frame [!on_airport]
    s1 --> s6: frame [runway_end && soap]
    s1 --> s2: frame [runway_end]
    s1 --> s1: frame
    s2 --> s3: frame [anim_done]
    s2 --> s2: frame
    s3 --> s4: frame [wait + 1 ＞ 100]
    s3 --> s3: frame
    s4 --> s4: frame [!above_ground && ascent_tile]
    s4 --> s4: frame [!above_ground]
    s4 --> s5: frame [elevation + 3 ≥ 220]
    s4 --> s4: frame
    s5 --> s5: frame
    s6 --> s7: frame [anim_done]
    s6 --> s6: frame
    s7 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Approach (selectors 0..24) |  | initial | The plane follows the approach path; the selector advances at each path waypoint. |  |
| Descending (26 or 32) |  | normal | Gate reserved; the plane sinks 3 pixels per frame towards the runway. |  |
| Rolling out (28 or 33) |  | normal | Normal touchdown: the plane taxis to its stand. |  |
| Parked (27 or 35) |  | normal | On the stand; tourists arrive while the wait counter runs. |  |
| Climbing (29 or 34) |  | normal | Take-off run and climb, 3 pixels per frame, heading for the nearest map corner. |  |
| Departing (30) |  | normal | At cruise height 220, or turned away at the gate; flying to the nearest map corner. |  |
| Skidding on soap (61 or 62) |  | normal | The runway was soaped: the plane slides with no braking motion. |  |
| Crashed |  | final | The slot is removed with an explosion; on a soap crash the tile one step ahead is demolished. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Approach (selectors 0..24) | frame | `approach_step + 1 < 24` | Approach (selectors 0..24) | Next waypoint of the approach. | `approach_step = approach_step + 1` |  | [`EREIGN.PAS:1300`](../../../../src/main/EREIGN.PAS#L1300) |
| 1 | Approach (selectors 0..24) | frame | `site_match && gate_free` | Descending (26 or 32) | Final waypoint at a free gate: the gate is reserved and descent begins. | `approach_step = 26` |  | [`EREIGN.PAS:1310`](../../../../src/main/EREIGN.PAS#L1310) |
| 2 | Approach (selectors 0..24) | frame | `site_match` | Approach (selectors 0..24) | Gate taken: the plane goes round and restarts the approach at selector 0. | `approach_step = 0` |  | [`EREIGN.PAS:1320`](../../../../src/main/EREIGN.PAS#L1320) |
| 3 | Approach (selectors 0..24) | frame |  | Departing (30) | Not over an airport gate: the plane gives up and leaves for the nearest corner. |  |  | [`EREIGN.PAS:1334`](../../../../src/main/EREIGN.PAS#L1334) |
| 4 | Descending (26 or 32) | frame | `above_ground` | Descending (26 or 32) | Still above the runway. | `elevation = max(0, elevation - 3)` |  | [`EREIGN.PAS:1639`](../../../../src/main/EREIGN.PAS#L1639) |
| 5 | Descending (26 or 32) | frame | `!on_airport` | Crashed | Ground reached outside an airport: explosion and removal. | `elevation = 0` | `ANIM.SpawnActorAtPosition` `ANIM.RemoveActorSlot` | [`EREIGN.PAS:1721`](../../../../src/main/EREIGN.PAS#L1721) |
| 6 | Descending (26 or 32) | frame | `runway_end && soap` | Skidding on soap (61 or 62) | Touchdown (sound 18) at the runway end of a soaped runway. | `elevation = 0` | `SOUND.HasSabotageKindAtPosition` | [`EREIGN.PAS:1669`](../../../../src/main/EREIGN.PAS#L1669) |
| 7 | Descending (26 or 32) | frame | `runway_end` | Rolling out (28 or 33) | Normal touchdown at the runway end. | `elevation = 0` |  | [`EREIGN.PAS:1681`](../../../../src/main/EREIGN.PAS#L1681) |
| 8 | Descending (26 or 32) | frame |  | Descending (26 or 32) | Touched down on airport ground but not on the runway end variant: elevation is snapped to ground and the plane keeps its selector. | `elevation = 0` |  | [`EREIGN.PAS:1650`](../../../../src/main/EREIGN.PAS#L1650) |
| 9 | Rolling out (28 or 33) | frame | `anim_done` | Parked (27 or 35) | Roll-out animation finished. | `wait = 0` |  | [`EREIGN.PAS:1283`](../../../../src/main/EREIGN.PAS#L1283) |
| 10 | Rolling out (28 or 33) | frame |  | Rolling out (28 or 33) | The plane taxis towards its stand. |  |  | [`EREIGN.PAS:1729`](../../../../src/main/EREIGN.PAS#L1729) |
| 11 | Parked (27 or 35) | frame | `wait + 1 > 100` | Climbing (29 or 34) | After more than 100 frames the plane heads for the nearest map corner. |  | `OBJEKT.GetNearestMapCorner` | [`EREIGN.PAS:1800`](../../../../src/main/EREIGN.PAS#L1800) |
| 12 | Parked (27 or 35) | frame |  | Parked (27 or 35) | Waiting on the stand. | `wait = wait + 1` |  | [`EREIGN.PAS:1254`](../../../../src/main/EREIGN.PAS#L1254) |
| 13 | Climbing (29 or 34) | frame | `!above_ground && ascent_tile` | Climbing (29 or 34) | Lift-off on the ascent tile: the gate and tile are released, sound 24. | `elevation = elevation + 3` |  | [`EREIGN.PAS:1764`](../../../../src/main/EREIGN.PAS#L1764) |
| 14 | Climbing (29 or 34) | frame | `!above_ground` | Climbing (29 or 34) | On the ground but not yet at the ascent tile: the plane keeps rolling. |  |  | [`EREIGN.PAS:1748`](../../../../src/main/EREIGN.PAS#L1748) |
| 15 | Climbing (29 or 34) | frame | `elevation + 3 >= 220` | Departing (30) | Cruise height reached. | `elevation = 220` |  | [`EREIGN.PAS:1783`](../../../../src/main/EREIGN.PAS#L1783) |
| 16 | Climbing (29 or 34) | frame |  | Climbing (29 or 34) | Climbing 3 pixels per frame. | `elevation = elevation + 3` |  | [`EREIGN.PAS:1778`](../../../../src/main/EREIGN.PAS#L1778) |
| 17 | Departing (30) | frame |  | Departing (30) | Flying towards the corner; the exit is handled by code not traced here. |  |  | [`EREIGN.PAS:1254`](../../../../src/main/EREIGN.PAS#L1254) |
| 18 | Skidding on soap (61 or 62) | frame | `anim_done` | Crashed | The skid ends: the soap countdown is shortened, the plane explodes one tile further on and that tile or building is demolished. |  | `SOUND.ShortenRunwaySoapCountdown` `ANIM.SpawnActorAtPosition` `WORLDOBJ.DemolishTileOrBuilding` `ANIM.RemoveActorSlot` | [`EREIGN.PAS:1874`](../../../../src/main/EREIGN.PAS#L1874) |
| 19 | Skidding on soap (61 or 62) | frame |  | Skidding on soap (61 or 62) | Sliding; selectors 61 and 62 have empty arms and wait for the motion range to end. |  |  | [`EREIGN.PAS:1725`](../../../../src/main/EREIGN.PAS#L1725) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `frame` | AdvanceActorEventState (kinds 7..9) | One animation frame of the plane; AnimationsEnabled must be set. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `site_match` | input | bool | 1 |  | MatchesActorEventSite: the plane's origin tile is the gate of an airport building (structure kinds 40..51). |
| `gate_free` | input | bool | 1 |  | PrimaryActorTileStateMap at the origin tile is 255: no other plane holds the gate. |
| `above_ground` | input | bool | 1 |  | ElevationPixels - 3 is still above the ground height of the tile under the plane. |
| `on_airport` | input | bool | 1 |  | The tile under the plane at touchdown is an airport structure (kinds 40..51). |
| `runway_end` | input | bool | 1 |  | The tile's visual variant is the airport's primary or alternate descent variant. |
| `soap` | input | bool | 0 |  | SOUND.HasSabotageKindAtPosition(..., MAP.SabotageRunwaySoap): a rival soaped this runway. |
| `anim_done` | input | bool | 0 |  | The frame counter passed the LastFrame of the current motion range. |
| `wait` | output | int | 0 | 0.. | KindSpecificValue while parked: frames on the stand; take-off starts above 100. |
| `ascent_tile` | input | bool | 1 |  | At ground level on the primary or alternate ascent variant of the runway: the plane lifts off. |
| `elevation` | output | int | 220 | 0..220 | ElevationPixels: height above ground in pixels, cruise height 220. |
| `approach_step` | output | int | 0 | 0..26 | Approach selector 0..24 while circling. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `AdvanceActorEventState` | Object Pascal source |  | [`EREIGN.PAS`](../../../../src/main/EREIGN.PAS) |
| `MatchesActorEventSite` | Object Pascal source |  | [`EREIGN.PAS`](../../../../src/main/EREIGN.PAS) |
| `GetNearestMapCorner` | Object Pascal source |  | [`OBJEKT.PAS`](../../../../src/main/OBJEKT.PAS) |

## Notes

- Selector pairs follow the two runway orientations: 26/28/27/29 and 32/33/35/34; skids are 61 (Motion 0, moves -X) and 62 (Motion 2, moves -Y).
- The soap crash calls DemolishTileOrBuilding with actor 0, so the building one tile past the runway end is destroyed without a company paying (EREIGN.PAS:1874).
- EREIGN.PAS:1535 holds the tile-center branch of the descent and climb handling, reached only on frames where CoordinateFrameBanks^[Motion, KindSpecificValue] equals (UnsignedX = 31, UnsignedY = 15) (EREIGN.PAS:1299); it steps elevation by 3 px and transitions 28 -> 27 / 33 -> 35 without a soap check, while all non-center frames take the else branch at EREIGN.PAS:1629 that checks runway variants and SabotageRunwaySoap.
- Removal after departing (selector 30) is not traced in this slice.
- The spawn sets the first selector from the airport's vehicle row, for example 25 with a random choice of two approach offsets (ANIM.PAS:1008); planes spawn only in slots 1400..1500 and only with animations on (ANIM.PAS:1002).
- Retail and experimental builds share this code; the slot size check (EREIGN.PAS:1239) holds for both.
