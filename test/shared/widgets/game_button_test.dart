import 'package:flutter_test/flutter_test.dart';
import 'package:vozviva/shared/widgets/game_button.dart';
import 'package:flutter/material.dart';

void main() {
  group('GameButton', () {
    testWidgets('should display text', (tester) async {
      // Arrange
      const text = 'Iniciar';

      // Act
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: GameButton(text: text),
          ),
        ),
      );

      // Assert
      expect(find.text(text), findsOneWidget);
    });

    testWidgets('should call onPressed when tapped', (tester) async {
      // Arrange
      var wasPressed = false;
      void onPressed() {
        wasPressed = true;
      }

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GameButton(
              text: 'Test',
              onPressed: onPressed,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Test'));
      await tester.pump();

      // Assert
      expect(wasPressed, isTrue);
    });

    testWidgets('should display icon when provided', (tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: GameButton(
              text: 'Test',
              icon: Icons.play_arrow,
            ),
          ),
        ),
      );

      // Assert
      expect(find.byIcon(Icons.play_arrow), findsOneWidget);
    });
    testWidgets('does not overflow with enlarged system font (regression)',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(2.0)),
            child: Scaffold(
              body: Center(
                child: GameButton(text: 'Iniciar', icon: Icons.play_arrow),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Iniciar'), findsOneWidget);
    });
  });
}
