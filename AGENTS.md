# AGENTS.md — Aturan Master AI Agent & AI Chat Proyek AniMask

Dokumen ini adalah **aturan wajib (Single Source of Truth)** bagi seluruh AI Agent (Antigravity, Cursor, Copilot) dan AI Chat yang membantu pengembangan aplikasi **AniMask**. Setiap kode, desain UI, atau saran arsitektur **TIDAK BOLEH** menyimpang dari dokumen ini dan folder `docs/`.

---

## 1. Identitas & Visi Proyek

- **Nama Aplikasi:** `AniMask`
- **Judul Proposal:** *Implementasi dan Evaluasi Algoritma GrabCut untuk Segmentasi Citra Hewan Berbasis Aplikasi Mobile Menggunakan OpenCV*
- **Konteks:** Proyek kolaborasi 3 orang untuk mata kuliah Pemrograman Mobile & Pengolahan Citra Digital (PCD), dengan target **siap produksi dalam 7 hari**.
- **Fokus Algoritma:** **MURNI GrabCut** (`cv.grabCut` OpenCV) dengan 2 tahap interaksi:
  1. `GC_INIT_WITH_RECT` (seleksi awal Bounding Box).
  2. `GC_INIT_WITH_MASK` (refinement kuas Foreground/Background).
- **DILARANG:** Mengimplementasikan algoritma lain (Otsu Thresholding, K-Means, Watershed, Deep Learning/TFLite, atau backend server) kecuali diminta secara eksplisit oleh tim setelah mengubah PRD.

---

## 2. Dokumen Rujukan Wajib

Sebelum menulis atau memodifikasi kode, baca dokumen sumber kebenaran berikut:
1. `docs/01-PRD.md` — Scope fitur, acceptance criteria, dan **Non-Goals**.
2. `docs/02-DESIGN_SYSTEM.md` — Warna Hex, tipografi, spacing, komponen, dan wireframe layar.
3. `docs/03-ARCHITECTURE.md` — Struktur folder, arsitektur lapis, dan kontrak `lib/domain/`.
4. `docs/04-ALGORITHM_EVALUATION.md` — Pipeline GrabCut, aturan trimap (`1/2/3`), dan rumus metrik evaluasi.
5. `docs/05-TEAM_WORKFLOW.md` — Kepemilikan folder dan alur Git.

---

## 3. Tech Stack Terkunci

Jangan mengganti atau menambah library di luar daftar ini tanpa persetujuan Repo Lead:
- **Flutter** (Dart, Material 3, multi-platform: Android `minSdk 24`, iOS, Desktop Windows/macOS/Linux, dan Web/Browser).
- **OpenCV:** `opencv_dart` (on-device FFI C++ untuk Android, iOS, & Desktop; dengan fallback `WebMockGrabCutEngine` bertanda **`Mode Simulasi Web (Mock)`** khusus di Web/Browser karena FFI tidak tersedia di browser).
- **State Management:** `provider` (`ChangeNotifier`). Dilarang memakai Riverpod, BLoC, GetX, atau `build_runner`/codegen.
- **Storage:** `shared_preferences` + file lokal (`path_provider`). Dilarang memakai Hive, Drift, SQLite/Isar, atau Firebase.
- **Utilitas:** `image_picker`, `gal`, `share_plus`.
- **DILARANG KERAS** menambahkan paket animasi/UI berat (`lottie`, `rive`, `flutter_animate`, paket blur/glassmorphism, dll.).

---

## 4. Aturan Ketat UI & Design System (*Clean Studio Light + Dark Hero Contrast*)

1. **Tema Tunggal:** Hanya **Clean Studio Light** (Mode Terang) dengan kontras **Hero Card & tombol pil gelap (`#0F172A`)**. Jangan membuat Dark Mode atau theme switcher.
2. **DILARANG Hardcode Warna / Style:** Semua warna, radius (`24dp` sheet/hero, `20dp` toolbar, `16dp` kartu, `14dp` mini-card, `999dp` tombol pil), dan spacing wajib diambil dari `lib/ui/theme/app_colors.dart`, `app_theme.dart`, dan `app_spacing.dart` sesuai nilai Hex di `docs/02-DESIGN_SYSTEM.md`:
   - Background `#F8FAFC`, Surface `#FFFFFF`, Surface Subtle `#F1F5F9`, Border `#E2E8F0`
   - Surface Dark `#0F172A`, Surface Dark Accent `#1E293B`
   - Primary `#0D9488`, Primary Bright `#2DD4BF` (aksen di Hero Card gelap), Primary Dark `#0F766E`, Primary Soft `#CCFBF1`
   - Text Primary `#0F172A`, Secondary `#475569`, Muted `#94A3B8`, Text On Dark `#F8FAFC`
   - Brush FG `#16A34A`, Brush BG `#DC2626`, FN Overlay `#2563EB`
