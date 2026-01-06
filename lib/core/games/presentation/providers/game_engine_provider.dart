import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/repositories/game_engine_repository.dart';
import '../../domain/entities/game_state.dart';
import '../../data/repositories/game_engine_repository_impl.dart';
import '../../domain/usecases/process_vocal_input.dart';
import '../../domain/usecases/calculate_progress.dart';
import '../../domain/usecases/adapt_difficulty.dart';

part 'game_engine_provider.g.dart';

/// Provider para ProcessVocalInput
@riverpod
ProcessVocalInput processVocalInput(ProcessVocalInputRef ref) {
  return BaseProcessVocalInput();
}

/// Provider para CalculateProgress
@riverpod
CalculateProgress calculateProgress(CalculateProgressRef ref) {
  return CalculateProgress();
}

/// Provider para AdaptDifficulty
@riverpod
AdaptDifficulty adaptDifficulty(AdaptDifficultyRef ref) {
  return AdaptDifficulty();
}

/// Provider para GameEngineRepository
@riverpod
GameEngineRepository gameEngineRepository(GameEngineRepositoryRef ref) {
  return GameEngineRepositoryImpl(
    ref.watch(processVocalInputProvider),
    ref.watch(calculateProgressProvider),
    ref.watch(adaptDifficultyProvider),
  );
}

/// Provider para estado do jogo atual
@riverpod
class GameStateNotifier extends _$GameStateNotifier {
  @override
  GameState build(String gameId) {
    return GameStateInitial(gameId: gameId);
  }

  void startGame() {
    if (state is GameStateInitial) {
      state = GameStateRunning(
        gameId: state.gameId,
        isActive: true,
        score: 0,
        elapsedTime: Duration.zero,
        currentLevel: 1,
        interactionsCount: 0,
      );
    }
  }

  void pauseGame() {
    if (state is GameStateRunning) {
      state = GameStatePaused(
        gameId: state.gameId,
        isActive: false,
        score: state.score,
        elapsedTime: state.elapsedTime,
      );
    }
  }

  void resumeGame() {
    if (state is GameStatePaused) {
      state = GameStateRunning(
        gameId: state.gameId,
        isActive: true,
        score: state.score,
        elapsedTime: state.elapsedTime,
        currentLevel: 1,
        interactionsCount: 0,
      );
    }
  }

  void finishGame(bool isSuccess) {
    state = GameStateFinished(
      gameId: state.gameId,
      isActive: false,
      score: state.score,
      elapsedTime: state.elapsedTime,
      finalScore: state.score,
      isSuccess: isSuccess,
    );
  }

  void updateState(GameState newState) {
    state = newState;
  }
}

