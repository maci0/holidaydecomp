# Host action delivery

Generated from [`data/network/lan-action.json`](../../data/network/lan-action.json). Do not edit.

[Atlas](../../README.md) / [network](README.md) / [Holiday Island](../app/holiday-island.md) / [LAN multiplayer](network-overview.md) (HD / network mod only)

Action receipt enforces the per-second window and the guest's permission before dispatching a world command.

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
    state "Named" as s5
    state "Ignored" as s6
    state "Applied" as s7
    state "Rejected" as s8
    [*] --> s0
    s0 --> s1: action
    s1 --> s2: [Elapsed ≥ 1000]
    s1 --> s2: [Elapsed ＜ 1000]
    s2 --> s8: [FActions ＞ 200]
    s2 --> s6: [FActions ≤ 200 && (FTurn == 0 || Turn != FTurn)]
    s2 --> s3: [FActions ≤ 200 && FTurn != 0 && Turn == FTurn]
    s3 --> s6: [!NameAction && !(GameExists && Connected && !Pa…]
    s3 --> s5: [NameAction]
    s3 --> s4: [!NameAction && GameExists && Connected && !Paus…]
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
| Token |  | choice | The action count and the token are checked. |  |
| Dispatch |  | choice | The host decides whether game conditions permit the action. |  |
| Apply command |  | choice | The world command handler decides whether the packet is valid. |  |
| Named |  | final | The host shows the guest's name. |  |
| Ignored |  | final | The action had no game effect and returned success. |  |
| Applied |  | final | The command handler accepted the action. |  |
| Rejected |  | final | DeliverPacket returns false and the reader drops the peer. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ready | action |  | Window | Read the token from the action payload. |  |  | [`LANPLAY.PAS:663`](../../../../src/main/LANPLAY.PAS#L663) |
| 1 | Window | automatic | `Elapsed >= 1000` | Token | Reset the window and count this as its first action. | `FActions = 1` |  | [`LANPLAY.PAS:655`](../../../../src/main/LANPLAY.PAS#L655) |
| 2 | Window | automatic | `Elapsed < 1000` | Token | Count the action against the current window. | `FActions += 1` |  | [`LANPLAY.PAS:660`](../../../../src/main/LANPLAY.PAS#L660) |
| 3 | Token | automatic | `FActions > 200` | Rejected | Reject more than 200 actions in the window. | returns `False` |  | [`LANPLAY.PAS:661`](../../../../src/main/LANPLAY.PAS#L661) |
| 4 | Token | automatic | `FActions <= 200 && (FTurn == 0 \|\| Turn != FTurn)` | Ignored | Ignore an old token while keeping the peer connected. | returns `True` |  | [`LANPLAY.PAS:663`](../../../../src/main/LANPLAY.PAS#L663) |
| 5 | Token | automatic | `FActions <= 200 && FTurn != 0 && Turn == FTurn` | Dispatch | Pass the command to the host application callback. |  | `ApplyGuestAction` | [`LANPLAY.PAS:665`](../../../../src/main/LANPLAY.PAS#L665) |
| 6 | Dispatch | automatic | `!NameAction && !(GameExists && Connected && !Paused)` | Ignored | Ignore the action when the guest cannot play on the host. | returns `True` |  | [`LANGAME.PAS:365`](../../../../src/main/LANGAME.PAS#L365) |
| 7 | Dispatch | automatic | `NameAction` | Named | Take the guest's name. | returns `True` |  | [`LANGAME.PAS:361`](../../../../src/main/LANGAME.PAS#L361) |
| 8 | Dispatch | automatic | `!NameAction && GameExists && Connected && !Paused` | Apply command | Send other payloads to the world command dispatcher. |  | `ApplyLanCommand` | [`LANGAME.PAS:370`](../../../../src/main/LANGAME.PAS#L370) |
| 9 | Apply command | automatic | `CommandAccepted` | Applied | Return success from the command handler. | returns `True` |  | [`LANGAME.PAS:370`](../../../../src/main/LANGAME.PAS#L370) |
| 10 | Apply command | automatic | `!CommandAccepted` | Rejected | Propagate the command validator failure. | returns `False` |  | [`LANGAME.PAS:370`](../../../../src/main/LANGAME.PAS#L370) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `action` | Action | The host receives a complete allowed MsgAction. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `Elapsed` | input | int | 0 |  | Milliseconds since the current host action window started. |
| `FActions` | internal | int | 0 |  | Number of received actions in the current host window. |
| `Turn` | input | int | 1 |  | Permission token of the action. The packet carries its lowest byte. |
| `FTurn` | input | int | 1 |  | Host token that currently grants the guest action permission. |
| `GameExists` | input | bool | 1 |  | Whether the LAN game controller still exists. |
| `Connected` | input | bool | 1 |  | Whether the active host reports a connected peer. |
| `Paused` | input | bool | 0 |  | Whether saving or the match's end pauses the game. |
| `CommandAccepted` | input | bool | 1 |  | Whether the application accepts the decoded action. |
| `NameAction` | input | bool | 0 |  | Whether the action carries the guest's name. |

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
