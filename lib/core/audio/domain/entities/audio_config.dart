import 'package:equatable/equatable.dart';
import '../../../../core/utils/constants.dart';

/// Configuração do processamento de áudio
class AudioConfig extends Equatable {
  /// RMS normalizado (0.0–1.0) a partir do qual um bloco conta como som.
  final double volumeThreshold;

  /// Sons mais curtos que isto são tratados como ruído (sem `SoundEnded`).
  final Duration minSoundDuration;

  /// Referência para jogos (ex.: escalar feedback). NÃO é usado para
  /// descartar vocalizações longas — toda vocalização é válida (ADR 0003).
  final Duration maxSoundDuration;

  /// Silêncio contínuo necessário para considerar que o som terminou.
  final Duration silenceThreshold;
  final bool enablePitchDetection;
  final double minPitchHz;
  final double maxPitchHz;

  const AudioConfig({
    this.volumeThreshold = AppConstants.defaultVolumeThreshold,
    this.minSoundDuration = AppConstants.minSoundDuration,
    this.maxSoundDuration = AppConstants.maxSoundDuration,
    this.silenceThreshold = AppConstants.silenceThreshold,
    this.enablePitchDetection = false,
    this.minPitchHz = AppConstants.minPitchHz,
    this.maxPitchHz = AppConstants.maxPitchHz,
  });

  AudioConfig copyWith({
    double? volumeThreshold,
    Duration? minSoundDuration,
    Duration? maxSoundDuration,
    Duration? silenceThreshold,
    bool? enablePitchDetection,
    double? minPitchHz,
    double? maxPitchHz,
  }) {
    return AudioConfig(
      volumeThreshold: volumeThreshold ?? this.volumeThreshold,
      minSoundDuration: minSoundDuration ?? this.minSoundDuration,
      maxSoundDuration: maxSoundDuration ?? this.maxSoundDuration,
      silenceThreshold: silenceThreshold ?? this.silenceThreshold,
      enablePitchDetection: enablePitchDetection ?? this.enablePitchDetection,
      minPitchHz: minPitchHz ?? this.minPitchHz,
      maxPitchHz: maxPitchHz ?? this.maxPitchHz,
    );
  }

  @override
  List<Object?> get props => [
        volumeThreshold,
        minSoundDuration,
        maxSoundDuration,
        silenceThreshold,
        enablePitchDetection,
        minPitchHz,
        maxPitchHz,
      ];
}
