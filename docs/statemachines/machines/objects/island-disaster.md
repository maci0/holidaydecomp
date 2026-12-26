# Island disaster (storm surge, earthquake, oil spill)

Generated from [`data/objects/island-disaster.json`](../../data/objects/island-disaster.json). Do not edit.

[Atlas](../../README.md) / [objects](README.md) / [Holiday Island](../app/holiday-island.md) / [Island objects and events](objects-overview.md) / [Timed island event (ereignis.dat row)](timed-event-row.md)

The TerrainEventFlags raised when a kind 2 timed event starts and cleared when it completes. Storm surge redraws the map, the earthquake saves and later restores the main and news window positions (the screen shakes in between), and the oil spill starts and finishes its sound.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/island-disaster) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/island-disaster)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| flags | 3 (Component) | 4 | 6 | `TerrainEventFlags.StormSurgeActive / EarthquakeActive / OilSpillActive` |

![Island disaster (storm surge, earthquake, oil spill)](../../svg/objects/island-disaster.svg)

```mermaid
stateDiagram-v2
    state "Calm" as s0
    state "Storm surge" as s1
    state "Earthquake" as s2
    state "Oil spill" as s3
    [*] --> s0
    s0 --> s1: start [news == 1]
    s0 --> s2: start [news == 2]
    s0 --> s3: start [news == 3]
    s1 --> s0: complete
    s2 --> s0: complete
    s3 --> s0: complete
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Calm |  | initial | No disaster flag is set. |  |
| Storm surge |  | normal | StormSurgeActive is 1 and the main map has been redrawn with the flood. |  |
| Earthquake |  | normal | EarthquakeActive is 1; the main window position is saved in AuctionDecisions.SavedMainWindowPosition. |  |
| Oil spill |  | normal | OilSpillActive is 1 and the oil spill effect runs at the viewport origin. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Calm | start | `news == 1` | Storm surge | A storm surge hits the island. | `storm = 1` | `SOUND.ApplyStormSurge` `SCHIRM.RedrawMainMap` | [`TIMEEVNT.PAS:70`](../../../../src/main/TIMEEVNT.PAS#L70) |
| 1 | Calm | start | `news == 2` | Earthquake | An earthquake starts; the window position is remembered so it can be restored. | `quake = 1` | `SOUND.BeginEarthquake` | [`TIMEEVNT.PAS:76`](../../../../src/main/TIMEEVNT.PAS#L76) |
| 2 | Calm | start | `news == 3` | Oil spill | A tanker spills oil. | `oil = 1` | `SOUND.BeginOilSpill` | [`TIMEEVNT.PAS:83`](../../../../src/main/TIMEEVNT.PAS#L83) |
| 3 | Storm surge | complete |  | Calm | The surge ends and the companies get storm compensation. | `storm = 0` | `SOUND.CreditStormSurgeCompensation` `SCHIRM.RedrawMainMap` | [`TIMEEVNT.PAS:142`](../../../../src/main/TIMEEVNT.PAS#L142) |
| 4 | Earthquake | complete |  | Calm | The quake ends: compensation is paid and the main and news windows move back to their saved places. | `quake = 0` | `SOUND.CreditEarthquakeCompensation` | [`TIMEEVNT.PAS:148`](../../../../src/main/TIMEEVNT.PAS#L148) |
| 5 | Oil spill | complete |  | Calm | The oil spill is cleaned up. | `oil = 0` | `SOUND.FinishOilSpill` | [`TIMEEVNT.PAS:157`](../../../../src/main/TIMEEVNT.PAS#L157) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `start` | Kind 2 row starts | A disaster row won its start roll with GameFeatureFlags[5] set. |
| `complete` | Kind 2 row completes | The row's ElapsedTicks reached CompletionTick. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `news` | input | int | 1 | 1 = MAP.NewsStormSurge, 2 = MAP.NewsEarthquake, 3 = MAP.NewsOilSpill | StartMessage.Lo of the kind 2 row: which disaster it is. |
| `storm` | output | bool | 0 |  | TerrainEventFlags.StormSurgeActive: the sea is flooding the coast. |
| `quake` | output | bool | 0 |  | TerrainEventFlags.EarthquakeActive: the island is shaking. |
| `oil` | output | bool | 0 |  | TerrainEventFlags.OilSpillActive: an oil slick is on the beaches. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `AdvanceTimedEvents` | Object Pascal source |  | [`TIMEEVNT.PAS`](../../../../src/main/TIMEEVNT.PAS) |

## Notes

- The end branch dispatches on the row's own StartMessage.Lo, and only if any of the three flags is set (TIMEEVNT.PAS:133). Two disasters overlapping is not excluded by this code; the map follows one at a time.
- Retail English links TIMEEVNT under {$IFDEF ENGLISH}; German retail calls DATEN.AdvanceTimedEvents (DATEN.PAS:1814) and DATEN.ArmTimedEvent (DATEN.PAS:1804) instead (SCHIRM.PAS:1293). Both retail copies are behaviorally identical across all 7 timed-event routines; TIMEEVNT adds only the PLUS-only LanMatch early exit.
