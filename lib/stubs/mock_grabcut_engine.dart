import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import '../domain/contracts/grabcut_engine.dart';
import '../domain/models/segmentation_models.dart';
import 'platform/background_runner.dart';
import 'png_encoder.dart';

/// Mengembalikan label status mock yang jujur sesuai implementasi engine aktif,
/// atau `null` ketika engine asli (`OpenCvGrabCutEngine`) terpasang.
String? mockEngineLabel(GrabCutEngine engine) {
  if (engine is WebMockGrabCutEngine) {
    return 'Mode Simulasi Web (Mock)';
  }
  if (engine is MockGrabCutEngine) {
    return 'Mode Simulasi (Mock)';
  }
  return null;
}

/// Implementasi sementara [GrabCutEngine] untuk pengembangan paralel UI/Evaluasi
/// sebelum [OpenCvGrabCutEngine] (Anggota 1) terintegrasi di Hari 5.
///
/// Menghasilkan mask elips di dalam [BoundingBoxRect] + simulasi kuas FG/BG di
/// Background Isolate dan harus selalu ditandai "Mode Simulasi (Mock)" di UI.
class MockGrabCutEngine implements GrabCutEngine {
  @override
  Future<SegmentationResult> segmentWithRect({
    required Uint8List imageBytes,
    required BoundingBoxRect rect,
    SegmentationConfig config = const SegmentationConfig(),
  }) async {
    final decoded = await _decodeAndDownscale(
      imageBytes,
      maxDimension: config.maxDimension,
    );

    return runInBackground(() {
      return _runMockSegmentation(
        rgba: decoded.rgba,
        width: decoded.width,
        height: decoded.height,
        rect: rect,
        strokes: const [],
      );
    });
  }

  @override
  Future<SegmentationResult> refineWithMask({
    required Uint8List imageBytes,
    required BoundingBoxRect initialRect,
    required List<BrushStroke> strokes,
    SegmentationConfig config = const SegmentationConfig(),
  }) async {
    final decoded = await _decodeAndDownscale(
      imageBytes,
      maxDimension: config.maxDimension,
    );

    return runInBackground(() {
      return _runMockSegmentation(
        rgba: decoded.rgba,
        width: decoded.width,
        height: decoded.height,
        rect: initialRect,
        strokes: strokes,
      );
    });
  }

  @override
  Future<Uint8List> composeBackground({
    required Uint8List originalImageBytes,
    required SegmentationResult segmentationResult,
    required BackgroundMode mode,
  }) async {
    if (mode == BackgroundMode.transparent) {
      return segmentationResult.rgbaForegroundPngBytes;
    }

    final decoded = await _decodeToExactSize(
      originalImageBytes,
      targetWidth: segmentationResult.processedWidth,
      targetHeight: segmentationResult.processedHeight,
    );

    return runInBackground(() {
      return _composeInIsolate(
        originalRgba: decoded.rgba,
        binaryMask: segmentationResult.binaryMaskBytes,
        width: segmentationResult.processedWidth,
        height: segmentationResult.processedHeight,
        mode: mode,
      );
    });
  }

  Future<_DecodedRgba> _decodeAndDownscale(
    Uint8List imageBytes, {
    required int maxDimension,
  }) async {
    ui.Codec? probeCodec;
    ui.FrameInfo? probeFrame;
    ui.Codec? scaledCodec;
    ui.FrameInfo? scaledFrame;
    try {
      probeCodec = await ui.instantiateImageCodec(imageBytes);
      probeFrame = await probeCodec.getNextFrame();
      final srcW = probeFrame.image.width;
      final srcH = probeFrame.image.height;
      final longest = math.max(srcW, srcH);

      int targetW = srcW;
      int targetH = srcH;
      if (longest > maxDimension && maxDimension > 0) {
        final scale = maxDimension / longest;
        targetW = math.max(1, (srcW * scale).round());
        targetH = math.max(1, (srcH * scale).round());
      }

      ui.Image imageToRead = probeFrame.image;
      if (targetW != srcW || targetH != srcH) {
        scaledCodec = await ui.instantiateImageCodec(
          imageBytes,
          targetWidth: targetW,
          targetHeight: targetH,
        );
        scaledFrame = await scaledCodec.getNextFrame();
        imageToRead = scaledFrame.image;
      }

      final byteData = await imageToRead.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      if (byteData == null) {
        throw StateError('Gagal mengekstrak byte RGBA gambar.');
      }

      return _DecodedRgba(
        rgba: byteData.buffer.asUint8List(),
        width: imageToRead.width,
        height: imageToRead.height,
      );
    } finally {
      scaledFrame?.image.dispose();
      scaledCodec?.dispose();
      probeFrame?.image.dispose();
      probeCodec?.dispose();
    }
  }

