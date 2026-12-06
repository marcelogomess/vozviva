import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vozviva/core/audio/data/repositories/audio_processor_repository_impl.dart';
import 'package:vozviva/core/audio/domain/entities/audio_config.dart';
import 'package:vozviva/core/audio/domain/entities/audio_event.dart';
import 'package:vozviva/core/audio/domain/usecases/detect_duration.dart';
import 'package:vozviva/core/audio/domain/usecases/detect_pitch.dart';
import 'package:vozviva/core/audio/domain/usecases/detect_volume.dart';
import 'package:vozviva/core/error/exceptions.dart';
import 'package:vozviva/core/error/failures.dart';

import '../../../../helpers/audio_fakes.dart';

/// Testes do pipeline de áudio sem microfone: amostras sintéticas entram pelo
/// FakeAudioStreamDataSource e o tempo é controlado com fakeAsync.
void main() {
  // RMS ≈ 0.57, acima do limiar padrão (0.3).
  final loudChunk = sineSamples(frequencyHz: 220, amplitude: 0.8);
  const tick = Duration(milliseconds: 100);

  late FakeAudioStreamDataSource dataSource;
  late List<AudioEvent> events;

  AudioProcessorRepositoryImpl buildRepo(FakeAsync async) {
    final clock = async.getClock(DateTime(2026));
    return AudioProcessorRepositoryImpl(
      dataSource,
      DetectVolume(),
      DetectDuration(),
      DetectPitch(),
      now: clock.now,
    );
  }

  void start(
    AudioProcessorRepositoryImpl repo,
    FakeAsync async, [
    AudioConfig config = const AudioConfig(),
  ]) {
    repo.startProcessing(config).then(
          (result) => result.fold(
            (failure) => fail('unexpected failure: $failure'),
            (stream) => stream.listen(events.add),
          ),
        );
    async.flushMicrotasks();
  }

  /// Emite um bloco alto a cada [tick], por [duration].
  void sustainSound(FakeAsync async, Duration duration) {
    for (var t = Duration.zero; t < duration; t += tick) {
      dataSource.emit(loudChunk);
      async.elapse(tick);
    }
  }

  setUp(() {
    dataSource = FakeAudioStreamDataSource();
    events = [];
  });

  group('AudioProcessorRepositoryImpl – duration', () {
    test('a sustained 2s vocalization yields ONE SoundEnded (regression)', () {
      fakeAsync((async) {
        final repo = buildRepo(async);
        start(repo, async);

        sustainSound(async, const Duration(seconds: 2));
        async.elapse(const Duration(seconds: 1)); // silêncio

        final ended = events.whereType<SoundEnded>().toList();
        expect(events.whereType<SoundStarted>(), hasLength(1));
        expect(ended, hasLength(1));
        expect(
          ended.single.duration.inMilliseconds,
          inInclusiveRange(1900, 2600),
        );
      });
    });

    test('uses AudioConfig.silenceThreshold instead of the global constant',
        () {
      fakeAsync((async) {
        final repo = buildRepo(async);
        start(
          repo,
          async,
          const AudioConfig(silenceThreshold: Duration(seconds: 1)),
        );

        sustainSound(async, const Duration(milliseconds: 300));
        async.elapse(const Duration(milliseconds: 700));
        expect(events.whereType<SoundEnded>(), isEmpty);

        async.elapse(const Duration(milliseconds: 500));
        expect(events.whereType<SoundEnded>(), hasLength(1));
      });
    });

    test('vocalizations longer than maxSoundDuration are NOT discarded', () {
      fakeAsync((async) {
        final repo = buildRepo(async);
        start(repo, async);

        sustainSound(async, const Duration(seconds: 6)); // max padrão = 5s
        async.elapse(const Duration(seconds: 1));

        final ended = events.whereType<SoundEnded>().toList();
        expect(ended, hasLength(1));
        expect(ended.single.duration, greaterThan(const Duration(seconds: 5)));
      });
    });

    test('sounds shorter than minSoundDuration are treated as noise', () {
      fakeAsync((async) {
        final repo = buildRepo(async);
        start(repo, async);

        dataSource.emit(loudChunk); // um único bloco ≈ clique
        async.elapse(const Duration(seconds: 1));

        expect(events.whereType<SoundEnded>(), isEmpty);
      });
    });

    test('quiet input emits VolumeDetected but no SoundStarted', () {
      fakeAsync((async) {
        final repo = buildRepo(async);
        start(repo, async);

        dataSource.emit(silence());
        async.elapse(tick);

        expect(events.whereType<VolumeDetected>().single.volume, 0.0);
        expect(events.whereType<SoundStarted>(), isEmpty);
      });
    });
  });

  // Lifecycle tests use real async with a manual clock: cancelling a
  // broadcast subscription returns a root-zone future, so awaiting stop()
  // inside fakeAsync never resumes (harness artifact, not a code bug).
  group('AudioProcessorRepositoryImpl – lifecycle', () {
    late DateTime fakeNow;
    late AudioProcessorRepositoryImpl repo;

    setUp(() {
      fakeNow = DateTime(2026);
      repo = AudioProcessorRepositoryImpl(
        dataSource,
        DetectVolume(),
        DetectDuration(),
        DetectPitch(),
        now: () => fakeNow,
      );
    });

    tearDown(() => repo.stopProcessing());

    Future<void> deliver() => Future<void>.delayed(Duration.zero);

    Future<void> startReal() async {
      final result = await repo.startProcessing(const AudioConfig());
      result.fold(
        (failure) => fail('unexpected failure: $failure'),
        (stream) => stream.listen(events.add),
      );
    }

    test(
        'stop emits the in-progress SoundEnded, closes the stream and '
        'releases the data source', () async {
      await startReal();
      for (var i = 0; i < 8; i++) {
        dataSource.emit(loudChunk);
        await deliver();
        fakeNow = fakeNow.add(tick);
      }

      await repo.stopProcessing();
      await deliver();

      final ended = events.whereType<SoundEnded>().toList();
      expect(ended, hasLength(1));
      expect(ended.single.duration, const Duration(milliseconds: 800));
      expect(dataSource.stopCalls, 1);
      expect(repo.isProcessing(), isFalse);

      final countAfterStop = events.length;
      dataSource.emit(loudChunk);
      await deliver();
      expect(events.length, countAfterStop);
    });

    test('a failed start (permission) does not block later starts', () async {
      dataSource.startError = PermissionException('denied');

      final first = await repo.startProcessing(const AudioConfig());
      expect(first.fold((f) => f, (_) => null), isA<PermissionFailure>());

      dataSource.startError = null;
      await startReal();
      expect(repo.isProcessing(), isTrue);
    });

    test('starting twice returns a failure without opening a second capture',
        () async {
      await startReal();

      final second = await repo.startProcessing(const AudioConfig());

      expect(second.fold((f) => f, (_) => null), isA<AudioFailure>());
      expect(dataSource.startCalls, 1);
    });
  });
}
