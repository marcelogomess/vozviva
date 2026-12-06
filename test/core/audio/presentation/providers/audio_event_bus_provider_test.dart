import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vozviva/core/audio/domain/entities/audio_event.dart';
import 'package:vozviva/core/audio/presentation/providers/audio_event_bus_provider.dart';
import 'package:vozviva/core/audio/presentation/providers/audio_processor_provider.dart';
import 'package:vozviva/core/error/failures.dart';

import '../../../../helpers/audio_fakes.dart';

void main() {
  late FakeAudioProcessorRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = FakeAudioProcessorRepository();
    container = ProviderContainer(overrides: [
      audioProcessorRepositoryProvider.overrideWithValue(repository),
    ]);
  });

  tearDown(() => container.dispose());

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 20));

  test(
      'delivers events when the bus is only accessed through ref.read '
      '(regression: autoDispose tore the pipeline down)', () async {
    final bus = container.read(audioEventBusProvider.notifier);
    final received = <AudioEvent>[];
    var closed = false;
    bus.stream.listen(received.add, onDone: () => closed = true);

    await bus.start();
    await settle();
    repository.emit(const VolumeDetected(0.4));
    await settle();

    expect(closed, isFalse);
    expect(received, [const VolumeDetected(0.4)]);
    expect(bus.isRunning, isTrue);
  });

  test('start and stop are idempotent', () async {
    final bus = container.read(audioEventBusProvider.notifier);

    await bus.start();
    await bus.start();
    await bus.stop();
    await bus.stop();

    expect(repository.startCalls, 1);
    expect(repository.stopCalls, 1);
    expect(bus.isRunning, isFalse);
  });

  test('a start failure is surfaced as AudioError and leaves the bus stopped',
      () async {
    repository.startFailure = const PermissionFailure('denied');
    final bus = container.read(audioEventBusProvider.notifier);
    final received = <AudioEvent>[];
    bus.stream.listen(received.add);

    await bus.start();
    await settle();

    expect(received.single, isA<AudioError>());
    expect(bus.isRunning, isFalse);
  });

  test(
      'disposing the container while capturing stops the microphone '
      '(privacy guarantee)', () async {
    final bus = container.read(audioEventBusProvider.notifier);
    await bus.start();

    container.dispose();
    await settle();

    expect(repository.stopCalls, 1);
    // Recriar para o tearDown não falhar.
    container = ProviderContainer();
  });
}
