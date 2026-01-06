import '../../domain/entities/audio_metrics.dart';

/// Modelo de dados para AudioMetrics
class AudioMetricsModel extends AudioMetrics {
  const AudioMetricsModel({
    required super.volume,
    super.pitch,
    required super.duration,
    required super.timestamp,
  });

  factory AudioMetricsModel.fromEntity(AudioMetrics entity) {
    return AudioMetricsModel(
      volume: entity.volume,
      pitch: entity.pitch,
      duration: entity.duration,
      timestamp: entity.timestamp,
    );
  }
}

