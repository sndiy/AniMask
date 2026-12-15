import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../domain/contracts/history_repository.dart';
import '../../../domain/models/history_item.dart';
import '../../../domain/models/segmentation_models.dart';
import '../../../stubs/mock_history_repository.dart';
import '../../../stubs/platform/background_runner.dart';
import '../../../stubs/png_encoder.dart';

class PickedEditorInput {
  final Uint8List imageBytes;
  final String title;
  final String sourceLabel;
  final BoundingBoxRect? initialRect;

  const PickedEditorInput({
    required this.imageBytes,
    required this.title,
    required this.sourceLabel,
    this.initialRect,
  });
}

class HomeController extends ChangeNotifier {
  final HistoryRepository _historyRepository;
  final HistoryChangeNotifier _historyChangeNotifier;
  final ImagePicker _imagePicker;

  HomeController({
    required this._historyRepository,
    required this._historyChangeNotifier,
    ImagePicker? imagePicker,
  }) : _imagePicker = imagePicker ?? ImagePicker() {
    _historyChangeNotifier.addListener(loadRecentHistory);
  }

  List<HistoryItem> _recentItems = const [];
  bool _isLoadingHistory = true;
  bool _isBusyPicker = false;
  String? _errorMessage;

  List<HistoryItem> get recentItems => _recentItems;
  HistoryItem? get latestItem =>
      _recentItems.isEmpty ? null : _recentItems.first;
  bool get isLoadingHistory => _isLoadingHistory;
  bool get isBusyPicker => _isBusyPicker;
  String? get errorMessage => _errorMessage;

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<void> loadRecentHistory() async {
    try {
      final items = await _historyRepository.getAll();
      _recentItems = items.take(3).toList(growable: false);
    } catch (_) {
      _recentItems = const [];
    } finally {
      _isLoadingHistory = false;
      notifyListeners();
    }
  }

  bool get isCameraSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<PickedEditorInput?> pickImage(ImageSource source) async {
    if (_isBusyPicker) return null;
    _isBusyPicker = true;
    _errorMessage = null;
    notifyListeners();

    final effectiveSource =
        (source == ImageSource.camera && !isCameraSupported)
            ? ImageSource.gallery
            : source;

    try {
      final XFile? picked = await _imagePicker.pickImage(
        source: effectiveSource,
      );
      if (picked == null) {
        return null;
      }

      final bytes = await picked.readAsBytes();
      if (bytes.isEmpty) {
        _errorMessage = 'Berkas foto kosong atau gagal dibaca.';
        return null;
      }

      final isCamera = effectiveSource == ImageSource.camera;
      final fallbackTitle = isCamera ? 'Foto Kamera' : 'Foto Galeri';
      final rawName = picked.name.trim();
      final title =
          rawName.isNotEmpty
              ? rawName.replaceFirst(RegExp(r'\.[^.]+$'), '')
              : fallbackTitle;

      return PickedEditorInput(
        imageBytes: bytes,
        title: title,
        sourceLabel:
            isCamera
                ? 'Kamera'
                : (kIsWeb
                    ? 'Browser'
                    : (defaultTargetPlatform == TargetPlatform.android ||
                            defaultTargetPlatform == TargetPlatform.iOS)
                        ? 'Galeri'
                        : 'Berkas'),
      );
    } on PlatformException catch (e) {
      final code = e.code.toLowerCase();
      if (code.contains('denied') || code.contains('permission')) {
        _errorMessage =
            effectiveSource == ImageSource.camera
                ? 'Izin kamera ditolak. Aktifkan izin kamera di Pengaturan perangkat untuk mengambil foto.'
                : 'Izin galeri/berkas ditolak. Aktifkan izin penyimpanan di Pengaturan perangkat.';
      } else {
        _errorMessage =
            'Tidak dapat membuka ${effectiveSource == ImageSource.camera ? 'kamera' : 'galeri'}: ${e.message ?? e.code}.';
      }
      return null;
    } on MissingPluginException {
      _errorMessage =
          'Pemilih foto belum didukung di platform ini. Coba gunakan fitur "Coba Sampel Cepat".';
      return null;
    } on UnsupportedError {
      _errorMessage =
          'Sumber foto tidak didukung di platform ini. Coba gunakan fitur "Coba Sampel Cepat".';
      return null;
    } catch (_) {
      _errorMessage =
          'Terjadi kendala saat memilih foto. Silakan coba lagi.';
      return null;
    } finally {
      _isBusyPicker = false;
      notifyListeners();
    }
  }

  /// Memuat 1 sampel hewan cepat: mencoba membaca `assets/dataset/manifest.json`
  /// milik Anggota 3 bila sudah tersedia, atau membuat citra sampel sintetis
  /// kucing di Background Isolate sebagai fallback aman.
  Future<PickedEditorInput?> loadQuickSample() async {
    if (_isBusyPicker) return null;
    _isBusyPicker = true;
    _errorMessage = null;
    notifyListeners();

    try {
      try {
        final manifestJson = await rootBundle.loadString(
          'assets/dataset/manifest.json',
        );
        final decoded = jsonDecode(manifestJson);
        if (decoded is Map<String, dynamic>) {
          final samples = decoded['samples'];
          if (samples is List && samples.isNotEmpty) {
            final first = samples.first;
            if (first is Map<String, dynamic>) {
              final assetPath = first['imageAssetPath'] as String?;
              final name = first['name'] as String?;
              final rectMap = first['defaultRect'] as Map<String, dynamic>?;
              if (assetPath != null && assetPath.isNotEmpty) {
                final data = await rootBundle.load(assetPath);
                BoundingBoxRect? rect;
                if (rectMap != null) {
                  rect = BoundingBoxRect(
                    left: (rectMap['left'] as num?)?.toDouble() ?? 0.15,
                    top: (rectMap['top'] as num?)?.toDouble() ?? 0.12,
                    right: (rectMap['right'] as num?)?.toDouble() ?? 0.85,
                    bottom: (rectMap['bottom'] as num?)?.toDouble() ?? 0.90,
                  );
                }
                return PickedEditorInput(
                  imageBytes: data.buffer.asUint8List(),
                  title: name ?? 'Sampel Oxford-IIIT Pet',
                  sourceLabel: 'Sampel Dataset',
                  initialRect: rect,
                );
              }
            }
          }
        }
      } catch (_) {
        // Dataset Anggota 3 belum tersedia; lanjut ke sampel sintetis di bawah.
      }

      final sampleBytes = await runInBackground(() => generateSampleAnimalPng());
      return PickedEditorInput(
        imageBytes: sampleBytes,
        title: 'Kucing Sampel Cepat',
        sourceLabel: 'Sampel Cepat',
        initialRect: const BoundingBoxRect(
          left: 0.27,
          top: 0.12,
          right: 0.74,
          bottom: 0.90,
        ),
      );
    } catch (_) {
      _errorMessage = 'Gagal memuat sampel cepat.';
      return null;
    } finally {
      _isBusyPicker = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _historyChangeNotifier.removeListener(loadRecentHistory);
    super.dispose();
  }
}
