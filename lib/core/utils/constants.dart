/// Constantes do aplicativo
class AppConstants {
  // Audio Processing
  static const int audioSampleRate = 44100;
  static const int audioChunkSize = 4096;
  static const Duration audioProcessingInterval = Duration(milliseconds: 100);
  
  // Volume Detection
  static const double defaultVolumeThreshold = 0.3;
  static const double minVolumeThreshold = 0.1;
  static const double maxVolumeThreshold = 0.9;
  
  // Duration Detection
  static const Duration minSoundDuration = Duration(milliseconds: 200);
  static const Duration maxSoundDuration = Duration(seconds: 5);
  static const Duration silenceThreshold = Duration(milliseconds: 500);
  
  // Pitch Detection
  static const double minPitchHz = 80.0;
  static const double maxPitchHz = 400.0;
  
  // Game Settings
  static const int defaultGameDuration = 60; // seconds
  static const double successRateThreshold = 0.8;
  static const double failureRateThreshold = 0.5;
  
  // Adaptive Settings
  static const double adaptiveStep = 0.05;
  static const int minInteractionsForAdaptation = 5;
  
  // Storage
  static const String progressBoxName = 'user_progress';
  static const String settingsBoxName = 'app_settings';
}

