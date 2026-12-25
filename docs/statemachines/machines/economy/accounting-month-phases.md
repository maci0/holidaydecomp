# Monthly accounting phases

Generated from [`data/economy/accounting-month-phases.json`](../../data/economy/accounting-month-phases.json). Do not edit.

[Atlas](../../README.md) / [economy](README.md) / [Holiday Island](../app/holiday-island.md) / [Holiday Island economy overview](economy-overview.md) / [Accounting tick](accounting-tick.md)

RunAccountingPhase maps the monthly Tick to one step: clear the owner ledger, charge advertising and interest, score regions, settle two income halves, update ratings, watch for bankruptcy, adjust rival fees and prices and record history. Ticks without a label drive the rival builder.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/accounting-month-phases) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/accounting-month-phases)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| dispatcher | 3 (Component) | 20 | 37 | `Phase` |

![Monthly accounting phases](../../svg/economy/accounting-month-phases.svg)

```mermaid
stateDiagram-v2
    direction LR
    state "Select phase" as s0
    state "Clear ledger rows (tick 2)" as s1
    state "Advertising charge and loan interest (tick 4)" as s2
    state "Region and building scores (tick 6)" as s3
    state "First half rows (tick 26)" as s4
    state "Menu refresh (tick 29)" as s5
    state "Occupancy percent (tick 30)" as s6
    state "First half settlement (tick 32)" as s7
    state "Tourist statistics (tick 34)" as s8
    state "Second half rows (tick 74)" as s9
    state "Second half settlement (tick 78)" as s10
    state "Building decay (tick 80)" as s11
    state "Ratings (tick 88)" as s12
    state "Bankruptcy and wealth milestones (tick 100)" as s13
    state "Tourist origin adjustments (tick 120)" as s14
    state "Rival fee adjustment (tick 130)" as s15
    state "Rival price adjustment (tick 132)" as s16
    state "History sample (tick 139)" as s17
    state "Rival builder step" as s18
    state "Phase done" as s19
    [*] --> s0
    s0 --> s1: [phase == 2]
    s1 --> s19
    s0 --> s2: [phase == 4]
    s2 --> s19
    s0 --> s3: [phase ≥ 6 && phase ≤ 24 && phase % 2 == 0]
    s3 --> s19
    s0 --> s4: [phase == 26 || phase == 28]
    s4 --> s19
    s0 --> s5: [phase == 29 || phase == 71]
    s5 --> s19
    s0 --> s6: [phase == 30 || phase == 70]
    s6 --> s19
    s0 --> s7: [phase == 32]
    s7 --> s19
    s0 --> s8: [(phase ≥ 34 && phase ≤ 40 && phase % 2 == 0) …]
    s8 --> s19
    s0 --> s9: [phase == 74 || phase == 76]
    s9 --> s19
    s0 --> s10: [phase == 78]
    s10 --> s19
    s0 --> s11: [phase == 80 || phase == 82]
    s11 --> s19
    s0 --> s12: [phase ≥ 88 && phase ≤ 92 && phase % 2 == 0]
    s12 --> s19
    s0 --> s13: [phase == 100]
    s13 --> s19
    s0 --> s14: [phase == 120]
    s14 --> s19
    s0 --> s15: [phase == 130]
    s15 --> s19
    s0 --> s16: [phase == 132]
    s16 --> s19
    s0 --> s17: [phase == 139]
    s17 --> s19
    s0 --> s18: [!((phase == 2) || (phase == 4) || (phase ≥ 6 &…]
    s0 --> s19: [!((phase == 2) || (phase == 4) || (phase ≥ 6 &…]
    s18 --> s19
    s19 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Select phase |  | initial, choice | case Phase of in RunAccountingPhase. |  |
| Clear ledger rows (tick 2) |  | normal | Rows 0..11 of OwnerLedgerRows are zeroed for every resort owner. |  |
| Advertising charge and loan interest (tick 4) |  | normal | Row 8 takes the player's advertising charge, row 10 the loan interest (rivals pay a sixth); owners are charged and the finance rows 8, 10 and PeriodLast booked. |  |
| Region and building scores (tick 6) |  | normal | Ticks 6 to 24 (even) walk the regions and buildings to compute value ratio and weighted scores. |  |
| First half rows (tick 26) |  | normal | Ticks 26 and 28 fill ledger rows 0, 1, 4 and 5. |  |
| Menu refresh (tick 29) |  | normal | Ticks 29 and 71 call UBERMENU.RefreshMenu. |  |
| Occupancy percent (tick 30) |  | normal | Ticks 30 and 70 compute AllocatedQuantity * 100 div Capacity per building; 30 also redraws the map. |  |
| First half settlement (tick 32) |  | normal | Rows 0 + 1 minus 4 + 5 are credited to each owner, added to row 11 and booked to finance rows 0, 1, 4, 5. |  |
| Tourist statistics (tick 34) |  | normal | Ticks 34 to 40 and 50 to 68 (even), 57 and 72 update class counts and statistics vectors; 72 redraws the map. |  |
| Second half rows (tick 74) |  | normal | Ticks 74 and 76 fill ledger rows 2, 3, 6 and 7. |  |
| Second half settlement (tick 78) |  | normal | Rows 2 + 3 minus 6 + 7 are credited to each owner, added to row 11 and booked to finance rows 2, 3, 6, 7. |  |
| Building decay (tick 80) |  | normal | Ticks 80 and 82: each building with Condition > 0 loses one point when Random(100) is below its class decay probability. |  |
| Ratings (tick 88) |  | normal | Ticks 88, 90 and 92 total class values and blend each owner's rating toward the capacity and value-ratio scores. |  |
| Bankruptcy and wealth milestones (tick 100) |  | normal | Rival liquidation auctions and player wealth news are armed. | [Rival bankruptcy and wealth milestones](rival-bankruptcy-watch.md) |
| Tourist origin adjustments (tick 120) |  | normal | Road and water buildings nudge tourist origins with Random(2). |  |
| Rival fee adjustment (tick 130) |  | normal | Rival buildings full to capacity raise their fee, under-rated ones lower it. |  |
| Rival price adjustment (tick 132) |  | normal | Rival shops at full capacity raise prices, under-rated ones lower them. |  |
| History sample (tick 139) |  | normal | RecordFinanceHistorySample adds one point to the finance graphs. |  |
| Rival builder step |  | normal | Any tick without a case label: when ActorUpdateFlags[1] is set, BAUEN.StepNextActorTask advances the computer resorts' building work. |  |
| Phase done |  | final | RunAccountingPhase returned to DispatchAccountingTick. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Select phase | automatic | `phase == 2` | Clear ledger rows (tick 2) | Rows 0..11 of OwnerLedgerRows are zeroed for every resort owner. |  |  | [`ABRECHNE.PAS:1080`](../../../../src/main/ABRECHNE.PAS#L1080) |
| 1 | Clear ledger rows (tick 2) | automatic |  | Phase done | Clear ledger rows finished. |  |  | [`ABRECHNE.PAS:1080`](../../../../src/main/ABRECHNE.PAS#L1080) |
| 2 | Select phase | automatic | `phase == 4` | Advertising charge and loan interest (tick 4) | Row 8 takes the player's advertising charge, row 10 the loan interest (rivals pay a sixth); owners are charged and the finance rows 8, 10 and PeriodLast booked. |  | `ComputeActorCompanyCharge` `WORLDOBJ.GetActorLoanInterestCharge` `WORLDOBJ.AdjustActorBalance` `GELDMENU.AddFinanceAccountValue` | [`ABRECHNE.PAS:1096`](../../../../src/main/ABRECHNE.PAS#L1096) |
| 3 | Advertising charge and loan interest (tick 4) | automatic |  | Phase done | Advertising charge and loan interest finished. |  |  | [`ABRECHNE.PAS:1096`](../../../../src/main/ABRECHNE.PAS#L1096) |
| 4 | Select phase | automatic | `phase >= 6 && phase <= 24 && phase % 2 == 0` | Region and building scores (tick 6) | Ticks 6 to 24 (even) walk the regions and buildings to compute value ratio and weighted scores. |  |  | [`ABRECHNE.PAS:1135`](../../../../src/main/ABRECHNE.PAS#L1135) |
| 5 | Region and building scores (tick 6) | automatic |  | Phase done | Region and building scores finished. |  |  | [`ABRECHNE.PAS:1135`](../../../../src/main/ABRECHNE.PAS#L1135) |
| 6 | Select phase | automatic | `phase == 26 \|\| phase == 28` | First half rows (tick 26) | Ticks 26 and 28 fill ledger rows 0, 1, 4 and 5. |  |  | [`ABRECHNE.PAS:1310`](../../../../src/main/ABRECHNE.PAS#L1310) |
| 7 | First half rows (tick 26) | automatic |  | Phase done | First half rows finished. |  |  | [`ABRECHNE.PAS:1310`](../../../../src/main/ABRECHNE.PAS#L1310) |
| 8 | Select phase | automatic | `phase == 29 \|\| phase == 71` | Menu refresh (tick 29) | Ticks 29 and 71 call UBERMENU.RefreshMenu. |  |  | [`ABRECHNE.PAS:1340`](../../../../src/main/ABRECHNE.PAS#L1340) |
| 9 | Menu refresh (tick 29) | automatic |  | Phase done | Menu refresh finished. |  |  | [`ABRECHNE.PAS:1340`](../../../../src/main/ABRECHNE.PAS#L1340) |
| 10 | Select phase | automatic | `phase == 30 \|\| phase == 70` | Occupancy percent (tick 30) | Ticks 30 and 70 compute AllocatedQuantity * 100 div Capacity per building; 30 also redraws the map. |  |  | [`ABRECHNE.PAS:1341`](../../../../src/main/ABRECHNE.PAS#L1341) |
| 11 | Occupancy percent (tick 30) | automatic |  | Phase done | Occupancy percent finished. |  |  | [`ABRECHNE.PAS:1341`](../../../../src/main/ABRECHNE.PAS#L1341) |
| 12 | Select phase | automatic | `phase == 32` | First half settlement (tick 32) | Rows 0 + 1 minus 4 + 5 are credited to each owner, added to row 11 and booked to finance rows 0, 1, 4, 5. |  | `WORLDOBJ.AdjustActorBalance` `GELDMENU.AddFinanceAccountValue` `GELDMENU.RefreshFinanceTotalsIfVisible` | [`ABRECHNE.PAS:1368`](../../../../src/main/ABRECHNE.PAS#L1368) |
| 13 | First half settlement (tick 32) | automatic |  | Phase done | First half settlement finished. |  |  | [`ABRECHNE.PAS:1368`](../../../../src/main/ABRECHNE.PAS#L1368) |
| 14 | Select phase | automatic | `(phase >= 34 && phase <= 40 && phase % 2 == 0) \|\| (phase >= 50 && phase <= 68 && phase % 2 == 0) \|\| phase == 57 \|\| phase == 72` | Tourist statistics (tick 34) | Ticks 34 to 40 and 50 to 68 (even), 57 and 72 update class counts and statistics vectors; 72 redraws the map. |  |  | [`ABRECHNE.PAS:1394`](../../../../src/main/ABRECHNE.PAS#L1394) |
| 15 | Tourist statistics (tick 34) | automatic |  | Phase done | Tourist statistics finished. |  |  | [`ABRECHNE.PAS:1394`](../../../../src/main/ABRECHNE.PAS#L1394) |
| 16 | Select phase | automatic | `phase == 74 \|\| phase == 76` | Second half rows (tick 74) | Ticks 74 and 76 fill ledger rows 2, 3, 6 and 7. |  |  | [`ABRECHNE.PAS:1783`](../../../../src/main/ABRECHNE.PAS#L1783) |
| 17 | Second half rows (tick 74) | automatic |  | Phase done | Second half rows finished. |  |  | [`ABRECHNE.PAS:1783`](../../../../src/main/ABRECHNE.PAS#L1783) |
| 18 | Select phase | automatic | `phase == 78` | Second half settlement (tick 78) | Rows 2 + 3 minus 6 + 7 are credited to each owner, added to row 11 and booked to finance rows 2, 3, 6, 7. |  | `WORLDOBJ.AdjustActorBalance` `GELDMENU.AddFinanceAccountValue` `GELDMENU.RefreshFinanceTotalsIfVisible` | [`ABRECHNE.PAS:1815`](../../../../src/main/ABRECHNE.PAS#L1815) |
| 19 | Second half settlement (tick 78) | automatic |  | Phase done | Second half settlement finished. |  |  | [`ABRECHNE.PAS:1815`](../../../../src/main/ABRECHNE.PAS#L1815) |
| 20 | Select phase | automatic | `phase == 80 \|\| phase == 82` | Building decay (tick 80) | Ticks 80 and 82: each building with Condition > 0 loses one point when Random(100) is below its class decay probability. |  |  | [`ABRECHNE.PAS:1841`](../../../../src/main/ABRECHNE.PAS#L1841) |
| 21 | Building decay (tick 80) | automatic |  | Phase done | Building decay finished. |  |  | [`ABRECHNE.PAS:1841`](../../../../src/main/ABRECHNE.PAS#L1841) |
| 22 | Select phase | automatic | `phase >= 88 && phase <= 92 && phase % 2 == 0` | Ratings (tick 88) | Ticks 88, 90 and 92 total class values and blend each owner's rating toward the capacity and value-ratio scores. |  |  | [`ABRECHNE.PAS:1864`](../../../../src/main/ABRECHNE.PAS#L1864) |
| 23 | Ratings (tick 88) | automatic |  | Phase done | Ratings finished. |  |  | [`ABRECHNE.PAS:1864`](../../../../src/main/ABRECHNE.PAS#L1864) |
| 24 | Select phase | automatic | `phase == 100` | Bankruptcy and wealth milestones (tick 100) | Rival liquidation auctions and player wealth news are armed. |  | `IsActorNewlyBankrupt` `ArmTimedEvent` | [`ABRECHNE.PAS:1922`](../../../../src/main/ABRECHNE.PAS#L1922) |
| 25 | Bankruptcy and wealth milestones (tick 100) | automatic |  | Phase done | Bankruptcy and wealth milestones finished. |  |  | [`ABRECHNE.PAS:1922`](../../../../src/main/ABRECHNE.PAS#L1922) |
| 26 | Select phase | automatic | `phase == 120` | Tourist origin adjustments (tick 120) | Road and water buildings nudge tourist origins with Random(2). |  |  | [`ABRECHNE.PAS:1954`](../../../../src/main/ABRECHNE.PAS#L1954) |
| 27 | Tourist origin adjustments (tick 120) | automatic |  | Phase done | Tourist origin adjustments finished. |  |  | [`ABRECHNE.PAS:1954`](../../../../src/main/ABRECHNE.PAS#L1954) |
| 28 | Select phase | automatic | `phase == 130` | Rival fee adjustment (tick 130) | Rival buildings full to capacity raise their fee, under-rated ones lower it. |  | `DATEN.StepFeeUp` `DATEN.StepFeeDown` | [`ABRECHNE.PAS:1984`](../../../../src/main/ABRECHNE.PAS#L1984) |
| 29 | Rival fee adjustment (tick 130) | automatic |  | Phase done | Rival fee adjustment finished. |  |  | [`ABRECHNE.PAS:1984`](../../../../src/main/ABRECHNE.PAS#L1984) |
| 30 | Select phase | automatic | `phase == 132` | Rival price adjustment (tick 132) | Rival shops at full capacity raise prices, under-rated ones lower them. |  | `DATEN.StepPriceUp` `DATEN.StepPriceDown` | [`ABRECHNE.PAS:1998`](../../../../src/main/ABRECHNE.PAS#L1998) |
| 31 | Rival price adjustment (tick 132) | automatic |  | Phase done | Rival price adjustment finished. |  |  | [`ABRECHNE.PAS:1998`](../../../../src/main/ABRECHNE.PAS#L1998) |
| 32 | Select phase | automatic | `phase == 139` | History sample (tick 139) | RecordFinanceHistorySample adds one point to the finance graphs. |  | `GELDMENU.RecordFinanceHistorySample` `GELDMENU.RefreshFinanceTotalsIfVisible` | [`ABRECHNE.PAS:2012`](../../../../src/main/ABRECHNE.PAS#L2012) |
| 33 | History sample (tick 139) | automatic |  | Phase done | History sample finished. |  |  | [`ABRECHNE.PAS:2012`](../../../../src/main/ABRECHNE.PAS#L2012) |
| 34 | Select phase | automatic | `!((phase == 2) \|\| (phase == 4) \|\| (phase >= 6 && phase <= 24 && phase % 2 == 0) \|\| (phase == 26 \|\| phase == 28) \|\| (phase == 29 \|\| phase == 71) \|\| (phase == 30 \|\| phase == 70) \|\| (phase == 32) \|\| ((phase >= 34 && phase <= 40 && phase % 2 == 0) \|\| (phase >= 50 && phase <= 68 && phase % 2 == 0) \|\| phase == 57 \|\| phase == 72) \|\| (phase == 74 \|\| phase == 76) \|\| (phase == 78) \|\| (phase == 80 \|\| phase == 82) \|\| (phase >= 88 && phase <= 92 && phase % 2 == 0) \|\| (phase == 100) \|\| (phase == 120) \|\| (phase == 130) \|\| (phase == 132) \|\| (phase == 139)) && actorUpdate != 0` | Rival builder step | No case label matches: the else branch runs the rival builder. |  | `BAUEN.StepNextActorTask` | [`ABRECHNE.PAS:2018`](../../../../src/main/ABRECHNE.PAS#L2018) |
| 35 | Select phase | automatic | `!((phase == 2) \|\| (phase == 4) \|\| (phase >= 6 && phase <= 24 && phase % 2 == 0) \|\| (phase == 26 \|\| phase == 28) \|\| (phase == 29 \|\| phase == 71) \|\| (phase == 30 \|\| phase == 70) \|\| (phase == 32) \|\| ((phase >= 34 && phase <= 40 && phase % 2 == 0) \|\| (phase >= 50 && phase <= 68 && phase % 2 == 0) \|\| phase == 57 \|\| phase == 72) \|\| (phase == 74 \|\| phase == 76) \|\| (phase == 78) \|\| (phase == 80 \|\| phase == 82) \|\| (phase >= 88 && phase <= 92 && phase % 2 == 0) \|\| (phase == 100) \|\| (phase == 120) \|\| (phase == 130) \|\| (phase == 132) \|\| (phase == 139)) && actorUpdate == 0` | Phase done | No case label matches and rival updates are off. |  |  | [`ABRECHNE.PAS:2018`](../../../../src/main/ABRECHNE.PAS#L2018) |
| 36 | Rival builder step | automatic |  | Phase done | The rival builder step finished. |  |  | [`ABRECHNE.PAS:2019`](../../../../src/main/ABRECHNE.PAS#L2019) |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `phase` | input | int | 0 | 0..65535 | Tick value passed by DispatchAccountingTick; selects the case label. |
| `actorUpdate` | input | bool | 1 | 0..1 | DATEN.ActorUpdateFlags[1]: nonzero while computer resorts take building steps on idle ticks. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `RunAccountingPhase` | Object Pascal source |  | [`ABRECHNE.PAS`](../../../../src/main/ABRECHNE.PAS) |

## Sub-machines

- [Rival bankruptcy and wealth milestones](rival-bankruptcy-watch.md) · At tick 100 each rival resort whose net worth fell below -LoanLimit gets a liquidation auction armed once; then the player's net worth arms the first of the 100000, 1000000 and 10000000 milestone news events still pending.

## Notes

- Each state groups ticks with related bodies; exact per-tick effects inside a group (for example tick 24, whose loop body is an empty test kept for code generation) are not split out.
- Ledger rows: 0..7 income and cost halves, 8 advertising charge, 9 a period amount booked at tick 4, 10 loan interest, 11 the running settlement total.
- In MULTIPLAYER builds (experimental) tick 4 also charges the second human company and the finance bookings loop over LocalCompanyCount; tick 100 exits at once in a LAN match. Retail books only owner 1.
