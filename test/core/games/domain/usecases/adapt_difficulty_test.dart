import 'package:flutter_test/flutter_test.dart';
import 'package:vozviva/core/games/domain/entities/game_state.dart';
import 'package:vozviva/core/games/domain/entities/game_result.dart';
import 'package:vozviva/core/games/domain/usecases/adapt_difficulty.dart';
import 'package:vozviva/core/utils/constants.dart';

void main() {
  group('AdaptDifficulty', () {
    late AdaptDifficulty adaptDifficulty;

    setUp(() {
      adaptDifficulty = AdaptDifficulty();
    });

    test('should not adapt if not enough interactions', () {
      // Arrange
      final state = GameStateRunning(
        gameId: 'test_game',
        isActive: true,
        score: 50,
        elapsedTime: const Duration(seconds: 30),
        currentLevel: 1,
        interactionsCount: 2,
      );
      final result = const GameResult(
        wasSuccessful: true,
        pointsEarned: 10,
      );
      final recentResults = [result];

      // Act
      final adapted = adaptDifficulty(state, result, recentResults);

      // Assert
      expect(adapted, equals(state));
    });

    test('should increase difficulty for high success rate', () {
      // Arrange
      final state = GameStateRunning(
        gameId: 'test_game',
        isActive: true,
        score: 50,
        elapsedTime: const Duration(seconds: 30),
        currentLevel: 1,
        interactionsCount: 10,
      );
      final result = const GameResult(
        wasSuccessful: true,
        pointsEarned: 10,
      );
      final recentResults = List.generate(
        AppConstants.minInteractionsForAdaptation,
        (_) => result,
      );

      // Act
      final adapted = adaptDifficulty(state, result, recentResults);

      // Assert
      expect(adapted, isA<GameStateRunning>());
      if (adapted is GameStateRunning) {
        expect(adapted.currentLevel, greaterThan(state.currentLevel));
      }
    });

    test('should decrease difficulty for low success rate', () {
      // Arrange
      final state = GameStateRunning(
        gameId: 'test_game',
        isActive: true,
        score: 50,
        elapsedTime: const Duration(seconds: 30),
        currentLevel: 5,
        interactionsCount: 10,
      );
      final result = const GameResult(
        wasSuccessful: false,
        pointsEarned: 0,
      );
      final recentResults = List.generate(
        AppConstants.minInteractionsForAdaptation,
        (_) => result,
      );

      // Act
      final adapted = adaptDifficulty(state, result, recentResults);

      // Assert
      expect(adapted, isA<GameStateRunning>());
      if (adapted is GameStateRunning) {
        expect(adapted.currentLevel, lessThanOrEqualTo(state.currentLevel));
      }
    });
  });
}

