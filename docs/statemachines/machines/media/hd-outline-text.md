# HD outline text and bitmap fallback

Generated from [`data/media/hd-outline-text.json`](../../data/media/hd-outline-text.json). Do not edit.

[Atlas](../../README.md) / [media](README.md) / [Holiday Island](../app/holiday-island.md) / [Graphics, sound and presentation](media-overview.md)

Experimental HD text selects an outline font for supported inks and glyphs, falling back to the atlas for each glyph that cannot be rendered.

**Plus only.**

[Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/hd-outline-text)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| lifecycle | 2 (Feature) | 4 | 10 |  |

![HD outline text and bitmap fallback](../../svg/media/hd-outline-text.svg)

```mermaid
stateDiagram-v2
    state "Idle" as s0
    state "Setup" as s1
    state "Bitmap" as s2
    state "Outline" as s3
    [*] --> s0
    s0 --> s1: begin
    s1 --> s2: [!restore_dc]
    s1 --> s2: [restore_dc && !font_ready]
    s1 --> s3: [restore_dc && font_ready]
    s3 --> s3: glyph [glyph != 0 && outline_drawn]
    s3 --> s3: glyph [glyph == 0 || !outline_drawn]
    s2 --> s2: glyph
    s2 --> s0: end [restore_dc]
    s3 --> s0: end [restore_dc]
    s2 --> s0: end [!restore_dc]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Idle |  | initial | There is no active text render context. |  |
| Setup |  | choice | Saving GDI state and preparing outline drawing. |  |
| Bitmap |  | normal | The render context draws each glyph from the bitmap atlas. |  |
| Outline |  | normal | The render context can attempt outline glyph drawing. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Idle | begin |  | Setup | Save the target DC and record whether restoration is needed. | `restore_dc = dc_saved`<br>`scale = scale_requested` | `SaveDC` | [`PLUSTEXT.PAS:158`](../../../../src/plus/PLUSTEXT.PAS#L158) |
| 1 | Setup | automatic | `!restore_dc` | Bitmap | Force scale one if the DC cannot be saved. | `scale = 1` |  | [`PLUSTEXT.PAS:161`](../../../../src/plus/PLUSTEXT.PAS#L161) |
| 2 | Setup | automatic | `restore_dc && !font_ready` | Bitmap | Retain the atlas path when any outline prerequisite fails. |  |  | [`PLUSTEXT.PAS:166`](../../../../src/plus/PLUSTEXT.PAS#L166) |
| 3 | Setup | automatic | `restore_dc && font_ready` | Outline | Enable outline drawing after setting transparent background, alignment and ink. |  | `OutlineFont` `SelectObject` `GetTextMetrics` `SetTextColor` | [`PLUSTEXT.PAS:178`](../../../../src/plus/PLUSTEXT.PAS#L178) |
| 4 | Outline | glyph | `glyph != 0 && outline_drawn` | Outline | Draw the glyph as an outline and skip both atlas blits. | `used_outline = 1` | `DrawOutlineGlyph` | [`PLUSTEXT.PAS:227`](../../../../src/plus/PLUSTEXT.PAS#L227) |
| 5 | Outline | glyph | `glyph == 0 \|\| !outline_drawn` | Outline | Use the atlas mask and ink after an unavailable or failed outline. | `used_outline = 0` | `StretchBlt` `StretchBlt` | [`PLUSTEXT.PAS:228`](../../../../src/plus/PLUSTEXT.PAS#L228) |
| 6 | Bitmap | glyph |  | Bitmap | Use the bitmap mask followed by the selected band ink. | `used_outline = 0` | `StretchBlt` `StretchBlt` | [`PLUSTEXT.PAS:228`](../../../../src/plus/PLUSTEXT.PAS#L228) |
| 7 | Bitmap | end | `restore_dc` | Idle | Restore the target DC saved at the start of the render. | `restore_dc = 0` | `RestoreDC` | [`PLUSTEXT.PAS:236`](../../../../src/plus/PLUSTEXT.PAS#L236) |
| 8 | Outline | end | `restore_dc` | Idle | Restore the target DC saved at the start of the render. | `restore_dc = 0` | `RestoreDC` | [`PLUSTEXT.PAS:236`](../../../../src/plus/PLUSTEXT.PAS#L236) |
| 9 | Bitmap | end | `!restore_dc` | Idle | Finish drawing when SaveDC did not provide a context to restore. |  |  | [`PLUSTEXT.PAS:236`](../../../../src/plus/PLUSTEXT.PAS#L236) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `begin` | Begin | Begin a text draw with a target, atlas, scale and color band. |
| `glyph` | Glyph | Draw the next character and its atlas glyph. |
| `end` | End | Finish drawing this string and restore saved GDI state. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `dc_saved` | input | bool | 1 |  | SaveDC succeeded for the target device context. |
| `scale_requested` | input | int | 2 | 1..2 | Scale supplied to BeginTextRender. |
| `scale` | internal | int | 1 |  | Effective glyph scale, reset to one on SaveDC failure. |
| `font_ready` | input | bool | 1 |  | Valid band ink, TrueType font selection and usable metrics. |
| `glyph` | input | int | 1 | 0..255 | Atlas glyph index, where zero bypasses outline drawing. |
| `outline_drawn` | input | bool | 1 |  | DrawOutlineGlyph succeeds for this character and scaled advance. |
| `used_outline` | output | bool | 0 |  | The latest glyph was drawn with the outline font. |
| `restore_dc` | internal | bool | 0 |  | Whether the active render saved the original GDI state. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `BeginTextRender` | Object Pascal source |  | [`PLUSTEXT.PAS`](../../../../src/plus/PLUSTEXT.PAS) |
| `DrawOutlineGlyph` | Object Pascal source |  | [`PLUSTEXT.PAS`](../../../../src/plus/PLUSTEXT.PAS) |
| `RenderGlyph` | Object Pascal source |  | [`PLUSTEXT.PAS`](../../../../src/plus/PLUSTEXT.PAS) |
| `EndTextRender` | Object Pascal source |  | [`PLUSTEXT.PAS`](../../../../src/plus/PLUSTEXT.PAS) |

## Notes

- The outline drawing input represents character eligibility, metrics, font-width retries and the final text draw result. Win32 additionally checks its converted glyph index.
