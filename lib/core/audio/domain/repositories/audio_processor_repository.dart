import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/audio_event.dart';
import '../entities/audio_config.dart';
import '../entities/audio_metrics.dart';

/// Repositório para processamento de áudio
abstract class AudioProcessorRepository {
  /// Inicia a captura e processamento de áudio
  Future<Either<Failure, Stream<AudioEvent>>> startProcessing(
    AudioConfig config,
  );

  /// Para o processamento de áudio
  Future<Either<Failure, void>> stopProcessing();

  /// Obtém métricas atuais de áudio
  Future<Either<Failure, AudioMetrics?>> getCurrentMetrics();

  /// Verifica se o processamento está ativo
  bool isProcessing();
}

