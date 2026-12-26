# Experimental LAN save restore

Generated from [`data/storage/lan-save-restore.json`](../../data/storage/lan-save-restore.json). Do not edit.

[Atlas](../../README.md) / [storage](README.md) / [Holiday Island](../app/holiday-island.md) / [Files, state and resources](storage-overview.md)

The multiplayer loader checks the LAN save before reading game data, then restores the saved multiplayer turn and active finance account.

**Plus only.**

[Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/lan-save-restore)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| protocol | 2 (Feature) | 7 | 8 |  |

![Experimental LAN save restore](../../svg/storage/lan-save-restore.svg)

```mermaid
stateDiagram-v2
    state "Ready" as s0
    state "Opened read-only" as s1
    state "Validated" as s2
    state "Snapshot restored" as s3
    state "Turn restored" as s4
    state "Open failed" as s5
    state "Read failed" as s6
    [*] --> s0
    s0 --> s1: open [canOpen]
    s0 --> s5: open [!canOpen]
    s1 --> s2: validate [acceptedTag]
    s1 --> s6: validate [!acceptedTag]
    s2 --> s3: read [coreRead]
    s2 --> s6: read [!coreRead]
    s3 --> s4: turn [turnRead]
    s3 --> s6: turn [!turnRead]
    s4 --> [*]
    s5 --> [*]
    s6 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Ready |  | initial | The caller requested a LAN restore, with no opened stream yet. |  |
| Opened read-only |  | normal | The save is open in byte mode with sharing that denies writes. |  |
| Validated |  | normal | The LAN header was checked and its tag was consumed. |  |
| Snapshot restored |  | normal | Core and subsystem records have been read and checked for I/O errors. |  |
| Turn restored |  | final | The finance accounts and saved turn are applied and the file is closed. |  |
| Open failed |  | final | Opening the LAN stream raised an I/O error. |  |
| Read failed |  | final | An open stream was closed before propagating the load exception. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ready | open | `canOpen` | Opened read-only | Open the save and restore the caller’s original FileMode afterward. |  | `OpenSaveRead` | [`MONITOR.PAS:1300`](../../../../src/main/MONITOR.PAS#L1300) |
| 1 | Ready | open | `!canOpen` | Open failed | Propagate the failed open after restoring FileMode. |  | `OpenSaveRead` | [`MONITOR.PAS:1198`](../../../../src/main/MONITOR.PAS#L1198) |
| 2 | Opened read-only | validate | `acceptedTag` | Validated | Validate the LAN save and consume its LAN tag. |  | `LANSTATE.CheckLanSave` `BlockRead` | [`MONITOR.PAS:1302`](../../../../src/main/MONITOR.PAS#L1302) |
| 3 | Opened read-only | validate | `!acceptedTag` | Read failed | Close the LAN save and re-raise a validation or tag-read exception. |  | `CloseFile` | [`MONITOR.PAS:1306`](../../../../src/main/MONITOR.PAS#L1306) |
| 4 | Validated | read | `coreRead` | Snapshot restored | Read the game’s core and subsystem state before reading the LAN extension. |  | `STATEIO.ReadCoreGameState` `SCHLUSS.ReadRegionState` `SOUND.ReadSabotageAndBuildingEventState` | [`MONITOR.PAS:1331`](../../../../src/main/MONITOR.PAS#L1331) |
| 5 | Validated | read | `!coreRead` | Read failed | Raise an I/O error for the snapshot and close through the LAN finally block. |  | `IOResult` `CloseFile` | [`MONITOR.PAS:1361`](../../../../src/main/MONITOR.PAS#L1361) |
| 6 | Snapshot restored | turn | `turnRead` | Turn restored | Read the finance accounts and turn, select the active finance company and close. | `waitingForGuest = company == 2 && inProgress` | `GELDMENU.ReadLanFinanceAccounts` `BlockRead` `GELDMENU.SelectLanFinanceCompany` `CloseFile` | [`MONITOR.PAS:1362`](../../../../src/main/MONITOR.PAS#L1362) |
| 7 | Snapshot restored | turn | `!turnRead` | Read failed | Close through the LAN finally block when trailer processing raises. |  | `CloseFile` | [`MONITOR.PAS:1390`](../../../../src/main/MONITOR.PAS#L1390) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `open` | Open file | Attempt to open the experimental LAN file in byte mode. |
| `validate` | Validate save | Check the save format and read its leading tag. |
| `read` | Read snapshot | Restore game-wide records and ask Pascal for the resulting I/O status. |
| `turn` | Apply turn | Read the multiplayer extension and apply the saved turn. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `canOpen` | input | bool | 1 |  | The read-only open operation succeeded. |
| `acceptedTag` | input | bool | 1 |  | The LAN validation and subsequent tag read both succeeded. |
| `coreRead` | input | bool | 1 |  | The game-state sequence completed with zero IOResult. |
| `turnRead` | input | bool | 1 |  | The multiplayer trailer was read and finance selection completed. |
| `inProgress` | input | bool | 1 |  | The saved multiplayer outcome equals LanInProgress. |
| `company` | input | int | 2 | 0..255 | The company identifier read from the saved multiplayer turn. |
| `waitingForGuest` | output | bool | 0 |  | The restored turn belongs to company two in an ongoing LAN match. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `OpenSaveRead` | Object Pascal source |  | [`MONITOR.PAS`](../../../../src/main/MONITOR.PAS) |
| `LoadSavedGame` | Object Pascal source |  | [`MONITOR.PAS`](../../../../src/main/MONITOR.PAS) |

## Notes

- This is conditional PLUS source for ForLan = True. Filename validation for probes belongs to IsLanSave. Restoring a LAN save also repopulates LanNames[1..2] from LanPlayerName or saved TileOwnerDisplayNames and resets the achievement watcher baseline. A later read error can occur after game globals have already changed. The model groups exceptions at their I/O boundaries.
