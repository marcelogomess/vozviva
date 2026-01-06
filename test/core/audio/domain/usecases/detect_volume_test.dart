import 'package:flutter_test/flutter_test.dart';
import 'package:vozviva/core/audio/domain/usecases/detect_volume.dart';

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
  });
}

