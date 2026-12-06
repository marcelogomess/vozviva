# Audio algorithms — current implementation

All numbers below are pinned by tests in `test/core/audio/`. If you change an algorithm, change the tests and this file in the same PR.

## Capture

- `RecordConfig(sampleRate: 44100, numChannels: 1, encoder: AudioEncoder.pcm16bits)`.
- Chunk size is decided by the platform plugin (not by `AppConstants.audioChunkSize`, which is unused). Do not assume a fixed length.
- `AppConstants.audioSampleRate` is assumed to be the real rate; the plugin may resample silently on some devices — unverified.

## PCM16 decoding — `Pcm16Decoder`

- Little-endian signed 16-bit: `sample = lo | (hi << 8)`, wrapped by `Int16List`.
- Reads only the bytes of the given `Uint8List` view (`offsetInBytes`/`lengthInBytes`).
- Odd trailing byte is carried to the next chunk; `reset()` on start/stop.
- Previous implementation (`data.buffer.asInt16List()`) read the whole backing buffer and threw on odd lengths.

## Volume — `DetectVolume.calculateRMS`

```
rms = sqrt( Σ (s/32768)² / N ),  clamped to [0, 1]
```

| Signal | RMS | dBFS |
|---|---|---|
| Full-scale sine | 0.707 | −3 |
| Sine amplitude 0.5 | 0.354 | −9 |
| Default threshold `0.3` | 0.3 | −10.5 |
| Volume game scoring `> 0.5` | 0.5 | −6 |
| Sine amplitude 0.1 (typical speech at ~50 cm, rough) | 0.071 | −23 |

Consequence: with defaults, ordinary vocalizations often never reach `SoundStarted`, and almost never score in the volume game (decision D-1 pending). The visualizer radius is linear in RMS, so it barely moves for normal speech.

`isVolumeAboveThreshold(v, t)` is `v >= t` (inclusive).

## Duration — `DetectDuration` + repository

State machine:

```
idle ──(chunk RMS ≥ threshold)──► active(start=t, last=t)
active ──(chunk RMS ≥ threshold)──► active(last=t)          // EVERY loud chunk updates `last`
active ──(timer: now − last ≥ silenceThreshold)──► idle, emit SoundEnded(now − start) if (now − start − silenceThreshold) ≥ minSoundDuration
active ──(stopProcessing)──► idle, emit SoundEnded(now − start) if (now − start) ≥ minSoundDuration
```

- Timer period: `AppConstants.audioProcessingInterval` = 100 ms ⇒ end detection latency = `silenceThreshold` + ≤100 ms.
- Reported duration includes the trailing silence window (≈ +500 ms by default). Games that need "voiced time" should subtract `silenceThreshold`; the value was kept for compatibility (ADR 0003).
- The noise filter uses voiced time. Before ADR 0003 it compared the padded duration (always ≥ 500 ms) with 200 ms, so it never filtered anything.
- `maxSoundDuration` (5 s) is informational only (ADR 0003).
- Previous bug: `onSoundStarted` was only called on the idle→active transition, so `last` never advanced and every sustained sound was cut into ~500–600 ms pieces.

## Pitch — `DetectPitch.detectPitch`

```
x[i] = s[i]/32768
for lag P in [round(sr/400), round(sr/80)] and P < N/2:
    r(P) = Σ_{i<N−P} x[i]·x[i+P] / (N−P)
best = argmax r(P)   (first max wins)
return sr/best  if r(best) > 0.3  else null   (then clamped to [80, 400])
```

- For a sine of amplitude A, `r(period) ≈ A²/2` ⇒ needs A > 0.775 to pass 0.3. Normal voices return `null` (tested).
- Uses `AppConstants.min/maxPitchHz`, ignoring `AudioConfig.minPitchHz/maxPitchHz`.
- Cost ≈ 441 lags × N multiplies per chunk on the UI isolate (~2 M for 4410 samples).
- Children's F0 is typically ~200–500 Hz; the 400 Hz ceiling cuts off part of that range. Product/clinical input needed before changing.
- Candidate improvement (not implemented): normalized autocorrelation / YIN-style difference function with energy gate, run in an isolate, range from `AudioConfig`.
