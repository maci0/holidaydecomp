# economy state machines

Generated. Do not edit.

[Atlas](../../README.md) · [Coverage](../../coverage.md)

12 machines, 80 states, 163 transitions. 3 of 3 source files ruled on.

## Hierarchy

- [Holiday Island economy overview](economy-overview.md) (dispatcher, level 1, 5 states)
  - [Accounting tick](accounting-tick.md) (fsm, level 2, 9 states)
    - [Annual accounting rollover](accounting-annual-rollover.md) (sequence, level 3, 6 states)
    - [Monthly accounting phases](accounting-month-phases.md) (dispatcher, level 3, 20 states)
      - [Rival bankruptcy and wealth milestones](rival-bankruptcy-watch.md) (fsm, level 4, 4 states)
    - [Scenario outcome check](scenario-outcome-check.md) (fsm, level 3, 7 states)
  - [Auction lifecycle](auction-lifecycle.md) (lifecycle, level 2, 7 states)
    - [Auction bidding and hammer](auction-hammer.md) (fsm, level 3, 5 states)
    - [Auction settlement](auction-settlement.md) (dispatcher, level 3, 9 states)
  - [Finance ledger and history](finance-ledger.md) (flags, level 2, 2 states)
  - [Finance window](finance-window.md) (fsm, level 2, 3 states)
    - [Finance actions tab](finance-actions.md) (fsm, level 3, 3 states)

## All machines

| Machine | Kind | Level | States | Transitions | Evidence | Summary |
| --- | --- | ---: | ---: | ---: | --- | --- |
| [Accounting tick](accounting-tick.md) | fsm | 2 | 9 | 14 | source | DispatchAccountingTick runs once per GameSpeedPeriod animation ticks. A calendar day change only advances construction countdowns; every other call increments the monthly Tick counter, resets it on day 1, runs the January rollover and scenario check, and hands Tick to RunAccountingPhase. |
| [Annual accounting rollover](accounting-annual-rollover.md) | sequence | 3 | 6 | 11 | source | On January 1 RunAnnualAccountingRollover moves this year's finance rows to last year, optionally opens the finance window on tab 1, charges renovation for buildings whose owner's renovation period divides the year, and raises the loan limit by difficulty. |
| [Auction bidding and hammer](auction-hammer.md) | fsm | 3 | 5 | 12 | source | Timer3 drives the bidding: rivals with a higher limit bid at random, each bid raises the price 5% and resets the hammer, and after a quiet spell Random(20) advances the going-once, going-twice, sold strokes with sounds 26 to 28. |
| [Auction lifecycle](auction-lifecycle.md) | lifecycle | 2 | 7 | 15 | source | A timed event schedules an auction for a landmark, a resort or a bankrupt rival. Timer2 waits until no news speech is open, then BeginAuction either resolves a computer-only resort sale or opens the auction window. Passing or closing hands the lot to the computer bidders; a hammer fall settles with the high bidder. |
| [Auction settlement](auction-settlement.md) | dispatcher | 3 | 9 | 15 | source | ResolveAuctionWithComputerBid tries up to 101 random rival offers when any rival limit beats the price; SettleWinningAuctionBid charges the winner, books the player's cost under investments and applies the lot by selector: a landmark or sponsorship, a resort changing owner, or a bankrupt rival bought out. |
| [Finance actions tab](finance-actions.md) | fsm | 3 | 3 | 12 | source | On tab 0 a button is pressed on mouse-down and acts on mouse-up only if the pointer is still over it: take or repay a loan step, step the renovation period forward or back, or move advertising between 0 and 7. In a LAN match (experimental) the action goes through ApplyLanFinanceAction or the guest command queue. |
| [Finance ledger and history](finance-ledger.md) | flags | 2 | 2 | 9 | source | AddFinanceAccountValue books amounts into the current year rows of the finance window; RollFinanceAccountValues moves them to the previous year at the new year; RecordFinanceHistorySample appends one point per month to four 120-sample ring buffers (cash minus loans, net worth, class-zero count, rating). |
| [Finance window](finance-window.md) | fsm | 2 | 3 | 10 | source | The Geldmenu window is hidden by height 0 and shown by OpenFinanceView. Six tabs (FinanceViewMode 0..5) switch by menu items 9..14, keys 1..6 and the arrow keys; dragging the title collapses the window to 16 pixels; the close item, Return, Escape or Alt+F4 close it. |
| [Holiday Island economy overview](economy-overview.md) | dispatcher | 1 | 5 | 8 | source | Money on the island: the accounting clock that books resort income and costs each month (ABRECHNE), auctions for landmarks and rival resorts (AUKTION), and the finance window with loans, advertising, renovation and history graphs (GELDMENU). |
| [Monthly accounting phases](accounting-month-phases.md) | dispatcher | 3 | 20 | 37 | source | RunAccountingPhase maps the monthly Tick to one step: clear the owner ledger, charge advertising and interest, score regions, settle two income halves, update ratings, watch for bankruptcy, adjust rival fees and prices and record history. Ticks without a label drive the rival builder. |
| [Rival bankruptcy and wealth milestones](rival-bankruptcy-watch.md) | fsm | 4 | 4 | 10 | source | At tick 100 each rival resort whose net worth fell below -LoanLimit gets a liquidation auction armed once; then the player's net worth arms the first of the 100000, 1000000 and 10000000 milestone news events still pending. |
| [Scenario outcome check](scenario-outcome-check.md) | fsm | 3 | 7 | 10 | source | Once a year (January, Tick 5) CheckScenarioOutcome tests the scenario's win condition, then its loss condition. A win may record a high score; either outcome plays the ending movie. |
