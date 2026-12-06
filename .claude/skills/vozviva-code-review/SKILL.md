---
name: vozviva-code-review
description: Reviews new or modified VozViva code (a diff, branch, PR or set of files) for architectural compliance, correctness, mic/stream lifecycle, privacy, accessibility, test coverage and regression risk, producing severity-ranked findings. Use when asked to review code or before declaring a feature done.
---

# Code review for VozViva

## Procedure

1. Get the diff (`git diff`, `git diff main...HEAD`, or `gh pr diff <n>`). Read every changed file fully, plus callers of changed public APIs.
2. Classify the change: audio / game / progress / UI / platform config / deps / tests-only. Load the matching specialist skill(s) for their checklists.
3. Walk the checklist below. For each suspected issue, confirm it by reading the code path (and, when cheap, by a test). Drop anything you cannot substantiate.
4. Run (or ask for) `flutter analyze` and `flutter test`; include results.

## Checklist (highest risk first)

**Privacy (CRITICAL if violated)** — vozviva-security-privacy
- Mic started only by explicit action; stopped on stop/dispose/onHide; no `AudioRecorder.start(`.
- No new network-capable dependency, no `INTERNET` in `src/main`, no audio-derived data persisted or logged.

**Lifecycle & correctness**
- Every `StreamSubscription` cancelled, `StreamController` closed, `Timer` cancelled.
- `mounted` checked after `await` in `State`; no `ref` in `dispose`.
- Provider lifetime matches the table in vozviva-riverpod (autoDispose + `ref.read` without listener = bug).
- Audio semantics preserved (event table in vozviva-audio-engine); thresholds from config, not literals.
- Repository returns `Either`; exceptions don't cross layers.

**Architecture** — vozviva-architecture
- Correct module/layer; no domain → Flutter/plugin imports (new ones); no feature → feature imports.
- Game logic not added to widgets/pages (existing debt in `volume_game_page.dart` must not grow).

**Product principles**
- No punishment/failure messaging; any vocalization gets feedback; no specific-sound requirement.

**Accessibility/UI** — vozviva-ui-ux
- Tokens, contrast, ≥48 dp targets, no overflow at small sizes, Semantics for state icons, pt-BR copy without technical errors.

**Tests** — vozviva-testing
- New logic has tests; regressions have a named regression test; no weakened assertions.

**Maintainability**
- No dead code/unused imports; no unrelated reformatting; no opportunistic upgrades; docs/ADR/skills updated when conventions change.

## Output format

```
## Summary
<1–3 sentences: what changed, overall risk, merge recommendation>

## Findings
### [CRITICAL|HIGH|MEDIUM|LOW] <short title>
- Where: path/to/file.dart:LINE
- Problem: <what is wrong>
- Impact: <concrete failure scenario>
- Fix: <specific change>

## Verification
- flutter analyze: <errors/warnings/infos>
- flutter test: <passed/failed>
- Not verified: <what you could not check, e.g. device behavior>
```

Severity: CRITICAL = privacy breach, crash/data loss, mic left on; HIGH = broken feature/lifecycle bug/architecture violation that spreads; MEDIUM = missing tests, a11y failures, maintainability risk; LOW = style/nits. If there are no findings, say so explicitly — do not pad.
