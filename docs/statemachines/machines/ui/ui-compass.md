# Compass panel and map facing

Generated from [`data/ui/ui-compass.json`](../../data/ui/ui-compass.json). Do not edit.

[Atlas](../../README.md) / [ui](README.md) / [Holiday Island](../app/holiday-island.md) / [Interface interaction surfaces](ui-overview.md)

The compass expands from the main window, marks the current map facing and offers four mutually exclusive orientation buttons.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/ui-compass) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/ui-compass)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 2 (Feature) | 2 | 8 |  |

![Compass panel and map facing](../../svg/ui/ui-compass.svg)

```mermaid
stateDiagram-v2
    state "Collapsed" as s0
    state "Expanded" as s1
    [*] --> s0
    s0 --> s1: expand-compass
    s1 --> s0: toggle-compass-off
    s1 --> s0: collapse-button
    s1 --> s1: refresh-facing
    s1 --> s1: face-south
    s1 --> s1: face-east
    s1 --> s1: face-north
    s1 --> s1: face-west
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Collapsed |  | initial | The compass form height is zero and its controls are out of sight. |  |
| Expanded |  | normal | The compass form exposes its direction and collapse controls. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Collapsed | expand-compass |  | Expanded | Draw the current facing selection and restore compass panel height. | `selectedFacing = facing` | `CollapseButton.Enable` `ModeButtons.Draw` | [`KOMPASS.PAS:225`](../../../../src/main/KOMPASS.PAS#L225) |
| 1 | Expanded | toggle-compass-off |  | Collapsed | The main compass toggle collapses the panel when cleared. |  | `CollapseCompass` | [`SCHIRM.PAS:173`](../../../../src/main/SCHIRM.PAS#L173) |
| 2 | Expanded | collapse-button |  | Collapsed | Collapse the compass and clear the main window compass selection. |  | `CollapseCompass` `ClearCompassSelection` | [`KOMPASS.PAS:128`](../../../../src/main/KOMPASS.PAS#L128) |
| 3 | Expanded | refresh-facing |  | Expanded | Rebuild selection from the current DATEN.MapFacing and refresh the compass image. | `selectedFacing = facing` | `ModeButtons.Draw` `Bild.Refresh` | [`KOMPASS.PAS:244`](../../../../src/main/KOMPASS.PAS#L244) |
| 4 | Expanded | face-south |  | Expanded | Orient the map south and clear the other three selections. | `selectedFacing = 0` | `SetMapOrientation` `ClearSelection on the other mode buttons` | [`KOMPASS.PAS:80`](../../../../src/main/KOMPASS.PAS#L80) |
| 5 | Expanded | face-east |  | Expanded | Orient the map east and clear the other three selections. | `selectedFacing = 3` | `SetMapOrientation` `ClearSelection on the other mode buttons` | [`KOMPASS.PAS:92`](../../../../src/main/KOMPASS.PAS#L92) |
| 6 | Expanded | face-north |  | Expanded | Orient the map north and clear the other three selections. | `selectedFacing = 2` | `SetMapOrientation` `ClearSelection on the other mode buttons` | [`KOMPASS.PAS:104`](../../../../src/main/KOMPASS.PAS#L104) |
| 7 | Expanded | face-west |  | Expanded | Orient the map west and clear the other three selections. | `selectedFacing = 1` | `SetMapOrientation` `ClearSelection on the other mode buttons` | [`KOMPASS.PAS:116`](../../../../src/main/KOMPASS.PAS#L116) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `expand-compass` | Expand compass | Draw the current facing selection and restore compass panel height. |
| `toggle-compass-off` | Toggle compass off | The main compass toggle collapses the panel when cleared. |
| `collapse-button` | Collapse button | Collapse the compass and clear the main window compass selection. |
| `refresh-facing` | Refresh facing | Rebuild selection from the current DATEN.MapFacing and refresh the compass image. |
| `face-south` | Face south | Orient the map south and clear the other three selections. |
| `face-east` | Face east | Orient the map east and clear the other three selections. |
| `face-north` | Face north | Orient the map north and clear the other three selections. |
| `face-west` | Face west | Orient the map west and clear the other three selections. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `facing` | input | int | 0 | 0..3 | Current DATEN.MapFacing when the panel is shown. |
| `selectedFacing` | output | int | 0 | 0 = South, 1 = West, 2 = North, 3 = East | Map-facing value shown by the selected compass button. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TKompassform.ExpandCompass` | Object Pascal source |  | [`KOMPASS.PAS`](../../../../src/main/KOMPASS.PAS) |
| `TMainCompassToggle.Activate` | Object Pascal source |  | [`SCHIRM.PAS`](../../../../src/main/SCHIRM.PAS) |
| `TCompassCollapseButton.Activate` | Object Pascal source |  | [`KOMPASS.PAS`](../../../../src/main/KOMPASS.PAS) |
| `TKompassform.RefreshCompassModeSelection` | Object Pascal source |  | [`KOMPASS.PAS`](../../../../src/main/KOMPASS.PAS) |
| `TCompassSouthToggle.Activate` | Object Pascal source |  | [`KOMPASS.PAS`](../../../../src/main/KOMPASS.PAS) |
| `TCompassEastToggle.Activate` | Object Pascal source |  | [`KOMPASS.PAS`](../../../../src/main/KOMPASS.PAS) |
| `TCompassNorthToggle.Activate` | Object Pascal source |  | [`KOMPASS.PAS`](../../../../src/main/KOMPASS.PAS) |
| `TCompassWestToggle.Activate` | Object Pascal source |  | [`KOMPASS.PAS`](../../../../src/main/KOMPASS.PAS) |

## Notes

- Map facing can also change elsewhere. The facing input represents the current value when the compass reopens; the selected facing output tracks the displayed choice.
- PLUS adds panel raising and WIN32 changes how the collapse button clears the main compass toggle.
