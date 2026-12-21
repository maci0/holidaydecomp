# Cursor construction

Generated from [`data/world/cursor-construction.json`](../../data/world/cursor-construction.json). Do not edit.

[Atlas](../../README.md) / [world](README.md) / [Holiday Island](../app/holiday-island.md) / [World and map](world-overview.md) / [English map tool dispatch](map-tool-dispatch-en.md)

Validate a selected construction at the map cursor, then place it or report the precise kind of rejection.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/cursor-construction) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/cursor-construction)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| sequence | 3 (Component) | 5 | 4 |  |

![Cursor construction](../../svg/world/cursor-construction.svg)

```mermaid
stateDiagram-v2
    state "Ready" as s0
    state "Check" as s1
    state "Placed" as s2
    state "Blocked" as s3
    state "Rejected" as s4
    [*] --> s0
    s0 --> s1: construct
    s1 --> s2: [placementResult == 0]
    s1 --> s3: [placementResult == 1]
    s1 --> s4: [placementResult != 0 && placementResult != 1]
    s2 --> [*]
    s3 --> [*]
    s4 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Ready |  | initial | Await a construction command on the main map. |  |
| Check |  | choice | The cursor cell and construction kind have been submitted for validation. |  |
| Placed |  | final | Construction was passed to the world placement routine. |  |
| Blocked |  | final | A blocking building is identified by its tile coordinates. |  |
| Rejected |  | final | A general placement status is shown to the player. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ready | construct |  | Check | Read the cursor and ask placement validation for status and cost. |  | `ReadCursorMapCell` `ValidateTilePlacement` | [`MAPTOOLS.PAS:93`](../../../../src/main/MAPTOOLS.PAS#L93) |
| 1 | Check | automatic | `placementResult == 0` | Placed | Confirm the allowed placement with sound and create construction. |  | `PlaySoundEffect(31)` `PlaceConstruction (mode 11)` | [`MAPTOOLS.PAS:94`](../../../../src/main/MAPTOOLS.PAS#L94) |
| 2 | Check | automatic | `placementResult == 1` | Blocked | Show a tile-specific status using the blocking coordinates. |  | `ShowTileStatusMessage` | [`MAPTOOLS.PAS:99`](../../../../src/main/MAPTOOLS.PAS#L99) |
| 3 | Check | automatic | `placementResult != 0 && placementResult != 1` | Rejected | Report the placement status unchanged for other validation failures. |  | `ShowStatusMessage` | [`MAPTOOLS.PAS:102`](../../../../src/main/MAPTOOLS.PAS#L102) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `construct` | Construct | Apply the construction tool and supply the validator result. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `placementResult` | input | int | 0 |  | Validation status for this cell, kind and actor. Zero allows placement and one is a building in the way. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TryConstructionAtCursor` | Object Pascal source |  | [`MAPTOOLS.PAS`](../../../../src/main/MAPTOOLS.PAS) |

## Notes

- The validator computes cost and blocking coordinates from the live map. The simulator abstracts that calculation as an input status.
