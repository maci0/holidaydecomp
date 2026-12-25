# Building overview menu

Generated from [`data/ui/ui-building-overview.json`](../../data/ui/ui-building-overview.json). Do not edit.

[Atlas](../../README.md) / [ui](README.md) / [Holiday Island](../app/holiday-island.md) / [Interface interaction surfaces](ui-overview.md)

The building overview can locate, repair and reprice the selected row. Access to the selection is bounded by the last populated row.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/ui-building-overview) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/ui-building-overview)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| dispatcher | 2 (Feature) | 2 | 8 |  |

![Building overview menu](../../svg/ui/ui-building-overview.svg)

```mermaid
stateDiagram-v2
    direction LR
    state "Hidden" as s0
    state "Shown" as s1
    [*] --> s0
    s0 --> s1: show-overview
    s1 --> s0: close-overview
    s1 --> s1: locate-building [selected ≤ lastRow]
    s1 --> s1: repair-building [selected ≤ lastRow]
    s1 --> s1: decrease-charge [selected ≤ lastRow && (mode == 0 || mode == 1)]
    s1 --> s1: decrease-charge [selected ≤ lastRow && mode != 0 && mode != 1]
    s1 --> s1: increase-charge [selected ≤ lastRow && (mode == 0 || mode == 1)]
    s1 --> s1: increase-charge [selected ≤ lastRow && mode != 0 && mode != 1]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Hidden |  | initial | The building overview form is hidden. |  |
| Shown |  | normal | The building overview rows and action controls are displayed. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Hidden | show-overview |  | Shown | Initialize, center and draw the building overview. |  | `InitializeMenu` `DrawMenuModeHeader` `DrawMenuRows` | [`UBERMENU.PAS:591`](../../../../src/main/UBERMENU.PAS#L591) |
| 1 | Shown | close-overview |  | Hidden | Hide the building overview after activation of the close button. |  | `HideMenu` | [`UBERMENU.PAS:332`](../../../../src/main/UBERMENU.PAS#L332) |
| 2 | Shown | locate-building | `selected <= lastRow` | Shown | Recenter the main viewport on the selected building. |  | `RecenterMainMapViewport` | [`UBERMENU.PAS:254`](../../../../src/main/UBERMENU.PAS#L254) |
| 3 | Shown | repair-building | `selected <= lastRow` | Shown | Repair the selected building and redraw the overview rows. |  | `RepairBuilding` `DrawMenuRows` | [`UBERMENU.PAS:240`](../../../../src/main/UBERMENU.PAS#L240) |
| 4 | Shown | decrease-charge | `selected <= lastRow && (mode == 0 \|\| mode == 1)` | Shown | Decrease the selected building unit fee and redraw. |  | `StepFeeDown` `DrawMenuRows` | [`UBERMENU.PAS:282`](../../../../src/main/UBERMENU.PAS#L282) |
| 5 | Shown | decrease-charge | `selected <= lastRow && mode != 0 && mode != 1` | Shown | Decrease the selected building category price and redraw. |  | `StepPriceDown` `DrawMenuRows` | [`UBERMENU.PAS:285`](../../../../src/main/UBERMENU.PAS#L285) |
| 6 | Shown | increase-charge | `selected <= lastRow && (mode == 0 \|\| mode == 1)` | Shown | Increase the selected building unit fee and redraw. |  | `StepFeeUp` `DrawMenuRows` | [`UBERMENU.PAS:316`](../../../../src/main/UBERMENU.PAS#L316) |
| 7 | Shown | increase-charge | `selected <= lastRow && mode != 0 && mode != 1` | Shown | Increase the selected building category price and redraw. |  | `StepPriceUp` `DrawMenuRows` | [`UBERMENU.PAS:319`](../../../../src/main/UBERMENU.PAS#L319) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `show-overview` | Show overview | Initialize, center and draw the building overview. |
| `close-overview` | Close overview | Hide the building overview after activation of the close button. |
| `locate-building` | Locate building | Recenter the main viewport on the selected building. |
| `repair-building` | Repair building | Repair the selected building and redraw the overview rows. |
| `decrease-charge` | Decrease charge | Decrease the fee or price for the selected building. |
| `increase-charge` | Increase charge | Increase the fee or price for the selected building. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `selected` | input | int | 0 |  | Zero-based selected row index used by the action handlers. |
| `lastRow` | input | int | -1 |  | Index of the last populated overview row; -1 means an empty list. |
| `mode` | input | int | 0 |  | Overview mode. Modes 0 and 1 change the unit fee. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `ShowMenu` | Object Pascal source |  | [`UBERMENU.PAS`](../../../../src/main/UBERMENU.PAS) |
| `TMenuCloseButton.Activate` | Object Pascal source |  | [`UBERMENU.PAS`](../../../../src/main/UBERMENU.PAS) |
| `TMenuLocateButton.Activate` | Object Pascal source |  | [`UBERMENU.PAS`](../../../../src/main/UBERMENU.PAS) |
| `TMenuRepairButton.Activate` | Object Pascal source |  | [`UBERMENU.PAS`](../../../../src/main/UBERMENU.PAS) |
| `TMenuDecreaseButton.Activate` | Object Pascal source |  | [`UBERMENU.PAS`](../../../../src/main/UBERMENU.PAS) |
| `TMenuIncreaseButton.Activate` | Object Pascal source |  | [`UBERMENU.PAS`](../../../../src/main/UBERMENU.PAS) |

## Notes

- This model covers retail handlers. The experimental MULTIPLAYER code adds ownership checks and sends guest building actions to the host. Locate remains local.
- Table construction, scrolling and row hit tests provide the selection and mode inputs.
