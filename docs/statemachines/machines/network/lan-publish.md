# Host snapshot publication

Generated from [`data/network/lan-publish.json`](../../data/network/lan-publish.json). Do not edit.

[Atlas](../../README.md) / [network](README.md) / [Holiday Island](../app/holiday-island.md) / [LAN multiplayer](network-overview.md) (HD / network mod only)

The host captures a world, chooses a full or delta message, and advances the baseline when it queues the packet.

**HD / network mod only.**

[HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/lan-publish)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| protocol | 2 (Feature) | 8 | 14 |  |

![Host snapshot publication](../../svg/network/lan-publish.svg)

```mermaid
stateDiagram-v2
    state "Ready" as s0
    state "Check" as s1
    state "Select encoding" as s2
    state "Queue delta" as s3
    state "Queue full" as s4
    state "Skipped" as s5
    state "Dropped" as s6
    state "Sent to queue" as s7
    [*] --> s0
    s0 --> s1: capture
    s1 --> s5: [Stopping]
    s1 --> s6: [!Stopping && CapturedBytes ＞ 16777216]
    s1 --> s5: [!Stopping && CapturedBytes == 0 && BaselineByte…]
    s1 --> s2: [!Stopping && CapturedBytes ≤ 16777216 && (Capt…]
    s1 --> s2: [!Stopping && CapturedBytes ≤ 16777216 && Captu…]
    s1 --> s2: [!Stopping && CapturedBytes ≤ 16777216 && Captu…]
    s2 --> s5: [(CapturedBytes == 0 || (CapturedBytes == Baseli…]
    s2 --> s3: [(CapturedBytes == 0 || (CapturedBytes == Baseli…]
    s2 --> s3: [CapturedBytes ＞ 0 && CapturedBytes == BaselineB…]
    s2 --> s4: [CapturedBytes ＞ 0 && CapturedBytes != BaselineB…]
    s2 --> s4: [CapturedBytes ＞ 0 && CapturedBytes == BaselineB…]
    s3 --> s7: queue
    s4 --> s7: queue
    s5 --> [*]
    s6 --> [*]
    s7 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Ready |  | initial | An active host can publish when its send queue empties. |  |
| Check |  | choice | The callback has produced a capture result. |  |
| Select encoding |  | choice | The outgoing turn token has been selected. |  |
| Queue delta |  | normal | The message carries a turn-only update or changed byte spans. |  |
| Queue full |  | normal | The message includes all world bytes. |  |
| Skipped |  | final | The current publication ends without queueing data. |  |
| Dropped |  | final | The captured state exceeds the protocol size limit. |  |
| Sent to queue |  | final | The baseline and published token refer to the queued snapshot. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ready | capture |  | Check | Call the capture callback for world bytes and turn permission. |  | `FCapture` | [`LANPLAY.PAS:766`](../../../../src/main/LANPLAY.PAS#L766) |
| 1 | Check | automatic | `Stopping` | Skipped | Stop publishing when the capture marks the peer for teardown. |  |  | [`LANPLAY.PAS:614`](../../../../src/main/LANPLAY.PAS#L614) |
| 2 | Check | automatic | `!Stopping && CapturedBytes > 16777216` | Dropped | Close the connection when the snapshot exceeds sixteen MiB. |  | `TLanPeer.Drop` | [`LANPLAY.PAS:615`](../../../../src/main/LANPLAY.PAS#L615) |
| 3 | Check | automatic | `!Stopping && CapturedBytes == 0 && BaselineBytes == 0` | Skipped | Skip the publication without any captured or baseline bytes. |  |  | [`LANPLAY.PAS:624`](../../../../src/main/LANPLAY.PAS#L624) |
| 4 | Check | automatic | `!Stopping && CapturedBytes <= 16777216 && (CapturedBytes > 0 \|\| BaselineBytes > 0) && (!CapturedTurn \|\| CapturedBytes == 0)` | Select encoding | Publish a zero token when the guest lacks permission or capture was empty. | `InfoTurn = 0` |  | [`LANPLAY.PAS:628`](../../../../src/main/LANPLAY.PAS#L628) |
| 5 | Check | automatic | `!Stopping && CapturedBytes <= 16777216 && CapturedBytes > 0 && CapturedTurn && FTurn > 0` | Select encoding | Retain the existing token for a continuing guest turn. | `InfoTurn = FTurn` |  | [`LANPLAY.PAS:627`](../../../../src/main/LANPLAY.PAS#L627) |
| 6 | Check | automatic | `!Stopping && CapturedBytes <= 16777216 && CapturedBytes > 0 && CapturedTurn && FTurn == 0` | Select encoding | Issue a new positive token and wrap the turn serial after the signed maximum. | `FTurnSerial = FTurnSerial == 2147483647 ? 1 : FTurnSerial + 1`<br>`InfoTurn = FTurnSerial` |  | [`LANPLAY.PAS:629`](../../../../src/main/LANPLAY.PAS#L629) |
| 7 | Select encoding | automatic | `(CapturedBytes == 0 \|\| (CapturedBytes == BaselineBytes && SameBytes)) && InfoTurn == FPublishedTurn` | Skipped | Suppress the message when bytes and turn token are unchanged. |  |  | [`LANPLAY.PAS:641`](../../../../src/main/LANPLAY.PAS#L641) |
| 8 | Select encoding | automatic | `(CapturedBytes == 0 \|\| (CapturedBytes == BaselineBytes && SameBytes)) && InfoTurn != FPublishedTurn` | Queue delta | Send only the new turn token when world bytes match. |  |  | [`LANPLAY.PAS:642`](../../../../src/main/LANPLAY.PAS#L642) |
| 9 | Select encoding | automatic | `CapturedBytes > 0 && CapturedBytes == BaselineBytes && !SameBytes && DeltaFits` | Queue delta | Encode changed runs as spans of consecutive 256-byte blocks. |  |  | [`LANPLAY.PAS:665`](../../../../src/main/LANPLAY.PAS#L665) |
| 10 | Select encoding | automatic | `CapturedBytes > 0 && CapturedBytes != BaselineBytes` | Queue full | Use the full state when the baseline has a different size. |  |  | [`LANPLAY.PAS:637`](../../../../src/main/LANPLAY.PAS#L637) |
| 11 | Select encoding | automatic | `CapturedBytes > 0 && CapturedBytes == BaselineBytes && !SameBytes && !DeltaFits` | Queue full | Fall back to the full state if encoding spans reaches the full body size. |  |  | [`LANPLAY.PAS:662`](../../../../src/main/LANPLAY.PAS#L662) |
| 12 | Queue delta | queue |  | Sent to queue | Queue the message and commit the corresponding baseline and token. | `BaselineBytes = CapturedBytes == 0 ? BaselineBytes : CapturedBytes`<br>`FTurn = InfoTurn`<br>`FPublishedTurn = InfoTurn` | `TLanPeer.Queue` | [`LANPLAY.PAS:680`](../../../../src/main/LANPLAY.PAS#L680) |
| 13 | Queue full | queue |  | Sent to queue | Queue the message and commit the corresponding baseline and token. | `BaselineBytes = CapturedBytes == 0 ? BaselineBytes : CapturedBytes`<br>`FTurn = InfoTurn`<br>`FPublishedTurn = InfoTurn` | `TLanPeer.Queue` | [`LANPLAY.PAS:680`](../../../../src/main/LANPLAY.PAS#L680) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `capture` | Capture | The state interval elapses while the host send queue is empty. |
| `queue` | Queue | The state header and payload are appended to the socket buffer. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `CapturedBytes` | input | int | 256 | 0.. | Size of the captured world in bytes. |
| `BaselineBytes` | internal | int | 256 | 0.. | Size of the last queued world in bytes. |
| `FTurn` | internal | int | 0 | 0.. | Current token for guest actions, or zero. |
| `FPublishedTurn` | internal | int | 0 | 0.. | Token in the last queued state message. |
| `FTurnSerial` | internal | int | 0 | 0.. | Last token issued for a guest turn. |
| `InfoTurn` | internal | int | 0 | 0.. | Token selected for this state message. |
| `CapturedTurn` | input | bool | 1 |  | Whether the host capture authorizes the guest turn. |
| `Stopping` | input | bool | 0 |  | Whether capture left the peer marked for cleanup. |
| `SameBytes` | input | bool | 1 |  | Whether the capture exactly matches the equal-size baseline. |
| `DeltaFits` | input | bool | 1 |  | Whether changed runs plus span headers fit below the full payload size. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TLanPeer.Tick` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanPeer.PublishState` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanPeer.Queue` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `InvalidateGuestTurn` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |

## Notes

- Experimental atlas of the multiplayer source.
- State bytes and the span-building loop are represented by measured input predicates. Run one publication attempt at a time.
