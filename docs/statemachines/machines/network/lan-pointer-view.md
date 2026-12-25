# Showing the other pointer

Generated from [`data/network/lan-pointer-view.json`](../../data/network/lan-pointer-view.json). Do not edit.

[Atlas](../../README.md) / [network](README.md) / [Holiday Island](../app/holiday-island.md) / [LAN multiplayer](network-overview.md) (HD / network mod only)

The other player's pointer glides to its newest place as an arrow in the company's color with the name below.

**HD / network mod only.**

[HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/lan-pointer-view)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 2 (Feature) | 4 | 8 |  |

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
    s2 --> s1: frame [Seen && Distance ＜ 12]
    s2 --> s1: frame [Seen && Distance ≥ 12]
    s3 --> s1: frame [Seen && Distance ＜ 12]
    s3 --> s1: frame [Seen && Distance ≥ 12]
    s1 --> s2: [InView]
    s1 --> s3: [!InView]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Absent | `Showing = False` | initial | No pointer is shown. |  |
| Place |  | choice | The shown place moves toward the newest one. |  |
| Drawn | `Showing = True` | normal | The arrow and the name lie on the map. The pixels below are kept for the next frame. |  |
| Outside the view | `Showing = True` | normal | The pointer has a place, but nothing is drawn. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | any state | frame | `!Seen` | Absent | Show nothing without a match, a connection or a pointer on the map. |  |  | [`LANCURS.PAS:213`](../../../../src/main/LANCURS.PAS#L213) |
| 1 | Absent | frame | `Seen` | Place | Start at the newest place. |  |  | [`LANCURS.PAS:221`](../../../../src/main/LANCURS.PAS#L221) |
| 2 | Drawn | frame | `Seen && Distance < 12` | Place | Glide: about two thirds of the way are done after 40 milliseconds. |  |  | [`LANCURS.PAS:220`](../../../../src/main/LANCURS.PAS#L220) |
| 3 | Drawn | frame | `Seen && Distance >= 12` | Place | Jump to a place twelve or more tiles away. |  |  | [`LANCURS.PAS:218`](../../../../src/main/LANCURS.PAS#L218) |
| 4 | Outside the view | frame | `Seen && Distance < 12` | Place | Glide on, also outside the view. |  |  | [`LANCURS.PAS:220`](../../../../src/main/LANCURS.PAS#L220) |
| 5 | Outside the view | frame | `Seen && Distance >= 12` | Place | Jump to a place twelve or more tiles away. |  |  | [`LANCURS.PAS:218`](../../../../src/main/LANCURS.PAS#L218) |
| 6 | Place | automatic | `InView` | Drawn | Keep the map's pixels and draw the arrow and the name. |  | `PaintPicture` | [`LANCURS.PAS:239`](../../../../src/main/LANCURS.PAS#L239) |
| 7 | Place | automatic | `!InView` | Outside the view | Leave the map as it is. |  |  | [`LANCURS.PAS:236`](../../../../src/main/LANCURS.PAS#L236) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `frame` | Frame | The map is drawn. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `Seen` | input | bool | 1 |  | Whether the other player points at the island, by the last message. |
| `Distance` | input | int | 2 |  | Tiles between the shown and the newest place. |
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
