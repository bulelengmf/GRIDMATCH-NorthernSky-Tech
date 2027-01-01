# PRD — GRIDMATCH (by Northern Sky)

> **Tagline:** *"Short break, sharp calls."*  
> **Versi Dokumen:** MVP v0.1 | **Status:** Terpisah dari proyek TOTO  
> **Platform Target:** **Aplikasi Tablet Android (*Native Android Tablet App*, APK)** — **100% *offline-first*, TANPA website**  
> **Aturan Bahasa:** Dokumen PRD berbahasa Indonesia; seluruh UI, tombol, istilah futsal, dan *tagline* di dalam aplikasi wajib berbahasa Inggris.

---

## 1. Nama & Jenis Aplikasi

* **Nama Produk:** **GRIDMATCH** *(by Northern Sky)*
* **Jenis Aplikasi:** Aplikasi **Android khusus tablet** (dioptimalkan untuk layar lanskap/horizontal) untuk analisis pertandingan futsal secara *offline* — menggabungkan papan *tagging* yang bisa dikustomisasi (*drag & drop*), pemutar klip virtual instan dari file video lokal di tablet, coret video (*telestration*), dan layar laporan jeda babak.
* **Alasan Tanpa Website:** Pengalaman sentuh layar tablet yang responsif, akses file video lokal berukuran besar (tanpa batasan kuota/memori *browser*), serta keandalan penuh saat offline di dalam gedung olahraga (GOR).

---

## 2. Masalah Utama (Problem)

### Masalah Utama (100% Fokus ke Pelatih)
1. **Tempo cepat & sudut pandang terbatas:** Tempo futsal yang tinggi membuat pelatih sulit mengingat detik pasti penyebab kesalahan, sementara pandangan dari pinggir lapangan kerap terhalang pemain atau wasit.
2. **Waktu jeda sangat sempit:** Dari survei 9 pelatih futsal (`Jawaban Riset Coach — BacaLaga`), **7/9 pelatih** hanya memiliki **2–4 menit waktu bersih** untuk bicara taktik (2/9 memiliki 5–7 menit), sehingga mudah bingung memprioritaskan masalah mana yang harus dibahas lebih dulu.
3. **Minim analis & kendala lapangan:** **7/9 pelatih** tidak memiliki analis/perekam khusus (4 memantau sendiri, 3 dibantu asisten yang fokus rotasi/fisik), atau laporan analis terlambat sampai ke *bench/locker room*. Di sisi lain, **9/9 pelatih** mengalami kendala sinyal di dalam GOR (8/9 kadang lambat saat ramai, 1/9 sering susah sinyal) dan **6/9** menilai pemasangan 3–4 HP terlalu repot atau sulit di turnamen padat.
4. **Sulit meyakinkan pemain:** Kendala terbanyak yang muncul (**4/9 pelatih**) adalah **kesulitan meyakinkan pemain tanpa bukti potongan video**.

### Masalah Sekunder (Catatan Internal — Bukan Target Keberhasilan v0.1)
* Tim internal Northern Sky belum memiliki alat pencatatan kejadian yang cepat dan berformat seragam sebagai bahan riset *dataset* AI pada tahap berikutnya. *(Catatan: keberhasilan MVP v0.1 tetap diukur 100% dari kebutuhan pelatih.)*

---

## 3. Target Pengguna (Target Users)

| Peran | Profil & Konteks Penggunaan |
| :--- | :--- |
| **Pengguna Utama (Pelatih)** | Pelatih futsal level **kampus dan semi-pro** *(segmen amatir/komunitas ditunda)*. Membutuhkan tampilan ringkas di tablet Android yang cepat dipahami saat jeda babak maupun evaluasi pasca-laga. |
| **Operator Tablet (Skenario Ganda)** | **Saat *live*:** tablet dapat dipegang asisten pelatih / operator / analis. **Saat *post-match*:** tetap nyaman dioperasikan langsung oleh pelatih sendiri. |
| **Pengguna Sekunder (Pemain)** | Menonton langsung layar tablet yang ditunjukkan pelatih kepada satu tim saat jeda atau latihan *(tidak memegang akun atau tablet masing-masing)*. |
| **Pengguna Internal (Northern Sky)** | Tim teknis/pelabel (6 orang) yang ke depannya dapat memanfaatkan struktur data dari aplikasi *(bukan fokus evaluasi v0.1)*. |

---

## 4. Tujuan Utama (Goal)

