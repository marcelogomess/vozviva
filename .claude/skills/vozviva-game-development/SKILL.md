---
name: vozviva-game-development
description: How to build or change a VozViva vocalization game (features/<game>/, game rules, GameState, reacting to AudioEvents, positive reinforcement, difficulty, progress hooks). Use when creating a new game, changing the volume game (game_1), the game template, or core/games use cases. Not for changing audio detection itself (vozviva-audio-engine).
---

# Game development

## Honest current state (read first)

- `features/game_1` (volume game) is the only playable game. Its rule (`volume > 0.5 ⇒ +10`) and score live **in the page state**, not in `core/games`.
- `core/games` has `GameState` (Initial/Running/Paused/Finished), `GameResult`, `AdaptDifficulty`, `CalculateProgress`, `ProcessVocalInput` and `GameEngineRepository`, but **no game uses the repository**, `BaseProcessVocalInput` always returns "not successful", `elapsedTime` is never updated and `resumeGame()` resets level to 1.
- `features/game_template` is a UI shell (toggle button, no audio).
- Integrating games with the engine is roadmap item C-2; follow the target pattern below for new games so they do not add more page-level logic.

## Product rules every game must satisfy

1. Every vocalization gets a visible, positive response within ~200 ms (use `VolumeDetected`/`SoundStarted`, not only `SoundEnded`).
2. No losing, no failure screens, no countdowns that end in "you didn't make it", no red/error feedback for the child.
3. No requirement to produce a *specific* sound. Pitch/duration may shape feedback, never gate it.
4. Copy is pt-BR, short, encouraging, readable by a caregiver. Avoid pressure ("mais alto!") — current volume-game copy is under product review (D-2).
5. Works with a single large tap target to start/stop; nothing requires fine motor control.
6. Mic lifecycle per `vozviva-audio-engine` (stop on dispose/background).

## Target structure for a new game

```
lib/features/<game_name>/
  domain/
    entities/<game>_config.dart        extends GameConfig (features/game_template/domain/entities/template_game_config.dart)
    <game>_rules.dart                  implements ProcessVocalInput — pure Dart, no Flutter
  presentation/
    pages/<game>_page.dart             owns AudioEventBus start/stop + lifecycle
    widgets/<game>_widget.dart         stateless: values in, callbacks out
test/features/<game_name>/...
```

### Page skeleton (copy from `features/game_1/presentation/pages/volume_game_page.dart`)

- `initState`: capture `ref.read(audioEventBusProvider.notifier)`; create `AppLifecycleListener(onHide: stop)`.
- Start: request permission → subscribe to `bus.stream` → `await bus.start()` → if `!bus.isRunning` revert to idle → `gameStateNotifierProvider(gameId).notifier.startGame()`.
- Events: map `AudioEvent` → `rules(event, state)` → `GameResult` → update `GameStateNotifier` (target) instead of local `setState` counters (legacy).
- `AudioError`: `debugPrint` details, show neutral caregiver message, never the raw text.
- `dispose`: dispose listener, cancel subscription, `unawaited(bus.stop())`.
- `build`: `ref.watch(gameStateNotifierProvider(gameId))` (keeps the autoDispose family alive).
- Layout: `LayoutBuilder` + size from constraints (see `volume_game_widget.dart`); must not overflow at 800×600 or 360×640.

### Rules class

Pure function of `(AudioEvent, GameState) → GameResult`. Points must be ≥ 0. Put thresholds in the config, not in code. Use `AudioConfig` for detection thresholds; game config for game thresholds.

## Difficulty & progress

- `AdaptDifficulty` raises level at ≥80 % success over ≥5 recent results, lowers at ≤50 %. Level is not yet consumed by any game; if you use it, the level must change what is *easy to trigger*, never remove feedback.
- Do not persist anything until `core/progress` is wired (roadmap C-3). Never persist audio-derived time series.

## Tests required

- Rules: unit tests for each event type, including "quiet/short vocalization still gets a response".
- Page: widget test with `FakeAudioProcessorRepository` + mocked permission channel (pattern in `test/features/game_1/presentation/pages/volume_game_page_test.dart`): start, reacts to event, stop on dispose, denied permission.
- Layout: pump at small size (`tester.view.physicalSize`) to catch overflow.

## Checklist

- [ ] Product rules 1–6 hold.
- [ ] No duplicated audio processing in the feature.
- [ ] Game logic outside widgets; widget is stateless.
- [ ] Mic stops on dispose/background (tested).
- [ ] Registered in navigation (currently `main.dart` `home:`; no router yet).
