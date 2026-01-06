import 'package:equatable/equatable.dart';

/// Métricas de áudio processadas
class AudioMetrics extends Equatable {
  final double volume; // 0.0 a 1.0
  final double? pitch; // Hz (opcional)
  final Duration duration;
  final DateTime timestamp;

  const AudioMetrics({
    required this.volume,
    this.pitch,
    required this.duration,
    required this.timestamp,
  });

  AudioMetrics copyWith({
    double? volume,
    double? pitch,
    Duration? duration,
    DateTime? timestamp,
  }) {
    return AudioMetrics(
      volume: volume ?? this.volume,
      pitch: pitch ?? this.pitch,
      duration: duration ?? this.duration,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  List<Object?> get props => [volume, pitch, duration, timestamp];
}

