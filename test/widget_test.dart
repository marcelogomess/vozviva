import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vozviva/main.dart';

void main() {
  testWidgets('VozVivaApp renders the volume game idle screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: VozVivaApp()));

    expect(find.text('Jogo de Volume'), findsOneWidget);
    expect(find.text('Iniciar'), findsOneWidget);
    // O microfone não é aberto só por exibir a tela.
    expect(find.byIcon(Icons.mic_off), findsOneWidget);
  });
}
