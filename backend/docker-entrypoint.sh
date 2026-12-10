#!/bin/sh
set -eu

: "${PORT:=8000}"
: "${APP_ENV:=production}"

# Render menyuplai konfigurasi lewat environment variable. .env hanya
# fallback untuk docker-compose lokal.
if [ ! -f .env ]; then
    cp .env.example .env
fi

if [ -z "${APP_KEY:-}" ] && ! grep -q '^APP_KEY=base64:' .env 2>/dev/null; then
    if [ "$APP_ENV" = "production" ]; then
        echo "APP_KEY wajib diisi di environment produksi." >&2
        exit 1
    fi
    php artisan key:generate --force
fi

mkdir -p \
    storage/app/private \
    storage/framework/cache \
    storage/framework/sessions \
    storage/framework/views \
    storage/logs \
    bootstrap/cache

php artisan config:clear >/dev/null 2>&1 || true
php artisan package:discover --ansi

# TiDB Cloud bisa belum siap saat cold start; beri beberapa kesempatan.
for percobaan in 1 2 3 4 5 6; do
    if php artisan migrate --force; then
        break
    fi
    if [ "$percobaan" = "6" ]; then
        echo "Migrasi gagal setelah 6 percobaan. Periksa DB_HOST/DB_PORT/TLS." >&2
        exit 1
    fi
    sleep 5
done

# Hanya untuk deploy pertama. Seed hanya berjalan bila tabel users kosong,
# sehingga SEED_DATABASE=true tidak menghapus data pada restart berikutnya.
if [ "${SEED_DATABASE:-false}" = "true" ]; then
    jumlah=$(php artisan tinker --execute="echo \\App\\Models\\User::query()->count();" 2>/dev/null | tr -d '[:space:]')
    if [ "$jumlah" = "0" ]; then
        php artisan db:seed --force
    fi
fi

php artisan config:cache
php artisan route:cache
php artisan view:cache

exec php artisan serve --host=0.0.0.0 --port="$PORT"