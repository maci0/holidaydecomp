# Construction site to finished building

Generated from [`data/objects/construction-placement.json`](../../data/objects/construction-placement.json). Do not edit.

[Atlas](../../README.md) / [objects](README.md) / [Holiday Island](../app/holiday-island.md) / [Island objects and events](objects-overview.md)

A building placed on the island. PlaceConstruction pays for it and turns its footprint into construction site tiles with a pending placement node; when the node's time is up (ABRECHNE.PAS:2105) CompleteTimedPlacement writes the real building tiles, removes the builder actors and frees the node. Palm trees skip the construction site.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/construction-placement) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/construction-placement)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| lifecycle | 2 (Feature) | 4 | 6 | `MAP.StructureTileKindMap^[x, y] (ConstructionSiteTileKind while building)` |

![Construction site to finished building](../../svg/objects/construction-placement.svg)

```mermaid
stateDiagram-v2
    state "Free ground" as s0
    state "Construction site" as s1
    state "Building finished" as s2
    state "Palm tree planted" as s3
    [*] --> s0
    s0 --> s3: place [is_palm]
    s0 --> s1: place [removes_choice && is_active_company]
    s0 --> s1: place
    s1 --> s2: complete [special_kind]
    s1 --> s2: complete [scenario11_object]
    s1 --> s2: complete
    s2 --> [*]
    s3 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Free ground |  | initial | No placement exists at this footprint. |  |
| Construction site |  | normal | Footprint tiles show ConstructionSiteTileKind, are owned by the buyer and a placement node is registered. |  |
| Building finished |  | final | The footprint holds the building's tiles and counts in the region statistics. |  |
| Palm tree planted |  | final | Palm trees are placed directly without a construction site. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Free ground | place | `is_palm` | Palm tree planted | A palm is planted and paid for. | `balance = balance - cost` | `DATEN.PlacePalmTree` `AdjustActorBalance` | [`WORLDOBJ.PAS:909`](../../../../src/main/WORLDOBJ.PAS#L909) |
| 1 | Free ground | place | `removes_choice && is_active_company` | Construction site | A one-off building is placed by the player: paid, the site appears and the build menu entry is removed. | `balance = balance - cost`<br>`menu_mode = 22` | `InitializeConstructionFootprint` `RegisterPendingPlacement` `AdjustActorBalance` `GELDMENU.AddFinanceAccountValue` `ANIM.SpawnFloatingValueIndicator` `BAUMENU.RemoveBuildMenuChoice` | [`WORLDOBJ.PAS:925`](../../../../src/main/WORLDOBJ.PAS#L925) |
| 2 | Free ground | place |  | Construction site | The building is paid for and its footprint becomes a construction site. Palms in the way are removed from the region count. | `balance = balance - cost` | `InitializeConstructionFootprint` `RegisterPendingPlacement` `AdjustActorBalance` | [`WORLDOBJ.PAS:911`](../../../../src/main/WORLDOBJ.PAS#L911) |
| 3 | Construction site | complete | `special_kind` | Building finished | A building in the special range triggers its event when it opens. |  | `ApplyCompletedPlacementTiles` `ANIM.RemoveConstructionSiteActorsInFootprint` `SOUND.QueueBuildingSpecialEvent` `SCHLUSS.RemovePlacementNode` | [`WORLDOBJ.PAS:998`](../../../../src/main/WORLDOBJ.PAS#L998) |
| 4 | Construction site | complete | `scenario11_object` | Building finished | A scenario 11 object raises the owner's rating by 30, capped at 100. | `rating = min(100, rating + 30)` | `ApplyCompletedPlacementTiles` `ANIM.RemoveConstructionSiteActorsInFootprint` `SCHLUSS.RemovePlacementNode` | [`WORLDOBJ.PAS:1000`](../../../../src/main/WORLDOBJ.PAS#L1000) |
| 5 | Construction site | complete |  | Building finished | The construction site becomes the finished building and the builders leave. |  | `ApplyCompletedPlacementTiles` `ANIM.RemoveConstructionSiteActorsInFootprint` `SCHLUSS.RemovePlacementNode` | [`WORLDOBJ.PAS:987`](../../../../src/main/WORLDOBJ.PAS#L987) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `place` | PlaceConstruction | A company (player via a map tool, or the AI) buys a building at a map position. |
| `complete` | CompleteTimedPlacement | The settlement step finds the pending placement due and finishes it. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `is_palm` | input | bool | 0 |  | Kind = MAP.PalmTreeTileKind: a palm tree, planted directly by DATEN.PlacePalmTree. |
| `cost` | input | int | 20000 | 0.. | Amount charged to the company's balance for the placement. |
| `balance` | output | int | 100000 |  | The company's cash after the purchase. |
| `is_active_company` | input | bool | 1 |  | Actor = ActiveCompany: the investment is booked in the finance window and a floating cost indicator appears. |
| `removes_choice` | input | bool | 0 |  | BuildChoiceExclusionCode = 1 for this kind: a one-off building whose menu entry disappears after the player places it. |
| `special_kind` | input | bool | 0 |  | Kind in 111..124: completion queues a special building event (SOUND.QueueBuildingSpecialEvent). |
| `scenario11_object` | input | bool | 0 |  | Kind is in DATEN.ScenarioKindSets.Scenario11Objects: completion raises the owner's rating. |
| `rating` | output | int | 50 | 0..100 | MAP.ActorStatusPtr^.Ratings[Owner], capped at 100. |
| `menu_mode` | output | int | 0 |  | MAP.MainMenuItemIndex; set to 22 after a one-off building is placed. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `PlaceConstruction` | Object Pascal source |  | [`WORLDOBJ.PAS`](../../../../src/main/WORLDOBJ.PAS) |
| `InitializeConstructionFootprint` | Object Pascal source |  | [`WORLDOBJ.PAS`](../../../../src/main/WORLDOBJ.PAS) |
| `CompleteTimedPlacement` | Object Pascal source |  | [`WORLDOBJ.PAS`](../../../../src/main/WORLDOBJ.PAS) |
| `ApplyCompletedPlacementTiles` | Object Pascal source |  | [`WORLDOBJ.PAS`](../../../../src/main/WORLDOBJ.PAS) |

## Notes

- For AI owners (2..actor count) completion subtracts the building's Capacity from EconomyModelState.CategoryCapacities[Owner, category] (WORLDOBJ.PAS:993); not modelled.
- How long a placement stays pending is decided by the node walk in ABRECHNE.PAS, outside this slice.
- The experimental MULTIPLAYER build also excludes human companies from the capacity update and redraws the full map in LAN matches (WORLDOBJ.PAS:1004).
- Demolition (DemolishTileOrBuilding, WORLDOBJ.PAS:1143) is not modelled here.
