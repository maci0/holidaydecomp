# Road vehicle step (kinds 17..22)

Generated from [`data/objects/road-traffic-step.json`](../../data/objects/road-traffic-step.json). Do not edit.

[Atlas](../../README.md) / [objects](README.md) / [Holiday Island](../app/holiday-island.md) / [Island objects and events](objects-overview.md) / [Animated actor slot](actor-slot-lifecycle.md)

A car, bus or other road vehicle on the island roads. Each frame AdvanceEventActors reads the StepAction of the vehicle's frame table row (KindSpecificState, KindSpecificValue): animate, check the lane and try to advance, turn at a junction, or end a path segment. A vehicle whose road vanished explodes; a blocked vehicle honks and has a 1 in 100 chance to vanish.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/road-traffic-step) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/road-traffic-step)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 3 (Component) | 5 | 13 | `MAP.ActorFrameTable^[KindSpecificState, KindSpecificValue].StepAction` |

![Road vehicle step (kinds 17..22)](../../svg/objects/road-traffic-step.svg)

```mermaid
stateDiagram-v2
    state "Driving" as s0
    state "Blocked" as s1
    state "Turning" as s2
    state "Exploded" as s3
    state "Vanished" as s4
    [*] --> s0
    s0 --> s0: frame [step_action == 0 || (step_action ≥ 10 && step_…]
    s0 --> s0: frame [step_action == 1 && !lane_ok]
    s0 --> s0: frame [step_action == 1 && !next_blocked]
    s0 --> s1: frame [step_action == 1]
    s1 --> s4: frame [next_blocked && patience != 0 && visible && van…]
    s1 --> s1: frame [next_blocked && patience != 0]
    s1 --> s1: frame [next_blocked]
    s1 --> s0: frame
    s0 --> s2: frame [step_action ≥ 2 && step_action ≤ 9 && turn_pi…]
    s0 --> s0: frame [step_action ≥ 2 && step_action ≤ 9]
    s2 --> s0: frame
    s0 --> s0: frame [step_action == 255 && lane_ok]
    s0 --> s3: frame [step_action == 255]
    s3 --> [*]
    s4 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Driving |  | initial | The vehicle follows its frame table row and moves its sprite. |  |
| Blocked |  | normal | The next tile is taken; the vehicle counts patience down and may honk. |  |
| Turning |  | normal | UpdateActorMotionForTerrain switched it to the turn motion for this junction. |  |
| Exploded |  | final | At a segment end the road ahead was gone: explosion actor spawned and the slot removed. |  |
| Vanished |  | final | Removed by the 1 in 100 roll while honking. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Driving | frame | `step_action == 0 \|\| (step_action >= 10 && step_action <= 13)` | Driving | Animate-only frame. |  | `ANIM.UpdateRoadTrafficSpriteOffsets` | [`EREIGN.PAS:1941`](../../../../src/main/EREIGN.PAS#L1941) |
| 1 | Driving | frame | `step_action == 1 && !lane_ok` | Driving | The road under the vehicle changed: tile layers are cleared and it switches to the matching leave-road state 24..39 at frame 0. | `lost_road = 1` | `ANIM.ClearActorTileLayers` | [`EREIGN.PAS:1949`](../../../../src/main/EREIGN.PAS#L1949) |
| 2 | Driving | frame | `step_action == 1 && !next_blocked` | Driving | Lane free: the next tile is reserved and the vehicle moves on. |  | `ANIM.ReserveNextActorTileState` | [`EREIGN.PAS:2061`](../../../../src/main/EREIGN.PAS#L2061) |
| 3 | Driving | frame | `step_action == 1` | Blocked | Next tile taken. |  |  | [`EREIGN.PAS:2062`](../../../../src/main/EREIGN.PAS#L2062) |
| 4 | Blocked | frame | `next_blocked && patience != 0 && visible && vanish_roll` | Vanished | Honking on screen, the 1 in 100 roll removes the vehicle. | `patience = patience - 1` | `ANIM.PlayActorSoundWithRemovalChance` `ANIM.RemoveActorSlot` | [`EREIGN.PAS:2066`](../../../../src/main/EREIGN.PAS#L2066) |
| 5 | Blocked | frame | `next_blocked && patience != 0` | Blocked | Still blocked: patience drops and the vehicle honks if visible (sound depends on kind). | `patience = patience - 1` | `ANIM.PlayActorSoundWithRemovalChance` | [`EREIGN.PAS:2064`](../../../../src/main/EREIGN.PAS#L2064) |
| 6 | Blocked | frame | `next_blocked` | Blocked | Patience exhausted: the vehicle stays silently. |  |  | [`EREIGN.PAS:2062`](../../../../src/main/EREIGN.PAS#L2062) |
| 7 | Blocked | frame |  | Driving | The tile ahead is free again. |  | `ANIM.ReserveNextActorTileState` | [`EREIGN.PAS:2061`](../../../../src/main/EREIGN.PAS#L2061) |
| 8 | Driving | frame | `step_action >= 2 && step_action <= 9 && turn_piece` | Turning | Junction action with a road piece that allows the turn. |  | `ANIM.UpdateActorMotionForTerrain` `ANIM.UpdateRoadTrafficSpriteOffsets` | [`EREIGN.PAS:2102`](../../../../src/main/EREIGN.PAS#L2102) |
| 9 | Driving | frame | `step_action >= 2 && step_action <= 9` | Driving | Junction action without a turn: the vehicle goes straight. |  | `ANIM.UpdateRoadTrafficSpriteOffsets` | [`EREIGN.PAS:2103`](../../../../src/main/EREIGN.PAS#L2103) |
| 10 | Turning | frame |  | Driving | The turn motion continues as ordinary driving. |  |  | [`EREIGN.PAS:1941`](../../../../src/main/EREIGN.PAS#L1941) |
| 11 | Driving | frame | `step_action == 255 && lane_ok` | Driving | Segment end on a matching road: the next path state comes from TerrainTransitions and the vehicle moves one tile. | `patience = 0` |  | [`EREIGN.PAS:2173`](../../../../src/main/EREIGN.PAS#L2173) |
| 12 | Driving | frame | `step_action == 255` | Exploded | Segment end with no matching road ahead (for example a demolished road): explosion and removal. |  | `ANIM.SpawnActorAtPosition` `ANIM.RemoveActorSlot` | [`EREIGN.PAS:2180`](../../../../src/main/EREIGN.PAS#L2180) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `frame` | AdvanceEventActors (kinds 17..22) | One animation frame of the vehicle with animations enabled. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `step_action` | input | int | 0 | 0 = animate only, 1 = lane check and advance, 2 = junction turn (2..9), 10 = animate only (10..13), 255 = end of path segment | StepAction of the current frame table row. |
| `lane_ok` | input | bool | 1 |  | MatchesActorStepTerrain for the lane direction: the road under the vehicle still matches its path. |
| `next_blocked` | input | bool | 0 |  | IsNextActorStepBlocked: another actor holds the next tile. |
| `turn_piece` | input | bool | 0 |  | At a junction action the road piece index under the vehicle allows this turn and the turn lane is clear. |
| `patience` | output | int | 15 | 0.. | KindSpecificValue while blocked: frames the vehicle waits before giving up its honking; reset to 14 or 15 at segment ends. |
| `vanish_roll` | input | bool | 0 |  | Random(100) = 1 in PlayActorSoundWithRemovalChance: the blocked vehicle disappears. |
| `visible` | input | bool | 1 |  | IsPackedPositionVisible: the vehicle is on screen, so the honk (and the removal roll) runs. |
| `lost_road` | output | bool | 0 |  | The lane check failed and the state switched to the leave-road states 24..39. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `AdvanceEventActors` | Object Pascal source |  | [`EREIGN.PAS`](../../../../src/main/EREIGN.PAS) |
| `MatchesActorStepTerrain` | Object Pascal source |  | [`ANIM.PAS`](../../../../src/main/ANIM.PAS) |
| `IsNextActorStepBlocked` | Object Pascal source |  | [`ANIM.PAS`](../../../../src/main/ANIM.PAS) |
| `ReserveNextActorTileState` | Object Pascal source |  | [`ANIM.PAS`](../../../../src/main/ANIM.PAS) |
| `UpdateActorMotionForTerrain` | Object Pascal source |  | [`ANIM.PAS`](../../../../src/main/ANIM.PAS) |
| `PlayActorSoundWithRemovalChance` | Object Pascal source |  | [`ANIM.PAS`](../../../../src/main/ANIM.PAS) |

## Notes

- Frame table directions 4..7 at a segment end restart a lane state with KindSpecificValue 15 or 14 (EREIGN.PAS:2237); the simulator folds them into the segment-end transition.
- In the waiting state the removal roll in PlayActorSoundWithRemovalChance runs before the sound (ANIM.PAS:2137), and only for vehicles on screen, so off-screen jams never clear this way.
- Origin-linked vehicles release their origin counter on removal (ANIM.PAS:1059).
- The experimental MULTIPLAYER build skips the whole step on LAN guests (SCHIRM.PAS:1416).
