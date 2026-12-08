# Plano Sprint 001 — rjp-ojs (OJS 3.3.0-15)

| Campo | Valor |
|---|---|
| **Data** | 2026-12-08 |
| **Versão** | 0.1.0 |
| **Status** | Proposto |
| **Subprojeto** | `versions/rjp-ojs` |
| **Issue de rastreio (plano)** | https://github.com/development-incolume/incolume.py.docker-ojs/issues/9 |
| **Destino** | Operação/backup/deploy sem upgrade de versão OJS; otimização de tamanho da imagem |

## 1. Objetivo

Subir o OJS 3.3.0-15 em Docker (PHP compatível), restaurar o backup PostgreSQL disponível em `assets/bkp/dbojssajhom-bkp.sql.zip` e validar o acesso web da aplicação. Todas as demandas desta sprint ficam no Sprint 001, com 1 issue por demanda.

## 2. Premissas e restrições

- **Sem upgrade de versão OJS**: manter OJS 3.3.0-15 (`OJS_VERSION=3_3_0-15`).
- **SGBD**: PostgreSQL (dump informado como PostgreSQL).
- **Backup**: `assets/bkp/dbojssajhom-bkp.sql.zip` (caminho na raiz do workspace `ojs/`).
- **Base Alpine solicitada**: “Alpine 3.25.0” para web e DB. Premissa a validar nas tags finais: Dockerfile atual usa `php:8.2-fpm-alpine`; compose atual usa `postgres:16-alpine`. A tarefa 1 deve registrar a tag exata escolhida e justificar.
- **Artefatos base**:
  - `versions/rjp-ojs/docs/analysis_artifacts/compatibilidade-ojs-3.3.0-15-php.md`
  - `versions/rjp-ojs/docs/analysis_artifacts/dependencias-ojs-3.3.0-15.md`
- **Ambiente existente**: `versions/rjp-ojs/Dockerfile`, `versions/rjp-ojs/docker-compose.yml`, `versions/rjp-ojs/dotenv` (modelo de `.env`).
- **Sem commit de segredos**: `.env` não deve ser versionado com credenciais reais.
- **Issue tracker**: https://github.com/development-incolume/incolume.py.docker-ojs/issues (abrir 1 issue por tarefa abaixo).

## 3. Sequência de execução (Sprint 001)

| Ordem | Tarefa | Issue proposta | Dependência |
|---:|---|---|---|
| 1 | Build/ajuste da imagem PHP/OJS 3.3.0-15 | T-001 | — |
| 2 | Subir stack Docker com `.env` e healthchecks | T-002 | T-001 |
| 3 | Restaurar backup PostgreSQL | T-003 | T-002 |
| 4 | Validar acesso web | T-004 | T-003 |
| 5 | Otimizar tamanho da imagem | T-005 | T-001, evidência de T-004 |
| 6 | Consolidar documentação/runbook/evidências | T-006 | T-001..T-005 |

## 4. Tarefas detalhadas (prontas para abertura como issues)

### T-001 — Build/ajuste da imagem PHP/OJS 3.3.0-15

**Título sugerido:** `[rjp-ojs][sprint-001] Build e ajuste da imagem PHP/OJS 3.3.0-15 (alpine)`

**Contexto**
- Dockerfile atual: multi-stage (`node:20-alpine` para assets, `php:8.2-fpm-alpine` para runtime).
- Inconsistência observada: `ARG OJS_VERSION=3_3_0-15` no stage assets e `ARG OJS_VERSION=3_3_0-23` no stage runtime.
- OJS 3.3.0-15 requer PHP compatível (faixa 7.3–8.2; PHP 8.2.36 recomendado pelo artefato de compatibilidade).

**Escopo**
- Ajustar `versions/rjp-ojs/Dockerfile` para build consistente com OJS 3.3.0-15.
- Confirmar tags base Alpine/PHP usadas e documentar no plano/README técnico.
- Garantir extensões PHP necessárias ao OJS 3.3.0-15 (incluindo `pgsql`/`pdo_pgsql`).

