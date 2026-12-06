# 0002 — Audio pipeline provider lifetime and microphone ownership

- Status: Accepted
- Date: 2026-12-06

## Context
The audio pipeline is `AudioStreamDataSource → AudioProcessorRepositoryImpl → AudioEventBus → page`. All providers were declared with `@riverpod`, which is **autoDispose** in Riverpod 2. `VolumeGamePage` accessed the bus only through `ref.read(audioEventBusProvider.notifier)` and listened to `notifier.stream` directly, so the providers had no listeners.

## Problem
A probe test against the original code (override repository, `ref.read` the bus, `start()`, emit one event) produced: repository provider disposed once, bus stream closed, **0 events delivered**. In the app this means the volume game receives no audio events and the real data source's `dispose()` stops the recorder right after start. The uncommitted "add after close" guards in the working tree were symptoms of this. Additionally:
- leaving the page while playing never stopped the microphone (`dispose` only cancelled the subscription);
- the app kept the mic open in background;
- a failed start (e.g., permission denied) left the repository in a state where every later start returned "Processing already started";
- the PCM conversion `data.buffer.asInt16List()` ignored the `Uint8List` view offset and threw on odd byte counts.

## Alternatives considered
1. **Keep autoDispose; make pages `ref.watch` the bus.** Works only while every consumer remembers to watch; any `ref.read` path reintroduces the bug; disposal timing still decides when the mic stops.
2. **keepAlive providers + explicit start/stop ownership (chosen).** The mic is a single hardware resource; its lifetime should be explicit, not inferred from widget listeners.
3. **Move the pipeline into a plain singleton outside Riverpod.** Loses test overrides and the DI convention (ADR 0001).

## Decision
- `audioStreamDataSource`, `detectVolume`, `detectDuration`, `detectPitch`, `audioProcessorRepository`, `AudioConfigState` and `AudioEventBus` are `@Riverpod(keepAlive: true)`.
- `AudioEventBus.start()`/`stop()` are idempotent; `isRunning` is exposed; failures surface as `AudioError`.
- If the bus provider is disposed while running, it stops the repository (privacy backstop).
- The caller of `start()` owns `stop()`: pages capture the notifier in `initState` and stop it in `dispose` and in `AppLifecycleListener.onHide`.
- `AudioProcessorRepositoryImpl` resets itself after a failed start.
- PCM decoding moved to `Pcm16Decoder` (view-safe, carries an odd byte across chunks).

## Consequences
- The pipeline object graph lives for the app lifetime (a few small objects; the recorder is only active between start/stop).
- Every new game page must follow the ownership contract (documented in `vozviva-audio-engine` and `vozviva-game-development` skills).
- Covered by `test/core/audio/presentation/providers/audio_event_bus_provider_test.dart`, `test/core/audio/data/repositories/audio_processor_repository_impl_test.dart`, `test/core/audio/data/datasources/pcm16_decoder_test.dart`, `test/features/game_1/presentation/pages/volume_game_page_test.dart`.
- Not yet verified on a physical device (no device available during this work) — see roadmap F-1.
