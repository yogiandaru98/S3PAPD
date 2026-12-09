# Validasi Prompt terhadap DOCX & PDF

Tanggal audit: **10 Desember 2026**  
Status: **selesai untuk revisi prompt**  
Dokumen yang diaudit:
- `Tugas Proyek Seleksi Full Stack Developer - Revisi Jadwal Desember 2026.docx` (panduan revisi, 8 bagian)
- `Uji_Kompetensi_Full_Stack_Developer_2026.pdf` (deck presentasi, 30 halaman)

Prompt hasil revisi: `docs/PROMPT-REVISI.md`  
Design/decision record: `docs/superpowers/specs/2026-12-10-s3papd-prompt-design.md`

## 1. Kesimpulan

Inti bisnis prompt **sudah setia** pada DOCX/PDF: 3 peran, 6 status, matriks transisi, RBAC server-side, 5 tabel minimum, 5 endpoint, kredensial seeder, upload private, dan kebutuhan mobile. Tidak ada konflik aturan bisnis antara DOCX dan PDF.

Yang diperbaiki adalah **presisi dan kelengkapan**:
- konflik `403` vs `422`;
- dashboard dan matriks halaman web yang belum eksplisit;
- deliverable/DoD yang belum lengkap;
- scope operator dan konflik hapus permintaan vs larangan hapus riwayat;
- tempat penyimpanan catatan progres developer;
- nomor permintaan yang race-prone;
- pemisahan session web vs Bearer API;
- distribusi seeder yang tidak konsisten;
- anomali tanggal 11/14 Desember;
- risiko cleartext HTTP di Android untuk server lokal.

## 2. Temuan dan resolusi

| # | Temuan | Bukti | Resolusi di prompt |
|---|---|---|---|
| 1 | **Anomali jadwal/AI** | DOCX §1: sesi praktik “14 Desember”; §6.3: “11–12 Desember”; §8: sesi uji “11 Desember”. PDF halaman 26 secara eksplisit menandai anomali 11 vs 14 dan menetapkan 11 Desember | Prompt §1.2 memakai **11 Desember 2026**, meminta konfirmasi panitia, dan melarang AI saat sesi praktik |
| 2 | **403 vs 422 tercampur** | Prompt awal: semua transisi di luar tabel wajib 422, tetapi juga operator lintas OPD wajib 403. DOCX §4.2: 403 = token sah tapi tidak berhak; 422 = validasi gagal | Prompt §6 memberi matriks: salah peran/ownership → **403**; transisi ilegal oleh aktor berhak/field kurang → **422**; tidak ada → 404; token → 401; server → 500 |
| 3 | **Dashboard & halaman web belum eksplisit** | DOCX §3.4 mewajibkan dashboard jumlah per status (admin: per OPD & prioritas), login, daftar, form, detail, master data | Prompt §7 menambahkan matriks halaman, dashboard, DataTables, fetch, 360 px, state UI |
| 4 | **Deliverable/DoD belum lengkap** | DOCX §7: README 8 poin, ERD, Postman, `pernyataan-ai.md`, `.env.example`, screenshots, APK, tag `snapshot-10des` | Prompt §13 menambahkan daftar berkas, README minimum, DoD, perintah verifikasi, tag |
| 5 | **Operator: hapus permintaan vs larangan hapus riwayat** | DOCX §3.1: operator boleh hapus permintaan sendiri saat `diajukan`; PDF RBAC: “Hapus Riwayat Status: mutlak dilarang” untuk semua peran. Hard delete akan menghapus riwayat | Prompt §2.5/§4.3: gunakan **soft delete** `permintaan`; riwayat tetap ada; tidak ada hard delete yang diekspos |
| 6 | **Scope operator ambigu** | DOCX §3.1: tulis miliknya saat `diajukan`; baca status/riwayat “perangkat daerahnya” | Prompt §5: tulis = milik sendiri hanya `diajukan`; baca = semua permintaan OPD sendiri, semua status; OPD lain 403 |
| 7 | **Catatan progres developer tidak punya tabel** | DOCX §3.1: developer boleh menambah catatan progres; §3.2 hanya mewajibkan catatan saat selesai. Skema awal hanya `riwayat_status.catatan` | Prompt §4.6 menambahkan `progres_pekerjaan` (catatan, persentase, user, waktu); tidak mengubah status |
| 8 | **Nomor permintaan race-prone** | Prompt awal: nomor otomatis tanpa aturan konkurensi; `MAX()+1` bisa bentrok | Prompt §4.3: unique + transaksi + nomor sementara/lock; nomor tidak dipakai ulang |
| 9 | **Web session vs API token** | DOCX §3.3: login web berbasis sesi; §4.1: API Bearer/Sanctum | Prompt §3.1: web `web` guard + CSRF; API `auth:sanctum`; tidak dicampur |
| 10 | **Seeder tidak konsisten** | 15 permintaan di 5 OPD, tetapi hanya 2 akun operator. `pemohon_id` untuk OPD lain akan melanggar RBAC | Prompt §12 menambah 3 operator fiktif (akun wajib tetap); 3 permintaan per OPD; distribusi status/prioritas/developer eksplisit |
| 11 | **“15 permintaan merata” tidak mungkin exact** | 15/6 status = 2,5; 15/3 prioritas = 5 | Prompt §12.3 mendefinisikan coverage: 3/2/2/2/3/3 per status; prioritas 3/2/3 pada 8 permintaan pasca-verifikasi; 3 per OPD |
| 12 | **Cleartext HTTP Android** | DOCX §4.3: server diuji di jaringan lokal; base URL dinamis. Android 10+ memblokir HTTP cleartext secara default | Prompt §9.3: izinkan cleartext untuk server lokal + dokumentasikan; produksi HTTPS |
| 13 | **`meta` pada detail API** | DOCX §4.2 hanya mencontohkan list; prompt awal mewajibkan `meta` di semua respons | Prompt §8.3: `meta` pagination untuk list; detail boleh `null`/dihilangkan, konsisten |
| 14 | **P1/P2 tanpa batas** | Prompt awal tidak membedakan fitur wajib vs tambahan | Prompt §1.4/§10: P0 wajib, P1 lean, P2 hanya jika waktu; tidak menambah role/status |

