# Projected map rectangle redraw

Generated from [`data/media/map-rect-redraw.json`](../../data/media/map-rect-redraw.json). Do not edit.

[Atlas](../../README.md) / [media](README.md) / [Holiday Island](../app/holiday-island.md) / [Graphics, sound and presentation](media-overview.md)

Project a changed tile rectangle in the current facing and redraw its column span if the projected bounds intersect the viewport.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/map-rect-redraw) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/map-rect-redraw)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| dispatcher | 2 (Feature) | 3 | 7 |  |

![Projected map rectangle redraw](../../svg/media/map-rect-redraw.svg)

```mermaid
stateDiagram-v2
    direction LR
    state "Ready" as s0
    state "Project" as s1
    state "Visibility" as s2
    [*] --> s0
    s0 --> s1: invalidate
    s1 --> s2: [facing == 0]
    s1 --> s2: [facing == 1]
    s1 --> s2: [facing == 2]
    s1 --> s2: [facing == 3]
    s2 --> s0: [visible]
    s2 --> s0: [!visible]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Ready |  | initial | Ready for a rectangle invalidation request. |  |
| Project |  | choice | Project the rectangle and sample corner heights for its facing. |  |
| Visibility |  | choice | Cull the projected span against the viewport. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ready | invalidate |  | Project | Start the facing-specific projection for the invalidated tiles. | `redrawn = 0` |  | [`DARSTELL.PAS:1156`](../../../../src/main/DARSTELL.PAS#L1156) |
| 1 | Project | automatic | `facing == 0` | Visibility | Use the direct row and column projection. |  | `GetMaxCellHeight` | [`DARSTELL.PAS:1159`](../../../../src/main/DARSTELL.PAS#L1159) |
| 2 | Project | automatic | `facing == 1` | Visibility | Project on swapped axes and reverse the row interval. |  | `GetMaxCellHeight` | [`DARSTELL.PAS:1179`](../../../../src/main/DARSTELL.PAS#L1179) |
| 3 | Project | automatic | `facing == 2` | Visibility | Mirror the direct projection in both axes. |  | `GetMaxCellHeight` | [`DARSTELL.PAS:1168`](../../../../src/main/DARSTELL.PAS#L1168) |
| 4 | Project | automatic | `facing == 3` | Visibility | Mirror the swapped column interval and use the direct difference for rows. |  | `GetMaxCellHeight` | [`DARSTELL.PAS:1189`](../../../../src/main/DARSTELL.PAS#L1189) |
| 5 | Visibility | automatic | `visible` | Ready | Redraw the projected columns when the range is visible. | `redrawn = 1` | `IsProjectedMapRangeVisible` `RedrawMapColumnRange` | [`DARSTELL.PAS:1200`](../../../../src/main/DARSTELL.PAS#L1200) |
| 6 | Visibility | automatic | `!visible` | Ready | Leave the viewport unchanged when the projected range is outside it. |  | `IsProjectedMapRangeVisible` | [`DARSTELL.PAS:1199`](../../../../src/main/DARSTELL.PAS#L1199) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `invalidate` | Invalidate | A caller requests a redraw of a tile rectangle. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `facing` | input | int | 0 | 0..3 | DATEN.MapFacing as selected by the game. |
| `visible` | input | bool | 1 |  | IsProjectedMapRangeVisible result for the computed rectangle. |
| `redrawn` | output | bool | 0 |  | Whether this invalidation reached the column redraw. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `RedrawMapRect` | Object Pascal source |  | [`DARSTELL.PAS`](../../../../src/main/DARSTELL.PAS) |
| `IsProjectedMapRangeVisible` | Object Pascal source |  | [`DARSTELL.PAS`](../../../../src/main/DARSTELL.PAS) |
| `RedrawMapColumnRange` | Object Pascal source |  | [`DARSTELL.PAS`](../../../../src/main/DARSTELL.PAS) |

## Notes

- Projection coordinates, viewport geometry and terrain heights are abstracted into the visibility query. HD uses a separate inset and bounds test at DARSTELL.PAS:1125.
