---
name: campaign-clipper
description: Interactive short-form video clipping engine for marketing, film, crypto, and affiliate campaigns. Collaborates with clip.sh and AutoClip, guides raw asset placement in samples/, interviews for campaign briefs (mandatory elements, hook, narasi, CTA, bumper, hashtags, do's & don'ts), and produces compliant 9:16 vertical video packages.
---

# 🎬 Campaign Clipper: Brief to 9:16 Publish-Ready Package

Skill spesialis untuk mengubah brief campaign promosi (film, crypto, webinar, produk/affiliate) menjadi video vertikal 9:16 berkualitas tinggi untuk **TikTok, Instagram Reels, dan YouTube Shorts**. 

Skill ini berkolaborasi erat dengan launcher interaktif `./clip.sh`, mesin AI lokal AutoClip (Ollama), dan modul perakitan FFmpeg untuk mematuhi 100% aturan campaign (elemen wajib, narasi, bumper ending, CTA, dan do's & don'ts).

---

## 🚀 Kapan Menggunakan Skill Ini

Gunakan skill ini ketika:
1. Pengguna memberikan teks materi brief campaign (seperti contoh campaign film **3726 MDPL** atau crypto **Suli Short Bitcoin**).
2. Pengguna meminta bantuan membuat klip promosi, affiliate, atau campaign media sosial dari bahan mentah video/Google Drive.
3. Pengguna ingin memastikan video hasil editan lolos kurasi review campaign (durasi, hook, CTA, hashtag wajib, dan kepatuhan aturan).

---

## 📋 Protokol Eksekusi 5 Tahap (5-Phase Workflow)

```
┌────────────────────────────────────────────────────────┐
│ Phase 1: Intake & Parse Brief Campaign                  │
│ • Ekstraksi elemen wajib, narasi, CTA, & do's/don'ts   │
└───────────────────────────┬────────────────────────────┘
                            │
┌───────────────────────────▼────────────────────────────┐
│ Phase 2: Staging Bahan Mentah (samples/<campaign>/)    │
│ • Panduan folder & unduh aset (Drive / medsos / lokal) │
└───────────────────────────┬────────────────────────────┘
                            │
┌───────────────────────────▼────────────────────────────┐
│ Phase 3: Eksekusi Klip (clip.sh / AutoClip / FFmpeg)   │
│ • Transkripsi AI lokal Ollama + hook detection         │
│ • Multi-layer 9:16 video assembly + bumper + B-roll    │
└───────────────────────────┬────────────────────────────┘
                            │
┌───────────────────────────▼────────────────────────────┐
│ Phase 4: Quality & Compliance Audit Gate               │
│ • Cek durasi, hook 5 detik, bumper, do's & don'ts      │
└───────────────────────────┬────────────────────────────┘
                            │
┌───────────────────────────▼────────────────────────────┐
│ Phase 5: Delivery Paket Publikasi Siap Upload          │
│ • Video MP4 final + Caption berstruktur + Hashtag      │
└────────────────────────────────────────────────────────┘
```

---

## 📌 Phase 1: Intake & Parse Brief Campaign (Interview)

Ketika menerima materi brief, langsung ekstraksi atau tanyakan komponen kunci berikut:

1. **Judul Campaign & Brand**: (misal: *Film 3726 MDPL*, *Suli Short Bitcoin*)
2. **Elemen Wajib Video**:
   - Footage spesifik (misal: trailer resmi, BTS, foto kalender PnL, post medsos).
   - Penampilan wajah/tokoh (misal: wajah Suli dalam 5 detik pertama).
   - Bumper akhir (misal: bumper tanggal tayang + sponsor Dilan Matcha).
3. **Durasi & Hook Rules**:
   - Rentang durasi total (misal: 10 – 120 detik).
   - Batas hook luar (misal: max 40% durasi total).
   - Hook visual di awal (3–5 detik pertama wajib memancing atensi).
4. **Narasi Wajib**:
   - Jika brief memiliki beberapa opsi narasi (misal: *Cinta & Trauma*, *Petualangan Rinjani*, *Berdamai dengan Masa Lalu*), **konfirmasi pilihan narasi ke pengguna** sebelum rendering.
