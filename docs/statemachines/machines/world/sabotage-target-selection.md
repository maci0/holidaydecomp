# Sabotage target selection

Generated from [`data/world/sabotage-target-selection.json`](../../data/world/sabotage-target-selection.json). Do not edit.

[Atlas](../../README.md) / [world](README.md) / [Holiday Island](../app/holiday-island.md) / [World and map](world-overview.md)

Check the requested tile and action requirements, then pass an eligible request to the paid attempt procedure.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/sabotage-target-selection) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/sabotage-target-selection)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| dispatcher | 2 (Feature) | 9 | 25 |  |

![Sabotage target selection](../../svg/world/sabotage-target-selection.svg)

```mermaid
stateDiagram-v2
    direction LR
    state "Ready" as s0
    state "Select" as s1
    state "Piranha scan" as s2
    state "Outside" as s3
    state "Own tile" as s4
    state "Unaffordable" as s5
    state "Invalid target" as s6
    state "Silent" as s7
    state "Attempt" as s8
    [*] --> s0
    s0 --> s3: request [!valid]
    s0 --> s4: request [valid && owner == actor]
    s0 --> s5: request [valid && owner != actor && actor == activeCompa…]
    s0 --> s1: request [valid && owner != actor && (actor != activeComp…]
    s1 --> s2: [kind == 0 && !terrainLike]
    s1 --> s6: [kind == 0 && terrainLike]
    s2 --> s8: compare [matches]
    s2 --> s2: compare [!matches && index ＜ 5]
    s2 --> s7: compare [!matches && index == 5]
    s1 --> s8: [kind == 1 && (!terrainLike)]
    s1 --> s6: [kind == 1 && !(!terrainLike)]
    s1 --> s8: [kind == 2 && (!terrainLike)]
    s1 --> s6: [kind == 2 && !(!terrainLike)]
    s1 --> s8: [kind == 3 && (slope == 16 && baseKind == 2)]
    s1 --> s6: [kind == 3 && !(slope == 16 && baseKind == 2)]
    s1 --> s8: [kind == 4 && (!terrainLike)]
    s1 --> s6: [kind == 4 && !(!terrainLike)]
    s1 --> s8: [kind == 5 && (!terrainLike && classId == 9)]
    s1 --> s6: [kind == 5 && !(!terrainLike && classId == 9)]
    s1 --> s8: [kind == 6 && (structureKind == 31)]
    s1 --> s6: [kind == 6 && !(structureKind == 31)]
    s1 --> s8: [kind == 7 && (!terrainLike)]
    s1 --> s6: [kind == 7 && !(!terrainLike)]
    s1 --> s8: [kind == 8 && (baseKind ≥ 10 && baseKind ≤ 58)]
    s1 --> s6: [kind == 8 && !(baseKind ≥ 10 && baseKind ≤ 58)]
    s3 --> [*]
    s4 --> [*]
    s5 --> [*]
    s6 --> [*]
    s7 --> [*]
    s8 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Ready |  | initial | Await a player or computer company sabotage request. |  |
| Select |  | choice | Dispatch the requested sabotage kind after the common tests. |  |
| Piranha scan |  | normal | Check the current entry in the allowed piranha building list. |  |
| Outside |  | final | The request coordinates failed map bounds validation. |  |
| Own tile |  | final | The target tile belongs to the initiating actor. |  |
| Unaffordable |  | final | The active company cannot cover the action cost. |  |
| Invalid target |  | final | This action does not accept the selected type of tile. |  |
| Silent |  | final | The piranha scan found no allowed structure and returned silently. |  |
| Attempt |  | final | The accepted target is ready for charging and outcome selection. | [Paid sabotage attempt](sabotage-attempt.md) |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ready | request | `!valid` | Outside | Reject coordinates outside the island grid. |  | `ShowStatusMessage(StatusOutsideMap)` | [`SOUND.PAS:926`](../../../../src/main/SOUND.PAS#L926) |
| 1 | Ready | request | `valid && owner == actor` | Own tile | Reject sabotage of the initiating company’s own tile. |  | `ShowStatusMessage(StatusAlreadyYours)` | [`SOUND.PAS:928`](../../../../src/main/SOUND.PAS#L928) |
| 2 | Ready | request | `valid && owner != actor && actor == activeCompany && cost > balance` | Unaffordable | Reject an active company request when the action exceeds its available balance. |  | `ShowStatusMessage(StatusPlayerCannotAfford)` | [`SOUND.PAS:930`](../../../../src/main/SOUND.PAS#L930) |
| 3 | Ready | request | `valid && owner != actor && (actor != activeCompany \|\| cost <= balance)` | Select | Check the selected action’s own terrain or structure requirements. |  |  | [`SOUND.PAS:934`](../../../../src/main/SOUND.PAS#L934) |
| 4 | Select | automatic | `kind == 0 && !terrainLike` | Piranha scan | Scan the six allowed building kinds for the selected structure. | `index = 0` |  | [`SOUND.PAS:938`](../../../../src/main/SOUND.PAS#L938) |
| 5 | Select | automatic | `kind == 0 && terrainLike` | Invalid target | Piranhas on a terrain-like tile produce a rejection message. |  | `ShowStatusMessage(StatusSabotageNotPossible)` | [`SOUND.PAS:954`](../../../../src/main/SOUND.PAS#L954) |
| 6 | Piranha scan | compare | `matches` | Attempt | Normalize the matching building’s origin and attempt paid sabotage with delay 120. The loop then exits. | `index = 6`<br>`delay = 120` | `NormalizeMapPoint` `ChargeAndAttemptSabotage` | [`SOUND.PAS:946`](../../../../src/main/SOUND.PAS#L946) |
| 7 | Piranha scan | compare | `!matches && index < 5` | Piranha scan | Try the next entry in the list of allowed building kinds. | `index += 1` |  | [`SOUND.PAS:948`](../../../../src/main/SOUND.PAS#L948) |
| 8 | Piranha scan | compare | `!matches && index == 5` | Silent | An unmatched structure produces no status message because the index has already reached six. | `index += 1` |  | [`SOUND.PAS:951`](../../../../src/main/SOUND.PAS#L951) |
| 9 | Select | automatic | `kind == 1 && (!terrainLike)` | Attempt | Bombs require a structure and use its normalized origin. | `delay = 10` | `NormalizeMapPoint` `ChargeAndAttemptSabotage` | [`SOUND.PAS:964`](../../../../src/main/SOUND.PAS#L964) |
| 10 | Select | automatic | `kind == 1 && !(!terrainLike)` | Invalid target | Report that this action cannot be used on the selected target. |  | `ShowStatusMessage(StatusSabotageNotPossible)` | [`SOUND.PAS:967`](../../../../src/main/SOUND.PAS#L967) |
| 11 | Select | automatic | `kind == 2 && (!terrainLike)` | Attempt | Stink bombs target the normalized origin of a structure. | `delay = 90` | `NormalizeMapPoint` `ChargeAndAttemptSabotage` | [`SOUND.PAS:972`](../../../../src/main/SOUND.PAS#L972) |
| 12 | Select | automatic | `kind == 2 && !(!terrainLike)` | Invalid target | Report that this action cannot be used on the selected target. |  | `ShowStatusMessage(StatusSabotageNotPossible)` | [`SOUND.PAS:975`](../../../../src/main/SOUND.PAS#L975) |
| 13 | Select | automatic | `kind == 3 && (slope == 16 && baseKind == 2)` | Attempt | The shark diver requires a flat water tile. | `delay = 120` | `ChargeAndAttemptSabotage` | [`SOUND.PAS:957`](../../../../src/main/SOUND.PAS#L957) |
| 14 | Select | automatic | `kind == 3 && !(slope == 16 && baseKind == 2)` | Invalid target | Report that this action cannot be used on the selected target. |  | `ShowStatusMessage(StatusSabotageNotPossible)` | [`SOUND.PAS:959`](../../../../src/main/SOUND.PAS#L959) |
| 15 | Select | automatic | `kind == 4 && (!terrainLike)` | Attempt | Rats target the normalized origin of a structure. | `delay = 90` | `NormalizeMapPoint` `ChargeAndAttemptSabotage` | [`SOUND.PAS:980`](../../../../src/main/SOUND.PAS#L980) |
| 16 | Select | automatic | `kind == 4 && !(!terrainLike)` | Invalid target | Report that this action cannot be used on the selected target. |  | `ShowStatusMessage(StatusSabotageNotPossible)` | [`SOUND.PAS:983`](../../../../src/main/SOUND.PAS#L983) |
| 17 | Select | automatic | `kind == 5 && (!terrainLike && classId == 9)` | Attempt | Runway soap requires a structure in building class nine. | `delay = 90` | `NormalizeMapPoint` `ChargeAndAttemptSabotage` | [`SOUND.PAS:991`](../../../../src/main/SOUND.PAS#L991) |
| 18 | Select | automatic | `kind == 5 && !(!terrainLike && classId == 9)` | Invalid target | Report that this action cannot be used on the selected target. |  | `ShowStatusMessage(StatusSabotageNotPossible)` | [`SOUND.PAS:994`](../../../../src/main/SOUND.PAS#L994) |
| 19 | Select | automatic | `kind == 6 && (structureKind == 31)` | Attempt | Construction delay requires the active construction-site tile kind. | `delay = 10` | `ChargeAndAttemptSabotage` | [`SOUND.PAS:1000`](../../../../src/main/SOUND.PAS#L1000) |
| 20 | Select | automatic | `kind == 6 && !(structureKind == 31)` | Invalid target | Report that this action cannot be used on the selected target. |  | `ShowStatusMessage(StatusSabotageNotPossible)` | [`SOUND.PAS:1002`](../../../../src/main/SOUND.PAS#L1002) |
| 21 | Select | automatic | `kind == 7 && (!terrainLike)` | Attempt | A smear campaign uses the original structure coordinates. | `delay = 10` | `ChargeAndAttemptSabotage` | [`SOUND.PAS:1005`](../../../../src/main/SOUND.PAS#L1005) |
| 22 | Select | automatic | `kind == 7 && !(!terrainLike)` | Invalid target | Report that this action cannot be used on the selected target. |  | `ShowStatusMessage(StatusSabotageNotPossible)` | [`SOUND.PAS:1007`](../../../../src/main/SOUND.PAS#L1007) |
| 23 | Select | automatic | `kind == 8 && (baseKind >= 10 && baseKind <= 58)` | Attempt | Road sabotage accepts the terrain-kind interval from roads through river bridges. | `delay = 10` | `ChargeAndAttemptSabotage` | [`SOUND.PAS:1011`](../../../../src/main/SOUND.PAS#L1011) |
| 24 | Select | automatic | `kind == 8 && !(baseKind >= 10 && baseKind <= 58)` | Invalid target | Report that this action cannot be used on the selected target. |  | `ShowStatusMessage(StatusSabotageNotPossible)` | [`SOUND.PAS:1013`](../../../../src/main/SOUND.PAS#L1013) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `request` | Request | Request the selected sabotage action at a supplied tile. |
| `compare` | Compare | Supply the comparison result for this allowed building entry. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `valid` | input | bool | 1 |  | Whether the packed tile coordinates pass the game’s bounds helper. |
| `actor` | input | int | 1 |  | Company requesting the sabotage. |
| `owner` | input | int | 2 |  | Owner ID on the requested tile. |
| `activeCompany` | input | int | 1 |  | Company currently controlled by the local player. |
| `cost` | input | int | 0 |  | Selected action cost in the actor’s balance units. |
| `balance` | input | int | 0 |  | Current balance of the requesting actor. |
| `kind` | input | int | 0 | 0 = Piranhas, 1 = Bomb, 2 = Stink bomb, 3 = Shark diver, 4 = Rats, 5 = Runway soap, 6 = Construction delay, 7 = Smear campaign, 8 = Road | Sabotage action index in the nine-entry selection table. |
| `terrainLike` | input | bool | 0 |  | Whether the requested tile’s structure kind is in the game’s terrain-like set. |
| `structureKind` | input | int | 0 |  | Structure tile kind at the targeted map coordinate. |
| `baseKind` | input | int | 0 |  | Base terrain kind at the targeted map coordinate. |
| `slope` | input | int | 0 |  | Slope kind at the targeted map coordinate. Sixteen is required for the shark diver. |
| `classId` | input | int | 0 |  | Building placement class for the targeted structure. |
| `index` | internal | int | 0 |  | Current index in the six-element allowed building table. |
| `matches` | input | bool | 0 |  | Whether the target structure kind matches AllowedBuildingKinds at the current index. |
| `delay` | output | int | 0 |  | Delay passed to the queued event for a valid target. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `RequestSabotageAtTile` | Object Pascal source |  | [`SOUND.PAS`](../../../../src/main/SOUND.PAS) |

## Sub-machines

- [Paid sabotage attempt](sabotage-attempt.md) · Charge the initiator, resolve failure or detection, or attempt to reserve a slot for the action.

## Notes

- For piranhas the simulator lets the user supply each table comparison and advance with the compare event. Each entry compares the same structure kind against a different allowed kind.
- The request kind is assumed to be from the supported 0–8 range. The retail code can read the cost table before dispatch.
