# Retail game save stream

Generated from [`data/storage/retail-save-stream.json`](../../data/storage/retail-save-stream.json). Do not edit.

[Atlas](../../README.md) / [storage](README.md) / [Holiday Island](../app/holiday-island.md) / [Files, state and resources](storage-overview.md)

The retail reader and writer traverse a fixed sequence of subsystem records after the six-byte prefix.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/retail-save-stream) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/retail-save-stream)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| protocol | 2 (Feature) | 5 | 8 |  |

![Retail game save stream](../../svg/storage/retail-save-stream.svg)

```mermaid
stateDiagram-v2
    state "Ready" as s0
    state "Prefix handled" as s1
    state "First records handled" as s2
    state "Last records handled" as s3
    state "Closed" as s4
    [*] --> s0
    s0 --> s1: write
    s0 --> s1: read
    s1 --> s2: [writing]
    s1 --> s2: [!writing]
    s2 --> s3: [writing]
    s2 --> s3: [!writing]
    s3 --> s4: [writing]
    s3 --> s4: [!writing]
    s4 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Ready |  | initial | No retail save stream has been opened. |  |
| Prefix handled |  | normal | The six-byte retail prefix has been read or written. |  |
| First records handled |  | normal | Core, region, economy and the remaining records through DATMENU are processed. |  |
| Last records handled |  | normal | Timed events through sabotage and building event state have been processed. |  |
| Closed |  | final | The routine closes the file and re-enables I/O checking. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ready | write |  | Prefix handled | Rewrite in byte mode and write the retail version bytes. | `writing = 1` | `Rewrite` `BlockWrite` | [`MONITOR.PAS:1506`](../../../../src/main/MONITOR.PAS#L1506) |
| 1 | Ready | read |  | Prefix handled | Open in byte mode and consume six prefix bytes. | `writing = 0` | `Reset` `BlockRead` | [`MONITOR.PAS:1403`](../../../../src/main/MONITOR.PAS#L1403) |
| 2 | Prefix handled | automatic | `writing` | First records handled | Write core, regions, economy, accounting, animation, auction, build/menu/map state, rendering and the file-menu hook. |  | `STATEIO.WriteCoreGameState` `SCHLUSS.WriteRegionState` `SESSION.WriteEconomyAndWindowStates` `DATMENU.WriteFileMenuStateHook` | [`MONITOR.PAS:1510`](../../../../src/main/MONITOR.PAS#L1510) |
| 3 | Prefix handled | automatic | `!writing` | First records handled | Read the corresponding subsystem records in their write order. |  | `STATEIO.ReadCoreGameState` `SCHLUSS.ReadRegionState` `SESSION.ReadEconomyAndWindowStates` `DATMENU.ReadFileMenuStateHook` | [`MONITOR.PAS:1411`](../../../../src/main/MONITOR.PAS#L1411) |
| 4 | First records handled | automatic | `writing` | Last records handled | Close and reopen at end of file before writing timed events, finance, calendar, news and remaining window and event state. |  | `Close` `Reset` `Seek` `TIMEEVNT.WriteTimedEventsState` `WriteNewsMonitorState` `SOUND.WriteSabotageAndBuildingEventState` | [`MONITOR.PAS:1525`](../../../../src/main/MONITOR.PAS#L1525) |
| 5 | First records handled | automatic | `!writing` | Last records handled | Continue reading timed events, finance, calendar, news and remaining window and event state. |  | `TIMEEVNT.ReadTimedEventsState` `ReadNewsMonitorState` `SOUND.ReadSabotageAndBuildingEventState` | [`MONITOR.PAS:1423`](../../../../src/main/MONITOR.PAS#L1423) |
| 6 | Last records handled | automatic | `writing` | Closed | Close the retail save after the final write. |  | `Close` | [`MONITOR.PAS:1567`](../../../../src/main/MONITOR.PAS#L1567) |
| 7 | Last records handled | automatic | `!writing` | Closed | Close the retail save after the final read. |  | `Close` | [`MONITOR.PAS:1474`](../../../../src/main/MONITOR.PAS#L1474) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `write` | Save game | Open a retail file for writing a full game snapshot. |
| `read` | Load game | Open a retail file and consume its full game snapshot. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `writing` | internal | bool | 0 |  | The current stream direction is writing game state. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `SaveGameToFile` | Object Pascal source |  | [`MONITOR.PAS`](../../../../src/main/MONITOR.PAS) |
| `LoadSavedGame` | Object Pascal source |  | [`MONITOR.PAS`](../../../../src/main/MONITOR.PAS) |

## Notes

- Retail I/O checking is disabled. The reader consumes the six-byte prefix without comparing it in this routine. Calls group consecutive records and leave detailed layouts to their source owners.
