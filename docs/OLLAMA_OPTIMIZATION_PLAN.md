# Ollama Local Optimization & Thermal Guard Plan

> **Baseline**: Branch `main` @ `93d34305` | **Doc Path**: `docs/OLLAMA_OPTIMIZATION_PLAN.md`
> **Path Standard**: Strictly project-root-relative paths (`backend/...`, `frontend/...`, `src-tauri/...`, `services/diagnostics-api/...`, `docs/...`). Never include local machine paths or usernames.

---

## 5W1H Requirements Discovery

- **Who**: Pengguna lokal AutoClip pada laptop (terutama macOS Apple Silicon / Windows x64 laptop) yang ingin menjalankan analisis klip video dengan Ollama tanpa menyebabkan sistem hang, lag UI, atau thermal throttling berlebih.
- **What**: 
  1. Pengoptimalan alokasi komputasi dan konfigurasi runtime Ollama di AutoClip (CPU thread limits, bounded context window `num_ctx`, sequential execution guard, model offload keep-alive management).
  2. Analisis & evaluasi kebutuhan penambahan model Ollama baru yang optimal untuk analisis video (perbandingan `qwen2.5-coder:7b` vs `qwen2.5:7b` vs `qwen2.5:3b`).
- **Where**:
  - `backend/core/llm_providers.py` (Ollama request options: `num_ctx`, `num_thread`, `temperature`)
  - `backend/core/local_presets.py` & `backend/presets/provider_presets.json` (preset parameter boundaries)
  - `backend/pipeline/clip_finder.py` & `backend/core/pipeline_concurrency.py` (chunk window & worker limits)
  - `frontend/src/` (indikator & petunjuk konfigurasi lokal di Settings/Model Picker)
  - `docs/OLLAMA_OPTIMIZATION_GUIDE.md` (panduan pemilihan model & rekomendasi env vars `OLLAMA_NUM_PARALLEL`, `OLLAMA_KEEP_ALIVE`)
- **When**: Diaktifkan otomatis setiap kali provider `ollama` atau URL lokal (`127.0.0.1:11434`) digunakan di AutoClip.
- **Why**: 
  - Model 7B yang berjalan tanpa batas thread atau dengan konteks berlebih memonopoli 100% CPU/GPU, memicu lonjakan suhu drastis dan potensi macOS/Windows UI freeze.
  - Model yang terpasang saat ini (`qwen2.5-coder:7b`) dioptimasi untuk penulisan kode, sedangkan AutoClip membutuhkan model untuk kurasi konten kreatif dan *copywriting* judul video.
- **How**:
  1. Terapkan opsi pembatasan beban (`num_thread` cap, `num_ctx` aman 8k–16k, `keep_alive` wajar) di payload request Ollama.
  2. Pastikan sequential pipeline concurrency tetap terkunci di 1 worker untuk semua inferensi lokal.
  3. Berikan rekomendasi model spesifik konten (*General Instruct* vs *Coder*) beserta opsi ultra-dingin (`3b`).

---

## Analisis Model Strategy: Apakah Perlu Menambah Model Baru? 🧠

### 1. Karakteristik Beban Kerja AutoClip (`clip_finder.py`)
Tugas LLM di AutoClip adalah:
* Membaca transkrip percakapan (wawancara, podcast, ceramah).
* Mengidentifikasi *hook*, emosi, argumen utama, dan *punchline*.
* Menghasilkan judul video yang menarik (≤20 kata) dan rekomendasi alasan dalam bahasa alami berformat JSON terstruktur.
* **Bukan tugas pemrograman/koding**, melainkan tugas **pemahaman bahasa alami (NLU) & copywriting kreatif**.

### 2. Evaluasi Model Saat Ini vs Opsi Penambahan Model

