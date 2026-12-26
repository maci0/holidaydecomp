# Sabotage window (TSabowin)

Generated from [`data/objects/sabotage-window.json`](../../data/objects/sabotage-window.json). Do not edit.

[Atlas](../../README.md) / [objects](README.md) / [Holiday Island](../app/holiday-island.md) / [Island objects and events](objects-overview.md)

The German build's sabotage dialog. The player picks an act of sabotage from the list and presses Apply, which hides the window and switches the map cursor to tool 21 so the next click targets a rival's tile. Close, Cancel, Escape, Space and Alt+F4 return to tool 22. The title bar drags the window.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/sabotage-window) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/sabotage-window)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 2 (Feature) | 7 | 20 | `SabotageWindowState.PressedControlIndex` |

![Sabotage window (TSabowin)](../../svg/objects/sabotage-window.svg)

```mermaid
stateDiagram-v2
    state "Hidden" as s0
    state "Shown, nothing pressed" as s1
    state "Close held" as s2
    state "Cancel held" as s3
    state "Apply held" as s4
    state "Dragging by title" as s5
    state "List clicked" as s6
    state "any state" as any_state
    [*] --> s0
    s0 --> s1: show
    s1 --> s1: mouse-down [!left_button]
    s1 --> s2: mouse-down [region == 1]
    s1 --> s3: mouse-down [region == 2]
    s1 --> s4: mouse-down [region == 3]
    s1 --> s5: mouse-down [region == 4]
    s1 --> s6: mouse-down [region == 5 && row_valid]
    s1 --> s6: mouse-down [region == 5]
    s1 --> s1: mouse-down
    s2 --> s0: mouse-up [left_button && released_inside]
    s3 --> s0: mouse-up [left_button && released_inside]
    s4 --> s0: mouse-up [left_button && released_inside]
    s4 --> s1: mouse-up [left_button]
    s2 --> s1: mouse-up [left_button]
    s3 --> s1: mouse-up [left_button]
    s5 --> s1: mouse-up [left_button]
    s6 --> s1: mouse-up [left_button]
    s1 --> s1: key-move
    any_state --> s0: key-return
    any_state --> s0: key-close
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Hidden |  | initial | The window is not on screen. |  |
| Shown, nothing pressed |  | normal | The list and buttons wait for input. |  |
| Close held |  | normal | The close box is drawn pressed; sound 8 played. |  |
| Cancel held |  | normal | The Cancel button is drawn pressed. |  |
| Apply held |  | normal | The Apply button is drawn pressed. |  |
| Dragging by title |  | normal | The window has collapsed to its 16 pixel title bar and follows the pointer, clamped to the screen. |  |
| List clicked |  | normal | A list row was clicked; the selected sabotage item and its texts update and sound 9 plays. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Hidden | show |  | Shown, nothing pressed | Opening the window. | `shown = 1`<br>`pressed = 0` | `TSabowin.Textefestlegen` | [`SABOTAGE.PAS:349`](../../../../src/main/SABOTAGE.PAS#L349) |
| 1 | Shown, nothing pressed | mouse-down | `!left_button` | Shown, nothing pressed | Any non-left press only clears the pressed control. | `pressed = 0` |  | [`SABOTAGE.PAS:142`](../../../../src/main/SABOTAGE.PAS#L142) |
| 2 | Shown, nothing pressed | mouse-down | `region == 1` | Close held | Pressing the close box. | `pressed = 1` | `TSabowin.Malbuttonpressed` | [`SABOTAGE.PAS:145`](../../../../src/main/SABOTAGE.PAS#L145) |
| 3 | Shown, nothing pressed | mouse-down | `region == 2` | Cancel held | Pressing Cancel. | `pressed = 2` | `TSabowin.Malbuttonpressed` | [`SABOTAGE.PAS:152`](../../../../src/main/SABOTAGE.PAS#L152) |
| 4 | Shown, nothing pressed | mouse-down | `region == 3` | Apply held | Pressing Apply. | `pressed = 3` | `TSabowin.Malbuttonpressed` | [`SABOTAGE.PAS:159`](../../../../src/main/SABOTAGE.PAS#L159) |
| 5 | Shown, nothing pressed | mouse-down | `region == 4` | Dragging by title | Grabbing the title bar collapses the window to the title. | `pressed = 4` |  | [`SABOTAGE.PAS:166`](../../../../src/main/SABOTAGE.PAS#L166) |
| 6 | Shown, nothing pressed | mouse-down | `region == 5 && row_valid` | List clicked | Clicking a valid list row selects that sabotage. | `pressed = 5` | `TSabowin.Textefestlegen` | [`SABOTAGE.PAS:177`](../../../../src/main/SABOTAGE.PAS#L177) |
| 7 | Shown, nothing pressed | mouse-down | `region == 5` | List clicked | Clicking below the last row only plays the click sound. | `pressed = 5` |  | [`SABOTAGE.PAS:174`](../../../../src/main/SABOTAGE.PAS#L174) |
| 8 | Shown, nothing pressed | mouse-down |  | Shown, nothing pressed | Press outside every control. | `pressed = 0` |  | [`SABOTAGE.PAS:141`](../../../../src/main/SABOTAGE.PAS#L141) |
| 9 | Close held | mouse-up | `left_button && released_inside` | Hidden | Releasing on the close box closes the window and restores the default tool. | `menu_mode = 22`<br>`shown = 0`<br>`pressed = 0` | `TSabowin.Malbuttonunpressed` `DATEN.DeactivateModeButton` `DATEN.ActivateModeButton` | [`SABOTAGE.PAS:212`](../../../../src/main/SABOTAGE.PAS#L212) |
| 10 | Cancel held | mouse-up | `left_button && released_inside` | Hidden | Releasing on Cancel closes the window without sabotage. | `menu_mode = 22`<br>`shown = 0`<br>`pressed = 0` | `TSabowin.Malbuttonunpressed` | [`SABOTAGE.PAS:225`](../../../../src/main/SABOTAGE.PAS#L225) |
| 11 | Apply held | mouse-up | `left_button && released_inside` | Hidden | Releasing on Apply hides the window and arms sabotage targeting on the map. | `menu_mode = 21`<br>`targeting = 1`<br>`shown = 0` | `TSabowin.Malbuttonunpressed` | [`SABOTAGE.PAS:238`](../../../../src/main/SABOTAGE.PAS#L238) |
| 12 | Apply held | mouse-up | `left_button` | Shown, nothing pressed | Releasing outside Apply still switches to tool 21 and sets the target flag, but the window stays open. | `menu_mode = 21`<br>`targeting = 1` | `TSabowin.Malbuttonunpressed` | [`SABOTAGE.PAS:236`](../../../../src/main/SABOTAGE.PAS#L236) |
| 13 | Close held | mouse-up | `left_button` | Shown, nothing pressed | Released outside the close box: the button pops up and nothing else happens. |  |  | [`SABOTAGE.PAS:207`](../../../../src/main/SABOTAGE.PAS#L207) |
| 14 | Cancel held | mouse-up | `left_button` | Shown, nothing pressed | Released outside Cancel: the button pops up. |  |  | [`SABOTAGE.PAS:220`](../../../../src/main/SABOTAGE.PAS#L220) |
| 15 | Dragging by title | mouse-up | `left_button` | Shown, nothing pressed | Releasing the title restores the full window height. |  |  | [`SABOTAGE.PAS:244`](../../../../src/main/SABOTAGE.PAS#L244) |
| 16 | List clicked | mouse-up | `left_button` | Shown, nothing pressed | Mouse up after a list click has no handler branch. | `pressed = 0` |  | [`SABOTAGE.PAS:204`](../../../../src/main/SABOTAGE.PAS#L204) |
| 17 | Shown, nothing pressed | key-move |  | Shown, nothing pressed | Up or Down moves the selection when not at the end of the keyboard order. |  | `TSabowin.Textefestlegen` | [`SABOTAGE.PAS:467`](../../../../src/main/SABOTAGE.PAS#L467) |
| 18 | any state | key-return |  | Hidden | Return acts like Apply. | `menu_mode = 21`<br>`targeting = 1`<br>`shown = 0` |  | [`SABOTAGE.PAS:485`](../../../../src/main/SABOTAGE.PAS#L485) |
| 19 | any state | key-close |  | Hidden | Escape, Space or Alt+F4 closes the window and restores the default tool. | `menu_mode = 22`<br>`shown = 0`<br>`pressed = 0` |  | [`SABOTAGE.PAS:464`](../../../../src/main/SABOTAGE.PAS#L464) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `show` | FormShow | The player opens the sabotage window; the background loads and sound 13 plays. |
| `mouse-down` | SaboimageMouseDown | The player presses a mouse button on the window. |
| `mouse-up` | SaboimageMouseUp | The player releases the mouse button. |
| `key-close` | FormKeyDown Esc/Space/Alt+F4 | Keyboard shortcut that closes the window without sabotage. |
| `key-return` | FormKeyDown Return | Keyboard shortcut for Apply. |
| `key-move` | FormKeyDown Up/Down | Moves the selection through the sabotage list in keyboard order. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `region` | input | int | 3 | 0 = none, 1 = SabotageCloseRegion, 2 = SabotageCancelRegion, 3 = SabotageApplyRegion, 4 = SabotageTitleRegion, 5 = SabotageListRegion | Control under the mouse at the press, from PointInSabotageControl. |
| `left_button` | input | bool | 1 |  | The press or release used the left mouse button; other buttons only clear the pressed control. |
| `released_inside` | input | bool | 1 |  | At mouse up the pointer is still inside the pressed button. |
| `row_valid` | input | bool | 1 |  | The clicked list row is below SabotageActionCount. |
| `pressed` | output | int | 0 | 0..5 | PressedControlIndex as in region; 0 here stands for SabotageNoPressedControl. |
| `shown` | output | bool | 0 |  | The sabotage form is visible. |
| `menu_mode` | output | int | 21 | 21 = sabotage target, 22 = default pointer | MAP.ActiveMapToolMode: 21 targets sabotage, 22 is the default pointer. |
| `targeting` | output | bool | 0 |  | MAP.SabotageTargetSelectionFlag: the next map click chooses the sabotage target. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TSabowin.FormShow` | Object Pascal source |  | [`SABOTAGE.PAS`](../../../../src/main/SABOTAGE.PAS) |
| `TSabowin.FormHide` | Object Pascal source |  | [`SABOTAGE.PAS`](../../../../src/main/SABOTAGE.PAS) |
| `TSabowin.SaboimageMouseDown` | Object Pascal source |  | [`SABOTAGE.PAS`](../../../../src/main/SABOTAGE.PAS) |
| `TSabowin.SaboimageMouseMove` | Object Pascal source |  | [`SABOTAGE.PAS`](../../../../src/main/SABOTAGE.PAS) |
| `TSabowin.SaboimageMouseUp` | Object Pascal source |  | [`SABOTAGE.PAS`](../../../../src/main/SABOTAGE.PAS) |
| `TSabowin.FormKeyDown` | Object Pascal source |  | [`SABOTAGE.PAS`](../../../../src/main/SABOTAGE.PAS) |

## Notes

- TSabowin exists and is created in both German and English retail builds (HOLIDAY.DPR:9, 98); only the 4 map-click tool handlers at SABOTAGE.PAS:501 sit under {$IFNDEF ENGLISH}, while English retail routes map clicks through MAPTOOLS.ApplySelectedMapTool (SCHIRM.PAS:887).
- SaboimageMouseUp returns early for non-left buttons without clearing PressedControlIndex (SABOTAGE.PAS:204).
- The {$IFDEF HD} branches (scaled canvas, UIScale) belong to the experimental HD builds.
