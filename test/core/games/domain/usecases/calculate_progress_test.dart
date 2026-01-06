import 'package:flutter_test/flutter_test.dart';
import 'package:vozviva/core/games/domain/entities/game_state.dart';
import 'package:vozviva/core/games/domain/usecases/calculate_progress.dart';

void main() {
  group('CalculateProgress', () {
    late CalculateProgress calculateProgress;

    setUp(() {
      calculateProgress = CalculateProgress();
    });

    test('should return 0.0 for initial state', () {
      // Arrange
      const state = GameStateInitial(gameId: 'test_game');

      // Act
      final result = calculateProgress(state);

      // Assert
      expect(result, equals(0.0));
    });

    test('should return 1.0 for successful finished state', () {
      // Arrange
      const state = GameStateFinished(
        gameId: 'test_game',
        isActive: false,
        score: 100,
        elapsedTime: Duration(seconds: 60),
        finalScore: 100,
        isSuccess: true,
      );

      // Act
      final result = calculateProgress(state);

      // Assert
      expect(result, equals(1.0));
    });

    test('should return 0.5 for unsuccessful finished state', () {
      // Arrange
      const state = GameStateFinished(
        gameId: 'test_game',
        isActive: false,
        score: 50,
        elapsedTime: Duration(seconds: 60),
        finalScore: 50,
        isSuccess: false,
      );

      // Act
      final result = calculateProgress(state);

      // Assert
      expect(result, equals(0.5));
    });

    test('should calculate progress for running state', () {
      // Arrange
      final state = GameStateRunning(
        gameId: 'test_game',
        isActive: true,
        score: 50,
        elapsedTime: const Duration(seconds: 30),
        currentLevel: 1,
        interactionsCount: 10,
      );

      // Act
      final result = calculateProgress(state);

      // Assert
      expect(result, greaterThan(0.0));
      expect(result, lessThanOrEqualTo(1.0));
    });
  });
}

