import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:animask/domain/models/segmentation_models.dart';
import 'package:animask/stubs/mock_grabcut_engine.dart';
import 'package:animask/stubs/platform/zlib_codec_stub.dart' as web_zlib;
import 'package:animask/stubs/png_encoder.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pngSignature = [137, 80, 78, 71, 13, 10, 26, 10];

  group('MockGrabCutEngine & PNG Encoder', () {
    late Uint8List sampleBytes;
    late MockGrabCutEngine engine;

    setUp(() {
      sampleBytes = generateSampleAnimalPng(width: 640, height: 480);
      engine = MockGrabCutEngine();
    });

    test('generateSampleAnimalPng menghasilkan PNG valid', () {
      expect(sampleBytes.length, greaterThan(100));
      expect(sampleBytes.sublist(0, 8), pngSignature);
    });

    test('pure-Dart Web zlib encoder menghasilkan stream zlib valid', () {
      final raw = Uint8List.fromList(List.generate(2000, (i) => i % 256));
      final compressed = web_zlib.encodeZlibBytes(raw);
      final decoded = zlib.decode(compressed);
      expect(decoded, raw);
    });

    test(
      'segmentWithRect melakukan downscale <= maxDimension dan menghasilkan binaryMask 0/255',
      () async {
        const rect = BoundingBoxRect(
          left: 0.2,
          top: 0.15,
          right: 0.8,
          bottom: 0.85,
        );
        final result = await engine.segmentWithRect(
          imageBytes: sampleBytes,
          rect: rect,
          config: const SegmentationConfig(maxDimension: 512, iterations: 3),
        );

        expect(
          math.max(result.processedWidth, result.processedHeight),
          lessThanOrEqualTo(512),
        );
        expect(result.rgbaForegroundPngBytes.sublist(0, 8), pngSignature);
        expect(
          result.binaryMaskBytes.length,
          result.processedWidth * result.processedHeight,
        );

        var fgCount = 0;
        var bgCount = 0;
        for (final v in result.binaryMaskBytes) {
          expect(v == 0 || v == 255, isTrue);
          if (v == 255) {
            fgCount++;
          } else {
            bgCount++;
          }
        }
        expect(fgCount, greaterThan(0));
        expect(bgCount, greaterThan(0));
      },
    );

    test('refineWithMask menerapkan coretan FG & BG dan composeBackground', () async {
      const rect = BoundingBoxRect(
        left: 0.25,
        top: 0.25,
        right: 0.75,
        bottom: 0.75,
      );
      final strokes = [
        const BrushStroke(
          type: BrushType.foreground,
          points: [NormalizedPoint(0.1, 0.1), NormalizedPoint(0.15, 0.15)],
          strokeRadiusNormalized: 0.03,
        ),
        const BrushStroke(
          type: BrushType.background,
          points: [NormalizedPoint(0.5, 0.5)],
          strokeRadiusNormalized: 0.04,
        ),
      ];

      final refined = await engine.refineWithMask(
        imageBytes: sampleBytes,
        initialRect: rect,
        strokes: strokes,
        config: const SegmentationConfig(maxDimension: 256, iterations: 3),
      );

      expect(
        math.max(refined.processedWidth, refined.processedHeight),
        lessThanOrEqualTo(256),
      );

      // Titik (0.1, 0.1) di luar elips harus menjadi FG karena stroke FG.
      final fgX = (0.1 * refined.processedWidth).floor();
      final fgY = (0.1 * refined.processedHeight).floor();
      expect(refined.binaryMaskBytes[fgY * refined.processedWidth + fgX], 255);

      // Titik (0.5, 0.5) di tengah elips harus menjadi BG karena stroke BG.
      final bgX = (0.5 * refined.processedWidth).floor();
      final bgY = (0.5 * refined.processedHeight).floor();
      expect(refined.binaryMaskBytes[bgY * refined.processedWidth + bgX], 0);

      for (final mode in BackgroundMode.values) {
        final composed = await engine.composeBackground(
          originalImageBytes: sampleBytes,
          segmentationResult: refined,
          mode: mode,
        );
        expect(composed.sublist(0, 8), pngSignature);
      }
    });
  });
}
