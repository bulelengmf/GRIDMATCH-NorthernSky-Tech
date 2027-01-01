# TASKS.md — Rencana Kerja Bertahap GRIDMATCH (MVP v0.1)

> **Aturan Eksekusi untuk Antigravity:**
> Kerjakan **1 fase/tugas dalam satu waktu**. Setiap selesai 1 tugas: jalankan `flutter analyze`, pastikan tidak ada error, lalu laporkan file/package apa saja yang ditambahkan atau diubah sebelum lanjut ke tugas berikutnya.

## Fase 1 — Fondasi Proyek & Tema
- [ ] **1.1 Setup Proyek Flutter Android Tablet:** Kunci orientasi `landscapeLeft` / `landscapeRight`, atur `minSdk = 34` (Android 14+), dan rapikan struktur folder `lib/core/` serta `lib/features/`.
- [ ] **1.2 Setup Design System (`DESIGN_SYSTEM.md`):** Terapkan font **Poppins**, token warna (`#F4F6F9` canvas, `#FFFFFF` primary, warna semantik fungsi tombol), *tabular numbers* (`tnum`), dan widget tombol taktil bergaya *sport-game* (`12dp` radius, border bawah tebal).
- [ ] **1.3 Setup Database Lokal (Drift / SQLite):** Buat 4 tabel (`matches`, `tag_presets`, `match_events`, `event_drawings`), jalankan `build_runner`, dan pastikan koneksi offline berjalan mulus.
- [ ] **1.4 Kamus `button_bank.dart`:** Definisikan 16 tombol default + seluruh tombol tambahan (seluruh label **Bahasa Inggris**, lengkap dengan aturan `1-tap` vs `2-tap`, *Lead/Lag*, dan kategori warna).

## Fase 2 — Setup Laga & Kustomisasi Tombol
- [ ] **2.1 `MatchListScreen`:** Beranda daftar laga tersimpan + tombol `+ New Match` + kondisi wajib (*loading*, *empty state*, *error*).
- [ ] **2.2 `MatchSetupScreen`:** Input `Home` vs `Opponent`, pilih mode **`Live / Fake Live`** (tanpa video) atau **`Post-Match`** (pilih referensi URI video `.mp4` lokal tanpa menyalin file), serta tombol `Customize Board` & `Start Match`.
- [ ] **2.3 `BoardEditorScreen` (Drag & Drop):** *Split-view* `Button Bank` (kiri) → `Active Board` (kanan). Mendukung *drag & drop* (mis. pasang 4 tombol, 6 tombol, atau 16+ tombol), hapus tombol, *reorder*, `Reset to Default (16)`, `Clear All`, dan `Save Layout` ke Drift.

## Fase 3 — Layar Tagging Utama
- [ ] **3.1 `Scoreboard Strip` & Stop-Clock:** Header gelap (`#0F172A`) berisi skor `Home - Opponent` (otomatis bertambah saat `Goal` ditekan), `1st Half / 2nd Half`, jam `Start / Pause`, *toggle* tim `HOME / OPPONENT`, `Undo`, dan tombol `Halftime Review`.
- [ ] **3.2 `LiveTaggerScreen` (Grid + Event Log):** Grid tombol responsif dari hasil *drag & drop*, pencatatan `1-tap` / `2-tap` + *haptic feedback* + toast singkat, serta panel kanan `Event Log` dengan ikon `Star`.

## Fase 4 — Pemutar Klip Virtual & Coret Video (Stylus/Pen)
- [ ] **4.1 Logika `clip_math.dart`:** Perhitungan rentang `[clip_start_ms, clip_end_ms]` dan sinkronisasi 1 titik acuan peluit **`Kick-off`** (`00:00`) untuk mode *Fake Live*.
- [ ] **4.2 `ClipPlayerScreen` (Virtual Clipping):** Putar file `.mp4` lokal langsung melompat ke rentang detik kejadian **tanpa memotong/membuat file MP4 baru**.
- [ ] **4.3 `Telestration Overlay` (`CustomPainter`):** Alat coret `Freehand`, `Box`, `Circle`, `Arrow` + 3 warna (`Yellow`, `Red`, `White`) + `Undo` / `Clear`, membedakan input **stylus/pen** (`PointerDeviceKind.stylus`) vs jari, dan tersimpan sebagai vektor `(x, y)` di tabel `event_drawings`.

## Fase 5 — Laporan Jeda Babak & Finalisasi v0.1
- [ ] **5.1 Logika `halftime_insight.dart`:** Mesin aturan lokal (`IF/THEN`) untuk 1–2 kalimat kesimpulan otomatis dan seleksi **Top 3 Highlight Clips**.
- [ ] **5.2 `HalftimeReviewScreen` (1 Layar Landscape):** Kartu statistik `Home vs Opponent` (klik angka → putar klip), kotak kesimpulan otomatis, **Manual Court Map** (ketuk lapangan 2D untuk taruh pin / putar klip), dan **Top 3 Highlight Clips**.
- [ ] **5.3 Uji Coba & Build APK:** Jalankan `flutter analyze` bebas error, tes mode pesawat (*offline*), uji di tablet Android target (layar + *stylus*), lalu build `flutter build apk --release`.