5. **Call To Action (CTA) & Ending**:
   - Teks CTA wajib (misal: *"Nonton 3726 MDPL 3 Desember 2026 di Bioskop"*).
6. **Do's & Don'ts (Kepatuhan Hukum & Review)**:
   - Larangan klaim profit pasti / ajakan investasi ("pasti cuan", "dijamin").
   - Larangan menyebut broker / exchange pihak ketiga atau logo sponsor lain.
   - Larangan isu politik, SARA, hoaks, atau engagement palsu (bot/ads).
   - Larangan hashtag terlarang (misal: dilarang tag/hashtag Falcon pada materi 3726 MDPL).
7. **Aturan Caption & Hashtag**:
   - Akun wajib di baris pertama deskripsi (misal: TikTok `@...`, Instagram `@...`).
   - Hashtag wajib yang tidak boleh terlewat (misal: `#3726MDPL #rinjani`).
8. **Aset Pendukung & Dinamika Visual (Opsional)**:
   - Tanyakan apakah ada B-roll, video reaksi, screen recording, packshot produk, atau BGM yang bisa disisipkan agar video tidak monoton.

---

## 📂 Phase 2: Panduan Staging Bahan Mentah (`samples/`)

Instruksikan pengguna untuk menaruh bahan mentah ke dalam subfolder `samples/` agar rapi dan terisolasi:

```
samples/
├── 3726mdpl/
│   ├── trailer_hero.mp4
│   ├── bumper_ending.mp4
│   └── raw_footage/
└── suli_short/
    ├── suli_story.mp4
    ├── pnl_calendar.png
    ├── cryptowave_post.png
    ├── broll/          # Video tambahan / footage pendukung (opsional)
    └── bgm/            # Musik latar sesuai mood (opsional)
```

### Tips Pengambilan Aset:
- **Google Drive**: Dapatkan link file langsung dengan `gdown <DRIVE_URL>` atau instruksikan pengguna mendownload file video ke `samples/<folder>/`.
- **Instagram / TikTok**: Gunakan `yt-dlp` jika URL publik tersedia:
  ```bash
  yt-dlp -o "samples/<campaign>/raw_video.%(ext)s" "<URL>"
  ```

---

## ⚡ Phase 3: Kolaborasi dengan `clip.sh` & Pipeline AutoClip

Ada 2 mode pemrosesan tergantung jenis materi:

### Mode A: Single Source Video (Menggunakan `clip.sh`)
Jika video utama adalah video panjang (wawancara, podcast, review, vlog):
```bash
# Mode Interaktif (menampilkan menu pilihan video di samples/)
./clip.sh

# Atau mode langsung dengan path
./clip.sh samples/<campaign>/podcast.mp4 samples/<campaign>/podcast.srt
```
AutoClip akan menggunakan **Ollama local AI (`qwen2.5-coder:7b`)** dengan pengaturan daya tahan CPU/VRAM yang sudah dioptimasi untuk menganalisis highlight dan hook.

### Mode B: Multi-Asset & Dynamic Storytelling Assembly (Scripted FFmpeg Assembly)
Jika brief mewajibkan perakitan beberapa footage atau ingin membuat potongan podcast/talking-head terasa lebih hidup dan tidak monoton, buat script render khusus (`render_<campaign>.py`) dengan standar berikut:
1. **Struktur Alur Multi-Act (Non-Linear Flow)**:
   - Rangkai alur **Act 1 (Hook 0–5s dari momen paling kuat)** → **Act 2 (Bridge / Main Story)** → **Act 3 (Edukasi / CTA & Bumper)**, bukan sekadar potongan lurus satu segmen.
2. **Anti-Monotony Visual (B-Roll, J-Cut/L-Cut, Split-Screen)**:
   - **B-Roll Cutaway**: Pertahankan audio pembicara tetap berjalan mulus (J-cut / L-cut) sambil mengganti visual ke video B-roll, packshot produk, atau footage lain selama 2–4 detik setiap 4–7 detik agar mata tidak bosan.
   - **Split-Screen / PiP**: Untuk materi podcast + visual pendukung, gunakan tata letak atas-bawah (misal atas: B-roll/produk, bawah: pembicara) atau *picture-in-picture*.
