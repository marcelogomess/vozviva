# VozViva — Architecture Review

- Date: 2026-12-06
- Inputs: `README.md`, `ARCHITECTURE.md`, full source review, probe tests, `docs/PROJECT_AUDIT.md`.
- Principle applied: change only what is evidenced to be broken; propose the rest with alternatives.

## 1. Documented vs. implemented

| Documented component | State | Evidence |
|---|---|---|
| Clean Architecture + Feature-First folders | Implemented | `lib/core`, `lib/features`, `lib/shared` |
| DetectVolume (RMS) | Implemented, tested | `detect_volume.dart` |
| DetectDuration | Implemented; was broken by the caller, fixed | ADR 0003 |
| DetectPitch (autocorrelation) | Implemented; unusable at normal levels; off by default | `detect_pitch_test.dart` |
| AudioEventBus | Implemented; lifecycle was broken, fixed | ADR 0002 |
| GameEngineRepository / ProcessVocalInput / AdaptDifficulty / CalculateProgress | Domain exists, **not used by any UI** | no references from `features/` |
| ProgressRepository / UserProgress / SessionStats | Code exists, **never initialized or provided** | `main.dart` comments out `Hive.initFlutter()` |
| AdaptiveSettings | Entity exists; nothing reads it to adjust audio config | — |
| Permissions module | Use cases exist, **unused** | page calls `permission_handler` |
| DI container | Comment-only file; real DI is Riverpod | `core/di/injection_container.dart` |
| Game template | UI shell, no audio | `template_game_widget.dart` |
| Flow `… → GameEngine → GameState → UI` | **Missing**: page → own `setState` score | `volume_game_page.dart` |
| Tests (unit/widget/integration) | Unit + widget; "integration" folder holds unit-level tests | `test/` |

Exists in code but not in docs: `AudioMetrics`/`getCurrentMetrics`, `GameEvent`, `GameStateModel`, `CircularGameProgressIndicator`, `AppLifecycleListener` mic handling and `Pcm16Decoder` (new), `tool/check.sh` (new).

## 2. Layer-by-layer assessment

### Domain
- Entities are immutable `Equatable`s; events are `sealed` — keep.
- **Violations**: `core/permissions/domain/usecases/*` import `permission_handler`; `core/progress/domain/entities/user_progress.dart` imports `hive` (ADR 0004 proposed). `DetectDuration` is a stateful "use case" — acceptable, but it is really a domain service owned by one pipeline (now guaranteed by keepAlive).
- `GameResult.wasSuccessful` and `GameStateFinished.isSuccess` encode a pass/fail notion. Keep as internal signals for adaptation, but no UI should present "failure" (product principle 2).

### Data
- Repositories translate exceptions → `Failure` consistently.
- `AudioProcessorRepositoryImpl` now has a clock seam and resets after failed starts.
- `ProgressRepositoryImpl.updateProgressWithResult` treats each interaction as a "game played" (`gamesPlayed + 1` per result) and adds a fixed 1 s of play time — semantics to revisit when wiring (C-3).
- Failure types: `CacheFailure` is used for game-engine logic errors ("Game is not running") — misleading; add a `GameFailure` when the engine is wired.

### Presentation
- Riverpod code-gen used consistently. Lifetime rules now documented (`vozviva-riverpod`).
- `VolumeGamePage` mixes UI, permission flow, audio lifecycle and game rules. The lifecycle part is now correct; game rules should move to the domain (C-2).
- No navigation: `MaterialApp.home` is the volume game. A home/game-selection screen and a router decision are needed before a second game (P-1 in roadmap).
- Loading/empty/error states: start is effectively instant; permission-denied and audio-error states are now handled with messages; no explicit "starting…" state.

## 3. Audio architecture

Pipeline and contracts are documented in `.claude/skills/vozviva-audio-engine/` (SKILL + `references/algorithms.md`).

| Concern | Assessment |
|---|---|
| Stream lifecycle | Fixed: keepAlive + explicit ownership; idempotent start/stop; failure recovery; stop on dispose/background. |
| Permissions | Works for Android; iOS blocked by missing project; double permission check (page + `recorder.hasPermission()`). |
| Resource management | Subscriptions/controllers/timers closed on stop; data source disposed with the provider container. |
| Memory | One `Int16List` + one `List<double>` (pitch only) per chunk; no accumulation. OK. |
| RMS | Correct math; **calibration is the problem** (D-1). Linear RMS is a poor perceptual scale — consider dBFS mapping for UI. |
| Duration | Fixed; reported duration includes the silence window (documented). |
| Pitch | Correct only for loud, clean tones; see A-8. Not used by any game. |
| Noise | None beyond a fixed threshold and the min-duration filter. |
| Latency | Volume: one chunk (plugin-dependent, typically 10–100 ms). End-of-sound: `silenceThreshold` + ≤100 ms. |
| Reliability across devices | Unknown — no device testing has been recorded. OEM AGC/noise suppression may change RMS levels substantially. |
| Battery | Mic + 10 Hz timer only while playing; pitch (if enabled) is the main CPU cost. Screen may sleep during play (`wakelock_plus` unused) — decide. |
| On-device guarantee | Holds: only `startStream`; no persistence; no network code; privacy guard tests added. |

