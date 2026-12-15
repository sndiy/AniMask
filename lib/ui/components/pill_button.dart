// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

enum PillButtonVariant { dark, brightAccent, outlined }

/// Tombol kapsul utama (`radius: 999dp`, tinggi 48–52dp) dengan 3 varian:
/// `dark` (#0F172A), `brightAccent` (#2DD4BF), dan `outlined` (#FFFFFF + border).
class PillButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final PillButtonVariant variant;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool isLoading;
  final bool expand;
  final double height;

  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = PillButtonVariant.dark,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.expand = true,
    this.height = 48,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;

    final Color bgColor;
    final Color fgColor;
    final BorderSide side;

    switch (variant) {
      case PillButtonVariant.dark:
        bgColor = enabled ? AppColors.surfaceDark : AppColors.surfaceSubtle;
        fgColor = enabled ? AppColors.textOnDark : AppColors.textMuted;
        side = BorderSide.none;
      case PillButtonVariant.brightAccent:
        bgColor = enabled ? AppColors.primaryBright : AppColors.surfaceSubtle;
        fgColor = enabled ? AppColors.surfaceDark : AppColors.textMuted;
        side = BorderSide.none;
      case PillButtonVariant.outlined:
        bgColor = AppColors.surface;
        fgColor = enabled ? AppColors.textPrimary : AppColors.textMuted;
        side = const BorderSide(color: AppColors.border, width: 1);
    }

    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(fgColor),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ] else if (icon != null) ...[
          Icon(icon, size: 18, color: fgColor),
          const SizedBox(width: AppSpacing.sm),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: fgColor,
            ),
          ),
        ),
        if (trailingIcon != null && !isLoading) ...[
          const SizedBox(width: AppSpacing.sm),
          Icon(trailingIcon, size: 16, color: fgColor),
        ],
      ],
    );

    return SizedBox(
      height: height,
      width: expand ? double.infinity : null,
      child: OutlinedButton(
        onPressed: enabled ? onPressed : null,
        style: OutlinedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: fgColor,
          disabledBackgroundColor: bgColor,
          disabledForegroundColor: fgColor,
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          side: side,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.pillBorderRadius,
          ),
        ),
        child: child,
      ),
    );
  }
}
