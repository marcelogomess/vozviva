import 'package:equatable/equatable.dart';

/// Estado base de um jogo
abstract class GameState extends Equatable {
  final bool isActive;
  final int score;
  final Duration elapsedTime;
  final String gameId;

  const GameState({
    required this.isActive,
    required this.score,
    required this.elapsedTime,
    required this.gameId,
  });

  @override
  List<Object> get props => [isActive, score, elapsedTime, gameId];
}

/// Estado inicial do jogo
class GameStateInitial extends GameState {
  const GameStateInitial({
    required super.gameId,
  }) : super(
          isActive: false,
          score: 0,
          elapsedTime: Duration.zero,
        );
}

/// Estado em execução do jogo
class GameStateRunning extends GameState {
  final int currentLevel;
  final int interactionsCount;

  const GameStateRunning({
    required super.gameId,
    required super.isActive,
    required super.score,
    required super.elapsedTime,
    required this.currentLevel,
    required this.interactionsCount,
  });

  @override
  List<Object> get props => [
        ...super.props,
        currentLevel,
        interactionsCount,
      ];
}

/// Estado pausado do jogo
class GameStatePaused extends GameState {
  const GameStatePaused({
    required super.gameId,
    required super.isActive,
    required super.score,
    required super.elapsedTime,
  });
}

/// Estado finalizado do jogo
class GameStateFinished extends GameState {
  final int finalScore;
  final bool isSuccess;

  const GameStateFinished({
    required super.gameId,
    required super.isActive,
    required super.score,
    required super.elapsedTime,
    required this.finalScore,
    required this.isSuccess,
  }) : super(
          isActive: false,
        );

  @override
  List<Object> get props => [
        ...super.props,
        finalScore,
        isSuccess,
      ];
}

