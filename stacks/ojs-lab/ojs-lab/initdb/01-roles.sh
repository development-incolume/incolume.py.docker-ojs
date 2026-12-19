#!/usr/bin/env bash
set -euo pipefail

# As roles precisam existir para restaurar os proprietários e privilégios do dump.
psql -X -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname postgres \
  --set="ojs_password=$OJS_DB_PASSWORD" <<'SQL'
CREATE ROLE usojssajhom LOGIN PASSWORD :'ojs_password';
CREATE ROLE marco NOLOGIN;
SQL
