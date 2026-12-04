#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

if [[ ! -e .env ]]; then
  umask 077
  python3 - <<'PY'
import os
import secrets

fd = os.open('.env', os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
with os.fdopen(fd, 'w') as f:
    f.write(f'POSTGRES_PASSWORD={secrets.token_hex(32)}\n')
    f.write(f'OJS_DB_PASSWORD={secrets.token_hex(32)}\n')
    f.write('OJS_DB_PORT=55432\n')
PY
  echo 'Credenciais locais geradas em .env.'
fi

# Mantém o estado do Buildx dentro do laboratório.
export BUILDX_CONFIG="${BUILDX_CONFIG:-$PWD/.buildx}"
docker compose up -d --build --wait
