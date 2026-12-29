# Scenario outcome check

Generated from [`data/economy/scenario-outcome-check.json`](../../data/economy/scenario-outcome-check.json). Do not edit.

[Atlas](../../README.md) / [economy](README.md) / [Holiday Island](../app/holiday-island.md) / [Holiday Island economy overview](economy-overview.md) / [Accounting tick](accounting-tick.md)

Once a year (January, Tick 5) CheckScenarioOutcome tests the scenario's win condition, then its loss condition. A win may record a high score; either outcome plays the ending movie.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/scenario-outcome-check) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/scenario-outcome-check)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 3 (Component) | 7 | 10 |  |

![Scenario outcome check](../../svg/economy/scenario-outcome-check.svg)

```mermaid
stateDiagram-v2
    state "Check" as s0
    state "LAN outcome (experimental)" as s1
    state "Win test" as s2
    state "Record high score" as s3
    state "Ending movie" as s4
    state "Game continues" as s5
    state "Outcome shown" as s6
    [*] --> s0
    s0 --> s1: [lanMatch != 0]
    s1 --> s5
    s0 --> s2: [lanMatch == 0 && decided == 0]
    s0 --> s5: [lanMatch == 0 && decided != 0]
    s2 --> s3: [won != 0 && scoreEligible != 0]
    s2 --> s4: [won != 0 && scoreEligible == 0]
    s3 --> s4
    s2 --> s4: [won == 0 && lost != 0]
    s2 --> s5: [won == 0 && lost == 0]
    s4 --> s6
    s5 --> [*]
    s6 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Check |  | initial, choice | CheckScenarioOutcome entered. |  |
| LAN outcome (experimental) |  | normal | DecideLanOutcome compares year, both companies' net worth, loan limit and previous totals; ShowLanOutcome when decided. |  |
| Win test |  | choice | Runs only while the scenario is undecided. |  |
| Record high score |  | normal | Rating from ComputePlayerRatingScore; RecordCurrentHighScore stores name, date and net worth. |  |
| Ending movie |  | normal | SCHLUSS.ShowGameOutcomeMovie plays the win or loss ending. |  |
| Game continues |  | final | No outcome this year. |  |
| Outcome shown |  | final | The ending sequence took over. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Check | automatic | `lanMatch != 0` | LAN outcome (experimental) | LAN match: the shared outcome logic decides instead. |  | `DecideLanOutcome` `LANGAME.ShowLanOutcome` | [`ABRECHNE.PAS:327`](../../../../src/main/ABRECHNE.PAS#L327) |
| 1 | LAN outcome (experimental) | automatic |  | Game continues | Exit after the LAN decision. |  |  | [`ABRECHNE.PAS:337`](../../../../src/main/ABRECHNE.PAS#L337) |
| 2 | Check | automatic | `lanMatch == 0 && decided == 0` | Win test | Retail path: the scenario was not won before. |  |  | [`ABRECHNE.PAS:340`](../../../../src/main/ABRECHNE.PAS#L340) |
| 3 | Check | automatic | `lanMatch == 0 && decided != 0` | Game continues | Already won: nothing to check. |  |  | [`ABRECHNE.PAS:340`](../../../../src/main/ABRECHNE.PAS#L340) |
| 4 | Win test | automatic | `won != 0 && scoreEligible != 0` | Record high score | Won and eligible for the high score list. | `decided = 1`<br>`highScoreRecorded = 1` | `HasPlayerWonScenario` `DATEN.ComputePlayerRatingScore` `HIGHSCOR.RecordCurrentHighScore` | [`ABRECHNE.PAS:344`](../../../../src/main/ABRECHNE.PAS#L344) |
| 5 | Win test | automatic | `won != 0 && scoreEligible == 0` | Ending movie | Won without high score eligibility. | `decided = 1`<br>`highScoreRecorded = 0` |  | [`ABRECHNE.PAS:355`](../../../../src/main/ABRECHNE.PAS#L355) |
| 6 | Record high score | automatic |  | Ending movie | Play the winning ending. |  | `SCHLUSS.ShowGameOutcomeMovie` | [`ABRECHNE.PAS:358`](../../../../src/main/ABRECHNE.PAS#L358) |
| 7 | Win test | automatic | `won == 0 && lost != 0` | Ending movie | Lost: decided stays 0, no score. | `decided = 0`<br>`highScoreRecorded = 0` | `HasPlayerLostScenario` `SCHLUSS.ShowGameOutcomeMovie` | [`ABRECHNE.PAS:360`](../../../../src/main/ABRECHNE.PAS#L360) |
| 8 | Win test | automatic | `won == 0 && lost == 0` | Game continues | Neither won nor lost this year. |  |  | [`ABRECHNE.PAS:360`](../../../../src/main/ABRECHNE.PAS#L360) |
| 9 | Ending movie | automatic |  | Outcome shown | The ending screen owns the game from here. |  |  | [`ABRECHNE.PAS:365`](../../../../src/main/ABRECHNE.PAS#L365) |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `decided` | output | bool | 0 | 0..1 | DATEN.OwnerColorState.EndingAndFinanceFlags[1]: 1 after the scenario was won; while 1 no further check runs. |
| `won` | input | bool | 0 | 0..1 | Result of HasPlayerWonScenario for the active scenario (ScenarioStateFlags.ActiveScenarioIndex). |
| `lost` | input | bool | 0 | 0..1 | Result of HasPlayerLostScenario: a year limit or the player's bankruptcy, by scenario. |
| `scoreEligible` | input | bool | 1 | 0..1 | ScenarioStateFlags.CheatUsed = 0 and OwnerColorState.EndingAndFinanceFlags[0] = 0: the game qualifies for the high score list. |
| `highScoreRecorded` | output | bool | 0 | 0..1 | Score.HasRecordedHighScore shown by the ending screen. |
| `lanMatch` | input | bool | 0 | 0..1 | PLUS builds only: a LAN match is running. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `CheckScenarioOutcome` | Object Pascal source |  | [`ABRECHNE.PAS`](../../../../src/main/ABRECHNE.PAS) |
| `HasPlayerWonScenario` | Object Pascal source |  | [`ABRECHNE.PAS`](../../../../src/main/ABRECHNE.PAS) |
| `HasPlayerLostScenario` | Object Pascal source |  | [`ABRECHNE.PAS`](../../../../src/main/ABRECHNE.PAS) |
| `IsActorNewlyBankrupt` | Object Pascal source |  | [`ABRECHNE.PAS`](../../../../src/main/ABRECHNE.PAS) |

## Notes

- Win conditions by ScenarioStateFlags.ActiveScenarioIndex (HasPlayerWonScenario, ABRECHNE.PAS:210): 0 year 2056; 1 net worth >= 50000000; 2 recent finance history sum >= 120000; 3 all seven rivals bankrupt and the player not; 4 class-zero counts above fee 320 >= 4000; 5 surf rental quantity >= 4000; 6 history sum >= 12000 and weighted region score > 70; 7 year >= 2001 or net worth >= 1000000. EXPANDED adds 8..13.
- Loss conditions (HasPlayerLostScenario, ABRECHNE.PAS:254): a fixed year (2017, 2027, 2007, ...) or, for 0, 7 and EXPANDED 10 and 12, the player's bankruptcy (net worth below -LoanLimit and a negative previous-year total), which also sets BankruptcyEventIssuedBytes[1].
- Scenario 0 (free play) wins only in 2056; its loss is bankruptcy.
- The LAN branch is PLUS only (experimental).
