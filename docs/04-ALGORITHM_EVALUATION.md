# 04 — Spesifikasi Algoritma GrabCut & Evaluasi PCD

Dokumen ini menjadi acuan teknis untuk bagian **Pengolahan Citra Digital (PCD)** agar implementasi OpenCV GrabCut oleh Anggota 1 dan perhitungan evaluasi oleh Anggota 3 sesuai standar akademik untuk laporan proposal.

---

## 1. Pipeline Algoritma GrabCut (OpenCV)

Algoritma **GrabCut** (Rother et al., 2004) memodelkan distribusi warna *Foreground* dan *Background* menggunakan **Gaussian Mixture Model (GMM)** serta mengoptimasi batas segmentasi menggunakan **Min-Cut / Max-Flow Graph Cut**.

### Tahap 1: Pra-Pemrosesan Aman Memori
1. Decode byte gambar input (`Uint8List`) menggunakan `cv.imdecode(..., cv.IMREAD_COLOR)`.
2. Hitung faktor skala agar sisi terpanjang (`max(width, height)`) bernilai tepat `config.maxDimension` (`512` atau `640` piksel), atau biarkan jika gambar asli sudah lebih kecil.
3. Resize menggunakan `cv.resize` dengan interpolasi `cv.INTER_AREA` (lebih bersih saat mengecilkan ukuran dan mencegah aliasing).
4. Konversi warna jika diperlukan (OpenCV `cv.grabCut` mewajibkan matriks **3-channel 8-bit (`CV_8UC3`)**, tidak boleh 4-channel RGBA).

### Tahap 2: Segmentasi Awal dengan Bounding Box (`GC_INIT_WITH_RECT`)
1. Konversi koordinat ternormalisasi `BoundingBoxRect` (`0.0–1.0`) ke koordinat piksel `(x, y, w, h)` pada gambar yang sudah di-downscale.
2. **Clamp & Guard (Wajib):**
   - Pastikan `x >= 1`, `y >= 1`, `x + w <= width - 1`, `y + h <= height - 1` (OpenCV dapat melempar exception atau hasil rusak jika rect menyentuh batas luar atau lebar/tinggi < 2 px).
3. Alokasikan `mask` (`CV_8UC1`), `bgdModel` (`CV_64FC1`, ukuran `1x65`), dan `fgdModel` (`CV_64FC1`, ukuran `1x65`).
4. Jalankan:
   ```dart
   cv.grabCut(src, mask, rect, bgdModel, fgdModel, config.iterations, mode: cv.GC_INIT_WITH_RECT);
   ```

### Tahap 3: Pemetaan Label Mask OpenCV
OpenCV menghasilkan 4 nilai label pada `mask`:
- `0` (`cv.GC_BGD`): *Sure Background*
- `1` (`cv.GC_FGD`): *Sure Foreground*
- `2` (`cv.GC_PR_BGD`): *Probable Background*
- `3` (`cv.GC_PR_FGD`): *Probable Foreground*

**Aturan Konversi ke Binary Mask:**
- Piksel bernilai `1` (`GC_FGD`) atau `3` (`GC_PR_FGD`) dipetakan menjadi **Foreground (`255`)**.
- Piksel bernilai `0` (`GC_BGD`) atau `2` (`GC_PR_BGD`) dipetakan menjadi **Background (`0`)**.

### Tahap 4: Refinement Interaktif dengan Kuas (`GC_INIT_WITH_MASK`)
Jika pengguna menambahkan coretan `List<BrushStroke>`:
1. Mulai dengan inisialisasi `mask` awal dari `initialRect`:
   - Piksel di luar `initialRect` -> `GC_BGD` (`0`)
   - Piksel di dalam `initialRect` -> `GC_PR_FGD` (`3`) *(atau menggunakan mask hasil iterasi sebelumnya bila disimpan)*
2. Gambar setiap `BrushStroke` ke atas `mask` menggunakan `cv.line` / `cv.circle`:
   - `BrushType.foreground` -> tulis nilai `cv.GC_FGD` (`1`)
   - `BrushType.background` -> tulis nilai `cv.GC_BGD` (`0`)
3. Jalankan ulang `cv.grabCut` dengan mode `cv.GC_INIT_WITH_MASK`.

### Tahap 5: Pengukuran Waktu & Post-Processing
- Ukur waktu eksekusi murni algoritma (mulai sebelum `grabCut` hingga binary mask selesai dibentuk) menggunakan `Stopwatch` dalam **milidetik (`ms`)**.
- Terapkan binary mask sebagai alpha channel pada gambar kerja untuk menghasilkan `rgbaForegroundPngBytes`.

