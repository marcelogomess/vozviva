/// Exceções da camada de dados
class ServerException implements Exception {
  final String message;
  ServerException(this.message);
}

class CacheException implements Exception {
  final String message;
  CacheException(this.message);
}

class PermissionException implements Exception {
  final String message;
  PermissionException(this.message);
}

class AudioException implements Exception {
  final String message;
  AudioException(this.message);
}

