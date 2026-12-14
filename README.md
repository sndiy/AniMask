# AniMask

> **Implementasi dan Evaluasi Algoritma GrabCut untuk Segmentasi Citra Hewan Berbasis Aplikasi Mobile Menggunakan OpenCV**

Aplikasi mobile **Flutter** dengan pemrosesan **OpenCV on-device** untuk memisahkan objek hewan dari latar belakang secara interaktif, sekaligus melakukan evaluasi kuantitatif berbasis *ground truth* dari **Oxford-IIIT Pet Dataset**.

Proyek ini dikembangkan untuk memenuhi tugas kolaborasi mata kuliah **Pemrograman Mobile** dan **Pengolahan Citra Digital (PCD)** dalam tim beranggotakan **3 orang**.

---

## Ringkasan Fitur Utama

1. **Beranda (Home):** Akses cepat ambil foto dari kamera/galeri, ringkasan sesi terakhir, dan pintu masuk ke mode Uji Dataset.
2. **Interactive Segmentation Workspace (Editor):**
   - Tarik *Bounding Box* di sekitar objek hewan (`GC_INIT_WITH_RECT`).
   - Atur jumlah iterasi GrabCut (`1`, `3`, `5`) dan resolusi pemrosesan (`512px` hemat RAM / `640px` detail).
   - Mode **Refine Brush** (kuas hijau *Foreground* & merah *Background*, Undo, Reset) menggunakan `GC_INIT_WITH_MASK`.
   - Toggle *Before / After* dan indikator waktu eksekusi (`ms`).
3. **Result & Export:** Tampilan latar transparan (*checkerboard*), ganti warna latar solid atau *blur* ringan (diproses sekali saat apply/export), simpan PNG ke galeri, bagikan, dan simpan ke riwayat lokal.
4. **Evaluation & Benchmark Lab:** Muat subset **Oxford-IIIT Pet Dataset** (`assets/dataset/`) beserta *ground truth trimap*, uji tunggal atau *batch*, visualisasi *error overlay* (TP/FP/FN), metrik **IoU, Dice, Precision, Recall, Pixel Accuracy, Execution Time (ms)**, serta **Export CSV** untuk kebutuhan laporan.
5. **Riwayat Lokal:** Daftar hasil segmentasi tersimpan dengan thumbnail hemat memori, detail hasil, dan hapus item.

---

## Tech Stack Terkunci

| Komponen | Pilihan Terkunci | Catatan |
| :--- | :--- | :--- |
| Framework UI | **Flutter** (Dart, Material 3) | Multi-Platform: **Android (`minSdk 24`), iOS, Desktop, & Web (Browser)** |
| Computer Vision | **`opencv_dart`** (OpenCV FFI C++ On-Device) | Wajib di **Background Isolate** (Android/iOS/Desktop); di Web pakai `Mode Simulasi Web (Mock)` |
| State Management | **`provider`** (`ChangeNotifier`) | Ringan, tanpa `build_runner` / codegen |
| Penyimpanan Lokal | **`shared_preferences`** + **`path_provider`** | Tanpa database berat / migrasi rumit |
| Utilitas | `image_picker`, `gal`, `share_plus` | Minimalis, dilarang library animasi/UI berat |
| Tema UI | **Clean Studio Light** (Mode Terang Tunggal) | Konsisten, kontras tinggi, ramah HP menengah-bawah |

---

## Prinsip Anti-Lag (Low-Mid Range Device Friendly)

Agar aplikasi berjalan mulus di perangkat kelas menengah ke bawah:
- **Downscale Wajib:** Gambar di-downscale proporsional ke maks **512px** (default) atau **640px** sebelum masuk ke `cv.grabCut`.
- **Non-Blocking UI:** Seluruh pemrosesan OpenCV dan perhitungan metrik evaluasi dijalankan di **Background Isolate**.
- **Anti Memory Leak:** Setiap objek `cv.Mat` wajib di-`dispose()` di dalam blok `try { ... } finally { ... }`.
- **Canvas Terisolasi:** Layer foto dan layer coretan Canvas dipisah dengan `RepaintBoundary` dan `ValueNotifier` (dilarang `setState` halaman penuh saat gesture).
- **Zero Heavy Visual Effects:** Dilarang `BackdropFilter` / *glassmorphism*, *live blur* saat interaksi, animasi Lottie/Rive, atau tumpukan `BoxShadow` tebal. Semua thumbnail daftar wajib memakai `cacheWidth`.

---

## Peta Dokumentasi (Single Source of Truth)

Semua anggota tim **dan AI Agent / AI Chat yang digunakan** wajib mengacu pada dokumen berikut:

| Dokumen | Isi Utama |
| :--- | :--- |
| [AGENTS.md](AGENTS.md) | Aturan master AI Agent/Chat: batasan scope, anti-lag, design tokens, ownership folder |
| [docs/01-PRD.md](docs/01-PRD.md) | Scope fitur MVP 7 hari, user flow, acceptance criteria, dan daftar *Non-Goals* |
| [docs/02-DESIGN_SYSTEM.md](docs/02-DESIGN_SYSTEM.md) | Konsep desain *Clean Studio Light*, Hex color tokens, tipografi, komponen, & wireframe |
| [docs/03-ARCHITECTURE.md](docs/03-ARCHITECTURE.md) | Struktur folder `lib/`, alur data, kontrak interface `lib/domain/`, strategi Mock |
| [docs/04-ALGORITHM_EVALUATION.md](docs/04-ALGORITHM_EVALUATION.md) | Pipeline GrabCut OpenCV, format trimap Oxford-IIIT Pet, rumus metrik, & format CSV |
| [docs/05-TEAM_WORKFLOW.md](docs/05-TEAM_WORKFLOW.md) | Pembagian tugas 3 anggota, jadwal sprint 7 hari, Git flow, & checklist QA |
| [docs/06-AI_PROMPT_KIT.md](docs/06-AI_PROMPT_KIT.md) | Template prompt siap copy-paste untuk AI Agent & AI Chat per peran |

