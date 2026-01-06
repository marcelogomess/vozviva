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

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Visualizador de áudio
        AudioVisualizer(
          volume: currentVolume,
          isActive: isActive,
          width: 250,
          height: 250,
        ),
        const SizedBox(height: 32),
        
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
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GameButton(
              text: isActive ? 'Parar' : 'Iniciar',
              icon: isActive ? Icons.stop : Icons.play_arrow,
              onPressed: isActive ? onStop : onStart,
            ),
          ],
        ),
        const SizedBox(height: 32),
        
        // Indicador de progresso
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: GameProgressIndicator(
            progress: currentVolume,
            label: 'Volume Atual',
          ),
        ),
      ],
    );
  }
}

