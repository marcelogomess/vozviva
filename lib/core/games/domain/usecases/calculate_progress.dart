import '../entities/game_state.dart';
import '../../../../core/utils/constants.dart';

/// Use case para calcular progresso do jogo
class CalculateProgress {
  /// Calcula progresso baseado no estado do jogo (0.0 a 1.0)
  double call(GameState state) {
    if (state is GameStateInitial) {
      return 0.0;
    }

    if (state is GameStateFinished) {
      return state.isSuccess ? 1.0 : 0.5;
    }

    if (state is GameStateRunning) {
      // Progresso baseado em score e interações
      final scoreProgress = (state.score / 100.0).clamp(0.0, 1.0);
      final timeProgress = (state.elapsedTime.inSeconds /
              AppConstants.defaultGameDuration)
          .clamp(0.0, 1.0);
      
      return (scoreProgress + timeProgress) / 2.0;
    }

    return 0.0;
  }
}

