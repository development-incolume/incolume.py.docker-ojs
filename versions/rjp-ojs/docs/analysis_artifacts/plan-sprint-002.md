# Plano Sprint 002 — rjp-ojs (Migração OJS 3.3.0-15 → 3.3.0-16)

| Campo | Valor |
|---|---|
| **Data** | 2026-12-08 |
| **Versão** | 0.1.3 |
| **Status** | Proposto |
| **Subprojeto** | `versions/rjp-ojs` |
| **Issue de rastreio (plano)** | https://github.com/development-incolume/incolume.py.docker-ojs/issues/11 |
| **Sprint anterior** | Sprint 001 (`plan-sprint-001.md`, issue #9) |
| **Artefato base** | `versions/rjp-ojs/docs/analysis_artifacts/compatibilidade-ojs-3.3.0-16-php.md` |
| **Destino** | Migração completa para OJS 3.3.0-16 com conteúdo migrado e imagem otimizada |
| **Autor** | Ricardo **Brito** do Nascimento (britodfbr) <brito@incolume.com.br> |
| **Coautor** | Nefário OpenCode <dev@incolume.com.br> |

## 1. Objetivo

Migrar o `rjp-ojs` de OJS 3.3.0-15 para OJS 3.3.0-16, com imagem Docker compatível, upgrade dos dados existentes e validação de acesso web. Sucesso: container funcionando com OJS 3.3.0-16 e conteúdo totalmente migrado.

## 2. Premissas e restrições

- **Versão alvo OJS**: 3.3.0-16 (tag `3_3_0-16`), conforme `compatibilidade-ojs-3.3.0-16-php.md`.
- **PHP**: 8.2.36 / `php:8.2-fpm-alpine` (indicado no relatório; não usar 7.3–8.1; não usar 8.3+ na linha 3.3).
- **SGBD**: PostgreSQL 16-alpine (compose atual).
- **Fonte de conteúdo**: volumes existentes em `versions/rjp-ojs/volumes/` (`pgdata`, `private`, `public`, `config`).
- **Sem upgrade fora da linha alvo**: não migrar para 3.4/3.5 nesta sprint.
- **Backup obrigatório antes do upgrade** (DB + arquivos + config).
- **Sem commit de segredos**: `.env` não versionado com credenciais reais.
- **Issue tracker**: https://github.com/development-incolume/incolume.py.docker-ojs/issues (1 issue por demanda).


## 2.1 Escopo de stack (sprint)

| Componente | Versão/valor | Observação |
|---|---|---|
| OJS (alvo) | 3.3.0-16 (tag `3_3_0-16`) | Origem: a confirmar |
| PHP (runtime) | 8.2.36 (`php:8.2-fpm-alpine`) | PHP 8.2.36 (pragmático para linha 3.3; EOL PHP 8.2 a confirmar na matriz oficial). |
| Alpine (base) | Alpine (base da imagem `php` oficial `-alpine`; versão exata a confirmar no build) | Confirmar tag/digest no build |
| Web server | nginx (Alpine) + php-fpm | Conforme stack do subprojeto |
| PostgreSQL | 16-alpine (`postgres:16-alpine`) | Driver: PostgreSQL (driver `pgsql`/`pdo_pgsql`) |
| Framework PHP | pkp-lib (framework OJS/PKP) + Laravel (versão conforme `lib/pkp/composer.lock` da tag alvo) + Smarty/templates (conforme linha) | Confirmar versões no `composer.lock` da tag OJS alvo |
| Plugins | Plugins padrão do OJS (tag alvo) + plugins locais `rjp-ojs` (validar compatibilidade na migração) | Sem upgrade fora da linha alvo |
| Node/build assets | Conforme toolchain da tag OJS alvo | Ver `package.json`/lock da tag |

## 3. Critério de sucesso (Sprint 002)

- [ ] Container `ojs` ativo e saudável com stack Docker.
- [ ] OJS instalado/migrado na versão **3.3.0-16**.
- [ ] Acesso web funcional (HTTP/HTTPS, login/tela inicial).
- [ ] Conteúdo existente totalmente migrado e acessível (DB + arquivos privados/públicos).
- [ ] Imagem Docker otimizada com medição antes/depois.

## 4. Sequência e execução paralela

### Trilha crítica

1. T-001 Backup/rollback.
2. T-002 Build imagem OJS 3.3.0-16 + PHP 8.2.36.
3. T-003 Migração/upgrade sobre dados existentes.
4. T-004 Validação runtime/web + versão.
5. T-005 Validação de conteúdo migrado.
6. T-006 Otimização de imagem (medição final).
7. T-007 Consolidação de evidências.

### Paralelismo recomendado

- **Paralelo A:** T-001 (backup/rollback) || preparação de ajustes de build T-002 (Dockerfile/compose/env) — merge apenas após backup confirmado.
- **Paralelo B:** T-006 (preparação de otimizações Dockerfile/.dockerignore) pode iniciar após T-002, mas medição final só após T-004/T-005.
- **Sequencial obrigatório:** T-003 depende de T-001 + T-002; T-004 depende de T-003; T-005 depende de T-004.

```text
T-001 backup/rollback ----\
                           +--> T-003 upgrade --> T-004 validação web/versão --> T-005 validação conteúdo --> T-006 medição final
T-002 build 3.3.0-16 ------/                                                              ^
                                                                                          |
T-006 preparação otimização ---------------------------------------------------------------/
```

## 5. Tarefas detalhadas (prontas para abertura como issues)

### T-001 - Backup e plano de rollback

**Título sugerido:** [rjp-ojs][sprint-002] Backup e rollback antes da migração para OJS 3.3.0-16

**Escopo**
- **Realizar backup antes de iniciar** qualquer alteração/upgrade.
- Backup do PostgreSQL (pg_dump) salvo em `assets/bkp/` (raiz do
  repositório), nomenclatura: 
jp-ojs-db-ojs-<ojs-version>.sql
  (ex.: `assets/bkp/rjp-ojs-db-ojs-3.3.0-16.sql`).
- Cópia/backup de 
olumes/private, 
olumes/public, 
olumes/config/config.inc.php.
- Registrar procedimento de rollback.

**Critérios de aceite**
- [ ] Dump PostgreSQL gerado em `assets/bkp/rjp-ojs-db-ojs-<ojs-version>.sql` e validado.
- [ ] Backup de arquivos/config concluído.
- [ ] Passos de rollback documentados.

**Evidências**
- Caminho do backup (`assets/bkp/...`), tamanho/hash (quando aplicável), data/hora.

---

### T-002 — Build da imagem OJS 3.3.0-16 (PHP 8.2.36)

**Título sugerido:** `[rjp-ojs][sprint-002] Build imagem OJS 3.3.0-16 com PHP 8.2.36-alpine`

**Contexto**
- Relatório indica manter PHP 8.2.36 (`php:8.2-fpm-alpine`).
- Dockerfile atual tem defaults de `OJS_VERSION` inconsistentes entre estágios/args.

**Escopo**
- Atualizar `Dockerfile`, `docker-compose.yml`, `dotenv/.env` para OJS 3.3.0-16.
- Uniformizar `OJS_VERSION=3_3_0-16` (assets/runtime/compose/env).
- Build da imagem.

**Critérios de aceite**
- [ ] Build concluído sem erro.
- [ ] Imagem contém OJS 3.3.0-16.
- [ ] `OJS_VERSION` consistente.
- [ ] PHP 8.2.36/alpine confirmado.

**Evidências**
- Log de build, `docker image ls`, `php -v` no container.

---

### T-003 — Executar migração/upgrade OJS

**Título sugerido:** `[rjp-ojs][sprint-002] Executar upgrade OJS 3.3.0-15 -> 3.3.0-16 nos volumes existentes`

**Escopo**
- Subir stack com imagem nova apontando para volumes existentes.
- Executar `ojs-upgrade` (wrapper de `php tools/upgrade.php upgrade`).
- Monitorar logs.

**Passos sugeridos**
1. `docker compose -f versions/rjp-ojs/docker-compose.yml up -d`.
2. `docker compose -f versions/rjp-ojs/docker-compose.yml exec ojs ojs-upgrade`.
3. Verificar logs: `docker compose -f versions/rjp-ojs/docker-compose.yml logs --tail=200 ojs`.

**Critérios de aceite**
- [ ] Upgrade conclui sem erro fatal.
- [ ] Schema/dados migrados para 3.3.0-16.
- [ ] Sem loop de restart no container.

**Evidências**
- Saída do `ojs-upgrade`, logs, status dos containers.

---

### T-004 — Validar runtime, web e versão

**Título sugerido:** `[rjp-ojs][sprint-002] Validar container e acesso web no OJS 3.3.0-16`

**Escopo**
- Validar `docker compose ps`, healthcheck pgsql, resposta HTTP/HTTPS.
- Confirmar versão OJS 3.3.0-16.

**Critérios de aceite**
- [ ] Container `ojs` ativo.
- [ ] `http://localhost:8081` e `https://localhost:1443` respondem.
- [ ] Login/tela inicial funcional.
- [ ] Versão reportada: 3.3.0-16.

**Evidências**
- `docker compose ps`, `curl -I`, captura/log de versão.

---

### T-005 — Validar conteúdo totalmente migrado

**Título sugerido:** `[rjp-ojs][sprint-002] Validar integridade do conteúdo migrado`

**Escopo**
- Validar acesso aos dados existentes após upgrade (DB + arquivos).
- Conferir revistas, usuários, submissões/arquivos públicos/privados (amostragem representativa).

**Critérios de aceite**
- [ ] Dados principais acessíveis na interface.
- [ ] Arquivos públicos/privados acessíveis.
- [ ] Sem erros críticos de dados ausentes.

**Evidências**
- Checklist de amostragem (entidades verificadas) e resultado.

---

### T-006 — Otimizar imagem Docker

**Título sugerido:** `[rjp-ojs][sprint-002] Otimizar tamanho da imagem OJS 3.3.0-16`

**Escopo**
- Medir baseline antes/depois.
- Aplicar otimizações seguras (camadas, cache, `.dockerignore`, limpeza).

**Critérios de aceite**
- [ ] Tamanho antes/depois documentado.
- [ ] Runtime e upgrade não quebrados.
- [ ] Otimizações registradas.

**Evidências**
- `docker image ls`, `docker history`, tabela comparativa.

---

### T-007 — Consolidar runbook e evidências

**Título sugerido:** `[rjp-ojs][sprint-002] Consolidar runbook e evidências da migração 3.3.0-16`

**Escopo**
- Atualizar este plano com status real, comandos executados e evidências.
- Registrar pendências/bloqueios.

**Critérios de aceite**
- [ ] Plano atualizado com status por tarefa.
- [ ] Runbook reproduzível.
- [ ] Evidências anexadas/referenciadas.

## 6. Runbook mínimo (rascunho)

```powershell
 # executar na raiz do repositório (ojs/)
# 0) Backup (obrigatório)
docker compose -f versions/rjp-ojs/docker-compose.yml exec -T pgsql pg_dump -U ojs ojs > assets/bkp/rjp-ojs-db-ojs-3.3.0-16.sql

# 1) Build
docker compose -f versions/rjp-ojs/docker-compose.yml build ojs

# 2) Subir
docker compose -f versions/rjp-ojs/docker-compose.yml up -d

# 3) Upgrade
docker compose -f versions/rjp-ojs/docker-compose.yml exec ojs ojs-upgrade

# 4) Validar
docker compose -f versions/rjp-ojs/docker-compose.yml ps
docker compose -f versions/rjp-ojs/docker-compose.yml exec ojs php -v
curl -I http://localhost:8081
```

> Observação: validar nomes reais de serviços/volumes e caminho de backup antes de executar. Não sobrescrever backups existentes.

## 7. Riscos

- **Iniciar sem backup (risco de perda de dados).** Mitigação obrigatória:
  realizar backup antes de iniciar e salvar em `assets/bkp/` (raiz do
  repositório) com nomenclatura `rjp-ojs-db-ojs-<ojs-version>.sql`
  (ex.: `assets/bkp/rjp-ojs-db-ojs-3.3.0-16.sql`), além de cópia de
  `volumes/private`, `volumes/public` e `volumes/config/config.inc.php`.
- Upgrade sobre volumes existentes sem backup válido (risco de perda de dados).
- Incompatibilidade de plugins/tema/locales no conjunto real.
- `base_url`/`SERVERNAME` divergente causando erro de host.
- CRLF em scripts de entrypoint (issue conhecida #7) quebrando startup.

## 8. Fora de escopo

- Migração para OJS 3.4/3.5.
- Troca de PostgreSQL por outro SGBD.
- Hardening completo de produção.
