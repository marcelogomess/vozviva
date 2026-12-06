import 'dart:async';
import 'package:dartz/dartz.dart';
import '../../domain/repositories/audio_processor_repository.dart';
import '../../domain/entities/audio_event.dart';
import '../../domain/entities/audio_config.dart';
import '../../domain/entities/audio_metrics.dart';
import '../../domain/usecases/detect_volume.dart';
import '../../domain/usecases/detect_duration.dart';
import '../../domain/usecases/detect_pitch.dart';
import '../../data/datasources/audio_stream_datasource.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/constants.dart';

/// Implementação do repositório de processamento de áudio.
///
/// Transforma blocos de amostras PCM em [AudioEvent]s. Todo o processamento
/// acontece em memória, no dispositivo. Ver
/// docs/decisions/0002-audio-pipeline-lifecycle.md e
/// docs/decisions/0003-vocalization-duration-semantics.md.
class AudioProcessorRepositoryImpl implements AudioProcessorRepository {
  final AudioStreamDataSource _dataSource;
  final DetectVolume _detectVolume;
  final DetectDuration _detectDuration;
  final DetectPitch _detectPitch;
  final DateTime Function() _now;

  StreamController<AudioEvent>? _eventController;
  StreamSubscription<List<int>>? _audioSubscription;
  AudioMetrics? _currentMetrics;
  AudioConfig? _currentConfig;
  Timer? _processingTimer;

  AudioProcessorRepositoryImpl(
    this._dataSource,
    this._detectVolume,
    this._detectDuration,
    this._detectPitch, {
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  @override
  Future<Either<Failure, Stream<AudioEvent>>> startProcessing(
    AudioConfig config,
  ) async {
    if (_eventController != null) {
      return const Left(AudioFailure('Processing already started'));
    }

    // Fechado em stopProcessing()/_resetAfterFailedStart().
    // ignore: close_sinks
    final controller = StreamController<AudioEvent>.broadcast();
    _eventController = controller;
    _currentConfig = config;

    try {
      // Iniciar captura de áudio
      final audioStream = await _dataSource.startCapture();

      // Processar stream de áudio
      _audioSubscription = audioStream.listen(
        _processAudioSamples,
        onError: (Object error) => _emit(AudioError(error.toString())),
      );

      // Timer para processamento periódico (detecção de fim de som)
      _processingTimer = Timer.periodic(
        AppConstants.audioProcessingInterval,
        (_) => _processPeriodic(),
      );

      return Right(controller.stream);
    } on PermissionException catch (e) {
      await _resetAfterFailedStart();
      return Left(PermissionFailure(e.message));
    } on AudioException catch (e) {
      await _resetAfterFailedStart();
      return Left(AudioFailure(e.message));
    } catch (e) {
      await _resetAfterFailedStart();
      return Left(AudioFailure('Failed to start processing: $e'));
    }
  }

  /// Sem este reset, uma falha (ex.: permissão negada) deixava o
  /// controller não-nulo e toda tentativa seguinte retornava
  /// "Processing already started".
  Future<void> _resetAfterFailedStart() async {
    await _eventController?.close();
    _eventController = null;
    _currentConfig = null;
  }

  void _emit(AudioEvent event) {
    final controller = _eventController;
    if (controller != null && !controller.isClosed) {
      controller.add(event);
    }
  }

  void _processAudioSamples(List<int> samples) {
    final config = _currentConfig;
    if (config == null) return;

    final volume = _detectVolume.calculateRMS(samples);
    final timestamp = _now();

    _emit(VolumeDetected(volume));

    if (_detectVolume.isVolumeAboveThreshold(volume, config.volumeThreshold)) {
      final wasActive = _detectDuration.isActive;
      // Deve ser chamado para TODO bloco acima do limiar: atualiza o instante
      // do último som. Antes era chamado só na transição, o que fazia
      // vocalizações contínuas serem cortadas a cada `silenceThreshold`.
      _detectDuration.onSoundStarted(timestamp);
      if (!wasActive) {
        _emit(const SoundStarted());
      }
    }

    _currentMetrics = AudioMetrics(
      volume: volume,
      duration: _detectDuration.isActive
          ? timestamp.difference(_detectDuration.soundStartTime ?? timestamp)
          : Duration.zero,
      timestamp: timestamp,
    );

    // Detecção de pitch (se habilitada)
    if (config.enablePitchDetection) {
      final pitch = _detectPitch.detectPitch(
        samples,
        AppConstants.audioSampleRate,
      );
      if (pitch != null) {
        _emit(PitchDetected(pitch));
        _currentMetrics = _currentMetrics?.copyWith(pitch: pitch);
      }
    }
  }

  void _processPeriodic() {
    final config = _currentConfig;
    if (config == null) return;

    final duration = _detectDuration.checkSoundEnded(
      _now(),
      silenceThreshold: config.silenceThreshold,
    );
    if (duration == null) return;
    // A duração reportada inclui a janela de silêncio final; o filtro de
    // ruído compara apenas o tempo efetivamente sonoro.
    _emitSoundEndedIfValid(
      duration,
      config,
      voicedDuration: duration - config.silenceThreshold,
    );
  }

  /// Sons cujo tempo sonoro é menor que `minSoundDuration` são tratados
  /// como ruído (cliques, batidas). Sons longos NUNCA são descartados: toda
  /// vocalização é válida (ADR 0003).
  ///
  /// [duration] é o valor reportado em `SoundEnded` (semântica inalterada).
  void _emitSoundEndedIfValid(
    Duration? duration,
    AudioConfig config, {
    required Duration voicedDuration,
  }) {
    if (duration == null) return;
    if (voicedDuration >= config.minSoundDuration) {
      _emit(SoundEnded(duration));
    }
  }

  @override
  Future<Either<Failure, void>> stopProcessing() async {
    try {
      _processingTimer?.cancel();
      _processingTimer = null;

      await _audioSubscription?.cancel();
      _audioSubscription = null;

      await _dataSource.stopCapture();

      // Forçar fim de detecção de duração (antes de fechar o controller)
      final config = _currentConfig;
      final duration = _detectDuration.forceEnd(_now());
      if (config != null && duration != null) {
        // Parada durante o som: não há janela de silêncio a descontar.
        _emitSoundEndedIfValid(duration, config, voicedDuration: duration);
      }

      await _eventController?.close();
      _eventController = null;
      _currentMetrics = null;
      _currentConfig = null;

      return const Right(null);
    } catch (e) {
      return Left(AudioFailure('Failed to stop processing: $e'));
    }
  }

  @override
  Future<Either<Failure, AudioMetrics?>> getCurrentMetrics() async {
    return Right(_currentMetrics);
  }

  @override
  bool isProcessing() {
    return _eventController != null && _dataSource.isCapturing;
  }
}
