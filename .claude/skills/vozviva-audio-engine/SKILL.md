---
name: vozviva-audio-engine
description: Protects and evolves VozViva's on-device audio pipeline (microphone stream, PCM16 decoding, RMS volume, sound start/end duration detection, autocorrelation pitch, AudioEvent bus, mic lifecycle). Use for any change under lib/core/audio/, any new consumer of AudioEvent, tuning thresholds, or debugging "the game doesn't react to my voice". Not for game rules (vozviva-game-development) or generic privacy review (vozviva-security-privacy).
---

# VozViva audio engine

Algorithms, formulas and measured characteristics: [references/algorithms.md](references/algorithms.md). Read it before changing any detector.

## Pipeline (files)

```
record AudioRecorder.startStream (PCM16 LE, 44.1 kHz, mono)          ← only mic access in the app
  └ AudioStreamDataSource      core/audio/data/datasources/audio_stream_datasource.dart
      └ Pcm16Decoder           …/datasources/pcm16_decoder.dart   (offset-safe, carries odd byte)
  └ AudioProcessorRepositoryImpl core/audio/data/repositories/…   per chunk: RMS → VolumeDetected,
                                                                  threshold → SoundStarted, [pitch]
                                                                  every 100 ms timer → SoundEnded
  └ AudioEventBus (keepAlive)  core/audio/presentation/providers/audio_event_bus_provider.dart
      └ page subscribes to bus.stream, calls start()/stop()
```

## Event contract (`core/audio/domain/entities/audio_event.dart`)

| Event | When | Notes |
|---|---|---|
| `VolumeDetected(volume)` | Every decoded chunk (~10–50/s, device dependent) | RMS 0..1. Use `select`/throttle in UI. |
| `SoundStarted` | First chunk with RMS ≥ `volumeThreshold` | Once per vocalization. |
| `SoundEnded(duration)` | Silence ≥ `silenceThreshold`, or `stop()` during a sound | Only if *voiced* time (duration − silence window) ≥ `minSoundDuration`. `duration` itself includes the silence window. **Never dropped for being long** (ADR 0003). A `SoundStarted` may have no matching `SoundEnded` (noise < min). |
| `PitchDetected(hz)` | Only if `enablePitchDetection` | Effectively only for very loud input — see limits. |
| `AudioError(message)` | Start failure (incl. permission) or stream error | Message is technical; never show it to the child. |

## Lifecycle contract (ADR 0002) — do not break

1. All audio providers are `@Riverpod(keepAlive: true)`. Reverting to autoDispose reintroduces a confirmed bug: `ref.read` with no listener disposes the pipeline right after `start()`.
2. Whoever calls `AudioEventBus.start()` must call `stop()` on: page `dispose`, `AppLifecycleListener.onHide`, and game end. Capture the notifier in `initState` (see `volume_game_page.dart`).
3. `start()`/`stop()` are idempotent; bus disposal stops the repository (privacy backstop).
4. A failed start resets the repository so a retry works.

## Hard rules

- Only `startStream`. Never `AudioRecorder.start(path:)`, never write samples to disk, never send them anywhere. `test/privacy/privacy_guard_test.dart` enforces part of this.
- Do not store samples, spectra or pitch contours. Aggregates (counts, durations) only, and only via `core/progress`.
- Per-chunk work runs on the UI isolate. Keep it O(N) per chunk; anything heavier (pitch) must be opt-in and measured, or moved to an isolate with an ADR.
- Thresholds come from `AudioConfig` (per session), defaults from `AppConstants`. Do not hardcode new numbers in detectors or pages.

## Change protocol

1. **Characterize first**: add/extend tests in `test/core/audio/` that pin current behavior with synthetic signals (`test/helpers/audio_fakes.dart`: `sineSamples`, `silence`, `FakeAudioStreamDataSource`).
2. Make the change; timing logic is tested with `fakeAsync` + the injected `now` clock (see `audio_processor_repository_impl_test.dart`).
3. If thresholds or semantics change, update `references/algorithms.md`, the event table above, and write/extend an ADR.
4. Device validation (manual, record results in the PR): low-end Android, recent Android, iPhone (once iOS builds); quiet room vs. TV noise; child-distance (~50 cm). Check: first `VolumeDetected` < 300 ms after start; a 2 s "aaa" → exactly one `SoundEnded` ≈ 2 s; mic indicator off after leaving the page / backgrounding.

## Known gaps (do not "fix" silently — these are tracked decisions)

- **D-1 Calibration**: default threshold 0.3 RMS ≈ −10 dBFS; normal speech at arm's length is ~0.03–0.1. The volume game awards points only above 0.5. Needs a product decision (docs/ARCHITECTURE_REVIEW.md).
- Pitch correlation is not energy-normalized (needs ~78 % full-scale amplitude), ignores `AudioConfig.min/maxPitchHz`, O(N×P).
- No noise-floor estimation; device AGC/noise suppression varies by OEM.
- `AudioMetrics`/`getCurrentMetrics` is computed but unused.
