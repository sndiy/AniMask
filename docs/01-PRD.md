# 01 — Product Requirements Document (PRD)

**Nama Produk:** AniMask  
**Judul Proposal:** Implementasi dan Evaluasi Algoritma GrabCut untuk Segmentasi Citra Hewan Berbasis Aplikasi Mobile Menggunakan OpenCV  
**Target Rilis:** MVP Siap Produksi dalam **7 Hari**  
**Platform:** Multi-Platform Flutter — Android (`minSdk 24`, dioptimalkan untuk HP RAM 3–4 GB), iOS, Desktop (Windows/macOS/Linux), dan Web/Browser (mendukung testing serta build Debug & Release)

---

## 1. Latar Belakang & Tujuan

Pemisahan objek hewan dari latar belakang alam yang kompleks (rumput, dedaunan, bulu halus, bayangan) merupakan tantangan klasik pada Pengolahan Citra Digital (PCD). Aplikasi **AniMask** mengimplementasikan algoritma **GrabCut** berbasis OpenCV langsung di perangkat mobile (*on-device*) dengan dua tujuan utama:

1. **Nilai Pemrograman Mobile:** Menyediakan aplikasi editor segmentasi citra hewan yang bersih, responsif, ringan di perangkat kelas menengah ke bawah, dan menghasilkan gambar siap pakai (latar transparan PNG / latar pengganti).
2. **Nilai Pengolahan Citra Digital (PCD):** Menyediakan **Evaluation & Benchmark Lab** terintegrasi menggunakan subset **Oxford-IIIT Pet Dataset** beserta *ground truth trimap*-nya untuk mengukur performa GrabCut secara kuantitatif (**IoU**, **Dice Score**, **Precision**, **Recall**, **Pixel Accuracy**, dan **Execution Time**) serta mengekspor hasilnya ke **CSV** untuk laporan penelitian/kuliah.

---

## 2. Target Pengguna & Alur Utama

- **Mahasiswa / Peneliti PCD:** Menguji kualitas segmentasi GrabCut pada variasi parameter (jumlah iterasi, resolusi, *Rect-only* vs *Rect + Brush*) terhadap *ground truth* dataset.
- **Pengguna Umum Mobile:** Memisahkan foto hewan peliharaan/alam dari latar belakang dengan cepat untuk disimpan sebagai stiker/PNG transparan atau foto dengan latar baru.

### Alur Pengguna Utama (Happy Path)
```text
[Beranda]
   ├──> Pilih Kamera / Galeri ──> [Editor Workspace] ──> [Result & Export] ──> Simpan Galeri / Riwayat
   ├──> Buka Lab Evaluasi     ──> [Evaluation Lab]   ──> Uji Tunggal / Batch  ──> Export CSV Laporan
   └──> Buka Riwayat          ──> [Riwayat Lokal]    ──> Lihat Detail / Hapus
```

---

## 3. Spesifikasi Fitur MVP (Wajib Selesai dalam 7 Hari)

### Fitur 1: Beranda (Home)
- **Deskripsi:** Pintu masuk utama yang ringkas, modern (*Clean Studio Light + Dark Hero Contrast*), dan bebas distraksi dengan Bottom Navigation **3 tab (Beranda · Evaluasi [ikon tengah menonjol] · Riwayat)**.
- **Kebutuhan Fungsional:**
  - Header salam/identitas aplikasi (**"Halo, AniMask"**) + badge ringkas `GrabCut`.
  - **Hero Card Gelap (`#0F172A`, radius `24dp`):** Judul *"Pisahkan objek hewan dalam hitungan detik"*, siluet vektor ringan hewan/jejak kaki, dan tombol pil aksen cerah (`#2DD4BF`) **"Mulai Segmentasi"** yang membuka *Quick Picker Bottom Sheet* (**Ambil dari Kamera** / **Pilih dari Galeri**).
  - Seksi **Segmentasi Terakhir** (kartu ringkas thumbnail + nama/sumber + badge waktu `ms`, atau disembunyikan/tautan cepat jika kosong).
  - **Grid 2 Kolom "Jelajahi Fitur":**
    1. **Lab Evaluasi Dataset:** Akses cepat uji akurasi 25 sampel Oxford-IIIT Pet & Export CSV.
    2. **Coba Sampel Cepat:** Langsung memuat 1 foto sampel hewan ke Editor tanpa mencari di galeri.
- **Acceptance Criteria:**
  - Aplikasi terbuka langsung ke Beranda dalam `< 1.5 detik` pada perangkat menengah ke bawah.
  - Menekan Kamera/Galeri meminta izin secara wajar; jika user membatalkan, kembali ke Beranda tanpa crash.

