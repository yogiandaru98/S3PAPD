#!/bin/sh
set -e

if [ ! -f .env ]; then
    cp .env.example .env
fi

if ! grep -q '^APP_KEY=base64:' .env; then
    php artisan key:generate --force
fi

php artisan config:clear >/dev/null 2>&1 || true
php artisan package:discover --ansi
php artisan migrate --seed --force

exec php artisan serve --host=0.0.0.0 --port=8000