---
name: vozviva-riverpod
description: Riverpod conventions for VozViva (flutter_riverpod 2.6.1 + riverpod_generator 2.4.0 code-gen). Use when writing or changing any provider, Notifier, ref.watch/ref.read usage, provider lifetime (autoDispose vs keepAlive), family providers, or provider tests. Not for deciding which layer a class belongs to (vozviva-architecture).
---

# Riverpod in VozViva

Versions are pinned by `pubspec.lock`: `flutter_riverpod 2.6.1`, `riverpod_annotation 2.6.1`, `riverpod_generator 2.4.0`. Riverpod 3 is available but **not adopted** — upgrading is a roadmap item that needs an ADR. Write code for 2.x.

## Conventions

- Always code-gen: `@riverpod` / `@Riverpod(keepAlive: true)` + `part 'x.g.dart';`. Run `dart run build_runner build --delete-conflicting-outputs` after edits. `*.g.dart` is gitignored — never edit it.
- Functional providers take the generated typed ref (`AudioStreamDataSourceRef ref`). The analyzer marks these deprecated (Riverpod 3 migration); keep using them consistently until the planned migration — do not mix styles.
- Location: `<module>/presentation/providers/<name>_provider.dart`.
- Providers are the DI composition root: they construct data-layer classes and inject them into repositories. Tests replace them with `overrideWithValue`/`overrideWith`.

## Lifetime rules (the most common source of bugs here)

`@riverpod` is **autoDispose**. An autoDispose provider with no listener is destroyed right after a `ref.read`. This silently killed the audio pipeline before ADR 0002 (probe: bus stream closed, 0 events delivered).

| Kind of state | Lifetime |
|---|---|
| Hardware / OS resources with explicit start/stop (mic pipeline, future isolates) | `keepAlive: true`, owner calls `stop()` |
| Stateless use cases consumed by keepAlive providers | `keepAlive: true` (a keepAlive provider must not watch autoDispose ones) |
| Per-screen game state (`GameStateNotifier(gameId)`) | autoDispose family; the page must `ref.watch` it in `build` to keep it alive |
| Settings/config for the session (`AudioConfigState`) | `keepAlive: true` |

## Usage rules

- `ref.watch` in `build` methods only; `ref.read` inside callbacks.
- In `ConsumerStatefulWidget`, if `dispose()` needs a notifier, capture it in `initState` (`_audioBus = ref.read(audioEventBusProvider.notifier)`); never call `ref` in `dispose`.
- In a Notifier's `ref.onDispose`, use values captured in `build`, not `ref.read`.
- High-frequency streams (`VolumeDetected`, ~10–50 Hz): do not push them into a provider watched by the whole page. Keep them in a small widget's state or use `select` so only the visualizer rebuilds.
- `family` keys must be stable values (`VolumeGamePage.gameId`), never new objects per build.
- Notifier methods must be idempotent where the UI can double-trigger them (start/stop).

## Testing

```dart
final repo = FakeAudioProcessorRepository();           // test/helpers/audio_fakes.dart
final container = ProviderContainer(overrides: [
  audioProcessorRepositoryProvider.overrideWithValue(repo),
]);
addTearDown(container.dispose);
final bus = container.read(audioEventBusProvider.notifier);
```

Widget tests: `ProviderScope(overrides: [...], child: MaterialApp(home: Page()))`. Reference: `test/core/audio/presentation/providers/audio_event_bus_provider_test.dart`.

## Checklist

- [ ] Lifetime chosen deliberately (table above) and explained in a comment if keepAlive.
- [ ] No `ref` usage in `dispose`/after unmount.
- [ ] Codegen re-run; analyzer clean.
- [ ] Provider has a test or is covered by an overriding test.
