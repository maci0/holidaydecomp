# Annual accounting rollover

Generated from [`data/economy/accounting-annual-rollover.json`](../../data/economy/accounting-annual-rollover.json). Do not edit.

[Atlas](../../README.md) / [economy](README.md) / [Holiday Island](../app/holiday-island.md) / [Holiday Island economy overview](economy-overview.md) / [Accounting tick](accounting-tick.md)

On January 1 RunAnnualAccountingRollover moves this year's finance rows to last year, optionally opens the finance window on tab 1, charges renovation for buildings whose owner's renovation period divides the year, and raises the loan limit by difficulty.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/accounting-annual-rollover) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/accounting-annual-rollover)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| sequence | 3 (Component) | 6 | 11 |  |

![Annual accounting rollover](../../svg/economy/accounting-annual-rollover.svg)

```mermaid
stateDiagram-v2
    state "Roll finance rows" as s0
    state "Open finance tab 1" as s1
    state "Walk buildings" as s2
    state "Renovate" as s3
    state "Raise loan limit" as s4
    state "Year closed" as s5
    [*] --> s0
    s0 --> s1: [showFinance != 0]
    s0 --> s2: [showFinance == 0]
    s1 --> s2
    s2 --> s3: next-building [renovationDue != 0]
    s2 --> s2: next-building [renovationDue == 0]
    s3 --> s2: [ownedByPlayer != 0]
    s3 --> s2: [ownedByPlayer == 0]
    s2 --> s4
    s4 --> s5: [difficulty == 0]
    s4 --> s5: [difficulty == 1]
    s4 --> s5: [difficulty == 2]
    s5 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Roll finance rows |  | initial | RollFinanceAccountValues copies current rows to the previous-year rows and zeroes the current ones. |  |
| Open finance tab 1 |  | normal | OpenFinanceView(1) shows the finance window when the new-year option is on. |  |
| Walk buildings |  | normal | Both building lists are visited; due buildings are renovated. |  |
| Renovate |  | normal | Condition returns to 127; the player's own buildings pay ComputeBuildingRepairCost. |  |
| Raise loan limit |  | normal | LoanLimit grows by 100000, 50000 or 10000 by difficulty. |  |
| Year closed |  | final | Rollover returns to DispatchAccountingTick. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Roll finance rows | automatic | `showFinance != 0` | Open finance tab 1 | The finance window is shown on tab 1 at the new year. |  | `GELDMENU.RollFinanceAccountValues` `GELDMENU.OpenFinanceView` | [`ABRECHNE.PAS:1985`](../../../../src/main/ABRECHNE.PAS#L1985) |
| 1 | Roll finance rows | automatic | `showFinance == 0` | Walk buildings | The option is off; no window opens. |  | `GELDMENU.RollFinanceAccountValues` | [`ABRECHNE.PAS:1985`](../../../../src/main/ABRECHNE.PAS#L1985) |
| 2 | Open finance tab 1 | automatic |  | Walk buildings | Start at the first building list. |  |  | [`ABRECHNE.PAS:1987`](../../../../src/main/ABRECHNE.PAS#L1987) |
| 3 | Walk buildings | next-building | `renovationDue != 0` | Renovate | Renovation is due for this building. |  |  | [`ABRECHNE.PAS:1991`](../../../../src/main/ABRECHNE.PAS#L1991) |
| 4 | Walk buildings | next-building | `renovationDue == 0` | Walk buildings | Not due; skip the building. |  |  | [`ABRECHNE.PAS:1991`](../../../../src/main/ABRECHNE.PAS#L1991) |
| 5 | Renovate | automatic | `ownedByPlayer != 0` | Walk buildings | Player-owned: balance and finance PeriodLast row are charged; condition resets. | `condition = 127` | `WORLDOBJ.AdjustActorBalance` `GELDMENU.AddFinanceAccountValue` | [`ABRECHNE.PAS:1998`](../../../../src/main/ABRECHNE.PAS#L1998) |
| 6 | Renovate | automatic | `ownedByPlayer == 0` | Walk buildings | Rival-owned: renovated for free, condition resets. | `condition = 127` |  | [`ABRECHNE.PAS:2003`](../../../../src/main/ABRECHNE.PAS#L2003) |
| 7 | Walk buildings | automatic |  | Raise loan limit | Both lists done. |  |  | [`ABRECHNE.PAS:2027`](../../../../src/main/ABRECHNE.PAS#L2027) |
| 8 | Raise loan limit | automatic | `difficulty == 0` | Year closed | Easy adds 100000. | `loanLimit += 100000` |  | [`ABRECHNE.PAS:2028`](../../../../src/main/ABRECHNE.PAS#L2028) |
| 9 | Raise loan limit | automatic | `difficulty == 1` | Year closed | Normal adds 50000. | `loanLimit += 50000` |  | [`ABRECHNE.PAS:2029`](../../../../src/main/ABRECHNE.PAS#L2029) |
| 10 | Raise loan limit | automatic | `difficulty == 2` | Year closed | Hard adds 10000. | `loanLimit += 10000` |  | [`ABRECHNE.PAS:2030`](../../../../src/main/ABRECHNE.PAS#L2030) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `next-building` | Next building | The cursor moves to the next node in the first or second building list. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `showFinance` | input | bool | 0 | 0..1 | DATEN.GameFeatureFlags[4]: option to show the finance window at the new year. |
| `difficulty` | input | int | 0 | 0 = easy, 1 = normal, 2 = hard | DATEN.EconomyDifficulty: 0 easy, 1 normal, 2 hard. |
| `loanLimit` | output | int | 0 |  | MAP.FinanceTerms.LoanLimit: how far net worth may fall below zero before bankruptcy. |
| `renovationDue` | input | bool | 0 | 0..1 | 1 when a visited building's owner has a renovation period > 0 that divides the calendar year. |
| `ownedByPlayer` | input | bool | 0 | 0..1 | 1 when the building belongs to owner 1 (retail) or a human company (MULTIPLAYER). |
| `condition` | output | int | 64 | 0..127 | Building Condition byte; a renovation resets it to 127. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `RunAnnualAccountingRollover` | Object Pascal source |  | [`ABRECHNE.PAS`](../../../../src/main/ABRECHNE.PAS) |
| `ComputeBuildingRepairCost` | Object Pascal source |  | [`ABRECHNE.PAS`](../../../../src/main/ABRECHNE.PAS) |
| `TGeldmenuform.RollFinanceAccountValues` | Object Pascal source |  | [`GELDMENU.PAS`](../../../../src/main/GELDMENU.PAS) |

## Findings

Differences between the shipped program and the recovered Pascal source.

- Rival resorts renovate for free at the new year (ABRECHNE.PAS:1995 charges only the player).

## Notes

- Rival buildings get Condition 127 without paying: only the player's (or, in MULTIPLAYER, any human company's) balance is charged.
- The renovation period table is indexed by owner id; Win16 reaches it through PadData1200_00CA, HD_WIN32 through RenovationPeriods. The period values come from the cycle tables the finance window steps through (finance-actions).