### Fitur 2: Interactive Segmentation Workspace (Editor)
- **Deskripsi:** Layar inti untuk menjalankan segmentasi GrabCut secara interaktif dengan kanvas lega di atas dan *floating control card* putih membulat (`20dp`) di bawah.
- **Kebutuhan Fungsional:**
  - **Tahap 1 — Bounding Box (`GC_INIT_WITH_RECT`):** Pengguna menarik kotak seleksi bergaya *corner brackets* (`#0D9488`) mengelilingi objek hewan di atas foto. Tersedia drag ulang kotak sebelum/sesudah proses.
  - **Parameter Ringkas:**
    - Pilihan **Iterasi GrabCut:** `1`, `3` (default), `5`.
    - Pilihan **Resolusi Proses:** `512px` (Hemat & Cepat — default) atau `640px` (Detail).
  - **Tahap 2 — Refine Brush (`GC_INIT_WITH_MASK`):** Setelah segmentasi awal muncul, pengguna dapat beralih ke mode kuas:
    - **Kuas Foreground (Hijau):** Menandai bagian tubuh hewan yang terpotong (`GC_FGD`).
    - **Kuas Background (Merah):** Menandai sisa latar yang masih terbawa (`GC_BGD`).
    - Kontrol ukuran kuas (`S` / `M` / `L`), tombol **Undo** (minimal 10 langkah terakhir), dan **Reset**.
  - **Pratinjau & Feedback:**
    - Tampilan hasil sementara: latar belakang diredupkan/ditutup overlay semi-transparan atau checkerboard agar batas potongan jelas terlihat.
    - Toggle **Before / After** dan feedback haptik ringan (`HapticFeedback.selectionClick()`) saat ganti mode.
    - **Processing Step Sheet:** Kartu proses membulat non-blocking saat Background Isolate bekerja, menampilkan checklist langkah nyata (*Memperkecil citra -> Inisialisasi Bounding Box -> Iterasi Graph Cut -> Menyusun mask transparan*).
    - Badge **Waktu Eksekusi (`ms`)** dan tombol pil **Lanjut Hasil**.
- **Acceptance Criteria:**
  - Menarik Bounding Box dan mencoret kuas terasa mulus (tidak ada *frame drop* / lag) karena layer gambar dan layer gesture dipisah dengan `RepaintBoundary` + `ValueNotifier`.
  - Proses GrabCut pada resolusi `512px` (3 iterasi) tidak membekukan UI spinner dan tidak menyebabkan *Out-Of-Memory* (OOM).
  - Menekan tombol **Lanjut ke Hasil** mengirim `SegmentationResult` ke layar **Result & Export**.

### Fitur 3: Result & Export
- **Deskripsi:** Layar pratinjau akhir full-bleed dengan tombol bulat atas (*Back* & *Simpan*) serta lembar putih membulat (`24dp`) dari bawah berisi ringkasan 4 mini-card, pilihan latar, dan tombol pil aksi.
- **Kebutuhan Fungsional:**
  - Tampilan hasil di atas pola **Checkerboard** (untuk latar transparan).
  - **4 Mini Info Cards:** Menampilkan ringkasan **Waktu (`ms`)**, **Iterasi**, **Resolusi**, dan **Latar** secara sejajar dan rapi.
  - Pilihan **Ganti Latar Belakang (5 opsi ringan):**
    1. **Transparan** (default)
    2. **Warna Solid** (Putih, Hitam, Teal Lembut)
    3. **Blur Latar Ringan** *(catatan penting: blur di-render **sekali** di Isolate pada gambar latar hasil, bukan *live* `BackdropFilter`)*
  - Aksi Ekspor & Konfirmasi:
    - **Simpan ke Galeri** (via `gal`) & **Bagikan** (via `share_plus`) memakai tombol pil.
    - **Simpan ke Riwayat** (tombol bookmark bulat atas) memunculkan **Saved Confirmation Bottom Sheet** (*"Tersimpan ke Riwayat"* dengan 2 tombol pil: *Lihat Riwayat* / *Segmentasi Hewan Lain*).
- **Acceptance Criteria:**
  - Gambar PNG transparan tersimpan bersih ke Galeri HP dengan alpha channel yang benar.
  - Menyimpan ke Riwayat tidak menduplikasi file berukuran raksasa (disimpan pada ukuran kerja optimal + thumbnail kecil).

