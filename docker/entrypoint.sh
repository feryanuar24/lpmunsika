#!/bin/sh
set -e

mkdir -p \
    /var/www/html/bootstrap/cache \
    /var/www/html/storage/app/public \
    /var/www/html/storage/framework/cache/data \
    /var/www/html/storage/framework/sessions \
    /var/www/html/storage/framework/testing \
    /var/www/html/storage/framework/views \
    /var/www/html/storage/logs

chown -R www-data:www-data \
    /var/www/html/bootstrap/cache \
    /var/www/html/storage/framework \
    /var/www/html/storage/logs

chown www-data:www-data \
    /var/www/html/storage \
    /var/www/html/storage/app \
    /var/www/html/storage/app/public

if [ -d /var/www/public-shared ]; then
    rm -rf /var/www/public-shared/build
    for item in /var/www/html/public/* /var/www/html/public/.[!.]*; do
        [ -e "$item" ] || continue
        name=$(basename "$item")
        [ "$name" = "storage" ] && continue
        cp -a "$item" /var/www/public-shared/
    done
    mkdir -p /var/www/public-shared/storage
fi

if [ ! -e /var/www/html/public/storage ]; then
    ln -s /var/www/html/storage/app/public /var/www/html/public/storage
fi

exec "$@"
