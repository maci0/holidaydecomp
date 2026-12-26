# HD map sprite blit

Generated from [`data/media/map-atlas-blit.json`](../../data/media/map-atlas-blit.json). Do not edit.

[Atlas](../../README.md) / [media](README.md) / [Holiday Island](../app/holiday-island.md) / [Graphics, sound and presentation](media-overview.md)

Experimental HD map blits choose a native copy at scale 1, or try a bound 2× atlas before stretching the native bitmap.

**Plus only.**

[Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/map-atlas-blit)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| dispatcher | 2 (Feature) | 2 | 4 |  |

![HD map sprite blit](../../svg/media/map-atlas-blit.svg)

```mermaid
stateDiagram-v2
    direction LR
    state "Ready" as s0
    state "Scaled" as s1
    [*] --> s0
    s0 --> s0: blit [scale == 1]
    s0 --> s1: blit [scale == 2]
    s1 --> s0: [bound && copy_ok]
    s1 --> s0: [!bound || !copy_ok]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Ready |  | initial | The caller can request another terrain or sprite blit. |  |
| Scaled |  | choice | Double-size destination coordinates need a source bitmap. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ready | blit | `scale == 1` | Ready | Copy the original sprite at its native size. | `path = 1` | `BitBlt` | [`PLUSVIEW.PAS:451`](../../../../src/plus/PLUSVIEW.PAS#L451) |
| 1 | Ready | blit | `scale == 2` | Scaled | Double the destination origin before looking up an atlas. |  |  | [`PLUSVIEW.PAS:454`](../../../../src/plus/PLUSVIEW.PAS#L454) |
| 2 | Scaled | automatic | `bound && copy_ok` | Ready | Copy the doubled source rectangle from the matching atlas. | `path = 2` | `BitBlt` | [`PLUSVIEW.PAS:460`](../../../../src/plus/PLUSVIEW.PAS#L460) |
| 3 | Scaled | automatic | `!bound \|\| !copy_ok` | Ready | Stretch the native bitmap when no scaled copy succeeds. | `path = 3` | `SetStretchBltMode` `StretchBlt` | [`PLUSVIEW.PAS:462`](../../../../src/plus/PLUSVIEW.PAS#L462) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `blit` | Blit | MapSpriteBlt receives a source region and raster operation. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `scale` | input | int | 2 | 1..2 | MapScale set by the experimental launch options. |
| `bound` | input | bool | 1 |  | A loaded atlas entry has this NativeDC and a nonzero ScaledDC. |
| `copy_ok` | input | bool | 1 |  | BitBlt succeeds for a matching scaled atlas entry. |
| `path` | output | int | 0 |  | Drawing route used for this blit, 1 native, 2 atlas, 3 stretch. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `LoadMapAtlas` | Object Pascal source |  | [`PLUSVIEW.PAS`](../../../../src/plus/PLUSVIEW.PAS) |
| `BindMapAtlasHandle` | Object Pascal source |  | [`PLUSVIEW.PAS`](../../../../src/plus/PLUSVIEW.PAS) |
| `MapSpriteBlt` | Object Pascal source |  | [`PLUSVIEW.PAS`](../../../../src/plus/PLUSVIEW.PAS) |
| `ReleaseMapAtlases` | Object Pascal source |  | [`PLUSVIEW.PAS`](../../../../src/plus/PLUSVIEW.PAS) |

## Notes

- The atlas loader accepts only validated, uncompressed 24-bit BMPs with exactly twice the original dimensions. The simulator summarizes the atlas scan as whether a matching bound copy succeeds. Win32 loads one bitmap, whereas the Win16 HD branch attempts strips.
