import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'package:animask/domain/models/segmentation_models.dart';
import 'package:animask/ui/screens/editor/canvas_coordinate_mapper.dart';

void main() {
  group('CanvasCoordinateMapper', () {
    test('menghitung displayRect BoxFit.contain untuk foto landscape', () {
      final mapper = CanvasCoordinateMapper(
        imageSize: const Size(1600, 800), // rasio 2:1
        canvasSize: const Size(400, 400), // persegi
      );

      expect(mapper.imageDisplayRect, const Rect.fromLTWH(0, 100, 400, 200));

      final topLeft = mapper.screenToNormalized(const Offset(0, 100));
      expect(topLeft.x, closeTo(0.0, 1e-6));
      expect(topLeft.y, closeTo(0.0, 1e-6));

      final center = mapper.screenToNormalized(const Offset(200, 200));
      expect(center.x, closeTo(0.5, 1e-6));
      expect(center.y, closeTo(0.5, 1e-6));

      final bottomRight = mapper.screenToNormalized(const Offset(400, 300));
      expect(bottomRight.x, closeTo(1.0, 1e-6));
      expect(bottomRight.y, closeTo(1.0, 1e-6));
    });

    test('menghitung displayRect BoxFit.contain untuk foto portrait', () {
      final mapper = CanvasCoordinateMapper(
        imageSize: const Size(600, 1200), // rasio 1:2
        canvasSize: const Size(400, 400),
      );

      expect(mapper.imageDisplayRect, const Rect.fromLTWH(100, 0, 200, 400));

      final center = mapper.screenToNormalized(const Offset(200, 200));
      expect(center.x, closeTo(0.5, 1e-6));
      expect(center.y, closeTo(0.5, 1e-6));

      final backToScreen = mapper.normalizedToScreen(
        const NormalizedPoint(0.25, 0.75),
      );
      expect(backToScreen.dx, closeTo(150.0, 1e-6));
      expect(backToScreen.dy, closeTo(300.0, 1e-6));
    });

    test('melakukan clamp koordinat di luar area gambar', () {
      final mapper = CanvasCoordinateMapper(
        imageSize: const Size(1000, 500),
        canvasSize: const Size(400, 400), // displayRect: y 100..300
      );

      final clampedTop = mapper.screenToNormalized(const Offset(-50, 20));
      expect(clampedTop.x, 0.0);
      expect(clampedTop.y, 0.0);

      final clampedBottom = mapper.screenToNormalized(const Offset(480, 390));
      expect(clampedBottom.x, 1.0);
      expect(clampedBottom.y, 1.0);
    });

    test('screenPointsToBoundingBox menangani drag dari arah mana pun', () {
      final mapper = CanvasCoordinateMapper(
        imageSize: const Size(800, 800),
        canvasSize: const Size(400, 400),
      );

      // Drag kanan-bawah ke kiri-atas
      final box = mapper.screenPointsToBoundingBox(
        const Offset(300, 320),
        const Offset(100, 80),
      );

      expect(box.left, closeTo(0.25, 1e-6));
      expect(box.top, closeTo(0.20, 1e-6));
      expect(box.right, closeTo(0.75, 1e-6));
      expect(box.bottom, closeTo(0.80, 1e-6));
      expect(box.isValid, isTrue);

      final screenRect = mapper.normalizedRectToScreen(box);
      expect(screenRect.left, closeTo(100, 1e-4));
      expect(screenRect.top, closeTo(80, 1e-4));
      expect(screenRect.right, closeTo(300, 1e-4));
      expect(screenRect.bottom, closeTo(320, 1e-4));
    });

    test('brushRadiusToScreenPx proporsional terhadap sisi terpanjang', () {
      final mapper = CanvasCoordinateMapper(
        imageSize: const Size(1000, 500),
        canvasSize: const Size(400, 400), // displayRect 400x200
      );

      expect(mapper.brushRadiusToScreenPx(0.05), closeTo(20.0, 1e-6));
    });
  });

  group('BoundingBoxRect', () {
    test('isValid mensyaratkan lebar dan tinggi minimal 5%', () {
      const exactThreshold = BoundingBoxRect(
        left: 0.0,
        top: 0.0,
        right: 0.05,
        bottom: 0.05,
      );
      expect(exactThreshold.isValid, isTrue);

      const valid = BoundingBoxRect(
        left: 0.1,
        top: 0.1,
        right: 0.2,
        bottom: 0.2,
      );
      expect(valid.isValid, isTrue);

      const tooNarrow = BoundingBoxRect(
        left: 0.1,
        top: 0.1,
        right: 0.13,
        bottom: 0.5,
      );
      expect(tooNarrow.isValid, isFalse);

      const tooShort = BoundingBoxRect(
        left: 0.1,
        top: 0.1,
        right: 0.5,
        bottom: 0.13,
      );
      expect(tooShort.isValid, isFalse);
    });
  });
}