### Fitur 4: Evaluation & Benchmark Lab (Oxford-IIIT Pet)
- **Deskripsi:** Modul evaluasi akademik sesuai judul proposal PCD.
- **Kebutuhan Fungsional:**
  - Memuat daftar sampel terkurasi dari **Oxford-IIIT Pet Dataset** (`assets/dataset/manifest.json`, 20–30 gambar kucing & anjing + *ground truth trimap*).
  - **Mode Uji Tunggal:**
    - Pilih 1 gambar sampel -> tampilkan gambar asli & *default bounding box* (bisa juga disesuaikan manual jika ingin menguji skenario).
    - Jalankan GrabCut dengan konfigurasi terpilih (Iterasi `1/3/5`, Resolusi `512px/640px`).
    - Hitung metrik otomatis terhadap trimap (*pixel trimap bernilai `3` / border diabaikan sesuai standar Oxford-IIIT Pet*).
    - Tampilkan **Error Overlay Visual:**
      - Hijau: **True Positive (TP)**
      - Merah: **False Positive (FP)**
      - Biru: **False Negative (FN)**
    - Tampilkan 6 angka metrik: **IoU**, **Dice Score**, **Precision**, **Recall**, **Pixel Accuracy**, dan **Time (ms)**.
  - **Mode Batch Test:**
    - Menjalankan evaluasi otomatis pada seluruh sampel (atau subset kategori Mudah/Sedang/Sulit) secara berurutan di Background Isolate dengan progress bar (`x / total`).
    - Menampilkan rata-rata metrik (*Mean IoU*, *Mean Dice*, *Mean Accuracy*, *Mean Time*) dan tabel ringkas per gambar.
  - **Export CSV:**
    - Mengekspor hasil pengujian tunggal atau batch menjadi file `.csv` lalu dibagikan/disimpan (via `share_plus` / file lokal) untuk langsung diolah menjadi tabel & grafik di laporan tugas kuliah.
- **Acceptance Criteria:**
  - Nilai metrik IoU, Dice, Precision, Recall, dan Accuracy terverifikasi akurat pada rentang `0.0000 – 1.0000` (atau `0% – 100%`), dengan piksel border (`3`) benar-benar di-ignore.
  - Batch Test 20–30 gambar selesai tanpa crash atau memory leak (`cv.Mat` di-dispose tiap iterasi).

### Fitur 5: Riwayat Lokal
- **Deskripsi:** Daftar hasil segmentasi yang pernah disimpan pengguna, lengkap dengan *Empty State* yang bersih dan ramah.
- **Kebutuhan Fungsional:**
  - **Empty State:** Jika belum ada item tersimpan, tampilkan lingkaran lembut (`#CCFBF1`) + ikon bookmark, judul *"Belum ada hasil tersimpan"*, tombol pil gelap **"Segmentasi Foto Pertama"**, dan ringkasan *"0 tersimpan · 25 sampel Pet siap uji"*.
  - Grid/List kartu riwayat berisi thumbnail (`cacheWidth: 256`), tanggal, nama/sumber, waktu proses (`ms`), dan konfigurasi iterasi.
  - Ketuk item untuk melihat pratinjau penuh / simpan ulang ke galeri / bagikan.
  - Hapus item riwayat (menghapus metadata di `shared_preferences` sekaligus menghapus file gambar di direktori lokal agar storage HP tidak penuh).
- **Acceptance Criteria:**
  - Menggulir daftar riwayat berjalan mulus tanpa *stutter* karena gambar dimuat dengan `cacheWidth`.

---

## 4. Non-Goals (DILARANG Dibuat pada Sprint 1 Minggu)

Untuk menjaga fokus, deadline 7 hari, dan performa ringan di HP menengah-bawah, hal berikut **secara eksplisit TIDAK termasuk dalam scope**:
- **TIDAK ADA** algoritma segmentasi selain GrabCut (Otsu, K-Means, Watershed, Canny, atau ML/TFLite tidak dibuat di aplikasi ini).
- **TIDAK ADA** backend server, REST API, login/register, atau sinkronisasi cloud.
- **TIDAK ADA** Dark Mode / theme switcher (hanya *Clean Studio Light*).
- **TIDAK ADA** fitur edit foto tambahan (crop bebas, filter warna Instagram, teks, stiker, efek neon/glow).
- **TIDAK ADA** efek visual berat (*glassmorphism*, *live blur*, animasi Lottie/Rive, shadow berlapis).
- **CATATAN MULTI-PLATFORM:** Build dan pengujian Debug/Release dibuka untuk **Android, iOS, Desktop (Windows/macOS/Linux), dan Web (Browser)**. Khusus di **Web (Browser)** yang tidak mendukung FFI native C++ `opencv_dart`, aplikasi berjalan menggunakan **`Mode Simulasi Web (Mock)`** untuk validasi UI/UX responsif tanpa memalsukan angka evaluasi PCD asli.
