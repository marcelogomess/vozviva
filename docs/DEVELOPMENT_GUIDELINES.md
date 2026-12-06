# VozViva — Development Guidelines

Detailed, task-specific rules live in the Claude Code Skills (`.claude/skills/`, overview in `docs/CLAUDE_SKILLS.md`). This document is the human-facing summary.

## Toolchain

- Flutter 3.38.5 (Dart 3.10). Do not upgrade the SDK or packages opportunistically; upgrades are roadmap items with an ADR.
- Setup:
  ```bash
  flutter pub get
  dart run build_runner build --delete-conflicting-outputs   # *.g.dart is gitignored
  ```
- Quality gate: `./tool/check.sh` (pub get → codegen → analyze → test).
- Without a local SDK (Docker):
  ```bash
  docker run --rm -v "$PWD:/src:ro" -v vozviva-pubcache:/root/.pub-cache \
    ghcr.io/cirruslabs/flutter:3.38.5 bash /src/tool/check.sh --copy
  ```
  `--copy` works on a copy so the host `.dart_tool` is not overwritten.

## Project structure

See `ARCHITECTURE.md` and `vozviva-architecture`. Summary: `core/` (cross-cutting, no feature imports), `features/<game>/` (one folder per game, never importing another feature), `shared/` (UI only). Layers: domain (pure Dart) ← data (plugins/IO) ; presentation (widgets + Riverpod providers).

## Coding conventions

- Identifiers and test names in English; comments, doc comments and UI strings in **pt-BR**.
- Relative imports inside `lib/`; `package:vozviva/...` in tests.
- Files `snake_case.dart`; one public class per file except small sealed hierarchies.
- Suffixes: `*_page.dart`, `*_widget.dart`, `*_provider.dart`, `*_repository.dart` (contract), `*_repository_impl.dart`, `*_datasource.dart`, `*_model.dart`.
- Immutable entities with `Equatable`; `sealed` event hierarchies.
- Repositories return `Future<Either<Failure, T>>`; data layer throws `core/error/exceptions.dart` types internally.
- No magic numbers in logic — `AppConstants` or config entities.
- Inject time (`DateTime Function() now`) into anything with timing logic.

## Formatting & lint

- `dart format` on every file you touch; do not mix mass formatting with behavior changes.
- `analysis_options.yaml`: `flutter_lints` + `strict-casts`, `strict-raw-types`, `unawaited_futures`, `cancel_subscriptions`, `close_sinks`, `avoid_dynamic_calls`, `prefer_final_locals`, etc. Generated files are excluded.
- `// ignore:` only with a comment explaining why.

## Error handling & logging

- UI never shows exception text. Child-facing screens show nothing alarming; caregiver messages are short, neutral pt-BR.
- Log with `debugPrint('[Area] message')`. It is **not** stripped in release: never log audio data, levels over time, or identifiers.
- No crash reporting/analytics SDKs (privacy invariants).

## State management & DI

Riverpod 2.6 code-gen (`vozviva-riverpod`). Key rule: autoDispose providers die when read without listeners; infrastructure with explicit start/stop is `keepAlive` (ADR 0002). Capture notifiers in `initState` if `dispose` needs them.

## Privacy rules (non-negotiable)

On-device audio only, no recording, no network, mic only while playing, persist aggregates only. Details and red flags: `vozviva-security-privacy`. `test/privacy/privacy_guard_test.dart` must stay green.

## Testing conventions

`test/` mirrors `lib/`. Use the fakes in `test/helpers/audio_fakes.dart`; `fakeAsync` + injected clock for timing; `ProviderContainer`/`ProviderScope` overrides; mock the permission method channel in widget tests. Characterization tests pin current behavior before algorithm changes. Details: `vozviva-testing`.

## Code generation

- Riverpod and Hive generators via `build_runner`. Re-run after changing annotated code. Generated code is never committed or edited.

## Documentation

- `ARCHITECTURE.md`: intended structure + implementation status.
- `docs/ARCHITECTURE_REVIEW.md`: actual state, gaps, pending decisions.
- `docs/decisions/`: ADRs for significant decisions (triggers in `docs/decisions/README.md`).
- Skills: update the relevant `SKILL.md` when a convention changes — they are the persistent memory for future Claude Code sessions.

## Git workflow

- `main` is the integration branch. Work on short-lived branches: `feat/…`, `fix/…`, `chore/…`, `docs/…`.
- Small, reviewable commits; imperative subject, e.g. `fix(audio): keep pipeline alive while capturing`. Conventional-commit prefixes recommended (`feat`, `fix`, `refactor`, `test`, `docs`, `chore`).
- Never commit: `local.properties`, keystores/`key.properties`, `.dart_tool/`, `build/`, `*.g.dart`.
- PR description: what/why, linked roadmap item/ADR, test results, device validation notes for audio changes.
- Review with the `vozviva-code-review` checklist.

## Definition of Done

A feature is complete only when:

1. Its architecture is consistent with the project (`vozviva-architecture` checklist).
2. Its implementation follows these coding standards; touched files are formatted.
3. Its business logic has unit tests.
4. Its UI has widget tests, including a small-screen layout check.
5. Its loading, error, empty and permission-denied states are handled.
6. Its accessibility requirements are considered (`vozviva-ui-ux` checklist).
7. Its privacy requirements are respected (`vozviva-security-privacy`); privacy guard tests pass.
8. Its documentation (ARCHITECTURE/ADR/skills) is updated when necessary.
9. `flutter analyze` passes with no errors or warnings.
10. Relevant tests pass; any remaining failure is reported with its cause.