  Future<_DecodedRgba> _decodeToExactSize(
    Uint8List imageBytes, {
    required int targetWidth,
    required int targetHeight,
  }) async {
    ui.Codec? codec;
    ui.FrameInfo? frame;
    try {
      codec = await ui.instantiateImageCodec(
        imageBytes,
        targetWidth: targetWidth,
        targetHeight: targetHeight,
      );
      frame = await codec.getNextFrame();
      final byteData = await frame.image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      if (byteData == null) {
        throw StateError('Gagal membaca byte RGBA gambar asli.');
      }
      return _DecodedRgba(
        rgba: byteData.buffer.asUint8List(),
        width: frame.image.width,
        height: frame.image.height,
      );
    } finally {
      frame?.image.dispose();
      codec?.dispose();
    }
  }
}

class _DecodedRgba {
  final Uint8List rgba;
  final int width;
  final int height;

  const _DecodedRgba({
    required this.rgba,
    required this.width,
    required this.height,
  });
}

/// Varian khusus Web/Browser untuk [MockGrabCutEngine] karena FFI C++ OpenCV
/// tidak tersedia di browser; selalu bertanda `Mode Simulasi Web (Mock)`.
class WebMockGrabCutEngine extends MockGrabCutEngine {}

SegmentationResult _runMockSegmentation({
  required Uint8List rgba,
  required int width,
  required int height,
  required BoundingBoxRect rect,
  required List<BrushStroke> strokes,
}) {
  final stopwatch = Stopwatch()..start();
  final pixelCount = width * height;
  final binaryMask = Uint8List(pixelCount);

  final cx = ((rect.left + rect.right) * 0.5) * width;
  final cy = ((rect.top + rect.bottom) * 0.5) * height;
  final rx = math.max(1.0, (rect.width * 0.5) * width);
  final ry = math.max(1.0, (rect.height * 0.5) * height);

  final minX = (rect.left * width).floor().clamp(0, width - 1);
  final maxX = (rect.right * width).ceil().clamp(0, width - 1);
  final minY = (rect.top * height).floor().clamp(0, height - 1);
  final maxY = (rect.bottom * height).ceil().clamp(0, height - 1);

  for (var y = minY; y <= maxY; y++) {
    final dy = (y - cy) / ry;
    final dy2 = dy * dy;
    for (var x = minX; x <= maxX; x++) {
      final dx = (x - cx) / rx;
      if (dx * dx + dy2 <= 1.0) {
        binaryMask[y * width + x] = 255;
      }
    }
  }

  // Terapkan simulasi coretan kuas FG (255) / BG (0)
  final longest = math.max(width, height);
  for (final stroke in strokes) {
    if (stroke.points.isEmpty) continue;
    final value = stroke.type == BrushType.foreground ? 255 : 0;
    final radiusPx = math.max(2.0, stroke.strokeRadiusNormalized * longest);
    final radiusSq = radiusPx * radiusPx;
    final rCeil = radiusPx.ceil();

    for (var i = 0; i < stroke.points.length; i++) {
      final p1 = stroke.points[i];
      final x1 = p1.x * width;
      final y1 = p1.y * height;

      if (i == 0 || stroke.points.length == 1) {
        _paintDisc(binaryMask, width, height, x1, y1, rCeil, radiusSq, value);
      }
      if (i > 0) {
        final p0 = stroke.points[i - 1];
        final x0 = p0.x * width;
        final y0 = p0.y * height;
        final dx = x1 - x0;
        final dy = y1 - y0;
        final dist = math.sqrt(dx * dx + dy * dy);
        final steps = math.max(1, (dist / math.max(1.0, radiusPx * 0.4)).ceil());
        for (var s = 1; s <= steps; s++) {
          final t = s / steps;
          _paintDisc(
            binaryMask,
            width,
            height,
            x0 + (x1 - x0) * t,
            y0 + (y1 - y0) * t,
            rCeil,
            radiusSq,
            value,
          );
        }
      }
    }
  }

  final outRgba = Uint8List.fromList(rgba);
  for (var i = 0; i < pixelCount; i++) {
    if (binaryMask[i] == 0) {
      final base = i * 4;
      outRgba[base] = 0;
      outRgba[base + 1] = 0;
      outRgba[base + 2] = 0;
      outRgba[base + 3] = 0;
    } else {
      outRgba[i * 4 + 3] = 255;
    }
  }

  final pngBytes = encodeRgbaToPng(outRgba, width, height);
  stopwatch.stop();

  return SegmentationResult(
    rgbaForegroundPngBytes: pngBytes,
    binaryMaskBytes: binaryMask,
    processedWidth: width,
    processedHeight: height,
    executionTimeMs: stopwatch.elapsedMilliseconds,
  );
}

