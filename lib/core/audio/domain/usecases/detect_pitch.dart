import 'dart:math';
import '../../../../core/utils/constants.dart';

/// Use case para detecção de pitch (frequência fundamental)
class DetectPitch {
  /// Detecta frequência fundamental usando autocorrelação
  /// Retorna pitch em Hz ou null se não detectado
  double? detectPitch(List<int> audioSamples, int sampleRate) {
    if (audioSamples.length < 2) return null;

    // Normalizar samples
    final normalized = audioSamples.map((s) => s / 32768.0).toList();

    // Autocorrelação para encontrar período
    final minPeriod = (sampleRate / AppConstants.maxPitchHz).round();
    final maxPeriod = (sampleRate / AppConstants.minPitchHz).round();

    double maxCorrelation = 0.0;
    int bestPeriod = 0;

    for (int period = minPeriod; period <= maxPeriod && period < normalized.length ~/ 2; period++) {
      double correlation = 0.0;
      int count = 0;

      for (int i = 0; i < normalized.length - period; i++) {
        correlation += normalized[i] * normalized[i + period];
        count++;
      }

      if (count > 0) {
        correlation /= count;
        if (correlation > maxCorrelation) {
          maxCorrelation = correlation;
          bestPeriod = period;
        }
      }
    }

    if (bestPeriod > 0 && maxCorrelation > 0.3) {
      final pitch = sampleRate / bestPeriod;
      return pitch.clamp(AppConstants.minPitchHz, AppConstants.maxPitchHz);
    }

    return null;
  }
}

