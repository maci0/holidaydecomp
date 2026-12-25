# network state machines

Generated. Do not edit.

[Atlas](../../README.md) · [Coverage](../../coverage.md)

13 machines, 89 states, 155 transitions. 10 of 10 source files ruled on.

## Hierarchy

- [LAN multiplayer](network-overview.md) (HD / network mod only) (dispatcher, level 1, 13 states)
  - [Company control](lan-control.md) (HD / network mod only) (fsm, level 2, 3 states)
  - [Guest snapshot receipt](lan-receive.md) (HD / network mod only) (protocol, level 2, 4 states)
  - [Guest world commands](lan-command.md) (HD / network mod only) (dispatcher, level 2, 8 states)
  - [Guest world validation and install](lan-world.md) (HD / network mod only) (sequence, level 2, 10 states)
  - [Host action delivery](lan-action.md) (HD / network mod only) (dispatcher, level 2, 10 states)
  - [Host state publication](lan-publish.md) (HD / network mod only) (protocol, level 2, 7 states)
  - [LAN match outcome](lan-outcome.md) (HD / network mod only) (dispatcher, level 2, 8 states)
  - [LAN peer connection](lan-peer.md) (HD / network mod only) (lifecycle, level 2, 9 states)
  - [LAN save envelope](lan-save-check.md) (HD / network mod only) (sequence, level 2, 7 states)
  - [Sharing the pointer](lan-pointer-share.md) (HD / network mod only) (fsm, level 2, 2 states)
  - [Showing the other pointer](lan-pointer-view.md) (HD / network mod only) (fsm, level 2, 4 states)
  - [Sounds of both players](lan-sound.md) (HD / network mod only) (dispatcher, level 2, 4 states)

## All machines

| Machine | Kind | Level | States | Transitions | Evidence | Summary |
| --- | --- | ---: | ---: | ---: | --- | --- |
| [Company control](lan-control.md) (HD / network mod only) | fsm | 2 | 3 | 8 | source | Both players act at any time. The host carries out each guest action as company two, or as company one if the players share it. Only a match result stops the game. |
| [Guest snapshot receipt](lan-receive.md) (HD / network mod only) | protocol | 2 | 4 | 9 | source | An active guest makes each tick at the moment when the host's game does, foreseeing what the figures do. A message replaces foreseen ticks by the host's and installs a changed world at once. |
| [Guest world commands](lan-command.md) (HD / network mod only) | dispatcher | 2 | 8 | 22 | source | A command of up to six bytes runs by the same rules in the guest's game and, for the guest's company, in the host's. The guest sends it first and then carries it out. It names an operation and up to two map points. |
| [Guest world validation and install](lan-world.md) (HD / network mod only) | sequence | 2 | 10 | 13 | source | The guest validates what differs between a world snapshot and its own world, replaces the building lists if buildings came or went, and installs the changed tiles and fields before refreshing its views. |
| [Host action delivery](lan-action.md) (HD / network mod only) | dispatcher | 2 | 10 | 12 | source | Action receipt enforces the per-second window and the guest's permission before the host does what the guest's game does already. The host answers at once if the guest does not see the result yet. |
| [Host state publication](lan-publish.md) (HD / network mod only) | protocol | 2 | 7 | 12 | source | The host codes the figures of every game tick into an open message. The guest foresees most ticks by itself, so the message leaves at once only if the guest would see something else, and otherwise after 30 ticks, together with the world's changes and a report. |
| [LAN match outcome](lan-outcome.md) (HD / network mod only) | dispatcher | 2 | 8 | 10 | source | At the victory year the match compares net worth. Earlier years end only on sustained bankruptcy. |
| [LAN multiplayer](network-overview.md) (HD / network mod only) | dispatcher | 1 | 13 | 12 | source | The host owns the simulation and shares world snapshots. The guest sends commands at any time and carries them out at once in its own game, which also foresees the host's ticks. The host's world then confirms or corrects both. |
| [LAN peer connection](lan-peer.md) (HD / network mod only) | lifecycle | 2 | 9 | 26 | source | A nonblocking TCP peer moves through dial or accept, approval, active service, and cleanup. |
| [LAN save envelope](lan-save-check.md) (HD / network mod only) | sequence | 2 | 7 | 9 | source | CheckLanSave tests the file size, LAN tag, saved turn and checksum before the caller decodes the game body. |
| [Sharing the pointer](lan-pointer-share.md) (HD / network mod only) | fsm | 2 | 2 | 6 | source | Each player sends the place on the island they point at when it changed: at once, at most every 15 milliseconds, if the other player's view shows it there or showed it before, otherwise along with the next message. |
| [Showing the other pointer](lan-pointer-view.md) (HD / network mod only) | fsm | 2 | 4 | 6 | source | The other player's pointer is an arrow in the company's color with the name below, at the place of the last message. |
| [Sounds of both players](lan-sound.md) (HD / network mod only) | dispatcher | 2 | 4 | 10 | source | Only the host's game knows when the island makes a sound. It plays what its own player sees and passes on what the guest's player sees, the same sound at most every 300 milliseconds. |
