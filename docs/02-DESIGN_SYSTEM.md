# 02 — Design System & Wireframe (*Clean Studio Light + Dark Hero Contrast*)

Dokumen ini mengunci identitas visual **AniMask** agar kode UI dari seluruh anggota tim (dan AI Agent) konsisten 100%, nyaman di mata, modern (*pill buttons*, *rounded sheets*, *4-column mini cards*), interaktif namun sederhana, serta **sangat ringan di HP kelas menengah ke bawah**.

---

## 1. Filosofi Visual & Pengalaman Pengguna

- **Konsep:** *Clean Studio Light + Dark Hero Contrast* — latar utama terang lembut (`#F8FAFC`) dan kartu putih bersih (`#FFFFFF`) dipadukan dengan **Hero Card gelap (`#0F172A`)**, **tombol pil (*pill buttons*)**, sudut membulat lembut (`16–24dp`), dan aksen **Teal Modern (`#0D9488` / `#2DD4BF`)**.
- **Kenapa Teal Modern (Opsi 1)?** Nyaman di mata untuk penggunaan lama, selaras dengan tema citra alam/ilmiah PCD, dan tetap kontras saat menggambar *Bounding Box* di atas foto rumput/daun hijau (tidak bentrok dengan kuas *Foreground* `#16A34A`).
- **Simple Interaction, Yet Interesting:** Menghadirkan micro-interaction yang terasa hidup (feedback haptik halus, *Processing Step Sheet* langkah GrabCut, *corner brackets* modern pada kotak seleksi, 4 mini-cards metrik sejajar, dan bottom sheet konfirmasi membulat) **tanpa** efek GPU berat.
- **Jujur terhadap Proposal PCD:** Seluruh teks menggunakan **Bahasa Indonesia** bertema **hewan & segmentasi GrabCut** (dilarang membuat teks fiktif klasifikasi spesies seperti *"98% match"* atau *"2.4M spesies"*).

---

## 2. Design Tokens (Terkunci)

Seluruh nilai di bawah ini **wajib** diterjemahkan ke `lib/ui/theme/app_colors.dart` dan `lib/ui/theme/app_spacing.dart`. **Dilarang menulis kode warna Hex langsung di file layar (`screens/`).**

### A. Palet Warna (Hex Eksak)

| Token Dart (`AppColors`) | Hex | Kegunaan |
| :--- | :--- | :--- |
| `background` | `#F8FAFC` | Latar belakang utama semua layar (Slate 50) |
| `surface` | `#FFFFFF` | Latar kartu, bottom sheet, floating toolbar, bottom nav |
| `surfaceSubtle` | `#F1F5F9` | Latar chip non-aktif, mini-card latar lembut, placeholder |
| `surfaceDark` | `#0F172A` | Latar **Hero Card Beranda** & **tombol pil gelap** utama |
| `surfaceDarkAccent` | `#1E293B` | Siluet vektor halus (kucing/jejak kaki) pada Hero Card gelap |
| `border` | `#E2E8F0` | Garis tepi kartu `1px`, divider, border tombol pil sekunder |
| `primary` | `#0D9488` | Aksen utama di latar terang: tombol tengah nav, slider, *corner brackets* |
| `primaryBright` | `#2DD4BF` | Aksen cerah di atas `surfaceDark` (tombol pil Hero Card & badge) |
| `primaryDark` | `#0F766E` | Warna tekan / penekanan teks pada badge aksen |
| `primarySoft` | `#CCFBF1` | Latar badge aktif, lingkaran ikon *empty state*, highlight chip |
| `textPrimary` | `#0F172A` | Judul utama, angka metrik, teks isi utama di latar terang |
| `textSecondary` | `#475569` | Subjudul, label form, keterangan metrik |
| `textMuted` | `#94A3B8` | Placeholder, timestamp, ikon non-aktif |
| `textOnDark` | `#F8FAFC` | Teks utama di atas `surfaceDark` |
| `textOnDarkMuted` | `#CBD5E1` | Subjudul / deskripsi di atas `surfaceDark` |
| `error` | `#DC2626` | Aksi hapus, pesan error |
| `warning` | `#D97706` | Peringatan (misal kotak seleksi terlalu kecil) |
| `success` | `#16A34A` | Status selesai / berhasil disimpan / checklist langkah aktif |

