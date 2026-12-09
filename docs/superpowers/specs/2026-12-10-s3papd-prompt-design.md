# Design — Prompt/Spec S3PAPD 2026

Tanggal: **10 Desember 2026**  
Status: **draft desain, menunggu approval user; pendekatan B sudah dipilih user**  
Artifact utama: `docs/PROMPT-REVISI.md`  
Audit: `docs/VALIDASI-DOCX-PDF.md`

## 1. Intent & why

Menyiapkan **prompt/spec operasional yang akurat, lengkap, dan bisa dieksekusi** untuk prototipe Sistem Pengelolaan Permintaan Pengembangan Aplikasi Perangkat Daerah, Diskominfo Kabupaten Lampung Utara 2026.

Prompt awal sudah kuat pada inti bisnis, tetapi memiliki celah yang akan menyebabkan rework:
- konflik `403` vs `422`;
- dashboard/halaman web dan deliverable DOCX tidak eksplisit;
- scope operator dan hapus-riwayat ambigu;
- catatan progres developer tidak punya model;
- nomor permintaan race-prone;
- session web vs Bearer API belum dipisah;
- seeder 5 OPD dengan 2 operator tidak konsisten;
- anomali tanggal 11/14 Desember;
- risiko HTTP cleartext Android untuk API lokal.

Tujuan fase ini adalah **dokumen**, bukan kode aplikasi. Build baru dimulai setelah prompt disetujui dan rencana tahap dibuat.

## 2. Goals

- 100% kebutuhan P0 DOCX terpetakan ke prompt.
- P1 lean yang menaikkan nilai frontend/mobile/DB tanpa mengubah bisnis proses.
- Aturan error code, soft delete, progress notes, dan nomor permintaan jelas.
- Prompt bisa disalin ke AI coding assistant dan langsung menghasilkan kerja bertahap.
- DoD dan perintah verifikasi jelas, termasuk fresh clone dan APK.

## 3. Non-goals

- Tidak membuat role/status/transisi baru.
- Tidak membangun aplikasi pada fase ini.
- Tidak menambah P2: notifikasi in-app, export CSV, ganti password mandiri, dashboard mobile pimpinan, OpenAPI, CI, websocket/real-time, offline cache, biometrik.
- Tidak melakukan deployment publik.
- Tidak menggunakan data pribadi/pemerintah asli.

## 4. Anti-goals

- RBAC hanya di UI.
- Hard delete yang menghapus riwayat.
- `MAX()+1` tanpa lock.
- Stack trace/password/token di API atau log.
- `.env`, DOCX/PDF tugas, vendor/node_modules di repo.
- Menghabiskan waktu di P2 sampai core/P0 belum lulus.
- Stub/TODO/fitur palsu demi terlihat selesai.

## 5. Constraints

- 51 jam; batas snapshot **10 Desember 2026 23.59 WIB**; sesi uji **11 Desember 2026** (konfirmasi panitia).
- Individu; AI boleh saat build, tidak saat sesi praktik.
- Laravel 12/PHP 8.2+, MySQL 8/MariaDB 10.6+, Sanctum, Blade, Bootstrap 5.3, DataTables.
- Flutter/Provider/Dio/secure storage/shared_preferences; Android 10+.
- UI Bahasa Indonesia; `Asia/Jakarta`; responsif 360 px.
- 5 tabel minimum + `progres_pekerjaan`; 5 endpoint wajib.
- Evaluasi: backend 20, frontend 20, mobile 20, DB 15, server 10, security 5, interview 10; lulus 75 dan subskor 60.

## 6. Approaches

### A. Kepatuhan ketat
Hanya memperbaiki kontradiksi dan item wajib DOCX. Cepat dan aman, tetapi dashboard/UX tetap minimal; nilai frontend dan demo bisa lebih rendah.

### B. Lean score-optimized — **dipilih user (10 Desember 2026)**
A + P1 murah/berdampak: dashboard, timeline, overdue, beban developer, progress notes, master guard, rate limit, test kritis, Docker, dokumentasi. Tidak menambah role/status/transisi; P2 ditunda.

### C. Full product
B + P2 (notifikasi, CSV, ganti password, mobile dashboard, OpenAPI, CI, observability). Berisiko core belum selesai dalam 51 jam; tidak dipilih.

**Alasan B:** setiap P1 memetakan ke komponen bernilai (frontend 20%, mobile 20%, DB 15%, server 10%) dan tetap menjaga P0. C terlalu lebar untuk waktu yang tersisa.

## 7. Keputusan desain

1. **Stack terkunci:** Laravel 12 + Flutter; tidak membuka opsi CodeIgniter/React Native.
2. **Web session, API token:** `web` guard + CSRF untuk Blade; `auth:sanctum` untuk `/api`.
3. **Soft delete permintaan:** operator “hapus” hanya saat `diajukan`; riwayat tetap.
4. **`progres_pekerjaan`:** tabel tambahan untuk catatan progres + persentase; status tetap lewat state machine.
5. **Error code:** 401/403/404/422/500 dipisah; transisi ilegal oleh aktor berhak 422, salah peran/ownership 403.
6. **Nomor permintaan:** race-safe via transaksi + unique + id/nomor sementara; bukan `MAX()+1` tanpa lock.
7. **Seeder:** 5 akun wajib tetap; tambah 3 operator fiktif agar 15 permintaan di 5 OPD konsisten; 3 permintaan/OPD; status 3/2/2/2/3/3; prioritas 3/2/3.
8. **Aset web:** vendor Bootstrap/DataTables/jQuery ke `public/vendor`; tanpa build Node.
9. **P1:** dashboard, timeline, overdue, beban developer, progress notes, master guard, rate limit, test, Docker, docs.
10. **P2:** ditunda; hanya jika waktu tersisa setelah DoD.
11. **Tanggal:** gunakan 11 Desember; minta konfirmasi panitia; jangan pakai 14 Desember.
12. **Tidak ada role keempat:** “kepala bidang” memakai dashboard admin.

## 8. Yang diserahkan ke builder

- Implementasi tahap 0–6 sesuai prompt.
- Detail UI/ERD/nama variabel/commit message.
- Pemilihan judul/deskripsi 15 permintaan seed yang realistis.
- Penanganan error/edge case yang tidak bertentangan dengan prompt.
- Pengambilan screenshot dan pengisian README.
- Konfirmasi eksternal tanggal ke panitia (user action).

## 9. Keputusan yang sudah disettlekan

- **Pendekatan B** dipilih user.
- **`progres_pekerjaan`** disetujui sebagai keputusan builder; DOCX mengizinkan tambahan atribut/langkah.
- **Akun operator tambahan** disetujui; 5 akun wajib tetap ada.
- **Tanggal** default 11 Desember 2026; konfirmasi panitia bersifat eksternal dan tidak menghambat build.
- Builder check tidak menemukan pertanyaan blocking lain.

## 10. Definition of done untuk fase ini

- `docs/PROMPT-REVISI.md` lengkap dan bisa disalin.
- `docs/VALIDASI-DOCX-PDF.md` memetakan DOCX/PDF ke prompt.
- Design ini disetujui user.
- Tidak ada kode aplikasi yang ditulis sebelum approval.
- Setelah approval: buat rencana implementasi tahap 1 (writing-plans) sebelum coding.

## 11. References

- `docs/PROMPT-REVISI.md`
- `docs/VALIDASI-DOCX-PDF.md`
- `Tugas Proyek Seleksi Full Stack Developer - Revisi Jadwal Desember 2026.docx` (gitignored)
- `Uji_Kompetensi_Full_Stack_Developer_2026.pdf` (gitignored)