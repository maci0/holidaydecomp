# app state machines

Generated. Do not edit.

[Atlas](../../README.md) · [Coverage](../../coverage.md)

11 machines, 84 states, 132 transitions. 10 of 10 source files ruled on.

## Hierarchy

- [Holiday Island](holiday-island.md) (dispatcher, level 0, 9 states)
  - [Holiday Island application flow](app-overview.md) (lifecycle, level 1, 11 states)
    - [Background form startup timer (intro, start window, island build)](app-startup-sequencer.md) (sequence, level 2, 25 states)
      - [Island build progress window (TWasNunForm)](app-progress-window.md) (lifecycle, level 3, 3 states)
      - [Movie skip key routing through the dummy form](app-movie-key-routing.md) (dispatcher, level 3, 3 states)
    - [Ending window: outcome movie, summary and quit movie](app-ending-window.md) (fsm, level 2, 8 states)
    - [Exit confirmation menu (TEndeform)](app-end-menu.md) (fsm, level 2, 7 states)
    - [HOLIDAY.DPR program block: single instance, form creation, Run](app-program-entry.md) (lifecycle, level 2, 6 states)
    - [Main screen mode button bar](app-mode-button-bar.md) (fsm, level 2, 3 states)
      - [Pause window](app-pause-window.md) (lifecycle, level 3, 3 states)
    - [Start window: new island, scenario, load or quit](app-start-window.md) (fsm, level 2, 6 states)

## All machines

| Machine | Kind | Level | States | Transitions | Evidence | Summary |
| --- | --- | ---: | ---: | ---: | --- | --- |
| [Background form startup timer (intro, start window, island build)](app-startup-sequencer.md) | sequence | 2 | 25 | 32 | source | THintergrund.Timer1Timer is a case over Timer1.Tag that walks the program from the company logo movie through the title music, splash bitmap and start window, then (after the start window sets tag 1000) through the title movie, map generation, resource loading and the hand-over to the main screen. Each step stores the next tag and a delay in Timer1.Interval. |
| [Ending window: outcome movie, summary and quit movie](app-ending-window.md) | fsm | 2 | 8 | 12 | source | TSchlussform plays either the game outcome movie (win movie per scenario, or ABPleite.avi on bankruptcy) followed by the score summary, or the farewell movie ABEnde.avi when the player quits. FilmPlaying and MovieExitMode decide what FinishEndingMovie does when the movie ends or is skipped: show the summary (mode 0) or shut the program down (mode 1). The summary buttons resume play, show high scores, return to the start menu or quit. |
| [Exit confirmation menu (TEndeform)](app-end-menu.md) | fsm | 2 | 7 | 13 | source | The exit menu pauses the island and offers two cancel buttons (regions 1 and 5), a quit button (region 7) and a title bar (region 2) for dragging. MAP.EndMenuResources.PressedControlId remembers which region the left button went down on; the action fires only if the button is released over the same region. Quitting saves Last.map and plays the quit movie; QuitInProgress blocks Space and Escape meanwhile. |
| [Holiday Island](holiday-island.md) | dispatcher | 0 | 9 | 16 | source | Explore how Holiday Island starts a session, draws and simulates the resort, handles construction and finances, and saves the result. Choose a topic, then open its linked diagram. |
| [Holiday Island application flow](app-overview.md) | lifecycle | 1 | 11 | 15 | source | Top-level path of a Holiday Island session: the program block creates the forms, the background form's startup timer plays the intro and opens the start window, the island is generated or loaded, and the main screen runs until the player quits through the exit menu or the game reaches an outcome. Each state links to the machine that details it. |
| [HOLIDAY.DPR program block: single instance, form creation, Run](app-program-entry.md) | lifecycle | 2 | 6 | 6 | source | The program block refuses a second running copy, sets the application title, creates the eighteen auto-created forms (background form first, then installation path validation, then the game windows) and enters Application.Run. Retail Win16 builds detect a second copy through GetModuleUsage; the experimental Win32 build uses a named mutex and restores the error mode in a finally block. |
| [Island build progress window (TWasNunForm)](app-progress-window.md) | lifecycle | 3 | 3 | 4 | source | The 'what now' window shown while the island is generated and loaded. ShowProgressWindow allocates a four-line message table from WasNun.txt, loads WasNun.bmp and the percent bar bitmaps and shows the form. Messages and percent updates redraw it; UpdateProgressPercent pumps the message queue with the background timer tag zeroed. HideProgressWindow hides it and frees the message table; the startup timer then frees the form. |
| [Main screen mode button bar](app-mode-button-bar.md) | fsm | 2 | 3 | 11 | source | The 23 buttons along the main screen (file menu, pause, options, news monitor, finance, overview map, the build and terrain tools 6 to 20, sabotage 21 and the default pointer 22) keep a pressed flag in MAP.ModeButtonStates. ToggleSelectedModeButton opens the window or tool behind a released button and closes it for a pressed one. Tool buttons share MAP.ActiveMapToolMode; leaving a tool falls back to the build menu tool or to pointer mode 22. |
| [Movie skip key routing through the dummy form](app-movie-key-routing.md) | dispatcher | 3 | 3 | 5 | source | While a full-screen movie plays, keyboard focus sits on the invisible TDummyForm. Its FormKeyDown forwards every key to the ending form when that form is visible, otherwise to the background form, whose handler skips the logo or title movie when the startup timer is at tag 410 or 1113. |
| [Pause window](app-pause-window.md) | lifecycle | 3 | 3 | 4 | source | Mode button 1 creates a TPauseform, stops the island animation timer, disables the other windows and shows Pause1.BMP centred on screen. Any key or a click on the picture closes it again, restores the windows, deactivates mode button 1 and resumes the animation. |
| [Start window: new island, scenario, load or quit](app-start-window.md) | fsm | 2 | 6 | 14 | source | TStartform is the island setup screen. Its bitmap buttons start a free game or a scenario, open the load dialog, run the map generator or quit. The scenario button toggles MAP.StartScenarioModeActive, which greys out the terrain sliders and swaps the backdrop; Start copies the player name and hands control back to the background startup timer at tag 1000. |
