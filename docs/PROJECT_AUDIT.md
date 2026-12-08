# VozViva — Project Audit

- Date: 2026-12-06
- Scope: whole repository (`lib/`, `test/`, `android/`, `ios/`, configs, docs) at commit `eb7fdc4` plus the uncommitted working-tree changes present at the start of the audit.
- Toolchain used: Flutter 3.38.5 / Dart 3.10.4 in Docker (`ghcr.io/cirruslabs/flutter:3.38.5`) — the SDK recorded in `.dart_tool` (`C:\Flutter\flutter`) is no longer installed on the machine.
- Status legend: **Fixed** (in this engagement, with tests) · **Open** · **Decision** (needs product/owner input).

## 1. Executive summary

VozViva has a sensible skeleton (Clean Architecture + Feature-First, a dedicated on-device audio pipeline, Riverpod DI, a small design system) but it was not yet a working product:

- **The only game could not receive audio.** All audio providers were `autoDispose` and the page used them only through `ref.read`; a probe test showed the pipeline tearing itself down right after `start()` (0 events delivered). Fixed (ADR 0002).
- **Duration detection was broken**: every sustained vocalization was chopped into ~0.5 s pieces, and the noise filter could never reject anything. Fixed (ADR 0003).
- **The test suite did not compile** (2 of 9 files), and the analyzer reported 3 errors and 9 warnings. Now: 0 analyzer issues, 61/61 tests passing.
- **Most of the documented architecture is scaffolding**: the game engine, progress/persistence and permission modules exist but are not used by any screen; Hive is never initialized and its generated adapters would fail on `Duration` fields.
- **Default volume thresholds are far above normal speech levels**, so children speaking at a normal volume rarely trigger events and almost never score in the volume game. This conflicts with the core product principle ("every vocalization is valid") and needs a product decision (D-1).
- **iOS cannot be built** (Xcode project missing) and the Android Gradle configuration is duplicated (Groovy and Kotlin DSL files with different plugin versions).
- **Privacy posture is good in design and mostly in code**: audio is processed in memory via `startStream`, nothing is stored or sent. The release manifest requested `INTERNET` (removed), the mic was not released when leaving the page or backgrounding (fixed), and Android auto-backup would copy future progress data off-device (open).

## 2. Current architecture (as implemented)

```
main.dart ─► ProviderScope ─► VozVivaApp(MaterialApp, home: VolumeGamePage)   (no routing, no home screen)

features/game_1  VolumeGamePage ── AudioEventBus (core/audio) ──► AudioProcessorRepositoryImpl ──► AudioStreamDataSource ──► record
                 (score & rules in page state)       │                     DetectVolume / DetectDuration / DetectPitch
                                                      └─ GameStateNotifier (core/games) — only start/pause called

core/games       GameEngineRepository, AdaptDifficulty, CalculateProgress, ProcessVocalInput   — not used by any page
core/progress    ProgressRepository + Hive datasource                                            — not initialized / not provided
core/permissions RequestMicrophonePermission, CheckPermissionStatus                              — not used
features/game_template  config + UI shell                                                        — no audio wiring
shared/          AppTheme, AppColors, GameButton, AudioVisualizer, GameProgressIndicator
```

Data flow actually exercised: `Mic → AudioStreamDataSource → AudioProcessorRepository → AudioEvent → AudioEventBus → VolumeGamePage`. The documented continuation `→ GameEngine → GameState → UI` does not exist yet; the page computes the score itself.

## 3. Technology stack (resolved versions from `pubspec.lock`)

| Area | Package | Version | Notes |
|---|---|---|---|
| Framework | Flutter / Dart | 3.38.5 / 3.10 | SDK constraint `>=3.0.0 <4.0.0` |
| State/DI | flutter_riverpod, riverpod_annotation | 2.6.1 | Riverpod 3 available, not adopted |
| Codegen | riverpod_generator, build_runner | 2.4.0 | Generates deprecated `XxxRef` types (infos only) |
| Audio | record | 6.1.2 | `startStream` PCM16; upgraded from 5.x in the uncommitted changes |
| Permissions | permission_handler | 12.0.1 | iOS requires Podfile macro (project missing) |
| Storage | hive, hive_flutter, hive_generator | 2.2.3 / 1.1.0 / 2.0.1 | No release since 2022; `hive_ce` fork exists |
| FP | dartz | 0.10.1 | Unmaintained since 2022; used only for `Either` |
| Misc | equatable 2.x, wakelock_plus 1.4.0 (unused), cupertino_icons (unused) | | |
| Tests | flutter_test, mocktail 1.0.4, fake_async 1.3.3 | | mockito removed (unused, duplicated mocktail) |
| Lints | flutter_lints 6.0.0 | | |
| Android | AGP 8.6.0 / Kotlin 2.1.0 (Groovy) **and** AGP 8.11.1 / Kotlin 2.2.20 (KTS); Gradle wrapper 9.7.1; compile/target SDK 36 | | See P-2 |

