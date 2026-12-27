# LAN save envelope

Generated from [`data/network/lan-save-check.json`](../../data/network/lan-save-check.json). Do not edit.

[Atlas](../../README.md) / [network](README.md) / [Holiday Island](../app/holiday-island.md) / [LAN multiplayer](network-overview.md) (Plus only)

CheckLanSave tests the file size, LAN tag, saved turn and checksum before the caller decodes the game body.

**Plus only.**

[Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/lan-save-check)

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
    s3 --> s6: [Mode ＜ 1 || Mode ＞ 3 || Outcome ＞ 3]
    s3 --> s4: [Mode ≥ 1 && Mode ≤ 3 && Outcome ≤ 3]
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
| Turn |  | choice | The two turn bytes must describe a legal mode and outcome. |  |
| Checksum |  | choice | The file integrity check covers the preceding save bytes. |  |
| Accepted |  | final | The save envelope passed and the file cursor is at zero. |  |
| Rejected |  | final | At least one envelope check failed. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ready | check |  | Size | Read the file size before inspecting the envelope. |  | `FileSize` | [`LANSTATE.PAS:92`](../../../../src/plus/lan/LANSTATE.PAS#L92) |
| 1 | Size | automatic | `Size <= 12 \|\| Size > 67108864` | Rejected | Reject files without a body or larger than 64 MiB. | returns `False` |  | [`LANSTATE.PAS:93`](../../../../src/plus/lan/LANSTATE.PAS#L93) |
| 2 | Size | automatic | `Size > 12 && Size <= 67108864` | Tag | Read the six-byte LAN save tag. |  | `BlockRead` | [`LANSTATE.PAS:95`](../../../../src/plus/lan/LANSTATE.PAS#L95) |
| 3 | Tag | automatic | `!TagMatches` | Rejected | Reject a file with a different save tag. | returns `False` |  | [`LANSTATE.PAS:96`](../../../../src/plus/lan/LANSTATE.PAS#L96) |
| 4 | Tag | automatic | `TagMatches` | Turn | Seek to and read the turn and stored checksum. |  | `Seek` `BlockRead` | [`LANSTATE.PAS:97`](../../../../src/plus/lan/LANSTATE.PAS#L97) |
| 5 | Turn | automatic | `Mode < 1 \|\| Mode > 3 \|\| Outcome > 3` | Rejected | Reject impossible mode or outcome values. | returns `False` |  | [`LANSTATE.PAS:100`](../../../../src/plus/lan/LANSTATE.PAS#L100) |
| 6 | Turn | automatic | `Mode >= 1 && Mode <= 3 && Outcome <= 3` | Checksum | Compute the checksum of the tag, body and turn and rewind the file. |  | `SaveChecksum` `Seek` | [`LANSTATE.PAS:101`](../../../../src/plus/lan/LANSTATE.PAS#L101) |
| 7 | Checksum | automatic | `ChecksumMatches` | Accepted | Accept the envelope when the checksums agree. | returns `True` |  | [`LANSTATE.PAS:103`](../../../../src/plus/lan/LANSTATE.PAS#L103) |
| 8 | Checksum | automatic | `!ChecksumMatches` | Rejected | Reject the envelope when the checksum differs. | returns `False` |  | [`LANSTATE.PAS:103`](../../../../src/plus/lan/LANSTATE.PAS#L103) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `check` | Check | The caller asks CheckLanSave to validate the open file. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `Size` | input | int | 13 |  | Save file length in bytes including the checksum. |
| `TagMatches` | input | bool | 1 |  | Whether the first six bytes match the HILAN1 tag. |
| `Mode` | input | int | 1 |  | 1 or 2: two companies, 3: one company that both players share. |
| `Outcome` | input | int | 0 |  | Outcome code from the packed turn footer. |
| `ChecksumMatches` | input | bool | 1 |  | Whether the stored checksum matches the preceding bytes. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `CheckLanSave` | Object Pascal source |  | [`LANSTATE.PAS`](../../../../src/plus/lan/LANSTATE.PAS) |
| `SaveChecksum` | Object Pascal source |  | [`LANSTATE.PAS`](../../../../src/plus/lan/LANSTATE.PAS) |
| `FinishLanSave` | Object Pascal source |  | [`LANSTATE.PAS`](../../../../src/plus/lan/LANSTATE.PAS) |
| `IsLanSave` | Object Pascal source |  | [`MONITOR.PAS`](../../../../src/main/MONITOR.PAS) |
| `LoadSavedGame` | Object Pascal source |  | [`MONITOR.PAS`](../../../../src/main/MONITOR.PAS) |

## Notes

- Experimental atlas of the multiplayer source.
- This model assumes a file opened with one-byte records and represents tag comparison and checksum equality as inputs. Decode and I/O exceptions are outside the model.
