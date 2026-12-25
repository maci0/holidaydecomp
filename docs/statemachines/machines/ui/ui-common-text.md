# Shared captions and context hint resources

Generated from [`data/ui/ui-common-text.json`](../../data/ui/ui-common-text.json). Do not edit.

[Atlas](../../README.md) / [ui](README.md) / [Holiday Island](../app/holiday-island.md) / [Interface interaction surfaces](ui-overview.md)

Shared text loading allocates caption and hint tables, parses Sonstige.txt and derives currency text from common caption row 5.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/ui-common-text) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/ui-common-text)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| lifecycle | 2 (Feature) | 4 | 3 |  |

![Shared captions and context hint resources](../../svg/ui/ui-common-text.svg)

```mermaid
stateDiagram-v2
    state "Uninitialized" as s0
    state "Loading" as s1
    state "Ready" as s2
    state "Released" as s3
    [*] --> s0
    s0 --> s1: initialize-text
    s1 --> s2
    s2 --> s3: release-text
    s3 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Uninitialized |  | initial | The common caption and context hint tables have yet to be allocated. |  |
| Loading |  | normal | Storage has been allocated and the shared text reader is called. |  |
| Ready |  | normal | The load call has returned and currency text is copied from caption row 5. |  |
| Released |  | final | The caption, currency and hint buffers have been freed. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Uninitialized | initialize-text |  | Loading | Allocate storage for common captions, currency text, the retained unused buffer and context hints. |  | `GetMem` `LoadCommonTextResources` | [`COMMONTX.PAS:82`](../../../../src/main/COMMONTX.PAS#L82) |
| 1 | Loading | automatic |  | Ready | After reading the factor and caption tables, copy currency text from the common caption row. |  | `LoadCommonTextResources` | [`COMMONTX.PAS:83`](../../../../src/main/COMMONTX.PAS#L83) |
| 2 | Ready | release-text |  | Released | Free common text allocations during resource teardown. |  | `FreeMem` | [`COMMONTX.PAS:90`](../../../../src/main/COMMONTX.PAS#L90) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `initialize-text` | Initialize text | Allocate storage for common captions, currency text, the retained unused buffer and context hints. |
| `release-text` | Release text | Free common text allocations during resource teardown. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `InitializeCommonTextResources` | Object Pascal source |  | [`COMMONTX.PAS`](../../../../src/main/COMMONTX.PAS) |
| `ReleaseCommonTextResources` | Object Pascal source |  | [`COMMONTX.PAS`](../../../../src/main/COMMONTX.PAS) |

## Notes

- Address annotations in this unit identify the English retail implementation. Source includes a non-English text directory branch.
- Loading uses disabled I/O checking and this code defines no missing-file recovery. The state hooks have empty bodies.
