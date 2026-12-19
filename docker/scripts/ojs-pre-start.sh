#!/bin/sh
# ojs-pre-start — script comum de pré-inicialização do OJS
# Aplica variáveis de configuração e gera certificado autoassinado baseado em ServerName.
set -e

echo ">>> ojs-pre-start: aplicando configurações comuns..."

# Geração de certificado autoassinado (temporário para validar o servidor web)
if [ ! -f /etc/ssl/nginx/server.pem ]; then
    mkdir -p /etc/ssl/nginx
    openssl req -x509 -nodes -days 1 -newkey rsa:2048 \
        -keyout /etc/ssl/nginx/server.key \
        -out /etc/ssl/nginx/server.pem \
        -subj "/CN=${SERVERNAME:-localhost}" 2>/dev/null || true
fi

echo ">>> ojs-pre-start: concluído."
exec "$@"