| Model | Ukuran | Spesialisasi | Dampak Suhu/RAM Laptop | Kualitas Output AutoClip | Rekomendasi |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **`qwen2.5-coder:7b`** *(Saat ini terpasang)* | 4.7 GB | Code syntax & programming reasoning | Sedang (VRAM/RAM ~4.7 GB, GPU Metal aktif) | Cukup baik untuk JSON, namun gaya judul & scoring klip cenderung kaku/kurang alami | **Bisa dicoba dulu** tanpa download baru untuk uji alur |
| **`qwen2.5:7b`** *(Rekomendasi Resmi)* | 4.7 GB | General Instruct, Copywriting, Nuansa Bahasa | Sedang (Sama persis dengan coder 7B, ~4.7 GB) | **Terbaik untuk 7B**: Judul menarik, pemahaman hook sangat baik, multi-bahasa luwes | **Sangat Disarankan Ditambah** jika ingin hasil kurasi klip maksimal |
| **`qwen2.5:3b`** *(Opsi Eco/Ultra-Dingin)* | 2.0 GB | General Instruct ringan | Sangat Rendah (~2 GB RAM/VRAM, inferensi 2x lebih cepat, laptop adem) | Bagus untuk video sederhana; pemahaman konteks panjang sedikit di bawah 7B | **Disarankan** jika laptop sering panas / baterai terbatas |

### 3. Keputusan & Alur Implementasi Model
* **Tahap 1 (Zero Download):** Pengguna bisa langsung mencoba alur AutoClip dengan `qwen2.5-coder:7b` yang sudah ada di lokal.
* **Tahap 2 (Peningkatan Kualitas):** Jika judul klip terasa terlalu kaku, jalankan `ollama pull qwen2.5:7b` (standar emas bawaan AutoClip).
* **Tahap 3 (Pencegahan Panas Ekstrem):** Jika laptop terasa hangat/baterai boros pada model 7B, sediakan opsi fallback ke `qwen2.5:3b`.

---

## Technical Audit Findings (Live macOS Benchmark) 🔬

1. **Context Window vs Memory Footprint**:
   - Default Ollama Qwen2.5-Coder 7B memuat context **32,768** yang memakan **8.2 GB VRAM** di GPU Metal.
   - Dengan pembatasan `num_ctx: 16384`, pemakaian VRAM turun ke **6.3 GB** (menghemat ~1.9 GB VRAM).
   - Dengan pembatasan `num_ctx: 8192`, pemakaian VRAM turun ke **5.3 GB** (menghemat ~2.9 GB VRAM, pengurangan beban memori sebesar ~35%).
2. **Endpoint Behavior**:
   - Native endpoint `/api/chat` dan `/api/generate` menerima runtime `options` (`num_ctx`, `num_thread`) dan `keep_alive` secara dinamis.
   - OpenAI endpoint `/v1/chat/completions` mengabaikan parameter non-standar kecuali disetel melalui Modelfile atau environment variable sistem (`OLLAMA_KEEP_ALIVE`, `OLLAMA_NUM_PARALLEL`).
3. **Pipeline Concurrency**:
   - AutoClip sudah mengunci `concurrency.workers() == 1` untuk model lokal (`is_local_model`), sehingga inferensi berjalan sekuensial dan aman dari lonjakan burst paralel.


---

## Domain Glossary & Ubiquitous Language

- **`LocalPreset`**: Struktur definisi provider lokal di `backend/core/local_presets.py` untuk Ollama dan LM Studio.
- **`num_thread`**: Parameter Ollama untuk membatasi jumlah thread CPU agar tidak membebani 100% core sistem.
- **`num_ctx`**: Alokasi ukuran jendela token konteks pada Ollama (default AutoClip target: 16,384).
- **`keep_alive`**: Durasi waktu Ollama mempertahankan model di RAM/VRAM sebelum dilepaskan otomatis (default: `2m` – `5m`).
- **`LOCAL_WINDOW`**: Jendela pemotongan transkrip di `backend/pipeline/clip_finder.py` (20 menit / 12.000 karakter).
- **`concurrency.workers()`**: Penentu jumlah eksekutor task paralel (harus selalu bernilai `1` untuk provider lokal).

---

## Current Status

- **Source Branch**: `main` (clean, commit `93d34305`)
- **Service / Contract Compatibility**:
  - `backend/core/local_presets.py` dan `backend/presets/provider_presets.json` sudah mendefinisikan preset `ollama` (default model `qwen2.5:7b`).
  - Concurrency limiter mengunci sequential execution `workers() == 1` jika `is_local_model() == True`.
  - Belum ada pembatasan eksplisit `num_thread` atau manajemen `keep_alive` pada request payload Ollama di `backend/core/llm_providers.py`.
