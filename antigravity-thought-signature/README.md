# Patch Antigravity `thought_signature` 9Router (`v0.6.5+`)

Patch untuk mengatasi error **`HTTP 400 Bad Request` (`INVALID_ARGUMENT`)** saat menjalankan tool/function calling (seperti `default_api:update_focus`, `position 2`, dll.) melalui provider **Antigravity / Gemini 3 / Gemini 4 / Helium / Vertex** setelah update `9router v0.6.5+` & Antigravity IDE:

```text
Function call is missing a thought_signature in functionCall parts.
This is required for tools to work correctly, and missing thought_signature may lead to degraded model performance.
Additional data, function call `default_api:update_focus` , position 2.
```

---

## Latar Belakang Masalah

Pada `9router v0.6.5`, sistem *thinking issuer & signature replay* (`thinkingCache` / modul `71782`) mevalidasi kepemilikan `thoughtSignature` berdasarkan `connectionId` akun aktif. Saat terjadi rotasi akun *round-robin* (`stickyRoundRobinLimit`), failover (`accountChanged=true`), atau percakapan impor/lintas-model:

1. `Q.e_` menghapus `thoughtSignature` / `thought_signature` lama agar signature akun A tidak ditolak oleh akun B.
2. Selanjutnya `Q.im` mencoba memasang sentinel fallback `"skip_thought_signature_validator"` (`importedToolFallback`), namun gagal pada beberapa skenario nyata:
   - **Hanya menandatangani 1 `functionCall` pertama (`findIndex`)**: tool paralel kedua/ketiga (misalnya `default_api:update_focus` di `position 2`) atau `functionCall` setelah bagian `text`/`thought` dibiarkan tanpa `thoughtSignature`.
   - **Urutan `functionResponse` tidak identik**: bila hasil eksekusi tool paralel masuk tidak urut (`[fr2, fr1]`), `Q.im` hanya memeriksa `functionResponse` pertama dan melewati seluruh turn.
   - **Role `function` / `tool`**: Antigravity/Gemini terkadang mengirim turn `functionResponse` dengan role non-`user` yang baru dinormalisasi menjadi `"user"` belakangan di `AntigravityExecutor.transformRequest`.
   - **Turn `model` berurutan sebelum merge (`$J`) & turn terakhir**: `AntigravityExecutor.transformRequest` memanggil `$J` *setelah* `Q.im` untuk menggabungkan turn `model` berurutan maupun membuat `functionResponse` sintetis di turn akhir, sehingga `functionCall` hasil penggabungan tertinggal tanpa `thoughtSignature`.

---

## Cara Kerja Patch

File [`thought-signature-tool.js`](./thought-signature-tool.js) mendeteksi otomatis chunk server yang relevan (`9777.js` & `6492.js` pada `v0.6.5`) di `app\.next-cli-build\server\chunks`:

1. **Membuat backup asli** `<chunk>.js.bak` sebelum melakukan perubahan apa pun.
2. **Memperbaiki `Q.im` (modul `71782`)**:
   - Menangani `functionResponse` pada role `"user"`, `"function"`, maupun `"tool"`, termasuk respons berurutan ganda dan turn `model` berurutan/terakhir.
   - Mencocokkan pasangan `functionCall` ↔ `functionResponse` berdasarkan `id` atau `name` tanpa bergantung pada urutan indeks pertama.
   - Mempertahankan `thoughtSignature` kriptografis asli berikut sibling paralel yang berdampingan dengannya, namun memastikan **setiap `functionCall`** dalam grup/step yang belum memiliki signature asli (atau hanya memakai dummy validator sebelumnya) ikut diberi `thoughtSignature: "skip_thought_signature_validator"`.
3. **Menjaga konsistensi di `AntigravityExecutor.transformRequest` (`59575`)**:
   - Menjalankan normalisasi fallback yang sama tepat sebelum `$J` menggabungkan turn `model` berurutan atau menambahkan `functionResponse` sintetis pada turn terakhir.
4. **Lolos verifikasi sintaks `node --check`** secara otomatis pada seluruh chunk yang diubah (dan memulihkan `.bak` bila gagal).

---

## File di Folder Ini

| File | Fungsi |
| :--- | :--- |
| [`9router-patch-thought-signature.cmd`](./9router-patch-thought-signature.cmd) | Mendeteksi Node.js & folder `server\chunks` milik `9router`, membuat backup `.bak`, menerapkan patch, dan memverifikasi sintaks. |
| [`9router-rollback-thought-signature.cmd`](./9router-rollback-thought-signature.cmd) | Mengembalikan file chunk ke kondisi asli dari `.bak` (atau melepas patch langsung bila `.bak` tidak ada). |
| [`thought-signature-tool.js`](./thought-signature-tool.js) | Engine Node.js untuk `patch`, `rollback`, penemuan chunk otomatis, dan validasi `node --check`. |

---

## Cara Pakai

### 1. Menerapkan Patch
1. Jalankan **[`9router-patch-thought-signature.cmd`](./9router-patch-thought-signature.cmd)** *(klik kanan → **Run as administrator** jika folder `Program Files` memerlukan izin tulis)*.
2. **Restart 9Router** agar worker Next.js memuat ulang chunk yang sudah dipatch.
3. Jika Antigravity IDE masih terbuka dan menampilkan error lama, kirim ulang prompt atau mulai giliran baru setelah 9Router hidup kembali.

> Semua script mendukung argumen `--nopause` untuk eksekusi non-interaktif, dan dapat dijalankan langsung melalui [`9router-patch-all.cmd`](../9router-patch-all.cmd).

### 2. Mengembalikan ke Asli (Rollback)
1. Jalankan **[`9router-rollback-thought-signature.cmd`](./9router-rollback-thought-signature.cmd)**.
2. Restart 9Router agar perubahan berlaku.

### 3. Setelah Update `9router` via npm
Setiap kali `9router` di-update lewat npm, file di `app\.next-cli-build\server\chunks` akan kembali ke bawaan rilis baru. Jalankan ulang [`9router-patch-all.cmd`](../9router-patch-all.cmd) (atau [`9router-patch-thought-signature.cmd`](./9router-patch-thought-signature.cmd)), lalu restart 9Router.
