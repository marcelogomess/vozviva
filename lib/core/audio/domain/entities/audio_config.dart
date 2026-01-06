import 'package:equatable/equatable.dart';
import '../../../../core/utils/constants.dart';

/// Configuração do processamento de áudio
class AudioConfig extends Equatable {
  final double volumeThreshold;
  final Duration minSoundDuration;
  final Duration maxSoundDuration;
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

