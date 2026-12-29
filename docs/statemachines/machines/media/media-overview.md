# Graphics, sound and presentation

Generated from [`data/media/media-overview.json`](../../data/media/media-overview.json). Do not edit.

[Atlas](../../README.md) / [media](README.md) / [Holiday Island](../app/holiday-island.md)

The shared resource path allocates application assets, loads session art and initializes the renderer and game subsystems, then tears them down together.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/media-overview) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/media-overview)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| lifecycle | 1 (Slice overview) | 6 | 5 |  |

![Graphics, sound and presentation](../../svg/media/media-overview.svg)

```mermaid
stateDiagram-v2
    state "Unallocated" as s0
    state "Base resources" as s1
    state "Session bitmaps" as s2
    state "Session renderer" as s3
    state "Session ready" as s4
    state "Released" as s5
    [*] --> s0
    s0 --> s1: initialize
    s1 --> s2: load
    s2 --> s3
    s3 --> s4
    s4 --> s5: release
    s5 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Unallocated |  | initial | Application resources have yet to be initialized. |  |
| Base resources |  | normal | Core grids, fonts and wave output have been initialized. | [Wave mixer lifecycle](wave-mixer-lifecycle.md) |
| Session bitmaps |  | normal | Game bitmaps have been loaded during session startup. | [HD map sprite blit](map-atlas-blit.md) (Plus only) |
| Session renderer |  | normal | Render tables are loaded and the session can draw map rectangles. | [Projected map rectangle redraw](map-rect-redraw.md) |
| Session ready |  | normal | Session resources and animation subsystems have been initialized. |  |
| Released |  | final | ReleaseGameSession has finished freeing session and application resources. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Unallocated | initialize |  | Base resources | Initialize grids, the coordinate mapping, fonts and the wave mixer. |  | `InitializeMapDataGrids` `AllocateMapLayers` `InitializeGameDataTables` `InitializeIsometricCoordinateGrid` `InitializeFontResources` `InitializeWaveMixer` `COMMONTX.InitializeCommonTextResources` | [`GAMELOAD.PAS:274`](../../../../src/main/GAMELOAD.PAS#L274) |
| 1 | Base resources | load |  | Session bitmaps | Load game data tables and bitmap assets, then report 50 percent. |  | `LoadGameDataTables` `LoadGameBitmaps` | [`GAMELOAD.PAS:317`](../../../../src/main/GAMELOAD.PAS#L317) |
| 2 | Session bitmaps | automatic |  | Session renderer | Allocate render tables after the subsystem initialization reaches the rendering stage. |  | `DARSTELL.AllocateAndLoadRenderTables` | [`GAMELOAD.PAS:256`](../../../../src/main/GAMELOAD.PAS#L256) |
| 3 | Session renderer | automatic |  | Session ready | Finish subsystem startup and report 100 percent. |  | `SOUND.AllocateSabotageAndBuildingEventBuffers` `MIDIPLAY.ResetMidiPlaylist` `WASNUN.UpdateProgressPercent` | [`GAMELOAD.PAS:258`](../../../../src/main/GAMELOAD.PAS#L258) |
| 4 | Session ready | release |  | Released | Close MIDI, free render tables and bitmaps, and shut down the application resources. |  | `MIDIPLAY.CloseMidiPlayer` `SOUND.FreeSabotageBuffer` `DARSTELL.FreeRenderTables` `ReleaseGameResources` | [`GAMELOAD.PAS:333`](../../../../src/main/GAMELOAD.PAS#L333) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `initialize` | Initialize | Initialize the application-level game resources. |
| `load` | Load | Load session resources and report startup progress. |
| `release` | Release | Release the resources for the running game session. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `InitializeGameResources` | Object Pascal source |  | [`GAMELOAD.PAS`](../../../../src/main/GAMELOAD.PAS) |
| `LoadGameResources` | Object Pascal source |  | [`GAMELOAD.PAS`](../../../../src/main/GAMELOAD.PAS) |
| `InitializeGameSubsystems` | Object Pascal source |  | [`GAMELOAD.PAS`](../../../../src/main/GAMELOAD.PAS) |
| `ReleaseGameSession` | Object Pascal source |  | [`GAMELOAD.PAS`](../../../../src/main/GAMELOAD.PAS) |

## Sub-machines

- [Game calendar rollover](game-calendar-rollover.md) · Advance the date by a day using the native month-length table, wrapping the month and year when needed.
- [HD map sprite blit](map-atlas-blit.md) (Plus only) · Experimental HD map blits choose a native copy at scale 1, or try a bound 2× atlas before stretching the native bitmap.
- [HD outline text and bitmap fallback](hd-outline-text.md) (Plus only) · Experimental HD text selects an outline font for supported inks and glyphs, falling back to the atlas for each glyph that cannot be rendered.
- [Projected map rectangle redraw](map-rect-redraw.md) · Project a changed tile rectangle in the current facing and redraw its column span if the projected bounds intersect the viewport.
- [Shared MIDI playlist](english-midi-playlist.md) · The shared music timer detects an unchanged media position and advances over disabled tracks in a seven-entry playlist.
- [Venue event countdown](building-special-event.md) · A building special-event slot picks a venue-specific delay, then runs scheduled appearance, map, ratings, actor and news changes before the slot becomes free.
- [Wave effect replay gate](wave-effect-cooldown.md) · Each sound effect has a replay countdown. The playback routine resolves aliases before checking readiness, and actor updates decrement positive countdowns.
- [Wave mixer lifecycle](wave-mixer-lifecycle.md) · The mixer is gated by a game feature flag. Initialization builds sample handles and requests activation, while later calls can deactivate, reactivate or free the mixer.

## Notes

- The transition sequence follows the shared GAMELOAD definitions. The linked atlas blit is an experimental HD detail. Sibling studies cover calendar, MIDI, wave mixer, sound replay, HD glyphs and building events.
