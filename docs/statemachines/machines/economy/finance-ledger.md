# Finance ledger and history

Generated from [`data/economy/finance-ledger.json`](../../data/economy/finance-ledger.json). Do not edit.

[Atlas](../../README.md) / [economy](README.md) / [Holiday Island](../app/holiday-island.md) / [Holiday Island economy overview](economy-overview.md)

AddFinanceAccountValue books amounts into the current year rows of the finance window; RollFinanceAccountValues moves them to the previous year at the new year; RecordFinanceHistorySample appends one point per month to four 120-sample ring buffers (cash minus loans, net worth, class-zero count, rating).

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/finance-ledger) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/finance-ledger)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| flags | 2 (Feature) | 2 | 9 |  |

![Finance ledger and history](../../svg/economy/finance-ledger.svg)

```mermaid
stateDiagram-v2
    state "Tracking" as s0
    state "LAN tracking (experimental)" as s1
    state "any state" as any_state
    [*] --> s0
    s0 --> s0: book [lanMatch == 0]
    s0 --> s1: book [lanMatch != 0]
    s1 --> s1: book
    s0 --> s0: year-end [lanMatch == 0]
    s1 --> s1: year-end
    s0 --> s0: sample [count ＜ 120]
    s0 --> s0: sample [count ≥ 120]
    s1 --> s1: sample [count ＜ 120]
    any_state --> s0: new-game
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Tracking |  | initial | Rows accumulate the year's income and costs; graphs hold up to 120 samples (10 game years). |  |
| LAN tracking (experimental) |  | normal | MULTIPLAYER: bookings go to LanFinanceAccounts[company]; the window shows ActiveCompany's copy. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Tracking | book | `lanMatch == 0` | Tracking | Retail: the amount is added to the window's row. | `current += amount` |  | [`GELDMENU.PAS:753`](../../../../src/main/GELDMENU.PAS#L753) |
| 1 | Tracking | book | `lanMatch != 0` | LAN tracking (experimental) | LAN match: book per company (owner 0 means ActiveCompany). | `current += amount` |  | [`GELDMENU.PAS:747`](../../../../src/main/GELDMENU.PAS#L747) |
| 2 | LAN tracking (experimental) | book |  | LAN tracking (experimental) | Further LAN bookings. | `current += amount` |  | [`GELDMENU.PAS:747`](../../../../src/main/GELDMENU.PAS#L747) |
| 3 | Tracking | year-end | `lanMatch == 0` | Tracking | Totals refreshed, current rows copied to previous and zeroed. | `previous = current`<br>`current = 0` | `RefreshFinanceAccountTotals` `RefreshFinanceTotalsIfVisible` | [`GELDMENU.PAS:1125`](../../../../src/main/GELDMENU.PAS#L1125) |
| 4 | LAN tracking (experimental) | year-end |  | LAN tracking (experimental) | Each LAN company's rows roll; the window reselects ActiveCompany. | `previous = current`<br>`current = 0` | `SelectLanFinanceCompany` | [`GELDMENU.PAS:1116`](../../../../src/main/GELDMENU.PAS#L1116) |
| 5 | Tracking | sample | `count < 120` | Tracking | Ring not full: append. | `count += 1` |  | [`GELDMENU.PAS:1010`](../../../../src/main/GELDMENU.PAS#L1010) |
| 6 | Tracking | sample | `count >= 120` | Tracking | Ring full: overwrite the oldest sample. | `first = (first + 1) % 120` |  | [`GELDMENU.PAS:1012`](../../../../src/main/GELDMENU.PAS#L1012) |
| 7 | LAN tracking (experimental) | sample | `count < 120` | LAN tracking (experimental) | Samples are taken the same way in LAN games. | `count += 1` |  | [`GELDMENU.PAS:1010`](../../../../src/main/GELDMENU.PAS#L1010) |
| 8 | any state | new-game |  | Tracking | New game clears both years (and LanFinanceAccounts in MULTIPLAYER). | `current = 0`<br>`previous = 0` |  | [`GELDMENU.PAS:1087`](../../../../src/main/GELDMENU.PAS#L1087) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `book` | Book amount | Accounting, the annual renovation or an auction calls AddFinanceAccountValue. |
| `year-end` | Year end | RunAnnualAccountingRollover calls RollFinanceAccountValues. |
| `sample` | Monthly sample | Accounting tick 139 calls RecordFinanceHistorySample. |
| `new-game` | New game | ClearFinanceAccountValues zeroes both years. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `current` | output | int | 0 |  | Sum of the current-year AccountValues rows (FinanceAccountPeriodFirst..PeriodLast). |
| `previous` | output | int | 0 |  | FinanceAccountPreviousTotal and the previous-year rows; used by the bankruptcy test. |
| `amount` | input | int | 0 |  | Amount passed to AddFinanceAccountValue (negative for costs). |
| `count` | output | int | 0 | 0..120 | Count of a history ring buffer; grows to 120 then First advances. |
| `first` | output | int | 0 | 0..119 | First index of the history ring buffer. |
| `visible` | input | bool | 0 | 0..1 | Finance window height > 0: totals are redrawn after changes. |
| `lanMatch` | input | bool | 0 | 0..1 | MULTIPLAYER builds only: per-company LanFinanceAccounts replace the window rows. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TGeldmenuform.AddFinanceAccountValue` | Object Pascal source |  | [`GELDMENU.PAS`](../../../../src/main/GELDMENU.PAS) |
| `TGeldmenuform.RollFinanceAccountValues` | Object Pascal source |  | [`GELDMENU.PAS`](../../../../src/main/GELDMENU.PAS) |
| `TGeldmenuform.ClearFinanceAccountValues` | Object Pascal source |  | [`GELDMENU.PAS`](../../../../src/main/GELDMENU.PAS) |
| `TGeldmenuform.RecordFinanceHistorySample` | Object Pascal source |  | [`GELDMENU.PAS`](../../../../src/main/GELDMENU.PAS) |
| `TGeldmenuform.RefreshFinanceTotalsIfVisible` | Object Pascal source |  | [`GELDMENU.PAS`](../../../../src/main/GELDMENU.PAS) |

## Notes

- History graphs 2..5: balance minus loan balance, ComputeActorNetWorth, class-zero count (max rounded to even), rating. Graphs 2 and 3 keep a symmetric min/max around zero.
- Scenario wins 2 and 6 use SumRecentFinanceHistory over these buffers.
- Window state, including the buffers, is saved by WriteFinanceWindowState and read back from MONITOR.PAS:1378.
- One ring buffer is modelled; the source keeps one count and first per graph, all advanced together.
