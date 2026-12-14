## Ringkasan Perubahan
- Jelaskan perubahan yang dilakukan secara singkat.

## Peran & Folder yang Dimodifikasi
- [ ] **Anggota 1 (Core CV):** `lib/core/cv/`
- [ ] **Anggota 2 (UI/UX & Canvas):** `lib/ui/theme/`, `lib/ui/components/`, `lib/ui/screens/home/`, `editor/`, `result/`
- [ ] **Anggota 3 (Dataset, Evaluasi & Riwayat):** `lib/core/evaluation/`, `lib/data/`, `lib/ui/screens/evaluation/`, `history/`, `assets/dataset/`, `scripts/`
- [ ] **Shared Contract (`lib/domain/`)** *(hanya jika sudah disetujui semua anggota)*

## Checklist Kualitas & Anti-Lag
- [ ] `flutter analyze` bebas error dan bebas warning baru.
- [ ] Tidak ada file milik peran lain atau `lib/domain/` yang berubah tanpa izin.
- [ ] Tidak ada warna Hex hardcoded di layar UI (semua dari `AppColors`).
- [ ] Tidak ada `BackdropFilter`, live blur, shadow berlapis, atau animasi berat.
- [ ] Semua `cv.Mat` di-`dispose()` dalam blok `try/finally` dan proses CV/metrik berjalan di Background Isolate.
- [ ] Gesture Canvas memakai `RepaintBoundary` + `ValueNotifier` (bukan `setState` halaman penuh) dan mendukung sentuhan + *mouse/trackpad*.
- [ ] Thumbnail gambar di daftar/grid memakai `cacheWidth`.
- [ ] Bebas impor `dart:io` / `opencv_dart` langsung di `lib/domain/` & `lib/ui/` (memakai `Uint8List`, `kIsWeb`, & conditional imports dengan fallback aman di Web/Desktop).
- [ ] Layout responsif (memakai `LayoutBuilder`/`ConstrainedBox`, aman saat *window resize* di Desktop/Browser, tanpa hardcode ukuran layar HP).
- [ ] Lolos test & build Debug/Release target platform yang diuji pada OS host.

## Catatan Pengujian
- Sebutkan hasil `flutter analyze`, `flutter test`, atau uji perangkat nyata.
