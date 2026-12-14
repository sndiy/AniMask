# 03 — Arsitektur Aplikasi & Kontrak Interface

Dokumen ini mendefinisikan struktur folder, alur data, kontrak interface (`lib/domain/`), dan strategi pengembangan paralel agar kode 3 anggota tim dapat langsung digabung tanpa konflik.

---

## 1. Pola Arsitektur (Clean Layered Light)

Aplikasi menggunakan arsitektur berlapis yang sederhana dan ringan:

```text
UI Layer (Screens & Reusable Widgets)
   │  membaca state & memicu aksi
   ▼
State Layer (Provider / ChangeNotifier)
   │  memanggil kontrak abstrak (dependency inversion)
   ▼
Domain Layer (lib/domain/ — Model & Interface Terkunci)
   ▲  diimplementasikan oleh
   │
Core & Data Layer (OpenCV Isolate, Evaluation Engine, Local Storage)
```

### Alur Data Segmentasi & Evaluasi
```mermaid
flowchart TD
    A["Input Gambar (Kamera / Galeri / Dataset)"] --> B["UI Editor / Lab Evaluasi"]
    B --> C["Provider Controller"]
    C --> D["Kontrak GrabCutEngine (lib/domain)"]
    D --> E["Background Isolate (Downscale 512px/640px)"]
    E --> F["opencv_dart: cv.grabCut (RECT / MASK)"]
    F --> G["Dispose cv.Mat di try/finally"]
    G --> H["SegmentationResult (Mask Biner + RGBA + Waktu ms)"]
    H --> I["Result Screen / Evaluation Engine / History Repo"]
```

---

## 2. Struktur Folder `lib/` & Kepemilikan

```text
AniMask/
├── assets/
│   └── dataset/                         # [Anggota 3] 20-30 gambar + trimap + manifest.json
├── scripts/                             # [Anggota 3] Skrip Python kurasi subset dataset
└── lib/
    ├── main.dart                        # [Anggota 2 - Lead] Entry point & MultiProvider setup
    ├── app.dart                         # [Anggota 2 - Lead] MaterialApp + AppTheme + BottomNav
    │
    ├── domain/                          # [SHARED CONTRACT — DIKUNCI HARI 1]
    │   ├── models/
    │   │   ├── segmentation_models.dart # BoundingBoxRect, BrushStroke, SegmentationConfig, Result
    │   │   ├── evaluation_models.dart   # PetSample, EvaluationMetrics, BatchEvaluationSummary
    │   │   └── history_item.dart        # HistoryItem
    │   └── contracts/
    │       ├── grabcut_engine.dart      # Abstract GrabCutEngine
    │       ├── evaluation_engine.dart   # Abstract EvaluationEngine
    │       └── history_repository.dart  # Abstract HistoryRepository
    │
    ├── core/
    │   ├── cv/                          # [Anggota 1] Implementasi OpenCV & Mock
    │   │   ├── opencv_grabcut_engine.dart
    │   │   ├── mock_grabcut_engine.dart
    │   │   ├── grabcut_isolate_worker.dart
    │   │   └── image_compositor.dart    # Komposisi PNG transparan, solid color, blur 1x
    │   └── evaluation/                  # [Anggota 3] Kalkulasi metrik PCD & CSV
    │       ├── trimap_parser.dart
    │       ├── metrics_calculator.dart
    │       └── csv_exporter.dart
    │
    ├── data/                            # [Anggota 3] Dataset & Penyimpanan Lokal
    │   ├── dataset/
    │   │   └── pet_dataset_loader.dart
    │   └── history/
    │       └── local_history_repository.dart
    │
    └── ui/                              # [Anggota 2 & 3 sesuai layar]
        ├── theme/                       # [Anggota 2] AppColors, AppSpacing, AppTheme
        ├── components/                  # [Anggota 2] PrimaryButton, MetricBadge, Checkerboard, dll.
        └── screens/
            ├── home/                    # [Anggota 2] HomeScreen + HomeController
            ├── editor/                  # [Anggota 2] EditorScreen + Canvas + EditorController
            ├── result/                  # [Anggota 2] ResultScreen + ResultController
            ├── evaluation/              # [Anggota 3] EvaluationScreen + EvaluationController
            └── history/                 # [Anggota 3] HistoryScreen + HistoryController
```

