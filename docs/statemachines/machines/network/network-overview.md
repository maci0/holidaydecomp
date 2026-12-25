# LAN multiplayer

Generated from [`data/network/network-overview.json`](../../data/network/network-overview.json). Do not edit.

[Atlas](../../README.md) / [network](README.md) / [Holiday Island](../app/holiday-island.md)

The host owns the simulation and shares world snapshots. The guest sends commands at any time and carries them out at once in its own game, which also foresees the host's ticks. The host's world then confirms or corrects both.

**HD / network mod only.**

[HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/network-overview)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| dispatcher | 1 (Slice overview) | 13 | 12 |  |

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
    state "LAN control" as s6
    state "LAN outcome" as s7
    state "LAN save check" as s8
    state "LAN world" as s9
    state "Pointer sharing" as s10
    state "Other pointer" as s11
    state "Sounds" as s12
    [*] --> s0
    s0 --> s1: lan-peer
    s0 --> s2: lan-publish
    s0 --> s3: lan-receive
    s0 --> s4: lan-action
    s0 --> s5: lan-command
    s0 --> s6: lan-control
    s0 --> s7: lan-outcome
    s0 --> s8: lan-save-check
    s0 --> s9: lan-world
    s0 --> s10: lan-pointer-share
    s0 --> s11: lan-pointer-view
    s0 --> s12: lan-sound
    s1 --> [*]
    s2 --> [*]
    s3 --> [*]
    s4 --> [*]
    s5 --> [*]
    s6 --> [*]
    s7 --> [*]
    s8 --> [*]
    s9 --> [*]
    s10 --> [*]
    s11 --> [*]
    s12 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| LAN |  | initial | Select a host, guest, or saved-game operation to inspect. |  |
