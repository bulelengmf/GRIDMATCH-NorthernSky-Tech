# ARCHITECTURE — GRIDMATCH (Flutter • Tablet Android)

> **Tagline:** *"Short break, sharp calls."*
>
> **Platform Target:** Native Android Tablet App (**Flutter**, **Full Landscape Only**, **Android 14+ / API 34+**)
>
> **Sifat Aplikasi:** **100% *Offline-First*** — tanpa internet, tanpa login, dan tanpa *cloud* pada MVP v0.1.

---

## 1. Keputusan Teknis Utama (Rekomendasi Terbaik 2026)

| Lapisan | Pilihan | Alasan Singkat |
| :--- | :--- | :--- |
| **Framework** | **Flutter (Stable terbaru)** + Dart | Satu basis kode rapi, performa UI 60–120fps halus di tablet Android modern, dan familiar untuk tim. |
| **State Management** | **Riverpod (`flutter_riverpod`)** | Standar modern Flutter yang ringan, aman terhadap *null/type*, mudah diuji, dan sangat rapi memisahkan state jam pertandingan (*stop-clock*), daftar *event*, serta kanvas coretan video tanpa menyebabkan seluruh layar *re-render*. |
| **Database Lokal** | **Drift (SQLite)** | **Bukan Supabase** di v0.1 karena aplikasi wajib **100% offline di dalam GOR** dan **tanpa backup/cloud**. Drift (SQLite) justru **sangat ringan** (data teks & koordinat coretan 1 laga hanya berukuran puluhan KB), instan (*0ms latency*), tahan banting untuk relasi `matches → events → drawings`, dan siap disinkronkan ke **Supabase** nanti pada v0.2+ bila dibutuhkan. |
| **Pemutar Video** | **`media_kit`** *(atau `video_player`)* | Mendukung pemutaran file lokal `.mp4` resolusi tinggi di Android modern dengan *seeking* (lompat detik) cepat untuk fitur **virtual clipping** tanpa memotong file. |
| **Akses File Video** | **Referensi URI Asli** (`file_picker` + *Persistable URI Permission* Android) | **Tidak menyalin file video** ke folder internal aplikasi — menghemat ruang penyimpanan tablet (video 20 menit tetap 1 file utuh). |
| **Coret Video (*Telestration*)** | **Flutter `CustomPainter` + Data Vektor Lokal** | Coretan bebas, kotak, lingkaran, dan panah disimpan sebagai titik koordinat `(x, y)` ter-normalisasi (`0.0–1.0`) di dalam Drift (SQLite) sehingga muncul kembali saat klip dibuka ulang, tajam di resolusi apa pun, dan **tidak merender ulang MP4**. |
| **Input Stylus / Pen** | **`Listener` (`PointerDeviceKind.stylus`)** | Membedakan sentuhan **stylus/pen** dan jari di Android modern (mendukung tekanan *pressure* dasar dan *palm rejection* sederhana saat menggambar di atas video). |
| **Target Android** | **`minSdk = 34` (Android 14+)**, **`targetSdk = 35/36`** | Sesuai kebutuhan performa tinggi jangka panjang dan perangkat tablet modern dengan dukungan *stylus* yang optimal. |
| **Distribusi v0.1** | **APK Sideload** (`flutter build apk --release`) | Langsung dipasang ke tablet uji tanpa menunggu proses *review* Google Play Store. |

---

## 2. Alur Data & Arsitektur Modul

Sistem dibagi menjadi **4 lapis terpisah** agar tetap ringan saat beban fitur bertambah di masa depan:

1. **Presentation Layer (`features/*/presentation`)**
   * Hanya menampilkan UI (*landscape*) dan meneruskan aksi pengguna ke Riverpod *notifier*.
   * Layar utama: `MatchListScreen`, `MatchSetupScreen`, `BoardEditorScreen` (*drag & drop*), `LiveTaggerScreen`, `ClipPlayerScreen` (*telestration*), dan `HalftimeReviewScreen`.
2. **State Layer (`features/*/application`)**
   * Riverpod mengelola:
     * `matchClockProvider` — *stop-clock* akurat (`Start` / `Pause` / `Half 1 & 2`).
     * `activeBoardProvider` — daftar tombol pilihan hasil *drag & drop* (4 hingga 16+ tombol).
     * `eventControllerProvider` — *1-tap* / *2-tap* tagging, *Undo*, *auto scoreboard* saat `Goal`.
     * `telestrationProvider` — tumpukan garis/bentuk vektor aktif, warna (`Yellow`, `Red`, `White`), `Undo`, `Clear`.
