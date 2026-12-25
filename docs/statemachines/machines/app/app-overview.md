# Holiday Island application flow

Generated from [`data/app/app-overview.json`](../../data/app/app-overview.json). Do not edit.

[Atlas](../../README.md) / [app](README.md) / [Holiday Island](holiday-island.md)

Top-level path of a Holiday Island session: the program block creates the forms, the background form's startup timer plays the intro and opens the start window, the island is generated or loaded, and the main screen runs until the player quits through the exit menu or the game reaches an outcome. Each state links to the machine that details it.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/app-overview) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/app-overview)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| lifecycle | 1 (Slice overview) | 11 | 15 |  |

![Holiday Island application flow](../../svg/app/app-overview.svg)

```mermaid
stateDiagram-v2
    state "Not running" as s0
    state "Program block" as s1
    state "Intro sequence" as s2
    state "Start window" as s3
    state "Building island" as s4
    state "Main screen" as s5
    state "Exit menu" as s6
    state "Outcome and summary" as s7
    state "Farewell movie" as s8
    state "Second copy refused" as s9
    state "Program ended" as s10
    [*] --> s0
    s0 --> s1: launch
    s1 --> s9: [other_copy]
    s1 --> s2: [!other_copy]
    s2 --> s3: intro-done
    s3 --> s4: start-game
    s3 --> s10: exit
    s4 --> s5: island-ready
    s5 --> s6: exit-menu
    s6 --> s5: cancel
    s6 --> s8: confirm-quit
    s5 --> s7: game-over
    s7 --> s5: resume [won]
    s7 --> s3: back-to-start
    s7 --> s8: confirm-quit
    s8 --> s10: movie-end
    s9 --> [*]
    s10 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Not running |  | initial | holiday.exe has not started yet. |  |
| Program block |  | choice | Single instance check and creation of the eighteen forms. | [HOLIDAY.DPR program block: single instance, form creation, Run](app-program-entry.md) |
| Intro sequence |  | normal | Logo movie, title music, splash and backdrop driven by the background timer; keys skip movies through app-movie-key-routing. | [Background form startup timer (intro, start window, island build)](app-startup-sequencer.md) |
| Start window |  | normal | Island setup: free game, scenario, load, map generator or exit. | [Start window: new island, scenario, load or quit](app-start-window.md) |
| Building island |  | normal | Title movie, island generation and resource loading behind the progress window. | [Island build progress window (TWasNunForm)](app-progress-window.md) |
| Main screen |  | normal | The player builds the holiday resort; the mode bar opens windows such as the pause window and selects map tools. | [Main screen mode button bar](app-mode-button-bar.md) |
| Exit menu |  | normal | The island is paused under the exit confirmation menu. | [Exit confirmation menu (TEndeform)](app-end-menu.md) |
| Outcome and summary |  | normal | Outcome movie, then score summary with resume, high scores, start menu and quit buttons. | [Ending window: outcome movie, summary and quit movie](app-ending-window.md) |
| Farewell movie |  | normal | ABEnde.avi plays before the program halts. | [Ending window: outcome movie, summary and quit movie](app-ending-window.md) |
| Second copy refused |  | final | The program ended at once because Holiday Island was already running. |  |
| Program ended |  | final | Application.Terminate or Halt(0) ended the process. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Not running | launch |  | Program block | The program block starts. |  |  | [`HOLIDAY.DPR:74`](../../../../src/main/HOLIDAY.DPR#L74) |
| 1 | Program block | automatic | `other_copy` | Second copy refused | Another copy runs; no window is created. |  |  | [`HOLIDAY.DPR:75`](../../../../src/main/HOLIDAY.DPR#L75) |
| 2 | Program block | automatic | `!other_copy` | Intro sequence | Forms are created and the message loop starts; showing the background form arms the startup timer. | `phase = 1` | `Application.CreateForm` `Application.Run` `THintergrund.FormShow` | [`HOLIDAY.DPR:110`](../../../../src/main/HOLIDAY.DPR#L110) |
| 3 | Intro sequence | intro-done |  | Start window | Tag 500 creates and shows the start window. | `phase = 2` | `START.ShowStartWindow` | [`BACKGROU.PAS:465`](../../../../src/main/BACKGROU.PAS#L465) |
| 4 | Start window | start-game |  | Building island | The start window hides and the timer resumes at tag 1000. |  | `TStartGameButton.Activate` | [`START.PAS:373`](../../../../src/main/START.PAS#L373) |
| 5 | Start window | exit |  | Program ended | The player leaves from the start window. |  | `Application.Terminate` | [`START.PAS:602`](../../../../src/main/START.PAS#L602) |
| 6 | Building island | island-ready |  | Main screen | The island is on screen and playable. | `phase = 3` | `SCHIRM.ActivateMainWindowAfterStartup` | [`BACKGROU.PAS:755`](../../../../src/main/BACKGROU.PAS#L755) |
| 7 | Main screen | exit-menu |  | Exit menu | The exit menu pauses the island. |  | `TEndeform.FormShow` | [`ENDE.PAS:307`](../../../../src/main/ENDE.PAS#L307) |
| 8 | Exit menu | cancel |  | Main screen | The player changes their mind and keeps playing. |  | `ResumeMainAnimationTimer` | [`ENDE.PAS:240`](../../../../src/main/ENDE.PAS#L240) |
| 9 | Exit menu | confirm-quit |  | Farewell movie | The island is saved to Last.map and the farewell movie starts. | `phase = 4` | `SaveGameToFile` `SCHLUSS.ShowQuitMovie` | [`ENDE.PAS:265`](../../../../src/main/ENDE.PAS#L265) |
| 10 | Main screen | game-over |  | Outcome and summary | The scenario goal or bankruptcy ends the game and the outcome movie plays. | `phase = 4` | `ShowGameOutcomeMovie` | [`SCHLUSS.PAS:731`](../../../../src/main/SCHLUSS.PAS#L731) |
| 11 | Outcome and summary | resume | `won` | Main screen | After a win the player keeps building. | `phase = 3` | `CloseEndingWindow` `SCHIRM.ResumeMainAnimationTimer` | [`SCHLUSS.PAS:213`](../../../../src/main/SCHLUSS.PAS#L213) |
| 12 | Outcome and summary | back-to-start |  | Start window | The player goes back to the start menu; the return path inside DATEN is outside this slice. | `phase = 2` | `CloseEndingWindow` `DATEN.ReturnToStartMenu` | [`SCHLUSS.PAS:239`](../../../../src/main/SCHLUSS.PAS#L239) |
| 13 | Outcome and summary | confirm-quit |  | Farewell movie | Quit or close on the summary plays the farewell movie. |  | `PlayQuitMovie` | [`SCHLUSS.PAS:232`](../../../../src/main/SCHLUSS.PAS#L232) |
| 14 | Farewell movie | movie-end |  | Program ended | Retail halts the program after the farewell movie. |  | `FinishEndingMovie` `ReleaseGameSession` `Halt` | [`SCHLUSS.PAS:907`](../../../../src/main/SCHLUSS.PAS#L907) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `launch` | Program started | Windows starts holiday.exe. |
| `intro-done` | Intro finished | Logo movie, title music and splash are done and the startup timer reaches tag 500. |
| `start-game` | Start or load | The player starts a free game or scenario, or picks a saved island, in the start window. |
| `island-ready` | Island ready | Tag 1500 finished building or loading the island and activated the main screen. |
| `exit-menu` | Exit menu opened | The player opens the exit confirmation menu from the main screen. |
| `cancel` | Exit cancelled | A cancel button, Space or Escape closes the exit menu. |
| `confirm-quit` | Quit confirmed | Quit button or Return: Last.map is saved and the farewell movie plays. |
| `game-over` | Game outcome | Game rules outside this slice report a win or bankruptcy and the outcome movie plays. |
| `resume` | Keep playing | After a win, the resume button on the summary returns to the island. |
| `back-to-start` | Back to start menu | The start menu button on the summary closes the ending window. |
| `exit` | Exit from start window | Exit button or Alt+F4 in the start window terminates the program. |
| `movie-end` | Farewell movie over | The quit movie ends or is skipped and the program halts. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `other_copy` | input | bool | 0 |  | Another Holiday Island process is already running, so this one exits before creating windows. |
| `won` | input | bool | 1 |  | The game ended with the goal reached (1) or with bankruptcy (0); only a win lets the player continue on the island. |
| `phase` | output | int | 0 | 0 = boot, 1 = intro, 2 = start window, 3 = island, 4 = ending | Coarse phase of the session, for display in the simulator. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `HOLIDAY` | Object Pascal source |  | [`HOLIDAY.DPR`](../../../../src/main/HOLIDAY.DPR) |
| `THintergrund.Timer1Timer` | Object Pascal source |  | [`BACKGROU.PAS`](../../../../src/main/BACKGROU.PAS) |
| `TStartGameButton.Activate` | Object Pascal source |  | [`START.PAS`](../../../../src/main/START.PAS) |
| `TEndeform.EndeImageMouseUp` | Object Pascal source |  | [`ENDE.PAS`](../../../../src/main/ENDE.PAS) |
| `TSchlussform.ShowGameOutcomeMovie` | Object Pascal source |  | [`SCHLUSS.PAS`](../../../../src/main/SCHLUSS.PAS) |
| `TSchlussform.FinishEndingMovie` | Object Pascal source |  | [`SCHLUSS.PAS`](../../../../src/main/SCHLUSS.PAS) |
| `TEndingStartMenuButton.Activate` | Object Pascal source |  | [`SCHLUSS.PAS`](../../../../src/main/SCHLUSS.PAS) |

## Sub-machines

- [Background form startup timer (intro, start window, island build)](app-startup-sequencer.md) · THintergrund.Timer1Timer is a case over Timer1.Tag that walks the program from the company logo movie through the title music, splash bitmap and start window, then (after the start window sets tag 1000) through the title movie, map generation, resource loading and the hand-over to the main screen. Each step stores the next tag and a delay in Timer1.Interval.
- [Ending window: outcome movie, summary and quit movie](app-ending-window.md) · TSchlussform plays either the game outcome movie (win movie per scenario, or ABPleite.avi on bankruptcy) followed by the score summary, or the farewell movie ABEnde.avi when the player quits. FilmPlaying and MovieExitMode decide what FinishEndingMovie does when the movie ends or is skipped: show the summary (mode 0) or shut the program down (mode 1). The summary buttons resume play, show high scores, return to the start menu or quit.
- [Exit confirmation menu (TEndeform)](app-end-menu.md) · The exit menu pauses the island and offers two cancel buttons (regions 1 and 5), a quit button (region 7) and a title bar (region 2) for dragging. MAP.EndMenuResources.PressedControlId remembers which region the left button went down on; the action fires only if the button is released over the same region. Quitting saves Last.map and plays the quit movie; QuitInProgress blocks Space and Escape meanwhile.
- [HOLIDAY.DPR program block: single instance, form creation, Run](app-program-entry.md) · The program block refuses a second running copy, sets the application title, creates the eighteen auto-created forms (background form first, then installation path validation, then the game windows) and enters Application.Run. Retail Win16 builds detect a second copy through GetModuleUsage; the experimental Win32 build uses a named mutex and restores the error mode in a finally block.
- [Main screen mode button bar](app-mode-button-bar.md) · The 23 buttons along the main screen (file menu, pause, options, news monitor, finance, overview map, the build and terrain tools 6 to 20, sabotage 21 and the default pointer 22) keep a pressed flag in MAP.ModeButtonStates. ToggleSelectedModeButton opens the window or tool behind a released button and closes it for a pressed one. Tool buttons share MAP.ActiveMapToolMode; leaving a tool falls back to the build menu tool or to pointer mode 22.
- [Start window: new island, scenario, load or quit](app-start-window.md) · TStartform is the island setup screen. Its bitmap buttons start a free game or a scenario, open the load dialog, run the map generator or quit. The scenario button toggles MAP.StartScenarioModeActive, which greys out the terrain sliders and swaps the backdrop; Start copies the player name and hands control back to the background startup timer at tag 1000.

## Notes

- Retail German and English Win16 builds are the reference. Experimental HD, HD_WIN32, BILINGUAL and MULTIPLAYER builds add a named mutex, /SKIPINTRO, LAN guest start (tag 500 -> 1200) and Application.Terminate in place of Halt(0); child machines list each difference.
- Pause (app-pause-window) is a child of the mode button bar, not a separate phase, because the main screen stays the active session.
- The exit menu is shown from the file menu (DATMENU.PAS:754, DATMENU.PAS:788, DATMENU.PAS:1202) and ShowGameOutcomeMovie is called by game rules; both callers are outside this slice.
- The path from the map generator button (tag 700) loops inside start-window and is shown in app-startup-sequencer.
