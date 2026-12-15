// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Tombol bulat 40dp solid `#FFFFFF` + border 1px untuk aksi di atas kanvas/foto
/// tanpa menggunakan `BackdropFilter` atau shadow berat.
class CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final Color? iconColor;
  final Color? backgroundColor;
  final double size;

  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.iconColor,
    this.backgroundColor,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBg = backgroundColor ?? AppColors.surface;
    final effectiveIconColor =
        onPressed == null
            ? AppColors.textMuted
            : (iconColor ?? AppColors.textPrimary);

    final button = Material(
      color: effectiveBg,
      shape: const CircleBorder(
        side: BorderSide(color: AppColors.border, width: 1),
      ),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, size: 20, color: effectiveIconColor),
        ),
      ),
    );

    if (tooltip != null && tooltip!.isNotEmpty) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}
