import 'dart:typed_data';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../domain/contracts/grabcut_engine.dart';
import '../../../domain/contracts/history_repository.dart';
import '../../../domain/models/segmentation_models.dart';
import '../../../stubs/mock_grabcut_engine.dart';
import '../../../stubs/mock_history_repository.dart';
import '../../components/components.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import 'result_controller.dart';
import 'result_exit_action.dart';

class ResultScreen extends StatefulWidget {
  final Uint8List originalImageBytes;
  final SegmentationResult segmentationResult;
  final String title;
  final String sourceLabel;
  final SegmentationConfig config;
  final int strokeCount;

  const ResultScreen({
    super.key,
    required this.originalImageBytes,
    required this.segmentationResult,
    required this.title,
    required this.sourceLabel,
    required this.config,
    required this.strokeCount,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late final ResultController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ResultController(
      engine: context.read<GrabCutEngine>(),
      historyRepository: context.read<HistoryRepository>(),
      historyChangeNotifier: context.read<HistoryChangeNotifier>(),
      originalImageBytes: widget.originalImageBytes,
      segmentationResult: widget.segmentationResult,
      title: widget.title,
      sourceLabel: widget.sourceLabel,
      config: widget.config,
      strokeCount: widget.strokeCount,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleSaveToHistory() async {
    final ok = await _controller.saveToHistory();
    if (!mounted) return;
    if (!ok) {
      final msg = _controller.statusMessage;
      if (msg != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg)),
        );
        _controller.clearStatus();
      }
      return;
    }

    final action = await SavedConfirmationSheet.show<ResultExitAction>(
      context,
      onViewHistory: () {
        Navigator.of(context).pop(ResultExitAction.openHistory);
      },
      onSegmentAnother: () {
        Navigator.of(context).pop(ResultExitAction.segmentAnother);
      },
    );

    if (!mounted) return;
    if (action == ResultExitAction.openHistory ||
        action == ResultExitAction.segmentAnother) {
      Navigator.of(context).pop(action);
    }
  }

  Future<void> _handleSaveToGallery() async {
    await _controller.saveToGallery();
    if (!mounted) return;
    final msg = _controller.statusMessage;
    if (msg != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
      _controller.clearStatus();
    }
  }

