---
name: vozviva-architecture
description: Enforces VozViva's Clean Architecture + Feature-First boundaries (core/, features/, shared/; domain/data/presentation layers; Riverpod as DI). Use when creating or moving files, adding a module, adding a dependency between modules, introducing a repository/use case/provider, or judging whether a design fits the project. Not for widget styling (vozviva-ui-ux) or audio algorithm details (vozviva-audio-engine).
---

# VozViva architecture

Source of truth: `ARCHITECTURE.md` (intended structure), `docs/ARCHITECTURE_REVIEW.md` (actual state, gaps), `docs/decisions/` (ADRs). Read the review before proposing structural changes — several documented components are not wired yet.

## Module map (actual)

| Path | Role | Status |
|---|---|---|
| `lib/core/audio/` | Mic capture → `AudioEvent` stream | Working, tested |
| `lib/core/games/` | `GameState`, `GameResult`, adaptive difficulty | Domain exists; **no game uses `GameEngineRepository` yet** |
| `lib/core/progress/` | Hive persistence of aggregates | **Not wired** (Hive never initialized, adapters not registered, no providers) |
| `lib/core/permissions/` | Mic permission use cases | **Unused**; page calls `permission_handler` directly |
| `lib/core/di/` | Comment-only file | DI is Riverpod providers per module |
| `lib/core/error/` | `Exception`s (data) and `Failure`s (domain) | Used |
| `lib/features/game_1/` | Volume game (only playable screen) | Rules live in the page (debt) |
| `lib/features/game_template/` | Template | UI shell only; no audio wiring |
| `lib/shared/` | `AppTheme`, `AppColors`, `GameButton`, `AudioVisualizer`, progress widgets | Used |

## Dependency rules

```
features/*  ──►  core/*  ──►  (nothing in features/)
    │              │
    └──► shared/ ◄─┘   shared/ never imports core/ or features/
```

Inside a module: `presentation → domain ← data`.

1. **domain/** imports only Dart, `equatable`, `dartz`, other modules' `domain/`. Never `package:flutter/*`, plugins (`record`, `permission_handler`, `hive`), or `data/`.
   - Known violations to fix, not copy: `core/permissions/domain/usecases/*` import `permission_handler`; `core/progress/domain/entities/user_progress.dart` carries Hive annotations (see proposed ADR 0004).
2. **data/** implements domain contracts. Catches plugin/IO exceptions, throws `core/error/exceptions.dart` types internally, and converts to `Failure` at the repository boundary.
3. **presentation/** holds pages, widgets and Riverpod providers. Providers are the composition root — they `new` up data-layer classes. Widgets never instantiate repositories or data sources.
4. A feature never imports another feature. Shared game logic goes to `core/games/`; shared widgets to `shared/widgets/`.
5. `core/games` may depend on `core/audio/domain` (it consumes `AudioEvent`). The reverse is forbidden.

## Patterns that are already decided

- **Repository results**: `Future<Either<Failure, T>>` (dartz). Do not throw across a repository interface. Do not introduce a second result type.
- **Events/state**: `sealed class` + `Equatable` (see `audio_event.dart`, `game_event.dart`).
- **DI**: `@riverpod` code-gen providers living in `<module>/presentation/providers/`. No get_it/service locator. Details → `vozviva-riverpod`.
- **Hardware/long-lived resources** (mic pipeline) are `@Riverpod(keepAlive: true)` with explicit start/stop ownership (ADR 0002).
- **Constants**: tunables in `core/utils/constants.dart`; per-session values in config entities (`AudioConfig`, `TemplateGameConfig`).
- **Testability seams**: inject clocks (`DateTime Function() now`) and data sources via constructors.

## When a change needs an ADR

Write `docs/decisions/NNNN-title.md` (Context, Problem, Alternatives, Decision, Consequences) when the change: adds/replaces a package in `dependencies`, changes a public contract in `core/*/domain`, changes provider lifetime of shared infrastructure, changes what is persisted, or alters audio event semantics. Not for local refactors.

## Checklist (run before finishing structural work)

- [ ] New file is in the right module and layer (table above).
- [ ] No forbidden imports (`grep -rn "package:flutter\|package:record\|package:hive\|package:permission_handler" lib/core/*/domain` returns only the known violations).
- [ ] Repository methods return `Either<Failure, T>`.
- [ ] Providers for new classes exist and tests can override them.
- [ ] No feature→feature import; `shared/` has no `core/` import.
- [ ] Documented-but-missing components were not assumed to work.
- [ ] ADR written if one of the triggers above applies; `ARCHITECTURE.md` updated if the module map changed.

## Output

When asked to evaluate a design, answer with: verdict (fits / fits with changes / does not fit), the rules involved, concrete file paths to create or change, and migration risk.
