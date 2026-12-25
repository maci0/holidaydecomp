# Computer company building

Generated from [`data/world/ai-building.json`](../../data/world/ai-building.json). Do not edit.

[Atlas](../../README.md) / [world](README.md) / [Holiday Island](../app/holiday-island.md) / [World and map](world-overview.md) / [Computer company AI task planner](ai-planning.md)

Step the persistent per-company building state through island selection, placement retries, and road work.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/ai-building) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/ai-building)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 3 (Component) | 11 | 31 | `AIBuildStateTablePtr[Actor]` |

![Computer company building](../../svg/world/ai-building.svg)

```mermaid
stateDiagram-v2
    state "Starting island" as s0
    state "Category" as s1
    state "Building choice" as s2
    state "Seed" as s3
    state "Site" as s4
    state "Construct" as s5
    state "Level site" as s6
    state "Equalize height" as s7
    state "Route start" as s8
    state "Route" as s9
    state "Change island" as s10
    state "any state" as any_state
    [*] --> s0
    s0 --> s2: advance [!bankrupt && found]
    s0 --> s0: advance [!bankrupt && !found]
    s1 --> s2: advance [!bankrupt]
    s2 --> s3: advance [!bankrupt && found]
    s2 --> s1: advance [!bankrupt && !found]
    s3 --> s8: advance [!bankrupt && seedAttempts ≥ budget && task != 1]
    s3 --> s8: advance [!bankrupt && seedAttempts ≥ budget && task == 1]
    s3 --> s4: advance [!bankrupt && seedAttempts ＜ budget && found]
    s3 --> s3: advance [!bankrupt && seedAttempts ＜ budget && !found]
    s4 --> s5: advance [!bankrupt && found]
    s4 --> s3: advance [!bankrupt && !found]
    s5 --> s8: advance [!bankrupt && result == 0 && beforeCoverage]
    s5 --> s1: advance [!bankrupt && result == 0 && !beforeCoverage]
    s5 --> s6: advance [!bankrupt && result == 20 && attempts == 0]
    s5 --> s7: advance [!bankrupt && result == 12 && attempts == 0]
    s5 --> s3: advance [!bankrupt && result != 0 && (attempts ≥ 1 || (…]
    s6 --> s5: advance [!bankrupt && found]
    s6 --> s6: advance [!bankrupt && !found]
    s7 --> s5: advance [!bankrupt && found]
    s7 --> s7: advance [!bankrupt && !found]
    s8 --> s9: advance [!bankrupt && roadAttempts ＜ 20 && found]
    s8 --> s8: advance [!bankrupt && roadAttempts ＜ 20 && !found]
    s8 --> s10: advance [!bankrupt && roadAttempts ≥ 20]
    s9 --> s9: advance [!bankrupt && drag]
    s9 --> s8: advance [!bankrupt && !drag && !found]
    s9 --> s3: advance [!bankrupt && !drag && found && task == 1]
    s9 --> s1: advance [!bankrupt && !drag && found && task != 1]
    s10 --> s2: advance [!bankrupt && found]
    s10 --> s10: advance [!bankrupt && !found && islandFailures ＜ 99]
    s10 --> s2: advance [!bankrupt && !found && islandFailures ≥ 99]
    any_state --> any_state: advance [bankrupt]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Starting island | `9` | initial | Find a starting island for this computer company. |  |
| Category | `0` | normal | Choose what category of building the company will pursue. |  |
| Building choice | `1` | normal | Select a building kind from the available choices. |  |
| Seed | `2` | normal | Try to find an origin for the site search within the search budget. |  |
| Site | `3` | normal | Look for a usable footprint around the prepared search seed. |  |
| Construct | `4` | normal | Try to place the selected building at its candidate coordinates. |  |
| Level site | `5` | normal | Run footprint leveling after a level-ground rejection. |  |
| Equalize height | `6` | normal | Run footprint leveling after an uneven-terrain rejection. |  |
| Route start | `10` | normal | Search for a valid start point for the next route extension. |  |
| Route | `7` | normal | Extend the route when a player drag preview is inactive. |  |
| Change island | `8` | normal | Try to find a different island after running out of road starts. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Starting island | advance | `!bankrupt && found` | Building choice | An available starter island allows the first building choice. | `category = 0`<br>`beforeCoverage = 1`<br>`initialRoute = 1` | `FindActorStartingIsland` | [`BAUEN.PAS:1084`](../../../../src/main/BAUEN.PAS#L1084) |
| 1 | Starting island | advance | `!bankrupt && !found` | Starting island | Keep looking on future steps when no starting island is available. |  | `FindActorStartingIsland` | [`BAUEN.PAS:1084`](../../../../src/main/BAUEN.PAS#L1084) |
| 2 | Category | advance | `!bankrupt` | Building choice | Choose a category before selecting a concrete building kind. |  | `ChooseActorBuildCategory` | [`BAUEN.PAS:1119`](../../../../src/main/BAUEN.PAS#L1119) |
| 3 | Building choice | advance | `!bankrupt && found` | Seed | A selected building receives a fresh seed search budget. | `seedAttempts = 0` | `SelectActorBuildingChoice` | [`BAUEN.PAS:1125`](../../../../src/main/BAUEN.PAS#L1125) |
| 4 | Building choice | advance | `!bankrupt && !found` | Category | Missing choices send the outer task to its wait state. | `task = 4` | `SelectActorBuildingChoice` | [`BAUEN.PAS:1132`](../../../../src/main/BAUEN.PAS#L1132) |
| 5 | Seed | advance | `!bankrupt && seedAttempts >= budget && task != 1` | Route start | An exhausted seed search switches to road-start work and normally returns control to the planner. | `seedAttempts += 1`<br>`task = 2` |  | [`BAUEN.PAS:1146`](../../../../src/main/BAUEN.PAS#L1146) |
| 6 | Seed | advance | `!bankrupt && seedAttempts >= budget && task == 1` | Route start | The special build task keeps its mode when the seed budget expires. | `seedAttempts += 1` |  | [`BAUEN.PAS:1144`](../../../../src/main/BAUEN.PAS#L1144) |
| 7 | Seed | advance | `!bankrupt && seedAttempts < budget && found` | Site | A prepared seed enables the local footprint search. | `seedAttempts += 1` | `PrepareActorBuildSearchSeed` | [`BAUEN.PAS:1148`](../../../../src/main/BAUEN.PAS#L1148) |
| 8 | Seed | advance | `!bankrupt && seedAttempts < budget && !found` | Seed | A seed failure uses one attempt and retries later. | `seedAttempts += 1` | `PrepareActorBuildSearchSeed` | [`BAUEN.PAS:1148`](../../../../src/main/BAUEN.PAS#L1148) |
| 9 | Site | advance | `!bankrupt && found` | Construct | A footprint found near the seed starts a fresh placement attempt. | `attempts = 0` | `FindActorBuildingPlacement` | [`BAUEN.PAS:1154`](../../../../src/main/BAUEN.PAS#L1154) |
| 10 | Site | advance | `!bankrupt && !found` | Seed | A failed footprint search goes back to the seed search. |  | `FindActorBuildingPlacement` | [`BAUEN.PAS:1160`](../../../../src/main/BAUEN.PAS#L1160) |
| 11 | Construct | advance | `!bankrupt && result == 0 && beforeCoverage` | Route start | The first build before road coverage sends the company to find a road start. | `attempts += 1`<br>`task = 2`<br>`beforeCoverage = 0` | `TryActorConstruction` | [`BAUEN.PAS:1169`](../../../../src/main/BAUEN.PAS#L1169) |
| 12 | Construct | advance | `!bankrupt && result == 0 && !beforeCoverage` | Category | After a regular successful placement the company returns to planning. | `attempts += 1`<br>`task = 2` | `TryActorConstruction` | [`BAUEN.PAS:1177`](../../../../src/main/BAUEN.PAS#L1177) |
| 13 | Construct | advance | `!bankrupt && result == 20 && attempts == 0` | Level site | The initial level-ground rejection triggers footprint work. | `attempts += 1` | `TryActorConstruction` | [`BAUEN.PAS:1185`](../../../../src/main/BAUEN.PAS#L1185) |
| 14 | Construct | advance | `!bankrupt && result == 12 && attempts == 0` | Equalize height | The initial uneven-terrain rejection triggers height equalization. | `attempts += 1` | `TryActorConstruction` | [`BAUEN.PAS:1186`](../../../../src/main/BAUEN.PAS#L1186) |
| 15 | Construct | advance | `!bankrupt && result != 0 && (attempts >= 1 \|\| (result != 20 && result != 12))` | Seed | A repeated rejection or an unrelated failure sends the actor back to the seed search. | `attempts += 1` | `TryActorConstruction` | [`BAUEN.PAS:1181`](../../../../src/main/BAUEN.PAS#L1181) |
| 16 | Level site | advance | `!bankrupt && found` | Construct | Completion lets the actor retry construction on the adjusted site. |  | `StepActorFootprintLeveling` | [`BAUEN.PAS:1194`](../../../../src/main/BAUEN.PAS#L1194) |
| 17 | Level site | advance | `!bankrupt && !found` | Level site | Continue footprint leveling on subsequent building steps. |  | `StepActorFootprintLeveling` | [`BAUEN.PAS:1194`](../../../../src/main/BAUEN.PAS#L1194) |
| 18 | Equalize height | advance | `!bankrupt && found` | Construct | Completion lets the actor retry construction on the adjusted site. |  | `StepActorFootprintLeveling` | [`BAUEN.PAS:1200`](../../../../src/main/BAUEN.PAS#L1200) |
| 19 | Equalize height | advance | `!bankrupt && !found` | Equalize height | Continue footprint leveling on subsequent building steps. |  | `StepActorFootprintLeveling` | [`BAUEN.PAS:1200`](../../../../src/main/BAUEN.PAS#L1200) |
| 20 | Route start | advance | `!bankrupt && roadAttempts < 20 && found` | Route | An eligible road point lets route extension run on the next step. | `roadAttempts += 1` | `TryFindActorRoadBuildPoint` | [`BAUEN.PAS:1232`](../../../../src/main/BAUEN.PAS#L1232) |
| 21 | Route start | advance | `!bankrupt && roadAttempts < 20 && !found` | Route start | A failed road-point search consumes one of the twenty tries. | `roadAttempts += 1` | `TryFindActorRoadBuildPoint` | [`BAUEN.PAS:1232`](../../../../src/main/BAUEN.PAS#L1232) |
| 22 | Route start | advance | `!bankrupt && roadAttempts >= 20` | Change island | After twenty searches the company starts looking for a different island. | `roadAttempts = 0` |  | [`BAUEN.PAS:1237`](../../../../src/main/BAUEN.PAS#L1237) |
| 23 | Route | advance | `!bankrupt && drag` | Route | A player drag preview suppresses route work for this step. |  |  | [`BAUEN.PAS:1206`](../../../../src/main/BAUEN.PAS#L1206) |
| 24 | Route | advance | `!bankrupt && !drag && !found` | Route start | An unsuccessful route extension asks for a different starting point. |  | `ExtendActorBuildRoute` | [`BAUEN.PAS:1224`](../../../../src/main/BAUEN.PAS#L1224) |
| 25 | Route | advance | `!bankrupt && !drag && found && task == 1` | Seed | The special building task resumes its seed search after extending the road. | `seedAttempts = 0`<br>`roadAttempts = 0`<br>`initialRoute = 0` | `ExtendActorBuildRoute` | [`BAUEN.PAS:1216`](../../../../src/main/BAUEN.PAS#L1216) |
| 26 | Route | advance | `!bankrupt && !drag && found && task != 1` | Category | Other road completions send the company back to its planner. | `task = 2`<br>`roadAttempts = 0`<br>`initialRoute = 0` | `ExtendActorBuildRoute` | [`BAUEN.PAS:1211`](../../../../src/main/BAUEN.PAS#L1211) |
| 27 | Change island | advance | `!bankrupt && found` | Building choice | A different island opens a new pre-coverage building cycle. | `islandFailures = 0`<br>`category = 0`<br>`beforeCoverage = 1`<br>`initialRoute = 1` | `FindDifferentIslandForActor` | [`BAUEN.PAS:1095`](../../../../src/main/BAUEN.PAS#L1095) |
| 28 | Change island | advance | `!bankrupt && !found && islandFailures < 99` | Change island | An unsuccessful island search consumes a retry. | `islandFailures += 1` | `FindDifferentIslandForActor` | [`BAUEN.PAS:1105`](../../../../src/main/BAUEN.PAS#L1105) |
| 29 | Change island | advance | `!bankrupt && !found && islandFailures >= 99` | Building choice | After one hundred failures the company starts a new building cycle anyway. | `islandFailures = 0`<br>`category = 0`<br>`beforeCoverage = 1`<br>`initialRoute = 1` | `FindDifferentIslandForActor` | [`BAUEN.PAS:1106`](../../../../src/main/BAUEN.PAS#L1106) |
| 30 | any state | advance | `bankrupt` | same state | A bankruptcy event prevents further building work on this invocation. |  |  | [`BAUEN.PAS:1078`](../../../../src/main/BAUEN.PAS#L1078) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `advance` | Advance | Run one building step for a company selected by the outer task. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `bankrupt` | input | bool | 0 |  | Whether this actor has already been issued a bankruptcy event. |
| `found` | input | bool | 1 |  | Boolean result of the particular search, leveling, or route helper called in this step. |
| `budget` | input | int | 32 | 0..32 | Seed attempt limit computed as four times the smaller of eight and the chosen building VariantSpan. |
| `result` | input | int | 0 |  | Placement status. Zero is success, 12 is uneven terrain, and 20 requires level ground. |
| `drag` | input | bool | 0 |  | Whether the map drag preview suppresses road extension. |
| `task` | internal | int | 2 |  | Outer AI task byte. One retains its special build path, two plans and four waits. |
| `category` | output | int | 0 |  | Category byte set to zero on a new island. The category helper may choose another value. |
| `beforeCoverage` | internal | bool | 0 |  | Whether a successful first build must start road work. |
| `initialRoute` | internal | bool | 0 |  | Marks the initial route until extension succeeds. |
| `seedAttempts` | internal | int | 0 |  | Seed search attempts already consumed. |
| `attempts` | internal | int | 0 |  | Placement attempts made at this candidate footprint. |
| `roadAttempts` | internal | int | 0 |  | Road-point searches already consumed. |
| `islandFailures` | internal | int | 0 |  | Consecutive failures searching for a different island. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `AdvanceActorBuildingState` | Object Pascal source |  | [`BAUEN.PAS`](../../../../src/main/BAUEN.PAS) |
| `ResetActorBuildStates` | Object Pascal source |  | [`BAUEN.PAS`](../../../../src/main/BAUEN.PAS) |

## Notes

- Starts at the building byte written by ResetActorBuildStates. The budget and helper outcomes come from the game. The outer task interleaves its own actions between invocations.
- State 11 displays the idle text. The modeled routine has no incoming assignment to 11, so this reset-rooted path excludes it.
