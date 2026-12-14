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
- [ ] Gesture Canvas memakai `RepaintBoundary` + `ValueNotifier` (bukan `setState` halaman penuh).
- [ ] Thumbnail gambar di daftar/grid memakai `cacheWidth`.

## Catatan Pengujian
- Sebutkan hasil `flutter analyze`, `flutter test`, atau uji perangkat nyata.
