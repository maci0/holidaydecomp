# News monitor queue and playback

Generated from [`data/storage/news-monitor-playback.json`](../../data/storage/news-monitor-playback.json). Do not edit.

[Atlas](../../README.md) / [storage](README.md) / [Holiday Island](../app/holiday-island.md) / [Files, state and resources](storage-overview.md)

New stories enter the rolling news queue. Category options determine automatic presentation, and the monitor switches from narration or a timed wait to video or closure.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/news-monitor-playback) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/news-monitor-playback)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 2 (Feature) | 7 | 26 |  |

![News monitor queue and playback](../../svg/storage/news-monitor-playback.svg)

```mermaid
stateDiagram-v2
    state "Hidden" as s0
    state "Insert story" as s1
    state "Category dispatch" as s2
    state "Monitor visible" as s3
    state "Evaluate automatic playback" as s4
    state "Check video completion" as s5
    state "Video started or already active" as s6
    [*] --> s0
    s0 --> s1: queue
    s3 --> s1: queue
    s1 --> s2: [slot ＜ 25]
    s1 --> s2: [slot == 25]
    s2 --> s3: [category ＜ 4 && categoryEnabled]
    s2 --> s3: [category == 4]
    s2 --> s0: [((category ＜ 4 && !categoryEnabled) || category…]
    s2 --> s3: [((category ＜ 4 && !categoryEnabled) || category…]
    s0 --> s3: show [nonempty]
    s0 --> s0: show [!nonempty]
    s3 --> s4: tick [automatic]
    s3 --> s3: tick [!automatic]
    s4 --> s5: [elapsed ≥ 3000 && !speechStarted && hasSound &…]
    s4 --> s5: [elapsed ≥ 3000 && !speechStarted && hasSound &…]
    s4 --> s5: [elapsed ＜ 3000 || speechStarted || !hasSound]
    s5 --> s0: [((speechOpen && speechEnded) || (!speechOpen &&…]
    s5 --> s6: [((speechOpen && speechEnded) || (!speechOpen &&…]
    s5 --> s6: [((speechOpen && speechEnded) || (!speechOpen &&…]
    s5 --> s3: [!((speechOpen && speechEnded) || (!speechOpen &…]
    s6 --> s0: [phase != 2 && phase != 3 && videoPlaying && vid…]
    s6 --> s3: [phase == 2 || phase == 3 || !videoPlaying || !v…]
    s3 --> s3: key-back
    s3 --> s3: key-forward
    s3 --> s3: mouse-back
    s3 --> s3: mouse-forward
    s3 --> s0: close
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Hidden |  | initial | The monitor is hidden and its playback updater is not called by the main timer. |  |
| Insert story |  | choice | The queue routine selects an empty slot or shifts the full queue. |  |
| Category dispatch |  | choice | The new story is selected and its category determines whether to present it. |  |
| Monitor visible |  | normal | The monitor displays a story and can receive user controls and animation ticks. |  |
| Evaluate automatic playback |  | choice | The playback tick evaluates speech start before the automatic presentation completion rules. |  |
| Check video completion |  | choice | The updater checks current video phase and completion after any start attempt. |  |
| Video started or already active |  | normal | The updater can now test whether a video finished. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Hidden | queue |  | Insert story | Mark the news queue nonempty and search for a slot. | `visible = 0`<br>`nonempty = 1` |  | [`MONITOR.PAS:338`](../../../../src/main/MONITOR.PAS#L338) |
| 1 | Monitor visible | queue |  | Insert story | Queue a new story while the monitor is already visible. | `visible = 1`<br>`nonempty = 1` |  | [`MONITOR.PAS:338`](../../../../src/main/MONITOR.PAS#L338) |
| 2 | Insert story | automatic | `slot < 25` | Category dispatch | Use the first empty slot up to index twenty-four and store the incoming story. | `selected = slot`<br>`latest = slot` |  | [`MONITOR.PAS:340`](../../../../src/main/MONITOR.PAS#L340) |
| 3 | Insert story | automatic | `slot == 25` | Category dispatch | Shift slots one through twenty-five down and store the new story at index twenty-five. | `selected = 25`<br>`latest = 25` |  | [`MONITOR.PAS:344`](../../../../src/main/MONITOR.PAS#L344) |
| 4 | Category dispatch | automatic | `category < 4 && categoryEnabled` | Monitor visible | Show the story, optionally open its narration and start automatic timing for enabled categories zero to three. | `paused = 1`<br>`phase = 0`<br>`speechStarted = 0`<br>`automatic = 1`<br>`speechOpen = audioEnabled && hasSound` | `ShowNewsEntry` `PlaySoundEffect` | [`MONITOR.PAS:385`](../../../../src/main/MONITOR.PAS#L385) |
| 5 | Category dispatch | automatic | `category == 4` | Monitor visible | Always show category four and start automatic timing, with narration subject to the audio option and media table. | `paused = 1`<br>`phase = 0`<br>`speechStarted = 0`<br>`automatic = 1`<br>`speechOpen = audioEnabled && hasSound` | `ShowNewsEntry` `PlaySoundEffect` | [`MONITOR.PAS:470`](../../../../src/main/MONITOR.PAS#L470) |
| 6 | Category dispatch | automatic | `((category < 4 && !categoryEnabled) \|\| category > 4) && !visible` | Hidden | Keep the new story in history without opening the hidden monitor. |  |  | [`MONITOR.PAS:375`](../../../../src/main/MONITOR.PAS#L375) |
| 7 | Category dispatch | automatic | `((category < 4 && !categoryEnabled) \|\| category > 4) && visible` | Monitor visible | Keep the existing playback state while recording the filtered new story. |  |  | [`MONITOR.PAS:375`](../../../../src/main/MONITOR.PAS#L375) |
| 8 | Hidden | show | `nonempty` | Monitor visible | Manually show a queued story, resetting the playback phase without enabling automatic presentation. | `paused = 1`<br>`phase = 0`<br>`speechStarted = 0`<br>`automatic = 0` | `ShowNewsEntry` | [`MONITOR.PAS:497`](../../../../src/main/MONITOR.PAS#L497) |
| 9 | Hidden | show | `!nonempty` | Hidden | Deactivate the monitor mode button while the queue is empty. |  | `DeactivateModeButton` | [`MONITOR.PAS:557`](../../../../src/main/MONITOR.PAS#L557) |
| 10 | Monitor visible | tick | `automatic` | Evaluate automatic playback | Evaluate the current automatic story on the animation timer. |  |  | [`MONITOR.PAS:769`](../../../../src/main/MONITOR.PAS#L769) |
| 11 | Monitor visible | tick | `!automatic` | Monitor visible | Leave a manually opened story on screen without running the automatic checks. |  |  | [`MONITOR.PAS:769`](../../../../src/main/MONITOR.PAS#L769) |
| 12 | Evaluate automatic playback | automatic | `elapsed >= 3000 && !speechStarted && hasSound && speechOpen` | Check video completion | At three seconds, reduce competition from other sounds and start the opened narration. | `speechStarted = 1` | `DeactivateWaveMixer` `ApplyNewsVolume` `TV.MediaPlayer2.Play` | [`MONITOR.PAS:774`](../../../../src/main/MONITOR.PAS#L774) |
| 13 | Evaluate automatic playback | automatic | `elapsed >= 3000 && !speechStarted && hasSound && !speechOpen` | Check video completion | At three seconds, mark speech start handled when the story has speech media but the player is closed. | `speechStarted = 1` |  | [`MONITOR.PAS:780`](../../../../src/main/MONITOR.PAS#L780) |
| 14 | Evaluate automatic playback | automatic | `elapsed < 3000 \|\| speechStarted \|\| !hasSound` | Check video completion | Proceed to completion checks after updating the presenter artwork. |  |  | [`MONITOR.PAS:788`](../../../../src/main/MONITOR.PAS#L788) |
| 15 | Check video completion | automatic | `((speechOpen && speechEnded) \|\| (!speechOpen && elapsed >= 6000)) && !hasVideo` | Hidden | Close after speech completion or the six-second silent wait when the story has no video. | `paused = 0`<br>`speechOpen = 0`<br>`videoPlaying = 0` | `CloseNewsMonitor` | [`MONITOR.PAS:838`](../../../../src/main/MONITOR.PAS#L838) |
| 16 | Check video completion | automatic | `((speechOpen && speechEnded) \|\| (!speechOpen && elapsed >= 6000)) && hasVideo && phase == 0` | Video started or already active | When ready and in phase zero, start the story video and enter phase one. | `phase = 1`<br>`videoPlaying = 1` | `PlayMonitorVideo` | [`MONITOR.PAS:823`](../../../../src/main/MONITOR.PAS#L823) |
| 17 | Check video completion | automatic | `((speechOpen && speechEnded) \|\| (!speechOpen && elapsed >= 6000)) && hasVideo && phase != 0` | Video started or already active | With a video entry and a nonzero phase, check the existing playback state. |  |  | [`MONITOR.PAS:826`](../../../../src/main/MONITOR.PAS#L826) |
| 18 | Check video completion | automatic | `!((speechOpen && speechEnded) \|\| (!speechOpen && elapsed >= 6000))` | Monitor visible | Keep the story visible while the narration or silent interval is still underway. |  |  | [`MONITOR.PAS:817`](../../../../src/main/MONITOR.PAS#L817) |
| 19 | Video started or already active | automatic | `phase != 2 && phase != 3 && videoPlaying && videoEnded` | Hidden | Stop completed video and close the monitor if the phase permits automatic closure. | `phase = 2`<br>`videoPlaying = 0`<br>`speechOpen = 0`<br>`paused = 0` | `StopMonitorVideo` `CloseNewsMonitor` | [`MONITOR.PAS:832`](../../../../src/main/MONITOR.PAS#L832) |
| 20 | Video started or already active | automatic | `phase == 2 \|\| phase == 3 \|\| !videoPlaying \|\| !videoEnded` | Monitor visible | Keep showing the story if playback is unfinished or the current phase excludes completion. |  |  | [`MONITOR.PAS:826`](../../../../src/main/MONITOR.PAS#L826) |
| 21 | Monitor visible | key-back |  | Monitor visible | Stop any playing video, clamp the selected history slot and redraw. | `speechOpen = videoPlaying ? 0 : speechOpen`<br>`videoPlaying = 0`<br>`selected = max(0, selected - 1)`<br>`phase = 3` | `StopTV` `DrawNewsEntry` | [`MONITOR.PAS:1046`](../../../../src/main/MONITOR.PAS#L1046) |
| 22 | Monitor visible | key-forward |  | Monitor visible | Stop any playing video, clamp the selected history slot and redraw. | `speechOpen = videoPlaying ? 0 : speechOpen`<br>`videoPlaying = 0`<br>`selected = min(latest, selected + 1)`<br>`phase = 3` | `StopTV` `DrawNewsEntry` | [`MONITOR.PAS:1057`](../../../../src/main/MONITOR.PAS#L1057) |
| 23 | Monitor visible | mouse-back |  | Monitor visible | Clamp the selected history slot and redraw the story without issuing a video stop. | `selected = max(0, selected - 1)`<br>`phase = 3` | `DrawNewsEntry` | [`MONITOR.PAS:633`](../../../../src/main/MONITOR.PAS#L633) |
| 24 | Monitor visible | mouse-forward |  | Monitor visible | Clamp the selected history slot and redraw the story without issuing a video stop. | `selected = min(latest, selected + 1)`<br>`phase = 3` | `DrawNewsEntry` | [`MONITOR.PAS:643`](../../../../src/main/MONITOR.PAS#L643) |
| 25 | Monitor visible | close |  | Hidden | Deactivate the monitor button, close any media, hide the monitor and clear the pause flag. | `phase = videoPlaying ? 2 : phase`<br>`videoPlaying = 0`<br>`speechOpen = 0`<br>`paused = 0` | `CloseNewsMonitor` | [`MONITOR.PAS:269`](../../../../src/main/MONITOR.PAS#L269) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `queue` | Queue story | A game event passes a news story to QueueNewsMessage. |
| `show` | Show queued story | Open the monitor for a queued entry without starting automatic presentation. |
| `tick` | Animation tick | Run the visible monitor’s automatic playback update. |
| `key-back` | Left arrow | Browse to the previous entry from the keyboard. |
| `key-forward` | Right arrow | Browse to the next entry from the keyboard. |
| `mouse-back` | Previous control | Release over a matching pressed previous-story control. |
| `mouse-forward` | Next control | Release over a matching pressed next-story control. |
| `close` | Close monitor | Invoke close from an accepted monitor control. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `category` | input | int | 0 | 0..255 | Category table result for the arriving story. |
| `elapsed` | input | int | 0 | 0..2147483647 | Millis elapsed since the current automatic story began. |
| `slot` | input | int | 0 | 0..25 | The first empty queue slot, or slot 25 if none of the first 25 slots is empty. |
| `latest` | internal | int | 0 | 0..25 | The last inserted queue index written by the queue routine. |
| `selected` | internal | int | 0 | 0..25 | The current queue index selected by insertion or browsing. |
| `phase` | internal | int | 0 | 0..3 | Playback phase written by show, video start, stop or history navigation. |
| `nonempty` | internal | bool | 0 |  | The queue has received a story since initialization. |
| `visible` | internal | bool | 0 |  | Whether the news window was visible on entry to the queue call. |
| `categoryEnabled` | input | bool | 0 |  | Whether the option for the incoming category from zero through three is enabled. |
| `audioEnabled` | input | bool | 0 |  | Whether the game’s news speech option is enabled. |
| `hasSound` | input | bool | 0 |  | The selected story has a sound entry other than the kein sentinel. |
| `hasVideo` | input | bool | 0 |  | The selected story has a video entry other than the kein sentinel. |
| `speechEnded` | input | bool | 0 |  | The opened speech player reports that position equals length. |
| `videoEnded` | input | bool | 0 |  | The active video player reports that it has reached the end. |
| `automatic` | internal | bool | 0 |  | The newly presented story enables automatic playback. |
| `speechOpen` | internal | bool | 0 |  | The news narration media device is open. |
| `speechStarted` | internal | bool | 0 |  | The speech start state byte was set by the timer. |
| `videoPlaying` | internal | bool | 0 |  | The video player is open and marked playing. |
| `paused` | output | bool | 0 |  | The monitor’s flag requesting game pause while it displays news. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `LoadNewsMonitorResources` | Object Pascal source |  | [`MONITOR.PAS`](../../../../src/main/MONITOR.PAS) |
| `QueueNewsMessage` | Object Pascal source |  | [`MONITOR.PAS`](../../../../src/main/MONITOR.PAS) |
| `ShowNewsEntry` | Object Pascal source |  | [`MONITOR.PAS`](../../../../src/main/MONITOR.PAS) |
| `UpdateNewsMonitorPlayback` | Object Pascal source |  | [`MONITOR.PAS`](../../../../src/main/MONITOR.PAS) |
| `PlayMonitorVideo` | Object Pascal source |  | [`MONITOR.PAS`](../../../../src/main/MONITOR.PAS) |
| `StopMonitorVideo` | Object Pascal source |  | [`MONITOR.PAS`](../../../../src/main/MONITOR.PAS) |
| `CloseNewsMonitor` | Object Pascal source |  | [`MONITOR.PAS`](../../../../src/main/MONITOR.PAS) |
| `HandleMonitorImageMouseUp` | Object Pascal source |  | [`MONITOR.PAS`](../../../../src/main/MONITOR.PAS) |
| `TFernseher.FormKeyDown` | Object Pascal source |  | [`MONITOR.PAS`](../../../../src/main/MONITOR.PAS) |
| `THauptschirm.AnimationsTimerTimer` | Object Pascal source |  | [`SCHIRM.PAS`](../../../../src/main/SCHIRM.PAS) |

## Notes

- The insertion slot is sampled from the source scan. The index-25 branch shifts entries even when slot 25 is empty, so the model preserves the observed scan result as an input. Media-open, timing and completion cues model successful device operations. Mouse and keyboard browse differ: only the keyboard paths stop playing video first. The main animation callback calls the playback updater while the form is visible. FREE_DATA uses AVIPlaybackFinished for the video completion test.
