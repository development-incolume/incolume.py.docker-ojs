# syntax=docker/dockerfile:1
#
# RJP â€” Open Journal Systems
# nginx + PHP-FPM 8.2 (substitui Apache + PHP 8.1 do rjp-0-8-0)
#
# Construir:
#   docker build -t incolume/rjp-ojs:`uv version --short` .
#   docker build --build-arg OJS_VERSION=3_3_0-15 -t incolume/rjp-ojs:3.3.0-15 .
#
# O PHP 8.2 Ã© a Ãºltima branch compatÃ­vel com a linha OJS 3.3. Em 02/12/2026 o
# php:8.2-fpm-alpine aponta para 8.2.36 (19/11/2026), o mÃ­nimo que corrige o
# php2shell e a leva de novembro/2026. Ver:
#   docs/analysis_artifacts/compatibilidade-ojs-3.3.0-15-php.md

###############################################################################
# EstÃ¡gio 1 â€” assets
#
# O OJS 3.3 usa Vue CLI 4 / webpack 4, que depende de --openssl-legacy-provider
# e nÃ£o compila de forma confiÃ¡vel em Node 22+. O Node 20 fica isolado neste
# estÃ¡gio e nÃ£o Ã© copiado para a imagem final.
###############################################################################
FROM node:20-alpine AS assets

ARG OJS_VERSION=3_3_0-15
ARG HTTP_PROXY=""
ARG HTTPS_PROXY=""

ENV http_proxy=${HTTP_PROXY} \
    https_proxy=${HTTPS_PROXY} \
    HTTP_PROXY=${HTTP_PROXY} \
    HTTPS_PROXY=${HTTPS_PROXY} \
    CYPRESS_INSTALL_BINARY=0 \
    NODE_OPTIONS=--openssl-legacy-provider

WORKDIR /src

RUN set -xe \
    && apk add --no-cache git \
    && git config --global url.https://.insteadOf git:// \
    && git config --global advice.detachedHead false \
    && git clone --depth 1 --single-branch --branch "${OJS_VERSION}" \
        --progress https://github.com/pkp/ojs.git . \
    && git submodule update --init --recursive

# Remove .git aqui para nÃ£o inflar a camada copiada para o estÃ¡gio final.
RUN set -xe \
    && npm install --legacy-peer-deps --no-audit --no-fund \
    && npm run build \
    && rm -rf node_modules \
    && find . -name ".git" -type d -prune -exec rm -rf '{}' +

###############################################################################
# EstÃ¡gio 2 â€” runtime: nginx + php-fpm 8.2
###############################################################################
FROM php:8.2-fpm-alpine

LABEL maintainer="Ricardo Brito do Nascimento <ricardo.brito@presidencia.gov.br>"

WORKDIR /var/www/html

ARG HTTP_PROXY=""
ARG HTTPS_PROXY=""
ARG OJS_VERSION=3_3_0-15

# Composer rodando como root dentro do contÃªiner
ENV COMPOSER_ALLOW_SUPERUSER=1 \
    http_proxy=${HTTP_PROXY} \
    https_proxy=${HTTPS_PROXY} \
    HTTP_PROXY=${HTTP_PROXY} \
    HTTPS_PROXY=${HTTPS_PROXY} \
    SERVERNAME="localhost" \
    HTTPS="on" \
    OJS_VERSION=${OJS_VERSION} \
    OJS_CLI_INSTALL="0" \
    OJS_DB_HOST="localhost" \
    OJS_DB_USER="ojs" \
    OJS_DB_NAME="ojs" \
    OJS_WEB_CONF="/etc/nginx/http.d/ojs.conf" \
    OJS_CONF="/var/www/html/config.inc.php"

# Mesmo layout do PHP oficial (php.ini em /usr/local/etc/php)
ENV PHP_INI_DIR=/usr/local/etc/php

# Bibliotecas necessÃ¡rias em runtime (as -dev entram sÃ³ no build)
RUN apk add --no-cache \
        nginx \
        dcron \
        su-exec \
        ca-certificates \
        curl \
        openssl \
        patch \
        tzdata \
        icu-libs \
        libzip \
        oniguruma \
        libpng \
        freetype \
        libjpeg-turbo \
        libwebp \
        libpq \
        bzip2 \
        gettext-libs

