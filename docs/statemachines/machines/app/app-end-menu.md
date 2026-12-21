# Exit confirmation menu (TEndeform)

Generated from [`data/app/app-end-menu.json`](../../data/app/app-end-menu.json). Do not edit.

[Atlas](../../README.md) / [app](README.md) / [Holiday Island](holiday-island.md) / [Holiday Island application flow](app-overview.md)

The exit menu pauses the island and offers two cancel buttons (regions 1 and 5), a quit button (region 7) and a title bar (region 2) for dragging. MAP.EndMenuResources.PressedControlId remembers which region the left button went down on; the action fires only if the button is released over the same region. Quitting saves Last.map and plays the quit movie; QuitInProgress blocks Space and Escape meanwhile.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/app-end-menu) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/app-end-menu)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 2 (Feature) | 7 | 13 | `MAP.EndMenuResources.PressedControlId` |

![Exit confirmation menu (TEndeform)](../../svg/app/app-end-menu.svg)

```mermaid
stateDiagram-v2
    state "Hidden" as s0
    state "Menu open" as s1
    state "Cancel pressed" as s2
    state "Quit pressed" as s3
    state "Dragging" as s4
    state "Saving and quit movie" as s5
    state "Closed, game resumes" as s6
    [*] --> s0
    s0 --> s1: open
    s1 --> s2: down-cancel
    s1 --> s3: down-quit
    s1 --> s4: down-title
    s4 --> s4: drag
    s4 --> s1: up
    s2 --> s6: up [release_inside]
    s2 --> s1: up [!release_inside]
    s3 --> s5: up [release_inside]
    s3 --> s1: up [!release_inside]
    s1 --> s6: key-cancel [!quit_in_progress]
    s1 --> s5: key-enter
    s5 --> s6: movie-returned
    s6 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Hidden |  | initial | The exit menu is not on screen. |  |
| Menu open |  | normal | Exitform.BMP is shown centred with its captions; the island animation is paused. |  |
| Cancel pressed |  | normal | A cancel button is drawn pressed. |  |
| Quit pressed |  | normal | The quit button is drawn pressed. |  |
| Dragging |  | normal | The menu is collapsed to its 16-pixel title bar and follows the mouse. |  |
| Saving and quit movie |  | normal | The menu hid, the game is saved to Last.map in the map directory and SCHLUSS.ShowQuitMovie runs (see app-ending-window). | [Ending window: outcome movie, summary and quit movie](app-ending-window.md) |
| Closed, game resumes |  | final | The menu hid, bitmaps were freed, windows re-enabled and the animation timer resumed. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Hidden | open |  | Menu open | Opening the menu pauses the island. |  | `PauseMainAnimationTimer` `DATEN.SaveAndDisableOtherWindows` | [`ENDE.PAS:298`](../../../../src/main/ENDE.PAS#L298) |
| 1 | Menu open | down-cancel |  | Cancel pressed | Cancel button goes down with sound 8. | `pressed = 1` | `DrawPressedEndMenuButton` `PlaySoundEffect` | [`ENDE.PAS:176`](../../../../src/main/ENDE.PAS#L176) |
| 2 | Menu open | down-quit |  | Quit pressed | Quit button goes down with sound 8. | `pressed = 7` | `DrawPressedEndMenuButton` `PlaySoundEffect` | [`ENDE.PAS:190`](../../../../src/main/ENDE.PAS#L190) |
| 3 | Menu open | down-title |  | Dragging | Title bar grabbed; the cursor offset is stored and the window collapses to 16 pixels. | `pressed = 2` |  | [`ENDE.PAS:197`](../../../../src/main/ENDE.PAS#L197) |
| 4 | Dragging | drag |  | Dragging | The window follows the cursor within the screen. |  |  | [`ENDE.PAS:211`](../../../../src/main/ENDE.PAS#L211) |
| 5 | Dragging | up |  | Menu open | Releasing restores the full height. | `pressed = 0` |  | [`ENDE.PAS:265`](../../../../src/main/ENDE.PAS#L265) |
| 6 | Cancel pressed | up | `release_inside` | Closed, game resumes | Released on the cancel button: the menu hides and the game continues. | `pressed = 0` | `RestoreReleasedEndMenuButton` `ResumeMainAnimationTimer` | [`ENDE.PAS:228`](../../../../src/main/ENDE.PAS#L228) |
| 7 | Cancel pressed | up | `!release_inside` | Menu open | Released elsewhere: the button pops up and nothing happens. | `pressed = 0` |  | [`ENDE.PAS:225`](../../../../src/main/ENDE.PAS#L225) |
| 8 | Quit pressed | up | `release_inside` | Saving and quit movie | Released on quit: the island is saved to Last.map and the farewell movie starts. | `pressed = 0`<br>`quit_in_progress = 1` | `SaveGameToFile` `SCHLUSS.ShowQuitMovie` | [`ENDE.PAS:253`](../../../../src/main/ENDE.PAS#L253) |
| 9 | Quit pressed | up | `!release_inside` | Menu open | Released elsewhere: quit is not triggered. | `pressed = 0` |  | [`ENDE.PAS:245`](../../../../src/main/ENDE.PAS#L245) |
| 10 | Menu open | key-cancel | `!quit_in_progress` | Closed, game resumes | Space or Escape closes the menu and resumes the game. |  | `ResumeMainAnimationTimer` | [`ENDE.PAS:349`](../../../../src/main/ENDE.PAS#L349) |
| 11 | Menu open | key-enter |  | Saving and quit movie | Return quits directly, saving Last.map first. | `quit_in_progress = 1` | `SaveGameToFile` `SCHLUSS.ShowQuitMovie` | [`ENDE.PAS:357`](../../../../src/main/ENDE.PAS#L357) |
| 12 | Saving and quit movie | movie-returned |  | Closed, game resumes | ShowQuitMovie returns while the movie plays; the flag is cleared. The program itself ends later in FinishEndingMovie. | `quit_in_progress = 0` |  | [`ENDE.PAS:257`](../../../../src/main/ENDE.PAS#L257) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `open` | Exit menu opened | The exit menu is shown (caller outside this slice); FormShow pauses the animation and disables the other windows. |
| `down-cancel` | Press cancel button | Left button goes down on cancel region 1 (region 5 behaves the same). |
| `down-quit` | Press quit button | Left button goes down on quit region 7; button sound 8 plays. |
| `down-title` | Press title bar | Left button goes down on region 2; the form shrinks to 16 pixels high for dragging. |
| `drag` | Move with left button | Mouse moves with the left button held while dragging the title bar; the window follows, clamped to the screen. |
| `up` | Release left button | Left button is released; the pressed region's action fires if release_inside. |
| `key-cancel` | Space or Escape | The player presses Space or Escape. |
| `key-enter` | Return | The player presses Return to quit. |
| `movie-returned` | Quit movie call returns | ShowQuitMovie returned control to the end menu (only happens when the movie path does not halt the program). |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `pressed` | internal | int | 0 | 0 = none, 1 = cancel button A, 2 = title bar drag, 5 = cancel button B, 7 = quit button | MAP.EndMenuResources.PressedControlId: region the left mouse button went down on. |
| `release_inside` | input | bool | 1 |  | PointInEndMenuRegion(X, Y, pressed) at mouse-up: 1 when the button is released over the same region it was pressed on. |
| `quit_in_progress` | internal | bool | 0 |  | TEndeform.QuitInProgress: 1 while Last.map is saved and the quit movie runs, so Space and Escape do nothing. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TEndeform.FormShow` | Object Pascal source |  | [`ENDE.PAS`](../../../../src/main/ENDE.PAS) |
| `TEndeform.EndeImageMouseDown` | Object Pascal source |  | [`ENDE.PAS`](../../../../src/main/ENDE.PAS) |
| `TEndeform.EndeImageMouseMove` | Object Pascal source |  | [`ENDE.PAS`](../../../../src/main/ENDE.PAS) |
| `TEndeform.EndeImageMouseUp` | Object Pascal source |  | [`ENDE.PAS`](../../../../src/main/ENDE.PAS) |
| `TEndeform.FormKeyDown` | Object Pascal source |  | [`ENDE.PAS`](../../../../src/main/ENDE.PAS) |
| `TEndeform.FormHide` | Object Pascal source |  | [`ENDE.PAS`](../../../../src/main/ENDE.PAS) |

## Notes

- Region 5 (cancel B, drawn as button 4) behaves exactly like region 1 (ENDE.PAS:181, ENDE.PAS:234); the model folds both into down-cancel.
- FormHide frees the two bitmaps and calls RestoreWindowEnabledStates (ENDE.PAS:336); it runs on every Hide, including the quit path.
- The caller that shows TEndeform is outside this slice. Experimental HD builds scale the drag height by UIScale (ENDE.PAS:201, ENDE.PAS:263).
