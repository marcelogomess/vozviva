---
name: vozviva-flutter-development
description: Dart/Flutter implementation conventions specific to VozViva (file layout, imports, entities with Equatable/sealed classes, error handling with Either/Failure, widget composition, logging, codegen, formatting, toolchain). Use when writing or editing Dart code in lib/ or test/. Defer to vozviva-riverpod for providers, vozviva-ui-ux for visual/a11y decisions, vozviva-audio-engine for lib/core/audio.
---

# Flutter/Dart development in VozViva

## Toolchain

- Flutter **3.38.5** / Dart 3.10 (from `.dart_tool/package_config.json` and `.metadata`). SDK constraint `>=3.0.0 <4.0.0`.
- If no local SDK is available, run checks in Docker — see `docs/DEVELOPMENT_GUIDELINES.md` §Toolchain (`tool/check.sh`).
- After changing anything annotated with `@riverpod`/`@HiveType`: `dart run build_runner build --delete-conflicting-outputs` (`*.g.dart` is gitignored).
- Before finishing: `dart format` on the files you touched, `flutter analyze`, `flutter test`. Do not mass-format unrelated files in the same change.

## Code conventions (as established in the codebase)

- **Language**: identifiers and test names in English; comments, doc comments and UI strings in pt-BR.
- **Imports**: inside `lib/`, relative imports (existing convention); tests use `package:vozviva/...`.
- **Entities/value types**: immutable, `const` constructors, `Equatable`, `copyWith` when callers need variants (`AudioConfig`). Event hierarchies are `sealed class` (`AudioEvent`, `GameEvent`) so `switch` is exhaustive.
- **Errors**: data layer throws `AudioException`/`CacheException`/`PermissionException` (`core/error/exceptions.dart`); repositories catch and return `Left(<X>Failure)`. UI receives `Failure`/`AudioError`, logs details with `debugPrint`, and shows a neutral pt-BR message. Never `catch (e) {}` silently; never show `'$e'` to the user.
- **Async**: no fire-and-forget without `unawaited(...)` (lint `unawaited_futures` is on). Cancel every `StreamSubscription` and close every `StreamController` you create (lints `cancel_subscriptions`, `close_sinks`). Check `mounted` after every `await` in `State`.
- **Time**: classes with timing logic take `DateTime Function() now` (default `DateTime.now`) so tests can use `fakeAsync`.
- **Constants**: no magic numbers in widgets/logic; use `AppConstants` or a config entity. Exception: layout spacing.
- **Strictness**: `strict-casts` and `strict-raw-types` are on; type callback params (`onError: (Object error) {...}`).

## Widgets

- Pages (`*_page.dart`) own lifecycle, subscriptions and providers. Widgets (`*_widget.dart`) are `StatelessWidget` taking values + callbacks (`VolumeGameWidget`). Reuse `shared/widgets/*` before creating new ones.
- Use theme tokens (`Theme.of(context)`, `AppColors`) — no inline hex colors.
- Size from constraints (`LayoutBuilder`) for anything big (visualizers); verify no overflow at 800×600 and 360×640.
- `const` wherever possible; split frequently-rebuilding parts (volume at 10–50 Hz) into small widgets.
- `CustomPainter.shouldRepaint` must compare all inputs.

## Performance notes

- Audio callbacks run on the UI isolate. Do not add per-sample allocation in hot paths (`List.map(...).toList()` per chunk is acceptable only if O(N) and measured).
- Avoid `setState` on the whole page for each audio event when only one child changes.

## Checklist

- [ ] Layer/location correct (vozviva-architecture).
- [ ] No raw error text in UI; errors logged.
- [ ] Subscriptions/controllers closed; `mounted` checks after awaits.
- [ ] Codegen re-run if annotations changed.
- [ ] Touched files formatted; analyzer clean for touched files; tests added/updated.
