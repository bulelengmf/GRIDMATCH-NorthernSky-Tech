# DESIGN SYSTEM — GRIDMATCH (Android Tablet)

> **Tagline:** *"Short break, sharp calls."*
>
> **Platform Target:** Native Android Tablet App — **Full Landscape Only** (dioptimalkan untuk layar 10–11 inci, minimal width `≥ 840dp`)
>
> **Aturan Bahasa UI:** Seluruh teks, label tombol, dan istilah futsal di dalam aplikasi wajib **Bahasa Inggris**.

---

## 1. Brand Identity & Nuansa Visual

* **Konsep Utama:** **Light-First Tactical Game UI** — bersih, kontras tinggi di bawah lampu GOR, dan terasa **taktil seperti antarmuka game olahraga modern** (tombol terasa punya bobot/kedalaman tipis saat ditekan, respons instan, tanpa kesan aplikasi kantor yang kaku).
* **Mode Tema:** **Light Mode Only** di MVP v0.1 (memaksimalkan keterbacaan di lingkungan gedung olahraga terang).
* **Orientasi Layar:** **Terkunci *Landscape* (mendatar)**. Tidak mendukung *portrait* agar seluruh kontrol *tagging*, *scoreboard*, dan pemutar video selalu punya ruang napas yang lega.

---

## 2. Color Palette (Putih Utama + Warna Fungsi Tombol)

### A. Surface & Neutral (Dominan Putih Bersih)
| Token | Hex | Kegunaan |
| :--- | :--- | :--- |
| `bg.canvas` | `#F4F6F9` | Latar belakang utama aplikasi (putih abu-abu sangat lembut agar kartu putih menonjol) |
| `bg.surface` | `#FFFFFF` | **Primary Color** — permukaan kartu tombol, panel *Button Bank*, *dialog*, dan area kontrol |
| `bg.header` | `#0F172A` | Papan skor atas (*Scoreboard Strip*) agar angka skor dan jam langsung kontras dari jarak 1–2 meter |
| `border.subtle` | `#E2E8F0` | Garis tepi kartu & pemisah panel |
| `text.primary` | `#0F172A` | Teks utama (judul, label tombol, statistik) |
| `text.secondary` | `#475569` | Teks pendukung (*timestamp*, riwayat, label kecil) |

### B. Warna Semantik Tombol Tagging (Sesuai Fungsi & Kategori)
Prinsip gaya *game*: latar tombol tetap **putih bersih** dengan **border kiri/bawah tegas + aksen ikon/teks berwarna kategori**, dan berubah penuh menjadi warna aksen (atau *tint* tebal) saat ditekan (*pressed / active*).

| Kategori / Fungsi | Hex Utama | Hex *Soft Tint* | Contoh Tombol |
| :--- | :--- | :--- | :--- |
| **Goal & Scoring** | `#F59E0B` *(Gold/Amber)* | `#FEF3C7` | `Goal` *(auto Scoreboard)*, `Penalty`, `10m Penalty` |
| **Attack & Chances** | `#2563EB` *(Electric Blue)* | `#DBEAFE` | `Attack`, `Defense to Attack`, `Shot - Saved`, `Shot - Blocked`, `Shot - Off Target`, `Assist`, `Key Pass` |
| **Defense & Pressure** | `#475569` *(Steel Slate)* | `#E2E8F0` | `Defense`, `Attack to Defense`, `Breaking Pressure`, `Interception`, `Clearance`, `Block` |
| **Restarts / Set Pieces** | `#059669` *(Pitch Emerald)* | `#D1FAE5` | `Kick-off`, `Kick-in`, `Corner Kick`, `Free Kick` *(+ variasi detailnya)* |
| **Fouls, Cards & Turnover** | `#E11D48` *(Alert Crimson)* | `#FFE4E6` | `Turnover`, `Foul` *(akumulatif)*, `Yellow Card` (`#EAB308`), `Red Card` (`#DC2626`), `Violation - *` |
| **Special Situations / GK** | `#7C3AED` *(Tactical Violet)* | `#EDE9FE` | `Power Play (5v4)`, `Def. Power Play (4v5)`, `4v3`, `GK Cooperation`, `GK *` |

### C. Indikator Tim & Kontrol Sistem
* **`Home` Toggle:** `#0EA5E9` *(Sky Blue)*
* **`Opponent` Toggle:** `#F97316` *(Vibrant Orange)*
* **`Start / Active Clock`:** `#10B981` *(Emerald Green)*
* **`Pause Clock`:** `#F59E0B` *(Amber)*
* **`Undo Last Tag`:** `#FFFFFF` dengan border `#CBD5E1` & ikon `#334155`
* **`Star / Highlight`:** `#F59E0B` *(Gold Star)*

---

## 3. Tipografi (Poppins)

Menggunakan keluarga font **Poppins** di seluruh aplikasi untuk memperkuat karakter modern, bersih, dan bernuansa *sport-game*.

