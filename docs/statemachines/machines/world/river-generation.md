# River generation

Generated from [`data/world/river-generation.json`](../../data/world/river-generation.json). Do not edit.

[Atlas](../../README.md) / [world](README.md) / [Holiday Island](../app/holiday-island.md) / [World and map](world-overview.md) / [Terrain generation](terrain-generation.md)

Place one river source and extend the channel until it reaches zero height or fails.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/river-generation) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/river-generation)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| sequence | 3 (Component) | 5 | 8 |  |

![River generation](../../svg/world/river-generation.svg)

```mermaid
stateDiagram-v2
    state "Ready" as s0
    state "Source" as s1
    state "Channel" as s2
    state "Discard" as s3
    state "Finished" as s4
    [*] --> s0
    s0 --> s1: attempt [candidate]
    s0 --> s4: attempt [!candidate]
    s1 --> s2: place [result == 0]
    s1 --> s4: place [result != 0]
    s2 --> s2: advance [result == 0 && height != 0]
    s2 --> s4: advance [result == 0 && height == 0]
    s2 --> s3: advance [result != 0]
    s3 --> s4
    s4 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Ready |  | initial | A single requested river attempt is ready to start. |  |
| Source |  | normal | A candidate cell is available for the source pair. |  |
| Channel |  | normal | The placed source pair is ready for a downstream step. |  |
| Discard |  | normal | An advance failed after source placement. |  |
| Finished |  | final | This river attempt has returned to its caller. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ready | attempt | `candidate` | Source | A usable candidate lets the generator try to place its source pair. |  | `ChooseRiverSourceCandidate` | [`MAP.PAS:2939`](../../../../src/main/MAP.PAS#L2939) |
| 1 | Ready | attempt | `!candidate` | Finished | Skip this river when source selection finds no candidate. |  | `ChooseRiverSourceCandidate` | [`MAP.PAS:2939`](../../../../src/main/MAP.PAS#L2939) |
| 2 | Source | place | `result == 0` | Channel | Begin downstream extension when source placement succeeds. |  | `PlaceRiverSourcePair` | [`MAP.PAS:2942`](../../../../src/main/MAP.PAS#L2942) |
| 3 | Source | place | `result != 0` | Finished | Return after a source placement failure. |  | `PlaceRiverSourcePair` | [`MAP.PAS:2942`](../../../../src/main/MAP.PAS#L2942) |
| 4 | Channel | advance | `result == 0 && height != 0` | Channel | Keep extending while the downstream cell is above zero. |  | `AdvanceRiverOneTile` `GetMaxCellHeight` | [`MAP.PAS:2946`](../../../../src/main/MAP.PAS#L2946) |
| 5 | Channel | advance | `result == 0 && height == 0` | Finished | Keep the channel when it reaches zero height without error. |  | `AdvanceRiverOneTile` `GetMaxCellHeight` | [`MAP.PAS:2946`](../../../../src/main/MAP.PAS#L2946) |
| 6 | Channel | advance | `result != 0` | Discard | A failed advance requires erasing the channel, even at zero height. |  | `AdvanceRiverOneTile` `GetMaxCellHeight` | [`MAP.PAS:2947`](../../../../src/main/MAP.PAS#L2947) |
| 7 | Discard | automatic |  | Finished | Erase the failed river using the cell and direction left by the advance. |  | `EraseFailedRiver` | [`MAP.PAS:2948`](../../../../src/main/MAP.PAS#L2948) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `attempt` | Attempt | Run the source selection for one river. |
| `place` | Place | Supply the result of placing the two source cells. |
| `advance` | Advance | Supply status and height after advancing the river by one tile. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `candidate` | input | bool | 1 |  | Whether source selection found an eligible cell. |
| `result` | input | int | 0 |  | Status of the current source placement or downstream advance. Zero means success. |
| `height` | input | int | 0 |  | Maximum corner height of the cell after an advance. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `GenerateSingleRiver` | Object Pascal source |  | [`MAP.PAS`](../../../../src/main/MAP.PAS) |
| `GenerateRivers` | Object Pascal source |  | [`MAP.PAS`](../../../../src/main/MAP.PAS) |

## Notes

- GenerateRivers reruns this sequence for each requested attempt. Geometry and random selection stay inside the called routines.