3. **Font Sistem:** Gunakan font sistem default Android/Roboto. Jangan membundel file font kustom di `assets/fonts/`.
4. **Struktur Layar & Navigasi:** Pertahankan Bottom Navigation **3 tab** (**Beranda** · **Evaluasi** [ikon tengah menonjol `#0D9488`] · **Riwayat**) serta alur **Editor Workspace** dan **Result & Export** sesuai wireframe `docs/02-DESIGN_SYSTEM.md`. Jangan menambah menu/layar baru di luar PRD.
5. **Micro-Interaction Ringan & Copywriting Jujur:** Boleh memakai `HapticFeedback.selectionClick()`, *Processing Step Sheet*, dan `AnimatedSwitcher` (`<= 150ms`) asalkan bebas blur/shadow berat. Semua teks wajib berbahasa Indonesia bertema **hewan & segmentasi GrabCut** — **dilarang** menampilkan klaim klasifikasi spesies fiktif (mis. *"98% match"*).
6. **Layout Responsif & Non-Statis:** **DILARANG** mengunci ukuran statis ponsel (mis. fixed height/width tanpa `LayoutBuilder`/`ConstrainedBox`). Seluruh layar wajib adaptif saat *window resize* di Desktop/Browser, memusatkan konten secara proporsional pada layar lebar (`>= 600dp`), dan mendukung interaksi sentuhan (*touch*) maupun *mouse/trackpad* (`MouseRegion`) di Canvas Editor.

---

## 5. Aturan Ketat Performa & Anti-Lag (HP Menengah ke Bawah)

Aplikasi ini wajib berjalan lancar di HP Android kelas menengah ke bawah (RAM 3–4 GB). Terapkan aturan berikut tanpa pengecualian:

1. **Downscale Sebelum GrabCut:** Gambar input wajib di-downscale proporsional sehingga sisi terpanjang maksimal **512px** (mode default *Hemat*) atau **640px** (mode *Detail*) sebelum masuk ke `cv.grabCut`. Jangan pernah menjalankan GrabCut pada resolusi asli kamera (mis. 4000x3000).
2. **Wajib Background Isolate:** Seluruh eksekusi `cv.grabCut`, konversi piksel/mask, dan perhitungan metrik evaluasi (IoU/Dice/Accuracy, terutama *Batch Test*) **wajib berjalan di Background Isolate** (`Isolate.run` atau worker isolate), tidak boleh di UI/Main Thread.
3. **Wajib `dispose()` Memori Native:** Setiap instance `cv.Mat` dan objek native OpenCV **wajib** dibersihkan menggunakan `.dispose()` di dalam blok `try { ... } finally { ... }`.
4. **Canvas Interaktif Terisolasi:** Pada layar Editor, pisahkan widget foto dasar dan layer coretan/bounding box memakai `RepaintBoundary` dan `ValueNotifier` + `CustomPainter`. **Dilarang** memanggil `setState()` pada seluruh halaman atau `notifyListeners()` berat di dalam `onPanUpdate`.
5. **Larangan Efek Render Berat:**
   - **DILARANG** `BackdropFilter`, `ImageFilter.blur` live di widget UI, atau efek *glassmorphism*. (Opsi blur latar di Result hanya diproses **sekali** pada gambar hasil saat pengguna menekan Apply/Export, bukan efek live).
   - **DILARANG** `BoxShadow` berlapis atau elevation tinggi. Gunakan `elevation: 0` dengan border `1px` (`#E2E8F0`).
   - **DILARANG** animasi kompleks/berulang. Gunakan transisi standar yang singkat atau tanpa animasi.
6. **Optimasi Daftar & Thumbnail:** Seluruh tampilan gambar di ListView/GridView (Riwayat, daftar sampel Evaluasi) wajib memakai `cacheWidth` (mis. `cacheWidth: 256`) dan `gaplessPlayback: true`.

---

