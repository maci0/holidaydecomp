# Oil spill location and cleanup

Generated from [`data/world/oil-spill-picking.json`](../../data/world/oil-spill-picking.json). Do not edit.

[Atlas](../../README.md) / [world](README.md) / [Holiday Island](../app/holiday-island.md) / [World and map](world-overview.md)

Sample a coastal site, advance a short water-only random walk, and keep the resulting location for oil spill effects and cleanup.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/oil-spill-picking) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/oil-spill-picking)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| sequence | 2 (Feature) | 6 | 17 |  |

![Oil spill location and cleanup](../../svg/world/oil-spill-picking.svg)

```mermaid
stateDiagram-v2
    state "Pending" as s0
    state "Sample" as s1
    state "Walk" as s2
    state "Apply spill" as s3
    state "Spilling" as s4
    state "Cleaned" as s5
    [*] --> s0
    s0 --> s1: begin
    s1 --> s2: sample [baseKind == 2 && slope == 16 && sandWithinPatte…]
    s1 --> s1: sample [!(baseKind == 2 && slope == 16 && sandWithinPat…]
    s1 --> s3: sample [!(baseKind == 2 && slope == 16 && sandWithinPat…]
    s3 --> s4
    s4 --> s5: finish [compensationEnabled]
    s4 --> s5: finish [!compensationEnabled]
    s2 --> s2: step [(stepBase != 2 || stepSlope != 16) && steps ＜ 50]
    s2 --> s3: step [(stepBase != 2 || stepSlope != 16) && steps == …]
    s2 --> s2: step [(stepBase == 2 && stepSlope == 16 && occupied) …]
    s2 --> s3: step [(stepBase == 2 && stepSlope == 16 && occupied) …]
    s2 --> s2: step [(stepBase == 2 && stepSlope == 16 && !occupied …]
    s2 --> s3: step [(stepBase == 2 && stepSlope == 16 && !occupied …]
    s2 --> s2: step [(stepBase == 2 && stepSlope == 16 && !occupied …]
    s2 --> s3: step [(stepBase == 2 && stepSlope == 16 && !occupied …]
    s2 --> s2: step [(stepBase == 2 && stepSlope == 16 && !occupied …]
    s2 --> s3: step [(stepBase == 2 && stepSlope == 16 && !occupied …]
    s5 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Pending |  | initial | A timed event is ready to start the oil spill. |  |
| Sample |  | normal | Provide a random coordinate and the bounded terrain queries for that sample. |  |
| Walk |  | normal | Pick the next offset from the accepted water location. |  |
| Apply spill |  | choice | The final coordinate is ready for the spill effect. |  |
| Spilling |  | normal | The spill’s persistent center is available until its timed cleanup. |  |
| Cleaned |  | final | The map has been restored and the oil actor slots have been cleaned up. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Pending | begin |  | Sample | Start the search with up to 1,001 sampled map coordinates. |  |  | [`SOUND.PAS:327`](../../../../src/main/SOUND.PAS#L327) |
| 1 | Sample | sample | `baseKind == 2 && slope == 16 && sandWithinPattern` | Walk | Choose flat water with sand exactly two tiles away in at least one cardinal direction. | `attempts += 1`<br>`coordX = sampleX`<br>`coordY = sampleY`<br>`foundSite = 1`<br>`steps = 0` | `ReadBoundedTerrainBaseKind` `ReadBoundedTerrainSlopeKind` | [`SOUND.PAS:336`](../../../../src/main/SOUND.PAS#L336) |
| 2 | Sample | sample | `!(baseKind == 2 && slope == 16 && sandWithinPattern) && attempts < 1000` | Sample | Retain the latest sampled position and look again when it is unsuitable. | `attempts += 1`<br>`coordX = sampleX`<br>`coordY = sampleY` | `ReadBoundedTerrainBaseKind` `ReadBoundedTerrainSlopeKind` | [`SOUND.PAS:329`](../../../../src/main/SOUND.PAS#L329) |
| 3 | Sample | sample | `!(baseKind == 2 && slope == 16 && sandWithinPattern) && attempts == 1000` | Apply spill | When every sample was unsuitable, use the last sampled coordinate anyway. | `attempts += 1`<br>`coordX = sampleX`<br>`coordY = sampleY` |  | [`SOUND.PAS:362`](../../../../src/main/SOUND.PAS#L362) |
| 4 | Apply spill | automatic |  | Spilling | Set the output and center from the final coordinate, capture possible compensation and apply the coarse-map effect. | `centerX = coordX`<br>`centerY = coordY` | `ComputeActorPropertyValue(1)` `ScaleCoarseMapDiamondAndRedraw (50, 30, 0)` | [`SOUND.PAS:362`](../../../../src/main/SOUND.PAS#L362) |
| 5 | Spilling | finish | `compensationEnabled` | Cleaned | Restore the coarse-map effect, credit compensation to company one, and remove the oil actors. | `credited = compensationAmount` | `ScaleCoarseMapDiamondAndRedraw (50, 30, 1)` `AdjustActorBalance` `AddFinanceAccountValue` `RefreshFinanceTotalsIfVisible` `RemoveActorSlot` | [`SOUND.PAS:375`](../../../../src/main/SOUND.PAS#L375) |
| 6 | Spilling | finish | `!compensationEnabled` | Cleaned | Restore the coarse-map effect and remove the oil actors without a compensation transfer. |  | `ScaleCoarseMapDiamondAndRedraw (50, 30, 1)` `RemoveActorSlot` | [`SOUND.PAS:382`](../../../../src/main/SOUND.PAS#L382) |
| 7 | Walk | step | `(stepBase != 2 \|\| stepSlope != 16) && steps < 50` | Walk | An unsuitable neighbor consumes a step and leaves the coordinate unchanged. | `steps += 1` |  | [`SOUND.PAS:345`](../../../../src/main/SOUND.PAS#L345) |
| 8 | Walk | step | `(stepBase != 2 \|\| stepSlope != 16) && steps == 50` | Apply spill | An unsuitable neighbor consumes a step and leaves the coordinate unchanged. | `steps += 1` |  | [`SOUND.PAS:345`](../../../../src/main/SOUND.PAS#L345) |
| 9 | Walk | step | `(stepBase == 2 && stepSlope == 16 && occupied) && steps < 50` | Walk | Advance on flat water but leave an already occupied position without a new oil actor. | `steps += 1`<br>`coordX += dx`<br>`coordY += dy` | `HasAnyActorAtTile` | [`SOUND.PAS:349`](../../../../src/main/SOUND.PAS#L349) |
| 10 | Walk | step | `(stepBase == 2 && stepSlope == 16 && occupied) && steps == 50` | Apply spill | Advance on flat water but leave an already occupied position without a new oil actor. | `steps += 1`<br>`coordX += dx`<br>`coordY += dy` | `HasAnyActorAtTile` | [`SOUND.PAS:349`](../../../../src/main/SOUND.PAS#L349) |
| 11 | Walk | step | `(stepBase == 2 && stepSlope == 16 && !occupied && spawnRoll == 0) && steps < 50` | Walk | Advance on flat water and spawn the selected oil actor in the empty tile. | `steps += 1`<br>`coordX += dx`<br>`coordY += dy` | `HasAnyActorAtTile` `SpawnActorAtPosition(43)` | [`SOUND.PAS:351`](../../../../src/main/SOUND.PAS#L351) |
| 12 | Walk | step | `(stepBase == 2 && stepSlope == 16 && !occupied && spawnRoll == 0) && steps == 50` | Apply spill | Advance on flat water and spawn the selected oil actor in the empty tile. | `steps += 1`<br>`coordX += dx`<br>`coordY += dy` | `HasAnyActorAtTile` `SpawnActorAtPosition(43)` | [`SOUND.PAS:351`](../../../../src/main/SOUND.PAS#L351) |
| 13 | Walk | step | `(stepBase == 2 && stepSlope == 16 && !occupied && spawnRoll == 1) && steps < 50` | Walk | Advance on flat water and spawn the selected oil actor in the empty tile. | `steps += 1`<br>`coordX += dx`<br>`coordY += dy` | `HasAnyActorAtTile` `SpawnActorAtPosition(44)` | [`SOUND.PAS:352`](../../../../src/main/SOUND.PAS#L352) |
| 14 | Walk | step | `(stepBase == 2 && stepSlope == 16 && !occupied && spawnRoll == 1) && steps == 50` | Apply spill | Advance on flat water and spawn the selected oil actor in the empty tile. | `steps += 1`<br>`coordX += dx`<br>`coordY += dy` | `HasAnyActorAtTile` `SpawnActorAtPosition(44)` | [`SOUND.PAS:352`](../../../../src/main/SOUND.PAS#L352) |
| 15 | Walk | step | `(stepBase == 2 && stepSlope == 16 && !occupied && spawnRoll == 2) && steps < 50` | Walk | Advance on flat water and spawn the selected oil actor in the empty tile. | `steps += 1`<br>`coordX += dx`<br>`coordY += dy` | `HasAnyActorAtTile` `SpawnActorAtPosition(45)` | [`SOUND.PAS:353`](../../../../src/main/SOUND.PAS#L353) |
| 16 | Walk | step | `(stepBase == 2 && stepSlope == 16 && !occupied && spawnRoll == 2) && steps == 50` | Apply spill | Advance on flat water and spawn the selected oil actor in the empty tile. | `steps += 1`<br>`coordX += dx`<br>`coordY += dy` | `HasAnyActorAtTile` `SpawnActorAtPosition(45)` | [`SOUND.PAS:353`](../../../../src/main/SOUND.PAS#L353) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `begin` | Begin | Begin the search on the oil-spill start event. |
| `sample` | Sample | Supply one coordinate and the terrain queries for the coastal site test. |
| `step` | Step | Supply one random offset, terrain and occupancy results, and the spawn roll. |
| `finish` | Finish | Finish the timed effect and clean up the oil spill. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `sampleX` | input | int | 0 | 0..249 | Sampled X coordinate from Random(LastMapTileIndex). |
| `sampleY` | input | int | 0 | 0..249 | Sampled Y coordinate from Random(LastMapTileIndex). |
| `baseKind` | input | int | 2 |  | Bounded terrain base kind at the sampled position. Two is water. |
| `slope` | input | int | 16 |  | Bounded slope kind at the sample. Sixteen is the required flat slope. |
| `sandWithinPattern` | input | bool | 1 |  | Whether one of the four bounded base-kind reads exactly two tiles north, south, east, or west returns sand. |
| `attempts` | internal | int | 0 |  | Number of random map samples used so far. |
| `steps` | internal | int | 0 |  | Random walk steps already used out of fifty-one. |
| `coordX` | internal | int | 0 |  | Current X of the sampled position or accepted walk position. |
| `coordY` | internal | int | 0 |  | Current Y of the sampled position or accepted walk position. |
| `foundSite` | output | bool | 0 |  | Whether a qualifying coastal water site was sampled. |
| `dx` | input | int | 0 | -1..1 | Random walk X offset produced by Random(3) minus one. |
| `dy` | input | int | 0 | -1..1 | Random walk Y offset produced by Random(3) minus one. |
| `stepBase` | input | int | 2 |  | Bounded base kind of the next proposed tile. Two is water. |
| `stepSlope` | input | int | 16 |  | Bounded slope kind of the next proposed tile. Sixteen is required. |
| `occupied` | input | bool | 0 |  | Whether any actor occupies the next accepted position. |
| `spawnRoll` | input | int | 0 | 0..2 | Random(3) selects oil actor kind 43, 44, or 45. |
| `centerX` | output | int | 0 |  | Saved spill center X coordinate for later cleanup. |
| `centerY` | output | int | 0 |  | Saved spill center Y coordinate for later cleanup. |
| `compensationEnabled` | input | bool | 0 |  | Event compensation flag set from the finance color state when the spill begins. |
| `compensationAmount` | input | int | 0 |  | Amount captured at start as company one property value divided by 100. |
| `credited` | output | int | 0 |  | Amount transferred to company one during cleanup. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `BeginOilSpill` | Object Pascal source |  | [`SOUND.PAS`](../../../../src/main/SOUND.PAS) |
| `FinishOilSpill` | Object Pascal source |  | [`SOUND.PAS`](../../../../src/main/SOUND.PAS) |

## Notes

- Win16 forces AttemptIndex to 1000 on a qualifying sample. HD_WIN32 breaks explicitly after the walk. Both apply the area effect at the final walk coordinate or the last sampled coordinate if the search fails.
- Cleanup scans actor slots up to the high-water mark for kinds 43, 44, and 45 and clears their primary tile state. The model abstracts terrain reads, random draws, and property value as inputs.
