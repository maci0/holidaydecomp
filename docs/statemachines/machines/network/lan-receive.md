# Guest snapshot receipt

Generated from [`data/network/lan-receive.json`](../../data/network/lan-receive.json). Do not edit.

[Atlas](../../README.md) / [network](README.md) / [Holiday Island](../app/holiday-island.md) / [LAN multiplayer](network-overview.md) (HD / network mod only)

An active guest reconstructs a snapshot or updates the turn token and commits the baseline after the application callback succeeds.

**HD / network mod only.**

[HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/lan-receive)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| protocol | 2 (Feature) | 8 | 12 |  |

![Guest snapshot receipt](../../svg/network/lan-receive.svg)

```mermaid
stateDiagram-v2
    state "Ready" as s0
    state "Header" as s1
    state "Encoding" as s2
    state "Apply" as s3
    state "Rejected" as s4
    state "Turn only" as s5
    state "Committed" as s6
    state "Stopping" as s7
    [*] --> s0
    s0 --> s1: receive
    s1 --> s4: [Size ≤ 0 || Size ＞ 16777216 || Turn ＜ 0]
    s1 --> s2: [Size ＞ 0 && Size ≤ 16777216 && Turn ≥ 0]
    s2 --> s4: [!Delta && PayloadBytes != Size]
    s2 --> s3: [!Delta && PayloadBytes == Size]
    s2 --> s4: [Delta && (BaselineSize != Size || PayloadBytes …]
    s2 --> s5: [Delta && BaselineSize == Size && PayloadBytes ＜…]
    s2 --> s4: [Delta && BaselineSize == Size && PayloadBytes ＜…]
    s2 --> s3: [Delta && BaselineSize == Size && PayloadBytes ＜…]
    s3 --> s4: [!Applied]
    s3 --> s6: [Applied && !Stopping]
    s3 --> s7: [Applied && Stopping]
    s4 --> [*]
    s5 --> [*]
    s6 --> [*]
    s7 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Ready |  | initial | A framed state message is ready for delivery. |  |
| Header |  | choice | The decoded size and token determine whether decoding can continue. |  |
| Encoding |  | choice | The message is checked against its encoding constraints. |  |
| Apply |  | choice | A complete snapshot is ready for the guest application callback. |  |
| Rejected |  | final | ReceiveState returns false and the reader drops this connection. |  |
| Turn only |  | final | Only the guest token has changed. |  |
| Committed |  | final | The guest has accepted this snapshot and updated its baseline. |  |
| Stopping |  | final | The callback succeeded while the peer was stopping. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ready | receive |  | Header | Read the size and token from the state payload. |  | `TLanPeer.ReceiveState` | [`LANPLAY.PAS:535`](../../../../src/main/LANPLAY.PAS#L535) |
| 1 | Header | automatic | `Size <= 0 \|\| Size > 16777216 \|\| Turn < 0` | Rejected | Reject a nonpositive size, oversized snapshot or negative token. | returns `False` |  | [`LANPLAY.PAS:695`](../../../../src/main/LANPLAY.PAS#L695) |
| 2 | Header | automatic | `Size > 0 && Size <= 16777216 && Turn >= 0` | Encoding | Separate full snapshots from deltas. |  |  | [`LANPLAY.PAS:697`](../../../../src/main/LANPLAY.PAS#L697) |
| 3 | Encoding | automatic | `!Delta && PayloadBytes != Size` | Rejected | Reject a full body whose byte count disagrees with the header. | returns `False` |  | [`LANPLAY.PAS:699`](../../../../src/main/LANPLAY.PAS#L699) |
| 4 | Encoding | automatic | `!Delta && PayloadBytes == Size` | Apply | Copy the full snapshot for application. |  |  | [`LANPLAY.PAS:700`](../../../../src/main/LANPLAY.PAS#L700) |
| 5 | Encoding | automatic | `Delta && (BaselineSize != Size \|\| PayloadBytes >= Size)` | Rejected | Reject a delta for an incompatible baseline or a delta as large as the full payload. | returns `False` |  | [`LANPLAY.PAS:704`](../../../../src/main/LANPLAY.PAS#L704) |
| 6 | Encoding | automatic | `Delta && BaselineSize == Size && PayloadBytes < Size && PayloadBytes == 0` | Turn only | Install the turn token without applying the world again. | `FTurn = Turn`<br>returns `True` |  | [`LANPLAY.PAS:707`](../../../../src/main/LANPLAY.PAS#L707) |
| 7 | Encoding | automatic | `Delta && BaselineSize == Size && PayloadBytes < Size && PayloadBytes > 0 && !SpansValid` | Rejected | Reject malformed, overlapping, out-of-bounds or misaligned spans. | returns `False` |  | [`LANPLAY.PAS:719`](../../../../src/main/LANPLAY.PAS#L719) |
| 8 | Encoding | automatic | `Delta && BaselineSize == Size && PayloadBytes < Size && PayloadBytes > 0 && SpansValid` | Apply | Apply the validated byte spans to a copy of the baseline. |  |  | [`LANPLAY.PAS:723`](../../../../src/main/LANPLAY.PAS#L723) |
| 9 | Apply | automatic | `!Applied` | Rejected | Return failure when the world callback rejects the candidate. | returns `False` | `FApply` | [`LANPLAY.PAS:728`](../../../../src/main/LANPLAY.PAS#L728) |
| 10 | Apply | automatic | `Applied && !Stopping` | Committed | Store the applied snapshot and token and update connection status. | `BaselineSize = Size`<br>`FTurn = Turn`<br>returns `True` | `FApply` `TLanPeer.SetStatus` | [`LANPLAY.PAS:731`](../../../../src/main/LANPLAY.PAS#L731) |
| 11 | Apply | automatic | `Applied && Stopping` | Stopping | Return success while teardown prevents committing the snapshot. | returns `True` | `FApply` | [`LANPLAY.PAS:729`](../../../../src/main/LANPLAY.PAS#L729) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `receive` | Receive | ReadPackets delivers a complete state or delta message. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `Size` | input | int | 256 |  | Decoded world length declared by the state header. |
| `Turn` | input | int | 0 |  | Decoded turn token, where zero grants no guest turn. |
| `PayloadBytes` | input | int | 256 |  | Number of bytes after the state header. |
| `BaselineSize` | internal | int | 0 |  | Length of the current guest world baseline. |
| `FTurn` | internal | int | 0 |  | Currently installed guest turn token. |
| `Delta` | input | bool | 0 |  | Whether the message is MsgDelta. |
| `SpansValid` | input | bool | 1 |  | Whether all spans are complete, ordered, aligned and in bounds. |
| `Applied` | input | bool | 1 |  | Whether the guest callback accepted the reconstructed world. |
| `Stopping` | input | bool | 0 |  | Whether the callback requested teardown before baseline commit. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TLanPeer.PacketIsAllowed` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanPeer.DeliverPacket` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanPeer.ReceiveState` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanPeer.ReadPackets` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |

## Notes

- Experimental atlas of the multiplayer source.
- Start after framing accepted a state or delta packet. The simulator takes the actual span-loop verdict as input. A false result is handled by ReadPackets.
