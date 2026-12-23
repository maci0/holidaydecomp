# Guest world commands

Generated from [`data/network/lan-command.json`](../../data/network/lan-command.json). Do not edit.

[Atlas](../../README.md) / [network](README.md) / [Holiday Island](../app/holiday-island.md) / [LAN multiplayer](network-overview.md) (HD / network mod only)

The application decodes a six-byte command, checks map points, and dispatches the operation for the host active company.

**HD / network mod only.**

[HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/lan-command)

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
| Ready |  | initial | The host can receive a command from the guest action callback. |  |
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
| 0 | Ready | command |  | Decode | Initialize the return value to false. |  |  | [`LANCMD.PAS:139`](../../../../src/main/LANCMD.PAS#L139) |
| 1 | Decode | automatic | `Bytes < 1 \|\| Bytes > 6` | Invalid | Reject a command that is empty or longer than six bytes. | returns `False` |  | [`LANCMD.PAS:140`](../../../../src/main/LANCMD.PAS#L140) |
| 2 | Decode | automatic | `Bytes >= 1 && Bytes <= 6` | Coordinates | Decode operation, argument and both coordinate pairs. Final zero bytes are left out of the packet. |  |  | [`LANCMD.PAS:142`](../../../../src/main/LANCMD.PAS#L142) |
| 3 | Coordinates | automatic | `!ValidPoints` | Invalid | Reject invalid coordinates even for non-map operations. | returns `False` |  | [`LANCMD.PAS:145`](../../../../src/main/LANCMD.PAS#L145) |
| 4 | Coordinates | automatic | `ValidPoints` | Dispatch | Pack the first coordinate pair as a tile position. |  | `PackTile` | [`LANCMD.PAS:146`](../../../../src/main/LANCMD.PAS#L146) |
| 5 | Dispatch | automatic | `Operation == 66` | Building | Look up the menu selection for a build command. |  | `CanSelectBuilding` | [`LANCMD.PAS:148`](../../../../src/main/LANCMD.PAS#L148) |
| 6 | Building | automatic | `!SelectableBuilding` | Invalid | Reject an unselectable building kind. | returns `False` |  | [`LANCMD.PAS:150`](../../../../src/main/LANCMD.PAS#L150) |
| 7 | Building | automatic | `SelectableBuilding && Status == 0` | Handled | Play the confirmation sound and place the building when validation succeeds. | returns `True` | `GFX.ValidateTilePlacement` `PlaySoundEffect` `WORLDOBJ.PlaceConstruction` | [`LANCMD.PAS:152`](../../../../src/main/LANCMD.PAS#L152) |
| 8 | Building | automatic | `SelectableBuilding && Status != 0` | Handled | Report the tile placement status while treating the operation as handled. | returns `True` | `GFX.ValidateTilePlacement` `ShowTileCommandStatus` | [`LANCMD.PAS:158`](../../../../src/main/LANCMD.PAS#L158) |
| 9 | Dispatch | automatic | `Operation == 67` | Handled | Set the drag-start terrain kind and attempt to place a construction line. | returns `True` | `DUMMY.ReadBoundedTerrainBaseKind` `WORLDOBJ.TryPlaceConstructionLine` | [`LANCMD.PAS:162`](../../../../src/main/LANCMD.PAS#L162) |
| 10 | Dispatch | automatic | `Operation == 68` | Handled | Demolish the selected tile or building for the active company. | returns `True` | `WORLDOBJ.DemolishTileOrBuilding` | [`LANCMD.PAS:165`](../../../../src/main/LANCMD.PAS#L165) |
| 11 | Dispatch | automatic | `Operation == 70 && !((Argument >= 18 && Argument <= 21) \|\| Argument == 23 \|\| Argument == 24)` | Invalid | Reject an argument outside the allowed action range. | returns `False` |  | [`LANCMD.PAS:168`](../../../../src/main/LANCMD.PAS#L168) |
| 12 | Dispatch | automatic | `Operation == 70 && ((Argument >= 18 && Argument <= 21) \|\| Argument == 23 \|\| Argument == 24)` | Handled | Apply the selected finance-window action. | returns `True` | `GELDMENU.ApplyLanFinanceAction` | [`LANCMD.PAS:169`](../../../../src/main/LANCMD.PAS#L169) |
| 13 | Dispatch | automatic | `Operation == 73 && !(Argument <= 3)` | Invalid | Reject an argument outside the allowed action range. | returns `False` |  | [`LANCMD.PAS:173`](../../../../src/main/LANCMD.PAS#L173) |
| 14 | Dispatch | automatic | `Operation == 73 && (Argument <= 3)` | Handled | Apply the selected building information action. | returns `True` | `INFOBOXU.ApplyLanBuildingAction` | [`LANCMD.PAS:174`](../../../../src/main/LANCMD.PAS#L174) |
| 15 | Dispatch | automatic | `Operation == 83 && !(Argument < SabotageCount)` | Invalid | Reject an argument outside the allowed action range. | returns `False` |  | [`LANCMD.PAS:194`](../../../../src/main/LANCMD.PAS#L194) |
| 16 | Dispatch | automatic | `Operation == 83 && (Argument < SabotageCount)` | Handled | Request the selected sabotage at the target tile. | returns `True` | `SOUND.RequestSabotageAtTile` | [`LANCMD.PAS:195`](../../../../src/main/LANCMD.PAS#L195) |
| 17 | Dispatch | automatic | `Operation == 82` | Terrain | Attempt to raise the selected terrain vertex. |  | `MAP.RaiseTerrainVertexWithCost` | [`LANCMD.PAS:178`](../../../../src/main/LANCMD.PAS#L178) |
| 18 | Dispatch | automatic | `Operation == 76` | Terrain | Attempt to lower the selected terrain vertex. |  | `MAP.LowerTerrainVertexWithCost` | [`LANCMD.PAS:179`](../../../../src/main/LANCMD.PAS#L179) |
| 19 | Terrain | automatic | `Status == 0` | Handled | Book the cost, refresh the finance totals and post the edit feedback. | returns `True` | `WORLDOBJ.AdjustActorBalance` `GELDMENU.AddFinanceAccountValue` `GELDMENU.RefreshFinanceTotalsIfVisible` `ANIM.SpawnFloatingValueIndicator` `PlaySoundEffect` | [`LANCMD.PAS:182`](../../../../src/main/LANCMD.PAS#L182) |
| 20 | Terrain | automatic | `Status != 0` | Handled | Report the terrain validation failure and consume the command. | returns `True` | `ShowTileCommandStatus` | [`LANCMD.PAS:190`](../../../../src/main/LANCMD.PAS#L190) |
| 21 | Dispatch | automatic | `Operation != 66 && Operation != 67 && Operation != 68 && Operation != 70 && Operation != 73 && Operation != 76 && Operation != 82 && Operation != 83` | Invalid | Reject any operation outside the supported command set. | returns `False` |  | [`LANCMD.PAS:197`](../../../../src/main/LANCMD.PAS#L197) |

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
| `SelectableBuilding` | input | bool | 1 |  | Whether the build menu exposes this construction kind. |
| `Status` | input | int | 0 | 0.. | Placement or terrain edit validation code, where zero succeeds. |
| `SabotageCount` | input | int | 1 | 0.. | Number of available sabotage action definitions. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `ApplyLanCommand` | Object Pascal source |  | [`LANCMD.PAS`](../../../../src/main/LANCMD.PAS) |
| `QueueCommand` | Object Pascal source |  | [`LANCMD.PAS`](../../../../src/main/LANCMD.PAS) |
| `QueueMapTool` | Object Pascal source |  | [`LANCMD.PAS`](../../../../src/main/LANCMD.PAS) |
| `CanSelectBuilding` | Object Pascal source |  | [`LANCMD.PAS`](../../../../src/main/LANCMD.PAS) |
| `ShowTileCommandStatus` | Object Pascal source |  | [`LANCMD.PAS`](../../../../src/main/LANCMD.PAS) |

## Notes

- Experimental atlas of the multiplayer source.
- Map and finance mutations run in the called game routines. A handled action may return true after reporting a gameplay failure such as a blocked tile.
