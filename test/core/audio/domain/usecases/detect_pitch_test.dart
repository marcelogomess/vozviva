import 'package:flutter_test/flutter_test.dart';
import 'package:vozviva/core/audio/domain/usecases/detect_pitch.dart';

import '../../../../helpers/audio_fakes.dart';

/// Testes de CARACTERIZAÇÃO: documentam o comportamento atual do algoritmo
/// de autocorrelação, inclusive suas limitações. Se o algoritmo for
/// melhorado, atualize os testes marcados como "limitation" conscientemente.
void main() {
  late DetectPitch detectPitch;

  setUp(() => detectPitch = DetectPitch());

  test('detects the fundamental of a loud 200 Hz tone', () {
    final samples = sineSamples(frequencyHz: 200, amplitude: 0.9);
    expect(detectPitch.detectPitch(samples, 44100), closeTo(200, 2));
  });

  test('returns null for silence', () {
    expect(detectPitch.detectPitch(silence(), 44100), isNull);
  });

  test('returns null for too few samples', () {
    expect(detectPitch.detectPitch([1], 44100), isNull);
  });

  test(
      'limitation: a normal-level voice (amplitude 0.3) is not detected '
      'because the correlation is not energy-normalized', () {
    final samples = sineSamples(frequencyHz: 200, amplitude: 0.3);
    expect(detectPitch.detectPitch(samples, 44100), isNull);
  });
}
