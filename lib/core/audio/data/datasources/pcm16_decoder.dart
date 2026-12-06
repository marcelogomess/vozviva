import 'dart:typed_data';

/// Converte blocos de bytes PCM 16-bit little-endian (mono) em amostras
/// inteiras com sinal (-32768..32767).
///
/// Por que existe (ver docs/decisions/0002-audio-pipeline-lifecycle.md):
/// - O `Uint8List` entregue pelo plugin pode ser uma *view* sobre um buffer
///   maior (`offsetInBytes != 0`). Usar `data.buffer.asInt16List()` lê o
///   buffer inteiro, inclusive bytes que não pertencem ao bloco.
/// - Um bloco pode terminar no meio de uma amostra (número ímpar de bytes).
///   O byte pendente é guardado e combinado com o próximo bloco, em vez de
///   lançar `RangeError` ou desalinhar todas as amostras seguintes.
///
/// Processamento 100% em memória: nenhum byte é persistido ou transmitido.
class Pcm16Decoder {
  int? _pendingByte;

  /// Converte [bytes] em amostras. Pode retornar lista vazia se o bloco
  /// contiver apenas um byte (que fica pendente para o próximo bloco).
  List<int> convert(Uint8List bytes) {
    final pending = _pendingByte;
    final totalBytes = bytes.length + (pending == null ? 0 : 1);
    final sampleCount = totalBytes ~/ 2;
    final samples = Int16List(sampleCount);

    int byteAt(int index) {
      if (pending == null) return bytes[index];
      return index == 0 ? pending : bytes[index - 1];
    }

    for (var i = 0; i < sampleCount; i++) {
      final low = byteAt(i * 2);
      final high = byteAt(i * 2 + 1);
      // Int16List faz o wrap para o intervalo com sinal.
      samples[i] = low | (high << 8);
    }

    _pendingByte = totalBytes.isOdd ? byteAt(totalBytes - 1) : null;
    return samples;
  }

  /// Descarta qualquer byte pendente (usar ao iniciar/parar a captura).
  void reset() => _pendingByte = null;
}
