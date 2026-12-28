# Credits window lifetime

Generated from [`data/ui/ui-credits.json`](../../data/ui/ui-credits.json). Do not edit.

[Atlas](../../README.md) / [ui](README.md) / [Holiday Island](../app/holiday-island.md) / [Interface interaction surfaces](ui-overview.md)

Credits is allocated on demand, disables Options while open and frees its bitmaps and form on normal closure.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/ui-credits) · [Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/ui-credits)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| lifecycle | 2 (Feature) | 5 | 4 |  |

![Credits window lifetime](../../svg/ui/ui-credits.svg)

```mermaid
stateDiagram-v2
    state "Unallocated" as s0
    state "Allocated" as s1
    state "Visible" as s2
    state "Closing" as s3
    state "Freed" as s4
    [*] --> s0
    s0 --> s1: credits-click
    s1 --> s2
    s2 --> s3: close-credits
    s3 --> s4
    s4 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Unallocated |  | initial | A credits form instance has yet to be created for this visit. |  |
| Allocated |  | normal | Options created a credits form and passed it to ShowCredits. |  |
| Visible |  | normal | The credits window is shown and the Options form is disabled. |  |
| Closing |  | normal | The close activation hides credits, restores Options input and frees bitmaps. |  |
| Freed |  | final | The close handler requests destruction of the credits form. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Unallocated | credits-click |  | Allocated | Allocate a new credits form from the Options button handler. |  | `TCreditform.Create` | [`OPTIONEN.PAS:251`](../../../../src/main/OPTIONEN.PAS#L251) |
| 1 | Allocated | automatic |  | Visible | Draw and center the credits panel, disable Options and show credits. |  | `TCreditform.Show` | [`CREDIT.PAS:87`](../../../../src/main/CREDIT.PAS#L87) |
| 2 | Visible | close-credits |  | Closing | The shared activation handler closes credits for either close button. |  | `CloseCredits` | [`CREDIT.PAS:46`](../../../../src/main/CREDIT.PAS#L46) |
| 3 | Closing | automatic |  | Freed | Set caFree so Delphi destroys the credits form. |  |  | [`CREDIT.PAS:129`](../../../../src/main/CREDIT.PAS#L129) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `credits-click` | Credits click | Allocate a new credits form from the Options button handler. |
| `close-credits` | Close credits | The shared activation handler closes credits for either close button. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `TOptionsCreditsButton.Activate` | Object Pascal source |  | [`OPTIONEN.PAS`](../../../../src/main/OPTIONEN.PAS) |
| `TCreditform.ShowCredits` | Object Pascal source |  | [`CREDIT.PAS`](../../../../src/main/CREDIT.PAS) |
| `TCreditCloseButton.Activate` | Object Pascal source |  | [`CREDIT.PAS`](../../../../src/main/CREDIT.PAS) |
| `TCreditform.FormClose` | Object Pascal source |  | [`CREDIT.PAS`](../../../../src/main/CREDIT.PAS) |

## Notes

- This graph represents one credits instance. Reopening allocates a fresh form. The 1997 builds (EXPANDED) load the background from the upgrade directory and HD conditionally scales the panel.
