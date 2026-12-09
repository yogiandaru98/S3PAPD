# Pernyataan Penggunaan AI

Nama peserta: **Yogi Andaru**  
Alat AI yang dipakai: **OMP coding agent (Orca), model DeepSeek/Claude-compatible**

| Bagian / berkas | Bentuk bantuan AI | Cara saya memverifikasi |
|---|---|---|
| `docs/PROMPT-REVISI.md` | Menyusun ulang prompt, memetakan requirement DOCX/PDF, dan menambahkan guardrail | Membaca ulang setiap bagian, mencocokkan ke DOCX §1–§8 dan PDF halaman 26 |
| `docs/VALIDASI-DOCX-PDF.md` | Audit kesesuaian dan daftar temuan | Memeriksa kutipan bagian/halaman dan keputusan yang diambil |
| `backend/database/migrations`, `Models`, `Enums` | Membuat skema relasional, enum, relasi, dan aturan integritas | `php artisan migrate:fresh --seed`; cek jumlah status/OPD/developer di MySQL |
| `backend/app/Services/StatusTransitionService.php` | Membuat satu service transisi + transaksi + riwayat | Feature test state machine: transisi sah, 422, 403, catatan wajib, history immutable |
| `backend/app/Http/Controllers`, `Policies`, `Requests` | Membuat RBAC web/API dan validasi | Feature test RBAC + curl 401/403/404/422; review policy per peran |
| `backend/resources/views`, `public/vendor` | Membuat tampilan Blade responsif dan aset lokal | Login web, dashboard, daftar, detail, form, dan aksi diuji via curl/browser |
| `backend/tests/Feature` | Membuat feature test | `php artisan test` — 28 test, 125 assertion lulus |
| `docs/postman_collection.json` | Membuat koleksi Postman + test script | `newman run` — 10 request, 21 assertion, 0 failure |
| `mobile/` (Flutter) | Membuat layer model/service/provider/screen, manifest, test, dan build APK | `flutter test` 18 test lulus; `flutter build apk --release` sukses; APK 49,6 MB `minSdk 29` |

Saya menyatakan memahami seluruh kode yang saya serahkan dan sanggup menjelaskan serta mengubahnya tanpa bantuan AI.

Tanggal: 10 Desember 2026  
Tanda tangan / nama: **Yogi Andaru**