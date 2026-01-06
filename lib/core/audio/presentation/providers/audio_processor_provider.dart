import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/repositories/audio_processor_repository.dart';
import '../../domain/entities/audio_config.dart';
import '../../data/repositories/audio_processor_repository_impl.dart';
import '../../data/datasources/audio_stream_datasource.dart';
import '../../domain/usecases/detect_volume.dart';
import '../../domain/usecases/detect_duration.dart';
import '../../domain/usecases/detect_pitch.dart';

part 'audio_processor_provider.g.dart';

/// Provider para AudioStreamDataSource
@riverpod
AudioStreamDataSource audioStreamDataSource(AudioStreamDataSourceRef ref) {
  final dataSource = AudioStreamDataSource();
  ref.onDispose(() => dataSource.dispose());
  return dataSource;
}

/// Provider para DetectVolume
@riverpod
DetectVolume detectVolume(DetectVolumeRef ref) {
  return DetectVolume();
}

/// Provider para DetectDuration
@riverpod
DetectDuration detectDuration(DetectDurationRef ref) {
  return DetectDuration();
}

/// Provider para DetectPitch
@riverpod
DetectPitch detectPitch(DetectPitchRef ref) {
  return DetectPitch();
}

/// Provider para AudioProcessorRepository
@riverpod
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
@riverpod
class AudioConfigState extends _$AudioConfigState {
  @override
  AudioConfig build() => const AudioConfig();

  void updateConfig(AudioConfig config) {
    state = config;
  }
}

