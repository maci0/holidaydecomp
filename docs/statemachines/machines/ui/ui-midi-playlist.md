# German retail MIDI playlist

Generated from [`data/ui/ui-midi-playlist.json`](../../data/ui/ui-midi-playlist.json). Do not edit.

[Atlas](../../README.md) / [ui](README.md) / [Holiday Island](../app/holiday-island.md) / [Interface interaction surfaces](ui-overview.md)

Music uses a saved position sample to detect a stalled track, then walks a circular seven-track playlist.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/ui-midi-playlist) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/ui-midi-playlist)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| protocol | 2 (Feature) | 3 | 7 |  |

![German retail MIDI playlist](../../svg/ui/ui-midi-playlist.svg)

```mermaid
stateDiagram-v2
    state "Off" as s0
    state "Polling" as s1
    state "Choose track" as s2
    [*] --> s0
    s0 --> s1: enable-music
    s1 --> s0: disable-music
    s1 --> s1: close-device
    s1 --> s1: sample-position [position != saved]
    s1 --> s2: sample-position [position == saved]
    s2 --> s2: [track != previous && (enabledMask & (1 ＜＜ track…]
    s2 --> s1: [track == previous || (enabledMask & (1 ＜＜ track…]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Off |  | initial | The music enable option is clear, so update leaves playback alone. |  |
| Polling |  | normal | The music option is enabled and the game can sample player position. |  |
| Choose track |  | choice | The old track is remembered while disabled alternatives are skipped. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Off | enable-music |  | Polling | Open the selected MIDI file, request play and set the option. | `saved = 12345` | `MusikMediaPlayer.Open` `MusikMediaPlayer.Play` | [`BAUMENU.PAS:1337`](../../../../src/main/BAUMENU.PAS#L1337) |
| 1 | Polling | disable-music |  | Off | Stop and close the media player and clear the option. |  | `MusikMediaPlayer.Stop` `MusikMediaPlayer.Close` | [`BAUMENU.PAS:1348`](../../../../src/main/BAUMENU.PAS#L1348) |
| 2 | Polling | close-device |  | Polling | Stop, eject and close the device while preserving the enable option. |  | `MusikMediaPlayer.Stop` `MusikMediaPlayer.Eject` `MusikMediaPlayer.Close` | [`BAUMENU.PAS:1321`](../../../../src/main/BAUMENU.PAS#L1321) |
| 3 | Polling | sample-position | `position != saved` | Polling | Save the changed position and let the running track continue. | `saved = position` |  | [`BAUMENU.PAS:1298`](../../../../src/main/BAUMENU.PAS#L1298) |
| 4 | Polling | sample-position | `position == saved` | Choose track | Remember the old index and advance to the first candidate. | `previous = track`<br>`track = (track + 1) % 7` |  | [`BAUMENU.PAS:1279`](../../../../src/main/BAUMENU.PAS#L1279) |
| 5 | Choose track | automatic | `track != previous && (enabledMask & (1 << track)) == 0` | Choose track | Skip a disabled candidate until the scan returns to its original index. | `track = (track + 1) % 7` |  | [`BAUMENU.PAS:1283`](../../../../src/main/BAUMENU.PAS#L1283) |
| 6 | Choose track | automatic | `track == previous \|\| (enabledMask & (1 << track)) != 0` | Polling | Use the enabled candidate or the original index after a full circuit. Sample the new device position. | `saved = afterPosition` | `MusikMediaPlayer.Stop (if error clear)` `MusikMediaPlayer.Eject (if error clear)` `MusikMediaPlayer.Close` `MusikMediaPlayer.Open (if error clear)` `MusikMediaPlayer.Play (if error clear)` | [`BAUMENU.PAS:1291`](../../../../src/main/BAUMENU.PAS#L1291) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `enable-music` | Enable music | Open the selected MIDI file, request play and set the option. |
| `disable-music` | Disable music | Stop and close the media player and clear the option. |
| `close-device` | Close device | Stop, eject and close the device while preserving the enable option. |
| `sample-position` | Sample position | Poll the current MIDI playback position. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `position` | input | int | 0 |  | Position exposed by the media player before an update. |
| `afterPosition` | input | int | 0 |  | Position reported by the player after any reopen attempt. |
| `saved` | internal | int | 12345 |  | Last sampled position or the reset sentinel 12345. |
| `track` | output | int | 0 | 0..6 | Zero-based index of the selected MIDI playlist item. |
| `previous` | internal | int | 0 | 0..6 | Playlist index before the circular search began. |
| `enabledMask` | input | int | 127 | 0..127 | Seven track enable bits, one bit per playlist index. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `StartMusicPlayback` | Object Pascal source |  | [`BAUMENU.PAS`](../../../../src/main/BAUMENU.PAS) |
| `StopMusicPlayback` | Object Pascal source |  | [`BAUMENU.PAS`](../../../../src/main/BAUMENU.PAS) |
| `CloseMidiPlayer` | Object Pascal source |  | [`BAUMENU.PAS`](../../../../src/main/BAUMENU.PAS) |
| `UpdateMidiPlayback` | Object Pascal source |  | [`BAUMENU.PAS`](../../../../src/main/BAUMENU.PAS) |

## Notes

- Media-player operations are recorded as calls. The enabled option stays set when CloseMidiPlayer closes the device. Actual playback success depends on the driver.
- This is the non-English BAUMENU implementation. The English edition uses MIDIPLAY.
- A stopped position sample triggers the same search whether the track ended or the position simply did not advance.
