# unstyle-9router

Script ringan untuk Windows yang menonaktifkan efek visual **Liquid Glass** dan animasi berat pada dashboard **9Router** (`v0.6.1+`) tanpa menurunkan versi aplikasi.

## Latar Belakang (Kenapa Project Ini Dibuat)

Mulai versi **9Router `v0.6.1`**, tampilan dashboard mengalami *restyle* ke gaya **Liquid Glass** yang menambahkan berbagai efek grafis berat di browser:
- Puluhan aturan `backdrop-filter: blur(...)` pada kartu, sidebar, menu, modal, dan toast.
- Layer *ambient blob* berukuran besar dengan `filter: blur(72px)` dan `will-change: transform`, serta utilitas `blur-[120px]` / `blur-[130px]`.
- Pola *wallpaper* SVG berulang (`.lg-stage` & `.lg-ambient`) dengan `mix-blend-mode` dan *radial-gradient* berlapis.
- Animasi dan transisi CSS kontinu (termasuk animasi *topology flow*).

Belum ada pengaturan bawaan di dashboard 9Router untuk mematikan efek ini. Akibatnya, saat tab dashboard dibuka di Chrome, penggunaan **GPU, CPU, dan RAM** meningkat signifikan akibat proses *re-blur* dan *compositing* layer terus-menerus.

## Solusi

`unstyle-9router` menyuntikkan blok CSS *override* ringan ke file stylesheet utama milik 9Router (disertai backup `.bak` otomatis) agar dashboard kembali datar, solid, dan responsif seperti versi `0.5.x`, sambil tetap menikmati fitur dan perbaikan terbaru di `v0.6.1+`:

- **Mematikan `backdrop-filter` secara universal** (`*, *::before, *::after`) sehingga tidak ada lagi efek kaca/blur di belakang elemen.
- **Menghapus `filter: blur(...)`, `mix-blend-mode`, dan `will-change`** pada `.lg-ambient`, `.lg-blob*`, `.topology-router-aura`, serta utilitas `[class*="blur-"]`.
- **Menghilangkan *wallpaper* SVG & *gradient* latar** pada `.lg-stage` dan menggantinya dengan warna solid (mendukung mode terang maupun gelap).
- **Memaksa warna solid** pada kartu dan panel (`.lg-surface`, `.lg-glass*`, `.lg-pane`, `.lg-menu`, `.lg-toast`, dll.) agar teks tetap kontras dan tidak ditembus class transparan seperti `bg-primary/5`.
- **Menghentikan animasi & transisi berulang** (`animation-duration: 0.001ms`, `transition-duration: 0s`, `scroll-behavior: auto`).
- **Deteksi file CSS dinamis:** Script mencari file CSS yang memuat class `.lg-glass`, sehingga tetap berfungsi meskipun hash nama file CSS berubah setelah update 9Router.

## Isi Repository

- `9router-disable-liquid-glass.cmd` — Membuat backup `.bak` dan menerapkan patch CSS ringan.
- `9router-rollback-liquid-glass.cmd` — Mengembalikan file CSS asli dari backup `.bak` (atau menghapus blok patch langsung jika `.bak` tidak ada).

## Cara Pakai

### Prasyarat
- OS Windows dengan **9Router** (terpasang secara global via npm) dan **Node.js**.
- Script mendeteksi lokasi **Node.js** dan folder CSS **9Router** secara otomatis melalui `npm root -g`, `PATH`, serta lokasi standar Windows (`%ProgramFiles%\FlyEnv-Data\env\node`, `%APPDATA%\npm`, dan `%ProgramFiles%\nodejs`).

### 1. Menonaktifkan Liquid Glass
1. Jalankan **`9router-disable-liquid-glass.cmd`** *(klik kanan → **Run as administrator** jika folder `Program Files` memerlukan izin tulis)*.
2. Di browser (Chrome), lakukan **Hard Reload** (`Ctrl+Shift+R`).
   > **Tips:** Karena Next.js mengirim header `Cache-Control: immutable` untuk file CSS, jika tampilan belum berubah setelah `Ctrl+Shift+R`, buka **DevTools (`F12`)** → klik kanan tombol **Reload** → pilih **Empty Cache and Hard Reload**.

### 2. Mengembalikan Tampilan Asli (Rollback)
1. Jalankan **`9router-rollback-liquid-glass.cmd`**.
2. Lakukan **Hard Reload** (`Ctrl+Shift+R` atau **Empty Cache and Hard Reload**) di browser.

### 3. Setelah Update 9Router via npm
Pembaruan paket `9router` akan menimpa file CSS statisnya. Cukup jalankan ulang **`9router-disable-liquid-glass.cmd`** setelah selesai update.

## Catatan
Patch ini hanya memodifikasi file CSS statis tampilan dashboard dan tidak menyentuh konfigurasi proxy, database, maupun API key Anda.
