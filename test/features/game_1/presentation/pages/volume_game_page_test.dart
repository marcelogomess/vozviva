import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vozviva/core/audio/domain/entities/audio_event.dart';
import 'package:vozviva/core/audio/presentation/providers/audio_processor_provider.dart';
import 'package:vozviva/features/game_1/presentation/pages/volume_game_page.dart';

import '../../../../helpers/audio_fakes.dart';

/// Canal do permission_handler. Valores conforme
/// permission_handler_platform_interface: microphone = 7; granted = 1,
/// denied = 0.
const _permissionChannel =
    MethodChannel('flutter.baseflow.com/permissions/methods');

void main() {
  late FakeAudioProcessorRepository repository;

  void mockPermission({required int status}) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_permissionChannel, (call) async {
      switch (call.method) {
        case 'requestPermissions':
          return {7: status};
        case 'checkPermissionStatus':
          return status;
      }
      return null;
    });
  }

  setUp(() => repository = FakeAudioProcessorRepository());

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_permissionChannel, null);
  });

  Future<void> pumpPage(WidgetTester tester) {
    return tester.pumpWidget(
      ProviderScope(
        overrides: [
          audioProcessorRepositoryProvider.overrideWithValue(repository)
        ],
        child: const MaterialApp(home: VolumeGamePage()),
      ),
    );
  }

  testWidgets('starting the game opens the audio pipeline and reacts to volume',
      (tester) async {
    mockPermission(status: 1);
    await pumpPage(tester);

    await tester.tap(find.text('Iniciar'));
    await tester.pumpAndSettle();

    expect(repository.startCalls, 1);
    expect(find.text('Parar'), findsOneWidget);

    repository.emit(const VolumeDetected(0.6));
    // Dois saltos assíncronos (repositório → bus → página).
    await tester.pump(const Duration(milliseconds: 10));
    expect(find.text('Pontuação: 10'), findsOneWidget);
  });

  testWidgets('leaving the page releases the microphone (privacy)',
      (tester) async {
    mockPermission(status: 1);
    await pumpPage(tester);
    await tester.tap(find.text('Iniciar'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    expect(repository.stopCalls, 1);
  });

  testWidgets('denied permission keeps the game idle with a friendly message',
      (tester) async {
    mockPermission(status: 0);
    await pumpPage(tester);

    await tester.tap(find.text('Iniciar'));
    await tester.pump();

    expect(repository.startCalls, 0);
    expect(find.text('Iniciar'), findsOneWidget);
    expect(find.textContaining('Nenhum som é gravado'), findsOneWidget);
  });
}
