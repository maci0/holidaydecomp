# Venue event countdown

Generated from [`data/media/building-special-event.json`](../../data/media/building-special-event.json). Do not edit.

[Atlas](../../README.md) / [media](README.md) / [Holiday Island](../app/holiday-island.md) / [Graphics, sound and presentation](media-overview.md)

A building special-event slot picks a venue-specific delay, then runs scheduled appearance, map, ratings, actor and news changes before the slot becomes free.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/building-special-event) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/building-special-event)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 2 (Feature) | 2 | 26 |  |

![Venue event countdown](../../svg/media/building-special-event.svg)

```mermaid
stateDiagram-v2
    state "Free" as s0
    state "Pending" as s1
    [*] --> s0
    s0 --> s1: queue [slot_available && (venue == 111)]
    s0 --> s1: queue [slot_available && (venue ≥ 113 && venue ≤ 116)]
    s0 --> s1: queue [slot_available && (venue == 121 || venue == 122)]
    s1 --> s1: event-tick [kind == 0 && ((tile_kind == 111 || tile_kind ==…]
    s1 --> s1: event-tick [kind == 0 && ((tile_kind == 111 || tile_kind ==…]
    s1 --> s1: event-tick [kind == 0 && ((tile_kind == 111 || tile_kind ==…]
    s1 --> s1: event-tick [kind == 0 && ((tile_kind == 111 || tile_kind ==…]
    s1 --> s1: event-tick [kind == 0 && ((tile_kind == 111 || tile_kind ==…]
    s1 --> s1: event-tick [kind == 0 && ((tile_kind == 111 || tile_kind ==…]
    s1 --> s1: event-tick [kind == 1 && (tile_kind ≥ 113 && tile_kind ≤ …]
    s1 --> s1: event-tick [kind == 1 && (tile_kind ≥ 113 && tile_kind ≤ …]
    s1 --> s1: event-tick [kind == 1 && (tile_kind ≥ 113 && tile_kind ≤ …]
    s1 --> s1: event-tick [kind == 1 && (tile_kind ≥ 113 && tile_kind ≤ …]
    s1 --> s1: event-tick [kind == 1 && (tile_kind ≥ 113 && tile_kind ≤ …]
    s1 --> s1: event-tick [kind == 1 && (tile_kind ≥ 113 && tile_kind ≤ …]
    s1 --> s1: event-tick [kind == 1 && (tile_kind ≥ 113 && tile_kind ≤ …]
    s1 --> s1: event-tick [kind == 1 && (tile_kind ≥ 113 && tile_kind ≤ …]
    s1 --> s1: event-tick [kind == 1 && (tile_kind ≥ 113 && tile_kind ≤ …]
    s1 --> s1: event-tick [kind == 2 && (tile_kind ≥ 121 && tile_kind ≤ …]
    s1 --> s1: event-tick [kind == 2 && (tile_kind ≥ 121 && tile_kind ≤ …]
    s1 --> s1: event-tick [kind == 2 && (tile_kind ≥ 121 && tile_kind ≤ …]
    s1 --> s1: event-tick [kind == 2 && (tile_kind ≥ 121 && tile_kind ≤ …]
    s1 --> s1: event-tick [kind == 2 && (tile_kind ≥ 121 && tile_kind ≤ …]
    s1 --> s1: event-tick [kind == 2 && (tile_kind ≥ 121 && tile_kind ≤ …]
    s1 --> s0: event-tick [delay == 0]
    s1 --> s1: event-tick [delay ＞ 0]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Free |  | initial | The modeled slot is available to queue a venue event. |  |
| Pending |  | normal | The slot is used and its delay is evaluated once per event tick. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Free | queue | `slot_available && (venue == 111)` | Pending | Queue the tennis event with a 60-tick delay. | `kind = 0`<br>`delay = 60` |  | [`SOUND.PAS:214`](../../../../src/main/SOUND.PAS#L214) |
| 1 | Free | queue | `slot_available && (venue >= 113 && venue <= 116)` | Pending | Queue the surfing event with a 60-tick delay. | `kind = 1`<br>`delay = 60` |  | [`SOUND.PAS:219`](../../../../src/main/SOUND.PAS#L219) |
| 2 | Free | queue | `slot_available && (venue == 121 \|\| venue == 122)` | Pending | Queue the Miss Holiday event with a 30-tick delay. | `kind = 2`<br>`delay = 30` |  | [`SOUND.PAS:224`](../../../../src/main/SOUND.PAS#L224) |
| 3 | Pending | event-tick | `kind == 0 && ((tile_kind == 111 \|\| tile_kind == 112)) && (delay == 55)` | Pending | Swap the tennis venue to its event footprint. | `new_tile_kind = 112`<br>`tile_kind = new_tile_kind`<br>`delay--` | `ReplaceBuildingFootprintKind` | [`SOUND.PAS:735`](../../../../src/main/SOUND.PAS#L735) |
| 4 | Pending | event-tick | `kind == 0 && ((tile_kind == 111 \|\| tile_kind == 112)) && (delay == 54)` | Pending | Increase the local coarse map value around the tennis venue. | `delay--` | `GFX.ScaleCoarseMapDiamondAndRedraw` | [`SOUND.PAS:736`](../../../../src/main/SOUND.PAS#L736) |
| 5 | Pending | event-tick | `kind == 0 && ((tile_kind == 111 \|\| tile_kind == 112)) && (delay == 53)` | Pending | Increase the tennis venue owner rating by 50 up to 100. | `rating = min(100, rating + 50)`<br>`delay--` | `GFX.MinInt32` | [`SOUND.PAS:738`](../../../../src/main/SOUND.PAS#L738) |
| 6 | Pending | event-tick | `kind == 0 && ((tile_kind == 111 \|\| tile_kind == 112)) && (delay == 52)` | Pending | Queue the tennis crowd news item. | `delay--` | `MONITOR.QueueNewsMessage` | [`SOUND.PAS:740`](../../../../src/main/SOUND.PAS#L740) |
| 7 | Pending | event-tick | `kind == 0 && ((tile_kind == 111 \|\| tile_kind == 112)) && (delay == 2)` | Pending | Undo the earlier coarse-map increase scaling. | `delay--` | `GFX.ScaleCoarseMapDiamondAndRedraw` | [`SOUND.PAS:741`](../../../../src/main/SOUND.PAS#L741) |
| 8 | Pending | event-tick | `kind == 0 && ((tile_kind == 111 \|\| tile_kind == 112)) && (delay == 1)` | Pending | Restore the original tennis court footprint. | `new_tile_kind = 111`<br>`tile_kind = new_tile_kind`<br>`delay--` | `ReplaceBuildingFootprintKind` | [`SOUND.PAS:742`](../../../../src/main/SOUND.PAS#L742) |
| 9 | Pending | event-tick | `kind == 1 && (tile_kind >= 113 && tile_kind <= 120) && (delay == 56)` | Pending | Swap the surf venue to its event footprint. | `new_tile_kind = tile_kind + 4`<br>`tile_kind = new_tile_kind`<br>`delay--` | `ReplaceBuildingFootprintKind` | [`SOUND.PAS:748`](../../../../src/main/SOUND.PAS#L748) |
| 10 | Pending | event-tick | `kind == 1 && (tile_kind >= 113 && tile_kind <= 120) && (delay == 55)` | Pending | Increase the local coarse map value around the surf venue. | `delay--` | `GFX.ScaleCoarseMapDiamondAndRedraw` | [`SOUND.PAS:749`](../../../../src/main/SOUND.PAS#L749) |
| 11 | Pending | event-tick | `kind == 1 && (tile_kind >= 113 && tile_kind <= 120) && (delay >= 49 && delay <= 54)` | Pending | Spawn a surf actor on each of six consecutive ticks. | `delay--` | `SpawnSurfChampionshipActors` | [`SOUND.PAS:750`](../../../../src/main/SOUND.PAS#L750) |
| 12 | Pending | event-tick | `kind == 1 && (tile_kind >= 113 && tile_kind <= 120) && (delay == 43)` | Pending | Increase the surf venue owner rating by 50 up to 100. | `rating = min(100, rating + 50)`<br>`delay--` | `GFX.MinInt32` | [`SOUND.PAS:757`](../../../../src/main/SOUND.PAS#L757) |
| 13 | Pending | event-tick | `kind == 1 && (tile_kind >= 113 && tile_kind <= 120) && (delay == 42)` | Pending | Queue the surf championship news item. | `delay--` | `MONITOR.QueueNewsMessage` | [`SOUND.PAS:759`](../../../../src/main/SOUND.PAS#L759) |
| 14 | Pending | event-tick | `kind == 1 && (tile_kind >= 113 && tile_kind <= 120) && (delay == 36 \|\| delay == 30 \|\| delay == 20 \|\| delay == 10)` | Pending | Spawn more surf actors at the later scheduled countdown values. | `delay--` | `SpawnSurfChampionshipActors` | [`SOUND.PAS:760`](../../../../src/main/SOUND.PAS#L760) |
| 15 | Pending | event-tick | `kind == 1 && (tile_kind >= 113 && tile_kind <= 120) && (delay == 3)` | Pending | Undo the earlier coarse-map increase scaling. | `delay--` | `GFX.ScaleCoarseMapDiamondAndRedraw` | [`SOUND.PAS:764`](../../../../src/main/SOUND.PAS#L764) |
| 16 | Pending | event-tick | `kind == 1 && (tile_kind >= 113 && tile_kind <= 120) && (delay == 2)` | Pending | Remove actors linked to the venue origin. | `delay--` | `ANIM.RemoveOriginLinkedActors` | [`SOUND.PAS:765`](../../../../src/main/SOUND.PAS#L765) |
| 17 | Pending | event-tick | `kind == 1 && (tile_kind >= 113 && tile_kind <= 120) && (delay == 1)` | Pending | Restore the ordinary surf venue footprint. | `new_tile_kind = tile_kind - 4`<br>`tile_kind = new_tile_kind`<br>`delay--` | `ReplaceBuildingFootprintKind` | [`SOUND.PAS:766`](../../../../src/main/SOUND.PAS#L766) |
| 18 | Pending | event-tick | `kind == 2 && (tile_kind >= 121 && tile_kind <= 124) && (delay == 25)` | Pending | Swap the Miss Holiday venue to its event footprint. | `new_tile_kind = tile_kind + 2`<br>`tile_kind = new_tile_kind`<br>`delay--` | `ReplaceBuildingFootprintKind` | [`SOUND.PAS:771`](../../../../src/main/SOUND.PAS#L771) |
| 19 | Pending | event-tick | `kind == 2 && (tile_kind >= 121 && tile_kind <= 124) && (delay == 24)` | Pending | Increase the local coarse map value around the contest venue. | `delay--` | `GFX.ScaleCoarseMapDiamondAndRedraw` | [`SOUND.PAS:772`](../../../../src/main/SOUND.PAS#L772) |
| 20 | Pending | event-tick | `kind == 2 && (tile_kind >= 121 && tile_kind <= 124) && (delay == 23)` | Pending | Increase the contest venue owner rating by 30 up to 100. | `rating = min(100, rating + 30)`<br>`delay--` | `GFX.MinInt32` | [`SOUND.PAS:774`](../../../../src/main/SOUND.PAS#L774) |
| 21 | Pending | event-tick | `kind == 2 && (tile_kind >= 121 && tile_kind <= 124) && (delay == 20)` | Pending | Queue the contest announcement news item. | `delay--` | `MONITOR.QueueNewsMessage` | [`SOUND.PAS:776`](../../../../src/main/SOUND.PAS#L776) |
| 22 | Pending | event-tick | `kind == 2 && (tile_kind >= 121 && tile_kind <= 124) && (delay == 2)` | Pending | Undo the earlier coarse-map increase scaling. | `delay--` | `GFX.ScaleCoarseMapDiamondAndRedraw` | [`SOUND.PAS:777`](../../../../src/main/SOUND.PAS#L777) |
| 23 | Pending | event-tick | `kind == 2 && (tile_kind >= 121 && tile_kind <= 124) && (delay == 1)` | Pending | Restore the ordinary contest venue footprint. | `new_tile_kind = tile_kind - 2`<br>`tile_kind = new_tile_kind`<br>`delay--` | `ReplaceBuildingFootprintKind` | [`SOUND.PAS:778`](../../../../src/main/SOUND.PAS#L778) |
| 24 | Pending | event-tick | `delay == 0` | Free | Clear Used at the zero-delay tick and free the slot. |  |  | [`SOUND.PAS:782`](../../../../src/main/SOUND.PAS#L782) |
| 25 | Pending | event-tick | `delay > 0` | Pending | Decrement the delay when the tick has no matching venue effect. | `delay--` |  | [`SOUND.PAS:784`](../../../../src/main/SOUND.PAS#L784) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `queue` | Queue | Queue a special event for the supplied venue tile. |
| `event-tick` | Event tick | AdvanceSabotageAndBuildingEvents visits the occupied slot. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `venue` | input | int | 111 | 111..122 | BuildingKind passed when requesting a venue event. |
| `tile_kind` | input | int | 111 | 0..255 | Structure tile kind at the queued location when processed. |
| `kind` | internal | int | 0 | 0..2 | Stored event kind, 0 tennis, 1 surfing, 2 Miss Holiday. |
| `delay` | internal | int | 0 | 0..60 | Remaining ticks before the slot clears, including effects before decrement. |
| `rating` | input | int | 0 | 0..100 | Current rating of the tile owner. |
| `new_tile_kind` | output | int | 0 |  | Last structure kind assigned by the event. |
| `slot_available` | input | bool | 1 |  | This slot is the first free slot found by the bounded queue scan. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `QueueBuildingSpecialEvent` | Object Pascal source |  | [`SOUND.PAS`](../../../../src/main/SOUND.PAS) |
| `AdvanceSabotageAndBuildingEvents` | Object Pascal source |  | [`SOUND.PAS`](../../../../src/main/SOUND.PAS) |
| `ReplaceBuildingFootprintKind` | Object Pascal source |  | [`SOUND.PAS`](../../../../src/main/SOUND.PAS) |
| `SpawnSurfChampionshipActors` | Object Pascal source |  | [`SOUND.PAS`](../../../../src/main/SOUND.PAS) |

## Notes

- Only documented request kinds are modeled. The source sets Used and Location before branching on BuildingKind. The simulation tracks one slot and treats live tile kind and owner rating as inputs, since external changes can occur before the next tick. Footprint and rating outputs update those inputs until another caller changes them.
