# Panduan Optimasi & Konfigurasi Ollama untuk AutoClip 🚀

Dokumen ini adalah panduan praktis agar penggunaan Ollama di AutoClip berjalan optimal, hemat memori, dan tidak membuat laptop panas atau *hang*.

---

## 1. Apakah Perlu Menggunakan Docker?

**Jawaban: Tidak Perlu.**

AutoClip dan Ollama dirancang untuk berjalan secara *native local-first*:
* **Keuntungan Berjalan Langsung di macOS (Tanpa Docker):**
  * **Akselerasi GPU Metal Native:** Ollama di macOS langsung menggunakan unified memory GPU Apple Silicon (M1/M2/M3/M4) dengan utilisasi 100% GPU offload.
  * **Tanpa Overhead Virtualisasi:** Docker Desktop di macOS berjalan di atas Linux VM, yang membatasi akses GPU Metal dan memakan overhead RAM/CPU tambahan.
* **Kapan Docker Dipakai?**
  * Docker hanya opsional jika Anda ingin mendeploy AutoClip di server Linux / VPS tanpa antarmuka desktop.

---

## 2. Benchmark & Pengaruh Ukuran Context Window (`num_ctx`)

Hasil uji nyata pada Ollama lokal di macOS:

| Konfigurasi Context | Ukuran VRAM yang Dialokasikan | Penghematan Memori | Suhu & Beban Sistem |
| :--- | :---: | :---: | :--- |
| **Bawaan Ollama (32k context)** | **8.2 GB** | Baseline (0%) | Berat, memicu panas lebih cepat saat prompt panjang |
| **AutoClip Guard (`16,384`)** | **6.3 GB** | **Hemat 1.9 GB** | Seimbang, pas untuk transkrip video 20–30 menit |
| **Eco / Low-Heat (`8,192`)** | **5.3 GB** | **Hemat 2.9 GB (35%)** | Paling dingin, cocok untuk video durasi santai |

AutoClip secara otomatis membatasi context window ke `16,384` untuk model lokal agar alokasi VRAM terkendali.

---

## 3. Konfigurasi Variabel Lingkungan (Environment Variables)

Agar Ollama tidak membebani sistem secara berlebih, disarankan menyetel variabel lingkungan berikut:

### Variabel Rekomendasi:
1. `OLLAMA_NUM_PARALLEL=1`  
   Mencegah Ollama melayani beberapa request secara paralel yang bisa menggandakan alokasi VRAM.
2. `OLLAMA_KEEP_ALIVE=2m`  
   Melepaskan model dari VRAM/RAM 2 menit setelah analisis selesai (bawaan Ollama adalah 5 menit).
3. `AUTOCLIP_OLLAMA_NUM_THREAD` *(Opsional)*  
   Membatasi jumlah core CPU yang dipakai jika inferensi berjalan di CPU. Secara default AutoClip menyisakan minimal 2 core kosong untuk kestabilan UI OS.

### Cara Menyetel di macOS:

#### Cara A: Menyetel Permanen pada Layanan Ollama (LaunchAgent)
Jika Ollama berjalan sebagai aplikasi latar belakang di macOS:
```bash
launchctl setenv OLLAMA_NUM_PARALLEL "1"
launchctl setenv OLLAMA_KEEP_ALIVE "2m"
```
Setelah itu, restart aplikasi Ollama dari menu bar (Quit Ollama, lalu buka kembali).

#### Cara B: Menjalankan via Terminal
Jika menjalankan Ollama secara manual dari terminal:
```bash
export OLLAMA_NUM_PARALLEL=1
export OLLAMA_KEEP_ALIVE=2m
ollama serve
```

---

## 4. Panduan Pemilihan Model untuk AutoClip

AutoClip membutuhkan LLM untuk membaca transkrip, memahami konteks percakapan, dan menuliskan judul video pendek yang menarik (*creative copywriting*).

| Model | Ukuran | Karakteristik | Rekomendasi Penggunaan |
| :--- | :---: | :--- | :--- |
| **`qwen2.5-coder:7b`**<br>*(Terpasang saat ini)* | 4.7 GB | Dioptimasi untuk sintaks kode; patuh pada format JSON, tetapi gaya bahasa judul cenderung formal/kaku. | **Gunakan untuk pengujian awal** tanpa perlu mengunduh model baru. |
| **`qwen2.5:7b`**<br>*(Rekomendasi Resmi)* | 4.7 GB | Dioptimasi untuk instruksi umum; sangat luwes dalam penulisan judul dan tanggap terhadap konteks emosional/hook video. | **Sangat Direkomendasikan Ditambah** jika Anda ingin kualitas klip terbaik (`ollama pull qwen2.5:7b`). |
| **`qwen2.5:3b`**<br>*(Mode Hemat / Dingin)* | 2.0 GB | Sangat ringan (~2 GB RAM); kecepatan inferensi 2x lebih cepat, menjaga suhu laptop tetap dingin dan kipas senyap. | **Gunakan jika laptop mudah panas** atau saat bekerja menggunakan daya baterai (`ollama pull qwen2.5:3b`). |

---

## 5. Menjalankan AutoClip dengan Ollama

### Lewat Antarmuka Grafis (UI Desktop):
1. Buka AutoClip.
2. Masuk ke menu **Settings** ➔ **Model / AI Provider**.
3. Pilih penyedia **Ollama (本地 / Local)**.
4. Masukkan nama model yang ingin digunakan (contoh: `qwen2.5-coder:7b` atau `qwen2.5:7b`).
5. Klik **Simpan / Test Connection**.

### Lewat Baris Perintah (CLI):
```bash
# Menjalankan pemotongan video dengan model yang terpasang saat ini
python backend/cli.py run video.mp4 --provider ollama --model qwen2.5-coder:7b

# Atau jika sudah pull qwen2.5:7b (default preset)
python backend/cli.py run video.mp4 --provider ollama
```
