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
    pcntl \
    && apk del .build-deps

COPY docker/php/fpm-pool.conf /usr/local/etc/php-fpm.d/zz-lpmunsika.conf
COPY docker/php/php.ini /usr/local/etc/php/conf.d/zz-php.ini

WORKDIR /var/www/html

HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
    CMD SCRIPT_NAME=/ping SCRIPT_FILENAME=/ping REQUEST_METHOD=GET cgi-fcgi -bind -connect 127.0.0.1:9000 | grep -q pong

# Stage 4: Local development (used by docker-compose.yml)
FROM base AS local

ARG UID=1000
ARG GID=1000

COPY --from=mlocati/php-extension-installer:2 /usr/bin/install-php-extensions /usr/local/bin/

RUN apk add --no-cache git unzip shadow \
    && install-php-extensions redis \
    && groupmod -o -g ${GID} www-data \
    && usermod -o -u ${UID} -g www-data www-data

COPY docker/php/php.local.ini /usr/local/etc/php/conf.d/zzz-local.ini
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

ENV COMPOSER_HOME=/tmp/composer

USER www-data

EXPOSE 9000
CMD ["php-fpm"]

# Stage 5: Production runtime (default target, tuned for e2-micro)
FROM base AS production

RUN cp "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini"

COPY docker/php/opcache.production.ini /usr/local/etc/php/conf.d/zz-opcache.ini

COPY --from=vendor /app/vendor ./vendor
COPY . .
COPY --from=frontend /app/public/build ./public/build

RUN mkdir -p bootstrap/cache storage/app/public storage/framework/cache/data storage/framework/sessions storage/framework/testing storage/framework/views storage/logs \
    && ln -sfn /var/www/html/storage/app/public /var/www/html/public/storage \
    && chown -R www-data:www-data /var/www/html/bootstrap/cache /var/www/html/storage

COPY docker/entrypoint.production.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 9000
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["php-fpm"]
