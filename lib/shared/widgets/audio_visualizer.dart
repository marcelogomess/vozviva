import 'package:flutter/material.dart';
import '../themes/colors.dart';

/// Widget para visualização de áudio (volume)
class AudioVisualizer extends StatelessWidget {
  final double volume; // 0.0 a 1.0
  final double? pitch; // Hz (opcional)
  final bool isActive;
  final double width;
  final double height;

  const AudioVisualizer({
    super.key,
    required this.volume,
    this.pitch,
    this.isActive = true,
    this.width = 200,
    this.height = 200,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.audioVisualizerInactive,
      ),
      child: CustomPaint(
        painter: AudioVisualizerPainter(
          volume: volume,
          isActive: isActive,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isActive ? Icons.mic : Icons.mic_off,
                size: 48,
                color: isActive
                    ? AppColors.audioVisualizerActive
                    : AppColors.textSecondary,
              ),
              const SizedBox(height: 8),
              Text(
                '${(volume * 100).toInt()}%',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: isActive
                      ? AppColors.audioVisualizerActive
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Painter para desenhar visualização de áudio
class AudioVisualizerPainter extends CustomPainter {
  final double volume;
  final bool isActive;

  AudioVisualizerPainter({
    required this.volume,
    required this.isActive,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (!isActive) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) * volume;

    final paint = Paint()
      ..color = AppColors.audioVisualizerActive.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, radius, paint);

    // Anel externo
    final ringPaint = Paint()
      ..color = AppColors.audioVisualizerActive
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawCircle(center, radius, ringPaint);
  }

  @override
  bool shouldRepaint(AudioVisualizerPainter oldDelegate) {
    return oldDelegate.volume != volume || oldDelegate.isActive != isActive;
  }
}