## 4. Modules and responsibilities

| Module | Responsibility | Implementation state |
|---|---|---|
| `core/audio` | Mic capture, PCM decoding, RMS, duration, pitch, event bus | Working; now tested (decoder, repository, bus) |
| `core/games` | Game state machine, results, difficulty, progress % | Domain only; `BaseProcessVocalInput` always "unsuccessful"; `elapsedTime` never updated |
| `core/progress` | Persist per-game aggregates, session stats, adaptive settings | Not wired; would crash on first write (Duration) |
| `core/permissions` | Mic permission use cases | Unused; domain imports plugin |
| `core/error` | Exceptions/Failures | Used by audio and progress |
| `core/utils` | Constants, extensions | `audioChunkSize`, `adaptiveStep`, min/max volume constants unused |
| `core/di` | — | Comment-only file |
| `features/game_1` | Volume game | Playable; rules in page |
| `features/game_template` | Starter for new games | Visual shell, no audio |
| `shared` | Theme, colors, 3 widgets | Used; contrast issues |

## 5. Architecture strengths

- Clear module split and consistent folder conventions; easy to navigate.
- Audio domain events as a `sealed class` — exhaustive handling is possible.
- Repository boundary with `Either<Failure, T>`; exceptions don't leak to UI.
- On-device-only audio by construction (`startStream`, no file path, no network code).
- Detectors are pure classes — easy to unit test with synthetic signals.
- Theme centralised in `AppTheme`/`AppColors` with large type and touch targets.

## 6–13. Findings

Each finding: problem → impact → recommendation (and status).

### CRITICAL

**A-1 Audio pipeline destroyed after start (autoDispose + `ref.read`)** — *Fixed*
- Problem: `@riverpod` providers are autoDispose; `VolumeGamePage` only `ref.read` the bus. Probe test: repository disposed, bus stream closed, 0 events.
- Impact: the volume game never reacts; the real data source's `dispose()` stops the recorder.
- Fix: keepAlive audio providers, idempotent `start/stop`, explicit ownership (ADR 0002). Regression test `audio_event_bus_provider_test.dart`.

**A-2 Sustained vocalizations split into ~0.5 s fragments** — *Fixed*
- Problem: `onSoundStarted` called only on the first loud chunk; `last` never advanced.
- Impact: any duration-based feedback is wrong; one "aaaa" produced several start/end pairs.
- Fix: update on every loud chunk (ADR 0003). Regression test: 2 s sound → exactly one `SoundEnded` of 1.9–2.6 s.

### HIGH

**A-3 PCM conversion read the whole backing buffer** — *Fixed*. `data.buffer.asInt16List()` ignored `offsetInBytes` and threw on odd lengths → garbage RMS or stream errors depending on device chunking. Now `Pcm16Decoder` (tests for offsets, odd bytes).

**A-4 Microphone stayed open after leaving the page / in background** — *Fixed*. `dispose()` only cancelled the subscription; no lifecycle handling. Now stops on `dispose` and `AppLifecycleListener.onHide`; bus disposal also stops it. Widget test verifies release on dispose.

**A-5 Volume thresholds far above normal speech (Decision D-1)** — *Open*. Default `volumeThreshold` 0.3 RMS ≈ −10 dBFS; volume game scores only above 0.5 (≈ −6 dBFS). A sine at amplitude 0.1 (≈ −23 dBFS, a rough proxy for speech at ~50 cm) has RMS 0.07 (test `detect_volume_test.dart`). Impact: children's vocalizations frequently produce no `SoundStarted` and no points — contradicts principles 1, 2 and 10. Recommendation: per-device calibration (ambient noise floor + relative threshold), dB-scaled visualizer, and reward any `SoundStarted`; requires device measurements and a product decision.

**T-1 Test suite did not compile** — *Fixed*. `widget_test.dart` was the Flutter template (`MyApp` counter) and `calculate_progress_test.dart` passed a removed `isActive` parameter. Both now compile and are meaningful.

