/// Extensões úteis
extension DoubleExtensions on double {
  /// Clamp entre 0.0 e 1.0
  double clamp01() => clamp(0.0, 1.0).toDouble();
  
  /// Normaliza valor para escala 0-1
  double normalize(double min, double max) {
    if (max == min) return 0.0;
    return ((this - min) / (max - min)).clamp01();
  }
}

extension DurationExtensions on Duration {
  /// Formata duração como string legível
  String toReadableString() {
    if (inSeconds < 60) {
      return '${inSeconds}s';
    }
    final minutes = inMinutes;
    final seconds = inSeconds % 60;
    return '${minutes}m ${seconds}s';
  }
}

