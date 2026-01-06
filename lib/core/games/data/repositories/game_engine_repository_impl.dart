import 'package:dartz/dartz.dart';
import '../../domain/repositories/game_engine_repository.dart';
import '../../domain/entities/game_state.dart';
import '../../domain/entities/game_result.dart';
import '../../domain/usecases/process_vocal_input.dart';
import '../../domain/usecases/calculate_progress.dart';
import '../../domain/usecases/adapt_difficulty.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/audio/domain/entities/audio_event.dart';

/// Implementação do repositório de engine de jogos
class GameEngineRepositoryImpl implements GameEngineRepository {
  final ProcessVocalInput _processVocalInput;
  final CalculateProgress _calculateProgress;
  final AdaptDifficulty _adaptDifficulty;
  
  final List<GameResult> _recentResults = [];

  GameEngineRepositoryImpl(
    this._processVocalInput,
    this._calculateProgress,
    this._adaptDifficulty,
  );

  @override
  Future<Either<Failure, GameResult>> processVocalInput(
    AudioEvent audioEvent,
    GameState currentState,
  ) async {
    try {
      if (currentState is! GameStateRunning) {
        return const Left(
          CacheFailure('Game is not running'),
        );
      }

      final result = _processVocalInput(audioEvent, currentState);
      
      // Manter histórico de resultados recentes (últimos 10)
      _recentResults.add(result);
      if (_recentResults.length > 10) {
        _recentResults.removeAt(0);
      }

      return Right(result);
    } catch (e) {
      return Left(CacheFailure('Failed to process vocal input: $e'));
    }
  }

  @override
  GameState adaptDifficulty(
    GameState currentState,
    GameResult result,
  ) {
    try {
      return _adaptDifficulty(currentState, result, _recentResults);
    } catch (e) {
      // Em caso de erro, retornar estado atual
      return currentState;
    }
  }

  @override
  Future<Either<Failure, void>> saveProgress(GameResult result) async {
    try {
      // Implementação será feita com Hive na camada de progresso
      // Por enquanto, apenas sucesso
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Failed to save progress: $e'));
    }
  }

  @override
  Future<Either<Failure, double>> calculateProgress(GameState state) async {
    try {
      final progress = _calculateProgress(state);
      return Right(progress);
    } catch (e) {
      return Left(CacheFailure('Failed to calculate progress: $e'));
    }
  }
}

