# Guest world commands

Generated from [`data/network/lan-command.json`](../../data/network/lan-command.json). Do not edit.

[Atlas](../../README.md) / [network](README.md) / [Holiday Island](../app/holiday-island.md) / [LAN multiplayer](network-overview.md) (Plus only)

A command of up to six bytes runs by the same rules in the guest's game and, for the guest's company, in the host's. The guest sends it first and then carries it out. It names an operation and up to two map points.

**Plus only.**

[Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/lan-command)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| dispatcher | 2 (Feature) | 8 | 22 |  |

![Guest world commands](../../svg/network/lan-command.svg)

```mermaid
stateDiagram-v2
    direction LR
    state "Ready" as s0
    state "Decode" as s1
    state "Coordinates" as s2
    state "Dispatch" as s3
    state "Building" as s4
    state "Terrain" as s5
    state "Handled" as s6
    state "Invalid" as s7
    [*] --> s0
    s0 --> s1: command
    s1 --> s7: [Bytes ＜ 1 || Bytes ＞ 6]
    s1 --> s2: [Bytes ≥ 1 && Bytes ≤ 6]
    s2 --> s7: [!ValidPoints]
    s2 --> s3: [ValidPoints]
    s3 --> s4: [Operation == 66]
    s4 --> s7: [!SelectableBuilding]
    s4 --> s6: [SelectableBuilding && Status == 0]
    s4 --> s6: [SelectableBuilding && Status != 0]
    s3 --> s6: [Operation == 67]
    s3 --> s6: [Operation == 68]
    s3 --> s7: [Operation == 70 && !((Argument ≥ 18 && Argumen…]
    s3 --> s6: [Operation == 70 && ((Argument ≥ 18 && Argument…]
    s3 --> s7: [Operation == 73 && !(Argument ≤ 3)]
    s3 --> s6: [Operation == 73 && (Argument ≤ 3)]
    s3 --> s7: [Operation == 83 && !(Argument ＜ SabotageCount)]
    s3 --> s6: [Operation == 83 && (Argument ＜ SabotageCount)]
    s3 --> s5: [Operation == 82]
    s3 --> s5: [Operation == 76]
    s5 --> s6: [Status == 0]
    s5 --> s6: [Status != 0]
    s3 --> s7: [Operation != 66 && Operation != 67 && Operation…]
    s6 --> [*]
    s7 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Ready |  | initial | A command that the guest has just sent, or that the host has received, can run. |  |
| Decode |  | choice | The encoded size must match the packed command record. |  |
| Coordinates |  | choice | Both coordinate pairs must be within the playable map. |  |
| Dispatch |  | choice | The operation byte determines the action. |  |
| Building |  | choice | The requested construction must be selectable and fit the tile. |  |
| Terrain |  | choice | The vertex edit reports a cost and status. |  |
| Handled |  | final | The operation was recognized with an allowed argument. |  |
| Invalid |  | final | The command was rejected before completing dispatch. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ready | command |  | Decode | Draw the same random numbers in both games: the number of the action is the seed. |  |  | [`LANCMD.PAS:262`](../../../../src/plus/lan/LANCMD.PAS#L262) |
| 1 | Decode | automatic | `Bytes < 1 \|\| Bytes > 6` | Invalid | Reject a command that is empty or longer than six bytes. | returns `False` |  | [`LANCMD.PAS:204`](../../../../src/plus/lan/LANCMD.PAS#L204) |
| 2 | Decode | automatic | `Bytes >= 1 && Bytes <= 6` | Coordinates | Decode operation, argument and both coordinate pairs. Final zero bytes are left out of the packet. |  |  | [`LANCMD.PAS:206`](../../../../src/plus/lan/LANCMD.PAS#L206) |
| 3 | Coordinates | automatic | `!ValidPoints` | Invalid | Reject invalid coordinates even for non-map operations. | returns `False` |  | [`LANCMD.PAS:209`](../../../../src/plus/lan/LANCMD.PAS#L209) |
| 4 | Coordinates | automatic | `ValidPoints` | Dispatch | Pack the first coordinate pair as a tile position. |  | `PackTile` | [`LANCMD.PAS:210`](../../../../src/plus/lan/LANCMD.PAS#L210) |
| 5 | Dispatch | automatic | `Operation == 66` | Building | Look up the menu selection for a build command. |  | `CanSelectBuilding` | [`LANCMD.PAS:213`](../../../../src/plus/lan/LANCMD.PAS#L213) |
| 6 | Building | automatic | `!SelectableBuilding` | Invalid | Reject a building that no player can choose. | returns `False` |  | [`LANCMD.PAS:76`](../../../../src/plus/lan/LANCMD.PAS#L76) |
| 7 | Building | automatic | `SelectableBuilding && Status == 0` | Handled | Play the confirmation sound and place the building when validation succeeds. | returns `True` | `GFX.ValidateTilePlacement` `PlaySoundEffect` `WORLDOBJ.PlaceConstruction` | [`LANCMD.PAS:216`](../../../../src/plus/lan/LANCMD.PAS#L216) |
| 8 | Building | automatic | `SelectableBuilding && Status != 0` | Handled | Report the tile placement status while treating the operation as handled. | returns `True` | `GFX.ValidateTilePlacement` `ShowTileCommandStatus` | [`LANCMD.PAS:223`](../../../../src/plus/lan/LANCMD.PAS#L223) |
| 9 | Dispatch | automatic | `Operation == 67` | Handled | Set the drag-start terrain kind and attempt to place a construction line. | returns `True` | `DUMMY.ReadBoundedTerrainBaseKind` `WORLDOBJ.TryPlaceConstructionLine` | [`LANCMD.PAS:227`](../../../../src/plus/lan/LANCMD.PAS#L227) |
| 10 | Dispatch | automatic | `Operation == 68` | Handled | Demolish the selected tile or building for the active company. | returns `True` | `WORLDOBJ.DemolishTileOrBuilding` | [`LANCMD.PAS:230`](../../../../src/plus/lan/LANCMD.PAS#L230) |
| 11 | Dispatch | automatic | `Operation == 70 && !((Argument >= 18 && Argument <= 21) \|\| Argument == 23 \|\| Argument == 24)` | Invalid | Reject an argument outside the allowed action range. | returns `False` |  | [`LANCMD.PAS:79`](../../../../src/plus/lan/LANCMD.PAS#L79) |
| 12 | Dispatch | automatic | `Operation == 70 && ((Argument >= 18 && Argument <= 21) \|\| Argument == 23 \|\| Argument == 24)` | Handled | Apply the selected finance-window action. | returns `True` | `GELDMENU.ApplyLanFinanceAction` | [`LANCMD.PAS:232`](../../../../src/plus/lan/LANCMD.PAS#L232) |
| 13 | Dispatch | automatic | `Operation == 73 && !(Argument <= 3)` | Invalid | Reject an argument outside the allowed action range. | returns `False` |  | [`LANCMD.PAS:80`](../../../../src/plus/lan/LANCMD.PAS#L80) |
| 14 | Dispatch | automatic | `Operation == 73 && (Argument <= 3)` | Handled | Apply the selected building information action. | returns `True` | `INFOBOXU.ApplyLanBuildingAction` | [`LANCMD.PAS:233`](../../../../src/plus/lan/LANCMD.PAS#L233) |
| 15 | Dispatch | automatic | `Operation == 83 && !(Argument < SabotageCount)` | Invalid | Reject an argument outside the allowed action range. | returns `False` |  | [`LANCMD.PAS:81`](../../../../src/plus/lan/LANCMD.PAS#L81) |
| 16 | Dispatch | automatic | `Operation == 83 && (Argument < SabotageCount)` | Handled | Request the selected sabotage at the target tile. | returns `True` | `SOUND.RequestSabotageAtTile` | [`LANCMD.PAS:249`](../../../../src/plus/lan/LANCMD.PAS#L249) |
| 17 | Dispatch | automatic | `Operation == 82` | Terrain | Attempt to raise the selected terrain vertex. |  | `MAP.RaiseTerrainVertexWithCost` | [`LANCMD.PAS:235`](../../../../src/plus/lan/LANCMD.PAS#L235) |
| 18 | Dispatch | automatic | `Operation == 76` | Terrain | Attempt to lower the selected terrain vertex. |  | `MAP.LowerTerrainVertexWithCost` | [`LANCMD.PAS:236`](../../../../src/plus/lan/LANCMD.PAS#L236) |
| 19 | Terrain | automatic | `Status == 0` | Handled | Book the cost, refresh the finance totals and post the edit feedback. | returns `True` | `WORLDOBJ.AdjustActorBalance` `GELDMENU.AddFinanceAccountValue` `GELDMENU.RefreshFinanceTotalsIfVisible` `ANIM.SpawnFloatingValueIndicator` `PlaySoundEffect` | [`LANCMD.PAS:239`](../../../../src/plus/lan/LANCMD.PAS#L239) |
| 20 | Terrain | automatic | `Status != 0` | Handled | Report the terrain validation failure and consume the command. | returns `True` | `ShowTileCommandStatus` | [`LANCMD.PAS:247`](../../../../src/plus/lan/LANCMD.PAS#L247) |
| 21 | Dispatch | automatic | `Operation != 66 && Operation != 67 && Operation != 68 && Operation != 70 && Operation != 73 && Operation != 76 && Operation != 82 && Operation != 83` | Invalid | Reject any operation outside the supported command set. | returns `False` |  | [`LANCMD.PAS:83`](../../../../src/plus/lan/LANCMD.PAS#L83) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `command` | Command | ApplyLanCommand receives the guest payload. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `Bytes` | input | int | 6 | 0.. | Length of the encoded command payload. |
| `ValidPoints` | input | bool | 1 |  | Whether both encoded coordinate pairs are valid map points. |
| `Operation` | input | int | 66 | 0.. | ASCII code of the packed operation character. |
| `Argument` | input | int | 0 | 0.. | Packed byte argument interpreted by the chosen operation. |
| `SelectableBuilding` | input | bool | 1 |  | Whether the build menu has this construction, or a company builds it only once. Such a building leaves the menu of the player who has it. |
| `Status` | input | int | 0 | 0.. | Placement or terrain edit validation code, where zero succeeds. In a shared company, a second building of a kind that it may have once is not possible. |
| `SabotageCount` | input | int | 1 | 0.. | Number of available sabotage action definitions. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `ApplyLanCommand` | Object Pascal source |  | [`LANCMD.PAS`](../../../../src/plus/lan/LANCMD.PAS) |
| `MakesSense` | Object Pascal source |  | [`LANCMD.PAS`](../../../../src/plus/lan/LANCMD.PAS) |
| `Carry` | Object Pascal source |  | [`LANCMD.PAS`](../../../../src/plus/lan/LANCMD.PAS) |
| `RepeatLanCommands` | Object Pascal source |  | [`LANCMD.PAS`](../../../../src/plus/lan/LANCMD.PAS) |
| `QueueCommand` | Object Pascal source |  | [`LANCMD.PAS`](../../../../src/plus/lan/LANCMD.PAS) |
| `QueueMapTool` | Object Pascal source |  | [`LANCMD.PAS`](../../../../src/plus/lan/LANCMD.PAS) |
| `CanSelectBuilding` | Object Pascal source |  | [`LANCMD.PAS`](../../../../src/plus/lan/LANCMD.PAS) |
| `ShowTileCommandStatus` | Object Pascal source |  | [`LANCMD.PAS`](../../../../src/plus/lan/LANCMD.PAS) |

## Notes

- Experimental atlas of the multiplayer source.
- Map and finance mutations run in the called game routines. A handled action may return true after reporting a gameplay failure such as a blocked tile.
- RepeatLanCommands runs the open commands again on every world that arrives, without sounds, messages and dust.
