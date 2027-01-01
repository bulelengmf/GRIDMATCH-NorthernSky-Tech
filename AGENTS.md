# AGENTS.md — GRIDMATCH (Flutter • Tablet Android)

> Dokumen ini adalah aturan main wajib bagi **Google Antigravity** saat merancang, menulis, mengedit, atau memperbaiki kode di proyek **GRIDMATCH** *(by Northern Sky)*.

---

## 1. Purpose & Tooling
* **AI Tool Utama:** **Google Antigravity** (App / IDE / CLI).
* **Konteks Proyek:** Aplikasi **Native Android Tablet (Flutter, Full Landscape, Android 14+ / `minSdk 34`)** yang **100% *offline-first***.

---

## 2. General Rules (Batas Kemandirian Ketat)

1. **Wajib Baca 3 Dokumen Utama Sebelum Ngoding:**
   * Sebelum membuat atau mengubah fitur baru, selalu rujuk **`PRD.md`**, **`DESIGN_SYSTEM.md`**, dan **`ARCHITECTURE.md`**.
   * Jangan pernah mengubah arah produk menjadi *website*, menambahkan login/cloud/Supabase di v0.1, atau memotong video menjadi file MP4 baru.
2. **Aturan Penambahan Struktur / *Package*:**
   * **Diperbolehkan** menambah folder/file pendukung atau *package* Flutter ringan (`pubspec.yaml`) jika memang benar-benar dibutuhkan untuk memenuhi fitur MVP v0.1.
   * **Wajib lapor secara eksplisit setelah selesai:** sebutkan nama *package*/folder yang ditambahkan, alasannya, dan dampak singkatnya terhadap ukuran/performa aplikasi.
3. **Wajib Minta Izin Sebelum Perubahan Berisiko:**
   * Minta persetujuan terlebih dahulu sebelum: menghapus atau mengganti nama file inti, mengubah skema tabel **Drift (SQLite)** atau kontrak data `match_events`/`event_drawings`, serta menambah fitur di luar ruang lingkup `PRD.md` (multi-kamera, formasi/nomor punggung, login/cloud, AI otomatis, export MP4).
4. **Bekerja Bertahap:**
   * Kerjakan 1 fitur atau 1 layar dalam satu langkah kecil agar mudah diuji langsung di emulator atau tablet Android.

---

## 3. Code Guidelines & Standar Wajib

* **Bahasa Komunikasi & Kode:**
  * Penjelasan AI kepada pengguna dan komentar logika di dalam kode ditulis dalam **Bahasa Indonesia** yang jelas dan ringkas.
  * Nama file, class, variabel, fungsi, *key* database, dan **seluruh teks UI aplikasi** wajib dalam **Bahasa Inggris**.
* **Pemisahan Logika dari UI (*Strict Separation*):**
  * Widget/Screen di `features/*/presentation` **hanya boleh** mengatur tata letak dan interaksi pengguna.
  * Seluruh perhitungan *Lead/Lag*, sinkronisasi `Kick-off`, aturan kesimpulan jeda (`IF/THEN`), pengelolaan *stop-clock*, dan query **Drift (SQLite)** wajib ditaruh di `core/logic`, `core/database`, atau Riverpod *notifier*.
* **4 Status UI Wajib di Setiap Layar/Data:**
  * **Loading State:** tampilkan indikator pemuatan ringan (bukan layar kosong).
  * **Empty State:** tampilkan pesan ramah dan aksi jelas (contoh: *"No matches yet — create your first match."*).
  * **Error State:** tangani kegagalan baca/izin file video `.mp4`, database error, atau format tidak didukung dengan pesan yang mudah dipahami.
  * **Success Feedback:** beri umpan balik singkat (*toast/snackbar* atau *haptic feedback*) saat *tag* tersimpan, *layout drag & drop* disimpan, atau *Undo* dijalankan.
* **Kualitas & Performa Tablet Android:**
  * Kunci orientasi **landscape** di seluruh aplikasi; gunakan font **Poppins** dan *tabular numbers* (`tnum`) untuk papan skor dan jam.
  * Gunakan `Listener` (`PointerDeviceKind.stylus`) untuk membedakan input **pen/stylus** dan jari pada *Telestration Canvas*.
  * Pastikan `flutter analyze` bebas *error* setiap kali selesai melakukan perubahan kode.

---

## 4. Security & Privacy Best Practices

* **100% Lokal di Tablet:** Video rekaman `.mp4`, data pertandingan, peta titik lapangan, dan vektor coret video **dilarang keras dikirim ke server, API pihak ketiga, atau layanan cloud mana pun** pada MVP v0.1.
* **Validasi File Video:** Selalu periksa ekstensi/MIME file video yang dipilih pengguna dan tangani kasus jika izin URI (*Persistable URI Permission*) dicabut atau file asli dipindah/dihapus dari memori tablet.
* **Proteksi `.gitignore`:** Pastikan file video (`.mp4`, `.mov`, `.mkv`), file rahasia (`.env*`), keystore rilis (`*.jks`, `*.keystore`), dan folder build tidak pernah masuk ke repositori Git.

---

## 5. Useful Commands (Flutter Android)

* `flutter pub get` — pasang dependensi di `pubspec.yaml`
* `dart run build_runner build --delete-conflicting-outputs` — generate kode **Drift (SQLite)** / Riverpod
* `flutter analyze` — cek *lint* & potensi *bug* kode Dart (wajib dijalankan tiap selesai perubahan)
* `flutter run` — jalankan aplikasi ke tablet Android / emulator yang terhubung
* `flutter build apk --release` — buat file `.apk` rilis untuk dipasang langsung (*sideload*) ke tablet Android