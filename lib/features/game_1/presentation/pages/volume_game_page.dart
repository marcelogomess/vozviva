import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/themes/app_theme.dart';
import '../../../../core/games/presentation/providers/game_engine_provider.dart';
import '../../../../core/audio/presentation/providers/audio_event_bus_provider.dart';
import '../../../../core/audio/domain/entities/audio_event.dart';
import '../widgets/volume_game_widget.dart';

/// Página do jogo de volume
class VolumeGamePage extends ConsumerStatefulWidget {
  const VolumeGamePage({super.key});

  @override
  ConsumerState<VolumeGamePage> createState() => _VolumeGamePageState();
}

class _VolumeGamePageState extends ConsumerState<VolumeGamePage> {
  double _currentVolume = 0.0;
  bool _isGameActive = false;
  int _score = 0;
  StreamSubscription<AudioEvent>? _audioSubscription;

  void _processVolumeEvent(double volume) {
    if (!_isGameActive) return;

    // Lógica do jogo: ganhar pontos quando volume > threshold
    if (volume > 0.5) {
      setState(() {
        _score += 10;
      });
    }
  }

  Future<void> _startGame() async {
    setState(() {
      _isGameActive = true;
      _score = 0;
    });
    
    // Iniciar processamento de áudio
    await ref.read(audioEventBusProvider.notifier).start();
    
    // Escutar eventos
    _audioSubscription = ref.read(audioEventBusProvider).listen((event) {
      if (event is VolumeDetected) {
        setState(() {
          _currentVolume = event.volume;
        });
        _processVolumeEvent(event.volume);
      }
    });
    
    ref.read(gameStateNotifierProvider('volume_game').notifier).startGame();
  }

  Future<void> _stopGame() async {
    setState(() {
      _isGameActive = false;
    });
    
    // Cancelar subscription
    await _audioSubscription?.cancel();
    _audioSubscription = null;
    
    // Parar processamento
    await ref.read(audioEventBusProvider.notifier).stop();
    ref.read(gameStateNotifierProvider('volume_game').notifier).pauseGame();
  }

  @override
  void dispose() {
    _audioSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameStateNotifierProvider('volume_game'));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jogo de Volume'),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        foregroundColor: AppTheme.lightTheme.colorScheme.onPrimary,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Score
              Text(
                'Pontuação: $_score',
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 24),
              
              // Widget do jogo
              Expanded(
                child: VolumeGameWidget(
                  currentVolume: _currentVolume,
                  isActive: _isGameActive,
                  onStart: _startGame,
                  onStop: _stopGame,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

