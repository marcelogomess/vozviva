import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/audio/domain/entities/audio_event.dart';
import '../entities/game_state.dart';
import '../entities/game_result.dart';

/// Repositório para engine de jogos
abstract class GameEngineRepository {
  /// Processa entrada vocal e retorna resultado
  Future<Either<Failure, GameResult>> processVocalInput(
    AudioEvent audioEvent,
    GameState currentState,
  );

  /// Adapta dificuldade baseado no resultado
  GameState adaptDifficulty(
    GameState currentState,
    GameResult result,
  );

  /// Salva progresso do jogo
  Future<Either<Failure, void>> saveProgress(GameResult result);

  /// Calcula progresso do usuário
  Future<Either<Failure, double>> calculateProgress(GameState state);
}

