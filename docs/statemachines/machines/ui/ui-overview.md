# Interface interaction surfaces

Generated from [`data/ui/ui-overview.json`](../../data/ui/ui-overview.json). Do not edit.

[Atlas](../../README.md) / [ui](README.md) / [Holiday Island](../app/holiday-island.md)

Map controls, Options and startup expose independent interface panels. Each link opens the corresponding local protocol or lifecycle.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/ui-overview) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/ui-overview)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| dispatcher | 1 (Slice overview) | 15 | 14 |  |

![Interface interaction surfaces](../../svg/ui/ui-overview.svg)

```mermaid
stateDiagram-v2
    direction LR
    state "Main map" as s0
    state "Build menu" as s1
    state "MIDI playlist" as s2
    state "Bitmap button" as s3
    state "Info box" as s4
    state "Building overview" as s5
    state "Options" as s6
    state "High scores" as s7
    state "Credits" as s8
    state "Context hints" as s9
    state "Compass" as s10
    state "Vertical scrollbar" as s11
    state "Common text" as s12
    state "Main shortcuts" as s13
    state "Main animation timer" as s14
    [*] --> s0
    s0 --> s1: visit-build-menu
    s6 --> s2: visit-midi-playlist
    s8 --> s3: visit-bitmap-button
    s0 --> s4: visit-info-box
    s4 --> s5: visit-building-overview
    s0 --> s6: visit-options
    s6 --> s7: visit-high-scores
    s6 --> s8: visit-credits
    s0 --> s9: visit-context-hints
    s0 --> s10: visit-compass
    s0 --> s11: visit-vertical-scrollbar
    s0 --> s12: visit-common-text
    s0 --> s13: visit-main-shortcuts
    s0 --> s14: visit-main-animation-timer
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Main map |  | initial | The main screen routes mouse input and owns map-facing interface controls. |  |
| Build menu |  | normal | The build palette chooses a per-tool layout, holds a pressed control until release, and can collapse with or without keeping the selected tool. | [Build menu](ui-build-menu.md) |
| MIDI playlist |  | normal | Music uses a saved position sample to detect a stalled track, then walks a circular seven-track playlist. | [German retail MIDI playlist](ui-midi-playlist.md) |
| Bitmap button |  | normal | A bitmap button latches on an enabled hit; the next mouse-up redraws it released and activates only if the release hits its bounds. | [Bitmap button press and activation](ui-bitmap-button.md) |
| Info box |  | normal | The information tool supports a momentary display on single click and a latched display on double click. | [Map tile information box](ui-info-box.md) |
| Building overview |  | normal | The building overview can locate, repair and reprice the selected row. Access to the selection is bounded by the last populated row. | [Building overview menu](ui-building-overview.md) |
| Options |  | normal | Options pauses main animation, takes control of input and can temporarily hand input to either scores or credits. | [Options window and modal children](ui-options.md) |
| High scores |  | normal | High scores opens with a caller-dependent return path, supports category changes and clears ten saved rows of the displayed category. | [High-score display and categories](ui-high-scores.md) |
| Credits |  | normal | Credits is allocated on demand, disables Options while open and frees its bitmaps and form on normal closure. | [Credits window lifetime](ui-credits.md) |
| Context hints |  | normal | The hint is a height-collapsed form that redraws and repositions when the type changes or the hint is re-expanded. | [Context hint display](ui-context-hints.md) |
| Compass |  | normal | The compass expands from the main window, marks the current map facing and offers four mutually exclusive orientation buttons. | [Compass panel and map facing](ui-compass.md) |
| Vertical scrollbar |  | normal | A vertical scrollbar press either starts an arrow or page repeat or grabs the thumb. Mouse-up clears the drag and repeat flags. | [Main map vertical scrollbar](ui-vertical-scrollbar.md) |
| Common text |  | normal | Shared text loading allocates caption and hint tables, parses Sonstige.txt and derives currency text from common caption row 5. | [Shared captions and context hint resources](ui-common-text.md) |
| Main shortcuts |  | normal | Exact modifier combinations select mode buttons, pan or rotate the map, request exit or apply a hidden balance shortcut. | [Main window keyboard shortcuts](ui-main-shortcuts.md) |
| Main animation timer |  | normal | The timer services UI status, simulation counters, scheduled node events, scrolling and actor rendering in source order. | [Main animation timer tick](ui-main-animation-timer.md) |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Main map | visit-build-menu |  | Build menu | Show the build palette for the active tool. |  |  | [`BAUMENU.PAS:1182`](../../../../src/main/BAUMENU.PAS#L1182) |
| 1 | Options | visit-midi-playlist |  | MIDI playlist | Dispatch the music toggle to the playlist player. |  |  | [`OPTIONEN.PAS:261`](../../../../src/main/OPTIONEN.PAS#L261) |
| 2 | Credits | visit-bitmap-button |  | Bitmap button | Delegate a click to the common bitmap button protocol. |  |  | [`CREDIT.PAS:110`](../../../../src/main/CREDIT.PAS#L110) |
| 3 | Main map | visit-info-box |  | Info box | Open tile information at the map cursor. |  |  | [`SCHIRM.PAS:892`](../../../../src/main/SCHIRM.PAS#L892) |
| 4 | Info box | visit-building-overview |  | Building overview | Open the overview from information-box action 8. |  |  | [`INFOBOXU.PAS:1116`](../../../../src/main/INFOBOXU.PAS#L1116) |
| 5 | Main map | visit-options |  | Options | Open Options and acquire control of other windows. |  |  | [`OPTIONEN.PAS:577`](../../../../src/main/OPTIONEN.PAS#L577) |
| 6 | Options | visit-high-scores |  | High scores | Open high scores from Options. |  |  | [`OPTIONEN.PAS:242`](../../../../src/main/OPTIONEN.PAS#L242) |
| 7 | Options | visit-credits |  | Credits | Create the credits panel from Options. |  |  | [`OPTIONEN.PAS:254`](../../../../src/main/OPTIONEN.PAS#L254) |
| 8 | Main map | visit-context-hints |  | Context hints | Request a caption from the context hint form. |  |  | [`HELP.PAS:70`](../../../../src/main/HELP.PAS#L70) |
| 9 | Main map | visit-compass |  | Compass | Expand the compass using the selected main toggle. |  |  | [`SCHIRM.PAS:164`](../../../../src/main/SCHIRM.PAS#L164) |
| 10 | Main map | visit-vertical-scrollbar |  | Vertical scrollbar | Dispatch a left press to the vertical map scrollbar. |  |  | [`SCHIRM.PAS:562`](../../../../src/main/SCHIRM.PAS#L562) |
| 11 | Main map | visit-common-text |  | Common text | Load the shared caption and hint resources. |  |  | [`COMMONTX.PAS:76`](../../../../src/main/COMMONTX.PAS#L76) |
| 12 | Main map | visit-main-shortcuts |  | Main shortcuts | Dispatch shortcuts by the main window modifier state. |  |  | [`SCHIRM.PAS:1671`](../../../../src/main/SCHIRM.PAS#L1671) |
| 13 | Main map | visit-main-animation-timer |  | Main animation timer | Run a main animation timer callback. |  |  | [`SCHIRM.PAS:1207`](../../../../src/main/SCHIRM.PAS#L1207) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `visit-build-menu` | Visit build menu | Show the build palette for the active tool. |
| `visit-midi-playlist` | Visit midi playlist | Dispatch the music toggle to the playlist player. |
| `visit-bitmap-button` | Visit bitmap button | Delegate a click to the common bitmap button protocol. |
| `visit-info-box` | Visit info box | Open tile information at the map cursor. |
| `visit-building-overview` | Visit building overview | Open the overview from information-box action 8. |
| `visit-options` | Visit options | Open Options and acquire control of other windows. |
| `visit-high-scores` | Visit high scores | Open high scores from Options. |
| `visit-credits` | Visit credits | Create the credits panel from Options. |
| `visit-context-hints` | Visit context hints | Request a caption from the context hint form. |
| `visit-compass` | Visit compass | Expand the compass using the selected main toggle. |
| `visit-vertical-scrollbar` | Visit vertical scrollbar | Dispatch a left press to the vertical map scrollbar. |
| `visit-common-text` | Visit common text | Load the shared caption and hint resources. |
| `visit-main-shortcuts` | Visit main shortcuts | Dispatch shortcuts by the main window modifier state. |
| `visit-main-animation-timer` | Visit main animation timer | Run a main animation timer callback. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TBaumenue.ShowBuildMenuForActiveTool` | Object Pascal source |  | [`BAUMENU.PAS`](../../../../src/main/BAUMENU.PAS) |
| `TOptionsMusicEnabledToggle.Activate` | Object Pascal source |  | [`OPTIONEN.PAS`](../../../../src/main/OPTIONEN.PAS) |
| `TCreditform.BildMouseDown` | Object Pascal source |  | [`CREDIT.PAS`](../../../../src/main/CREDIT.PAS) |
| `THauptschirm.HauptbildMouseDown` | Object Pascal source |  | [`SCHIRM.PAS`](../../../../src/main/SCHIRM.PAS) |
| `TInfobox2.DispatchInfoBoxAction` | Object Pascal source |  | [`INFOBOXU.PAS`](../../../../src/main/INFOBOXU.PAS) |
| `TOptionenform.ShowOptionsWindow` | Object Pascal source |  | [`OPTIONEN.PAS`](../../../../src/main/OPTIONEN.PAS) |
| `TOptionsScoresButton.Activate` | Object Pascal source |  | [`OPTIONEN.PAS`](../../../../src/main/OPTIONEN.PAS) |
| `TOptionsCreditsButton.Activate` | Object Pascal source |  | [`OPTIONEN.PAS`](../../../../src/main/OPTIONEN.PAS) |
| `THelpform.ShowContextHint` | Object Pascal source |  | [`HELP.PAS`](../../../../src/main/HELP.PAS) |
| `TMainCompassToggle.Activate` | Object Pascal source |  | [`SCHIRM.PAS`](../../../../src/main/SCHIRM.PAS) |
| `THauptschirm.NSScrollBildMouseDown` | Object Pascal source |  | [`SCHIRM.PAS`](../../../../src/main/SCHIRM.PAS) |
| `InitializeCommonTextResources` | Object Pascal source |  | [`COMMONTX.PAS`](../../../../src/main/COMMONTX.PAS) |
| `THauptschirm.FormKeyDown` | Object Pascal source |  | [`SCHIRM.PAS`](../../../../src/main/SCHIRM.PAS) |
| `THauptschirm.AnimationsTimerTimer` | Object Pascal source |  | [`SCHIRM.PAS`](../../../../src/main/SCHIRM.PAS) |

