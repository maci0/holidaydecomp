# media state machines

Generated. Do not edit.

[Atlas](../../README.md) · [Coverage](../../coverage.md)

9 machines, 29 states, 94 transitions. 7 of 7 source files ruled on.

## Hierarchy

- [Graphics, sound and presentation](media-overview.md) (lifecycle, level 1, 6 states)
  - [English MIDI playlist](english-midi-playlist.md) (fsm, level 2, 4 states)
  - [Game calendar rollover](game-calendar-rollover.md) (fsm, level 2, 2 states)
  - [HD map sprite blit](map-atlas-blit.md) (HD / network mod only) (dispatcher, level 2, 2 states)
  - [HD outline text and bitmap fallback](hd-outline-text.md) (HD / network mod only) (lifecycle, level 2, 4 states)
  - [Projected map rectangle redraw](map-rect-redraw.md) (dispatcher, level 2, 3 states)
  - [Venue event countdown](building-special-event.md) (fsm, level 2, 2 states)
  - [Wave effect replay gate](wave-effect-cooldown.md) (fsm, level 2, 2 states)
  - [Wave mixer lifecycle](wave-mixer-lifecycle.md) (lifecycle, level 2, 4 states)

## All machines

| Machine | Kind | Level | States | Transitions | Evidence | Summary |
| --- | --- | ---: | ---: | ---: | --- | --- |
| [English MIDI playlist](english-midi-playlist.md) | fsm | 2 | 4 | 16 | source | The English music timer detects an unchanged media position and advances over disabled tracks in a seven-entry playlist. |
| [Game calendar rollover](game-calendar-rollover.md) | fsm | 2 | 2 | 4 | source | Advance the date by a day using the native month-length table, wrapping the month and year when needed. |
| [Graphics, sound and presentation](media-overview.md) | lifecycle | 1 | 6 | 5 | source | The German resource path allocates application assets, loads session art and initializes the renderer and game subsystems, then tears them down together. |
| [HD map sprite blit](map-atlas-blit.md) (HD / network mod only) | dispatcher | 2 | 2 | 4 | source | Experimental HD map blits choose a native copy at scale 1, or try a bound 2× atlas before stretching the native bitmap. |
| [HD outline text and bitmap fallback](hd-outline-text.md) (HD / network mod only) | lifecycle | 2 | 4 | 10 | source | Experimental HD text selects an outline font for supported inks and glyphs, falling back to the atlas for each glyph that cannot be rendered. |
| [Projected map rectangle redraw](map-rect-redraw.md) | dispatcher | 2 | 3 | 7 | source | Project a changed tile rectangle in the current facing and redraw its column span if the projected bounds intersect the viewport. |
| [Venue event countdown](building-special-event.md) | fsm | 2 | 2 | 26 | source | A building special-event slot picks a venue-specific delay, then runs scheduled appearance, map, ratings, actor and news changes before the slot becomes free. |
| [Wave effect replay gate](wave-effect-cooldown.md) | fsm | 2 | 2 | 6 | source | Each sound effect has a replay countdown. The playback routine resolves aliases before checking readiness, and actor updates decrement positive countdowns. |
| [Wave mixer lifecycle](wave-mixer-lifecycle.md) | lifecycle | 2 | 4 | 16 | source | The mixer is gated by a game feature flag. Initialization builds sample handles and requests activation, while later calls can deactivate, reactivate or free the mixer. |
