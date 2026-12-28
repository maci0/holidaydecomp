# Sharing the pointer

Generated from [`data/network/lan-pointer-share.json`](../../data/network/lan-pointer-share.json). Do not edit.

[Atlas](../../README.md) / [network](README.md) / [Holiday Island](../app/holiday-island.md) / [LAN multiplayer](network-overview.md) (Plus only)

Each player sends the place on the island they point at when it changed: at once, at most every 120 milliseconds, if the other player's view shows it there or showed it before, otherwise along with the next message.

**Plus only.**

[Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/lan-pointer-share)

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
    s0 --> s1: frame [Ready && (Along || InTheirView && Elapsed ≥ 12…]
    s0 --> s0: frame [Ready && (Along || InTheirView && Elapsed ≥ 12…]
    s1 --> s1: frame [Ready && (Along || InTheirView && Elapsed ≥ 12…]
    s1 --> s1: frame [Ready && (Along || InTheirView && Elapsed ≥ 12…]
    s1 --> s0: frame [Ready && (Along || InTheirView && Elapsed ≥ 12…]
    any_state --> any_state: frame [!(Ready && (Along || InTheirView && Elapsed ≥ …]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Hidden | `FCursorSent = False` | initial | The other player was told that the pointer is off the map, or nothing yet. |  |
| Shown | `FCursorSent = True` | normal | The other player has a place for the pointer. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Hidden | frame | `Ready && (Along \|\| InTheirView && Elapsed >= 120) && OnMap` | Shown | Send the tile and the place within it. | `Elapsed = 0` | `TLanPeer.Queue` | [`LANPLAY.PAS:1431`](../../../../src/plus/lan/LANPLAY.PAS#L1431) |
| 1 | Hidden | frame | `Ready && (Along \|\| InTheirView && Elapsed >= 120) && !OnMap` | Hidden | Send nothing while the pointer stays off the map. |  |  | [`LANPLAY.PAS:1424`](../../../../src/plus/lan/LANPLAY.PAS#L1424) |
| 2 | Shown | frame | `Ready && (Along \|\| InTheirView && Elapsed >= 120) && OnMap && Moved` | Shown | Send the new place. | `Elapsed = 0` | `TLanPeer.Queue` | [`LANPLAY.PAS:1431`](../../../../src/plus/lan/LANPLAY.PAS#L1431) |
| 3 | Shown | frame | `Ready && (Along \|\| InTheirView && Elapsed >= 120) && OnMap && !Moved` | Shown | Send nothing while the pointer rests. |  |  | [`LANPLAY.PAS:1424`](../../../../src/plus/lan/LANPLAY.PAS#L1424) |
| 4 | Shown | frame | `Ready && (Along \|\| InTheirView && Elapsed >= 120) && !OnMap` | Hidden | Send an empty message once the pointer leaves the map. | `Elapsed = 0` | `TLanPeer.QueueEmpty` | [`LANPLAY.PAS:1431`](../../../../src/plus/lan/LANPLAY.PAS#L1431) |
| 5 | any state | frame | `!(Ready && (Along \|\| InTheirView && Elapsed >= 120))` | same state | Wait while the other player would not see it or the last message is under 120 milliseconds old. |  |  | [`LANPLAY.PAS:1427`](../../../../src/plus/lan/LANPLAY.PAS#L1427) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `frame` | Frame | The map is about to be drawn. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `Ready` | input | bool | 1 |  | Whether the peer is connected and outside its own tick. |
| `Elapsed` | input | int | 120 |  | Milliseconds since the last pointer message. |
| `OnMap` | input | bool | 1 |  | Whether the pointer is over the visible island and not over a window. |
| `Moved` | input | bool | 1 |  | Whether the place differs from the one sent last. |
| `InTheirView` | input | bool | 1 |  | Whether the other player's view holds the new place or the one sent last. |
| `Along` | input | bool | 0 |  | Whether another message leaves now. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `ShareCursor` | Object Pascal source |  | [`LANCURS.PAS`](../../../../src/plus/lan/LANCURS.PAS) |
| `SendCursor` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.ShareCursor` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |

## Notes

- Experimental atlas of the multiplayer source.
- The place is a tile and 64ths of it, so both players may look at the island from different sides and in different sizes.
