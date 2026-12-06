# 0001 — Clean Architecture + Feature-First with Riverpod as DI

- Status: Accepted (records the decision already present in the initial commit `eb7fdc4`)
- Date: 2026-12-06

## Context
VozViva will host several small vocalization games that share one audio pipeline, one progress system and one design system. The initial structure (`ARCHITECTURE.md`) already splits the code into `core/` (cross-cutting), `features/` (one folder per game) and `shared/` (UI), each with domain/data/presentation layers, and uses Riverpod code-gen providers for dependency injection.

## Problem
Without an explicit record, each session/contributor re-decides structure, and the audit found partial drift (plugins imported in domain, game logic in pages, unused DI file).

## Alternatives considered
1. **Keep Clean Architecture + Feature-First (current).** Clear seams for testing audio without a microphone; games isolated from each other. Cost: boilerplate for very small modules.
2. **Flat feature folders without layers.** Less ceremony, but audio/game rules would mix with widgets — exactly the debt already visible in `volume_game_page.dart`.
3. **get_it/injectable for DI.** Adds a second container next to Riverpod; no benefit since Riverpod already provides overrides for tests.

## Decision
Keep option 1. Riverpod providers are the only DI mechanism. Domain stays free of Flutter and plugins (existing violations are tracked as debt, not precedent). Rules are encoded in `.claude/skills/vozviva-architecture/SKILL.md`.

## Consequences
- New games follow `features/<game>/{domain,presentation}` and reuse `core/audio` via `AudioEventBus`.
- `lib/core/di/injection_container.dart` is documentation only; it may be removed later.
- Layer violations listed in `docs/ARCHITECTURE_REVIEW.md` must be fixed incrementally (roadmap F-3, C-3).
