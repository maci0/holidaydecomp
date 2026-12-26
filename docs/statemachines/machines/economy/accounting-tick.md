# Accounting tick

Generated from [`data/economy/accounting-tick.json`](../../data/economy/accounting-tick.json). Do not edit.

[Atlas](../../README.md) / [economy](README.md) / [Holiday Island](../app/holiday-island.md) / [Holiday Island economy overview](economy-overview.md)

DispatchAccountingTick runs once per GameSpeedPeriod animation ticks. A calendar day change only advances construction countdowns; every other call increments the monthly Tick counter, resets it on day 1, runs the January rollover and scenario check, and hands Tick to RunAccountingPhase.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/accounting-tick) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/accounting-tick)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 2 (Feature) | 9 | 14 | `AccountingClock.Tick` |

![Accounting tick](../../svg/economy/accounting-tick.svg)

```mermaid
stateDiagram-v2
    state "Waiting for timer" as s0
    state "Day changed?" as s1
    state "Construction countdowns" as s2
    state "Count tick" as s3
    state "January?" as s4
    state "Annual rollover" as s5
    state "Scenario check due?" as s6
    state "Scenario check" as s7
    state "Run phase Tick" as s8
    state "any state" as any_state
    [*] --> s0
    s0 --> s1: accounting-timer
    s1 --> s2: [day != dayMark]
    s2 --> s0
    s1 --> s3: [day == dayMark]
    s3 --> s4: [tick ＞ 12 && day == 1]
    s3 --> s6: [!(tick ＞ 12 && day == 1)]
    s4 --> s5: [month == 1]
    s4 --> s6: [month != 1]
    s5 --> s6
    s6 --> s7: [month == 1 && tick == 5]
    s6 --> s8: [!(month == 1 && tick == 5)]
    s7 --> s8
    s8 --> s0
    any_state --> s2: day-changed
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Waiting for timer |  | initial | Between calls; the main screen counts animation ticks in AccountingTicks. |  |
| Day changed? |  | choice | Compares the calendar day with AccountingClock.DayMark. |  |
| Construction countdowns |  | normal | AdvancePlacementCountdowns decrements each pending placement; those at zero complete via WORLDOBJ.CompleteTimedPlacement and close an info box over their footprint. |  |
| Count tick |  | normal | Tick was incremented; checks for the day-1 reset. |  |
| January? |  | choice | Tick was reset on day 1; in January the annual rollover runs. |  |
| Annual rollover |  | normal | RunAnnualAccountingRollover. | [Annual accounting rollover](accounting-annual-rollover.md) |
| Scenario check due? |  | choice | January and Tick = 5 trigger CheckScenarioOutcome. |  |
| Scenario check |  | normal | CheckScenarioOutcome. | [Scenario outcome check](scenario-outcome-check.md) |
| Run phase Tick |  | normal | RunAccountingPhase(Tick) performs the step scheduled for this tick. | [Monthly accounting phases](accounting-month-phases.md) |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Waiting for timer | accounting-timer |  | Day changed? | The accounting timer fires. |  |  | [`SCHIRM.PAS:1341`](../../../../src/main/SCHIRM.PAS#L1341) |
| 1 | Day changed? | automatic | `day != dayMark` | Construction countdowns | A new day: countdowns advance and no phase runs on this call. |  | `AdvancePlacementCountdowns` | [`ABRECHNE.PAS:2095`](../../../../src/main/ABRECHNE.PAS#L2095) |
| 2 | Construction countdowns | automatic |  | Waiting for timer | DayMark takes the current day. | `dayMark = day` |  | [`ABRECHNE.PAS:2099`](../../../../src/main/ABRECHNE.PAS#L2099) |
| 3 | Day changed? | automatic | `day == dayMark` | Count tick | Same day: Tick is incremented. | `tick += 1` |  | [`ABRECHNE.PAS:2103`](../../../../src/main/ABRECHNE.PAS#L2103) |
| 4 | Count tick | automatic | `tick > 12 && day == 1` | January? | After more than 12 calls on day 1 Tick resets to 0, so each month starts at Tick 0. | `tick = 0` |  | [`ABRECHNE.PAS:2106`](../../../../src/main/ABRECHNE.PAS#L2106) |
| 5 | Count tick | automatic | `!(tick > 12 && day == 1)` | Scenario check due? | No reset on this call. |  |  | [`ABRECHNE.PAS:2104`](../../../../src/main/ABRECHNE.PAS#L2104) |
| 6 | January? | automatic | `month == 1` | Annual rollover | January 1: the year closes. |  | `RunAnnualAccountingRollover` | [`ABRECHNE.PAS:2107`](../../../../src/main/ABRECHNE.PAS#L2107) |
| 7 | January? | automatic | `month != 1` | Scenario check due? | Any other month: no rollover. |  |  | [`ABRECHNE.PAS:2107`](../../../../src/main/ABRECHNE.PAS#L2107) |
| 8 | Annual rollover | automatic |  | Scenario check due? | Rollover finished. |  |  | [`ABRECHNE.PAS:2109`](../../../../src/main/ABRECHNE.PAS#L2109) |
| 9 | Scenario check due? | automatic | `month == 1 && tick == 5` | Scenario check | January at Tick 5: the win and loss conditions are checked once a year. |  | `CheckScenarioOutcome` | [`ABRECHNE.PAS:2109`](../../../../src/main/ABRECHNE.PAS#L2109) |
| 10 | Scenario check due? | automatic | `!(month == 1 && tick == 5)` | Run phase Tick | Not the yearly check tick. |  | `RunAccountingPhase` | [`ABRECHNE.PAS:2110`](../../../../src/main/ABRECHNE.PAS#L2110) |
| 11 | Scenario check | automatic |  | Run phase Tick | Phase 5 runs after the scenario check. |  | `RunAccountingPhase` | [`ABRECHNE.PAS:2110`](../../../../src/main/ABRECHNE.PAS#L2110) |
| 12 | Run phase Tick | automatic |  | Waiting for timer | RunAccountingPhase returns. |  |  | [`ABRECHNE.PAS:2111`](../../../../src/main/ABRECHNE.PAS#L2111) |
| 13 | any state | day-changed |  | Construction countdowns | The calendar day moved on. |  |  | [`ABRECHNE.PAS:2095`](../../../../src/main/ABRECHNE.PAS#L2095) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `accounting-timer` | Accounting timer fires | AnimationsTimerTimer reached GameSpeedPeriod ticks and called DispatchAccountingTick. |
| `day-changed` | New calendar day seen | The calendar day differs from the stored DayMark. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `day` | input | int | 1 | 1..31 | Calendar day of month from GetCalendarDay. |
| `month` | input | int | 1 | 1..12 | Calendar month from GetCalendarMonth; 1 is January. |
| `dayMark` | internal | int | 0 | 0..31 | AccountingClock.DayMark: the day seen by the last day-change call (saved with the game). |
| `tick` | output | int | 0 | 0..65535 | AccountingClock.Tick: calls since the counter last reset on day 1; RunAccountingPhase uses it as the phase number. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `DispatchAccountingTick` | Object Pascal source |  | [`ABRECHNE.PAS`](../../../../src/main/ABRECHNE.PAS) |
| `AdvancePlacementCountdowns` | Object Pascal source |  | [`ABRECHNE.PAS`](../../../../src/main/ABRECHNE.PAS) |
| `THauptschirm.AnimationsTimerTimer` | Object Pascal source |  | [`SCHIRM.PAS`](../../../../src/main/SCHIRM.PAS) |

## Sub-machines

- [Annual accounting rollover](accounting-annual-rollover.md) · On January 1 RunAnnualAccountingRollover moves this year's finance rows to last year, optionally opens the finance window on tab 1, charges renovation for buildings whose owner's renovation period divides the year, and raises the loan limit by difficulty.
- [Monthly accounting phases](accounting-month-phases.md) · RunAccountingPhase maps the monthly Tick to one step: clear the owner ledger, charge advertising and interest, score regions, settle two income halves, update ratings, watch for bankruptcy, adjust rival fees and prices and record history. Ticks without a label drive the rival builder.
- [Scenario outcome check](scenario-outcome-check.md) · Once a year (January, Tick 5) CheckScenarioOutcome tests the scenario's win condition, then its loss condition. A win may record a high score; either outcome plays the ending movie.

## Notes

- Tick counts calls, not days: SCHIRM.PAS:1330-1340 advances the calendar every GameSpeedPeriod * 6 ticks and calls DispatchAccountingTick every GameSpeedPeriod * 1 ticks (GameSpeedPeriod 1..20 from GameSpeedSlider 99..80, default 4), giving exactly 6 calls per day (168..186 calls per 28..31-day month) at every speed so all scheduled phases (1..120) always run.
- The Tick > 12 condition means a month needs at least 13 same-day calls on day 1 to reset; until then Tick keeps counting.
- AccountingClock (DayMark, Tick) is written by WriteAccountingStateToFile and read by ReadAccountingStateFromFile from MONITOR.PAS:1344.
