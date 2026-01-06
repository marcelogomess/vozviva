import 'package:equatable/equatable.dart';

/// Eventos do jogo
sealed class GameEvent extends Equatable {
  const GameEvent();
  
  @override
  List<Object?> get props => [];
}

/// Jogo iniciado
class GameStarted extends GameEvent {
  final String gameId;
  
  const GameStarted(this.gameId);
  
  @override
  List<Object?> get props => [gameId];
}

/// Jogo pausado
class GamePaused extends GameEvent {
  const GamePaused();
}

/// Jogo retomado
class GameResumed extends GameEvent {
  const GameResumed();
}

/// Jogo finalizado
class GameFinished extends GameEvent {
  final bool isSuccess;
  
  const GameFinished(this.isSuccess);
  
  @override
  List<Object?> get props => [isSuccess];
}

/// Interação do usuário processada
class UserInteractionProcessed extends GameEvent {
  final bool wasSuccessful;
  final int pointsEarned;
  
  const UserInteractionProcessed({
    required this.wasSuccessful,
    required this.pointsEarned,
  });
  
  @override
  List<Object?> get props => [wasSuccessful, pointsEarned];
}

