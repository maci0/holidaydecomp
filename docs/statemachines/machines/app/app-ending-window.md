# Ending window: outcome movie, summary and quit movie

Generated from [`data/app/app-ending-window.json`](../../data/app/app-ending-window.json). Do not edit.

[Atlas](../../README.md) / [app](README.md) / [Holiday Island](holiday-island.md) / [Holiday Island application flow](app-overview.md)

TSchlussform plays either the game outcome movie (win movie per scenario, or ABPleite.avi on bankruptcy) followed by the score summary, or the farewell movie ABEnde.avi when the player quits. FilmPlaying and MovieExitMode decide what FinishEndingMovie does when the movie ends or is skipped: show the summary (mode 0) or shut the program down (mode 1). The summary buttons resume play, show high scores, return to the start menu or quit.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/app-ending-window) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/app-ending-window)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 2 (Feature) | 8 | 12 | `TEndingWindowView.MovieExitMode` |

![Ending window: outcome movie, summary and quit movie](../../svg/app/app-ending-window.svg)

```mermaid
stateDiagram-v2
    state "Hidden" as s0
    state "Outcome movie" as s1
    state "Score summary" as s2
    state "High score window" as s3
    state "Farewell movie" as s4
    state "Back on the island" as s5
    state "Back to start menu" as s6
    state "Program ended" as s7
    [*] --> s0
    s0 --> s1: game-over
    s0 --> s4: quit
    s1 --> s1: music-end
    s1 --> s2: movie-end [film_playing && exit_mode == 0]
    s1 --> s2: skip [film_playing && exit_mode == 0]
    s2 --> s2: music-end
    s2 --> s5: resume [won]
    s2 --> s3: scores
    s2 --> s6: start-menu
    s2 --> s4: quit-button
    s4 --> s7: movie-end [film_playing && exit_mode == 1]
    s4 --> s7: skip [film_playing && exit_mode == 1]
    s5 --> [*]
    s6 --> [*]
    s7 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Hidden |  | initial | The ending form exists but is not shown. |  |
| Outcome movie |  | normal | A win movie (ABrente, ABgeld, ABleute, ABking, ABluxus, ABsurfer, ABoeko, plus English-only scenario movies) or ABPleite.avi plays with its music; the island is paused and other windows disabled. |  |
| Score summary |  | normal | schluss.bmp with the result labels and buttons; label 8 appears only when a new high score was recorded. |  |
| High score window |  | normal | The high score window is open on top of the disabled ending window; its close path is in HIGHSCOR.PAS. |  |
| Farewell movie |  | normal | ABEnde.avi plays in a 442x330 window before the program ends. |  |
| Back on the island |  | final | The ending window closed, the main screen is in front and the animation timer runs again; music restarts if it was on. |  |
| Back to start menu |  | final | The ending window closed and DATEN.ReturnToStartMenu took over. |  |
| Program ended |  | final | Retail: the window closes, ReleaseGameSession frees the game and Halt(0) ends the process. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Hidden | game-over |  | Outcome movie | The outcome movie and its music start. | `exit_mode = 0`<br>`film_playing = 1`<br>`music_active = 1` | `SCHIRM.PauseMainAnimationTimer` `StopMusicPlayback` `MONITOR.CloseNewsMonitor` `DATEN.SaveAndDisableOtherWindows` `InitializeEndingWindow` | [`SCHLUSS.PAS:522`](../../../../src/main/SCHLUSS.PAS#L522) |
| 1 | Hidden | quit |  | Farewell movie | The player quit from the exit menu; the farewell movie plays. | `exit_mode = 1`<br>`film_playing = 1` | `SCHIRM.PauseMainAnimationTimer` `MONITOR.CloseNewsMonitor` `InitializeEndingWindow` `PlayQuitMovie` | [`SCHLUSS.PAS:512`](../../../../src/main/SCHLUSS.PAS#L512) |
| 2 | Outcome movie | music-end |  | Outcome movie | The outcome music ended and endeloop.mid loops in its place. |  |  | [`SCHLUSS.PAS:725`](../../../../src/main/SCHLUSS.PAS#L725) |
| 3 | Outcome movie | movie-end | `film_playing && exit_mode == 0` | Score summary | The outcome movie ended and the score summary appears. | `film_playing = 0` | `FinishEndingMovie` `ShowEndingSummary` | [`SCHLUSS.PAS:691`](../../../../src/main/SCHLUSS.PAS#L691) |
| 4 | Outcome movie | skip | `film_playing && exit_mode == 0` | Score summary | The player skipped the outcome movie. | `film_playing = 0` | `FinishEndingMovie` `ShowEndingSummary` | [`SCHLUSS.PAS:742`](../../../../src/main/SCHLUSS.PAS#L742) |
| 5 | Score summary | music-end |  | Score summary | Ending music keeps looping on the summary. |  |  | [`SCHLUSS.PAS:725`](../../../../src/main/SCHLUSS.PAS#L725) |
| 6 | Score summary | resume | `won` | Back on the island | After a win the player may keep building the island. | `music_active = 0` | `CloseEndingWindow` `SCHIRM.ResumeMainAnimationTimer` `StartMusicPlayback` | [`SCHLUSS.PAS:112`](../../../../src/main/SCHLUSS.PAS#L112) |
| 7 | Score summary | scores |  | High score window | The high score table opens. |  | `HIGHSCOR.ShowHighScoreWindow` | [`SCHLUSS.PAS:126`](../../../../src/main/SCHLUSS.PAS#L126) |
| 8 | Score summary | start-menu |  | Back to start menu | The player starts over from the start menu. | `music_active = 0` | `CloseEndingWindow` `DATEN.ReturnToStartMenu` | [`SCHLUSS.PAS:144`](../../../../src/main/SCHLUSS.PAS#L144) |
| 9 | Score summary | quit-button |  | Farewell movie | The quit or close button hides the summary and plays the farewell movie. | `exit_mode = 1`<br>`film_playing = 1` | `PlayQuitMovie` | [`SCHLUSS.PAS:135`](../../../../src/main/SCHLUSS.PAS#L135) |
| 10 | Farewell movie | movie-end | `film_playing && exit_mode == 1` | Program ended | The farewell movie ended; retail closes everything and halts. | `film_playing = 0`<br>`music_active = 0` | `FinishEndingMovie` `CloseEndingWindow` `ReleaseGameSession` `Halt` | [`SCHLUSS.PAS:706`](../../../../src/main/SCHLUSS.PAS#L706) |
| 11 | Farewell movie | skip | `film_playing && exit_mode == 1` | Program ended | Skipping the farewell movie also ends the program. | `film_playing = 0`<br>`music_active = 0` | `FinishEndingMovie` `Halt` | [`SCHLUSS.PAS:750`](../../../../src/main/SCHLUSS.PAS#L750) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `game-over` | Game outcome reached | Game rules outside this slice call ShowGameOutcomeMovie when the player wins or goes bankrupt. |
| `quit` | Quit from exit menu | The exit menu saved Last.map and calls ShowQuitMovie. |
| `movie-end` | Movie at last frame | Timer1Timer finds Filmplayer.Position equal to Length while film_playing. |
| `skip` | Key or click | Any key (directly or routed by TDummyForm.FormKeyDown) or a click on the film panel ends the movie early. |
| `music-end` | Ending music finished | Timer1Timer finds the MIDI at its end; it switches to endeloop.mid and plays again. |
| `resume` | Resume button | Summary button 1, enabled only after a win: keep playing the island. |
| `scores` | High score button | Opens the high score window and disables the ending window. |
| `start-menu` | Start menu button | Closes the ending window and returns to the start menu through DATEN.ReturnToStartMenu. |
| `quit-button` | Quit or close button | Summary quit or close button: hides the summary and plays the farewell movie. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `film_playing` | internal | bool | 0 |  | TEndingWindowView.FilmPlaying: 1 while an ending movie runs; FinishEndingMovie acts only when it is set, so a second key press is ignored. |
| `exit_mode` | internal | int | 0 | 0 = outcome movie, then summary, 1 = quit movie, then program exit | TEndingWindowView.MovieExitMode chosen when the movie starts. |
| `won` | input | bool | 1 |  | DATEN.OwnerColorState.EndingAndFinanceFlags[1] <> 0 and ScenarioStateFlags.CheatUsed = 0: the island goal was reached rather than bankruptcy. Picks gewonn.mid and the win movie, and enables the resume button on the summary. |
| `music_active` | internal | bool | 0 |  | TEndingWindowView.MusicActive: the ending MIDI (gewonn.mid or pleite.mid, then endeloop.mid) is open and looping. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TSchlussform.ShowGameOutcomeMovie` | Object Pascal source |  | [`SCHLUSS.PAS`](../../../../src/main/SCHLUSS.PAS) |
| `TSchlussform.ShowQuitMovie` | Object Pascal source |  | [`SCHLUSS.PAS`](../../../../src/main/SCHLUSS.PAS) |
| `TSchlussform.PlayQuitMovie` | Object Pascal source |  | [`SCHLUSS.PAS`](../../../../src/main/SCHLUSS.PAS) |
| `TSchlussform.FinishEndingMovie` | Object Pascal source |  | [`SCHLUSS.PAS`](../../../../src/main/SCHLUSS.PAS) |
| `TSchlussform.ShowEndingSummary` | Object Pascal source |  | [`SCHLUSS.PAS`](../../../../src/main/SCHLUSS.PAS) |
| `TSchlussform.CloseEndingWindow` | Object Pascal source |  | [`SCHLUSS.PAS`](../../../../src/main/SCHLUSS.PAS) |
| `TSchlussform.Timer1Timer` | Object Pascal source |  | [`SCHLUSS.PAS`](../../../../src/main/SCHLUSS.PAS) |
| `TSchlussform.FormKeyDown` | Object Pascal source |  | [`SCHLUSS.PAS`](../../../../src/main/SCHLUSS.PAS) |
| `TSchlussform.Panel1Click` | Object Pascal source |  | [`SCHLUSS.PAS`](../../../../src/main/SCHLUSS.PAS) |
| `TEndingResumeButton.Activate` | Object Pascal source |  | [`SCHLUSS.PAS`](../../../../src/main/SCHLUSS.PAS) |
| `TEndingScoresButton.Activate` | Object Pascal source |  | [`SCHLUSS.PAS`](../../../../src/main/SCHLUSS.PAS) |
| `TEndingQuitButton.Activate` | Object Pascal source |  | [`SCHLUSS.PAS`](../../../../src/main/SCHLUSS.PAS) |
| `TEndingStartMenuButton.Activate` | Object Pascal source |  | [`SCHLUSS.PAS`](../../../../src/main/SCHLUSS.PAS) |
| `TEndingCloseButton.Activate` | Object Pascal source |  | [`SCHLUSS.PAS`](../../../../src/main/SCHLUSS.PAS) |

## Notes

- Retail: the outcome movie for scenarios 8 to 13 (ABFries, ABCamper, ABBBonly, ABPRWund, ABHurry, ABChalle) exists only in the 1997 builds (SCHLUSS.PAS:561-566). Retail PlayQuitMovie sets FilmPlaying := 1 without checking MCI errors (SCHLUSS.PAS:489-491).
- Experimental: WIN32 PlayQuitMovie checks Open and Play and calls FinishQuit (Application.Terminate) at once if the movie fails; FinishEndingMovie mode 1 calls FinishQuit instead of Halt(0) (SCHLUSS.PAS:697). WIN32 uses AVIPlaybackFinished in Timer1Timer.
- High score window closing is handled in HIGHSCOR.PAS, outside this slice, so high-scores has no modelled exit.
- SCHLUSS.PAS also holds the region, child and placement linked lists (CreateRegion, MergeRegions, AddPlacementNode and their save/load). Those are data structures with no state variable and are not part of this machine.
