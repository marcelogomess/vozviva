import 'package:flutter_test/flutter_test.dart';
import 'package:vozviva/core/audio/domain/entities/audio_event.dart';
import 'package:vozviva/core/games/domain/entities/game_state.dart';
import 'package:vozviva/core/games/domain/entities/game_result.dart';
import 'package:vozviva/core/games/domain/usecases/process_vocal_input.dart';

void main() {
  group('Audio to Game Flow Integration', () {
    test('should process volume event and return game result', () {
      // Arrange
      final processVocalInput = BaseProcessVocalInput();
      final volumeEvent = const VolumeDetected(0.7);
      const gameState = GameStateRunning(
        gameId: 'test_game',
        isActive: true,
        score: 0,
        elapsedTime: Duration.zero,
        currentLevel: 1,
        interactionsCount: 0,
      );

      // Act
      final result = processVocalInput(volumeEvent, gameState);

      // Assert
      expect(result, isA<GameResult>());
    });

    test('should process sound started event', () {
      // Arrange
      final processVocalInput = BaseProcessVocalInput();
      const soundStartedEvent = SoundStarted();
      const gameState = GameStateRunning(
        gameId: 'test_game',
        isActive: true,
        score: 0,
        elapsedTime: Duration.zero,
        currentLevel: 1,
        interactionsCount: 0,
      );

      // Act
      final result = processVocalInput(soundStartedEvent, gameState);

      // Assert
      expect(result, isA<GameResult>());
    });

    test('should process sound ended event', () {
      // Arrange
      final processVocalInput = BaseProcessVocalInput();
      final soundEndedEvent = const SoundEnded(Duration(seconds: 2));
      const gameState = GameStateRunning(
        gameId: 'test_game',
        isActive: true,
        score: 0,
        elapsedTime: Duration.zero,
        currentLevel: 1,
        interactionsCount: 0,
      );

      // Act
      final result = processVocalInput(soundEndedEvent, gameState);

      // Assert
      expect(result, isA<GameResult>());
    });
  });
}
