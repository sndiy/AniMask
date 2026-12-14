import 'dart:typed_data';
import '../models/segmentation_models.dart';

abstract class GrabCutEngine {
  /// Tahap 1: Segmentasi awal menggunakan Bounding Box (GC_INIT_WITH_RECT).
  Future<SegmentationResult> segmentWithRect({
    required Uint8List imageBytes,
    required BoundingBoxRect rect,
    SegmentationConfig config = const SegmentationConfig(),
  });

  /// Tahap 2: Refinement menggunakan coretan kuas FG/BG (GC_INIT_WITH_MASK).
  /// Mengimplementasikan mask awal dari bounding box + coretan user.
  Future<SegmentationResult> refineWithMask({
    required Uint8List imageBytes,
    required BoundingBoxRect initialRect,
    required List<BrushStroke> strokes,
    SegmentationConfig config = const SegmentationConfig(),
  });

  /// Komposisi gambar akhir (dipanggil sekali saat user ganti latar / export).
  Future<Uint8List> composeBackground({
    required Uint8List originalImageBytes,
    required SegmentationResult segmentationResult,
    required BackgroundMode mode,
  });
}
