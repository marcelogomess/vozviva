import '../../domain/entities/game_state.dart';

/// Modelo de dados para GameState (para persistência)
class GameStateModel {
  final String gameId;
  final bool isActive;
  final int score;
  final int elapsedTimeSeconds;
  final int? currentLevel;
  final int? interactionsCount;

  GameStateModel({
    required this.gameId,
    required this.isActive,
    required this.score,
    required this.elapsedTimeSeconds,
    this.currentLevel,
    this.interactionsCount,
  });

  factory GameStateModel.fromEntity(GameState state) {
    if (state is GameStateRunning) {
      return GameStateModel(
        gameId: state.gameId,
        isActive: state.isActive,
        score: state.score,
        elapsedTimeSeconds: state.elapsedTime.inSeconds,
        currentLevel: state.currentLevel,
        interactionsCount: state.interactionsCount,
      );
    }

    return GameStateModel(
      gameId: state.gameId,
      isActive: state.isActive,
      score: state.score,
      elapsedTimeSeconds: state.elapsedTime.inSeconds,
    );
  }

  GameState toEntity() {
    if (currentLevel != null && interactionsCount != null) {
      return GameStateRunning(
        gameId: gameId,
        isActive: isActive,
        score: score,
        elapsedTime: Duration(seconds: elapsedTimeSeconds),
        currentLevel: currentLevel!,
        interactionsCount: interactionsCount!,
      );
    }

    if (!isActive && score > 0) {
      return GameStateFinished(
        gameId: gameId,
        isActive: false,
        score: score,
        elapsedTime: Duration(seconds: elapsedTimeSeconds),
        finalScore: score,
        isSuccess: score > 50,
      );
    }

    return GameStateInitial(gameId: gameId);
  }
}