> *"Memungkinkan pelatih dan asisten futsal kampus/semi-pro mencatat momen penting laga, meninjau statistik inti, dan menunjukkan klip bukti langsung kepada tim dari satu tablet Android secara offline—baik saat jeda babak maupun setelah pertandingan."*

---

## 5. Fitur Inti MVP v0.1 vs Ditunda

### A. Fitur Wajib (MVP v0.1)

1. **Setup Laga & Impor Video Lokal dari Penyimpanan Tablet (Offline)**
   * Isi nama `Home` vs `Opponent`, pilihan babak (`1st Half` / `2nd Half`), dan dukungan *stop-clock* (`Start` / `Pause`).
   * **Mode *Post-Match*:** pilih 1 file video rekaman lokal (MP4) dari memori tablet Android lalu lakukan *tagging* sambil menonton.
   * **Mode *Live / Fake Live*:** *tagging* langsung saat laga tanpa video; begitu babak selesai, pilih file video lalu sinkronkan **1 titik acuan peluit `Kick-off`** (`00:00`).

2. **Custom Tagging Board (*Drag & Drop*, 1 Ketuk Utuh)**
   * Setiap tombol mewakili **1 kejadian utuh** — operator tidak perlu mengisi formulir sub-detail lagi setelah menekan tombol (*no double work*).
   * **Panel *Button Bank* → *Active Board*:** Pelatih bebas memilih dan menata tombol lewat ***drag & drop*** di layar sentuh tablet sesuai kebutuhan pertandingan (contoh: laga A hanya memasang **4 tombol** penting, laga B memasang **6 tombol**, laga C memasang **semua 16+ tombol**). Layout dapat disimpan sebagai *preset* laga.
   * **Kontrol inti tetap** (selalu tampil di luar grid kustom): `Home` / `Opponent` toggle, `Start` / `Pause` clock, `Half 1 / 2`, `Scoreboard` (otomatis bertambah saat `Goal` ditekan + bisa dikoreksi manual), `Undo last tag`, dan `Star / Highlight`.
   * **Aturan waktu klip:** *1-tap* untuk kejadian singkat (rentang otomatis *Lead/Lag*, nilai awal dapat disetel saat uji coba, misal ~6–8 detik sebelum hingga ~3–4 detik sesudah klik) dan *2-tap* (*Start/End*) untuk fase berdurasi panjang (`Attack`, `Defense`, `Power Play`).

3. **Pemutar Klip Virtual Instan (Tanpa Membuat File Klip Baru)**
   * Video mentah (misal 20 menit) **tetap utuh dan tidak dipotong menjadi file MP4 baru**.
   * Saat angka statistik atau riwayat kejadian diklik, pemutar video lokal langsung melompat dan memutar rentang waktu kejadian tersebut secara instan di tablet Android.

4. **Coret Video (*Telestration Overlay*)**
   * Saat klip diputar atau dijeda (*freeze frame*), pelatih dapat menggambar kasar di atas video menggunakan jari atau *stylus* tablet melalui lapisan kanvas (*overlay*): coretan bebas (*freehand*), **kotak/persegi**, lingkaran, panah, serta tombol `Undo` / `Clear`.
   * Coretan tidak merender ulang atau membuat file video baru.

5. **Layar Laporan Jeda Babak (*Halftime Review* — 1 Layar)**
   * **Angka utama (`Home` vs `Opponent`):** otomatis menyesuaikan tombol yang aktif dipakai di laga tersebut (contoh: Goals, Shots, Turnovers, Fouls, Set Pieces).
   * **1–2 kalimat kesimpulan otomatis** berbasis aturan logika lokal (bukan AI cloud), contoh: *"3 of 5 opponent shots occurred after a turnover."*
   * **Peta titik lapangan manual (*Manual Court Map*):** gambar lapangan futsal 2D tempat pelatih/operator dapat mengetuk lokasi titik kejadian (misal lokasi tembakan atau kehilangan bola).
   * **3 Klip Sorotan Jeda (*Top 3 Highlight Clips*):** 3 klip pilihan siap putar 1 ketuk (berasal dari tanda bintang atau prioritas kejadian seperti gol, kehilangan bola, dan peluang berbahaya).
   * **Semua item interaktif:** setiap angka, baris riwayat, dan titik peta dapat diklik untuk langsung melompat ke momen videonya.

