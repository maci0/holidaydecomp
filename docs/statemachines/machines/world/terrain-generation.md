# Terrain generation

Generated from [`data/world/terrain-generation.json`](../../data/world/terrain-generation.json). Do not edit.

[Atlas](../../README.md) / [world](README.md) / [Holiday Island](../app/holiday-island.md) / [World and map](world-overview.md)

Set up blank terrain for a supplied map or build a new landscape in ordered passes.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/terrain-generation) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/terrain-generation)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| sequence | 2 (Feature) | 9 | 12 |  |

![Terrain generation](../../svg/world/terrain-generation.svg)

```mermaid
stateDiagram-v2
    state "Start" as s0
    state "Choose generator" as s1
    state "Smooth" as s2
    state "Slopes" as s3
    state "Variants" as s4
    state "Rivers" as s5
    state "Regions" as s6
    state "Coarse effects" as s7
    state "Complete" as s8
    [*] --> s0
    s0 --> s8: initialize [loadMap || scenario]
    s0 --> s1: initialize [!loadMap && !scenario]
    s1 --> s2: [generator == 0]
    s1 --> s2: [generator == 1]
    s1 --> s2: [generator == 2]
    s1 --> s2: [generator ＜ 0 || generator ＞ 2]
    s2 --> s3
    s3 --> s4
    s4 --> s5
    s5 --> s6
    s6 --> s7
    s7 --> s8
    s8 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Start |  | initial | Terrain initialization is about to inspect startup flags. |  |
| Choose generator |  | choice | The layers are clear and the polygon work buffers are allocated. |  |
| Smooth |  | normal | The polygon work buffers can be released before smoothing. |  |
| Slopes |  | normal | The height grid has been smoothed. |  |
| Variants |  | normal | Tile slopes are ready for variants and scenery. |  |
| Rivers |  | normal | The base terrain and palm trees have been populated. | [River generation](river-generation.md) |
| Regions |  | normal | All requested river attempts have finished. |  |
| Coarse effects |  | normal | Land regions have been rebuilt after the river pass. |  |
| Complete |  | final | Terrain initialization reports 100 percent progress. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Start | initialize | `loadMap \|\| scenario` | Complete | Clear layers for a load or scenario and finish progress immediately. | `progress = 100` | `ShowProgressMessage(3)` `ResetMapLayers` `UpdateProgressPercent(100)` | [`MAP.PAS:3065`](../../../../src/main/MAP.PAS#L3065) |
| 1 | Start | initialize | `!loadMap && !scenario` | Choose generator | Clear layers and allocate the two polygon work buffers. | `progress = 5` | `ShowProgressMessage(1)` `ResetMapLayers` `UpdateProgressPercent(5)` `GetMem (mask and backup)` | [`MAP.PAS:3077`](../../../../src/main/MAP.PAS#L3077) |
| 2 | Choose generator | automatic | `generator == 0` | Smooth | Raise terrain along the closed path. |  | `GenerateClosedPathTerrain` | [`MAP.PAS:3080`](../../../../src/main/MAP.PAS#L3080) |
| 3 | Choose generator | automatic | `generator == 1` | Smooth | Scatter twenty terrain groups around the map. |  | `GenerateScatteredTerrain(20)` | [`MAP.PAS:3081`](../../../../src/main/MAP.PAS#L3081) |
| 4 | Choose generator | automatic | `generator == 2` | Smooth | Generate terrain around the central area. |  | `GenerateCentralTerrain` | [`MAP.PAS:3082`](../../../../src/main/MAP.PAS#L3082) |
| 5 | Choose generator | automatic | `generator < 0 \|\| generator > 2` | Smooth | Proceed to smoothing when the selector matches no generator. |  |  | [`MAP.PAS:3084`](../../../../src/main/MAP.PAS#L3084) |
| 6 | Smooth | automatic |  | Slopes | Release both polygon buffers and smooth the height grid. | `progress = 32` | `FreeMem (mask and backup)` `UpdateProgressPercent(26)` `SmoothTerrainHeights` `UpdateProgressPercent(32)` | [`MAP.PAS:3084`](../../../../src/main/MAP.PAS#L3084) |
| 7 | Slopes | automatic |  | Variants | Recompute slopes across the map after smoothing. | `progress = 48` | `UpdateAllTerrainSlopes` `UpdateProgressPercent(48)` | [`MAP.PAS:3089`](../../../../src/main/MAP.PAS#L3089) |
| 8 | Variants | automatic |  | Rivers | Populate tile variants and palm trees before laying rivers. | `progress = 51` | `PopulateTerrainVariantsAndPalmTrees` `UpdateProgressPercent(51)` | [`MAP.PAS:3091`](../../../../src/main/MAP.PAS#L3091) |
| 9 | Rivers | automatic |  | Regions | Attempt the configured number of rivers. | `progress = 70` | `GenerateRivers` `UpdateProgressPercent(70)` | [`MAP.PAS:3093`](../../../../src/main/MAP.PAS#L3093) |
| 10 | Regions | automatic |  | Coarse effects | Rebuild connected land regions for subsequent world logic. | `progress = 74` | `RebuildLandRegions` `UpdateProgressPercent(74)` | [`MAP.PAS:3095`](../../../../src/main/MAP.PAS#L3095) |
| 11 | Coarse effects | automatic |  | Complete | Apply the initial coarse map effects and finish progress. | `progress = 100` | `ApplyInitialCoarseMapEffects` `UpdateProgressPercent(100)` | [`MAP.PAS:3097`](../../../../src/main/MAP.PAS#L3097) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `initialize` | Initialize | Invoke terrain setup during world initialization. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `loadMap` | input | bool | 0 |  | Startup requests a supplied map. |
| `scenario` | input | bool | 0 |  | Startup is in scenario mode. |
| `generator` | input | int | 0 | 0 = Closed path, 1 = Scattered, 2 = Central | TerrainGeneratorMode selects the polygon pass. |
| `progress` | output | int | 0 | 0..100 | Most recent displayed progress percent. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `InitializeMapTerrain` | Object Pascal source |  | [`MAP.PAS`](../../../../src/main/MAP.PAS) |

## Sub-machines

- [River generation](river-generation.md) · Place one river source and extend the channel until it reaches zero height or fails.

## Notes

- The simulator treats the terrain grid and random generation routines as opaque calls.
