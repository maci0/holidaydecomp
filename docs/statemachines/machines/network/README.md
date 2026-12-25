# network state machines

Generated. Do not edit.

[Atlas](../../README.md) · [Coverage](../../coverage.md)

13 machines, 90 states, 149 transitions. 9 of 9 source files ruled on.

## Hierarchy

- [LAN multiplayer](network-overview.md) (HD / network mod only) (dispatcher, level 1, 13 states)
  - [Company control](lan-control.md) (HD / network mod only) (fsm, level 2, 3 states)
  - [Guest snapshot receipt](lan-receive.md) (HD / network mod only) (protocol, level 2, 6 states)
  - [Guest world commands](lan-command.md) (HD / network mod only) (dispatcher, level 2, 8 states)
  - [Guest world validation and install](lan-world.md) (HD / network mod only) (sequence, level 2, 10 states)
  - [Host action delivery](lan-action.md) (HD / network mod only) (dispatcher, level 2, 9 states)
  - [Host snapshot publication](lan-publish.md) (HD / network mod only) (protocol, level 2, 7 states)
  - [LAN match outcome](lan-outcome.md) (HD / network mod only) (dispatcher, level 2, 8 states)
  - [LAN peer connection](lan-peer.md) (HD / network mod only) (lifecycle, level 2, 9 states)
  - [LAN save envelope](lan-save-check.md) (HD / network mod only) (sequence, level 2, 7 states)
  - [Sharing the pointer](lan-pointer-share.md) (HD / network mod only) (fsm, level 2, 2 states)
  - [Showing the other pointer](lan-pointer-view.md) (HD / network mod only) (fsm, level 2, 4 states)
  - [Sounds of both players](lan-sound.md) (HD / network mod only) (dispatcher, level 2, 4 states)

## All machines

| Machine | Kind | Level | States | Transitions | Evidence | Summary |
| --- | --- | ---: | ---: | ---: | --- | --- |
| [Company control](lan-control.md) (HD / network mod only) | fsm | 2 | 3 | 8 | source | Both players act at any time. The host carries out each guest action as company two. Saving and a match result pause the game. |
| [Guest snapshot receipt](lan-receive.md) (HD / network mod only) | protocol | 2 | 6 | 6 | source | An active guest decodes the changes to its world, permission and figures and commits the baseline after the application callback succeeds. |
| [Guest world commands](lan-command.md) (HD / network mod only) | dispatcher | 2 | 8 | 22 | source | The application decodes a six-byte command, checks map points, and dispatches the operation for the host active company. |
| [Guest world validation and install](lan-world.md) (HD / network mod only) | sequence | 2 | 10 | 13 | source | The guest validates the changes of a world snapshot, replaces the building lists if buildings came or went, and installs the changed tiles and fields before refreshing its views. |
| [Host action delivery](lan-action.md) (HD / network mod only) | dispatcher | 2 | 9 | 11 | source | Action receipt enforces the per-second window and the guest's permission before dispatching a world command. |
| [Host snapshot publication](lan-publish.md) (HD / network mod only) | protocol | 2 | 7 | 9 | source | The host collects figures every tick. It then captures a world, encodes both against what it sent last, and advances the baseline when it queues the packet. |
| [LAN match outcome](lan-outcome.md) (HD / network mod only) | dispatcher | 2 | 8 | 10 | source | At the victory year the match compares net worth. Earlier years end only on sustained bankruptcy. |
| [LAN multiplayer](network-overview.md) (HD / network mod only) | dispatcher | 1 | 13 | 12 | source | The host owns simulation and shares world snapshots. The guest receives state and sends commands at any time. |
| [LAN peer connection](lan-peer.md) (HD / network mod only) | lifecycle | 2 | 9 | 25 | source | A nonblocking TCP peer moves through dial or accept, approval, active service, and cleanup. |
| [LAN save envelope](lan-save-check.md) (HD / network mod only) | sequence | 2 | 7 | 9 | source | CheckLanSave tests the file size, LAN tag, saved turn and checksum before the caller decodes the game body. |
| [Sharing the pointer](lan-pointer-share.md) (HD / network mod only) | fsm | 2 | 2 | 6 | source | Each player sends the place on the island they point at. It goes out at most every 50 milliseconds, only when it changed and only while nothing else waits to be sent. |
| [Showing the other pointer](lan-pointer-view.md) (HD / network mod only) | fsm | 2 | 4 | 8 | source | The other player's pointer glides to its newest place as an arrow in the company's color with the name below. |
| [Sounds of both players](lan-sound.md) (HD / network mod only) | dispatcher | 2 | 4 | 10 | source | Only the host's game knows when the island makes a sound. It plays what its own player sees and passes the sound on, the same one at most every 300 milliseconds. |
