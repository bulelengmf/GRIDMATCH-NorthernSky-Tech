# SCREENS.md — User Flow & Tata Letak Layar GRIDMATCH

> **Platform:** Native Android Tablet (Flutter, **Full Landscape Only**, `≥ 840dp`)
> **Tema:** Light-First Tactical Game UI (`#F4F6F9` canvas, `#FFFFFF` primary, font **Poppins**)
> **Bahasa UI:** 100% **Bahasa Inggris**

---

## 1. Peta Alur Pengguna (End-to-End User Flow)

```text
[1. Match List Screen]
   ├── (+ New Match) ──► [2. Match Setup Screen]
   │                         ├── Pilih Mode: Live/Fake Live (tanpa video)
   │                         │   ATAU Post-Match (pilih file MP4 lokal via URI)
   │                         ├── (Edit Buttons) ──► [3. Board Editor (Drag & Drop)]
   │                         └── (Start Match)  ──► [4. Live / Post-Match Tagger]
   │                                                      ├── (Tap Klip di Event Log) ──► [5. Clip Player & Telestration]
   │                                                      └── (Halftime / Review)     ──► [6. Halftime Review (1 Screen)]
   │                                                                                         ├── Tap Angka / Top 3 / Pin Peta ──► [5. Clip Player & Telestration]
   │                                                                                         └── (Attach / Sync Video) jika mode Fake Live
   └── (Buka Laga Lama) ──► langsung ke [4. Tagger] atau [6. Halftime Review]
```

---

## 2. Rincian 6 Layar Utama (Tata Letak Landscape)

### Layar 1 — `MatchListScreen` (Beranda Offline)
* **Tujuan:** Pintu masuk utama untuk membuat laga baru atau melanjutkan laga yang tersimpan di Drift (SQLite).
* **Tata Letak:**
  * **Header Atas:** Logo/nama `GRIDMATCH`, tagline *"Short break, sharp calls."*, tombol utama **`+ New Match`**.
  * **Area Utama (Grid 2–3 kolom):** Kartu riwayat laga (nama `Home vs Opponent`, tanggal, skor akhir, badge status `No Video` / `Video Linked`).
* **Kondisi Wajib:** *Empty state* (`"No matches yet — tap + New Match to start."`) + *Loading* ringan + *Error* bila database gagal dibaca.

---

### Layar 2 — `MatchSetupScreen` (Setup Laga 30 Detik)
* **Tujuan:** Menyiapkan metadata laga, sumber video lokal, dan *preset* tombol sebelum peluit berbunyi.
* **Tata Letak (2 Kolom):**
  * **Kiri — Info Laga:** Input `Home Team`, `Opponent Team`, pilihan babak default (`1st Half`), serta status tombol aktif saat ini (`"Active Board: 16 buttons"` + tombol **`Customize Board`** menuju Layar 3).
  * **Kanan — Mode & Video:**
    * **Kartu A: `Live / Fake Live`** (tanpa video dulu; video `.mp4` bisa dipasang saat jeda).
    * **Kartu B: `Post-Match Video`** (tombol `Pick Local MP4` → menyimpan referensi URI asli tanpa menyalin file).
* **Aksi Bawah:** Tombol besar **`Start Match`**.

---

### Layar 3 — `BoardEditorScreen` (Custom Drag & Drop)
* **Tujuan:** Pelatih bebas memilih tombol mana saja yang tampil di tablet (misal hanya **4 tombol**, **6 tombol**, atau **16+ tombol**).
* **Tata Letak (Split-View Landscape):**
  * **Panel Kiri (±40%) — `Button Bank`:** Seluruh tombol (16 default + tambahan *Cards, Violations, Restarts, GK*) dikelompokkan berdasarkan warna fungsi/kategori (`Goal & Scoring`, `Attack`, `Defense`, `Restarts`, `Fouls & Turnover`, `Special/GK`).
  * **Panel Kanan (±60%) — `Active Board`:** Grid responsif tempat tombol di-*drop*. Mendukung geser urutan (*reorder*) dan tombol `x` untuk mengembalikan ke bank.
  * **Baris Bawah:** Penghitung jumlah tombol aktif, tombol cepat `Reset to Default (16)` / `Clear All`, dan **`Save Layout`**.
* **Feedback:** Saat diseret, tombol membesar tipis (`scale 1.05`) dan slot tujuan menampilkan garis putus-putus biru (`#2563EB`).