**G-1 Game engine not used; rules live in the page** — *Open*. `VolumeGamePage` keeps `_score` and the `volume > 0.5` rule; `GameEngineRepository`, `ProcessVocalInput`, `AdaptDifficulty`, `CalculateProgress` are unused. `resumeGame()` resets level/interactions; `elapsedTime` is never updated; `GameStateModel.toEntity` invents `isSuccess = score > 50`. Impact: every new game would duplicate logic; adaptive difficulty doesn't exist in practice. Recommendation: roadmap C-2.

**D-1 Progress/persistence not wired and would fail** — *Open (ADR 0004 proposed)*. Hive never initialized; adapters never registered; no providers; `Duration` fields have no Hive adapter (runtime `HiveError` on first save); domain entities depend on Hive.

**P-1 iOS project incomplete** — *Open*. `ios/` contains only `Info.plist`, generated registrants and Flutter ephemeral files: no `Runner.xcodeproj`, `AppDelegate`, `Podfile`, storyboards. iOS cannot be built. When regenerating (`flutter create --platforms=ios .`), add `PERMISSION_MICROPHONE=1` to the Podfile (permission_handler), or the mic permission is always denied.

**P-2 Duplicated Android Gradle configuration** — *Open*. `settings.gradle` + `build.gradle` (Groovy; AGP 8.6.0, Kotlin 2.1.0) coexist with untracked `settings.gradle.kts` + `build.gradle.kts` (AGP 8.11.1, Kotlin 2.2.20) generated by a recent `flutter create`; there is no `app/build.gradle.kts`. Gradle wrapper is 9.7.1. Java/Kotlin target 1.8 (deprecated with AGP 8). Release builds are signed with the debug key. Recommendation: keep one DSL (the KTS set that current Flutter generates), align plugin versions, Java 17, proper release signing. See §15 for the build attempt.

**S-1 `INTERNET` permission in the release manifest** — *Fixed*. Removed from `src/main/AndroidManifest.xml` (debug/profile manifests keep it for Flutter tooling). Guarded by `test/privacy/privacy_guard_test.dart`.

**U-1 Insufficient contrast on primary actions** — *Open (Decision)*. White on `primary #6B9BD2` = 2.90:1 (fails WCAG AA even for large text, 3:1) — used by every `GameButton` and the AppBar. Visualizer percentage text 2.55:1. Recommendation: darken primary or use dark text; brand decision (roadmap F-4).

**U-2 Layout overflow on small/landscape screens and large fonts** — *Fixed*. Volume game overflowed 107 px at 800×600; `GameButton` had a fixed width and overflowed with wider text (font scaling). Now constraint-based sizing; tests at 800×600 and text scale 2.0.

### MEDIUM

