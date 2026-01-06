import 'dart:async';
import 'package:record/record.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/constants.dart';

/// Data source para captura de stream de áudio
class AudioStreamDataSource {
  final AudioRecorder _recorder = AudioRecorder();
  StreamController<List<int>>? _streamController;
  StreamSubscription<Uint8List>? _subscription;
  bool _isRecording = false;

  /// Inicia captura de áudio e retorna stream
  Future<Stream<List<int>>> startCapture() async {
    if (_isRecording) {
      throw AudioException('Audio capture already started');
    }

    try {
      // Verificar permissão
      if (!await _recorder.hasPermission()) {
        throw PermissionException('Microphone permission not granted');
      }

      _streamController = StreamController<List<int>>.broadcast();

      // Configurar stream de áudio
      final stream = await _recorder.startStream(
        const RecordConfig(
          sampleRate: AppConstants.audioSampleRate,
          numChannels: 1,
          encoder: AudioEncoder.pcm16bits,
        ),
      );

      _subscription = stream.listen(
        (data) {
          // Converter Uint8List para List<int> (PCM16 = 2 bytes por sample)
          final samples = data.buffer.asInt16List();
          _streamController?.add(samples.toList());
        },
        onError: (error) {
          _streamController?.addError(
            AudioException('Error capturing audio: $error'),
          );
        },
      );

      _isRecording = true;
      return _streamController!.stream;
    } catch (e) {
      _isRecording = false;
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

