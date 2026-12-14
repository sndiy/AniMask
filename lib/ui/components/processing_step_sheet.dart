// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'metric_pill_badge.dart';

/// Kartu checklist proses GrabCut non-blocking yang menampilkan 4 langkah nyata
/// saat Background Isolate bekerja.
class ProcessingStepSheet extends StatelessWidget {
  final int activeStepIndex; // 0..3
  final int maxDimension;
  final int iterations;
  final bool hasBrushStrokes;
  final bool isMockMode;

  const ProcessingStepSheet({
    super.key,
    required this.activeStepIndex,
    required this.maxDimension,
    required this.iterations,
    this.hasBrushStrokes = false,
    this.isMockMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final steps = [
      'Memperkecil citra (${maxDimension}px)',
      hasBrushStrokes
          ? 'Inisialisasi Mask & Kuas'
          : 'Inisialisasi Bounding Box',
      'Iterasi Graph Cut (${iterations}x)',
      'Menyusun mask transparan',
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.sheetBorderRadius,
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  'Memproses GrabCut...',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (isMockMode)
                const MetricPillBadge(
                  label: 'Mode Simulasi (Mock)',
                  tone: MetricBadgeTone.warning,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Menjalankan graph-cut di background tanpa membekukan layar.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _StepRow(
                label: steps[i],
                isDone: i < activeStepIndex,
                isActive: i == activeStepIndex,
              ),
            ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final String label;
  final bool isDone;
  final bool isActive;

  const _StepRow({
    required this.label,
    required this.isDone,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    final textColor =
        isDone || isActive ? AppColors.textPrimary : AppColors.textMuted;

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 13,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              color: textColor,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 140),
          switchInCurve: Curves.easeOut,
          child:
              isDone
                  ? const Icon(
                    Icons.check_circle,
                    key: ValueKey('done'),
                    size: 18,
                    color: AppColors.success,
                  )
                  : isActive
                  ? const SizedBox(
                    key: ValueKey('active'),
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  )
                  : const Icon(
                    Icons.radio_button_unchecked,
                    key: ValueKey('pending'),
                    size: 18,
                    color: AppColors.textMuted,
                  ),
        ),
      ],
    );
  }
}