  Future<void> _handleShare() async {
    await _controller.shareResult();
    if (!mounted) return;
    final msg = _controller.statusMessage;
    if (msg != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
      _controller.clearStatus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMock = context.read<GrabCutEngine>() is MockGrabCutEngine;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Column(
            children: [
              // Pratinjau Full-Bleed di atas Checkerboard + Tombol Bulat Solid
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const CheckerboardBackground(),
                    Positioned.fill(
                      child: SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg,
                            56,
                            AppSpacing.lg,
                            AppSpacing.lg,
                          ),
                          child: Center(
                            child: Image.memory(
                              _controller.displayBytes,
                              fit: BoxFit.contain,
                              gaplessPlayback: true,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (_controller.isComposing)
                      const Center(
                        child: SizedBox(
                          width: 32,
                          height: 32,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.pageHorizontal,
                            vertical: AppSpacing.sm,
                          ),
                          child: Row(
                            children: [
                              CircleIconButton(
                                icon: Icons.arrow_back_rounded,
                                tooltip: 'Kembali',
                                onPressed:
                                    () => Navigator.of(
                                      context,
                                    ).pop(ResultExitAction.stay),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              if (isMock)
                                const MetricPillBadge(
                                  label: 'Mode Simulasi (Mock)',
                                  tone: MetricBadgeTone.warning,
                                ),
                              const Spacer(),
                              CircleIconButton(
                                icon:
                                    _controller.savedToHistory
                                        ? Icons.bookmark_added_rounded
                                        : Icons.bookmark_outline_rounded,
                                iconColor:
                                    _controller.savedToHistory
                                        ? AppColors.primary
                                        : AppColors.textPrimary,
                                tooltip: 'Simpan ke Riwayat',
                                onPressed:
                                    _controller.isBusyAny
                                        ? null
                                        : _handleSaveToHistory,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Lembar Putih Membulat dari Bawah (24dp, border 1px)
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppRadius.sheetTopBorderRadius,
                  border: Border(
                    top: BorderSide(color: AppColors.border, width: 1),
                    left: BorderSide(color: AppColors.border, width: 1),
                    right: BorderSide(color: AppColors.border, width: 1),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pageHorizontal,
                      AppSpacing.md,
                      AppSpacing.pageHorizontal,
                      AppSpacing.lg,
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
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Hasil Segmentasi',
                                    style:
                                        Theme.of(context).textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _controller.modeSummaryLabel,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                            MetricPillBadge(
                              icon: Icons.timer_outlined,
                              label:
                                  '${widget.segmentationResult.executionTimeMs} ms',
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),

                        // 4 Mini Metric Cards sejajar
                        Row(
                          children: [
                            Expanded(
                              child: MiniMetricCard(
                                value:
                                    '${widget.segmentationResult.executionTimeMs}ms',
                                label: 'Waktu',
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: MiniMetricCard(
                                value: '${widget.config.iterations}x',
                                label: 'Iterasi',
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: MiniMetricCard(
                                value: '${widget.config.maxDimension}px',
                                label: 'Resolusi',
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: MiniMetricCard(
                                value: ResultController.backgroundModeShortLabel(
                                  _controller.selectedMode,
                                ),
                                label: 'Latar',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),

                        Text(
                          'Latar Belakang',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            for (final mode in BackgroundMode.values)
                              _BackgroundOptionChip(
                                label: ResultController.backgroundModeLabel(
                                  mode,
                                ),
                                mode: mode,
                                selected: _controller.selectedMode == mode,
                                onTap:
                                    _controller.isComposing
                                        ? null
                                        : () => _controller
                                            .selectBackgroundMode(mode),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // 2 Tombol Pil Aksi Utama
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: PillButton(
                                label: 'Simpan ke Galeri',
                                variant: PillButtonVariant.dark,
                                icon: Icons.download_rounded,
                                isLoading: _controller.isSavingGallery,
                                onPressed:
                                    _controller.isBusyAny
                                        ? null
                                        : _handleSaveToGallery,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              flex: 2,
                              child: PillButton(
                                label: 'Bagikan',
                                variant: PillButtonVariant.outlined,
                                icon: Icons.share_outlined,
                                isLoading: _controller.isSharing,
                                onPressed:
                                    _controller.isBusyAny ? null : _handleShare,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BackgroundOptionChip extends StatelessWidget {
  final String label;
  final BackgroundMode mode;
  final bool selected;
  final VoidCallback? onTap;

  const _BackgroundOptionChip({
    required this.label,
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.chipBorderRadius,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySoft : AppColors.surfaceSubtle,
          borderRadius: AppRadius.chipBorderRadius,
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ModeColorSwatch(mode: mode),
            const SizedBox(width: AppSpacing.xs),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: selected ? AppColors.primaryDark : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeColorSwatch extends StatelessWidget {
  final BackgroundMode mode;

  const _ModeColorSwatch({required this.mode});

  @override
  Widget build(BuildContext context) {
    switch (mode) {
      case BackgroundMode.transparent:
        return ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: const SizedBox(
            width: 14,
            height: 14,
            child: CheckerboardBackground(cellSize: 4),
          ),
        );
      case BackgroundMode.solidWhite:
        return Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: AppColors.border, width: 1),
          ),
        );
      case BackgroundMode.solidBlack:
        return Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: AppColors.canvasSolidBlack,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      case BackgroundMode.solidTeal:
        return Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: AppColors.primary, width: 1),
          ),
        );
      case BackgroundMode.lightBlur:
        return const Icon(
          Icons.blur_on_rounded,
          size: 15,
          color: AppColors.primaryDark,
        );
    }
  }
}
