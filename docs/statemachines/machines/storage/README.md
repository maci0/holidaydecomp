# storage state machines

Generated. Do not edit.

[Atlas](../../README.md) · [Coverage](../../coverage.md)

12 machines, 67 states, 106 transitions. 8 of 8 source files ruled on.

## Hierarchy

- [Files, state and resources](storage-overview.md) (dispatcher, level 1, 12 states)
  - [Core game records](core-state-stream.md) (protocol, level 2, 4 states)
  - [English game resource lifecycle](game-resources.md) (lifecycle, level 2, 6 states)
  - [Experimental LAN save replacement](lan-save-replacement.md) (HD / network mod only) (protocol, level 2, 6 states)
  - [Experimental LAN save restore](lan-save-restore.md) (HD / network mod only) (protocol, level 2, 7 states)
  - [In-game file menu](file-menu.md) (fsm, level 2, 2 states)
  - [News monitor queue and playback](news-monitor-playback.md) (fsm, level 2, 7 states)
  - [Retail game save stream](retail-save-stream.md) (protocol, level 2, 5 states)
  - [Saved window table restore](window-state-restore.md) (protocol, level 2, 5 states)
  - [Startup map loader](startup-map-loader.md) (fsm, level 2, 3 states)
  - [Terrain map export](terrain-export.md) (sequence, level 2, 5 states)
  - [Win32 data span initialization](win32-data-spans.md) (HD / network mod only) (sequence, level 2, 5 states)

## All machines

| Machine | Kind | Level | States | Transitions | Evidence | Summary |
| --- | --- | ---: | ---: | ---: | --- | --- |
| [Core game records](core-state-stream.md) | protocol | 2 | 4 | 6 | source | The core snapshot traverses options, terrain and actor grids, then viewport, render and scenario fields. |
| [English game resource lifecycle](game-resources.md) | lifecycle | 2 | 6 | 7 | source | The English resource unit allocates shared storage, loads content and initialization tables, then releases the session and shared resources in order. |
| [Experimental LAN save replacement](lan-save-replacement.md) (HD / network mod only) | protocol | 2 | 6 | 9 | source | The multiplayer saver validates the destination, writes a temporary file in the same directory and replaces the destination after the write. |
| [Experimental LAN save restore](lan-save-restore.md) (HD / network mod only) | protocol | 2 | 7 | 8 | source | The multiplayer loader checks the LAN save before reading game data, then restores the saved multiplayer turn and active finance account. |
| [Files, state and resources](storage-overview.md) | dispatcher | 1 | 12 | 11 | source | Storage entry points cover startup selection, the in-game File dialog, binary state streams, and resource allocation. |
| [In-game file menu](file-menu.md) | fsm | 2 | 2 | 10 | source | The file menu suspends the other windows and routes save and load commands through filename focus and row selection. |
| [News monitor queue and playback](news-monitor-playback.md) | fsm | 2 | 7 | 26 | source | New stories enter the rolling news queue. Category options determine automatic presentation, and the monitor switches from narration or a timed wait to video or closure. |
| [Retail game save stream](retail-save-stream.md) | protocol | 2 | 5 | 8 | source | The retail reader and writer traverse a fixed sequence of subsystem records after the six-byte prefix. |
| [Saved window table restore](window-state-restore.md) | protocol | 2 | 5 | 9 | source | The German economy-state reader restores window records in table order with reserved slots and special visibility handlers. |
| [Startup map loader](startup-map-loader.md) | fsm | 2 | 3 | 4 | source | The startup picker scans map basenames and defers a valid selection to the background startup timer. |
| [Terrain map export](terrain-export.md) | sequence | 2 | 5 | 4 | source | Terrain export writes a distinct map envelope around the terrain snapshot. |
| [Win32 data span initialization](win32-data-spans.md) (HD / network mod only) | sequence | 2 | 5 | 4 | source | The Win32 initialization rebuilds selected cross-chunk data tables and checks adjacency where the original layout is still used directly. |
