import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/audio_event.dart';
import '../../domain/repositories/audio_processor_repository.dart';
import '../../domain/entities/audio_config.dart';
import 'audio_processor_provider.dart';

part 'audio_event_bus_provider.g.dart';

/// Provider para Event Bus de áudio (stream de eventos)
@riverpod
class AudioEventBus extends _$AudioEventBus {
  StreamSubscription<AudioEvent>? _subscription;
  StreamController<AudioEvent>? _controller;

  @override
  Stream<AudioEvent> build() {
    _controller = StreamController<AudioEvent>.broadcast();

    ref.onDispose(() {
      _subscription?.cancel();
      _controller?.close();
    });

    return _controller!.stream;
  }

  /// Inicia processamento de áudio e encaminha eventos para o bus
  Future<void> start() async {
    final repository = ref.read(audioProcessorRepositoryProvider);
    final config = ref.read(audioConfigStateProvider);

    final result = await repository.startProcessing(config);
    
    result.fold(
      (failure) {
        _controller?.add(AudioError(failure.message));
      },
      (stream) {
        _subscription = stream.listen(
          (event) => _controller?.add(event),
          onError: (error) => _controller?.add(AudioError(error.toString())),
        );
      },
    );
  }

  /// Para processamento de áudio
  Future<void> stop() async {
    await _subscription?.cancel();
    final repository = ref.read(audioProcessorRepositoryProvider);
    await repository.stopProcessing();
  }
}

/// Provider helper para acessar o stream diretamente (não inicia automaticamente)
@riverpod
Stream<AudioEvent> audioEventStream(AudioEventStreamRef ref) {
  return ref.watch(audioEventBusProvider);
}

