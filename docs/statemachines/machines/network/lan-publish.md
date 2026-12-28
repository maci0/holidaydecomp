# Host state publication

Generated from [`data/network/lan-publish.json`](../../data/network/lan-publish.json). Do not edit.

[Atlas](../../README.md) / [network](README.md) / [Holiday Island](../app/holiday-island.md) / [LAN multiplayer](network-overview.md) (Plus only)

The host codes the figures of every game tick into an open message. The guest foresees most ticks by itself, so the message leaves at once only if the guest would see something else, and otherwise after ten seconds, together with the world's changes and a report.

**Plus only.**

[Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/lan-publish)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| protocol | 2 (Feature) | 7 | 12 |  |

![Host state publication](../../svg/network/lan-publish.svg)

```mermaid
stateDiagram-v2
    state "Open message" as s0
    state "Check" as s1
    state "Turn" as s2
    state "Compare" as s3
    state "Queue update" as s4
    state "Skipped" as s5
    state "Sent" as s6
    [*] --> s0
    s0 --> s0: tick
    s0 --> s0: action
    s0 --> s1: poll [FPublishNow || FWorldDue || Quiet]
    s1 --> s5: [(FWorldDue || WorldOld || FOpenTicks == 0) && S…]
    s1 --> s2: [(FWorldDue || WorldOld || FOpenTicks == 0) && !…]
    s1 --> s2: [!(FWorldDue || WorldOld || FOpenTicks == 0)]
    s2 --> s3: [!CapturedTurn]
    s2 --> s3: [CapturedTurn && FTurn ＞ 0]
    s2 --> s3: [CapturedTurn && FTurn == 0]
    s3 --> s5: [FOpenTicks == 0 && !WorldDiffers && !Moved && F…]
    s3 --> s4: [!(FOpenTicks == 0 && !WorldDiffers && !Moved &&…]
    s4 --> s6: queue
    s5 --> [*]
    s6 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Open message |  | initial | An active host collects ticks. |  |
| Check |  | choice | The host decides whether the message brings the world. |  |
| Turn |  | choice | The world is captured and compared if the message needs it. |  |
| Compare |  | choice | The outgoing token is known. |  |
| Queue update |  | normal | The message carries the ticks, the token, the length of the host's ticks, how many actions are answered, the changes of the world and the figures that moved since the last tick, compressed. |  |
| Skipped |  | final | Nothing has changed, so nothing is sent. |  |
| Sent |  | final | The coder keeps the world, figures and token of the message for the next comparison. A second coder copies its foresight state and foresees the next ticks as the guest does. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Open message | tick |  | Open message | Code the figures, a new day and the sounds of the tick into the open message. A line that is stuck for 2,000 ticks leaves out the rest. | `FOpenTicks = FOpenTicks < 2000 ? FOpenTicks + 1 : 2000` | `TLanCoder.CodeTick` `TLanCoder.Foresee` `TLanPeer.CheckView` | [`LANPLAY.PAS:1239`](../../../../src/plus/lan/LANPLAY.PAS#L1239) |
| 1 | Open message | action |  | Open message | Count the action. The next message with a world answers it. | `FAnswered += 1` | `TLanPeer.HandleAction` | [`LANPLAY.PAS:940`](../../../../src/plus/lan/LANPLAY.PAS#L940) |
| 2 | Open message | poll | `FPublishNow \|\| FWorldDue \|\| Quiet` | Check | Start a message for the guest's view or after ten seconds without one. |  |  | [`LANPLAY.PAS:1565`](../../../../src/plus/lan/LANPLAY.PAS#L1565) |
| 3 | Check | automatic | `(FWorldDue \|\| WorldOld \|\| FOpenTicks == 0) && Stopping` | Skipped | Stop publishing when the capture marks the peer for teardown. |  | `TGameSide.Capture` | [`LANPLAY.PAS:1296`](../../../../src/plus/lan/LANPLAY.PAS#L1296) |
| 4 | Check | automatic | `(FWorldDue \|\| WorldOld \|\| FOpenTicks == 0) && !Stopping` | Turn | Capture the world and compare it with the last one sent. | `Compared = 1`<br>`WorldOld = 0` | `TGameSide.Capture` `TLanCoder.Differs` | [`LANPLAY.PAS:1297`](../../../../src/plus/lan/LANPLAY.PAS#L1297) |
| 5 | Check | automatic | `!(FWorldDue \|\| WorldOld \|\| FOpenTicks == 0)` | Turn | Send only the ticks. |  |  | [`LANPLAY.PAS:1290`](../../../../src/plus/lan/LANPLAY.PAS#L1290) |
| 6 | Turn | automatic | `!CapturedTurn` | Compare | Send a zero token when the guest may not act. | `FTurn = 0` |  | [`LANPLAY.PAS:1278`](../../../../src/plus/lan/LANPLAY.PAS#L1278) |
| 7 | Turn | automatic | `CapturedTurn && FTurn > 0` | Compare | Keep the token while the guest may act. |  |  | [`LANPLAY.PAS:1285`](../../../../src/plus/lan/LANPLAY.PAS#L1285) |
| 8 | Turn | automatic | `CapturedTurn && FTurn == 0` | Compare | Issue the next token from 1 to 127. | `FTurnSerial = FTurnSerial % 127 + 1`<br>`FTurn = FTurnSerial` |  | [`LANPLAY.PAS:1283`](../../../../src/plus/lan/LANPLAY.PAS#L1283) |
| 9 | Compare | automatic | `FOpenTicks == 0 && !WorldDiffers && !Moved && FAnswered == 0 && FTurn == PublishedTurn` | Skipped | Send nothing when ticks, world, figures, token and answers are all unchanged. |  |  | [`LANPLAY.PAS:1308`](../../../../src/plus/lan/LANPLAY.PAS#L1308) |
| 10 | Compare | automatic | `!(FOpenTicks == 0 && !WorldDiffers && !Moved && FAnswered == 0 && FTurn == PublishedTurn)` | Queue update | Close the ticks and code the report. The first world is coded against an empty one. |  | `TLanCoder.CodeReport` `TLanCoder.CodeWorld` `TLanCoder.CodeFigures` | [`LANPLAY.PAS:1314`](../../../../src/plus/lan/LANPLAY.PAS#L1314) |
| 11 | Queue update | queue |  | Sent | Queue the message, write it to the socket and start an empty one. | `FOpenTicks = 0`<br>`FAnswered = Compared ? 0 : FAnswered`<br>`Compared = 0`<br>`PublishedTurn = FTurn` | `TLanPeer.Queue` `TLanPeer.Flush` `TLanCoder.CopyForesightFrom` | [`LANPLAY.PAS:1321`](../../../../src/plus/lan/LANPLAY.PAS#L1321) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `tick` | Tick | The host's game has finished a tick and its figures are captured. |
| `action` | Action | The host has handled an action of the guest. |
| `poll` | Poll | The end of a tick, the host's own action, a socket message or the peer's timer runs TLanPeer.Tick with an empty send queue. |
| `queue` | Queue | The finished message is appended to the socket buffer and written. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `FOpenTicks` | internal | int | 0 | 0..2000 | Ticks in the open message. |
| `WorldOld` | input | bool | 0 |  | Whether ten seconds have passed since the host last compared the world. |
| `Compared` | internal | bool | 0 |  | Whether this message compares the world. |
| `FPublishNow` | input | bool | 0 |  | Whether the guest has no world yet, foresees something else than the last tick brought, misses a sound or a new day of it, waits for an answer that it needs at once, or was told that the host's game stands still. |
| `FWorldDue` | input | bool | 0 |  | Whether the guest sees a part of the island that has changed, the host's player changed the island, or an answer needs the world. |
| `Quiet` | input | bool | 0 |  | Whether ten seconds have passed since the last message, or the host's game has just stopped ticking. |
| `CapturedTurn` | input | bool | 1 |  | Whether the host lets the guest act. |
| `Stopping` | input | bool | 0 |  | Whether the capture left the peer marked for cleanup. |
| `WorldDiffers` | input | bool | 0 |  | Whether the world differs from the last one sent. |
| `Moved` | input | bool | 0 |  | Whether figures have moved since the last tick in the message. |
| `FAnswered` | internal | int | 0 | 0.. | Actions of the guest that no message has answered. |
| `FTurn` | internal | int | 0 | 0..127 | Current token for guest actions, or zero. |
| `PublishedTurn` | internal | int | 0 | 0..127 | Token in the last queued message. |
| `FTurnSerial` | internal | int | 0 | 0..127 | Last permission token issued. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TLanPeer.EndTick` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.CheckView` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.Tick` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.PublishState` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanCoder.CopyForesightFrom` | Object Pascal source |  | [`LANCODE.PAS`](../../../../src/plus/lan/LANCODE.PAS) |
| `TLanPeer.MeasureTick` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.HandleAction` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.Queue` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `Publish` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `PublishSoon` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `InvalidateGuestTurn` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanCoder.CodeTick` | Object Pascal source |  | [`LANCODE.PAS`](../../../../src/plus/lan/LANCODE.PAS) |
| `TLanCoder.Foresee` | Object Pascal source |  | [`LANCODE.PAS`](../../../../src/plus/lan/LANCODE.PAS) |
| `LookAlike` | Object Pascal source |  | [`LANCODE.PAS`](../../../../src/plus/lan/LANCODE.PAS) |
| `TLanCoder.CodeReport` | Object Pascal source |  | [`LANCODE.PAS`](../../../../src/plus/lan/LANCODE.PAS) |
| `TLanCoder.CodeWorld` | Object Pascal source |  | [`LANCODE.PAS`](../../../../src/plus/lan/LANCODE.PAS) |
| `TLanCoder.CodeFigures` | Object Pascal source |  | [`LANCODE.PAS`](../../../../src/plus/lan/LANCODE.PAS) |
| `TLanCoder.Differs` | Object Pascal source |  | [`LANCODE.PAS`](../../../../src/plus/lan/LANCODE.PAS) |
| `IsOutdated` | Object Pascal source |  | [`LANWORLD.PAS`](../../../../src/plus/lan/LANWORLD.PAS) |

## Notes

- Experimental atlas of the multiplayer source.
- The coding is represented by its results. Run one publication attempt at a time.
- A request for an answer, which measures the line, follows the first message, later at most every thirty seconds.
- News and the sounds of what the host's player does leave at once in messages of their own.
