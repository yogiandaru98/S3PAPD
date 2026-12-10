# S3PAPD — Sistem Pengelolaan Permintaan Pengembangan Aplikasi Perangkat Daerah

Prototipe produksi untuk Dinas Komunikasi dan Informatika Kabupaten Lampung Utara 2026.

**Peserta:** Yogi Andaru  
**Backend:** Laravel 12.76, PHP 8.3, MySQL 8.0, Laravel Sanctum  
**Frontend web:** Blade, Bootstrap 5.3, DataTables 1.13, JavaScript vanilla  
**Mobile:** Flutter 3.50.2 (Dart 3.14), Provider, Dio, Android 10+ (`minSdk 29`, `targetSdk 36`)  
**Zona waktu:** `Asia/Jakarta` (+07:00)  
**Bahasa antarmuka:** Indonesia

## 1. Arsitektur

```text
Browser (Blade + Bootstrap + DataTables)
        │ session + CSRF
        ▼
Laravel 12 ── REST API /api (Sanctum Bearer) ── Flutter Android
        │
        ▼
MySQL 8 (InnoDB, foreign key, index)
```

- Web memakai session guard `web`; API memakai `auth:sanctum`.
- Web dan Android menjalankan alur bisnis yang sama. Semua perubahan status melewati `App\Services\StatusTransitionService` dalam satu transaksi dan menulis `riwayat_status`.
- RBAC ditegakkan melalui policy, middleware, dan query scope — bukan hanya menyembunyikan tombol.
- Lampiran disimpan di private disk; unduhan melalui controller ber-policy.
- Web dan Android memakai satu sistem desain: token warna/tipografi, rail alur enam status, dan tema terang/gelap. Aset web ada di `backend/public/assets` (CSS/JS + font Plus Jakarta Sans), komponen Blade di `backend/resources/views/components`, tema Flutter di `mobile/lib/theme`. Rasional dan token lengkap: [`docs/superpowers/specs/2026-12-10-ui-ux-redesign-design.md`](docs/superpowers/specs/2026-12-10-ui-ux-redesign-design.md).

### Deployment aktif

