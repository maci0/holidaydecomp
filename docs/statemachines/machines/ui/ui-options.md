# Options window and modal children

Generated from [`data/ui/ui-options.json`](../../data/ui/ui-options.json). Do not edit.

[Atlas](../../README.md) / [ui](README.md) / [Holiday Island](../app/holiday-island.md) / [Interface interaction surfaces](ui-overview.md)

Options pauses main animation, takes control of input and can temporarily hand input to either scores or credits.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/ui-options) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/ui-options)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| lifecycle | 2 (Feature) | 4 | 10 |  |

![Options window and modal children](../../svg/ui/ui-options.svg)

```mermaid
stateDiagram-v2
    state "Closed" as s0
    state "Options" as s1
    state "Scores" as s2
    state "Credits" as s3
    [*] --> s0
    s0 --> s1: open-options
    s1 --> s0: done
    s1 --> s0: close-options
    s1 --> s2: open-scores
    s1 --> s3: open-credits
    s2 --> s1: return-from-scores
    s3 --> s1: return-from-credits
    s1 --> s1: ownership-overlay
    s1 --> s1: rating-overlay
    s1 --> s1: no-overlay
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Closed |  | initial | Options is hidden and the main animation timer can run. |  |
| Options |  | normal | Options has input and the main animation timer is paused. |  |
| Scores |  | normal | High scores has input while Options remains visible and disabled. |  |
| Credits |  | normal | Credits has input while Options remains visible and disabled. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Closed | open-options |  | Options | Save enabled-window states, hide the hint, pause animations and initialize the options controls. |  | `DATEN.SaveAndDisableOtherWindows(10)` `HELP.CollapseControlHeight` `SCHIRM.PauseMainAnimationTimer` `InitializeOptionsWindow` | [`OPTIONEN.PAS:577`](../../../../src/main/OPTIONEN.PAS#L577) |
| 1 | Options | done |  | Closed | Restore window input, deactivate the options mode and resume animations. |  | `DATEN.RestoreWindowEnabledStates` `DeactivateModeButton(2)` `ReleaseOptionsBitmaps` `SCHIRM.ResumeMainAnimationTimer` `Close` | [`OPTIONEN.PAS:704`](../../../../src/main/OPTIONEN.PAS#L704) |
| 2 | Options | close-options |  | Closed | Use the corner button to close Options and resume gameplay. |  | `TOptionenform.CloseOptionsWindow` | [`OPTIONEN.PAS:228`](../../../../src/main/OPTIONEN.PAS#L228) |
| 3 | Options | open-scores |  | Scores | Show high scores, mark Options as the return window and disable it. |  | `HIGHSCOR.ShowHighScoreWindow` | [`OPTIONEN.PAS:243`](../../../../src/main/OPTIONEN.PAS#L243) |
| 4 | Options | open-credits |  | Credits | Create and show credits, which disables the options form. |  | `TCreditform.Create` `CREDIT.ShowCredits` | [`OPTIONEN.PAS:254`](../../../../src/main/OPTIONEN.PAS#L254) |
| 5 | Scores | return-from-scores |  | Options | Re-enable Options when closing scores with ReturnToOptions set. |  |  | [`HIGHSCOR.PAS:186`](../../../../src/main/HIGHSCOR.PAS#L186) |
| 6 | Credits | return-from-credits |  | Options | Re-enable Options as the credits window closes. |  |  | [`CREDIT.PAS:100`](../../../../src/main/CREDIT.PAS#L100) |
| 7 | Options | ownership-overlay |  | Options | Set the chosen map overlay, clear the competing toggles and redraw the main map. | `ownership = 1`<br>`rating = 0` | `ClearSelection on the other toggles` `SCHIRM.RedrawMainMap` `Hauptbild.Refresh` | [`OPTIONEN.PAS:530`](../../../../src/main/OPTIONEN.PAS#L530) |
| 8 | Options | rating-overlay |  | Options | Set the chosen map overlay, clear the competing toggles and redraw the main map. | `ownership = 0`<br>`rating = 1` | `ClearSelection on the other toggles` `SCHIRM.RedrawMainMap` `Hauptbild.Refresh` | [`OPTIONEN.PAS:544`](../../../../src/main/OPTIONEN.PAS#L544) |
| 9 | Options | no-overlay |  | Options | Set the chosen map overlay, clear the competing toggles and redraw the main map. | `ownership = 0`<br>`rating = 0` | `ClearSelection on the other toggles` `SCHIRM.RedrawMainMap` `Hauptbild.Refresh` | [`OPTIONEN.PAS:558`](../../../../src/main/OPTIONEN.PAS#L558) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `open-options` | Open options | Save enabled-window states, hide the hint, pause animations and initialize the options controls. |
| `done` | Done | Restore window input, deactivate the options mode and resume animations. |
| `close-options` | Close options | Use the corner button to close Options and resume gameplay. |
| `open-scores` | Open scores | Show high scores, mark Options as the return window and disable it. |
| `open-credits` | Open credits | Create and show credits, which disables the options form. |
| `return-from-scores` | Return from scores | Re-enable Options when closing scores with ReturnToOptions set. |
| `return-from-credits` | Return from credits | Re-enable Options as the credits window closes. |
| `ownership-overlay` | Ownership overlay | Select ownership shading for the map. |
| `rating-overlay` | Rating overlay | Select rating shading for the map. |
| `no-overlay` | No overlay | Disable both map overlay flags. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `ownership` | output | bool | 0 | 0..1 | Ownership overlay flag written by the overlay toggles. |
| `rating` | output | bool | 0 | 0..1 | Rating overlay flag written by the overlay toggles. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TOptionenform.ShowOptionsWindow` | Object Pascal source |  | [`OPTIONEN.PAS`](../../../../src/main/OPTIONEN.PAS) |
| `TOptionenform.CloseOptionsWindow` | Object Pascal source |  | [`OPTIONEN.PAS`](../../../../src/main/OPTIONEN.PAS) |
| `TOptionsCloseButton.Activate` | Object Pascal source |  | [`OPTIONEN.PAS`](../../../../src/main/OPTIONEN.PAS) |
| `TOptionsScoresButton.Activate` | Object Pascal source |  | [`OPTIONEN.PAS`](../../../../src/main/OPTIONEN.PAS) |
| `TOptionsCreditsButton.Activate` | Object Pascal source |  | [`OPTIONEN.PAS`](../../../../src/main/OPTIONEN.PAS) |
| `Thighscoreform.HideHighScoreWindow` | Object Pascal source |  | [`HIGHSCOR.PAS`](../../../../src/main/HIGHSCOR.PAS) |
| `TCreditform.CloseCredits` | Object Pascal source |  | [`CREDIT.PAS`](../../../../src/main/CREDIT.PAS) |
| `TOptionsOwnershipOverlayToggle.Activate` | Object Pascal source |  | [`OPTIONEN.PAS`](../../../../src/main/OPTIONEN.PAS) |
| `TOptionsRatingOverlayToggle.Activate` | Object Pascal source |  | [`OPTIONEN.PAS`](../../../../src/main/OPTIONEN.PAS) |
| `TOptionsNoOverlayToggle.Activate` | Object Pascal source |  | [`OPTIONEN.PAS`](../../../../src/main/OPTIONEN.PAS) |

## Notes

- The modal states summarize enabled-window changes. Saving and restoring enabled states is delegated to DATEN.
- Map overlays are exclusive flags. Audio values and other setting handlers are outside this machine.