## 3. Traceability DOCX → prompt

| DOCX | Prompt | Status |
|---|---|---|
| §1 Ringkasan, waktu, stack | §1, §3, §14 | Sesuai + catatan jadwal |
| §2 Alur bisnis | §5, §6, §7 | Sesuai |
| §3.1 Peran & hak akses | §5 | Sesuai + diperjelas |
| §3.2 Status & transisi | §6 | Sesuai + error code |
| §3.3 Backend | §3, §4, §7, §11 | Sesuai + session web |
| §3.4 Frontend web | §7, §10 | Diperbaiki: dashboard & halaman |
| §3.5 Database | §4, §12 | Sesuai + soft delete/progress/nomor |
| §4.1 Endpoint wajib | §8 | Sesuai |
| §4.2 Format respons | §8 | Diperbaiki: meta/errors |
| §4.3 Mobile | §9 | Sesuai + cleartext/401 |
| §5.1 Keamanan | §11 | Sesuai + rate limit/guard |
| §5.2 Data uji | §12 | Diperbaiki: distribusi & operator |
| §5.3 Ketentuan teknis | §3, §13 | Sesuai |
| §6.1 Pembagian waktu | §1, §14 | Sesuai |
| §6.2 Git | §13, §14 | Diperbaiki: tag & ignore |
| §6.3 AI | §1, §14 | Diperbaiki: tanggal |
| §7 Deliverable | §13 | Diperbaiki |
| §8 Penilaian | §1, §13 | Ditambah bobot/DoD |
| §8.4 Checklist | §13.3 | Dipetakan |

## 4. Keputusan yang diambil (pendekatan B)

- **B — lean score-optimized** dipilih: P0 DOCX + P1 murah/berdampak; P2 ditunda.
- **Soft delete** permintaan untuk menjaga riwayat.
- **`progres_pekerjaan`** sebagai tabel tambahan (DOCX mengizinkan tambahan atribut/langkah).
- **Web session vs API token** dipisah.
- **Nomor permintaan** memakai id/transaksi, bukan `MAX()+1` tanpa lock.
- **Akun operator tambahan** untuk konsistensi seed 5 OPD; 5 akun wajib tidak berubah.
- **Aset web di-vendor** ke `public/vendor` agar fresh clone tidak butuh Node/internet.
- **Docker + test kritis** masuk P1 karena server/deployment 10% dan verifikasi.
- **Tidak ada role/status/transisi baru.** “Kepala bidang” memakai dashboard admin.
- **Tidak ada P2** (notifikasi, CSV, ganti password, mobile dashboard, OpenAPI, CI, websocket, offline cache, biometrik) kecuali diminta.

## 5. Status keputusan

1. **Konfirmasi panitia** untuk tanggal sesi praktik: gunakan 11 Desember 2026 sampai ada jawaban resmi. Ini eksternal dan tidak menghambat build.
2. **Akun operator tambahan**: diputuskan ya; 5 akun wajib tetap ada. Tanpa ini, 15 permintaan di 5 OPD akan melanggar RBAC.
3. **Tabel `progres_pekerjaan`**: diputuskan ya; tanpa ini “catatan progres” hanya bisa menempel pada transisi status.
4. **Pendekatan B**: dipilih user pada 10 Desember 2026.
5. **Builder check**: tiga pertanyaan (approval B, progress table, operator tambahan) sudah terjawab/diputuskan; tidak ada pertanyaan blocking lain.

## 6. Verifikasi yang dijalankan

- DOCX dibaca penuh (8 bagian).
- PDF 30 halaman dirender dan dibaca; halaman 26 memuat catatan anomali jadwal.
- `git check-ignore -v` memastikan kedua dokumen tugas masuk `.gitignore`.
- Tidak ada test aplikasi yang dijalankan karena belum ada kode aplikasi.