# ExtensÃµes exigidas pelo OJS. As demais (ctype, curl, dom, fileinfo, filter,
# iconv, json, libxml, mbstring, openssl, phar, posix, session, simplexml,
# tokenizer, xml, xmlreader, xmlwriter, zlib) jÃ¡ vÃªm no php:8.2-fpm-alpine.
RUN set -xe \
    && apk add --no-cache --virtual .build-deps \
        $PHPIZE_DEPS \
        git \
        unzip \
        icu-dev \
        libzip-dev \
        oniguruma-dev \
        libpng-dev \
        freetype-dev \
        libjpeg-turbo-dev \
        libwebp-dev \
        postgresql-dev \
        bzip2-dev \
        gettext-dev \
        linux-headers \
    && docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp \
    && docker-php-ext-install -j"$(nproc)" \
        bcmath \
        bz2 \
        exif \
        gd \
        gettext \
        intl \
        opcache \
        pcntl \
        pdo_pgsql \
        pgsql \
        shmop \
        sockets \
        sysvmsg \
        sysvsem \
        sysvshm \
        zip \
    && apk del --no-cache .build-deps

# CÃ³digo e assets jÃ¡ compilados no estÃ¡gio 1
COPY --from=assets /src /var/www/html

# DependÃªncias PHP (mesmos passos do rjp-0-8-0)
COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer

COPY exclude.list /tmp/exclude.list

RUN set -xe \
    && apk add --no-cache --virtual .composer-deps git unzip \
    && composer --working-dir=lib/pkp install --no-dev --no-interaction --prefer-dist --no-progress --classmap-authoritative \
    && composer --working-dir=plugins/paymethod/paypal install --no-dev --no-interaction --prefer-dist --no-progress --classmap-authoritative \
    && composer --working-dir=plugins/generic/citationStyleLanguage install --no-dev --no-interaction --prefer-dist --no-progress --classmap-authoritative \
    && cp config.TEMPLATE.inc.php config.inc.php \
    && mkdir -p /var/www/files /var/www/html/cache /var/www/html/public /run/nginx /var/log/nginx \
    && ln -sf /dev/stdout /var/log/nginx/access.log \
    && ln -sf /dev/stderr /var/log/nginx/error.log \
    && rm -f /etc/nginx/http.d/default.conf \
    && echo "0 * * * *   /usr/local/bin/ojs-run-scheduled" | crontab - \
    && rm -rf $(tr -d '\r' < /tmp/exclude.list) \
    && apk del --no-cache .composer-deps \
    && rm -f /usr/local/bin/composer \
    && rm -rf /tmp/* /root/.cache/* /root/.composer /root/.npm /var/cache/apk/* \
    && find . -name ".git" -type d -prune -exec rm -Rf '{}' + \
    && find . -name ".travis.yml" -exec rm -Rf '{}' + \
    && find . -name "test" -type d -prune -exec rm -Rf '{}' + \
    && find . \( -name .gitignore -o -name .gitmodules -o -name .keepme \) -exec rm -Rf '{}' +

# Tema Immersion (compatível com OJS 3.3.0.x) - issue #25
ARG IMMERSION_VERSION="v1_1_1-1"
RUN set -xe \
    && curl -fL "https://github.com/pkp/immersion/releases/download/${IMMERSION_VERSION}/immersion-${IMMERSION_VERSION}.tar.gz" -o /tmp/immersion.tar.gz \
    && tar -xzf /tmp/immersion.tar.gz -C /var/www/html/plugins/themes \
    && rm -f /tmp/immersion.tar.gz

COPY root/ /

# CÃ³digo permanece root:root; sÃ³ os diretÃ³rios de escrita e o config.inc.php
# (escrito pelo instalador web) pertencem ao usuÃ¡rio do PHP-FPM.
# O certificado Ã© gerado em runtime (ojs-pre-start); aqui usa-se um temporÃ¡rio
# sÃ³ para validar o nginx no build.
RUN chmod +x /usr/local/bin/ojs-* \
    && chown -R www-data:www-data /var/www/files /var/www/html/cache /var/www/html/public \
    && chown www-data:www-data /var/www/html/config.inc.php \
    && mkdir -p /etc/ssl/nginx \
    && openssl req -x509 -nodes -days 1 -newkey rsa:2048 \
        -keyout /etc/ssl/nginx/server.key \
        -out /etc/ssl/nginx/server.pem \
        -subj "/CN=localhost" 2>/dev/null \
    && nginx -t \
    && php-fpm -t \
    && rm -f /etc/ssl/nginx/server.key /etc/ssl/nginx/server.pem

EXPOSE 80 443

VOLUME [ "/var/www/files", "/var/www/html/public" ]

CMD ["ojs-start"]