3. **Data Layer (`core/database`)**
   * **Drift (SQLite)** menyimpan 4 tabel utama:
     * `matches` — metadata laga (`home_name`, `opponent_name`, `video_uri`, `kickoff_offset_ms`, `half`, `created_at`).
     * `tag_presets` — susunan tombol aktif hasil *drag & drop* (urutan grid & warna kategori).
     * `match_events` — seluruh kejadian (`clock_ms`, `video_ms`, `team`, `button_key`, `clip_start_ms`, `clip_end_ms`, `court_x`, `court_y`, `is_starred`).
     * `event_drawings` — daftar garis/bentuk vektor coret video yang terikat ke `event_id` & `video_ms`.
4. **Domain / Logic Layer (`core/logic`)**
   * `clip_math.dart` — menghitung `[clip_start_ms, clip_end_ms]` dari *Lead/Lag* dan sinkronisasi 1 titik `Kick-off`.
   * `halftime_insight.dart` — mesin aturan lokal (`IF/THEN`) untuk menghasilkan **1–2 kalimat kesimpulan otomatis** dan memilih **Top 3 Highlight Clips** tanpa internet.

---

## 3. Struktur Folder Proyek

```text
lib/
├── main.dart
├── app.dart                         # MaterialApp, Poppins theme, kunci orientasi landscape
├── core/
│   ├── theme/
│   │   ├── app_colors.dart          # Token warna putih + warna semantik fungsi tombol
│   │   └── app_theme.dart           # Poppins + sudut 12dp + tactile button style
│   ├── database/
│   │   ├── app_database.dart        # Skema Drift (SQLite) & migrasi
│   │   └── tables/                  # matches, tag_presets, match_events, event_drawings
│   ├── config/
│   │   └── button_bank.dart         # Daftar 16 default + semua tombol tambahan (label Inggris)
│   └── logic/
│       ├── clip_math.dart           # Lead/Lag & sinkronisasi offset video
│       └── halftime_insight.dart    # Aturan 1-2 kalimat kesimpulan & Top 3 Clips
└── features/
    ├── matches/                     # Daftar & setup laga + pilih URI video lokal
    ├── board_editor/                # Drag & drop Button Bank → Active Board
    ├── tagger/                      # Scoreboard strip, grid tombol 1-tap/2-tap, Event Log
    ├── player/                      # Video player + Telestration Canvas (stylus/pen)
    └── halftime_review/             # Statistik, kesimpulan otomatis, Manual Court Map, Top 3
```

---

## 4. Kontrak Data Inti (Contoh `match_events` & `event_drawings`)

```json
{
  "event": {
    "id": "evt_001",
    "match_id": "match_2026_12_27",
    "half": 1,
    "clock_ms": 745000,
    "video_ms": 812500,
    "team": "home",
    "button_key": "goal",
    "label": "Goal",
    "clip_start_ms": 806500,
    "clip_end_ms": 815500,
    "court_x": 0.86,
    "court_y": 0.48,
    "is_starred": true
  },
  "drawings": [
    {
      "tool": "arrow",
      "color": "#FACC15",
      "stroke_width": 4.0,
      "points": [[0.42, 0.30], [0.65, 0.44]]
    }
  ]
}
```

---

## 5. Catatan Penting Performa & Kesiapan Masa Depan

* **Kenapa tidak Supabase sekarang?** Tanpa internet di dalam GOR, *cloud database* justru menghambat kecepatan *1-tap tagging* dan menambah beban konfigurasi auth/sync yang tidak masuk MVP v0.1. Dengan **Drift (SQLite)** di balik *repository pattern*, nanti di v0.2+ kita tinggal menambahkan lapisan sinkronisasi **Supabase** tanpa membongkar UI atau state Riverpod.
* **Kesiapan Video Besar:** Akses melalui *Persistable URI* memastikan tablet Android 14+ tidak kehilangan izin file saat aplikasi ditutup, sekaligus menjaga penggunaan memori aplikasi tetap kecil.