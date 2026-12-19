# syntax=docker/dockerfile:1
#
# OJS — Open Journal Systems (imagem base unificada)
# Suporta nginx + PHP-FPM, com versões carregadas por ARG/build.args.
#
# Construir (exemplo):
#   docker build -t incolume/ojs:3_2_1-4 \
#     --build-arg OJS_VERSION=3_2_1-4 \
#     --build-arg PHP_VERSION=7.3 \
#     --build-arg WEB_SERVER=apache \
#     .
#
###############################################################################
# Estágio 1 — assets (Node isolado, não copiado para o final)
###############################################################################
FROM node:20-alpine AS assets

ARG OJS_VERSION=3_2_1-4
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

RUN set -xe \
    && npm install --legacy-peer-deps --no-audit --no-fund \
    && npm run build \
    && rm -rf node_modules \
    && find . -name ".git" -type d -prune -exec rm -rf '{}' +

###############################################################################
# Estágio 2 — runtime (nginx + PHP-FPM, versões via ARG)
###############################################################################
ARG PHP_VERSION=8.2
FROM php:${PHP_VERSION}-fpm-alpine

LABEL maintainer="Ricardo Brito do Nascimento <ricardo.brito@presidencia.gov.br>"

WORKDIR /var/www/html

ARG HTTP_PROXY=""
ARG HTTPS_PROXY=""
ARG OJS_VERSION=3_2_1-4
ARG WEB_SERVER=nginx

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
    OJS_CONF="/var/www/html/config.inc.php"

ENV PHP_INI_DIR=/usr/local/etc/php

# Bibliotecas de runtime
RUN apk add --no-cache \
        ${WEB_SERVER} \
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

# Extensões PHP exigidas pelo OJS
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

# Código e assets compilados no estágio 1
COPY --from=assets /src /var/www/html

# Dependências PHP (Composer)
COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer

COPY exclude.list /tmp/exclude.list

RUN set -xe \
    && apk add --no-cache --virtual .composer-deps git unzip \
    && composer --working-dir=lib/pkp install --no-dev --no-interaction --prefer-dist --no-progress --classmap-authoritative \
    && composer --working-dir=plugins/paymethod/paypal install --no-dev --no-interaction --prefer-dist --no-progress --classmap-authoritative \
    && composer --working-dir=plugins/generic/citationStyleLanguage install --no-dev --no-interaction --prefer-dist --no-progress --classmap-authoritative \
    && cp config.TEMPLATE.inc.php config.inc.php \
    && mkdir -p /var/www/files /var/www/html/cache /var/www/html/public /run/${WEB_SERVER} /var/log/${WEB_SERVER} \
    && ln -sf /dev/stdout /var/log/${WEB_SERVER}/access.log \
    && ln -sf /dev/stderr /var/log/${WEB_SERVER}/error.log \
    && rm -f /etc/nginx/http.d/default.conf 2>/dev/null || true \
    && echo "0 * * * *   /usr/local/bin/ojs-run-scheduled" | crontab - \
    && rm -rf $(tr -d '\r' < /tmp/exclude.list) \
    && apk del --no-cache .composer-deps \
    && rm -f /usr/local/bin/composer \
    && rm -rf /tmp/* /root/.cache/* /root/.composer /root/.npm /var/cache/apk/* \
    && find . -name ".git" -type d -prune -exec rm -Rf '{}' + \
    && find . -name ".travis.yml" -exec rm -Rf '{}' + \
    && find . -name "test" -type d -prune -exec rm -Rf '{}' + \
    && find . \( -name .gitignore -o -name .gitmodules -o -name .keepme \) -exec rm -Rf '{}' +

# Tema Immersion (compatível com OJS 3.3.0.x)
ARG IMMERSION_VERSION="v1_1_1-1"
RUN set -xe \
    && curl -fL "https://github.com/pkp/immersion/releases/download/${IMMERSION_VERSION}/immersion-${IMMERSION_VERSION}.tar.gz" -o /tmp/immersion.tar.gz \
    && tar -xzf /tmp/immersion.tar.gz -C /var/www/html/plugins/themes \
    && rm -f /tmp/immersion.tar.gz

COPY root/ /

RUN chmod +x /usr/local/bin/ojs-* \
    && chown -R www-data:www-data /var/www/files /var/www/html/cache /var/www/html/public \
    && chown www-data:www-data /var/www/html/config.inc.php \
    && mkdir -p /etc/ssl/${WEB_SERVER} \
    && openssl req -x509 -nodes -days 1 -newkey rsa:2048 \
        -keyout /etc/ssl/${WEB_SERVER}/server.key \
        -out /etc/ssl/${WEB_SERVER}/server.pem \
        -subj "/CN=localhost" 2>/dev/null \
    && ${WEB_SERVER} -t 2>/dev/null || true \
    && php-fpm -t \
    && rm -f /etc/ssl/${WEB_SERVER}/server.key /etc/ssl/${WEB_SERVER}/server.pem

EXPOSE 80 443

VOLUME [ "/var/www/files", "/var/www/html/public" ]

CMD ["ojs-start"]
