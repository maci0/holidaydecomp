# High-score display and categories

Generated from [`data/ui/ui-high-scores.json`](../../data/ui/ui-high-scores.json). Do not edit.

[Atlas](../../README.md) / [ui](README.md) / [Holiday Island](../app/holiday-island.md) / [Interface interaction surfaces](ui-overview.md)

High scores opens with a caller-dependent return path, supports category changes and clears ten saved rows of the displayed category.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/ui-high-scores) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/ui-high-scores)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 2 (Feature) | 2 | 20 |  |

![High-score display and categories](../../svg/ui/ui-high-scores.svg)

```mermaid
stateDiagram-v2
    state "Hidden" as s0
    state "Visible" as s1
    [*] --> s0
    s0 --> s1: show-scores
    s0 --> s1: show-from-options
    s1 --> s1: category-1
    s1 --> s1: category-2
    s1 --> s1: category-3
    s1 --> s1: category-4
    s1 --> s1: category-5
    s1 --> s1: category-6
    s1 --> s1: category-8 [english]
    s1 --> s1: category-9 [english]
    s1 --> s1: category-10 [english]
    s1 --> s1: category-11 [english]
    s1 --> s1: category-12 [english]
    s1 --> s1: category-13 [english]
    s1 --> s1: category-0
    s1 --> s1: clear-category
    s1 --> s0: back [fromOptions]
    s1 --> s0: back [!fromOptions]
    s1 --> s0: close-scores [fromOptions]
    s1 --> s0: close-scores [!fromOptions]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Hidden |  | initial | The high-score form is hidden and disabled. |  |
| Visible |  | normal | The high-score form is enabled with rows for the selected category. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Hidden | show-scores |  | Visible | Initialize and show the scores form with its default return flag cleared. | `fromOptions = 0` | `InitializeHighScoreWindow` `RedrawHighScoreRows` | [`HIGHSCOR.PAS:747`](../../../../src/main/HIGHSCOR.PAS#L747) |
| 1 | Hidden | show-from-options |  | Visible | Show scores and remember that closing returns input to Options. | `fromOptions = 1` | `HIGHSCOR.ShowHighScoreWindow` | [`OPTIONEN.PAS:238`](../../../../src/main/OPTIONEN.PAS#L238) |
| 2 | Visible | category-1 |  | Visible | Select category 1, clear the other toggles and redraw the rows. | `category = 1` | `RedrawHighScoreRows` | [`HIGHSCOR.PAS:294`](../../../../src/main/HIGHSCOR.PAS#L294) |
| 3 | Visible | category-2 |  | Visible | Select category 2, clear the other toggles and redraw the rows. | `category = 2` | `RedrawHighScoreRows` | [`HIGHSCOR.PAS:320`](../../../../src/main/HIGHSCOR.PAS#L320) |
| 4 | Visible | category-3 |  | Visible | Select category 3, clear the other toggles and redraw the rows. | `category = 3` | `RedrawHighScoreRows` | [`HIGHSCOR.PAS:346`](../../../../src/main/HIGHSCOR.PAS#L346) |
| 5 | Visible | category-4 |  | Visible | Select category 4, clear the other toggles and redraw the rows. | `category = 4` | `RedrawHighScoreRows` | [`HIGHSCOR.PAS:372`](../../../../src/main/HIGHSCOR.PAS#L372) |
| 6 | Visible | category-5 |  | Visible | Select category 5, clear the other toggles and redraw the rows. | `category = 5` | `RedrawHighScoreRows` | [`HIGHSCOR.PAS:398`](../../../../src/main/HIGHSCOR.PAS#L398) |
| 7 | Visible | category-6 |  | Visible | Select category 6, clear the other toggles and redraw the rows. | `category = 6` | `RedrawHighScoreRows` | [`HIGHSCOR.PAS:424`](../../../../src/main/HIGHSCOR.PAS#L424) |
| 8 | Visible | category-8 | `english` | Visible | Select category 8, clear the other toggles and redraw the rows. | `category = 8` | `RedrawHighScoreRows` | [`HIGHSCOR.PAS:444`](../../../../src/main/HIGHSCOR.PAS#L444) |
| 9 | Visible | category-9 | `english` | Visible | Select category 9, clear the other toggles and redraw the rows. | `category = 9` | `RedrawHighScoreRows` | [`HIGHSCOR.PAS:463`](../../../../src/main/HIGHSCOR.PAS#L463) |
| 10 | Visible | category-10 | `english` | Visible | Select category 10, clear the other toggles and redraw the rows. | `category = 10` | `RedrawHighScoreRows` | [`HIGHSCOR.PAS:482`](../../../../src/main/HIGHSCOR.PAS#L482) |
| 11 | Visible | category-11 | `english` | Visible | Select category 11, clear the other toggles and redraw the rows. | `category = 11` | `RedrawHighScoreRows` | [`HIGHSCOR.PAS:501`](../../../../src/main/HIGHSCOR.PAS#L501) |
| 12 | Visible | category-12 | `english` | Visible | Select category 12, clear the other toggles and redraw the rows. | `category = 12` | `RedrawHighScoreRows` | [`HIGHSCOR.PAS:520`](../../../../src/main/HIGHSCOR.PAS#L520) |
| 13 | Visible | category-13 | `english` | Visible | Select category 13, clear the other toggles and redraw the rows. | `category = 13` | `RedrawHighScoreRows` | [`HIGHSCOR.PAS:539`](../../../../src/main/HIGHSCOR.PAS#L539) |
| 14 | Visible | category-0 |  | Visible | Select category 0, clear the other toggles and redraw the rows. | `category = 0` | `RedrawHighScoreRows` | [`HIGHSCOR.PAS:566`](../../../../src/main/HIGHSCOR.PAS#L566) |
| 15 | Visible | clear-category |  | Visible | Clear ten entries for the selected category, write the files and redraw scores. |  | `WriteHighScoreFiles` `RedrawHighScoreRows` | [`HIGHSCOR.PAS:224`](../../../../src/main/HIGHSCOR.PAS#L224) |
| 16 | Visible | back | `fromOptions` | Hidden | Hide scores, restore Options and release the score window bitmaps. | `fromOptions = 0` | `HideHighScoreWindow` `ReleaseHighScoreWindowBitmaps` | [`HIGHSCOR.PAS:187`](../../../../src/main/HIGHSCOR.PAS#L187) |
| 17 | Visible | back | `!fromOptions` | Hidden | Hide scores, enable the ending form and release score window bitmaps. |  | `HideHighScoreWindow` `ReleaseHighScoreWindowBitmaps` | [`HIGHSCOR.PAS:187`](../../../../src/main/HIGHSCOR.PAS#L187) |
| 18 | Visible | close-scores | `fromOptions` | Hidden | Hide scores, restore Options and release the score window bitmaps. | `fromOptions = 0` | `HideHighScoreWindow` `ReleaseHighScoreWindowBitmaps` | [`HIGHSCOR.PAS:195`](../../../../src/main/HIGHSCOR.PAS#L195) |
| 19 | Visible | close-scores | `!fromOptions` | Hidden | Hide scores, enable the ending form and release score window bitmaps. |  | `HideHighScoreWindow` `ReleaseHighScoreWindowBitmaps` | [`HIGHSCOR.PAS:195`](../../../../src/main/HIGHSCOR.PAS#L195) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `show-scores` | Show scores | Initialize and show the scores form with its default return flag cleared. |
| `show-from-options` | Show from options | Show scores and remember that closing returns input to Options. |
| `category-1` | Category 1 | Select category 1, clear the other toggles and redraw the rows. |
| `category-2` | Category 2 | Select category 2, clear the other toggles and redraw the rows. |
| `category-3` | Category 3 | Select category 3, clear the other toggles and redraw the rows. |
| `category-4` | Category 4 | Select category 4, clear the other toggles and redraw the rows. |
| `category-5` | Category 5 | Select category 5, clear the other toggles and redraw the rows. |
| `category-6` | Category 6 | Select category 6, clear the other toggles and redraw the rows. |
| `category-8` | Category 8 | Select category 8, clear the other toggles and redraw the rows. |
| `category-9` | Category 9 | Select category 9, clear the other toggles and redraw the rows. |
| `category-10` | Category 10 | Select category 10, clear the other toggles and redraw the rows. |
| `category-11` | Category 11 | Select category 11, clear the other toggles and redraw the rows. |
| `category-12` | Category 12 | Select category 12, clear the other toggles and redraw the rows. |
| `category-13` | Category 13 | Select category 13, clear the other toggles and redraw the rows. |
| `category-0` | Category 0 | Select category 0, clear the other toggles and redraw the rows. |
| `clear-category` | Clear category | Clear ten entries for the selected category, write the files and redraw scores. |
| `back` | Back | Activate the back or close button on the score display. |
| `close-scores` | Close scores | Activate the back or close button on the score display. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `category` | internal | int | 0 | 0..13 | SelectedHighScoreCategory index used for redraw and clear. |
| `english` | input | bool | 0 | 0..1 | The English retail build exposes additional category toggles. |
| `fromOptions` | internal | bool | 0 | 0..1 | ReturnToOptions records whether closing restores Options. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `Thighscoreform.ShowHighScoreWindow` | Object Pascal source |  | [`HIGHSCOR.PAS`](../../../../src/main/HIGHSCOR.PAS) |
| `TOptionsScoresButton.Activate` | Object Pascal source |  | [`OPTIONEN.PAS`](../../../../src/main/OPTIONEN.PAS) |
| `THighScoreCategory1Toggle.Activate` | Object Pascal source |  | [`HIGHSCOR.PAS`](../../../../src/main/HIGHSCOR.PAS) |
| `THighScoreCategory2Toggle.Activate` | Object Pascal source |  | [`HIGHSCOR.PAS`](../../../../src/main/HIGHSCOR.PAS) |
| `THighScoreCategory3Toggle.Activate` | Object Pascal source |  | [`HIGHSCOR.PAS`](../../../../src/main/HIGHSCOR.PAS) |
| `THighScoreCategory4Toggle.Activate` | Object Pascal source |  | [`HIGHSCOR.PAS`](../../../../src/main/HIGHSCOR.PAS) |
| `THighScoreCategory5Toggle.Activate` | Object Pascal source |  | [`HIGHSCOR.PAS`](../../../../src/main/HIGHSCOR.PAS) |
| `THighScoreCategory6Toggle.Activate` | Object Pascal source |  | [`HIGHSCOR.PAS`](../../../../src/main/HIGHSCOR.PAS) |
| `THighScoreCategory8Toggle.Activate` | Object Pascal source |  | [`HIGHSCOR.PAS`](../../../../src/main/HIGHSCOR.PAS) |
| `THighScoreCategory9Toggle.Activate` | Object Pascal source |  | [`HIGHSCOR.PAS`](../../../../src/main/HIGHSCOR.PAS) |
| `THighScoreCategory10Toggle.Activate` | Object Pascal source |  | [`HIGHSCOR.PAS`](../../../../src/main/HIGHSCOR.PAS) |
| `THighScoreCategory11Toggle.Activate` | Object Pascal source |  | [`HIGHSCOR.PAS`](../../../../src/main/HIGHSCOR.PAS) |
| `THighScoreCategory12Toggle.Activate` | Object Pascal source |  | [`HIGHSCOR.PAS`](../../../../src/main/HIGHSCOR.PAS) |
| `THighScoreCategory13Toggle.Activate` | Object Pascal source |  | [`HIGHSCOR.PAS`](../../../../src/main/HIGHSCOR.PAS) |
| `THighScoreCategory0Toggle.Activate` | Object Pascal source |  | [`HIGHSCOR.PAS`](../../../../src/main/HIGHSCOR.PAS) |
| `THighScoreClearButton.Activate` | Object Pascal source |  | [`HIGHSCOR.PAS`](../../../../src/main/HIGHSCOR.PAS) |
| `THighScoreBackButton.Activate` | Object Pascal source |  | [`HIGHSCOR.PAS`](../../../../src/main/HIGHSCOR.PAS) |
| `THighScoreCloseButton.Activate` | Object Pascal source |  | [`HIGHSCOR.PAS`](../../../../src/main/HIGHSCOR.PAS) |

## Notes

- English is the English retail edition. Its additional category buttons cover 8 through 13. Category 7 has no toggle in this panel.
- The category value starts at zero for simulation. Recording a current high score can change it before this panel is shown.
