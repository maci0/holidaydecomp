# Pause window

Generated from [`data/app/app-pause-window.json`](../../data/app/app-pause-window.json). Do not edit.

[Atlas](../../README.md) / [app](README.md) / [Holiday Island](holiday-island.md) / [Holiday Island application flow](app-overview.md) / [Main screen mode button bar](app-mode-button-bar.md)

Mode button 1 creates a TPauseform, stops the island animation timer, disables the other windows and shows Pause1.BMP centred on screen. Any key or a click on the picture closes it again, restores the windows, deactivates mode button 1 and resumes the animation.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/app-pause-window) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/app-pause-window)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| lifecycle | 3 (Component) | 3 | 4 |  |

![Pause window](../../svg/app/app-pause-window.svg)

```mermaid
stateDiagram-v2
    state "Game running" as s0
    state "Pause picture shown" as s1
    state "Pause form freed" as s2
    [*] --> s0
    s0 --> s1: pause-button
    s1 --> s2: key
    s1 --> s2: click
    s1 --> s2: pause-button-again
    s2 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Game running |  | initial | No pause window exists and the island animates. |  |
| Pause picture shown |  | normal | The 350x210 pause picture is centred on screen, all other windows are disabled (SaveAndDisableOtherWindows(11)) and the animation timer is stopped. |  |
| Pause form freed |  | final | The form hid, its bitmap was freed, focus returned to the main screen and Close freed the form (caFree). |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Game running | pause-button |  | Pause picture shown | The pause window is created and shown with Pause1.BMP. | `animation_running = 0`<br>`pause_button = 1` | `PAUSE.TPauseform.Create` `SCHIRM.PauseMainAnimationTimer` `DATEN.SaveAndDisableOtherWindows` | [`PAUSE.PAS:45`](../../../../src/main/PAUSE.PAS#L45) |
| 1 | Pause picture shown | key |  | Pause form freed | Any key ends the pause. | `animation_running = 1`<br>`pause_button = 0` | `ClosePauseWindow` `DATEN.RestoreWindowEnabledStates` `SCHIRM.ResumeMainAnimationTimer` | [`PAUSE.PAS:90`](../../../../src/main/PAUSE.PAS#L90) |
| 2 | Pause picture shown | click |  | Pause form freed | A click on the picture ends the pause. | `animation_running = 1`<br>`pause_button = 0` | `ClosePauseWindow` | [`PAUSE.PAS:84`](../../../../src/main/PAUSE.PAS#L84) |
| 3 | Pause picture shown | pause-button-again |  | Pause form freed | Toggling the pause mode button off closes the window through the same routine. | `animation_running = 1`<br>`pause_button = 0` | `ClosePauseWindow` | [`SESSION.PAS:482`](../../../../src/main/SESSION.PAS#L482) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `pause-button` | Pause mode button | The player clicks the pause button in the main screen mode bar while it is not pressed. |
| `key` | Any key | The player presses any key while the pause window has focus. |
| `click` | Click on picture | The player clicks the pause picture. |
| `pause-button-again` | Pause button pressed again | The pause mode button is toggled off from the mode bar; ToggleSelectedModeButton calls ClosePauseWindow. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `animation_running` | output | bool | 1 |  | Whether SCHIRM's main animation timer advances the island: 0 between PauseMainAnimationTimer and ResumeMainAnimationTimer. |
| `pause_button` | output | bool | 0 |  | MAP.ModeButtonStates[1]: the pause button in the mode bar is drawn pressed while 1. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TPauseform.ShowPauseWindow` | Object Pascal source |  | [`PAUSE.PAS`](../../../../src/main/PAUSE.PAS) |
| `TPauseform.ClosePauseWindow` | Object Pascal source |  | [`PAUSE.PAS`](../../../../src/main/PAUSE.PAS) |
| `TPauseform.PausebildClick` | Object Pascal source |  | [`PAUSE.PAS`](../../../../src/main/PAUSE.PAS) |
| `TPauseform.FormKeyDown` | Object Pascal source |  | [`PAUSE.PAS`](../../../../src/main/PAUSE.PAS) |
| `TPauseform.FormClose` | Object Pascal source |  | [`PAUSE.PAS`](../../../../src/main/PAUSE.PAS) |
| `ToggleSelectedModeButton` | Object Pascal source |  | [`SESSION.PAS`](../../../../src/main/SESSION.PAS) |

## Notes

- Retail: German builds call DATEN.DeactivateModeButton, English builds SESSION.DeactivateModeButton (PAUSE.PAS:73); both clear ModeButtonStates[1].
- Experimental: HD builds scale the panel with ScalePanel (PAUSE.PAS:63).
- SaveAndDisableOtherWindows(11) (DATEN.PAS:1454) skips only WindowIndexOptions (10) and WindowIndexPause (11), disabling WindowIndexMainScreen (13) and its mode bar; pause-button-again is therefore unreachable via UI clicks while the pause window is shown.
