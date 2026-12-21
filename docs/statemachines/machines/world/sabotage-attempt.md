# Paid sabotage attempt

Generated from [`data/world/sabotage-attempt.json`](../../data/world/sabotage-attempt.json). Do not edit.

[Atlas](../../README.md) / [world](README.md) / [Holiday Island](../app/holiday-island.md) / [World and map](world-overview.md) / [Sabotage target selection](sabotage-target-selection.md)

Charge the initiator, resolve failure or detection, or attempt to reserve a slot for the action.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/sabotage-attempt) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/sabotage-attempt)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| sequence | 3 (Component) | 7 | 8 |  |

![Paid sabotage attempt](../../svg/world/sabotage-attempt.svg)

```mermaid
stateDiagram-v2
    state "Ready" as s0
    state "Roll" as s1
    state "Failed" as s2
    state "Detected" as s3
    state "Scan" as s4
    state "Queue full" as s5
    state "Queued" as s6
    [*] --> s0
    s0 --> s1: attempt [actor == activeCompany]
    s0 --> s1: attempt [actor != activeCompany]
    s1 --> s2: [attemptRoll ＜ 30 && failureRoll ＜ 50]
    s1 --> s3: [attemptRoll ＜ 30 && failureRoll ≥ 50]
    s1 --> s4: [attemptRoll ≥ 30]
    s4 --> s6: inspect [!used]
    s4 --> s4: inspect [used && slot ＜ 5]
    s4 --> s5: inspect [used && slot == 5]
    s2 --> [*]
    s3 --> [*]
    s5 --> [*]
    s6 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Ready |  | initial | A validated target and the delay are ready for charging. |  |
| Roll |  | choice | The cost is charged and the random outcome is evaluated. |  |
| Failed |  | final | The news reports that the saboteur left the island. |  |
| Detected |  | final | The detected sabotage penalty and kind-specific news are applied. |  |
| Scan |  | normal | Examine a prospective slot in the five-entry sabotage event queue. |  |
| Queue full |  | final | All five slots were occupied and the charge remains on the actor’s balance. |  |
| Queued |  | final | The action is queued with its delay and immediate effects are applied. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ready | attempt | `actor == activeCompany` | Roll | Charge the active company and post the finance and floating-value feedback. | `balanceChange = -cost` | `AdjustActorBalance` `AddFinanceAccountValue` `RefreshFinanceTotalsIfVisible` `SpawnFloatingValueIndicator` | [`SOUND.PAS:858`](../../../../src/main/SOUND.PAS#L858) |
| 1 | Ready | attempt | `actor != activeCompany` | Roll | Charge the initiating company when it differs from the active company. | `balanceChange = -cost` | `AdjustActorBalance` | [`SOUND.PAS:858`](../../../../src/main/SOUND.PAS#L858) |
| 2 | Roll | automatic | `attemptRoll < 30 && failureRoll < 50` | Failed | The failure branch reports that the saboteur left the island. |  | `QueueNewsMessage(NewsSaboteurLeftIsland)` | [`SOUND.PAS:869`](../../../../src/main/SOUND.PAS#L869) |
| 3 | Roll | automatic | `attemptRoll < 30 && failureRoll >= 50` | Detected | The other failure branch invokes the detected sabotage penalty. |  | `ApplyDetectedSabotagePenalty` | [`SOUND.PAS:871`](../../../../src/main/SOUND.PAS#L871) |
| 4 | Roll | automatic | `attemptRoll >= 30` | Scan | A successful roll starts a search from the first event slot. | `slot = 1` |  | [`SOUND.PAS:875`](../../../../src/main/SOUND.PAS#L875) |
| 5 | Scan | inspect | `!used` | Queued | Use the first free slot, record actor, target owner, kind, location and delay, then apply the immediate effect. | `queued = 1` | `ApplySuccessfulSabotageEffects` | [`SOUND.PAS:879`](../../../../src/main/SOUND.PAS#L879) |
| 6 | Scan | inspect | `used && slot < 5` | Scan | Skip an occupied slot and check the next queue entry. | `slot += 1` |  | [`SOUND.PAS:889`](../../../../src/main/SOUND.PAS#L889) |
| 7 | Scan | inspect | `used && slot == 5` | Queue full | When every slot is full, report that the saboteur left and keep the original charge. | `slot += 1` | `QueueNewsMessage(NewsSaboteurLeftIsland)` | [`SOUND.PAS:891`](../../../../src/main/SOUND.PAS#L891) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `attempt` | Attempt | Start the paid attempt for the validated tile. |
| `inspect` | Inspect | Supply occupancy for the current event slot. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `actor` | input | int | 1 |  | Company that pays for the sabotage attempt. |
| `activeCompany` | input | int | 1 |  | Local active company whose finance view gets bookkeeping feedback. |
| `cost` | input | int | 0 |  | Money subtracted for this validated action. |
| `balanceChange` | output | int | 0 |  | Signed debit already made before any failure or queue check. |
| `attemptRoll` | input | int | 30 | 0..99 | First Random(100) result. Below thirty uses the failure branch. |
| `failureRoll` | input | int | 0 | 0..99 | Second Random(100) result when the first roll failed. At least fifty invokes detection. |
| `slot` | internal | int | 1 |  | Index being inspected in the five-entry queue. |
| `used` | input | bool | 0 |  | Whether the current queue slot is occupied. |
| `queued` | output | bool | 0 |  | Whether an event slot was allocated for this action. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `ChargeAndAttemptSabotage` | Object Pascal source |  | [`SOUND.PAS`](../../../../src/main/SOUND.PAS) |
| `ApplySuccessfulSabotageEffects` | Object Pascal source |  | [`SOUND.PAS`](../../../../src/main/SOUND.PAS) |
| `ApplyDetectedSabotagePenalty` | Object Pascal source |  | [`SOUND.PAS`](../../../../src/main/SOUND.PAS) |

## Notes

- The debit remains on both random failure branches and when the queue is full. The detected penalty can affect the balance independently of this initial debit. Immediate and delayed effects depend on the kind.
