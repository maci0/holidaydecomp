# Host snapshot publication

Generated from [`data/network/lan-publish.json`](../../data/network/lan-publish.json). Do not edit.

[Atlas](../../README.md) / [network](README.md) / [Holiday Island](../app/holiday-island.md) / [LAN multiplayer](network-overview.md) (HD / network mod only)

The host collects figures every tick. It then captures a world, encodes both against what it sent last, and advances the baseline when it queues the packet.

**HD / network mod only.**

[HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/lan-publish)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| protocol | 2 (Feature) | 7 | 9 |  |

![Host snapshot publication](../../svg/network/lan-publish.svg)

```mermaid
stateDiagram-v2
    state "Ready" as s0
    state "Check" as s1
    state "Select encoding" as s2
    state "Queue update" as s3
    state "Skipped" as s4
    state "Dropped" as s5
    state "Sent to queue" as s6
    [*] --> s0
    s0 --> s1: capture
    s1 --> s4: [Stopping]
    s1 --> s5: [!Stopping && (CapturedBytes == 0 || CapturedByt…]
    s1 --> s2: [!Stopping && CapturedBytes ＞ 0 && CapturedBytes…]
    s1 --> s2: [!Stopping && CapturedBytes ＞ 0 && CapturedBytes…]
    s1 --> s2: [!Stopping && CapturedBytes ＞ 0 && CapturedBytes…]
    s2 --> s4: [CapturedBytes == BaselineBytes && SameBytes && …]
    s2 --> s3: [!(CapturedBytes == BaselineBytes && SameBytes &…]
    s3 --> s6: queue
    s4 --> [*]
    s5 --> [*]
    s6 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Ready |  | initial | An active host can publish when its send queue empties. |  |
| Check |  | choice | The callback has produced a capture result. |  |
| Select encoding |  | choice | The outgoing turn token has been selected. |  |
| Queue update |  | normal | The message carries what changed: the turn token, the world and the figures of each tick, compressed. |  |
| Skipped |  | final | The current publication ends without queueing data. |  |
| Dropped |  | final | The captured state is empty or exceeds the protocol size limit. |  |
| Sent to queue |  | final | The baseline and published token refer to the queued snapshot. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ready | capture |  | Check | Call the capture callback for world bytes and turn permission. |  | `FCapture` | [`LANPLAY.PAS:922`](../../../../src/main/LANPLAY.PAS#L922) |
| 1 | Check | automatic | `Stopping` | Skipped | Stop publishing when the capture marks the peer for teardown. |  |  | [`LANPLAY.PAS:749`](../../../../src/main/LANPLAY.PAS#L749) |
| 2 | Check | automatic | `!Stopping && (CapturedBytes == 0 \|\| CapturedBytes > 8388608)` | Dropped | Close the connection when the snapshot is empty or exceeds eight MiB. |  | `TLanPeer.Drop` | [`LANPLAY.PAS:750`](../../../../src/main/LANPLAY.PAS#L750) |
| 3 | Check | automatic | `!Stopping && CapturedBytes > 0 && CapturedBytes <= 8388608 && !CapturedTurn` | Select encoding | Publish a zero token when the guest lacks permission. | `InfoTurn = 0` |  | [`LANPLAY.PAS:756`](../../../../src/main/LANPLAY.PAS#L756) |
| 4 | Check | automatic | `!Stopping && CapturedBytes > 0 && CapturedBytes <= 8388608 && CapturedTurn && FTurn > 0` | Select encoding | Retain the existing token for a continuing guest turn. | `InfoTurn = FTurn` |  | [`LANPLAY.PAS:755`](../../../../src/main/LANPLAY.PAS#L755) |
| 5 | Check | automatic | `!Stopping && CapturedBytes > 0 && CapturedBytes <= 8388608 && CapturedTurn && FTurn == 0` | Select encoding | Issue a new positive token and wrap the turn serial after the signed maximum. | `FTurnSerial = FTurnSerial == 2147483647 ? 1 : FTurnSerial + 1`<br>`InfoTurn = FTurnSerial` |  | [`LANPLAY.PAS:757`](../../../../src/main/LANPLAY.PAS#L757) |
| 6 | Select encoding | automatic | `CapturedBytes == BaselineBytes && SameBytes && !FiguresChanged && InfoTurn == FPublishedTurn` | Skipped | Suppress the message when world, figures and turn token are unchanged. |  |  | [`LANPLAY.PAS:770`](../../../../src/main/LANPLAY.PAS#L770) |
| 7 | Select encoding | automatic | `!(CapturedBytes == BaselineBytes && SameBytes && !FiguresChanged && InfoTurn == FPublishedTurn)` | Queue update | Encode the changes. The first world is encoded against an empty baseline. |  | `TLanCoder.CodeWorld` `TLanCoder.CodeFigures` | [`LANPLAY.PAS:771`](../../../../src/main/LANPLAY.PAS#L771) |
| 8 | Queue update | queue |  | Sent to queue | Queue the message and commit the corresponding baseline and token. | `BaselineBytes = CapturedBytes`<br>`FTurn = InfoTurn`<br>`FPublishedTurn = InfoTurn` | `TLanPeer.Queue` | [`LANPLAY.PAS:783`](../../../../src/main/LANPLAY.PAS#L783) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `capture` | Capture | The send queue is empty, and ten game ticks have passed (two if money, the turn, the result or a message changed), a guest action was applied, or 300 ms passed without a tick. |
| `queue` | Queue | The packet header and encoded update are appended to the socket buffer. |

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
| `FiguresChanged` | input | bool | 0 |  | Whether figures of finished ticks wait to be sent or have moved since the last message. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TLanPeer.Tick` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanPeer.PublishState` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanCoder.CodeWorld` | Object Pascal source |  | [`LANCODE.PAS`](../../../../src/main/LANCODE.PAS) |
| `TLanCoder.CodeFigures` | Object Pascal source |  | [`LANCODE.PAS`](../../../../src/main/LANCODE.PAS) |
| `TLanPeer.Queue` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `InvalidateGuestTurn` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanPeer.EndTick` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |

## Notes

- Experimental atlas of the multiplayer source.
- State bytes and the encoding loop are represented by measured input predicates. Run one publication attempt at a time.
