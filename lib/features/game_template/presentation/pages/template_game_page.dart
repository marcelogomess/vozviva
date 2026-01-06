import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/themes/app_theme.dart';
import '../../../../shared/widgets/audio_visualizer.dart';
import '../../../../shared/widgets/game_button.dart';
import '../../../../shared/widgets/progress_indicator.dart';
import '../../domain/entities/template_game_config.dart';
import '../widgets/template_game_widget.dart';

/// Página base para jogos
class TemplateGamePage extends ConsumerWidget {
  final TemplateGameConfig config;

  const TemplateGamePage({
    super.key,
    required this.config,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(config.gameName),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        foregroundColor: AppTheme.lightTheme.colorScheme.onPrimary,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Descrição do jogo
              Text(
                config.description,
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              
              // Widget do jogo
              Expanded(
                child: TemplateGameWidget(config: config),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

