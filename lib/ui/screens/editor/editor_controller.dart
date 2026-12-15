import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../domain/contracts/grabcut_engine.dart';
import '../../../domain/models/segmentation_models.dart';
import 'canvas_coordinate_mapper.dart';

enum EditorToolMode { boundingBox, brushForeground, brushBackground }

enum BrushSizePreset {
  small(label: 'S', normalizedRadius: 0.015),
  medium(label: 'M', normalizedRadius: 0.030),
  large(label: 'L', normalizedRadius: 0.050);

  final String label;
  final double normalizedRadius;

  const BrushSizePreset({
    required this.label,
    required this.normalizedRadius,
  });
}

@immutable
class CanvasOverlayState {
  final BoundingBoxRect? boundingBox;
  final BoundingBoxRect? draftBox;
  final List<BrushStroke> strokes;
  final BrushStroke? activeStroke;

  const CanvasOverlayState({
    this.boundingBox,
    this.draftBox,
    this.strokes = const [],
    this.activeStroke,
  });

  BoundingBoxRect? get visibleBox => draftBox ?? boundingBox;

  CanvasOverlayState copyWith({
    BoundingBoxRect? boundingBox,
    bool clearBoundingBox = false,
    BoundingBoxRect? draftBox,
    bool clearDraftBox = false,
    List<BrushStroke>? strokes,
    BrushStroke? activeStroke,
    bool clearActiveStroke = false,
  }) {
    return CanvasOverlayState(
      boundingBox: clearBoundingBox ? null : (boundingBox ?? this.boundingBox),
      draftBox: clearDraftBox ? null : (draftBox ?? this.draftBox),
      strokes: strokes ?? this.strokes,
      activeStroke:
          clearActiveStroke ? null : (activeStroke ?? this.activeStroke),
    );
  }
}

class _EditorSnapshot {
  final BoundingBoxRect? boundingBox;
  final List<BrushStroke> strokes;

  const _EditorSnapshot({
    required this.boundingBox,
    required this.strokes,
  });
}

/// Controller untuk `EditorScreen`.
///
/// Memisahkan state overlay kanvas pada [overlayNotifier] agar gerakan drag
/// (`onPanUpdate`) langsung menggambar ulang `CustomPainter` tanpa `setState()`
/// maupun `notifyListeners()` halaman penuh.
class EditorController extends ChangeNotifier {
  static const int _maxUndoSteps = 20;

  final GrabCutEngine _engine;
  final Uint8List originalImageBytes;
  final String title;
  final String sourceLabel;

  /// Notifier khusus overlay kanvas (Bounding Box + coretan kuas).
  final ValueNotifier<CanvasOverlayState> overlayNotifier;

  final List<_EditorSnapshot> _undoStack = [];
  final List<NormalizedPoint> _activeStrokePoints = [];
  Offset? _boxDragStart;

  Size? _imageSize;
  EditorToolMode _toolMode = EditorToolMode.boundingBox;
  BrushSizePreset _brushSize = BrushSizePreset.medium;
  int _iterations = 3;
  int _maxDimension = 512;
  bool _showBefore = false;
  bool _isProcessing = false;
  int _processingStep = 0;
  SegmentationResult? _result;
  String? _statusMessage;
  bool _isWarningMessage = false;

  EditorController({
    required this._engine,
    required this.originalImageBytes,
    required this.title,
    required this.sourceLabel,
    BoundingBoxRect? initialRect,
  }) : overlayNotifier = ValueNotifier<CanvasOverlayState>(
         CanvasOverlayState(boundingBox: initialRect),
       );

  Size? get imageSize => _imageSize;
  EditorToolMode get toolMode => _toolMode;
  BrushSizePreset get brushSize => _brushSize;
  int get iterations => _iterations;
  int get maxDimension => _maxDimension;
  bool get showBefore => _showBefore;
  bool get isProcessing => _isProcessing;
  int get processingStep => _processingStep;
  SegmentationResult? get result => _result;
  String? get statusMessage => _statusMessage;
  bool get isWarningMessage => _isWarningMessage;
  bool get canUndo => _undoStack.isNotEmpty;
  bool get hasSegmentation => _result != null;
  bool get hasValidBox => overlayNotifier.value.boundingBox?.isValid ?? false;
  int get strokeCount => overlayNotifier.value.strokes.length;

