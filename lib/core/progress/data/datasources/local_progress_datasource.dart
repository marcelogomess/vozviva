import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/entities/user_progress.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/constants.dart';

/// Data source local para progresso (Hive)
class LocalProgressDataSource {
  static const String _progressBoxName = AppConstants.progressBoxName;
  static const String _settingsBoxName = AppConstants.settingsBoxName;

  /// Inicializa Hive e registra adapters
  Future<void> init() async {
    await Hive.initFlutter();
    
    // Registrar adapters (serão gerados pelo build_runner)
    // Hive.registerAdapter(UserProgressAdapter());
    // Hive.registerAdapter(GameProgressAdapter());
    // Hive.registerAdapter(SessionStatsAdapter());
    // Hive.registerAdapter(AdaptiveSettingsAdapter());
  }

  /// Abre box de progresso
  Future<Box<UserProgress>> _openProgressBox() async {
    try {
      if (!Hive.isBoxOpen(_progressBoxName)) {
        return await Hive.openBox<UserProgress>(_progressBoxName);
      }
      return Hive.box<UserProgress>(_progressBoxName);
    } catch (e) {
      throw CacheException('Failed to open progress box: $e');
    }
  }

  /// Abre box de configurações
  Future<Box<AdaptiveSettings>> _openSettingsBox() async {
    try {
      if (!Hive.isBoxOpen(_settingsBoxName)) {
        return await Hive.openBox<AdaptiveSettings>(_settingsBoxName);
      }
      return Hive.box<AdaptiveSettings>(_settingsBoxName);
    } catch (e) {
      throw CacheException('Failed to open settings box: $e');
    }
  }

  /// Obtém progresso do usuário
  Future<UserProgress?> getUserProgress(String userId) async {
    try {
      final box = await _openProgressBox();
      return box.get(userId);
    } catch (e) {
      throw CacheException('Failed to get user progress: $e');
    }
  }

  /// Salva progresso do usuário
  Future<void> saveUserProgress(UserProgress progress) async {
    try {
      final box = await _openProgressBox();
      await box.put(progress.userId, progress);
    } catch (e) {
      throw CacheException('Failed to save user progress: $e');
    }
  }

  /// Obtém configurações adaptativas
  Future<AdaptiveSettings?> getAdaptiveSettings(String userId) async {
    try {
      final box = await _openSettingsBox();
      return box.get(userId);
    } catch (e) {
      throw CacheException('Failed to get adaptive settings: $e');
    }
  }

  /// Salva configurações adaptativas
  Future<void> saveAdaptiveSettings(
    String userId,
    AdaptiveSettings settings,
  ) async {
    try {
      final box = await _openSettingsBox();
      await box.put(userId, settings);
    } catch (e) {
      throw CacheException('Failed to save adaptive settings: $e');
    }
  }

  /// Limpa todos os dados (para testes)
  Future<void> clearAll() async {
    try {
      final progressBox = await _openProgressBox();
      final settingsBox = await _openSettingsBox();
      await progressBox.clear();
      await settingsBox.clear();
    } catch (e) {
      throw CacheException('Failed to clear data: $e');
    }
  }
}

