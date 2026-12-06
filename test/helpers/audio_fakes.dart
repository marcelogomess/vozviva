import 'dart:async';
import 'dart:math' as math;

import 'package:dartz/dartz.dart';
import 'package:vozviva/core/audio/data/datasources/audio_stream_datasource.dart';
import 'package:vozviva/core/audio/domain/entities/audio_config.dart';
import 'package:vozviva/core/audio/domain/entities/audio_event.dart';
import 'package:vozviva/core/audio/domain/entities/audio_metrics.dart';
import 'package:vozviva/core/audio/domain/repositories/audio_processor_repository.dart';
import 'package:vozviva/core/error/exceptions.dart';
import 'package:vozviva/core/error/failures.dart';

/// Gera amostras PCM16 de uma senoide.
///
/// [amplitude] é relativa ao fundo de escala (1.0 = 32767). RMS esperado de
/// uma senoide = amplitude / sqrt(2).
List<int> sineSamples({
  required double frequencyHz,
  required double amplitude,
  int sampleRate = 44100,
  int count = 4410,
}) {
  return List<int>.generate(count, (i) {
    final value =
        amplitude * math.sin(2 * math.pi * frequencyHz * i / sampleRate);
    return (value * 32767).round();
  });
}

/// Bloco de silêncio digital.
List<int> silence({int count = 4410}) => List<int>.filled(count, 0);

/// Data source falso: substitui o microfone. Os testes empurram amostras
/// com [emit]. Implementa a interface sem instanciar `AudioRecorder`.
class FakeAudioStreamDataSource implements AudioStreamDataSource {
  FakeAudioStreamDataSource({this.startError});

  /// Se definido, [startCapture] lança este erro.
  Object? startError;
  StreamController<List<int>>? _controller;
  int startCalls = 0;
  int stopCalls = 0;

  void emit(List<int> samples) => _controller?.add(samples);

  @override
  Future<Stream<List<int>>> startCapture() async {
    startCalls++;
    final error = startError;
    if (error != null) throw error;
    if (_controller != null) throw AudioException('already started');
    _controller = StreamController<List<int>>.broadcast();
    return _controller!.stream;
  }

  @override
  Future<void> stopCapture() async {
    stopCalls++;
    await _controller?.close();
    _controller = null;
  }

  @override
  bool get isCapturing => _controller != null;

  @override
  Future<void> dispose() => stopCapture();
}

/// Repositório falso para testar providers/UI sem pipeline real.
class FakeAudioProcessorRepository implements AudioProcessorRepository {
  FakeAudioProcessorRepository({this.startFailure});

  Failure? startFailure;
  StreamController<AudioEvent>? _controller;
  int startCalls = 0;
  int stopCalls = 0;

  void emit(AudioEvent event) => _controller?.add(event);

  @override
  Future<Either<Failure, Stream<AudioEvent>>> startProcessing(
    AudioConfig config,
  ) async {
    startCalls++;
    final failure = startFailure;
    if (failure != null) return Left(failure);
    _controller = StreamController<AudioEvent>.broadcast();
    return Right(_controller!.stream);
  }

  @override
  Future<Either<Failure, void>> stopProcessing() async {
    stopCalls++;
    await _controller?.close();
    _controller = null;
    return const Right(null);
  }

  @override
  Future<Either<Failure, AudioMetrics?>> getCurrentMetrics() async =>
      const Right(null);

  @override
  bool isProcessing() => _controller != null;
}
