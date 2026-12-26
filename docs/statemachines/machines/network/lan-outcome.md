# LAN match outcome

Generated from [`data/network/lan-outcome.json`](../../data/network/lan-outcome.json). Do not edit.

[Atlas](../../README.md) / [network](README.md) / [Holiday Island](../app/holiday-island.md) / [LAN multiplayer](network-overview.md) (Plus only)

At the victory year the match compares net worth. Earlier years end only on sustained bankruptcy.

**Plus only.**

[Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/lan-outcome)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| dispatcher | 2 (Feature) | 8 | 10 |  |

![LAN match outcome](../../svg/network/lan-outcome.svg)

```mermaid
stateDiagram-v2
    direction LR
    state "Ready" as s0
    state "Rule" as s1
    state "Worth" as s2
    state "Bankruptcy" as s3
    state "First wins" as s4
    state "Second wins" as s5
    state "Draw" as s6
    state "In progress" as s7
    [*] --> s0
    s0 --> s1: evaluate
    s1 --> s2: [Year ≥ 2056]
    s1 --> s3: [Year ＜ 2056]
    s2 --> s4: [FirstWorth ＞ SecondWorth]
    s2 --> s5: [SecondWorth ＞ FirstWorth]
    s2 --> s6: [FirstWorth == SecondWorth]
    s3 --> s6: [FirstBankrupt && SecondBankrupt]
    s3 --> s5: [FirstBankrupt && !SecondBankrupt]
    s3 --> s4: [!FirstBankrupt && SecondBankrupt]
    s3 --> s7: [!FirstBankrupt && !SecondBankrupt]
    s4 --> [*]
    s5 --> [*]
    s6 --> [*]
    s7 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Ready |  | initial | The game supplies year and company finances. |  |
| Rule |  | choice | The calendar year selects a victory or bankruptcy comparison. |  |
| Worth |  | choice | The calendar has reached the net-worth victory year. |  |
| Bankruptcy |  | choice | The current worth and prior totals determine bankruptcy. |  |
| First wins |  | final | Company one wins the match. |  |
| Second wins |  | final | Company two wins the match. |  |
| Draw |  | final | The match ends without a winning company. |  |
| In progress |  | final | The match continues with no outcome. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ready | evaluate |  | Rule | Evaluate the calendar cutoff before the bankruptcy rules. |  |  | [`LANSTATE.PAS:39`](../../../../src/plus/lan/LANSTATE.PAS#L39) |
| 1 | Rule | automatic | `Year >= 2056` | Worth | At year 2056 or later compare net worth. |  |  | [`LANSTATE.PAS:39`](../../../../src/plus/lan/LANSTATE.PAS#L39) |
| 2 | Rule | automatic | `Year < 2056` | Bankruptcy | Compute bankruptcy from worth below the loan threshold and a negative prior total. | `FirstBankrupt = FirstWorth < -LoanLimit && FirstPreviousTotal < 0`<br>`SecondBankrupt = SecondWorth < -LoanLimit && SecondPreviousTotal < 0` |  | [`LANSTATE.PAS:45`](../../../../src/plus/lan/LANSTATE.PAS#L45) |
| 3 | Worth | automatic | `FirstWorth > SecondWorth` | First wins | Award victory to the first company for greater net worth. | `Outcome = 1`<br>returns `1` |  | [`LANSTATE.PAS:40`](../../../../src/plus/lan/LANSTATE.PAS#L40) |
| 4 | Worth | automatic | `SecondWorth > FirstWorth` | Second wins | Award victory to the second company for greater net worth. | `Outcome = 2`<br>returns `2` |  | [`LANSTATE.PAS:41`](../../../../src/plus/lan/LANSTATE.PAS#L41) |
| 5 | Worth | automatic | `FirstWorth == SecondWorth` | Draw | End the match in a draw when net worth is tied. | `Outcome = 3`<br>returns `3` |  | [`LANSTATE.PAS:42`](../../../../src/plus/lan/LANSTATE.PAS#L42) |
| 6 | Bankruptcy | automatic | `FirstBankrupt && SecondBankrupt` | Draw | End the match in a draw when both companies are bankrupt. | `Outcome = 3`<br>returns `3` |  | [`LANSTATE.PAS:47`](../../../../src/plus/lan/LANSTATE.PAS#L47) |
| 7 | Bankruptcy | automatic | `FirstBankrupt && !SecondBankrupt` | Second wins | Award victory to company two when only company one is bankrupt. | `Outcome = 2`<br>returns `2` |  | [`LANSTATE.PAS:48`](../../../../src/plus/lan/LANSTATE.PAS#L48) |
| 8 | Bankruptcy | automatic | `!FirstBankrupt && SecondBankrupt` | First wins | Award victory to company one when only company two is bankrupt. | `Outcome = 1`<br>returns `1` |  | [`LANSTATE.PAS:49`](../../../../src/plus/lan/LANSTATE.PAS#L49) |
| 9 | Bankruptcy | automatic | `!FirstBankrupt && !SecondBankrupt` | In progress | Continue play when neither company is bankrupt. | `Outcome = 0`<br>returns `0` |  | [`LANSTATE.PAS:50`](../../../../src/plus/lan/LANSTATE.PAS#L50) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `evaluate` | Evaluate | The game requests a match outcome from the current finances. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `Year` | input | int | 2056 |  | Calendar year used to choose the victory rule. |
| `FirstWorth` | input | int | 0 |  | Net worth of the first company. |
| `SecondWorth` | input | int | 0 |  | Net worth of the second company. |
| `LoanLimit` | input | int | 100 |  | Positive loan limit used as the bankruptcy threshold. |
| `FirstPreviousTotal` | input | int | 0 |  | Previous-period total of the first company. |
| `SecondPreviousTotal` | input | int | 0 |  | Previous-period total of the second company. |
| `Outcome` | output | int | 0 |  | Outcome byte returned by the rule. |
| `FirstBankrupt` | internal | bool | 0 |  | Whether the first company meets both bankruptcy tests. |
| `SecondBankrupt` | internal | bool | 0 |  | Whether the second company meets both bankruptcy tests. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `DecideCoopOutcome` | Object Pascal source |  | [`LANSTATE.PAS`](../../../../src/plus/lan/LANSTATE.PAS) |
| `DecideLanOutcome` | Object Pascal source |  | [`LANSTATE.PAS`](../../../../src/plus/lan/LANSTATE.PAS) |
| `ShowLanOutcome` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/plus/lan/LANGAME.PAS) |
| `CheckScenarioOutcome` | Object Pascal source |  | [`ABRECHNE.PAS`](../../../../src/main/ABRECHNE.PAS) |

## Notes

- Experimental atlas of the multiplayer source.
- Players who share a company use DecideCoopOutcome instead: they lose when bankrupt, and in year 2056 they win if no rival is worth more. CloseBankruptRivals ends a bankrupt computer rival without ending the match.
- Net worth and the previous-period totals are inputs supplied by the caller. This model covers one evaluation.
