import 'package:dartz/dartz.dart';
import '../../domain/repositories/progress_repository.dart';
import '../../domain/entities/user_progress.dart';
import '../../data/datasources/local_progress_datasource.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/constants.dart';
import '../../../games/domain/entities/game_result.dart';

/// Implementação do repositório de progresso
class ProgressRepositoryImpl implements ProgressRepository {
  final LocalProgressDataSource _dataSource;

  ProgressRepositoryImpl(this._dataSource);

  @override
  Future<Either<Failure, UserProgress>> getUserProgress(String userId) async {
    try {
      final progress = await _dataSource.getUserProgress(userId);
      
      if (progress == null) {
        // Criar progresso inicial
        final initialProgress = UserProgress(
          userId: userId,
          gameProgresses: const {},
          currentSession: SessionStats(
            startTime: DateTime.now(),
            totalPlayTime: Duration.zero,
            totalInteractions: 0,
            successfulInteractions: 0,
          ),
          adaptiveSettings: const AdaptiveSettings(
            volumeThreshold: AppConstants.defaultVolumeThreshold,
            pitchSensitivity: 0.5,
            minSoundDuration: AppConstants.minSoundDuration,
          ),
        );
        await _dataSource.saveUserProgress(initialProgress);
        return Right(initialProgress);
      }

      return Right(progress);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to get user progress: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> saveUserProgress(UserProgress progress) async {
    try {
      await _dataSource.saveUserProgress(progress);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to save user progress: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> updateProgressWithResult(
    String userId,
    String gameId,
    GameResult result,
  ) async {
    try {
      final progressResult = await getUserProgress(userId);
      
      return progressResult.fold(
        (failure) => Left(failure),
        (progress) async {
          // Atualizar progresso do jogo
          final gameProgress = progress.gameProgresses[gameId] ??
              GameProgress(
                gameId: gameId,
                totalScore: 0,
                gamesPlayed: 0,
                bestScore: 0,
                lastPlayed: DateTime.now(),
                averageSuccessRate: 0.0,
              );

          final updatedGameProgress = GameProgress(
            gameId: gameId,
            totalScore: gameProgress.totalScore + result.pointsEarned,
            gamesPlayed: gameProgress.gamesPlayed + 1,
            bestScore: result.pointsEarned > gameProgress.bestScore
                ? result.pointsEarned
                : gameProgress.bestScore,
            lastPlayed: DateTime.now(),
            averageSuccessRate: _calculateAverageSuccessRate(
              gameProgress.averageSuccessRate,
              gameProgress.gamesPlayed,
              result.wasSuccessful,
            ),
          );

          // Atualizar sessão atual
          final updatedSession = SessionStats(
            startTime: progress.currentSession.startTime,
            totalPlayTime: progress.currentSession.totalPlayTime +
                const Duration(seconds: 1), // Aproximação
            totalInteractions: progress.currentSession.totalInteractions + 1,
            successfulInteractions:
                progress.currentSession.successfulInteractions +
                    (result.wasSuccessful ? 1 : 0),
          );

          final updatedProgress = UserProgress(
            userId: progress.userId,
            gameProgresses: {
              ...progress.gameProgresses,
              gameId: updatedGameProgress,
            },
            currentSession: updatedSession,
            adaptiveSettings: progress.adaptiveSettings,
          );

          return await saveUserProgress(updatedProgress);
        },
      );
    } catch (e) {
      return Left(CacheFailure('Failed to update progress: $e'));
    }
  }

  double _calculateAverageSuccessRate(
    double currentAverage,
    int currentCount,
    bool wasSuccessful,
  ) {
    if (currentCount == 0) {
      return wasSuccessful ? 1.0 : 0.0;
    }

    final total = currentAverage * currentCount;
    final newTotal = total + (wasSuccessful ? 1.0 : 0.0);
    return newTotal / (currentCount + 1);
  }

  @override
  Future<Either<Failure, AdaptiveSettings>> getAdaptiveSettings(
    String userId,
  ) async {
    try {
      final settings = await _dataSource.getAdaptiveSettings(userId);
      
      if (settings == null) {
        const defaultSettings = AdaptiveSettings(
          volumeThreshold: AppConstants.defaultVolumeThreshold,
          pitchSensitivity: 0.5,
          minSoundDuration: AppConstants.minSoundDuration,
        );
        await _dataSource.saveAdaptiveSettings(userId, defaultSettings);
        return const Right(defaultSettings);
      }

      return Right(settings);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to get adaptive settings: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> updateAdaptiveSettings(
    String userId,
    AdaptiveSettings settings,
  ) async {
    try {
      await _dataSource.saveAdaptiveSettings(userId, settings);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to update adaptive settings: $e'));
    }
  }

  @override
  Future<Either<Failure, SessionStats>> startSession(String userId) async {
    try {
      final progressResult = await getUserProgress(userId);
      
      return progressResult.fold(
        (failure) => Left(failure),
        (progress) async {
          final newSession = SessionStats(
            startTime: DateTime.now(),
            totalPlayTime: Duration.zero,
            totalInteractions: 0,
            successfulInteractions: 0,
          );

          final updatedProgress = UserProgress(
            userId: progress.userId,
            gameProgresses: progress.gameProgresses,
            currentSession: newSession,
            adaptiveSettings: progress.adaptiveSettings,
          );

          await _dataSource.saveUserProgress(updatedProgress);
          return Right(newSession);
        },
      );
    } catch (e) {
      return Left(CacheFailure('Failed to start session: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> endSession(
    String userId,
    SessionStats stats,
  ) async {
    try {
      final progressResult = await getUserProgress(userId);
      
      return progressResult.fold(
        (failure) => Left(failure),
        (progress) async {
          // Salvar estatísticas finais da sessão
          final updatedProgress = UserProgress(
            userId: progress.userId,
            gameProgresses: progress.gameProgresses,
            currentSession: stats,
            adaptiveSettings: progress.adaptiveSettings,
          );

          return await saveUserProgress(updatedProgress);
        },
      );
    } catch (e) {
      return Left(CacheFailure('Failed to end session: $e'));
    }
  }
}