**Passos sugeridos**
1. Revisar `Dockerfile`, `.env`/`dotenv`, `docker-compose.yml`.
2. Uniformizar `OJS_VERSION` (default 3_3_0-15) entre args/stages/compose.
3. Executar build: `docker compose -f versions/rjp-ojs/docker-compose.yml build ojs`.
4. Registrar tamanho da imagem e tag.

**Critérios de aceite**
- [ ] Build conclui sem erro.
- [ ] Imagem final contém OJS 3.3.0-15.
- [ ] `OJS_VERSION` consistente (assets/runtime/compose/env).
- [ ] Tag base registrada (PHP/Alpine).

**Evidências esperadas**
- Log de build (trecho final), `docker image ls` da tag, versão OJS no container.

---

### T-002 — Subir stack Docker com `.env` e healthchecks

**Título sugerido:** `[rjp-ojs][sprint-001] Subir stack Docker (pgsql+ojs+pgadmin) com healthchecks`

**Contexto**
- Compose atual: serviços `pgsql` (`postgres:16-alpine`), `ojs`, `pgadmin`.
- Portas padrão: HTTP 8081, HTTPS 1443, PGSQL 15432, PGAdmin 5050.

**Escopo**
- Preparar `.env` a partir de `dotenv`.
- Subir stack e confirmar healthcheck do PostgreSQL e disponibilidade do OJS/pgAdmin.

**Passos sugeridos**
1. `cp versions/rjp-ojs/dotenv versions/rjp-ojs/.env` (ajustar valores locais).
2. `docker compose -f versions/rjp-ojs/docker-compose.yml up -d`.
3. Verificar: `docker compose ps`, `docker compose logs --tail=100 ojs pgsql`.

**Critérios de aceite**
- [ ] `pgsql` saudável (`pg_isready`/healthcheck).
- [ ] `ojs` e `pgadmin` em execução.
- [ ] Portas acessíveis no host.

**Evidências esperadas**
- Saída de `docker compose ps` e logs relevantes.

---

### T-003 — Restaurar backup PostgreSQL

**Título sugerido:** `[rjp-ojs][sprint-001] Restaurar backup PostgreSQL do OJS`

**Contexto**
- Backup: `assets/bkp/dbojssajhom-bkp.sql.zip` (raiz do workspace).
- Dump informado como PostgreSQL.

**Escopo**
- Carregar o dump no banco `ojs` do serviço `pgsql`.
- Validar integridade básica (conexão, tabelas principais, contagem mínima).

**Passos sugeridos**
1. Confirmar formato interno do zip (ex.: `.sql`).
2. Restaurar (exemplo): descompactar e aplicar via `psql` no container `pgsql`.
3. Validar: `\dt`, contagem em tabelas-chave (ex.: `users`, `journals`/equivalentes conforme dump).

**Critérios de aceite**
- [ ] Restore executa sem erro fatal.
- [ ] Banco `ojs` contém dados restaurados.
- [ ] Credenciais/conexão do OJS apontam para o banco restaurado.

**Evidências esperadas**
- Comando usado (sem senha em texto committed), resumo do restore, contagem de tabelas/registros.

**Riscos/observações**
- O dump pode conter configurações de `base_url`/paths antigas; tratar na T-004.
- Não versionar dump nem dados restaurados.

---

### T-004 — Validar acesso web do OJS

**Título sugerido:** `[rjp-ojs][sprint-001] Validar acesso web do OJS após restore`

**Contexto**
- `SERVERNAME`/`OJS_BASE_URL` devem casar com a URL do navegador.
- Config persistida em `volumes/config`.

**Escopo**
- Validar acesso HTTP/HTTPS e carregamento da aplicação.
- Ajustar `base_url`/`SERVERNAME` se necessário para o ambiente local.

