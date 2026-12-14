# 06 — AI Prompt Kit (Untuk AI Agent & AI Chat)

Gunakan panduan dan template di bawah ini agar AI (baik **Antigravity / Cursor / Copilot** di IDE maupun **ChatGPT / Claude / Gemini** di browser) menghasilkan kode yang seragam 100% dengan arsitektur dan desain **AniMask**.

---

## 1. Cara Pakai Berdasarkan Jenis AI

### A. Jika Menggunakan AI Agent di IDE (Antigravity, Cursor, Copilot)
AI Agent sudah otomatis membaca `AGENTS.md`, `.agents/rules/animask-rules.md`, `.cursorrules`, atau `.github/copilot-instructions.md`. Anda cukup menyebutkan file `docs/` yang relevan dan tugas spesifik peran Anda.

### B. Jika Menggunakan AI Chat Web (ChatGPT, Claude, Gemini)
AI Chat web tidak melihat isi folder lokal secara otomatis. **Selalu tempelkan konteks berikut pada awal percakapan baru:**
1. Salin isi `AGENTS.md` dan `docs/03-ARCHITECTURE.md` (bagian kontrak `lib/domain/`).
2. Jika mengerjakan UI, tempelkan juga `docs/02-DESIGN_SYSTEM.md`.
3. Jika mengerjakan CV/Evaluasi, tempelkan juga `docs/04-ALGORITHM_EVALUATION.md`.

### C. Pengunci Anti-Halusinasi (Tempel di Awal Chat AI Web)
Jika memakai AI Chat di browser (yang tidak bisa melihat `.pub-cache` atau menjalankan `flutter analyze` sendiri), selalu sertakan aturan tambahan ini:
```text
ATURAN ANTI-HALUSINASI:
- Jangan mengarang nama class, enum, atau parameter opencv_dart/Flutter jika kamu tidak yakin 100% dari versi terbaru; tandai dengan [PERLU CEK IDE] atau minta saya mengirimkan isi file definisi paketnya terlebih dahulu.
- Jangan mengarang isi file proyek yang belum saya kirimkan; minta saya paste file terkait jika dibutuhkan.
- Jangan memalsukan angka metrik evaluasi (IoU, Dice, Accuracy, ms) atau hasil CSV.
- Jika ada hal yang tidak pasti atau ambigu, berhenti dan tanyakan ke saya sebelum menulis kode.
```

---

## 2. Template Prompt Siap Copy-Paste

### Template 1: Setup Awal & Kunci Kontrak (Hari 1 — Lead)
```text
Baca AGENTS.md, docs/01-PRD.md, docs/02-DESIGN_SYSTEM.md, dan docs/03-ARCHITECTURE.md.
Tugas:
1. Buat struktur file kontrak di lib/domain/ persis seperti spesifikasi di docs/03-ARCHITECTURE.md.
2. Buat file tema di lib/ui/theme/ (app_colors.dart, app_spacing.dart, app_theme.dart) sesuai semua Hex token (termasuk surfaceDark #0F172A, primary #0D9488, primaryBright #2DD4BF), radius lembut (24/20/16/14/10/999dp), dan tipografi di docs/02-DESIGN_SYSTEM.md.
3. Buat komponen reusable di lib/ui/components/ (PillButton, CircleIconButton, MiniMetricCard, MetricPillBadge, ProcessingStepSheet, SavedConfirmationSheet, CheckerboardBackground, EmptyStateWidget, BottomNavBarWithCenterAccent).
Pastikan tidak ada BackdropFilter, shadow tebal, atau warna hardcoded di luar app_colors.dart. Jalankan flutter analyze setelah selesai.
```

---

### Template 2: Anggota 1 — Core CV Engine (`lib/core/cv/`)
```text
Baca AGENTS.md, docs/03-ARCHITECTURE.md, dan docs/04-ALGORITHM_EVALUATION.md.
Saya berperan sebagai Anggota 1 (Core CV Engineer) dan hanya boleh mengedit folder lib/core/cv/.
Tugas:
Implementasikan OpenCvGrabCutEngine dan MockGrabCutEngine yang mengimplementasikan abstract class GrabCutEngine di lib/domain/contracts/grabcut_engine.dart.
Syarat wajib:
- Downscale gambar input secara proporsional ke maxDimension (512 atau 640px) dengan cv.INTER_AREA.
- Jalankan seluruh proses cv.grabCut dan komposisi piksel di Background Isolate (hanya kirim Uint8List dan tipe primitif melintasi isolate).
- Konversi bounding box ternormalisasi (0.0..1.0) dengan clamp aman (>=1px dari tepi).
- Dukung GC_INIT_WITH_RECT dan GC_INIT_WITH_MASK (Foreground=GC_FGD, Background=GC_BGD).
- Wajib memanggil .dispose() untuk setiap cv.Mat di dalam blok try/finally agar tidak ada memory leak.
- Catat waktu eksekusi murni algoritma dengan Stopwatch dalam milidetik.
```

---

