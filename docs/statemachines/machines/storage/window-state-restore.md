# Saved window table restore

Generated from [`data/storage/window-state-restore.json`](../../data/storage/window-state-restore.json). Do not edit.

[Atlas](../../README.md) / [storage](README.md) / [Holiday Island](../app/holiday-island.md) / [Files, state and resources](storage-overview.md)

The German economy-state reader restores window records in table order with reserved slots and special visibility handlers.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/window-state-restore) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/window-state-restore)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| protocol | 2 (Feature) | 5 | 9 |  |

![Saved window table restore](../../svg/storage/window-state-restore.svg)

```mermaid
stateDiagram-v2
    state "Ready" as s0
    state "Window slot" as s1
    state "Visibility byte" as s2
    state "Enabled byte" as s3
    state "Table complete" as s4
    [*] --> s0
    s0 --> s1: restore
    s1 --> s4: [windowIndex == 17]
    s1 --> s1: slot [windowIndex == 2]
    s1 --> s2: slot [windowIndex ＜ 17 && windowIndex != 2]
    s2 --> s3: [windowIndex != 9 && windowIndex != 10 && window…]
    s2 --> s3: [windowIndex == 15 && currentlyVisible]
    s2 --> s3: [windowIndex == 9 && currentlyVisible]
    s2 --> s3: [windowIndex == 10 || windowIndex == 11 || ((win…]
    s3 --> s1
    s4 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Ready |  | initial | The file pointer precedes the economy and window block. |  |
| Window slot |  | normal | The reader is deciding whether the next table slot has a file record. |  |
| Visibility byte |  | normal | Geometry was consumed for this slot and the visibility byte is evaluated. |  |
| Enabled byte |  | normal | The reader consumes the slot’s final enabled byte. |  |
| Table complete |  | final | All table slots have been visited. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ready | restore |  | Window slot | After reading economy values and the enabled snapshot, enter the window table reader. | `windowIndex = 0`<br>`bytesRead = 0` | `RestoreWindowStates` | [`DATEN.PAS:562`](../../../../src/main/DATEN.PAS#L562) |
| 1 | Window slot | automatic | `windowIndex == 17` | Table complete | Finish after visiting index sixteen. |  |  | [`DATEN.PAS:456`](../../../../src/main/DATEN.PAS#L456) |
| 2 | Window slot | slot | `windowIndex == 2` | Window slot | Skip slot two without consuming a file record. | `windowIndex += 1` |  | [`DATEN.PAS:457`](../../../../src/main/DATEN.PAS#L457) |
| 3 | Window slot | slot | `windowIndex < 17 && windowIndex != 2` | Visibility byte | Consume four two-byte geometry fields and the visibility byte, with display bounds applied where enabled. | `bytesRead += 9` | `BlockRead` | [`DATEN.PAS:460`](../../../../src/main/DATEN.PAS#L460) |
| 4 | Visibility byte | automatic | `windowIndex != 9 && windowIndex != 10 && windowIndex != 11 && windowIndex != 15 && savedVisible` | Enabled byte | Show an ordinary saved-visible window. |  | `Show` | [`DATEN.PAS:477`](../../../../src/main/DATEN.PAS#L477) |
| 5 | Visibility byte | automatic | `windowIndex == 15 && currentlyVisible` | Enabled byte | Hide the already visible menu and release its resources for slot fifteen. |  | `UBERMENU.HideMenu` `UBERMENU.ReleaseMenuResources` | [`DATEN.PAS:482`](../../../../src/main/DATEN.PAS#L482) |
| 6 | Visibility byte | automatic | `windowIndex == 9 && currentlyVisible` | Enabled byte | Close the already visible news monitor for slot nine. |  | `MONITOR.CloseNewsMonitor` | [`DATEN.PAS:487`](../../../../src/main/DATEN.PAS#L487) |
| 7 | Visibility byte | automatic | `windowIndex == 10 \|\| windowIndex == 11 \|\| ((windowIndex == 9 \|\| windowIndex == 15) && !currentlyVisible) \|\| (windowIndex != 9 && windowIndex != 10 && windowIndex != 11 && windowIndex != 15 && !savedVisible)` | Enabled byte | Leave visibility handling unchanged for reserved slots, ordinary invisible records and closed special windows. |  |  | [`DATEN.PAS:474`](../../../../src/main/DATEN.PAS#L474) |
| 8 | Enabled byte | automatic |  | Window slot | Consume the enabled byte and apply it except for slots ten and eleven. | `bytesRead += 1`<br>`windowIndex += 1` | `BlockRead` | [`DATEN.PAS:488`](../../../../src/main/DATEN.PAS#L488) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `restore` | Restore table | Read the economy block and begin restoring the window table. |
| `slot` | Read slot | Advance through one slot of the saved window table. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `windowIndex` | internal | int | 0 | 0..17 | The window-table slot indexed by RestoreWindowStates. |
| `bytesRead` | output | int | 0 | 0..160 | The number of window record bytes read after the economy block. |
| `savedVisible` | input | bool | 0 |  | Whether the current slot’s saved visibility byte is nonzero. |
| `currentlyVisible` | input | bool | 0 |  | Whether the form for the current slot is already visible. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `ReadEconomyAndWindowStates` | Object Pascal source |  | [`DATEN.PAS`](../../../../src/main/DATEN.PAS) |
| `RestoreWindowStates` | Object Pascal source |  | [`DATEN.PAS`](../../../../src/main/DATEN.PAS) |
| `WriteWindowStates` | Object Pascal source |  | [`DATEN.PAS`](../../../../src/main/DATEN.PAS) |

## Notes

- The English build uses SESSION for the economy block. Window geometry assignment also follows WindowGeometryRestoreExclusions. The simulator models record traversal and flag dispatch. Geometry and actual VCL state live outside it.
