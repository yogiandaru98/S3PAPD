# Deployment Publik: Alwaysdata Free

**Status:** Live sejak 10 Desember 2026.

| Layanan | URL |
|---|---|
| Web | https://diskominfotik.alwaysdata.net |
| API | https://diskominfotik.alwaysdata.net/api |
| Health check | https://diskominfotik.alwaysdata.net/up |
| APK Android | https://github.com/yogiandaru98/S3PAPD/releases/download/final-releases/app-release.apk |

## Stack produksi

```text
Browser / APK Android
        │ HTTPS (Let's Encrypt Alwaysdata)
        ▼
Alwaysdata Free — Apache + PHP 8.3
        │
        ├── Laravel 12 (backend/public)
        └── MariaDB/MySQL Alwaysdata
```

- Akun Alwaysdata: `diskominfotik`
- Site: `diskominfotik.alwaysdata.net`
- Root directory site: `/home/diskominfotik/www/s3papd/backend/public`
- Source: `/home/diskominfotik/www/s3papd`
- Database: `diskominfotik_s3papd`
- Database user: `diskominfotik_s3papd`
- Host database: `mysql-diskominfotik.alwaysdata.net:3306`
- PHP: 8.3
- HTTPS: Let's Encrypt + Force HTTPS
- Cache HTTP Alwaysdata: **nonaktif** (wajib untuk aplikasi dinamis)

> Secret (`APP_KEY`, password database) hanya disimpan di `backend/.env` server dan tidak
> boleh dimasukkan ke repo atau dokumentasi.

## Konfigurasi site Alwaysdata

**Web → Sites → diskominfotik.alwaysdata.net → Configuration**

| Field | Nilai |
|---|---|
| Addresses | `diskominfotik.alwaysdata.net` |
| Type | PHP |
| Root directory | `www/s3papd/backend/public` |
| PHP version | `8.3` |
| Custom php.ini | kosong |
| Environment variables | kosong (Laravel memakai `.env`) |
| Additional vhost directives | kosong |

**SSL:** centang **Force HTTPS**.

**Cache:** biarkan **Enable the cache** tidak dicentang. Cache HTTP akan menyajikan
HTML basi dan merusak session/login.

**WAF:** `None` agar form admin dan API tidak diblokir.

## Environment produksi

File: `/home/diskominfotik/www/s3papd/backend/.env`

```env
APP_NAME=S3PAPD
APP_ENV=production
APP_DEBUG=false
APP_KEY=base64:...
APP_URL=https://diskominfotik.alwaysdata.net
APP_TIMEZONE=Asia/Jakarta
APP_LOCALE=id
APP_FALLBACK_LOCALE=en
APP_FAKER_LOCALE=id_ID
APP_MAINTENANCE_DRIVER=file
BCRYPT_ROUNDS=12

LOG_CHANNEL=daily
LOG_LEVEL=info
LOG_DAILY_DAYS=14

DB_CONNECTION=mysql
DB_HOST=mysql-diskominfotik.alwaysdata.net
DB_PORT=3306
DB_DATABASE=diskominfotik_s3papd
DB_USERNAME=diskominfotik_s3papd
DB_PASSWORD=<password-database>
DB_CHARSET=utf8mb4
DB_COLLATION=utf8mb4_unicode_ci

SESSION_DRIVER=database
SESSION_LIFETIME=120
SESSION_ENCRYPT=false
SESSION_PATH=/
SESSION_DOMAIN=null
SESSION_SECURE_COOKIE=true
SESSION_SAME_SITE=lax

CACHE_STORE=database
QUEUE_CONNECTION=sync
FILESYSTEM_DISK=local
BROADCAST_CONNECTION=log

MAIL_MAILER=log
MAIL_FROM_ADDRESS="noreply@diskominfotik.alwaysdata.net"
MAIL_FROM_NAME="${APP_NAME}"

# Opsional: ganti URL APK setelah release baru
APK_DOWNLOAD_URL=https://github.com/yogiandaru98/S3PAPD/releases/download/final-releases/app-release.apk
```

## Deploy pertama (ringkas)

```bash
ssh diskominfotik@ssh-diskominfotik.alwaysdata.net

mkdir -p ~/www
cd ~/www
git clone --depth 1 https://github.com/yogiandaru98/S3PAPD.git s3papd

cd s3papd/backend
composer install --no-dev --optimize-autoloader

cp .env.example .env
nano .env

php artisan key:generate
php artisan migrate --seed --force

php artisan config:cache
php artisan route:cache
php artisan view:cache

chmod 600 .env
chmod -R u+rwX storage bootstrap/cache
```

Jangan jalankan `migrate --seed` lagi setelah data dipakai; seeder mereset data
contoh. Untuk update kode cukup `migrate --force`.

## Update aplikasi

Dari SSH:

```bash
cd ~/www/s3papd
git pull --ff-only

cd backend
composer install --no-dev --optimize-autoloader
php artisan migrate --force

php artisan optimize:clear
php artisan config:cache
php artisan route:cache
php artisan view:cache
```

Jika mengubah `.env`, `optimize:clear` lalu cache ulang. Tidak perlu restart
Apache.

## APK Android

Halaman login menyediakan tombol **Unduh aplikasi Android** yang mengarah ke
GitHub Release:

```text
https://github.com/yogiandaru98/S3PAPD/releases/download/final-releases/app-release.apk
```

URL diatur di `backend/config/app.php` (`apk_download_url`) dengan override env
`APK_DOWNLOAD_URL`. Setelah publish release baru:

1. Upload APK ke GitHub Release.
2. Ubah `APK_DOWNLOAD_URL` di `.env` server.
3. Jalankan:
   ```bash
   php artisan config:cache
   ```

APK memakai API produksi:

```text
https://diskominfotik.alwaysdata.net/api
```

Di aplikasi, base URL juga bisa diubah dari **Akun → Server API**.

## Backup

Database dapat diekspor dari phpMyAdmin Alwaysdata atau `mysqldump`. Lampiran
tersimpan di:

```text
/home/diskominfotik/www/s3papd/backend/storage/app/private
```

Sertakan folder tersebut saat backup penuh. Free plan memiliki disk 1 GB;
pantau pemakaian lewat **Usage**.

## Troubleshooting

| Gejala | Penyebab / solusi |
|---|---|
| 403 | Root directory bukan `backend/public` |
| 404 semua route | Root directory masih `www` atau `.htaccess` tidak terbaca |
| 500 | Cek `storage/logs/laravel.log`, `APP_KEY`, permission |
| 419 Page Expired | Force HTTPS/`APP_URL`/session; jalankan cache ulang |
| CSS/JS hilang | `APP_URL` harus `https://`, bukan `http://` |
| DB access denied | User/password `diskominfotik_s3papd` salah |
| Unknown database | `DB_DATABASE=diskominfotik_s3papd` |
| `could not find driver` | Versi PHP site/CLI tidak sama; samakan 8.3 |
| Composer OOM | `COMPOSER_MEMORY_LIMIT=-1 composer install ...` |
| Halaman admin terblokir | WAF selalu None |

Log:

```bash
tail -n 100 ~/www/s3papd/backend/storage/logs/laravel.log
```

## Keamanan

- `APP_DEBUG=false`, `APP_ENV=production`.
- Password database dan `APP_KEY` hanya di `.env` (chmod 600).
- Ganti password admin seed setelah login pertama.
- Rotasi password DB jika pernah terekspos di chat/log.
- Jangan menaruh `.env` di `public/`.
- Free plan: tidak ada SLA; lakukan backup rutin.
