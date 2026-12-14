import 'dart:typed_data';

enum BrushType { foreground, background }

enum BackgroundMode { transparent, solidWhite, solidBlack, solidTeal, lightBlur }

/// Koordinat ternormalisasi (0.0 .. 1.0) relatif terhadap dimensi gambar.
class BoundingBoxRect {
  final double left;
  final double top;
  final double right;
  final double bottom;

  const BoundingBoxRect({
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  double get width => (right - left).clamp(0.0, 1.0);
  double get height => (bottom - top).clamp(0.0, 1.0);
  bool get isValid => width >= 0.05 && height >= 0.05;
}

class NormalizedPoint {
  final double x;
  final double y;

  const NormalizedPoint(this.x, this.y);
}

class BrushStroke {
  final BrushType type;
  final List<NormalizedPoint> points;
  final double strokeRadiusNormalized; // relatif terhadap sisi terpanjang

  const BrushStroke({
    required this.type,
    required this.points,
    required this.strokeRadiusNormalized,
  });
}

class SegmentationConfig {
  final int maxDimension; // 512 (default hemat) atau 640 (detail)
  final int iterations; // 1, 3 (default), atau 5

  const SegmentationConfig({
    this.maxDimension = 512,
    this.iterations = 3,
  });
}

class SegmentationResult {
  final Uint8List rgbaForegroundPngBytes; // PNG hasil potongan latar transparan
  final Uint8List binaryMaskBytes; // 1 byte per pixel (0 = BG, 255 = FG)
  final int processedWidth;
  final int processedHeight;
  final int executionTimeMs;

  const SegmentationResult({
    required this.rgbaForegroundPngBytes,
    required this.binaryMaskBytes,
    required this.processedWidth,
    required this.processedHeight,
    required this.executionTimeMs,
  });
}