- **Desktop Package Acceptance**: Perlu verifikasi uji coba pada runtime desktop macOS arm64 dan Windows x64.

---

## 0. Goals & Acceptance Metrics

| Metric / Outcome | Baseline | Target | Verification Source |
|---|---|---|---|
| **CPU Utilization Peak (Inference)** | 100% all-core saturation (sering memicu fan spin agresif & thermal spike) | Bounded ke ≤75% kapasitas core (menyisakan headroom untuk OS UI) | Activity Monitor / `top` & unit test payload options |
| **Pipeline Concurrency** | 1 sequential worker | Tetap 1 sequential worker (tidak ada burst paralel) | `backend/tests/test_pipeline_concurrency.py` |
| **Memory/VRAM Footprint** | Beban VRAM bertahan lama jika model tidak di-unload | Model di-unload otomatis setelah pipeline selesai (`keep_alive=2m` atau unload on demand) | Ollama `/api/ps` check |
| **Transcript Chunk Truncation** | Potensi kepotong jika `num_ctx` bawaan server 2k/4k | Terjamin pas pada `num_ctx=16384` dengan window 12.000 karakter | `backend/tests/test_local_chunk_size.py` |
| **Model Compatibility Gate** | Hanya model nama default yang diuji | Mendukung `qwen2.5-coder:7b`, `qwen2.5:7b`, dan `qwen2.5:3b` secara mulus | `backend/tests/test_weak_local_timeline.py` |

---

## 1. Preconditions & Cross-Cutting Contracts

- [ ] **8-Locale UI & Failure Messages**: Perbarui `frontend/src/i18n/locales/{zh,en,ja,ko,es,pt,ru,fr}.json` dan `backend/core/failure_messages.json` jika ada teks petunjuk / error kode baru terkait beban lokal.
- [ ] **Telemetry & Error Code Tri-Sync**: Sinkronisasi `backend/core/event_catalog.json` ↔ `frontend/src/analytics/successRateContract.ts` ↔ `docs/analytics/success_rate.sql`.
- [ ] **UI Design System (`docs/DESIGN.md`)**: Komponen opsi performa menggunakan `frontend/src/ui/` (`ac-page`, `Row`, `Segmented`, `Btn`) dengan styling Calm Premium.
- [ ] **Isolated Regression Standard**: Pengujian regresi lokal menggunakan mocking respons Ollama di isolated test directories tanpa memicu proses fisik yang membebani CI.

---

## 2. Work Slices

### Slice 1: Backend Payload Guard & Thread Throttling (`backend/`)

#### Current Behavior & Root Cause
Saat ini di `backend/core/llm_providers.py`, request OpenAI-compatible yang dikirim ke Ollama tidak menyertakan parameter `options` seperti `num_thread` atau `num_ctx`. Ollama akan menggunakan konfigurasi server default (yang biasanya memakai seluruh core CPU yang tersedia), menyebabkan lonjakan panas dan potensi UI freeze.

#### Changes
- **Backend** (`backend/core/llm_providers.py`):
  - Tambahkan fungsi pembantu `_ollama_runtime_options(base_url, request)` untuk menyuntikkan parameter efisiensi ke `options`:
    - `num_thread`: disetel ke `max(1, os.cpu_count() - 2)` atau default aman (misal 4 thread) agar CPU tidak 100% jenuh.
    - `num_ctx`: pastikan disetel ke 16384 sesuai kebutuhan transkrip AutoClip.
    - `keep_alive`: opsi default `2m` agar alokasi VRAM/RAM cepat terbebas kembali.
- **Backend Presets & Model Registry** (`backend/core/model_registry.py` & `backend/core/local_presets.py`):
  - Izinkan deteksi model `qwen2.5:3b` sebagai model ringan yang kompatibel.

#### Acceptance & Regressions (`A1`)
- **A1-1**: `backend/tests/test_ollama_runtime_options.py` — verifikasi payload yang dikirim ke `localhost:11434` selalu memiliki `options.num_thread` terkelola dan `options.num_ctx == 16384`.
- **A1-2**: `backend/tests/test_pipeline_concurrency.py` — memastikan konkurensi lokal tetap konsisten 1 worker.

