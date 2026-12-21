# Wave mixer lifecycle

Generated from [`data/media/wave-mixer-lifecycle.json`](../../data/media/wave-mixer-lifecycle.json). Do not edit.

[Atlas](../../README.md) / [media](README.md) / [Holiday Island](../app/holiday-island.md) / [Graphics, sound and presentation](media-overview.md)

The mixer is gated by a game feature flag. Initialization builds sample handles and requests activation, while later calls can deactivate, reactivate or free the mixer.

[Original game simulator](https://maci0.github.io/holidaydecomp/#/m/wave-mixer-lifecycle) · [HD / network mod simulator](https://maci0.github.io/holidaydecomp/?edition=mod#/m/wave-mixer-lifecycle)

| Kind | Level | States | Transitions | State variable |
| --- | --- | ---: | ---: | --- |
| lifecycle | 2 (Feature) | 4 | 16 |  |

![Wave mixer lifecycle](../../svg/media/wave-mixer-lifecycle.svg)

```mermaid
stateDiagram-v2
    state "Uninitialized" as s0
    state "Inactive" as s1
    state "Active" as s2
    state "Shutdown" as s3
    state "any state" as any_state
    [*] --> s0
    s0 --> s2: initialize [feature && activation_ok]
    s0 --> s1: initialize [feature && !activation_ok]
    s0 --> s0: initialize [!feature]
    s1 --> s2: activate [feature && activation_ok]
    s1 --> s1: activate [feature && !activation_ok]
    s2 --> s1: deactivate [feature && activation_ok]
    s2 --> s2: deactivate [feature && !activation_ok]
    any_state --> any_state: effects-volume [feature]
    any_state --> any_state: news-volume [feature]
    s2 --> s3: shutdown [feature && session_nonzero]
    s2 --> s3: shutdown [feature && !session_nonzero]
    s2 --> s3: shutdown [!feature]
    s1 --> s3: shutdown [feature && session_nonzero]
    s1 --> s3: shutdown [feature && !session_nonzero]
    s1 --> s3: shutdown [!feature]
    s0 --> s3: shutdown [!feature]
    s3 --> [*]
```

## States

| State | Value | Kind | Meaning | Sub-machine |
| --- | --- | --- | --- | --- |
| Uninitialized |  | initial | Mixer startup has yet to be requested. |  |
| Inactive |  | normal | The mixer Active field is false after startup or deactivation. |  |
| Active |  | normal | WaveMixActivate has marked the mixer active. |  |
| Shutdown |  | final | The shutdown call has finished, possibly restoring output volume and freeing handles. |  |

## Transitions

| # | From | Event | Guard | To | Meaning | Actions | Calls | Source |
| ---: | --- | --- | --- | --- | --- | --- | --- | --- |
| 0 | Uninitialized | initialize | `feature && activation_ok` | Active | Load samples and activate a successfully enabled mixer. | `saved_level = device_level`<br>`effects_level = device_level`<br>`output_level = device_level` | `waveOutGetVolume` `WaveMixGetInfo` `WaveMixConfigureInit` `WaveMixOpenWave` `WaveMixOpenChannel` `ActivateWaveMixer` | [`SOUND.PAS:1226`](../../../../src/main/SOUND.PAS#L1226) |
| 1 | Uninitialized | initialize | `feature && !activation_ok` | Inactive | Load samples, then keep the mixer inactive when activation fails. | `saved_level = device_level`<br>`effects_level = device_level`<br>`output_level = device_level` | `waveOutGetVolume` `WaveMixGetInfo` `WaveMixConfigureInit` `WaveMixOpenWave` `WaveMixOpenChannel` `ActivateWaveMixer` | [`SOUND.PAS:1225`](../../../../src/main/SOUND.PAS#L1225) |
| 2 | Uninitialized | initialize | `!feature` | Uninitialized | Skip initialization with wave device support disabled. |  |  | [`SOUND.PAS:1195`](../../../../src/main/SOUND.PAS#L1195) |
| 3 | Inactive | activate | `feature && activation_ok` | Active | Set the Active flag when WaveMixActivate returns zero. |  | `WaveMixActivate` | [`SOUND.PAS:1090`](../../../../src/main/SOUND.PAS#L1090) |
| 4 | Inactive | activate | `feature && !activation_ok` | Inactive | Keep the Active flag clear after a failed activation. |  | `WaveMixActivate` | [`SOUND.PAS:1090`](../../../../src/main/SOUND.PAS#L1090) |
| 5 | Active | deactivate | `feature && activation_ok` | Inactive | Flush channels and clear Active after successful deactivation. |  | `WaveMixFlushChannel` `WaveMixActivate` | [`SOUND.PAS:1080`](../../../../src/main/SOUND.PAS#L1080) |
| 6 | Active | deactivate | `feature && !activation_ok` | Active | A failed deactivation leaves Active set after the flush. |  | `WaveMixFlushChannel` `WaveMixActivate` | [`SOUND.PAS:1081`](../../../../src/main/SOUND.PAS#L1081) |
| 7 | any state | effects-volume | `feature` | same state | Remember the effects setting and write the packed stereo volume. | `effects_level = effects_request`<br>`output_level = effects_request` | `waveOutSetVolume` | [`SOUND.PAS:1053`](../../../../src/main/SOUND.PAS#L1053) |
| 8 | any state | news-volume | `feature` | same state | Write the news setting to the same device volume. | `output_level = news_level` | `waveOutSetVolume` | [`SOUND.PAS:1068`](../../../../src/main/SOUND.PAS#L1068) |
| 9 | Active | shutdown | `feature && session_nonzero` | Shutdown | Restore the saved volume, close channels and free loaded waves and session. | `effects_level = saved_level`<br>`output_level = saved_level` | `SetWaveOutputVolume` `WaveMixCloseChannel` `WaveMixFreeWave` `WaveMixCloseSession` | [`SOUND.PAS:1108`](../../../../src/main/SOUND.PAS#L1108) |
| 10 | Active | shutdown | `feature && !session_nonzero` | Shutdown | Restore the saved volume and skip closing a zero session handle. | `effects_level = saved_level`<br>`output_level = saved_level` | `SetWaveOutputVolume` | [`SOUND.PAS:1102`](../../../../src/main/SOUND.PAS#L1102) |
| 11 | Active | shutdown | `!feature` | Shutdown | Skip mixer work after the wave device feature is disabled. |  |  | [`SOUND.PAS:1099`](../../../../src/main/SOUND.PAS#L1099) |
| 12 | Inactive | shutdown | `feature && session_nonzero` | Shutdown | Restore the saved volume, close channels and free loaded waves and session. | `effects_level = saved_level`<br>`output_level = saved_level` | `SetWaveOutputVolume` `WaveMixCloseChannel` `WaveMixFreeWave` `WaveMixCloseSession` | [`SOUND.PAS:1108`](../../../../src/main/SOUND.PAS#L1108) |
| 13 | Inactive | shutdown | `feature && !session_nonzero` | Shutdown | Restore the saved volume and skip closing a zero session handle. | `effects_level = saved_level`<br>`output_level = saved_level` | `SetWaveOutputVolume` | [`SOUND.PAS:1102`](../../../../src/main/SOUND.PAS#L1102) |
| 14 | Inactive | shutdown | `!feature` | Shutdown | Skip mixer work after the wave device feature is disabled. |  |  | [`SOUND.PAS:1099`](../../../../src/main/SOUND.PAS#L1099) |
| 15 | Uninitialized | shutdown | `!feature` | Shutdown | Finish with no output operation while the wave feature is disabled. |  |  | [`SOUND.PAS:1099`](../../../../src/main/SOUND.PAS#L1099) |

## Events

| Event | Label | Notes |
| --- | --- | --- |
| `initialize` | Initialize | Initialize wave resources and attempt activation. |
| `activate` | Activate | Request activation on an inactive mixer. |
| `deactivate` | Deactivate | Flush all channels and request deactivation. |
| `shutdown` | Shutdown | Restore the original output setting and release wave resources. |
| `effects-volume` | Effects volume | Apply the effects volume setting to wave output. |
| `news-volume` | News volume | Apply the news volume setting to wave output. |

## Variables

| Variable | Role | Type | Initial | Range or values | Notes |
| --- | --- | --- | ---: | --- | --- |
| `feature` | input | bool | 1 |  | GameFeatureFlags[2] enables WAVEMIX device work. |
| `session_nonzero` | input | bool | 1 |  | WaveMixConfigureInit returned a nonzero session handle. |
| `activation_ok` | input | bool | 1 |  | WaveMixActivate returns zero for the requested change. |
| `device_level` | input | int | 100 |  | Volume percentage sampled by startup from waveOutGetVolume. |
| `saved_level` | internal | int | 0 |  | SavedOutputVolume captured during startup. |
| `effects_request` | input | int | 100 |  | Volume argument to SetWaveOutputVolume as a percentage. |
| `effects_level` | internal | int | 0 |  | WaveEffectsVolume retained as the ordinary effects setting. |
| `news_level` | input | int | 100 |  | NewsVolume supplied from the game options. |
| `output_level` | output | int | 0 |  | Last requested waveOut volume in percent before packing the stereo word. |

## Sources

| Procedure | Evidence | Address | File |
| --- | --- | --- | --- |
| `InitializeWaveMixer` | Object Pascal source |  | [`SOUND.PAS`](../../../../src/main/SOUND.PAS) |
| `ActivateWaveMixer` | Object Pascal source |  | [`SOUND.PAS`](../../../../src/main/SOUND.PAS) |
| `DeactivateWaveMixer` | Object Pascal source |  | [`SOUND.PAS`](../../../../src/main/SOUND.PAS) |
| `ShutdownWaveMixer` | Object Pascal source |  | [`SOUND.PAS`](../../../../src/main/SOUND.PAS) |
| `SetWaveOutputVolume` | Object Pascal source |  | [`SOUND.PAS`](../../../../src/main/SOUND.PAS) |
| `ApplyNewsVolume` | Object Pascal source |  | [`SOUND.PAS`](../../../../src/main/SOUND.PAS) |
| `InitializeWaveMixer` | Object Pascal source |  | [`WAVEFX.PAS`](../../../../src/main/WAVEFX.PAS) |
| `ActivateWaveMixer` | Object Pascal source |  | [`WAVEFX.PAS`](../../../../src/main/WAVEFX.PAS) |
| `DeactivateWaveMixer` | Object Pascal source |  | [`WAVEFX.PAS`](../../../../src/main/WAVEFX.PAS) |
| `ShutdownWaveMixer` | Object Pascal source |  | [`WAVEFX.PAS`](../../../../src/main/WAVEFX.PAS) |
| `SetWaveOutputVolume` | Object Pascal source |  | [`WAVEFX.PAS`](../../../../src/main/WAVEFX.PAS) |
| `ApplyNewsVolume` | Object Pascal source |  | [`WAVEFX.PAS`](../../../../src/main/WAVEFX.PAS) |

## Notes

- This models the shared Win16 behavior. SOUND provides German implementations and WAVEFX provides English implementations. Sample handles and the nonfatal info/channel beeps are summarized. Shutdown does not clear the saved session handle or Active field. Start and stop events follow the intended resource lifetime.