### B. Warna Semantik Canvas & Evaluasi

| Token Dart (`AppColors`) | Hex & Opasitas | Kegunaan |
| :--- | :--- | :--- |
| `canvasBoundingBox` | `#0D9488` (100%) | Garis *Bounding Box* (`2.5dp`) + *corner brackets* tebal di 4 sudut |
| `canvasDimOverlay` | `#0F172A` (45%) | Overlay redup di luar area mask saat pratinjau |
| `brushForeground` | `#16A34A` (65%) | Goresan kuas **Foreground** (+ Hewan) |
| `brushBackground` | `#DC2626` (65%) | Goresan kuas **Background** (- Latar) |
| `evalTruePositive` | `#16A34A` (45%) | Overlay TP (Benar Hewan) di Lab Evaluasi |
| `evalFalsePositive` | `#DC2626` (55%) | Overlay FP (Latar salah terdeteksi hewan) |
| `evalFalseNegative` | `#2563EB` (55%) | Overlay FN (Bagian hewan yang terlewat) |
| `checkerLight` | `#FFFFFF` (100%) | Kotak terang pola *checkerboard* transparan |
| `checkerDark` | `#E2E8F0` (100%) | Kotak gelap pola *checkerboard* transparan |

---

## 3. Tipografi (System Font Default)

Gunakan font sistem bawaan Android (`Roboto` / default `ThemeData(useMaterial3: true)`) agar ukuran APK kecil dan rendering teks instan.

| Nama Style | Ukuran | Weight | Kegunaan |
| :--- | :--- | :--- | :--- |
| `headlineMedium` | `22sp` | `w700` (Bold) | Salam/Judul Beranda, judul Hero Card |
| `titleLarge` | `18sp` | `w600` (SemiBold) | Judul AppBar, judul Bottom Sheet & Empty State |
| `titleMedium` | `15sp` | `w600` (SemiBold) | Judul seksi, judul kartu |
| `bodyMedium` | `14sp` | `w400` (Regular) | Teks deskripsi, checklist langkah proses |
| `labelMedium` | `12sp` | `w600` (SemiBold) | Label tombol pil kecil, chip, badge, tab |
| `bodySmall` | `11sp` | `w400` (Regular) | Metadata waktu, caption 4 mini-card |
| `metricValue` | `16–18sp` | `w700` + `FontFeature.tabularFigures()` | Angka IoU, Dice, Akurasi, Waktu (ms) agar sejajar rapi |

---

## 4. Spacing, Radius & Elevation

- **Grid Spacing (Kelipatan 4dp):** `xs = 4dp`, `sm = 8dp`, `md = 12dp`, `lg = 16dp`, `xl = 24dp`.
- **Padding Halaman:** Horizontal `16dp`.
- **Border Radius (Lembut & Modern):**
  - Hero Card Beranda, Floating Bottom Sheet, & Lembar Detail Putih: `24dp` (`AppRadius.sheet`)
  - Floating Control Card Editor: `20dp` (`AppRadius.toolbar`)
  - Kartu daftar, kartu grid 2 kolom, pratinjau gambar: `16dp` (`AppRadius.card`)
  - Mini Metric Cards (4 kolom): `14dp` (`AppRadius.miniCard`)
  - Chip opsi & thumbnail kecil: `10dp` (`AppRadius.chip`)
  - Tombol aksi utama/sekunder, badge status/waktu, & tombol ikon bulat: `999dp` (`AppRadius.pill`)
- **Elevation (Anti-Lag):**
  - Semua kartu dan sheet memakai `elevation: 0` + `Border.all(color: AppColors.border, width: 1)` (atau latar `surfaceSubtle` tanpa border).
  - Bottom Navigation & AppBar memakai `elevation: 0` + border tipis `1px` di sisi pemisah.
  - **Dilarang** memakai `BoxShadow` tebal/berlapis (`blurRadius > 4`).

---

## 5. Aturan Micro-Interaction Ringan & Anti-Lag

