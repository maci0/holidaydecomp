# Main animation timer tick

Generated from [`data/ui/ui-main-animation-timer.json`](../../data/ui/ui-main-animation-timer.json). Do not edit.

[Atlas](../../README.md) / [ui](README.md) / [Holiday Island](../app/holiday-island.md) / [Interface interaction surfaces](ui-overview.md)

The timer services UI status, simulation counters, scheduled node events, scrolling and actor rendering in source order.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/ui-main-animation-timer) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/ui-main-animation-timer)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| sequence | 2 (Feature) | 13 | 40 |  |

![Main animation timer tick](../../svg/ui/ui-main-animation-timer.svg)

```mermaid
stateDiagram-v2
    state "Disabled" as s0
    state "Enabled" as s1
    state "Status" as s2
    state "Calendar" as s3
    state "Day rollover" as s4
    state "Accounting" as s5
    state "Node phase" as s6
    state "Scroll repeat" as s7
    state "Earthquake" as s8
    state "Monitor" as s9
    state "Actors" as s10
    state "Hints and pause" as s11
    state "Simulation gate" as s12
    [*] --> s1
    s1 --> s0: pause-timer
    s0 --> s1: resume-timer
    s1 --> s1: timer-tick [!lanGuest && lanPaused]
    s1 --> s2: timer-tick [lanGuest || !lanPaused]
    s2 --> s2: [statusTicks == 1]
    s2 --> s11: [statusTicks ＞ 1]
    s2 --> s11: [statusTicks ≤ 0]
    s11 --> s12: [hints]
    s11 --> s12: [!hints]
    s12 --> s3: [!lanGuest && !simulationPaused]
    s12 --> s6: [lanGuest || simulationPaused]
    s3 --> s4: [calendarTicks == 1]
    s3 --> s4: [calendarTicks == 2]
    s3 --> s4: [calendarTicks == 3 || calendarTicks == 5]
    s3 --> s4: [calendarTicks == 4]
    s3 --> s4: [calendarTicks ＜ 1 || calendarTicks ＞ 5]
    s4 --> s5: [calendarTicks ≥ period * 6]
    s4 --> s5: [calendarTicks ＜ period * 6]
    s5 --> s6: [accountingTicks ≥ period]
    s5 --> s6: [accountingTicks ＜ period]
    s6 --> s7: [!lanGuest]
    s6 --> s7: [lanGuest]
    s7 --> s8: [tag == 0]
    s7 --> s8: [tag == 1]
    s7 --> s8: [tag == 2]
    s7 --> s8: [tag == 3]
    s7 --> s8: [tag == 4]
    s7 --> s8: [tag == 5]
    s7 --> s8: [tag == 6]
    s7 --> s8: [tag == 7]
    s7 --> s8: [tag == 8]
    s8 --> s9: [earthquake && !lanGuest && accountingTicks == 1]
    s8 --> s9: [earthquake && !lanGuest && accountingTicks != 1]
    s8 --> s9: [!earthquake || lanGuest]
    s9 --> s10: [monitorVisible]
    s9 --> s10: [!monitorVisible]
    s10 --> s1: [!actorUpdates]
    s10 --> s1: [actorUpdates && !actorFrame]
    s10 --> s1: [actorUpdates && actorFrame && toolMode ≥ 6 && …]
    s10 --> s1: [actorUpdates && actorFrame && (toolMode ＜ 6 || …]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Disabled |  | normal | The animation timer is disabled and issues no timer callbacks. |  |
| Enabled |  | initial | The animation timer is enabled and awaits the next callback. |  |
| Status |  | normal | Expire status text before processing hints and the simulation pause gate. |  |
| Calendar |  | normal | Dispatch per-day scheduled activities against the incremented calendar counter. |  |
| Day rollover |  | normal | Check the calendar counter against six game-speed periods. |  |
| Accounting |  | normal | Check the accounting counter against one game-speed period. |  |
| Node phase |  | normal | Advance the node phase and dispatch phase-scheduled node events. |  |
| Scroll repeat |  | normal | Use the animation timer Tag to repeat the pressed map-scroll control. |  |
| Earthquake |  | normal | Shake the main form and check for earthquake damage this tick. |  |
| Monitor |  | normal | Update playback for a visible news monitor before actor work. |  |
| Actors |  | normal | Update and draw actors and applicable map-tool previews. |  |
| Hints and pause |  | normal | Scan enabled hints, then decide whether simulation counters may run. |  |
| Simulation gate |  | normal | The hint pass has completed and the calendar and accounting pause gate is tested. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Enabled | pause-timer |  | Disabled | Disable the form animation timer. |  |  | [`SCHIRM.PAS:1502`](../../../../src/main/SCHIRM.PAS#L1502) |
| 1 | Disabled | resume-timer |  | Enabled | Enable the form animation timer. |  |  | [`SCHIRM.PAS:1510`](../../../../src/main/SCHIRM.PAS#L1510) |
| 2 | Enabled | timer-tick | `!lanGuest && lanPaused` | Enabled | The experimental paused host returns before UI or simulation work. |  |  | [`SCHIRM.PAS:1305`](../../../../src/main/SCHIRM.PAS#L1305) |
| 3 | Enabled | timer-tick | `lanGuest \|\| !lanPaused` | Status | Begin the timer callback by enabling game windows if no modal gate is holding them. |  | `DATEN.EnableGameWindowsIfUnblocked` | [`SCHIRM.PAS:1311`](../../../../src/main/SCHIRM.PAS#L1311) |
| 4 | Status | automatic | `statusTicks == 1` | Status | When the last status tick expires, clear the status text. | `statusTicks = 0` | `GFX.DrawStatusText` | [`SCHIRM.PAS:1315`](../../../../src/main/SCHIRM.PAS#L1315) |
| 5 | Status | automatic | `statusTicks > 1` | Hints and pause | Count down an active status message. | `statusTicks -= 1` |  | [`SCHIRM.PAS:1314`](../../../../src/main/SCHIRM.PAS#L1314) |
| 6 | Status | automatic | `statusTicks <= 0` | Hints and pause | Continue when there is no active status message. |  |  | [`SCHIRM.PAS:1312`](../../../../src/main/SCHIRM.PAS#L1312) |
| 7 | Hints and pause | automatic | `hints` | Simulation gate | Scan eligible finance, overview and main toolbar controls, then collapse the hint when none match. |  | `HELP.ShowContextHint or HELP.CollapseControlHeight` | [`SCHIRM.PAS:1317`](../../../../src/main/SCHIRM.PAS#L1317) |
| 8 | Hints and pause | automatic | `!hints` | Simulation gate | Skip the hover hint scan when disabled. |  |  | [`SCHIRM.PAS:1397`](../../../../src/main/SCHIRM.PAS#L1397) |
| 9 | Simulation gate | automatic | `!lanGuest && !simulationPaused` | Calendar | Increment the counters when simulation is unpaused and authoritative. | `calendarTicks += 1`<br>`accountingTicks += 1` |  | [`SCHIRM.PAS:1401`](../../../../src/main/SCHIRM.PAS#L1401) |
| 10 | Simulation gate | automatic | `lanGuest \|\| simulationPaused` | Node phase | Skip calendar and accounting while paused or running as an experimental guest. |  |  | [`SCHIRM.PAS:1397`](../../../../src/main/SCHIRM.PAS#L1397) |
| 11 | Calendar | automatic | `calendarTicks == 1` | Day rollover | Advance timed events on the first calendar tick. |  | `AdvanceTimedEvents` | [`SCHIRM.PAS:1404`](../../../../src/main/SCHIRM.PAS#L1404) |
| 12 | Calendar | automatic | `calendarTicks == 2` | Day rollover | Advance sabotage and building events on the second tick. |  | `SOUND.AdvanceSabotageAndBuildingEvents` | [`SCHIRM.PAS:1405`](../../../../src/main/SCHIRM.PAS#L1405) |
| 13 | Calendar | automatic | `calendarTicks == 3 \|\| calendarTicks == 5` | Day rollover | Update palm tree growth on the third and fifth ticks. |  | `DATEN.UpdatePalmTreeGrowth` | [`SCHIRM.PAS:1406`](../../../../src/main/SCHIRM.PAS#L1406) |
| 14 | Calendar | automatic | `calendarTicks == 4` | Day rollover | Update class-zero tourist tiles on the fourth tick. |  | `ABRECHNE.UpdateLodgingNodeTouristTiles` | [`SCHIRM.PAS:1407`](../../../../src/main/SCHIRM.PAS#L1407) |
| 15 | Calendar | automatic | `calendarTicks < 1 \|\| calendarTicks > 5` | Day rollover | The daily activity dispatch is complete for this counter value. |  |  | [`SCHIRM.PAS:1409`](../../../../src/main/SCHIRM.PAS#L1409) |
| 16 | Day rollover | automatic | `calendarTicks >= period * 6` | Accounting | Reset the calendar counter, advance the day, redraw the date and poll MIDI. | `calendarTicks = 0` | `GFX.TCalendarState.AdvanceDay` `GFX.DrawRightInfoText` `UpdateMidiPlayback` | [`SCHIRM.PAS:1411`](../../../../src/main/SCHIRM.PAS#L1411) |
| 17 | Day rollover | automatic | `calendarTicks < period * 6` | Accounting | Keep accumulating ticks toward the next game day. |  |  | [`SCHIRM.PAS:1409`](../../../../src/main/SCHIRM.PAS#L1409) |
| 18 | Accounting | automatic | `accountingTicks >= period` | Node phase | Reset the accounting counter and dispatch the accounting update. | `accountingTicks = 0` | `ABRECHNE.DispatchAccountingTick` | [`SCHIRM.PAS:1419`](../../../../src/main/SCHIRM.PAS#L1419) |
| 19 | Accounting | automatic | `accountingTicks < period` | Node phase | Keep accumulating ticks toward the next accounting dispatch. |  |  | [`SCHIRM.PAS:1417`](../../../../src/main/SCHIRM.PAS#L1417) |
| 20 | Node phase | automatic | `!lanGuest` | Scroll repeat | Advance the 30-phase counter and trigger the scheduled node work. | `phase = (phase + 1) % 30` | `WORLDOBJ.TriggerPhaseScheduledNodeEvents` | [`SCHIRM.PAS:1427`](../../../../src/main/SCHIRM.PAS#L1427) |
| 21 | Node phase | automatic | `lanGuest` | Scroll repeat | The experimental LAN guest skips phase scheduling. |  |  | [`SCHIRM.PAS:1424`](../../../../src/main/SCHIRM.PAS#L1424) |
| 22 | Scroll repeat | automatic | `tag == 0` | Earthquake | Continue without a repeated scroll step when the timer tag is zero. |  |  | [`SCHIRM.PAS:1432`](../../../../src/main/SCHIRM.PAS#L1432) |
| 23 | Scroll repeat | automatic | `tag == 1` | Earthquake | Repeat the vertical scrollbar movement by -1 units. |  | `StepVerticalMapScrollbar(-1)` | [`SCHIRM.PAS:1433`](../../../../src/main/SCHIRM.PAS#L1433) |
| 24 | Scroll repeat | automatic | `tag == 2` | Earthquake | Repeat the vertical scrollbar movement by -16 units. |  | `StepVerticalMapScrollbar(-16)` | [`SCHIRM.PAS:1434`](../../../../src/main/SCHIRM.PAS#L1434) |
| 25 | Scroll repeat | automatic | `tag == 3` | Earthquake | Repeat the vertical scrollbar movement by 16 units. |  | `StepVerticalMapScrollbar(16)` | [`SCHIRM.PAS:1435`](../../../../src/main/SCHIRM.PAS#L1435) |
| 26 | Scroll repeat | automatic | `tag == 4` | Earthquake | Repeat the vertical scrollbar movement by 1 units. |  | `StepVerticalMapScrollbar(1)` | [`SCHIRM.PAS:1436`](../../../../src/main/SCHIRM.PAS#L1436) |
| 27 | Scroll repeat | automatic | `tag == 5` | Earthquake | Repeat the horizontal scrollbar movement by -1 units. |  | `StepHorizontalMapScrollbar(-1)` | [`SCHIRM.PAS:1437`](../../../../src/main/SCHIRM.PAS#L1437) |
| 28 | Scroll repeat | automatic | `tag == 6` | Earthquake | Repeat the horizontal scrollbar movement by -18 units. |  | `StepHorizontalMapScrollbar(-18)` | [`SCHIRM.PAS:1438`](../../../../src/main/SCHIRM.PAS#L1438) |
| 29 | Scroll repeat | automatic | `tag == 7` | Earthquake | Repeat the horizontal scrollbar movement by 18 units. |  | `StepHorizontalMapScrollbar(18)` | [`SCHIRM.PAS:1439`](../../../../src/main/SCHIRM.PAS#L1439) |
| 30 | Scroll repeat | automatic | `tag == 8` | Earthquake | Repeat the horizontal scrollbar movement by 1 units. |  | `StepHorizontalMapScrollbar(1)` | [`SCHIRM.PAS:1440`](../../../../src/main/SCHIRM.PAS#L1440) |
| 31 | Earthquake | automatic | `earthquake && !lanGuest && accountingTicks == 1` | Monitor | Shake the main form and apply the damage batch when AccountingTicks is one. |  | `Random` `SOUND.ApplyEarthquakeDamageBatch` | [`SCHIRM.PAS:1446`](../../../../src/main/SCHIRM.PAS#L1446) |
| 32 | Earthquake | automatic | `earthquake && !lanGuest && accountingTicks != 1` | Monitor | Shake the main form on this earthquake tick. |  | `Random` | [`SCHIRM.PAS:1444`](../../../../src/main/SCHIRM.PAS#L1444) |
| 33 | Earthquake | automatic | `!earthquake \|\| lanGuest` | Monitor | Skip earthquake effects for an inactive quake or an experimental LAN guest. |  |  | [`SCHIRM.PAS:1442`](../../../../src/main/SCHIRM.PAS#L1442) |
| 34 | Monitor | automatic | `monitorVisible` | Actors | Advance news playback on the visible monitor. |  | `UpdateNewsMonitorPlayback` | [`SCHIRM.PAS:1448`](../../../../src/main/SCHIRM.PAS#L1448) |
| 35 | Monitor | automatic | `!monitorVisible` | Actors | Skip news playback updates while the monitor is hidden. |  |  | [`SCHIRM.PAS:1448`](../../../../src/main/SCHIRM.PAS#L1448) |
| 36 | Actors | automatic | `!actorUpdates` | Enabled | Repaint directly when actor processing is disabled. |  | `Hauptbild.Repaint` | [`SCHIRM.PAS:1483`](../../../../src/main/SCHIRM.PAS#L1483) |
| 37 | Actors | automatic | `actorUpdates && !actorFrame` | Enabled | Skip actor frame drawing when the frame gate is clear. |  | `EREIGN.AdvanceEventActors (authoritative only)` | [`SCHIRM.PAS:1452`](../../../../src/main/SCHIRM.PAS#L1452) |
| 38 | Actors | automatic | `actorUpdates && actorFrame && toolMode >= 6 && toolMode <= 21` | Enabled | Draw the actors and active tool preview, repaint, then restore their background rectangles. |  | `EREIGN.AdvanceEventActors (authoritative only)` `EREIGN.SpawnWorldAndViewportActors (authoritative only)` `ANIM.CollectAndSortVisibleActors` `EREIGN.UpdateMapToolPreview` `ANIM.RenderSortedVisibleActors` `EREIGN.RenderMapToolPreview` `Hauptbild.Repaint` `EREIGN.RestoreObjectBackgroundRects` `EREIGN.RestoreSortedObjectBackgroundRects` | [`SCHIRM.PAS:1461`](../../../../src/main/SCHIRM.PAS#L1461) |
| 39 | Actors | automatic | `actorUpdates && actorFrame && (toolMode < 6 \|\| toolMode > 21)` | Enabled | Draw actors and repaint, then restore actor background rectangles. |  | `EREIGN.AdvanceEventActors (authoritative only)` `EREIGN.SpawnWorldAndViewportActors (authoritative only)` `ANIM.CollectAndSortVisibleActors` `ANIM.RenderSortedVisibleActors` `Hauptbild.Repaint` `EREIGN.RestoreSortedObjectBackgroundRects` | [`SCHIRM.PAS:1472`](../../../../src/main/SCHIRM.PAS#L1472) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `pause-timer` | Pause timer | Disable the form animation timer. |
| `resume-timer` | Resume timer | Enable the form animation timer. |
| `timer-tick` | Timer tick | Deliver a callback from the main window animation timer. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `simulationPaused` | input | bool | 0 | 0..1 | NewsAudioAndPauseFlags[1] blocks calendar and accounting ticks. |
| `lanGuest` | input | bool | 0 | 0..1 | The local machine is a guest in the experimental LAN build. |
| `lanPaused` | input | bool | 0 | 0..1 | The experimental host has paused LAN simulation. |
| `calendarTicks` | internal | int | 0 |  | Callbacks accumulated since the last calendar day rollover. |
| `accountingTicks` | internal | int | 0 |  | Callbacks accumulated since the last accounting dispatch. |
| `period` | input | int | 2 | 1..32767 | GameSpeedPeriod, the number of callbacks per accounting dispatch. |
| `phase` | internal | int | 0 | 0..29 | Scheduled event phase advanced modulo 30. |
| `statusTicks` | internal | int | 0 |  | Counter until the current status message is erased. |
| `hints` | input | bool | 0 | 0..1 | Feature flag enables the hover hint scan. |
| `tag` | input | int | 0 | 0..8 | AnimationsTimer.Tag; values 1 through 8 repeat a scrollbar step. |
| `earthquake` | input | bool | 0 | 0..1 | TerrainEventFlags.EarthquakeActive equals one. |
| `monitorVisible` | input | bool | 0 | 0..1 | The news monitor window is visible this tick. |
| `actorUpdates` | input | bool | 1 | 0..1 | ActorProcessingOptions.ActorUpdatesEnabled enables actor processing. |
| `actorFrame` | input | bool | 1 | 0..1 | ActorFrameEnabled permits collection and rendering this tick. |
| `toolMode` | input | int | 0 | 0..255 | ActiveMapToolMode, used to choose whether the tool preview draws. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `PauseMainAnimationTimer` | Object Pascal source |  | [`SCHIRM.PAS`](../../../../src/main/SCHIRM.PAS) |
| `ResumeMainAnimationTimer` | Object Pascal source |  | [`SCHIRM.PAS`](../../../../src/main/SCHIRM.PAS) |
| `THauptschirm.AnimationsTimerTimer` | Object Pascal source |  | [`SCHIRM.PAS`](../../../../src/main/SCHIRM.PAS) |

## Notes

- Each timer event runs the automatic phases once. Context hint hit tests, actor and monitor work, and viewport geometry remain calls.
- Retail always takes the non-guest paths. The experimental host may skip the entire tick when LAN simulation is paused. Guests skip simulation counters, node scheduling and earthquake effects while retaining local UI and rendering.
- Status, calendar, accounting and phase counters initialize at zero for simulation. Game speed is supplied as a tick period.
- The expanded German game (ERWEITERT) also advances the counters while the game is paused for news and the monitor is hidden (SCHIRM.PAS:1398).
