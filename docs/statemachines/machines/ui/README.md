# ui state machines

Generated. Do not edit.

[Atlas](../../README.md) · [Coverage](../../coverage.md)

15 machines, 67 states, 230 transitions. 16 of 16 source files ruled on.

## Hierarchy

- [Interface interaction surfaces](ui-overview.md) (dispatcher, level 1, 15 states)
  - [Bitmap button press and activation](ui-bitmap-button.md) (protocol, level 2, 2 states)
  - [Build menu](ui-build-menu.md) (fsm, level 2, 3 states)
  - [Building overview menu](ui-building-overview.md) (dispatcher, level 2, 2 states)
  - [Compass panel and map facing](ui-compass.md) (fsm, level 2, 2 states)
  - [Context hint display](ui-context-hints.md) (lifecycle, level 2, 4 states)
  - [Credits window lifetime](ui-credits.md) (lifecycle, level 2, 5 states)
  - [German retail MIDI playlist](ui-midi-playlist.md) (protocol, level 2, 3 states)
  - [High-score display and categories](ui-high-scores.md) (fsm, level 2, 2 states)
  - [Main animation timer tick](ui-main-animation-timer.md) (sequence, level 2, 13 states)
  - [Main map vertical scrollbar](ui-vertical-scrollbar.md) (protocol, level 2, 3 states)
  - [Main window keyboard shortcuts](ui-main-shortcuts.md) (dispatcher, level 2, 2 states)
  - [Map tile information box](ui-info-box.md) (fsm, level 2, 3 states)
  - [Options window and modal children](ui-options.md) (lifecycle, level 2, 4 states)
  - [Shared captions and context hint resources](ui-common-text.md) (lifecycle, level 2, 4 states)

## All machines

| Machine | Kind | Level | States | Transitions | Evidence | Summary |
| --- | --- | ---: | ---: | ---: | --- | --- |
| [Bitmap button press and activation](ui-bitmap-button.md) | protocol | 2 | 2 | 5 | source | A bitmap button latches on an enabled hit; the next mouse-up redraws it released and activates only if the release hits its bounds. |
| [Build menu](ui-build-menu.md) | fsm | 2 | 3 | 14 | source | The build palette chooses a per-tool layout, holds a pressed control until release, and can collapse with or without keeping the selected tool. |
| [Building overview menu](ui-building-overview.md) | dispatcher | 2 | 2 | 8 | source | The building overview can locate, repair and reprice the selected row. Access to the selection is bounded by the last populated row. |
| [Compass panel and map facing](ui-compass.md) | fsm | 2 | 2 | 8 | source | The compass expands from the main window, marks the current map facing and offers four mutually exclusive orientation buttons. |
| [Context hint display](ui-context-hints.md) | lifecycle | 2 | 4 | 7 | source | The hint is a height-collapsed form that redraws and repositions when the type changes or the hint is re-expanded. |
| [Credits window lifetime](ui-credits.md) | lifecycle | 2 | 5 | 4 | source | Credits is allocated on demand, disables Options while open and frees its bitmaps and form on normal closure. |
| [German retail MIDI playlist](ui-midi-playlist.md) | protocol | 2 | 3 | 7 | source | Music uses a saved position sample to detect a stalled track, then walks a circular seven-track playlist. |
| [High-score display and categories](ui-high-scores.md) | fsm | 2 | 2 | 20 | source | High scores opens with a caller-dependent return path, supports category changes and clears ten saved rows of the displayed category. |
| [Interface interaction surfaces](ui-overview.md) | dispatcher | 1 | 15 | 14 | source | Map controls, Options and startup expose independent interface panels. Each link opens the corresponding local protocol or lifecycle. |
| [Main animation timer tick](ui-main-animation-timer.md) | sequence | 2 | 13 | 40 | source | The timer services UI status, simulation counters, scheduled node events, scrolling and actor rendering in source order. |
| [Main map vertical scrollbar](ui-vertical-scrollbar.md) | protocol | 2 | 3 | 9 | source | A vertical scrollbar press either starts an arrow or page repeat or grabs the thumb. Mouse-up clears the drag and repeat flags. |
| [Main window keyboard shortcuts](ui-main-shortcuts.md) | dispatcher | 2 | 2 | 47 | source | Exact modifier combinations select mode buttons, pan or rotate the map, request exit or apply a hidden balance shortcut. |
| [Map tile information box](ui-info-box.md) | fsm | 2 | 3 | 34 | source | The information tool supports a momentary display on single click and a latched display on double click. |
| [Options window and modal children](ui-options.md) | lifecycle | 2 | 4 | 10 | source | Options pauses main animation, takes control of input and can temporarily hand input to either scores or credits. |
| [Shared captions and context hint resources](ui-common-text.md) | lifecycle | 2 | 4 | 3 | source | Shared text loading allocates caption and hint tables, parses Sonstige.txt and derives currency text from common caption row 5. |
