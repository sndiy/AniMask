// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

enum MetricBadgeTone { primary, dark, warning, neutral }

/// Badge pil status/waktu/skor (radius 999dp), default latar `#CCFBF1` teks `#0F766E`.
class MetricPillBadge extends StatelessWidget {
  final String label;
  final IconData? icon;
  final MetricBadgeTone tone;

  const MetricPillBadge({
    super.key,
    required this.label,
    this.icon,
    this.tone = MetricBadgeTone.primary,
  });

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    final Color? borderColor;

    switch (tone) {
      case MetricBadgeTone.primary:
        bg = AppColors.primarySoft;
        fg = AppColors.primaryDark;
        borderColor = null;
      case MetricBadgeTone.dark:
        bg = AppColors.surfaceDark;
        fg = AppColors.primaryBright;
        borderColor = null;
      case MetricBadgeTone.warning:
        bg = AppColors.warningSoft;
        fg = AppColors.warning;
        borderColor = AppColors.warning;
      case MetricBadgeTone.neutral:
        bg = AppColors.surfaceSubtle;
        fg = AppColors.textSecondary;
        borderColor = AppColors.border;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.pillBorderRadius,
        border:
            borderColor != null
                ? Border.all(color: borderColor, width: 1)
                : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: AppSpacing.xs),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: fg,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
