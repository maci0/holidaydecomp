# Auction settlement

Generated from [`data/economy/auction-settlement.json`](../../data/economy/auction-settlement.json). Do not edit.

[Atlas](../../README.md) / [economy](README.md) / [Holiday Island](../app/holiday-island.md) / [Holiday Island economy overview](economy-overview.md) / [Auction lifecycle](auction-lifecycle.md)

ResolveAuctionWithComputerBid tries up to 101 random rival offers when any rival limit beats the price; SettleWinningAuctionBid charges the winner, books the player's cost under investments and applies the lot by selector: a landmark or sponsorship, a resort changing owner, or a bankrupt rival bought out.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/auction-settlement) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/auction-settlement)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| dispatcher | 3 (Component) | 9 | 15 | `Auction.Selector` |

![Auction settlement](../../svg/economy/auction-settlement.svg)

```mermaid
stateDiagram-v2
    direction LR
    state "Lot pending" as s0
    state "Computer resolution" as s1
    state "Random offers" as s2
    state "Charge winner" as s3
    state "Landmark or sponsorship" as s4
    state "Resort changes owner" as s5
    state "Rival bought out" as s6
    state "Rival property cleared" as s7
    state "Settled" as s8
    [*] --> s0
    s0 --> s1: computer-resolve
    s1 --> s2: [maxRival ＞ price]
    s1 --> s7: [maxRival ≤ price && selector == 22]
    s1 --> s8: [maxRival ≤ price && selector != 22]
    s2 --> s3: [offerHit != 0]
    s2 --> s8: [offerHit == 0]
    s0 --> s3: settle-direct
    s3 --> s4: [selector == 7 || selector == 85 || selector == …]
    s3 --> s5: [selector == 21]
    s3 --> s6: [selector == 22]
    s3 --> s8: [!(selector == 7 || selector == 85 || selector =…]
    s4 --> s8
    s5 --> s8
    s6 --> s8
    s7 --> s8
    s8 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Lot pending |  | initial | An auction lot waits for the window code to resolve or settle it. |  |
| Computer resolution |  | choice | Compares the best rival limit with the price. |  |
| Random offers |  | normal | Each attempt offers price + price/20 * Random(20) to rival Random(7) + 2. |  |
| Charge winner |  | choice | AdjustActorBalance(-price, bidder); for the player also the Investments finance row. |  |
| Landmark or sponsorship |  | normal | QueueNewsMessage and, except for 6, DispatchBuildingChoiceForActor places the landmark for the winner. |  |
| Resort changes owner |  | normal | Selector 21: news, SetBuildingFootprintOwner, and the seller is paid the price. |  |
| Rival bought out |  | normal | Selector 22: news and ReplaceActorOwnershipGridValue moves the bankrupt rival's property to the winner. |  |
| Rival property cleared |  | normal | Selector 22 with no buyer: ClearActorOwnedMapObjects removes the rival's map objects. |  |
| Settled |  | final | Control returns to the auction window code. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Lot pending | computer-resolve |  | Computer resolution | The computer bidders get the lot. |  | `ResolveAuctionWithComputerBid` | [`AUKTION.PAS:389`](../../../../src/main/AUKTION.PAS#L389) |
| 1 | Computer resolution | automatic | `maxRival > price` | Random offers | Some rival can pay more than the price. |  |  | [`AUKTION.PAS:391`](../../../../src/main/AUKTION.PAS#L391) |
| 2 | Computer resolution | automatic | `maxRival <= price && selector == 22` | Rival property cleared | No rival can pay and the lot is a bankrupt rival. |  | `SOUND.ClearActorOwnedMapObjects` | [`AUKTION.PAS:409`](../../../../src/main/AUKTION.PAS#L409) |
| 3 | Computer resolution | automatic | `maxRival <= price && selector != 22` | Settled | No rival can pay; the lot is not sold. |  |  | [`AUKTION.PAS:409`](../../../../src/main/AUKTION.PAS#L409) |
| 4 | Random offers | automatic | `offerHit != 0` | Charge winner | A rival accepts an offer below its limit. | `bidder = 2` | `SettleWinningAuctionBid` | [`AUKTION.PAS:403`](../../../../src/main/AUKTION.PAS#L403) |
| 5 | Random offers | automatic | `offerHit == 0` | Settled | 101 attempts without a match: unsold, and a selector-22 rival is not cleared. |  |  | [`AUKTION.PAS:392`](../../../../src/main/AUKTION.PAS#L392) |
| 6 | Lot pending | settle-direct |  | Charge winner | Hammer settlement from Timer1. |  | `SettleWinningAuctionBid` | [`AUKTION.PAS:603`](../../../../src/main/AUKTION.PAS#L603) |
| 7 | Charge winner | automatic | `selector == 7 \|\| selector == 85 \|\| selector == 10 \|\| selector == 1 \|\| selector == 6 \|\| selector == 8 \|\| selector == 13 \|\| selector == 16 \|\| selector == 60 \|\| selector == 51 \|\| selector == 19 \|\| selector == 57 \|\| selector == 54` | Landmark or sponsorship | Landmark or sponsorship lot. |  | `WORLDOBJ.AdjustActorBalance` `MONITOR.QueueNewsMessage` `SOUND.DispatchBuildingChoiceForActor` | [`AUKTION.PAS:288`](../../../../src/main/AUKTION.PAS#L288) |
| 8 | Charge winner | automatic | `selector == 21` | Resort changes owner | Selector 21. |  | `WORLDOBJ.AdjustActorBalance` `SOUND.SetBuildingFootprintOwner` | [`AUKTION.PAS:331`](../../../../src/main/AUKTION.PAS#L331) |
| 9 | Charge winner | automatic | `selector == 22` | Rival bought out | Selector 22. |  | `WORLDOBJ.AdjustActorBalance` `SOUND.ReplaceActorOwnershipGridValue` | [`AUKTION.PAS:342`](../../../../src/main/AUKTION.PAS#L342) |
| 10 | Charge winner | automatic | `!(selector == 7 \|\| selector == 85 \|\| selector == 10 \|\| selector == 1 \|\| selector == 6 \|\| selector == 8 \|\| selector == 13 \|\| selector == 16 \|\| selector == 60 \|\| selector == 51 \|\| selector == 19 \|\| selector == 57 \|\| selector == 54 \|\| selector == 21 \|\| selector == 22)` | Settled | Any other selector: only the charge applies. |  |  | [`AUKTION.PAS:380`](../../../../src/main/AUKTION.PAS#L380) |
| 11 | Landmark or sponsorship | automatic |  | Settled | Lot applied. |  |  | [`AUKTION.PAS:381`](../../../../src/main/AUKTION.PAS#L381) |
| 12 | Resort changes owner | automatic |  | Settled | Lot applied. |  |  | [`AUKTION.PAS:341`](../../../../src/main/AUKTION.PAS#L341) |
| 13 | Rival bought out | automatic |  | Settled | Lot applied. |  |  | [`AUKTION.PAS:346`](../../../../src/main/AUKTION.PAS#L346) |
| 14 | Rival property cleared | automatic |  | Settled | Rival removed. |  |  | [`AUKTION.PAS:410`](../../../../src/main/AUKTION.PAS#L410) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `settle-direct` | Hammer settlement | Timer1 fired: the high bidder settles without the computer resolution. |
| `computer-resolve` | Computer resolution | Pass, close box, Escape or a computer-only resort sale calls ResolveAuctionWithComputerBid. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `selector` | input | int | 0 | 1 = Easter Island statues, 6 = earthquake relief (news only), 7 = surf championship sponsored, 8 = Island Open signed, 10 = Stonehenge handed over, 13 = Eiffel Tower, 16 = Statue of Liberty, 19 = Leaning Tower, 21 = resort sale, 22 = bankrupt rival buyout, 51 = Sphinx, 54 = Pyramid, 57 = Brandenburg Gate, 60 = Big Ben, 85 = Miss Holiday sponsored | Auction.Selector: lot kind. |
| `maxRival` | input | int | 0 |  | Highest limit among Auction.Amounts[2..8]. |
| `price` | output | int | 0 |  | Auction.Amounts[0]. |
| `offerHit` | input | bool | 0 | 0..1 | 1 when a random rival's limit exceeds the random offer within 101 attempts. |
| `bidder` | output | int | 0 | 0..8 | Auction.Bidder: winning owner; 1 is the player. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `ResolveAuctionWithComputerBid` | Object Pascal source |  | [`AUKTION.PAS`](../../../../src/main/AUKTION.PAS) |
| `SettleWinningAuctionBid` | Object Pascal source |  | [`AUKTION.PAS`](../../../../src/main/AUKTION.PAS) |

## Notes

- When Max(Amounts[2..8]) > Amounts[0] on a selector-22 lot and all 101 random offers miss, the loop exits without settling and the else branch (ClearActorOwnedMapObjects, AUKTION.PAS:409) does not run. Because ABRECHNE.PAS:1873 already set BankruptcyEventIssuedBytes[Actor] := 1 before arming liquidation, the bankrupt rival's buildings stay on the map under that retired actor's ID.
- The winner's balance is charged before the lot effect, and the player's charge goes to the Investments finance row.
- Win16 ends the offer loop with Attempt := 100; WIN32 (experimental) uses Break.
