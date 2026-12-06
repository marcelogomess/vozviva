import 'package:flutter/material.dart';
import '../themes/colors.dart';

/// Botão de jogo (grande e acessível)
class GameButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? textColor;
  final double? width;
  final double? height;
  final bool isLarge;

  const GameButton({
    super.key,
    required this.text,
    this.onPressed,
    this.icon,
    this.backgroundColor,
    this.textColor,
    this.width,
    this.height,
    this.isLarge = true,
  });

  @override
  Widget build(BuildContext context) {
    final size = isLarge
        ? Size(width ?? 200, height ?? 80)
        : Size(width ?? 150, height ?? 60);

    // Tamanho MÍNIMO (não fixo): o botão cresce com fonte ampliada do
    // sistema em vez de cortar o texto (antes: overflow com textos largos).
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: size.width,
        minHeight: size.height,
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? AppColors.primary,
          foregroundColor: textColor ?? AppColors.textOnPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 4,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: isLarge ? 32 : 24),
              const SizedBox(width: 12),
            ],
            Text(
              text,
              style: TextStyle(
                fontSize: isLarge ? 20 : 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
