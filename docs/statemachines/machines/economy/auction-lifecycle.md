# Auction lifecycle

Generated from [`data/economy/auction-lifecycle.json`](../../data/economy/auction-lifecycle.json). Do not edit.

[Atlas](../../README.md) / [economy](README.md) / [Holiday Island](../app/holiday-island.md) / [Holiday Island economy overview](economy-overview.md)

A timed event schedules an auction for a landmark, a resort or a bankrupt rival. Timer2 waits until no news speech is open, then BeginAuction either resolves a computer-only resort sale or opens the auction window. Passing or closing hands the lot to the computer bidders; a hammer fall settles with the high bidder.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/auction-lifecycle) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/auction-lifecycle)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| lifecycle | 2 (Feature) | 7 | 15 | `Auction.Active / Timer1.Tag` |

![Auction lifecycle](../../svg/economy/auction-lifecycle.svg)

```mermaid
stateDiagram-v2
    state "No auction" as s0
    state "Waiting for news" as s1
    state "Begin auction" as s2
    state "Window open, idle" as s3
    state "Bidding" as s4
    state "Computer resolution" as s5
    state "Settle" as s6
    state "any state" as any_state
    [*] --> s0
    s0 --> s0: schedule [lanMatch != 0]
    s0 --> s1: schedule [lanMatch == 0]
    s1 --> s1: timer2 [speechOpen != 0]
    s1 --> s2: timer2 [speechOpen == 0]
    s2 --> s5: [selector == 21 && computerOnly != 0]
    s2 --> s3: [!(selector == 21 && computerOnly != 0) && start…]
    s2 --> s4: [!(selector == 21 && computerOnly != 0) && start…]
    s3 --> s4: start-pressed
    s3 --> s5: pass
    s4 --> s5: pass
    any_state --> s5: close-box
    any_state --> s5: escape
    s4 --> s6: sold
    s5 --> s0
    s6 --> s0
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| No auction |  | initial | Nothing scheduled. |  |
| Waiting for news |  | normal | ScheduleAuction stored the start price and selector and enabled Timer2. |  |
| Begin auction |  | choice | BeginAuction sets the bid limits via BAUEN.InitializeAuctionBidLimits. |  |
| Window open, idle |  | normal | The window shows the lot; with the start button option bidding has not begun. |  |
| Bidding |  | normal | Rivals and the player raise the bid in 5% steps. | [Auction bidding and hammer](auction-hammer.md) |
| Computer resolution |  | normal | ResolveAuctionWithComputerBid lets a random rival with a high enough limit buy the lot. | [Auction settlement](auction-settlement.md) |
| Settle |  | normal | SettleWinningAuctionBid charges the winner and applies the lot. | [Auction settlement](auction-settlement.md) |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | No auction | schedule | `lanMatch != 0` | No auction | PLUS (experimental): auctions are skipped in a LAN match. |  |  | [`AUKTION.PAS:262`](../../../../src/main/AUKTION.PAS#L262) |
| 1 | No auction | schedule | `lanMatch == 0` | Waiting for news | Start price and selector stored; Timer2 enabled. |  | `ScheduleAuction` | [`AUKTION.PAS:267`](../../../../src/main/AUKTION.PAS#L267) |
| 2 | Waiting for news | timer2 | `speechOpen != 0` | Waiting for news | The news speech is still open; keep waiting. |  |  | [`AUKTION.PAS:651`](../../../../src/main/AUKTION.PAS#L651) |
| 3 | Waiting for news | timer2 | `speechOpen == 0` | Begin auction | Speech done: Timer2 stops and BeginAuction runs. |  | `BeginAuction` | [`AUKTION.PAS:654`](../../../../src/main/AUKTION.PAS#L654) |
| 4 | Begin auction | automatic | `selector == 21 && computerOnly != 0` | Computer resolution | Resort sale among computer owners: no window. |  | `ResolveAuctionWithComputerBid` | [`AUKTION.PAS:435`](../../../../src/main/AUKTION.PAS#L435) |
| 5 | Begin auction | automatic | `!(selector == 21 && computerOnly != 0) && startButton != 0` | Window open, idle | Window opens idle under the start button option; game animation pauses and other windows are disabled. | `active = 0`<br>`closedTag = 0` | `SCHIRM.PauseMainAnimationTimer` `DATEN.SaveAndDisableOtherWindows` | [`AUKTION.PAS:521`](../../../../src/main/AUKTION.PAS#L521) |
| 6 | Begin auction | automatic | `!(selector == 21 && computerOnly != 0) && startButton == 0` | Bidding | Window opens with bidding already running. | `active = 1`<br>`closedTag = 0` | `SCHIRM.PauseMainAnimationTimer` `DATEN.SaveAndDisableOtherWindows` | [`AUKTION.PAS:531`](../../../../src/main/AUKTION.PAS#L531) |
| 7 | Window open, idle | start-pressed |  | Bidding | The player starts the auction. | `active = 1` |  | [`AUKTION.PAS:880`](../../../../src/main/AUKTION.PAS#L880) |
| 8 | Window open, idle | pass |  | Computer resolution | Pass before starting: the computer resolves and the window closes on release. | `closedTag = 1` | `ResolveAuctionWithComputerBid` `CloseAuctionWindow` | [`AUKTION.PAS:866`](../../../../src/main/AUKTION.PAS#L866) |
| 9 | Bidding | pass |  | Computer resolution | Pass: computer bidders resolve; mouse-up closes the window. | `closedTag = 1` | `ResolveAuctionWithComputerBid` `CloseAuctionWindow` | [`AUKTION.PAS:866`](../../../../src/main/AUKTION.PAS#L866) |
| 10 | any state | close-box |  | Computer resolution | Close box: mouse-down resolves, mouse-up closes when still open. | `closedTag = 1` | `ResolveAuctionWithComputerBid` `CloseAuctionWindow` | [`AUKTION.PAS:733`](../../../../src/main/AUKTION.PAS#L733) |
| 11 | any state | escape |  | Computer resolution | Keyboard close: the window closes first, then the computer resolves. | `closedTag = 1` | `CloseAuctionWindow` `ResolveAuctionWithComputerBid` | [`AUKTION.PAS:1000`](../../../../src/main/AUKTION.PAS#L1000) |
| 12 | Bidding | sold |  | Settle | Timer1 fires after the third hammer stroke: the window closes if open and the high bidder pays. | `closedTag = 1` | `CloseAuctionWindow` `SettleWinningAuctionBid` | [`AUKTION.PAS:643`](../../../../src/main/AUKTION.PAS#L643) |
| 13 | Computer resolution | automatic |  | No auction | Resolution done; animation resumes after CloseAuctionWindow. |  | `SCHIRM.ResumeMainAnimationTimer` | [`AUKTION.PAS:427`](../../../../src/main/AUKTION.PAS#L427) |
| 14 | Settle | automatic |  | No auction | Settlement done. |  |  | [`AUKTION.PAS:393`](../../../../src/main/AUKTION.PAS#L393) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `schedule` | Auction scheduled | A timed event in TIMEEVNT calls ScheduleAuction with a selector and start price. |
| `timer2` | Timer2 tick | The scheduling timer fires while an auction waits to open. |
| `start-pressed` | Start pressed | The player releases the start button (region 3) or presses Enter (MAIN only) on an idle window. |
| `pass` | Pass | The player presses the pass button (region 4); the computer bidders resolve the lot. |
| `close-box` | Close box | The player clicks the title close box (region 6). |
| `escape` | Escape, Space or Alt+F4 | Keyboard close: CloseAuctionWindow then ResolveAuctionWithComputerBid. |
| `sold` | Hammer falls | Timer3 reached phase 3 and Timer1 fired. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `selector` | input | int | 0 |  | Auction.Selector: what is auctioned (21 resort sale, 22 bankrupt rival, others landmarks such as 10 Stonehenge). |
| `computerOnly` | input | bool | 0 | 0..1 | For selector 21: TimedEventTable[BuildingAuctionEventIndex].FirstNamePair = 1, a sale among computer resorts only. |
| `speechOpen` | input | bool | 0 | 0..1 | MAP.NewsSpeechOpen: the news speaker is still talking. |
| `startButton` | input | bool | 0 | 0..1 | DATEN.GameFeatureFlags.AuctionStartPrompt: the window opens idle and needs the start button before rivals bid. |
| `active` | output | bool | 0 | 0..1 | Auction.Active: bidding runs and Timer3 animates it. |
| `closedTag` | output | bool | 1 | 0..1 | Timer1.Tag: 0 while the window is open, 1 after CloseAuctionWindow. |
| `lanMatch` | input | bool | 0 | 0..1 | PLUS builds only: a LAN match is running. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `ScheduleAuction` | Object Pascal source |  | [`AUKTION.PAS`](../../../../src/main/AUKTION.PAS) |
| `TAuktionsform.Timer2Timer` | Object Pascal source |  | [`AUKTION.PAS`](../../../../src/main/AUKTION.PAS) |
| `BeginAuction` | Object Pascal source |  | [`AUKTION.PAS`](../../../../src/main/AUKTION.PAS) |
| `CloseAuctionWindow` | Object Pascal source |  | [`AUKTION.PAS`](../../../../src/main/AUKTION.PAS) |
| `ResolveAuctionWithComputerBid` | Object Pascal source |  | [`AUKTION.PAS`](../../../../src/main/AUKTION.PAS) |
| `TAuktionsform.Timer1Timer` | Object Pascal source |  | [`AUKTION.PAS`](../../../../src/main/AUKTION.PAS) |
| `TAuktionsform.knopfimageMouseDown` | Object Pascal source |  | [`AUKTION.PAS`](../../../../src/main/AUKTION.PAS) |
| `TAuktionsform.knopfimageMouseUp` | Object Pascal source |  | [`AUKTION.PAS`](../../../../src/main/AUKTION.PAS) |
| `TAuktionsform.leisteMouseDown` | Object Pascal source |  | [`AUKTION.PAS`](../../../../src/main/AUKTION.PAS) |
| `TAuktionsform.leisteMouseUp` | Object Pascal source |  | [`AUKTION.PAS`](../../../../src/main/AUKTION.PAS) |
| `TAuktionsform.FormKeyDown` | Object Pascal source |  | [`AUKTION.PAS`](../../../../src/main/AUKTION.PAS) |
| `SettleWinningAuctionBid` | Object Pascal source |  | [`AUKTION.PAS`](../../../../src/main/AUKTION.PAS) |

## Sub-machines

- [Auction bidding and hammer](auction-hammer.md) · Timer3 drives the bidding: rivals with a higher limit bid at random, each bid raises the price 5% and resets the hammer, and after a quiet spell Random(20) advances the going-once, going-twice, sold strokes with sounds 26 to 28.
- [Auction settlement](auction-settlement.md) · ResolveAuctionWithComputerBid tries up to 101 random rival offers when any rival limit beats the price; SettleWinningAuctionBid charges the winner, books the player's cost under investments and applies the lot by selector: a landmark or sponsorship, a resort changing owner, or a bankrupt rival bought out.

## Findings

Differences between the shipped program and the recovered Pascal source.

- Escape, Space, or Alt+F4 during the hammer delay settles the lot twice (AUKTION.PAS:642, 1000): CloseAuctionWindow sets Timer1.Tag := 1 without disabling Timer1, so ResolveAuctionWithComputerBid settles once and Timer1Timer settles again.

## Notes

- The pass and close-box buttons call ResolveAuctionWithComputerBid on mouse-down and CloseAuctionWindow on mouse-up, so the lot can go to a rival even if the player releases outside the button.
- Timer1Timer always calls SettleWinningAuctionBid; CloseAuctionWindow sets Timer1.Tag := 1 (AUKTION.PAS:175) and disables Timer3, never Timer1. FormKeyDown (AUKTION.PAS:1000) handles Escape, Space and Alt+F4 without checking Timer1.Enabled (unlike knopfimageMouseDown), calling CloseAuctionWindow and ResolveAuctionWithComputerBid; when Timer1 subsequently fires, it skips CloseAuctionWindow (Tag = 1) and calls SettleWinningAuctionBid a second time on the updated Auction.Bidder and Auction.Amounts[0].
- ResolveAuctionWithComputerBid: Win16 sets Attempt := 100 to stop its loop, WIN32 (experimental) uses Break, because Win32 Delphi forbids assigning the loop variable.
- Bid window scaling under {$IFDEF HD} is experimental only.
- The expanded German game (ERWEITERT) draws a rival's bid budget in 20 steps instead of 1000 (BAUEN.PAS:152).
