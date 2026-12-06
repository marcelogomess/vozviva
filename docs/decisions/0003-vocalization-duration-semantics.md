# 0003 — Vocalization duration semantics

- Status: Accepted
- Date: 2026-12-06

## Context
`SoundStarted`/`SoundEnded(duration)` are the basis for any duration-oriented game. `DetectDuration` tracks `start` and `last` (last loud chunk); a 100 ms timer ends the sound after `silenceThreshold` of silence. `AudioConfig` carries `minSoundDuration` (200 ms), `maxSoundDuration` (5 s) and `silenceThreshold` (500 ms).

## Problem
Three defects were found:
1. The repository called `onSoundStarted` only on the idle→active transition, so `last` never advanced. Every sustained vocalization was cut into ~500–600 ms pieces (multiple `SoundStarted`/`SoundEnded` for one "aaaa").
2. `DetectDuration` used `AppConstants.silenceThreshold`, ignoring `AudioConfig.silenceThreshold`.
3. The reported duration includes the trailing silence window, so the `minSoundDuration` filter (200 ms) compared against a value always ≥ 500 ms and **never** rejected noise.
Also, once (1) is fixed, the existing `duration <= maxSoundDuration` filter would start silently discarding long vocalizations (> 5 s) — contradicting product principle 1 ("every vocalization is valid").

## Alternatives considered
- For (3): change the reported duration to voiced time only. More accurate, but changes the value every consumer sees. Rejected for now; documented instead.
- For long sounds: (a) keep dropping > max; (b) cap the reported duration at max; (c) emit the full duration. (a) punishes long vocalizations; (b) hides information games may want.

## Decision
- Call `onSoundStarted` for every chunk above threshold; emit `SoundStarted` only on the transition.
- `checkSoundEnded` takes `silenceThreshold` from `AudioConfig`.
- The noise filter compares **voiced time** (`duration − silenceThreshold`, or the full duration when ending via `stop()`) with `minSoundDuration`. The value in `SoundEnded.duration` keeps its previous meaning (includes the silence window).
- No upper cut-off: `SoundEnded` is emitted for any length (option c). `maxSoundDuration` is informational for games.

## Consequences
- Single clicks/bumps no longer produce `SoundEnded` (they still produce `SoundStarted`, so visual feedback is immediate). This is a behavior change; it matches the documented intent of `minSoundDuration`.
- Games needing voiced time subtract `silenceThreshold` themselves (see `vozviva-audio-engine/references/algorithms.md`).
- Tests: `test/core/audio/data/repositories/audio_processor_repository_impl_test.dart` (sustained 2 s → one event; custom silence threshold; 6 s not discarded; click treated as noise), `test/core/audio/domain/usecases/detect_duration_test.dart`.
