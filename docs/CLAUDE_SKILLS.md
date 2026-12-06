# Claude Code Skills for VozViva

Project skills live in `.claude/skills/<name>/SKILL.md`. Claude Code loads a skill automatically when the task matches its `description`, or explicitly with `/<name>` (e.g. `/vozviva-code-review`). They encode decisions specific to this repository — not generic Flutter advice — so future sessions stay consistent.

## Catalogue

| Skill | Responsibility | Invoke when | Don't use for |
|---|---|---|---|
| `vozviva-architecture` | Module map (with real implementation status), dependency rules, decided patterns, ADR triggers | Creating/moving files, new modules, cross-module deps, design evaluation | Styling, audio math |
| `vozviva-flutter-development` | Dart/Flutter conventions as practiced here (language, imports, errors, async hygiene, widget split, toolchain) | Writing/editing any Dart code | Provider lifetimes (riverpod), visual rules (ui-ux) |
| `vozviva-riverpod` | Riverpod 2.6 code-gen usage, lifetime table (autoDispose vs keepAlive), ref rules, provider tests | Any provider/Notifier/ref change | Layer placement |
| `vozviva-audio-engine` | Pipeline files, event contract, mic lifecycle contract, algorithms + measured limits (`references/algorithms.md`), change protocol | Anything under `lib/core/audio`, new AudioEvent consumers, thresholds | Game rules |
| `vozviva-game-development` | Honest engine status, product rules for games, new-game structure, page skeleton, tests | New game, changes to game_1/template/core/games | Detector changes |
| `vozviva-ui-ux` | Tokens, measured contrast table, targets, responsive sizes, copy rules, motion, semantics | Screens, widgets, colors, copy, animations | — |
| `vozviva-testing` | Test layout, mic-free audio testing, fakeAsync + clock, permission channel mock, what each change needs, how to run | Writing/fixing tests, deciding coverage | — |
| `vozviva-security-privacy` | Privacy invariants, red flags, platform permission specifics, LGPD notes | Mic, permissions, manifests, persistence, logging, new deps | — |
| `vozviva-feature-development` | 7-step workflow, plan template, acceptance criteria, Definition of Done | Start of any non-trivial task | One-line fixes |
| `vozviva-code-review` | Review procedure, risk-ordered checklist, findings format | Reviewing diffs/PRs; self-review before "done" | — |

No other skills were created: the audit did not reveal a recurring task that the ten above do not cover. A candidate for later is a `vozviva-release` skill once F-2 (build cleanup) defines a real release process.

## How they work together

```
vozviva-feature-development  (orchestrates)
  ├─ Understand/Analyze ─► vozviva-architecture, vozviva-security-privacy
  ├─ Implement ──────────► vozviva-flutter-development
  │                        + vozviva-riverpod (providers)
  │                        + vozviva-audio-engine (core/audio)
  │                        + vozviva-game-development (games)
  │                        + vozviva-ui-ux (screens)
  ├─ Validate ───────────► vozviva-testing
  └─ Review ─────────────► vozviva-code-review (pulls checklists from the others)
```

Each skill owns its topic; others link to it rather than repeating it (e.g., lifecycle rules live in `vozviva-audio-engine`, provider mechanics in `vozviva-riverpod`).

## Recommended workflows

- **New game**: `/vozviva-feature-development` → plan → `vozviva-game-development` (structure, page skeleton) → `vozviva-testing` → `/vozviva-code-review`.
- **Tune audio detection**: `vozviva-audio-engine` change protocol (characterize → change → update algorithms.md/ADR → device checklist) → `vozviva-security-privacy` quick check → review.
- **UI change**: `vozviva-ui-ux` checklist (contrast, sizes, copy) → widget tests at small sizes → review.
- **Dependency change**: `vozviva-architecture` (ADR trigger) + `vozviva-security-privacy` (network/analytics check) before adding.
- **Code review**: `/vozviva-code-review` on the diff; findings ranked CRITICAL→LOW.

## Maintaining the skills

- When an ADR changes a convention, update the affected `SKILL.md` in the same PR.
- Keep the "known gaps"/"honest current state" sections current — stale status is worse than none.
- Keep each skill focused; if one grows past ~150 lines, move detail into `references/`.
