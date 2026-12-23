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
    state "LAN" as s0
    state "LAN peer" as s1
    state "LAN publish" as s2
    state "LAN receive" as s3
    state "LAN action" as s4
    state "LAN command" as s5
    state "LAN turn" as s6
    state "LAN outcome" as s7
    state "LAN save check" as s8
    state "LAN world" as s9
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
| LAN |  | initial | Select a host, guest, or saved-game operation to inspect. |  |
| LAN peer |  | final | A nonblocking TCP peer moves through dial or accept, approval, active service, and cleanup. | [LAN peer connection](lan-peer.md) (HD / network mod only) |
| LAN publish |  | final | The host collects the figures of each tick, encodes them with the world against what it sent last, and queues the packet. | [Host snapshot publication](lan-publish.md) (HD / network mod only) |
| LAN receive |  | final | An active guest reconstructs a snapshot or updates the turn token and commits the baseline after the application callback succeeds. | [Guest snapshot receipt](lan-receive.md) (HD / network mod only) |
| LAN action |  | final | Action receipt enforces the per-second window and current turn token before dispatching a pass or world command. | [Host action delivery](lan-action.md) (HD / network mod only) |
| LAN command |  | final | The application decodes a six-byte command, checks map points, and dispatches the operation for the host active company. | [Guest world commands](lan-command.md) (HD / network mod only) |
| LAN turn |  | final | The host can pass or reclaim the company turn, and reconnection, disconnection, saving and match outcome govern simulation availability. | [Host turn control](lan-turn.md) (HD / network mod only) |
| LAN outcome |  | final | At the victory year the match compares net worth. Earlier years end only on sustained bankruptcy. | [LAN match outcome](lan-outcome.md) (HD / network mod only) |
| LAN save check |  | final | CheckLanSave tests the file size, LAN tag, saved turn and checksum before the caller decodes the game body. | [LAN save envelope](lan-save-check.md) (HD / network mod only) |
| LAN world |  | final | The guest validates a complete world snapshot, allocates replacement lists and installs the new world before refreshing its actors and views. | [Guest world validation and install](lan-world.md) (HD / network mod only) |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | LAN | lan-peer |  | LAN peer | Start the LAN peer with capture and action callbacks. |  | `LANPLAY.StartHost` | [`LANGAME.PAS:495`](../../../../src/main/LANGAME.PAS#L495) |
| 1 | LAN | lan-publish |  | LAN publish | Publish the world and the figures of the last game ticks. |  | `TLanPeer.PublishState` | [`LANPLAY.PAS:922`](../../../../src/main/LANPLAY.PAS#L922) |
| 2 | LAN | lan-receive |  | LAN receive | Receive a state packet on the active guest. |  | `TLanPeer.ReceiveState` | [`LANPLAY.PAS:619`](../../../../src/main/LANPLAY.PAS#L619) |
| 3 | LAN | lan-action |  | LAN action | Deliver an action carrying the current guest turn token. |  | `FAct` | [`LANPLAY.PAS:635`](../../../../src/main/LANPLAY.PAS#L635) |
| 4 | LAN | lan-command |  | LAN command | Apply a guest gameplay command on the host. |  | `LANCMD.ApplyLanCommand` | [`LANGAME.PAS:413`](../../../../src/main/LANGAME.PAS#L413) |
| 5 | LAN | lan-turn |  | LAN turn | Wire the host turn control to the button click handler. |  | `TLanGame.TurnButtonClick` | [`LANGAME.PAS:428`](../../../../src/main/LANGAME.PAS#L428) |
| 6 | LAN | lan-outcome |  | LAN outcome | Evaluate match outcome from calendar and company finances. |  | `DecideLanOutcome` | [`ABRECHNE.PAS:360`](../../../../src/main/ABRECHNE.PAS#L360) |
| 7 | LAN | lan-save-check |  | LAN save check | Check the LAN save envelope before loading the world. |  | `CheckLanSave` | [`MONITOR.PAS:1235`](../../../../src/main/MONITOR.PAS#L1235) |
| 8 | LAN | lan-world |  | LAN world | Validate the snapshot and copy its changes onto the guest world. |  | `LANWORLD.ApplyWorld` | [`LANGAME.PAS:338`](../../../../src/main/LANGAME.PAS#L338) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `lan-peer` | LAN peer | Start the LAN peer with capture and action callbacks. |
| `lan-publish` | LAN publish | Publish the active host snapshot on its polling interval. |
| `lan-receive` | LAN receive | Receive a state packet on the active guest. |
| `lan-action` | LAN action | Deliver an action carrying the current guest turn token. |
| `lan-command` | LAN command | Apply a guest gameplay command on the host. |
| `lan-turn` | LAN turn | Wire the host turn control to the button click handler. |
| `lan-outcome` | LAN outcome | Evaluate match outcome from calendar and company finances. |
| `lan-save-check` | LAN save check | Check the LAN save envelope before loading the world. |
| `lan-world` | LAN world | Validate and copy the snapshot onto the guest world. |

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

- [Guest snapshot receipt](lan-receive.md) (HD / network mod only) · An active guest decodes the changes to its world, turn token and figures and commits the baseline after the application callback succeeds.
- [Guest world commands](lan-command.md) (HD / network mod only) · The application decodes a six-byte command, checks map points, and dispatches the operation for the host active company.
- [Guest world validation and install](lan-world.md) (HD / network mod only) · The guest validates the changes of a world snapshot, replaces the building lists if buildings came or went, and installs the changed tiles and fields before refreshing its views.
- [Host action delivery](lan-action.md) (HD / network mod only) · Action receipt enforces the per-second window and current turn token before dispatching a pass or world command.
- [Host snapshot publication](lan-publish.md) (HD / network mod only) · The host collects figures every tick. It then captures a world, encodes both against what it sent last, and advances the baseline when it queues the packet.
- [Host turn control](lan-turn.md) (HD / network mod only) · The host can pass or reclaim the company turn, and reconnection, disconnection, saving and match outcome govern simulation availability.
- [LAN match outcome](lan-outcome.md) (HD / network mod only) · At the victory year the match compares net worth. Earlier years end only on sustained bankruptcy.
- [LAN peer connection](lan-peer.md) (HD / network mod only) · A nonblocking TCP peer moves through dial or accept, approval, active service, and cleanup.
- [LAN save envelope](lan-save-check.md) (HD / network mod only) · CheckLanSave tests the file size, LAN tag, saved turn and checksum before the caller decodes the game body.

## Notes

- Experimental atlas of the multiplayer source.
- Events provide entry points into independent submodels. Each listed source line anchors the operation and the navigation does not describe mandatory execution order.
