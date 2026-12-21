# Guest world validation and install

Generated from [`data/network/lan-world.json`](../../data/network/lan-world.json). Do not edit.

[Atlas](../../README.md) / [network](README.md) / [Holiday Island](../app/holiday-island.md) / [LAN multiplayer](network-overview.md) (HD / network mod only)

The guest validates a complete world snapshot, allocates replacement lists and installs the new world before refreshing its actors and views.

**HD / network mod only.**

[HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/lan-world)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| sequence | 2 (Feature) | 11 | 15 |  |

![Guest world validation and install](../../svg/network/lan-world.svg)

```mermaid
stateDiagram-v2
    state "Ready" as s0
    state "Header" as s1
    state "Status" as s2
    state "Finance" as s3
    state "Grid" as s4
    state "Lists" as s5
    state "Actors" as s6
    state "Allocate" as s7
    state "Install" as s8
    state "Applied" as s9
    state "Rejected" as s10
    [*] --> s0
    s0 --> s1: snapshot
    s1 --> s10: [!HeaderValid]
    s1 --> s2: [HeaderValid]
    s2 --> s10: [!StatusValid]
    s2 --> s3: [StatusValid]
    s3 --> s10: [!FinanceValid]
    s3 --> s4: [FinanceValid]
    s4 --> s10: [!GridValid]
    s4 --> s5: [GridValid]
    s5 --> s10: [!ListsValid]
    s5 --> s6: [ListsValid]
    s6 --> s10: [!ActorsValid]
    s6 --> s7: [ActorsValid]
    s7 --> s8: lists-ready
    s8 --> s9: install-world
    s9 --> [*]
    s10 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Ready |  | initial | The guest receives a reconstructed world from the transport. |  |
| Header |  | choice | The packed world header and total byte length are checked. |  |
| Status |  | choice | The status payload and all company display fields are checked. |  |
| Finance |  | choice | The renovation periods and finance-series history are checked. |  |
| Grid |  | choice | The world terrain, structure visuals and region grid are checked. |  |
| Lists |  | choice | The placement, building and region records are checked against the map. |  |
| Actors |  | choice | The actor records and four facing frames are checked. |  |
| Allocate |  | normal | Temporary placement, building and region lists are built. |  |
| Install |  | normal | The replacement lists are ready to become the live world. |  |
| Applied |  | final | The guest world and render actors have been updated. |  |
| Rejected |  | final | The guest rejects the snapshot with a WorldError reason. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ready | snapshot |  | Header | Set the initial diagnostic and begin checking the header. |  |  | [`LANWORLD.PAS:398`](../../../../src/main/LANWORLD.PAS#L398) |
| 1 | Header | automatic | `!HeaderValid` | Rejected | Return failure when the header validation phase rejects the snapshot. | returns `False` |  | [`LANWORLD.PAS:399`](../../../../src/main/LANWORLD.PAS#L399) |
| 2 | Header | automatic | `HeaderValid` | Status | Continue to status after the header checks pass. |  |  | [`LANWORLD.PAS:408`](../../../../src/main/LANWORLD.PAS#L408) |
| 3 | Status | automatic | `!StatusValid` | Rejected | Return failure when the status validation phase rejects the snapshot. | returns `False` |  | [`LANWORLD.PAS:411`](../../../../src/main/LANWORLD.PAS#L411) |
| 4 | Status | automatic | `StatusValid` | Finance | Continue to finance after the status checks pass. |  |  | [`LANWORLD.PAS:427`](../../../../src/main/LANWORLD.PAS#L427) |
| 5 | Finance | automatic | `!FinanceValid` | Rejected | Return failure when the finance validation phase rejects the snapshot. | returns `False` |  | [`LANWORLD.PAS:429`](../../../../src/main/LANWORLD.PAS#L429) |
| 6 | Finance | automatic | `FinanceValid` | Grid | Continue to grid after the finance checks pass. |  |  | [`LANWORLD.PAS:441`](../../../../src/main/LANWORLD.PAS#L441) |
| 7 | Grid | automatic | `!GridValid` | Rejected | Return failure when the grid validation phase rejects the snapshot. | returns `False` |  | [`LANWORLD.PAS:446`](../../../../src/main/LANWORLD.PAS#L446) |
| 8 | Grid | automatic | `GridValid` | Lists | Continue to lists after the grid checks pass. |  |  | [`LANWORLD.PAS:458`](../../../../src/main/LANWORLD.PAS#L458) |
| 9 | Lists | automatic | `!ListsValid` | Rejected | Return failure when the lists validation phase rejects the snapshot. | returns `False` |  | [`LANWORLD.PAS:468`](../../../../src/main/LANWORLD.PAS#L468) |
| 10 | Lists | automatic | `ListsValid` | Actors | Continue to actors after the lists checks pass. |  |  | [`LANWORLD.PAS:538`](../../../../src/main/LANWORLD.PAS#L538) |
| 11 | Actors | automatic | `!ActorsValid` | Rejected | Return failure when the actors validation phase rejects the snapshot. | returns `False` |  | [`LANWORLD.PAS:543`](../../../../src/main/LANWORLD.PAS#L543) |
| 12 | Actors | automatic | `ActorsValid` | Allocate | Continue to allocate after the actors checks pass. |  |  | [`LANWORLD.PAS:553`](../../../../src/main/LANWORLD.PAS#L553) |
| 13 | Allocate | lists-ready |  | Install | Free the current lists and transfer ownership from the completed temporary lists. |  | `FreeRegionList` `FreeFirstRegionChildList` `FreeSecondRegionChildList` `FreePlacementList` | [`LANWORLD.PAS:623`](../../../../src/main/LANWORLD.PAS#L623) |
| 14 | Install | install-world |  | Applied | Install the grids, game fields, finance and actors, then clear the rejection reason. | returns `True` | `ApplyLanFinanceAccounts` `RefreshWorldActors` | [`LANWORLD.PAS:666`](../../../../src/main/LANWORLD.PAS#L666) |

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
| `GridValid` | input | bool | 1 |  | Whether every tile and half-map region cell passes the grid checks. |
| `ListsValid` | input | bool | 1 |  | Whether footprints, coverage, building class and unique region IDs pass. |
| `ActorsValid` | input | bool | 1 |  | Whether actor kinds, occlusion flags, sprites and coordinates all pass. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `ApplyWorld` | Object Pascal source |  | [`LANWORLD.PAS`](../../../../src/main/LANWORLD.PAS) |
| `CaptureWorld` | Object Pascal source |  | [`LANWORLD.PAS`](../../../../src/main/LANWORLD.PAS) |
| `RefreshWorldActors` | Object Pascal source |  | [`LANWORLD.PAS`](../../../../src/main/LANWORLD.PAS) |
| `ApplyGuestState` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |

## Notes

- Experimental atlas of the multiplayer source.
- Validation flags summarize checks over snapshot records and grids. The model follows normal returns. Allocation failures and subsequent UI exceptions are outside this sequence.