| Peran Teks | Weight | Ukuran | Catatan |
| :--- | :--- | :--- | :--- |
| **Scoreboard Digits** | `Bold (700)` | `36sp – 44sp` | Wajib `fontFeatureSettings = "tnum"` (*tabular numbers*) agar angka skor tidak bergeser |
| **Match Clock** | `SemiBold (600)` | `22sp – 26sp` | Wajib *tabular numbers* (`tnum`) |
| **Screen Title** | `SemiBold (600)` | `20sp – 22sp` | Judul layar (`Setup Match`, `Active Board`, `Halftime Review`) |
| **Tag Button Label** | `SemiBold (600)` | `15sp – 17sp` | Maksimal 2 baris, rata tengah, singkat & jelas |
| **Stat Card Number** | `Bold (700)` | `28sp – 32sp` | Angka perbandingan `Home` vs `Opponent` |
| **Body / Event Log** | `Medium (500)` | `13sp – 14sp` | Baris riwayat & keterangan singkat |
| **Badge / Chip Label** | `SemiBold (600)` | `11sp – 12sp` | Penanda `2-TAP`, `1st Half`, atau kategori |

---

## 4. Gaya Komponen, Sudut (*Border Radius*) & Kesan *Game*

* **Sudut Tegas-Membulat (*Rounded-Firm*):**
  * **Kartu Tombol Tagging & Stat Card:** `12dp` *(bukan full pill, bukan kotak tajam 0dp)*
  * **Panel / Kontainer Besar:** `16dp`
  * **Input, Dialog & Toolbar Coret Video:** `10dp – 12dp`
  * **Badge Status / Team Toggle / Chip Kecil:** `20dp` atau `999dp` (*full rounded* hanya untuk indikator kecil)
* **Efek Taktil Ala Game (Tactile Press):**
  * Tombol *tagging* memiliki garis bawah lebih tebal (`3dp`–`4dp` dengan warna lebih gelap sedikit dari warna kategori) seperti tombol *arcade* modern.
  * Saat ditekan (`ACTION_DOWN`): posisi tombol sedikit turun (`translateY(2dp)`), bayangan memendek, dan memberikan **getaran ringan (*haptic feedback*)** + *toast* kecil singkat (`"Saved · 12:14"`) tanpa memblokir jam.
* **Ukuran & Spasi Sentuh (Ergonomi Tablet):**
  * **Tinggi minimum tombol tagging:** `64dp – 80dp` (nyaman ditekan cepat saat laga berlangsung tanpa melihat layar terlalu lama).
  * **Jarak antar tombol (*gap*):** `12dp` (mencegah salah tekan saat tangan buru-buru).
  * **Margin tepi layar:** `16dp – 20dp`.
* **Ikon:** Menggunakan ikon garis konsisten (gaya **Lucide / Material Symbols Rounded** dengan ketebalan garis `2dp`, ukuran `18dp – 24dp`).

---

## 5. Pola Antarmuka Fitur Utama (v0.1)

### A. Custom Tagging Board (*Drag & Drop*)
* **Mode Edit:** Split-view *landscape* — panel kiri **`Button Bank`** (dikelompokkan berdasarkan warna kategori) dan panel kanan **`Active Board`** (grid responsif yang rapi baik diisi **4 tombol**, **6 tombol**, maupun **16+ tombol**).
* **Umpan balik *drag*:** Saat tombol diseret, ukuran sedikit membesar (`scale 1.05`), muncul bayangan lembut, dan slot tujuan menyala garis putus-putus warna biru (`#2563EB`).
* **Mode Tagging Aktif:** Layar penuh menampilkan *Scoreboard Strip* tipis di atas, grid tombol besar di area utama (~75% lebar layar), dan panel `Event Log` ringkas di kanan (~25% lebar layar).

### B. Telestration Overlay (*Toolbar* Coret Video)
* Ditempatkan sebagai **bilah mengambang (*floating pill bar*)** semi-transparan di sisi bawah atau kanan layar video agar tidak menutupi lapangan:
  * **4 Alat Coret:** `Freehand Pen`, `Rectangle (Box)`, `Circle`, `Arrow`.
  * **3 Warna Coret:** **Yellow** (`#FACC15`), **Red** (`#EF4444`), **White** (`#FFFFFF`).
  * **2 Kontrol Cepat:** `Undo`, `Clear All`.
* Ketebalan garis default `4dp` agar jelas terlihat saat tablet ditunjukkan pelatih ke satu tim dari jarak 1–2 meter.

### C. Halftime Review (1 Layar Landscape)
* Tata letak 3 zona seimbang:
  1. **Kiri Atas:** Angka perbandingan (`Home` vs `Opponent`) + kotak **1–2 kalimat kesimpulan otomatis**.
  2. **Kiri Bawah:** **Manual Court Map** (lapangan futsal 2D horizontal bersih dengan pin warna sesuai kategori).
  3. **Kanan:** **Top 3 Highlight Clips** (kartu klip besar siap putar 1 ketuk).