# Stage 1: Build frontend assets (Vite)
FROM node:26-alpine AS frontend
WORKDIR /app

COPY package.json package-lock.json* ./
RUN npm ci

COPY resources ./resources
COPY vite.config.* ./
COPY public ./public
RUN npm run build

# Stage 2: Install PHP dependencies (production)
FROM composer:2 AS vendor
WORKDIR /app

COPY composer.json composer.lock ./
RUN composer install \
    --no-dev \
    --no-interaction \
    --no-scripts \
    --no-autoloader \
    --prefer-dist

COPY . .
RUN composer dump-autoload --optimize --no-dev --no-scripts

# Stage 3: Shared PHP-FPM Alpine base
FROM php:8.6-fpm-alpine AS base

RUN apk add --no-cache \
    icu-libs \
    libzip \
    oniguruma \
    libpng \
    libjpeg-turbo \
    freetype \
    fcgi \
    && apk add --no-cache --virtual .build-deps \
    $PHPIZE_DEPS \
    icu-dev \
    libzip-dev \
    oniguruma-dev \
    libpng-dev \
    libjpeg-turbo-dev \
    freetype-dev \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j$(nproc) \
    pdo_mysql \
    mbstring \
    intl \
    zip \
    gd \
    && apk del .build-deps

COPY docker/php/fpm-pool.conf /usr/local/etc/php-fpm.d/zz-lpmunsika.conf
COPY docker/php/php.ini /usr/local/etc/php/conf.d/zz-php.ini

WORKDIR /var/www/html

# Stage 4: Local development (used by docker-compose.yml)
FROM base AS development

RUN apk add --no-cache git unzip shadow \
    && groupmod -o -g 1000 www-data \
    && usermod -o -u 1000 -g www-data www-data

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

USER www-data

EXPOSE 9000
CMD ["php-fpm"]

# Stage 5: Production runtime (default target, tuned for e2-micro)
FROM base AS runtime

COPY docker/php/opcache.ini /usr/local/etc/php/conf.d/zz-opcache.ini

COPY --from=vendor /app/vendor ./vendor
COPY --chown=www-data:www-data . .
COPY --from=frontend --chown=www-data:www-data /app/public/build ./public/build

RUN mkdir -p bootstrap/cache storage/app/public storage/framework/cache/data storage/framework/sessions storage/framework/testing storage/framework/views storage/logs \
    && chown -R www-data:www-data /var/www/html/bootstrap/cache /var/www/html/storage

COPY docker/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
    CMD SCRIPT_NAME=/ping SCRIPT_FILENAME=/ping REQUEST_METHOD=GET cgi-fcgi -bind -connect 127.0.0.1:9000 | grep -q pong

EXPOSE 9000
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["php-fpm"]
