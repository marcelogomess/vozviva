import 'package:equatable/equatable.dart';
import '../../../../core/utils/constants.dart';

/// Configuração base para jogos
abstract class GameConfig extends Equatable {
  final String gameId;
  final String gameName;
  final String description;
  final Duration gameDuration;
  final int targetScore;

  const GameConfig({
    required this.gameId,
    required this.gameName,
    required this.description,
    this.gameDuration = const Duration(seconds: 60),
    this.targetScore = 100,
  });

  @override
  List<Object> get props => [
        gameId,
        gameName,
        description,
        gameDuration,
        targetScore,
      ];
}

/// Configuração do template de jogo
class TemplateGameConfig extends GameConfig {
  final double volumeThreshold;
  final bool requiresPitch;

  const TemplateGameConfig({
    required super.gameId,
    required super.gameName,
    required super.description,
    super.gameDuration,
    super.targetScore,
    this.volumeThreshold = AppConstants.defaultVolumeThreshold,
    this.requiresPitch = false,
  });

  @override
  List<Object> get props => [
        ...super.props,
        volumeThreshold,
        requiresPitch,
      ];
}

