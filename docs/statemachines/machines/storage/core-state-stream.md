# Core game records

Generated from [`data/storage/core-state-stream.json`](../../data/storage/core-state-stream.json). Do not edit.

[Atlas](../../README.md) / [storage](README.md) / [Holiday Island](../app/holiday-island.md) / [Files, state and resources](storage-overview.md)

The core snapshot traverses options, terrain and actor grids, then viewport, render and scenario fields.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/core-state-stream) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/core-state-stream)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| protocol | 2 (Feature) | 4 | 6 |  |

![Core game records](../../svg/storage/core-state-stream.svg)

```mermaid
stateDiagram-v2
    state "Ready" as s0
    state "Options and names" as s1
    state "World grids" as s2
    state "Core transfer complete" as s3
    [*] --> s0
    s0 --> s1: write
    s0 --> s1: read
    s1 --> s2: [writing]
    s1 --> s2: [!writing]
    s2 --> s3: [writing]
    s2 --> s3: [!writing]
    s3 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Ready |  | initial | The parent save or load routine supplies an open stream. |  |
| Options and names |  | normal | Feature flags, audio, ownership, terrain parameters and names have been transferred. |  |
| World grids |  | normal | Terrain, actors and region arrays have been transferred. |  |
| Core transfer complete |  | final | Viewport, render, drag and scenario records have been transferred. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ready | write |  | Options and names | Write the leading option, feature, generator and name fields. | `writing = 1` | `BlockWrite` | [`STATEIO.PAS:54`](../../../../src/main/STATEIO.PAS#L54) |
| 1 | Ready | read |  | Options and names | Read the leading option, feature, generator and name fields. | `writing = 0` | `BlockRead` | [`STATEIO.PAS:177`](../../../../src/main/STATEIO.PAS#L177) |
| 2 | Options and names | automatic | `writing` | World grids | Write the terrain, two actor tile grids and region index data. |  | `BlockWrite` | [`STATEIO.PAS:93`](../../../../src/main/STATEIO.PAS#L93) |
| 3 | Options and names | automatic | `!writing` | World grids | Read the terrain, two actor tile grids and region index data. |  | `BlockRead` | [`STATEIO.PAS:216`](../../../../src/main/STATEIO.PAS#L216) |
| 4 | World grids | automatic | `writing` | Core transfer complete | Write the viewport grid and trailing window, render, drag and scenario fields. |  | `BlockWrite` | [`STATEIO.PAS:105`](../../../../src/main/STATEIO.PAS#L105) |
| 5 | World grids | automatic | `!writing` | Core transfer complete | Read the viewport grid and trailing window, render, drag and scenario fields. |  | `BlockRead` | [`STATEIO.PAS:228`](../../../../src/main/STATEIO.PAS#L228) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `write` | Write core | Serialize the current map and runtime core state. |
| `read` | Read core | Restore the map and runtime core state from a stream. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `writing` | internal | bool | 0 |  | The selected direction through the core snapshot records. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `WriteCoreGameState` | Object Pascal source |  | [`STATEIO.PAS`](../../../../src/main/STATEIO.PAS) |
| `ReadCoreGameState` | Object Pascal source |  | [`STATEIO.PAS`](../../../../src/main/STATEIO.PAS) |

## Notes

- These functions borrow an open stream and do not handle its header. SavedOnly fields are zero-initialized and round-tripped only in BlockWrite/BlockRead for binary save-file compatibility; no gameplay code reads them. WIN32 adapts drag points via the saved-point helpers.
