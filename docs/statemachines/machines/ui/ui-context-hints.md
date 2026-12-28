# Context hint display

Generated from [`data/ui/ui-context-hints.json`](../../data/ui/ui-context-hints.json). Do not edit.

[Atlas](../../README.md) / [ui](README.md) / [Holiday Island](../app/holiday-island.md) / [Interface interaction surfaces](ui-overview.md)

The hint is a height-collapsed form that redraws and repositions when the type changes or the hint is re-expanded.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/ui-context-hints) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/ui-context-hints)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| lifecycle | 2 (Feature) | 4 | 7 |  |

![Context hint display](../../svg/ui/ui-context-hints.svg)

```mermaid
stateDiagram-v2
    state "Uninitialized" as s0
    state "Collapsed" as s1
    state "Visible" as s2
    state "Released" as s3
    [*] --> s0
    s0 --> s1: initialize-hints
    s1 --> s2: request-hint
    s2 --> s2: request-hint [kind != requested]
    s2 --> s2: request-hint [kind == requested]
    s2 --> s1: collapse-hint
    s1 --> s3: release-bitmap
    s2 --> s3: release-bitmap
    s3 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Uninitialized |  | initial | The hint bitmap has yet to be loaded. |  |
| Collapsed |  | normal | The hint form exists and has zero height. |  |
| Visible |  | normal | The hint form is shown as a disabled strip. |  |
| Released |  | final | The hint bitmap has been freed during teardown. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Uninitialized | initialize-hints |  | Collapsed | Load the hint bitmap, size the backing image and show a zero-height form. |  | `Graphics.TBitmap.Create` `HintBitmap.LoadFromFile` | [`HELP.PAS:59`](../../../../src/main/HELP.PAS#L59) |
| 1 | Collapsed | request-hint |  | Visible | Draw the requested caption at the bounded anchor and expand the hint. | `kind = requested` | `GFX.DrawBitmapText` `BringToFront` | [`HELP.PAS:90`](../../../../src/main/HELP.PAS#L90) |
| 2 | Visible | request-hint | `kind != requested` | Visible | Redraw and reposition for a different caption kind. | `kind = requested` | `GFX.DrawBitmapText` `BringToFront` | [`HELP.PAS:76`](../../../../src/main/HELP.PAS#L76) |
| 3 | Visible | request-hint | `kind == requested` | Visible | Keep the displayed caption and position when its kind is unchanged. |  |  | [`HELP.PAS:93`](../../../../src/main/HELP.PAS#L93) |
| 4 | Visible | collapse-hint |  | Collapsed | Set the hint control height to zero. |  |  | [`HELP.PAS:101`](../../../../src/main/HELP.PAS#L101) |
| 5 | Collapsed | release-bitmap |  | Released | Free the background bitmap on teardown. |  | `HintBitmap.Free` | [`HELP.PAS:68`](../../../../src/main/HELP.PAS#L68) |
| 6 | Visible | release-bitmap |  | Released | Free the background bitmap on teardown. |  | `HintBitmap.Free` | [`HELP.PAS:68`](../../../../src/main/HELP.PAS#L68) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `initialize-hints` | Initialize hints | Load the hint bitmap, size the backing image and show a zero-height form. |
| `request-hint` | Request hint | Draw the requested caption at the bounded anchor and expand the hint. |
| `collapse-hint` | Collapse hint | Set the hint control height to zero. |
| `release-bitmap` | Release bitmap | Free the background bitmap on teardown. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `requested` | input | int | 0 |  | Caption row requested by the calling hover handler. |
| `kind` | internal | int | 0 |  | Index of the caption row drawn into the strip. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `THelpform.InitializeContextHintWindow` | Object Pascal source |  | [`HELP.PAS`](../../../../src/main/HELP.PAS) |
| `THelpform.ShowContextHint` | Object Pascal source |  | [`HELP.PAS`](../../../../src/main/HELP.PAS) |
| `THelpform.CollapseControlHeight` | Object Pascal source |  | [`HELP.PAS`](../../../../src/main/HELP.PAS) |
| `THelpform.ReleaseContextHintBitmap` | Object Pascal source |  | [`HELP.PAS`](../../../../src/main/HELP.PAS) |

## Notes

- The requested kind is an index into the loaded caption table. Callers supply valid indexes. Cursor coordinate clipping is delegated to ShowContextHint.
- HELP sets DATEN.UnusedHelpSetting to 10 on every request (HELP.PAS:93), and STATEIO.PAS:551 initializes it to 0; no code reads it anywhere, so hints have no timer timeout and stay shown until SCHIRM.AnimationsTimerTimer calls CollapseControlHeight (SCHIRM.PAS:1385).
