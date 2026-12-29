# Rival bankruptcy and wealth milestones

Generated from [`data/economy/rival-bankruptcy-watch.json`](../../data/economy/rival-bankruptcy-watch.json). Do not edit.

[Atlas](../../README.md) / [economy](README.md) / [Holiday Island](../app/holiday-island.md) / [Holiday Island economy overview](economy-overview.md) / [Accounting tick](accounting-tick.md) / [Monthly accounting phases](accounting-month-phases.md)

At tick 100 each rival resort whose net worth fell below -LoanLimit gets a liquidation auction armed once; then the player's net worth arms the first of the 100000, 1000000 and 10000000 milestone news events still pending.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/rival-bankruptcy-watch) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/rival-bankruptcy-watch)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 4 (Micro) | 4 | 10 |  |

![Rival bankruptcy and wealth milestones](../../svg/economy/rival-bankruptcy-watch.svg)

```mermaid
stateDiagram-v2
    state "Tick 100" as s0
    state "Scan rivals" as s1
    state "Wealth milestones" as s2
    state "Phase done" as s3
    [*] --> s0
    s0 --> s3: [lanMatch != 0]
    s0 --> s1: [lanMatch == 0]
    s1 --> s1: next-rival [rivalBroke != 0 && issued == 0]
    s1 --> s1: next-rival [!(rivalBroke != 0 && issued == 0)]
    s1 --> s2
    s2 --> s3: [milestonesOn == 0]
    s2 --> s3: [milestonesOn != 0 && netWorth ＞ 100000 && ev12 …]
    s2 --> s3: [milestonesOn != 0 && netWorth ＞ 1000000 && ev12…]
    s2 --> s3: [milestonesOn != 0 && netWorth ＞ 10000000 && ev1…]
    s2 --> s3: [milestonesOn != 0 && !(netWorth ＞ 100000 && ev1…]
    s3 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Tick 100 |  | initial, choice | Phase 100 entered. |  |
| Scan rivals |  | normal | Rivals 2..ActorCount are tested for bankruptcy. |  |
| Wealth milestones |  | choice | Player net worth thresholds. |  |
| Phase done |  | final | Tick 100 finished. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Tick 100 | automatic | `lanMatch != 0` | Phase done | PLUS (experimental): a LAN match skips the phase. |  |  | [`ABRECHNE.PAS:1865`](../../../../src/main/ABRECHNE.PAS#L1865) |
| 1 | Tick 100 | automatic | `lanMatch == 0` | Scan rivals | Retail path. |  |  | [`ABRECHNE.PAS:1871`](../../../../src/main/ABRECHNE.PAS#L1871) |
| 2 | Scan rivals | next-rival | `rivalBroke != 0 && issued == 0` | Scan rivals | A newly broke rival: a liquidation timed event is armed with price PropertyValue div 5 * 3 + 1000; it later opens auction selector 22. | `issued = 1` | `ArmTimedEvent` | [`ABRECHNE.PAS:1874`](../../../../src/main/ABRECHNE.PAS#L1874) |
| 3 | Scan rivals | next-rival | `!(rivalBroke != 0 && issued == 0)` | Scan rivals | Rival solvent or already handled. |  |  | [`ABRECHNE.PAS:1872`](../../../../src/main/ABRECHNE.PAS#L1872) |
| 4 | Scan rivals | automatic |  | Wealth milestones | All rivals visited. |  |  | [`ABRECHNE.PAS:1881`](../../../../src/main/ABRECHNE.PAS#L1881) |
| 5 | Wealth milestones | automatic | `milestonesOn == 0` | Phase done | Milestones off for this game. |  |  | [`ABRECHNE.PAS:1881`](../../../../src/main/ABRECHNE.PAS#L1881) |
| 6 | Wealth milestones | automatic | `milestonesOn != 0 && netWorth > 100000 && ev12 != 0` | Phase done | Above 100000 with event 12 pending: arm it. |  | `ArmTimedEvent` | [`ABRECHNE.PAS:1887`](../../../../src/main/ABRECHNE.PAS#L1887) |
| 7 | Wealth milestones | automatic | `milestonesOn != 0 && netWorth > 1000000 && ev12 == 0 && ev16 != 0` | Phase done | Event 12 done, above 1000000 with event 16 pending. |  | `ArmTimedEvent` | [`ABRECHNE.PAS:1891`](../../../../src/main/ABRECHNE.PAS#L1891) |
| 8 | Wealth milestones | automatic | `milestonesOn != 0 && netWorth > 10000000 && ev12 == 0 && ev16 == 0 && ev18 != 0` | Phase done | Events 12 and 16 done, above 10000000 with 18 pending. |  | `ArmTimedEvent` | [`ABRECHNE.PAS:1895`](../../../../src/main/ABRECHNE.PAS#L1895) |
| 9 | Wealth milestones | automatic | `milestonesOn != 0 && !(netWorth > 100000 && ev12 != 0) && !(netWorth > 1000000 && ev12 == 0 && ev16 != 0) && !(netWorth > 10000000 && ev12 == 0 && ev16 == 0 && ev18 != 0)` | Phase done | No milestone applies. |  |  | [`ABRECHNE.PAS:1885`](../../../../src/main/ABRECHNE.PAS#L1885) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `next-rival` | Next rival | The loop moves to rival owner 2..ActorCount. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `rivalBroke` | input | bool | 0 | 0..1 | IsActorNewlyBankrupt for the visited rival: net worth < -LoanLimit and no event issued yet. |
| `issued` | output | bool | 0 | 0..1 | BankruptcyEventIssuedBytes[rival]: liquidation already armed. |
| `milestonesOn` | input | bool | 1 | 0..1 | ScenarioStateFlags.CheatUsed = 0 and OwnerColorState.EndingAndFinanceFlags[0] = 0. |
| `netWorth` | input | int | 0 |  | MAP.AccountingTotal = ComputeActorNetWorth(1), the player's net worth. |
| `ev12` | input | bool | 1 | 0..1 | TimedEventTablePtr^[12].StartThreshold = 1: the 100000 milestone is still pending. |
| `ev16` | input | bool | 1 | 0..1 | TimedEventTablePtr^[16].StartThreshold = 1: the 1000000 milestone is still pending. |
| `ev18` | input | bool | 1 | 0..1 | TimedEventTablePtr^[18].StartThreshold = 1: the 10000000 milestone is still pending. |
| `lanMatch` | input | bool | 0 | 0..1 | PLUS builds only: a LAN match is running. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `RunAccountingPhase` | Object Pascal source |  | [`ABRECHNE.PAS`](../../../../src/main/ABRECHNE.PAS) |
| `IsActorNewlyBankrupt` | Object Pascal source |  | [`ABRECHNE.PAS`](../../../../src/main/ABRECHNE.PAS) |
| `ComputeActorPropertyValue` | Object Pascal source |  | [`ABRECHNE.PAS`](../../../../src/main/ABRECHNE.PAS) |

## Notes

- ArmTimedEvent lives in the shared TIMEEVNT unit.
- The milestone tests nest: the higher threshold is checked only in the else branch of a pending lower one, so at most one milestone arms per month.
- The player's own bankruptcy is not handled here; it is a loss condition in scenario-outcome-check.
- The expanded German game (ERWEITERT) arms one liquidation auction for each pass; a second bankrupt rival waits for the next one.
