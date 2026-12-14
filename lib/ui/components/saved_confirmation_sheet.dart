// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'pill_button.dart';

/// Modal bottom sheet membulat (radius 24dp) konfirmasi *"Tersimpan ke Riwayat"*
/// dengan 2 tombol pil vertikal sesuai `docs/02-DESIGN_SYSTEM.md`.
class SavedConfirmationSheet extends StatelessWidget {
  final VoidCallback onViewHistory;
  final VoidCallback onSegmentAnother;

  const SavedConfirmationSheet({
    super.key,
    required this.onViewHistory,
    required this.onSegmentAnother,
  });

  static Future<T?> show<T>(
    BuildContext context, {
    required VoidCallback onViewHistory,
    required VoidCallback onSegmentAnother,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.sheetTopBorderRadius,
        side: BorderSide(color: AppColors.border, width: 1),
      ),
      builder:
          (_) => SavedConfirmationSheet(
            onViewHistory: onViewHistory,
            onSegmentAnother: onSegmentAnother,
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppBreakpoints.maxSheetWidth,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.xl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: const BoxDecoration(
                    color: AppColors.border,
                    borderRadius: AppRadius.pillBorderRadius,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: AppColors.primarySoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.bookmark_added_rounded,
                    color: AppColors.primaryDark,
                    size: 28,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Tersimpan ke Riwayat',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Lihat koleksi hasilmu atau lanjut segmentasi foto hewan lainnya.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.xl),
                PillButton(
                  label: 'Lihat Riwayat',
                  variant: PillButtonVariant.dark,
                  icon: Icons.bookmark_outline,
                  onPressed: onViewHistory,
                ),
                const SizedBox(height: AppSpacing.md),
                PillButton(
                  label: 'Segmentasi Hewan Lain',
                  variant: PillButtonVariant.outlined,
                  icon: Icons.add_photo_alternate_outlined,
                  onPressed: onSegmentAnother,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
