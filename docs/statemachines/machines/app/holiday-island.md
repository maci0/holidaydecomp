# Holiday Island

Generated from [`data/app/holiday-island.json`](../../data/app/holiday-island.json). Do not edit.

[Atlas](../../README.md) / [app](README.md)

Explore how Holiday Island starts a session, draws and simulates the resort, handles construction and finances, and saves the result. Choose a topic, then open its linked diagram.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/holiday-island) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/holiday-island)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| dispatcher | 0 (Process) | 9 | 16 |  |

![Holiday Island](../../svg/app/holiday-island.svg)

```mermaid
stateDiagram-v2
    direction LR
    state "Explore the island" as s0
    state "Launch and session" as s1
    state "Windows and controls" as s2
    state "Island simulation" as s3
    state "Construction and objects" as s4
    state "Money and accounting" as s5
    state "Graphics and sound" as s6
    state "Save and load" as s7
    state "Experimental LAN" as s8
    [*] --> s0
    s0 --> s1: explore-app
    s1 --> s0: back
    s0 --> s2: explore-ui
    s2 --> s0: back
    s0 --> s3: explore-world
    s3 --> s0: back
    s0 --> s4: explore-objects
    s4 --> s0: back
    s0 --> s5: explore-economy
    s5 --> s0: back
    s0 --> s6: explore-media
    s6 --> s0: back
    s0 --> s7: explore-storage
    s7 --> s0: back
    s0 --> s8: explore-network
    s8 --> s0: back
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Explore the island |  | initial | Choose any topic to see where its behavior is modeled. |  |
| Launch and session |  | normal | Starting the program, setting up a game and closing the session. | [Holiday Island application flow](app-overview.md) |
| Windows and controls |  | normal | Main screen controls, map navigation and interaction. | [Interface interaction surfaces](../ui/ui-overview.md) |
| Island simulation |  | normal | The calendar, terrain and activity on the island. | [World and map](../world/world-overview.md) |
| Construction and objects |  | normal | Placement, building footprints and projects under construction. | [Island objects and events](../objects/objects-overview.md) |
| Money and accounting |  | normal | Company finances, accounting phases and scenario outcomes. | [Holiday Island economy overview](../economy/economy-overview.md) |
| Graphics and sound |  | normal | Drawing the island, animation and sound playback. | [Graphics, sound and presentation](../media/media-overview.md) |
| Save and load |  | normal | How game settings and island state are written and restored. | [Files, state and resources](../storage/storage-overview.md) |
| Experimental LAN |  | normal | The host and guest paths in the experimental Win32 HD multiplayer edition. | [LAN multiplayer](../network/network-overview.md) (HD / network mod only) |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Explore the island | explore-app |  | Launch and session | Follow program launch, game setup and the dialogs that open or end a session. |  |  | [`HOLIDAY.DPR:121`](../../../../src/main/HOLIDAY.DPR#L121) |
| 1 | Launch and session | back |  | Explore the island | Return to the atlas topic selector. |  |  | [`HOLIDAY.DPR:121`](../../../../src/main/HOLIDAY.DPR#L121) |
| 2 | Explore the island | explore-ui |  | Windows and controls | Trace map clicks, keyboard shortcuts and the controls that change your view. |  |  | [`HOLIDAY.DPR:104`](../../../../src/main/HOLIDAY.DPR#L104) |
| 3 | Windows and controls | back |  | Explore the island | Return to the atlas topic selector. |  |  | [`HOLIDAY.DPR:104`](../../../../src/main/HOLIDAY.DPR#L104) |
| 4 | Explore the island | explore-world |  | Island simulation | See when the resort calendar advances and how timed events update the island. |  |  | [`SCHIRM.PAS:1398`](../../../../src/main/SCHIRM.PAS#L1398) |
| 5 | Island simulation | back |  | Explore the island | Return to the atlas topic selector. |  |  | [`SCHIRM.PAS:1398`](../../../../src/main/SCHIRM.PAS#L1398) |
| 6 | Explore the island | explore-objects |  | Construction and objects | Follow construction from placement and payment through to completion. |  |  | [`WORLDOBJ.PAS:911`](../../../../src/main/WORLDOBJ.PAS#L911) |
| 7 | Construction and objects | back |  | Explore the island | Return to the atlas topic selector. |  |  | [`WORLDOBJ.PAS:911`](../../../../src/main/WORLDOBJ.PAS#L911) |
| 8 | Explore the island | explore-economy |  | Money and accounting | See how accounting processes company finances and checks scenario outcomes. |  |  | [`ABRECHNE.PAS:2163`](../../../../src/main/ABRECHNE.PAS#L2163) |
| 9 | Money and accounting | back |  | Explore the island | Return to the atlas topic selector. |  |  | [`ABRECHNE.PAS:2163`](../../../../src/main/ABRECHNE.PAS#L2163) |
| 10 | Explore the island | explore-media |  | Graphics and sound | Follow map redraws, animated objects and the rules for playing sound effects. |  |  | [`WAVEFX.PAS:244`](../../../../src/main/WAVEFX.PAS#L244) |
| 11 | Graphics and sound | back |  | Explore the island | Return to the atlas topic selector. |  |  | [`WAVEFX.PAS:244`](../../../../src/main/WAVEFX.PAS#L244) |
| 12 | Explore the island | explore-storage |  | Save and load | Trace how the game saves the island and restores it from a file. |  |  | [`STATEIO.PAS:59`](../../../../src/main/STATEIO.PAS#L59) |
| 13 | Save and load | back |  | Explore the island | Return to the atlas topic selector. |  |  | [`STATEIO.PAS:59`](../../../../src/main/STATEIO.PAS#L59) |
| 14 | Explore the island | explore-network |  | Experimental LAN | See how the experimental Win32 HD edition connects a LAN guest and coordinates turns. |  |  | [`LANGAME.PAS:577`](../../../../src/main/LANGAME.PAS#L577) |
| 15 | Experimental LAN | back |  | Explore the island | Return to the atlas topic selector. |  |  | [`LANGAME.PAS:577`](../../../../src/main/LANGAME.PAS#L577) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `explore-app` | Launch and session | Select launch and session in the atlas. |
| `explore-ui` | Windows and controls | Select windows and controls in the atlas. |
| `explore-world` | Island simulation | Select island simulation in the atlas. |
| `explore-objects` | Construction and objects | Select construction and objects in the atlas. |
| `explore-economy` | Money and accounting | Select money and accounting in the atlas. |
| `explore-media` | Graphics and sound | Select graphics and sound in the atlas. |
| `explore-storage` | Save and load | Select save and load in the atlas. |
| `explore-network` | Experimental LAN | Select the experimental LAN topic in the atlas. |
| `back` | Back to topics | Return to the topic selector in the atlas. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `HOLIDAY` | Object Pascal source |  | [`HOLIDAY.DPR`](../../../../src/main/HOLIDAY.DPR) |
| `THauptschirm.AnimationsTimerTimer` | Object Pascal source |  | [`SCHIRM.PAS`](../../../../src/main/SCHIRM.PAS) |
| `PlaceConstruction` | Object Pascal source |  | [`WORLDOBJ.PAS`](../../../../src/main/WORLDOBJ.PAS) |
| `DispatchAccountingTick` | Object Pascal source |  | [`ABRECHNE.PAS`](../../../../src/main/ABRECHNE.PAS) |
| `PlaySoundEffect` | Object Pascal source |  | [`WAVEFX.PAS`](../../../../src/main/WAVEFX.PAS) |
| `WriteCoreGameState` | Object Pascal source |  | [`STATEIO.PAS`](../../../../src/main/STATEIO.PAS) |
| `StartLanGame` | Object Pascal source |  | [`LANGAME.PAS`](../../../../src/main/LANGAME.PAS) |

## Sub-machines

- [Files, state and resources](../storage/storage-overview.md) · Storage entry points cover startup selection, the in-game File dialog, binary state streams, and resource allocation.
- [Graphics, sound and presentation](../media/media-overview.md) · The German resource path allocates application assets, loads session art and initializes the renderer and game subsystems, then tears them down together.
- [Holiday Island application flow](app-overview.md) · Top-level path of a Holiday Island session: the program block creates the forms, the background form's startup timer plays the intro and opens the start window, the island is generated or loaded, and the main screen runs until the player quits through the exit menu or the game reaches an outcome. Each state links to the machine that details it.
- [Holiday Island economy overview](../economy/economy-overview.md) · Money on the island: the accounting clock that books resort income and costs each month (ABRECHNE), auctions for landmarks and rival resorts (AUKTION), and the finance window with loans, advertising, renovation and history graphs (GELDMENU).
- [Interface interaction surfaces](../ui/ui-overview.md) · Map controls, Options and startup expose independent interface panels. Each link opens the corresponding local protocol or lifecycle.
- [Island objects and events](../objects/objects-overview.md) · Map of the things that live on the island map: animated actors, timed island events and disasters, buildings under construction, company loans, the map click tools and the sabotage window.
- [LAN multiplayer](../network/network-overview.md) (HD / network mod only) · The host owns the simulation and shares world snapshots. The guest sends commands at any time and carries them out at once in its own game, which also foresees the host's ticks. The host's world then confirms or corrects both.
- [World and map](../world/world-overview.md) · Follow the entry points for terrain generation, live map tool use, computer opponents, and the overview window.

## Notes

- The steps on this page navigate the atlas. They do not run the game. Source links point to the code behind each topic.
- The reconstructed Win16 editions are the basis for the retail game diagrams. HD display changes and experimental Win32 and LAN behavior apply to the builds that enable them.
