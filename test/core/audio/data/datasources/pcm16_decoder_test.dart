import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vozviva/core/audio/data/datasources/pcm16_decoder.dart';

void main() {
  group('Pcm16Decoder', () {
    late Pcm16Decoder decoder;

    setUp(() => decoder = Pcm16Decoder());

    test('decodes little-endian signed samples', () {
      // 1, -1, 32767, -32768
      final bytes = Uint8List.fromList([
        0x01, 0x00, //
        0xFF, 0xFF, //
        0xFF, 0x7F, //
        0x00, 0x80, //
      ]);

      expect(decoder.convert(bytes), [1, -1, 32767, -32768]);
    });

    test('respects the view offset instead of reading the whole buffer', () {
      // Buffer maior; a view começa no byte 2 e tem 4 bytes.
      final backing =
          Uint8List.fromList([0x11, 0x11, 0x02, 0x00, 0x03, 0x00, 0x22, 0x22]);
      final view = Uint8List.view(backing.buffer, 2, 4);

      expect(decoder.convert(view), [2, 3]);
    });

    test('carries an odd trailing byte over to the next chunk', () {
      // Amostra 0x0102 (258) dividida entre dois blocos.
      expect(decoder.convert(Uint8List.fromList([0x05, 0x00, 0x02])), [5]);
      expect(decoder.convert(Uint8List.fromList([0x01, 0x07, 0x00])), [258, 7]);
    });

    test('single byte chunk yields no samples and does not throw', () {
      expect(decoder.convert(Uint8List.fromList([0x10])), isEmpty);
      expect(decoder.convert(Uint8List.fromList([0x00])), [0x10]);
    });

    test('reset drops the pending byte', () {
      decoder.convert(Uint8List.fromList([0x10]));
      decoder.reset();
      expect(decoder.convert(Uint8List.fromList([0x01, 0x00])), [1]);
    });
  });
}
