# Deploy Gratis: Render Free Web Service + TiDB Cloud Starter

Panduan ini khusus untuk S3PAPD (Laravel 12 + MySQL) **tanpa kartu kredit/debit**.
Kombinasinya: container Laravel di Render Free Web Service, database MySQL-compatible
di TiDB Cloud Starter. Rencana waktu: **25 jam**, dengan deploy pertama sebelum jam ke-6.

> Ini lingkungan demo/penilaian, bukan produksi publik. Render Free bisa restart
> sewaktu-waktu, tidur setelah 15 menit tanpa trafik, dan menghapus filesystem lokal.
> Data relational tetap aman di TiDB; lampiran lokal **hilang** saat restart/redeploy.

## Arsitektur

```text
Browser / APK Android
        │ HTTPS (TLS Render)
        ▼
Render Free Web Service (Docker)
  Laravel 12 + PHP 8.3 + php artisan serve
        │ TLS publik, port 4000
        ▼
TiDB Cloud Starter (MySQL-compatible)
```

## Yang perlu disiapkan

- Akun GitHub yang berisi repo ini.
- Akun Render (gratis, tanpa kartu untuk Free Web Service).
- Akun TiDB Cloud dan satu instance **Starter** (free quota, tanpa kartu).
- PHP 8.3 lokal hanya untuk membuat `APP_KEY` dan menjalankan test.

## Rencana 25 jam

| Jam | Pekerjaan | Target |
|---|---|---|
| 0–1 | Buat TiDB Starter, database, user, password; catat host/port | Koneksi SQL berhasil |
| 1–2 | Siapkan `APP_KEY`, review env, jalankan test | `php artisan test` hijau |
| 2–4 | Push repo; buat Render Blueprint/Web Service; isi env | Build pertama sukses |
| 4–6 | Migrasi + seed; buka `/up`, login web, cek API | Web hidup |
| 6–9 | Uji semua peran, unggah/unduh lampiran, mobile | Fitur inti lolos |
| 9–12 | Amankan admin, matikan seed, dokumentasi/screenshot | Siap dinilai |
| 12–25 | Buffer troubleshooting, rebuild APK, presentasi | Tidak ada kerja kritis di jam terakhir |

Jangan menunggu build pertama di 2 jam terakhir: build Docker Render bisa 5–10 menit
dan cold start ~1 menit.

## 1. TiDB Cloud Starter

