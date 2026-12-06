import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../../shared/themes/app_theme.dart';
import '../../../../core/games/presentation/providers/game_engine_provider.dart';
import '../../../../core/audio/presentation/providers/audio_event_bus_provider.dart';
import '../../../../core/audio/domain/entities/audio_event.dart';
import '../widgets/volume_game_widget.dart';

/// Página do jogo de volume
class VolumeGamePage extends ConsumerStatefulWidget {
  const VolumeGamePage({super.key});

  static const String gameId = 'volume_game';

  @override
  ConsumerState<VolumeGamePage> createState() => _VolumeGamePageState();
}

class _VolumeGamePageState extends ConsumerState<VolumeGamePage> {
  /// Mensagem neutra para o adulto acompanhante. Detalhes técnicos vão
  /// apenas para o log de debug — nunca para a tela da criança.
  static const String _audioUnavailableMessage =
      'Não foi possível usar o microfone agora. Tente novamente.';

  double _currentVolume = 0.0;
  bool _isGameActive = false;
  int _score = 0;
  StreamSubscription<AudioEvent>? _audioSubscription;
  late final AudioEventBus _audioBus;
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    // Capturado aqui para poder ser usado com segurança em dispose().
    _audioBus = ref.read(audioEventBusProvider.notifier);
    // Privacidade: o microfone nunca fica aberto com o app em segundo plano.
    _lifecycleListener = AppLifecycleListener(onHide: _onAppHidden);
  }

  void _onAppHidden() {
    if (_isGameActive) {
      _stopGame();
    }
  }

  void _processVolumeEvent(double volume) {
    if (!_isGameActive) return;

    // Lógica do jogo: ganhar pontos quando volume > threshold.
    // ATENÇÃO: 0.5 de RMS exige som muito alto. Calibração pendente de
    // decisão de produto — ver docs/ARCHITECTURE_REVIEW.md (D-1).
    if (volume > 0.5) {
      setState(() {
        _score += 10;
      });
    }
  }

  void _showMessage(String message, {SnackBarAction? action}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 4),
        action: action,
      ),
    );
  }

  void _logAudioIssue(Object detail) {
    debugPrint('[VolumeGamePage] audio issue: $detail');
  }

  Future<void> _startGame() async {
    // Solicitar permissão de microfone antes de iniciar
    final permissionStatus = await Permission.microphone.request();
    if (!permissionStatus.isGranted) {
      _showMessage(
        'Para brincar, o VozViva precisa ouvir o microfone. '
        'Nenhum som é gravado.',
        action: permissionStatus.isPermanentlyDenied
            ? const SnackBarAction(
                label: 'Ajustes',
                onPressed: openAppSettings,
              )
            : null,
      );
      return;
    }

    if (!mounted) return;
    setState(() {
      _isGameActive = true;
      _score = 0;
    });

    try {
      // Escutar eventos ANTES de iniciar o processamento
      await _audioSubscription?.cancel();
      _audioSubscription = _audioBus.stream.listen(
        (event) {
          if (!mounted) return;

          if (event is VolumeDetected) {
            setState(() {
              _currentVolume = event.volume;
            });
            _processVolumeEvent(event.volume);
          } else if (event is AudioError) {
            _logAudioIssue(event.message);
            _showMessage(_audioUnavailableMessage);
          }
        },
        onError: (Object error) {
          _logAudioIssue(error);
          _showMessage(_audioUnavailableMessage);
        },
      );

      await _audioBus.start();

      if (!_audioBus.isRunning) {
        // Falha já comunicada via AudioError; voltar ao estado inicial.
        if (mounted) setState(() => _isGameActive = false);
        return;
      }

      ref
          .read(gameStateNotifierProvider(VolumeGamePage.gameId).notifier)
          .startGame();
    } catch (e) {
      _logAudioIssue(e);
      if (mounted) setState(() => _isGameActive = false);
      _showMessage(_audioUnavailableMessage);
    }
  }

  Future<void> _stopGame() async {
    if (mounted) {
      setState(() {
        _isGameActive = false;
        _currentVolume = 0.0;
      });
    }

    await _audioSubscription?.cancel();
    _audioSubscription = null;

    await _audioBus.stop();
    if (mounted) {
      ref
          .read(gameStateNotifierProvider(VolumeGamePage.gameId).notifier)
          .pauseGame();
    }
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    _audioSubscription?.cancel();
    // Privacidade: sair da tela sempre libera o microfone.
    unawaited(_audioBus.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Mantém o estado do jogo vivo enquanto a página existir (autoDispose).
    ref.watch(gameStateNotifierProvider(VolumeGamePage.gameId));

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
