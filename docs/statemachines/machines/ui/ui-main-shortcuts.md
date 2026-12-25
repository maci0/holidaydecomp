# Main window keyboard shortcuts

Generated from [`data/ui/ui-main-shortcuts.json`](../../data/ui/ui-main-shortcuts.json). Do not edit.

[Atlas](../../README.md) / [ui](README.md) / [Holiday Island](../app/holiday-island.md) / [Interface interaction surfaces](ui-overview.md)

Exact modifier combinations select mode buttons, pan or rotate the map, request exit or apply a hidden balance shortcut.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/ui-main-shortcuts) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/ui-main-shortcuts)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| dispatcher | 2 (Feature) | 2 | 47 |  |

![Main window keyboard shortcuts](../../svg/ui/ui-main-shortcuts.svg)

```mermaid
stateDiagram-v2
    direction LR
    state "Ready" as s0
    state "Quit requested" as s1
    [*] --> s0
    s0 --> s1: quit-key [mods == 0 && !quitBusy]
    s0 --> s1: f4 [mods == 2 && !quitBusy]
    s0 --> s0: f4 [mods == 2 && quitBusy]
    s0 --> s0: mode-0 [mods == 0]
    s0 --> s0: mode-1 [mods == 0]
    s0 --> s0: mode-2 [mods == 0]
    s0 --> s0: mode-3 [mods == 0]
    s0 --> s0: mode-4 [mods == 0]
    s0 --> s0: mode-5 [mods == 0]
    s0 --> s0: mode-6 [mods == 0]
    s0 --> s0: mode-7 [mods == 0]
    s0 --> s0: mode-8 [mods == 0]
    s0 --> s0: mode-21 [mods == 0]
    s0 --> s0: mode-22 [mods == 0]
    s0 --> s0: f1 [mods == 0]
    s0 --> s0: f2 [mods == 0 && (!english || scenario != 10)]
    s0 --> s0: f3 [mods == 0]
    s0 --> s0: f4 [mods == 0]
    s0 --> s0: f5 [mods == 0]
    s0 --> s0: f6 [mods == 0]
    s0 --> s0: f7 [mods == 0]
    s0 --> s0: f8 [mods == 0]
    s0 --> s0: f9 [mods == 0]
    s0 --> s0: f10 [mods == 0]
    s0 --> s0: f11 [mods == 0]
    s0 --> s0: f12 [mods == 0]
    s0 --> s0: f2 [mods == 0 && english && scenario == 10]
    s0 --> s0: pan-southwest [mods == 0 && !pointerShift]
    s0 --> s0: pan-southwest [mods == 1 && !pointerShift]
    s0 --> s0: pan-south [mods == 0 && !pointerShift]
    s0 --> s0: pan-south [mods == 1 && !pointerShift]
    s0 --> s0: pan-southeast [mods == 0 && !pointerShift]
    s0 --> s0: pan-southeast [mods == 1 && !pointerShift]
    s0 --> s0: pan-west [mods == 0 && !pointerShift]
    s0 --> s0: pan-west [mods == 1 && !pointerShift]
    s0 --> s0: pan-east [mods == 0 && !pointerShift]
    s0 --> s0: pan-east [mods == 1 && !pointerShift]
    s0 --> s0: pan-northwest [mods == 0 && !pointerShift]
    s0 --> s0: pan-northwest [mods == 1 && !pointerShift]
    s0 --> s0: pan-north [mods == 0 && !pointerShift]
    s0 --> s0: pan-north [mods == 1 && !pointerShift]
    s0 --> s0: pan-northeast [mods == 0 && !pointerShift]
    s0 --> s0: pan-northeast [mods == 1 && !pointerShift]
    s0 --> s0: rotate-next [mods == 0]
    s0 --> s0: rotate-previous [mods == 0]
    s0 --> s0: triple-modifier-g [mods == 3 && !lanMatch]
    s0 --> s0: triple-modifier-g [mods == 3 && lanMatch]
    s1 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Ready |  | initial | The main window is ready to dispatch a keyboard shortcut. |  |
| Quit requested |  | final | The quit form was shown through the main window shortcut. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ready | quit-key | `mods == 0 && !quitBusy` | Quit requested | Show the quit form on Escape or Q if a quit is not underway. |  |  | [`SCHIRM.PAS:1753`](../../../../src/main/SCHIRM.PAS#L1753) |
| 1 | Ready | f4 | `mods == 2 && !quitBusy` | Quit requested | Consume Alt+F4 as 255 and show the quit form when allowed. | `keyResult = 255` |  | [`SCHIRM.PAS:1811`](../../../../src/main/SCHIRM.PAS#L1811) |
| 2 | Ready | f4 | `mods == 2 && quitBusy` | Ready | Consume Alt+F4 even while the quit form is already busy. | `keyResult = 255` |  | [`SCHIRM.PAS:1809`](../../../../src/main/SCHIRM.PAS#L1809) |
| 3 | Ready | mode-0 | `mods == 0` | Ready | Dispatch the mode bar toggle for item 0. | `modeIndex = 0` | `ToggleModeButtonFromKeyboard` | [`SCHIRM.PAS:1754`](../../../../src/main/SCHIRM.PAS#L1754) |
| 4 | Ready | mode-1 | `mods == 0` | Ready | Dispatch the mode bar toggle for item 1. | `modeIndex = 1` | `ToggleModeButtonFromKeyboard` | [`SCHIRM.PAS:1756`](../../../../src/main/SCHIRM.PAS#L1756) |
| 5 | Ready | mode-2 | `mods == 0` | Ready | Dispatch the mode bar toggle for item 2. | `modeIndex = 2` | `ToggleModeButtonFromKeyboard` | [`SCHIRM.PAS:1757`](../../../../src/main/SCHIRM.PAS#L1757) |
| 6 | Ready | mode-3 | `mods == 0` | Ready | Dispatch the mode bar toggle for item 3. | `modeIndex = 3` | `ToggleModeButtonFromKeyboard` | [`SCHIRM.PAS:1758`](../../../../src/main/SCHIRM.PAS#L1758) |
| 7 | Ready | mode-4 | `mods == 0` | Ready | Dispatch the mode bar toggle for item 4. | `modeIndex = 4` | `ToggleModeButtonFromKeyboard` | [`SCHIRM.PAS:1759`](../../../../src/main/SCHIRM.PAS#L1759) |
| 8 | Ready | mode-5 | `mods == 0` | Ready | Dispatch the mode bar toggle for item 5. | `modeIndex = 5` | `ToggleModeButtonFromKeyboard` | [`SCHIRM.PAS:1760`](../../../../src/main/SCHIRM.PAS#L1760) |
| 9 | Ready | mode-6 | `mods == 0` | Ready | Dispatch the mode bar toggle for item 6. | `modeIndex = 6` | `ToggleModeButtonFromKeyboard` | [`SCHIRM.PAS:1761`](../../../../src/main/SCHIRM.PAS#L1761) |
| 10 | Ready | mode-7 | `mods == 0` | Ready | Dispatch the mode bar toggle for item 7. | `modeIndex = 7` | `ToggleModeButtonFromKeyboard` | [`SCHIRM.PAS:1762`](../../../../src/main/SCHIRM.PAS#L1762) |
| 11 | Ready | mode-8 | `mods == 0` | Ready | Dispatch the mode bar toggle for item 8. | `modeIndex = 8` | `ToggleModeButtonFromKeyboard` | [`SCHIRM.PAS:1763`](../../../../src/main/SCHIRM.PAS#L1763) |
| 12 | Ready | mode-21 | `mods == 0` | Ready | Dispatch the mode bar toggle for item 21. | `modeIndex = 21` | `ToggleModeButtonFromKeyboard` | [`SCHIRM.PAS:1764`](../../../../src/main/SCHIRM.PAS#L1764) |
| 13 | Ready | mode-22 | `mods == 0` | Ready | Dispatch the mode bar toggle for item 22. | `modeIndex = 22` | `ToggleModeButtonFromKeyboard` | [`SCHIRM.PAS:1766`](../../../../src/main/SCHIRM.PAS#L1766) |
| 14 | Ready | f1 | `mods == 0` | Ready | Dispatch the mode bar toggle for item 9. | `modeIndex = 9` | `ToggleModeButtonFromKeyboard` | [`SCHIRM.PAS:1767`](../../../../src/main/SCHIRM.PAS#L1767) |
| 15 | Ready | f2 | `mods == 0 && (!english \|\| scenario != 10)` | Ready | Dispatch the mode bar toggle for item 10. | `modeIndex = 10` | `ToggleModeButtonFromKeyboard` | [`SCHIRM.PAS:1772`](../../../../src/main/SCHIRM.PAS#L1772) |
| 16 | Ready | f3 | `mods == 0` | Ready | Dispatch the mode bar toggle for item 11. | `modeIndex = 11` | `ToggleModeButtonFromKeyboard` | [`SCHIRM.PAS:1773`](../../../../src/main/SCHIRM.PAS#L1773) |
| 17 | Ready | f4 | `mods == 0` | Ready | Dispatch the mode bar toggle for item 12. | `modeIndex = 12` | `ToggleModeButtonFromKeyboard` | [`SCHIRM.PAS:1774`](../../../../src/main/SCHIRM.PAS#L1774) |
| 18 | Ready | f5 | `mods == 0` | Ready | Dispatch the mode bar toggle for item 13. | `modeIndex = 13` | `ToggleModeButtonFromKeyboard` | [`SCHIRM.PAS:1775`](../../../../src/main/SCHIRM.PAS#L1775) |
| 19 | Ready | f6 | `mods == 0` | Ready | Dispatch the mode bar toggle for item 14. | `modeIndex = 14` | `ToggleModeButtonFromKeyboard` | [`SCHIRM.PAS:1776`](../../../../src/main/SCHIRM.PAS#L1776) |
| 20 | Ready | f7 | `mods == 0` | Ready | Dispatch the mode bar toggle for item 15. | `modeIndex = 15` | `ToggleModeButtonFromKeyboard` | [`SCHIRM.PAS:1777`](../../../../src/main/SCHIRM.PAS#L1777) |
| 21 | Ready | f8 | `mods == 0` | Ready | Dispatch the mode bar toggle for item 16. | `modeIndex = 16` | `ToggleModeButtonFromKeyboard` | [`SCHIRM.PAS:1778`](../../../../src/main/SCHIRM.PAS#L1778) |
| 22 | Ready | f9 | `mods == 0` | Ready | Dispatch the mode bar toggle for item 17. | `modeIndex = 17` | `ToggleModeButtonFromKeyboard` | [`SCHIRM.PAS:1779`](../../../../src/main/SCHIRM.PAS#L1779) |
| 23 | Ready | f10 | `mods == 0` | Ready | Dispatch the mode bar toggle for item 18. | `modeIndex = 18` | `ToggleModeButtonFromKeyboard` | [`SCHIRM.PAS:1780`](../../../../src/main/SCHIRM.PAS#L1780) |
| 24 | Ready | f11 | `mods == 0` | Ready | Dispatch the mode bar toggle for item 19. | `modeIndex = 19` | `ToggleModeButtonFromKeyboard` | [`SCHIRM.PAS:1781`](../../../../src/main/SCHIRM.PAS#L1781) |
| 25 | Ready | f12 | `mods == 0` | Ready | Dispatch the mode bar toggle for item 20. | `modeIndex = 20` | `ToggleModeButtonFromKeyboard` | [`SCHIRM.PAS:1782`](../../../../src/main/SCHIRM.PAS#L1782) |
| 26 | Ready | f2 | `mods == 0 && english && scenario == 10` | Ready | Skip menu item 10 in English scenario 10. |  |  | [`SCHIRM.PAS:1770`](../../../../src/main/SCHIRM.PAS#L1770) |
| 27 | Ready | pan-southwest | `mods == 0 && !pointerShift` | Ready | Pan southwest by 2 units per active axis and redraw the viewport outline. |  | `ScrollMapFromKeyboard(-2, 2)` | [`SCHIRM.PAS:1783`](../../../../src/main/SCHIRM.PAS#L1783) |
| 28 | Ready | pan-southwest | `mods == 1 && !pointerShift` | Ready | Pan southwest by 6 units per active axis and redraw the viewport outline. |  | `ScrollMapFromKeyboard(-6, 6)` | [`SCHIRM.PAS:1796`](../../../../src/main/SCHIRM.PAS#L1796) |
| 29 | Ready | pan-south | `mods == 0 && !pointerShift` | Ready | Pan south by 2 units per active axis and redraw the viewport outline. |  | `ScrollMapFromKeyboard(0, 2)` | [`SCHIRM.PAS:1784`](../../../../src/main/SCHIRM.PAS#L1784) |
| 30 | Ready | pan-south | `mods == 1 && !pointerShift` | Ready | Pan south by 6 units per active axis and redraw the viewport outline. |  | `ScrollMapFromKeyboard(0, 6)` | [`SCHIRM.PAS:1797`](../../../../src/main/SCHIRM.PAS#L1797) |
| 31 | Ready | pan-southeast | `mods == 0 && !pointerShift` | Ready | Pan southeast by 2 units per active axis and redraw the viewport outline. |  | `ScrollMapFromKeyboard(2, 2)` | [`SCHIRM.PAS:1785`](../../../../src/main/SCHIRM.PAS#L1785) |
| 32 | Ready | pan-southeast | `mods == 1 && !pointerShift` | Ready | Pan southeast by 6 units per active axis and redraw the viewport outline. |  | `ScrollMapFromKeyboard(6, 6)` | [`SCHIRM.PAS:1798`](../../../../src/main/SCHIRM.PAS#L1798) |
| 33 | Ready | pan-west | `mods == 0 && !pointerShift` | Ready | Pan west by 2 units per active axis and redraw the viewport outline. |  | `ScrollMapFromKeyboard(-2, 0)` | [`SCHIRM.PAS:1786`](../../../../src/main/SCHIRM.PAS#L1786) |
| 34 | Ready | pan-west | `mods == 1 && !pointerShift` | Ready | Pan west by 6 units per active axis and redraw the viewport outline. |  | `ScrollMapFromKeyboard(-6, 0)` | [`SCHIRM.PAS:1799`](../../../../src/main/SCHIRM.PAS#L1799) |
| 35 | Ready | pan-east | `mods == 0 && !pointerShift` | Ready | Pan east by 2 units per active axis and redraw the viewport outline. |  | `ScrollMapFromKeyboard(2, 0)` | [`SCHIRM.PAS:1787`](../../../../src/main/SCHIRM.PAS#L1787) |
| 36 | Ready | pan-east | `mods == 1 && !pointerShift` | Ready | Pan east by 6 units per active axis and redraw the viewport outline. |  | `ScrollMapFromKeyboard(6, 0)` | [`SCHIRM.PAS:1800`](../../../../src/main/SCHIRM.PAS#L1800) |
| 37 | Ready | pan-northwest | `mods == 0 && !pointerShift` | Ready | Pan northwest by 2 units per active axis and redraw the viewport outline. |  | `ScrollMapFromKeyboard(-2, -2)` | [`SCHIRM.PAS:1788`](../../../../src/main/SCHIRM.PAS#L1788) |
| 38 | Ready | pan-northwest | `mods == 1 && !pointerShift` | Ready | Pan northwest by 6 units per active axis and redraw the viewport outline. |  | `ScrollMapFromKeyboard(-6, -6)` | [`SCHIRM.PAS:1801`](../../../../src/main/SCHIRM.PAS#L1801) |
| 39 | Ready | pan-north | `mods == 0 && !pointerShift` | Ready | Pan north by 2 units per active axis and redraw the viewport outline. |  | `ScrollMapFromKeyboard(0, -2)` | [`SCHIRM.PAS:1789`](../../../../src/main/SCHIRM.PAS#L1789) |
| 40 | Ready | pan-north | `mods == 1 && !pointerShift` | Ready | Pan north by 6 units per active axis and redraw the viewport outline. |  | `ScrollMapFromKeyboard(0, -6)` | [`SCHIRM.PAS:1802`](../../../../src/main/SCHIRM.PAS#L1802) |
| 41 | Ready | pan-northeast | `mods == 0 && !pointerShift` | Ready | Pan northeast by 2 units per active axis and redraw the viewport outline. |  | `ScrollMapFromKeyboard(2, -2)` | [`SCHIRM.PAS:1790`](../../../../src/main/SCHIRM.PAS#L1790) |
| 42 | Ready | pan-northeast | `mods == 1 && !pointerShift` | Ready | Pan northeast by 6 units per active axis and redraw the viewport outline. |  | `ScrollMapFromKeyboard(6, -6)` | [`SCHIRM.PAS:1803`](../../../../src/main/SCHIRM.PAS#L1803) |
| 43 | Ready | rotate-next | `mods == 0` | Ready | Apply the next map-facing table entry and refresh the compass. |  | `RotateMapAndRefreshCompass` | [`SCHIRM.PAS:1791`](../../../../src/main/SCHIRM.PAS#L1791) |
| 44 | Ready | rotate-previous | `mods == 0` | Ready | Apply the previous map-facing table entry and refresh the compass. |  | `RotateMapAndRefreshCompass` | [`SCHIRM.PAS:1792`](../../../../src/main/SCHIRM.PAS#L1792) |
| 45 | Ready | triple-modifier-g | `mods == 3 && !lanMatch` | Ready | Credit actor 1 by one billion and mark the scenario flag. | `balanceChange += 1000000000`<br>`scenarioFlag = 1` | `WORLDOBJ.AdjustActorBalance(1000000000, 1)` | [`SCHIRM.PAS:1821`](../../../../src/main/SCHIRM.PAS#L1821) |
| 46 | Ready | triple-modifier-g | `mods == 3 && lanMatch` | Ready | The experimental LAN-match branch exits before changing the balance. |  |  | [`SCHIRM.PAS:1819`](../../../../src/main/SCHIRM.PAS#L1819) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `quit-key` | Quit key | Show the quit form on Escape or Q if a quit is not underway. |
| `f4` | F4 | Press F4 with the selected modifier group. |
| `mode-0` | Mode 0 | Press 1 or D on the main window. |
| `mode-1` | Mode 1 | Press 2, Pause or P on the main window. |
| `mode-2` | Mode 2 | Press 3 or O on the main window. |
| `mode-3` | Mode 3 | Press 4 or N on the main window. |
| `mode-4` | Mode 4 | Press 5 or G on the main window. |
| `mode-5` | Mode 5 | Press 6, U or key code 186 on the main window. |
| `mode-6` | Mode 6 | Press 7 or H on the main window. |
| `mode-7` | Mode 7 | Press 8 or S on the main window. |
| `mode-8` | Mode 8 | Press 9 or A on the main window. |
| `mode-21` | Mode 21 | Press 0 or Y on the main window. |
| `mode-22` | Mode 22 | Press I or key code 219 on the main window. |
| `f1` | F1 | Press F1 on the main window. |
| `f2` | F2 | Press F2 on the main window. |
| `f3` | F3 | Press F3 on the main window. |
| `f5` | F5 | Press F5 on the main window. |
| `f6` | F6 | Press F6 on the main window. |
| `f7` | F7 | Press F7 on the main window. |
| `f8` | F8 | Press F8 on the main window. |
| `f9` | F9 | Press F9 on the main window. |
| `f10` | F10 | Press F10 on the main window. |
| `f11` | F11 | Press F11 on the main window. |
| `f12` | F12 | Press F12 on the main window. |
| `pan-southwest` | Pan southwest | Press the southwest cursor movement key or its numpad equivalent. |
| `pan-south` | Pan south | Press the south cursor movement key or its numpad equivalent. |
| `pan-southeast` | Pan southeast | Press the southeast cursor movement key or its numpad equivalent. |
| `pan-west` | Pan west | Press the west cursor movement key or its numpad equivalent. |
| `pan-east` | Pan east | Press the east cursor movement key or its numpad equivalent. |
| `pan-northwest` | Pan northwest | Press the northwest cursor movement key or its numpad equivalent. |
| `pan-north` | Pan north | Press the north cursor movement key or its numpad equivalent. |
| `pan-northeast` | Pan northeast | Press the northeast cursor movement key or its numpad equivalent. |
| `rotate-next` | Rotate next | Press Insert or numpad zero to advance map orientation. |
| `rotate-previous` | Rotate previous | Press Delete or the decimal key to reverse map orientation. |
| `triple-modifier-g` | Triple modifier g | Press G with the Shift, Alt and Ctrl keys held together. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `mods` | input | int | 0 | 0 = None or Shift, 1 = Ctrl, 2 = Alt, 3 = Shift + Alt + Ctrl, 4 = Other | Decoded exact modifier group used by the shortcut handler. |
| `pointerShift` | input | bool | 0 | 0..1 | HasPointerShiftState is set, suppressing keyboard scrolling. |
| `quitBusy` | input | bool | 0 | 0..1 | QuitInProgress already blocks a duplicate quit request. |
| `english` | input | bool | 0 | 0..1 | Select the English retail conditional branches. |
| `scenario` | input | int | 0 |  | Scenario index tested by the English F2 branch. |
| `lanMatch` | input | bool | 0 | 0..1 | Select the LAN-match path of the experimental MULTIPLAYER build. |
| `modeIndex` | output | int | 0 | 0..22 | MainMenuItemIndex assigned before dispatching the mode toggle. |
| `keyResult` | output | int | 0 | 0..255 | Modified key result. Alt+F4 writes the sentinel 255. |
| `balanceChange` | output | int | 0 |  | Cumulative balance credited by the triple-modifier G shortcut. |
| `scenarioFlag` | output | bool | 0 | 0..1 | ScenarioStateFlags[1] set by the hidden balance shortcut. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `THauptschirm.FormKeyDown` | Object Pascal source |  | [`SCHIRM.PAS`](../../../../src/main/SCHIRM.PAS) |

## Notes

- Key events group aliases; numpad direction keys share the directional pan events. DATEN.FacingRotationTables controls next and previous orientation.
- The experimental MULTIPLAYER branch blocks the balance shortcut in LAN matches. The non-English build also exposes two timer-interval adjustments under the triple modifier combination.
- HD builds show or hide the performance display on Ctrl+F8.