## 6. Kepemilikan Folder & Kontrak Interface

- **`lib/domain/` (Shared Contract):** Terkunci setelah Hari 1. Jangan mengubah class model atau abstract interface (`GrabCutEngine`, `EvaluationEngine`, `HistoryRepository`) tanpa instruksi eksplisit dari pengguna/tim.
- **Batas Kepemilikan:**
  - Anggota 1 hanya mengedit `lib/core/cv/`.
  - Anggota 2 (UI/Canvas) hanya mengedit `lib/ui/theme/`, `lib/ui/components/`, `lib/ui/screens/home/`, `lib/ui/screens/editor/`, `lib/ui/screens/result/`.
  - Anggota 3 hanya mengedit `lib/core/evaluation/`, `lib/data/`, `lib/ui/screens/evaluation/`, `lib/ui/screens/history/`, `assets/dataset/`, `scripts/`.
- Jangan mengedit folder milik anggota lain saat mengerjakan fitur peran Anda sendiri, kecuali untuk perbaikan integrasi yang memang diminta.
- UI dan Evaluasi harus bergantung pada abstract contract di `lib/domain/`, sehingga bisa berjalan dengan `MockGrabCutEngine` selama pengembangan paralel.

---

## 7. Standar Kode & Kualitas

- Bahasa UI (label tombol, pesan error, empty state, metrik) menggunakan **Bahasa Indonesia** yang ringkas dan jelas (istilah teknis seperti *GrabCut*, *IoU*, *Dice Score*, *Bounding Box*, *Foreground*, *Background* dipertahankan apa adanya agar selaras dengan laporan PCD).
- Hindari duplikasi logika; pecah fungsi panjang menjadi helper kecil yang fokus.
- Beri komentar singkat hanya pada bagian yang tidak langsung terlihat maksudnya (*why*, bukan *what*), terutama pada pemetaan mask OpenCV, logika trimap (`1/2/3`), dan lifecycle `dispose()`.
- Sebelum menyimpulkan pekerjaan selesai, wajib memverifikasi kode dengan `flutter analyze` dan test terkait bila sudah tersedia.

---

## 8. Protokol Otomatisasi Git & Pull Request (Auto-Branch, Commit, Push & PR)

Seluruh anggota tim bekerja dengan AI Agent/Chat. **AI Agent bertanggung jawab menjalankan alur Git secara otomatis** agar anggota tidak perlu mengetik perintah Git manual. Ketika suatu tugas/fitur selesai dan lulus verifikasi (atau ketika anggota meminta *"simpan"*, *"commit"*, *"push"*, *"buat PR"*, atau *"update dari tim"*), **WAJIB jalankan urutan berikut tanpa menunggu disuruh ulang:**

### Tahap 0: Auto-Sync & Auto-Branch (Sebelum Mengedit Kode)
1. Cek posisi saat ini dengan `git branch --show-current` dan `git status`.
2. Jika sedang berada di branch `main` atau `dev`:
   - Jalankan `git fetch origin`.
   - Sinkronkan `dev` dengan `origin/dev` (atau gunakan `origin/main` jika `dev` belum ada).
   - Otomatis buat & pindah ke branch fitur baru sesuai peran: `feat/<peran>-<fitur>` atau `fix/<peran>-<masalah>` (contoh: `feat/cv-grabcut-rect`, `feat/ui-editor-canvas`, `feat/eval-metrics-csv`).
3. **Aturan Keamanan Keras:**
   - **DILARANG** commit atau push langsung ke `main` (kecuali Repo Lead secara eksplisit meminta initial setup atau final release).
   - **DILARANG** menjalankan `git push --force` ke `main` atau `dev`.

### Tahap 1: Pra-Commit Verification Gate
1. Jalankan `flutter analyze` (dan `flutter test` yang relevan bila proyek Flutter sudah terpasang). Jika gagal, **perbaiki dulu sebelum commit**.
2. Jalankan `git status` dan `git diff --name-only` untuk memastikan:
   - Tidak ada file milik folder peran lain atau `lib/domain/` yang berubah tanpa izin eksplisit.
   - Tidak ada file mentah besar (`raw_dataset/`, `*.tar.gz`, `*.zip`) atau file rahasia/key yang ikut masuk.

