// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../domain/contracts/grabcut_engine.dart';
import '../../../domain/contracts/history_repository.dart';
import '../../../domain/models/history_item.dart';
import '../../../stubs/mock_grabcut_engine.dart';
import '../../../stubs/mock_history_repository.dart';
import '../../../stubs/platform/platform_file_image.dart';
import '../../components/components.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../editor/editor_screen.dart';
import '../result/result_exit_action.dart';
import 'home_controller.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onOpenEvaluationTab;
  final VoidCallback onOpenHistoryTab;

  const HomeScreen({
    super.key,
    required this.onOpenEvaluationTab,
    required this.onOpenHistoryTab,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeController _controller;

  @override
  void initState() {
    super.initState();
    _controller = HomeController(
      historyRepository: context.read<HistoryRepository>(),
      historyChangeNotifier: context.read<HistoryChangeNotifier>(),
    )..loadRecentHistory();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _showQuickPickerSheet() async {
    HapticFeedback.selectionClick();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.sheetTopBorderRadius,
        side: BorderSide(color: AppColors.border, width: 1),
      ),
      builder: (sheetContext) {
        final hasCamera = _controller.isCameraSupported;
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
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.xl,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: const BoxDecoration(
                          color: AppColors.border,
                          borderRadius: AppRadius.pillBorderRadius,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Pilih Sumber Foto Hewan',
                      style: Theme.of(sheetContext).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Foto akan diperkecil otomatis agar proses GrabCut ringan dan cepat.',
                      style: Theme.of(sheetContext).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _PickerOptionTile(
                      icon: Icons.photo_camera_outlined,
                      title: 'Ambil dari Kamera',
                      subtitle:
                          hasCamera
                              ? 'Potret langsung objek hewan di sekitar Anda'
                              : 'Kamera tidak tersedia di Desktop/Browser — pilih berkas foto',
                      onTap:
                          () => Navigator.of(
                            sheetContext,
                          ).pop(ImageSource.camera),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _PickerOptionTile(
                      icon: Icons.photo_library_outlined,
                      title:
                          hasCamera ? 'Pilih dari Galeri' : 'Pilih dari Berkas',
                      subtitle:
                          hasCamera
                              ? 'Gunakan foto hewan yang sudah tersimpan di HP'
                              : 'Pilih foto hewan dari penyimpanan komputer/perangkat',
                      onTap:
                          () => Navigator.of(
                            sheetContext,
                          ).pop(ImageSource.gallery),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    if (!mounted || source == null) return;
    await _pickAndOpenEditor(source);
  }

  Future<void> _pickAndOpenEditor(ImageSource source) async {
    final input = await _controller.pickImage(source);
    if (!mounted) return;
    if (input == null) {
      final err = _controller.errorMessage;
      if (err != null) {
        _showMessage(err);
        _controller.clearError();
      }
      return;
    }
    await _openEditor(input);
  }

  Future<void> _openQuickSample() async {
    HapticFeedback.selectionClick();
    final input = await _controller.loadQuickSample();
    if (!mounted) return;
    if (input == null) {
      final err = _controller.errorMessage;
      if (err != null) {
        _showMessage(err);
        _controller.clearError();
      }
      return;
    }
    await _openEditor(input);
  }

  Future<void> _openEditor(PickedEditorInput input) async {
    final action = await Navigator.of(context).push<ResultExitAction>(
      MaterialPageRoute(
        builder:
            (_) => EditorScreen(
              imageBytes: input.imageBytes,
              title: input.title,
              sourceLabel: input.sourceLabel,
              initialRect: input.initialRect,
            ),
      ),
    );
    if (!mounted) return;
    await _controller.loadRecentHistory();
    if (!mounted) return;
    if (action == ResultExitAction.openHistory) {
      widget.onOpenHistoryTab();
    } else if (action == ResultExitAction.segmentAnother) {
      await _showQuickPickerSheet();
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mockLabel = mockEngineLabel(context.read<GrabCutEngine>());

    return SafeArea(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return LayoutBuilder(
            builder: (context, constraints) {
              return ListView(
                padding: AppSpacing.pagePadding,
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppBreakpoints.maxContentWidth,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _HomeHeader(mockLabel: mockLabel),
                          const SizedBox(height: AppSpacing.lg),
                          _DarkHeroCard(
                            isBusy: _controller.isBusyPicker,
                            onStartPressed: _showQuickPickerSheet,
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          _RecentSegmentationSection(
                            latestItem: _controller.latestItem,
                            isLoading: _controller.isLoadingHistory,
                            onSeeAll: widget.onOpenHistoryTab,
                            onStartFirst: _showQuickPickerSheet,
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Text(
                            'Jelajahi Fitur',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _ExploreFeatureCard(
                                  icon: Icons.analytics_outlined,
                                  title: 'Lab Evaluasi Dataset',
                                  subtitle:
                                      'Uji 25 foto Oxford-IIIT Pet & ekspor laporan CSV.',
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    widget.onOpenEvaluationTab();
                                  },
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: _ExploreFeatureCard(
                                  icon: Icons.pets_outlined,
                                  title: 'Coba Sampel Cepat',
                                  subtitle:
                                      'Langsung tes 1 foto hewan di editor GrabCut.',
                                  onTap:
                                      _controller.isBusyPicker
                                          ? null
                                          : _openQuickSample,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  final String? mockLabel;

  const _HomeHeader({required this.mockLabel});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halo, AniMask',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 2),
              Text(
                'Segmentasi Citra Hewan On-Device',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const MetricPillBadge(label: 'GrabCut'),
            if (mockLabel != null) ...[
              const SizedBox(height: AppSpacing.xs),
              MetricPillBadge(
                label: mockLabel!,
                tone: MetricBadgeTone.warning,
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _DarkHeroCard extends StatelessWidget {
  final bool isBusy;
  final VoidCallback onStartPressed;

  const _DarkHeroCard({
    required this.isBusy,
    required this.onStartPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.sheetBorderRadius,
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.surfaceDark,
          borderRadius: AppRadius.sheetBorderRadius,
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(painter: _AnimalSilhouettePainter()),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: 4,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.surfaceDarkAccent,
                      borderRadius: AppRadius.pillBorderRadius,
                    ),
                    child: Text(
                      'Rect + Refine Brush',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.primaryBright,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Pisahkan objek hewan dalam hitungan detik',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.textOnDark,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Pilih foto, tarik kotak seleksi, & rapikan detail bulu dengan kuas.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textOnDarkMuted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  PillButton(
                    label: 'Mulai Segmentasi',
                    variant: PillButtonVariant.brightAccent,
                    icon: Icons.add_photo_alternate_outlined,
                    isLoading: isBusy,
                    onPressed: onStartPressed,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Siluet vektor ringan kepala kucing + jejak kaki di Hero Card gelap.
class _AnimalSilhouettePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = AppColors.surfaceDarkAccent
          ..style = PaintingStyle.fill;

    // Siluet kepala kucing di kanan atas
    final cx = size.width * 0.84;
    final cy = size.height * 0.34;
    canvas.drawCircle(Offset(cx, cy), 34, paint);

    final leftEar =
        Path()
          ..moveTo(cx - 30, cy - 12)
          ..lineTo(cx - 28, cy - 48)
          ..lineTo(cx - 4, cy - 28)
          ..close();
    final rightEar =
        Path()
          ..moveTo(cx + 30, cy - 12)
          ..lineTo(cx + 28, cy - 48)
          ..lineTo(cx + 4, cy - 28)
          ..close();
    canvas.drawPath(leftEar, paint);
    canvas.drawPath(rightEar, paint);

    // Jejak kaki kecil dekoratif
    final px = size.width * 0.72;
    final py = size.height * 0.62;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(px, py), width: 22, height: 18),
      paint,
    );
    canvas.drawCircle(Offset(px - 14, py - 14), 5, paint);
    canvas.drawCircle(Offset(px - 4, py - 19), 5, paint);
    canvas.drawCircle(Offset(px + 6, py - 19), 5, paint);
    canvas.drawCircle(Offset(px + 15, py - 13), 5, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RecentSegmentationSection extends StatelessWidget {
  final HistoryItem? latestItem;
  final bool isLoading;
  final VoidCallback onSeeAll;
  final VoidCallback onStartFirst;

  const _RecentSegmentationSection({
    required this.latestItem,
    required this.isLoading,
    required this.onSeeAll,
    required this.onStartFirst,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Segmentasi Terakhir',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            TextButton(
              onPressed: onSeeAll,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primaryDark,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Lihat Semua'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (isLoading)
          Container(
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.cardBorderRadius,
              border: Border.all(color: AppColors.border, width: 1),
            ),
            child: const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
            ),
          )
        else if (latestItem == null)
          InkWell(
            onTap: onStartFirst,
            borderRadius: AppRadius.cardBorderRadius,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.cardBorderRadius,
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: AppRadius.chipBorderRadius,
                    ),
                    child: const Icon(
                      Icons.pets,
                      color: AppColors.primaryDark,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Belum ada hasil tersimpan',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Ketuk untuk memilih foto hewan pertamamu.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
          )
        else
          _RecentHistoryCard(item: latestItem!, onTap: onSeeAll),
      ],
    );
  }
}

class _RecentHistoryCard extends StatelessWidget {
  final HistoryItem item;
  final VoidCallback onTap;

  const _RecentHistoryCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.cardBorderRadius,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.cardBorderRadius,
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: AppRadius.chipBorderRadius,
              child: SizedBox(
                width: 64,
                height: 64,
                child: buildPlatformImage(
                  path: item.thumbnailImagePath,
                  fit: BoxFit.cover,
                  cacheWidth: 256,
                  fallback: Container(
                    color: AppColors.surfaceSubtle,
                    child: const Icon(
                      Icons.pets,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${item.maxDimension}px • Iterasi ${item.iterations}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            MetricPillBadge(label: '${item.executionTimeMs} ms'),
          ],
        ),
      ),
    );
  }
}

class _ExploreFeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _ExploreFeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.cardBorderRadius,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.cardBorderRadius,
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: AppRadius.chipBorderRadius,
              ),
              child: Icon(icon, size: 20, color: AppColors.primaryDark),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              subtitle,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const Align(
              alignment: Alignment.centerRight,
              child: Icon(
                Icons.arrow_forward_rounded,
                size: 18,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickerOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _PickerOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.cardBorderRadius,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: AppRadius.cardBorderRadius,
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: AppRadius.chipBorderRadius,
              ),
              child: Icon(icon, color: AppColors.primaryDark, size: 22),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
