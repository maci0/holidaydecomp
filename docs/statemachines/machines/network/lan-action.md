# Host action delivery

Generated from [`data/network/lan-action.json`](../../data/network/lan-action.json). Do not edit.

[Atlas](../../README.md) / [network](README.md) / [Holiday Island](../app/holiday-island.md) / [LAN multiplayer](network-overview.md) (Plus only)

Action receipt enforces the per-second window and the guest's permission before the host does what the guest's game does already. The host answers at once if the guest does not see the result yet.

**Plus only.**

[Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/lan-action)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| dispatcher | 2 (Feature) | 10 | 12 |  |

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
    state "Agreed" as s7
    state "Corrected" as s8
    state "Rejected" as s9
    [*] --> s0
    s0 --> s1: action
    s1 --> s2: [Elapsed ≥ 1000]
    s1 --> s2: [Elapsed ＜ 1000]
    s2 --> s9: [FActions ＞ 200]
    s2 --> s6: [FActions ≤ 200 && (FTurn == 0 || Turn != FTurn)]
    s2 --> s3: [FActions ≤ 200 && FTurn != 0 && Turn == FTurn]
    s3 --> s6: [!NameAction && !(GameExists && Connected && !Pa…]
    s3 --> s5: [NameAction]
    s3 --> s4: [!NameAction && GameExists && Connected && !Paus…]
    s4 --> s7: [CommandAccepted && SameResult]
    s4 --> s8: [CommandAccepted && !SameResult]
    s4 --> s9: [!CommandAccepted]
    s5 --> [*]
    s6 --> [*]
    s7 --> [*]
    s8 --> [*]
    s9 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Ready |  | initial | The host awaits a framed guest action. |  |
| Window |  | choice | The per-second action count may be reset. |  |
| Token |  | choice | The action count and the token are checked. |  |
| Dispatch |  | choice | The host decides whether game conditions permit the action. |  |
| Apply command |  | choice | The world command handler decides whether the packet is valid. |  |
| Named |  | final | The host shows the guest's name and sends it at once. |  |
| Ignored |  | final | The action had no game effect and returned success. A message goes out at once, and the guest's game takes back what it did. |  |
| Agreed |  | final | Both games did the same. The next world counts the action as answered. |  |
| Corrected |  | final | The guest does not see the result yet. The host's world goes out at once. |  |
| Rejected |  | final | DeliverPacket returns false and the reader drops the peer. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ready | action |  | Window | Read the token from the action payload. |  |  | [`LANPLAY.PAS:784`](../../../../src/plus/lan/LANPLAY.PAS#L784) |
| 1 | Window | automatic | `Elapsed >= 1000` | Token | Reset the window and count this as its first action. | `FActions = 1` |  | [`LANPLAY.PAS:788`](../../../../src/plus/lan/LANPLAY.PAS#L788) |
| 2 | Window | automatic | `Elapsed < 1000` | Token | Count the action against the current window. | `FActions += 1` |  | [`LANPLAY.PAS:790`](../../../../src/plus/lan/LANPLAY.PAS#L790) |
| 3 | Token | automatic | `FActions > 200` | Rejected | Reject more than 200 actions in the window. | returns `False` |  | [`LANPLAY.PAS:791`](../../../../src/plus/lan/LANPLAY.PAS#L791) |
| 4 | Token | automatic | `FActions <= 200 && (FTurn == 0 \|\| Turn != FTurn)` | Ignored | Ignore an old token while keeping the peer connected. | returns `True` |  | [`LANPLAY.PAS:800`](../../../../src/plus/lan/LANPLAY.PAS#L800) |
| 5 | Token | automatic | `FActions <= 200 && FTurn != 0 && Turn == FTurn` | Dispatch | Pass the action to the host's game. |  | `TGameSide.Act` | [`LANPLAY.PAS:800`](../../../../src/plus/lan/LANPLAY.PAS#L800) |
| 6 | Dispatch | automatic | `!NameAction && !(GameExists && Connected && !Paused)` | Ignored | Ignore the action when the guest cannot play on the host. | returns `True` |  | [`LANGAME.PAS:557`](../../../../src/plus/lan/LANGAME.PAS#L557) |
| 7 | Dispatch | automatic | `NameAction` | Named | Take the guest's name. | returns `True` |  | [`LANGAME.PAS:550`](../../../../src/plus/lan/LANGAME.PAS#L550) |
| 8 | Dispatch | automatic | `!NameAction && GameExists && Connected && !Paused` | Apply command | Send other payloads to the world command dispatcher. |  | `ApplyLanCommand` | [`LANGAME.PAS:564`](../../../../src/plus/lan/LANGAME.PAS#L564) |
| 9 | Apply command | automatic | `CommandAccepted && SameResult` | Agreed | Count the action as answered and let the next world say so. | returns `True` |  | [`LANPLAY.PAS:803`](../../../../src/plus/lan/LANPLAY.PAS#L803) |
| 10 | Apply command | automatic | `CommandAccepted && !SameResult` | Corrected | Publish at once after sabotage or a refusal. | returns `True` |  | [`LANPLAY.PAS:804`](../../../../src/plus/lan/LANPLAY.PAS#L804) |
| 11 | Apply command | automatic | `!CommandAccepted` | Rejected | Propagate the command validator failure. | returns `False` |  | [`LANGAME.PAS:564`](../../../../src/plus/lan/LANGAME.PAS#L564) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `action` | Action | The host receives a complete allowed MsgAction. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `Elapsed` | input | int | 0 |  | Milliseconds since the current host action window started. |
| `FActions` | internal | int | 0 |  | Number of received actions in the current host window. |
| `Turn` | input | int | 1 |  | Permission token of the action, the low seven bits of its first byte. The eighth says that the guest's game does not carry it out. |
| `FTurn` | input | int | 1 |  | Host token that currently grants the guest action permission. |
| `GameExists` | input | bool | 1 |  | Whether the LAN game controller still exists. |
| `Connected` | input | bool | 1 |  | Whether the active host reports a connected peer. |
| `Paused` | input | bool | 0 |  | Whether the match has ended. |
| `CommandAccepted` | input | bool | 1 |  | Whether the application accepts the decoded action. |
| `SameResult` | input | bool | 1 |  | Whether the guest's game carries the action out too and the host's did not refuse it. |
| `NameAction` | input | bool | 0 |  | Whether the action carries the guest's name. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TLanPeer.DeliverPacket` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.HandleAction` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.ReadPackets` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `SendAction` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TGameSide.Act` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/plus/lan/LANGAME.PAS) |
| `EndAction` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `QueueCommand` | Object Pascal source |  | [`LANCMD.PAS`](../../../../src/plus/lan/LANCMD.PAS) |

## Notes

- Experimental atlas of the multiplayer source.
- Model one action after PacketIsAllowed accepts its frame. Set FActions and Elapsed to explore the existing rate window. The guest sends an action before its own game carries it out. Queue pressure and length checks live in SendAction. The host counts every action as answered, also an ignored one.