## Sub-machines

- [Bitmap button press and activation](ui-bitmap-button.md) · A bitmap button latches on an enabled hit; the next mouse-up redraws it released and activates only if the release hits its bounds.
- [Build menu](ui-build-menu.md) · The build palette chooses a per-tool layout, holds a pressed control until release, and can collapse with or without keeping the selected tool.
- [Building overview menu](ui-building-overview.md) · The building overview can locate, repair and reprice the selected row. Access to the selection is bounded by the last populated row.
- [Compass panel and map facing](ui-compass.md) · The compass expands from the main window, marks the current map facing and offers four mutually exclusive orientation buttons.
- [Context hint display](ui-context-hints.md) · The hint is a height-collapsed form that redraws and repositions when the type changes or the hint is re-expanded.
- [Credits window lifetime](ui-credits.md) · Credits is allocated on demand, disables Options while open and frees its bitmaps and form on normal closure.
- [German retail MIDI playlist](ui-midi-playlist.md) · Music uses a saved position sample to detect a stalled track, then walks a circular seven-track playlist.
- [High-score display and categories](ui-high-scores.md) · High scores opens with a caller-dependent return path, supports category changes and clears ten saved rows of the displayed category.
- [Main animation timer tick](ui-main-animation-timer.md) · The timer services UI status, simulation counters, scheduled node events, scrolling and actor rendering in source order.
- [Main map vertical scrollbar](ui-vertical-scrollbar.md) · A vertical scrollbar press either starts an arrow or page repeat or grabs the thumb. Mouse-up clears the drag and repeat flags.
- [Main window keyboard shortcuts](ui-main-shortcuts.md) · Exact modifier combinations select mode buttons, pan or rotate the map, request exit or apply a hidden balance shortcut.
- [Map tile information box](ui-info-box.md) · The information tool supports a momentary display on single click and a latched display on double click.
- [Options window and modal children](ui-options.md) · Options pauses main animation, takes control of input and can temporarily hand input to either scores or credits.
- [Shared captions and context hint resources](ui-common-text.md) · Shared text loading allocates caption and hint tables, parses Sonstige.txt and derives currency text from common caption row 5.

## Notes

- This graph is a navigation index. Returning to the main map in a local panel depends on the child lifecycle. MIDI, bitmap controls and shared text are callable subsystems exposed as source dispatch points.
- Retail English branches use ENGLISH. MULTIPLAYER and HD paths are conditional experimental functionality.
