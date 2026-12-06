# VozViva — notes for Claude Code

Flutter app that encourages spontaneous vocalization in non-verbal / minimally verbal children through games. Audio is processed **only on-device, only in memory**.

## Non-negotiables
- Never record, store or transmit audio; mic only via `AudioStreamDataSource.startStream`; no network packages; no `INTERNET` in `android/app/src/main`. `test/privacy/` must stay green.
- Every vocalization is valid: no punishment, no failure UI, no specific-sound requirement.
- Don't invent product requirements — list open questions (see pending decisions in `docs/ARCHITECTURE_REVIEW.md` §6).
- No opportunistic package/SDK upgrades; ADR first (`docs/decisions/`).

## Where things are
- Actual state & gaps: `docs/ARCHITECTURE_REVIEW.md` (several documented modules are not wired — check before relying on them).
- Skills with project rules: `.claude/skills/vozviva-*` (index: `docs/CLAUDE_SKILLS.md`). Start non-trivial work with `vozviva-feature-development`.

## Commands
```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # *.g.dart is gitignored
flutter analyze && flutter test                           # or ./tool/check.sh
```
No local Flutter SDK on this machine at the time of writing; use the Docker command in `docs/DEVELOPMENT_GUIDELINES.md` (Flutter 3.38.5).
