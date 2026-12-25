# Map tile information box

Generated from [`data/ui/ui-info-box.json`](../../data/ui/ui-info-box.json). Do not edit.

[Atlas](../../README.md) / [ui](README.md) / [Holiday Island](../app/holiday-island.md) / [Interface interaction surfaces](ui-overview.md)

The information tool supports a momentary display on single click and a latched display on double click.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/ui-info-box) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/ui-info-box)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 2 (Feature) | 3 | 34 |  |

![Map tile information box](../../svg/ui/ui-info-box.svg)

```mermaid
stateDiagram-v2
    state "Hidden" as s0
    state "Momentary" as s1
    state "Latched" as s2
    [*] --> s0
    s0 --> s1: info-single-click
    s0 --> s2: info-double-click
    s1 --> s1: info-single-click
    s1 --> s2: info-double-click
    s2 --> s1: info-single-click
    s2 --> s2: info-double-click
    s1 --> s0: map-release
    s2 --> s2: map-release
    s1 --> s0: dismiss
    s1 --> s1: activate-button [action == 0 && !lanMatch]
    s1 --> s1: activate-button [action == 1 && !lanMatch]
    s1 --> s1: activate-button [action == 2 && !lanMatch]
    s1 --> s1: activate-button [action == 3 && !lanMatch]
    s1 --> s1: activate-button [action == 4 && !lanMatch && retailAuctionIdle]
    s1 --> s1: activate-button [action == 7]
    s1 --> s0: activate-button [action == 8]
    s1 --> s0: activate-button [action == 5 || action == 6]
    s1 --> s1: activate-button [lanMatch && lanGuest && action ≤ 3]
    s1 --> s1: activate-button [lanMatch && !lanGuest && action ≤ 3]
    s1 --> s1: activate-button [lanMatch && action == 4]
    s1 --> s1: activate-button [!lanMatch && !retailAuctionIdle && action == 4]
    s2 --> s0: dismiss
    s2 --> s2: activate-button [action == 0 && !lanMatch]
    s2 --> s2: activate-button [action == 1 && !lanMatch]
    s2 --> s2: activate-button [action == 2 && !lanMatch]
    s2 --> s2: activate-button [action == 3 && !lanMatch]
    s2 --> s2: activate-button [action == 4 && !lanMatch && retailAuctionIdle]
    s2 --> s2: activate-button [action == 7]
    s2 --> s0: activate-button [action == 8]
    s2 --> s0: activate-button [action == 5 || action == 6]
    s2 --> s2: activate-button [lanMatch && lanGuest && action ≤ 3]
    s2 --> s2: activate-button [lanMatch && !lanGuest && action ≤ 3]
    s2 --> s2: activate-button [lanMatch && action == 4]
    s2 --> s2: activate-button [!lanMatch && !retailAuctionIdle && action == 4]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Hidden |  | initial | The information box is collapsed to zero height. |  |
| Momentary |  | normal | The box is displayed while the information-tool click is held. |  |
| Latched |  | normal | The box remains open after release and other windows are disabled. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Hidden | info-single-click |  | Momentary | Clear the latch and show details for the pointed map tile. |  | `ShowInfoBoxAtCursor` | [`SCHIRM.PAS:954`](../../../../src/main/SCHIRM.PAS#L954) |
| 1 | Hidden | info-double-click |  | Latched | Latch the box and show details while disabling other windows. |  | `ShowInfoBoxAtCursor` `SaveAndDisableOtherWindows(7)` | [`SCHIRM.PAS:964`](../../../../src/main/SCHIRM.PAS#L964) |
| 2 | Momentary | info-single-click |  | Momentary | Clear the latch and show details for the pointed map tile. |  | `ShowInfoBoxAtCursor` | [`SCHIRM.PAS:954`](../../../../src/main/SCHIRM.PAS#L954) |
| 3 | Momentary | info-double-click |  | Latched | Latch the box and show details while disabling other windows. |  | `ShowInfoBoxAtCursor` `SaveAndDisableOtherWindows(7)` | [`SCHIRM.PAS:964`](../../../../src/main/SCHIRM.PAS#L964) |
| 4 | Latched | info-single-click |  | Momentary | Clear the latch and show details for the pointed map tile. |  | `ShowInfoBoxAtCursor` | [`SCHIRM.PAS:954`](../../../../src/main/SCHIRM.PAS#L954) |
| 5 | Latched | info-double-click |  | Latched | Latch the box and show details while disabling other windows. |  | `ShowInfoBoxAtCursor` `SaveAndDisableOtherWindows(7)` | [`SCHIRM.PAS:964`](../../../../src/main/SCHIRM.PAS#L964) |
| 6 | Momentary | map-release |  | Hidden | Hide the box because the information click was momentary. |  | `HideMainInfoBox` | [`SCHIRM.PAS:1030`](../../../../src/main/SCHIRM.PAS#L1030) |
| 7 | Latched | map-release |  | Latched | Leave the latched box open after the mouse button is released. |  |  | [`SCHIRM.PAS:1030`](../../../../src/main/SCHIRM.PAS#L1030) |
| 8 | Momentary | dismiss |  | Hidden | Close the box with Return or Escape when the monitor does not intercept the key. |  | `HideInfoBox` | [`INFOBOXU.PAS:1247`](../../../../src/main/INFOBOXU.PAS#L1247) |
| 9 | Momentary | activate-button | `action == 0 && !lanMatch` | Momentary | Repair the classified building and redraw its details. |  | `DATEN.RepairBuilding` `RedrawInfoBox` | [`INFOBOXU.PAS:1157`](../../../../src/main/INFOBOXU.PAS#L1157) |
| 10 | Momentary | activate-button | `action == 1 && !lanMatch` | Momentary | Decrease the fee or category price, then redraw details. |  | `DATEN.StepFeeDown or DATEN.StepPriceDown` `RedrawInfoBox` | [`INFOBOXU.PAS:1162`](../../../../src/main/INFOBOXU.PAS#L1162) |
| 11 | Momentary | activate-button | `action == 2 && !lanMatch` | Momentary | Increase the fee or category price, then redraw details. |  | `DATEN.StepFeeUp or DATEN.StepPriceUp` `RedrawInfoBox` | [`INFOBOXU.PAS:1170`](../../../../src/main/INFOBOXU.PAS#L1170) |
| 12 | Momentary | activate-button | `action == 3 && !lanMatch` | Momentary | Pay for faster construction and redraw the building details. |  | `DATEN.PayForConstructionSpeedup` `RedrawInfoBox` | [`INFOBOXU.PAS:1190`](../../../../src/main/INFOBOXU.PAS#L1190) |
| 13 | Momentary | activate-button | `action == 4 && !lanMatch && retailAuctionIdle` | Momentary | Arm a building auction using the price or revenue basis, then redraw. |  | `ArmTimedEvent` `RedrawInfoBox` | [`INFOBOXU.PAS:1178`](../../../../src/main/INFOBOXU.PAS#L1178) |
| 14 | Momentary | activate-button | `action == 7` | Momentary | Show the same tile using the stored screen position. |  | `TInfoBoxState.ShowAtStoredPosition` | [`INFOBOXU.PAS:1195`](../../../../src/main/INFOBOXU.PAS#L1195) |
| 15 | Momentary | activate-button | `action == 8` | Hidden | Hide the information box and show the building overview menu. |  | `HideInfoBox` `UBERMENU.ShowMenu` | [`INFOBOXU.PAS:1199`](../../../../src/main/INFOBOXU.PAS#L1199) |
| 16 | Momentary | activate-button | `action == 5 \|\| action == 6` | Hidden | Hide the information box for either dismiss action. |  | `HideInfoBox` | [`INFOBOXU.PAS:1193`](../../../../src/main/INFOBOXU.PAS#L1193) |
| 17 | Momentary | activate-button | `lanMatch && lanGuest && action <= 3` | Momentary | The LAN guest queues the building action for the host. |  | `LANCMD.QueueBuildingAction` | [`INFOBOXU.PAS:1147`](../../../../src/main/INFOBOXU.PAS#L1147) |
| 18 | Momentary | activate-button | `lanMatch && !lanGuest && action <= 3` | Momentary | The LAN host applies the building action and redraws details. |  | `ApplyLanBuildingAction` `RedrawInfoBox` | [`INFOBOXU.PAS:1149`](../../../../src/main/INFOBOXU.PAS#L1149) |
| 19 | Momentary | activate-button | `lanMatch && action == 4` | Momentary | LAN play drops the building-auction request. |  |  | [`INFOBOXU.PAS:1144`](../../../../src/main/INFOBOXU.PAS#L1144) |
| 20 | Momentary | activate-button | `!lanMatch && !retailAuctionIdle && action == 4` | Momentary | An already armed auction prevents a new one from starting. |  |  | [`INFOBOXU.PAS:1178`](../../../../src/main/INFOBOXU.PAS#L1178) |
| 21 | Latched | dismiss |  | Hidden | Close the box with Return or Escape when the monitor does not intercept the key. |  | `HideInfoBox` | [`INFOBOXU.PAS:1247`](../../../../src/main/INFOBOXU.PAS#L1247) |
| 22 | Latched | activate-button | `action == 0 && !lanMatch` | Latched | Repair the classified building and redraw its details. |  | `DATEN.RepairBuilding` `RedrawInfoBox` | [`INFOBOXU.PAS:1157`](../../../../src/main/INFOBOXU.PAS#L1157) |
| 23 | Latched | activate-button | `action == 1 && !lanMatch` | Latched | Decrease the fee or category price, then redraw details. |  | `DATEN.StepFeeDown or DATEN.StepPriceDown` `RedrawInfoBox` | [`INFOBOXU.PAS:1162`](../../../../src/main/INFOBOXU.PAS#L1162) |
| 24 | Latched | activate-button | `action == 2 && !lanMatch` | Latched | Increase the fee or category price, then redraw details. |  | `DATEN.StepFeeUp or DATEN.StepPriceUp` `RedrawInfoBox` | [`INFOBOXU.PAS:1170`](../../../../src/main/INFOBOXU.PAS#L1170) |
| 25 | Latched | activate-button | `action == 3 && !lanMatch` | Latched | Pay for faster construction and redraw the building details. |  | `DATEN.PayForConstructionSpeedup` `RedrawInfoBox` | [`INFOBOXU.PAS:1190`](../../../../src/main/INFOBOXU.PAS#L1190) |
| 26 | Latched | activate-button | `action == 4 && !lanMatch && retailAuctionIdle` | Latched | Arm a building auction using the price or revenue basis, then redraw. |  | `ArmTimedEvent` `RedrawInfoBox` | [`INFOBOXU.PAS:1178`](../../../../src/main/INFOBOXU.PAS#L1178) |
| 27 | Latched | activate-button | `action == 7` | Latched | Show the same tile using the stored screen position. |  | `TInfoBoxState.ShowAtStoredPosition` | [`INFOBOXU.PAS:1195`](../../../../src/main/INFOBOXU.PAS#L1195) |
| 28 | Latched | activate-button | `action == 8` | Hidden | Hide the information box and show the building overview menu. |  | `HideInfoBox` `UBERMENU.ShowMenu` | [`INFOBOXU.PAS:1199`](../../../../src/main/INFOBOXU.PAS#L1199) |
| 29 | Latched | activate-button | `action == 5 \|\| action == 6` | Hidden | Hide the information box for either dismiss action. |  | `HideInfoBox` | [`INFOBOXU.PAS:1193`](../../../../src/main/INFOBOXU.PAS#L1193) |
| 30 | Latched | activate-button | `lanMatch && lanGuest && action <= 3` | Latched | The LAN guest queues the building action for the host. |  | `LANCMD.QueueBuildingAction` | [`INFOBOXU.PAS:1147`](../../../../src/main/INFOBOXU.PAS#L1147) |
| 31 | Latched | activate-button | `lanMatch && !lanGuest && action <= 3` | Latched | The LAN host applies the building action and redraws details. |  | `ApplyLanBuildingAction` `RedrawInfoBox` | [`INFOBOXU.PAS:1149`](../../../../src/main/INFOBOXU.PAS#L1149) |
| 32 | Latched | activate-button | `lanMatch && action == 4` | Latched | LAN play drops the building-auction request. |  |  | [`INFOBOXU.PAS:1144`](../../../../src/main/INFOBOXU.PAS#L1144) |
| 33 | Latched | activate-button | `!lanMatch && !retailAuctionIdle && action == 4` | Latched | An already armed auction prevents a new one from starting. |  |  | [`INFOBOXU.PAS:1178`](../../../../src/main/INFOBOXU.PAS#L1178) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `info-single-click` | Info single click | Click the main map once while the information tool is active. |
| `info-double-click` | Info double click | Double-click the main map with the information tool active. |
| `map-release` | Map release | Hide the box because the information click was momentary. |
| `dismiss` | Dismiss | Close the box with Return or Escape when the monitor does not intercept the key. |
| `activate-button` | Activate button | Release inside the visible information button that was pressed. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `action` | input | int | 0 | 0..8 | Action index supplied by a visible information-box button. |
| `retailAuctionIdle` | input | bool | 1 | 0..1 | The building auction event has zero elapsed ticks. |
| `lanMatch` | input | bool | 0 | 0..1 | Experimental MULTIPLAYER build with a LAN match in progress. |
| `lanGuest` | input | bool | 0 | 0..1 | The local player is the guest in an experimental LAN match. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `THauptschirm.HauptbildMouseDown` | Object Pascal source |  | [`SCHIRM.PAS`](../../../../src/main/SCHIRM.PAS) |
| `THauptschirm.HauptbildMouseUp` | Object Pascal source |  | [`SCHIRM.PAS`](../../../../src/main/SCHIRM.PAS) |
| `TInfobox2.FormKeyDown` | Object Pascal source |  | [`INFOBOXU.PAS`](../../../../src/main/INFOBOXU.PAS) |
| `DispatchInfoBoxAction` | Object Pascal source |  | [`INFOBOXU.PAS`](../../../../src/main/INFOBOXU.PAS) |

## Notes

- Click events model the information tool with active mode 22. Mouse-up only hides the momentary display while mode 22 is still active.
- Button actions are modeled after the visibility, press and hit checks in INFOBOXU. Form key handling can forward to the monitor when it is visible.
