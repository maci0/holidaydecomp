# Terrain map export

Generated from [`data/storage/terrain-export.json`](../../data/storage/terrain-export.json). Do not edit.

[Atlas](../../README.md) / [storage](README.md) / [Holiday Island](../app/holiday-island.md) / [Files, state and resources](storage-overview.md)

Terrain export writes a distinct map envelope around the terrain snapshot.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/terrain-export) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/terrain-export)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| sequence | 2 (Feature) | 5 | 4 |  |

![Terrain map export](../../svg/storage/terrain-export.svg)

```mermaid
stateDiagram-v2
    state "Ready" as s0
    state "Before map" as s1
    state "Terrain layers" as s2
    state "Region index" as s3
    state "After map" as s4
    [*] --> s0
    s0 --> s1
    s1 --> s2
    s2 --> s3
    s3 --> s4
    s4 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Ready |  | initial | The procedure has yet to perform its first operation. |  |
| Before map |  | normal | Rewrite the destination and write the 256-byte before-map header. |  |
| Terrain layers |  | normal | Write height, base kind, structure, slope, variant, owner and rating grids. |  |
| Region index |  | normal | Write coarse values, half-resolution region IDs and the highest region ID. |  |
| After map |  | final | Write the 256-byte after-map header and close the file. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ready | automatic |  | Before map | Rewrite the destination and write the 256-byte before-map header. |  | `Rewrite` `BlockWrite` | [`MONITOR.PAS:1583`](../../../../src/main/MONITOR.PAS#L1583) |
| 1 | Before map | automatic |  | Terrain layers | Write height, base kind, structure, slope, variant, owner and rating grids. |  | `BlockWrite` | [`STATEIO.PAS:42`](../../../../src/main/STATEIO.PAS#L42) |
| 2 | Terrain layers | automatic |  | Region index | Write coarse values, half-resolution region IDs and the highest region ID. |  | `BlockWrite` | [`STATEIO.PAS:49`](../../../../src/main/STATEIO.PAS#L49) |
| 3 | Region index | automatic |  | After map | Write the 256-byte after-map header and close the file. |  | `BlockWrite` `Close` | [`MONITOR.PAS:1586`](../../../../src/main/MONITOR.PAS#L1586) |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `SaveTerrainMapToFile` | Object Pascal source |  | [`MONITOR.PAS`](../../../../src/main/MONITOR.PAS) |
| `WriteTerrainSnapshot` | Object Pascal source |  | [`STATEIO.PAS`](../../../../src/main/STATEIO.PAS) |

## Notes

- The headers refer to adjacent backing data chunks. This export omits the two actor tile grids present in the full core save stream.
