---
name: vozviva-security-privacy
description: Privacy and child-safety guardrails for VozViva (on-device audio only, no recording, no transmission, data minimization, permissions, LGPD for children's data). Use for ANY change that touches the microphone, permissions, AndroidManifest/Info.plist, persistence (Hive), logging, new dependencies, analytics/crash reporting ideas, or anything that could send data off the device. Use also when reviewing a PR for privacy regressions.
---

# Security & privacy

These are product invariants, not preferences. A change that weakens one must be called out **before** implementation, with an ADR and explicit owner approval.

## Invariants

1. **No audio leaves memory.** Samples exist only inside `AudioStreamDataSource`/`AudioProcessorRepositoryImpl` for the duration of a chunk. No files, no buffers kept, no transmission.
2. **No network.** The release Android manifest has no `INTERNET` permission (only `src/debug` and `src/profile` keep it for Flutter tooling). No HTTP/socket/analytics/crash/ads SDKs.
3. **Mic only while playing.** Started by an explicit tap; stopped on stop, page dispose, and app hide (`AppLifecycleListener`). Bus disposal stops it as a backstop.
4. **Data minimization.** Persist only aggregates needed for adaptation (counts, success rate, thresholds, timestamps of sessions). Never: samples, spectra, pitch/volume time series, recordings, names, photos, free text, device identifiers.
5. **Child-facing UI shows no technical errors** and no requests for personal data.
6. **Offline-first.** Everything works with airplane mode on.

`test/privacy/privacy_guard_test.dart` enforces 1 (partially: only `startStream`, single mic access point), 2 and forbidden dependencies. Extend it when you add a new guarantee; never relax it to make a build pass.

## Red flags — stop and escalate

- `AudioRecorder.start(` (file recording), `path_provider` + audio, `File(...).writeAsBytes` with samples.
- New dependency that uses the network, or a plugin that bundles analytics (check its pubspec/README).
- Adding `INTERNET`, `ACCESS_NETWORK_STATE`, `FOREGROUND_SERVICE_MICROPHONE`, background audio modes (`UIBackgroundModes: audio`).
- Logging (`debugPrint`) of anything derived from audio beyond a short error message; `debugPrint` is **not** stripped in release.
- Any user/child identifier beyond the local `userId` key used by `core/progress`.
- Cloud backup of Hive boxes (Android `allowBackup` defaults to true — decision pending, see audit).

## Platform specifics

- Android: `RECORD_AUDIO` only. Runtime request via `permission_handler`; handle `permanentlyDenied` with a path to settings.
- iOS: `NSMicrophoneUsageDescription` in `ios/Runner/Info.plist` (pt-BR, states no recording). `permission_handler` requires `PERMISSION_MICROPHONE=1` in the Podfile `GCC_PREPROCESSOR_DEFINITIONS` — the iOS project is currently incomplete (no Podfile/Xcode project), so this must be added when it is regenerated.

## LGPD (Lei 13.709/2018) notes — not legal advice

- Art. 14: processing of children's data must be in the child's best interest, with specific consent from a parent/guardian, and information must be presented in an accessible way. Voice can be biometric (sensitive data, Art. 5 II) — on-device, non-persisted processing is the main mitigation; keep it that way.
- The README claims "LGPD/COPPA compliant". That is a legal conclusion nobody has validated; treat it as a goal. Pending: privacy notice, guardian consent flow, local data deletion ("apagar dados"), store data-safety forms.

## Review output

For each finding: invariant affected, file:line, concrete scenario of exposure, required fix. Severity: any breach of invariants 1–3 is CRITICAL.
