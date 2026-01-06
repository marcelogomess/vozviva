import '../entities/game_state.dart';
import '../entities/game_result.dart';
import '../../../../core/utils/constants.dart';

/// Use case para adaptar dificuldade do jogo
class AdaptDifficulty {
  /// Adapta dificuldade baseado em resultados recentes
  GameState call(
    GameState currentState,
    GameResult result,
    List<GameResult> recentResults,
  ) {
    if (currentState is! GameStateRunning) {
      return currentState;
    }

    // Calcular taxa de sucesso
    if (recentResults.length < AppConstants.minInteractionsForAdaptation) {
      return currentState;
    }

    final successCount = recentResults
        .where((r) => r.wasSuccessful)
        .length;
    final successRate = successCount / recentResults.length;

    // Ajustar dificuldade
    if (successRate >= AppConstants.successRateThreshold) {
      // Aumentar dificuldade (subir nível)
      return GameStateRunning(
        gameId: currentState.gameId,
        isActive: currentState.isActive,
        score: currentState.score,
        elapsedTime: currentState.elapsedTime,
        currentLevel: currentState.currentLevel + 1,
        interactionsCount: currentState.interactionsCount + 1,
      );
    } else if (successRate <= AppConstants.failureRateThreshold) {
      // Diminuir dificuldade (manter ou reduzir nível)
      return GameStateRunning(
        gameId: currentState.gameId,
        isActive: currentState.isActive,
        score: currentState.score,
        elapsedTime: currentState.elapsedTime,
        currentLevel: (currentState.currentLevel - 1).clamp(1, 10),
        interactionsCount: currentState.interactionsCount + 1,
      );
    }

    // Manter dificuldade atual
    return GameStateRunning(
      gameId: currentState.gameId,
      isActive: currentState.isActive,
      score: currentState.score,
      elapsedTime: currentState.elapsedTime,
      currentLevel: currentState.currentLevel,
      interactionsCount: currentState.interactionsCount + 1,
    );
  }
}

