import 'package:flutter_test/flutter_test.dart';
import 'package:vozviva/core/audio/domain/usecases/detect_volume.dart';
import 'package:vozviva/core/utils/constants.dart';

import '../../../../helpers/audio_fakes.dart';

void main() {
  group('DetectVolume', () {
    late DetectVolume detectVolume;

    setUp(() {
      detectVolume = DetectVolume();
    });

    test('should calculate RMS correctly for valid samples', () {
      // Arrange
      final samples = [1000, 2000, 3000, 4000];

      // Act
      final result = detectVolume.calculateRMS(samples);

      // Assert
      expect(result, greaterThan(0.0));
      expect(result, lessThanOrEqualTo(1.0));
    });

    test('should return 0.0 for empty samples', () {
      // Arrange
      final samples = <int>[];

      // Act
      final result = detectVolume.calculateRMS(samples);

      // Assert
      expect(result, equals(0.0));
    });

    test('should return 0.0 for zero samples', () {
      // Arrange
      final samples = [0, 0, 0];

      // Act
      final result = detectVolume.calculateRMS(samples);

      // Assert
      expect(result, equals(0.0));
    });

    test('should detect volume above threshold', () {
      // Arrange
      const threshold = 0.5;
      const volume = 0.7;

      // Act
      final result = detectVolume.isVolumeAboveThreshold(volume, threshold);

      // Assert
      expect(result, isTrue);
    });

    test('should detect volume below threshold', () {
      // Arrange
      const threshold = 0.5;
      const volume = 0.3;

      // Act
      final result = detectVolume.isVolumeAboveThreshold(volume, threshold);

      // Assert
      expect(result, isFalse);
    });

    test('should detect volume equal to threshold', () {
      // Arrange
      const threshold = 0.5;
      const volume = 0.5;

      // Act
      final result = detectVolume.isVolumeAboveThreshold(volume, threshold);

      // Assert
      expect(result, isTrue);
    });
    test('RMS of a sine equals amplitude / sqrt(2)', () {
      final samples = sineSamples(frequencyHz: 220, amplitude: 0.5);
      expect(detectVolume.calculateRMS(samples), closeTo(0.3536, 0.005));
    });

    test(
        'calibration gap: a typical speech level (~-20 dBFS) stays below '
        'the default threshold', () {
      // Característica documentada em docs/ARCHITECTURE_REVIEW.md (D-1).
      final samples = sineSamples(frequencyHz: 220, amplitude: 0.1);
      final rms = detectVolume.calculateRMS(samples);
      expect(rms, lessThan(AppConstants.defaultVolumeThreshold));
    });
  });
}
