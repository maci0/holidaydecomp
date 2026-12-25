# Bitmap button press and activation

Generated from [`data/ui/ui-bitmap-button.json`](../../data/ui/ui-bitmap-button.json). Do not edit.

[Atlas](../../README.md) / [ui](README.md) / [Holiday Island](../app/holiday-island.md) / [Interface interaction surfaces](ui-overview.md)

A bitmap button latches on an enabled hit; the next mouse-up redraws it released and activates only if the release hits its bounds.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/ui-bitmap-button) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/ui-bitmap-button)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| protocol | 2 (Feature) | 2 | 5 |  |

![Bitmap button press and activation](../../svg/ui/ui-bitmap-button.svg)

```mermaid
stateDiagram-v2
    state "Released" as s0
    state "Pressed" as s1
    state "any state" as any_state
    [*] --> s0
    any_state --> s1: mouse-down [hit]
    any_state --> any_state: mouse-down [!hit]
    s1 --> s0: mouse-up [hit]
    s1 --> s0: mouse-up [!hit]
    s0 --> s0: mouse-up
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Released |  | initial | The native Pressed byte is zero and the normal bitmap is displayed. |  |
| Pressed |  | normal | The native Pressed byte is one and the pressed bitmap is displayed. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | any state | mouse-down | `hit` | Pressed | Set Pressed and redraw after a pointer hit. | returns `True` | `TBitmapButton.Draw` | [`UIBASE.PAS:966`](../../../../src/main/UIBASE.PAS#L966) |
| 1 | any state | mouse-down | `!hit` | same state | An outside or disabled press returns false. | returns `False` |  | [`UIBASE.PAS:971`](../../../../src/main/UIBASE.PAS#L971) |
| 2 | Pressed | mouse-up | `hit` | Released | Clear Pressed, draw the normal bitmap and invoke Activate for an inside release. | returns `True` | `TBitmapButton.Draw` `Button.Activate` | [`UIBASE.PAS:985`](../../../../src/main/UIBASE.PAS#L985) |
| 3 | Pressed | mouse-up | `!hit` | Released | Clear Pressed and redraw without activation for an outside release. | returns `True` | `TBitmapButton.Draw` | [`UIBASE.PAS:983`](../../../../src/main/UIBASE.PAS#L983) |
| 4 | Released | mouse-up |  | Released | Report that the button did not handle this release. | returns `False` |  | [`UIBASE.PAS:989`](../../../../src/main/UIBASE.PAS#L989) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `mouse-down` | Mouse down | Pass a pointer-down event to the bitmap button. |
| `mouse-up` | Mouse up | Pass a pointer-up event to the bitmap button. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `hit` | input | bool | 0 | 0..1 | Pointer hits the enabled control as checked by ControlContainsPoint. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TBitmapButton.HandleMouseDown` | Object Pascal source |  | [`UIBASE.PAS`](../../../../src/main/UIBASE.PAS) |
| `TBitmapButton.HandleMouseUp` | Object Pascal source |  | [`UIBASE.PAS`](../../../../src/main/UIBASE.PAS) |

## Notes

- The hit input is the result of ControlContainsPoint. Widget-specific Activate implementations are opaque callbacks.
