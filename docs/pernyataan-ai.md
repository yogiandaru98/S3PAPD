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
| `backend/resources/views`, `public/assets`, `public/vendor` | Merancang sistem desain (token warna/tipografi, komponen Blade, rail alur status, tema gelap) dan tampilan Blade responsif | Login, dashboard, daftar, detail, form, dan aksi diuji di browser pada 360/1440 px tema terang dan gelap; screenshot tersimpan di `docs/screenshots` |
| `backend/tests/Feature` | Membuat feature test | `php artisan test` — 69 test, 328 assertion lulus |
| `docs/postman_collection.json` | Membuat koleksi Postman + test script | `newman run` — 24 request, 51 assertion, 0 failure |
| `mobile/` (Flutter) | Membuat layer model/service/provider/screen, tema terang/gelap, aksi developer, test, dan build APK | `flutter test` 40 test lulus; `flutter build apk --release` sukses; APK 53,0 MB `minSdk 29`; dashboard, buat permintaan, verifikasi + setujui, daftar pengguna admin, dan aksi developer diverifikasi di emulator |

Saya menyatakan memahami seluruh kode yang saya serahkan dan sanggup menjelaskan serta mengubahnya tanpa bantuan AI.

Tanggal: 10 Desember 2026  
Tanda tangan / nama: **Yogi Andaru**