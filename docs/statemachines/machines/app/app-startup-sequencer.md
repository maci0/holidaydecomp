# Background form startup timer (intro, start window, island build)

Generated from [`data/app/app-startup-sequencer.json`](../../data/app/app-startup-sequencer.json). Do not edit.

[Atlas](../../README.md) / [app](README.md) / [Holiday Island](holiday-island.md) / [Holiday Island application flow](app-overview.md)

THintergrund.Timer1Timer is a case over Timer1.Tag that walks the program from the company logo movie through the title music, splash bitmap and start window, then (after the start window sets tag 1000) through the title movie, map generation, resource loading and the hand-over to the main screen. Each step stores the next tag and a delay in Timer1.Interval.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/app-startup-sequencer) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/app-startup-sequencer)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| sequence | 2 (Feature) | 25 | 32 | `THintergrund.Timer1.Tag` |

![Background form startup timer (intro, start window, island build)](../../svg/app/app-startup-sequencer.svg)

```mermaid
stateDiagram-v2
    direction LR
    state "Timer not armed" as s0
    state "110∶ size backdrop" as s1
    state "300∶ pre-movie" as s2
    state "400∶ open sunflow.avi" as s3
    state "410∶ logo movie playing" as s4
    state "420∶ close logo movie" as s5
    state "100∶ shared resources" as s6
    state "422∶ open holiday.mid" as s7
    state "424∶ play holiday.mid" as s8
    state "430∶ load splash" as s9
    state "440∶ show splash" as s10
    state "450∶ start backdrop" as s11
    state "500∶ start window open" as s12
    state "700∶ write generated map" as s13
    state "1000∶ leave start window" as s14
    state "1111∶ open titel.avi" as s15
    state "1113∶ title movie playing" as s16
    state "1120∶ close title movie" as s17
    state "1200∶ progress window" as s18
    state "1210∶ generate island" as s19
    state "1220∶ load resources" as s20
    state "1500∶ build session" as s21
    state "Load saved island" as s22
    state "Load scenario" as s23
    state "Main screen active" as s24
    [*] --> s0
    s0 --> s1: show
    s1 --> s2: tick
    s2 --> s3: tick
    s3 --> s4: tick [movie_ok]
    s3 --> s5: tick [!movie_ok]
    s4 --> s5: movie-end
    s4 --> s5: skip
    s5 --> s6: tick
    s6 --> s7: tick
    s7 --> s8: tick
    s8 --> s9: tick
    s9 --> s10: tick
    s10 --> s11: tick
    s11 --> s12: tick
    s12 --> s13: make-map
    s13 --> s12: tick
    s12 --> s14: start-game
    s14 --> s15: tick
    s15 --> s16: tick [movie_ok]
    s15 --> s17: tick [!movie_ok]
    s16 --> s17: movie-end
    s16 --> s17: skip
    s17 --> s18: tick
    s18 --> s19: tick
    s19 --> s20: tick
    s20 --> s21: tick
    s21 --> s22: [load_map]
    s21 --> s23: [!load_map && scenario]
    s21 --> s24: [!load_map && !scenario]
    s22 --> s23: [scenario]
    s22 --> s24: [!scenario]
    s23 --> s24
    s24 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Timer not armed |  | initial | The background form exists but has not been shown; nothing is sequenced yet. |  |
| 110: size backdrop | `110` | normal | Retail English first step: the background form and image are sized to the display (640x480 to 1280x1024 tolerance bands). |  |
| 300: pre-movie | `300` | normal | One empty tick that only advances to the movie step. |  |
| 400: open sunflow.avi | `400` | normal | The film panel is shown and the publisher logo movie sunflow.avi is opened and played. |  |
| 410: logo movie playing | `410` | normal | Every 200 ms the timer checks whether the logo movie reached its last frame; a key or click ends it early. |  |
| 420: close logo movie | `420` | normal | The logo movie is stopped and closed, the film panel hidden and the form disabled. |  |
| 100: shared resources | `100` | normal | InitializeGameResources runs and the nine shared button bitmaps (close.bmp, datB1.bmp and the list arrows) are loaded. |  |
| 422: open holiday.mid | `422` | normal | The title music holiday.mid is opened in the MIDI player. |  |
| 424: play holiday.mid | `424` | normal | The title music starts if the MIDI device opened; the next step waits 1000 ms. |  |
| 430: load splash | `430` | normal | The resolution-specific splash bitmap is loaded into the backdrop image. |  |
| 440: show splash | `440` | normal | The splash is shown and stays on screen for 3000 ms. |  |
| 450: start backdrop | `450` | normal | The resolution-specific backdrop behind the start window is loaded. |  |
| 500: start window open | `500` | normal | The timer stops, TStartform is created and shown; the player configures a new island, loads a game or quits. | [Start window: new island, scenario, load or quit](app-start-window.md) |
| 700: write generated map | `700` | normal | The map generator runs with a busy cursor, the result is saved to MAP.PendingGeneratedMapFileName and the start window is shown again. |  |
| 1000: leave start window | `1000` | normal | Start window bitmaps are released; in scenario mode the player name, colour order and economy level are copied to snapshots before TStartform is freed. |  |
| 1111: open titel.avi | `1111` | normal | The title movie titel.avi is opened on the film panel and keyboard focus moves to the dummy form so keys can skip it. |  |
| 1113: title movie playing | `1113` | normal | Every 200 ms the timer checks whether the title movie finished; a key or click ends it early. |  |
| 1120: close title movie | `1120` | normal | The title movie is closed, fonts are reloaded and the wave mixer is reactivated. |  |
| 1200: progress window | `1200` | normal | A TWasNunForm progress window is created and shown over the backdrop. | [Island build progress window (TWasNunForm)](app-progress-window.md) |
| 1210: generate island | `1210` | normal | GenerateMapWithBusyCursor builds the island terrain while the timer is disabled. |  |
| 1220: load resources | `1220` | normal | Progress message 2 is shown and LoadGameResources loads the game graphics. |  |
| 1500: build session | `1500` | choice | Main window controls are initialised, then the saved island or scenario is loaded if requested before the progress window closes. |  |
| Load saved island |  | normal | LoadSavedGame reads the island chosen in the load dialog from the map directory. |  |
| Load scenario |  | normal | The scenario .his file selected by DATEN.ScenarioStateFlags.ActiveScenarioIndex is loaded, the snapshotted player setup is restored and the economy difficulty, opponent count, timed events and build menu limits are applied. |  |
| Main screen active |  | final | The progress window is freed and SCHIRM.ActivateMainWindowAfterStartup hands control to the main island screen. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Timer not armed | show |  | 110: size backdrop | Showing the background form starts the intro at tag 110 in the 1997 builds (the German game of 1996 starts at 100). | `tag = 110` |  | [`BACKGROU.PAS:195`](../../../../src/main/BACKGROU.PAS#L195) |
| 1 | 110: size backdrop | tick |  | 300: pre-movie | The backdrop is sized and the sequence moves on to the movie. | `tag = 300` |  | [`BACKGROU.PAS:313`](../../../../src/main/BACKGROU.PAS#L313) |
| 2 | 300: pre-movie | tick |  | 400: open sunflow.avi | An empty step before the logo movie. | `tag = 400` |  | [`BACKGROU.PAS:319`](../../../../src/main/BACKGROU.PAS#L319) |
| 3 | 400: open sunflow.avi | tick | `movie_ok` | 410: logo movie playing | The logo movie opened and plays; the timer now polls every 200 ms. | `tag = 410` | `FilmMediaPlayer.Open` `FilmMediaPlayer.Play` | [`BACKGROU.PAS:324`](../../../../src/main/BACKGROU.PAS#L324) |
| 4 | 400: open sunflow.avi | tick | `!movie_ok` | 420: close logo movie | MCI could not open sunflow.avi, so the logo movie is skipped. | `tag = 420` |  | [`BACKGROU.PAS:336`](../../../../src/main/BACKGROU.PAS#L336) |
| 5 | 410: logo movie playing | movie-end |  | 420: close logo movie | The logo movie reached its last frame. | `tag = 420` |  | [`BACKGROU.PAS:345`](../../../../src/main/BACKGROU.PAS#L345) |
| 6 | 410: logo movie playing | skip |  | 420: close logo movie | The player skipped the logo movie with a key or a click. | `tag = 420` | `THintergrund.FormKeyDown` `THintergrund.FilmPanelClick` | [`BACKGROU.PAS:778`](../../../../src/main/BACKGROU.PAS#L778) |
| 7 | 420: close logo movie | tick |  | 100: shared resources | After the logo movie the 1997 builds load shared resources (the German game of 1996 loads them before the movie and goes to 422 here). | `tag = 100` | `GFX.ReleaseFontResources` `GFX.InitializeFontResources` | [`BACKGROU.PAS:360`](../../../../src/main/BACKGROU.PAS#L360) |
| 8 | 100: shared resources | tick |  | 422: open holiday.mid | Shared button bitmaps are loaded and the title music is next. | `tag = 422` | `GAMELOAD.InitializeGameResources` | [`BACKGROU.PAS:237`](../../../../src/main/BACKGROU.PAS#L237) |
| 9 | 422: open holiday.mid | tick |  | 424: play holiday.mid | holiday.mid is opened. | `tag = 424` | `MusikMediaPlayer.Open` | [`BACKGROU.PAS:371`](../../../../src/main/BACKGROU.PAS#L371) |
| 10 | 424: play holiday.mid | tick |  | 430: load splash | Title music starts; the splash appears one second later. | `tag = 430` | `MusikMediaPlayer.Play` | [`BACKGROU.PAS:381`](../../../../src/main/BACKGROU.PAS#L381) |
| 11 | 430: load splash | tick |  | 440: show splash | Splash bitmap for the current resolution is loaded. | `tag = 440` |  | [`BACKGROU.PAS:408`](../../../../src/main/BACKGROU.PAS#L408) |
| 12 | 440: show splash | tick |  | 450: start backdrop | Splash is shown for three seconds. | `tag = 450` |  | [`BACKGROU.PAS:414`](../../../../src/main/BACKGROU.PAS#L414) |
| 13 | 450: start backdrop | tick |  | 500: start window open | Start backdrop loaded; next tick opens the start window. | `tag = 500` |  | [`BACKGROU.PAS:433`](../../../../src/main/BACKGROU.PAS#L433) |
| 14 | 500: start window open | make-map |  | 700: write generated map | The map generator button asks the timer to build and save a map, then return to the start window. | `tag = 700` |  | [`START.PAS:1055`](../../../../src/main/START.PAS#L1055) |
| 15 | 700: write generated map | tick |  | 500: start window open | The generated map is written to disk and the start window reappears. |  | `GAMELOAD.GenerateMapWithBusyCursor` `SaveTerrainMapToFile` `START.ShowStartWindow` | [`BACKGROU.PAS:463`](../../../../src/main/BACKGROU.PAS#L463) |
| 16 | 500: start window open | start-game |  | 1000: leave start window | The player started a new game, a scenario or a loaded island; the start window hides. | `tag = 1000` |  | [`START.PAS:349`](../../../../src/main/START.PAS#L349) |
| 17 | 1000: leave start window | tick |  | 1111: open titel.avi | Start window data is snapshotted and freed; the title movie comes next. | `tag = 1111` | `START.ReleaseStartWindowBitmaps` | [`BACKGROU.PAS:476`](../../../../src/main/BACKGROU.PAS#L476) |
| 18 | 1111: open titel.avi | tick | `movie_ok` | 1113: title movie playing | titel.avi plays while the timer polls every 200 ms. | `tag = 1113` | `FilmMediaPlayer.Open` `FilmMediaPlayer.Play` | [`BACKGROU.PAS:484`](../../../../src/main/BACKGROU.PAS#L484) |
| 19 | 1111: open titel.avi | tick | `!movie_ok` | 1120: close title movie | titel.avi could not be opened, so the title movie is skipped. | `tag = 1120` |  | [`BACKGROU.PAS:496`](../../../../src/main/BACKGROU.PAS#L496) |
| 20 | 1113: title movie playing | movie-end |  | 1120: close title movie | The title movie finished. | `tag = 1120` |  | [`BACKGROU.PAS:508`](../../../../src/main/BACKGROU.PAS#L508) |
| 21 | 1113: title movie playing | skip |  | 1120: close title movie | The player skipped the title movie. | `tag = 1120` | `THintergrund.FormKeyDown` `THintergrund.FilmPanelClick` | [`BACKGROU.PAS:773`](../../../../src/main/BACKGROU.PAS#L773) |
| 22 | 1120: close title movie | tick |  | 1200: progress window | Movie closed; the island build starts with a progress window. | `tag = 1200` |  | [`BACKGROU.PAS:522`](../../../../src/main/BACKGROU.PAS#L522) |
| 23 | 1200: progress window | tick |  | 1210: generate island | Progress window created and shown. | `tag = 1210` | `WASNUN.ShowProgressWindow` | [`BACKGROU.PAS:554`](../../../../src/main/BACKGROU.PAS#L554) |
| 24 | 1210: generate island | tick |  | 1220: load resources | Island terrain is generated. | `tag = 1220` | `GAMELOAD.GenerateMapWithBusyCursor` | [`BACKGROU.PAS:560`](../../../../src/main/BACKGROU.PAS#L560) |
| 25 | 1220: load resources | tick |  | 1500: build session | Game graphics are loaded; the last step follows after 2 ms. | `tag = 1500` | `WASNUN.ShowProgressMessage` `GAMELOAD.LoadGameResources` | [`BACKGROU.PAS:572`](../../../../src/main/BACKGROU.PAS#L572) |
| 26 | 1500: build session | automatic | `load_map` | Load saved island | A saved island was chosen in the load dialog and is read over the generated map. |  | `SCHIRM.InitializeMainWindowControls` `LoadSavedGame` | [`BACKGROU.PAS:599`](../../../../src/main/BACKGROU.PAS#L599) |
| 27 | 1500: build session | automatic | `!load_map && scenario` | Load scenario | A scenario was chosen; its .his file and settings are applied. |  | `SCHIRM.InitializeMainWindowControls` `LoadSavedGame` | [`BACKGROU.PAS:608`](../../../../src/main/BACKGROU.PAS#L608) |
| 28 | 1500: build session | automatic | `!load_map && !scenario` | Main screen active | A free game starts on the freshly generated island. |  | `SCHIRM.InitializeMainWindowControls` `WASNUN.HideProgressWindow` `SCHIRM.ActivateMainWindowAfterStartup` | [`BACKGROU.PAS:753`](../../../../src/main/BACKGROU.PAS#L753) |
| 29 | Load saved island | automatic | `scenario` | Load scenario | Both flags are tested independently, so the code allows both blocks; the retail load dialog clears ScenarioModeFlag (LADEN.PAS:254), so this edge is not reached from it. |  |  | [`BACKGROU.PAS:608`](../../../../src/main/BACKGROU.PAS#L608) |
| 30 | Load saved island | automatic | `!scenario` | Main screen active | Saved island loaded; the main screen takes over. |  | `WASNUN.HideProgressWindow` `SCHIRM.ActivateMainWindowAfterStartup` | [`BACKGROU.PAS:753`](../../../../src/main/BACKGROU.PAS#L753) |
| 31 | Load scenario | automatic |  | Main screen active | Scenario applied; the main screen takes over. |  | `BAUEN.InitializeActorBuildSeeds` `WASNUN.HideProgressWindow` `SCHIRM.ActivateMainWindowAfterStartup` | [`BACKGROU.PAS:753`](../../../../src/main/BACKGROU.PAS#L753) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `show` | Background form shown | THintergrund.FormShow runs with DATEN.DeferBackgroundShowToTimer set and arms the startup timer at interval 1. |
| `tick` | Timer1 fires | The startup timer expires and the case label for the current tag runs once. |
| `movie-end` | Movie at last frame | A tick finds FilmMediaPlayer.Position equal to Length, so the playing intro or title movie has finished. |
| `skip` | Key or click on the movie | The player presses a key (routed through TDummyForm.FormKeyDown) or clicks the film panel or backdrop while a movie plays. |
| `start-game` | Start pressed in start window | TStartGameButton.Activate (or the load dialog) hides the start window and arms the timer with tag 1000. |
| `make-map` | Map generator button | TStartform.MaperstButtonClick hides the start window and arms the timer with tag 700 to write a generated map file. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `tag` | output | int | 0 | 0 = timer not armed, 100 = load shared resources, 110 = size background form, 300 = pre-movie step, 400 = open sunflow.avi, 410 = logo movie playing, 420 = logo movie closed, 422 = open holiday.mid, 424 = play holiday.mid, 430 = load splash bitmap, 440 = show splash, 450 = load start backdrop, 500 = create start window, 700 = generate map from start window, 1000 = leave start window, 1111 = open titel.avi, 1113 = title movie playing, 1120 = title movie closed, 1200 = show progress window, 1210 = generate island, 1220 = load game resources, 1500 = build session and enter game | Value of Timer1.Tag after the step: the case label the next timer tick runs. |
| `movie_ok` | input | bool | 1 |  | FilmMediaPlayer.Error = 0 after Open: 1 when the AVI driver opened the intro or title movie, 0 when MCI failed and the movie is skipped. |
| `load_map` | input | bool | 0 |  | THintergrund.LoadMapFlag: 1 when the load dialog (LADEN.PAS:253) chose a saved island, 0 for a new game from the start window. |
| `scenario` | input | bool | 0 |  | THintergrund.ScenarioModeFlag: 1 when the start window was in scenario mode (MAP.StartScenarioModeActive = 1), so the scenario .his file is loaded at tag 1500. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `THintergrund.Timer1Timer` | Object Pascal source |  | [`BACKGROU.PAS`](../../../../src/main/BACKGROU.PAS) |
| `THintergrund.FormShow` | Object Pascal source |  | [`BACKGROU.PAS`](../../../../src/main/BACKGROU.PAS) |
| `THintergrund.FormKeyDown` | Object Pascal source |  | [`BACKGROU.PAS`](../../../../src/main/BACKGROU.PAS) |
| `THintergrund.FilmPanelClick` | Object Pascal source |  | [`BACKGROU.PAS`](../../../../src/main/BACKGROU.PAS) |
| `TStartGameButton.Activate` | Object Pascal source |  | [`START.PAS`](../../../../src/main/START.PAS) |
| `TStartform.MaperstButtonClick` | Object Pascal source |  | [`START.PAS`](../../../../src/main/START.PAS) |

## Sub-machines

- [Island build progress window (TWasNunForm)](app-progress-window.md) · The 'what now' window shown while the island is generated and loaded. ShowProgressWindow allocates a four-line message table from WasNun.txt, loads WasNun.bmp and the percent bar bitmaps and shows the form. Messages and percent updates redraw it; UpdateProgressPercent pumps the message queue with the background timer tag zeroed. HideProgressWindow hides it and frees the message table; the startup timer then frees the form.
- [Movie skip key routing through the dummy form](app-movie-key-routing.md) · While a full-screen movie plays, keyboard focus sits on the invisible TDummyForm. Its FormKeyDown forwards every key to the ending form when that form is visible, otherwise to the background form, whose handler skips the logo or title movie when the startup timer is at tag 410 or 1113.

## Notes

- Retail: line numbers cite the {$IFDEF EXPANDED} case of 1997 (BACKGROU.PAS:208-753). The case of the German game of 1996 (BACKGROU.PAS:754-764) starts at tag 100 (FormShow), loads resources before the logo movie (100 -> 110 at BACKGROU.PAS:754) and goes 420 -> 422 (BACKGROU.PAS:754) instead of 420 -> 100.
- Experimental: under PLUS the /SKIPINTRO switch (PLUSVIEW.PAS:143) jumps 110 -> 100, 424 -> 450 and 1000 -> 1200, skipping both movies, and a LAN guest goes 500 -> 1200 without a start window, and tag 1500 first tries LanResumeFile, terminating on a load exception. WIN32 builds use AVIPlaybackFinished, which also accepts a stop at Length - 1.
- Case 1130/1140 (backdrop reload) has no writer of tag 1130 anywhere in src/main and is unreachable; it is omitted. Case 1225 is empty and is never stored because 1220 overwrites it before returning.
- The start window sets tag 1000 directly; the load dialog in LADEN.PAS sets LoadMapFlag := 1 (LADEN.PAS:253) on the same path. Load dialog internals are out of this slice.
