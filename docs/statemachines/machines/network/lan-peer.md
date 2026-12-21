# LAN peer connection

Generated from [`data/network/lan-peer.json`](../../data/network/lan-peer.json). Do not edit.

[Atlas](../../README.md) / [network](README.md) / [Holiday Island](../app/holiday-island.md) / [LAN multiplayer](network-overview.md) (HD / network mod only)

A nonblocking TCP peer moves through dial or accept, approval, active service, and cleanup.

**HD / network mod only.**

[HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/lan-peer)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| lifecycle | 2 (Feature) | 9 | 24 | `FState` |

![LAN peer connection](../../svg/network/lan-peer.svg)

```mermaid
stateDiagram-v2
    state "Idle" as s0
    state "Dial" as s1
    state "Connecting" as s2
    state "Retry" as s3
    state "Hello" as s4
    state "Approval" as s5
    state "Active" as s6
    state "Declining" as s7
    state "Closed" as s8
    state "any state" as any_state
    [*] --> s0
    s0 --> s1: join [!Hosting]
    s0 --> s4: accept [Hosting]
    s3 --> s1: retry-elapsed
    s1 --> s2: [DialResult == 0]
    s1 --> s5: [DialResult == 1]
    s1 --> s3: [DialResult == 2]
    s2 --> s5: connect-ready
    s2 --> s3: connect-failed
    s4 --> s5: hello
    s4 --> s0: hello-timeout
    s5 --> s6: approve [Hosting && !InTick]
    s5 --> s7: decline [Hosting && !InTick]
    s5 --> s6: approved [!Hosting]
    s5 --> s0: denied [!Hosting]
    s5 --> s3: busy [!Hosting]
    s5 --> s0: approval-timeout
    s6 --> s6: baseline [!Hosting]
    s4 --> s0: invalid
    s5 --> s0: invalid
    s6 --> s0: invalid
    s6 --> s0: lost [Hosting]
    s6 --> s3: lost [!Hosting]
    s7 --> s0: decline-drained
    any_state --> s8: stop
    s8 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Idle | `psIdle` | initial | The peer has no connected socket. |  |
| Dial |  | choice | The first or next IPv4 socket attempt runs. |  |
| Connecting | `psConnecting` | normal | The pending socket connection is polled. |  |
| Retry | `psRetry` | normal | A guest waits before its next dial attempt. |  |
| Hello | `psHello` | normal | The host accepted a socket and awaits its hello. |  |
| Approval | `psApproval` | normal | The guest waits for the host, which can approve or decline. |  |
| Active | `psActive` | normal | Packets can flow. A guest is publicly connected only once its baseline exists. |  |
| Declining | `psDeclining` | normal | The host has queued its decline and is draining the send buffer. |  |
| Closed |  | final | The peer is stopping and is freed when its active tick exits. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Idle | join | `!Hosting` | Dial | Start the first guest socket attempt and enable timer polling. |  | `TLanPeer.TryDial` | [`LANPLAY.PAS:317`](../../../../src/main/LANPLAY.PAS#L317) |
| 1 | Idle | accept | `Hosting` | Hello | Accept the guest socket and reset its connection timers. |  | `TLanPeer.OpenSocket` | [`LANPLAY.PAS:399`](../../../../src/main/LANPLAY.PAS#L399) |
| 2 | Retry | retry-elapsed |  | Dial | Retry the address after the reconnect interval. |  | `TLanPeer.TryDial` | [`LANPLAY.PAS:746`](../../../../src/main/LANPLAY.PAS#L746) |
| 3 | Dial | automatic | `DialResult == 0` | Connecting | Wait for the pending nonblocking connection. |  | `TLanPeer.OpenSocket` | [`LANPLAY.PAS:336`](../../../../src/main/LANPLAY.PAS#L336) |
| 4 | Dial | automatic | `DialResult == 1` | Approval | Queue a hello on the immediately connected socket. |  | `TLanPeer.QueueEmpty` | [`LANPLAY.PAS:340`](../../../../src/main/LANPLAY.PAS#L340) |
| 5 | Dial | automatic | `DialResult == 2` | Retry | Schedule a retry after a socket or connect failure. |  | `TLanPeer.Drop` | [`LANPLAY.PAS:344`](../../../../src/main/LANPLAY.PAS#L344) |
| 6 | Connecting | connect-ready |  | Approval | Reset the approval timer and queue the hello. |  | `TLanPeer.QueueEmpty` | [`LANPLAY.PAS:367`](../../../../src/main/LANPLAY.PAS#L367) |
| 7 | Connecting | connect-failed |  | Retry | Close the failed socket and schedule another attempt. |  | `TLanPeer.Drop` | [`LANPLAY.PAS:364`](../../../../src/main/LANPLAY.PAS#L364) |
| 8 | Hello | hello |  | Approval | Start the approval wait and bring the host prompt forward. |  |  | [`LANPLAY.PAS:521`](../../../../src/main/LANPLAY.PAS#L521) |
| 9 | Hello | hello-timeout |  | Idle | Drop the socket that failed to send a hello. |  | `TLanPeer.Drop` | [`LANPLAY.PAS:752`](../../../../src/main/LANPLAY.PAS#L752) |
| 10 | Approval | approve | `Hosting && !InTick` | Active | Accept the guest, queue approval, and hide the host prompt. |  | `TLanPeer.QueueEmpty` | [`LANPLAY.PAS:405`](../../../../src/main/LANPLAY.PAS#L405) |
| 11 | Approval | decline | `Hosting && !InTick` | Declining | Queue the decline and hide the host prompt. |  | `TLanPeer.QueueEmpty` | [`LANPLAY.PAS:415`](../../../../src/main/LANPLAY.PAS#L415) |
| 12 | Approval | approved | `!Hosting` | Active | Accept approval and wait for the first world update. |  |  | [`LANPLAY.PAS:530`](../../../../src/main/LANPLAY.PAS#L530) |
| 13 | Approval | denied | `!Hosting` | Idle | Stop retrying after the host declines. |  | `TLanPeer.Drop` | [`LANPLAY.PAS:533`](../../../../src/main/LANPLAY.PAS#L533) |
| 14 | Approval | busy | `!Hosting` | Retry | Schedule another dial when the host is busy. |  | `TLanPeer.Drop` | [`LANPLAY.PAS:534`](../../../../src/main/LANPLAY.PAS#L534) |
| 15 | Approval | approval-timeout |  | Idle | Close the socket when approval takes too long. |  | `TLanPeer.Drop` | [`LANPLAY.PAS:754`](../../../../src/main/LANPLAY.PAS#L754) |
| 16 | Active | baseline | `!Hosting` | Active | Install a baseline so the guest can report connected. | `HasBaseline = 1` |  | [`LANPLAY.PAS:731`](../../../../src/main/LANPLAY.PAS#L731) |
| 17 | Hello | invalid |  | Idle | Close on invalid LAN framing or game data. | `HasBaseline = 0` | `TLanPeer.Drop` | [`LANPLAY.PAS:584`](../../../../src/main/LANPLAY.PAS#L584) |
| 18 | Approval | invalid |  | Idle | Close on invalid LAN framing or game data. | `HasBaseline = 0` | `TLanPeer.Drop` | [`LANPLAY.PAS:584`](../../../../src/main/LANPLAY.PAS#L584) |
| 19 | Active | invalid |  | Idle | Close on invalid LAN framing or game data. | `HasBaseline = 0` | `TLanPeer.Drop` | [`LANPLAY.PAS:584`](../../../../src/main/LANPLAY.PAS#L584) |
| 20 | Active | lost | `Hosting` | Idle | Clear the connection and show the host window again. | `HasBaseline = 0` | `TLanPeer.Drop` | [`LANPLAY.PAS:437`](../../../../src/main/LANPLAY.PAS#L437) |
| 21 | Active | lost | `!Hosting` | Retry | Clear the baseline and schedule guest reconnection. | `HasBaseline = 0` | `TLanPeer.Drop` | [`LANPLAY.PAS:444`](../../../../src/main/LANPLAY.PAS#L444) |
| 22 | Declining | decline-drained |  | Idle | Close after the decline drains or times out. |  | `TLanPeer.Drop` | [`LANPLAY.PAS:773`](../../../../src/main/LANPLAY.PAS#L773) |
| 23 | any state | stop |  | Closed | Mark the peer for cleanup and disable the timer. | `HasBaseline = 0` |  | [`LANPLAY.PAS:782`](../../../../src/main/LANPLAY.PAS#L782) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `join` | Join | The guest starts a dial using its parsed IPv4 address. |
| `accept` | Accept | A socket is accepted and made nonblocking. |
| `retry-elapsed` | Retry elapsed | The three second reconnect delay has elapsed. |
| `connect-ready` | Connect ready | The nonblocking connect completed without a socket error. |
| `connect-failed` | Connect failed | The connection failed or its five second deadline elapsed. |
| `hello` | Hello | A valid empty hello packet arrived. |
| `approve` | Approve | The host operator clicks the approval button. |
| `decline` | Decline | The host operator clicks the decline button. |
| `approved` | Approved | The guest receives the approval reply. |
| `denied` | Denied | The guest receives the host decline reply. |
| `busy` | Busy | The guest receives the host busy reply. |
| `baseline` | Baseline | The guest successfully applies a full world state. |
| `lost` | Lost | The active connection closed, stalled or timed out. |
| `invalid` | Invalid | The packet header or its delivered payload was rejected. |
| `approval-timeout` | Approval timeout | The sixty second approval deadline elapsed. |
| `hello-timeout` | Hello timeout | The five second hello deadline elapsed. |
| `decline-drained` | Decline drained | The decline packet drained or the five second deadline elapsed. |
| `stop` | Stop | The application stops the peer and disables its timer. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `Hosting` | input | bool | 0 |  | Whether the peer owns the listening socket. |
| `InTick` | input | bool | 0 |  | Whether a timer callback is currently on the stack. |
| `HasBaseline` | internal | bool | 0 |  | Whether a guest has applied its first world snapshot. |
| `DialResult` | input | int | 0 | 0 = Would block, 1 = Connected, 2 = Failed | Outcome of the immediate socket attempt. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TLanPeer.Listen` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanPeer.Dial` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanPeer.TryDial` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanPeer.CheckConnect` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanPeer.AcceptGuest` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanPeer.ApproveClick` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanPeer.DeclineClick` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanPeer.DeliverPacket` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanPeer.Drop` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanPeer.ReadPackets` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanPeer.Tick` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanPeer.Stop` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `Connected` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanPeer.ReceiveState` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |

## Notes

- Experimental atlas of the multiplayer source.
- The initial idle state assumes a peer object exists. The host listener remains available during and after a peer connection. Separate events expose outcomes observed on a timer tick.
