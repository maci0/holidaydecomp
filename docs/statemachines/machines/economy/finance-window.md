# Finance window

Generated from [`data/economy/finance-window.json`](../../data/economy/finance-window.json). Do not edit.

[Atlas](../../README.md) / [economy](README.md) / [Holiday Island](../app/holiday-island.md) / [Holiday Island economy overview](economy-overview.md)

The Geldmenu window is hidden by height 0 and shown by OpenFinanceView. Six tabs (FinanceViewMode 0..5) switch by menu items 9..14, keys 1..6 and the arrow keys; dragging the title collapses the window to 16 pixels; the close item, Return, Escape or Alt+F4 close it.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/finance-window) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/finance-window)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 2 (Feature) | 3 | 10 | `Height / FinanceViewMode` |

![Finance window](../../svg/economy/finance-window.svg)

```mermaid
stateDiagram-v2
    state "Hidden" as s0
    state "Shown" as s1
    state "Collapsed while dragging" as s2
    [*] --> s0
    s0 --> s1: open
    s1 --> s1: open
    s1 --> s1: select-tab [requestedMode != mode]
    s1 --> s1: select-tab [requestedMode == mode]
    s1 --> s0: close
    s1 --> s2: title-press
    s2 --> s1: title-release [doubleClick == 0]
    s2 --> s2: title-release [doubleClick != 0]
    s2 --> s0: close
    s1 --> s1: space
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Hidden |  | initial | Height 0; the window still receives bookings and history samples. |  |
| Shown |  | normal | Height restored, info box hidden, totals refreshed, sound 13 (37 for tab 1). | [Finance actions tab](finance-actions.md) |
| Collapsed while dragging |  | normal | Height 16: only the title bar follows the mouse, clamped to the screen. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Hidden | open |  | Shown | Open on the requested tab; SetFinanceViewMode only when it differs. | `mode = requestedMode` | `SetFinanceViewMode` `ShowFinanceWindow` | [`GELDMENU.PAS:1237`](../../../../src/main/GELDMENU.PAS#L1237) |
| 1 | Shown | open |  | Shown | Reopening an open window refreshes it. | `mode = requestedMode` | `ShowFinanceWindow` | [`GELDMENU.PAS:1239`](../../../../src/main/GELDMENU.PAS#L1239) |
| 2 | Shown | select-tab | `requestedMode != mode` | Shown | Another tab: redraw and highlight the menu. | `mode = requestedMode` | `SetFinanceViewMode` `RedrawFinanceWindow` `DrawFinanceMenuSelection` | [`GELDMENU.PAS:515`](../../../../src/main/GELDMENU.PAS#L515) |
| 3 | Shown | select-tab | `requestedMode == mode` | Shown | Same tab via menu or number key: nothing happens. |  |  | [`GELDMENU.PAS:513`](../../../../src/main/GELDMENU.PAS#L513) |
| 4 | Shown | close |  | Hidden | Close: sound 14, mode button 4 deactivated, height 0. |  | `CloseFinanceWindow` | [`GELDMENU.PAS:1269`](../../../../src/main/GELDMENU.PAS#L1269) |
| 5 | Shown | title-press |  | Collapsed while dragging | Title drag starts; the window shrinks to its title. |  |  | [`GELDMENU.PAS:459`](../../../../src/main/GELDMENU.PAS#L459) |
| 6 | Collapsed while dragging | title-release | `doubleClick == 0` | Shown | Release after a single click restores the height. |  |  | [`GELDMENU.PAS:486`](../../../../src/main/GELDMENU.PAS#L486) |
| 7 | Collapsed while dragging | title-release | `doubleClick != 0` | Collapsed while dragging | Release after a double click keeps it collapsed. |  |  | [`GELDMENU.PAS:486`](../../../../src/main/GELDMENU.PAS#L486) |
| 8 | Collapsed while dragging | close |  | Hidden | Escape or another close while collapsed. |  | `CloseFinanceWindow` | [`GELDMENU.PAS:1467`](../../../../src/main/GELDMENU.PAS#L1467) |
| 9 | Shown | space |  | Shown | Space brings the main screen forward; the window stays open behind it. |  |  | [`GELDMENU.PAS:1471`](../../../../src/main/GELDMENU.PAS#L1471) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `open` | Open | The finance mode button (mode 4) or the annual rollover calls OpenFinanceView. |
| `select-tab` | Select tab | A menu item 9..14, key 1..6 or Left/Right selects requestedMode. |
| `close` | Close | Close item 15 or 5 released, Return, Escape, Alt+F4, or another mode button. |
| `title-press` | Title pressed | Mouse-down on the title drag area (item 6). |
| `title-release` | Title released | Mouse-up after a title drag. |
| `space` | Space | Brings the main screen to the front without closing. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `mode` | output | int | 0 | 0..5 | FinanceViewMode: the selected tab; 0 is the actions tab with loan, advertising and renovation buttons, 1 is the tab opened at the new year. |
| `requestedMode` | input | int | 0 | 0..5 | Tab requested by OpenFinanceView, a menu item or a key. |
| `doubleClick` | input | bool | 0 | 0..1 | FinanceTitleDoubleClick: the title press was a double click, so the window stays collapsed. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TGeldmenuform.OpenFinanceView` | Object Pascal source |  | [`GELDMENU.PAS`](../../../../src/main/GELDMENU.PAS) |
| `TGeldmenuform.ShowFinanceWindow` | Object Pascal source |  | [`GELDMENU.PAS`](../../../../src/main/GELDMENU.PAS) |
| `TGeldmenuform.CloseFinanceWindow` | Object Pascal source |  | [`GELDMENU.PAS`](../../../../src/main/GELDMENU.PAS) |
| `TGeldmenuform.SetFinanceViewMode` | Object Pascal source |  | [`GELDMENU.PAS`](../../../../src/main/GELDMENU.PAS) |
| `TGeldmenuform.FormKeyDown` | Object Pascal source |  | [`GELDMENU.PAS`](../../../../src/main/GELDMENU.PAS) |
| `TGeldmenuform.MenuImageMouseDown` | Object Pascal source |  | [`GELDMENU.PAS`](../../../../src/main/GELDMENU.PAS) |
| `TGeldmenuform.MenuImageMouseUp` | Object Pascal source |  | [`GELDMENU.PAS`](../../../../src/main/GELDMENU.PAS) |
| `TGeldmenuform.UeberschriftImageMouseDown` | Object Pascal source |  | [`GELDMENU.PAS`](../../../../src/main/GELDMENU.PAS) |
| `TGeldmenuform.UeberschriftImageMouseUp` | Object Pascal source |  | [`GELDMENU.PAS`](../../../../src/main/GELDMENU.PAS) |

## Sub-machines

- [Finance actions tab](finance-actions.md) · On tab 0 a button is pressed on mouse-down and acts on mouse-up only if the pointer is still over it: take or repay a loan step, step the renovation period forward or back, or move advertising between 0 and 7. In a LAN match (experimental) the action goes through ApplyLanFinanceAction or the guest command queue.

## Notes

- Opened from DATEN.PAS:1687 (MAIN) and SESSION.PAS:542 (ENGLISH) as mode button 4; closed from DATEN.PAS:1632 and SESSION.PAS:487 when another mode is chosen.
- Left and Right step through FinanceModeTables.PreviousMode/NextMode and always call SetFinanceViewMode, even to the same tab.
- Keys not handled here go to THauptschirm.FormKeyDown (GELDMENU.PAS:1494).
- What each tab 1..5 draws (graphs, tables) is drawing code not modelled here; the history sampling is in finance-ledger.
