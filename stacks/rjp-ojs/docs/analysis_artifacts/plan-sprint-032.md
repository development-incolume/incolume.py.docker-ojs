# Plano Sprint 032 - rjp-ojs (Migração OJS 3.5.0-6 -> 3.5.0-7)

| Campo | Valor |
|---|---|
| **Data** | 2026-12-14 |
| **Versão** | 0.1.0 |
| **Status** | Proposto |
| **Subprojeto** | `versions/rjp-ojs` |
| **Issue de rastreio** | #66 (https://github.com/development-incolume/incolume.py.docker-ojs/issues/66) |
| **Sprint anterior** | Sprint 031 (`plan-sprint-031.md`, issue #57) |
| **Artefato base** | `versions/rjp-ojs/docs/analysis_artifacts/compatibilidade-ojs-3.5.0-7-php.md` |
| **Destino** | Migração completa de OJS **3.5.0-6** para OJS **3.5.0-7** (tag `3_5_0-7`, LTS), imagem Docker compatível, banco/conteúdo migrados, RJP/OJS operando com sucesso |
| **Autor** | Ricardo Brito do Nascimento (Britodfbr) <brito@incolume.com.br> |
| **Coautor** | Alfred (OpenCode) <dev@incolume.com.br> |

## 1. Objetivo

Migrar o `rjp-ojs` de OJS **3.5.0-6** para OJS **3.5.0-7** (tag `3_5_0-7`, release `3.5.0.7`, 2026-12-04) — release LTS com correções de estabilidade, acessibilidade, upgrade/migração, DOI/DataCite/Crossref, ORCID, importação/exportação, API, e-mail, JATS, sitemap/OAI e segurança/higiene. Sucesso: container com OJS 3.5.0-7, conteúdo SGBD/arquivos migrado, RJP/OJS operando com sucesso e correções críticas verificadas.

> **Nota de sequenciamento e escopo:** `plan-sprint-033.md` trata de **atualização de runtime PHP (8.4 → 8.6)** sobre OJS 3.5.0-6/linha 3.5 e está **postergada**. A Sprint 033 **não** substitui esta migração de versão OJS; esta sprint **não** cobre a troca de PHP para 8.4/8.6. Não confundir as duas entregas nem duplicar tarefas entre elas.

## 2. Premissas e restrições

- **Pré-condição:** Sprint 031 (3.5.0-5 -> 3.5.0-6) concluída e validada. Migração **versão a versão**, conforme regra PKP (<https://docs.pkp.sfu.ca/dev/upgrade-guide/en/>).
- **Versão alvo OJS:** 3.5.0-7 (tag `3_5_0-7`), conforme `compatibilidade-ojs-3.5.0-7-php.md`.
- **Fonte de verdade:** `dbscripts/xml/version.xml` e `lib/pkp/composer.json` da tag `3_5_0-7`; `docs/release-notes/README-3.5.0` (seção 3.5.0-7).
- **PHP (matriz do artefato):** mínimo 8.2 (`^8.2`); **8.3.x recomendado**; 8.4.x/8.5.x esperados por constraint, **validar em homologação**; < 8.2 incompatível.
- **Decisão de PHP nesta sprint (conservadora):** manter PHP **8.3.x** (`php:8.3-fpm-alpine`) — recomendado pela linha 3.5. **Não** avançar para 8.4/8.5/8.6 aqui; atualização de PHP é escopo de `plan-sprint-033.md`.
- **Laravel:** 12.x (composer da tag 3.5.0-7) — validar runtime.
- **SGBD:** PostgreSQL 16-alpine.
- **Conteúdo:** volumes existentes (`pgdata`/`db`, `private`, `public`, `config`) — upgrade in-place com dados.
- **Sem upgrade fora da linha alvo:** não pular versão; 3.5.0-7 é a etapa desta sprint.
- **Backup obrigatório antes do upgrade.** Sem backup validado, não iniciar T-003.
- **Não usar `OJS_CLI_INSTALL=1`** em instância já instalada.
- **Sem commit de segredos.**
- **Issue tracker:** 1 tarefa = 1 issue, conforme `AGENTS.md`.

## 2.1 Escopo de stack (sprint)

| Componente | Versão/valor | Observação |
|---|---|---|
| OJS (alvo) | 3.5.0-7 (tag `3_5_0-7`) | Origem: 3.5.0-6 |
| PHP (runtime) | 8.3.x (`php:8.3-fpm-alpine`) — decisão conservadora; 8.4/8.5 validar conforme artefato | Linha 3.5: mínimo 8.2, recomendado 8.3. Atualização de PHP (8.4 → 8.6) é escopo de `plan-sprint-033.md`. |
| Alpine (base) | Alpine (base da imagem `php` oficial `-alpine`; versão exata a confirmar no build) | Confirmar tag/digest no build |
| Web server | nginx (Alpine) + php-fpm | Conforme stack do subprojeto |
| PostgreSQL | 16-alpine (`postgres:16-alpine`) | Driver: PostgreSQL (`pgsql`/`pdo_pgsql`) |
| Framework PHP | pkp-lib (framework OJS/PKP) + Laravel 12.x (conforme `lib/pkp/composer.json` da tag alvo) + Smarty/templates (conforme linha) | Confirmar versões no `composer.lock` da tag OJS alvo |
| Plugins | Plugins padrão do OJS 3.5.0-7 + plugins locais `rjp-ojs` (validar compatibilidade) | Sem upgrade fora da linha alvo |
| Node/build assets | Conforme toolchain da tag OJS 3.5.0-7 | Ver `package.json`/lock da tag |

## 3. Critério de sucesso (Sprint 032)

- [ ] Container `ojs` ativo e saudável.
- [ ] OJS migrado para **3.5.0-7** (confirmado por `version.xml`/interface admin).
- [ ] Acesso web funcional (HTTP/HTTPS, login).
- [ ] Conteúdo SGBD/arquivos preservado e acessível.
- [ ] Fluxos críticos validados (home, login, submissão, revisão, decisão, publicação, DOI/OAI, PDF/galley, e-mails, tarefas agendadas).
- [ ] Correções/hardening relevantes verificados (XXE, validações de arquivos/IDs, redirect, output escaping) sem regressão funcional.

## 4. Estado atual observado (base para a migração)

> Reflete o estado registrado no artefato base (data de corte 2026-12-14) e na Sprint 031. Reconferir antes de executar.

| Artefato | Estado esperado/observado | Ação planejada |
|---|---|---|
| `Dockerfile` | Versão OJS da sprint 031 (3.5.0-6) | Unificar em `3_5_0-7` |
| `docker-compose.yml` / `dotenv` | default alinhado à sprint 031 | Ajustar para `3_5_0-7`; alinhar `IMAGE_TAG` |
| Runtime | `php:8.3-fpm-alpine` (8.3.x) | Manter PHP 8.3.x (decisão conservadora); PHP 8.4/8.6 é escopo de `plan-sprint-033.md` |
| DB/volumes | PostgreSQL 16; volumes `pgdata`/`db`, `private`, `public`, `config` | Upgrade in-place com dados |
| `pyproject.toml` (rjp-ojs) | versão do subprojeto (a confirmar) | Bump conforme regra (1 tarefa = 1 bump) |
| `config.inc.php` | linha 3.5 | Preservar; validar contra `config.TEMPLATE.inc.php` da 3.5.0-7 |

## 5. Motivadores técnicos (3.5.0-7)

- **Estabilidade/upgrade:** correções de migração de códigos de região (#11758), `supportedDefaultSubmissionLocale` por contexto (#13562), preservação de papéis/usuários (#13552), filtros de importação no upgrade (#13895), locales renomeados (#13778, #13779).
- **Segurança/higiene:** desabilita carregamento de entidades XML externas (#12977), validação ROR (#12899, #13847), validação de tipo de arquivos de contexto (#13512), higiene de arquivos públicos (#13560), checagem de IDs em upload/galley (#13694, #13711, #13967), restrição de redirect `signOutAsUser` (#13971), melhorias de saída/template (#13952, #13958, #13964, #13966).
- **DOI/metadados/publicação:** falhas de depósito Crossref/DataCite sem erro visível (#13591, #13860), exportação DOAJ (#13599), títulos com `&`/itálico (#13807), busca por DOI (#13744), sitemap/OAI (#13789, #12917, #13566).
- **ORCID/afiliações/workflow:** correções de ORCID (#13847, #13517) e afiliações/ROR (#12520, #13877, #13882, #13459), convites/usuários/papéis (#13438, #13494, #13299, #13313).
- **Não ficar em 3.5.0-0..6:** 3.5.0-7 é patch LTS recomendado.
- **Fora de escopo:** alteração de runtime PHP para 8.4/8.6 (tratada em `plan-sprint-033.md`).

## 6. Sequência e execução paralela

### Trilha crítica

1. T-001 Backup/rollback.
2. T-002 Ajustar versão e construir imagem OJS 3.5.0-7.
3. T-003 Executar upgrade.
4. T-004 Validar runtime/web/versão.
5. T-005 Validar conteúdo, fluxos críticos e hardening.
6. T-006 Consolidar evidências e runbook.

### Paralelismo

- **Paralelo A:** T-001 || preparação dos ajustes de build da T-002 (sem aplicar antes do backup).
- **Sequencial obrigatório:** T-003 depende de T-001 + T-002; T-004 depende de T-003; T-005 depende de T-004; T-006 ao final.

```text
T-001 backup ----\
                  +--> T-003 upgrade --> T-004 validação web/versão --> T-005 conteúdo/RJP/hardening --> T-006
T-002 build -----/
```

## 7. Tarefas detalhadas

### T-001 - Backup e plano de rollback

**Título sugerido:** `[rjp-ojs][sprint-032] Backup e rollback antes da migração para OJS 3.5.0-7`

**Escopo**
- Backup antes de iniciar; suspender escrita/cron.
- Backup de DB (dump), `volumes/private`, `volumes/public`, `volumes/config` (e `pgdata`/db conforme política).
- Registrar versão/estado atual (3.5.0-6), checksums e localização dos backups.
- Definir rollback para imagem 3.5.0-6 anterior.

**Critérios de aceite**
- [ ] Backup concluído e verificável (restore testável/documentado).
- [ ] Rollback documentado e testável.
- [ ] Janela de manutenção/impacto registrada.

**Evidências**
- Caminho do dump/arquivos, hashes, comandos executados, log.

**Dependências**
- Nenhuma (gate de início).

---

### T-002 - Ajustar versão e construir imagem OJS 3.5.0-7

**Título sugerido:** `[rjp-ojs][sprint-032] Build imagem OJS 3.5.0-7 (PHP 8.3)`

**Escopo**
- Atualizar `Dockerfile`, `docker-compose.yml`, `dotenv`/`.env` para `OJS_VERSION=3_5_0-7` (ARG único).
- Manter PHP `8.3-fpm-alpine` (decisão conservadora).
- Revisar `config.inc.php` contra `config.TEMPLATE.inc.php` da 3.5.0-7 (`app_key`, `[schedule]`, `[cache]`, filas, sessões/cookies).
- Construir imagem: `docker compose build --no-cache ojs`.

**Critérios de aceite**
- [ ] Build concluído sem erro.
- [ ] Imagem/tag local registrada.
- [ ] `OJS_VERSION` unificado em `3_5_0-7`.
- [ ] Diff de config revisado (sem segredo).

**Evidências**
- Log de build, `docker image ls`, diff de arquivos de versão/config.

**Dependências**
- T-001 (para aplicar), preparação pode ocorrer em paralelo.

---

### T-003 - Executar upgrade OJS 3.5.0-6 -> 3.5.0-7

**Título sugerido:** `[rjp-ojs][sprint-032] Executar upgrade OJS 3.5.0-6 -> 3.5.0-7`

**Escopo**
- Subir stack com imagem nova: `docker compose up -d`.
- Executar upgrade: `docker compose exec ojs ojs-upgrade` (ou fluxo oficial equivalente).
- Monitorar logs durante upgrade/migrações.

**Critérios de aceite**
- [ ] Upgrade concluído sem erro fatal.
- [ ] Migrações aplicadas.
- [ ] Logs sem erro crítico.

**Evidências**
- Saída do `ojs-upgrade`, logs do container.

**Dependências**
- T-001 e T-002.

---

### T-004 - Validar runtime, web e versão instalada

**Título sugerido:** `[rjp-ojs][sprint-032] Validar runtime/web e versão OJS 3.5.0-7`

**Escopo**
- Confirmar container saudável.
- Confirmar versão instalada `3.5.0.7` (`version.xml`/admin).
- Confirmar PHP 8.3.x ativo no runtime.
- Validar acesso HTTP/HTTPS e login.

**Critérios de aceite**
- [ ] `version.xml`/admin reporta `3.5.0.7`.
- [ ] `php -v` reporta 8.3.x.
- [ ] Home/login funcionam.

**Evidências**
- Capturas/logs, saída de comandos, URL verificada.

**Dependências**
- T-003.

---

### T-005 - Validar conteúdo, fluxos críticos e hardening

**Título sugerido:** `[rjp-ojs][sprint-032] Validar conteúdo, fluxos críticos e hardening OJS 3.5.0-7`

**Escopo**
- Validar preservação de dados (DB, arquivos públicos/privados).
- Validar fluxos: submissão, revisão, decisão editorial, publicação, DOI, OAI, PDF/galley, e-mails, tarefas agendadas.
- Validar pontos do delta 3.5.0-7 quando aplicável: importação/upgrade de locales, DOI/DataCite/Crossref, busca OAI/DOI, sitemap, ORCID/afiliações, permissões/IDs de arquivos, redirect e escape de saída.

**Critérios de aceite**
- [ ] Conteúdo existente acessível.
- [ ] Fluxos críticos sem regressão.
- [ ] Sem erro crítico em logs.

**Evidências**
- Checklist de smoke test, capturas, logs.

**Dependências**
- T-004.

---

### T-006 - Consolidar evidências e runbook

**Título sugerido:** `[rjp-ojs][sprint-032] Consolidar evidências e runbook da migração OJS 3.5.0-7`

**Escopo**
- Consolidar evidências (versão, comandos, validações, backups).
- Atualizar runbook/notas operacionais da migração.
- Registrar lições aprendidas e pendências.

**Critérios de aceite**
- [ ] Evidências consolidadas.
- [ ] Runbook atualizado.
- [ ] Pendências registradas.

**Evidências**
- Documento/issue com links e resumo.

**Dependências**
- T-005.

## 8. Riscos e mitigação

| Risco | Impacto | Mitigação |
|---|---|---|
| Upgrade sem backup válido | Alto | T-001 como gate; não iniciar T-003 sem evidência |
| Regressão em plugins/tema | Médio/Alto | Smoke test em T-005; validar plugins locais |
| Falha em migração de dados/locales | Médio/Alto | Revisar logs de upgrade; validar usuários/papéis/locales |
| Problemas de DOI/OAI/sitemap | Médio | Validação direcionada em T-005 |
| Incompatibilidade PHP/extensões | Médio | Manter PHP 8.3.x; validar extensões no build |
| Drift de config/segredos | Alto | Revisar diff de config; não commitar segredos |

## 9. Evidências mínimas

- `version.xml`/admin mostrando `3.5.0.7`.
- `docker compose ps` com serviços ativos.
- `php -v` no container `ojs`.
- Log de backup + localização.
- Log de upgrade sem erro fatal.
- Checklist de smoke test concluído.

## 10. Observações

- Plano baseado no artefato `compatibilidade-ojs-3.5.0-7-php.md` (data de corte 2026-12-14).
- Sprint 033 permanece como plano postergado para atualização de PHP 8.4 → 8.6.
- Nenhuma execução de migração realizada neste documento.
