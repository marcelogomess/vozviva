---
name: vozviva-testing
description: Testing standards for VozViva — test layout, fakes for the microphone, synthetic audio signals, fakeAsync with injected clocks, Riverpod overrides, mocking the permission_handler channel, characterization tests, privacy guard tests, and how to run the suite (including via Docker). Use when writing/fixing tests or deciding what tests a change needs.
---

# Testing in VozViva

## Layout

`test/` mirrors `lib/` (`test/core/audio/data/...` ↔ `lib/core/audio/data/...`). Cross-cutting suites:

- `test/helpers/audio_fakes.dart` — `sineSamples`, `silence`, `FakeAudioStreamDataSource`, `FakeAudioProcessorRepository`. Extend here; do not duplicate fakes per test.
- `test/privacy/privacy_guard_test.dart` — static privacy invariants.
- `test/integration/` — currently only domain-level flow checks (not `integration_test` on device).
- `test/widget_test.dart` — app smoke test.

Mocking library: **mocktail** (no codegen). Prefer hand-written fakes for core contracts; mocktail for one-off interactions.

## Testing audio without a microphone

1. **Detectors** (pure): feed `sineSamples(frequencyHz:, amplitude:)` / `silence()`. Assert against known math (sine RMS = A/√2).
2. **Repository** (timing): construct `AudioProcessorRepositoryImpl(fakeDataSource, DetectVolume(), DetectDuration(), DetectPitch(), now: clock.now)` inside `fakeAsync((async) { final clock = async.getClock(DateTime(2026)); ... })`; push chunks with `fakeDataSource.emit(...)` and advance with `async.elapse(...)`.
3. **Providers**: `ProviderContainer(overrides: [audioProcessorRepositoryProvider.overrideWithValue(FakeAudioProcessorRepository())])`.
4. **Pages**: `ProviderScope` override + mock the permission channel:
   ```dart
   const channel = MethodChannel('flutter.baseflow.com/permissions/methods');
   TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
       .setMockMethodCallHandler(channel, (call) async =>
           call.method == 'requestPermissions' ? {7: 1} : 1); // 7=microphone, 1=granted, 0=denied
   ```
   Reset the handler in `tearDown`.
5. **Real device** checks are manual (see vozviva-audio-engine §Change protocol) until an `integration_test/` suite exists.

## What each change needs

| Change | Minimum tests |
|---|---|
| Domain use case / rules | Unit tests per branch, incl. edge values |
| Repository | Fake data source; success, failure mapping, lifecycle (start twice, stop, restart after failure) |
| Provider/Notifier | ProviderContainer test of state transitions and disposal |
| Page/widget | Widget test: idle render, main interaction, error path, dispose releases resources, no overflow at small size |
| Audio algorithm | Characterization test first, then behavior test |
| Privacy-relevant | Extend `privacy_guard_test.dart` |

## Conventions

- Names describe behavior: `'a sustained 2s vocalization yields ONE SoundEnded (regression)'`. Mark regressions and limitations explicitly.
- Arrange/Act/Assert; `const` where possible.
- No real timers or `Future.delayed` longer than ~20 ms; use `fakeAsync`.
- Characterization tests that pin a *limitation* say so in the name ("limitation: ..."); changing them requires updating the docs that cite them.
- Never weaken an assertion to make CI green; fix the code or document the failure.

## Running

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test                       # all
flutter test test/core/audio       # a folder
```

Without a local SDK: `tool/check.sh` inside the pinned Docker image (see `docs/DEVELOPMENT_GUIDELINES.md`).

## Output

Report results as counts (passed/failed/skipped) and list each failure with its first error line. Distinguish pre-existing failures from new ones.
