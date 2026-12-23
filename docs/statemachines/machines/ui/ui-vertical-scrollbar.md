# Main map vertical scrollbar

Generated from [`data/ui/ui-vertical-scrollbar.json`](../../data/ui/ui-vertical-scrollbar.json). Do not edit.

[Atlas](../../README.md) / [ui](README.md) / [Holiday Island](../app/holiday-island.md) / [Interface interaction surfaces](ui-overview.md)

A vertical scrollbar press either starts an arrow or page repeat or grabs the thumb. Mouse-up clears the drag and repeat flags.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/ui-vertical-scrollbar) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/ui-vertical-scrollbar)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| protocol | 2 (Feature) | 3 | 9 |  |

![Main map vertical scrollbar](../../svg/ui/ui-vertical-scrollbar.svg)

```mermaid
stateDiagram-v2
    state "Idle" as s0
    state "Repeat" as s1
    state "Dragging" as s2
    [*] --> s0
    s0 --> s1: left-press [hit == 1]
    s0 --> s1: left-press [hit == 2]
    s0 --> s1: left-press [hit == 3]
    s0 --> s1: left-press [hit == 4]
    s0 --> s2: left-press [hit == 5]
    s2 --> s2: pointer-move [leftHeld && interior && !hd]
    s2 --> s2: pointer-move [leftHeld && hd]
    s2 --> s0: release
    s1 --> s0: release
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Idle |  | initial | Neither a thumb grab nor a vertical scroll repeat is in progress. |  |
| Repeat |  | normal | The animation timer Tag identifies the repeat movement. |  |
| Dragging |  | normal | VerticalThumbDragging is set and the grab offset anchors pointer motion. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Idle | left-press | `hit == 1` | Repeat | Step by -1 and arm animation-based repeat for the pressed region. | `timerTag = 1` | `StepVerticalMapScrollbar(-1)` | [`SCHIRM.PAS:625`](../../../../src/main/SCHIRM.PAS#L625) |
| 1 | Idle | left-press | `hit == 2` | Repeat | Step by -16 and arm animation-based repeat for the pressed region. | `timerTag = 2` | `StepVerticalMapScrollbar(-16)` | [`SCHIRM.PAS:640`](../../../../src/main/SCHIRM.PAS#L640) |
| 2 | Idle | left-press | `hit == 3` | Repeat | Step by 16 and arm animation-based repeat for the pressed region. | `timerTag = 3` | `StepVerticalMapScrollbar(16)` | [`SCHIRM.PAS:646`](../../../../src/main/SCHIRM.PAS#L646) |
| 3 | Idle | left-press | `hit == 4` | Repeat | Step by 1 and arm animation-based repeat for the pressed region. | `timerTag = 4` | `StepVerticalMapScrollbar(1)` | [`SCHIRM.PAS:635`](../../../../src/main/SCHIRM.PAS#L635) |
| 4 | Idle | left-press | `hit == 5` | Dragging | Grab the thumb and retain the pointer offset within it. |  |  | [`SCHIRM.PAS:651`](../../../../src/main/SCHIRM.PAS#L651) |
| 5 | Dragging | pointer-move | `leftHeld && interior && !hd` | Dragging | Apply the retail movement derived from the change in thumb offset. |  | `StepVerticalMapScrollbar` | [`SCHIRM.PAS:673`](../../../../src/main/SCHIRM.PAS#L673) |
| 6 | Dragging | pointer-move | `leftHeld && hd` | Dragging | Apply the HD drag calculation to the current pointer position. |  | `HDDragDelta` `StepVerticalMapScrollbar` | [`SCHIRM.PAS:663`](../../../../src/main/SCHIRM.PAS#L663) |
| 7 | Dragging | release |  | Idle | Restore either pressed-arrow bitmap and clear thumb dragging and repeat. | `timerTag = 0` |  | [`SCHIRM.PAS:702`](../../../../src/main/SCHIRM.PAS#L702) |
| 8 | Repeat | release |  | Idle | Restore either pressed-arrow bitmap and clear thumb dragging and repeat. | `timerTag = 0` |  | [`SCHIRM.PAS:702`](../../../../src/main/SCHIRM.PAS#L702) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `left-press` | Left press | Press only the left mouse button on the vertical scrollbar. |
| `pointer-move` | Pointer move | Apply the retail movement derived from the change in thumb offset. |
| `release` | Release | Restore either pressed-arrow bitmap and clear thumb dragging and repeat. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `hit` | input | int | 5 | 1 = Up arrow, 2 = Above thumb, 3 = Below thumb, 4 = Down arrow, 5 = Thumb | Decoded press region: arrow up, page up, page down, arrow down or thumb. |
| `timerTag` | output | int | 0 | 0..4 | Animation timer repeat selector set by the vertical scrollbar. |
| `leftHeld` | input | bool | 1 | 0..1 | The move event shift state includes the left mouse button. |
| `interior` | input | bool | 1 | 0..1 | Pointer Y falls between the two arrow regions in the retail drag check. |
| `hd` | input | bool | 0 | 0..1 | Experimental HD build uses the HD drag branch. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `THauptschirm.NSScrollBildMouseDown` | Object Pascal source |  | [`SCHIRM.PAS`](../../../../src/main/SCHIRM.PAS) |
| `THauptschirm.NSScrollbildMouseMove` | Object Pascal source |  | [`SCHIRM.PAS`](../../../../src/main/SCHIRM.PAS) |
| `THauptschirm.NSScrollBildMouseUp` | Object Pascal source |  | [`SCHIRM.PAS`](../../../../src/main/SCHIRM.PAS) |

## Notes

- Press input is the hit result after the left-only Shift check and the arrow/track/thumb boundary tests. Drag movement is delegated to the native helper.
- Retail drag accepts only interior pointer Y positions. HD uses a different position calculation and thumb size.
