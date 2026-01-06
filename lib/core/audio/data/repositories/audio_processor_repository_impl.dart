import 'dart:async';
import 'dart:typed_data';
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

/// Implementação do repositório de processamento de áudio
class AudioProcessorRepositoryImpl implements AudioProcessorRepository {
  final AudioStreamDataSource _dataSource;
  final DetectVolume _detectVolume;
  final DetectDuration _detectDuration;
  final DetectPitch _detectPitch;

  StreamController<AudioEvent>? _eventController;
  StreamSubscription<List<int>>? _audioSubscription;
  AudioMetrics? _currentMetrics;
  AudioConfig? _currentConfig;
  Timer? _processingTimer;

  AudioProcessorRepositoryImpl(
    this._dataSource,
    this._detectVolume,
    this._detectDuration,
    this._detectPitch,
  );

  @override
  Future<Either<Failure, Stream<AudioEvent>>> startProcessing(
    AudioConfig config,
  ) async {
    try {
      if (_eventController != null) {
        return const Left(AudioFailure('Processing already started'));
      }

      _currentConfig = config;
      _eventController = StreamController<AudioEvent>.broadcast();

      // Iniciar captura de áudio
      final audioStream = await _dataSource.startCapture();

      // Processar stream de áudio
      _audioSubscription = audioStream.listen(
        (samples) => _processAudioSamples(samples),
        onError: (error) {
          _eventController?.add(AudioError(error.toString()));
        },
      );

      // Timer para processamento periódico
      _processingTimer = Timer.periodic(
        AppConstants.audioProcessingInterval,
        (_) => _processPeriodic(),
      );

      return Right(_eventController!.stream);
    } on PermissionException catch (e) {
      return Left(PermissionFailure(e.message));
    } on AudioException catch (e) {
      return Left(AudioFailure(e.message));
    } catch (e) {
      return Left(AudioFailure('Failed to start processing: $e'));
    }
  }

  void _processAudioSamples(List<int> samples) {
    if (_currentConfig == null) return;

    final volume = _detectVolume.calculateRMS(samples);
    final timestamp = DateTime.now();

    // Atualizar métricas atuais
    _currentMetrics = AudioMetrics(
      volume: volume,
      duration: _detectDuration.isActive
          ? timestamp.difference(
              _detectDuration.soundStartTime ?? timestamp,
            )
          : Duration.zero,
      timestamp: timestamp,
    );

    // Emitir evento de volume
    _eventController?.add(VolumeDetected(volume));

    // Verificar início/fim de som
    if (_detectVolume.isVolumeAboveThreshold(
      volume,
      _currentConfig!.volumeThreshold,
    )) {
      if (!_detectDuration.isActive) {
        _detectDuration.onSoundStarted(timestamp);
        _eventController?.add(const SoundStarted());
      }
    }

    // Detecção de pitch (se habilitada)
    if (_currentConfig!.enablePitchDetection) {
      final pitch = _detectPitch.detectPitch(
        samples,
        AppConstants.audioSampleRate,
      );
      if (pitch != null) {
        _eventController?.add(PitchDetected(pitch));
        _currentMetrics = _currentMetrics?.copyWith(pitch: pitch);
      }
    }
  }

  void _processPeriodic() {
    if (_currentConfig == null) return;

    final now = DateTime.now();
    final duration = _detectDuration.checkSoundEnded(now);

    if (duration != null) {
      // Validar duração
      if (duration >= _currentConfig!.minSoundDuration &&
          duration <= _currentConfig!.maxSoundDuration) {
        _eventController?.add(SoundEnded(duration));
      }
    }
  }

  @override
  Future<Either<Failure, void>> stopProcessing() async {
    try {
      await _processingTimer?.cancel();
      _processingTimer = null;

      await _audioSubscription?.cancel();
      _audioSubscription = null;

      await _dataSource.stopCapture();

      // Forçar fim de detecção de duração
      final duration = _detectDuration.forceEnd(DateTime.now());
      if (duration != null) {
        _eventController?.add(SoundEnded(duration));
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

