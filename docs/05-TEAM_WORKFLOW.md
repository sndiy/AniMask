# 05 — Pembagian Tugas, Jadwal Sprint 7 Hari & Alur Git

Dokumen ini mengatur pembagian tanggung jawab 3 anggota agar tidak terjadi bentrok kode (*merge conflict*) dan aplikasi **AniMask** siap produksi dalam **7 hari**.

---

## 1. Pembagian Peran & Kepemilikan Folder

| Peran | Fokus & Tanggung Jawab | Folder Eksklusif |
| :--- | :--- | :--- |
| **Anggota 1: Core CV Engineer** *(Fokus PCD / OpenCV)* | - Setup `opencv_dart` & pastikan build Android jalan.<br>- Implementasi `MockGrabCutEngine` & `OpenCvGrabCutEngine` (`RECT` + `MASK`).<br>- Downscale `512px`/`640px`, `Isolate`, & `try/finally dispose()`.<br>- `image_compositor.dart` (PNG transparan, solid color, blur 1x). | `lib/core/cv/` |
| **Anggota 2: UI/UX & Interactive Canvas (Repo Lead)** | - Init proyek Flutter, kunci `lib/domain/` & `pubspec.yaml` pada Hari 1.<br>- Implementasi `AppColors`, `AppTheme`, dan komponen reusable.<br>- Bangun **Beranda**, **Editor Workspace** (Canvas drag box + kuas FG/BG + `RepaintBoundary`), dan **Result & Export**.<br>- Review PR & integrasi `main`/`dev`. | `lib/ui/theme/`, `lib/ui/components/`, `lib/ui/screens/home/`, `lib/ui/screens/editor/`, `lib/ui/screens/result/`, `lib/main.dart`, `lib/app.dart` |
| **Anggota 3: Dataset, Evaluation Lab & History** | - Kurasi 20–30 gambar + trimap Oxford-IIIT Pet ke `assets/dataset/` (<10 MB) + `manifest.json`.<br>- Implementasi parser trimap (`1/2/3`), engine IoU/Dice/Accuracy, error overlay (TP/FP/FN), & Export CSV.<br>- Bangun layar **Evaluation Lab** & **Riwayat Lokal**.<br>- QA performa di HP kelas menengah-bawah & kumpulkan data CSV untuk laporan. | `lib/core/evaluation/`, `lib/data/`, `lib/ui/screens/evaluation/`, `lib/ui/screens/history/`, `assets/dataset/`, `scripts/` |

**Aturan Keras:** Jangan mengedit file di luar folder kepemilikan Anda tanpa koordinasi dengan pemiliknya. Perubahan pada `lib/domain/` dan `pubspec.yaml` wajib disetujui semua anggota.

---

## 2. Jadwal Sprint 7 Hari (Target Siap Produksi)

| Hari | Anggota 1 (Core CV) | Anggota 2 / Lead (UI & Canvas) | Anggota 3 (Dataset & Evaluasi) |
| :--- | :--- | :--- | :--- |
| **Hari 1: Fondasi & Kontrak** | Uji instalasi `opencv_dart` pada template Flutter Android & buat `MockGrabCutEngine` | Init project Flutter, pasang `pubspec.yaml`, tulis seluruh kontrak `lib/domain/`, buat `AppTheme` & komponen dasar | Unduh Oxford-IIIT Pet, siapkan skrip kurasi 25 sampel + `manifest.json` (`< 10 MB`) |
| **Hari 2: Pondasi Modul** | Implementasi downscale + `GC_INIT_WITH_RECT` di Background Isolate | Bangun **HomeScreen** (Kamera/Galeri) & kerangka navigasi 3 tab | Implementasi `pet_dataset_loader.dart` & `trimap_parser.dart` (Nearest Neighbor + ignore label `3`) |
| **Hari 3: Fitur Inti** | Implementasi `GC_INIT_WITH_MASK` (brush FG/BG) + `try/finally dispose()` | Bangun **Interactive Canvas** (`RepaintBoundary` + `ValueNotifier` box & brush, undo/reset) | Implementasi `metrics_calculator.dart` (IoU, Dice, Precision, Recall, Acc) di Isolate + unit test |
| **Hari 4: Fitur Sekunder** | Implementasi `image_compositor.dart` (transparan, solid, blur 1x) + uji memory leak | Bangun **ResultScreen** (checkerboard, ganti latar, simpan Galeri, share) | Bangun **EvaluationScreen** (Uji Tunggal + Error Overlay + Batch Test + Export CSV) & **HistoryScreen** |
| **Hari 5: INTEGRASI PENUH** | Ganti `MockGrabCutEngine` -> `OpenCvGrabCutEngine` di `main.dart`; fix bug mask/koordinat | Sambungkan Editor & Result ke engine asli + simpan ke `HistoryRepository` | Sambungkan Evaluation Lab ke `OpenCvGrabCutEngine` asli; jalankan Batch Test pertama |
| **Hari 6: QA Anti-Lag & Polish** | Profil memori & kecepatan `512px`/`640px` di HP nyata; optimasi bottleneck | Perbaiki UI/UX overflow layar kecil, loading state, empty state, pesan error Bahasa Indonesia | Uji edge case (foto portrait/landscape/besar, izin ditolak), jalankan eksperimen CSV laporan |
| **Hari 7: Release & Demo** | Build APK `--release` / `--split-per-abi`, verifikasi bebas crash | Final merge ke `main`, rapikan README/screenshot untuk laporan | Verifikasi file CSV hasil uji untuk bab Evaluasi & skenario demo presentasi |

