# Sharing the pointer

Generated from [`data/network/lan-pointer-share.json`](../../data/network/lan-pointer-share.json). Do not edit.

[Atlas](../../README.md) / [network](README.md) / [Holiday Island](../app/holiday-island.md) / [LAN multiplayer](network-overview.md) (HD / network mod only)

Each player sends the place on the island they point at. It goes out at most every 50 milliseconds, only when it changed and only while nothing else waits to be sent.

**HD / network mod only.**

[HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/lan-pointer-share)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 2 (Feature) | 2 | 6 |  |

![Sharing the pointer](../../svg/network/lan-pointer-share.svg)

```mermaid
stateDiagram-v2
    state "Hidden" as s0
    state "Shown" as s1
    state "any state" as any_state
    [*] --> s0
    s0 --> s1: frame [Ready && Elapsed ≥ 50 && OnMap]
    s0 --> s0: frame [Ready && Elapsed ≥ 50 && !OnMap]
    s1 --> s1: frame [Ready && Elapsed ≥ 50 && OnMap && Moved]
    s1 --> s1: frame [Ready && Elapsed ≥ 50 && OnMap && !Moved]
    s1 --> s0: frame [Ready && Elapsed ≥ 50 && !OnMap]
    any_state --> any_state: frame [!Ready || Elapsed ＜ 50]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Hidden | `FCursorSent = False` | initial | The other player was told that the pointer is off the map, or nothing yet. |  |
| Shown | `FCursorSent = True` | normal | The other player has a place for the pointer. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Hidden | frame | `Ready && Elapsed >= 50 && OnMap` | Shown | Send the tile and the place within it. | `Elapsed = 0` | `TLanPeer.Queue` | [`LANPLAY.PAS:1164`](../../../../src/main/LANPLAY.PAS#L1164) |
| 1 | Hidden | frame | `Ready && Elapsed >= 50 && !OnMap` | Hidden | Send nothing while the pointer stays off the map. |  |  | [`LANPLAY.PAS:1160`](../../../../src/main/LANPLAY.PAS#L1160) |
| 2 | Shown | frame | `Ready && Elapsed >= 50 && OnMap && Moved` | Shown | Send the new place. | `Elapsed = 0` | `TLanPeer.Queue` | [`LANPLAY.PAS:1164`](../../../../src/main/LANPLAY.PAS#L1164) |
| 3 | Shown | frame | `Ready && Elapsed >= 50 && OnMap && !Moved` | Shown | Send nothing while the pointer rests. |  |  | [`LANPLAY.PAS:1160`](../../../../src/main/LANPLAY.PAS#L1160) |
| 4 | Shown | frame | `Ready && Elapsed >= 50 && !OnMap` | Hidden | Send an empty message once the pointer leaves the map. | `Elapsed = 0` | `TLanPeer.QueueEmpty` | [`LANPLAY.PAS:1164`](../../../../src/main/LANPLAY.PAS#L1164) |
| 5 | any state | frame | `!Ready \|\| Elapsed < 50` | same state | Wait for the next frame when the connection is busy or the last message is under 50 milliseconds old. |  |  | [`LANPLAY.PAS:1158`](../../../../src/main/LANPLAY.PAS#L1158) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `frame` | Frame | The map is about to be drawn. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `Ready` | input | bool | 1 |  | Whether the peer is connected, outside its own tick and has an empty send queue. |
| `Elapsed` | input | int | 50 |  | Milliseconds since the last pointer message. |
| `OnMap` | input | bool | 1 |  | Whether the pointer is over the visible island and not over a window. |
| `Moved` | input | bool | 1 |  | Whether the place differs from the one sent last. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `ShareCursor` | Object Pascal source |  | [`LANCURS.PAS`](../../../../src/main/LANCURS.PAS) |
| `SendCursor` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |

## Notes

- Experimental atlas of the multiplayer source.
- The place is a tile and 64ths of it, so both players may look at the island from different sides and in different sizes.