Agar interaksi terasa hidup dan menyenangkan di HP kelas menengah ke bawah tanpa menyebabkan lag:
1. **Haptic Ringan:** Gunakan `HapticFeedback.selectionClick()` saat mengganti tab navigasi, memilih mode kuas/kotak, atau menyelesaikan penyimpanan.
2. **Transisi Cepat & Sederhana:** Boleh memakai `AnimatedSwitcher` singkat (`<= 150ms`, `Curves.easeOut`) untuk pergantian label/badge atau progress step; **dilarang** animasi looping terus-menerus atau animasi Lottie/Rive.
3. **DILARANG `BackdropFilter` & Live Blur:** Tombol bulat atas foto di Result/Evaluasi memakai latar solid `AppColors.surface` (`#FFFFFF`) dengan border `1px`, **bukan** efek kaca buram transparan.
4. **Isolasi Gesture Canvas:**
   - Foto dasar dibungkus `RepaintBoundary`.
   - *Corner brackets* Bounding Box & coretan kuas berada di `CustomPainter` terpisah yang mendengarkan `ValueNotifier` (`repaint: notifier`).
   - Dilarang memanggil `setState()` pada widget halaman Editor saat jari bergerak (`onPanUpdate`).
5. **Thumbnail Hemat RAM:** Setiap `Image.file` / `Image.asset` di daftar Riwayat, *Segmentasi Terakhir*, atau grid Dataset wajib menyertakan `cacheWidth: 256` (maks `320`) dan `gaplessPlayback: true`.
6. **Responsivitas Lintas Perangkat (Mobile, Tablet, Desktop & Browser — Anti-Statis):**
   - **Dilarang hardcode dimensi layar HP** (`width: 390` atau fixed `SizedBox` yang memaksa ukuran ponsel). Seluruh layar wajib memakai `LayoutBuilder`, `Expanded`/`Flexible`, dan `SafeArea`.
   - **Breakpoints Adaptif:**
     - **Compact (`< 600dp` — HP):** Tata letak 1 kolom penuh seperti wireframe di bawah.
     - **Medium/Expanded (`>= 600dp` — Tablet, Desktop, Browser):** Konten Beranda & Riwayat dibatasi `ConstrainedBox(maxWidth: 680)` terpusat rapi (dengan grid responsif); Editor Workspace & Evaluation Lab dapat beralih ke tata letak **2 kolom (Kanvas di kiri, Control Card/Metrik di kanan)** agar nyaman di layar lebar dan aman saat *window* di-resize.
   - **Input Touch & Mouse:** Interactive Canvas wajib bekerja mulus dengan sentuhan jari di Android/iOS maupun klik-drag *mouse/trackpad* di Desktop/Browser, disertai `MouseRegion(cursor: SystemMouseCursors.precise)` saat mode Kotak/Kuas aktif.

---

## 6. Komponen Reusable Wajib (`lib/ui/components/`)

| Komponen | Deskripsi Singkat |
| :--- | :--- |
| `PillButton` | Tombol kapsul (`radius: 999dp`, tinggi `48–52dp`) dengan 3 varian: `dark` (`#0F172A`), `brightAccent` (`#2DD4BF` di atas Hero Card gelap), dan `outlined` (`#FFFFFF` + border `#E2E8F0`) |
| `CircleIconButton` | Tombol bulat `40dp` latar `#FFFFFF` + border `1px` untuk Back & Simpan di atas foto full-bleed |
| `MiniMetricCard` | Kartu mini membulat (`14dp`, latar `#F8FAFC` / `#FFFFFF` + border `1px`) berisi ikon kecil, angka `tabularFigures`, dan label singkat |
| `MetricPillBadge` | Badge pil status/skor (misal `184 ms` atau `IoU 88.4%`) berlatar `#CCFBF1` teks `#0F766E` |
| `ProcessingStepSheet` | Kartu/sheet proses GrabCut bertahap (checklist 4 langkah nyata dengan centang `#16A34A`) |
| `SavedConfirmationSheet` | Modal bottom sheet membulat (`24dp`) konfirmasi *"Tersimpan ke Riwayat"* dengan 2 `PillButton` vertikal |
| `CheckerboardBackground` | `CustomPainter` kotak-kotak `12dp` (`#FFFFFF` & `#E2E8F0`), statis & dibungkus `RepaintBoundary` |
| `EmptyStateWidget` | Lingkaran `#CCFBF1` + ikon tengah + judul + subjudul + `PillButton` gelap + metadata jumlah tersimpan/sampel |
| `BottomNavBarWithCenterAccent` | Bottom Navigation 3 tab dengan ikon tengah (**Evaluasi**) menonjol dalam wadah pil/lingkaran `#0D9488` |