  Future<void> initialize() async {
    ui.Codec? codec;
    ui.FrameInfo? frame;
    try {
      codec = await ui.instantiateImageCodec(originalImageBytes);
      frame = await codec.getNextFrame();
      _imageSize = Size(
        frame.image.width.toDouble(),
        frame.image.height.toDouble(),
      );
      notifyListeners();
    } catch (_) {
      _setStatus(
        'Gagal membaca dimensi foto asli. Coba pilih foto lain.',
        isWarning: true,
      );
    } finally {
      frame?.image.dispose();
      codec?.dispose();
    }
  }

  void setToolMode(EditorToolMode mode) {
    if (_toolMode == mode) return;
    if (mode != EditorToolMode.boundingBox && !hasValidBox) {
      _setStatus(
        'Tarik Bounding Box mengelilingi hewan terlebih dahulu sebelum memakai kuas.',
        isWarning: true,
      );
      return;
    }
    HapticFeedback.selectionClick();
    _toolMode = mode;
    _clearStatus();
    notifyListeners();
  }

  void setBrushSize(BrushSizePreset preset) {
    if (_brushSize == preset) return;
    HapticFeedback.selectionClick();
    _brushSize = preset;
    notifyListeners();
  }

  void setIterations(int value) {
    if (_iterations == value) return;
    HapticFeedback.selectionClick();
    _iterations = value;
    notifyListeners();
  }

  void setMaxDimension(int value) {
    if (_maxDimension == value) return;
    HapticFeedback.selectionClick();
    _maxDimension = value;
    notifyListeners();
  }

  void toggleBeforeAfter() {
    if (_result == null) return;
    HapticFeedback.selectionClick();
    _showBefore = !_showBefore;
    notifyListeners();
  }

  void clearStatus() {
    _clearStatus();
  }

  void _clearStatus() {
    if (_statusMessage != null) {
      _statusMessage = null;
      _isWarningMessage = false;
      notifyListeners();
    }
  }

  void _setStatus(String message, {required bool isWarning}) {
    _statusMessage = message;
    _isWarningMessage = isWarning;
    notifyListeners();
  }

  void _pushUndoSnapshot() {
    final current = overlayNotifier.value;
    _undoStack.add(
      _EditorSnapshot(
        boundingBox: current.boundingBox,
        strokes: List<BrushStroke>.from(current.strokes),
      ),
    );
    if (_undoStack.length > _maxUndoSteps) {
      _undoStack.removeAt(0);
    }
  }

  void undo() {
    if (_undoStack.isEmpty || _isProcessing) return;
    HapticFeedback.selectionClick();
    final previous = _undoStack.removeLast();
    overlayNotifier.value = CanvasOverlayState(
      boundingBox: previous.boundingBox,
      strokes: previous.strokes,
    );
    if (!(previous.boundingBox?.isValid ?? false) &&
        _toolMode != EditorToolMode.boundingBox) {
      _toolMode = EditorToolMode.boundingBox;
    }
    _clearStatus();
    notifyListeners();
  }

  void resetAll() {
    if (_isProcessing) return;
    HapticFeedback.selectionClick();
    _pushUndoSnapshot();
    overlayNotifier.value = const CanvasOverlayState();
    _toolMode = EditorToolMode.boundingBox;
    _result = null;
    _showBefore = false;
    _clearStatus();
    notifyListeners();
  }

  // --- Handler gesture kanvas (HANYA update overlayNotifier saat drag) ---

  void handlePanStart(Offset localPosition, CanvasCoordinateMapper mapper) {
    if (_isProcessing || !mapper.containsScreenPoint(localPosition)) return;

    if (_toolMode == EditorToolMode.boundingBox) {
      _boxDragStart = localPosition;
      final point = mapper.screenToNormalized(localPosition);
      overlayNotifier.value = overlayNotifier.value.copyWith(
        draftBox: BoundingBoxRect(
          left: point.x,
          top: point.y,
          right: point.x,
          bottom: point.y,
        ),
      );
      return;
    }

    final startPoint = mapper.screenToNormalized(localPosition);
    _activeStrokePoints
      ..clear()
      ..add(startPoint);
    overlayNotifier.value = overlayNotifier.value.copyWith(
      activeStroke: BrushStroke(
        type:
            _toolMode == EditorToolMode.brushForeground
                ? BrushType.foreground
                : BrushType.background,
        points: List<NormalizedPoint>.unmodifiable(_activeStrokePoints),
        strokeRadiusNormalized: _brushSize.normalizedRadius,
      ),
    );
  }

