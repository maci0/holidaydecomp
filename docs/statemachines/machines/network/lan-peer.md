# LAN peer connection

Generated from [`data/network/lan-peer.json`](../../data/network/lan-peer.json). Do not edit.

[Atlas](../../README.md) / [network](README.md) / [Holiday Island](../app/holiday-island.md) / [LAN multiplayer](network-overview.md) (Plus only)

A nonblocking TCP peer moves through dial or accept, approval, active service, and cleanup.

**Plus only.**

[Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/lan-peer)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| lifecycle | 2 (Feature) | 9 | 26 | `FState` |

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
    s4 --> s5: hello [!Known]
    s4 --> s6: hello [Known]
    s4 --> s0: wrong-version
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
| 0 | Idle | join | `!Hosting` | Dial | Start the first guest socket attempt and enable timer polling. |  | `TLanPeer.TryDial` | [`LANPLAY.PAS:599`](../../../../src/plus/lan/LANPLAY.PAS#L599) |
| 1 | Idle | accept | `Hosting` | Hello | Accept the guest socket and reset its connection timers. |  | `TLanPeer.OpenSocket` | [`LANPLAY.PAS:712`](../../../../src/plus/lan/LANPLAY.PAS#L712) |
| 2 | Retry | retry-elapsed |  | Dial | Retry the address after the reconnect interval. |  | `TLanPeer.TryDial` | [`LANPLAY.PAS:1541`](../../../../src/plus/lan/LANPLAY.PAS#L1541) |
| 3 | Dial | automatic | `DialResult == 0` | Connecting | Wait for the pending nonblocking connection. |  | `TLanPeer.OpenSocket` | [`LANPLAY.PAS:654`](../../../../src/plus/lan/LANPLAY.PAS#L654) |
| 4 | Dial | automatic | `DialResult == 1` | Approval | Queue a hello on the immediately connected socket. |  | `TLanPeer.Queue` | [`LANPLAY.PAS:659`](../../../../src/plus/lan/LANPLAY.PAS#L659) |
| 5 | Dial | automatic | `DialResult == 2` | Retry | Schedule a retry after a socket or connect failure. |  | `TLanPeer.Drop` | [`LANPLAY.PAS:661`](../../../../src/plus/lan/LANPLAY.PAS#L661) |
| 6 | Connecting | connect-ready |  | Approval | Reset the approval timer and queue the hello. |  | `TLanPeer.Queue` | [`LANPLAY.PAS:685`](../../../../src/plus/lan/LANPLAY.PAS#L685) |
| 7 | Connecting | connect-failed |  | Retry | Close the failed socket and schedule another attempt. |  | `TLanPeer.Drop` | [`LANPLAY.PAS:681`](../../../../src/plus/lan/LANPLAY.PAS#L681) |
| 8 | Hello | hello | `!Known` | Approval | Start the approval wait, bring the host prompt forward and flash the taskbar button. |  |  | [`LANPLAY.PAS:1051`](../../../../src/plus/lan/LANPLAY.PAS#L1051) |
| 9 | Hello | hello | `Known` | Active | Let a known guest in without asking the host operator. |  | `TLanPeer.LetGuestIn` | [`LANPLAY.PAS:1048`](../../../../src/plus/lan/LANPLAY.PAS#L1048) |
| 10 | Hello | wrong-version |  | Idle | Drop a guest whose game speaks another version of the protocol. |  | `TLanPeer.Drop` | [`LANPLAY.PAS:1042`](../../../../src/plus/lan/LANPLAY.PAS#L1042) |
| 11 | Hello | hello-timeout |  | Idle | Drop the socket that failed to send a hello. |  | `TLanPeer.Drop` | [`LANPLAY.PAS:1547`](../../../../src/plus/lan/LANPLAY.PAS#L1547) |
| 12 | Approval | approve | `Hosting && !InTick` | Active | Accept the guest, queue approval, and hide the host prompt. |  | `TLanPeer.QueueEmpty` | [`LANPLAY.PAS:718`](../../../../src/plus/lan/LANPLAY.PAS#L718) |
| 13 | Approval | decline | `Hosting && !InTick` | Declining | Queue the decline and hide the host prompt. |  | `TLanPeer.QueueEmpty` | [`LANPLAY.PAS:735`](../../../../src/plus/lan/LANPLAY.PAS#L735) |
| 14 | Approval | approved | `!Hosting` | Active | Accept approval and wait for the first world update. |  |  | [`LANPLAY.PAS:1062`](../../../../src/plus/lan/LANPLAY.PAS#L1062) |
| 15 | Approval | denied | `!Hosting` | Idle | Stop retrying after the host declines. |  | `TLanPeer.Drop` | [`LANPLAY.PAS:1065`](../../../../src/plus/lan/LANPLAY.PAS#L1065) |
| 16 | Approval | busy | `!Hosting` | Retry | Schedule another dial when the host is busy. |  | `TLanPeer.Drop` | [`LANPLAY.PAS:1066`](../../../../src/plus/lan/LANPLAY.PAS#L1066) |
| 17 | Approval | approval-timeout |  | Idle | Close the socket when approval takes too long. |  | `TLanPeer.Drop` | [`LANPLAY.PAS:1549`](../../../../src/plus/lan/LANPLAY.PAS#L1549) |
| 18 | Active | baseline | `!Hosting` | Active | Install a baseline so the guest can report connected. | `HasBaseline = 1` |  | [`LANPLAY.PAS:1460`](../../../../src/plus/lan/LANPLAY.PAS#L1460) |
| 19 | Hello | invalid |  | Idle | Close on invalid LAN framing or game data. | `HasBaseline = 0` | `TLanPeer.Drop` | [`LANPLAY.PAS:1113`](../../../../src/plus/lan/LANPLAY.PAS#L1113) |
| 20 | Approval | invalid |  | Idle | Close on invalid LAN framing or game data. | `HasBaseline = 0` | `TLanPeer.Drop` | [`LANPLAY.PAS:1113`](../../../../src/plus/lan/LANPLAY.PAS#L1113) |
| 21 | Active | invalid |  | Idle | Close on invalid LAN framing or game data. | `HasBaseline = 0` | `TLanPeer.Drop` | [`LANPLAY.PAS:1113`](../../../../src/plus/lan/LANPLAY.PAS#L1113) |
| 22 | Active | lost | `Hosting` | Idle | Clear the connection. The host plays on and listens for the guest. | `HasBaseline = 0` | `TLanPeer.Drop` | [`LANPLAY.PAS:755`](../../../../src/plus/lan/LANPLAY.PAS#L755) |
| 23 | Active | lost | `!Hosting` | Retry | Clear the baseline and schedule guest reconnection. | `HasBaseline = 0` | `TLanPeer.Drop` | [`LANPLAY.PAS:758`](../../../../src/plus/lan/LANPLAY.PAS#L758) |
| 24 | Declining | decline-drained |  | Idle | Close after the decline drains or times out. |  | `TLanPeer.Drop` | [`LANPLAY.PAS:1590`](../../../../src/plus/lan/LANPLAY.PAS#L1590) |
| 25 | any state | stop |  | Closed | Mark the peer for cleanup and disable the timer. | `HasBaseline = 0` |  | [`LANPLAY.PAS:1606`](../../../../src/plus/lan/LANPLAY.PAS#L1606) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `join` | Join | The guest starts a dial using its parsed IPv4 address. |
| `accept` | Accept | A socket is accepted and made nonblocking. |
| `retry-elapsed` | Retry elapsed | The three second reconnect delay has elapsed. |
| `connect-ready` | Connect ready | The nonblocking connect completed without a socket error. |
| `connect-failed` | Connect failed | The connection failed or its five second deadline elapsed. |
| `hello` | Hello | A hello naming this version of the protocol arrived. |
| `wrong-version` | Wrong version | The hello names another version of the protocol. |
| `approve` | Approve | The host operator clicks the approval button. |
| `decline` | Decline | The host operator clicks the decline button. |
| `approved` | Approved | The guest receives the approval reply. |
| `denied` | Denied | The guest receives the host decline reply. |
| `busy` | Busy | The guest receives the host busy reply. |
| `baseline` | Baseline | The guest successfully applies a full world state. |
| `lost` | Lost | The active connection closed, stalled or timed out: 15 seconds without a message for the guest, or without the answer that the host asked for. |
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
| `Known` | input | bool | 0 |  | Whether the guest's address is the one the launcher passed or the one the host let in last. |
| `DialResult` | input | int | 0 | 0 = Would block, 1 = Connected, 2 = Failed | Outcome of the immediate socket attempt. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TLanPeer.Listen` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.Dial` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.TryDial` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.CheckConnect` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.AcceptGuest` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.ApproveClick` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.LetGuestIn` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.DeclineClick` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.DeliverPacket` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.Drop` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.ReadPackets` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.Tick` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.Stop` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `Connected` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.ReceiveState` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |

## Notes

- Experimental atlas of the multiplayer source.
- The initial idle state assumes a peer object exists. The host listener remains available during and after a peer connection. Separate events expose outcomes observed on a timer tick.
