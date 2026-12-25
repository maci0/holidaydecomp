# In-game file menu

Generated from [`data/storage/file-menu.json`](../../data/storage/file-menu.json). Do not edit.

[Atlas](../../README.md) / [storage](README.md) / [Holiday Island](../app/holiday-island.md) / [Files, state and resources](storage-overview.md)

The file menu suspends the other windows and routes save and load commands through filename focus and row selection.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/file-menu) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/file-menu)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 2 (Feature) | 2 | 10 |  |

![In-game file menu](../../svg/storage/file-menu.svg)

```mermaid
stateDiagram-v2
    state "Hidden" as s0
    state "Visible" as s1
    [*] --> s0
    s0 --> s1: show
    s1 --> s0: hide
    s1 --> s1: save [!focused]
    s1 --> s1: save [focused && validName]
    s1 --> s1: save [focused && !validName]
    s1 --> s1: load [validRow]
    s1 --> s1: load [!validRow]
    s1 --> s1: delete [english && validRow && !confirmDelete]
    s1 --> s1: delete [english && validRow && confirmDelete]
    s1 --> s1: delete [english && !validRow]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Hidden |  | initial | The in-game file menu controls are closed. |  |
| Visible |  | normal | The file menu is open while other game windows are disabled. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Hidden | show |  | Visible | Pause animation, disable other windows, initialize the controls and rebuild the file list. |  | `SCHIRM.PauseMainAnimationTimer` `DATEN.SaveAndDisableOtherWindows` `PopulateFileMenuMapList` | [`DATMENU.PAS:1093`](../../../../src/main/DATMENU.PAS#L1093) |
| 1 | Visible | hide |  | Hidden | Destroy the list, free the background and restore enabled states. |  | `DATEN.RestoreWindowEnabledStates` | [`DATMENU.PAS:1154`](../../../../src/main/DATMENU.PAS#L1154) |
| 2 | Visible | save | `!focused` | Visible | Focus and redraw the filename field on the first save activation. | `focused = 1` |  | [`DATMENU.PAS:901`](../../../../src/main/DATMENU.PAS#L901) |
| 3 | Visible | save | `focused && validName` | Visible | Save the named map file, invalidate the cache and redraw the rebuilt list. |  | `MONITOR.SaveGameToFile` `PopulateFileMenuMapList` | [`DATMENU.PAS:881`](../../../../src/main/DATMENU.PAS#L881) |
| 4 | Visible | save | `focused && !validName` | Visible | Display an invalid filename error and refresh the image. |  | `MessageDlg` | [`DATMENU.PAS:888`](../../../../src/main/DATMENU.PAS#L888) |
| 5 | Visible | load | `validRow` | Visible | Load the selected save, refresh the game windows and bring the file menu to the front. |  | `DATEN.RestoreMainMapScrollbarBackgrounds` `MONITOR.LoadSavedGame` `DATEN.RefreshGameWindowState` | [`DATMENU.PAS:915`](../../../../src/main/DATMENU.PAS#L915) |
| 6 | Visible | load | `!validRow` | Visible | Leave the menu in place when there is no valid selected row. |  |  | [`DATMENU.PAS:911`](../../../../src/main/DATMENU.PAS#L911) |
| 7 | Visible | delete | `english && validRow && !confirmDelete` | Visible | Dismiss the confirmation without deleting the map file. |  | `MessageDlg` | [`DATMENU.PAS:939`](../../../../src/main/DATMENU.PAS#L939) |
| 8 | Visible | delete | `english && validRow && confirmDelete` | Visible | Attempt deletion, refresh the list and clear the filename field. |  | `DeleteFile` `PopulateFileMenuMapList` | [`DATMENU.PAS:942`](../../../../src/main/DATMENU.PAS#L942) |
| 9 | Visible | delete | `english && !validRow` | Visible | Skip the deletion prompt when there is no valid selected row. |  |  | [`DATMENU.PAS:932`](../../../../src/main/DATMENU.PAS#L932) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `show` | Show | The file menu form receives its show callback. |
| `hide` | Hide | The file menu form receives its hide callback. |
| `save` | Save | The save command reaches the filename activation handler. |
| `load` | Load | The load command reaches the selected row handler. |
| `delete` | Delete | The English file menu invokes the delete handler. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `focused` | input | bool | 0 |  | The filename entry control currently owns focus. |
| `validName` | input | bool | 0 |  | The basename has one to eight characters, starts with an ASCII letter, and uses letters, digits or underscores after it. |
| `validRow` | input | bool | 0 |  | The selected row is between one and the list row count. |
| `english` | input | bool | 0 |  | The English build compiles the confirmed delete handler. |
| `confirmDelete` | input | bool | 0 |  | The user accepted the file deletion confirmation dialog. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TDateimenue.FormShow` | Object Pascal source |  | [`DATMENU.PAS`](../../../../src/main/DATMENU.PAS) |
| `TDateimenue.FormHide` | Object Pascal source |  | [`DATMENU.PAS`](../../../../src/main/DATMENU.PAS) |
| `TDateimenue.ActivateFileMenuSave` | Object Pascal source |  | [`DATMENU.PAS`](../../../../src/main/DATMENU.PAS) |
| `IsValidSaveFileBaseName` | Object Pascal source |  | [`DATMENU.PAS`](../../../../src/main/DATMENU.PAS) |
| `TDateimenue.LoadSelectedFileMenuGame` | Object Pascal source |  | [`DATMENU.PAS`](../../../../src/main/DATMENU.PAS) |
| `TDateimenue.DeleteSelectedMapFile` | Object Pascal source |  | [`DATMENU.PAS`](../../../../src/main/DATMENU.PAS) |

## Notes

- Focus is sampled from the filename control for each activation, including direct focus changes. The German retail build omits the English delete handler. The empty persistence hooks consume no bytes.
