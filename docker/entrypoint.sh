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

exec "$@"
