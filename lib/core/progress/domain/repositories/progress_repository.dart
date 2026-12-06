import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/user_progress.dart';
import '../../../games/domain/entities/game_result.dart';

/// Repositório para progresso do usuário
abstract class ProgressRepository {
  /// Obtém progresso do usuário
  Future<Either<Failure, UserProgress>> getUserProgress(String userId);

  /// Salva progresso do usuário
  Future<Either<Failure, void>> saveUserProgress(UserProgress progress);

  /// Atualiza progresso com resultado de jogo
  Future<Either<Failure, void>> updateProgressWithResult(
    String userId,
    String gameId,
    GameResult result,
  );

  /// Obtém configurações adaptativas
  Future<Either<Failure, AdaptiveSettings>> getAdaptiveSettings(String userId);

  /// Atualiza configurações adaptativas
  Future<Either<Failure, void>> updateAdaptiveSettings(
    String userId,
    AdaptiveSettings settings,
  );

  /// Inicia nova sessão
  Future<Either<Failure, SessionStats>> startSession(String userId);

  /// Finaliza sessão atual
  Future<Either<Failure, void>> endSession(String userId, SessionStats stats);
}

