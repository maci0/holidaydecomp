# Computer company AI task planner

Generated from [`data/world/ai-planning.json`](../../data/world/ai-planning.json). Do not edit.

[Atlas](../../README.md) / [world](README.md) / [Holiday Island](../app/holiday-island.md) / [World and map](world-overview.md)

Run one persistent company task step, with a loan check, randomized redevelopment, and counted waits.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/ai-planning) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/ai-planning)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 2 (Feature) | 4 | 12 |  |

![Computer company AI task planner](../../svg/world/ai-planning.svg)

```mermaid
stateDiagram-v2
    state "Plan" as s0
    state "Build" as s1
    state "Wait" as s2
    state "Redevelop" as s3
    state "any state" as any_state
    [*] --> s0
    s0 --> s2: tick [!bankrupt && loanTrouble && randomRoll ≥ 1]
    s0 --> s3: tick [!bankrupt && randomRoll == 0]
    s0 --> s1: tick [!bankrupt && !loanTrouble && randomRoll ≥ 1]
    s2 --> s2: tick [!bankrupt && waitTicks ＜ 10]
    s2 --> s0: tick [!bankrupt && waitTicks ≥ 10]
    s3 --> s3: tick [!bankrupt && redevelopmentTicks ＜ 1]
    s3 --> s2: tick [!bankrupt && redevelopmentTicks ≥ 1 && !eligib…]
    s3 --> s0: tick [!bankrupt && redevelopmentTicks ≥ 1 && eligible]
    s1 --> s1: tick [!bankrupt && buildTask == 0]
    s1 --> s0: tick [!bankrupt && buildTask == 2]
    s1 --> s2: tick [!bankrupt && buildTask == 4]
    any_state --> any_state: tick [bankrupt]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Plan | `2` | initial | Review loans and decide the next company task. |  |
| Build | `0` | normal | Delegate to the persistent building substate. | [Computer company building](ai-building.md) |
| Wait | `4` | normal | Count this company’s idle steps before reevaluating. |  |
| Redevelop | `5` | normal | Pace the search for a poorly performing property. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Plan | tick | `!bankrupt && loanTrouble && randomRoll >= 1` | Wait | A company in loan trouble usually waits instead of building. |  | `BalanceActorLoans` | [`BAUEN.PAS:1361`](../../../../src/main/BAUEN.PAS#L1361) |
| 1 | Plan | tick | `!bankrupt && randomRoll == 0` | Redevelop | A zero roll chooses redevelopment after the loan check. |  | `BalanceActorLoans` | [`BAUEN.PAS:1358`](../../../../src/main/BAUEN.PAS#L1358) |
| 2 | Plan | tick | `!bankrupt && !loanTrouble && randomRoll >= 1` | Build | Without loan trouble the normal nonzero roll returns to building. |  | `BalanceActorLoans` | [`BAUEN.PAS:1364`](../../../../src/main/BAUEN.PAS#L1364) |
| 3 | Wait | tick | `!bankrupt && waitTicks < 10` | Wait | Count one more wait step for this actor. | `waitTicks += 1` |  | [`BAUEN.PAS:1406`](../../../../src/main/BAUEN.PAS#L1406) |
| 4 | Wait | tick | `!bankrupt && waitTicks >= 10` | Plan | The eleventh wait step sends the company back to planning. | `waitTicks = 0` |  | [`BAUEN.PAS:1407`](../../../../src/main/BAUEN.PAS#L1407) |
| 5 | Redevelop | tick | `!bankrupt && redevelopmentTicks < 1` | Redevelop | Wait until the redevelopment scan is due. | `redevelopmentTicks += 1` |  | [`BAUEN.PAS:1372`](../../../../src/main/BAUEN.PAS#L1372) |
| 6 | Redevelop | tick | `!bankrupt && redevelopmentTicks >= 1 && !eligible` | Wait | Wait if there is no eligible poorly performing property. | `redevelopmentTicks = 0` | `FindLowestEligibleBuildingPercent` | [`BAUEN.PAS:1400`](../../../../src/main/BAUEN.PAS#L1400) |
| 7 | Redevelop | tick | `!bankrupt && redevelopmentTicks >= 1 && eligible` | Plan | Handle the target and return to planning. The action can be an auction attempt or demolition. | `redevelopmentTicks = 0` | `FindLowestEligibleBuildingPercent` `ArmTimedEvent or DemolishTileOrBuilding` | [`BAUEN.PAS:1397`](../../../../src/main/BAUEN.PAS#L1397) |
| 8 | Build | tick | `!bankrupt && buildTask == 0` | Build | Keep the building task when its substate does not change the outer task. |  | `AdvanceActorBuildingState` | [`BAUEN.PAS:1350`](../../../../src/main/BAUEN.PAS#L1350) |
| 9 | Build | tick | `!bankrupt && buildTask == 2` | Plan | Return to planning when the building step signals a planning handoff. |  | `AdvanceActorBuildingState` | [`BAUEN.PAS:1350`](../../../../src/main/BAUEN.PAS#L1350) |
| 10 | Build | tick | `!bankrupt && buildTask == 4` | Wait | Wait when the building choice substate signals no available choice. |  | `AdvanceActorBuildingState` | [`BAUEN.PAS:1350`](../../../../src/main/BAUEN.PAS#L1350) |
| 11 | any state | tick | `bankrupt` | same state | Leave the task and its counters unchanged for a bankrupt company. |  |  | [`BAUEN.PAS:1348`](../../../../src/main/BAUEN.PAS#L1348) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `tick` | Tick | Step this computer company on its next turn in the rotating scheduler. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `bankrupt` | input | bool | 0 |  | Whether the selected actor was issued a bankruptcy event. |
| `loanTrouble` | input | bool | 0 |  | Whether a loan request is flagged and the balance remains negative after loan handling. |
| `randomRoll` | input | int | 1 | 0..999 | Random(100) in loan trouble, otherwise Random(1000). Zero picks redevelopment. |
| `eligible` | input | bool | 0 |  | Whether the redevelopment search found an eligible property. |
| `buildTask` | input | int | 0 | 0 = Build, 2 = Plan, 4 = Wait | Task byte left by the building step. The reset-rooted model uses zero, two or four. |
| `waitTicks` | internal | int | 0 |  | Wait steps elapsed for this actor. |
| `redevelopmentTicks` | internal | int | 0 |  | Steps elapsed since the last redevelopment search. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `StepNextActorTask` | Object Pascal source |  | [`BAUEN.PAS`](../../../../src/main/BAUEN.PAS) |
| `AdvanceActorTaskState` | Object Pascal source |  | [`BAUEN.PAS`](../../../../src/main/BAUEN.PAS) |
| `ResetActorBuildStates` | Object Pascal source |  | [`BAUEN.PAS`](../../../../src/main/BAUEN.PAS) |

## Sub-machines

- [Computer company building](ai-building.md) · Step the persistent per-company building state through island selection, placement retries, and road work.

## Notes

- StepNextActorTask increments TaskIteration before selecting actor 2 plus its remainder modulo the computer opponent count. With no opponents it calls no task.
- This model starts at reset task 2. The task dispatcher also handles byte 1 as another building entry and byte 3 as a sell label. The modeled reset-rooted transitions assign neither byte.
- Redevelopment uses a separate random roll and target checks inside the abstract action.
