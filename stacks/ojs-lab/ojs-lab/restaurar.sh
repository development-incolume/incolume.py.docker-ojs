#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

backup=${1:-../../../assets/bkp/dbojssajhom-bkp.sql.zip}
if [[ ! -r "$backup" ]]; then
  echo "Backup não encontrado ou sem permissão de leitura: $backup" >&2
  exit 1
fi

docker compose exec -T db pg_isready -U postgres -d postgres >/dev/null
existing=$(docker compose exec -T db psql -X -U postgres -d postgres -At \
  -v ON_ERROR_STOP=1 -c "SELECT 1 FROM pg_database WHERE datname = 'dbojssajhom'")
if [[ "$existing" == 1 ]]; then
  echo 'O banco dbojssajhom já existe. Nenhuma restauração foi feita.' >&2
  exit 1
fi

umask 077
mkdir -p logs
chmod 700 logs
log="logs/restauracao-$(date +%Y%m%d-%H%M%S).log"
echo 'Restaurando o dump em dbojssajhom; o ZIP original não será alterado.'
if ! unzip -p "$backup" dbojssajhom-bkp.sql.gz \
  | gzip -dc \
  | docker compose exec -T db psql -X -q -U postgres -d postgres \
      -v ON_ERROR_STOP=1 -o /dev/null 2>"$log"; then
  echo "A restauração falhou. Consulte $log; o banco pode estar parcial." >&2
  exit 1
fi
echo "Restauração concluída. Log: $log"
