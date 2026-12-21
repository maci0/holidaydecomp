# Wave effect replay gate

Generated from [`data/media/wave-effect-cooldown.json`](../../data/media/wave-effect-cooldown.json). Do not edit.

[Atlas](../../README.md) / [media](README.md) / [Holiday Island](../app/holiday-island.md) / [Graphics, sound and presentation](media-overview.md)

Each sound effect has a replay countdown. The playback routine resolves aliases before checking readiness, and actor updates decrement positive countdowns.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/wave-effect-cooldown) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/wave-effect-cooldown)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| fsm | 2 (Feature) | 2 | 6 |  |

![Wave effect replay gate](../../svg/media/wave-effect-cooldown.svg)

```mermaid
stateDiagram-v2
    state "Ready" as s0
    state "Cooldown" as s1
    state "any state" as any_state
    [*] --> s0
    s0 --> s1: play [wave_feature && effects_feature && (requested =…]
    s0 --> s0: play [wave_feature && effects_feature && (requested =…]
    s1 --> s1: play [wave_feature && effects_feature && (requested =…]
    s1 --> s1: actor-tick [remaining ＞ 1]
    s1 --> s0: actor-tick [remaining == 1]
    any_state --> s0: initialize [wave_feature]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Ready |  | initial | The tracked effect is ready to be submitted to WAVEMIX. |  |
| Cooldown |  | normal | The tracked effect has a positive replay countdown. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Ready | play | `wave_feature && effects_feature && (requested == tracked \|\| (requested == 43 && tracked == 3) \|\| (requested == 44 && tracked == 2)) && replay_delay > 0` | Cooldown | Submit the effect on the least-recently-used channel and set the replay countdown. | `remaining = replay_delay` | `WaveMixPlay` | [`WAVEFX.PAS:241`](../../../../src/main/WAVEFX.PAS#L241) |
| 1 | Ready | play | `wave_feature && effects_feature && (requested == tracked \|\| (requested == 43 && tracked == 3) \|\| (requested == 44 && tracked == 2)) && replay_delay == 0` | Ready | Submit the effect on the least-recently-used channel and set the replay countdown. | `remaining = replay_delay` | `WaveMixPlay` | [`WAVEFX.PAS:241`](../../../../src/main/WAVEFX.PAS#L241) |
| 2 | Cooldown | play | `wave_feature && effects_feature && (requested == tracked \|\| (requested == 43 && tracked == 3) \|\| (requested == 44 && tracked == 2))` | Cooldown | Suppress repeated playback while the effect countdown is nonzero. |  |  | [`WAVEFX.PAS:231`](../../../../src/main/WAVEFX.PAS#L231) |
| 3 | Cooldown | actor-tick | `remaining > 1` | Cooldown | Decrement a positive countdown with more than one tick left. | `remaining--` |  | [`EREIGN.PAS:1919`](../../../../src/main/EREIGN.PAS#L1919) |
| 4 | Cooldown | actor-tick | `remaining == 1` | Ready | Reach zero on the last remaining countdown tick. | `remaining = 0` |  | [`EREIGN.PAS:1919`](../../../../src/main/EREIGN.PAS#L1919) |
| 5 | any state | initialize | `wave_feature` | Ready | Reset the replay counter while opening each sample during mixer initialization. | `remaining = 0` |  | [`WAVEFX.PAS:208`](../../../../src/main/WAVEFX.PAS#L208) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `play` | Play | Submit a sound effect request with its effect index. |
| `actor-tick` | Actor tick | Advance actor processing and decrement replay countdowns. |
| `initialize` | Initialize | Initialize the wave mixer and clear sample countdowns. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `wave_feature` | input | bool | 1 |  | GameFeatureFlags[2] enables the wave device. |
| `effects_feature` | input | bool | 1 |  | GameFeatureFlags[1] enables sound effects. |
| `requested` | input | int | 43 | 1..44 | EffectIndex supplied by the caller, including aliases 43 and 44. |
| `tracked` | input | int | 3 | 1..42 | Canonical effect index tracked by this view. |
| `replay_delay` | input | int | 50 | 0..32767 | ReplayDelayTable entry for this effect. |
| `remaining` | internal | int | 0 | 0..32767 | SoundReplayCountdownTable entry for the tracked effect. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `PlaySoundEffect` | Object Pascal source |  | [`WAVEFX.PAS`](../../../../src/main/WAVEFX.PAS) |
| `InitializeWaveMixer` | Object Pascal source |  | [`WAVEFX.PAS`](../../../../src/main/WAVEFX.PAS) |
| `PlaySoundEffect` | Object Pascal source |  | [`SOUND.PAS`](../../../../src/main/SOUND.PAS) |
| `AdvanceEventActors` | Object Pascal source |  | [`EREIGN.PAS`](../../../../src/main/EREIGN.PAS) |

## Notes

- The model follows one countdown slot. Requests for other effects can change their own slots. The replay delay is a simulation input from the native table. Effect 3 defaults to 50 ticks from src/data/CREDIT.INC. WaveMixPlay has no success check before setting the countdown. The English playback provider is WAVEFX. SOUND provides German playback and EREIGN advances the shared countdown table.
