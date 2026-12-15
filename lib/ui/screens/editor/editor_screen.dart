// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../domain/contracts/grabcut_engine.dart';
import '../../../domain/models/segmentation_models.dart';
import '../../../stubs/mock_grabcut_engine.dart';
import '../../components/components.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../result/result_exit_action.dart';
import '../result/result_screen.dart';
import 'editor_controller.dart';
import 'interactive_segmentation_canvas.dart';

class EditorScreen extends StatefulWidget {
  final Uint8List imageBytes;
  final String title;
  final String sourceLabel;
  final BoundingBoxRect? initialRect;

  const EditorScreen({
    super.key,
    required this.imageBytes,
    required this.title,
    required this.sourceLabel,
    this.initialRect,
  });

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  late final EditorController _controller;

  @override
  void initState() {
    super.initState();
    _controller = EditorController(
      engine: context.read<GrabCutEngine>(),
      originalImageBytes: widget.imageBytes,
      title: widget.title,
      sourceLabel: widget.sourceLabel,
      initialRect: widget.initialRect,
    )..initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _goToResult() async {
    final result = _controller.result;
    if (result == null) return;
    HapticFeedback.selectionClick();
    final action = await Navigator.of(context).push<ResultExitAction>(
      MaterialPageRoute(
        builder:
            (_) => ResultScreen(
              originalImageBytes: widget.imageBytes,
              segmentationResult: result,
              title: widget.title,
              sourceLabel: widget.sourceLabel,
              config: SegmentationConfig(
                maxDimension: _controller.maxDimension,
                iterations: _controller.iterations,
              ),
              strokeCount: _controller.strokeCount,
            ),
      ),
    );

    if (!mounted) return;
    if (action == ResultExitAction.openHistory ||
        action == ResultExitAction.segmentAnother) {
      Navigator.of(context).pop(action);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mockLabel = mockEngineLabel(context.read<GrabCutEngine>());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return LayoutBuilder(
              builder: (context, constraints) {
                final isWide =
                    constraints.maxWidth >= AppBreakpoints.wideWorkspace;
                final canvasArea = _buildCanvasWorkspace(mockLabel);

                return Column(
                  children: [
                    _EditorAppBar(
                      mockLabel: mockLabel,
                      hasResult: _controller.hasSegmentation,
                      showBefore: _controller.showBefore,
                      onBack:
                          () => Navigator.of(
                            context,
                          ).pop(ResultExitAction.stay),
                      onToggleBeforeAfter: _controller.toggleBeforeAfter,
                    ),
                    Expanded(
                      child:
                          isWide
                              ? Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  AppSpacing.pageHorizontal,
                                  0,
                                  AppSpacing.pageHorizontal,
                                  AppSpacing.md,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(child: canvasArea),
                                    const SizedBox(width: AppSpacing.lg),
                                    SizedBox(
                                      width: 340,
                                      child: SingleChildScrollView(
                                        child: _FloatingControlCard(
                                          controller: _controller,
                                          onRun: _controller.runSegmentation,
                                          onNextResult: _goToResult,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                              : Column(
                                children: [
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.pageHorizontal,
                                      ),
                                      child: canvasArea,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxHeight:
                                          constraints.maxHeight * 0.44,
                                    ),
                                    child: SingleChildScrollView(
                                      padding: const EdgeInsets.fromLTRB(
                                        AppSpacing.pageHorizontal,
                                        0,
                                        AppSpacing.pageHorizontal,
                                        AppSpacing.sm,
                                      ),
                                      child: _FloatingControlCard(
                                        controller: _controller,
                                        onRun: _controller.runSegmentation,
                                        onNextResult: _goToResult,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildCanvasWorkspace(String? mockLabel) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.surfaceSubtle,
            borderRadius: AppRadius.cardBorderRadius,
            border: Border.all(
              color: AppColors.border,
              width: 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InteractiveSegmentationCanvas(
            controller: _controller,
          ),
        ),
        if (_controller.hasSegmentation)
          Positioned(
            top: AppSpacing.md,
            left: AppSpacing.md,
            child: MetricPillBadge(
              icon: Icons.timer_outlined,
              label: '${_controller.result!.executionTimeMs} ms',
            ),
          )
        else if (!_controller.hasValidBox && !_controller.isProcessing)
          const Positioned(
            top: AppSpacing.md,
            left: AppSpacing.md,
            right: AppSpacing.md,
            child: Align(
              alignment: Alignment.topCenter,
              child: MetricPillBadge(
                icon: Icons.crop_free,
                label: 'Tarik kotak mengelilingi objek hewan',
                tone: MetricBadgeTone.dark,
              ),
            ),
          ),
        if (_controller.statusMessage != null && !_controller.isProcessing)
          Positioned(
            left: AppSpacing.md,
            right: AppSpacing.md,
            bottom: AppSpacing.md,
            child: _WarningBanner(
              message: _controller.statusMessage!,
              onDismiss: _controller.clearStatus,
            ),
          ),
        if (_controller.isProcessing)
          Positioned(
            left: AppSpacing.md,
            right: AppSpacing.md,
            bottom: AppSpacing.md,
            child: ProcessingStepSheet(
              activeStepIndex: _controller.processingStep,
              maxDimension: _controller.maxDimension,
              iterations: _controller.iterations,
              hasBrushStrokes: _controller.strokeCount > 0,
              mockLabel: mockLabel,
            ),
          ),
      ],
    );
  }
}

class _EditorAppBar extends StatelessWidget {
  final String? mockLabel;
  final bool hasResult;
  final bool showBefore;
  final VoidCallback onBack;
  final VoidCallback onToggleBeforeAfter;

  const _EditorAppBar({
    required this.mockLabel,
    required this.hasResult,
    required this.showBefore,
    required this.onBack,
    required this.onToggleBeforeAfter,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageHorizontal,
        AppSpacing.sm,
        AppSpacing.pageHorizontal,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          CircleIconButton(
            icon: Icons.arrow_back_rounded,
            tooltip: 'Kembali',
            onPressed: onBack,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Editor GrabCut',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (mockLabel != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: MetricPillBadge(
                      label: mockLabel!,
                      tone: MetricBadgeTone.warning,
                    ),
                  ),
              ],
            ),
          ),
          if (hasResult)
            InkWell(
              onTap: onToggleBeforeAfter,
              borderRadius: AppRadius.pillBorderRadius,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color:
                      showBefore ? AppColors.surfaceDark : AppColors.primarySoft,
                  borderRadius: AppRadius.pillBorderRadius,
                  border: Border.all(
                    color: showBefore ? AppColors.surfaceDark : AppColors.primary,
                    width: 1,
                  ),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 140),
                  switchInCurve: Curves.easeOut,
                  child: Row(
                    key: ValueKey(showBefore),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        showBefore
                            ? Icons.visibility_outlined
                            : Icons.compare_rounded,
                        size: 16,
                        color:
                            showBefore
                                ? AppColors.textOnDark
                                : AppColors.primaryDark,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        showBefore ? 'Asli (Before)' : 'Hasil (After)',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color:
                              showBefore
                                  ? AppColors.textOnDark
                                  : AppColors.primaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FloatingControlCard extends StatelessWidget {
  final EditorController controller;
  final VoidCallback onRun;
  final VoidCallback onNextResult;

  const _FloatingControlCard({
    required this.controller,
    required this.onRun,
    required this.onNextResult,
  });

  @override
  Widget build(BuildContext context) {
    final isBrushMode = controller.toolMode != EditorToolMode.boundingBox;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.toolbarBorderRadius,
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Baris 1: Mode alat (Kotak / + Hewan / - Latar)
          Row(
            children: [
              Expanded(
                child: _ToolModeChip(
                  label: 'Kotak',
                  icon: Icons.crop_free,
                  selected: controller.toolMode == EditorToolMode.boundingBox,
                  activeColor: AppColors.primary,
                  onTap:
                      () => controller.setToolMode(EditorToolMode.boundingBox),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _ToolModeChip(
                  label: '+ Hewan',
                  icon: Icons.brush_outlined,
                  selected:
                      controller.toolMode == EditorToolMode.brushForeground,
                  activeColor: AppColors.success,
                  onTap:
                      () => controller.setToolMode(
                        EditorToolMode.brushForeground,
                      ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _ToolModeChip(
                  label: '- Latar',
                  icon: Icons.cleaning_services_outlined,
                  selected:
                      controller.toolMode == EditorToolMode.brushBackground,
                  activeColor: AppColors.error,
                  onTap:
                      () => controller.setToolMode(
                        EditorToolMode.brushBackground,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),

          // Baris 2: Ukuran kuas (S/M/L) + Undo & Reset
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Kuas:',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    for (final preset in BrushSizePreset.values) ...[
                      _SmallOptionChip(
                        label: preset.label,
                        selected: controller.brushSize == preset,
                        enabled: isBrushMode,
                        onTap: () => controller.setBrushSize(preset),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                    ],
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _SmallActionButton(
                      icon: Icons.undo_rounded,
                      label: 'Undo',
                      enabled: controller.canUndo && !controller.isProcessing,
                      onTap: controller.undo,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    _SmallActionButton(
                      icon: Icons.refresh_rounded,
                      label: 'Reset',
                      enabled: !controller.isProcessing,
                      onTap: controller.resetAll,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),

          // Baris 3: Parameter Iterasi [1/3/5] & Resolusi [512/640]
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Iter:',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    for (final iter in const [1, 3, 5]) ...[
                      _SmallOptionChip(
                        label: '$iter',
                        selected: controller.iterations == iter,
                        onTap: () => controller.setIterations(iter),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                    ],
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Res:',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    for (final res in const [512, 640]) ...[
                      _SmallOptionChip(
                        label: '$res',
                        selected: controller.maxDimension == res,
                        onTap: () => controller.setMaxDimension(res),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Baris 4: Tombol aksi utama
          Row(
            children: [
              Expanded(
                child: PillButton(
                  label:
                      controller.hasSegmentation
                          ? 'Proses Ulang'
                          : 'Proses GrabCut',
                  variant:
                      controller.hasSegmentation
                          ? PillButtonVariant.outlined
                          : PillButtonVariant.dark,
                  icon: Icons.auto_fix_high_outlined,
                  isLoading: controller.isProcessing,
                  height: 46,
                  onPressed: controller.isProcessing ? null : onRun,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: PillButton(
                  label: 'Lanjut Hasil',
                  variant: PillButtonVariant.dark,
                  trailingIcon: Icons.arrow_forward_rounded,
                  height: 46,
                  onPressed:
                      controller.hasSegmentation && !controller.isProcessing
                          ? onNextResult
                          : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ToolModeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  const _ToolModeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.chipBorderRadius,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: selected ? activeColor : AppColors.surfaceSubtle,
          borderRadius: AppRadius.chipBorderRadius,
          border: Border.all(
            color: selected ? activeColor : AppColors.border,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 15,
              color: selected ? AppColors.surface : AppColors.textSecondary,
            ),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: selected ? AppColors.surface : AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmallOptionChip extends StatelessWidget {
  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  const _SmallOptionChip({
    required this.label,
    required this.selected,
    this.enabled = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg =
        selected
            ? (enabled ? AppColors.primarySoft : AppColors.surfaceSubtle)
            : AppColors.surfaceSubtle;
    final fg =
        enabled
            ? (selected ? AppColors.primaryDark : AppColors.textSecondary)
            : AppColors.textMuted;
    final borderColor =
        selected && enabled ? AppColors.primary : AppColors.border;

    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: AppRadius.chipBorderRadius,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: AppRadius.chipBorderRadius,
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: fg,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}

class _SmallActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  const _SmallActionButton({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = enabled ? AppColors.textPrimary : AppColors.textMuted;
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: AppRadius.chipBorderRadius,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.chipBorderRadius,
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 3),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WarningBanner extends StatelessWidget {
  final String message;
  final VoidCallback onDismiss;

  const _WarningBanner({
    required this.message,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.warningSoft,
        borderRadius: AppRadius.cardBorderRadius,
        border: Border.all(color: AppColors.warning, width: 1),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 18,
            color: AppColors.warning,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textPrimary,
                fontSize: 12,
              ),
            ),
          ),
          IconButton(
            onPressed: onDismiss,
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            icon: const Icon(
              Icons.close,
              size: 16,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
