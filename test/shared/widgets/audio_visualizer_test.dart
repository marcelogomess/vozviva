import 'package:flutter_test/flutter_test.dart';
import 'package:vozviva/shared/widgets/audio_visualizer.dart';
import 'package:flutter/material.dart';

void main() {
  group('AudioVisualizer', () {
    testWidgets('should display volume percentage', (tester) async {
      // Arrange
      const volume = 0.75;

      // Act
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AudioVisualizer(
              volume: volume,
              isActive: true,
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('75%'), findsOneWidget);
    });

    testWidgets('should display mic icon when active', (tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AudioVisualizer(
              volume: 0.5,
              isActive: true,
            ),
          ),
        ),
      );

      // Assert
      expect(find.byIcon(Icons.mic), findsOneWidget);
    });

    testWidgets('should display mic_off icon when inactive', (tester) async {
      // Arrange & Act
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AudioVisualizer(
              volume: 0.5,
              isActive: false,
            ),
          ),
        ),
      );

      // Assert
      expect(find.byIcon(Icons.mic_off), findsOneWidget);
    });
  });
}