---

## 3. Kontrak Interface Terkunci (`lib/domain/`)

Kontrak di bawah ini **wajib dibuat pada Hari 1** sebelum pengembangan paralel dimulai. Semua koordinat `BoundingBoxRect` dan titik `BrushStroke` menggunakan **koordinat ternormalisasi (`0.0` s/d `1.0`)** relatif terhadap lebar dan tinggi gambar asli, sehingga tetap akurat saat gambar di-downscale ke `512px` atau `640px` maupun saat ditampilkan di ukuran layar HP yang berbeda-beda.

### A. `lib/domain/models/segmentation_models.dart`
```dart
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
  final int iterations;   // 1, 3 (default), atau 5

  const SegmentationConfig({
    this.maxDimension = 512,
    this.iterations = 3,
  });
}

class SegmentationResult {
  final Uint8List rgbaForegroundPngBytes; // PNG hasil potongan latar transparan
  final Uint8List binaryMaskBytes;        // 1 byte per pixel (0 = BG, 255 = FG)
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
```

### B. `lib/domain/contracts/grabcut_engine.dart`
```dart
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
```

### C. `lib/domain/models/evaluation_models.dart` & `contracts/evaluation_engine.dart`
```dart
import 'dart:typed_data';
import 'segmentation_models.dart';

enum SampleDifficulty { easy, medium, hard }

class PetSample {
  final String id;
  final String name;
  final String species; // 'cat' atau 'dog'
  final SampleDifficulty difficulty;
  final String imageAssetPath;
  final String trimapAssetPath;
  final BoundingBoxRect defaultRect;

  const PetSample({
    required this.id,
    required this.name,
    required this.species,
    required this.difficulty,
    required this.imageAssetPath,
    required this.trimapAssetPath,
    required this.defaultRect,
  });
}

class EvaluationMetrics {
  final String sampleId;
  final double iou;
  final double diceScore;
  final double precision;
  final double recall;
  final double pixelAccuracy;
  final int executionTimeMs;
  final int iterations;
  final int maxDimension;
  final Uint8List? errorOverlayPngBytes; // TP=Hijau, FP=Merah, FN=Biru

  const EvaluationMetrics({
    required this.sampleId,
    required this.iou,
    required this.diceScore,
    required this.precision,
    required this.recall,
    required this.pixelAccuracy,
    required this.executionTimeMs,
    required this.iterations,
    required this.maxDimension,
    this.errorOverlayPngBytes,
  });
}

abstract class EvaluationEngine {
  Future<EvaluationMetrics> evaluateSample({
    required PetSample sample,
    required SegmentationResult prediction,
    required int iterations,
    required int maxDimension,
    bool generateOverlay = true,
  });

  Future<String> exportResultsToCsv(List<EvaluationMetrics> results);
}
```

### D. `lib/domain/models/history_item.dart` & `contracts/history_repository.dart`
```dart
class HistoryItem {
  final String id;
  final String title;
  final String sourceLabel; // 'Kamera' atau 'Galeri'
  final String resultImagePath;
  final String thumbnailImagePath;
  final int executionTimeMs;
  final int iterations;
  final int maxDimension;
  final DateTime createdAt;

  const HistoryItem({
    required this.id,
    required this.title,
    required this.sourceLabel,
    required this.resultImagePath,
    required this.thumbnailImagePath,
    required this.executionTimeMs,
    required this.iterations,
    required this.maxDimension,
    required this.createdAt,
  });
}

abstract class HistoryRepository {
  Future<List<HistoryItem>> getAll();
  Future<void> save(HistoryItem item);
  Future<void> delete(String id);
  Future<void> clearAll();
}
```

---

## 4. Strategi Pengembangan Paralel (`MockGrabCutEngine`)

Agar Anggota 2 (UI/Canvas) dan Anggota 3 (Evaluation Lab) tidak perlu menunggu `opencv_dart` selesai dirakit oleh Anggota 1:
- `MockGrabCutEngine` mengimplementasikan `GrabCutEngine` dengan menghasilkan mask berbentuk elips di dalam `BoundingBoxRect` (+ simulasi pengaruh stroke) secara instan dalam `< 50 ms`.
- Pada Hari 1–4, `main.dart` bisa menyuntikkan `MockGrabCutEngine` saat pengembangan UI/Evaluasi, lalu pada Hari 5 cukup mengganti 1 baris dependency injection di `main.dart` menjadi `OpenCvGrabCutEngine()`.

