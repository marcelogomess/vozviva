import 'package:equatable/equatable.dart';
import '../../../../core/utils/constants.dart';

/// Use case para detecção de duração de som
class DetectDuration {
  DateTime? _soundStartTime;
  DateTime? _lastSoundTime;
  bool _isSoundActive = false;

  /// Obtém o tempo de início do som (para cálculo de duração)
  DateTime? get soundStartTime => _soundStartTime;

  /// Inicia detecção de som quando volume > threshold
  void onSoundStarted(DateTime timestamp) {
    if (!_isSoundActive) {
      _soundStartTime = timestamp;
      _isSoundActive = true;
    }
    _lastSoundTime = timestamp;
  }

  /// Verifica se o som terminou (silêncio por threshold)
  Duration? checkSoundEnded(DateTime currentTime) {
    if (!_isSoundActive || _soundStartTime == null) {
      return null;
    }

    if (_lastSoundTime != null) {
      final silenceDuration = currentTime.difference(_lastSoundTime!);
      if (silenceDuration >= AppConstants.silenceThreshold) {
        final totalDuration = currentTime.difference(_soundStartTime!);
        _reset();
        return totalDuration;
      }
    }

    return null;
  }

  /// Força o fim da detecção e retorna duração
  Duration? forceEnd(DateTime currentTime) {
    if (!_isSoundActive || _soundStartTime == null) {
      return null;
    }

    final duration = currentTime.difference(_soundStartTime!);
    _reset();
    return duration;
  }

  void _reset() {
    _soundStartTime = null;
    _lastSoundTime = null;
    _isSoundActive = false;
  }

  bool get isActive => _isSoundActive;
}

