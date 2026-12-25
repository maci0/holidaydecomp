# Experimental LAN save replacement

Generated from [`data/storage/lan-save-replacement.json`](../../data/storage/lan-save-replacement.json). Do not edit.

[Atlas](../../README.md) / [storage](README.md) / [Holiday Island](../app/holiday-island.md) / [Files, state and resources](storage-overview.md)

The multiplayer saver validates the destination, writes a temporary file in the same directory and replaces the destination after the write.

**HD / network mod only.**

[HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/lan-save-replacement)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| protocol | 2 (Feature) | 6 | 9 |  |

![Experimental LAN save replacement](../../svg/storage/lan-save-replacement.svg)

```mermaid
stateDiagram-v2
    state "Awaiting save" as s0
    state "Name accepted" as s1
    state "Temporary file created" as s2
    state "Save written" as s3
    state "Destination replaced" as s4
    state "Save failed" as s5
    [*] --> s0
    s0 --> s5: save [!validName]
    s0 --> s1: save [validName]
    s1 --> s2: create [tempCreated]
    s1 --> s5: create [!tempCreated]
    s2 --> s5: write [!tempFits]
    s2 --> s5: write [tempFits && !writeSucceeded]
    s2 --> s3: write [tempFits && writeSucceeded]
    s3 --> s5: move [!moveSucceeded]
    s3 --> s4: move [moveSucceeded]
    s4 --> [*]
    s5 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Awaiting save |  | initial | The requested LAN destination has not been validated. |  |
| Name accepted |  | normal | The expanded destination fits the length limit and has a LAN extension. |  |
| Temporary file created |  | normal | The temporary path exists in the destination directory. |  |
| Save written |  | normal | The temporary file now holds the complete LAN game snapshot. |  |
| Destination replaced |  | final | The move replaced the destination and temporary cleanup ran. |  |
| Save failed |  | final | A validation or file operation failed and the routine raises. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Awaiting save | save | `!validName` | Save failed | Reject a non-LAN extension or an overlong expanded destination path. |  | `CheckSaveName` | [`MONITOR.PAS:1214`](../../../../src/main/MONITOR.PAS#L1214) |
| 1 | Awaiting save | save | `validName` | Name accepted | Validate the destination and derive its parent directory. |  | `CheckSaveName` `ExpandFileName` `ExtractFilePath` | [`MONITOR.PAS:1523`](../../../../src/main/MONITOR.PAS#L1523) |
| 2 | Name accepted | create | `tempCreated` | Temporary file created | Create the temporary file in the destination directory. |  | `GetTempFileName` | [`MONITOR.PAS:1526`](../../../../src/main/MONITOR.PAS#L1526) |
| 3 | Name accepted | create | `!tempCreated` | Save failed | Raise the operating system error if temporary file creation fails. |  | `RaiseLastOSError` | [`MONITOR.PAS:1526`](../../../../src/main/MONITOR.PAS#L1526) |
| 4 | Temporary file created | write | `!tempFits` | Save failed | Reject the overlong temporary name and run cleanup. |  | `WinProcs.DeleteFile` | [`MONITOR.PAS:1528`](../../../../src/main/MONITOR.PAS#L1528) |
| 5 | Temporary file created | write | `tempFits && !writeSucceeded` | Save failed | Propagate the write exception and run temporary cleanup. |  | `WriteGameSave` `WinProcs.DeleteFile` | [`MONITOR.PAS:1529`](../../../../src/main/MONITOR.PAS#L1529) |
| 6 | Temporary file created | write | `tempFits && writeSucceeded` | Save written | Write the snapshot with LAN tag, finance accounts, company turn and outcome, and finalize the LAN save. |  | `WriteGameSave` `GELDMENU.WriteLanFinanceAccounts` `LANSTATE.FinishLanSave` | [`MONITOR.PAS:1529`](../../../../src/main/MONITOR.PAS#L1529) |
| 7 | Save written | move | `!moveSucceeded` | Save failed | Raise the move failure and run temporary cleanup. |  | `MoveFileEx` `RaiseLastOSError` `WinProcs.DeleteFile` | [`MONITOR.PAS:1533`](../../../../src/main/MONITOR.PAS#L1533) |
| 8 | Save written | move | `moveSucceeded` | Destination replaced | Replace the destination and run the finally cleanup. |  | `MoveFileEx` `WinProcs.DeleteFile` | [`MONITOR.PAS:1532`](../../../../src/main/MONITOR.PAS#L1532) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `save` | Save LAN game | Begin persisting the experimental multiplayer game. |
| `create` | Create temp file | Return the result of creating a temporary save file. |
| `write` | Write snapshot | Check the temporary name and attempt the snapshot write. |
| `move` | Move snapshot | Return the result of replacing the target destination. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `validName` | input | bool | 1 |  | The expanded destination is at most 255 characters and its extension equals .lan case-insensitively. |
| `tempCreated` | input | bool | 1 |  | The operating system returned a temporary filename. |
| `tempFits` | input | bool | 1 |  | The temporary path length is at most 255 characters. |
| `writeSucceeded` | input | bool | 1 |  | The game snapshot and LAN trailer were written successfully. |
| `moveSucceeded` | input | bool | 1 |  | The replacement move with write-through reported success. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `SaveLanGame` | Object Pascal source |  | [`MONITOR.PAS`](../../../../src/main/MONITOR.PAS) |
| `CheckSaveName` | Object Pascal source |  | [`MONITOR.PAS`](../../../../src/main/MONITOR.PAS) |
| `WriteGameSave` | Object Pascal source |  | [`MONITOR.PAS`](../../../../src/main/MONITOR.PAS) |

## Notes

- This is conditional MULTIPLAYER source. The temporary path cleanup executes in the finally block even after a successful move. The model groups write failures at the call boundary.
