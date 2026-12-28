# Shared game resource lifecycle

Generated from [`data/storage/game-resources.json`](../../data/storage/game-resources.json). Do not edit.

[Atlas](../../README.md) / [storage](README.md) / [Holiday Island](../app/holiday-island.md) / [Files, state and resources](storage-overview.md)

The shared GAMELOAD resource unit allocates storage, loads content and initialization tables, then releases the session and shared resources in order.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/game-resources) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/game-resources)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| lifecycle | 2 (Feature) | 6 | 7 |  |

![Shared game resource lifecycle](../../svg/storage/game-resources.svg)

```mermaid
stateDiagram-v2
    state "Unallocated" as s0
    state "Base resources allocated" as s1
    state "Tables loaded" as s2
    state "Bitmaps loaded" as s3
    state "Subsystems ready" as s4
    state "Releasing session" as s5
    [*] --> s0
    s0 --> s1: initialize
    s1 --> s1: generate
    s1 --> s2: load
    s2 --> s3
    s3 --> s4
    s4 --> s5: release
    s5 --> s0
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Unallocated |  | initial | Session resource initialization has yet to allocate the base storage. |  |
| Base resources allocated |  | normal | Map grids, layers and game data storage are available. |  |
| Tables loaded |  | normal | The data tables have been loaded and startup progress has reached seven percent. |  |
| Bitmaps loaded |  | normal | The bitmap load has completed and startup progress has reached fifty percent. |  |
| Subsystems ready |  | normal | Session subsystems are initialized and progress reached one hundred percent. |  |
| Releasing session |  | normal | Actor frame updates and the animation timer have stopped during teardown. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Unallocated | initialize |  | Base resources allocated | Seed randomness and initialize the economy, map, font, audio and text resources. | `percent = 0` | `InitializeMapDataGrids` `AllocateMapLayers` `InitializeGameDataTables` `InitializeIsometricCoordinateGrid` `InitializeFontResources` `InitializeWaveMixer` | [`GAMELOAD.PAS:265`](../../../../src/main/GAMELOAD.PAS#L265) |
| 1 | Base resources allocated | generate |  | Base resources allocated | Set the busy cursor, generate map terrain and reset the cursor. |  | `MAP.InitializeMapTerrain` | [`GAMELOAD.PAS:296`](../../../../src/main/GAMELOAD.PAS#L296) |
| 2 | Base resources allocated | load |  | Tables loaded | Report one percent, load the game data tables, then report seven percent. | `percent = 7` | `LoadGameDataTables` `WASNUN.UpdateProgressPercent` | [`GAMELOAD.PAS:306`](../../../../src/main/GAMELOAD.PAS#L306) |
| 3 | Tables loaded | automatic |  | Bitmaps loaded | Load the bitmaps and update progress to fifty percent. | `percent = 50` | `LoadGameBitmaps` `WASNUN.UpdateProgressPercent` | [`GAMELOAD.PAS:308`](../../../../src/main/GAMELOAD.PAS#L308) |
| 4 | Bitmaps loaded | automatic |  | Subsystems ready | Initialize calendar, accounting, animation and remaining subsystems before reporting one hundred percent. | `percent = 100` | `InitializeGameSubsystems` `WASNUN.UpdateProgressPercent` | [`GAMELOAD.PAS:310`](../../../../src/main/GAMELOAD.PAS#L310) |
| 5 | Subsystems ready | release |  | Releasing session | Disable actor frames, pause animation, hide the file menu and release session subsystems. |  | `SCHIRM.PauseMainAnimationTimer` `MONITOR.FreeNewsMonitorResources` `DARSTELL.FreeRenderTables` | [`GAMELOAD.PAS:324`](../../../../src/main/GAMELOAD.PAS#L324) |
| 6 | Releasing session | automatic |  | Unallocated | After freeing the session bitmaps, release shared tables, grids, audio and text resources. |  | `ReleaseGameResources` | [`GAMELOAD.PAS:373`](../../../../src/main/GAMELOAD.PAS#L373) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `initialize` | Initialize | Allocate base resources through the shared initialization routine. |
| `generate` | Generate terrain | Invoke the optional terrain generation wrapper with a busy cursor. |
| `load` | Load resources | Begin loading the session tables, artwork and subsystems. |
| `release` | Release session | Tear down the loaded game session. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `percent` | output | int | 0 | 0..100 | The last outer resource-loading progress percentage. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `InitializeGameResources` | Object Pascal source |  | [`GAMELOAD.PAS`](../../../../src/main/GAMELOAD.PAS) |
| `GenerateMapWithBusyCursor` | Object Pascal source |  | [`GAMELOAD.PAS`](../../../../src/main/GAMELOAD.PAS) |
| `LoadGameResources` | Object Pascal source |  | [`GAMELOAD.PAS`](../../../../src/main/GAMELOAD.PAS) |
| `InitializeGameSubsystems` | Object Pascal source |  | [`GAMELOAD.PAS`](../../../../src/main/GAMELOAD.PAS) |
| `ReleaseGameSession` | Object Pascal source |  | [`GAMELOAD.PAS`](../../../../src/main/GAMELOAD.PAS) |
| `ReleaseGameResources` | Object Pascal source |  | [`GAMELOAD.PAS`](../../../../src/main/GAMELOAD.PAS) |

## Notes

- Both retail editions share GAMELOAD for these entry points. PLUS calls ACHIEVE.OnSessionRelease and StopLanGame on release, clears MAP.GameCalendar after freeing it, and frees two additional bitmap slots which the retail cleanup leaves allocated. Terrain generation and session loading are separate caller operations.