---

## 2. Format Oxford-IIIT Pet Dataset

Sumber resmi: `https://www.robots.ox.ac.uk/~vgg/data/pets/`

### A. Struktur Ground Truth Trimap Asli
File anotasi PNG (folder `annotations/trimaps/`) pada Oxford-IIIT Pet berisi nilai piksel grayscale:
- **Nilai `1`:** **Foreground** (tubuh hewan)
- **Nilai `2`:** **Background** (latar belakang)
- **Nilai `3`:** **Not Classified / Border** (batas transisi bulu & tepi objek)

### B. Aturan Standar Evaluasi (Ignore Region `3`)
Sesuai konvensi evaluasi dataset Oxford-IIIT Pet:
- Piksel ground truth bernilai **`3` DIABAIKAN** dari perhitungan True Positive, False Positive, False Negative, dan True Negative (dan dirender netral/transparan pada error overlay).
- Hanya piksel bernilai **`1` (Positif / Hewan)** dan **`2` (Negatif / Latar)** yang dihitung:
  - **TP (True Positive):** Ground truth `== 1` DAN Prediksi `== 255`
  - **FP (False Positive):** Ground truth `== 2` DAN Prediksi `== 255`
  - **FN (False Negative):** Ground truth `== 1` DAN Prediksi `== 0`
  - **TN (True Negative):** Ground truth `== 2` DAN Prediksi `== 0`

*(Catatan: Pastikan trimap ground truth di-resize ke dimensi `processedWidth x processedHeight` menggunakan interpolasi **`Nearest Neighbor`** agar nilai `1, 2, 3` tidak tercampur menjadi nilai pecahan).*

### C. Format `assets/dataset/manifest.json`
Bundel subset berisi **20–30 sampel** (kombinasi kucing & anjing; kategori `easy`, `medium`, `hard`; total aset `< 10 MB`).

```json
{
  "datasetName": "Oxford-IIIT Pet Subset",
  "version": "1.0",
  "samples": [
    {
      "id": "cat_abyssinian_01",
      "name": "Abyssinian Cat 01",
      "species": "cat",
      "difficulty": "easy",
      "imageAssetPath": "assets/dataset/images/cat_abyssinian_01.jpg",
      "trimapAssetPath": "assets/dataset/trimaps/cat_abyssinian_01.png",
      "defaultRect": {
        "left": 0.14,
        "top": 0.08,
        "right": 0.86,
        "bottom": 0.94
      }
    }
  ]
}
```

---

## 3. Rumus Metrik Evaluasi

Semua metrik dihitung dalam rentang `0.0` s/d `1.0` (ditampilkan sebagai desimal 4 digit untuk IoU/Dice/Precision/Recall dan persentase `0.00%` untuk Pixel Accuracy), dengan guard pembagi nol (`denominator == 0 ? 0.0 : ...`):

1. **IoU (Intersection over Union / Jaccard Index):**
   $$\text{IoU} = \frac{TP}{TP + FP + FN}$$
2. **Dice Score (F1-Score Segmentasi):**
   $$\text{Dice} = \frac{2 \cdot TP}{2 \cdot TP + FP + FN}$$
3. **Precision:**
   $$\text{Precision} = \frac{TP}{TP + FP}$$
4. **Recall (Sensitivity):**
   $$\text{Recall} = \frac{TP}{TP + FN}$$
5. **Pixel Accuracy:**
   $$\text{Accuracy} = \frac{TP + TN}{TP + TN + FP + FN}$$
6. **Execution Time:** Durasi eksekusi GrabCut dalam satuan milidetik (`ms`).

---

## 4. Skenario Eksperimen & Format Export CSV (Untuk Laporan)

Untuk bab **Hasil dan Evaluasi** pada laporan proposal, Lab Evaluasi mendukung skenario uji:
1. **Pengaruh Jumlah Iterasi:** `iterations = 1` vs `3` vs `5` (mengukur peningkatan IoU dibanding penambahan waktu eksekusi `ms`).
2. **Pengaruh Resolusi Proses:** `512px` vs `640px` (mengukur kestabilan performa pada HP kelas menengah-bawah).
3. **Pengaruh Kompleksitas Latar:** Rata-rata metrik pada kelompok sampel `easy` (latar polos/kontras) vs `medium` vs `hard` (latar alam/rumput/bulu mirip latar).

### Format Header Export CSV
Setiap file `.csv` yang diekspor dari Evaluation Lab wajib memiliki header tepat berikut:
```csv
sample_id,species,difficulty,iterations,max_dimension,iou,dice_score,precision,recall,pixel_accuracy,execution_time_ms
```