---

## 5. Standar Wajib Memori & Isolate

1. **Isolate Boundary:** Karena `cv.Mat` adalah pointer native C++, `cv.Mat` **tidak boleh** dikirim melintasi Isolate. Yang dikirim ke Isolate dan keluar dari Isolate hanyalah `Uint8List` (bytes gambar/mask) serta tipe primitif Dart (`int`, `double`, `String`).
2. **Try-Finally Dispose:**
   ```dart
   cv.Mat? srcMat;
   cv.Mat? maskMat;
   cv.Mat? bgdModel;
   cv.Mat? fgdModel;
   try {
     // inisialisasi & cv.grabCut(...)
   } finally {
     srcMat?.dispose();
     maskMat?.dispose();
     bgdModel?.dispose();
     fgdModel?.dispose();
   }
   ```
3. **Batas Ukuran File Riwayat:** Gambar hasil disimpan sebagai PNG terkompresi di `getApplicationDocumentsDirectory()/animask_history/`, disertai thumbnail max `256px` agar layar Riwayat selalu ringan.

---

## 6. Kompatibilitas Multi-Platform & Conditional Imports

Agar aplikasi dapat dijalankan, diuji, dan di-build (**Debug & Release**) di **Android, iOS, Desktop (Windows/macOS/Linux), dan Web (Browser)**:

1. **Bebas `dart:io` & `dart:ffi` di `lib/domain/` dan `lib/ui/`:**
   - Domain dan UI hanya memproses data citra dalam bentuk `Uint8List` (`Image.memory`) atau asset path (`Image.asset`), serta mengecek platform hanya via `kIsWeb` dan `defaultTargetPlatform` (`package:flutter/foundation.dart`).
   - Untuk menampilkan item dari `HistoryItem`, gunakan helper/widget platform-safe (misal `PlatformImageView`) yang memisahkan `dart:io` (`Image.file`) dan Web/memori (`Image.memory` / data URI) melalui **conditional import**:
     ```dart
     import 'platform_image_stub.dart'
         if (dart.library.io) 'platform_image_io.dart'
         if (dart.library.html) 'platform_image_web.dart';
     ```
2. **Factory Kondisional untuk `GrabCutEngine` & `HistoryRepository`:**
   - **IO Platforms (Android, iOS, Windows, macOS, Linux):** Menggunakan `OpenCvGrabCutEngine` (`opencv_dart` FFI di Background Isolate) dan `LocalHistoryRepository` (`path_provider` + `shared_preferences`).
   - **Web Platform (Browser):** Menggunakan `WebMockGrabCutEngine` (menampilkan banner jelas **`Mode Simulasi Web (Mock)`** agar UI responsif dapat diuji di browser tanpa FFI crash) dan `WebHistoryRepository` (metadata `shared_preferences` / memori).
3. **Fallback Aman Plugin Eksternal di Desktop & Web:**
   - **Kamera (`image_picker`):** Pada Desktop/Browser yang tidak mendukung kamera langsung, tombol *Ambil dari Kamera* menampilkan pesan ramah atau otomatis mengarahkan ke *Pilih File/Galeri* tanpa `MissingPluginException`.
   - **Simpan & Share (`gal`, `share_plus`):** Bungkus dengan deteksi platform & `try/catch` (di Desktop/Web sediakan fallback simpan ke folder Downloads/unduh browser atau salin/ekspor file).
4. **Target Testing & Build Matrix:**
   - Unit/Widget Test: `flutter test`
   - Web (Browser): `flutter run -d chrome`, `flutter build web --release`
   - Desktop: `flutter build windows --debug` / `--release` (di Windows), `macos` (di macOS), `linux` (di Linux)
   - Android: `flutter build apk --debug`, `flutter build apk --release --split-per-abi`
   - iOS (di macOS + Xcode): `flutter build ios --debug --no-codesign`, `flutter build ios --release --no-codesign`
