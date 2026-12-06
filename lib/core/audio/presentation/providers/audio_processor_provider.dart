import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/repositories/audio_processor_repository.dart';
import '../../domain/entities/audio_config.dart';
import '../../data/repositories/audio_processor_repository_impl.dart';
import '../../data/datasources/audio_stream_datasource.dart';
import '../../domain/usecases/detect_volume.dart';
import '../../domain/usecases/detect_duration.dart';
import '../../domain/usecases/detect_pitch.dart';

part 'audio_processor_provider.g.dart';

// Todos os providers de infraestrutura de áudio são `keepAlive`.
//
// O microfone é um recurso de hardware único, com ciclo de vida explícito
// (start/stop). Com `autoDispose`, um `ref.read` sem listener destruía o
// repositório e o data source logo após o start, encerrando a captura.
// Ver docs/decisions/0002-audio-pipeline-lifecycle.md.

/// Provider para AudioStreamDataSource
@Riverpod(keepAlive: true)
AudioStreamDataSource audioStreamDataSource(AudioStreamDataSourceRef ref) {
  final dataSource = AudioStreamDataSource();
  ref.onDispose(() => dataSource.dispose());
  return dataSource;
}

/// Provider para DetectVolume
@Riverpod(keepAlive: true)
DetectVolume detectVolume(DetectVolumeRef ref) {
  return DetectVolume();
}

/// Provider para DetectDuration (stateful: uma instância por pipeline)
@Riverpod(keepAlive: true)
DetectDuration detectDuration(DetectDurationRef ref) {
  return DetectDuration();
}

/// Provider para DetectPitch
@Riverpod(keepAlive: true)
DetectPitch detectPitch(DetectPitchRef ref) {
  return DetectPitch();
}

/// Provider para AudioProcessorRepository
@Riverpod(keepAlive: true)
AudioProcessorRepository audioProcessorRepository(
  AudioProcessorRepositoryRef ref,
) {
  return AudioProcessorRepositoryImpl(
    ref.watch(audioStreamDataSourceProvider),
    ref.watch(detectVolumeProvider),
    ref.watch(detectDurationProvider),
    ref.watch(detectPitchProvider),
  );
}

/// Provider para AudioConfig (configurável)
@Riverpod(keepAlive: true)
class AudioConfigState extends _$AudioConfigState {
  @override
  AudioConfig build() => const AudioConfig();

  void updateConfig(AudioConfig config) {
    state = config;
  }
}
