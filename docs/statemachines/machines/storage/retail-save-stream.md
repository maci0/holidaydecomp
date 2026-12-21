# Retail game save stream

Generated from [`data/storage/retail-save-stream.json`](../../data/storage/retail-save-stream.json). Do not edit.

[Atlas](../../README.md) / [storage](README.md) / [Holiday Island](../app/holiday-island.md) / [Files, state and resources](storage-overview.md)

The retail reader and writer traverse a fixed sequence of subsystem records after the six-byte prefix.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/retail-save-stream) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/retail-save-stream)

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
| 0 | Ready | write |  | Prefix handled | Rewrite in byte mode and write the retail version bytes. | `writing = 1` | `Rewrite` `BlockWrite` | [`MONITOR.PAS:1331`](../../../../src/main/MONITOR.PAS#L1331) |
| 1 | Ready | read |  | Prefix handled | Open in byte mode and consume six prefix bytes. | `writing = 0` | `Reset` `BlockRead` | [`MONITOR.PAS:1244`](../../../../src/main/MONITOR.PAS#L1244) |
| 2 | Prefix handled | automatic | `writing` | First records handled | Write core, regions, economy, accounting, animation, auction, build/menu/map state, rendering and the file-menu hook. |  | `STATEIO.WriteCoreGameState` `SCHLUSS.WriteRegionState` `DATEN.WriteEconomyAndWindowStates` `DATMENU.WriteStateHook` | [`MONITOR.PAS:1336`](../../../../src/main/MONITOR.PAS#L1336) |
| 3 | Prefix handled | automatic | `!writing` | First records handled | Read the corresponding subsystem records in their write order. |  | `STATEIO.ReadCoreGameState` `SCHLUSS.ReadRegionState` `DATEN.ReadEconomyAndWindowStates` `DATMENU.ReadStateHook` | [`MONITOR.PAS:1250`](../../../../src/main/MONITOR.PAS#L1250) |
| 4 | First records handled | automatic | `writing` | Last records handled | Close and reopen at end of file before writing timed events, finance, calendar, news and remaining window and event state. |  | `Close` `Reset` `Seek` `DATEN.WriteTimedEventsState` `WriteNewsMonitorState` `SOUND.WriteSabotageAndBuildingEventState` | [`MONITOR.PAS:1352`](../../../../src/main/MONITOR.PAS#L1352) |
| 5 | First records handled | automatic | `!writing` | Last records handled | Continue reading timed events, finance, calendar, news and remaining window and event state. |  | `DATEN.ReadTimedEventsState` `ReadNewsMonitorState` `SOUND.ReadSabotageAndBuildingEventState` | [`MONITOR.PAS:1262`](../../../../src/main/MONITOR.PAS#L1262) |
| 6 | Last records handled | automatic | `writing` | Closed | Close the retail save after the final write. |  | `Close` | [`MONITOR.PAS:1395`](../../../../src/main/MONITOR.PAS#L1395) |
| 7 | Last records handled | automatic | `!writing` | Closed | Close the retail save after the final read. |  | `Close` | [`MONITOR.PAS:1300`](../../../../src/main/MONITOR.PAS#L1300) |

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
