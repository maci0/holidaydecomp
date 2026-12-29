# Company bank loan

Generated from [`data/objects/company-loan.json`](../../data/objects/company-loan.json). Do not edit.

[Atlas](../../README.md) / [objects](README.md) / [Holiday Island](../app/holiday-island.md) / [Island objects and events](objects-overview.md)

A holiday company's bank loan. The player (finance window) or the AI takes or repays one AILoanStep at a time; the loan is capped by FinanceTerms.LoanLimit and the per-period interest charge is recomputed from the balance after every change.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/company-loan) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/company-loan)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 2 (Feature) | 2 | 5 | `Loans.Balances[Actor] (0 = no loan)` |

![Company bank loan](../../svg/objects/company-loan.svg)

```mermaid
stateDiagram-v2
    state "No loan" as s0
    state "In debt" as s1
    state "any state" as any_state
    [*] --> s0
    any_state --> s1: take [loan_limit - amount ≥ loan]
    any_state --> any_state: take
    s1 --> s0: repay [(finance_frozen ? 100000000 ∶ balance) ≥ amoun…]
    s1 --> s1: repay [(finance_frozen ? 100000000 ∶ balance) ≥ amount]
    any_state --> any_state: repay
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| No loan |  | initial | The company owes the bank nothing and pays no interest. |  |
| In debt |  | normal | A loan is outstanding and interest is charged each period. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | any state | take | `loan_limit - amount >= loan` | In debt | The bank grants the step: cash and loan both rise and the interest charge is recomputed. | `balance = finance_frozen ? balance : balance + amount`<br>`loan = loan + amount`<br>`charge = ((loan / 24) * charge_factor) / 50` | `AdjustActorBalance` `AdjustActorLoanBalance` | [`WORLDOBJ.PAS:201`](../../../../src/main/WORLDOBJ.PAS#L201) |
| 1 | any state | take |  | same state | Over the limit: the bank refuses and the refusal flag is set. | `refused = 1` |  | [`WORLDOBJ.PAS:207`](../../../../src/main/WORLDOBJ.PAS#L207) |
| 2 | In debt | repay | `(finance_frozen ? 100000000 : balance) >= amount && loan - amount <= 0` | No loan | The last of the loan is paid. The loan clamps at 0 even if the step was larger. AI companies on difficulty 1 or 2 get part of the payment back. | `balance = finance_frozen ? balance : balance - amount + (is_ai ? (difficulty == 1 ? amount / 6 : (difficulty == 2 ? amount / 3 : 0)) : 0)`<br>`loan = 0`<br>`charge = 0`<br>`refused = 0` | `AdjustActorBalance` `AdjustActorLoanBalance` | [`WORLDOBJ.PAS:215`](../../../../src/main/WORLDOBJ.PAS#L215) |
| 3 | In debt | repay | `(finance_frozen ? 100000000 : balance) >= amount` | In debt | A partial repayment lowers the loan and its interest. | `balance = finance_frozen ? balance : balance - amount + (is_ai ? (difficulty == 1 ? amount / 6 : (difficulty == 2 ? amount / 3 : 0)) : 0)`<br>`loan = loan - amount`<br>`charge = ((loan / 24) * charge_factor) / 50`<br>`refused = 0` | `AdjustActorBalance` `AdjustActorLoanBalance` | [`WORLDOBJ.PAS:217`](../../../../src/main/WORLDOBJ.PAS#L217) |
| 4 | any state | repay |  | same state | Not enough cash, or no loan to repay: nothing happens. |  |  | [`WORLDOBJ.PAS:215`](../../../../src/main/WORLDOBJ.PAS#L215) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `take` | TryTakeActorLoan | The company asks the bank for another loan step. |
| `repay` | TryRepayActorLoan | The company pays one step back. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `amount` | input | int | 100000 | 1.. | Requested step, MAP.FinanceTerms.AILoanStep for both the finance window (GELDMENU.PAS:346) and the AI (BAUEN.PAS:1276). |
| `loan_limit` | input | int | 1000000 | 0.. | MAP.FinanceTerms.LoanLimit: the largest total loan the bank grants. |
| `charge_factor` | input | int | 5 | 0.. | MAP.FinanceTerms.LoanChargeFactor used in the interest formula. |
| `is_ai` | input | bool | 0 |  | The company is a computer opponent (Actor > 1 in retail; not IsHumanCompany in the experimental PLUS build). |
| `difficulty` | input | int | 0 | 0..2 | DATEN.EconomyDifficulty. Values 1 and 2 hand AI companies back a sixth or a third of every debit. |
| `finance_frozen` | input | bool | 0 |  | DATEN.OwnerColorState.EndingAndFinanceFlags[0] <> 0: the game is ending, AdjustActorBalance does nothing and GetActorBalance reports 100000000. |
| `balance` | output | int | 50000 |  | Balances[Actor]: the company's cash, shown in the info bar for the active company. |
| `loan` | output | int | 0 | 0.. | Loans.Balances[Actor]: outstanding loan, never below 0. |
| `charge` | output | int | 0 |  | LoanCharges.Charges[Actor] = ((loan div 24) * LoanChargeFactor) div 50, the interest booked per period. |
| `refused` | output | bool | 0 |  | LoanRequestFlags[Actor]: set when the bank refused a loan; cleared by a successful repayment. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TryTakeActorLoan` | Object Pascal source |  | [`WORLDOBJ.PAS`](../../../../src/main/WORLDOBJ.PAS) |
| `TryRepayActorLoan` | Object Pascal source |  | [`WORLDOBJ.PAS`](../../../../src/main/WORLDOBJ.PAS) |
| `AdjustActorLoanBalance` | Object Pascal source |  | [`WORLDOBJ.PAS`](../../../../src/main/WORLDOBJ.PAS) |
| `AdjustActorBalance` | Object Pascal source |  | [`WORLDOBJ.PAS`](../../../../src/main/WORLDOBJ.PAS) |
| `GetActorBalance` | Object Pascal source |  | [`WORLDOBJ.PAS`](../../../../src/main/WORLDOBJ.PAS) |

## Notes

- AdjustActorBalance saturates at MaxLongInt and MinLongInt (WORLDOBJ.PAS:129); the simulator does not model the saturation.
- The difficulty refund in AdjustActorBalance (WORLDOBJ.PAS:146) applies to every negative amount for AI companies, so an AI repaying a loan on EconomyDifficultyNormal (1, refunds Amount div 6) or EconomyDifficultyHard (2, refunds Amount div 3; 0 is EconomyDifficultyEasy with no refund, DATEN.PAS:43-45) keeps part of the cash while the loan drops by the full step.
- While finance_frozen is set the loan still changes but the cash does not (WORLDOBJ.PAS:124), and GetActorBalance reports 100000000 so repayment always passes the cash check.
- Retail uses Actor > 1 for the AI test; the experimental PLUS build uses not IsHumanCompany(Actor).
