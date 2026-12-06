import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../shared/widgets/audio_visualizer.dart';
import '../../../../shared/widgets/game_button.dart';
import '../../../../shared/widgets/progress_indicator.dart';

/// Widget do jogo de volume
class VolumeGameWidget extends StatelessWidget {
  final double currentVolume;
  final bool isActive;
  final VoidCallback onStart;
  final VoidCallback onStop;

  const VolumeGameWidget({
    super.key,
    required this.currentVolume,
    required this.isActive,
    required this.onStart,
    required this.onStop,
  });

  /// Tamanho máximo do visualizador em telas grandes.
  static const double _maxVisualizerSize = 250;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // O visualizador encolhe em telas baixas (paisagem, celulares
        // pequenos, fonte ampliada) para que o botão Iniciar/Parar nunca
        // fique fora da tela. Antes: overflow de 107px em 800x600.
        final visualizerSize = math.max(
          96.0,
          math.min(_maxVisualizerSize, constraints.maxHeight * 0.4),
        );

        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Visualizador de áudio
                AudioVisualizer(
                  volume: currentVolume,
                  isActive: isActive,
                  width: visualizerSize,
                  height: visualizerSize,
                ),
                const SizedBox(height: 24),

                // Instruções
                Text(
                  isActive
                      ? 'Fale mais alto para ganhar pontos!'
                      : 'Toque em "Iniciar" para começar',
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                // Botões de controle
                GameButton(
                  text: isActive ? 'Parar' : 'Iniciar',
                  icon: isActive ? Icons.stop : Icons.play_arrow,
                  onPressed: isActive ? onStop : onStart,
                ),
                const SizedBox(height: 24),

                // Indicador de progresso
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32.0),
                  child: GameProgressIndicator(
                    progress: currentVolume,
                    label: 'Volume Atual',
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