---

## Pembagian Tugas & Kepemilikan Folder

| Peran | Fokus Utama | Kepemilikan Folder Eksklusif |
| :--- | :--- | :--- |
| **Anggota 1 — Core CV Engine** | Integrasi `opencv_dart`, implementasi GrabCut (`RECT` & `MASK`), `MockGrabCutEngine`, downscale/upscale, komposisi background | `lib/core/cv/` |
| **Anggota 2 — UI/UX & Interactive Canvas (Repo Lead)** | Setup `AppTheme`, komponen reusable, layar Beranda, Interactive Editor Canvas (box & brush), Result & Export | `lib/ui/theme/`, `lib/ui/components/`, `lib/ui/screens/home/`, `lib/ui/screens/editor/`, `lib/ui/screens/result/` |
| **Anggota 3 — Dataset, Evaluation Lab & History** | Kurasi subset Oxford-IIIT Pet + `manifest.json`, parser trimap, engine metrik IoU/Dice/Accuracy, layar Evaluation Lab + Export CSV, Riwayat lokal | `lib/core/evaluation/`, `lib/data/`, `lib/ui/screens/evaluation/`, `lib/ui/screens/history/`, `assets/dataset/`, `scripts/` |
| **Shared Contract (Dikunci Hari 1)** | Model data & abstract interfaces (`GrabCutEngine`, `EvaluationEngine`, `HistoryRepository`) | `lib/domain/` *(ubah hanya atas persetujuan bersama)* |

---

## Panduan Cepat Anggota Tim (Setelah Clone)

1. **Clone repository:**
   ```bash
   git clone <URL_REPO_ANIMASK>
   cd AniMask
   ```
2. **Baca fondasi proyek (wajib 15 menit pertama):**
   - Baca [AGENTS.md](AGENTS.md), [docs/01-PRD.md](docs/01-PRD.md), [docs/03-ARCHITECTURE.md](docs/03-ARCHITECTURE.md), dan [docs/05-TEAM_WORKFLOW.md](docs/05-TEAM_WORKFLOW.md).
3. **Pastikan AI Tool Anda membaca aturan repo & aktifkan Auto-Git:**
   - **Antigravity:** Otomatis membaca `.agents/rules/animask-rules.md` dan `AGENTS.md`.
   - **Cursor:** Otomatis membaca `.cursorrules` dan `AGENTS.md`.
   - **GitHub Copilot:** Otomatis membaca `.github/copilot-instructions.md`.
   - **AI Chat (ChatGPT / Claude / Gemini Web):** Gunakan template prompt dari [docs/06-AI_PROMPT_KIT.md](docs/06-AI_PROMPT_KIT.md) dan lampirkan `AGENTS.md` + dokumen `docs/` yang relevan.
4. **Setup Git & GitHub CLI sekali saja (agar AI Agent bisa commit, push & buat PR otomatis):**
   ```powershell
   git config user.name "Nama Kamu"
   git config user.email "email-github-kamu@example.com"

   # Opsional tapi disarankan agar Pull Request ke dev dibuat otomatis oleh AI Agent:
   winget install GitHub.cli
   gh auth login
   ```
5. **Mulai kerja lewat AI Agent (tanpa perintah Git manual):**
   - Cukup beri instruksi fitur sesuai peranmu — AI Agent otomatis membuat branch `feat/<peran>-<fitur>` dari `dev`, memverifikasi `flutter analyze`, melakukan `commit`, `rebase origin/dev`, `push`, dan membuat/memperbarui **Pull Request ke `dev`** sesuai [AGENTS.md](AGENTS.md) dan [.github/pull_request_template.md](.github/pull_request_template.md).
6. **Cek proyek Flutter, Testing & Build Debug/Release Lintas Platform** *(setelah inisialisasi proyek Flutter pada Hari 1)*:
   ```bash
   flutter pub get
   flutter analyze
   flutter test

   # Testing & Build Debug/Release (sesuai OS host):
   flutter build web --release                        # Browser (Web)
   flutter build windows --debug                      # Desktop Windows (Debug)
   flutter build windows --release                    # Desktop Windows (Release)
   flutter build apk --debug                          # Android (Debug)
   flutter build apk --release --split-per-abi        # Android (Release)
   flutter build ios --debug --no-codesign            # iOS (khusus di macOS + Xcode)
   flutter build ios --release --no-codesign          # iOS Release (khusus di macOS + Xcode)
   ```

---

## Sumber Dataset

- **Oxford-IIIT Pet Dataset:** https://www.robots.ox.ac.uk/~vgg/data/pets/
- Hanya subset terkurasi (20–30 citra representatif beserta *ground truth trimap*) yang dibundel di `assets/dataset/` (`< 10 MB`). Arsip mentah penuh tidak boleh di-commit ke Git.
