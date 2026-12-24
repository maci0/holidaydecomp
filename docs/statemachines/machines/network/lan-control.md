# Company control

Generated from [`data/network/lan-control.json`](../../data/network/lan-control.json). Do not edit.

[Atlas](../../README.md) / [network](README.md) / [Holiday Island](../app/holiday-island.md) / [LAN multiplayer](network-overview.md) (HD / network mod only)

Both players act at any time. The host carries out each guest action as company two. Saving and a match result pause the game.

**HD / network mod only.**

[HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/lan-control)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 2 (Feature) | 3 | 8 |  |

![Company control](../../svg/network/lan-control.svg)

```mermaid
stateDiagram-v2
    state "Running" as s0
    state "Guest command" as s1
    state "Saving" as s2
    [*] --> s0
    s0 --> s0: poll
    s0 --> s0: state-button [LanOutcome != 0]
    s0 --> s0: guest-action [NameAction]
    s0 --> s0: guest-action [!NameAction && (!Connected || Paused)]
    s0 --> s1: guest-action [!NameAction && Connected && !Paused]
    s1 --> s0
    s0 --> s2: save
    s2 --> s0: save-return
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Running |  | initial | Both players play while the match is active. |  |
| Guest command |  | normal | The host acts as company two while it carries out one command. |  |
| Saving |  | normal | The host is in the save dialog or writing the selected file. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Running | poll |  | Running | Update the button and the connection sample. | `WasConnected = Connected` | `TLanGame.UpdateStateButton` | [`LANGAME.PAS:83`](../../../../src/main/LANGAME.PAS#L83) |
| 1 | Running | state-button | `LanOutcome != 0` | Running | Show the end form once the match has an outcome. |  | `TForm.Show` | [`LANGAME.PAS:108`](../../../../src/main/LANGAME.PAS#L108) |
| 2 | Running | guest-action | `NameAction` | Running | Take the guest's name, also while the game is paused. |  |  | [`LANGAME.PAS:361`](../../../../src/main/LANGAME.PAS#L361) |
| 3 | Running | guest-action | `!NameAction && (!Connected \|\| Paused)` | Running | Ignore a command while the guest is gone or the game is paused. |  |  | [`LANGAME.PAS:365`](../../../../src/main/LANGAME.PAS#L365) |
| 4 | Running | guest-action | `!NameAction && Connected && !Paused` | Guest command | Keep the host player's pointer and act as company two. | `ActiveCompany = 2` | `LANCMD.ApplyLanCommand` | [`LANGAME.PAS:368`](../../../../src/main/LANGAME.PAS#L368) |
| 5 | Guest command | automatic |  | Running | Act as company one again, also after a failure. | `ActiveCompany = 1` |  | [`LANGAME.PAS:372`](../../../../src/main/LANGAME.PAS#L372) |
| 6 | Running | save |  | Saving | Pause the game and refuse guest actions while saving. |  | `InvalidateGuestTurn` `TSaveDialog.Create` | [`LANGAME.PAS:118`](../../../../src/main/LANGAME.PAS#L118) |
| 7 | Saving | save-return |  | Running | Free the dialog and clear the saving flag even after failure or cancellation. |  | `TSaveDialog.Free` | [`LANGAME.PAS:137`](../../../../src/main/LANGAME.PAS#L137) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `poll` | Poll | The button timer samples the connection four times a second. |
| `guest-action` | Guest action | An allowed action of the guest arrives. |
| `state-button` | State button | A player clicks the button that shows the state of the match. |
| `save` | Save | The host clicks Save LAN game or presses Ctrl+S. |
| `save-return` | Save return | The save dialog and any selected write have completed. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `LanOutcome` | input | int | 0 |  | Current outcome code, with zero meaning play continues. |
| `Connected` | input | bool | 1 |  | Whether LANPLAY reports the other player connected. |
| `WasConnected` | internal | bool | 0 |  | Previous connection poll observation. |
| `ActiveCompany` | internal | int | 1 |  | Company for which the host carries out a command. |
| `Paused` | input | bool | 0 |  | What LanSimulationPaused returns. |
| `NameAction` | input | bool | 0 |  | Whether the guest's action carries its name. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TLanGame.UpdateStateButton` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |
| `TLanGame.StateButtonClick` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |
| `TLanGame.Poll` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |
| `ApplyGuestAction` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |
| `LanSimulationPaused` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |
| `TLanGame.SaveButtonClick` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |
| `TLanGame.FilterHostInput` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |
| `ShowLanOutcome` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |

## Notes

- Experimental atlas of the multiplayer source.
- The guest always lets the host run the game. A saved match whose last turn belonged to company two, from 0.27.0 or earlier, continues like any other.
