import 'package:flutter_test/flutter_test.dart';
import 'package:vozviva/core/audio/domain/usecases/detect_duration.dart';
import 'package:vozviva/core/utils/constants.dart';

void main() {
  group('DetectDuration', () {
    late DetectDuration detectDuration;

    setUp(() {
      detectDuration = DetectDuration();
    });

    test('should start sound detection', () {
      // Arrange
      final timestamp = DateTime.now();

      // Act
      detectDuration.onSoundStarted(timestamp);

      // Assert
      expect(detectDuration.isActive, isTrue);
      expect(detectDuration.soundStartTime, isNotNull);
    });

    test('should not restart if already active', () {
      // Arrange
      final timestamp1 = DateTime.now();
      final timestamp2 = timestamp1.add(const Duration(seconds: 1));

      // Act
      detectDuration.onSoundStarted(timestamp1);
      final startTime1 = detectDuration.soundStartTime;
      detectDuration.onSoundStarted(timestamp2);
      final startTime2 = detectDuration.soundStartTime;

      // Assert
      expect(startTime1, equals(startTime2));
    });

    test('should return null when checking sound end if not active', () {
      // Arrange
      final currentTime = DateTime.now();

      // Act
      final result = detectDuration.checkSoundEnded(currentTime);

      // Assert
      expect(result, isNull);
    });

    test('should return duration when silence threshold is reached', () {
      // Arrange
      final startTime = DateTime.now();
      detectDuration.onSoundStarted(startTime);
      final endTime = startTime.add(AppConstants.silenceThreshold);

      // Act
      final result = detectDuration.checkSoundEnded(endTime);

      // Assert
      expect(result, isNotNull);
      expect(result, greaterThanOrEqualTo(AppConstants.silenceThreshold));
    });

    test('should force end and return duration', () {
      // Arrange
      final startTime = DateTime.now();
      detectDuration.onSoundStarted(startTime);
      final endTime = startTime.add(const Duration(seconds: 2));

      // Act
      final result = detectDuration.forceEnd(endTime);

      // Assert
      expect(result, isNotNull);
      expect(result, equals(const Duration(seconds: 2)));
      expect(detectDuration.isActive, isFalse);
    });
  });
}

