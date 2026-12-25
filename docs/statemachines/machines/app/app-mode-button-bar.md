# Main screen mode button bar

Generated from [`data/app/app-mode-button-bar.json`](../../data/app/app-mode-button-bar.json). Do not edit.

[Atlas](../../README.md) / [app](README.md) / [Holiday Island](holiday-island.md) / [Holiday Island application flow](app-overview.md)

The 23 buttons along the main screen (file menu, pause, options, news monitor, finance, overview map, the build and terrain tools 6 to 20, sabotage 21 and the default pointer 22) keep a pressed flag in MAP.ModeButtonStates. ToggleSelectedModeButton opens the window or tool behind a released button and closes it for a pressed one. Tool buttons share MAP.ActiveMapToolMode; leaving a tool falls back to the build menu tool or to pointer mode 22.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/app-mode-button-bar) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/app-mode-button-bar)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 2 (Feature) | 3 | 11 | `MAP.ActiveMapToolMode` |

![Main screen mode button bar](../../svg/app/app-mode-button-bar.svg)

```mermaid
stateDiagram-v2
    state "Pointer mode" as s0
    state "Dispatch click" as s1
    state "Map tool active" as s2
    [*] --> s0
    s0 --> s1: click
    s2 --> s1: click
    s1 --> s0: [!pressed && item ≤ 5 && tool == 22]
    s1 --> s2: [!pressed && item ≤ 5 && tool != 22]
    s1 --> s0: [pressed && item ≤ 5 && tool == 22]
    s1 --> s2: [pressed && item ≤ 5 && tool != 22]
    s1 --> s2: [!pressed && item ≥ 6 && item ≤ 21]
    s1 --> s0: [!pressed && item == 22]
    s1 --> s0: [pressed && item == 22]
    s1 --> s0: [pressed && item ≥ 6 && item ≤ 21 && (build_me…]
    s1 --> s2: [pressed && item ≥ 6 && item ≤ 21 && !build_me…]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Pointer mode |  | initial | ActiveMapToolMode is 22: clicks on the island select rather than build. |  |
| Dispatch click |  | choice | The pressed state and item index decide which window or tool is toggled. |  |
| Map tool active |  | normal | A build, terrain or sabotage tool (6 to 21) owns the map cursor; the build menu may show its options. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Pointer mode | click |  | Dispatch click | A click in pointer mode is dispatched. |  |  | [`SESSION.PAS:478`](../../../../src/main/SESSION.PAS#L478) |
| 1 | Map tool active | click |  | Dispatch click | A click while a tool is active is dispatched. |  |  | [`SESSION.PAS:478`](../../../../src/main/SESSION.PAS#L478) |
| 2 | Dispatch click | automatic | `!pressed && item <= 5 && tool == 22` | Pointer mode | A window button opens its window (file menu, pause, options, news, finance or overview map); the tool is unchanged. | `windows_open++` | `ActivateModeButton` `PAUSE.ShowPauseWindow` `OPTIONEN.TOptionenform.ShowOptionsWindow` | [`SESSION.PAS:547`](../../../../src/main/SESSION.PAS#L547) |
| 3 | Dispatch click | automatic | `!pressed && item <= 5 && tool != 22` | Map tool active | A window opens while a tool stays active. | `windows_open++` | `ActivateModeButton` | [`SESSION.PAS:547`](../../../../src/main/SESSION.PAS#L547) |
| 4 | Dispatch click | automatic | `pressed && item <= 5 && tool == 22` | Pointer mode | Releasing a window button closes that window. | `windows_open = max(windows_open - 1, 0)` | `DeactivateModeButton` `PAUSE.ClosePauseWindow` `MONITOR.CloseNewsMonitor` | [`SESSION.PAS:504`](../../../../src/main/SESSION.PAS#L504) |
| 5 | Dispatch click | automatic | `pressed && item <= 5 && tool != 22` | Map tool active | Releasing a window button closes the window; the tool stays. | `windows_open = max(windows_open - 1, 0)` | `DeactivateModeButton` | [`SESSION.PAS:504`](../../../../src/main/SESSION.PAS#L504) |
| 6 | Dispatch click | automatic | `!pressed && item >= 6 && item <= 21` | Map tool active | A tool button replaces the previous tool, releases its button and (for build tools) shows the build menu; sabotage shows the sabotage window. | `tool = item` | `ActivateModeButton` `DeactivateMappedModeButton` `BAUMENU.ShowBuildMenuForActiveTool` | [`SESSION.PAS:543`](../../../../src/main/SESSION.PAS#L543) |
| 7 | Dispatch click | automatic | `!pressed && item == 22` | Pointer mode | The pointer button ends the current tool. | `tool = 22` | `ActivateModeButton` `DeactivateMappedModeButton` | [`SESSION.PAS:637`](../../../../src/main/SESSION.PAS#L637) |
| 8 | Dispatch click | automatic | `pressed && item == 22` | Pointer mode | Clicking the already pressed pointer button keeps pointer mode. | `tool = 22` | `ActivateModeButton` | [`SESSION.PAS:536`](../../../../src/main/SESSION.PAS#L536) |
| 9 | Dispatch click | automatic | `pressed && item >= 6 && item <= 21 && (build_menu_shown \|\| tool < 9 \|\| tool == 16 \|\| tool > 20)` | Pointer mode | Releasing a tool button falls back to pointer mode; an expanded build menu is collapsed. | `tool = 22` | `DeactivateModeButton` `RestoreBuildOrDefaultMode` `TBaumenue.CollapseBuildMenu` | [`SESSION.PAS:437`](../../../../src/main/SESSION.PAS#L437) |
| 10 | Dispatch click | automatic | `pressed && item >= 6 && item <= 21 && !build_menu_shown && tool >= 9 && tool <= 20 && tool != 16` | Map tool active | For build tools 9 to 15 and 17 to 20 with the menu collapsed, releasing re-opens the build menu and re-presses the tool's mapped button instead. |  | `DeactivateModeButton` `RestoreBuildOrDefaultMode` `BAUMENU.ShowBuildMenuForActiveTool` | [`SESSION.PAS:445`](../../../../src/main/SESSION.PAS#L445) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `click` | Mode button clicked | HandleModeButtonClick: the hovered item is updated and toggled; button sound 9 plays unless no item is hovered. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `item` | input | int | 22 | 0 = file menu, 1 = pause, 2 = options, 3 = news monitor, 4 = finance, 5 = overview map, 6 = tool 6, 17 = tool 17, 21 = sabotage, 22 = pointer | MAP.MainMenuItemIndex: the mode button under the cursor when the click is handled. |
| `pressed` | input | bool | 0 |  | MAP.ModeButtonStates[item] = 1 before the click: the button is already pressed, so the click releases it. |
| `build_menu_shown` | input | bool | 0 |  | TBuildMenuState.ActiveToolLayoutShown: the build menu is expanded for the current tool when a tool button is released. |
| `tool` | output | int | 22 | 0..22 | MAP.ActiveMapToolMode: current map tool, 22 for the plain pointer. |
| `windows_open` | output | int | 0 |  | Count of window buttons (0 to 5) currently pressed in this model; each opens its own window. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `ToggleSelectedModeButton` | Object Pascal source |  | [`SESSION.PAS`](../../../../src/main/SESSION.PAS) |
| `HandleModeButtonClick` | Object Pascal source |  | [`SESSION.PAS`](../../../../src/main/SESSION.PAS) |
| `ActivateModeButton` | Object Pascal source |  | [`SESSION.PAS`](../../../../src/main/SESSION.PAS) |
| `DeactivateModeButton` | Object Pascal source |  | [`SESSION.PAS`](../../../../src/main/SESSION.PAS) |
| `RestoreBuildOrDefaultMode` | Object Pascal source |  | [`SESSION.PAS`](../../../../src/main/SESSION.PAS) |
| `DeactivateMappedModeButton` | Object Pascal source |  | [`SESSION.PAS`](../../../../src/main/SESSION.PAS) |
| `DeactivateModeAndSelectDefault` | Object Pascal source |  | [`SESSION.PAS`](../../../../src/main/SESSION.PAS) |

## Sub-machines

- [Pause window](app-pause-window.md) · Mode button 1 creates a TPauseform, stops the island animation timer, disables the other windows and shows Pause1.BMP centred on screen. Any key or a click on the picture closes it again, restores the windows, deactivates mode button 1 and resumes the animation.

## Notes

- The model keeps one tool and a window counter; the real bar stores 23 independent pressed flags in MAP.ModeButtonStates, redrawn by RefreshModeButtonBar (SESSION.PAS:408).
- Release of a tool button calls RestoreBuildOrDefaultMode with the current ActiveMapToolMode (SESSION.PAS:433), which tests 9..15 and 17..20. Item 17 also clears DragPreviewActiveFlag; item 21 hides the sabotage window first.
- Experimental: under MULTIPLAYER a LAN match refuses the file menu (status text 'Saving is unavailable in LAN play') and ignores items 1 to 3 for company 2 (SESSION.PAS:484-496).
- The pause button's window is detailed in app-pause-window.
- SESSION.PAS also holds economy table loading and window-state save/load (WriteEconomyAndWindowStates, ReadEconomyAndWindowStates); those are file I/O without a state variable and are not modelled.
