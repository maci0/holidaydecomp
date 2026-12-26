# Timed island event (ereignis.dat row)

Generated from [`data/objects/timed-event-row.json`](../../data/objects/timed-event-row.json). Do not edit.

[Atlas](../../README.md) / [objects](README.md) / [Holiday Island](../app/holiday-island.md) / [Island objects and events](objects-overview.md)

One row of the timed event table loaded from ereignis.dat: auctions, news items, building offers and island disasters. Each game tick AdvanceTimedEvents either rolls to start a waiting row inside its tick window or counts a running row towards its completion tick.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/timed-event-row) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/timed-event-row)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 2 (Feature) | 3 | 17 | `MAP.TimedEventTablePtr^[Index].ElapsedTicks (0 = waiting)` |

![Timed island event (ereignis.dat row)](../../svg/objects/timed-event-row.svg)

```mermaid
stateDiagram-v2
    state "Waiting (ElapsedTicks 0)" as s0
    state "Running" as s1
    state "Past completion" as s2
    state "any state" as any_state
    [*] --> s0
    any_state --> any_state: tick [lan_match]
    s0 --> s0: load
    s0 --> s0: arm
    s0 --> s0: tick [in_window && roll ＜ start_threshold && kind == 0]
    s0 --> s1: tick [in_window && roll ＜ start_threshold && kind == 1]
    s0 --> s1: tick [in_window && roll ＜ start_threshold && kind == …]
    s0 --> s0: tick [in_window && roll ＜ start_threshold && kind == 2]
    s0 --> s1: tick [in_window && roll ＜ start_threshold && kind == 3]
    s0 --> s0: tick [in_window && roll ＜ start_threshold && kind == 4]
    s0 --> s1: tick [in_window && roll ＜ start_threshold && kind == 5]
    s0 --> s0: tick [in_window && roll ＜ start_threshold && kind == 6]
    s0 --> s0: tick
    s1 --> s2: tick [elapsed + 1 == completion_tick && kind == 1]
    s1 --> s2: tick [elapsed + 1 == completion_tick && kind == 2]
    s1 --> s0: tick [elapsed + 1 == completion_tick && (kind == 3 ||…]
    s1 --> s1: tick
    s2 --> s2: tick
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Waiting (ElapsedTicks 0) |  | initial | The row is idle. It rolls once per tick while the clock is inside its start window. |  |
| Running |  | normal | The event has started and counts ticks towards CompletionTick. |  |
| Past completion |  | normal | Kinds 1 and 2 never reset ElapsedTicks, so after the end action the counter keeps rising and the row never starts again. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | any state | tick | `lan_match` | same state | In a LAN match the experimental build skips the whole event clock. |  |  | [`TIMEEVNT.PAS:33`](../../../../src/main/TIMEEVNT.PAS#L33) |
| 1 | Waiting (ElapsedTicks 0) | load |  | Waiting (ElapsedTicks 0) | Loading the row from ereignis.dat replaces all its fields. |  | `AllocateAndLoadTimedEvents` | [`TIMEEVNT.PAS:237`](../../../../src/main/TIMEEVNT.PAS#L237) |
| 2 | Waiting (ElapsedTicks 0) | arm |  | Waiting (ElapsedTicks 0) | Arming makes the next in-window roll succeed for sure and stores the amount, name pair and map position for the news text. | `start_threshold = 262140` |  | [`TIMEEVNT.PAS:21`](../../../../src/main/TIMEEVNT.PAS#L21) |
| 3 | Waiting (ElapsedTicks 0) | tick | `in_window && roll < start_threshold && kind == 0` | Waiting (ElapsedTicks 0) | Kind 0 starts: news item and an auction offer; the row stays at ElapsedTicks 0 but its threshold is spent. | `start_threshold = 0` | `MONITOR.QueueNewsMessage` `AUKTION.ScheduleAuction` | [`TIMEEVNT.PAS:51`](../../../../src/main/TIMEEVNT.PAS#L51) |
| 4 | Waiting (ElapsedTicks 0) | tick | `in_window && roll < start_threshold && kind == 1` | Running | Kind 1 starts: the news item appears and the countdown to the auction begins. | `start_threshold = 0`<br>`elapsed = 1` | `MONITOR.QueueNewsMessage` | [`TIMEEVNT.PAS:59`](../../../../src/main/TIMEEVNT.PAS#L59) |
| 5 | Waiting (ElapsedTicks 0) | tick | `in_window && roll < start_threshold && kind == 2 && disasters_enabled` | Running | Kind 2 starts a disaster when disasters are enabled; the storm surge, earthquake or oil spill flag is raised. | `start_threshold = 0`<br>`elapsed = 1` | `SOUND.ApplyStormSurge` `SOUND.BeginEarthquake` `SOUND.BeginOilSpill` `MONITOR.QueueNewsMessage` | [`TIMEEVNT.PAS:64`](../../../../src/main/TIMEEVNT.PAS#L64) |
| 6 | Waiting (ElapsedTicks 0) | tick | `in_window && roll < start_threshold && kind == 2` | Waiting (ElapsedTicks 0) | Kind 2 wins the roll with disasters disabled: nothing is shown but the threshold is cleared, so the disaster is lost for this game. | `start_threshold = 0` |  | [`TIMEEVNT.PAS:62`](../../../../src/main/TIMEEVNT.PAS#L62) |
| 7 | Waiting (ElapsedTicks 0) | tick | `in_window && roll < start_threshold && kind == 3` | Running | Kind 3 starts with news at the row's own map position. | `start_threshold = 0`<br>`elapsed = 1` | `MONITOR.QueueNewsMessage` | [`TIMEEVNT.PAS:95`](../../../../src/main/TIMEEVNT.PAS#L95) |
| 8 | Waiting (ElapsedTicks 0) | tick | `in_window && roll < start_threshold && kind == 4` | Waiting (ElapsedTicks 0) | Kind 4 shows a news item only. | `start_threshold = 0` | `MONITOR.QueueNewsMessage` | [`TIMEEVNT.PAS:98`](../../../../src/main/TIMEEVNT.PAS#L98) |
| 9 | Waiting (ElapsedTicks 0) | tick | `in_window && roll < start_threshold && kind == 5` | Running | Kind 5 starts with a highlighted news item at the row position. | `start_threshold = 0`<br>`elapsed = 1` | `MONITOR.QueueNewsMessage` | [`TIMEEVNT.PAS:107`](../../../../src/main/TIMEEVNT.PAS#L107) |
| 10 | Waiting (ElapsedTicks 0) | tick | `in_window && roll < start_threshold && kind == 6` | Waiting (ElapsedTicks 0) | Kind 6 shows the news and offers the player a building choice. | `start_threshold = 0` | `MONITOR.QueueNewsMessage` `SOUND.DispatchBuildingChoiceForActor` | [`TIMEEVNT.PAS:113`](../../../../src/main/TIMEEVNT.PAS#L113) |
| 11 | Waiting (ElapsedTicks 0) | tick |  | Waiting (ElapsedTicks 0) | Outside the window, or the roll failed: the row keeps waiting. |  |  | [`TIMEEVNT.PAS:39`](../../../../src/main/TIMEEVNT.PAS#L39) |
| 12 | Running | tick | `elapsed + 1 == completion_tick && kind == 1` | Past completion | Kind 1 reaches completion: end news and the auction is scheduled. | `elapsed = elapsed + 1` | `MONITOR.QueueNewsMessage` `AUKTION.ScheduleAuction` | [`TIMEEVNT.PAS:127`](../../../../src/main/TIMEEVNT.PAS#L127) |
| 13 | Running | tick | `elapsed + 1 == completion_tick && kind == 2` | Past completion | Kind 2 reaches completion: the disaster ends and compensation is credited, if a disaster flag is still set. | `elapsed = elapsed + 1` | `SOUND.CreditStormSurgeCompensation` `SOUND.CreditEarthquakeCompensation` `SOUND.FinishOilSpill` | [`TIMEEVNT.PAS:131`](../../../../src/main/TIMEEVNT.PAS#L131) |
| 14 | Running | tick | `elapsed + 1 == completion_tick && (kind == 3 \|\| kind == 5)` | Waiting (ElapsedTicks 0) | Kinds 3 and 5 schedule their auction and reset to waiting; they can start again only after ArmTimedEvent restores the threshold. | `elapsed = 0` | `AUKTION.ScheduleAuction` | [`TIMEEVNT.PAS:164`](../../../../src/main/TIMEEVNT.PAS#L164) |
| 15 | Running | tick |  | Running | The event is still in progress. | `elapsed = elapsed + 1` |  | [`TIMEEVNT.PAS:120`](../../../../src/main/TIMEEVNT.PAS#L120) |
| 16 | Past completion | tick |  | Past completion | The counter keeps rising every tick; CompletionTick is not hit again. | `elapsed = elapsed + 1` |  | [`TIMEEVNT.PAS:120`](../../../../src/main/TIMEEVNT.PAS#L120) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `load` | AllocateAndLoadTimedEvents | Game start: the row is read from ereignis.dat, including its threshold, window and elapsed fields. |
| `arm` | ArmTimedEvent | Game code (building auction, company liquidation, money milestones) arms the row so its next in-window roll is certain. |
| `tick` | AdvanceTimedEvents | One step of the island clock; SCHIRM.PAS:1324 calls it from the main timer. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `kind` | input | int | 1 | 0 = auction offer, one shot, 1 = news then auction at completion, 2 = island disaster, 3 = news at row position, auction at completion, rearmable, 4 = news only, 5 = news with highlight flag, auction at completion, rearmable, 6 = news plus building choice for the player | Row field Kind: what the event does when it starts. |
| `start_threshold` | internal | int | 0 | 0.. | Row field StartThreshold: the start roll succeeds when Random(65000)+1 is below it. 0 never starts; ArmTimedEvent writes 0x3FFFC, which always starts. |
| `roll` | input | int | 32500 | 1..65000 | The value Random(65000)+1 drawn by RandomRollBelowThreshold this tick. |
| `in_window` | input | bool | 1 |  | FirstStartTick <= EventClockStorage <= LastStartTick: the island clock lies in the row's start window. |
| `disasters_enabled` | input | bool | 1 |  | GameFeatureFlags[5]: disasters are switched on for this game. A kind 2 row that wins its roll without it is consumed silently. |
| `elapsed` | output | int | 0 | 0.. | Row field ElapsedTicks: 0 while waiting, then the ticks since the event started. |
| `completion_tick` | input | int | 10 | 1.. | Row field CompletionTick: the elapsed tick at which the end action runs. |
| `lan_match` | input | bool | 0 |  | Experimental PLUS build only: LanMatch is set and AdvanceTimedEvents returns at once. Always 0 in retail. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `AdvanceTimedEvents` | Object Pascal source |  | [`TIMEEVNT.PAS`](../../../../src/main/TIMEEVNT.PAS) |
| `ArmTimedEvent` | Object Pascal source |  | [`TIMEEVNT.PAS`](../../../../src/main/TIMEEVNT.PAS) |
| `AllocateAndLoadTimedEvents` | Object Pascal source |  | [`TIMEEVNT.PAS`](../../../../src/main/TIMEEVNT.PAS) |
| `LoadTimedEventsFromFile` | Object Pascal source |  | [`TIMEEVNT.PAS`](../../../../src/main/TIMEEVNT.PAS) |
| `RandomRollBelowThreshold` | Object Pascal source |  | [`DUMMY.PAS`](../../../../src/main/DUMMY.PAS) |

## Sub-machines

- [Island disaster (storm surge, earthquake, oil spill)](island-disaster.md) · The TerrainEventFlags raised when a kind 2 timed event starts and cleared when it completes. Storm surge redraws the map, the earthquake saves and later restores the main and news window positions (the screen shakes in between), and the oil spill starts and finishes its sound.

## Notes

- Retail English links TIMEEVNT under {$IFDEF ENGLISH}; German retail calls DATEN.AdvanceTimedEvents (DATEN.PAS:1812) and DATEN.ArmTimedEvent (DATEN.PAS:1802) instead (SCHIRM.PAS:1324). Both retail copies are behaviorally identical across all 7 timed-event routines; TIMEEVNT adds only the PLUS-only LanMatch early exit.
- RandomRollBelowThreshold is Random(65000)+1 < Threshold (DUMMY.PAS:98). The armed value 0x3FFFC therefore always wins; threshold 0 never does.
- Kinds 0, 4 and 6 leave ElapsedTicks at 0 with threshold 0, so they stay in waiting but cannot fire again unless re-armed or reloaded.
- LoadTimedEventsFromFile (TIMEEVNT.PAS:176) reads the same row format from another path; the caller is outside this slice.
- Saved games store the whole table, EventClockStorage and the saved window position (TIMEEVNT.PAS:284).
