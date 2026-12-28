# Guest snapshot receipt

Generated from [`data/network/lan-receive.json`](../../data/network/lan-receive.json). Do not edit.

[Atlas](../../README.md) / [network](README.md) / [Holiday Island](../app/holiday-island.md) / [LAN multiplayer](network-overview.md) (Plus only)

An active guest makes each tick at the moment when the host's game does, foreseeing what the figures do. A message replaces foreseen ticks by the host's and installs a changed world at once.

**Plus only.**

[Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/lan-receive)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| protocol | 2 (Feature) | 4 | 9 |  |

![Guest snapshot receipt](../../svg/network/lan-receive.svg)

```mermaid
stateDiagram-v2
    state "Ready" as s0
    state "Decode" as s1
    state "Apply" as s2
    state "Rejected" as s3
    [*] --> s0
    s0 --> s1: receive
    s1 --> s3: [!Decodes]
    s1 --> s2: [Decodes]
    s2 --> s3: [(HasWorld || Answered ＞ 0) && !Applied]
    s2 --> s0: [(HasWorld || Answered ＞ 0) && Applied]
    s2 --> s0: [!(HasWorld || Answered ＞ 0)]
    s0 --> s0: tick [FTickWaits == 1]
    s0 --> s0: tick [FTickWaits == 0 && !Alone]
    s0 --> s0: tick [FTickWaits == 0 && Alone]
    s3 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Ready |  | initial | The guest awaits a message and makes the ticks that are due. |  |
| Decode |  | choice | The coder has read the ticks and the report. |  |
| Apply |  | choice | Answered actions are forgotten, and the new token holds. |  |
| Rejected |  | final | The reader drops the connection. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ready | receive |  | Decode | Decode the ticks, then token, answers, world and last figures. |  | `TLanPeer.ReceiveState` `TLanCoder.CodeTick` `TLanCoder.CodeReport` | [`LANPLAY.PAS:1340`](../../../../src/plus/lan/LANPLAY.PAS#L1340) |
| 1 | Decode | automatic | `!Decodes` | Rejected | Reject a damaged message. | returns `False` |  | [`LANPLAY.PAS:1352`](../../../../src/plus/lan/LANPLAY.PAS#L1352) |
| 2 | Decode | automatic | `Decodes` | Apply | Take the token and set the clock. The guest forgets what it foresaw and foresees anew from the host's last tick the ticks that it is ahead. | `FTurn = Turn`<br>`FTickWaits = Added > Foreseen ? 1 : FTickWaits`<br>`Foreseen = Foreseen > Added ? Foreseen - Added : 0` | `TLanCoder.ForgetForeseen` `TLanPeer.SetClock` `TLanCoder.Foresee` | [`LANPLAY.PAS:1371`](../../../../src/plus/lan/LANPLAY.PAS#L1371) |
| 3 | Apply | automatic | `(HasWorld \|\| Answered > 0) && !Applied` | Rejected | Return failure when the world or its figures are rejected. | returns `False` | `TGameSide.Apply` | [`LANPLAY.PAS:1383`](../../../../src/plus/lan/LANPLAY.PAS#L1383) |
| 4 | Apply | automatic | `(HasWorld \|\| Answered > 0) && Applied` | Ready | Install the changed world and repeat the open actions on it. | returns `True` | `TGameSide.Apply` `LANCMD.RepeatLanCommands` | [`LANPLAY.PAS:1383`](../../../../src/plus/lan/LANPLAY.PAS#L1383) |
| 5 | Apply | automatic | `!(HasWorld \|\| Answered > 0)` | Ready | Keep the world as it is. | returns `True` |  | [`LANPLAY.PAS:1385`](../../../../src/plus/lan/LANPLAY.PAS#L1385) |
| 6 | Ready | tick | `FTickWaits == 1` | Ready | Show the figures of the tick that has arrived. | `FTickWaits = 0` | `TLanPeer.PlayTick` | [`LANPLAY.PAS:1412`](../../../../src/plus/lan/LANPLAY.PAS#L1412) |
| 7 | Ready | tick | `FTickWaits == 0 && !Alone` | Ready | Foresee the tick and show it. | `Foreseen += 1` | `TLanPeer.PlayTick` `TLanCoder.Foresee` | [`LANPLAY.PAS:1410`](../../../../src/plus/lan/LANPLAY.PAS#L1410) |
| 8 | Ready | tick | `FTickWaits == 0 && Alone` | Ready | Leave the figures where they are: the host's game stands still or the line is down. |  | `TLanPeer.PlayTick` | [`LANPLAY.PAS:1409`](../../../../src/plus/lan/LANPLAY.PAS#L1409) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `receive` | Receive | ReadPackets delivers a complete state message. |
| `tick` | Tick | A tick is due by the guest's clock, or one of the host's has arrived. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `Turn` | input | int | 1 | 0..127 | Decoded permission token. With zero the guest may not act. |
| `FTurn` | internal | int | 0 | 0..127 | Current permission token. |
| `Decodes` | input | bool | 1 |  | Whether the message ends where its changes end, every change stays inside the limits of world and figures, and it answers no more actions than are open. |
| `HasWorld` | input | bool | 1 |  | Whether the message changes the world. |
| `Answered` | input | int | 0 | 0.. | How many of the oldest open actions the host has carried out or refused. |
| `Applied` | input | bool | 1 |  | Whether the world and figures passed their checks. |
| `Added` | input | int | 1 | 0..2000 | Ticks in the message. |
| `Foreseen` | internal | int | 0 | 0.. | Ticks that the guest made and the host has not told of. |
| `Alone` | input | bool | 0 |  | Whether the host's game stands still or has sent nothing for twelve seconds. |
| `FTickWaits` | internal | int | 0 | 0..1 | Whether a tick of the host's has arrived that the guest has not made. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TLanPeer.PacketIsAllowed` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.DeliverPacket` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.ReceiveState` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.ApplyWorld` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.SetClock` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `GuestTickDue` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.PlayTick` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.ShowTick` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.ReadPackets` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanCoder.CodeTick` | Object Pascal source |  | [`LANCODE.PAS`](../../../../src/plus/lan/LANCODE.PAS) |
| `TLanCoder.CodeReport` | Object Pascal source |  | [`LANCODE.PAS`](../../../../src/plus/lan/LANCODE.PAS) |
| `TLanCoder.Foresee` | Object Pascal source |  | [`LANCODE.PAS`](../../../../src/plus/lan/LANCODE.PAS) |
| `TLanCoder.ForgetForeseen` | Object Pascal source |  | [`LANCODE.PAS`](../../../../src/plus/lan/LANCODE.PAS) |
| `TGameSide.Apply` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/plus/lan/LANGAME.PAS) |
| `TGameSide.ShowFigures` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/plus/lan/LANGAME.PAS) |
| `TGameSide.ShowChanges` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/plus/lan/LANGAME.PAS) |

## Notes

- Experimental atlas of the multiplayer source.
- Start after framing accepted a state message. The simulator takes the verdicts of the coder and of the game as input. ReadPackets handles a false result.
- The guest's clock runs by the tick length that the host measures and sends. It follows the least late of four messages and makes each tick before that tick could arrive, by half the measured way there and back. A shorter way counts at once, a longer one by a quarter.
