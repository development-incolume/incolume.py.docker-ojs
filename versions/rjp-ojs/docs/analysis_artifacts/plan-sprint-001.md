# Plano Sprint 001 — rjp-ojs (OJS 3.3.0-15)

| Campo | Valor |
|---|---|
| **Data** | 2026-12-08 |
| **Versão** | 0.2.0 |
| **Status** | Em planejamento (issues mapeadas) |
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
- **Issue tracker**: https://github.com/development-incolume/incolume.py.docker-ojs/issues (1 issue por demanda).

## 3. Mapeamento das issues abertas (GitHub)

Verificação em 2026-12-08 (issues abertas #2–#9).

| Issue | Título | Relação com Sprint 001 | Decisão | Paralelismo |
|---:|---|---|---|---|
| #9 | Planejar Sprint 001 rjp-ojs | Plano desta sprint | **Incluída** (em andamento) | — |
| #7 | Container ojs não permanece ativo (exit 127 / ojs-start CRLF) | Bloqueia subida/acesso web (T-002/T-004) | **Incluída, prioridade alta** | Pode executar em paralelo com #6 e #8 |
| #6 | Versão do projeto não é respeitada na execução (compose/env) | Consistência de tag/`OJS_VERSION` (T-001/T-002) | **Incluída** | Pode executar em paralelo com #7 e #8 |
| #8 | Falha reportada no build via docker compose (reproduzir/diagnosticar) | Build reproduzível (T-001/T-002) | **Incluída** | Pode executar em paralelo com #6 e #7; fechamento depende da reprodução |
| #5 | Reduzir tamanho da imagem Docker | Otimização de tamanho (T-005) | **Incluída** | Preparação em paralelo; build/medição final após #7/#6/#8 |
| #3 | Remover configuração MySQL e ajustar metadata do subprojeto | Limpeza residual/metadata; compose já está só PostgreSQL | **Parcial (backlog da sprint, se houver janela)** | Pode executar em paralelo com #6/#7/#8 (não bloqueia restore/web) |
| #2 | Confeccionar receita para imagem OJS + postgres | Escopo guarda-chuva coberto por #5–#8 e T-001..T-004 | **Não separar; usar como épico** | — |
| #4 | Reorganizar estrutura do projeto | Genérico, sem AC; não bloqueia objetivo | **Fora da Sprint 001** | — |

## 4. Sequência e execução paralela

### Trilha crítica

1. **#7** corrigir CRLF/entrada do container (desbloqueia execução).
2. **#6/#8** garantir build/tag reproduzível.
3. **T-003** restaurar backup PostgreSQL.
4. **T-004** validar acesso web.
5. **#5/T-005** medir e otimizar tamanho com evidência.
6. **#9/T-006** consolidar evidências e fechar issues.

### Paralelismo recomendado

- **Paralelo A (infra/build):** #7 (scripts CRLF/entrypoint) || #6 (tag/versão compose/env) || #8 (reprodução/diagnóstico build).
- **Paralelo B (limpeza não bloqueante):** #3 (resíduos MySQL/metadata) pode rodar em paralelo com A, desde que não conflite com arquivos tocados por #6/#7.
- **Sequencial obrigatório:** T-003 (restore) começa após stack estável; T-004 (validação web) começa após restore/configuração de base_url.
- **Paralelo C (otimização):** #5 pode ser preparada em paralelo (Dockerfile/.dockerignore/exclude.list), mas a medição “antes/depois” final e validação de runtime devem ocorrer após T-004.

```text
#7 CRLF/entrypoint  ----\
#6 versão/tag        -----+--> stack estável --> T-003 restore --> T-004 validação web --> #5 medição final/fechamento
#8 diagnóstico build ----/
#3 limpeza residual  ----------- (paralelo, não bloqueante)
```

## 5. Tarefas detalhadas (prontas para abertura como issues)

### T-001 — Build/ajuste da imagem PHP/OJS 3.3.0-15 (relaciona #6, #8)

**Título sugerido:** `[rjp-ojs][sprint-001] Build e ajuste da imagem PHP/OJS 3.3.0-15 (alpine)`

**Contexto**
- Dockerfile atual: multi-stage (`node:20-alpine` para assets, `php:8.2-fpm-alpine` para runtime).
- Inconsistência observada: `ARG OJS_VERSION=3_3_0-15` no stage assets e `ARG OJS_VERSION=3_3_0-23` no stage runtime.
- OJS 3.3.0-15 requer PHP compatível (faixa 7.3–8.2; PHP 8.2.36 recomendado pelo artefato de compatibilidade).

**Escopo**
- Ajustar `versions/rjp-ojs/Dockerfile` para build consistente com OJS 3.3.0-15.
- Confirmar tags base Alpine/PHP usadas e documentar no plano/README técnico.
- Garantir extensões PHP necessárias ao OJS 3.3.0-15 (incluindo `pgsql`/`pdo_pgsql`).
- Alinhar tag/versão usada no compose/env (`IMAGE_TAG`/`OJS_VERSION`) com a estratégia definida.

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

### T-002 — Subir stack Docker com `.env` e healthchecks (relaciona #7, #8)

**Título sugerido:** `[rjp-ojs][sprint-001] Subir stack Docker (pgsql+ojs+pgadmin) com healthchecks`

**Contexto**
- Compose atual: serviços `pgsql` (`postgres:16-alpine`), `ojs`, `pgadmin`.
- Portas padrão: HTTP 8081, HTTPS 1443, PGSQL 15432, PGAdmin 5050.
- Issue #7 indica loop de restart por CRLF em scripts `root/`.

**Escopo**
- Preparar `.env` a partir de `dotenv`.
- Subir stack e confirmar healthcheck do PostgreSQL e disponibilidade do OJS/pgAdmin.
- Garantir que scripts de entrada tenham LF no build/checkout.

**Passos sugeridos**
1. `cp versions/rjp-ojs/dotenv versions/rjp-ojs/.env` (ajustar valores locais).
2. `docker compose -f versions/rjp-ojs/docker-compose.yml up -d`.
3. Verificar: `docker compose ps`, `docker compose logs --tail=100 ojs pgsql`.

**Critérios de aceite**
- [ ] `pgsql` saudável (`pg_isready`/healthcheck).
- [ ] `ojs` e `pgadmin` em execução (sem restart loop).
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

### T-005 — Otimizar tamanho da imagem (relaciona #5)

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

### T-006 — Consolidar documentação/runbook/evidências (relaciona #9)

**Título sugerido:** `[rjp-ojs][sprint-001] Consolidar runbook e evidências da Sprint 001`

**Escopo**
- Atualizar este plano com status real, evidências e desvios.
- Registrar comandos de operação (up/down/logs/restore/backup).

**Critérios de aceite**
- [ ] Plano atualizado com status por tarefa.
- [ ] Runbook mínimo reproduzível.
- [ ] Pendências/bloqueios explícitos.

## 6. Runbook mínimo (rascunho)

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

## 7. Definição de pronto (Sprint 001)

- [ ] Imagem OJS 3.3.0-15 construída.
- [ ] Stack Docker ativa.
- [ ] Backup PostgreSQL restaurado.
- [ ] Acesso web validado.
- [ ] Tamanho da imagem medido e otimizado.
- [ ] Evidências registradas neste plano.
- [ ] Issues #5, #6, #7, #8 tratadas (ou justificativa registrada); #3 avaliada; #2/#4 com decisão registrada.

## 8. Fora de escopo

- Upgrade para OJS 3.4/3.5/3.6.
- Migração de MySQL para PostgreSQL (dump já informado como PostgreSQL).
- Hardening completo de produção (WAF, TLS público, monitoração avançada) além do mínimo local.
- Reorganização estrutural ampla do repositório (#4).