### Tahap 2: Auto Commit & Sync `dev`
1. Stage perubahan relevan: `git add <file-terkait>` (hindari `git add -A` membuta jika ada file scratch/lokal tak terkait).
2. Buat commit dengan format Conventional Commits Bahasa Indonesia/Inggris yang jelas (`feat:`, `fix:`, `perf:`, `docs:`, `chore:`), misalnya:
   - `git commit -m "feat(ui): implementasi canvas bounding box dan brush editor"`
3. Jalankan `git fetch origin` lalu `git pull --rebase origin dev` (bila `origin/dev` sudah ada).
   - Jika terjadi merge/rebase conflict pada file di luar folder peran anggota, **HENTIKAN** rebase (`git rebase --abort` jika perlu) dan laporkan ke pengguna agar berkoordinasi dengan pemilik folder/Repo Lead.

### Tahap 3: Auto Push
1. Push branch kerja ke remote:
   - Normal: `git push -u origin <nama-branch>`
   - Jika barusan melakukan rebase pada branch `feat/*` pribadi yang sudah pernah di-push sebelumnya: `git push --force-with-lease -u origin <nama-branch>`.

### Tahap 4: Auto Pull Request ke `dev`
1. Cek ketersediaan GitHub CLI (`gh --version` dan `gh auth status`):
   - **Jika `gh` tersedia & sudah login:**
     - Cek apakah PR untuk branch ini sudah ada (`gh pr view --json url`).
     - Jika **belum ada**, buat PR otomatis ke `dev` mengikuti `.github/pull_request_template.md`:
       `gh pr create --base dev --title "<judul-ringkas>" --body "<ringkasan perubahan + hasil flutter analyze + checklist anti-lag>"`
     - Jika **sudah ada**, push terbaru otomatis memperbarui PR tersebut; tampilkan URL PR ke pengguna.
   - **Jika `gh` belum terpasang atau belum login:**
     - Ambil URL remote (`git remote get-url origin`) dan ubah ke URL web GitHub.
     - Tampilkan **link 1-klik Compare/PR** siap klik: `https://github.com/<owner>/<repo>/compare/dev...<nama-branch>?expand=1` beserta Judul & Deskripsi PR siap tempel, serta pengingat 1x setup `gh auth login` agar di sesi berikutnya pembuatan PR juga otomatis penuh.

### Tahap 5: Auto-Sync Update Tim (Saat Diminta Tarik Update)
Jika anggota meminta *"tarik update terbaru"* / *"sync dari dev"*:
1. Jika ada perubahan belum di-commit, amankan sementara dengan `git stash push -m "wip-auto-sync"`.
2. Jalankan `git fetch origin` dan `git pull --rebase origin dev` (pada branch kerja saat ini).
3. Kembalikan stash (`git stash pop`) jika tadi di-stash, jalankan `flutter pub get` bila `pubspec.yaml` berubah, lalu laporkan ringkasan file terbaru dari tim.

---

## 9. Protokol Anti-Halusinasi & Kejujuran Teknis (WAJIB)

Seluruh AI Agent dan AI Chat **DILARANG** mengarang fakta, API, file, atau hasil pengujian. Terapkan 5 aturan keras ini tanpa pengecualian:

1. **Verifikasi API Nyata (Anti-Halu Package & `opencv_dart`):**
   - **Dilarang** menebak nama class, method, enum, konstanta, atau parameter dari `opencv_dart`, `gal`, `share_plus`, `image_picker`, maupun API Flutter dari ingatan.
   - Wajib memeriksa definisi aktual pada paket yang terpasang (`pubspec.yaml`, `.dart_tool/`, `.pub-cache/`, atau file sumber lokal) sebelum menulis pemanggilan API, lalu memastikannya dengan `flutter analyze`.
2. **Read Before Import / Edit:**
   - **Dilarang** mengasumsikan isi file, nama field model, constructor, atau path aset.
   - Wajib membaca file aslinya terlebih dahulu (`lib/domain/`, `pubspec.yaml`, `assets/dataset/manifest.json`, `lib/ui/theme/`) sebelum mengimpor atau mereferensikan simbolnya.
3. **Bukti Nyata Sebelum Klaim Selesai (*Evidence-Based*):**
   - **Dilarang** mengklaim *"kode bebas error"*, *"compile sukses"*, atau *"test lulus"* tanpa benar-benar menjalankan `flutter analyze` / `flutter test` setelah edit terakhir dan melaporkan output aktualnya.
   - Jika suatu fitur belum bisa diuji (misal kamera fisik, build release APK, atau performa di HP Android RAM 3–4 GB), wajib nyatakan secara jujur: *"belum diuji di perangkat fisik"*.
