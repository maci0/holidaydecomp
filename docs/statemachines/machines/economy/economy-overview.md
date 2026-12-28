# Holiday Island economy overview

Generated from [`data/economy/economy-overview.json`](../../data/economy/economy-overview.json). Do not edit.

[Atlas](../../README.md) / [economy](README.md) / [Holiday Island](../app/holiday-island.md)

Money on the island: the accounting clock that books resort income and costs each month (ABRECHNE), auctions for landmarks and rival resorts (AUKTION), and the finance window with loans, advertising, renovation and history graphs (GELDMENU).

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/economy-overview) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/economy-overview)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| dispatcher | 1 (Slice overview) | 5 | 8 |  |

![Holiday Island economy overview](../../svg/economy/economy-overview.svg)

```mermaid
stateDiagram-v2
    direction LR
    state "Island economy at rest" as s0
    state "Accounting tick" as s1
    state "Auction window" as s2
    state "Finance window" as s3
    state "Finance ledger and history" as s4
    [*] --> s0
    s0 --> s1: to-accounting-tick
    s1 --> s0: done
    s0 --> s2: to-auction-lifecycle
    s2 --> s0: done
    s0 --> s3: to-finance-window
    s3 --> s0: done
    s0 --> s4: to-finance-ledger
    s4 --> s0: done
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Island economy at rest |  | initial | No accounting step, auction or finance window action is running; the resort game continues on the map. |  |
| Accounting tick |  | normal | Per-tick accounting clock: daily construction countdowns, the monthly phase counter, the January rollover and the scenario check. | [Accounting tick](accounting-tick.md) |
| Auction window |  | normal | Auction from scheduling through the bidding window to settlement or the computer-only resolution. | [Auction lifecycle](auction-lifecycle.md) |
| Finance window |  | normal | The finance (Geldmenu) window: open, collapsed while dragged, tab selection and closing. | [Finance window](finance-window.md) |
| Finance ledger and history |  | normal | Current and previous year account rows and the 120-sample history graphs shown in the finance window. | [Finance ledger and history](finance-ledger.md) |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Island economy at rest | to-accounting-tick |  | Accounting tick | The main screen animation timer has counted GameSpeedPeriod ticks and calls DispatchAccountingTick. |  |  | [`SCHIRM.PAS:1412`](../../../../src/main/SCHIRM.PAS#L1412) |
| 1 | Accounting tick | done |  | Island economy at rest | Accounting tick has finished its step and control returns to the caller. |  |  | [`ABRECHNE.PAS:2192`](../../../../src/main/ABRECHNE.PAS#L2192) |
| 2 | Island economy at rest | to-auction-lifecycle |  | Auction window | A timed event in TIMEEVNT calls ScheduleAuction for a landmark, resort or bankrupt rival. |  |  | [`AUKTION.PAS:302`](../../../../src/main/AUKTION.PAS#L302) |
| 3 | Auction window | done |  | Island economy at rest | Auction window has finished its step and control returns to the caller. |  |  | [`AUKTION.PAS:237`](../../../../src/main/AUKTION.PAS#L237) |
| 4 | Island economy at rest | to-finance-window |  | Finance window | The player presses the finance mode button, or the January rollover opens tab 1. |  |  | [`MODEBAR.PAS:239`](../../../../src/main/MODEBAR.PAS#L239) |
| 5 | Finance window | done |  | Island economy at rest | Finance window has finished its step and control returns to the caller. |  |  | [`GELDMENU.PAS:1410`](../../../../src/main/GELDMENU.PAS#L1410) |
| 6 | Island economy at rest | to-finance-ledger |  | Finance ledger and history | Accounting or an auction books an amount, the year rolls over, or the month ends at tick 139. |  |  | [`ABRECHNE.PAS:2053`](../../../../src/main/ABRECHNE.PAS#L2053) |
| 7 | Finance ledger and history | done |  | Island economy at rest | Finance ledger and history has finished its step and control returns to the caller. |  |  | [`GELDMENU.PAS:1252`](../../../../src/main/GELDMENU.PAS#L1252) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `to-accounting-tick` | Accounting tick | The main screen animation timer has counted GameSpeedPeriod ticks and calls DispatchAccountingTick. |
| `to-auction-lifecycle` | Auction window | A timed event in TIMEEVNT calls ScheduleAuction for a landmark, resort or bankrupt rival. |
| `to-finance-window` | Finance window | The player presses the finance mode button, or the January rollover opens tab 1. |
| `to-finance-ledger` | Finance ledger and history | Accounting or an auction books an amount, the year rolls over, or the month ends at tick 139. |
| `done` | Part finished | The active part has done its work and returns to the code that called it. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `DispatchAccountingTick` | Object Pascal source |  | [`ABRECHNE.PAS`](../../../../src/main/ABRECHNE.PAS) |
| `ScheduleAuction` | Object Pascal source |  | [`AUKTION.PAS`](../../../../src/main/AUKTION.PAS) |
| `TGeldmenuform.OpenFinanceView` | Object Pascal source |  | [`GELDMENU.PAS`](../../../../src/main/GELDMENU.PAS) |
| `TGeldmenuform.CloseFinanceWindow` | Object Pascal source |  | [`GELDMENU.PAS`](../../../../src/main/GELDMENU.PAS) |
| `TGeldmenuform.AddFinanceAccountValue` | Object Pascal source |  | [`GELDMENU.PAS`](../../../../src/main/GELDMENU.PAS) |
| `TGeldmenuform.RollFinanceAccountValues` | Object Pascal source |  | [`GELDMENU.PAS`](../../../../src/main/GELDMENU.PAS) |

## Sub-machines

- [Accounting tick](accounting-tick.md) · DispatchAccountingTick runs once per GameSpeedPeriod animation ticks. A calendar day change only advances construction countdowns; every other call increments the monthly Tick counter, resets it on day 1, runs the January rollover and scenario check, and hands Tick to RunAccountingPhase.
- [Auction lifecycle](auction-lifecycle.md) · A timed event schedules an auction for a landmark, a resort or a bankrupt rival. Timer2 waits until no news speech is open, then BeginAuction either resolves a computer-only resort sale or opens the auction window. Passing or closing hands the lot to the computer bidders; a hammer fall settles with the high bidder.
- [Finance ledger and history](finance-ledger.md) · AddFinanceAccountValue books amounts into the current year rows of the finance window; RollFinanceAccountValues moves them to the previous year at the new year; RecordFinanceHistorySample appends one point per month to four 120-sample ring buffers (cash minus loans, net worth, class-zero count, rating).
- [Finance window](finance-window.md) · The Geldmenu window is hidden by height 0 and shown by OpenFinanceView. Six tabs (FinanceViewMode 0..5) switch by menu items 9..14, keys 1..6 and the arrow keys; dragging the title collapses the window to 16 pixels; the close item, Return, Escape or Alt+F4 close it.

## Notes

- A map of the parts below it. The accounting tick, an open auction and the finance window can all be active in the game at once; the map follows one at a time.
- Retail means the Win16 games: German in 1996 (MAIN), English and German in 1997 (ENGLISH and ERWEITERT, which share EXPANDED). Code under {$IFDEF PLUS} or {$IFDEF WIN32} belongs to the experimental Plus and Win32 builds of this reconstruction and is not part of a retail EXE.
