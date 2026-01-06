import '../../../../core/audio/domain/entities/audio_event.dart';
import '../entities/game_state.dart';
import '../entities/game_result.dart';

/// Use case para processar entrada vocal
abstract class ProcessVocalInput {
  /// Processa evento de áudio e retorna resultado do jogo
  GameResult call(AudioEvent event, GameState currentState);
}

/// Implementação base (deve ser estendida por cada jogo)
class BaseProcessVocalInput implements ProcessVocalInput {
  @override
  GameResult call(AudioEvent event, GameState currentState) {
    // Implementação base - cada jogo deve sobrescrever
    return const GameResult(
      wasSuccessful: false,
      pointsEarned: 0,
    );
  }
}