  void handlePanUpdate(Offset localPosition, CanvasCoordinateMapper mapper) {
    if (_isProcessing) return;

    if (_toolMode == EditorToolMode.boundingBox) {
      final start = _boxDragStart;
      if (start == null) return;
      final draft = mapper.screenPointsToBoundingBox(start, localPosition);
      overlayNotifier.value = overlayNotifier.value.copyWith(draftBox: draft);
      return;
    }

    if (_activeStrokePoints.isEmpty) return;
    final nextPoint = mapper.screenToNormalized(localPosition);
    final last = _activeStrokePoints.last;
    final dx = nextPoint.x - last.x;
    final dy = nextPoint.y - last.y;
    // Saring titik terlalu rapat agar list stroke tetap ringan.
    if (math.sqrt(dx * dx + dy * dy) < 0.004) return;

    _activeStrokePoints.add(nextPoint);
    overlayNotifier.value = overlayNotifier.value.copyWith(
      activeStroke: BrushStroke(
        type:
            _toolMode == EditorToolMode.brushForeground
                ? BrushType.foreground
                : BrushType.background,
        points: List<NormalizedPoint>.unmodifiable(_activeStrokePoints),
        strokeRadiusNormalized: _brushSize.normalizedRadius,
      ),
    );
  }

  void handlePanEnd(CanvasCoordinateMapper mapper) {
    if (_isProcessing) return;

    if (_toolMode == EditorToolMode.boundingBox) {
      final draft = overlayNotifier.value.draftBox;
      _boxDragStart = null;
      if (draft == null) return;

      if (!draft.isValid) {
        overlayNotifier.value = overlayNotifier.value.copyWith(
          clearDraftBox: true,
        );
        _setStatus(
          'Kotak seleksi terlalu kecil (minimal 5% lebar & tinggi foto). Tarik ulang kotak mengelilingi hewan.',
          isWarning: true,
        );
        return;
      }

      _pushUndoSnapshot();
      overlayNotifier.value = overlayNotifier.value.copyWith(
        boundingBox: draft,
        clearDraftBox: true,
      );
      _clearStatus();
      notifyListeners();
      return;
    }

    final active = overlayNotifier.value.activeStroke;
    _activeStrokePoints.clear();
    if (active == null) return;

    _pushUndoSnapshot();
    final updatedStrokes = List<BrushStroke>.from(overlayNotifier.value.strokes)
      ..add(active);
    overlayNotifier.value = overlayNotifier.value.copyWith(
      strokes: updatedStrokes,
      clearActiveStroke: true,
    );
    _clearStatus();
    notifyListeners();
  }

  Future<void> runSegmentation() async {
    if (_isProcessing) return;
    final bbox = overlayNotifier.value.boundingBox;
    if (bbox == null || !bbox.isValid) {
      _setStatus(
        'Tarik kotak Bounding Box mengelilingi objek hewan terlebih dahulu.',
        isWarning: true,
      );
      return;
    }

    _isProcessing = true;
    _processingStep = 0;
    _statusMessage = null;
    _isWarningMessage = false;
    notifyListeners();

    final timer = Timer.periodic(const Duration(milliseconds: 110), (t) {
      if (!_isProcessing) {
        t.cancel();
        return;
      }
      if (_processingStep < 2) {
        _processingStep++;
        notifyListeners();
      }
    });

    try {
      final config = SegmentationConfig(
        maxDimension: _maxDimension,
        iterations: _iterations,
      );
      final strokes = overlayNotifier.value.strokes;

      final SegmentationResult nextResult;
      if (strokes.isEmpty) {
        nextResult = await _engine.segmentWithRect(
          imageBytes: originalImageBytes,
          rect: bbox,
          config: config,
        );
      } else {
        nextResult = await _engine.refineWithMask(
          imageBytes: originalImageBytes,
          initialRect: bbox,
          strokes: strokes,
          config: config,
        );
      }

      _processingStep = 3;
      notifyListeners();
      await Future<void>.delayed(const Duration(milliseconds: 80));

      _result = nextResult;
      _showBefore = false;
      HapticFeedback.selectionClick();
    } catch (e) {
      _setStatus(
        'Segmentasi GrabCut gagal dijalankan: $e',
        isWarning: true,
      );
    } finally {
      timer.cancel();
      _isProcessing = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    overlayNotifier.dispose();
    super.dispose();
  }
}
