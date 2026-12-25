# Finance actions tab

Generated from [`data/economy/finance-actions.json`](../../data/economy/finance-actions.json). Do not edit.

[Atlas](../../README.md) / [economy](README.md) / [Holiday Island](../app/holiday-island.md) / [Holiday Island economy overview](economy-overview.md) / [Finance window](finance-window.md)

On tab 0 a button is pressed on mouse-down and acts on mouse-up only if the pointer is still over it: take or repay a loan step, step the renovation period forward or back, or move advertising between 0 and 7. In a LAN match (experimental) the action goes through ApplyLanFinanceAction or the guest command queue.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/finance-actions) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/finance-actions)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 3 (Component) | 3 | 12 | `FinancePressedButton` |

![Finance actions tab](../../svg/economy/finance-actions.svg)

```mermaid
stateDiagram-v2
    state "No button pressed" as s0
    state "Button pressed" as s1
    state "Action applied" as s2
    [*] --> s0
    s0 --> s0: mouse-down [toggleHit != 0 && lanMatch == 0]
    s0 --> s1: mouse-down [(toggleHit == 0 || lanMatch != 0) && (hitButton…]
    s1 --> s2: mouse-up [stillOver == 0]
    s1 --> s2: mouse-up [stillOver != 0 && lanMatch != 0 && isGuest != 0]
    s1 --> s2: mouse-up [stillOver != 0 && lanMatch != 0 && isGuest == 0]
    s1 --> s2: mouse-up [stillOver != 0 && lanMatch == 0 && pressed == 23]
    s1 --> s2: mouse-up [stillOver != 0 && lanMatch == 0 && pressed == 24]
    s1 --> s2: mouse-up [stillOver != 0 && lanMatch == 0 && pressed == 18]
    s1 --> s2: mouse-up [stillOver != 0 && lanMatch == 0 && pressed == 19]
    s1 --> s2: mouse-up [stillOver != 0 && lanMatch == 0 && pressed == 20]
    s1 --> s2: mouse-up [stillOver != 0 && lanMatch == 0 && pressed == 21]
    s2 --> s0
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| No button pressed |  | initial | Tab 0 waits for a click. |  |
| Button pressed |  | normal | The button image is drawn pressed with sound 8. |  |
| Action applied |  | normal | Mouse-up handled with sound 10; the pressed state clears. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | No button pressed | mouse-down | `toggleHit != 0 && lanMatch == 0` | No button pressed | A value toggle consumed the click (retail, or outside a LAN match). |  |  | [`GELDMENU.PAS:297`](../../../../src/main/GELDMENU.PAS#L297) |
| 1 | No button pressed | mouse-down | `(toggleHit == 0 \|\| lanMatch != 0) && (hitButton == 23 \|\| hitButton == 24 \|\| (hitButton >= 18 && hitButton <= 21))` | Button pressed | Mouse-down on a tab-0 button. | `pressed = hitButton` | `DrawFinancePressedItem` | [`GELDMENU.PAS:305`](../../../../src/main/GELDMENU.PAS#L305) |
| 2 | Button pressed | mouse-up | `stillOver == 0` | Action applied | Released off the button: no action. | `pressed = 0` | `RestoreFinanceReleasedItem` | [`GELDMENU.PAS:418`](../../../../src/main/GELDMENU.PAS#L418) |
| 3 | Button pressed | mouse-up | `stillOver != 0 && lanMatch != 0 && isGuest != 0` | Action applied | MULTIPLAYER (experimental) guest: the action is queued for the host. | `pressed = 0` | `LANCMD.QueueFinanceAction` | [`GELDMENU.PAS:402`](../../../../src/main/GELDMENU.PAS#L402) |
| 4 | Button pressed | mouse-up | `stillOver != 0 && lanMatch != 0 && isGuest == 0` | Action applied | MULTIPLAYER (experimental) host: ApplyLanFinanceAction performs the same six actions and refreshes totals. | `pressed = 0` | `ApplyLanFinanceAction` | [`GELDMENU.PAS:403`](../../../../src/main/GELDMENU.PAS#L403) |
| 5 | Button pressed | mouse-up | `stillOver != 0 && lanMatch == 0 && pressed == 23` | Action applied | Take loan: WORLDOBJ.TryTakeActorLoan(AILoanStep). | `pressed = 0` | `WORLDOBJ.TryTakeActorLoan` `RefreshFinanceAccountSummary` `DrawFinanceAccountValues` | [`GELDMENU.PAS:420`](../../../../src/main/GELDMENU.PAS#L420) |
| 6 | Button pressed | mouse-up | `stillOver != 0 && lanMatch == 0 && pressed == 24` | Action applied | Repay loan: WORLDOBJ.TryRepayActorLoan(AILoanStep). | `pressed = 0` | `WORLDOBJ.TryRepayActorLoan` `RefreshFinanceAccountSummary` `DrawFinanceAccountValues` | [`GELDMENU.PAS:432`](../../../../src/main/GELDMENU.PAS#L432) |
| 7 | Button pressed | mouse-up | `stillOver != 0 && lanMatch == 0 && pressed == 18` | Action applied | Renovation period steps to RenovationCycles.Next: 1 to 2 to 3 to 4 to 5 to 0 (never), and 0 stays 0. | `renovation = renovation == 0 \|\| renovation == 5 ? 0 : renovation + 1`<br>`pressed = 0` | `DrawFinanceText` | [`GELDMENU.PAS:444`](../../../../src/main/GELDMENU.PAS#L444) |
| 8 | Button pressed | mouse-up | `stillOver != 0 && lanMatch == 0 && pressed == 19` | Action applied | Renovation period steps to RenovationCycles.Previous: 0 (never) to 5 to 4 to 3 to 2 to 1, and 1 stays 1. | `renovation = renovation == 0 ? 5 : max(1, renovation - 1)`<br>`pressed = 0` | `DrawFinanceText` | [`GELDMENU.PAS:457`](../../../../src/main/GELDMENU.PAS#L457) |
| 9 | Button pressed | mouse-up | `stillOver != 0 && lanMatch == 0 && pressed == 20` | Action applied | Advertising down, not below 0; the charge caption is redrawn. | `advertising = max(0, advertising - 1)`<br>`pressed = 0` | `ComputeActorCompanyCharge` `DrawFinanceText` | [`GELDMENU.PAS:470`](../../../../src/main/GELDMENU.PAS#L470) |
| 10 | Button pressed | mouse-up | `stillOver != 0 && lanMatch == 0 && pressed == 21` | Action applied | Advertising up, not above 7. | `advertising = min(7, advertising + 1)`<br>`pressed = 0` | `ComputeActorCompanyCharge` `DrawFinanceText` | [`GELDMENU.PAS:485`](../../../../src/main/GELDMENU.PAS#L485) |
| 11 | Action applied | automatic |  | No button pressed | Ready for the next click. |  |  | [`GELDMENU.PAS:495`](../../../../src/main/GELDMENU.PAS#L495) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `mouse-down` | Mouse down | Left button pressed on the window body (BildImage). |
| `mouse-up` | Mouse up | Left button released on the window body. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `pressed` | output | int | 0 | 0..24 | FinancePressedButton: 0 none, 18/19 renovation next/previous, 20/21 advertising down/up, 23 take loan, 24 repay loan. |
| `hitButton` | input | int | 0 | 0..24 | Item under the pointer on mouse-down (HitTestFinanceItem), 0 when none. |
| `stillOver` | input | bool | 1 | 0..1 | 1 when the mouse-up lands on the pressed button. |
| `advertising` | output | int | 0 | 0..7 | ActorStatusPtr^.AdvertisingLevels[ActiveCompany]; scales ComputeActorCompanyCharge. |
| `renovation` | output | int | 1 | 0 = never, 1 = every year, 2 = every 2 years, 3 = every 3 years, 4 = every 4 years, 5 = every 5 years | DATEN.RenovationPeriods[ActiveCompany - 1]: renovation period in years (1..5); 0 means never, since the annual rollover renovates only when the period is > 0. The button order is 1, 2, 3, 4, 5, 0. |
| `toggleHit` | input | bool | 0 | 0..1 | UIBASE.ToggleSelectionAtPoint consumed the click on a value toggle. |
| `lanMatch` | input | bool | 0 | 0..1 | MULTIPLAYER builds only: a LAN match is running. |
| `isGuest` | input | bool | 0 | 0..1 | MULTIPLAYER builds only: this machine is the LAN guest. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TGeldmenuform.BildimageMouseDown` | Object Pascal source |  | [`GELDMENU.PAS`](../../../../src/main/GELDMENU.PAS) |
| `TGeldmenuform.BildimageMouseUp` | Object Pascal source |  | [`GELDMENU.PAS`](../../../../src/main/GELDMENU.PAS) |
| `ApplyLanFinanceAction` | Object Pascal source |  | [`GELDMENU.PAS`](../../../../src/main/GELDMENU.PAS) |

## Notes

- RenovationCycles is absolute over SCHLUSS.Data3200 (DS 0x3200), so Previous and Next sit at DS 0x3294 and 0x329A. SPANDATA.PAS:28 places GELDMENU.FinanceModeAndTaxCycleBytes at DS 0x328E, which makes them bytes 6..11 and 12..17 of that table: Previous = 5, 1, 1, 2, 3, 4 and Next = 0, 2, 3, 4, 5, 0, indexed by the current period. The modelled actions reproduce both tables exactly for periods 0..5.
- The captions for each period come from CaptionBanks.RenovationCaptions and are not read here; the period meaning (years between renovations, 0 never) follows from the rollover test in ABRECHNE.PAS:2058.
- The LAN host path (ApplyLanFinanceAction, MULTIPLAYER only) reads the same tables through its own Cycles view (GELDMENU.PAS:360).
- The loan step size is MAP.FinanceTerms.AILoanStep; the limits applied by TryTakeActorLoan and TryRepayActorLoan live in WORLDOBJ and are not modelled.
- The advertising level feeds ComputeActorCompanyCharge, charged at accounting tick 4.
