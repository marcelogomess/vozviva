import 'dart:async';
import 'dart:typed_data';
import 'package:record/record.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/constants.dart';
import 'pcm16_decoder.dart';

/// Data source para captura de stream de áudio do microfone.
///
/// PRIVACIDADE: usa exclusivamente `startStream` (amostras em memória).
/// Nunca use `AudioRecorder.start(path: ...)` — isso grava em arquivo.
/// Ver .claude/skills/vozviva-security-privacy/SKILL.md.
class AudioStreamDataSource {
  final AudioRecorder _recorder = AudioRecorder();
  final Pcm16Decoder _decoder = Pcm16Decoder();
  StreamController<List<int>>? _streamController;
  StreamSubscription<Uint8List>? _subscription;
  bool _isRecording = false;

  /// Inicia captura de áudio e retorna stream de amostras PCM16.
  Future<Stream<List<int>>> startCapture() async {
    if (_isRecording) {
      throw AudioException('Audio capture already started');
    }

    try {
      // Verificar permissão
      if (!await _recorder.hasPermission()) {
        throw PermissionException('Microphone permission not granted');
      }

      _decoder.reset();
      _streamController = StreamController<List<int>>.broadcast();

      // Configurar stream de áudio (somente memória, sem arquivo)
      final stream = await _recorder.startStream(
        const RecordConfig(
          sampleRate: AppConstants.audioSampleRate,
          numChannels: 1,
          encoder: AudioEncoder.pcm16bits,
        ),
      );

      _subscription = stream.listen(
        (data) {
          final samples = _decoder.convert(data);
          if (samples.isNotEmpty) {
            _streamController?.add(samples);
          }
        },
        onError: (Object error) {
          _streamController?.addError(
            AudioException('Error capturing audio: $error'),
          );
        },
      );

      _isRecording = true;
      return _streamController!.stream;
    } catch (e) {
      _isRecording = false;
      await _subscription?.cancel();
      _subscription = null;
      await _streamController?.close();
      _streamController = null;
      if (e is AudioException || e is PermissionException) {
        rethrow;
      }
      throw AudioException('Failed to start audio capture: $e');
    }
  }

  /// Para a captura de áudio
  Future<void> stopCapture() async {
    if (!_isRecording) return;

    try {
      await _subscription?.cancel();
      await _streamController?.close();
      await _recorder.stop();

      _subscription = null;
      _streamController = null;
      _decoder.reset();
      _isRecording = false;
    } catch (e) {
      throw AudioException('Failed to stop audio capture: $e');
    }
  }

  /// Verifica se está capturando
  bool get isCapturing => _isRecording;

  /// Dispose resources
  Future<void> dispose() async {
    await stopCapture();
    await _recorder.dispose();
  }
}
