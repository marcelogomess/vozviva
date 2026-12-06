# VozViva — Roadmap

Prioritised from the audit (`docs/PROJECT_AUDIT.md`) and review (`docs/ARCHITECTURE_REVIEW.md`). Items depending on a pending decision (D-x) are marked. Priority: P0 (blocker) → P3 (later). Nothing here is a commitment to build all items; product evolution items in particular are options to validate.

## Foundation

### F-1 Device validation of the audio pipeline — P0
- Description: run the volume game on ≥2 Android devices (low-end, recent); follow the checklist in `vozviva-audio-engine` §Change protocol; record RMS levels for quiet/normal/loud child-distance vocalizations in quiet and noisy rooms.
- Value: the fixes in ADR 0002/0003 are verified only in tests; measurements feed D-1.
- Technical impact: none (measurement); may add a debug-only RMS overlay.
- Dependencies: F-2 (buildable APK).
- Acceptance: written results table; mic indicator off after leaving the page and after backgrounding; a 2 s vocalization yields one `SoundEnded`.

### F-2 Build configuration cleanup — P0
- Description: Android: keep a single Gradle DSL (KTS, as current Flutter generates), align AGP/Kotlin/Gradle versions, Java 17 targets, real release signing config (keystore outside git). iOS: regenerate the Runner project (`flutter create --platforms=ios .`), add `PERMISSION_MICROPHONE=1` to the Podfile, keep `NSMicrophoneUsageDescription`.
- Value: reproducible builds on both platforms.
- Impact: `android/`, `ios/` only.
- Dependencies: macOS for iOS.
- Acceptance: `flutter build apk` and `flutter build ios --no-codesign` succeed in CI or documented machine; mic permission prompt appears on iOS.

### F-3 Layer boundary fixes — P1
- Description: permissions: domain contract + data implementation + provider; page uses it; remove duplicate `recorder.hasPermission()` check or keep it as a guard only. Progress: ADR 0004.
- Value: testable permission flow; domain free of plugins.
- Dependencies: ADR 0004 approval (for the progress half).
- Acceptance: no `package:permission_handler`/`hive` imports under `lib/core/*/domain`; permission flow unit-tested.

### F-4 Accessible color tokens — P1 (Decision: brand)
- Description: raise primary action contrast to ≥ 4.5:1 (or ≥ 3:1 for ≥ 24 px text) — e.g. darker primary for fills; fix visualizer text; add `Semantics` to state icons; respect reduced motion.
- Value: usability for children with low vision; store accessibility reviews.
- Acceptance: contrast table in `vozviva-ui-ux` all passing; widget test asserts semantics labels.

### F-5 Engineering hygiene & CI — P1
- Description: one format-only commit; `git rm --cached` for `android/local.properties`, `ios/Flutter/Generated.xcconfig`, `ios/Flutter/flutter_export_environment.sh`, `ios/Flutter/ephemeral/*`, `GeneratedPluginRegistrant.*`; CI job running `tool/check.sh` + `dart format --set-exit-if-changed`; remove unused deps/constants/files.
- Value: clean diffs, no machine paths in git, regressions caught automatically.
- Acceptance: CI green on `main`; `dart format` clean.

## Core capabilities

### C-1 Volume calibration & noise handling — P0 (Decision D-1)
- Description: measure ambient RMS for ~1 s at start, set threshold relative to it (with floor/ceiling), add start/stop hysteresis; optional caregiver sensitivity in `AdaptiveSettings`; dB-scaled visual mapping.
- Value: children at normal volume get feedback — the product's core promise.
- Impact: `core/audio` (new calibration step, `AudioConfig`), `shared/widgets/audio_visualizer.dart`.
- Dependencies: F-1 data.
- Acceptance: with recorded device levels, normal vocalization triggers `SoundStarted` in quiet and moderately noisy rooms; TV-level background does not trigger continuously; characterization tests updated.

### C-2 Game session engine — P1 (approval of the proposal in ARCHITECTURE_REVIEW §4)
- Description: `GameSession` provider that binds `AudioEventBus` + per-game rules + `GameState` + difficulty; move volume-game rules into `features/game_1/domain`; fix pause/resume state and elapsed time; make `game_template` functional on top of it.
- Value: new games without duplicating audio/lifecycle code; real adaptive difficulty.
- Dependencies: none hard; C-1 influences rules.
- Acceptance: volume game behavior unchanged (existing widget tests pass); rules unit-tested; template game reacts to voice.

### C-3 Progress persistence — P2 (ADR 0004, D-3)
- Description: bootstrap Hive in `main`, persistence models + mappers, providers, session start/end hooks from `GameSession`, correct `gamesPlayed` semantics, local "apagar dados" action.
- Value: adaptation across sessions; caregiver can see progress.
- Dependencies: C-2, ADR 0004, D-3.
- Acceptance: progress survives restart (integration test with temp dir); nothing audio-derived beyond aggregates is stored (privacy test extended); data deletion works.

### C-4 Adaptive difficulty that only makes things easier to succeed — P2
- Description: use level to adjust *sensitivity/targets* (never to remove feedback); based on per-session history.
- Dependencies: C-2, C-1.
- Acceptance: unit tests; no level ever reduces feedback for a vocalization.

### C-5 Shared game UI kit — P2
- Description: extract reusable reward/feedback widgets (animated response to `SoundStarted`, celebratory but calm), start/stop control, permission rationale view.
- Dependencies: C-2, F-4.
- Acceptance: used by ≥2 games; widget tests incl. small screens.

### C-6 Pitch detection rework — P3
- Description: normalized autocorrelation/YIN with energy gate, configurable range (children's F0), off the UI isolate.
- Dependencies: product need (a pitch-based game).
- Acceptance: characterization tests updated; detects 150–600 Hz tones at amplitude 0.1; CPU budget measured on low-end device.

## Product evolution (validate with users/therapists before building)

### P-1 Home & navigation — P1 (D-4)
Home screen with large game tiles; caregiver area separated (e.g., long-press). Needed before a second game. Acceptance: navigation tests; mic never active on home.

### P-2 Improve the volume game — P1 (D-1, D-2)
Reward any vocalization (`SoundStarted`) with immediate visual response; replace "Fale mais alto" pressure copy; optional calm sound feedback. Acceptance: any vocalization ≥ calibrated threshold gets feedback < 200 ms (widget test with fake events).

### P-3 Second game (e.g., duration-based "keep the balloon flying") — P2
Built on C-2 to prove the engine. Acceptance: no audio code inside the feature.

### P-4 Caregiver progress view — P3
Simple, non-judgmental summaries from C-3 (sessions, vocalizations). Depends on C-3 and privacy notice.

### P-5 Personalization — P3
Sensitivity, colors/contrast mode, sound on/off, reduced motion. Depends on C-1, F-4.

### P-6 Privacy & compliance package — P1 (before any public release)
Privacy notice (pt-BR, accessible), guardian consent screen, data deletion, store data-safety forms, replace "LGPD/COPPA compliant" claim with verified statements. Requires legal review.
