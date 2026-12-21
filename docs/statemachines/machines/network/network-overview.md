# LAN multiplayer

Generated from [`data/network/network-overview.json`](../../data/network/network-overview.json). Do not edit.

[Atlas](../../README.md) / [network](README.md) / [Holiday Island](../app/holiday-island.md)

The host owns simulation and shares world snapshots. The guest receives state and sends commands while its turn token is active.

**HD / network mod only.**

[HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/network-overview)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| dispatcher | 1 (Slice overview) | 10 | 9 |  |

![LAN multiplayer](../../svg/network/network-overview.svg)

```mermaid
stateDiagram-v2
    direction LR
    state "Lan" as s0
    state "Lan peer" as s1
    state "Lan publish" as s2
    state "Lan receive" as s3
    state "Lan action" as s4
    state "Lan command" as s5
    state "Lan turn" as s6
    state "Lan outcome" as s7
    state "Lan save check" as s8
    state "Lan world" as s9
    [*] --> s0
    s0 --> s1: lan-peer
    s0 --> s2: lan-publish
    s0 --> s3: lan-receive
    s0 --> s4: lan-action
    s0 --> s5: lan-command
    s0 --> s6: lan-turn
    s0 --> s7: lan-outcome
    s0 --> s8: lan-save-check
    s0 --> s9: lan-world
    s1 --> [*]
    s2 --> [*]
    s3 --> [*]
    s4 --> [*]
    s5 --> [*]
    s6 --> [*]
    s7 --> [*]
    s8 --> [*]
    s9 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Lan |  | initial | Select a host, guest, or saved-game operation to inspect. |  |
| Lan peer |  | final | A nonblocking TCP peer moves through dial or accept, approval, active service, and cleanup. | [LAN peer connection](lan-peer.md) (HD / network mod only) |
| Lan publish |  | final | The host captures a world, chooses a full or delta message, and advances the baseline when it queues the packet. | [Host snapshot publication](lan-publish.md) (HD / network mod only) |
| Lan receive |  | final | An active guest reconstructs a snapshot or updates the turn token and commits the baseline after the application callback succeeds. | [Guest snapshot receipt](lan-receive.md) (HD / network mod only) |
| Lan action |  | final | Action receipt enforces the per-second window and current turn token before dispatching a pass or world command. | [Host action delivery](lan-action.md) (HD / network mod only) |
| Lan command |  | final | The application decodes a six-byte command, checks map points, and dispatches the operation for the host active company. | [Guest world commands](lan-command.md) (HD / network mod only) |
| Lan turn |  | final | The host can pass or reclaim the company turn, and reconnection, disconnection, saving and match outcome govern simulation availability. | [Host turn control](lan-turn.md) (HD / network mod only) |
| Lan outcome |  | final | At the victory year the match compares net worth. Earlier years end only on sustained bankruptcy. | [LAN match outcome](lan-outcome.md) (HD / network mod only) |
| Lan save check |  | final | CheckLanSave tests the file size, LAN tag, saved turn and checksum before the caller decodes the game body. | [LAN save envelope](lan-save-check.md) (HD / network mod only) |
| Lan world |  | final | The guest validates a complete world snapshot, allocates replacement lists and installs the new world before refreshing its actors and views. | [Guest world validation and install](lan-world.md) (HD / network mod only) |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Lan | lan-peer |  | Lan peer | Start the LAN peer with capture and action callbacks. |  | `LANPLAY.StartHost` | [`LANGAME.PAS:416`](../../../../src/main/LANGAME.PAS#L416) |
| 1 | Lan | lan-publish |  | Lan publish | Publish the active host snapshot on its polling interval. |  | `TLanPeer.PublishState` | [`LANPLAY.PAS:766`](../../../../src/main/LANPLAY.PAS#L766) |
| 2 | Lan | lan-receive |  | Lan receive | Receive a state or delta packet on the active guest. |  | `TLanPeer.ReceiveState` | [`LANPLAY.PAS:535`](../../../../src/main/LANPLAY.PAS#L535) |
| 3 | Lan | lan-action |  | Lan action | Deliver an action carrying the current guest turn token. |  | `FAct` | [`LANPLAY.PAS:548`](../../../../src/main/LANPLAY.PAS#L548) |
| 4 | Lan | lan-command |  | Lan command | Apply a guest gameplay command on the host. |  | `LANCMD.ApplyLanCommand` | [`LANGAME.PAS:335`](../../../../src/main/LANGAME.PAS#L335) |
| 5 | Lan | lan-turn |  | Lan turn | Wire the host turn control to the button click handler. |  | `TLanGame.TurnButtonClick` | [`LANGAME.PAS:350`](../../../../src/main/LANGAME.PAS#L350) |
| 6 | Lan | lan-outcome |  | Lan outcome | Evaluate match outcome from calendar and company finances. |  | `DecideLanOutcome` | [`ABRECHNE.PAS:360`](../../../../src/main/ABRECHNE.PAS#L360) |
| 7 | Lan | lan-save-check |  | Lan save check | Check the LAN save envelope before loading the world. |  | `CheckLanSave` | [`MONITOR.PAS:1231`](../../../../src/main/MONITOR.PAS#L1231) |
| 8 | Lan | lan-world |  | Lan world | Validate and copy the snapshot onto the guest world. |  | `LANWORLD.ApplyWorld` | [`LANGAME.PAS:289`](../../../../src/main/LANGAME.PAS#L289) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `lan-peer` | Lan peer | Start the LAN peer with capture and action callbacks. |
| `lan-publish` | Lan publish | Publish the active host snapshot on its polling interval. |
| `lan-receive` | Lan receive | Receive a state or delta packet on the active guest. |
| `lan-action` | Lan action | Deliver an action carrying the current guest turn token. |
| `lan-command` | Lan command | Apply a guest gameplay command on the host. |
| `lan-turn` | Lan turn | Wire the host turn control to the button click handler. |
| `lan-outcome` | Lan outcome | Evaluate match outcome from calendar and company finances. |
| `lan-save-check` | Lan save check | Check the LAN save envelope before loading the world. |
| `lan-world` | Lan world | Validate and copy the snapshot onto the guest world. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `StartLanGame` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |
| `StopLanGame` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |
| `CaptureGameState` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |
| `ApplyGuestState` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |
| `ApplyGuestAction` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |
| `TLanPeer.Tick` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanPeer.PublishState` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `TLanPeer.DeliverPacket` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/main/LANPLAY.PAS) |
| `ApplyLanCommand` | Object Pascal source |  | [`LANCMD.PAS`](../../../../src/main/LANCMD.PAS) |
| `DecideLanOutcome` | Object Pascal source |  | [`LANSTATE.PAS`](../../../../src/main/LANSTATE.PAS) |
| `CheckLanSave` | Object Pascal source |  | [`LANSTATE.PAS`](../../../../src/main/LANSTATE.PAS) |
| `ApplyWorld` | Object Pascal source |  | [`LANWORLD.PAS`](../../../../src/main/LANWORLD.PAS) |
| `CheckScenarioOutcome` | Object Pascal source |  | [`ABRECHNE.PAS`](../../../../src/main/ABRECHNE.PAS) |
| `LoadSavedGame` | Object Pascal source |  | [`MONITOR.PAS`](../../../../src/main/MONITOR.PAS) |

