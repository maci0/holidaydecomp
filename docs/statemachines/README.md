# Holiday Island state machine atlas

State machines, dispatchers and sequenced flows in the recovered Holiday Island source under `src/main/`, `src/win32/` and `src/plus/`.

**[Original game simulator](https://maci0.github.io/holidaydecomp/)** · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod) · **[Knowledge graph](https://maci0.github.io/holidaydecomp/#/graph)** · [Coverage](coverage.md) · [Function index](functions.md) · [Open questions](open-questions.md) · [Curiosities](curiosities.md) · [Glossary](GLOSSARY.md) · [Authoring guide](AUTHORING.md)

The simulator opens with the original game. Switch to Plus, the 32-bit game with HD graphics, LAN play and both languages, to explore the shared game and its additions. The diagrams and coverage below include both editions.

![Atlas](svg/atlas.svg)

96 machines, 552 states, 1227 transitions. 65 of 65 source files ruled on (100.0%).

Each machine page includes SVG and Mermaid diagrams, transition tables and source references. In the simulator, set inputs and variables, fire events, and watch state changes, outputs and calls.

## Top of the hierarchy

```mermaid
flowchart LR
    holiday_island["Holiday Island"]
    storage_overview["Files, state and resources"]
    media_overview["Graphics, sound and presentation"]
    app_overview["Holiday Island application flow"]
    economy_overview["Holiday Island economy overview"]
    ui_overview["Interface interaction surfaces"]
    objects_overview["Island objects and events"]
    network_overview["LAN multiplayer (Plus only)"]
    world_overview["World and map"]
    holiday_island --> storage_overview
    holiday_island --> media_overview
    holiday_island --> app_overview
    holiday_island --> economy_overview
    holiday_island --> ui_overview
    holiday_island --> objects_overview
    holiday_island --> network_overview
    holiday_island --> world_overview
    click holiday_island "machines/app/holiday-island.md"
    click storage_overview "machines/storage/storage-overview.md"
    click media_overview "machines/media/media-overview.md"
    click app_overview "machines/app/app-overview.md"
    click economy_overview "machines/economy/economy-overview.md"
    click ui_overview "machines/ui/ui-overview.md"
    click objects_overview "machines/objects/objects-overview.md"
    click network_overview "machines/network/network-overview.md"
    click world_overview "machines/world/world-overview.md"
```

## Slices

| Slice | Machines | States | Transitions | Overview |
| --- | ---: | ---: | ---: | --- |
| [app](machines/app/README.md) | 11 | 84 | 132 | [Holiday Island application flow](machines/app/app-overview.md) |
| [economy](machines/economy/README.md) | 12 | 80 | 163 | [Holiday Island economy overview](machines/economy/economy-overview.md) |
| [media](machines/media/README.md) | 9 | 29 | 94 | [Graphics, sound and presentation](machines/media/media-overview.md) |
| [network](machines/network/README.md) | 13 | 89 | 155 | [LAN multiplayer](machines/network/network-overview.md) (Plus only) |
| [objects](machines/objects/README.md) | 11 | 52 | 130 | [Island objects and events](machines/objects/objects-overview.md) |
| [storage](machines/storage/README.md) | 12 | 67 | 106 | [Files, state and resources](machines/storage/storage-overview.md) |
| [ui](machines/ui/README.md) | 15 | 67 | 230 | [Interface interaction surfaces](machines/ui/ui-overview.md) |
| [world](machines/world/README.md) | 13 | 84 | 217 | [World and map](machines/world/world-overview.md) |

## Regenerate

```sh
make atlas-check
make atlas
```

Edit the model under `data/`, file verdicts under `coverage/`, `glossary.json` and `curiosities.json`. See the [authoring guide](AUTHORING.md) for build details.
