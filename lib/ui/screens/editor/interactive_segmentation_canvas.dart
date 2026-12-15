import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../domain/models/segmentation_models.dart';
import '../../theme/app_colors.dart';
import 'canvas_coordinate_mapper.dart';
import 'editor_controller.dart';

/// Kanvas segmentasi interaktif anti-lag:
/// - Layer foto dasar dibungkus `RepaintBoundary`
/// - Layer overlay hasil GrabCut dibungkus `RepaintBoundary` + `AnimatedSwitcher`
/// - Layer Bounding Box (corner brackets) & kuas berada di `CustomPainter`
///   terpisah yang mendengarkan `ValueNotifier<CanvasOverlayState>`
/// - Tidak ada `setState` saat `onPanUpdate`.
class InteractiveSegmentationCanvas extends StatelessWidget {
  final EditorController controller;

  const InteractiveSegmentationCanvas({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final canvasSize = Size(constraints.maxWidth, constraints.maxHeight);
        final imageSize = controller.imageSize ?? canvasSize;
        final mapper = CanvasCoordinateMapper(
          imageSize: imageSize,
          canvasSize: canvasSize,
        );
        final displayRect = mapper.imageDisplayRect;

        return MouseRegion(
          cursor:
              controller.isProcessing
                  ? SystemMouseCursors.wait
                  : SystemMouseCursors.precise,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanStart: (details) {
              controller.handlePanStart(details.localPosition, mapper);
            },
            onPanUpdate: (details) {
              controller.handlePanUpdate(details.localPosition, mapper);
            },
            onPanEnd: (_) {
              controller.handlePanEnd(mapper);
            },
            child: Stack(
            fit: StackFit.expand,
            children: [
              // Layer 1: Foto asli statis terisolasi
              RepaintBoundary(
                child: Image.memory(
                  controller.originalImageBytes,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                ),
              ),

              // Layer 2: Pratinjau hasil segmentasi (dim latar + foreground PNG)
              if (displayRect.width > 0 && displayRect.height > 0)
                Positioned.fromRect(
                  rect: displayRect,
                  child: RepaintBoundary(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 140),
                      switchInCurve: Curves.easeOut,
                      child:
                          controller.result != null && !controller.showBefore
                              ? Stack(
                                key: ValueKey(
                                  controller.result!.rgbaForegroundPngBytes
                                      .hashCode,
                                ),
                                fit: StackFit.expand,
                                children: [
                                  const ColoredBox(
                                    color: AppColors.canvasDimOverlay,
                                  ),
                                  Image.memory(
                                    controller.result!.rgbaForegroundPngBytes,
                                    fit: BoxFit.fill,
                                    gaplessPlayback: true,
                                  ),
                                ],
                              )
                              : const SizedBox.shrink(key: ValueKey('before')),
                    ),
                  ),
                ),

              // Layer 3: Overlay Bounding Box + Coretan Kuas via ValueNotifier
              RepaintBoundary(
                child: CustomPaint(
                  painter: SegmentationOverlayPainter(
                    overlayNotifier: controller.overlayNotifier,
                    mapper: mapper,
                  ),
                  size: canvasSize,
                ),
              ),
            ],
          ),
        ),
        );
      },
    );
  }
}

class SegmentationOverlayPainter extends CustomPainter {
  final ValueNotifier<CanvasOverlayState> overlayNotifier;
  final CanvasCoordinateMapper mapper;

  SegmentationOverlayPainter({
    required this.overlayNotifier,
    required this.mapper,
  }) : super(repaint: overlayNotifier);

  @override
  void paint(Canvas canvas, Size size) {
    final state = overlayNotifier.value;

    // 1. Gambar semua coretan kuas + coretan aktif
    for (final stroke in state.strokes) {
      _drawBrushStroke(canvas, stroke);
    }
    if (state.activeStroke != null) {
      _drawBrushStroke(canvas, state.activeStroke!);
    }

    // 2. Gambar Bounding Box dengan corner brackets tebal (#0D9488)
    final box = state.visibleBox;
    if (box != null) {
      final rect = mapper.normalizedRectToScreen(box);
      if (rect.width >= 2 && rect.height >= 2) {
        _drawBoundingBoxWithCorners(
          canvas,
          rect,
          isDraft: state.draftBox != null,
        );
      }
    }
  }

  void _drawBrushStroke(Canvas canvas, BrushStroke stroke) {
    if (stroke.points.isEmpty) return;

    final color =
        stroke.type == BrushType.foreground
            ? AppColors.brushForeground
            : AppColors.brushBackground;
    final radiusPx = math.max(
      4.0,
      mapper.brushRadiusToScreenPx(stroke.strokeRadiusNormalized),
    );

    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = radiusPx * 2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;

    if (stroke.points.length == 1) {
      final center = mapper.normalizedToScreen(stroke.points.first);
      canvas.drawCircle(
        center,
        radiusPx,
        Paint()
          ..color = color
          ..style = PaintingStyle.fill,
      );
      return;
    }

    final path = Path();
    final first = mapper.normalizedToScreen(stroke.points.first);
    path.moveTo(first.dx, first.dy);
    for (var i = 1; i < stroke.points.length; i++) {
      final pt = mapper.normalizedToScreen(stroke.points[i]);
      path.lineTo(pt.dx, pt.dy);
    }
    canvas.drawPath(path, paint);
  }

  void _drawBoundingBoxWithCorners(
    Canvas canvas,
    Rect rect, {
    required bool isDraft,
  }) {
    final borderPaint =
        Paint()
          ..color = AppColors.canvasBoundingBox
          ..style = PaintingStyle.stroke
          ..strokeWidth = isDraft ? 2.0 : 2.5;
    canvas.drawRect(rect, borderPaint);

    // Corner brackets tebal di 4 sudut
    final cornerLen = math.min(
      20.0,
      math.min(rect.width, rect.height) * 0.35,
    );
    final cornerPaint =
        Paint()
          ..color = AppColors.canvasBoundingBox
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.5
          ..strokeCap = StrokeCap.square;

    // Kiri atas
    canvas.drawLine(
      rect.topLeft,
      rect.topLeft + Offset(cornerLen, 0),
      cornerPaint,
    );
    canvas.drawLine(
      rect.topLeft,
      rect.topLeft + Offset(0, cornerLen),
      cornerPaint,
    );

    // Kanan atas
    canvas.drawLine(
      rect.topRight,
      rect.topRight + Offset(-cornerLen, 0),
      cornerPaint,
    );
    canvas.drawLine(
      rect.topRight,
      rect.topRight + Offset(0, cornerLen),
      cornerPaint,
    );

    // Kiri bawah
    canvas.drawLine(
      rect.bottomLeft,
      rect.bottomLeft + Offset(cornerLen, 0),
      cornerPaint,
    );
    canvas.drawLine(
      rect.bottomLeft,
      rect.bottomLeft + Offset(0, -cornerLen),
      cornerPaint,
    );

    // Kanan bawah
    canvas.drawLine(
      rect.bottomRight,
      rect.bottomRight + Offset(-cornerLen, 0),
      cornerPaint,
    );
    canvas.drawLine(
      rect.bottomRight,
      rect.bottomRight + Offset(0, -cornerLen),
      cornerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant SegmentationOverlayPainter oldDelegate) {
    return oldDelegate.mapper.imageDisplayRect != mapper.imageDisplayRect ||
        oldDelegate.overlayNotifier != overlayNotifier;
  }
}
