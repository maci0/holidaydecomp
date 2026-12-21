# Paid terrain editing

Generated from [`data/world/cursor-terrain-edit.json`](../../data/world/cursor-terrain-edit.json). Do not edit.

[Atlas](../../README.md) / [world](README.md) / [Holiday Island](../app/holiday-island.md) / [World and map](world-overview.md) / [English map tool dispatch](map-tool-dispatch-en.md)

Adjust the target vertex for map facing, apply a raise or lower, and charge only for a successful edit.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/cursor-terrain-edit) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/cursor-terrain-edit)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| sequence | 3 (Component) | 8 | 16 |  |

![Paid terrain editing](../../svg/world/cursor-terrain-edit.svg)

```mermaid
stateDiagram-v2
    state "Cursor" as s0
    state "Raise vertex" as s1
    state "Lower vertex" as s2
    state "Raise result" as s3
    state "Lower result" as s4
    state "Charged" as s5
    state "Blocked" as s6
    state "Rejected" as s7
    [*] --> s0
    s0 --> s1: raise
    s1 --> s3: edit [facing == 0]
    s1 --> s3: edit [facing == 1]
    s1 --> s3: edit [facing == 2]
    s1 --> s3: edit [facing == 3]
    s3 --> s5: [editStatus == 0]
    s3 --> s6: [editStatus == 1]
    s3 --> s7: [editStatus != 0 && editStatus != 1]
    s0 --> s2: lower
    s2 --> s4: edit [facing == 0]
    s2 --> s4: edit [facing == 1]
    s2 --> s4: edit [facing == 2]
    s2 --> s4: edit [facing == 3]
    s4 --> s5: [editStatus == 0]
    s4 --> s6: [editStatus == 1]
    s4 --> s7: [editStatus != 0 && editStatus != 1]
    s5 --> [*]
    s6 --> [*]
    s7 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Cursor |  | initial | The terrain tool is ready to read the cell above the pointer. |  |
| Raise vertex |  | normal | Apply the raise helper to the vertex selected by map facing. |  |
| Lower vertex |  | normal | Apply the lower helper to the vertex selected by map facing. |  |
| Raise result |  | choice | The raise helper returned its edit status and cost. |  |
| Lower result |  | choice | The lower helper returned its edit status and cost. |  |
| Charged |  | final | The active company paid the edit cost and received audiovisual feedback. |  |
| Blocked |  | final | The blocking building is reported using its tile coordinates. |  |
| Rejected |  | final | The terrain edit’s general status is shown to the player. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Cursor | raise |  | Raise vertex | Read the cursor cell above the pointer before adjusting it for map facing. |  | `ReadCursorMapCellAbovePointer` | [`MAPTOOLS.PAS:55`](../../../../src/main/MAPTOOLS.PAS#L55) |
| 1 | Raise vertex | edit | `facing == 0` | Raise result | Apply the terrain edit at the facing-adjusted vertex and clear preview slot zero. | `vertexX = cursorX + (0)`<br>`vertexY = cursorY + (0)`<br>`slotKind = 0` | `RaiseTerrainVertexWithCost` | [`MAPTOOLS.PAS:57`](../../../../src/main/MAPTOOLS.PAS#L57) |
| 2 | Raise vertex | edit | `facing == 1` | Raise result | Apply the terrain edit at the facing-adjusted vertex and clear preview slot zero. | `vertexX = cursorX + (-1)`<br>`vertexY = cursorY + (0)`<br>`slotKind = 0` | `RaiseTerrainVertexWithCost` | [`MAPTOOLS.PAS:58`](../../../../src/main/MAPTOOLS.PAS#L58) |
| 3 | Raise vertex | edit | `facing == 2` | Raise result | Apply the terrain edit at the facing-adjusted vertex and clear preview slot zero. | `vertexX = cursorX + (-1)`<br>`vertexY = cursorY + (-1)`<br>`slotKind = 0` | `RaiseTerrainVertexWithCost` | [`MAPTOOLS.PAS:59`](../../../../src/main/MAPTOOLS.PAS#L59) |
| 4 | Raise vertex | edit | `facing == 3` | Raise result | Apply the terrain edit at the facing-adjusted vertex and clear preview slot zero. | `vertexX = cursorX + (0)`<br>`vertexY = cursorY + (-1)`<br>`slotKind = 0` | `RaiseTerrainVertexWithCost` | [`MAPTOOLS.PAS:60`](../../../../src/main/MAPTOOLS.PAS#L60) |
| 5 | Raise result | automatic | `editStatus == 0` | Charged | Book the cost, refresh visible totals, and display and play the successful edit feedback. | `balanceChange = -cost` | `AdjustActorBalance` `AddFinanceAccountValue` `RefreshFinanceTotalsIfVisible` `SpawnFloatingValueIndicator` `PlaySoundEffect(31)` | [`MAPTOOLS.PAS:63`](../../../../src/main/MAPTOOLS.PAS#L63) |
| 6 | Raise result | automatic | `editStatus == 1` | Blocked | Use the obstructing building’s map coordinates for the status message. |  | `ShowTileStatusMessage` | [`MAPTOOLS.PAS:72`](../../../../src/main/MAPTOOLS.PAS#L72) |
| 7 | Raise result | automatic | `editStatus != 0 && editStatus != 1` | Rejected | Pass any other terrain edit status through to the generic message. |  | `ShowStatusMessage` | [`MAPTOOLS.PAS:75`](../../../../src/main/MAPTOOLS.PAS#L75) |
| 8 | Cursor | lower |  | Lower vertex | Read the cursor cell above the pointer before adjusting it for map facing. |  | `ReadCursorMapCellAbovePointer` | [`MAPTOOLS.PAS:26`](../../../../src/main/MAPTOOLS.PAS#L26) |
| 9 | Lower vertex | edit | `facing == 0` | Lower result | Apply the terrain edit at the facing-adjusted vertex and clear preview slot zero. | `vertexX = cursorX + (0)`<br>`vertexY = cursorY + (0)`<br>`slotKind = 0` | `LowerTerrainVertexWithCost` | [`MAPTOOLS.PAS:28`](../../../../src/main/MAPTOOLS.PAS#L28) |
| 10 | Lower vertex | edit | `facing == 1` | Lower result | Apply the terrain edit at the facing-adjusted vertex and clear preview slot zero. | `vertexX = cursorX + (-1)`<br>`vertexY = cursorY + (0)`<br>`slotKind = 0` | `LowerTerrainVertexWithCost` | [`MAPTOOLS.PAS:29`](../../../../src/main/MAPTOOLS.PAS#L29) |
| 11 | Lower vertex | edit | `facing == 2` | Lower result | Apply the terrain edit at the facing-adjusted vertex and clear preview slot zero. | `vertexX = cursorX + (-1)`<br>`vertexY = cursorY + (-1)`<br>`slotKind = 0` | `LowerTerrainVertexWithCost` | [`MAPTOOLS.PAS:30`](../../../../src/main/MAPTOOLS.PAS#L30) |
| 12 | Lower vertex | edit | `facing == 3` | Lower result | Apply the terrain edit at the facing-adjusted vertex and clear preview slot zero. | `vertexX = cursorX + (0)`<br>`vertexY = cursorY + (-1)`<br>`slotKind = 0` | `LowerTerrainVertexWithCost` | [`MAPTOOLS.PAS:31`](../../../../src/main/MAPTOOLS.PAS#L31) |
| 13 | Lower result | automatic | `editStatus == 0` | Charged | Book the cost, refresh visible totals, and display and play the successful edit feedback. | `balanceChange = -cost` | `AdjustActorBalance` `AddFinanceAccountValue` `RefreshFinanceTotalsIfVisible` `SpawnFloatingValueIndicator` `PlaySoundEffect(31)` | [`MAPTOOLS.PAS:34`](../../../../src/main/MAPTOOLS.PAS#L34) |
| 14 | Lower result | automatic | `editStatus == 1` | Blocked | Use the obstructing building’s map coordinates for the status message. |  | `ShowTileStatusMessage` | [`MAPTOOLS.PAS:43`](../../../../src/main/MAPTOOLS.PAS#L43) |
| 15 | Lower result | automatic | `editStatus != 0 && editStatus != 1` | Rejected | Pass any other terrain edit status through to the generic message. |  | `ShowStatusMessage` | [`MAPTOOLS.PAS:46`](../../../../src/main/MAPTOOLS.PAS#L46) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `raise` | Raise | Apply the player’s raise-terrain tool. |
| `lower` | Lower | Apply the player’s lower-terrain tool. |
| `edit` | Edit | Supply the orientation and the edit helper’s result for this vertex. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `facing` | input | int | 0 | 0..3 | Map orientation used to choose the correct vertex relative to the cursor cell. |
| `cursorX` | input | int | 0 |  | X coordinate of the map cell above the pointer. |
| `cursorY` | input | int | 0 |  | Y coordinate of the map cell above the pointer. |
| `vertexX` | output | int | 0 |  | X coordinate sent to the terrain helper. |
| `vertexY` | output | int | 0 |  | Y coordinate sent to the terrain helper. |
| `editStatus` | input | int | 0 |  | Status returned by the terrain edit helper. Zero means success and one means a blocking building. |
| `cost` | input | int | 0 |  | Edit cost computed by the terrain helper. |
| `balanceChange` | output | int | 0 |  | Signed change applied to the active company’s cash balance. |
| `slotKind` | output | int | 0 |  | Kind of the first preview slot. The edit clears it to zero. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TryRaiseTerrainAtCursor` | Object Pascal source |  | [`MAPTOOLS.PAS`](../../../../src/main/MAPTOOLS.PAS) |
| `TryLowerTerrainAtCursor` | Object Pascal source |  | [`MAPTOOLS.PAS`](../../../../src/main/MAPTOOLS.PAS) |
| `RaiseTerrainVertexWithCost` | Object Pascal source |  | [`MAP.PAS`](../../../../src/main/MAP.PAS) |
| `LowerTerrainVertexWithCost` | Object Pascal source |  | [`MAP.PAS`](../../../../src/main/MAP.PAS) |

## Notes

- The simulator covers the English MAPTOOLS wrappers for the four defined facings. The paid MAP routines compute map changes, obstruction details, status and cost. The floating indicator uses the cursor cell before the facing offset.
