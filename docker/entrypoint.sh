#!/bin/sh
set -e

LOCK_FILE="/tmp/entrypoint.lock"
STAMP_FILE="/tmp/entrypoint.synced"

(
    flock -x 9

    if [ ! -f "$STAMP_FILE" ]; then
        mkdir -p \
            /var/www/html/bootstrap/cache \
            /var/www/html/storage/app/public \
            /var/www/html/storage/framework/cache/data \
            /var/www/html/storage/framework/sessions \
            /var/www/html/storage/framework/testing \
            /var/www/html/storage/framework/views \
            /var/www/html/storage/logs

        if [ "$(id -u)" = "0" ]; then
            chown -R www-data:www-data \
                /var/www/html/bootstrap/cache \
                /var/www/html/storage/framework \
                /var/www/html/storage/logs

            chown www-data:www-data \
                /var/www/html/storage \
                /var/www/html/storage/app \
                /var/www/html/storage/app/public
        fi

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

        if [ "$(id -u)" = "0" ] && [ ! -e /var/www/html/public/storage ]; then
            ln -s /var/www/html/storage/app/public /var/www/html/public/storage
        fi

        touch "$STAMP_FILE"
    fi
) 9>"$LOCK_FILE"

exec "$@"
