# Build menu

Generated from [`data/ui/ui-build-menu.json`](../../data/ui/ui-build-menu.json). Do not edit.

[Atlas](../../README.md) / [ui](README.md) / [Holiday Island](../app/holiday-island.md) / [Interface interaction surfaces](ui-overview.md)

The build palette chooses a per-tool layout, holds a pressed control until release, and can collapse with or without keeping the selected tool.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/ui-build-menu) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/ui-build-menu)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 2 (Feature) | 3 | 14 |  |

![Build menu](../../svg/ui/ui-build-menu.svg)

```mermaid
stateDiagram-v2
    state "Collapsed" as s0
    state "Ready" as s1
    state "Pressed" as s2
    [*] --> s0
    s0 --> s1: open-build-menu [tool == 10 || tool == 18 || tool == 14]
    s0 --> s1: open-build-menu [tool != 10 && tool != 18 && tool != 14]
    s1 --> s2: press-palette-button [hit == 1]
    s1 --> s2: press-palette-button [hit == 10 && canRotate]
    s1 --> s2: press-palette-button [hit == 31]
    s1 --> s2: press-palette-button [hit == 29]
    s2 --> s0: release-palette-button [inside && (pressed == 1 || pressed == 29)]
    s2 --> s0: release-palette-button [inside && pressed == 31]
    s2 --> s1: release-palette-button [inside && pressed == 10]
    s2 --> s1: release-palette-button [!inside]
    s1 --> s0: enter
    s1 --> s0: escape
    s1 --> s1: click-list
    s1 --> s0: double-click-list
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Collapsed |  | initial | The build palette has zero height and its active-tool layout flag is clear. |  |
| Ready |  | normal | The layout is visible and no tracked button is pressed. |  |
| Pressed |  | normal | A tracked button was depressed and is awaiting pointer release. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Collapsed | open-build-menu | `tool == 10 \|\| tool == 18 \|\| tool == 14` | Ready | Select the tool layout, reset the pressed control, draw and expose the palette. | `layout = 2`<br>`mode = tool`<br>`pressed = 0` | `RestoreBuildMenuControlBitmap` `DrawBuildMenuModeLabels` `DrawSelectedBuildingDetails` `PlaySoundEffect(13)` | [`BAUMENU.PAS:1286`](../../../../src/main/BAUMENU.PAS#L1286) |
| 1 | Collapsed | open-build-menu | `tool != 10 && tool != 18 && tool != 14` | Ready | Select the tool layout, reset the pressed control, draw and expose the palette. | `layout = 1`<br>`mode = tool`<br>`pressed = 0` | `RestoreBuildMenuControlBitmap` `DrawBuildMenuModeLabels` `DrawSelectedBuildingDetails` `PlaySoundEffect(13)` | [`BAUMENU.PAS:1288`](../../../../src/main/BAUMENU.PAS#L1288) |
| 2 | Ready | press-palette-button | `hit == 1` | Pressed | Depress the close button and retain its control index. | `pressed = 1` | `DrawPressedBuildMenuCloseButton` `PlaySoundEffect(8)` | [`BAUMENU.PAS:200`](../../../../src/main/BAUMENU.PAS#L200) |
| 3 | Ready | press-palette-button | `hit == 10 && canRotate` | Pressed | Depress the rotation button and retain its control index. | `pressed = 10` | `DrawPressedBuildRotationButton` `PlaySoundEffect(8)` | [`BAUMENU.PAS:207`](../../../../src/main/BAUMENU.PAS#L207) |
| 4 | Ready | press-palette-button | `hit == 31` | Pressed | Depress the keeptool button and retain its control index. | `pressed = 31` | `DrawPressedBuildMenuKeepToolButton` `PlaySoundEffect(8)` | [`BAUMENU.PAS:236`](../../../../src/main/BAUMENU.PAS#L236) |
| 5 | Ready | press-palette-button | `hit == 29` | Pressed | Depress the cancel button and retain its control index. | `pressed = 29` | `DrawPressedBuildMenuCancelButton` `PlaySoundEffect(8)` | [`BAUMENU.PAS:243`](../../../../src/main/BAUMENU.PAS#L243) |
| 6 | Pressed | release-palette-button | `inside && (pressed == 1 \|\| pressed == 29)` | Collapsed | Release over Close or Cancel to restore the default tool and collapse the palette. | `pressed = 0` | `DeactivateModeAndSelectDefault` `TBaumenue.CollapseBuildMenu` | [`BAUMENU.PAS:293`](../../../../src/main/BAUMENU.PAS#L293) |
| 7 | Pressed | release-palette-button | `inside && pressed == 31` | Collapsed | Release over Keep Tool to collapse while preserving the current tool selection. | `pressed = 0` | `TBaumenue.CollapseBuildMenu` | [`BAUMENU.PAS:313`](../../../../src/main/BAUMENU.PAS#L313) |
| 8 | Pressed | release-palette-button | `inside && pressed == 10` | Ready | Advance the quarter-turn preview and redraw the selected building. | `rotation = (rotation + 1) % 4`<br>`pressed = 0` | `ReleaseBuildRotationButton` `DrawSelectedBuildingDetails` | [`BAUMENU.PAS:322`](../../../../src/main/BAUMENU.PAS#L322) |
| 9 | Pressed | release-palette-button | `!inside` | Ready | Release outside the original bounds and clear the pressed control. | `pressed = 0` | `PlaySoundEffect(10)` | [`BAUMENU.PAS:359`](../../../../src/main/BAUMENU.PAS#L359) |
| 10 | Ready | enter |  | Collapsed | Collapse the palette while keeping the selected tool. |  | `TBaumenue.CollapseBuildMenu` | [`BAUMENU.PAS:1461`](../../../../src/main/BAUMENU.PAS#L1461) |
| 11 | Ready | escape |  | Collapsed | Deactivate the active tool, select the default and collapse. |  | `DeactivateModeAndSelectDefault` `TBaumenue.CollapseBuildMenu` | [`BAUMENU.PAS:1458`](../../../../src/main/BAUMENU.PAS#L1458) |
| 12 | Ready | click-list |  | Ready | Select the row at the pointer position and play the selection sound. |  | `SelectBuildChoiceAtListY` `PlaySoundEffect(8)` | [`BAUMENU.PAS:228`](../../../../src/main/BAUMENU.PAS#L228) |
| 13 | Ready | double-click-list |  | Collapsed | Select the row and collapse the palette on a double click. |  | `SelectBuildChoiceAtListY` `TBaumenue.CollapseBuildMenu` | [`BAUMENU.PAS:232`](../../../../src/main/BAUMENU.PAS#L232) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `open-build-menu` | Open build menu | Display the palette for the current construction or map tool. |
| `press-palette-button` | Press palette button | Press the left mouse button on a tracked palette control. |
| `release-palette-button` | Release palette button | Release the left mouse button after pressing a palette control. |
| `enter` | Enter | Collapse the palette while keeping the selected tool. |
| `escape` | Escape | Deactivate the active tool, select the default and collapse. |
| `click-list` | Click list | Select the row at the pointer position and play the selection sound. |
| `double-click-list` | Double click list | Select the row and collapse the palette on a double click. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `tool` | input | int | 0 | 0..255 | Active map tool mode requested by the caller. |
| `mode` | internal | int | 0 | 0..255 | Tool mode copied into the palette layout. |
| `layout` | output | int | 1 | 1..2 | Layout index selected for the copied tool mode. |
| `hit` | input | int | 0 | 0..31 | Decoded pointer-down control number in the build palette. |
| `canRotate` | input | bool | 0 | 0..1 | The selected preview accepts a rotation click. |
| `inside` | input | bool | 1 | 0..1 | The pointer releases inside the original control bounds. |
| `pressed` | internal | int | 0 | 0..31 | Native PressedControl index for the tracked button. |
| `rotation` | output | int | 0 | 0..3 | Quarter-turn preview orientation for the active tool mode. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TBaumenue.ShowBuildMenuForActiveTool` | Object Pascal source |  | [`BAUMENU.PAS`](../../../../src/main/BAUMENU.PAS) |
| `TBaumenue.BaumenuebildMouseDown` | Object Pascal source |  | [`BAUMENU.PAS`](../../../../src/main/BAUMENU.PAS) |
| `TBaumenue.BaumenuebildMouseUp` | Object Pascal source |  | [`BAUMENU.PAS`](../../../../src/main/BAUMENU.PAS) |
| `TBaumenue.FormKeyDown` | Object Pascal source |  | [`BAUMENU.PAS`](../../../../src/main/BAUMENU.PAS) |

## Notes

- Hit tests and button priority are exposed as a decoded control number. List selection and preview rendering are delegated to Pascal calls. Title drag and list scrolling are outside this model.
- The key handler of the 1997 builds skips menu item 10 when cycling in scenario 10. HD scaling and panel raising are conditional source paths.