- **A-6 Failed start locked the pipeline** — *Fixed*: after a `PermissionException`, `_eventController` stayed non-null and every retry returned "Processing already started".
- **A-7 Noise filter never filtered; `silenceThreshold` config ignored; long sounds would be dropped** — *Fixed* (ADR 0003).
- **A-8 Pitch detection practically unusable** — *Open*: un-normalized autocorrelation needs ~78 % full-scale amplitude (characterization test), ignores `AudioConfig` pitch range, O(N×P) on the UI isolate, 400 Hz ceiling below many children's F0. Disabled by default, so no current user impact.
- **A-9 No noise handling** — *Open*: no ambient noise floor, no hysteresis between start/stop thresholds; OEM AGC differences unmeasured.
- **R-1 Permissions bypass the permissions module** — *Open*: page calls `permission_handler` directly; use cases import the plugin from the domain layer; data source also calls `recorder.hasPermission()` (double check).
- **R-2 Raw exception text shown to children** — *Fixed*: SnackBars showed `'Erro de áudio: $e'`; now neutral pt-BR caregiver message, details to `debugPrint`; permanently denied offers "Ajustes".
- **S-2 Machine-specific/generated files tracked in git** — *Open*: `android/local.properties` (local SDK paths), `ios/Flutter/Generated.xcconfig`, `flutter_export_environment.sh`, `ephemeral/*`, `GeneratedPluginRegistrant.*` are versioned. Recommendation: `git rm --cached` them (owner action; affects everyone's checkout).
- **S-3 "LGPD/COPPA compliant" claim in README** — *Open*: no privacy notice, guardian consent flow, or data deletion exists; the claim is a goal, not a verified fact.
- **S-4 Android auto-backup** — *Decision*: `allowBackup` defaults to true; once progress is persisted, Hive boxes may be uploaded to the user's Google backup. Decide before wiring progress.
- **Q-1 Template game is a non-functional shell** — *Open*: new games copying it get no audio; the volume game page is the de-facto template.
- **Q-2 Unformatted code** — *Open*: 35 untouched files fail `dart format`. Recommend one format-only commit.
- **Q-3 No CI** — *Open*: no `.github/` or other pipeline. `tool/check.sh` added as the gate to run in CI.
- **X-1 Performance-pressure copy (Decision D-2)** — "Fale mais alto para ganhar pontos!" and a prominent score contradict principle 10.

### LOW

- Unused dependencies: `wakelock_plus` (likely intended to keep screen on during play — decide), `cupertino_icons`.
- Unused constants (`audioChunkSize`, `adaptiveStep`, `min/maxVolumeThreshold`); empty `session_stats.dart`; comment-only `injection_container.dart`; unused `GameEvent`, `AudioMetrics`/`getCurrentMetrics`.
- `dartz` unmaintained (only `Either` used) — acceptable; revisit with Dart 3 sealed `Result` only if it causes friction.
- Riverpod generator 2.4 emits deprecated `XxxRef` types (now excluded from analysis); migrate with Riverpod 3 as one ADR.
- `test/integration/` contains unit-level tests; no `integration_test/` on-device suite.
- `AudioVisualizer` mic icon has no `Semantics` label; percentages shown to children.
- `debugPrint` is not stripped in release builds — acceptable for short error messages; never log audio-derived data.

## 14. Testing coverage and gaps

Baseline (before changes): 24 tests in 9 files; **2 files failed to compile**; 22 passed. Coverage: detectors (volume, duration), two game use cases, two widgets; the "integration" test only checked that `BaseProcessVocalInput` returns a `GameResult`.

After this engagement: **61 tests, all passing**, adding:
- `Pcm16Decoder` (offsets, odd bytes, sign handling);
- repository timing with `fakeAsync` + injected clock (sustained sound, custom silence, long sound, noise, lifecycle, failure recovery);
- `AudioEventBus` lifecycle (regression, idempotency, failure, dispose stops mic);
- pitch characterization (incl. documented limitation) and RMS calibration characterization;
- volume page widget tests (start, react, dispose releases mic, permission denied) and app smoke test;
- privacy guard tests (manifest, dependencies, networking APIs, single mic access via `startStream`);
- `GameButton` with text scale 2.0.

Remaining gaps: `GameEngineRepositoryImpl`, `ProgressRepositoryImpl`/Hive datasource, `GameStateNotifier`, permissions, `AudioStreamDataSource` against the real plugin, any on-device `integration_test`.

## 15. Diagnostics log

| Check | Baseline | After |
|---|---|---|
| `flutter pub get` | OK (lock unchanged) | OK (mockito removed, fake_async direct) |
| `build_runner` | OK | OK |
| `flutter analyze` | 58 issues: **3 errors**, 9 warnings, 46 infos | **No issues found** (generated files excluded; stricter lints enabled) |
| `flutter test` | 22 passed, **2 files failed to load** | **61 passed, 0 failed** |
| `dart format` | Not measured at baseline | Touched files formatted; 35 untouched files still unformatted |
| Android `flutter build apk --debug` | see below | see below |
| iOS build | Not possible (no Xcode project; Windows host) | — |

Android build: **inconclusive.** Two attempts in Docker (Flutter 3.38.5 image, 8 GB VM). The first ran alongside the tests and took down the Docker engine. The second, capped at 6 GB, reached `assembleDebug` and the Gradle JVM aborted after 351 s (exit −6, native out-of-memory; `gradle.properties` asks for a 4 GB heap). That is an environment limit, not evidence about the build scripts. Gradle never reported a configuration error before the crash, but the Groovy/KTS duplication (P-2) is still unverified. Next: build on a machine with a local SDK and ≥16 GB RAM, or lower `org.gradle.jvmargs` for CI.

## 16. Prioritized recommendations

1. Validate the fixed pipeline on a physical Android device (roadmap F-1).
2. Product decisions D-1 (calibration/reward rule) and D-2 (copy/score pressure); then implement calibration (C-1).
3. Clean the Android build configuration; regenerate iOS (F-2).
4. Move volume-game rules into `core/games` and make the engine the path for all games (C-2); make the template functional.
5. Approve ADR 0004 and wire progress with an explicit backup policy (C-3).
6. Fix primary color contrast (F-4); add Semantics labels.
7. Format-only commit, untrack machine-specific files, add CI running `tool/check.sh` (F-5).
