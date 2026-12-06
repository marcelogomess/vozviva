import '../../../../core/utils/constants.dart';

/// Use case para detecção de duração de som.
///
/// Máquina de estados simples (ver .claude/skills/vozviva-audio-engine):
/// - [onSoundStarted] deve ser chamado para **todo** bloco de áudio acima do
///   limiar de volume. A primeira chamada marca o início; as seguintes apenas
///   atualizam o instante do último som ouvido.
/// - [checkSoundEnded] é chamado periodicamente; quando o silêncio desde o
///   último som atinge o limiar, retorna a duração total e reinicia.
class DetectDuration {
  DateTime? _soundStartTime;
  DateTime? _lastSoundTime;
  bool _isSoundActive = false;

  /// Obtém o tempo de início do som (para cálculo de duração)
  DateTime? get soundStartTime => _soundStartTime;

  /// Registra som ouvido em [timestamp] (volume acima do threshold).
  void onSoundStarted(DateTime timestamp) {
    if (!_isSoundActive) {
      _soundStartTime = timestamp;
      _isSoundActive = true;
    }
    _lastSoundTime = timestamp;
  }

  /// Verifica se o som terminou (silêncio por [silenceThreshold]).
  Duration? checkSoundEnded(
    DateTime currentTime, {
    Duration silenceThreshold = AppConstants.silenceThreshold,
  }) {
    if (!_isSoundActive || _soundStartTime == null) {
      return null;
    }

    if (_lastSoundTime != null) {
      final silenceDuration = currentTime.difference(_lastSoundTime!);
      if (silenceDuration >= silenceThreshold) {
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
