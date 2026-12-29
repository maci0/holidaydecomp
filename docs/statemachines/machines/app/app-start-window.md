# Start window: new island, scenario, load or quit

Generated from [`data/app/app-start-window.json`](../../data/app/app-start-window.json). Do not edit.

[Atlas](../../README.md) / [app](README.md) / [Holiday Island](holiday-island.md) / [Holiday Island application flow](app-overview.md)

TStartform is the island setup screen. Its bitmap buttons start a free game or a scenario, open the load dialog, run the map generator or quit. The scenario button toggles MAP.StartScenarioModeActive, which greys out the terrain sliders and swaps the backdrop; Start copies the player name and hands control back to the background startup timer at tag 1000.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/app-start-window) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/app-start-window)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 2 (Feature) | 6 | 14 | `MAP.StartScenarioModeActive` |

![Start window: new island, scenario, load or quit](../../svg/app/app-start-window.svg)

```mermaid
stateDiagram-v2
    state "Not shown" as s0
    state "Free-game setup" as s1
    state "Scenario setup" as s2
    state "Load dialog open" as s3
    state "Handed back to startup timer" as s4
    state "Application terminated" as s5
    [*] --> s0
    s0 --> s1: open
    s1 --> s2: scenario-button [scenario_mode == 0]
    s2 --> s1: scenario-button
    s1 --> s1: terrain-toggle
    s1 --> s4: start
    s2 --> s4: start
    s1 --> s3: load
    s2 --> s3: load
    s3 --> s1: load-cancel [scenario_mode == 0]
    s3 --> s2: load-cancel [scenario_mode != 0]
    s3 --> s4: start
    s1 --> s4: make-map
    s1 --> s5: exit
    s2 --> s5: exit
    s4 --> [*]
    s5 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Not shown |  | initial | The start form does not exist yet or is hidden while the timer works. |  |
| Free-game setup |  | normal | Terrain preset, opponent count, river count, economy level, colour and player name can be edited. |  |
| Scenario setup |  | normal | Terrain sliders and labels are disabled, the backdrop changes to the scenario picture and the scenario toggles are enabled. |  |
| Load dialog open |  | normal | The start form is disabled and a TLadenForm lists saved islands. |  |
| Handed back to startup timer |  | final | The start form is hidden and the background timer continues at tag 1000 (start) or 700 (map generator). |  |
| Application terminated |  | final | Game resources are released and Application.Terminate ends the program. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Not shown | open |  | Free-game setup | The setup screen opens in free-game mode; InitializeStartWindow clears the scenario flag. | `scenario_mode = 0` | `START.InitializeStartWindow` `START.ShowStartWindow` | [`START.PAS:1528`](../../../../src/main/START.PAS#L1528) |
| 1 | Free-game setup | scenario-button | `scenario_mode == 0` | Scenario setup | Scenario mode greys out the island generator controls and selects the first scenario. | `scenario_mode = 1`<br>`scenario_index = 1` |  | [`START.PAS:390`](../../../../src/main/START.PAS#L390) |
| 2 | Scenario setup | scenario-button |  | Free-game setup | Pressing the button again returns to free-game settings. | `scenario_mode = 0`<br>`scenario_index = 0` |  | [`START.PAS:448`](../../../../src/main/START.PAS#L448) |
| 3 | Free-game setup | terrain-toggle |  | Free-game setup | A terrain generator mode toggle selects its mode and clears the other two. | `terrain_mode = 1` |  | [`START.PAS:591`](../../../../src/main/START.PAS#L591) |
| 4 | Free-game setup | start |  | Handed back to startup timer | Player name is copied to DATEN.PlayerNames[0], the form hides and the timer is armed with tag 1000. | `load_map = 0` | `TStartGameButton.Activate` | [`START.PAS:350`](../../../../src/main/START.PAS#L350) |
| 5 | Scenario setup | start |  | Handed back to startup timer | Same as a free game, but ScenarioModeFlag is set so the scenario file is loaded later. | `load_map = 0` | `TStartGameButton.Activate` | [`START.PAS:352`](../../../../src/main/START.PAS#L352) |
| 6 | Free-game setup | load |  | Load dialog open | Retail load path: the start form is disabled and the saved-island dialog opens. |  | `TLadenForm.InitializeMapLoader` | [`START.PAS:561`](../../../../src/main/START.PAS#L561) |
| 7 | Scenario setup | load |  | Load dialog open | The load button works the same in scenario mode. |  | `TLadenForm.InitializeMapLoader` | [`START.PAS:561`](../../../../src/main/START.PAS#L561) |
| 8 | Load dialog open | load-cancel | `scenario_mode == 0` | Free-game setup | Cancel in the load dialog re-enables the start form; it was opened from free-game setup, so that setup is shown again. |  | `TLoaderCancelButton.Activate` `CloseMapLoader` | [`LADEN.PAS:130`](../../../../src/main/LADEN.PAS#L130) |
| 9 | Load dialog open | load-cancel | `scenario_mode != 0` | Scenario setup | Cancel leaves MAP.StartScenarioModeActive untouched, so a dialog opened from scenario setup returns to scenario setup. |  | `TLoaderCancelButton.Activate` `CloseMapLoader` | [`LADEN.PAS:130`](../../../../src/main/LADEN.PAS#L130) |
| 10 | Load dialog open | start |  | Handed back to startup timer | The dialog picked an island: LADEN.PAS hides the start form, arms the timer with tag 1000, sets LoadMapFlag and clears ScenarioModeFlag. | `load_map = 1` |  | [`LADEN.PAS:251`](../../../../src/main/LADEN.PAS#L251) |
| 11 | Free-game setup | make-map |  | Handed back to startup timer | The map generator button hides the form and arms the timer with tag 700. |  | `TStartform.MaperstButtonClick` | [`START.PAS:1057`](../../../../src/main/START.PAS#L1057) |
| 12 | Free-game setup | exit |  | Application terminated | Exit button: the player leaves Holiday Island from the setup screen. |  | `ReleaseGameResources` `Application.Terminate` | [`START.PAS:573`](../../../../src/main/START.PAS#L573) |
| 13 | Scenario setup | exit |  | Application terminated | Alt+F4 on the start form also terminates, from either mode. |  | `ReleaseGameResources` `Application.Terminate` | [`START.PAS:1713`](../../../../src/main/START.PAS#L1713) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `open` | Start window shown | The startup timer at tag 500 (or 700 after map generation) calls START.ShowStartWindow. |
| `scenario-button` | Scenario button | The player clicks the scenario mode button, switching between free-game settings and the scenario list. |
| `terrain-toggle` | Terrain mode toggle | The player picks one of the three terrain generator mode toggles; the example models mode 1. |
| `start` | Start button | The player confirms the setup and starts the game. |
| `load` | Load button | The player asks to load a saved island; the start form is disabled while the TLadenForm dialog is open. |
| `load-cancel` | Load dialog closed | The player cancels the load dialog; TLoaderCancelButton.Activate re-enables the start form and closes the dialog. |
| `make-map` | Map generator button | The player uses the Maperst button to generate and save a map file without starting a game. |
| `exit` | Exit button or Alt+F4 | The player clicks Exit or presses Alt+F4 on the start window. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `scenario_mode` | internal | bool | 0 |  | MAP.StartScenarioModeActive: 1 while the start window lists scenarios instead of free-game terrain settings. |
| `scenario_index` | output | int | 0 | 0..13 | DATEN.ScenarioIndex: 0 for a free game, 1 when scenario mode is switched on (the scenario toggles then pick 1 to 13). |
| `terrain_mode` | output | int | 0 | 0 = mode 0, 1 = mode 1, 2 = mode 2 | DATEN.TerrainGeneratorMode chosen with the three radio toggles; each toggle clears the other two. |
| `load_map` | output | bool | 0 |  | THintergrund.LoadMapFlag written by Start: 0 for a new island. The load dialog sets it to 1 (LADEN.PAS:251). |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TStartGameButton.Activate` | Object Pascal source |  | [`START.PAS`](../../../../src/main/START.PAS) |
| `TStartScenarioModeButton.Activate` | Object Pascal source |  | [`START.PAS`](../../../../src/main/START.PAS) |
| `TStartLoadButton.Activate` | Object Pascal source |  | [`START.PAS`](../../../../src/main/START.PAS) |
| `TStartExitButton.Activate` | Object Pascal source |  | [`START.PAS`](../../../../src/main/START.PAS) |
| `TStartform.MaperstButtonClick` | Object Pascal source |  | [`START.PAS`](../../../../src/main/START.PAS) |
| `TStartform.FormKeyDown` | Object Pascal source |  | [`START.PAS`](../../../../src/main/START.PAS) |
| `TStartClosedPathModeToggle.Activate` | Object Pascal source |  | [`START.PAS`](../../../../src/main/START.PAS) |
| `THintergrund.Timer1Timer` | Object Pascal source |  | [`BACKGROU.PAS`](../../../../src/main/BACKGROU.PAS) |
| `TStartform.InitializeStartWindow` | Object Pascal source |  | [`START.PAS`](../../../../src/main/START.PAS) |
| `TStartScatteredModeToggle.Activate` | Object Pascal source |  | [`START.PAS`](../../../../src/main/START.PAS) |
| `TLoaderCancelButton.Activate` | Object Pascal source |  | [`LADEN.PAS`](../../../../src/main/LADEN.PAS) |
| `TLadenForm.QueueSelectedMapLoad` | Object Pascal source |  | [`LADEN.PAS`](../../../../src/main/LADEN.PAS) |

## Notes

- Retail: the 1997 builds offer scenario toggles 1 to 6 and 8 to 13 (TStartform.BildMouseDown, START.PAS:1628); the German game of 1996 handles only toggles 1 to 6.
- Experimental: under PLUS a LAN match replaces the load dialog with a .lan open dialog (START.PAS:531-556) and Start calls InitializeLanCompanies; those paths are not modelled.
- TStartAuxiliaryButton.Activate and TStartform.SprachButtonClick have empty bodies (START.PAS:360, START.PAS:1065).
- Load dialog exits are cited from LADEN.PAS: cancel at LADEN.PAS:130, load at LADEN.PAS:251, which also clears ScenarioModeFlag (LADEN.PAS:252).