---

### Slice 2: Frontend Setting & Thermal Guidance (`frontend/`)

#### Current Behavior & Root Cause
Pengguna tidak memiliki indikator visual apakah Ollama berjalan dalam mode aman termal atau tidak, dan tidak ada panduan perbandingan model (kapan pakai 7B vs 3B).

#### Changes
- **Frontend** (`frontend/src/pages/settings/` atau `frontend/src/ui/`):
  - Tampilkan kartu panduan performa lokal ramah suhu (*Eco / Low-Heat Mode*) saat memilih Ollama.
  - Tampilkan rekomendasi pemilihan model: `qwen2.5:7b` (Kualitas) vs `qwen2.5:3b` (Hemat Suhu/Baterai).
  - Tampilkan rekomendasi environment variables (`OLLAMA_NUM_PARALLEL=1`, `OLLAMA_KEEP_ALIVE=2m`).
- **Locales** (`frontend/src/i18n/locales/*.json`):
  - Sinkronkan 8 bahasa untuk label dan petunjuk optimasi lokal.

#### Acceptance & Regressions (`A2`)
- **A2-1**: `frontend/tests/local-context-hint.test.cjs` — verifikasi petunjuk `Ollama` tetap sinkron dan mencakup panduan pencegahan panas serta rekomendasi model.

---

### Slice 3: OS-Level Environment & Setup Documentation (`docs/`)

#### Changes
- Buat dokumentasi panduan konfigurasi macOS & Windows di `docs/OLLAMA_OPTIMIZATION_GUIDE.md`:
  - Perbandingan hasil analisis: `qwen2.5-coder:7b` vs `qwen2.5:7b` vs `qwen2.5:3b`.
  - Perintah launch agent macOS dengan environment variable pembatas beban (`OLLAMA_NUM_PARALLEL=1`, `OLLAMA_KEEP_ALIVE=2m`).
  - Rekomendasi penggunaan Metal GPU offload vs CPU-only.

---

## 3. Vibe Coding Estimation & Sprint Breakdown

| Task ID | Story / Task Description | Vibe Coding (Dev) | Automated Testing | QA & Review | Total Est. | Actual Time |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: |
| **TASK-OLLAMA-01** | Backend Ollama payload options (`num_thread` limiter, `num_ctx` injection, & model registry 3b support) | 25m | 15m | 10m | **50m (0.8h)** | - |
| **TASK-OLLAMA-02** | Unit & regression test suite untuk guard payload Ollama | 15m | 20m | 10m | **45m (0.75h)**| - |
| **TASK-OLLAMA-03** | Petunjuk Eco/Thermal mode & Model Guidance di Frontend Settings (8-locale tri-sync) | 25m | 15m | 15m | **55m (0.9h)** | - |
| **TASK-OLLAMA-04** | Dokumentasi panduan konfigurasi & perbandingan model (`OLLAMA_OPTIMIZATION_GUIDE.md`) | 15m | 5m | 10m | **30m (0.5h)** | - |
| **Total** | | **80m** | **55m** | **45m** | **180m (3.0h)**| - |

---

## 4. Source Verification Gate

```bash
# Targeted backend checks
python -m pytest -c backend/pytest.ini -o addopts= backend/tests/test_pipeline_concurrency.py backend/tests/test_weak_local_timeline.py -q

# Frontend checks
(cd frontend && npm test)

# Full offline source gate (report outside repo)
python scripts/quality_gate.py --group contracts --report /tmp/autoclip-evidence/quality.json
```

---

## 5. Compatibility, Migration & Rollback Notes

- **Data / Config Compatibility**: Tidak ada perubahan struktur database SQLite. Penambahan parameter payload sepenuhnya kompatibel ke belakang dengan API Ollama dan OpenAI-compatible endpoint.
- **Rollback / Fallback**: Jika server lokal versi lama tidak mengenali parameter `options`, `backend/core/llm_providers.py` telah memiliki mekanisme fallback retrying otomatis seperti pada penanganan parameter `think`.
