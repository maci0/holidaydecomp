# Guest snapshot receipt

Generated from [`data/network/lan-receive.json`](../../data/network/lan-receive.json). Do not edit.

[Atlas](../../README.md) / [network](README.md) / [Holiday Island](../app/holiday-island.md) / [LAN multiplayer](network-overview.md) (HD / network mod only)

An active guest decodes the changes to its world, turn token and figures and commits the baseline after the application callback succeeds.

**HD / network mod only.**

[HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/lan-receive)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| protocol | 2 (Feature) | 6 | 6 |  |

![Guest snapshot receipt](../../svg/network/lan-receive.svg)

```mermaid
stateDiagram-v2
    state "Ready" as s0
    state "Decode" as s1
    state "Apply" as s2
    state "Rejected" as s3
    state "Committed" as s4
    state "Stopping" as s5
    [*] --> s0
    s0 --> s1: receive
    s1 --> s3: [!(Decodes && Size ＞ 0 && Size ≤ 8388608 && Tur…]
    s1 --> s2: [Decodes && Size ＞ 0 && Size ≤ 8388608 && Turn …]
    s2 --> s3: [!Applied]
    s2 --> s4: [Applied && !Stopping]
    s2 --> s5: [Applied && Stopping]
    s3 --> [*]
    s4 --> [*]
    s5 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Ready |  | initial | A framed state message is ready for delivery. |  |
| Decode |  | choice | The coder has read the turn, the world and the figures of each tick. |  |
| Apply |  | choice | A complete snapshot is ready for the guest application callback. |  |
| Rejected |  | final | ReceiveState returns false and the reader drops this connection. |  |
| Committed |  | final | The guest has accepted this snapshot and updated its baseline. It shows the figures one tick at a time. |  |
| Stopping |  | final | The callback succeeded while the peer was stopping. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ready | receive |  | Decode | Decode the turn, world and figures from the message. |  | `TLanPeer.ReceiveState` `TLanPeer.DecodeState` | [`LANPLAY.PAS:619`](../../../../src/main/LANPLAY.PAS#L619) |
| 1 | Decode | automatic | `!(Decodes && Size > 0 && Size <= 8388608 && Turn >= 0)` | Rejected | Reject a damaged message, an oversized world or a negative token. | returns `False` |  | [`LANPLAY.PAS:832`](../../../../src/main/LANPLAY.PAS#L832) |
| 2 | Decode | automatic | `Decodes && Size > 0 && Size <= 8388608 && Turn >= 0` | Apply | Continue with the decoded world, a changed copy of the baseline. |  |  | [`LANPLAY.PAS:832`](../../../../src/main/LANPLAY.PAS#L832) |
| 3 | Apply | automatic | `!Applied` | Rejected | Return failure when the world callback rejects the candidate. | returns `False` | `FApply` | [`LANPLAY.PAS:844`](../../../../src/main/LANPLAY.PAS#L844) |
| 4 | Apply | automatic | `Applied && !Stopping` | Committed | Store the applied snapshot and token and update connection status. | `BaselineSize = Size`<br>`FTurn = Turn`<br>returns `True` | `FApply` `TLanPeer.SetStatus` | [`LANPLAY.PAS:850`](../../../../src/main/LANPLAY.PAS#L850) |
| 5 | Apply | automatic | `Applied && Stopping` | Stopping | Return success while teardown prevents committing the snapshot. | returns `True` | `FApply` | [`LANPLAY.PAS:845`](../../../../src/main/LANPLAY.PAS#L845) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `receive` | Receive | ReadPackets delivers a complete state message. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `Size` | input | int | 256 |  | Decoded world length. |
| `Turn` | input | int | 0 |  | Decoded turn token, where zero grants no guest turn. |
| `BaselineSize` | internal | int | 0 |  | Length of the current guest world baseline. |
| `FTurn` | internal | int | 0 |  | Currently installed guest turn token. |
| `Decodes` | input | bool | 1 |  | Whether the message ends where its changes end and every change stays inside the world and figure limits. |
| `Applied` | input | bool | 1 |  | Whether the guest callbacks accepted the reconstructed world and figures. |
| `Stopping` | input | bool | 0 |  | Whether the callback requested teardown before baseline commit. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TLanPeer.PacketIsAllowed` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanPeer.DeliverPacket` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanPeer.ReceiveState` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanPeer.DecodeState` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanCoder.CodeWorld` | Object Pascal source |  | [`LANCODE.PAS`](../../../../src/main/LANCODE.PAS) |
| `TLanCoder.CodeFigures` | Object Pascal source |  | [`LANCODE.PAS`](../../../../src/main/LANCODE.PAS) |
| `TLanPeer.ReadPackets` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanPeer.PlayTick` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |

## Notes

- Experimental atlas of the multiplayer source.
- Start after framing accepted a state packet. The simulator takes the verdict of TLanPeer.DecodeState as input. A false result is handled by ReadPackets.
- The world callback runs only if the world changed. The guest keeps the figures of each tick and shows one per own tick, two when more than thirteen wait. It shows only the last of more than thirty, and of the first message.
