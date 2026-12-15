import 'dart:math' as math;
import 'dart:ui';

import '../../../domain/models/segmentation_models.dart';

/// Mengonversi koordinat layar kanvas (`BoxFit.contain`) ke koordinat
/// ternormalisasi `0.0..1.0` relatif terhadap dimensi gambar asli, dan sebaliknya.
class CanvasCoordinateMapper {
  final Size imageSize;
  final Size canvasSize;
  final Rect imageDisplayRect;

  CanvasCoordinateMapper({
    required this.imageSize,
    required this.canvasSize,
  }) : imageDisplayRect = _computeContainRect(
         imageSize: imageSize,
         canvasSize: canvasSize,
       );

  static Rect _computeContainRect({
    required Size imageSize,
    required Size canvasSize,
  }) {
    if (imageSize.width <= 0 ||
        imageSize.height <= 0 ||
        canvasSize.width <= 0 ||
        canvasSize.height <= 0) {
      return Rect.zero;
    }

    final scale = math.min(
      canvasSize.width / imageSize.width,
      canvasSize.height / imageSize.height,
    );
    final displayWidth = imageSize.width * scale;
    final displayHeight = imageSize.height * scale;
    final dx = (canvasSize.width - displayWidth) * 0.5;
    final dy = (canvasSize.height - displayHeight) * 0.5;

    return Rect.fromLTWH(dx, dy, displayWidth, displayHeight);
  }

  bool containsScreenPoint(Offset localPosition) {
    return imageDisplayRect.width > 0 &&
        imageDisplayRect.height > 0 &&
        imageDisplayRect.contains(localPosition);
  }

  NormalizedPoint screenToNormalized(
    Offset localPosition, {
    bool clamp = true,
  }) {
    if (imageDisplayRect.width <= 0 || imageDisplayRect.height <= 0) {
      return const NormalizedPoint(0.0, 0.0);
    }

    var nx = (localPosition.dx - imageDisplayRect.left) / imageDisplayRect.width;
    var ny = (localPosition.dy - imageDisplayRect.top) / imageDisplayRect.height;

    if (clamp) {
      nx = nx.clamp(0.0, 1.0);
      ny = ny.clamp(0.0, 1.0);
    }
    return NormalizedPoint(nx, ny);
  }

  Offset normalizedToScreen(NormalizedPoint point) {
    return Offset(
      imageDisplayRect.left + point.x * imageDisplayRect.width,
      imageDisplayRect.top + point.y * imageDisplayRect.height,
    );
  }

  Rect normalizedRectToScreen(BoundingBoxRect rect) {
    return Rect.fromLTRB(
      imageDisplayRect.left + rect.left * imageDisplayRect.width,
      imageDisplayRect.top + rect.top * imageDisplayRect.height,
      imageDisplayRect.left + rect.right * imageDisplayRect.width,
      imageDisplayRect.top + rect.bottom * imageDisplayRect.height,
    );
  }

  BoundingBoxRect screenPointsToBoundingBox(Offset start, Offset end) {
    final p1 = screenToNormalized(start, clamp: true);
    final p2 = screenToNormalized(end, clamp: true);
    return BoundingBoxRect(
      left: math.min(p1.x, p2.x),
      top: math.min(p1.y, p2.y),
      right: math.max(p1.x, p2.x),
      bottom: math.max(p1.y, p2.y),
    );
  }

  double brushRadiusToScreenPx(double strokeRadiusNormalized) {
    final longest = math.max(imageDisplayRect.width, imageDisplayRect.height);
    if (longest <= 0) return 0;
    return strokeRadiusNormalized * longest;
  }
}
