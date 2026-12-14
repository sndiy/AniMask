# GitHub Copilot Instructions — AniMask

Selalu baca `AGENTS.md` dan dokumen terkait di `docs/` sebelum menyarankan atau mengubah kode.

Aturan wajib untuk setiap saran kode di proyek **AniMask**:
- **Scope:** Flutter Material 3 Multi-Platform (Android, iOS, Desktop, Web) + `opencv_dart` on-device (native IO), fokus murni algoritma **GrabCut** (`GC_INIT_WITH_RECT` & `GC_INIT_WITH_MASK`) + Evaluasi metrik (IoU, Dice, Precision, Recall, Pixel Accuracy, Time) dengan ground truth trimap Oxford-IIIT Pet (`1=FG, 2=BG, 3=Ignore`). Tidak ada metode lain, tidak ada backend, tidak ada Dark Mode.
- **Stack:** Hanya gunakan `provider`, `shared_preferences`, `path_provider`, `image_picker`, `gal`, `share_plus`, `opencv_dart`.
- **UI Tokens:** Selalu gunakan `AppColors`, `AppTheme`, dan `AppSpacing` sesuai `docs/02-DESIGN_SYSTEM.md` (*Clean Studio Light + Dark Hero Contrast*: `#F8FAFC`, `#FFFFFF`, Hero/Pill gelap `#0F172A`, Teal `#0D9488`/`#2DD4BF`, tombol pil `999dp`, 3 tab dengan ikon tengah **Evaluasi** menonjol). Jangan hardcode `Color(0x...)` di layar fitur. Boleh `HapticFeedback.selectionClick()` & `AnimatedSwitcher` `<=150ms`.
- **Anti-Lag HP Low-Mid Range:**
  - Wajib downscale gambar (512px default / 640px) sebelum GrabCut.
  - Wajib jalankan OpenCV dan kalkulasi evaluasi di Background Isolate.
  - Wajib `dispose()` semua `cv.Mat` di `try/finally`.
  - Wajib `RepaintBoundary` + `ValueNotifier` untuk gesture Canvas (tanpa `setState` full page).
  - Dilarang `BackdropFilter`, live blur, shadow berat, atau gambar daftar tanpa `cacheWidth`.
- **Ownership:** Jangan ubah kontrak `lib/domain/` atau file di luar folder peran yang diminta (`docs/03-ARCHITECTURE.md`, `docs/05-TEAM_WORKFLOW.md`).
- **Auto Git & PR:** Jangan bekerja langsung di `main`/`dev`. Setelah pekerjaan selesai dan lulus `flutter analyze`, otomatis buat branch `feat/<peran>-<fitur>`, commit konvensional, `git pull --rebase origin dev`, `git push -u origin <branch>`, dan buat/update PR ke `dev` via `gh pr create` (atau link Compare/PR 1-klik jika `gh` belum login), sesuai `AGENTS.md` Bagian 8.
- **Anti-Halusinasi:** Dilarang menebak API `opencv_dart`/package atau nama simbol tanpa membaca definisinya; wajib verifikasi dengan `flutter analyze`/`flutter test` sebelum mengklaim selesai; dilarang memalsukan metrik PCD/CSV; berhenti dan tanya pengguna bila ragu atau butuh ubah kontrak `lib/domain/`.
- **Multi-Platform & Build Matrix (Anti-Statis):** Layout wajib responsif (`LayoutBuilder`, `ConstrainedBox`, dukung *touch* + *mouse/trackpad*); dilarang impor `dart:io`/`opencv_dart` langsung di `lib/domain/` atau `lib/ui/` (gunakan `Uint8List`, `kIsWeb`, & conditional imports dengan fallback aman di Web/Desktop). Dukung testing & build Debug/Release untuk Android, iOS, Desktop, dan Web sesuai `AGENTS.md` Bagian 10.
