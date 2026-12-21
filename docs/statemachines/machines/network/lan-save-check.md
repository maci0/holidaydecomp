# LAN save envelope

Generated from [`data/network/lan-save-check.json`](../../data/network/lan-save-check.json). Do not edit.

[Atlas](../../README.md) / [network](README.md) / [Holiday Island](../app/holiday-island.md) / [LAN multiplayer](network-overview.md) (HD / network mod only)

CheckLanSave tests the file size, LAN tag, saved turn and checksum before the caller decodes the game body.

**HD / network mod only.**

[HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/lan-save-check)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| sequence | 2 (Feature) | 7 | 9 |  |

![LAN save envelope](../../svg/network/lan-save-check.svg)

```mermaid
stateDiagram-v2
    state "Ready" as s0
    state "Size" as s1
    state "Tag" as s2
    state "Turn" as s3
    state "Checksum" as s4
    state "Accepted" as s5
    state "Rejected" as s6
    [*] --> s0
    s0 --> s1: check
    s1 --> s6: [Size ≤ 12 || Size ＞ 67108864]
    s1 --> s2: [Size ＞ 12 && Size ≤ 67108864]
    s2 --> s6: [!TagMatches]
    s2 --> s3: [TagMatches]
    s3 --> s6: [Company ＜ 1 || Company ＞ 2 || Outcome ＞ 3]
    s3 --> s4: [Company ≥ 1 && Company ≤ 2 && Outcome ≤ 3]
    s4 --> s5: [ChecksumMatches]
    s4 --> s6: [!ChecksumMatches]
    s5 --> [*]
    s6 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Ready |  | initial | The caller has opened a prospective LAN save. |  |
| Size |  | choice | The save length must leave room for a body and fixed envelope. |  |
| Tag |  | choice | The LAN marker must match the supported save format. |  |
| Turn |  | choice | The two turn bytes must describe a legal company and outcome. |  |
| Checksum |  | choice | The file integrity check covers the preceding save bytes. |  |
| Accepted |  | final | The save envelope passed and the file cursor is at zero. |  |
| Rejected |  | final | At least one envelope check failed. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ready | check |  | Size | Read the file size before inspecting the envelope. |  | `FileSize` | [`LANSTATE.PAS:74`](../../../../src/main/LANSTATE.PAS#L74) |
| 1 | Size | automatic | `Size <= 12 \|\| Size > 67108864` | Rejected | Reject files without a body or larger than 64 MiB. | returns `False` |  | [`LANSTATE.PAS:75`](../../../../src/main/LANSTATE.PAS#L75) |
| 2 | Size | automatic | `Size > 12 && Size <= 67108864` | Tag | Read the six-byte LAN save tag. |  | `BlockRead` | [`LANSTATE.PAS:77`](../../../../src/main/LANSTATE.PAS#L77) |
| 3 | Tag | automatic | `!TagMatches` | Rejected | Reject a file with a different save tag. | returns `False` |  | [`LANSTATE.PAS:78`](../../../../src/main/LANSTATE.PAS#L78) |
| 4 | Tag | automatic | `TagMatches` | Turn | Seek to and read the turn and stored checksum. |  | `Seek` `BlockRead` | [`LANSTATE.PAS:79`](../../../../src/main/LANSTATE.PAS#L79) |
| 5 | Turn | automatic | `Company < 1 \|\| Company > 2 \|\| Outcome > 3` | Rejected | Reject impossible turn company or outcome values. | returns `False` |  | [`LANSTATE.PAS:82`](../../../../src/main/LANSTATE.PAS#L82) |
| 6 | Turn | automatic | `Company >= 1 && Company <= 2 && Outcome <= 3` | Checksum | Compute the checksum of the tag, body and turn and rewind the file. |  | `SaveChecksum` `Seek` | [`LANSTATE.PAS:83`](../../../../src/main/LANSTATE.PAS#L83) |
| 7 | Checksum | automatic | `ChecksumMatches` | Accepted | Accept the envelope when the checksums agree. | returns `True` |  | [`LANSTATE.PAS:85`](../../../../src/main/LANSTATE.PAS#L85) |
| 8 | Checksum | automatic | `!ChecksumMatches` | Rejected | Reject the envelope when the checksum differs. | returns `False` |  | [`LANSTATE.PAS:85`](../../../../src/main/LANSTATE.PAS#L85) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `check` | Check | The caller asks CheckLanSave to validate the open file. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `Size` | input | int | 13 |  | Save file length in bytes including the checksum. |
| `TagMatches` | input | bool | 1 |  | Whether the first six bytes match the HILAN1 tag. |
| `Company` | input | int | 1 |  | Company number from the packed turn footer. |
| `Outcome` | input | int | 0 |  | Outcome code from the packed turn footer. |
| `ChecksumMatches` | input | bool | 1 |  | Whether the stored checksum matches the preceding bytes. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `CheckLanSave` | Object Pascal source |  | [`LANSTATE.PAS`](../../../../src/main/LANSTATE.PAS) |
| `SaveChecksum` | Object Pascal source |  | [`LANSTATE.PAS`](../../../../src/main/LANSTATE.PAS) |
| `FinishLanSave` | Object Pascal source |  | [`LANSTATE.PAS`](../../../../src/main/LANSTATE.PAS) |
| `IsLanSave` | Object Pascal source |  | [`MONITOR.PAS`](../../../../src/main/MONITOR.PAS) |
| `LoadSavedGame` | Object Pascal source |  | [`MONITOR.PAS`](../../../../src/main/MONITOR.PAS) |

## Notes

- Experimental atlas of the multiplayer source.
- This model assumes a file opened with one-byte records and represents tag comparison and checksum equality as inputs. Decode and I/O exceptions are outside the model.
