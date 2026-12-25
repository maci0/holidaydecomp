# Startup map loader

Generated from [`data/storage/startup-map-loader.json`](../../data/storage/startup-map-loader.json). Do not edit.

[Atlas](../../README.md) / [storage](README.md) / [Holiday Island](../app/holiday-island.md) / [Files, state and resources](storage-overview.md)

The startup picker scans map basenames and defers a valid selection to the background startup timer.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/startup-map-loader) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/startup-map-loader)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 2 (Feature) | 3 | 4 |  |

![Startup map loader](../../svg/storage/startup-map-loader.svg)

```mermaid
stateDiagram-v2
    state "Closed" as s0
    state "Choosing a map" as s1
    state "Load queued" as s2
    [*] --> s0
    s0 --> s1: open
    s1 --> s2: accept [validSelection]
    s1 --> s1: accept [!validSelection]
    s1 --> s0: cancel
    s2 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Closed |  | initial | The startup picker has no live form in this interaction. |  |
| Choosing a map |  | normal | The picker lists the scan results and accepts a row selection. |  |
| Load queued |  | final | The picker has closed and the background timer owns the load request. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Closed | open |  | Choosing a map | Reset the cache flag, scan the map directory and show the picker. |  | `PopulateMapLoaderList` `ScanMapFiles` | [`LADEN.PAS:282`](../../../../src/main/LADEN.PAS#L282) |
| 1 | Choosing a map | accept | `validSelection` | Load queued | Append the map extension, hide the start form and close the picker after enabling a one-millisecond timer. | `timerTag = 1000`<br>`loadMap = 1`<br>`scenarioMode = 0` | `QueueSelectedMapLoad` `CloseMapLoader` | [`LADEN.PAS:249`](../../../../src/main/LADEN.PAS#L249) |
| 2 | Choosing a map | accept | `!validSelection` | Choosing a map | Ignore load activation while the selection is invalid. |  |  | [`LADEN.PAS:139`](../../../../src/main/LADEN.PAS#L139) |
| 3 | Choosing a map | cancel |  | Closed | Re-enable the start form and free the picker through its close callback. |  | `CloseMapLoader` `TLadenForm.FormClose` | [`LADEN.PAS:132`](../../../../src/main/LADEN.PAS#L132) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `open` | Open picker | Initialize and show the startup map loader. |
| `accept` | Activate selection | Activate a list row or press the load button. |
| `cancel` | Cancel | Activate the picker cancel button. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `validSelection` | input | bool | 0 |  | The bitmap list currently reports a valid selected row. |
| `timerTag` | output | int | 0 | 0..1000 | The tag written to the background startup timer. |
| `loadMap` | output | bool | 0 |  | The startup mode requests loading an existing map. |
| `scenarioMode` | output | bool | 0 |  | The startup mode requests scenario handling. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TLadenForm.InitializeMapLoader` | Object Pascal source |  | [`LADEN.PAS`](../../../../src/main/LADEN.PAS) |
| `TLadenForm.PopulateMapLoaderList` | Object Pascal source |  | [`LADEN.PAS`](../../../../src/main/LADEN.PAS) |
| `ScanMapFiles` | Object Pascal source |  | [`LADEN.PAS`](../../../../src/main/LADEN.PAS) |
| `TLoaderMapList.Activate` | Object Pascal source |  | [`LADEN.PAS`](../../../../src/main/LADEN.PAS) |
| `TLoaderLoadButton.Activate` | Object Pascal source |  | [`LADEN.PAS`](../../../../src/main/LADEN.PAS) |
| `TLoaderCancelButton.Activate` | Object Pascal source |  | [`LADEN.PAS`](../../../../src/main/LADEN.PAS) |
| `TLadenForm.QueueSelectedMapLoad` | Object Pascal source |  | [`LADEN.PAS`](../../../../src/main/LADEN.PAS) |
| `TLadenForm.CloseMapLoader` | Object Pascal source |  | [`LADEN.PAS`](../../../../src/main/LADEN.PAS) |
| `TLadenForm.FormClose` | Object Pascal source |  | [`LADEN.PAS`](../../../../src/main/LADEN.PAS) |
