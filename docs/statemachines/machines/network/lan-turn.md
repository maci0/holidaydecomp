# Host turn control

Generated from [`data/network/lan-turn.json`](../../data/network/lan-turn.json). Do not edit.

[Atlas](../../README.md) / [network](README.md) / [Holiday Island](../app/holiday-island.md) / [LAN multiplayer](network-overview.md) (HD / network mod only)

The host can pass or reclaim the company turn, and reconnection, disconnection, saving and match outcome govern simulation availability.

**HD / network mod only.**

[HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/lan-turn)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 2 (Feature) | 2 | 9 |  |

![Host turn control](../../svg/network/lan-turn.svg)

```mermaid
stateDiagram-v2
    state "Running" as s0
    state "Saving" as s1
    [*] --> s0
    s0 --> s0: turn-button [LanOutcome != 0]
    s0 --> s0: turn-button [LanOutcome == 0 && (Connected || Waiting)]
    s0 --> s0: poll [Connected && !WasConnected]
    s0 --> s0: poll [ActiveCompany == 2 && !Connected && !Waiting &&…]
    s0 --> s0: poll [!(Connected && !WasConnected) && !(ActiveCompan…]
    s0 --> s0: guest-pass [ActiveCompany == 2 && Connected && !Waiting && …]
    s0 --> s0: reclaim-key [ActiveCompany == 2 && LanOutcome == 0]
    s0 --> s1: save
    s1 --> s0: save-return
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Running |  | initial | Host play may progress while the match is active and the saved-turn wait is clear. |  |
| Saving |  | normal | The host is in the save dialog or writing the selected file. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Running | turn-button | `LanOutcome != 0` | Running | Show the end form once the match has an outcome. |  | `TForm.Show` | [`LANGAME.PAS:164`](../../../../src/main/LANGAME.PAS#L164) |
| 1 | Running | turn-button | `LanOutcome == 0 && (Connected \|\| Waiting)` | Running | Switch control to the other company and invalidate the prior turn token. | `ActiveCompany = 3 - ActiveCompany`<br>`Waiting = 0` | `TLanGame.ChangeTurn` `InvalidateGuestTurn` | [`LANGAME.PAS:169`](../../../../src/main/LANGAME.PAS#L169) |
| 2 | Running | poll | `Connected && !WasConnected` | Running | Clear the saved-turn wait on the first connected poll. | `Waiting = 0`<br>`WasConnected = 1` |  | [`LANGAME.PAS:99`](../../../../src/main/LANGAME.PAS#L99) |
| 3 | Running | poll | `ActiveCompany == 2 && !Connected && !Waiting && LanOutcome == 0` | Running | Reclaim a guest turn automatically when the connected guest has gone. | `ActiveCompany = 1`<br>`WasConnected = 0` | `TLanGame.ChangeTurn` | [`LANGAME.PAS:105`](../../../../src/main/LANGAME.PAS#L105) |
| 4 | Running | poll | `!(Connected && !WasConnected) && !(ActiveCompany == 2 && !Connected && !Waiting && LanOutcome == 0)` | Running | Keep the company turn and update the previous connection sample. | `WasConnected = Connected` |  | [`LANGAME.PAS:103`](../../../../src/main/LANGAME.PAS#L103) |
| 5 | Running | guest-pass | `ActiveCompany == 2 && Connected && !Waiting && LanOutcome == 0` | Running | Allow the guest to return company control to the host during live play. | `ActiveCompany = 1` | `TLanGame.ChangeTurn` | [`LANGAME.PAS:412`](../../../../src/main/LANGAME.PAS#L412) |
| 6 | Running | reclaim-key | `ActiveCompany == 2 && LanOutcome == 0` | Running | Reclaim company one through the host keyboard shortcut. | `ActiveCompany = 1`<br>`Waiting = 0` | `TLanGame.ChangeTurn` | [`LANGAME.PAS:297`](../../../../src/main/LANGAME.PAS#L297) |
| 7 | Running | save |  | Saving | Pause host simulation and revoke the guest token while saving. |  | `InvalidateGuestTurn` `TSaveDialog.Create` | [`LANGAME.PAS:178`](../../../../src/main/LANGAME.PAS#L178) |
| 8 | Saving | save-return |  | Running | Free the dialog and clear the saving flag even after failure or cancellation. |  | `TSaveDialog.Free` | [`LANGAME.PAS:199`](../../../../src/main/LANGAME.PAS#L199) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `turn-button` | Turn button | The host clicks the pass or reclaim turn button. |
| `poll` | Poll | The button timer samples the current connection. |
| `guest-pass` | Guest pass | The allowed guest action is the pass-turn command. |
| `reclaim-key` | Reclaim key | The host presses Ctrl+Tab in a filtered game window. |
| `save` | Save | The host opens the LAN save dialog. |
| `save-return` | Save return | The save dialog and any selected write have completed. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `LanOutcome` | input | int | 0 |  | Current outcome code, with zero meaning play continues. |
| `Connected` | input | bool | 1 |  | Whether LANPLAY reports the guest connected. |
| `WasConnected` | internal | bool | 0 |  | Previous connection poll observation. |
| `Waiting` | internal | bool | 0 |  | Whether host simulation is waiting for a saved guest turn. |
| `ActiveCompany` | internal | int | 1 |  | Company currently controlling the host world. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TLanGame.UpdateTurnButton` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |
| `TLanGame.TurnButtonClick` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |
| `TLanGame.ChangeTurn` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |
| `ApplyGuestAction` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |
| `LanSimulationPaused` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |
| `TLanGame.SaveButtonClick` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |
| `TLanGame.FilterHostInput` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |
| `ShowLanOutcome` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |

## Notes

- Experimental atlas of the multiplayer source.
- The model starts on company one. Set ActiveCompany and Waiting on initialization to explore a loaded turn, where the native values come from the save. Connected is a sampled host connection condition. The guest is always locally simulation-paused.