## Sub-machines

- [Guest snapshot receipt](lan-receive.md) (HD / network mod only) · An active guest reconstructs a snapshot or updates the turn token and commits the baseline after the application callback succeeds.
- [Guest world commands](lan-command.md) (HD / network mod only) · The application decodes a six-byte command, checks map points, and dispatches the operation for the host active company.
- [Guest world validation and install](lan-world.md) (HD / network mod only) · The guest validates a complete world snapshot, allocates replacement lists and installs the new world before refreshing its actors and views.
- [Host action delivery](lan-action.md) (HD / network mod only) · Action receipt enforces the per-second window and current turn token before dispatching a pass or world command.
- [Host snapshot publication](lan-publish.md) (HD / network mod only) · The host captures a world, chooses a full or delta message, and advances the baseline when it queues the packet.
- [Host turn control](lan-turn.md) (HD / network mod only) · The host can pass or reclaim the company turn, and reconnection, disconnection, saving and match outcome govern simulation availability.
- [LAN match outcome](lan-outcome.md) (HD / network mod only) · At the victory year the match compares net worth. Earlier years end only on sustained bankruptcy.
- [LAN peer connection](lan-peer.md) (HD / network mod only) · A nonblocking TCP peer moves through dial or accept, approval, active service, and cleanup.
- [LAN save envelope](lan-save-check.md) (HD / network mod only) · CheckLanSave tests the file size, LAN tag, saved turn and checksum before the caller decodes the game body.

## Notes

- Experimental atlas of the multiplayer source.
- Events provide entry points into independent submodels. Each listed source line anchors the operation and the navigation does not describe mandatory execution order.