4. **Dilarang Memalsukan Algoritma & Metrik Evaluasi PCD:**
   - **Dilarang** membuat angka metrik dummy/hardcoded (`IoU`, `Dice`, `Precision`, `Recall`, `Pixel Accuracy`, `ms`), **dilarang** membuat isi file CSV palsu, dan **dilarang** mengganti `cv.grabCut` dengan logika tiruan secara diam-diam.
   - Selama UI/Evaluasi masih memakai `MockGrabCutEngine`, aplikasi dan output pengujian wajib menampilkan label jelas **`Mode Simulasi (Mock)`** agar tidak tertukar dengan data laporan PCD asli.
5. **Berhenti & Tanya Saat Ragu atau Terblokir (*No Silent Guessing*):**
   - Jika permintaan pengguna ambigu, terjadi error native `opencv_dart` / Gradle yang belum jelas solusinya, atau penyelesaian masalah menuntut perubahan di `lib/domain/`, `pubspec.yaml`, maupun folder milik anggota lain: **berhenti**, laporkan fakta error/temuan secara transparan, dan minta keputusan pengguna—jangan berimprovisasi atau mengakali diam-diam.

---

## 10. Protokol Multi-Platform, Responsivitas & Build Matrix (Android, iOS, Desktop, Web)

Proyek **AniMask** wajib dapat dijalankan, diuji, dan di-build (Debug & Release) lintas platform: **Android, iOS, Desktop (Windows/macOS/Linux), dan Web (Browser)** — tidak boleh kaku (*statis*) hanya untuk satu ukuran layar atau satu OS.

1. **Inisialisasi Semua Platform:** Pastikan folder target `android/`, `ios/`, `web/`, `windows/`, `macos/`, dan `linux/` tersedia saat inisialisasi proyek Flutter.
2. **Dilarang `dart:io` & `dart:ffi` Langsung di Domain/UI:**
   - **DILARANG** mengimpor `dart:io` (`File`, `Directory`, `Platform.is*`) atau `opencv_dart` di `lib/domain/` maupun `lib/ui/`.
   - Gunakan `Uint8List` + `Image.memory` untuk transfer & tampilkan gambar, `kIsWeb` dan `defaultTargetPlatform` (`package:flutter/foundation.dart`), serta **conditional imports** (`if (dart.library.io)` vs `if (dart.library.html)` / `package:web`) untuk kode spesifik platform.
3. **Engine & Plugin Fallback Lintas Platform:**
   - **Android, iOS & Desktop:** Gunakan `OpenCvGrabCutEngine` (`opencv_dart` di Background Isolate).
   - **Web (Browser):** Gunakan factory kondisional yang mengembalikan `WebMockGrabCutEngine` dengan banner jelas **`Mode Simulasi Web (Mock)`** agar UI/UX tetap dapat diuji di browser tanpa crash FFI dan tanpa memalsukan data laporan PCD.
   - **Kamera, Galeri, Storage & Share:** Sediakan fallback aman di Desktop & Web (pemilih file alih-alih kamera jika kamera tidak tersedia, download file/bytes di Web, serta `shared_preferences` / memori bila `path_provider` tidak relevan di Web) sehingga tidak memicu `MissingPluginException` atau `UnsupportedError`.
4. **Matriks Testing & Build Debug/Release (Sesuai Kemampuan OS Host):**
   - Sebelum mengklaim kompatibel lintas platform, jalankan verifikasi pada target yang didukung OS host dan laporkan jujur hasilnya (bila OS host Windows tidak bisa build iOS/macOS, nyatakan secara eksplisit *"build iOS/macOS belum diverifikasi karena memerlukan macOS + Xcode"*):
     - **Analisis & Test:** `flutter analyze` dan `flutter test`
     - **Browser (Web):** `flutter run -d chrome` / `flutter build web --release` (dan `--profile` / debug)
     - **Desktop (Windows/macOS/Linux):** `flutter build windows --debug` & `flutter build windows --release` (sesuai OS host)
     - **Android:** `flutter build apk --debug` & `flutter build apk --release --split-per-abi`
     - **iOS (di macOS):** `flutter build ios --debug --no-codesign` & `flutter build ios --release --no-codesign`
