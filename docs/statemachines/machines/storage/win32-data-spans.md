# Win32 data span initialization

Generated from [`data/storage/win32-data-spans.json`](../../data/storage/win32-data-spans.json). Do not edit.

[Atlas](../../README.md) / [storage](README.md) / [Holiday Island](../app/holiday-island.md) / [Files, state and resources](storage-overview.md)

The Win32 initialization rebuilds selected cross-chunk data tables and checks adjacency where the original layout is still used directly.

**HD / network mod only.**

[HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/win32-data-spans)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| sequence | 2 (Feature) | 5 | 4 |  |

![Win32 data span initialization](../../svg/storage/win32-data-spans.svg)

```mermaid
stateDiagram-v2
    state "Before initialization" as s0
    state "Base spans copied" as s1
    state "Animation spans copied" as s2
    state "Adjacent spans verified" as s3
    state "Adjacency failure" as s4
    [*] --> s0
    s0 --> s1: initialize
    s1 --> s2
    s2 --> s3: check [adjacent]
    s2 --> s4: check [!adjacent]
    s3 --> [*]
    s4 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Before initialization |  | initial | The Win32 unit has yet to rebuild the tables. |  |
| Base spans copied |  | normal | Mode-bar geometry, screen data and news categories have been rebuilt. |  |
| Animation spans copied |  | normal | Animation data and sound replay delay tables have been rebuilt. |  |
| Adjacent spans verified |  | final | All three direct adjacency checks passed. |  |
| Adjacency failure |  | final | A direct span lacks the required 512-byte separation. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Before initialization | initialize |  | Base spans copied | Copy source chunks into the mode-bar, screen and news category tables. |  | `CopyChunk` | [`SPANDATA.PAS:50`](../../../../src/main/SPANDATA.PAS#L50) |
| 1 | Base spans copied | automatic |  | Animation spans copied | Copy chunks whose start addresses fall within each animation or sound table. |  | `CopyAnimationChunks` `CopyChunk` | [`SPANDATA.PAS:64`](../../../../src/main/SPANDATA.PAS#L64) |
| 2 | Animation spans copied | check | `adjacent` | Adjacent spans verified | Verify direct map header, playlist and actor lookup backing adjacency. |  | `CheckAdjacent` | [`SPANDATA.PAS:69`](../../../../src/main/SPANDATA.PAS#L69) |
| 3 | Animation spans copied | check | `!adjacent` | Adjacency failure | Raise if a checked pair lacks the required address difference. |  | `CheckAdjacent` | [`SPANDATA.PAS:46`](../../../../src/main/SPANDATA.PAS#L46) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `initialize` | Initialize unit | Enter the SPANDATA unit initialization block. |
| `check` | Check direct spans | Evaluate the required linker layout for direct spans. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `adjacent` | input | bool | 1 |  | All three checked pairs have a forward pointer distance of exactly 512 bytes. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `CopyChunk` | Object Pascal source |  | [`SPANDATA.PAS`](../../../../src/main/SPANDATA.PAS) |
| `CopyAnimationChunks` | Object Pascal source |  | [`SPANDATA.PAS`](../../../../src/main/SPANDATA.PAS) |
| `CheckAdjacent` | Object Pascal source |  | [`SPANDATA.PAS`](../../../../src/main/SPANDATA.PAS) |

## Notes

- HOLIDAY.DPR includes SPANDATA under HD_WIN32. The retail data segment supplies adjacent chunks directly. The adjacency input aggregates the three checks in their source order.