3. **Pacing & Dynamic Framing**:
   - Pangkas jeda hening (*dead air*) dengan *jump-cut* rapat.
   - Variasikan framing antar potongan (misal *medium shot* ↔ *close-up* crop ringan, atau *slow zoom-in* halus `1.0` → `1.08x`) supaya layar tidak statis.
4. **Audio Layering & Transisi Natural**:
   - Gunakan *audio crossfade* singkat (`acrossfade=d=0.08`–`0.15`) antar sambungan Act agar suara tidak terdengar putus kasar.
   - Jika ada BGM di `bgm/`, campurkan pada level rendah (`volume=0.10`–`0.15` atau *ducking* di bawah vokal) dengan *fade-in/fade-out* halus.
5. **Vertical 9:16 Canvas**: Konversi ke 1080x1920 dengan latar belakang blur adaptif (`scale=1080:1920:force_original_aspect_ratio=increase,boxblur=20:5`).
6. **Hook Overlay (0:00 - 0:04)**: Pasang teks headline atau foto/grafik di area tengah-bawah yang aman (`drawtext` dengan escaping rapi `\:`).
7. **Safe Area Protection**: Letakkan teks dan subtitle di antara `y: 400` dan `y: 1400` agar tidak tertutup tombol TikTok/Reels di sisi kanan atau caption di bagian bawah.
8. **Bumper Concatenation**: Gabungkan video utama dengan bumper ending wajib (resample frame rate `r=30`, sample rate `ar=44100` atau `48000`, audio stereo).

---

## 🛡️ Phase 4: Quality & Compliance Audit Gate

Sebelum memberikan hasil ke pengguna, lakukan verifikasi mandiri terhadap 6 checklist ini:

- [ ] **Check 1: Durasi Sesuai Aturan**: Total durasi berada dalam batas minimal dan maksimal brief (misal: 10s - 120s).
- [ ] **Check 2: Hook 5 Detik Pertama**: Elemen kunci atau wajah tokoh wajib muncul di detik 0–5.
- [ ] **Check 3: Bumper & CTA Sempurna**: Bumper penutup dan teks CTA wajib hadir lengkap tanpa terpotong audio.
- [ ] **Check 4: Angka & Fakta Akurat**: Angka nominal (seperti PnL $54.500 USD / Rp 1 Miliar atau tanggal rilis 3 Desember) sama persis dengan materi brief.
- [ ] **Check 5: Do's & Don'ts Clear**: Tidak ada kata-kata terlarang (janji cuan, rekomendasi beli koin, sponsor luar, tag dilarang).
- [ ] **Check 6: Safe Area & Subtitle**: Teks tidak menabrak wajah subjek dan tidak tenggelam di luar batas layar.
- [ ] **Check 7: Ritme Visual & Audio Natural**: Tidak ada segmen statis >6–8 detik tanpa variasi framing/B-roll/teks, tidak ada *dead air* panjang, sambungan antar-act halus, dan BGM tidak menenggelamkan vokal.

---

## 📦 Phase 5: Delivery Paket Publikasi

Berikan output final kepada pengguna dalam format rapi:

### 1. File Video Final
- Path lokal absolut/relatif: `samples/<campaign>/final_<name>.mp4`
- Spesifikasi: Durasi (detik), Resolusi (1080x1920 9:16), Ukuran file.

### 2. Copywriting / Caption Siap Posting
```markdown
[Baris 1 Tag Akun Wajib: @akun_tiktok / @akun_ig]

[Hook / Narasi yang memikat audiens dan relevan dengan opsi narasi terpilih]

[Body caption ringkas / storytelling]

[CTA Wajib: misal "Nonton 3726 MDPL 3 Desember 2026 di Bioskop!"]

[Hashtag Wajib]
#tag1 #tag2 #tag3
```

### 3. Rekomendasi Musik & Jadwal Posting
- Rekomendasi sound trending yang cocok dengan mood (sinematik / dramatis / edukatif / beat tinggi).
- Jam posting optimal untuk target audiens (misal 12:00 - 13:00 atau 18:30 - 20:30 WIB).
