import 'dart:math';

/// Use case para detecção de volume (RMS)
class DetectVolume {
  /// Calcula RMS (Root Mean Square) de amostras de áudio
  /// Retorna valor normalizado entre 0.0 e 1.0
  double calculateRMS(List<int> audioSamples) {
    if (audioSamples.isEmpty) return 0.0;

    double sum = 0.0;
    for (var sample in audioSamples) {
      // Normalizar sample para -1.0 a 1.0
      final normalized = sample / 32768.0;
      sum += normalized * normalized;
    }

    final rms = sqrt(sum / audioSamples.length);
    return rms.clamp(0.0, 1.0);
  }

  /// Detecta se o volume está acima do threshold
  bool isVolumeAboveThreshold(double volume, double threshold) {
    return volume >= threshold;
  }
}

