# Plano Sprint 031 - rjp-ojs (Migração OJS 3.5.0-5 -> 3.5.0-6)

| Campo | Valor |
|---|---|
| **Data** | 2026-12-11 |
| **Versão** | 0.1.0 |
| **Status** | Proposto |
| **Subprojeto** | `versions/rjp-ojs` |
| **Issue de rastreio** | #57 (https://github.com/development-incolume/incolume.py.docker-ojs/issues/57) |
| **Sprint anterior** | Sprint 030 (`plan-sprint-030.md`, issue #51) |
| **Artefato base** | `versions/rjp-ojs/docs/analysis_artifacts/compatibilidade-ojs-3.5.0-6-php.md` |
| **Destino** | Migração completa de OJS **3.5.0-5** para OJS **3.5.0-6** (tag `3_5_0-6`, LTS), imagem Docker compatível, banco/conteúdo migrados, RJP/OJS operando com sucesso |
| **Autor** | Ricardo **Brito** do Nascimento (britodfbr) <brito@incolume.com.br> |
| **Coautor** | Nefário OpenCode <dev@incolume.com.br> |

## 1. Objetivo

Migrar o `rjp-ojs` de OJS **3.5.0-5** para OJS **3.5.0-6** (tag `3_5_0-6`,
release `3.5.0.6`, 2026-10-31) — release LTS com correções de segurança e
controle de acesso (hardening de XXE, upload/import, autorização, pdf.js,
escape de saída) e estabilidade. Sucesso: container com OJS 3.5.0-6, conteúdo
SGBD/arquivos migrado, RJP/OJS operando com sucesso e hardening verificado.

> **Nota de sequenciamento e escopo:** `plan-sprint-032.md` trata de
> **atualização de runtime PHP (8.4 → 8.6)** sobre o OJS 3.5.0-6 e é
> **complementar e independente** desta sprint. A 032 **não** substitui esta
> migração de versão OJS; esta sprint **não** cobre a troca de PHP. Não confundir
> as duas entregas nem duplicar tarefas entre elas.

## 2. Premissas e restrições

- **Pré-condição:** Sprint 030 (3.5.0-4 -> 3.5.0-5) concluída e validada.
  Migração **versão a versão**, conforme regra PKP
  (<https://docs.pkp.sfu.ca/dev/upgrade-guide/en/>).
- **Versão alvo OJS:** 3.5.0-6 (tag `3_5_0-6`), conforme
  `compatibilidade-ojs-3.5.0-6-php.md`.
- **Fonte de verdade:** `dbscripts/xml/version.xml` e
  `lib/pkp/composer.json` da tag `3_5_0-6`; release notes da linha 3.5.
- **PHP (matriz do artefato):** mínimo 8.2 (`^8.2`); **8.3.x recomendado**;
  8.4.x esperado por constraint, **validar em homologação**; < 8.2 incompatível.
- **Decisão de PHP nesta sprint (conservadora):** manter PHP **8.3.x**
  (`php:8.3-fpm-alpine`) — recomendado pela linha 3.5. **Não** avançar para
  8.4/8.6 aqui; a atualização de PHP é escopo de `plan-sprint-032.md`.
- **Laravel:** 12.x (composer da tag 3.5.0-6) — validar runtime.
- **SGBD:** PostgreSQL 16-alpine.
- **Conteúdo:** volumes existentes (`pgdata`/`db`, `private`, `public`,
  `config`) — upgrade in-place com dados.
- **Sem upgrade fora da linha alvo:** não pular versão; 3.5.0-6 é a etapa desta
  sprint.
- **Backup obrigatório antes do upgrade.** Sem backup validado, não iniciar
  T-003.
- **Não usar `OJS_CLI_INSTALL=1`** em instância já instalada.
- **Sem commit de segredos.**
- **Issue tracker:** 1 tarefa = 1 issue, conforme `AGENTS.md`.

## 2.1 Escopo de stack (sprint)

| Componente | Versão/valor | Observação |
|---|---|---|
| OJS (alvo) | 3.5.0-6 (tag `3_5_0-6`) | Origem: 3.5.0-5 |
| PHP (runtime) | 8.3.x (`php:8.3-fpm-alpine`) — decisão conservadora; 8.4 validar conforme artefato | Linha 3.5: mínimo 8.2, recomendado 8.3, 8.4 validar. Atualização de PHP (8.4 → 8.6) é escopo de `plan-sprint-032.md`, não desta sprint. |
| Alpine (base) | Alpine (base da imagem `php` oficial `-alpine`; versão exata a confirmar no build) | Confirmar tag/digest no build |
| Web server | nginx (Alpine) + php-fpm | Conforme stack do subprojeto |
| PostgreSQL | 16-alpine (`postgres:16-alpine`) | Driver: PostgreSQL (`pgsql`/`pdo_pgsql`) |
| Framework PHP | pkp-lib (framework OJS/PKP) + Laravel (versão conforme `lib/pkp/composer.lock` da tag alvo) + Smarty/templates (conforme linha) | Confirmar versões no `composer.lock` da tag OJS alvo |
| Plugins | Plugins padrão do OJS 3.5.0-6 + plugins locais `rjp-ojs` (validar compatibilidade) | Sem upgrade fora da linha alvo |
| Node/build assets | Conforme toolchain da tag OJS 3.5.0-6 | Ver `package.json`/lock da tag |

## 3. Critério de sucesso (Sprint 031)

- [ ] Container `ojs` ativo e saudável.
- [ ] OJS migrado para **3.5.0-6** (confirmado por `version.xml`).
- [ ] Acesso web funcional (HTTP/HTTPS, login).
- [ ] Conteúdo SGBD/arquivos preservado e acessível.
- [ ] Fluxos críticos validados (home, login, submissão, revisão, decisão,
      publicação, DOI/OAI, PDF/galley, e-mails, tarefas agendadas).
- [ ] Hardening verificado (XXE, upload/import, autorização, pdf.js, escape de
      saída) sem regressão funcional.

## 4. Estado atual observado (base para a migração)

> Reflete o estado registrado no artefato base (data de corte 2026-12-08) e na
> Sprint 030. Reconferir antes de executar; resolver drift de `OJS_VERSION` em
> T-002.

| Artefato | Estado observado (artefato) | Ação planejada |
|---|---|---|
| `Dockerfile` | `ARG` inconsistente (`3_3_0-15` assets, `3_3_0-23` runtime) | Unificar em `3_5_0-6` |
| `docker-compose.yml` / `dotenv` | default `3_3_0-23` | Ajustar para `3_5_0-6`; alinhar `IMAGE_TAG` |
| Runtime | `php:8.3-fpm-alpine` (8.3.x) | Manter PHP 8.3.x (decisão conservadora); PHP 8.4/8.6 é escopo de `plan-sprint-032.md` |
| DB/volumes | PostgreSQL 16; volumes `pgdata`/`db`, `private`, `public`, `config` | Upgrade in-place com dados |
| `pyproject.toml` (rjp-ojs) | versão do subprojeto (a confirmar) | Bump conforme regra (1 tarefa = 1 bump) |
| `config.inc.php` | linha 3.5 | Preservar; validar contra `config.TEMPLATE.inc.php` da 3.5.0-6 |

## 5. Motivadores técnicos (3.5.0-6)

- **Segurança/hardening (patch 3.5 recomendado):** correções de controle de
  acesso e estabilidade — ex.: #13482 (validação de `userGroupId` de reviewer),
  #13494 (merge de usuários por admin), #13438 (API de usuários), #13616
  (desabilita `isEvalSupported` do pdf.js / CVE-2024-4367), #13621/#13623
  (escape de saída), #13030 (extensão de import nativo), #12977 (XXE), #13335/
  #13344 (imagens), #13294 (checagem submission/file), #13560 (higiene de
  arquivos públicos). Lista completa em `docs/release-notes/README-3.5.0`.
- **Não ficar em 3.5.0-0..5:** 3.5.0-6 é o patch 3.5 recomendado.
- **Manutenção da linha 3.5 LTS:** fechamento da trilha incremental da linha.
- **Fora de escopo:** alteração de runtime PHP (tratada em `plan-sprint-032.md`).

## 6. Sequência e execução paralela

### Trilha crítica

1. T-001 Backup/rollback.
2. T-002 Ajustar versão e construir imagem OJS 3.5.0-6.
3. T-003 Executar upgrade.
4. T-004 Validar runtime/web/versão.
5. T-005 Validar conteúdo e fluxos críticos (hardening, XXE, upload/import,
   autorização, pdf.js).
6. T-006 Consolidar evidências e runbook.

### Paralelismo

- **Paralelo A:** T-001 || preparação dos ajustes de build da T-002 (sem aplicar
  antes do backup).
- **Sequencial obrigatório:** T-003 depende de T-001 + T-002; T-004 depende de
  T-003; T-005 depende de T-004; T-006 ao final.

```text
T-001 backup ----\
                  +--> T-003 upgrade --> T-004 validação web/versão --> T-005 conteúdo/RJP/hardening --> T-006
T-002 build -----/
```

## 7. Tarefas detalhadas

### T-001 - Backup e plano de rollback

**Título sugerido:** `[rjp-ojs][sprint-031] Backup e rollback antes da migração para OJS 3.5.0-6`

**Escopo**
- Backup antes de iniciar; suspender escrita/cron.
- Dump em `assets/bkp/rjp-ojs-db-ojs-3.5.0-6.sql`.
- Copiar `volumes/db`, `private`, `public`, `config/config.inc.php`.
- Documentar rollback (restore DB + restore volumes + tag de imagem anterior).

**Critérios de aceite**
- [ ] Dump gerado e integridade verificada.
- [ ] Backup de arquivos/config concluído.
- [ ] Rollback documentado e reproduzível.

**Evidências**
- Caminho, tamanho/hash, data/hora.

---

### T-002 - Build da imagem OJS 3.5.0-6 (PHP 8.3.x)

**Título sugerido:** `[rjp-ojs][sprint-031] Build imagem OJS 3.5.0-6 com PHP 8.3.x-alpine`

**Escopo**
- Unificar `OJS_VERSION=3_5_0-6` em Dockerfile/compose/dotenv.
- Manter `php:8.3-fpm-alpine` e nginx (decisão conservadora da sprint).
- Build `--no-cache` na primeira validação.
- Validar runtime com Laravel 12.x (dependências do composer da tag).

**Critérios de aceite**
- [ ] Build concluído sem erro.
- [ ] Imagem contém OJS 3.5.0-6.
- [ ] `OJS_VERSION` consistente em Dockerfile/compose/dotenv.
- [ ] PHP 8.3.x/alpine confirmado.
- [ ] `nginx -t` e `php-fpm -t` OK.
- [ ] Dependências do composer (Laravel 12.x) instaladas sem conflito.

**Evidências**
- Log de build, `docker image ls`, `php -v`, `version.xml`, log do composer.

---

### T-003 - Executar migração/upgrade OJS

**Título sugerido:** `[rjp-ojs][sprint-031] Executar upgrade OJS 3.5.0-5 -> 3.5.0-6`

**Escopo**
- Subir stack com imagem nova sobre volumes existentes.
- Garantir `OJS_CLI_INSTALL=0`.
- Executar `ojs-upgrade`; monitorar logs.

**Critérios de aceite**
- [ ] Upgrade conclui sem erro fatal.
- [ ] Schema/dados migrados para 3.5.0-6.
- [ ] Sem loop de restart no container.
- [ ] `config.inc.php` preservado.

**Evidências**
- Saída do `ojs-upgrade`, logs, status.

---

### T-004 - Validar runtime, web e versão

**Título sugerido:** `[rjp-ojs][sprint-031] Validar container, web e versão 3.5.0-6`

**Escopo**
- `docker compose ps`, healthcheck, HTTP/HTTPS.
- Confirmar 3.5.0-6 por `version.xml`/UI.
- Verificar "Informações do sistema" (sem segredos expostos).

**Critérios de aceite**
- [ ] `ojs` ativo; `pgsql` healthy.
- [ ] HTTP/HTTPS respondem; login funcional.
- [ ] Versão 3.5.0-6 confirmada.
- [ ] Sem exposição de segredos na UI.

**Evidências**
- `docker compose ps`, `curl -I`, evidência de versão.

---

### T-005 - Validar conteúdo migrado, fluxos críticos e hardening

**Título sugerido:** `[rjp-ojs][sprint-031] Validar conteúdo, fluxos críticos e hardening 3.5.0-6`

**Escopo**
- Amostragem de revistas, usuários, submissões, arquivos públicos/privados.
- Fluxos: home, login, submissão, revisão, decisão, publicação, DOI/OAI,
  PDF/galley, e-mails e tarefas agendadas.
- Validar hardening: rejeição de XXE (#12977), upload/import, autorização de
  reviewer (#13482), API de usuários (#13438), higiene de arquivos públicos
  (#13560), comportamento do pdf.js (#13616).
- Validar renderização de templates pós-release.

**Critérios de aceite**
- [ ] Dados principais acessíveis na interface.
- [ ] Arquivos públicos/privados acessíveis.
- [ ] Tarefas agendadas/jobs executam sem erro.
- [ ] DOI/OAI e PDF/galley funcionais (amostra).
- [ ] Rejeição de XXE confirmada; upload/import e autorização sem regressão.
- [ ] Templates renderizam sem erro.
- [ ] Fluxos críticos validados.

**Evidências**
- Checklist de amostragem e resultado; notas de XXE/upload/autorização/pdf.js;
  consultas de conferência (somente leitura) quando aplicável.

---

### T-006 - Consolidar runbook e evidências

**Título sugerido:** `[rjp-ojs][sprint-031] Consolidar runbook e evidências da migração 3.5.0-6`

**Escopo**
- Atualizar o plano com status real, comandos e evidências.
- Registrar pendências (PHP 8.4/8.6) e encaminhamento à atualização de runtime
  (`plan-sprint-032.md`).

**Critérios de aceite**
- [ ] Plano atualizado por tarefa.
- [ ] Runbook reproduzível.
- [ ] Evidências anexadas/referenciadas.
- [ ] Encaminhamento para atualização PHP (`plan-sprint-032.md`) registrado.

## 8. Runbook mínimo (rascunho)

```powershell
# executar na raiz do repositório
# 0) Backup (obrigatório, antes de iniciar)
docker compose -f versions/rjp-ojs/docker-compose.yml exec -T pgsql pg_dump -U $env:POSTGRES_USER $env:POSTGRES_DB > assets/bkp/rjp-ojs-db-ojs-3.5.0-6.sql

# 1) Build
docker compose -f versions/rjp-ojs/docker-compose.yml build --no-cache ojs

# 2) Subir
docker compose -f versions/rjp-ojs/docker-compose.yml up -d

# 3) Confirmar runtime
docker compose -f versions/rjp-ojs/docker-compose.yml exec ojs php -v
docker compose -f versions/rjp-ojs/docker-compose.yml exec ojs nginx -t
docker compose -f versions/rjp-ojs/docker-compose.yml exec ojs php-fpm -t

# 4) Upgrade (instância já instalada; NÃO usar OJS_CLI_INSTALL=1)
docker compose -f versions/rjp-ojs/docker-compose.yml exec ojs ojs-upgrade

# 5) Validar
docker compose -f versions/rjp-ojs/docker-compose.yml ps
docker compose -f versions/rjp-ojs/docker-compose.yml logs --tail=200 ojs
curl -I http://localhost:8081
curl -k -I https://localhost:1443
```

> Observações: validar nomes reais de serviços/volumes, credenciais e caminho de
> backup antes de executar. Não sobrescrever backups existentes. O OJS pode
> redirecionar HTTP para HTTPS conforme `base_url`/`force_ssl`. Confirmar versão
> por `version.xml`/UI.

## 9. Riscos

- **Iniciar sem backup (risco de perda de dados).** Mitigação: T-001 obrigatória.
- **Drift de versão** em Dockerfile/compose/dotenv. Mitigação: unificar em T-002.
- **Laravel 12.x** causando quebra de runtime/dependências. Mitigação: validar
  build/composer em T-002 e templates em T-005.
- **Hardening incompleto** (XXE/upload/autorização/pdf.js). Mitigação: verificar
  em T-005.
- **`base_url`/`SERVERNAME` divergente.** Mitigação: validar em T-004.
- **Plugins/tema do RJP** incompatíveis com 3.5.0-6. Mitigação: validar e
  registrar bloqueios.
- **`docs/README.md` da tag pode faltar no raw.** Mitigação: confirmar no tarball
  oficial e `version.xml`.
- **Duplicação com `plan-sprint-032.md`.** Mitigação: respeitar o limite desta
  sprint; atualização PHP (8.4 → 8.6) é da 032, não desta.
- **PHP 8.3 EOL** (a confirmar data na matriz oficial). Mitigação: registrar
  migração de PHP em sprint própria (`plan-sprint-032.md`).

## 10. Fora de escopo

- Atualização de runtime PHP (8.4 → 8.6) — escopo de `plan-sprint-032.md`.
- Upgrade/downgrade fora da linha 3.5 ou salto de versão.
- Troca de PostgreSQL por outro SGBD.
- Hardening completo de produção (WAF, TLS gerenciado, observabilidade).

## 11. Evidências a registrar

- [ ] Dump DB em `assets/bkp/rjp-ojs-db-ojs-3.5.0-6.sql` (+ arquivos/config).
- [ ] Log de build da 3.5.0-6 (incluindo composer/Laravel 12).
- [ ] `php -v`, `nginx -t`, `php-fpm -t`.
- [ ] Saída do `ojs-upgrade`.
- [ ] `docker compose ps` e logs.
- [ ] Evidência de versão 3.5.0-6.
- [ ] Checklist de conteúdo migrado.
- [ ] Evidências de hardening (XXE/upload/autorização/pdf.js).
- [ ] Evidência dos fluxos críticos.

## 12. Pendências de governança

- Criar issue de rastreio **antes** da execução (1 tarefa = 1 issue), conforme
  `AGENTS.md`; a execução pode exigir issue(s) própria(s) por tarefa.
- Criar branch/worktree a partir de `develop`: `<tipo>/<issue>-<slug>` e
  `./wt/<issue>-<slug>`.
- Aplicar bump de versão unificado (raiz `pyproject.toml` é fonte única; alinhar
  `versions/rjp-ojs` e `versions/ojs-lab`).
- Integração em `develop` por merge local `--no-ff` após rebase e QA verde; PR
  somente para `main`/`master`.
- Confirmar decisão de PHP: manter 8.3.x nesta sprint e encaminhar 8.4/8.6 para
  `plan-sprint-032.md` (registrar decisão na issue).