---

## 7. Wireframe Layar Utama

### Navigasi Utama (Bottom Navigation — 3 Tab dengan Ikon Tengah Menonjol)
1. **Kiri — Beranda** (`Icons.home_outlined` / `Icons.home`)
2. **Tengah (Menonjol) — Evaluasi** (`Icons.analytics_outlined` / `Icons.analytics`, wadah kapsul/bulat `#0D9488` ikon putih)
3. **Kanan — Riwayat** (`Icons.bookmark_outline` / `Icons.bookmark`)

*(Layar **Editor Workspace** dan **Result & Export** dibuka full-screen tanpa Bottom Navigation agar area kerja maksimal).*

---

### Layar 1: Beranda (`HomeScreen`)
```text
+------------------------------------------+
| Halo, AniMask                [GrabCut]   |
| Segmentasi Citra Hewan On-Device         |
+------------------------------------------+
|  +------------------------------------+  |
|  | (Gelap #0F172A • Radius 24dp)      |  |
|  |                                    |  |
|  | Pisahkan objek hewan               |  |
|  | dalam hitungan detik    /\_/\      |  |
|  | Pilih foto, tarik kotak (o.o)      |  |
|  | & rapikan dengan kuas.  > ^ <      |  |
|  |                                    |  |
|  | ( [+] Mulai Segmentasi )  <- #2DD4BF  |
|  +------------------------------------+  |
|  *Ketuk "Mulai Segmentasi" buka Quick    |
|   Picker Bottom Sheet: Kamera / Galeri   |
|                                          |
|  Segmentasi Terakhir         Lihat Semua |
|  +------------------------------------+  |
|  | [Thumb] Kucing Persia      184 ms  |  |
|  |  64px   512px • Iterasi 3          |  |
|  +------------------------------------+  |
|                                          |
|  Jelajahi Fitur                          |
|  +----------------+  +----------------+  |
|  | Lab Evaluasi   |  | Coba Sampel    |  |
|  | Dataset        |  | Cepat          |  |
|  | Uji 25 foto    |  | Langsung tes 1 |  |
|  | Oxford-IIIT    |  | foto hewan     |  |
|  | Pet & CSV  (->)|  | di editor  (->)|  |
|  +----------------+  +----------------+  |
+------------------------------------------+
|   [Beranda]    ((Evaluasi))   [Riwayat]  |
+------------------------------------------+
```

---

### Layar 2: Interactive Segmentation Workspace (`EditorScreen`) + Processing Step Sheet
```text
+------------------------------------------+
| (<-)  Editor GrabCut     (Before/After)  |
+------------------------------------------+
|                                          |
|      +----------------------------+      |
|      |  +---                  --+ |      |
|      |  |     [Objek Hewan]     | |      |
|      |  |   (Corner Brackets    | |      |
|      |  |    & Kuas FG / BG)    | |      |
|      |  +--                  ---+ |      |
|      +----------------------------+      |
|                                          |
|  ( Saat Isolate bekerja, tampil Sheet: ) |
|  +------------------------------------+  |
|  | Memproses GrabCut...               |  |
|  | Menjalankan graph-cut di background|  |
|  |  Memperkecil citra (512px)     (v) |  |
|  |  Inisialisasi Bounding Box     (v) |  |
|  |  Iterasi Graph Cut (3x)        ... |  |
|  |  Menyusun mask transparan          |  |
|  +------------------------------------+  |
+------------------------------------------+
| +--------------------------------------+ |
| | Floating Control Card (Radius 20dp)  | |
| | [Kotak*]  [+ Hewan]  [- Latar]       | |
| | Kuas: (S)(M)(L)  [Undo] [Reset]      | |
| | Iter: [1][3*][5]  Res: [512*][640]   | |
| |                                      | |
| | ( Proses Ulang )  ( Lanjut Hasil -> )| |
| +--------------------------------------+ |
+------------------------------------------+
```

---