| Layanan | URL |
|---|---|
| Web | **https://diskominfotik.alwaysdata.net** |
| API | **https://diskominfotik.alwaysdata.net/api** |
| Health check | https://diskominfotik.alwaysdata.net/up |
| APK Android | [GitHub Release `app-release.apk`](https://github.com/yogiandaru98/S3PAPD/releases/download/final-releases/app-release.apk) |

Hosting: **Alwaysdata Free** — Apache + PHP 8.3 + MariaDB, HTTPS Let's Encrypt. Halaman login menyediakan tombol unduh APK. Detail konfigurasi, environment, update, backup, dan troubleshooting: [`docs/DEPLOY-ALWAYSDATA.md`](docs/DEPLOY-ALWAYSDATA.md).

## 2. Kebutuhan sistem

- PHP 8.2+ dengan ekstensi `pdo_mysql`, `mbstring`, `fileinfo`, `openssl`, `xml`, `ctype`, `json`, `curl`.
- Composer 2.
- MySQL 8.0+ atau MariaDB 10.6+.
- Node.js hanya untuk alat pengembangan/Postman CLI; aset web sudah di-vendor di `backend/public/vendor`.
- Flutter 3.x + Android SDK untuk membangun APK (lihat `mobile/README.md`).

## 3. Instalasi backend dari nol

```bash
cd backend
composer install
cp .env.example .env
php artisan key:generate
# sesuaikan DB_DATABASE, DB_USERNAME, DB_PASSWORD di .env
php artisan migrate:fresh --seed
php artisan serve
```

Buka `http://127.0.0.1:8000`, lalu login dengan akun uji di bawah.

### Docker (opsional)

```bash
docker compose up -d --build
```

Aplikasi tersedia di `http://localhost:8000`; MySQL di port `3307` host (port `3306` di jaringan Compose). Container menjalankan migration + seeder saat start.

### Alternatif deploy: Render + TiDB Cloud Starter

Render Free sekarang meminta verifikasi kartu. Jika kartu tersedia, repo tetap
menyediakan `render.yaml` dan panduan TiDB. Tanpa kartu, gunakan deployment
Alwaysdata di atas.

`render.yaml` menyiapkan Docker + health check `/up`; TiDB Cloud Starter menjadi
database MySQL-compatible dengan TLS port 4000. Panduan lengkap:
[`docs/DEPLOY-RENDER-TIDB.md`](docs/DEPLOY-RENDER-TIDB.md).

Catatan: Render Free menghapus filesystem lokal saat restart, jadi lampiran
lokal bersifat sementara; database tetap di TiDB. Service juga tidur setelah 15
menit tanpa trafik.

### Android di PC (emulator)

Toolchain yang sudah dipasang di mesin ini: Flutter `D:\flutter-sdk\flutter`, JDK 17 `D:\jdk17`, Android SDK `D:\android-sdk`, AVD `S3PAPD_API34` (Android 14 / API 34, x86_64).

```powershell
# dari root repo
.\scripts\run-android-pc.ps1
```

Script menjalankan backend di `0.0.0.0:8000` (jika belum), emulator, menunggu boot, memasang `release/app-release.apk`, lalu membuka aplikasi. Base URL default aplikasi adalah `http://10.0.2.2:8000/api` (emulator ke host). Login: `admin` / `Admin#2026`.

Jika ingin manual:

```powershell
$env:JAVA_HOME='D:\jdk17'
$env:ANDROID_HOME='D:\android-sdk'
$env:ANDROID_AVD_HOME='D:\AndroidDev\.android\avd'
D:\android-sdk\emulator\emulator.exe -avd S3PAPD_API34 -gpu swiftshader_indirect -no-audio
D:\android-sdk\platform-tools\adb.exe install -r release\app-release.apk
D:\android-sdk\platform-tools\adb.exe shell am start -n id.go.lampungutara.s3papd/.MainActivity
```

## 4. Akun uji

| Peran | Username | Password | Perangkat Daerah |
|---|---|---|---|
| Admin Diskominfo | `admin` | `Admin#2026` | Diskominfo |
| Developer | `dev1` | `Dev#2026` | Diskominfo |
| Developer | `dev2` | `Dev#2026` | Diskominfo |
| Operator | `operator.dinas` | `Operator#2026` | Dinas Contoh A |
| Operator | `operator.kecamatan` | `Operator#2026` | Kecamatan Contoh B |
| Operator tambahan | `operator.diskominfo` | `Operator#2026` | Diskominfo |
| Operator tambahan | `operator.badan` | `Operator#2026` | Badan Contoh C |
| Operator tambahan | `operator.kecamatan2` | `Operator#2026` | Kecamatan Contoh D |

Seeder membuat 5 perangkat daerah fiktif dan 15 permintaan: `diajukan` 3, `diverifikasi` 2, `ditolak` 2, `disetujui` 2, `dikerjakan` 3, `selesai` 3; 3 permintaan per OPD; dev1/dev2 masing-masing 4 tugas; ada contoh ditolak, selesai, overdue, dan progress 40%.

## 5. API

Base URL lokal: `http://127.0.0.1:8000/api`. Base URL produksi:
**`https://diskominfotik.alwaysdata.net/api`**. Semua respons memakai envelope:

```json
{ "success": true, "message": "...", "data": {}, "meta": null }
```

| Metode | Path | Auth | Keterangan |
|---|---|---|---|
| POST | `/api/login` | Publik | `username` atau `email` + `password`; token + profil |
| POST | `/api/logout` | Bearer | Cabut token aktif |
| GET | `/api/me` | Bearer | Profil user + OPD |
| GET | `/api/permintaan` | Bearer | RBAC; `status`, `prioritas`, `perangkat_daerah_id`, `developer_id` (admin), `q`, `page`, `per_page` (1–100) |
| POST | `/api/permintaan` | Bearer | Operator membuat permintaan (`multipart` + `lampiran?`) |
| PUT | `/api/permintaan/{id}` | Bearer | Operator mengubah miliknya saat `diajukan` |
| DELETE | `/api/permintaan/{id}` | Bearer | Operator menghapus miliknya saat `diajukan` (soft delete) |
| GET | `/api/permintaan/{id}` | Bearer | Detail + riwayat + progress + metadata lampiran + `aksi` + `pilihan_penugasan` |
| POST | `/api/permintaan/{id}/lampiran` | Bearer | Operator menambah lampiran (`multipart`) |
| GET | `/api/lampiran/{id}` | Bearer | Unduh lampiran ber-policy (stream) |
| POST | `/api/permintaan/{id}/verifikasi` | Bearer | Admin: `diajukan → diverifikasi` |
| POST | `/api/permintaan/{id}/tolak` | Bearer | Admin: `diajukan → ditolak`, `catatan` wajib |
| POST | `/api/permintaan/{id}/setujui` | Bearer | Admin: `diverifikasi → disetujui`, prioritas + `developer_id` |
| POST | `/api/permintaan/{id}/kerjakan` | Bearer | Developer tertugas: `disetujui → dikerjakan` |
| POST | `/api/permintaan/{id}/progres` | Bearer | Developer tertugas: `catatan`, `persentase?` |
| POST | `/api/permintaan/{id}/selesai` | Bearer | Developer tertugas: `dikerjakan → selesai`, `catatan` wajib |
| GET | `/api/ringkasan` | Bearer | Agregat dashboard per peran |
| GET | `/api/pilihan` | Bearer | Opsi enum; admin juga menerima developer + OPD |
| GET/POST | `/api/admin/users` | Bearer admin | Daftar (cari/paginasi) dan tambah pengguna |
| PUT/DELETE | `/api/admin/users/{id}` | Bearer admin | Ubah/hapus pengguna dengan guard admin terakhir |
| GET/POST | `/api/admin/perangkat-daerah` | Bearer admin | Daftar dan tambah OPD |
| PUT/DELETE | `/api/admin/perangkat-daerah/{id}` | Bearer admin | Ubah/hapus OPD dengan guard relasi |

Field `aksi` pada detail berisi `ubah`, `hapus`, `verifikasi`, `tolak`, `setujui`, `kerjakan`, `tambah_progres`, dan `selesai` yang dihitung server dari policy, sehingga klien tidak menebak izin sendiri. Setiap aksi mengembalikan detail terbaru sehingga klien tidak perlu request kedua. Saat admin membuka permintaan `diverifikasi`, detail juga memuat `pilihan_penugasan` berisi developer dan jumlah tugas aktif.

Contoh:

```bash
TOKEN=$(curl -s -X POST http://127.0.0.1:8000/api/login \
  -H 'Content-Type: application/json' -H 'Accept: application/json' \
  -d '{"username":"admin","password":"Admin#2026"}' | jq -r '.data.token')

curl -s http://127.0.0.1:8000/api/permintaan \
  -H "Authorization: Bearer $TOKEN" -H 'Accept: application/json'
```

Kode galat: `401` token/login, `403` salah peran/ownership, `404` tidak ada, `422` validasi/transisi tidak sah, `500` galat server tanpa stack trace.

Koleksi Postman: [`docs/postman_collection.json`](docs/postman_collection.json). Environment lokal: [`docs/postman_environment.local.json`](docs/postman_environment.local.json). Jalankan:

```bash
npx -y newman run docs/postman_collection.json \
  --env-var base_url=http://127.0.0.1:8000/api
```

## 6. Hak akses

| Aksi | Admin | Developer | Operator |
|---|---|---|---|
| Lihat semua permintaan | Ya | Tidak | Tidak |
| Lihat permintaan OPD sendiri | Ya | Tidak | Ya, semua status |
| Lihat tugas sendiri | Ya | Ya | Tidak |
| Kelola users/OPD | Ya | Tidak | Tidak |
| Verifikasi/tolak | Ya | Tidak | Tidak |
| Prioritas + assign developer | Ya | Tidak | Tidak |
| `disetujui → dikerjakan` | Tidak | Developer tertugas | Tidak |
| `dikerjakan → selesai` | Tidak | Developer tertugas | Tidak |
| Buat/ubah/hapus permintaan | Tidak | Tidak | Milik sendiri saat `diajukan` |
| Hapus riwayat status | Tidak | Tidak | Tidak |

Operator yang membuka permintaan OPD lain menerima `403`; developer yang membuka tugas orang lain menerima `403`. Transisi di luar state machine ditolak `422`.

## 7. State machine

```text
(baru) → diajukan → diverifikasi → disetujui → dikerjakan → selesai
                    ↘ ditolak
```

Syarat: tolak wajib alasan; setujui wajib prioritas + developer; selesai wajib catatan penyelesaian. Riwayat status bersifat immutable (model menolak update/delete).

## 8. Fitur yang selesai

- Login/logout session web + rate limit; login/logout API Sanctum.
- Dashboard jumlah per status dengan rail sebaran; admin per OPD, prioritas, beban developer, dan overdue.
- Daftar permintaan DataTables + filter status/prioritas/OPD/developer/pencarian; filter dilipat di layar sempit; tabel berubah menjadi kartu pada 360 px tanpa scroll horizontal.
- CRUD permintaan operator saat `diajukan`; validasi server-side berbahasa Indonesia; upload PDF/JPG/PNG maks 2 MB ke private disk.
- Detail permintaan + rail alur enam status + timeline riwayat + progress + unduh lampiran ber-policy.
- Aksi verifikasi, tolak, setujui, kerjakan, selesai, tambah progress.
- Master data pengguna dan perangkat daerah dengan guard integritas.
- Desain web baru: token warna/tipografi bersama, sidebar, tema terang/gelap (ikut sistem + toggle manual), komponen Blade (`x-icon`, `x-status-badge`, `x-priority-badge`, `x-workflow-rail`), skip link, dialog konfirmasi `<dialog>`, dan font Plus Jakarta Sans yang di-host lokal.
- API lengkap untuk web dan Android: auth, ringkasan, pilihan formulir, CRUD permintaan, unggah/unduh lampiran, verifikasi/tolak/setujui, aksi developer, serta master data pengguna dan OPD.
- Mobile Flutter kini **bukan read-only**: dashboard per peran, filter lanjutan, ajukan/ubah/hapus permintaan + lampiran PDF/gambar, detail dengan unduhan lampiran, aksi admin (verifikasi, tolak, setujui + tugaskan developer), aksi developer (kerjakan, progres, selesai), serta kelola pengguna/OPD untuk admin. APK universal: [`release/app-release.apk`](release/app-release.apk) (53,0 MB; `minSdk 29`, `targetSdk 36`, label S3PAPD; `flutter test` 40 test lulus). Unduhan publik: [GitHub Release](https://github.com/yogiandaru98/S3PAPD/releases/download/final-releases/app-release.apk) dan tombol di halaman login web.
- Mobile diuji di **emulator Android 14 (API 34) di PC**: login operator/admin/developer, dashboard, daftar, buat permintaan baru, verifikasi + setujui + penugasan developer dari aplikasi, daftar pengguna admin, dan aksi developer lewat API. Screenshot: [`mobile-dashboard-operator.png`](docs/screenshots/mobile-dashboard-operator.png), [`mobile-form-create.png`](docs/screenshots/mobile-form-create.png), [`mobile-detail-operator.png`](docs/screenshots/mobile-detail-operator.png), [`mobile-admin-users.png`](docs/screenshots/mobile-admin-users.png), [`mobile-login.png`](docs/screenshots/mobile-login.png), [`mobile-list.png`](docs/screenshots/mobile-list.png), [`mobile-list-dark.png`](docs/screenshots/mobile-list-dark.png), [`mobile-settings-dark.png`](docs/screenshots/mobile-settings-dark.png).
- Screenshot web: [`web-login-light.png`](docs/screenshots/web-login-light.png), [`web-dashboard-light.png`](docs/screenshots/web-dashboard-light.png), [`web-list-light.png`](docs/screenshots/web-list-light.png), [`web-detail-light.png`](docs/screenshots/web-detail-light.png), [`web-360-list.png`](docs/screenshots/web-360-list.png), dan pasangan tema gelapnya.

## 9. Fitur yang belum selesai / batasan

- Notifikasi in-app, export CSV, ganti password mandiri, dan dashboard mobile pimpinan tidak termasuk scope lean.
- Semua peran menjalankan fiturnya di Android; admin juga dapat mengelola pengguna dan OPD dari tab **Data**. Persetujuan tetap memakai aturan policy dan state machine yang sama dengan web.
- Deployment publik aktif di **Alwaysdata Free** (`https://diskominfotik.alwaysdata.net`), bukan Docker Compose. Docker Compose disediakan untuk lingkungan lokal/penilaian, tetapi belum diverifikasi di mesin ini karena Docker tidak terpasang.
- APK dibangun universal untuk Android 10+ (`minSdk 29`, `targetSdk 36`); cleartext HTTP hanya untuk server lokal, produksi wajib HTTPS. Plugin `file_picker` 10.x masih memakai Kotlin Gradle Plugin; Flutter memberi peringatan masa depan, bukan kegagalan build.
- `flutter analyze --no-fatal-infos` hanya menyisakan info deprecation `package:flutter/material.dart` dari Flutter 3.50; tidak ada error/warning. `flutter test` 40 test lulus.

## 10. Pengujian

```bash
cd backend
php artisan test
```

Cakupan: kontrak API, 401/403/404/422, pesan Indonesia, header keamanan, RBAC lintas OPD, state machine, syarat catatan, immutable history, distribusi seeder, numbering, master-data guard, upload/download lampiran private, CRUD permintaan, aksi admin/developer, dashboard, pilihan formulir, serta manajemen pengguna/OPD. Total 69 test / 328 assertion lulus.

Fresh clone di folder terpisah juga diuji: `composer install`, `migrate:fresh --seed`, dan seluruh test lulus.

Postman/Newman: 24 request, 51 assertion, 0 failure (termasuk kasus 403, 404, 422, tiga aksi developer, CRUD permintaan + lampiran, dashboard, dan master data).

## 11. ERD & dokumentasi

- [`docs/erd.md`](docs/erd.md) — Mermaid ERD.
- [`docs/erd.png`](docs/erd.png) — gambar ERD.
- [`docs/erd.pdf`](docs/erd.pdf) — ERD PDF; source [`docs/erd.html`](docs/erd.html).
- [`docs/DEPLOY-ALWAYSDATA.md`](docs/DEPLOY-ALWAYSDATA.md) — deployment produksi Alwaysdata, env, update, backup.
- [`docs/DEPLOY-RENDER-TIDB.md`](docs/DEPLOY-RENDER-TIDB.md) — alternatif Render + TiDB (butuh kartu).
- [`docs/postman_collection.json`](docs/postman_collection.json)
- [`docs/pernyataan-ai.md`](docs/pernyataan-ai.md)
- [`docs/PROMPT-REVISI.md`](docs/PROMPT-REVISI.md) — spesifikasi operasional.
- [`docs/VALIDASI-DOCX-PDF.md`](docs/VALIDASI-DOCX-PDF.md) — audit kesesuaian.

## 12. Library pihak ketiga

Laravel 12, Laravel Sanctum, Bootstrap 5.3.3, DataTables 1.13.8, jQuery 3.7.1, Flutter, Provider, Dio, flutter_secure_storage, shared_preferences, intl. Semua aset web di-vendor di `backend/public/vendor`; font Plus Jakarta Sans (SIL Open Font License) di-host lokal di `backend/public/assets/fonts` dan `mobile/assets/fonts`.

## 13. Keamanan

Eloquent/parameter binding, Blade escaping, escaping DataTables, CSRF, policy + route model binding, password hash, rate limit login/API, header keamanan dasar, upload private + validasi MIME/ekstensi/ukuran, `APP_DEBUG=false` untuk produksi, `.env` tidak di-commit, dan riwayat status tidak dapat diubah/dihapus.

## 14. Pernyataan AI

Lihat [`docs/pernyataan-ai.md`](docs/pernyataan-ai.md). Penggunaan AI diungkapkan dan setiap tahap diverifikasi dengan test/Newman/manual.