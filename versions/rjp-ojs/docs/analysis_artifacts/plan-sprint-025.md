# Plano Sprint 025 - rjp-ojs (Migração OJS 3.4.0-12 -> 3.5.0-0)

| Campo | Valor |
|---|---|
| **Data** | 2026-12-11 |
| **Versão** | 0.1.4 |
| **Status** | Proposto |
| **Subprojeto** | `versions/rjp-ojs` |
| **Issue de rastreio** | #46 (https://github.com/development-incolume/incolume.py.docker-ojs/issues/46) |
| **Sprint anterior** | Sprint 024 (migração OJS 3.4.0-11 -> 3.4.0-12; `plan-sprint-024.md` não localizado no diretório na data deste plano — a confirmar) |
| **Artefato base** | `versions/rjp-ojs/docs/analysis_artifacts/compatibilidade-ojs-3.5.0-0-php.md` |
| **Destino** | Migração completa de OJS **3.4.0-12** para OJS **3.5.0-0** (tag `3_5_0-0`), imagem Docker compatível, banco/conteúdo migrados, RJP/OJS operando com sucesso nesta versão intermediária da linha 3.5 |
| **Autor** | Ricardo **Brito** do Nascimento (britodfbr) <brito@incolume.com.br> |
| **Coautor** | Nefário OpenCode <dev@incolume.com.br> |

## 1. Objetivo

Migrar o `rjp-ojs` de OJS **3.4.0-12** para OJS **3.5.0-0** (tag `3_5_0-0`,
release `3.5.0.0`, 2025-06-16), com mudança de linha maior (3.4 -> 3.5): Laravel
11, PHP >= 8.2, dashboard/workflow novo, convites, JATS e novas config
(`app_key`, `[schedule]`, `[cache]`). Sucesso: container com OJS 3.5.0-0,
conteúdo SGBD/arquivos migrado, fluxos críticos do RJP/OJS validados.

Esta sprint é um **degrau intermediário obrigatório** da linha 3.5. O alvo
terminal da linha 3.5 é o patch mais recente (3.5.0-6, conforme artefato de
3.5.0-6). Não tratar 3.5.0-0 como destino final.

## 2. Premissas e restrições

