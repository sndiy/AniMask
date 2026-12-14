---
trigger: always_on
---

# AniMask — Project Rules (Antigravity)

Seluruh instruksi utama proyek berada di `AGENTS.md` (root) dan folder `docs/`. Wajib patuhi ringkasan aturan berikut setiap kali menghasilkan atau mengubah kode:

1. **Baca Konteks Sebelum Ngoding:** Selalu rujuk `AGENTS.md`, `docs/01-PRD.md`, `docs/02-DESIGN_SYSTEM.md`, `docs/03-ARCHITECTURE.md`, dan `docs/04-ALGORITHM_EVALUATION.md`.
2. **Scope Terkunci (7 Hari):** Fokus **murni algoritma GrabCut** (`opencv_dart`) dengan `GC_INIT_WITH_RECT` dan `GC_INIT_WITH_MASK`. Dilarang menambah Otsu, K-Means, Watershed, backend, login, atau Dark Mode.
3. **Stack Terkunci:** Flutter Material 3 multi-platform (**Android, iOS, Desktop, Web**), `opencv_dart` (IO/Native), `provider`, `shared_preferences`, `path_provider`, `image_picker`, `gal`, `share_plus`. Dilarang menambah `lottie`, `rive`, `riverpod`, `bloc`, atau `build_runner`.
4. **Wajib Anti-Lag (Low-End Device):**
   - Downscale gambar maks **512px** (default) atau **640px** sebelum GrabCut.
   - Jalankan `cv.grabCut` & kalkulasi metrik evaluasi di **Background Isolate**.
   - Wajib `dispose()` semua `cv.Mat` di blok `try/finally`.
   - Pisahkan layer foto & coretan Canvas dengan `RepaintBoundary` + `ValueNotifier` (dilarang `setState` halaman penuh saat drag/brush).
   - Dilarang `BackdropFilter`, live blur, shadow tebal, atau gambar tanpa `cacheWidth` di daftar/grid.
5. **Design System:** Gunakan **Clean Studio Light + Dark Hero Contrast** (`#F8FAFC`, `#FFFFFF`, Hero/Pill gelap `#0F172A`, Teal `#0D9488` / `#2DD4BF`, radius lembut `16–24dp`, tombol pil `999dp`, navigasi 3 tab dengan ikon tengah **Evaluasi** menonjol). Boleh pakai `HapticFeedback.selectionClick()` & `AnimatedSwitcher` `<=150ms`, tapi tetap nol `BackdropFilter`/shadow tebal. Dilarang hardcode hex warna di widget screen.
6. **Kontrak & Batas Folder:** Jangan ubah `lib/domain/` atau folder milik peran lain tanpa instruksi eksplisit pengguna.
7. **Auto Git & Pull Request (Otomatis oleh AI Agent):**
   - Sebelum mengedit kode, pastikan tidak bekerja di `main`/`dev` — otomatis buat branch `feat/<peran>-<fitur>` dari `dev` terbaru.
   - Dilarang push langsung ke `main` atau `push --force` ke `main`/`dev`.
   - Setelah tugas selesai dan lulus `flutter analyze` (serta cek `git diff --name-only`), **otomatis** jalankan `git commit` konvensional, `git fetch origin; git pull --rebase origin dev`, `git push -u origin <branch>`, dan buat/update PR ke `dev` via `gh pr create` (atau tampilkan link 1-klik Compare/PR jika `gh` belum terpasang/login). Ikuti detail di `AGENTS.md` Bagian 8.
8. **Anti-Halusinasi (Wajib):**
   - Jangan menebak API `opencv_dart`/package dari ingatan — cek source paket terpasang & verifikasi lewat `flutter analyze`.
   - Selalu baca file target (`lib/domain/`, `pubspec.yaml`, `manifest.json`) sebelum mengimpor atau menyebut simbolnya.
   - Jangan mengklaim berhasil/lulus tanpa benar-benar menjalankan `flutter analyze`/`flutter test` setelah edit terakhir; nyatakan jujur jika belum diuji di HP fisik.
   - Dilarang memalsukan metrik PCD (`IoU`, `Dice`, CSV) atau menyembunyikan status `MockGrabCutEngine`. Jika ragu atau terblokir error native, berhenti dan tanya pengguna.
9. **Multi-Platform, Responsif & Build Debug/Release (Anti-Statis):**
   - Wajib mendukung **Android, iOS, Desktop (Windows/macOS/Linux), dan Browser (Web)** — jangan hardcode ukuran layar HP; gunakan `LayoutBuilder`, `ConstrainedBox`, dan dukung input sentuhan + *mouse/trackpad* (`MouseRegion`).
   - Dilarang mengimpor `dart:io` atau `opencv_dart` langsung di `lib/domain/` atau `lib/ui/`; gunakan `Uint8List`, `kIsWeb`/`defaultTargetPlatform`, conditional imports, serta fallback aman Web/Desktop (`Mode Simulasi Web (Mock)` di browser).
   - Verifikasi `flutter analyze`, `flutter test`, serta build Debug & Release untuk target yang tersedia di OS host (dan laporkan jujur jika target seperti iOS butuh macOS). Ikuti `AGENTS.md` Bagian 10.