void _paintDisc(
  Uint8List mask,
  int width,
  int height,
  double cx,
  double cy,
  int rCeil,
  double radiusSq,
  int value,
) {
  final startX = (cx - rCeil).floor().clamp(0, width - 1);
  final endX = (cx + rCeil).ceil().clamp(0, width - 1);
  final startY = (cy - rCeil).floor().clamp(0, height - 1);
  final endY = (cy + rCeil).ceil().clamp(0, height - 1);

  for (var y = startY; y <= endY; y++) {
    final dy = y - cy;
    final dy2 = dy * dy;
    for (var x = startX; x <= endX; x++) {
      final dx = x - cx;
      if (dx * dx + dy2 <= radiusSq) {
        mask[y * width + x] = value;
      }
    }
  }
}

Uint8List _composeInIsolate({
  required Uint8List originalRgba,
  required Uint8List binaryMask,
  required int width,
  required int height,
  required BackgroundMode mode,
}) {
  final pixelCount = width * height;
  final out = Uint8List(pixelCount * 4);

  if (mode == BackgroundMode.lightBlur) {
    final blurred = _boxBlurRgba(originalRgba, width, height, radius: 6);
    for (var i = 0; i < pixelCount; i++) {
      final base = i * 4;
      if (binaryMask[i] == 255) {
        out[base] = originalRgba[base];
        out[base + 1] = originalRgba[base + 1];
        out[base + 2] = originalRgba[base + 2];
        out[base + 3] = 255;
      } else {
        out[base] = blurred[base];
        out[base + 1] = blurred[base + 1];
        out[base + 2] = blurred[base + 2];
        out[base + 3] = 255;
      }
    }
    return encodeRgbaToPng(out, width, height);
  }

  final int bgR;
  final int bgG;
  final int bgB;
  switch (mode) {
    case BackgroundMode.solidWhite:
      bgR = 255;
      bgG = 255;
      bgB = 255;
    case BackgroundMode.solidBlack:
      bgR = 0;
      bgG = 0;
      bgB = 0;
    case BackgroundMode.solidTeal:
      // #CCFBF1 (AppColors.primarySoft)
      bgR = 0xCC;
      bgG = 0xFB;
      bgB = 0xF1;
    case BackgroundMode.transparent:
    case BackgroundMode.lightBlur:
      bgR = 255;
      bgG = 255;
      bgB = 255;
  }

  for (var i = 0; i < pixelCount; i++) {
    final base = i * 4;
    if (binaryMask[i] == 255) {
      out[base] = originalRgba[base];
      out[base + 1] = originalRgba[base + 1];
      out[base + 2] = originalRgba[base + 2];
      out[base + 3] = 255;
    } else {
      out[base] = bgR;
      out[base + 1] = bgG;
      out[base + 2] = bgB;
      out[base + 3] = 255;
    }
  }

  return encodeRgbaToPng(out, width, height);
}

Uint8List _boxBlurRgba(
  Uint8List src,
  int width,
  int height, {
  required int radius,
}) {
  final temp = Uint8List(src.length);
  final dst = Uint8List(src.length);

  // Horizontal pass
  for (var y = 0; y < height; y++) {
    final rowBase = y * width;
    for (var x = 0; x < width; x++) {
      var rSum = 0;
      var gSum = 0;
      var bSum = 0;
      var count = 0;
      final x0 = math.max(0, x - radius);
      final x1 = math.min(width - 1, x + radius);
      for (var kx = x0; kx <= x1; kx++) {
        final idx = (rowBase + kx) * 4;
        rSum += src[idx];
        gSum += src[idx + 1];
        bSum += src[idx + 2];
        count++;
      }
      final outIdx = (rowBase + x) * 4;
      temp[outIdx] = rSum ~/ count;
      temp[outIdx + 1] = gSum ~/ count;
      temp[outIdx + 2] = bSum ~/ count;
      temp[outIdx + 3] = 255;
    }
  }

  // Vertical pass
  for (var y = 0; y < height; y++) {
    final y0 = math.max(0, y - radius);
    final y1 = math.min(height - 1, y + radius);
    for (var x = 0; x < width; x++) {
      var rSum = 0;
      var gSum = 0;
      var bSum = 0;
      var count = 0;
      for (var ky = y0; ky <= y1; ky++) {
        final idx = (ky * width + x) * 4;
        rSum += temp[idx];
        gSum += temp[idx + 1];
        bSum += temp[idx + 2];
        count++;
      }
      final outIdx = (y * width + x) * 4;
      dst[outIdx] = rSum ~/ count;
      dst[outIdx + 1] = gSum ~/ count;
      dst[outIdx + 2] = bSum ~/ count;
      dst[outIdx + 3] = 255;
    }
  }

  return dst;
}
