import 'package:equatable/equatable.dart';

/// Resultado de uma interação no jogo
class GameResult extends Equatable {
  final bool wasSuccessful;
  final int pointsEarned;
  final String? feedbackMessage;
  final Map<String, dynamic>? metadata;

  const GameResult({
    required this.wasSuccessful,
    required this.pointsEarned,
    this.feedbackMessage,
    this.metadata,
  });

  @override
  List<Object?> get props => [
        wasSuccessful,
        pointsEarned,
        feedbackMessage,
        metadata,
      ];
}

