# Host action delivery

Generated from [`data/network/lan-action.json`](../../data/network/lan-action.json). Do not edit.

[Atlas](../../README.md) / [network](README.md) / [Holiday Island](../app/holiday-island.md) / [LAN multiplayer](network-overview.md) (HD / network mod only)

Action receipt enforces the per-second window and current turn token before dispatching a pass or world command.

**HD / network mod only.**

[HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/lan-action)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| dispatcher | 2 (Feature) | 9 | 11 |  |

![Host action delivery](../../svg/network/lan-action.svg)

```mermaid
stateDiagram-v2
    direction LR
    state "Ready" as s0
    state "Window" as s1
    state "Token" as s2
    state "Dispatch" as s3
    state "Apply command" as s4
    state "Passed" as s5
    state "Ignored" as s6
    state "Applied" as s7
    state "Rejected" as s8
    [*] --> s0
    s0 --> s1: action
    s1 --> s2: [Elapsed ≥ 1000]
    s1 --> s2: [Elapsed ＜ 1000]
    s2 --> s8: [Turn ≤ 0 || FActions ＞ 200]
    s2 --> s6: [Turn ＞ 0 && FActions ≤ 200 && Turn != FTurn]
    s2 --> s3: [Turn ＞ 0 && FActions ≤ 200 && Turn == FTurn]
    s3 --> s6: [!(GameExists && ActiveCompany == 2 && Connected…]
    s3 --> s5: [GameExists && ActiveCompany == 2 && Connected &…]
    s3 --> s4: [GameExists && ActiveCompany == 2 && Connected &…]
    s4 --> s7: [CommandAccepted]
    s4 --> s8: [!CommandAccepted]
    s5 --> [*]
    s6 --> [*]
    s7 --> [*]
    s8 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Ready |  | initial | The host awaits a framed guest action. |  |
| Window |  | choice | The per-second action count may be reset. |  |
| Token |  | choice | The action count and turn token are checked. |  |
| Dispatch |  | choice | The host decides whether game conditions permit the action. |  |
| Apply command |  | choice | The world command handler decides whether the packet is valid. |  |
| Passed |  | final | The host reclaimed the turn for company one. |  |
| Ignored |  | final | The action had no game effect and returned success. |  |
| Applied |  | final | The command handler accepted the action. |  |
| Rejected |  | final | DeliverPacket returns false and the reader drops the peer. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ready | action |  | Window | Extract the turn token from the action payload. |  |  | [`LANPLAY.PAS:538`](../../../../src/main/LANPLAY.PAS#L538) |
| 1 | Window | automatic | `Elapsed >= 1000` | Token | Reset the window and count this as its first action. | `FActions = 1` |  | [`LANPLAY.PAS:540`](../../../../src/main/LANPLAY.PAS#L540) |
| 2 | Window | automatic | `Elapsed < 1000` | Token | Count the action against the current window. | `FActions += 1` |  | [`LANPLAY.PAS:545`](../../../../src/main/LANPLAY.PAS#L545) |
| 3 | Token | automatic | `Turn <= 0 \|\| FActions > 200` | Rejected | Reject a nonpositive token or more than 200 actions in the window. | returns `False` |  | [`LANPLAY.PAS:546`](../../../../src/main/LANPLAY.PAS#L546) |
| 4 | Token | automatic | `Turn > 0 && FActions <= 200 && Turn != FTurn` | Ignored | Ignore a stale turn token while keeping the peer connected. | returns `True` |  | [`LANPLAY.PAS:547`](../../../../src/main/LANPLAY.PAS#L547) |
| 5 | Token | automatic | `Turn > 0 && FActions <= 200 && Turn == FTurn` | Dispatch | Pass the command to the host application callback. |  | `ApplyGuestAction` | [`LANPLAY.PAS:548`](../../../../src/main/LANPLAY.PAS#L548) |
| 6 | Dispatch | automatic | `!(GameExists && ActiveCompany == 2 && Connected && !Paused)` | Ignored | Ignore the action when the guest cannot play on the host. | returns `True` |  | [`LANGAME.PAS:333`](../../../../src/main/LANGAME.PAS#L333) |
| 7 | Dispatch | automatic | `GameExists && ActiveCompany == 2 && Connected && !Paused && PassTurn` | Passed | Pass the turn back to company one. | `ActiveCompany = 1`<br>`FTurn = 0`<br>returns `True` | `TLanGame.ChangeTurn` | [`LANGAME.PAS:334`](../../../../src/main/LANGAME.PAS#L334) |
| 8 | Dispatch | automatic | `GameExists && ActiveCompany == 2 && Connected && !Paused && !PassTurn` | Apply command | Send other payloads to the world command dispatcher. |  | `ApplyLanCommand` | [`LANGAME.PAS:335`](../../../../src/main/LANGAME.PAS#L335) |
| 9 | Apply command | automatic | `CommandAccepted` | Applied | Return success from the command handler. | returns `True` |  | [`LANGAME.PAS:335`](../../../../src/main/LANGAME.PAS#L335) |
| 10 | Apply command | automatic | `!CommandAccepted` | Rejected | Propagate the command validator failure. | returns `False` |  | [`LANGAME.PAS:335`](../../../../src/main/LANGAME.PAS#L335) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `action` | Action | The host receives a complete allowed MsgAction. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `Elapsed` | input | int | 0 |  | Milliseconds since the current host action window started. |
| `FActions` | internal | int | 0 |  | Number of received actions in the current host window. |
| `Turn` | input | int | 1 |  | Signed turn token prefixed to the action payload. |
| `FTurn` | input | int | 1 |  | Host token that currently grants the guest action permission. |
| `GameExists` | input | bool | 1 |  | Whether the LAN game controller still exists. |
| `ActiveCompany` | input | int | 2 |  | The company whose turn the host currently simulates. |
| `Connected` | input | bool | 1 |  | Whether the active host reports a connected peer. |
| `Paused` | input | bool | 0 |  | Whether waiting, saving or match end pauses host play. |
| `PassTurn` | input | bool | 0 |  | Whether the payload is exactly the pass-turn command. |
| `CommandAccepted` | input | bool | 1 |  | Whether the application accepts the decoded action. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TLanPeer.DeliverPacket` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanPeer.ReadPackets` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `SendAction` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `ApplyGuestAction` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |

## Notes

- Experimental atlas of the multiplayer source.
- Model one action after PacketIsAllowed accepts its frame. Set FActions and Elapsed to explore the existing rate window. Sender queue pressure and length checks live in SendAction.