---

### Layar 4 — `LiveTaggerScreen` (Layar Tagging Utama)
* **Tujuan:** Mencatat kejadian secepat mungkin (**1-tap utuh**, tanpa isi ulang sub-detail; **2-tap** untuk fase berdurasi).
* **Tata Letak 3 Zona:**
  1. **Atas — `Scoreboard Strip` (`#0F172A`, tinggi tipis):**
     `Home [0] - [0] Opponent` | `1st Half · 00:00` (`Start`/`Pause`) | Toggle Tim **`HOME` / `OPPONENT`** | `Undo` | Tombol **`Halftime Review`**.
  2. **Tengah-Kiri (±75%) — `Active Board Grid`:**
     Grid tombol putih tegas-membulat (`12dp`) dengan aksen warna fungsi sesuai hasil *drag & drop* di Layar 3. Tombol `2-tap` (`Attack`, `Defense`, `Power Play`) menyala saat aktif berjalan.
     *(Jika mode **Post-Match**, di bagian atas grid muncul pemutar video ringkas dengan kontrol Play/Pause & lompat -5s/+5s.)*
  3. **Kanan (±25%) — `Event Log`:**
     Daftar riwayat terbaru di paling atas (`12:14 · Goal · Home`). Setiap baris punya ikon **Star** (tandai sorotan jeda) dan bisa diketuk langsung untuk membuka klip di Layar 5.
* **Feedback:** Getaran ringan (*haptic*) + *toast* kecil (`"Saved · 12:14"`) setiap ketuk tombol.

---

### Layar 5 — `ClipPlayerScreen` (Pemutar Klip Virtual & Coret Video)
* **Tujuan:** Memutar rentang kejadian secara instan **tanpa membuat file MP4 baru**, serta menggambar kasar (*telestration*) menggunakan jari atau **stylus/pen**.
* **Tata Letak:**
  * **Area Utama (Layar Penuh):** Pemutar video lokal (`media_kit` / `video_player`) dengan lapisan **`CustomPainter` overlay** di atasnya.
  * **Kontrol Atas:** Tombol `Back`, label kejadian (`Goal · 12:14 · Home`), dan penanda `Star`.
  * **Floating Pill Bar (Sisi Bawah — Coret Video):**
    * **4 Alat:** `Freehand`, `Box`, `Circle`, `Arrow`
    * **3 Warna:** `Yellow` (`#FACC15`), `Red` (`#EF4444`), `White` (`#FFFFFF`)
    * **2 Aksi:** `Undo`, `Clear`
  * **Kontrol Video Ringkas:** `Play/Pause`, `Replay Clip`, dan tombol geser `-5s / +5s`.
* **Aturan Data:** Semua garis tersimpan otomatis sebagai **vektor `(x, y)`** di tabel `event_drawings` (muncul lagi saat klip dibuka ulang).

---

### Layar 6 — `HalftimeReviewScreen` (Laporan Jeda 1 Layar)
* **Tujuan:** Dibaca pelatih dalam **1–2 menit** saat jeda dan ditunjukkan langsung ke pemain.
* **Tata Letak 3 Zona (Full Landscape):**
  * **Header Tipis:** `Halftime Review` | `1st Half / 2nd Half / All` | Tombol **`Attach / Sync Video`** (jika belum ada video / perlu samakan titik `Kick-off`) | `Back to Tagger`.
  * **Kiri Atas — Angka Utama & Kesimpulan:**
    * Kartu perbandingan **`Home` vs `Opponent`** (menyesuaikan tombol aktif, mis. *Goals, Shots, Turnovers, Fouls*). Setiap angka bisa diketuk untuk melihat daftar klipnya.
    * Kotak **Auto Insight (1–2 kalimat)** berbasis aturan lokal (`IF/THEN`), contoh: *"3 of 5 opponent shots occurred after a turnover."*
  * **Kiri Bawah — `Manual Court Map`:**
    * Gambar lapangan futsal 2D horizontal bersih. Ketuk area lapangan untuk menaruh pin titik kejadian secara manual (berwarna sesuai kategori); ketuk pin untuk langsung melompat ke klip videonya.
  * **Kanan — `Top 3 Highlight Clips`:**
    * 3 kartu klip besar siap putar 1 ketuk (berasal dari tanda `Star` atau prioritas otomatis: *Goal → Turnover → Chance/Set Piece*). Ketuk kartu langsung membuka Layar 5.