**Passos sugeridos**
1. Acessar `http://localhost:8081` e `https://localhost:1443`.
2. Verificar tela inicial/login e logs do `ojs`.
3. Se necessário, ajustar config/variáveis e reiniciar serviço.

**Critérios de aceite**
- [ ] Aplicação responde na URL configurada.
- [ ] Página inicial/login carrega sem erro crítico.
- [ ] Sem erro de host não permitido (`Server host ... not allowed`).

**Evidências esperadas**
- URL testada, status HTTP/captura textual, trecho de log sem erro fatal.

---

### T-005 — Otimizar tamanho da imagem

**Título sugerido:** `[rjp-ojs][sprint-001] Otimizar tamanho da imagem rjp-ojs`

**Contexto**
- Requisito: menor tamanho possível.
- Dockerfile já usa multi-stage e remove build deps; há espaço para medir e reduzir.

**Escopo**
- Medir baseline e aplicar otimizações seguras.
- Não quebrar runtime do OJS 3.3.0-15.

**Passos sugeridos**
1. Medir baseline: `docker image ls`, `docker history`.
2. Avaliar: limpeza de caches, `.dockerignore`, camadas, dependências opcionais, compressão de assets (sem alterar comportamento).
3. Rebuild e comparar tamanho.

**Critérios de aceite**
- [ ] Tamanho antes/depois documentado.
- [ ] Imagem otimizada mantém build e acesso web válidos.
- [ ] Otimizações registradas no Dockerfile/plano.

**Evidências esperadas**
- Tabela antes/depois (bytes/MB) e comandos usados.

---

### T-006 — Consolidar documentação/runbook/evidências

**Título sugerido:** `[rjp-ojs][sprint-001] Consolidar runbook e evidências da Sprint 001`

**Escopo**
- Atualizar este plano com status real, evidências e desvios.
- Registrar comandos de operação (up/down/logs/restore/backup).

**Critérios de aceite**
- [ ] Plano atualizado com status por tarefa.
- [ ] Runbook mínimo reproduzível.
- [ ] Pendências/bloqueios explícitos.

## 5. Runbook mínimo (rascunho)

```powershell
# 1) Preparar env
Copy-Item versions/rjp-ojs/dotenv versions/rjp-ojs/.env

# 2) Build e subida
docker compose -f versions/rjp-ojs/docker-compose.yml build ojs
docker compose -f versions/rjp-ojs/docker-compose.yml up -d

# 3) Verificar
docker compose -f versions/rjp-ojs/docker-compose.yml ps
docker compose -f versions/rjp-ojs/docker-compose.yml logs --tail=100 pgsql ojs

# 4) Restore (ajustar nome do .sql interno do zip)
Expand-Archive -Path assets/bkp/dbojssajhom-bkp.sql.zip -DestinationPath .tmp/bkp -Force
# Exemplo (validar nome do arquivo .sql extraído):
# Get-Content .tmp/bkp/<arquivo>.sql | docker compose -f versions/rjp-ojs/docker-compose.yml exec -T pgsql psql -U ojs -d ojs
```

> Observação: comandos de restore devem ser validados conforme o nome real do `.sql` dentro do zip e a estrutura do dump.

## 6. Definição de pronto (Sprint 001)

- [ ] Imagem OJS 3.3.0-15 construída.
- [ ] Stack Docker ativa.
- [ ] Backup PostgreSQL restaurado.
- [ ] Acesso web validado.
- [ ] Tamanho da imagem medido e otimizado.
- [ ] Evidências registradas neste plano.
- [ ] Issues abertas no GitHub (1 por tarefa T-001..T-006).

## 7. Fora de escopo

- Upgrade para OJS 3.4/3.5/3.6.
- Migração de MySQL para PostgreSQL (dump já informado como PostgreSQL).
- Hardening completo de produção (WAF, TLS público, monitoração avançada) além do mínimo local.