## 4. Game architecture

Is the engine a reusable foundation? **Not yet.** What exists is a reasonable vocabulary (state, result, difficulty) but:

1. No single place turns `AudioEvent`s into `GameResult`s for a specific game: `ProcessVocalInput` has one provider returning the base implementation that always fails; there is no per-game binding.
2. `GameEngineRepositoryImpl` holds `_recentResults` across all games (single instance).
3. `AdaptDifficulty` both adapts level and increments `interactionsCount` — mixing responsibilities.
4. `GameStatePaused` lacks level/interactions, so resume resets them; `elapsedTime` is never ticked.
5. Session statistics are not produced by the game loop.

### Proposed direction (C-2, needs approval before implementation)

```
features/<game>/domain/<game>_rules.dart   implements ProcessVocalInput   (pure, tested)
core/games/presentation/providers/game_session_provider.dart
    GameSession(gameId, rules) — family provider, autoDispose, watched by the page
      • subscribes to AudioEventBus while running
      • rules(event, state) → GameResult → new GameState (score, interactions)
      • AdaptDifficulty on results (per-session history)
      • ticks elapsedTime; exposes state to UI
features/<game>/presentation/pages        render GameState; start/stop via GameSession
```

- Why: removes duplicated audio/lifecycle code from every page; makes rules testable without widgets; gives adaptive difficulty and progress a single hook.
- Affected: `core/games/*`, `features/game_1`, `features/game_template`.
- Migration risk: low–medium (one game); behavior must be pinned first by the existing page widget tests.
- Tests: rules unit tests; GameSession ProviderContainer tests with `FakeAudioProcessorRepository`; existing page tests must keep passing.

Alternative considered: keep per-page logic and only extract rules. Cheaper now, but every game re-implements lifecycle and session tracking — rejected for the medium term.

## 5. Changes made in this engagement (with justification)

| Change | Why | Modules | Risk | Tests |
|---|---|---|---|---|
| keepAlive audio providers; bus owns stop-on-dispose; idempotent start/stop | A-1 (probe-confirmed) | core/audio/presentation | Low; pipeline now app-lived | bus provider tests |
| Page stops mic on dispose/onHide; neutral messages; permanently-denied path | A-4, R-2 | features/game_1 | Low | page widget tests |
| `Pcm16Decoder` | A-3 | core/audio/data | Low | decoder tests |
| Duration fixes and semantics | A-2, A-7 | core/audio/data, domain | Behavior change: clicks no longer yield `SoundEnded` | repository + duration tests |
| Repository resets after failed start; clock seam | A-6, testability | core/audio/data | Low | repository tests |
| Responsive `VolumeGameWidget`, min-size `GameButton` | U-2 | features/game_1, shared | Visual: button may grow with large fonts | page/app/button tests |
| Remove `INTERNET` from release manifest | S-1 | android | None for an offline app | privacy guard test |
| Lints: exclude generated, strict casts/raw types, async/stream lints | Q | config | None | analyzer clean |
| Fix broken tests; remove unused `mockito`; add `fake_async` (already transitive) | T-1 | test, pubspec | None | — |

## 6. Pending decisions (owner input required)

| ID | Decision | Options | Recommendation |
|---|---|---|---|
| D-1 | How loud must a vocalization be to count? | (a) keep fixed 0.3/0.5; (b) lower fixed thresholds (e.g. 0.05/0.1) after device measurement; (c) calibrate per session against ambient noise; (d) caregiver sensitivity slider stored in `AdaptiveSettings` | (c)+(d), with (b) as an interim step after measurements |
| D-2 | Volume-game copy and score prominence | keep / soften ("Faça um som!") / replace score with visual rewards | Soften copy now; visual rewards later |
| D-3 | Android auto-backup of local progress | allow / disable / exclude Hive boxes | Disable or exclude until a privacy notice exists |
| D-4 | Navigation & home screen before game #2 | Navigator 1 routes / go_router | Navigator with named routes (no new dependency) until needs grow |
| D-5 | ADR 0004 (persistence models) | see ADR | Accept |
| D-6 | Keep `wakelock_plus`? | use it during play / remove | Use during active play (screen sleeping mid-game is frustrating) |
