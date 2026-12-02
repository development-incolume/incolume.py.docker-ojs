#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

psql_admin=(docker compose exec -T db psql -X -U postgres -d postgres -v ON_ERROR_STOP=1)
reference=$("${psql_admin[@]}" -At -c "SELECT 1 FROM pg_database WHERE datname = 'dbojssajhom'")
existing=$("${psql_admin[@]}" -At -c "SELECT 1 FROM pg_database WHERE datname = 'ojs_homologacao'")
if [[ "$reference" != 1 ]]; then
  echo 'Restaure primeiro o banco de referência dbojssajhom.' >&2
  exit 1
fi
if [[ "$existing" == 1 ]]; then
  echo 'O banco ojs_homologacao já existe. Nenhum banco foi alterado.' >&2
  exit 1
fi

# CREATE DATABASE ... TEMPLATE exige que não haja conexões abertas na referência.
"${psql_admin[@]}" -c 'CREATE DATABASE ojs_homologacao TEMPLATE dbojssajhom OWNER postgres;'
# A referência continua acessível ao administrador; a aplicação usa apenas a cópia.
"${psql_admin[@]}" -c 'REVOKE CONNECT ON DATABASE dbojssajhom FROM PUBLIC;'
echo 'Cópia ojs_homologacao criada. Use-a para alterações e testes.'
