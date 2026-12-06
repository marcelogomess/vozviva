import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/audio_visualizer.dart';
import '../../../../shared/widgets/game_button.dart';
import '../../../../shared/widgets/progress_indicator.dart';
import '../../domain/entities/template_game_config.dart';

/// Widget base para jogos
class TemplateGameWidget extends ConsumerStatefulWidget {
  final TemplateGameConfig config;

  const TemplateGameWidget({
    super.key,
    required this.config,
  });

  @override
  ConsumerState<TemplateGameWidget> createState() =>
      _TemplateGameWidgetState();
}

class _TemplateGameWidgetState extends ConsumerState<TemplateGameWidget> {
  // TODO(template): conectar ao AudioEventBus (ver skill vozviva-game-development).
  final double _currentVolume = 0.0;
  bool _isActive = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Visualizador de áudio
        AudioVisualizer(
          volume: _currentVolume,
          isActive: _isActive,
          width: 200,
          height: 200,
        ),
        const SizedBox(height: 32),
        
        // Instruções
        Text(
          'Fale ou emita um som!',
          style: Theme.of(context).textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        
        // Botões de controle
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GameButton(
              text: _isActive ? 'Parar' : 'Iniciar',
              icon: _isActive ? Icons.stop : Icons.play_arrow,
              onPressed: () {
                setState(() {
                  _isActive = !_isActive;
                });
              },
            ),
          ],
        ),
        const SizedBox(height: 32),
        
        // Indicador de progresso
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: GameProgressIndicator(
            progress: _currentVolume,
            label: 'Volume',
          ),
        ),
      ],
    );
  }
}

