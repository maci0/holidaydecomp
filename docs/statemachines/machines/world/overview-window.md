# Overview map window

Generated from [`data/world/overview-window.json`](../../data/world/overview-window.json). Do not edit.

[Atlas](../../README.md) / [world](README.md) / [Holiday Island](../app/holiday-island.md) / [World and map](world-overview.md)

Open the overview around the current main-map camera and return focus to the main map when closing it.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/overview-window) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/overview-window)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| lifecycle | 2 (Feature) | 2 | 3 |  |

![Overview map window](../../svg/world/overview-window.svg)

```mermaid
stateDiagram-v2
    state "Closed" as s0
    state "Open" as s1
    [*] --> s0
    s0 --> s1: open
    s1 --> s0: close [inside]
    s1 --> s1: close [!inside]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Closed |  | initial | The initialized overview has a height of zero. |  |
| Open |  | normal | The overview is visible and its layers can be selected. | [Overview map layers](overview-layers.md) |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Closed | open |  | Open | Center and clamp the overview scroll position, synchronize the controls and reveal the window. |  | `InitializeOverviewVerticalScroll` `InitializeOverviewHorizontalScroll` `SelectOverviewLayer(10)` `SyncOverviewScrollThumbs` `DrawOverviewCloseCaption` `PlaySoundEffect(13)` | [`UEMAP2.PAS:1934`](../../../../src/main/UEMAP2.PAS#L1934) |
| 1 | Open | close | `inside` | Closed | Accept the close control release, hide the window, and bring the main map forward. |  | `CloseOverviewWindow` | [`UEMAP2.PAS:1544`](../../../../src/main/UEMAP2.PAS#L1544) |
| 2 | Open | close | `!inside` | Open | Leave the overview visible when the close button is released outside its bounds. |  |  | [`UEMAP2.PAS:1543`](../../../../src/main/UEMAP2.PAS#L1543) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `open` | Open | Activate the overview from the main toolbar. |
| `close` | Close | Release an overview menu press that began on the close control. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `inside` | input | bool | 1 |  | Whether release after the close-button press hits that same control. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TUebersichtsmap2.InitializeOverviewWindow` | Object Pascal source |  | [`UEMAP2.PAS`](../../../../src/main/UEMAP2.PAS) |
| `TUebersichtsmap2.ActivateOverviewWindow` | Object Pascal source |  | [`UEMAP2.PAS`](../../../../src/main/UEMAP2.PAS) |
| `TUebersichtsmap2.CloseOverviewWindow` | Object Pascal source |  | [`UEMAP2.PAS`](../../../../src/main/UEMAP2.PAS) |
| `TUebersichtsmap2.MenubildMouseUp` | Object Pascal source |  | [`UEMAP2.PAS`](../../../../src/main/UEMAP2.PAS) |

## Sub-machines

- [Overview map layers](overview-layers.md) · Select, deselect and repaint the map overlays while toggling the separate terrain rendering style.

## Notes

- Closing also plays sound 14 and deactivates main mode button 5. The model starts from fresh initialization and follows the menu close path. Layout resizing and saved window state are outside this lifecycle. HD builds additionally raise the game panel during activation.