---

## 3. Alur Git Otomatis (Dijalankan AI Agent) & Pull Request

Agar anggota tim tidak repot mengetik perintah Git manual, seluruh alur **branching, commit, rebase `dev`, push, dan Pull Request** telah diotomasi melalui aturan di `AGENTS.md` (Bagian 8).

### Setup 1x Per Anggota (Setelah `git clone`)
Jalankan sekali saja di komputer masing-masing agar AI Agent bisa commit, push, dan membuat PR otomatis:
```powershell
# 1. Identitas Git (wajib untuk commit)
git config user.name "Nama Kamu"
git config user.email "email-github-kamu@example.com"

# 2. GitHub CLI (opsional tapi sangat disarankan agar buat PR 100% otomatis)
winget install GitHub.cli
gh auth login
```
*(Pastikan Git sudah login ke akun GitHub masing-masing lewat HTTPS/Git Credential Manager atau SSH).*

### Struktur Branch
- `main` — Selalu stabil, siap build & demo. **Dilarang `git push` langsung ke `main`** setelah Hari 1.
- `dev` — Branch integrasi harian. Semua PR fitur ditujukan ke `dev`.
- `feat/<peran>-<fitur>` — Branch kerja masing-masing anggota (dibuat otomatis oleh AI Agent):
  - Contoh: `feat/cv-grabcut-rect`, `feat/ui-editor-canvas`, `feat/eval-metrics-csv`

### Siklus Kerja Otomatis oleh AI Agent
1. **Mulai Fitur:** AI Agent cek branch saat ini; jika di `main`/`dev`, otomatis `git fetch`, sinkron `dev`, dan buat branch `feat/<peran>-<fitur>`.
2. **Selesai Fitur:** AI Agent otomatis menjalankan `flutter analyze` + cek `git diff --name-only` -> `git commit` konvensional (`feat:`, `fix:`, `perf:`, `docs:`) -> `git pull --rebase origin dev` -> `git push -u origin <branch>`.
3. **Buat / Update PR:** Jika `gh` sudah login, AI Agent langsung menjalankan `gh pr create --base dev` memakai format `.github/pull_request_template.md`. Jika `gh` belum terpasang/login, AI Agent menampilkan **link 1-klik Compare/PR** beserta deskripsi PR siap tempel.
4. **Tarik Update Tim:** Cukup bilang ke AI Agent *"tarik update terbaru dari tim"* -> AI Agent otomatis `stash` (jika perlu), `pull --rebase origin dev`, dan `flutter pub get`.

### Aturan Keamanan Keras
- **Dilarang** `git push` langsung ke `main` atau `git push --force` ke `main`/`dev`.
- **Dilarang** mengedit file milik anggota lain / `lib/domain/` tanpa izin; jika muncul konflik rebase di luar folder sendiri, hentikan dan koordinasi dengan Repo Lead.

### Checklist Wajib Sebelum Pull Request ke `dev`
1. `flutter analyze` bebas error dan bebas warning baru.
2. Tidak ada file di folder anggota lain yang ikut termodifikasi secara tidak sengaja.
3. Tidak ada warna hardcoded (`Color(0x...)`) di layar UI.
4. Tidak ada `BackdropFilter`, live blur, atau `setState` halaman penuh saat gesture Canvas.
5. Semua `cv.Mat` baru sudah ditutup dengan `.dispose()` di `try/finally`.

---

## 4. Checklist QA Perangkat Menengah-Bawah (Wajib Hari 6)

Uji langsung di HP Android nyata (usahakan RAM 3–4 GB, bukan hanya emulator):
- [ ] Buka kamera dengan resolusi foto besar (>10 MP) -> proses ke Editor -> GrabCut berjalan tanpa crash/OOM.
- [ ] Gambar ulang Bounding Box dan coret kuas berulang kali (20+ coretan) -> gerakan jari tetap mulus tanpa patah-patah.
- [ ] Jalankan **Batch Test** 25 gambar Oxford-IIIT Pet di Evaluation Lab -> selesai 100% tanpa force close dan memori tidak membengkak.
- [ ] Buka Riwayat dengan 15+ item tersimpan -> scroll daftar terasa mulus.
- [ ] Simpan PNG ke Galeri dan buka di aplikasi Galeri bawaan HP -> latar benar-benar transparan/sesuai pilihan.
- [ ] Export CSV dari Lab Evaluasi -> buka di Excel/Google Sheets -> semua kolom terbaca rapi.
