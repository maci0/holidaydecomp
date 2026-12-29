# Sounds of both players

Generated from [`data/network/lan-sound.json`](../../data/network/lan-sound.json). Do not edit.

[Atlas](../../README.md) / [network](README.md) / [Holiday Island](../app/holiday-island.md) / [LAN multiplayer](network-overview.md) (Plus only)

Only the host's game knows when the island makes a sound. It plays what its own player sees and passes on what the guest's player sees, the same sound at most every 300 milliseconds.

**Plus only.**

[Plus simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/lan-sound)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| dispatcher | 2 (Feature) | 4 | 10 |  |

![Sounds of both players](../../svg/network/lan-sound.svg)

```mermaid
stateDiagram-v2
    direction LR
    state "Quiet" as s0
    state "Send?" as s1
    state "Play here?" as s2
    state "Guest" as s3
    [*] --> s0
    s0 --> s1: island-sound [Hosting]
    s0 --> s0: island-sound [!Hosting]
    s0 --> s1: other-sound [GuestActs]
    s0 --> s0: other-sound [!GuestActs]
    s1 --> s3: [!Placed || Elapsed ≥ 300]
    s1 --> s2: [Placed && Elapsed ＜ 300]
    s3 --> s2: [!Placed || GuestSees]
    s3 --> s2: [Placed && !GuestSees]
    s2 --> s0: [Placed && HostSees]
    s2 --> s0: [!(Placed && HostSees)]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Quiet |  | initial | No sound is being decided. |  |
| Send? |  | choice | The host decides whether the guest gets the sound. |  |
| Play here? |  | choice | The host decides whether its own player hears it. |  |
| Guest |  | choice | The guest got the sound and decides whether its player hears it. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Quiet | island-sound | `Hosting` | Send? | Remember the tile. The sound goes on even if only the guest may see it. | `Placed = 1` | `DARSTELL.IsMapTileVisible` | [`LANSOUND.PAS:45`](../../../../src/plus/lan/LANSOUND.PAS#L45) |
| 1 | Quiet | island-sound | `!Hosting` | Quiet | Play it by what this player sees, as without a guest. |  | `DARSTELL.IsMapTileVisible` | [`LANSOUND.PAS:44`](../../../../src/plus/lan/LANSOUND.PAS#L44) |
| 2 | Quiet | other-sound | `GuestActs` | Send? | A sound of the guest's own command goes to the guest without a tile. | `Placed = 0` |  | [`LANSOUND.PAS:92`](../../../../src/plus/lan/LANSOUND.PAS#L92) |
| 3 | Quiet | other-sound | `!GuestActs` | Quiet | Play a sound of this player's own windows and commands here only. |  |  | [`LANSOUND.PAS:91`](../../../../src/plus/lan/LANSOUND.PAS#L91) |
| 4 | Send? | automatic | `!Placed \|\| Elapsed >= 300` | Guest | An island sound joins the tick it belongs to, up to eight per tick and only if the guest's view holds its tile. Any other leaves at once. | `Elapsed = 0` | `LANPLAY.SendSound` | [`LANSOUND.PAS:77`](../../../../src/plus/lan/LANSOUND.PAS#L77) |
| 5 | Send? | automatic | `Placed && Elapsed < 300` | Play here? | Do not send the same island sound again within 300 milliseconds. |  |  | [`LANSOUND.PAS:73`](../../../../src/plus/lan/LANSOUND.PAS#L73) |
| 6 | Guest | automatic | `!Placed \|\| GuestSees` | Play here? | The guest plays the sound once its picture shows the tick, if it sees the tile, and always one without a tile. |  | `WAVEFX.PlaySoundEffect` | [`LANSOUND.PAS:116`](../../../../src/plus/lan/LANSOUND.PAS#L116) |
| 7 | Guest | automatic | `Placed && !GuestSees` | Play here? | The guest stays silent. |  |  | [`LANSOUND.PAS:116`](../../../../src/plus/lan/LANSOUND.PAS#L116) |
| 8 | Play here? | automatic | `Placed && HostSees` | Quiet | The host plays the sound only for a tile its own player sees. | `Placed = 0` |  | [`LANSOUND.PAS:91`](../../../../src/plus/lan/LANSOUND.PAS#L91) |
| 9 | Play here? | automatic | `!(Placed && HostSees)` | Quiet | The host stays silent. | `Placed = 0` |  | [`LANSOUND.PAS:91`](../../../../src/plus/lan/LANSOUND.PAS#L91) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `island-sound` | Sound on the island | The game is about to make a sound at a tile. |
| `other-sound` | Other sound | The game is about to make a sound without a tile. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `Hosting` | input | bool | 1 |  | Whether this computer hosts a connected guest. |
| `GuestActs` | input | bool | 0 |  | Whether the host is carrying out a command of the guest. |
| `Placed` | internal | bool | 0 |  | Whether the sound belongs to a tile. |
| `HostSees` | input | bool | 1 |  | Whether the host's player sees the tile. |
| `GuestSees` | input | bool | 1 |  | Whether the guest's player sees the tile. |
| `Elapsed` | input | int | 300 |  | Milliseconds since this sound was last sent. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `HeardAt` | Object Pascal source |  | [`LANSOUND.PAS`](../../../../src/plus/lan/LANSOUND.PAS) |
| `PlaysHere` | Object Pascal source |  | [`LANSOUND.PAS`](../../../../src/plus/lan/LANSOUND.PAS) |
| `HoldFromHost` | Object Pascal source |  | [`LANSOUND.PAS`](../../../../src/plus/lan/LANSOUND.PAS) |
| `PlayHeldSounds` | Object Pascal source |  | [`LANSOUND.PAS`](../../../../src/plus/lan/LANSOUND.PAS) |
| `SendSound` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |
| `TLanPeer.DeliverPacket` | Object Pascal source |  | [`LANPLAY.PAS`](../../../../src/plus/lan/LANPLAY.PAS) |

## Notes

- Experimental atlas of the multiplayer source.
- The guest's part runs on the other computer when the message arrives. A sound number outside 1 to 42 drops the connection.
