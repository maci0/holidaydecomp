# Game calendar rollover

Generated from [`data/media/game-calendar-rollover.json`](../../data/media/game-calendar-rollover.json). Do not edit.

[Atlas](../../README.md) / [media](README.md) / [Holiday Island](../app/holiday-island.md) / [Graphics, sound and presentation](media-overview.md)

Advance the date by a day using the native month-length table, wrapping the month and year when needed.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/game-calendar-rollover) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/game-calendar-rollover)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 2 (Feature) | 2 | 4 |  |

![Game calendar rollover](../../svg/media/game-calendar-rollover.svg)

```mermaid
stateDiagram-v2
    state "Current date" as s0
    state "Day incremented" as s1
    [*] --> s0
    s0 --> s1: advance
    s1 --> s0: [day ≤ month_length]
    s1 --> s0: [day ＞ month_length && month ＜ 12]
    s1 --> s0: [day ＞ month_length && month == 12]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Current date |  | initial | The calendar fields contain the date visible to the game. |  |
| Day incremented |  | choice | Day has advanced and is compared with the month limit. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Current date | advance |  | Day incremented | Increment the stored day before testing month rollover. | `day++`<br>`month_length = month == 2 ? (year % 4 == 0 ? 29 : 28) : (month == 4 \|\| month == 6 \|\| month == 9 \|\| month == 11 ? 30 : 31)` |  | [`GFX.PAS:274`](../../../../src/main/GFX.PAS#L274) |
| 1 | Day incremented | automatic | `day <= month_length` | Current date | The new date still fits in the same month. |  |  | [`GFX.PAS:275`](../../../../src/main/GFX.PAS#L275) |
| 2 | Day incremented | automatic | `day > month_length && month < 12` | Current date | Reset the day and move to the next month. | `day = 1`<br>`month++` |  | [`GFX.PAS:277`](../../../../src/main/GFX.PAS#L277) |
| 3 | Day incremented | automatic | `day > month_length && month == 12` | Current date | Wrap December to January and increment the 16-bit year. | `day = 1`<br>`month = 1`<br>`year = (year + 1) & 65535` |  | [`GFX.PAS:281`](../../../../src/main/GFX.PAS#L281) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `advance` | Advance | Advance the game calendar by one day. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `day` | internal | int | 1 | 1..32 | Calendar.Day, the one-based day in the month. |
| `month` | internal | int | 1 | 1..12 | Calendar.Month, the one-based month number. |
| `year` | internal | int | 1996 |  | Calendar.Year, the current game year. |
| `month_length` | internal | int | 31 | 28..31 | Month length selected by year mod 4 and month. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TCalendarState.Initialize` | Object Pascal source |  | [`GFX.PAS`](../../../../src/main/GFX.PAS) |
| `AdvanceCalendarDay` | Object Pascal source |  | [`GFX.PAS`](../../../../src/main/GFX.PAS) |

## Notes

- The month-length expression matches the four rows in src/data/GFX.INC. The initial date follows successful Monate.txt loading.
