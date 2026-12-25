# Movie skip key routing through the dummy form

Generated from [`data/app/app-movie-key-routing.json`](../../data/app/app-movie-key-routing.json). Do not edit.

[Atlas](../../README.md) / [app](README.md) / [Holiday Island](holiday-island.md) / [Holiday Island application flow](app-overview.md) / [Background form startup timer (intro, start window, island build)](app-startup-sequencer.md)

While a full-screen movie plays, keyboard focus sits on the invisible TDummyForm. Its FormKeyDown forwards every key to the ending form when that form is visible, otherwise to the background form, whose handler skips the logo or title movie when the startup timer is at tag 410 or 1113.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/app-movie-key-routing) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/app-movie-key-routing)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| dispatcher | 3 (Component) | 3 | 5 |  |

![Movie skip key routing through the dummy form](../../svg/app/app-movie-key-routing.svg)

```mermaid
stateDiagram-v2
    direction LR
    state "Focus on dummy form" as s0
    state "Route key" as s1
    state "Background handler" as s2
    [*] --> s0
    s0 --> s1: key
    s1 --> s0: [ending_visible]
    s1 --> s2: [!ending_visible]
    s2 --> s0: [tag == 1113 || tag == 410]
    s2 --> s0: [tag != 1113 && tag != 410]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Focus on dummy form |  | initial | A movie runs and the dummy form holds keyboard focus. |  |
| Route key |  | choice | Ending form visibility decides the target handler. |  |
| Background handler |  | choice | THintergrund.FormKeyDown sets Timer1.Interval to 1 and checks the tag. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Focus on dummy form | key |  | Route key | A key reaches the dummy form. | `skipped = 0` |  | [`DUMMY.PAS:72`](../../../../src/main/DUMMY.PAS#L72) |
| 1 | Route key | automatic | `ending_visible` | Focus on dummy form | The ending window is up, so the key ends the outcome or farewell movie. | `skipped = 2` | `TSchlussform.FormKeyDown` `FinishEndingMovie` | [`DUMMY.PAS:73`](../../../../src/main/DUMMY.PAS#L73) |
| 2 | Route key | automatic | `!ending_visible` | Background handler | Otherwise the key goes to the background form. |  | `THintergrund.FormKeyDown` | [`DUMMY.PAS:75`](../../../../src/main/DUMMY.PAS#L75) |
| 3 | Background handler | automatic | `tag == 1113 \|\| tag == 410` | Focus on dummy form | The title movie (1113 -> 1120) or logo movie (410 -> 420) is cut short. | `skipped = 1` |  | [`BACKGROU.PAS:1189`](../../../../src/main/BACKGROU.PAS#L1189) |
| 4 | Background handler | automatic | `tag != 1113 && tag != 410` | Focus on dummy form | No movie is playing; only the timer interval is shortened to 1 ms. |  |  | [`BACKGROU.PAS:1188`](../../../../src/main/BACKGROU.PAS#L1188) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `key` | Key on dummy form | The player presses any key while the dummy form has focus during a movie. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `ending_visible` | input | bool | 0 |  | TControl(MAP.EndingFormPtr).Visible: the ending or quit movie window is on screen. |
| `tag` | input | int | 410 | 410 = logo movie playing, 1113 = title movie playing | Background Timer1.Tag when the key arrives; other values make the key a no-op apart from resetting the interval to 1 ms. |
| `skipped` | output | int | 0 | 0 = nothing, 1 = startup movie skipped, 2 = ending movie finished | Which movie the key ended. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TDummyForm.FormKeyDown` | Object Pascal source |  | [`DUMMY.PAS`](../../../../src/main/DUMMY.PAS) |
| `InitializeDummyCloseImage` | Object Pascal source |  | [`DUMMY.PAS`](../../../../src/main/DUMMY.PAS) |
| `THintergrund.FormKeyDown` | Object Pascal source |  | [`BACKGROU.PAS`](../../../../src/main/BACKGROU.PAS) |
| `TSchlussform.FormKeyDown` | Object Pascal source |  | [`SCHLUSS.PAS`](../../../../src/main/SCHLUSS.PAS) |

## Notes

- TDummyForm is created hidden at HOLIDAY.DPR:94. InitializeDummyCloseImage (DUMMY.PAS:43) shows it as a 16-pixel close image at the top-left corner with height 0; its caller is outside this slice.
- Focus moves to the dummy form at tag 1111 (BACKGROU.PAS:514) and in PlayQuitMovie and ShowGameOutcomeMovie; the English logo movie at tag 400 does not set it, so a key there reaches the background form directly.
- The remaining DUMMY.PAS functions (ReadBoundedActorTileState, ReadBoundedStructureTileKind and the other bounded map readers, RandomRollBelowThreshold) are stateless helpers that clamp tile coordinates and read map tables.
