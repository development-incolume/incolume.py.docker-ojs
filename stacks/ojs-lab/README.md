# ojs-lab — laboratório e artefatos da Revista da Presidência (RJP)

Este diretório concentra o laboratório PostgreSQL, os backups, a aplicação de homologação e os scripts de auditoria/preparação do upgrade do OJS da Revista da Presidência.

Os artefatos foram movidos de `docs/analysis_artifacts/revista-saj/` preservando a estrutura relativa original, de modo que os scripts continuem funcionando sem alterações.

## Estrutura

| Caminho | Conteúdo |
|---------|----------|
| `ojs-lab/` | Laboratório Docker (PostgreSQL 16, locale `pt_BR.utf8`) com `compose.yaml`, `Dockerfile`, `iniciar.sh`, `restaurar.sh`, `clonar.sh`, `diagnostico.sql`, `initdb/`, `logs/` e `relatorios/`. |
| `ojs-solucao.md` | Diagnóstico e procedimento de homologação/upgrade/rollback. |
| `ojs-solucao.sh` | Auditoria automatizada do banco e aplicação das constraints (híbrido bash + Python 3). |
| `ojs-solucao.env.example` | Exemplo de variáveis de conexão. |
| `ojs-notas-sem-discussao-email.txt` | Texto para a editoria sobre notas/discussões órfãs e anexos em risco. |
| `ojs-notas-sem-discussao.xlsx` | Planilha de apoio ao levantamento. |
| `assets/bkp/dbojssajhom-bkp.sql.zip` | Backup original (ZIP com `dbojssajhom-bkp.sql.gz` + `ojs-3.3.0-15_hom.tar`). |
| `data/dbojssajhom-bkp.sql` | Dump SQL descompactado (restauração mais rápida). |
| `app/ojs-3.3.0-15_hom.tar` | Aplicação OJS 3.3 de homologação. |
| `src/ojs_lab/` | Pacote Python do workspace `uv` (membro do projeto raiz). |

## Operação

A partir de `versions/ojs-lab/ojs-lab`:

```bash
./iniciar.sh      # cria .env (se ausente) e sobe o container
./restaurar.sh    # restaura assets/bkp/dbojssajhom-bkp.sql.zip em dbojssajhom
./clonar.sh       # cria ojs_homologacao a partir de dbojssajhom
```

Auditoria (a partir de `versions/ojs-lab`):

```bash
bash ojs-solucao.sh ojs-lab/.env
```

Diagnóstico somente leitura:

```bash
cd ojs-lab
docker compose exec -T db psql -X -U postgres -d ojs_homologacao \
  -f /dev/stdin < diagnostico.sql
```

## Observações

- O container e o volume nomeado (`revista-ojs-lab_ojs_pgdata`) são preservados entre paradas. Use `docker compose down -v` apenas para descartar os dados.
- `.env`, backups e relatórios contêm dados restritos; não os publique.
- O script de auditoria não executa o upgrade do OJS, não mescla contas e não remove notas/arquivos.
