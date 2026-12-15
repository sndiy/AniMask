import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../domain/contracts/grabcut_engine.dart';
import '../../../domain/contracts/history_repository.dart';
import '../../../domain/models/history_item.dart';
import '../../../domain/models/segmentation_models.dart';
import '../../../stubs/mock_history_repository.dart';
import '../../../stubs/platform/platform_export_service.dart';

class ResultController extends ChangeNotifier {
  final GrabCutEngine _engine;
  final HistoryRepository _historyRepository;
  final HistoryChangeNotifier _historyChangeNotifier;
  final Uint8List originalImageBytes;
  final SegmentationResult segmentationResult;
  final String title;
  final String sourceLabel;
  final SegmentationConfig config;
  final int strokeCount;

  final Map<BackgroundMode, Uint8List> _composedCache = {};

  BackgroundMode _selectedMode = BackgroundMode.transparent;
  bool _isComposing = false;
  bool _isSavingGallery = false;
  bool _isSharing = false;
  bool _isSavingHistory = false;
  bool _savedToHistory = false;
  String? _statusMessage;
  bool _isError = false;

  ResultController({
    required this._engine,
    required this._historyRepository,
    required this._historyChangeNotifier,
    required this.originalImageBytes,
    required this.segmentationResult,
    required this.title,
    required this.sourceLabel,
    required this.config,
    required this.strokeCount,
  }) {
    _composedCache[BackgroundMode.transparent] =
        segmentationResult.rgbaForegroundPngBytes;
  }

  BackgroundMode get selectedMode => _selectedMode;
  bool get isComposing => _isComposing;
  bool get isSavingGallery => _isSavingGallery;
  bool get isSharing => _isSharing;
  bool get isSavingHistory => _isSavingHistory;
  bool get savedToHistory => _savedToHistory;
  String? get statusMessage => _statusMessage;
  bool get isError => _isError;
  bool get isBusyAny =>
      _isComposing || _isSavingGallery || _isSharing || _isSavingHistory;

  Uint8List get displayBytes =>
      _composedCache[_selectedMode] ??
      segmentationResult.rgbaForegroundPngBytes;

  String get modeSummaryLabel =>
      strokeCount > 0 ? 'Mode: Rect + $strokeCount Kuas' : 'Mode: Rect';

  static String backgroundModeLabel(BackgroundMode mode) {
    return switch (mode) {
      BackgroundMode.transparent => 'Transparan',
      BackgroundMode.solidWhite => 'Putih',
      BackgroundMode.solidBlack => 'Hitam',
      BackgroundMode.solidTeal => 'Teal Lembut',
      BackgroundMode.lightBlur => 'Blur Ringan',
    };
  }

  static String backgroundModeShortLabel(BackgroundMode mode) {
    return switch (mode) {
      BackgroundMode.transparent => 'PNG',
      BackgroundMode.solidWhite => 'Putih',
      BackgroundMode.solidBlack => 'Hitam',
      BackgroundMode.solidTeal => 'Teal',
      BackgroundMode.lightBlur => 'Blur',
    };
  }

  void clearStatus() {
    if (_statusMessage != null) {
      _statusMessage = null;
      _isError = false;
      notifyListeners();
    }
  }

  Future<void> selectBackgroundMode(BackgroundMode mode) async {
    if (_selectedMode == mode || _isComposing) return;
    HapticFeedback.selectionClick();
    _selectedMode = mode;
    _statusMessage = null;
    _isError = false;

    if (_composedCache.containsKey(mode)) {
      notifyListeners();
      return;
    }

    _isComposing = true;
    notifyListeners();
    try {
      final bytes = await _engine.composeBackground(
        originalImageBytes: originalImageBytes,
        segmentationResult: segmentationResult,
        mode: mode,
      );
      _composedCache[mode] = bytes;
    } catch (e) {
      _selectedMode = BackgroundMode.transparent;
      _statusMessage = 'Gagal menerapkan latar belakang: $e';
      _isError = true;
    } finally {
      _isComposing = false;
      notifyListeners();
    }
  }