| LAN peer |  | final | A nonblocking TCP peer moves through dial or accept, approval, active service, and cleanup. | [LAN peer connection](lan-peer.md) (HD / network mod only) |
| LAN publish |  | final | The host codes the figures of each tick and queues a message at once if the guest would see something else than it foresees, otherwise after 30 ticks. | [Host state publication](lan-publish.md) (HD / network mod only) |
| LAN receive |  | final | An active guest foresees the host's ticks, replaces them by those of a message and installs a changed world at once. | [Guest snapshot receipt](lan-receive.md) (HD / network mod only) |
| LAN action |  | final | Action receipt enforces the per-second window and the guest's permission before the host does what the guest's game has done already. | [Host action delivery](lan-action.md) (HD / network mod only) |
| LAN command |  | final | A command of up to six bytes runs by the same rules in the guest's game and then in the host's. | [Guest world commands](lan-command.md) (HD / network mod only) |
| LAN control |  | final | Both players act at any time. Only a match result stops the game. | [Company control](lan-control.md) (HD / network mod only) |
| LAN outcome |  | final | At the victory year the match compares net worth. Earlier years end only on sustained bankruptcy. | [LAN match outcome](lan-outcome.md) (HD / network mod only) |
| LAN save check |  | final | CheckLanSave tests the file size, LAN tag, saved turn and checksum before the caller decodes the game body. | [LAN save envelope](lan-save-check.md) (HD / network mod only) |
| LAN world |  | final | The guest validates a complete world snapshot, allocates replacement lists and installs the new world before refreshing its actors and views. | [Guest world validation and install](lan-world.md) (HD / network mod only) |
| Pointer sharing |  | final | Each player sends where they point. | [Sharing the pointer](lan-pointer-share.md) (HD / network mod only) |
| Other pointer |  | final | The other player's pointer glides over the map. | [Showing the other pointer](lan-pointer-view.md) (HD / network mod only) |
| Sounds |  | final | The host passes the island's sounds on to the guest. | [Sounds of both players](lan-sound.md) (HD / network mod only) |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | LAN | lan-peer |  | LAN peer | Start the LAN peer with the game's side of the connection. |  | `LANPLAY.StartHost` | [`LANGAME.PAS:654`](../../../../src/main/LANGAME.PAS#L654) |
| 1 | LAN | lan-publish |  | LAN publish | Publish the world and the figures of the last game ticks. |  | `TLanPeer.PublishState` | [`LANPLAY.PAS:1307`](../../../../src/main/LANPLAY.PAS#L1307) |
| 2 | LAN | lan-receive |  | LAN receive | Receive a state packet on the active guest. |  | `TLanPeer.ReceiveState` | [`LANPLAY.PAS:869`](../../../../src/main/LANPLAY.PAS#L869) |
| 3 | LAN | lan-action |  | LAN action | Deliver an action of the guest. |  | `TGameSide.Act` | [`LANPLAY.PAS:882`](../../../../src/main/LANPLAY.PAS#L882) |
| 4 | LAN | lan-command |  | LAN command | Apply a guest gameplay command. |  | `LANCMD.ApplyLanCommand` | [`LANGAME.PAS:560`](../../../../src/main/LANGAME.PAS#L560) |
| 5 | LAN | lan-control |  | LAN control | Wire the state button to its click handler. |  | `TLanGame.StateButtonClick` | [`LANGAME.PAS:586`](../../../../src/main/LANGAME.PAS#L586) |
| 6 | LAN | lan-outcome |  | LAN outcome | Evaluate match outcome from calendar and company finances. |  | `DecideLanOutcome` | [`ABRECHNE.PAS:393`](../../../../src/main/ABRECHNE.PAS#L393) |
| 7 | LAN | lan-save-check |  | LAN save check | Check the LAN save envelope before loading the world. |  | `CheckLanSave` | [`MONITOR.PAS:1333`](../../../../src/main/MONITOR.PAS#L1333) |
| 8 | LAN | lan-world |  | LAN world | Validate the snapshot and copy its changes onto the guest world. |  | `LANWORLD.ApplyWorld` | [`LANGAME.PAS:432`](../../../../src/main/LANGAME.PAS#L432) |
| 9 | LAN | lan-pointer-share |  | Pointer sharing | Each player sends where they point. |  | `LANPLAY.SendCursor` | [`LANCURS.PAS:177`](../../../../src/main/LANCURS.PAS#L177) |
| 10 | LAN | lan-pointer-view |  | Other pointer | The other player's pointer glides over the map. |  | `LANCURS.DrawOtherCursor` | [`FRAMES.PAS:184`](../../../../src/main/FRAMES.PAS#L184) |
| 11 | LAN | lan-sound |  | Sounds | The host passes the island's sounds on to the guest. |  | `LANSOUND.PlaysHere` | [`WAVEFX.PAS:229`](../../../../src/main/WAVEFX.PAS#L229) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `lan-peer` | LAN peer | Start the LAN peer with the game's side of the connection. |
| `lan-publish` | LAN publish | Publish the state of the active host. |
| `lan-receive` | LAN receive | Receive a state packet on the active guest. |
| `lan-action` | LAN action | Deliver an action of the guest. |
| `lan-command` | LAN command | Apply a guest gameplay command. |
| `lan-control` | LAN control | Wire the state button to its click handler. |
| `lan-outcome` | LAN outcome | Evaluate match outcome from calendar and company finances. |
| `lan-save-check` | LAN save check | Check the LAN save envelope before loading the world. |
| `lan-world` | LAN world | Validate and copy the snapshot onto the guest world. |
| `lan-pointer-share` | Pointer sharing | Each player sends where they point. |
| `lan-pointer-view` | Other pointer | The other player's pointer glides over the map. |
| `lan-sound` | Sounds | The host passes the island's sounds on to the guest. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `StartLanGame` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |
| `StopLanGame` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |
| `TGameSide.Capture` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |
| `TGameSide.Apply` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |
| `TGameSide.Act` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |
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

- [Company control](lan-control.md) (HD / network mod only) · Both players act at any time. The host carries out each guest action as company two, or as company one if the players share it. Only a match result stops the game.
- [Guest snapshot receipt](lan-receive.md) (HD / network mod only) · An active guest makes each tick at the moment when the host's game does, foreseeing what the figures do. A message replaces foreseen ticks by the host's and installs a changed world at once.
- [Guest world commands](lan-command.md) (HD / network mod only) · A command of up to six bytes runs by the same rules in the guest's game and, for the guest's company, in the host's. The guest sends it first and then carries it out. It names an operation and up to two map points.
- [Guest world validation and install](lan-world.md) (HD / network mod only) · The guest validates what differs between a world snapshot and its own world, replaces the building lists if buildings came or went, and installs the changed tiles and fields before refreshing its views.
- [Host action delivery](lan-action.md) (HD / network mod only) · Action receipt enforces the per-second window and the guest's permission before the host does what the guest's game does already. The host answers at once if the guest does not see the result yet.
- [Host state publication](lan-publish.md) (HD / network mod only) · The host codes the figures of every game tick into an open message. The guest foresees most ticks by itself, so the message leaves at once only if the guest would see something else, and otherwise after 30 ticks, together with the world's changes and a report.
- [LAN match outcome](lan-outcome.md) (HD / network mod only) · At the victory year the match compares net worth. Earlier years end only on sustained bankruptcy.
- [LAN peer connection](lan-peer.md) (HD / network mod only) · A nonblocking TCP peer moves through dial or accept, approval, active service, and cleanup.
- [LAN save envelope](lan-save-check.md) (HD / network mod only) · CheckLanSave tests the file size, LAN tag, saved turn and checksum before the caller decodes the game body.
- [Sharing the pointer](lan-pointer-share.md) (HD / network mod only) · Each player sends the place on the island they point at when it changed: at once, at most every 15 milliseconds, if the other player's view shows it there or showed it before, otherwise along with the next message.
- [Showing the other pointer](lan-pointer-view.md) (HD / network mod only) · The other player's pointer is an arrow in the company's color with the name below, at the place of the last message.
- [Sounds of both players](lan-sound.md) (HD / network mod only) · Only the host's game knows when the island makes a sound. It plays what its own player sees and passes on what the guest's player sees, the same sound at most every 300 milliseconds.

## Notes

- Experimental atlas of the multiplayer source.
- Events provide entry points into independent submodels. Each listed source line anchors the operation and the navigation does not describe mandatory execution order.