- **Pré-condição:** Sprint 024 (3.4.0-11 -> 3.4.0-12) concluída e validada.
  Migração **versão a versão**, conforme regra PKP
  (<https://docs.pkp.sfu.ca/dev/upgrade-guide/en/>).
- **Versão alvo OJS:** 3.5.0-0 (tag `3_5_0-0`), conforme
  `compatibilidade-ojs-3.5.0-0-php.md`.
- **Fonte de verdade da versão:** `dbscripts/xml/version.xml` e
  `lib/pkp/composer.json` da tag `3_5_0-0`; release notes da linha 3.5.
- **PHP (matriz do artefato):** mínimo 8.2 (`^8.2`, platform 8.2.0);
  8.3 recomendado; 8.4 esperado por constraint, mas **validar em homologação**;
  < 8.2 incompatível.
- **Decisão de PHP nesta sprint:** usar `php:8.3-fpm-alpine` (8.3.x), recomendado pela linha 3.5, que
  atende o mínimo suportado, para isolar a variável da mudança de linha OJS.
  Validação de 8.4 fica fora desta sprint e deve ser registrada
  como demanda própria (a confirmar/registrar).
- **SGBD:** PostgreSQL 16-alpine, driver `postgres` (compose atual).
- **Fonte de conteúdo:** volumes existentes (`pgdata`, `db`, `private`,
  `public`, `config`) — upgrade **in-place com dados**.
- **Sem upgrade fora da linha alvo:** não pular para 3.5.0-1..6 nesta sprint;
  cada patch é sprint própria.
- **Backup obrigatório antes do upgrade** (DB + arquivos + config). Sem backup
  validado, não iniciar T-004.
- **Não usar `OJS_CLI_INSTALL=1`** em instância já instalada.
- **Sem commit de segredos:** `.env`/`config.inc.php` com credenciais reais não
  versionados.
- **Issue tracker:** 1 tarefa = 1 issue, conforme `AGENTS.md`.


## 2.1 Escopo de stack (sprint)

| Componente | Versão/valor | Observação |
|---|---|---|
| OJS (alvo) | 3.5.0-0 (tag `3_5_0-0`) | Origem: 3.4.0-12 |
| PHP (runtime) | 8.3.x (`php:8.3-fpm-alpine`) — alvo recomendado; 8.4 validar conforme artefato | Linha 3.5: mínimo 8.2, recomendado 8.3, 8.4 validar (conforme artefato de compatibilidade). |
| Alpine (base) | Alpine (base da imagem `php` oficial `-alpine`; versão exata a confirmar no build) | Confirmar tag/digest no build |
| Web server | nginx (Alpine) + php-fpm | Conforme stack do subprojeto |
| PostgreSQL | 16-alpine (`postgres:16-alpine`) | Driver: PostgreSQL (driver `pgsql`/`pdo_pgsql`) |
| Framework PHP | pkp-lib (framework OJS/PKP) + Laravel (versão conforme `lib/pkp/composer.lock` da tag alvo) + Smarty/templates (conforme linha) | Confirmar versões no `composer.lock` da tag OJS alvo |
| Plugins | Plugins padrão do OJS (tag alvo) + plugins locais `rjp-ojs` (validar compatibilidade na migração) | Sem upgrade fora da linha alvo |
| Node/build assets | Conforme toolchain da tag OJS alvo | Ver `package.json`/lock da tag |

## 3. Critério de sucesso (Sprint 025)

- [ ] Container `ojs` ativo e saudável com a stack Docker.
- [ ] OJS instalado/migrado na versão **3.5.0-0** (confirmada por `version.xml`).
- [ ] `config.inc.php` revisado para a linha 3.5 (`app_key`, `[schedule]`,
  `[cache]`) sem perda das configurações da instância.
- [ ] Acesso web funcional (HTTP/HTTPS, login/tela inicial).
- [ ] Conteúdo SGBD existente migrado e acessível (DB + arquivos
  privados/públicos + config preservada).
- [ ] Fluxos críticos do RJP/OJS validados (home, login, submissão, revisão,
  publicação, PDF/galley, tarefas agendadas).
- [ ] Imagem Docker construída com OJS/PHP compatíveis e sem regressão de
  runtime/upgrade.

## 4. Estado atual observado (base para a migração)

> Reflete o estado registrado nos artefatos de compatibilidade (data de corte
> 2026-12-08). O repositório pode ter evoluído desde então; reconferir antes de
> executar (o `Dockerfile`/compose no repo já apontam `3_3_0-15` em alguns
> pontos, divergindo do artefato — tratar como drift a resolver em T-002).

| Artefato | Estado observado (artefato) | Ação planejada |
|---|---|---|
| `Dockerfile` | `ARG OJS_VERSION` inconsistente (`3_3_0-15` assets, `3_3_0-23` runtime) | Unificar em `3_5_0-0` (assets + runtime) |
| `docker-compose.yml` / `dotenv` | default `3_3_0-23` | Ajustar para `3_5_0-0`; alinhar `IMAGE_TAG` |
| Runtime | `php:8.3-fpm-alpine` (8.3.x) | PHP 8.3.x (recomendado linha 3.5); 8.4 validar em sprint própria |
| DB/volumes | PostgreSQL 16; `pgdata/db/private/public/config` existentes | Upgrade in-place com dados |
| `pyproject.toml` (rjp-ojs) | versão do subprojeto (a confirmar) | Bump conforme regra (1 tarefa = 1 bump), mantendo unificação com a raiz |
| `README.md` | declarava versão anterior | Atualizar para 3.5.0-0 após validação |

## 5. Motivadores técnicos (3.5.0-0)

- **Mudança de linha maior:** primeira release 3.5 (LTS). Laravel 11, PHP
  >= 8.2, dashboard/workflow novo, convites, ORCID, JATS.
- **Novas config:** `app_key`, `[schedule]`, `[cache]` — exigem revisão do
  `config.inc.php` contra o `config.TEMPLATE.inc.php` da 3.5.
- **Delta resumido:** reestruturação de workflow/dashboard e convites; impacto
  em plugins/tema/locales precisa de validação.
- **Segurança/hardening:** linha nova; o artefato orienta **não usar 3.5.0-0
  como alvo final** — seguir até o patch mais recente (3.5.0-6).
- **Pendência do artefato:** confirmar qual patch 3.4 era o mais recente na data
  de lançamento (2025-06-16); a origem declarada é 3.4.0-12.

## 6. Sequência e execução paralela

### Trilha crítica

1. T-001 Backup/rollback.
2. T-002 Ajustar versão e construir imagem OJS 3.5.0-0 + PHP 8.3.x.
3. T-003 Revisar `config.inc.php` para a linha 3.5.
4. T-004 Executar upgrade (`ojs-upgrade`) sobre dados existentes.
5. T-005 Validar runtime/web/versão.
6. T-006 Validar conteúdo e fluxos críticos do RJP/OJS.
7. T-007 Consolidar evidências e runbook.

### Paralelismo

- **Paralelo A:** T-001 (backup/rollback) || preparação de ajustes de
  build/config da T-002/T-003 (sem aplicar no ambiente vivo). Aplicação só após
  backup confirmado.
- **Sequencial obrigatório:** T-003 depende de T-002; T-004 depende de T-001 +
  T-003; T-005 depende de T-004; T-006 depende de T-005; T-007 ao final.

```text
T-001 backup/rollback ----\
                           +--> T-004 upgrade --> T-005 validação web/versão --> T-006 conteúdo/RJP --> T-007
T-002 build 3.5.0-0 ------/        ^
T-003 config 3.5 ----------------/
```

## 7. Tarefas detalhadas

### T-001 - Backup e plano de rollback

**Título sugerido:** `[rjp-ojs][sprint-025] Backup e rollback antes da migração para OJS 3.5.0-0`

**Escopo**
- Realizar backup **antes** de qualquer alteração/upgrade.
- Suspender escrita/cron durante o upgrade.
- Dump PostgreSQL em `assets/bkp/rjp-ojs-db-ojs-3.5.0-0.sql`.
- Copiar `volumes/db`, `volumes/private`, `volumes/public`,
  `volumes/config/config.inc.php`.
- Registrar procedimento de rollback (restore DB + volumes + tag de imagem).

**Critérios de aceite**
- [ ] Dump gerado em `assets/bkp/rjp-ojs-db-ojs-3.5.0-0.sql` e integridade verificada.
- [ ] Backup de arquivos/config concluído.
- [ ] Passos de rollback documentados e reproduzíveis.

**Evidências**
- Caminho, tamanho/hash e data/hora do backup.

---

### T-002 - Build da imagem OJS 3.5.0-0 (PHP 8.3.x)

**Título sugerido:** `[rjp-ojs][sprint-025] Build imagem OJS 3.5.0-0 com PHP 8.3.x-alpine`

**Escopo**
- Unificar `OJS_VERSION=3_5_0-0` em Dockerfile (assets + runtime), compose e
  dotenv; remover drift de `ARG`.
- Manter base `php:8.3-fpm-alpine` e nginx.
- Build `--no-cache` na primeira validação; confirmar assets (Node 20/webpack).
- Validar que o clone/submodule da tag `3_5_0-0` está íntegro.

**Critérios de aceite**
- [ ] Build concluído sem erro.
- [ ] Imagem contém OJS 3.5.0-0.
- [ ] `OJS_VERSION` consistente em Dockerfile/compose/dotenv.
- [ ] PHP 8.3.x/alpine confirmado no container.
- [ ] `nginx -t` e `php-fpm -t` OK.
- [ ] Build de assets concluído sem erro.

**Evidências**
- Log de build, `docker image ls`, `docker compose exec ojs php -v`,
  `version.xml` no container.

---

### T-003 - Revisar `config.inc.php` para a linha 3.5

**Título sugerido:** `[rjp-ojs][sprint-025] Adequar config.inc.php à linha 3.5 (app_key/[schedule]/[cache])`

**Escopo**
- Comparar `volumes/config/config.inc.php` com o `config.TEMPLATE.inc.php` da
  tag `3_5_0-0`.
- Ajustar `app_key`, seções `[schedule]` e `[cache]`, sessões/cookies e filas,
  preservando `base_url`/`dbsettings`.
- Não versionar segredos reais.

**Critérios de aceite**
- [ ] `app_key` definido (sem segredo em repositório).
- [ ] Seções `[schedule]`/`[cache]` presentes e coerentes.
- [ ] `base_url` e credenciais de DB preservados.
- [ ] Nenhuma credencial commitada.

**Evidências**
- Diff conceitual das chaves alteradas (sem valores sensíveis).

---

### T-004 - Executar migração/upgrade OJS (conteúdo SGBD)

**Título sugerido:** `[rjp-ojs][sprint-025] Executar upgrade OJS 3.4.0-12 -> 3.5.0-0`

**Escopo**
- Subir stack com imagem nova apontando para volumes existentes.
- Garantir `OJS_CLI_INSTALL=0`.
- Executar `ojs-upgrade` (wrapper de `php tools/upgrade.php upgrade`).
- Monitorar logs do upgrade e do container.

**Passos sugeridos (raiz do repositório)**
1. `docker compose -f versions/rjp-ojs/docker-compose.yml up -d --build`
2. `docker compose -f versions/rjp-ojs/docker-compose.yml exec ojs ojs-upgrade`
3. `docker compose -f versions/rjp-ojs/docker-compose.yml logs --tail=200 ojs`

**Critérios de aceite**
- [ ] Upgrade conclui sem erro fatal.
- [ ] Schema/dados migrados para 3.5.0-0.
- [ ] Sem loop de restart no container.
- [ ] `volumes/config` preservado.

**Evidências**
- Saída do `ojs-upgrade`, logs, status dos containers.

---

### T-005 - Validar runtime, web e versão

**Título sugerido:** `[rjp-ojs][sprint-025] Validar container, acesso web e versão 3.5.0-0`

**Escopo**
- Validar `docker compose ps`, healthcheck do `pgsql`, HTTP/HTTPS.
- Confirmar versão 3.5.0-0 por `version.xml`/UI admin.
- Verificar tela "Informações do sistema" (não expor segredos).

**Critérios de aceite**
- [ ] Container `ojs` ativo; `pgsql` healthy.
- [ ] `http://localhost:8081` e `https://localhost:1443` respondem.
- [ ] Login/tela inicial funcional.
- [ ] Versão reportada: 3.5.0-0 (confirmada por `version.xml`/UI).
- [ ] Segredos não expostos na UI administrativa.

**Evidências**
- `docker compose ps`, `curl -I`, evidência de versão.

---

### T-006 - Validar conteúdo migrado e fluxos críticos do RJP/OJS

**Título sugerido:** `[rjp-ojs][sprint-025] Validar conteúdo migrado e operação do RJP/OJS em 3.5.0-0`

**Escopo**
- Validar revistas, usuários, submissões e arquivos (amostragem).
- Validar fluxos críticos: home, login, submissão, revisão, publicação,
  PDF/galley, tarefas agendadas.
- Validar plugins/tema/locales do RJP na linha 3.5 (callback novo de workflow).

**Critérios de aceite**
- [ ] Dados principais acessíveis na interface.
- [ ] Arquivos públicos/privados acessíveis.
- [ ] Sem erros críticos de dados ausentes.
- [ ] Fluxos críticos do RJP/OJS validados.
- [ ] Plugins/tema customizados sem erro fatal (ou pendência registrada).

**Evidências**
- Checklist de amostragem e resultado; notas de validação de plugins/tema.

---

### T-007 - Consolidar runbook e evidências

**Título sugerido:** `[rjp-ojs][sprint-025] Consolidar runbook e evidências da migração 3.5.0-0`

**Escopo**
- Atualizar este plano com status real, comandos e evidências.
- Registrar pendências (PHP 8.4, migração 3.5.0-1) e decisão de próximos passos.

**Critérios de aceite**
- [ ] Plano atualizado com status por tarefa.
- [ ] Runbook reproduzível.
- [ ] Evidências anexadas/referenciadas.

## 8. Riscos e mitigação

- **Iniciar sem backup.** Mitigação: T-001 obrigatória; dump em `assets/bkp/`.
- **Salto de linha 3.4 -> 3.5.** Mitigação: janela maior, homologação com cópia
  dos dados, validação de plugins/tema e revisão de `config.inc.php`.
- **3.5.0-0 não é alvo final.** Mitigação: não encerrar a linha 3.5 aqui;
  planejar 3.5.0-1..6; alvo recomendado 3.5.0-6.
- **Drift de versão** (`3_3_0-15`/`3_3_0-23`/`3_5_0-0`). Mitigação: unificar
  todos os pontos em T-002.
- **Novas config ausentes** (`app_key`/`[schedule]`/`[cache]`). Mitigação: T-003.
- **PHP 8.2 EOL** (a confirmar data na matriz oficial). Mitigação: registrar
  validação/upgrade para 8.4 em sprint própria.
- **`base_url`/`SERVERNAME` divergente** causando "host not allowed".
  Mitigação: validar em T-005.
- **Plugins/tema incompatíveis na 3.5.** Mitigação: validar em T-006 e registrar
  bloqueios.
- **CRLF em scripts de entrypoint** quebrando startup. Mitigação: verificar.
- **`docs/README.md` da tag pode faltar no raw.** Mitigação: confirmar requisitos
  no tarball oficial e no `version.xml`.

## 9. Evidências a registrar

- [ ] Dump DB em `assets/bkp/rjp-ojs-db-ojs-3.5.0-0.sql` (+ arquivos/config).
- [ ] Log de build da imagem 3.5.0-0.
- [ ] `php -v`, `nginx -t`, `php-fpm -t`.
- [ ] Saída do `ojs-upgrade`.
- [ ] `docker compose ps` e logs pós-upgrade.
- [ ] Evidência de versão 3.5.0-0 (`version.xml`/UI).
- [ ] Checklist de conteúdo migrado.
- [ ] Notas de validação de plugins/tema.
- [ ] Evidência dos fluxos críticos do RJP/OJS.

## 10. Definição de pronto (DoD)

- [ ] Todas as tarefas com AC atendidos e evidências anexadas.
- [ ] OJS 3.5.0-0 confirmado por `version.xml`; web e login funcionais.
- [ ] Conteúdo migrado validado por amostragem; fluxos críticos verdes.
- [ ] Rollback documentado e testável.
- [ ] Pendências (PHP 8.4, 3.5.0-1) registradas como issues próprias.
- [ ] Issue de rastreio aberta antes da execução e fechada no commit final,
  com branch/worktree a partir de `develop` e bump de versão conforme regra.
