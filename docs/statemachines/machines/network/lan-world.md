# Guest world validation and install

Generated from [`data/network/lan-world.json`](../../data/network/lan-world.json). Do not edit.

[Atlas](../../README.md) / [network](README.md) / [Holiday Island](../app/holiday-island.md) / [LAN multiplayer](network-overview.md) (Plus only)

The guest validates what differs between a world snapshot and its own world, replaces the building lists if buildings came or went, and installs the changed tiles and fields before refreshing its views.

**Plus only.**

[Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/lan-world)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| sequence | 2 (Feature) | 10 | 13 |  |

![Guest world validation and install](../../svg/network/lan-world.svg)

```mermaid
stateDiagram-v2
    state "Ready" as s0
    state "Header" as s1
    state "Status" as s2
    state "Finance" as s3
    state "Grid" as s4
    state "Lists" as s5
    state "Allocate" as s6
    state "Install" as s7
    state "Applied" as s8
    state "Rejected" as s9
    [*] --> s0
    s0 --> s1: snapshot
    s1 --> s9: [!HeaderValid]
    s1 --> s2: [HeaderValid]
    s2 --> s9: [!StatusValid]
    s2 --> s3: [StatusValid]
    s3 --> s9: [!FinanceValid]
    s3 --> s4: [FinanceValid]
    s4 --> s9: [!GridValid]
    s4 --> s5: [GridValid]
    s5 --> s9: [!ListsValid]
    s5 --> s6: [ListsValid]
    s6 --> s7: lists-ready
    s7 --> s8: install-world
    s8 --> [*]
    s9 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Ready |  | initial | The guest receives a reconstructed world from the transport. |  |
| Header |  | choice | The packed world header and total byte length are checked. |  |
| Status |  | choice | The status payload and all company display fields are checked. |  |
| Finance |  | choice | The renovation periods and finance-series history are checked. |  |
| Grid |  | choice | The world terrain, structure visuals and region grid are checked. |  |
| Lists |  | choice | The placement, building and region records are checked against the map if a building came, went or moved. |  |
| Allocate |  | normal | Temporary placement, building and region lists are built if a building came, went or moved. Otherwise the live records are updated in place. |  |
| Install |  | normal | The replacement lists are ready to become the live world. |  |
| Applied |  | final | The guest world has been updated. |  |
| Rejected |  | final | The guest rejects the snapshot with a WorldError reason. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ready | snapshot |  | Header | Set the initial diagnostic and begin checking the header. |  |  | [`LANWORLD.PAS:1142`](../../../../src/plus/lan/LANWORLD.PAS#L1142) |
| 1 | Header | automatic | `!HeaderValid` | Rejected | Return failure when the header validation phase rejects the snapshot. | returns `False` |  | [`LANWORLD.PAS:1143`](../../../../src/plus/lan/LANWORLD.PAS#L1143) |
| 2 | Header | automatic | `HeaderValid` | Status | Continue to status after the header checks pass. |  |  | [`LANWORLD.PAS:1161`](../../../../src/plus/lan/LANWORLD.PAS#L1161) |
| 3 | Status | automatic | `!StatusValid` | Rejected | Return failure when the status validation phase rejects the snapshot. | returns `False` |  | [`LANWORLD.PAS:1162`](../../../../src/plus/lan/LANWORLD.PAS#L1162) |
| 4 | Status | automatic | `StatusValid` | Finance | Continue to finance after the status checks pass. |  |  | [`LANWORLD.PAS:1179`](../../../../src/plus/lan/LANWORLD.PAS#L1179) |
| 5 | Finance | automatic | `!FinanceValid` | Rejected | Return failure when the finance validation phase rejects the snapshot. | returns `False` |  | [`LANWORLD.PAS:1183`](../../../../src/plus/lan/LANWORLD.PAS#L1183) |
| 6 | Finance | automatic | `FinanceValid` | Grid | Continue to grid after the finance checks pass. |  |  | [`LANWORLD.PAS:1199`](../../../../src/plus/lan/LANWORLD.PAS#L1199) |
| 7 | Grid | automatic | `!GridValid` | Rejected | Return failure when the grid validation phase rejects the snapshot. | returns `False` |  | [`LANWORLD.PAS:1213`](../../../../src/plus/lan/LANWORLD.PAS#L1213) |
| 8 | Grid | automatic | `GridValid` | Lists | Continue to lists after the grid checks pass. |  |  | [`LANWORLD.PAS:1235`](../../../../src/plus/lan/LANWORLD.PAS#L1235) |
| 9 | Lists | automatic | `!ListsValid` | Rejected | Return failure when the lists validation phase rejects the snapshot. | returns `False` |  | [`LANWORLD.PAS:1262`](../../../../src/plus/lan/LANWORLD.PAS#L1262) |
| 10 | Lists | automatic | `ListsValid` | Allocate | Continue to allocate after the lists checks pass. |  |  | [`LANWORLD.PAS:1311`](../../../../src/plus/lan/LANWORLD.PAS#L1311) |
| 11 | Allocate | lists-ready |  | Install | Free the current lists and transfer ownership from the completed temporary lists. |  | `FreeRegionList` `FreeLodgingList` `FreeFacilityList` `FreePlacementList` | [`LANWORLD.PAS:1360`](../../../../src/plus/lan/LANWORLD.PAS#L1360) |
| 12 | Install | install-world |  | Applied | Install the changed tiles, game fields and finance, then clear the rejection reason. | returns `True` | `ApplyLanFinanceAccounts` | [`LANWORLD.PAS:1402`](../../../../src/plus/lan/LANWORLD.PAS#L1402) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `snapshot` | Snapshot | The guest callback receives the assembled world bytes. |
| `lists-ready` | Lists ready | All replacement list allocations and record copies completed. |
| `install-world` | Install world | The guest swaps in the verified snapshot data. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `HeaderValid` | input | bool | 1 |  | Whether version, length, company ranges, calendar and record counts pass. |
| `StatusValid` | input | bool | 1 |  | Whether the status code or tile and company color, name and advertising fields pass. |
| `FinanceValid` | input | bool | 1 |  | Whether renovation bounds and all populated finance samples pass. |
| `GridValid` | input | bool | 1 |  | Whether every changed tile passes the grid checks, and every half-map region cell if that map changed. |
| `ListsValid` | input | bool | 1 |  | Whether footprints, coverage, building class and unique region IDs pass. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `ApplyWorld` | Object Pascal source |  | [`LANWORLD.PAS`](../../../../src/plus/lan/LANWORLD.PAS) |
| `CaptureWorld` | Object Pascal source |  | [`LANWORLD.PAS`](../../../../src/plus/lan/LANWORLD.PAS) |
| `TGameSide.Apply` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/plus/lan/LANGAME.PAS) |

## Notes

- Experimental atlas of the multiplayer source.
- Validation flags summarize checks over snapshot records and grids (allowing rating 0 in Finance History graph 5 even though MinValue initializes to 1). The model follows normal returns. Allocation failures and subsequent UI exceptions are outside this sequence.
- ShowFigures checks and installs the figures of each tick on its own. For buildings that the guest tore down, dust stays and their visitors stay hidden until the host's ticks have caught up.
