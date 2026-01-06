import 'package:permission_handler/permission_handler.dart';

/// Use case para solicitar permissão de microfone
class RequestMicrophonePermission {
  /// Solicita permissão de microfone
  Future<PermissionStatus> call() async {
    final status = await Permission.microphone.request();
    return status;
  }

  /// Verifica status da permissão sem solicitar
  Future<PermissionStatus> checkStatus() async {
    return await Permission.microphone.status;
  }

  /// Verifica se a permissão foi concedida
  Future<bool> isGranted() async {
    final status = await checkStatus();
    return status.isGranted;
  }

  /// Verifica se a permissão foi negada permanentemente
  Future<bool> isPermanentlyDenied() async {
    final status = await checkStatus();
    return status.isPermanentlyDenied;
  }

  /// Abre configurações do app (quando permissão negada permanentemente)
  Future<bool> openSettings() async {
    return await openAppSettings();
  }
}

