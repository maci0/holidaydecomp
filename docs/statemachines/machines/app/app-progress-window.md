# Island build progress window (TWasNunForm)

Generated from [`data/app/app-progress-window.json`](../../data/app/app-progress-window.json). Do not edit.

[Atlas](../../README.md) / [app](README.md) / [Holiday Island](holiday-island.md) / [Holiday Island application flow](app-overview.md) / [Background form startup timer (intro, start window, island build)](app-startup-sequencer.md)

The 'what now' window shown while the island is generated and loaded. ShowProgressWindow allocates a four-line message table from WasNun.txt, loads WasNun.bmp and the percent bar bitmaps and shows the form. Messages and percent updates redraw it; UpdateProgressPercent pumps the message queue with the background timer tag zeroed. HideProgressWindow hides it and frees the message table; the startup timer then frees the form.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/app-progress-window) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/app-progress-window)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| lifecycle | 3 (Component) | 3 | 4 |  |

![Island build progress window (TWasNunForm)](../../svg/app/app-progress-window.svg)

```mermaid
stateDiagram-v2
    state "No window" as s0
    state "Showing progress" as s1
    state "Hidden and released" as s2
    [*] --> s0
    s0 --> s1: show
    s1 --> s1: message
    s1 --> s1: percent
    s1 --> s2: hide
    s2 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| No window |  | initial | No progress window exists. |  |
| Showing progress |  | normal | The 200x100 window is centred on screen with a message line and a percent bar. |  |
| Hidden and released |  | final | The form is hidden and its message table freed; the caller frees the form object. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | No window | show |  | Showing progress | Message table and bitmaps are loaded and an empty bar is drawn. | `buffer_allocated = 1`<br>`percent = 0`<br>`message = -1` | `InitializeProgressWindow` `LoadProgressMessages` `DrawProgressWindow` | [`WASNUN.PAS:154`](../../../../src/main/WASNUN.PAS#L154) |
| 1 | Showing progress | message |  | Showing progress | A new status line replaces the old one with the bar at zero. | `message = 2`<br>`percent = 0` | `DrawProgressWindow` | [`WASNUN.PAS:115`](../../../../src/main/WASNUN.PAS#L115) |
| 2 | Showing progress | percent |  | Showing progress | The bar is redrawn and pending window messages are processed with the startup timer tag temporarily zero, so a timer tick in between runs no step. | `percent = 100` | `DrawProgressWindow` `Application.ProcessMessages` | [`WASNUN.PAS:125`](../../../../src/main/WASNUN.PAS#L125) |
| 3 | Showing progress | hide |  | Hidden and released | Loading finished; the window disappears before the main screen activates. | `buffer_allocated = 0` | `FreeProgressMessageBuffer` | [`WASNUN.PAS:169`](../../../../src/main/WASNUN.PAS#L169) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `show` | ShowProgressWindow | Startup tag 1200 creates the form and shows it. |
| `message` | ShowProgressMessage | A step selects one of the WasNun.txt lines; percent is reset to 0 by the redraw. |
| `percent` | UpdateProgressPercent | A step reports progress; the example sets 100, the only value passed in this slice. |
| `hide` | HideProgressWindow | Startup tag 1500 finishes and closes the window. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `percent` | output | int | 0 | 0..100 | TWasNunForm.ProgressPercent drawn on the percent bar. |
| `message` | output | int | -1 | 0 = WasNun.txt line 1 (loading a saved or scenario island), 2 = WasNun.txt line 3 (loading game resources), -1 = empty text | Index into the four lines read from WasNun.txt currently shown, or -1 for the empty string drawn at open. |
| `buffer_allocated` | internal | bool | 0 |  | Whether ProgressMessageBuffer holds the GetMem'd message table. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TWasNunForm.ShowProgressWindow` | Object Pascal source |  | [`WASNUN.PAS`](../../../../src/main/WASNUN.PAS) |
| `TWasNunForm.InitializeProgressWindow` | Object Pascal source |  | [`WASNUN.PAS`](../../../../src/main/WASNUN.PAS) |
| `TWasNunForm.LoadProgressMessages` | Object Pascal source |  | [`WASNUN.PAS`](../../../../src/main/WASNUN.PAS) |
| `TWasNunForm.ShowProgressMessage` | Object Pascal source |  | [`WASNUN.PAS`](../../../../src/main/WASNUN.PAS) |
| `TWasNunForm.UpdateProgressPercent` | Object Pascal source |  | [`WASNUN.PAS`](../../../../src/main/WASNUN.PAS) |
| `TWasNunForm.DrawProgressWindow` | Object Pascal source |  | [`WASNUN.PAS`](../../../../src/main/WASNUN.PAS) |
| `TWasNunForm.HideProgressWindow` | Object Pascal source |  | [`WASNUN.PAS`](../../../../src/main/WASNUN.PAS) |
| `THintergrund.Timer1Timer` | Object Pascal source |  | [`BACKGROU.PAS`](../../../../src/main/BACKGROU.PAS) |

## Notes

- LoadProgressMessages reads with {$I-} and does not check IOResult (WASNUN.PAS:61-70): a missing WasNun.txt leaves the table entries unset.
- Retail draws the percent bar through PMenuControlDispatchView; experimental HD_WIN32 uses UIBASE.TBitmapPercentIndicator (WASNUN.PAS:140-147).