1. Masuk ke [TiDB Cloud](https://tidbcloud.com/), buat instance **Starter**.
   Pilih region **Singapore** (dekat Indonesia dan dekat region Render).
   Jangan pilih Essential/Premium yang meminta pembayaran.
2. Buka instance → **Connect** → **Public** → pilih **PHP (PDO)** atau **MySQL**.
3. Salin:
   - host (`gateway01....prod.aws.tidbcloud.com` atau sejenisnya),
   - port `4000`,
   - username (sering berbentuk `xxxxxxxx.root`),
   - password hasil **Generate Password**.
4. Buat database. Cara paling mudah: buka **SQL Editor** di console TiDB, lalu:

```sql
CREATE DATABASE IF NOT EXISTS s3papd
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
```

5. Jika console menyediakan IP allowlist, izinkan `0.0.0.0/0` untuk endpoint publik.
   Render Free tidak memberi IP keluar statis, jadi allowlist IP tunggal akan gagal.
   Kompensasinya: TLS wajib + password kuat; jangan pakai password yang sama di tempat lain.
6. Uji dari lokal (opsional, butuh client MySQL):

```bash
mysql --host=<HOST> --port=4000 --user='<USER>' --password \
  --ssl-mode=VERIFY_CA --ssl-ca=/etc/ssl/certs/ca-certificates.crt \
  -e "SELECT VERSION(), CURRENT_USER();"
```

Di Windows, `--ssl-ca` bisa diganti path sertifikat ISRG Root X1 atau gunakan
SQL Editor TiDB untuk verifikasi awal.

> TiDB Cloud Starter memakai TLS untuk endpoint publik. Container Debian sudah
> menyertakan CA bundle di `/etc/ssl/certs/ca-certificates.crt`; Laravel membaca
> path itu dari `MYSQL_ATTR_SSL_CA`.

## 2. Siapkan aplikasi

Di root repo:

```bash
cd backend
php artisan key:generate --show
php artisan test
```

Simpan output `base64:...` untuk `APP_KEY`; **jangan commit**. Commit deployment
files sudah tersedia (`render.yaml`, Dockerfile, entrypoint) — lihat bagian 6.

## 3. Deploy ke Render

### Opsi A — Blueprint (disarankan)

1. Push repo ke GitHub. Render → **New** → **Blueprint** → pilih repo.
2. Render membaca `render.yaml` dan meminta nilai untuk variabel `sync: false`:
   - `APP_KEY` — output `php artisan key:generate --show`
   - `APP_URL` — isi sementara `https://s3papd.onrender.com`; sesuaikan setelah nama service final
   - `DB_HOST`, `DB_DATABASE`, `DB_USERNAME`, `DB_PASSWORD` — dari TiDB
3. Pastikan plan **Free**, region **Singapore**, health check `/up`.
4. Sebelum deploy pertama, ubah `SEED_DATABASE` menjadi `true` di dashboard
   (atau ubah `render.yaml`, commit, lalu sync). Entrypoint hanya seed jika tabel
   `users` masih kosong, jadi restart berikutnya tidak mereset data.
5. **Deploy**. Tunggu build + start. Jika berhasil, buka:
   `https://<service>.onrender.com/up` → harus `200`.

### Opsi B — Web Service manual

1. Render → **New** → **Web Service** → repo GitHub.
2. Isi:
   - Name: `s3papd`
   - Region: Singapore
   - Branch: `main`
   - Runtime: **Docker**
   - Root Directory: `backend`
   - Dockerfile Path: `Dockerfile`
   - Plan: **Free**
   - Health Check Path: `/up`
3. Tambahkan environment variables di tabel bawah.
4. Deploy, lalu atur `SEED_DATABASE=true` untuk deploy pertama dan `false` setelah seed.

## 4. Environment variables Render

| Key | Nilai | Catatan |
|---|---|---|
| `APP_NAME` | `S3PAPD` | |
| `APP_ENV` | `production` | |
| `APP_DEBUG` | `false` | Jangan pernah `true` di publik |
| `APP_KEY` | `base64:...` | Dari `php artisan key:generate --show` |
| `APP_URL` | `https://<service>.onrender.com` | HTTPS, tanpa slash akhir |
| `APP_TIMEZONE` | `Asia/Jakarta` | |
| `APP_LOCALE` | `id` | |
| `TRUSTED_PROXIES` | `*` | Render adalah reverse proxy; tanpa ini URL/cookie HTTPS salah |
| `LOG_CHANNEL` | `stderr` | Log muncul di Render |
| `LOG_LEVEL` | `info` | |
| `DB_CONNECTION` | `mysql` | |
| `DB_HOST` | host TiDB | |
| `DB_PORT` | `4000` | **bukan 3306** |
| `DB_DATABASE` | `s3papd` | |
| `DB_USERNAME` | user TiDB | |
| `DB_PASSWORD` | password TiDB | Simpan sebagai secret |
| `DB_CHARSET` | `utf8mb4` | |
| `DB_COLLATION` | `utf8mb4_unicode_ci` | Didukung TiDB |
| `MYSQL_ATTR_SSL_CA` | `/etc/ssl/certs/ca-certificates.crt` | Wajib untuk TLS TiDB |
| `SESSION_DRIVER` | `database` | Bertahan saat cold start |
| `SESSION_SECURE_COOKIE` | `true` | HTTPS Render |
| `SESSION_SAME_SITE` | `lax` | |
| `CACHE_STORE` | `database` | Tidak ada Redis gratis yang perlu |
| `QUEUE_CONNECTION` | `sync` | Free tidak punya worker |
| `FILESYSTEM_DISK` | `local` | **Ephemeral** |
| `SEED_DATABASE` | `true` saat pertama, lalu `false` | Seed hanya jika `users` kosong |

`PORT` diisi otomatis oleh Render; jangan hardcode `10000`. Entrypoint memakai
`$PORT` dan `php artisan serve --host=0.0.0.0`.

## 5. Verifikasi setelah deploy

```bash
BASE=https://<service>.onrender.com

curl -i $BASE/up
curl -i $BASE/login

TOKEN=$(curl -s -X POST $BASE/api/login \
  -H 'Content-Type: application/json' -H 'Accept: application/json' \
  -d '{"username":"admin","password":"Admin#2026"}' | jq -r '.data.token')

curl -s $BASE/api/permintaan -H "Authorization: Bearer $TOKEN" | jq '.meta'
```

Checklist web:
- [ ] `/up` 200.
- [ ] Login admin, dashboard tampil, tidak ada mixed content.
- [ ] Daftar/filter/detail; buat permintaan + lampiran.
- [ ] Admin verifikasi → setujui → developer muncul.
- [ ] Developer kerjakan → progres → selesai (atau API).
- [ ] Logout lalu login operator; data hanya OPD-nya.
- [ ] Ganti password admin default **segera** lewat menu pengguna.

Checklist Android:
- [ ] Di tab **Akun → Server API**, isi `https://<service>.onrender.com/api`.
- [ ] Login, dashboard, daftar, detail.
- [ ] Buat/ubah permintaan; unggah lampiran.
- [ ] Admin verifikasi/setujui; developer aksi.
- [ ] Unduh lampiran.

Untuk APK yang dibagikan, build dengan URL Render agar pengguna tidak perlu
mengubah server manual:

```bash
cd mobile
flutter build apk --release \
  --dart-define=API_BASE_URL=https://<service>.onrender.com/api
```

## 6. File deployment di repo

| File | Fungsi |
|---|---|
| `render.yaml` | Blueprint Render Free, Docker, health check `/up`, env non-secret |
| `backend/Dockerfile` | Multi-stage Composer + PHP 8.3, CA bundle, non-root, `$PORT` |
| `backend/docker-entrypoint.sh` | Migrasi aman, seed sekali, cache config/route/view, serve `$PORT` |
| `backend/bootstrap/app.php` | Trust proxy Render untuk HTTPS/rate limit/IP |
| `backend/app/Providers/AppServiceProvider.php` | Paksa skema HTTPS di production |
| `docker-compose.yml` | Tetap untuk lokal; `SEED_DATABASE=true` untuk data demo |

## 7. Keamanan minimum

- Ganti password `admin` setelah login pertama. Jangan biarkan kredensial seed
  dapat diakses publik.
- `APP_DEBUG=false`; jangan menyalakan debug untuk mencari error di situs publik.
- `APP_KEY` hanya di dashboard Render. Mengganti key = semua sesi/token lama invalid.
- Jangan commit `.env`, password TiDB, atau `APP_KEY` ke repo.
- Rate limit login API/Web sudah aktif; dengan trust proxy, IP asli klien terbaca.
- Lampiran divalidasi MIME/ekstensi/ukuran dan disimpan private, tetapi filesystem
  Render ephemeral. Untuk demo, unggah ulang setelah restart.

## 8. Batasan Render Free yang harus diterima

- **Tidur setelah 15 menit** tanpa trafik; request pertama ~30–60 detik.
- **Filesystem hilang** saat restart/redeploy/spin-down: lampiran lokal hilang.
  Database TiDB tetap.
- **750 instance hours/bulan**; jangan memasang uptime pinger 24/7.
- **0,1 CPU / 512 MB**; `php artisan serve` cukup untuk demo, bukan beban produksi.
- Tidak ada shell/SSH di Free; semua perintah runtime harus lewat entrypoint.
- Build/bandwidth punya kuota; jika habis tanpa kartu, service disuspend.
- TiDB Starter punya kuota gratis; pantau console. Jangan menganggap ini backup:
  lakukan `mysqldump` berkala untuk data penting.

### Lampiran dan free tier

Render Free tidak punya persistent disk. Pilihan:
1. **Demo:** terima lampiran ephemeral; unggah ulang setelah restart.
2. **Persisten tanpa kartu:** simpan blob di TiDB (perlu perubahan kode; tidak
   disarankan untuk file besar), atau gunakan object storage gratis lain yang
   benar-benar tanpa kartu.
3. **Berbayar:** Render disk/objek storage; keluar dari batasan tanpa kartu.

## 9. Troubleshooting

| Gejala | Penyebab / solusi |
|---|---|
| Deploy gagal: `APP_KEY wajib` | Isi env `APP_KEY` dengan output `php artisan key:generate --show` |
| Deploy gagal: port | Jangan set `PORT`; entrypoint memakai `$PORT` Render. Cek log start |
| 502 Bad Gateway | Proses belum listen di `$PORT` atau crash; lihat Render Logs |
| `SQLSTATE[HY000] [2002]` | `DB_HOST`/`DB_PORT` salah; port TiDB `4000` |
| TLS/certificate error | Pastikan `MYSQL_ATTR_SSL_CA` ada di image dan host TiDB benar |
| Migrasi menggantung | IP allowlist TiDB, region, atau koneksi publik; cek SQL Editor |
| 419 Page Expired | `APP_URL`/HTTPS/cookie; pastikan trust proxy dan `SESSION_SECURE_COOKIE=true` |
| CSS/JS hilang atau mixed content | `APP_URL` harus `https://...`; redeploy setelah mengubah |
| Login lambat pertama kali | Render cold start; tunggu ~60 detik |
| Data seed kembali berubah | `SEED_DATABASE` masih `true`; set `false` dan redeploy |
| Build kehabisan memory | Composer stage sudah terpisah; jangan tambah Node/build frontend ke image ini |
| Lampiran hilang | Filesystem Free ephemeral; lihat bagian 8 |

## 10. Backup, rollback, dan operasi

Backup logis dari TiDB (client MySQL):

```bash
mysqldump --host=<HOST> --port=4000 --user='<USER>' --password \
  --ssl-mode=VERIFY_CA --ssl-ca=/etc/ssl/certs/ca-certificates.crt \
  --single-transaction --routines --triggers s3papd > s3papd-$(date +%F).sql
```

Restore:

```bash
mysql --host=<HOST> --port=4000 --user='<USER>' --password \
  --ssl-mode=VERIFY_CA --ssl-ca=/etc/ssl/certs/ca-certificates.crt \
  s3papd < s3papd-YYYY-MM-DD.sql
```

Rollback aplikasi: Render → service → **Deploys** → pilih deploy sukses sebelumnya
→ **Rollback**. Rollback kode tidak otomatis rollback migrasi database; jangan
menjalankan `migrate:rollback` di data demo tanpa backup.

## 11. Definisi selesai

- [ ] Render service status **Live**, health check `/up` 200.
- [ ] TiDB terhubung via TLS; `php artisan migrate` sukses.
- [ ] Seed pertama sukses; `SEED_DATABASE=false` setelahnya.
- [ ] Login web dan APK berhasil.
- [ ] Semua peran menyelesaikan alur inti.
- [ ] Password admin default sudah diganti.
- [ ] Screenshot web/Android dari URL Render tersimpan.
- [ ] `README.md` menyebut URL demo dan batasan free tier.