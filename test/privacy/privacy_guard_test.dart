import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Testes de regressão de PRIVACIDADE (ver skill vozviva-security-privacy).
///
/// Verificações estáticas sobre o repositório: falham se alguém introduzir
/// rede, gravação em arquivo ou SDKs de rastreamento. Se um teste aqui
/// falhar, NÃO o ajuste para passar sem uma ADR aprovada.
void main() {
  List<File> dartFilesIn(String dir) => Directory(dir)
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'))
      .toList();

  String rel(File f) => f.path.replaceAll(r'\', '/');

  test('release Android manifest does not request INTERNET', () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, isNot(contains('android.permission.INTERNET')));
    expect(manifest, contains('android.permission.RECORD_AUDIO'));
  });

  test('pubspec has no networking, analytics or crash-reporting packages', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    const forbidden = [
      'http:',
      'dio:',
      'firebase',
      'sentry',
      'amplitude',
      'mixpanel',
      'google_mobile_ads',
      'web_socket_channel',
      'grpc:',
      'supabase',
      'appsflyer',
      'facebook',
      'segment',
    ];
    for (final name in forbidden) {
      expect(pubspec, isNot(contains(name)),
          reason: 'forbidden dependency: $name');
    }
  });

  test('lib/ does not open sockets or HTTP connections', () {
    final network =
        RegExp(r'HttpClient|Socket\.|WebSocket|package:http/|package:dio/');
    for (final file in dartFilesIn('lib')) {
      expect(
        network.hasMatch(file.readAsStringSync()),
        isFalse,
        reason: '${rel(file)} uses networking APIs',
      );
    }
  });

  test(
      'the microphone is only accessed by AudioStreamDataSource, '
      'and only as an in-memory stream (never recorded to a file)', () {
    const allowed =
        'lib/core/audio/data/datasources/audio_stream_datasource.dart';
    for (final file in dartFilesIn('lib')) {
      final source = file.readAsStringSync();
      if (!source.contains('package:record/')) continue;
      expect(rel(file), endsWith(allowed),
          reason: '${rel(file)} imports record');
      // `start(` grava em arquivo; apenas `startStream(` é permitido.
      expect(RegExp(r'_recorder\.start\(').hasMatch(source), isFalse);
      expect(source, contains('startStream('));
    }
  });
}
