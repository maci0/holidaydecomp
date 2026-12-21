# network state machines

Generated. Do not edit.

[Atlas](../../README.md) · [Coverage](../../coverage.md)

10 machines, 80 states, 135 transitions. 5 of 5 source files ruled on.

## Hierarchy

- [LAN multiplayer](network-overview.md) (HD / network mod only) (dispatcher, level 1, 10 states)
  - [Guest snapshot receipt](lan-receive.md) (HD / network mod only) (protocol, level 2, 8 states)
  - [Guest world commands](lan-command.md) (HD / network mod only) (dispatcher, level 2, 8 states)
  - [Guest world validation and install](lan-world.md) (HD / network mod only) (sequence, level 2, 11 states)
  - [Host action delivery](lan-action.md) (HD / network mod only) (dispatcher, level 2, 9 states)
  - [Host snapshot publication](lan-publish.md) (HD / network mod only) (protocol, level 2, 8 states)
  - [Host turn control](lan-turn.md) (HD / network mod only) (fsm, level 2, 2 states)
  - [LAN match outcome](lan-outcome.md) (HD / network mod only) (dispatcher, level 2, 8 states)
  - [LAN peer connection](lan-peer.md) (HD / network mod only) (lifecycle, level 2, 9 states)
  - [LAN save envelope](lan-save-check.md) (HD / network mod only) (sequence, level 2, 7 states)

## All machines

| Machine | Kind | Level | States | Transitions | Evidence | Summary |
| --- | --- | ---: | ---: | ---: | --- | --- |
| [Guest snapshot receipt](lan-receive.md) (HD / network mod only) | protocol | 2 | 8 | 12 | source | An active guest reconstructs a snapshot or updates the turn token and commits the baseline after the application callback succeeds. |
| [Guest world commands](lan-command.md) (HD / network mod only) | dispatcher | 2 | 8 | 22 | source | The application decodes a six-byte command, checks map points, and dispatches the operation for the host active company. |
| [Guest world validation and install](lan-world.md) (HD / network mod only) | sequence | 2 | 11 | 15 | source | The guest validates a complete world snapshot, allocates replacement lists and installs the new world before refreshing its actors and views. |
| [Host action delivery](lan-action.md) (HD / network mod only) | dispatcher | 2 | 9 | 11 | source | Action receipt enforces the per-second window and current turn token before dispatching a pass or world command. |
| [Host snapshot publication](lan-publish.md) (HD / network mod only) | protocol | 2 | 8 | 14 | source | The host captures a world, chooses a full or delta message, and advances the baseline when it queues the packet. |
| [Host turn control](lan-turn.md) (HD / network mod only) | fsm | 2 | 2 | 9 | source | The host can pass or reclaim the company turn, and reconnection, disconnection, saving and match outcome govern simulation availability. |
| [LAN match outcome](lan-outcome.md) (HD / network mod only) | dispatcher | 2 | 8 | 10 | source | At the victory year the match compares net worth. Earlier years end only on sustained bankruptcy. |
| [LAN multiplayer](network-overview.md) (HD / network mod only) | dispatcher | 1 | 10 | 9 | source | The host owns simulation and shares world snapshots. The guest receives state and sends commands while its turn token is active. |
| [LAN peer connection](lan-peer.md) (HD / network mod only) | lifecycle | 2 | 9 | 24 | source | A nonblocking TCP peer moves through dial or accept, approval, active service, and cleanup. |
| [LAN save envelope](lan-save-check.md) (HD / network mod only) | sequence | 2 | 7 | 9 | source | CheckLanSave tests the file size, LAN tag, saved turn and checksum before the caller decodes the game body. |