### Layar 3: Result & Export (`ResultScreen`) + Bottom Sheet Tersimpan
```text
+------------------------------------------+
|  (<-)                              (BM)  |  <- Tombol bulat solid #FFFFFF
|      ## ## ## ## ## ## ## ## ## ## ##    |
|      ##      [Objek Hewan]        ##    |
|      ##   (Checkerboard / Solid /  ##    |
|      ##    Blur Latar 1x Proses)   ##    |
+------------------------------------------+
|  /‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\  |  <- Lembar Putih Radius 24dp
|  | Hasil Segmentasi        ( 184 ms ) |  |     Badge #CCFBF1
|  | Mode: Rect + 2 Kuas                |  |
|  |                                    |  |
|  | +------+ +------+ +------+ +------+|  |  <- 4 Mini Metric Cards
|  | |184ms | |  3x  | |512px | | PNG  ||  |
|  | |Waktu | |Iter  | |Res   | |Latar ||  |
|  | +------+ +------+ +------+ +------+|  |
|  |                                    |  |
|  | Latar: [Transparan*][Putih][Hitam] |  |
|  |        [Teal][Blur Ringan]         |  |
|  |                                    |  |
|  | ( Simpan ke Galeri )  ( Bagikan )  |  |  <- PillButton gelap & border
|  \____________________________________/  |
+------------------------------------------+

[Saat tombol Simpan (BM) ditekan -> Modal Bottom Sheet Radius 24dp:]
+------------------------------------------+
|  /‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\  |
|  |      Tersimpan ke Riwayat          |  |
|  | Lihat koleksi hasilmu atau lanjut  |  |
|  | segmentasi foto hewan lainnya.     |  |
|  |                                    |  |
|  | (        Lihat Riwayat         )   |  |  <- PillButton #0F172A
|  | (    Segmentasi Hewan Lain     )   |  |  <- PillButton #FFFFFF border
|  \____________________________________/  |
+------------------------------------------+
```

---

### Layar 4: Evaluation & Benchmark Lab (`EvaluationScreen`)
```text
+------------------------------------------+
| Lab Evaluasi             [Tunggal|Batch] |
+------------------------------------------+
|  (<-)   [Sample: Abyssinian_01 v]  (CSV) |
|      +----------------------------+      |
|      |  [Foto + Error Overlay]    |      |
|      |  Hijau:TP  Merah:FP Biru:FN|      |
|      +----------------------------+      |
|  /‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾\  |
|  | Abyssinian Cat 01    ( IoU 87.4% ) |  |
|  | Oxford-IIIT Pet • Mudah • Border 3 |  |
|  |                                    |  |
|  | +------+ +------+ +------+ +------+|  |  <- 4 Mini Metric Cards
|  | |0.8742| |0.9329| |95.1% | |192ms ||  |
|  | | IoU  | | Dice | |Akur  | |Waktu ||  |
|  | +------+ +------+ +------+ +------+|  |
|  |                                    |  |
|  | Tampilan: [Asli][Mask][Overlay*]   |  |
|  | Iter: [1][3*][5]  Res: [512*][640] |  |
|  | (  Jalankan Uji  )  ( Export CSV ) |  |
|  \____________________________________/  |
+------------------------------------------+
|   [Beranda]    ((Evaluasi))   [Riwayat]  |
+------------------------------------------+
```

---

### Layar 5: Riwayat Lokal (`HistoryScreen`) — Daftar & Empty State
```text
[Jika ada data:]
+------------------------------------------+
| Riwayat Saya                 [Hapus All] |
+------------------------------------------+
|  +------------------------------------+  |
|  | [Thumb]  Kucing Persia (Galeri)    |  |
|  |  256px   14 Des 2026 • 184 ms  [>] |  |
|  +------------------------------------+  |
+------------------------------------------+

[Jika kosong (Empty State ala Referensi):]
+------------------------------------------+
| Riwayat Saya                             |
+------------------------------------------+
|                                          |
|                 ( [BM] )                 |  <- Lingkaran #CCFBF1 + ikon
|                                          |
|        Belum ada hasil tersimpan         |
|  Mulai segmentasi foto hewan pertamamu   |
|    untuk menyimpannya di koleksi ini.    |
|                                          |
|     (   Segmentasi Foto Pertama   )      |  <- PillButton #0F172A
|                                          |
|  0 tersimpan • 25 sampel Pet siap uji    |
|                                          |
+------------------------------------------+
|   [Beranda]    ((Evaluasi))   [Riwayat]  |
+------------------------------------------+
```
