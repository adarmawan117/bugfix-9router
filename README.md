# bugfix-9router

Kumpulan patch & rollback helper untuk **9Router** di Windows (FlyEnv / global npm) yang dikumpulkan dalam satu repository agar mudah diterapkan ulang setiap kali `9router` di-update.

---

## Daftar Patch & Tools

| Folder | Masalah yang Diatasi | Script Utama | Dokumentasi |
| :--- | :--- | :--- | :--- |
| [`sumopod/`](./sumopod/) | Error `HTTP 400 maxItems` / `Invalid schema ... "12" is not of type "integer"` pada provider OpenAI/Anthropic-compatible (Sumopod / Aria Router), `openai`, dan `codex` | [`9router-patch-sumopod.cmd`](./sumopod/9router-patch-sumopod.cmd) | [sumopod/README.md](./sumopod/README.md) |
| [`unstyle/`](./unstyle/) | Efek CSS **Liquid Glass** & animasi berat di dashboard `v0.6.1+` yang membebani GPU/CPU/RAM | [`9router-disable-liquid-glass.cmd`](./unstyle/9router-disable-liquid-glass.cmd) | [unstyle/README.md](./unstyle/README.md) |
| [`mitm-gzip/`](./mitm-gzip/) | Request Antigravity terkompresi `gzip` (`GzipRequestMinBytes = 1024`) lolos `passthrough` di MITM `v0.6.3+` tanpa masuk router & usage log | [`9router-patch-mitm-gzip.cmd`](./mitm-gzip/9router-patch-mitm-gzip.cmd) | [mitm-gzip/README.md](./mitm-gzip/README.md) |
| [`antigravity-thought-signature/`](./antigravity-thought-signature/) | Error `HTTP 400 Function call is missing a thought_signature in functionCall parts ... position 2` pada Antigravity / Gemini 3 & 4 / Helium di `v0.6.5+` | [`9router-patch-thought-signature.cmd`](./antigravity-thought-signature/9router-patch-thought-signature.cmd) | [antigravity-thought-signature/README.md](./antigravity-thought-signature/README.md) |

---

## Cara Pakai Cepat

### Menerapkan Semua Patch Sekaligus
1. Double-klik [`9router-patch-all.cmd`](./9router-patch-all.cmd) *(jalankan sebagai Administrator jika folder `Program Files` memerlukan izin tulis)*.
2. **Restart 9Router & MITM Proxy** agar patch JS/MITM dimuat ulang.
3. **Hard reload** tab dashboard (`Ctrl+Shift+R`) untuk memuat CSS tanpa Liquid Glass.
4. Jika **Antigravity IDE** sudah terbuka sebelumnya, **tutup dan buka ulang** agar koneksinya terhubung ke MITM `127.0.0.1:443`.

### Rollback Semua Patch
Double-klik [`9router-rollback-all.cmd`](./9router-rollback-all.cmd), lalu restart 9Router / MITM Proxy dan hard reload browser.

### Menjalankan Patch Satuan
Buka folder masing-masing ([`sumopod/`](./sumopod/), [`unstyle/`](./unstyle/), [`mitm-gzip/`](./mitm-gzip/), atau [`antigravity-thought-signature/`](./antigravity-thought-signature/)) lalu jalankan file `.cmd` patch/rollback sesuai kebutuhan. Semua script mendukung argumen `--nopause` untuk eksekusi non-interaktif.

---

## Pemeliharaan Setelah `npm update -g 9router`

Setiap kali paket `9router` diperbarui lewat npm, file di `node_modules\9router` akan kembali ke bawaan rilis baru:
1. Jalankan ulang [`9router-patch-all.cmd`](./9router-patch-all.cmd) (atau patch masing-masing sesuai kebutuhan).
2. Restart 9Router + MITM Proxy, serta restart Antigravity IDE bila sedang berjalan.

> Untuk auto-starter Start/Stop 9Router & MITM Proxy satu-klik, gunakan repository terpisah **run-9router**.

---

## Pengembang

Dikembangkan dengan ❤️ oleh [ADR Programming](https://www.instagram.com/adr_programming/)
