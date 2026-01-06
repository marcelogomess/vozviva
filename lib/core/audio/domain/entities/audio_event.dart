import 'package:equatable/equatable.dart';

/// Eventos de áudio emitidos pelo Core
sealed class AudioEvent extends Equatable {
  const AudioEvent();
  
  @override
  List<Object?> get props => [];
}

/// Volume detectado
class VolumeDetected extends AudioEvent {
  final double volume; // 0.0 a 1.0
  
  const VolumeDetected(this.volume);
  
  @override
  List<Object?> get props => [volume];
}

/// Som iniciado (volume acima do threshold)
class SoundStarted extends AudioEvent {
  const SoundStarted();
}

/// Som finalizado
class SoundEnded extends AudioEvent {
  final Duration duration;
  
  const SoundEnded(this.duration);
  
  @override
  List<Object?> get props => [duration];
}

/// Pitch detectado
class PitchDetected extends AudioEvent {
  final double pitch; // Hz
  
  const PitchDetected(this.pitch);
  
  @override
  List<Object?> get props => [pitch];
}

/// Erro no processamento de áudio
class AudioError extends AudioEvent {
  final String message;
  
  const AudioError(this.message);
  
  @override
  List<Object?> get props => [message];
}

