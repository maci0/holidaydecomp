# English MIDI playlist

Generated from [`data/media/english-midi-playlist.json`](../../data/media/english-midi-playlist.json). Do not edit.

[Atlas](../../README.md) / [media](README.md) / [Holiday Island](../app/holiday-island.md) / [Graphics, sound and presentation](media-overview.md)

The English music timer detects an unchanged media position and advances over disabled tracks in a seven-entry playlist.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/english-midi-playlist) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/english-midi-playlist)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 2 (Feature) | 4 | 16 |  |

![English MIDI playlist](../../svg/media/english-midi-playlist.svg)

```mermaid
stateDiagram-v2
    state "Off" as s0
    state "On" as s1
    state "Find track" as s2
    state "Try track" as s3
    state "any state" as any_state
    [*] --> s0
    s0 --> s1: start [!hd_win32]
    s0 --> s1: start [hd_win32 && reopen_ok]
    s0 --> s0: start [hd_win32 && !reopen_ok]
    s1 --> s0: stop [!hd_win32]
    s1 --> s0: stop [hd_win32]
    s1 --> s1: poll [hd_win32 && !player_open]
    s1 --> s1: poll [(!hd_win32 || player_open) && position != saved…]
    s1 --> s2: poll [(!hd_win32 || player_open) && position == saved…]
    s2 --> s2: [(enabled_mask & (1 ＜＜ track)) == 0 && track != …]
    s2 --> s3: [(enabled_mask & (1 ＜＜ track)) != 0 || track == …]
    s3 --> s1: [!hd_win32]
    s3 --> s1: [hd_win32 && !reopen_ok]
    s3 --> s1: [hd_win32 && reopen_ok]
    any_state --> any_state: reset
    s1 --> s1: close [!hd_win32]
    any_state --> any_state: close [hd_win32]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Off |  | initial | The music option is disabled. |  |
| On |  | normal | The music option is enabled and polls can update playback. |  |
| Find track |  | choice | Search forward through the circular playlist. |  |
| Try track |  | choice | Assign the selected track and attempt playback. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Off | start | `!hd_win32` | On | Retail opens and plays the selected file and sets the enabled flag. | `saved_position = 12345` | `MusikMediaPlayer.Open` `MusikMediaPlayer.Play` | [`MIDIPLAY.PAS:178`](../../../../src/main/MIDIPLAY.PAS#L178) |
| 1 | Off | start | `hd_win32 && reopen_ok` | On | HD enables music when its player remains open after playback starts. | `saved_position = 12345`<br>`player_open = 1` | `TryOpenMidiPlayer` `PlayOpenMidiPlayer` | [`MIDIPLAY.PAS:174`](../../../../src/main/MIDIPLAY.PAS#L174) |
| 2 | Off | start | `hd_win32 && !reopen_ok` | Off | HD keeps music disabled when its startup attempt fails. | `saved_position = 12345`<br>`player_open = 0` | `TryOpenMidiPlayer` `PlayOpenMidiPlayer` | [`MIDIPLAY.PAS:172`](../../../../src/main/MIDIPLAY.PAS#L172) |
| 3 | On | stop | `!hd_win32` | Off | Retail stops and closes the player, then clears the music option. |  | `MusikMediaPlayer.Stop` `MusikMediaPlayer.Close` | [`MIDIPLAY.PAS:194`](../../../../src/main/MIDIPLAY.PAS#L194) |
| 4 | On | stop | `hd_win32` | Off | HD closes any open player and clears the music option. | `player_open = 0` | `CloseOpenMidiPlayer` | [`MIDIPLAY.PAS:187`](../../../../src/main/MIDIPLAY.PAS#L187) |
| 5 | On | poll | `hd_win32 && !player_open` | On | HD skips the update when there is no open MIDI device. |  |  | [`MIDIPLAY.PAS:95`](../../../../src/main/MIDIPLAY.PAS#L95) |
| 6 | On | poll | `(!hd_win32 \|\| player_open) && position != saved_position` | On | Save the media position when playback has advanced. | `saved_position = position` |  | [`MIDIPLAY.PAS:130`](../../../../src/main/MIDIPLAY.PAS#L130) |
| 7 | On | poll | `(!hd_win32 \|\| player_open) && position == saved_position` | Find track | Save the old track and advance with wraparound. | `previous_track = track`<br>`track = (track + 1) % 7` |  | [`MIDIPLAY.PAS:101`](../../../../src/main/MIDIPLAY.PAS#L101) |
| 8 | Find track | automatic | `(enabled_mask & (1 << track)) == 0 && track != previous_track` | Find track | Skip another disabled track while away from the starting index. | `track = (track + 1) % 7` |  | [`MIDIPLAY.PAS:106`](../../../../src/main/MIDIPLAY.PAS#L106) |
| 9 | Find track | automatic | `(enabled_mask & (1 << track)) != 0 \|\| track == previous_track` | Try track | Use an enabled track or stop searching once the scan comes full circle. |  |  | [`MIDIPLAY.PAS:104`](../../../../src/main/MIDIPLAY.PAS#L104) |
| 10 | Try track | automatic | `!hd_win32` | On | Assign the selected file, attempt retail playback and sample the position. | `saved_position = position_after_play` | `MusikMediaPlayer.Stop` `MusikMediaPlayer.Eject` `MusikMediaPlayer.Close` `MusikMediaPlayer.Open` `MusikMediaPlayer.Play` | [`MIDIPLAY.PAS:122`](../../../../src/main/MIDIPLAY.PAS#L122) |
| 11 | Try track | automatic | `hd_win32 && !reopen_ok` | On | HD exits early on a failed playback attempt and retains the previous position. | `player_open = 0` | `CloseOpenMidiPlayer` `TryOpenMidiPlayer` `PlayOpenMidiPlayer` | [`MIDIPLAY.PAS:115`](../../../../src/main/MIDIPLAY.PAS#L115) |
| 12 | Try track | automatic | `hd_win32 && reopen_ok` | On | HD samples the new position after successfully opening and playing the next track. | `player_open = 1`<br>`saved_position = position_after_play` | `CloseOpenMidiPlayer` `TryOpenMidiPlayer` `PlayOpenMidiPlayer` | [`MIDIPLAY.PAS:130`](../../../../src/main/MIDIPLAY.PAS#L130) |
| 13 | any state | reset |  | same state | Enable every track and restore the initial playlist position. | `enabled_mask = 127`<br>`track = 0`<br>`saved_position = 12345` |  | [`MIDIPLAY.PAS:139`](../../../../src/main/MIDIPLAY.PAS#L139) |
| 14 | On | close | `!hd_win32` | On | Retail stops, ejects and closes while the option stays enabled. |  | `MusikMediaPlayer.Stop` `MusikMediaPlayer.Eject` `MusikMediaPlayer.Close` | [`MIDIPLAY.PAS:154`](../../../../src/main/MIDIPLAY.PAS#L154) |
| 15 | any state | close | `hd_win32` | same state | HD closes the open player without clearing the user option. | `player_open = 0` | `CloseOpenMidiPlayer` | [`MIDIPLAY.PAS:150`](../../../../src/main/MIDIPLAY.PAS#L150) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `start` | Start | The player enables background music. |
| `stop` | Stop | The caller stops background music. |
| `poll` | Poll | The game polls the media player position. |
| `reset` | Reset | ResetMidiPlaylist restores all seven tracks. |
| `close` | Close | Session cleanup requests closing the media player. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `hd_win32` | input | bool | 0 |  | Use the experimental HD Win32 media-player branch. |
| `player_open` | internal | bool | 0 |  | HD player device is currently open. |
| `track` | internal | int | 0 | 0..6 | SelectedMusicTrack, the playlist index. |
| `previous_track` | internal | int | 0 | 0..6 | Track selection at the start of the current search. |
| `enabled_mask` | input | int | 127 | 0..127 | One bit for each enabled MusicTrackEnabledFlags entry. |
| `position` | input | int | 0 |  | Position read when the player is first polled. |
| `position_after_play` | input | int | 0 |  | Position read after opening and playing another track. |
| `saved_position` | internal | int | 12345 |  | SavedMusicPosition retained from the last poll. |
| `reopen_ok` | input | bool | 1 |  | HD player is still open after the selected track is opened and played. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `StartMusicPlayback` | Object Pascal source |  | [`MIDIPLAY.PAS`](../../../../src/main/MIDIPLAY.PAS) |
| `UpdateMidiPlayback` | Object Pascal source |  | [`MIDIPLAY.PAS`](../../../../src/main/MIDIPLAY.PAS) |
| `ResetMidiPlaylist` | Object Pascal source |  | [`MIDIPLAY.PAS`](../../../../src/main/MIDIPLAY.PAS) |
| `StopMusicPlayback` | Object Pascal source |  | [`MIDIPLAY.PAS`](../../../../src/main/MIDIPLAY.PAS) |
| `CloseMidiPlayer` | Object Pascal source |  | [`MIDIPLAY.PAS`](../../../../src/main/MIDIPLAY.PAS) |

## Notes

- Retail uses successive MPlayer.Error checks around Stop, Eject, Open and Play. The simulator groups those calls. HD Win32 gates polls on player_open, and the reopen_ok input models whether the player remains open after an attempt. CloseMidiPlayer is a resource cleanup routine and leaves the music option untouched.