6. **Penyimpanan Lokal Offline di Tablet Android**
   * Seluruh data laga, *preset* tombol *drag & drop*, catatan *event*, koordinat peta manual, dan coretan lokal tersimpan di database lokal perangkat Android sehingga tetap berjalan saat koneksi internet mati.

---

### B. Referensi *Button Bank* (Seluruh Label Aplikasi Bahasa Inggris)

Seluruh tombol dirapikan dari gabungan `Tagging Fitur.docx` dan `Fitur Tagging Analisis Futsal (full).docx`:

* **16 Tombol Default (Preset Awal — bebas dikurangi mis. jadi 4 atau ditambah):**  
  `Attack` *(2-tap)*, `Defense` *(2-tap)*, `Attack to Defense`, `Defense to Attack`, `Goal` *(auto Scoreboard)*, `Shot - Saved`, `Shot - Blocked`, `Shot - Off Target`, `Turnover`, `Foul` *(akumulatif)*, `Kick-in`, `Corner Kick`, `Free Kick`, `Kick-off`, `Power Play (5v4)` *(2-tap)*, `Def. Power Play (4v5)` *(2-tap)*.
* **Tombol Tambahan di *Button Bank* (opsional, bisa di-*drag & drop*):**
  * *Cards & Discipline:* `Yellow Card`, `Red Card`, `Penalty`, `10m Penalty`, `Handball`, `Dissent`.
  * *Technical Violations (terpisah dari Foul akumulatif):* `Violation - 4 Sec`, `Violation - Back Pass`, `Violation - Kick-in`, `Violation - Sub`.
  * *Detailed Restarts:* `Kick-in Short`, `Kick-in Medium`, `Kick-in Far`, `Corner - Near Post`, `Corner - Far Post`, `Corner - Second Line`, `Free Kick - Direct`, `Free Kick - Indirect`.
  * *Detailed Play & GK:* `4v3`, `GK Cooperation`, `Breaking Pressure`, `Individual`, `Interception`, `Clearance`, `Block`, `Assist`, `Key Pass`, `Through Pass`, `Parallel Pass`, `Pivot Play`, `1v1 Won`, `1v1 Lost`, `GK Catch`, `GK Parry`, `GK Short Throw`, `GK Long Throw`, `GK Rush Out`, `GK 1v1`.
* **Perbaikan dari Dokumen Sumber:**
  * Typo `GK Corporation` dibakukan menjadi `GK Cooperation`.
  * Sub-opsi `Right Foot` / `Left Foot` dihapus dari `Foul` karena terbawa dari kategori `Shot`.
  * `Foul` (akumulatif menuju penalti 10m) dipisahkan tegas dari `Violation` (pelanggaran teknis/aturan).

---

### C. Fitur yang Ditunda (*Out of Scope* v0.1)

* Versi website / *web browser* dan iOS (iPad).
* Multi-kamera (2–4 sudut) & sinkronisasi otomatis NTP/*timecode*.
* Formasi tim (`4-0`, `3-1`, `2-2`, `1-2-1`) serta profil & nomor punggung pemain.
* Login/akun pengguna, database *cloud*, pembayaran, dan *live streaming* WebRTC/RTMP.
* Pemotongan & ekspor file video MP4 terpisah (mis. FFmpeg / *share* WhatsApp).
* Deteksi otomatis AI (`YOLOv8`, `ByteTrack`, *action spotting*).

---

## 6. Ukuran Keberhasilan (Success Metrics — Fokus Penuh ke Pelatih)

1. **Kustomisasi & *1-Tap Tagging*:** Pelatih dapat memilih dan mengatur tombol via *drag & drop* (mulai dari 4 tombol saja hingga 16+ tombol), dan setiap kejadian dari tombol aktif tercatat dalam **1 ketuk** *(kecuali tombol fase berdurasi 2-tap)*.
2. **Kecepatan Laporan Jeda:** Laporan jeda babak (angka utama, 1–2 kalimat kesimpulan otomatis, 3 klip sorotan) siap dibuka dalam **≤ 3 menit** setelah peluit babak berbunyi dan video lokal terhubung.
3. **Kesiapan *Offline* di Tablet Android:** Seluruh alur inti (*custom tagging*, impor video lokal, putar klip instan tanpa membuat klip MP4 baru, coret video/*telestration*, peta titik lapangan manual, laporan jeda) berjalan normal **saat offline** di tablet Android.
4. **Validasi Lapangan:** Berhasil lolos uji coba langsung pada minimal **1 sesi latih tanding** bersama pelatih dan tim.