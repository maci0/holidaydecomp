# Files, state and resources

Generated from [`data/storage/storage-overview.json`](../../data/storage/storage-overview.json). Do not edit.

[Atlas](../../README.md) / [storage](README.md) / [Holiday Island](../app/holiday-island.md)

Storage entry points cover startup selection, the in-game File dialog, binary state streams, and resource allocation.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/storage-overview) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/storage-overview)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| dispatcher | 1 (Slice overview) | 12 | 11 |  |

![Files, state and resources](../../svg/storage/storage-overview.svg)

```mermaid
stateDiagram-v2
    direction LR
    state "Storage entry points" as s0
    state "In-game File dialog" as s1
    state "Startup map picker" as s2
    state "Retail save stream" as s3
    state "News monitor" as s4
    state "Terrain export" as s5
    state "Core game stream" as s6
    state "Experimental LAN save" as s7
    state "Experimental LAN restore" as s8
    state "Game resources" as s9
    state "Saved window table" as s10
    state "Win32 data spans" as s11
    [*] --> s0
    s0 --> s1: file-menu
    s0 --> s2: startup-map-loader
    s0 --> s3: retail-save-stream
    s0 --> s4: news-monitor-playback
    s0 --> s5: terrain-export
    s0 --> s6: core-state-stream
    s0 --> s7: lan-save-replacement
    s0 --> s8: lan-save-restore
    s0 --> s9: game-resources
    s0 --> s10: window-state-restore
    s0 --> s11: win32-data-spans
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Storage entry points |  | initial | Choose the source operation to inspect. |  |
| In-game File dialog |  | normal | Open the in-game File dialog. | [In-game file menu](file-menu.md) |
| Startup map picker |  | normal | Open the picker from startup. | [Startup map loader](startup-map-loader.md) |
| Retail save stream |  | normal | Inspect the retail full-game save and load record sequence. | [Retail game save stream](retail-save-stream.md) |
| News monitor |  | normal | Inspect news history, speech timing and video playback. | [News monitor queue and playback](news-monitor-playback.md) |
| Terrain export |  | normal | Inspect the terrain export record sequence. | [Terrain map export](terrain-export.md) |
| Core game stream |  | normal | Inspect the core record traversal inside full-game persistence. | [Core game records](core-state-stream.md) |
| Experimental LAN save |  | normal | Inspect the multiplayer save replacement path. | [Experimental LAN save replacement](lan-save-replacement.md) (HD / network mod only) |
| Experimental LAN restore |  | normal | Inspect the multiplayer save restore path. | [Experimental LAN save restore](lan-save-restore.md) (HD / network mod only) |
| Game resources |  | normal | Inspect loading and releasing the English game resources. | [English game resource lifecycle](game-resources.md) |
| Saved window table |  | normal | Inspect the German window state table restore. | [Saved window table restore](window-state-restore.md) |
| Win32 data spans |  | normal | Inspect the HD Win32 data reconstruction. | [Win32 data span initialization](win32-data-spans.md) (HD / network mod only) |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Storage entry points | file-menu |  | In-game File dialog | Open the in-game File dialog. |  |  | [`DATMENU.PAS:1072`](../../../../src/main/DATMENU.PAS#L1072) |
| 1 | Storage entry points | startup-map-loader |  | Startup map picker | Open the picker from startup. |  |  | [`LADEN.PAS:272`](../../../../src/main/LADEN.PAS#L272) |
| 2 | Storage entry points | retail-save-stream |  | Retail save stream | Inspect the retail full-game save and load record sequence. |  |  | [`MONITOR.PAS:1336`](../../../../src/main/MONITOR.PAS#L1336) |
| 3 | Storage entry points | news-monitor-playback |  | News monitor | Inspect news history, speech timing and video playback. |  |  | [`MONITOR.PAS:769`](../../../../src/main/MONITOR.PAS#L769) |
| 4 | Storage entry points | terrain-export |  | Terrain export | Inspect the terrain export record sequence. |  |  | [`MONITOR.PAS:1447`](../../../../src/main/MONITOR.PAS#L1447) |
| 5 | Storage entry points | core-state-stream |  | Core game stream | Inspect the core record traversal inside full-game persistence. |  |  | [`STATEIO.PAS:179`](../../../../src/main/STATEIO.PAS#L179) |
| 6 | Storage entry points | lan-save-replacement |  | Experimental LAN save | Inspect the multiplayer save replacement path. |  |  | [`MONITOR.PAS:1415`](../../../../src/main/MONITOR.PAS#L1415) |
| 7 | Storage entry points | lan-save-restore |  | Experimental LAN restore | Inspect the multiplayer save restore path. |  |  | [`MONITOR.PAS:1231`](../../../../src/main/MONITOR.PAS#L1231) |
| 8 | Storage entry points | game-resources |  | Game resources | Inspect loading and releasing the English game resources. |  |  | [`GAMELOAD.PAS:288`](../../../../src/main/GAMELOAD.PAS#L288) |
| 9 | Storage entry points | window-state-restore |  | Saved window table | Inspect the German window state table restore. |  |  | [`DATEN.PAS:439`](../../../../src/main/DATEN.PAS#L439) |
| 10 | Storage entry points | win32-data-spans |  | Win32 data spans | Inspect the HD Win32 data reconstruction. |  |  | [`SPANDATA.PAS:50`](../../../../src/main/SPANDATA.PAS#L50) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `file-menu` | In-game File dialog | Open the in-game File dialog. |
| `startup-map-loader` | Startup map picker | Open the picker from startup. |
| `retail-save-stream` | Retail save stream | Inspect the retail full-game save and load record sequence. |
| `news-monitor-playback` | News monitor | Inspect news history, speech timing and video playback. |
| `terrain-export` | Terrain export | Inspect the terrain export record sequence. |
| `core-state-stream` | Core game stream | Inspect the core record traversal inside full-game persistence. |
| `lan-save-replacement` | Experimental LAN save | Inspect the multiplayer save replacement path. |
| `lan-save-restore` | Experimental LAN restore | Inspect the multiplayer save restore path. |
| `game-resources` | Game resources | Inspect loading and releasing the English game resources. |
| `window-state-restore` | Saved window table | Inspect the German window state table restore. |
| `win32-data-spans` | Win32 data spans | Inspect the HD Win32 data reconstruction. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TDateimenue.FormShow` | Object Pascal source |  | [`DATMENU.PAS`](../../../../src/main/DATMENU.PAS) |
| `TLadenForm.InitializeMapLoader` | Object Pascal source |  | [`LADEN.PAS`](../../../../src/main/LADEN.PAS) |
| `SaveGameToFile` | Object Pascal source |  | [`MONITOR.PAS`](../../../../src/main/MONITOR.PAS) |
| `UpdateNewsMonitorPlayback` | Object Pascal source |  | [`MONITOR.PAS`](../../../../src/main/MONITOR.PAS) |
| `SaveTerrainMapToFile` | Object Pascal source |  | [`MONITOR.PAS`](../../../../src/main/MONITOR.PAS) |
| `ReadCoreGameState` | Object Pascal source |  | [`STATEIO.PAS`](../../../../src/main/STATEIO.PAS) |
| `SaveLanGame` | Object Pascal source |  | [`MONITOR.PAS`](../../../../src/main/MONITOR.PAS) |
| `LoadSavedGame` | Object Pascal source |  | [`MONITOR.PAS`](../../../../src/main/MONITOR.PAS) |
| `LoadGameResources` | Object Pascal source |  | [`GAMELOAD.PAS`](../../../../src/main/GAMELOAD.PAS) |
| `RestoreWindowStates` | Object Pascal source |  | [`DATEN.PAS`](../../../../src/main/DATEN.PAS) |
| `CopyChunk` | Object Pascal source |  | [`SPANDATA.PAS`](../../../../src/main/SPANDATA.PAS) |

