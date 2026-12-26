# Company control

Generated from [`data/network/lan-control.json`](../../data/network/lan-control.json). Do not edit.

[Atlas](../../README.md) / [network](README.md) / [Holiday Island](../app/holiday-island.md) / [LAN multiplayer](network-overview.md) (Plus only)

Both players act at any time. The host carries out each guest action as company two, or as company one if the players share it. Only a match result stops the game.

**Plus only.**

[Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/lan-control)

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
| Guest command |  | normal | The host acts as the guest's company while it carries out one command. |  |
| Saving |  | normal | The host is in the save dialog or writing the selected file. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Running | poll |  | Running | Update the button and the connection sample. | `WasConnected = Connected` | `TLanGame.UpdateStateButton` | [`LANGAME.PAS:181`](../../../../src/plus/lan/LANGAME.PAS#L181) |
| 1 | Running | state-button | `LanOutcome != 0` | Running | Show the end form once the match has an outcome. |  | `TForm.Show` | [`LANGAME.PAS:218`](../../../../src/plus/lan/LANGAME.PAS#L218) |
| 2 | Running | guest-action | `NameAction` | Running | Take the guest's name, also after the match has ended. |  |  | [`LANGAME.PAS:551`](../../../../src/plus/lan/LANGAME.PAS#L551) |
| 3 | Running | guest-action | `!NameAction && (!Connected \|\| Paused)` | Running | Ignore a command while the guest is gone or after the match has ended. |  |  | [`LANGAME.PAS:558`](../../../../src/plus/lan/LANGAME.PAS#L558) |
| 4 | Running | guest-action | `!NameAction && Connected && !Paused` | Guest command | Keep the host player's pointer and act as the guest's company. | `ActiveCompany = LanCoop ? 1 : 2` | `LANCMD.ApplyLanCommand` | [`LANGAME.PAS:561`](../../../../src/plus/lan/LANGAME.PAS#L561) |
| 5 | Guest command | automatic |  | Running | Act as company one again, also after a failure. | `ActiveCompany = 1` |  | [`LANGAME.PAS:568`](../../../../src/plus/lan/LANGAME.PAS#L568) |
| 6 | Running | save |  | Saving | Open the save dialog, invalidating the guest's turn while Saving is set. |  | `LANPLAY.InvalidateGuestTurn` `TSaveDialog.Create` | [`LANGAME.PAS:228`](../../../../src/plus/lan/LANGAME.PAS#L228) |
| 7 | Saving | save-return |  | Running | Free the dialog, clear the saving flag, and re-publish state so the guest's turn resumes. |  | `TSaveDialog.Free` `LANPLAY.PublishSoon` | [`LANGAME.PAS:247`](../../../../src/plus/lan/LANGAME.PAS#L247) |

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
| `LanCoop` | input | bool | 0 |  | Whether both players run one company. |
| `NameAction` | input | bool | 0 |  | Whether the guest's action carries its name. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TLanGame.UpdateStateButton` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/plus/lan/LANGAME.PAS) |
| `TLanGame.StateButtonClick` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/plus/lan/LANGAME.PAS) |
| `TLanGame.Poll` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/plus/lan/LANGAME.PAS) |
| `TGameSide.Act` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/plus/lan/LANGAME.PAS) |
| `LanSimulationPaused` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/plus/lan/LANGAME.PAS) |
| `TLanGame.SaveButtonClick` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/plus/lan/LANGAME.PAS) |
| `TLanGame.FilterHostInput` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/plus/lan/LANGAME.PAS) |
| `ShowLanOutcome` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/plus/lan/LANGAME.PAS) |

## Notes

- Experimental atlas of the multiplayer source.
- The guest lets the host run the game; while the host's Save LAN dialog is open (Saving = True), GuestMayAct returns False and TGameSide.Act ignores incoming actions until Saving clears. A saved match whose last turn belonged to company two, from 0.27.0 or earlier, continues like any other.
