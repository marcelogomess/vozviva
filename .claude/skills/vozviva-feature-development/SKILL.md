---
name: vozviva-feature-development
description: End-to-end workflow for implementing a VozViva feature or substantial change (understand → analyze → plan → implement → validate → document → review), including impact analysis, acceptance criteria and the Definition of Done. Use at the start of any non-trivial task (new game, new capability, refactor touching >1 module, dependency change). For a one-line fix, skip to the relevant specialist skill.
---

# Feature development workflow

Each step names the skill to load. Do not skip steps; scale their depth to the change.

## 1. Understand
- Restate the request in one paragraph. Separate **requested** behavior from **assumed** behavior; list open product questions instead of inventing answers (principle: do not invent requirements).
- Read: `docs/ARCHITECTURE_REVIEW.md` (what actually works), relevant ADRs, `docs/ROADMAP.md` (is it already planned / blocked by something?).

## 2. Analyze (vozviva-architecture, vozviva-security-privacy)
- Affected modules and layers; new cross-module dependencies.
- Does it touch the mic, permissions, persistence, manifests or dependencies? → privacy review now, not at the end.
- Does it depend on unwired components (`core/progress`, `GameEngineRepository`, permissions use cases)? If yes, the plan must include wiring them or explicitly avoid them.
- Risks: migration (Hive schema/typeIds), provider lifetime, platform differences (iOS project incomplete).

## 3. Plan
Write a short plan (in the conversation or PR description):

```
Goal:
Out of scope:
Files to add/change (by layer):
Contracts changed (domain interfaces, events, persisted data):
Tests to add (per vozviva-testing table):
ADR needed? (triggers in vozviva-architecture):
Acceptance criteria (observable, testable):
Open questions for product:
```

Acceptance criteria must be verifiable, e.g. "Given permission granted, when the child vocalizes for 2 s, exactly one SoundEnded with duration 2.0–2.6 s is emitted".

If a decision has significant product/architecture trade-offs, present alternatives and get approval before implementing.

## 4. Implement (vozviva-flutter-development, vozviva-riverpod, vozviva-audio-engine, vozviva-game-development, vozviva-ui-ux)
- Small, reviewable steps; domain first, then data, then presentation.
- Do not mix mass formatting/renames with behavior changes.
- Do not upgrade packages opportunistically.

## 5. Validate (vozviva-testing)
- Codegen → `flutter analyze` → `flutter test`. Record exact counts. Pre-existing failures are reported, not hidden.
- Manual device checks when audio/permissions/lifecycle changed.

## 6. Document
- Update `ARCHITECTURE.md` module status if structure changed; ADR for significant decisions; skill files if a convention changed (skills are the persistent memory for future sessions).
- README only for user-visible setup changes.

## 7. Review (vozviva-code-review)
- Self-review the diff with the code-review checklist before declaring done.

## Definition of Done
1. Architecture consistent (vozviva-architecture checklist).
2. Coding standards followed; touched files formatted.
3. Business logic has unit tests.
4. UI has widget tests (incl. small-screen layout).
5. Loading/error/empty/permission-denied states handled.
6. Accessibility considered (vozviva-ui-ux checklist).
7. Privacy invariants respected (vozviva-security-privacy).
8. Docs/ADRs/skills updated when needed.
9. `flutter analyze` has no errors or warnings in touched files.
10. Relevant tests pass; any failure is reported with cause.