## Sub-machines

- [Core game records](core-state-stream.md) · The core snapshot traverses options, terrain and actor grids, then viewport, render and scenario fields.
- [English game resource lifecycle](game-resources.md) · The English resource unit allocates shared storage, loads content and initialization tables, then releases the session and shared resources in order.
- [Experimental LAN save replacement](lan-save-replacement.md) (HD / network mod only) · The multiplayer saver validates the destination, writes a temporary file in the same directory and replaces the destination after the write.
- [Experimental LAN save restore](lan-save-restore.md) (HD / network mod only) · The multiplayer loader checks the LAN save before reading game data, then restores the saved multiplayer turn and active finance account.
- [In-game file menu](file-menu.md) · The file menu suspends the other windows and routes save and load commands through filename focus and row selection.
- [News monitor queue and playback](news-monitor-playback.md) · New stories enter the rolling news queue. Category options determine automatic presentation, and the monitor switches from narration or a timed wait to video or closure.
- [Retail game save stream](retail-save-stream.md) · The retail reader and writer traverse a fixed sequence of subsystem records after the six-byte prefix.
- [Saved window table restore](window-state-restore.md) · The German economy-state reader restores window records in table order with reserved slots and special visibility handlers.
- [Startup map loader](startup-map-loader.md) · The startup picker scans map basenames and defers a valid selection to the background startup timer.
- [Terrain map export](terrain-export.md) · Terrain export writes a distinct map envelope around the terrain snapshot.
- [Win32 data span initialization](win32-data-spans.md) (HD / network mod only) · The Win32 initialization rebuilds selected cross-chunk data tables and checks adjacency where the original layout is still used directly.

## Notes

- The events are atlas navigation across independent source entry points. They do not require any shared runtime dispatch or execution order.