  Future<bool> saveToGallery() async {
    if (_isSavingGallery || _isComposing) return false;
    _isSavingGallery = true;
    _statusMessage = null;
    _isError = false;
    notifyListeners();

    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final successMessage = await saveImageToDevice(
        pngBytes: displayBytes,
        fileName: 'animask_$timestamp',
      );
      HapticFeedback.selectionClick();
      _statusMessage = successMessage;
      _isError = false;
      return true;
    } on PlatformExportException catch (e) {
      _statusMessage = e.message;
      _isError = true;
      return false;
    } catch (e) {
      _statusMessage = 'Gagal menyimpan gambar: $e';
      _isError = true;
      return false;
    } finally {
      _isSavingGallery = false;
      notifyListeners();
    }
  }

  Future<void> shareResult() async {
    if (_isSharing || _isComposing) return;
    _isSharing = true;
    _statusMessage = null;
    _isError = false;
    notifyListeners();

    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fallbackMessage = await shareImage(
        pngBytes: displayBytes,
        title: title,
        fileName: 'animask_share_$timestamp',
      );
      if (fallbackMessage != null) {
        _statusMessage = fallbackMessage;
        _isError = false;
      }
    } on PlatformExportException catch (e) {
      _statusMessage = e.message;
      _isError = true;
    } catch (e) {
      _statusMessage = 'Gagal membagikan gambar: $e';
      _isError = true;
    } finally {
      _isSharing = false;
      notifyListeners();
    }
  }

  Future<bool> saveToHistory() async {
    if (_isSavingHistory || _isComposing) return false;
    _isSavingHistory = true;
    _statusMessage = null;
    _isError = false;
    notifyListeners();

    try {
      final id = DateTime.now().millisecondsSinceEpoch.toString();
      final thumbBytes = await _createThumbnailBytes(displayBytes, maxSide: 256);
      final persisted = await persistHistoryImages(
        id: id,
        resultBytes: displayBytes,
        thumbnailBytes: thumbBytes,
      );

      final item = HistoryItem(
        id: id,
        title: title,
        sourceLabel: sourceLabel,
        resultImagePath: persisted.resultPath,
        thumbnailImagePath: persisted.thumbnailPath,
        executionTimeMs: segmentationResult.executionTimeMs,
        iterations: config.iterations,
        maxDimension: config.maxDimension,
        createdAt: DateTime.now(),
      );

      await _historyRepository.save(item);
      _historyChangeNotifier.notifyChanged();
      _savedToHistory = true;
      HapticFeedback.selectionClick();
      return true;
    } catch (e) {
      _statusMessage = 'Gagal menyimpan hasil ke riwayat lokal: $e';
      _isError = true;
      return false;
    } finally {
      _isSavingHistory = false;
      notifyListeners();
    }
  }

  Future<Uint8List> _createThumbnailBytes(
    Uint8List pngBytes, {
    required int maxSide,
  }) async {
    final w = segmentationResult.processedWidth;
    final h = segmentationResult.processedHeight;
    final longest = math.max(w, h);
    if (longest <= maxSide || longest <= 0) {
      return pngBytes;
    }

    final scale = maxSide / longest;
    final targetW = math.max(1, (w * scale).round());
    final targetH = math.max(1, (h * scale).round());

    ui.Codec? codec;
    ui.FrameInfo? frame;
    try {
      codec = await ui.instantiateImageCodec(
        pngBytes,
        targetWidth: targetW,
        targetHeight: targetH,
      );
      frame = await codec.getNextFrame();
      final data = await frame.image.toByteData(format: ui.ImageByteFormat.png);
      return data?.buffer.asUint8List() ?? pngBytes;
    } catch (_) {
      return pngBytes;
    } finally {
      frame?.image.dispose();
      codec?.dispose();
    }
  }
}
