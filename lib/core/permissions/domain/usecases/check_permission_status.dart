import 'package:permission_handler/permission_handler.dart';

/// Use case para verificar status de permissão
class CheckPermissionStatus {
  /// Verifica status da permissão de microfone
  Future<PermissionStatus> call() async {
    return await Permission.microphone.status;
  }

  /// Verifica se está concedida
  Future<bool> isGranted() async {
    final status = await call();
    return status.isGranted;
  }

  /// Verifica se está negada
  Future<bool> isDenied() async {
    final status = await call();
    return status.isDenied;
  }

  /// Verifica se está negada permanentemente
  Future<bool> isPermanentlyDenied() async {
    final status = await call();
    return status.isPermanentlyDenied;
  }
}

