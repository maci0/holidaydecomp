# Showing the other pointer

Generated from [`data/network/lan-pointer-view.json`](../../data/network/lan-pointer-view.json). Do not edit.

[Atlas](../../README.md) / [network](README.md) / [Holiday Island](../app/holiday-island.md) / [LAN multiplayer](network-overview.md) (HD / network mod only)

The other player's pointer is an arrow in the company's color with the name below, at the place of the last message.

**HD / network mod only.**

[HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/lan-pointer-view)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 2 (Feature) | 4 | 6 |  |

![Showing the other pointer](../../svg/network/lan-pointer-view.svg)

```mermaid
stateDiagram-v2
    state "Absent" as s0
    state "Place" as s1
    state "Drawn" as s2
    state "Outside the view" as s3
    state "any state" as any_state
    [*] --> s0
    any_state --> s0: frame [!Seen]
    s0 --> s1: frame [Seen]
    s2 --> s1: frame [Seen]
    s3 --> s1: frame [Seen]
    s1 --> s2: [InView]
    s1 --> s3: [!InView]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Absent | `Showing = False` | initial | No pointer is shown. |  |
| Place |  | choice | The place is turned into map pixels, at the height of its tile. |  |
| Drawn | `Showing = True` | normal | The arrow and the name lie on the map. The pixels below are kept for the next frame. |  |
| Outside the view | `Showing = True` | normal | The pointer has a place, but nothing is drawn. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | any state | frame | `!Seen` | Absent | Show nothing without a match, a connection or a pointer on the map. |  |  | [`LANCURS.PAS:281`](../../../../src/main/LANCURS.PAS#L281) |
| 1 | Absent | frame | `Seen` | Place | Take the newest place. |  |  | [`LANCURS.PAS:282`](../../../../src/main/LANCURS.PAS#L282) |
| 2 | Drawn | frame | `Seen` | Place | Take the newest place. |  |  | [`LANCURS.PAS:282`](../../../../src/main/LANCURS.PAS#L282) |
| 3 | Outside the view | frame | `Seen` | Place | Take the newest place. |  |  | [`LANCURS.PAS:282`](../../../../src/main/LANCURS.PAS#L282) |
| 4 | Place | automatic | `InView` | Drawn | Keep the map's pixels and draw the arrow and the name. |  | `PaintPicture` | [`LANCURS.PAS:291`](../../../../src/main/LANCURS.PAS#L291) |
| 5 | Place | automatic | `!InView` | Outside the view | Leave the map as it is. |  |  | [`LANCURS.PAS:289`](../../../../src/main/LANCURS.PAS#L289) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `frame` | Frame | The map is drawn. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `Seen` | input | bool | 1 |  | Whether the other player points at the island, by the last message. |
| `InView` | input | bool | 1 |  | Whether the picture touches the visible map. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `DrawOtherCursor` | Object Pascal source |  | [`LANCURS.PAS`](../../../../src/main/LANCURS.PAS) |
| `OtherCursor` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanPeer.DeliverPacket` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |

## Notes

- Experimental atlas of the multiplayer source.
- The picture is painted anew only when the name or the color changes. The place stays when the player turns the map.
