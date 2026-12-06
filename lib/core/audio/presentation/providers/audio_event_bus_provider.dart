import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/audio_event.dart';
import '../../domain/repositories/audio_processor_repository.dart';
import 'audio_processor_provider.dart';

part 'audio_event_bus_provider.g.dart';

/// Event Bus de áudio: ponto único por onde jogos recebem [AudioEvent]s.
///
/// Contrato de ciclo de vida (ver docs/decisions/0002-audio-pipeline-lifecycle.md):
/// - `keepAlive`: o bus não é destruído só porque ninguém o observa.
/// - Quem chama [start] é responsável por chamar [stop] (ex.: no `dispose`
///   da página e quando o app vai para segundo plano).
/// - [start] e [stop] são idempotentes.
/// - Se o provider for descartado com captura ativa, o microfone é parado.
@Riverpod(keepAlive: true)
class AudioEventBus extends _$AudioEventBus {
  StreamSubscription<AudioEvent>? _subscription;
  StreamController<AudioEvent>? _controller;
  late AudioProcessorRepository _repository;
  bool _isRunning = false;

  @override
  Stream<AudioEvent> build() {
    _repository = ref.watch(audioProcessorRepositoryProvider);
    final controller = StreamController<AudioEvent>.broadcast();
    _controller = controller;

    final repository = _repository;
    ref.onDispose(() {
      _subscription?.cancel();
      _subscription = null;
      if (_isRunning) {
        _isRunning = false;
        // Garantia de privacidade: nunca deixar o microfone aberto.
        unawaited(repository.stopProcessing());
      }
      controller.close();
    });

    return controller.stream;
  }

  /// Indica se a captura está ativa.
  bool get isRunning => _isRunning;

  /// Inicia processamento de áudio e encaminha eventos para o bus.
  /// Falhas são emitidas como [AudioError].
  Future<void> start() async {
    if (_isRunning) return;

    final config = ref.read(audioConfigStateProvider);
    final result = await _repository.startProcessing(config);

    result.fold(
      (failure) => _emit(AudioError(failure.message)),
      (stream) {
        _isRunning = true;
        _subscription = stream.listen(
          _emit,
          onError: (Object error) => _emit(AudioError(error.toString())),
        );
      },
    );
  }

  /// Para processamento de áudio (libera o microfone).
  Future<void> stop() async {
    if (!_isRunning) return;
    _isRunning = false;
    // Parar o repositório antes de cancelar permite que o SoundEnded final
    // (vocalização em andamento) ainda seja entregue.
    await _repository.stopProcessing();
    await _subscription?.cancel();
    _subscription = null;
  }

  /// Obtém o stream de eventos diretamente
  Stream<AudioEvent> get stream => _controller?.stream ?? const Stream.empty();

  void _emit(AudioEvent event) {
    final controller = _controller;
    if (controller != null && !controller.isClosed) {
      controller.add(event);
    }
  }
}
