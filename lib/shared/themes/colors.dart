import 'package:flutter/material.dart';

/// Cores do aplicativo (inclusivas e acessíveis)
class AppColors {
  // Cores primárias (tons suaves e amigáveis)
  static const Color primary = Color(0xFF6B9BD2); // Azul suave
  static const Color primaryDark = Color(0xFF4A7BA7);
  static const Color primaryLight = Color(0xFF9BC4E8);

  // Cores secundárias
  static const Color secondary = Color(0xFFF4A261); // Laranja suave
  static const Color secondaryDark = Color(0xFFE76F51);
  static const Color secondaryLight = Color(0xFFF9C784);

  // Cores de feedback
  static const Color success = Color(0xFF2A9D8F); // Verde suave
  static const Color successLight = Color(0xFF6BC4B8);
  static const Color warning = Color(0xFFE9C46A); // Amarelo suave
  static const Color error = Color(0xFFE76F51); // Vermelho suave (não agressivo)

  // Cores neutras
  static const Color background = Color(0xFFF8F9FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFFE9ECEF);
  
  // Cores de texto (alto contraste para acessibilidade)
  static const Color textPrimary = Color(0xFF212529);
  static const Color textSecondary = Color(0xFF6C757D);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Cores para visualização de áudio
  static const Color audioVisualizer = Color(0xFF6B9BD2);
  static const Color audioVisualizerActive = Color(0xFF2A9D8F);
  static const Color audioVisualizerInactive = Color(0xFFDEE2E6);

  // Cores para estados de jogo
  static const Color gameActive = Color(0xFF2A9D8F);
  static const Color gamePaused = Color(0xFF6C757D);
  static const Color gameFinished = Color(0xFFF4A261);
}

