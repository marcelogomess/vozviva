import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'user_progress.g.dart';

/// Progresso do usuário
@HiveType(typeId: 0)
class UserProgress extends Equatable {
  @HiveField(0)
  final String userId;

  @HiveField(1)
  final Map<String, GameProgress> gameProgresses;

  @HiveField(2)
  final SessionStats currentSession;

  @HiveField(3)
  final AdaptiveSettings adaptiveSettings;

  const UserProgress({
    required this.userId,
    required this.gameProgresses,
    required this.currentSession,
    required this.adaptiveSettings,
  });

  @override
  List<Object> get props => [
        userId,
        gameProgresses,
        currentSession,
        adaptiveSettings,
      ];
}

/// Progresso de um jogo específico
@HiveType(typeId: 1)
class GameProgress extends Equatable {
  @HiveField(0)
  final String gameId;

  @HiveField(1)
  final int totalScore;

  @HiveField(2)
  final int gamesPlayed;

  @HiveField(3)
  final int bestScore;

  @HiveField(4)
  final DateTime lastPlayed;

  @HiveField(5)
  final double averageSuccessRate;

  const GameProgress({
    required this.gameId,
    required this.totalScore,
    required this.gamesPlayed,
    required this.bestScore,
    required this.lastPlayed,
    required this.averageSuccessRate,
  });

  @override
  List<Object> get props => [
        gameId,
        totalScore,
        gamesPlayed,
        bestScore,
        lastPlayed,
        averageSuccessRate,
      ];
}

/// Estatísticas da sessão atual
@HiveType(typeId: 2)
class SessionStats extends Equatable {
  @HiveField(0)
  final DateTime startTime;

  @HiveField(1)
  final Duration totalPlayTime;

  @HiveField(2)
  final int totalInteractions;

  @HiveField(3)
  final int successfulInteractions;

  const SessionStats({
    required this.startTime,
    required this.totalPlayTime,
    required this.totalInteractions,
    required this.successfulInteractions,
  });

  double get successRate {
    if (totalInteractions == 0) return 0.0;
    return successfulInteractions / totalInteractions;
  }

  @override
  List<Object> get props => [
        startTime,
        totalPlayTime,
        totalInteractions,
        successfulInteractions,
      ];
}

/// Configurações adaptativas
@HiveType(typeId: 3)
class AdaptiveSettings extends Equatable {
  @HiveField(0)
  final double volumeThreshold;

  @HiveField(1)
  final double pitchSensitivity;

  @HiveField(2)
  final Duration minSoundDuration;

  const AdaptiveSettings({
    required this.volumeThreshold,
    required this.pitchSensitivity,
    required this.minSoundDuration,
  });

  AdaptiveSettings copyWith({
    double? volumeThreshold,
    double? pitchSensitivity,
    Duration? minSoundDuration,
  }) {
    return AdaptiveSettings(
      volumeThreshold: volumeThreshold ?? this.volumeThreshold,
      pitchSensitivity: pitchSensitivity ?? this.pitchSensitivity,
      minSoundDuration: minSoundDuration ?? this.minSoundDuration,
    );
  }

  @override
  List<Object> get props => [
        volumeThreshold,
        pitchSensitivity,
        minSoundDuration,
      ];
}

