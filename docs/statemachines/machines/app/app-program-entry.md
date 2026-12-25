# HOLIDAY.DPR program block: single instance, form creation, Run

Generated from [`data/app/app-program-entry.json`](../../data/app/app-program-entry.json). Do not edit.

[Atlas](../../README.md) / [app](README.md) / [Holiday Island](holiday-island.md) / [Holiday Island application flow](app-overview.md)

The program block refuses a second running copy, sets the application title, creates the eighteen auto-created forms (background form first, then installation path validation, then the game windows) and enters Application.Run. Retail Win16 builds detect a second copy through GetModuleUsage; the experimental Win32 build uses a named mutex and restores the error mode in a finally block.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/app-program-entry) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/app-program-entry)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| lifecycle | 2 (Feature) | 6 | 6 |  |

![HOLIDAY.DPR program block: single instance, form creation, Run](../../svg/app/app-program-entry.svg)

```mermaid
stateDiagram-v2
    state "Executable loaded" as s0
    state "Single instance check" as s1
    state "Second copy refused" as s2
    state "Creating forms" as s3
    state "Application.Run" as s4
    state "Shutdown" as s5
    [*] --> s0
    s0 --> s1: launch
    s1 --> s2: [other_copy && !win32]
    s1 --> s2: [other_copy && win32]
    s1 --> s3: [!other_copy]
    s3 --> s4
    s4 --> s5: quit
    s2 --> [*]
    s5 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Executable loaded |  | initial | No windows exist yet. |  |
| Single instance check |  | choice | The program checks whether another Holiday Island process is already running. |  |
| Second copy refused |  | final | Retail skips the whole program block; Win32 closes the mutex handle and calls Halt. No window appears. |  |
| Creating forms |  | normal | Title is set, the background form is created, installation paths are loaded and validated, then the other seventeen windows are created hidden. |  |
| Application.Run |  | normal | The VCL message loop runs; the background form's FormShow arms the startup timer (see app-startup-sequencer). |  |
| Shutdown |  | final | Run returned; English and Win32 builds restore the saved error mode, Win32 also stops a LAN game and closes the mutex. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Executable loaded | launch |  | Single instance check | Retail looks up its own module by DATEN.GameModuleNameChars. |  | `GetModuleHandle` `GetModuleUsage` | [`HOLIDAY.DPR:72`](../../../../src/main/HOLIDAY.DPR#L72) |
| 1 | Single instance check | automatic | `other_copy && !win32` | Second copy refused | Retail: the usage count is above one, so the begin block is skipped and the program exits. |  |  | [`HOLIDAY.DPR:73`](../../../../src/main/HOLIDAY.DPR#L73) |
| 2 | Single instance check | automatic | `other_copy && win32` | Second copy refused | Experimental Win32: the 'Holiday Island' mutex already exists, so the new copy halts. |  | `CreateMutex` `CloseHandle` `Halt` | [`HOLIDAY.DPR:61`](../../../../src/main/HOLIDAY.DPR#L61) |
| 3 | Single instance check | automatic | `!other_copy` | Creating forms | First copy: title 'Holiday Island' is set and the background form is created before installation paths are checked. | `forms_created = 1` | `Application.CreateForm(THintergrund)` `STATEIO.LoadAndValidateInstallationPaths` | [`HOLIDAY.DPR:89`](../../../../src/main/HOLIDAY.DPR#L89) |
| 4 | Creating forms | automatic |  | Application.Run | Auction, build menu, file menu, dummy, end menu, finance, help, high score, info box, compass, load, monitor, sabotage, main screen, ending, menu and overview map forms are created, then the message loop starts. | `forms_created = 18` | `Application.CreateForm` `Application.Run` | [`HOLIDAY.DPR:120`](../../../../src/main/HOLIDAY.DPR#L120) |
| 5 | Application.Run | quit |  | Shutdown | The message loop ended and the saved error mode is restored. |  | `SetErrorMode` | [`HOLIDAY.DPR:130`](../../../../src/main/HOLIDAY.DPR#L130) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `launch` | Program started | Windows loads holiday.exe and the program block begins. |
| `quit` | Application.Run returns | The message loop ends after Application.Terminate (start window Exit or Alt+F4) or after the main form closes. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `win32` | input | bool | 0 |  | 1 for the experimental HD_WIN32 build (named mutex), 0 for the retail Win16 German or English build (module usage count). |
| `other_copy` | input | bool | 0 |  | 1 when Holiday Island is already running: GetModuleUsage > 1 in retail, or the mutex already exists (or could not be created) in Win32. |
| `forms_created` | output | int | 0 | 0..18 | Number of Application.CreateForm calls completed; the background form THintergrund is the first and becomes the main form. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `HOLIDAY` | Object Pascal source |  | [`HOLIDAY.DPR`](../../../../src/main/HOLIDAY.DPR) |

## Notes

- Retail: German builds use the second uses list (HOLIDAY.DPR:14) and do not call SetErrorMode; English retail saves SetErrorMode($8001) at HOLIDAY.DPR:70 and restores it at HOLIDAY.DPR:130.
- Experimental: HD_WIN32 names the mutex 'Holiday Island', with a ' Plus' suffix in the Plus edition, or 'Holiday Island Plus LAN Guest' for a LAN guest (HOLIDAY.DPR:56-59). BILINGUAL copies Application.Title into every form caption (HOLIDAY.DPR:112). MULTIPLAYER calls LANGAME.StopLanGame in the finally block.
- The program ending through SCHLUSS (Halt(0) after the quit movie) does not return through Application.Run in retail; see app-ending-window.