### Template 3: Anggota 2 — UI/UX & Interactive Canvas (`lib/ui/screens/home|editor|result/`)
```text
Baca AGENTS.md, docs/01-PRD.md, docs/02-DESIGN_SYSTEM.md, dan docs/03-ARCHITECTURE.md.
Saya berperan sebagai Anggota 2 (UI/UX & Interactive Canvas) dan hanya boleh mengedit lib/ui/theme/, lib/ui/components/, serta lib/ui/screens/home/, editor/, dan result/.
Tugas:
Bangun EditorScreen + EditorController (menggunakan Provider dan kontrak GrabCutEngine dari lib/domain/).
Syarat wajib desain & anti-lag untuk HP kelas menengah ke bawah:
- Gunakan hanya warna dari AppColors (Clean Studio Light + Hero/Pill gelap #0F172A + Teal #0D9488/#2DD4BF), tanpa BackdropFilter atau live blur.
- Pisahkan widget gambar dasar dengan RepaintBoundary, dan render Bounding Box bergaya corner brackets + coretan kuas FG/BG pada CustomPainter terpisah yang mendengarkan ValueNotifier (dilarang setState halaman penuh saat onPanUpdate).
- Konversikan koordinat sentuhan layar ke koordinat ternormalisasi (0.0..1.0) relatif terhadap area gambar yang tampil (BoxFit.contain).
- Gunakan floating control card membulat (20dp) di bawah kanvas dengan pilihan mode (Kotak, + Hewan, - Latar), ukuran kuas (S/M/L), Undo/Reset, Iterasi (1/3/5), Resolusi (512/640), toggle Before/After, HapticFeedback.selectionClick() ringan, serta ProcessingStepSheet saat GrabCut berjalan di Isolate.
```

---

### Template 4: Anggota 3 — Dataset, Evaluation Lab & History (`lib/core/evaluation/`, `lib/data/`, `lib/ui/screens/evaluation|history/`)
```text
Baca AGENTS.md, docs/02-DESIGN_SYSTEM.md, docs/03-ARCHITECTURE.md, dan docs/04-ALGORITHM_EVALUATION.md.
Saya berperan sebagai Anggota 3 (Dataset, Evaluation Lab & History) dan hanya boleh mengedit lib/core/evaluation/, lib/data/, lib/ui/screens/evaluation/, dan lib/ui/screens/history/.
Tugas:
Implementasikan TrimapParser, MetricsCalculator, dan CsvExporter sesuai kontrak EvaluationEngine di lib/domain/.
Syarat wajib:
- Trimap Oxford-IIIT Pet di-resize dengan Nearest Neighbor agar nilai 1, 2, 3 tidak tercampur.
- Piksel trimap bernilai 3 (border/unclassified) WAJIB diabaikan (ignore region) dari perhitungan TP, FP, FN, TN.
- Jalankan perhitungan metrik dan pembuatan error overlay PNG (TP=Hijau, FP=Merah, FN=Biru) di Background Isolate agar UI tidak freeze saat Batch Test.
- Header CSV harus persis: sample_id,species,difficulty,iterations,max_dimension,iou,dice_score,precision,recall,pixel_accuracy,execution_time_ms.
- Pada layar History & daftar sampel Evaluasi, wajib gunakan cacheWidth (256) pada widget Image.
```

---

### Template 5: Audit Anti-Lag & Kesesuaian Design System (Sebelum Pull Request)
```text
Lakukan audit kode pada folder fitur saya terhadap aturan di AGENTS.md dan docs/02-DESIGN_SYSTEM.md.
Periksa hal berikut secara spesifik:
1. Apakah ada warna Hex hardcoded di luar AppColors?
2. Apakah ada BackdropFilter, ImageFilter.blur di widget UI, BoxShadow tebal, atau animasi berat?
3. Apakah ada pemanggilan cv.grabCut atau looping piksel berat yang masih berjalan di UI thread (tanpa Isolate)?
4. Apakah semua cv.Mat sudah di-dispose() dalam try/finally?
5. Apakah gesture Canvas memakai RepaintBoundary + ValueNotifier (bukan setState full page)?
6. Apakah semua thumbnail list/grid memakai cacheWidth?
Laporkan daftar temuan beserta file dan barisnya jika ada pelanggaran, dan perbaiki tanpa mengubah file di luar folder peran saya.
```

---

### Template 6: Auto-Ship (Verifikasi, Commit, Push & Buat/Update PR Otomatis)
```text
Selesaikan dan kirim perubahan saya sesuai protokol Bagian 8 di AGENTS.md:
1. Pastikan saya tidak berada di branch main/dev (jika iya, buatkan branch feat/<peran>-<fitur>).
2. Jalankan flutter analyze (dan test relevan jika ada) serta cek git diff --name-only untuk memastikan hanya folder peran saya yang berubah.
3. Commit perubahan dengan pesan Conventional Commit yang jelas.
4. Sync dengan origin/dev menggunakan git pull --rebase origin dev, lalu push ke origin.
5. Buat atau perbarui Pull Request ke branch dev menggunakan template .github/pull_request_template.md (via gh pr create jika tersedia, atau berikan link Compare/PR 1-klik beserta judul & isi PR).
```

---

### Template 7: Auto-Sync (Ambil Update Terbaru dari Anggota Tim)
```text
Tarik update terbaru dari tim sesuai Bagian 8 Tahap 5 di AGENTS.md:
1. Jika ada perubahan lokal yang belum di-commit, amankan dengan git stash.
2. Jalankan git fetch origin dan sinkronkan branch kerja saya dengan origin/dev terbaru.
3. Kembalikan stash bila ada, jalankan flutter pub get jika pubspec.yaml berubah, lalu laporkan ringkasan file apa saja yang baru masuk dari anggota lain.
```
