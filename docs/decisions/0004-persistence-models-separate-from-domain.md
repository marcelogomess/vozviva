# 0004 — Keep Hive models out of the domain layer

- Status: **Proposed — needs owner approval before implementation**
- Date: 2026-12-06

## Context
`core/progress/domain/entities/user_progress.dart` defines `UserProgress`, `GameProgress`, `SessionStats` and `AdaptiveSettings` with `@HiveType`/`@HiveField` annotations and a `part 'user_progress.g.dart'`. The progress module is not wired: `Hive.initFlutter()` is never called (commented out in `main.dart`), adapters are never registered, and no provider exposes `ProgressRepository`.

## Problem
1. Domain depends on `package:hive` (violates ADR 0001).
2. `SessionStats.totalPlayTime` and `AdaptiveSettings.minSoundDuration` are `Duration`. Hive 2 has no built-in `Duration` adapter, so the generated adapters will throw `HiveError: Cannot write, unknown type: Duration` the first time progress is saved.
3. Hive type ids are a migration contract; putting them on domain entities makes every domain refactor a storage migration.
4. `hive` 2.2.3 has had no release since 2022; the community fork `hive_ce` is API-compatible. Choosing the storage library is easier if it is isolated in `data/`.

## Alternatives considered
1. **Keep annotations, add a `DurationAdapter`.** Smallest change; keeps the layering violation and migration coupling.
2. **Separate `data/models/*_model.dart` with Hive annotations (or manual adapters) + mappers; plain domain entities (recommended).** Matches the existing `GameStateModel`/`AudioMetricsModel` pattern. Store durations as `int` milliseconds.
3. **Replace Hive** (sqflite/drift/shared_preferences/JSON file). Larger change; only justified if `hive`'s maintenance status becomes a blocker.

## Proposed decision
Option 2, implemented together with wiring the progress module (roadmap C-3): models in `core/progress/data/models/`, `Hive.initFlutter()` + adapter registration in a bootstrap function called from `main`, providers in `core/progress/presentation/providers/`, tests with a temp-dir Hive. Library swap (option 3 / `hive_ce`) evaluated separately.

## Consequences (if accepted)
- No data migration needed: nothing has ever been persisted (the module was never initialized).
- Domain entities lose Hive imports; `user_progress.g.dart` disappears.
- Must also decide Android `allowBackup` (currently default `true`): backed-up Hive boxes would leave the device via Google backup — see `docs/PROJECT_AUDIT.md` S-4.
