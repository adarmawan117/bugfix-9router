# Patch MITM Request Gzip 9Router (`v0.6.3+`)

Patch untuk mengatasi masalah request Antigravity IDE (`agy`) yang lolos langsung ke Google (`passthrough`) dan tidak masuk ke router **9Router** (`http://localhost:20128/v1/chat/completions`) maupun usage log.

---

## Latar Belakang Masalah

Pada Antigravity (`agy`), setelah menerima konfigurasi flag server dari `fetchAvailableModels`, client mengaktifkan kompresi request otomatis:

```text
GzipRequestMinBytes changed: 0 -> 1024
```

Akibatnya, hampir semua request `:streamGenerateContent` (≥ 1024 byte) dikirim dengan header `Content-Encoding: gzip` dan body biner terkompresi.

Di sisi **9Router MITM Proxy** (`app\src\mitm\server.js` dan salinan runtime-nya di `%APPDATA%\9router\runtime\mitm\server.js`):
1. Pembaca request (`Ad`) tidak mendekompresi payload `gzip` / `br` / `deflate`.
2. Fungsi ekstraksi model (`extractModel`) memeriksa `zu(body)` — karena payload masih berupa byte biner `gzip`, `extractModel` menganggapnya non-JSON dan mengembalikan `null`.
3. Karena model terbaca `null`, pencocokan alias (`aliases.json`) gagal dan MITM selalu jatuh ke cabang `passthrough` langsung ke upstream Google.
4. Selain itu, daftar header yang disaring oleh `fetchRouter` belum mencantumkan `"content-encoding"`, sehingga header `content-encoding: gzip` berisiko ikut terbawa saat body sudah berubah menjadi JSON biasa.

---

## Cara Kerja Patch

File [`mitm-gzip-tool.js`](./mitm-gzip-tool.js) melakukan perubahan minimal dan aman:

1. **Membuat backup asli** `server.js.bak` sebelum mengubah `app\src\mitm\server.js` (selama file target belum dipatch).
2. **Menambahkan helper dekompresi** (`zlib.gunzipSync`, `brotliDecompressSync`, `inflateSync`) khusus untuk payload chat sebelum ekstraksi model dan handler `intercept(...)`, sementara request yang tidak dipetakan (`passthrough`) tetap meneruskan body asli tanpa mengubah header/framing.
3. **Menambahkan `"content-encoding"`** ke daftar header yang di-strip di `fetchRouter` sebelum meneruskan JSON ke `http://localhost:20128/v1/...`.
4. **Menyinkronkan salinan runtime** `%APPDATA%\9router\runtime\mitm\server.js` dan memverifikasi sintaks dengan `node --check`.

---

## File di Folder Ini

| File | Fungsi |
| :--- | :--- |
| [`9router-patch-mitm-gzip.cmd`](./9router-patch-mitm-gzip.cmd) | Mendeteksi Node.js & lokasi paket global `9router` otomatis, membuat backup `.bak`, menerapkan patch, dan menyinkronkan ke `%APPDATA%\9router\runtime\mitm\server.js`. |
| [`9router-rollback-mitm-gzip.cmd`](./9router-rollback-mitm-gzip.cmd) | Mengembalikan `server.js` (dan salinan runtime) ke kondisi asli dari `.bak` atau menghapus blok patch secara langsung. |
| [`mitm-gzip-tool.js`](./mitm-gzip-tool.js) | Engine Node.js untuk `patch`, `rollback`, verifikasi `node --check`, dan sinkronisasi runtime. |

---

## Cara Pakai

### 1. Menerapkan Patch
1. Jalankan **`9router-patch-mitm-gzip.cmd`** *(klik kanan → **Run as administrator** jika `Program Files` memerlukan hak tulis)*.
2. **Restart MITM Proxy** di 9Router (klik **Stop** → **Start** pada dashboard `http://localhost:20128/dashboard/mitm`, atau toggle lewat auto-starter 9Router).
3. **Penting:** Jika Antigravity IDE sudah terbuka sebelum MITM di-restart, **tutup dan buka ulang Antigravity IDE** agar koneksi lama yang sempat fallback langsung ke IP Google tidak dipakai ulang.

> Tersedia juga flag `--nopause` (`9router-patch-mitm-gzip.cmd --nopause`) untuk pemanggilan otomatis tanpa menunggu tombol Enter.

### 2. Mengembalikan ke Asli (Rollback)
1. Jalankan **`9router-rollback-mitm-gzip.cmd`**.
2. Restart MITM Proxy 9Router (dan restart Antigravity IDE bila perlu).

### 3. Setelah Update `9router` via npm
Update npm akan menimpa `app\src\mitm\server.js`. Cukup jalankan ulang **`9router-patch-mitm-gzip.cmd`**, lalu restart MITM Proxy dan Antigravity IDE.
