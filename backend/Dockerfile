# syntax=docker/dockerfile:1

FROM composer:2 AS vendor

WORKDIR /app

COPY composer.json composer.lock ./
RUN composer install \
    --no-dev \
    --prefer-dist \
    --no-interaction \
    --no-scripts \
    --no-autoloader

COPY . .
RUN composer dump-autoload --no-dev --optimize --no-scripts

FROM php:8.3-cli

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates libonig-dev \
    && docker-php-ext-install pdo_mysql mbstring opcache \
    && rm -rf /var/lib/apt/lists/*

RUN printf '%s\n' \
    'opcache.enable=1' \
    'opcache.enable_cli=1' \
    'opcache.memory_consumption=64' \
    'opcache.validate_timestamps=0' \
    'opcache.max_accelerated_files=10000' \
    > /usr/local/etc/php/conf.d/zz-s3papd.ini

WORKDIR /app

COPY --from=vendor /app /app
COPY docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

RUN chmod +x /usr/local/bin/docker-entrypoint.sh \
    && mkdir -p \
        storage/app/private \
        storage/framework/cache \
        storage/framework/sessions \
        storage/framework/views \
        storage/logs \
        bootstrap/cache \
    && chown -R www-data:www-data /app

ENV PORT=8000 \
    HOME=/tmp

USER www-data

EXPOSE 8000

ENTRYPOINT ["docker-entrypoint.sh"]