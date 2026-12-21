# Auction bidding and hammer

Generated from [`data/economy/auction-hammer.json`](../../data/economy/auction-hammer.json). Do not edit.

[Atlas](../../README.md) / [economy](README.md) / [Holiday Island](../app/holiday-island.md) / [Holiday Island economy overview](economy-overview.md) / [Auction lifecycle](auction-lifecycle.md)

Timer3 drives the bidding: rivals with a higher limit bid at random, each bid raises the price 5% and resets the hammer, and after a quiet spell Random(20) advances the going-once, going-twice, sold strokes with sounds 26 to 28.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/auction-hammer) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/auction-hammer)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 3 (Component) | 5 | 12 | `Auction.Phase` |

![Auction bidding and hammer](../../svg/economy/auction-hammer.svg)

```mermaid
stateDiagram-v2
    state "No bid yet" as s0
    state "Bid standing" as s1
    state "Going once" as s2
    state "Going twice" as s3
    state "Sold" as s4
    state "any state" as any_state
    [*] --> s0
    s0 --> s1: timer3 [rivalIsBidder == 0 && roll30 != 0 && rivalLimit…]
    s0 --> s1: player-bid [price / 20 + price ≤ playerLimit]
    any_state --> any_state: player-bid [price / 20 + price ＞ playerLimit]
    s1 --> s1: timer3 [rivalIsBidder == 0 && roll30 != 0 && rivalLimit…]
    s1 --> s1: player-bid [price / 20 + price ≤ playerLimit]
    s1 --> s2: timer3 [quiet != 0 && roll20 != 0]
    s2 --> s3: timer3 [quiet != 0 && roll20 != 0]
    s2 --> s1: player-bid [price / 20 + price ≤ playerLimit]
    s2 --> s1: timer3 [!(quiet != 0 && roll20 != 0) && rivalIsBidder =…]
    s3 --> s4: timer3 [quiet != 0 && roll20 != 0]
    s3 --> s1: player-bid [price / 20 + price ≤ playerLimit]
    s3 --> s1: timer3 [!(quiet != 0 && roll20 != 0) && rivalIsBidder =…]
    s4 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| No bid yet |  | initial | Phase 255: the hammer does not move; only rivals or the player can open. |  |
| Bid standing |  | normal | Phase 0: a bid was placed and the quiet counter runs. |  |
| Going once |  | normal | Phase 1, sound 26. |  |
| Going twice |  | normal | Phase 2, sound 27. |  |
| Sold |  | final | Phase 3, sound 28: the winner's name is drawn and Timer1 is enabled; further ticks place no bids. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | No bid yet | timer3 | `rivalIsBidder == 0 && roll30 != 0 && rivalLimit > price` | Bid standing | A rival whose limit exceeds the price bids. | `price = price / 20 + price`<br>`phase = 0`<br>`bidder = 2` | `RaiseAuctionBid` | [`AUKTION.PAS:673`](../../../../src/main/AUKTION.PAS#L673) |
| 1 | No bid yet | player-bid | `price / 20 + price <= playerLimit` | Bid standing | The player bids within the limit. | `price = price / 20 + price`<br>`phase = 0`<br>`bidder = 1` | `RaiseAuctionBid` | [`AUKTION.PAS:844`](../../../../src/main/AUKTION.PAS#L844) |
| 2 | any state | player-bid | `price / 20 + price > playerLimit` | same state | Bid above the player's limit: status message 'cannot afford' and no bid. |  | `GFX.ShowStatusMessage` | [`AUKTION.PAS:792`](../../../../src/main/AUKTION.PAS#L792) |
| 3 | Bid standing | timer3 | `rivalIsBidder == 0 && roll30 != 0 && rivalLimit > price && !(quiet != 0 && roll20 != 0)` | Bid standing | A rival outbids; the hammer resets. | `price = price / 20 + price`<br>`phase = 0`<br>`bidder = 2` | `RaiseAuctionBid` | [`AUKTION.PAS:673`](../../../../src/main/AUKTION.PAS#L673) |
| 4 | Bid standing | player-bid | `price / 20 + price <= playerLimit` | Bid standing | The player outbids. | `price = price / 20 + price`<br>`phase = 0`<br>`bidder = 1` | `RaiseAuctionBid` | [`AUKTION.PAS:844`](../../../../src/main/AUKTION.PAS#L844) |
| 5 | Bid standing | timer3 | `quiet != 0 && roll20 != 0` | Going once | Quiet long enough and Random(20) = 1. | `phase = 1` | `PlaySoundEffect` | [`AUKTION.PAS:637`](../../../../src/main/AUKTION.PAS#L637) |
| 6 | Going once | timer3 | `quiet != 0 && roll20 != 0` | Going twice | Second stroke. | `phase = 2` | `PlaySoundEffect` | [`AUKTION.PAS:637`](../../../../src/main/AUKTION.PAS#L637) |
| 7 | Going once | player-bid | `price / 20 + price <= playerLimit` | Bid standing | A new bid resets the hammer. | `price = price / 20 + price`<br>`phase = 0`<br>`bidder = 1` | `RaiseAuctionBid` | [`AUKTION.PAS:559`](../../../../src/main/AUKTION.PAS#L559) |
| 8 | Going once | timer3 | `!(quiet != 0 && roll20 != 0) && rivalIsBidder == 0 && roll30 != 0 && rivalLimit > price` | Bid standing | A rival bid resets the hammer. | `price = price / 20 + price`<br>`phase = 0`<br>`bidder = 2` | `RaiseAuctionBid` | [`AUKTION.PAS:673`](../../../../src/main/AUKTION.PAS#L673) |
| 9 | Going twice | timer3 | `quiet != 0 && roll20 != 0` | Sold | Third stroke: Timer1 enabled, settlement follows in auction-lifecycle. | `phase = 3` | `PlaySoundEffect` `GFX.DrawBitmapText` | [`AUKTION.PAS:660`](../../../../src/main/AUKTION.PAS#L660) |
| 10 | Going twice | player-bid | `price / 20 + price <= playerLimit` | Bid standing | A new bid resets the hammer. | `price = price / 20 + price`<br>`phase = 0`<br>`bidder = 1` | `RaiseAuctionBid` | [`AUKTION.PAS:559`](../../../../src/main/AUKTION.PAS#L559) |
| 11 | Going twice | timer3 | `!(quiet != 0 && roll20 != 0) && rivalIsBidder == 0 && roll30 != 0 && rivalLimit > price` | Bid standing | A rival bid resets the hammer. | `price = price / 20 + price`<br>`phase = 0`<br>`bidder = 2` | `RaiseAuctionBid` | [`AUKTION.PAS:673`](../../../../src/main/AUKTION.PAS#L673) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `timer3` | Timer3 tick | The bidding animation timer fires while Auction.Active. |
| `player-bid` | Player bids | Release on the bid button (region 3) or Enter (MAIN only) with bidding active. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `phase` | output | int | 255 | 0 = bid placed, 1 = going once, 2 = going twice, 3 = sold, 255 = no bid yet | Auction.Phase: 255 before any bid, 0 after a bid, 1..3 hammer strokes. |
| `price` | output | int | 1000 | 0.. | Auction.Amounts[0]: the current bid. |
| `playerLimit` | input | int | 0 | 0.. | Auction.Amounts[1]: the most the player may bid. |
| `rivalLimit` | input | int | 0 | 0.. | Auction.Amounts[bidder] of the randomly picked rival 2..8. |
| `bidder` | output | int | 0 | 0..8 | Auction.Bidder: owner of the high bid; 1 is the player. |
| `rivalIsBidder` | input | bool | 0 | 0..1 | 1 when the random rival already holds the high bid. |
| `quiet` | input | bool | 0 | 0..1 | Auction.Ticks > Auction.Limit + 10: enough Timer3 ticks without a stroke. |
| `roll20` | input | bool | 0 | 0..1 | Random(20) = 1 on this tick. |
| `roll30` | input | bool | 0 | 0..1 | Random(30) = 1 on this tick. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TAuktionsform.Timer3Timer` | Object Pascal source |  | [`AUKTION.PAS`](../../../../src/main/AUKTION.PAS) |
| `RaiseAuctionBid` | Object Pascal source |  | [`AUKTION.PAS`](../../../../src/main/AUKTION.PAS) |
| `TAuktionsform.knopfimageMouseDown` | Object Pascal source |  | [`AUKTION.PAS`](../../../../src/main/AUKTION.PAS) |
| `TAuktionsform.knopfimageMouseUp` | Object Pascal source |  | [`AUKTION.PAS`](../../../../src/main/AUKTION.PAS) |

## Notes

- The bidder variable uses 2 for any rival; the source picks Random(7) + 2.
- In the source the stroke and the rival bid can happen on the same tick: the stroke is tested first (AUKTION.PAS:633), then a rival bid is tried if Timer1 is still off (AUKTION.PAS:665). The model lets a stroke win.
- RaiseAuctionBid animates the bidder's paddle with a busy-wait loop on GetTickCount (25 ms steps) while Timer3 is disabled.
- Rivals do not bid while the player holds a button (PressedRegion <> 0).
