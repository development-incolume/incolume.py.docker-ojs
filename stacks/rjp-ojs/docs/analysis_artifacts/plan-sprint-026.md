# Plano Sprint 026 - rjp-ojs (Migração OJS 3.5.0-0 -> 3.5.0-1)

| Campo | Valor |
|---|---|
| **Data** | 2026-12-11 |
| **Versão** | 0.1.4 |
| **Status** | Proposto |
| **Subprojeto** | `versions/rjp-ojs` |
| **Issue de rastreio** | #47 (https://github.com/development-incolume/incolume.py.docker-ojs/issues/47) |
| **Sprint anterior** | Sprint 025 (`plan-sprint-025.md`, migração OJS 3.4.0-12 -> 3.5.0-0) |
| **Artefato base** | `versions/rjp-ojs/docs/analysis_artifacts/compatibilidade-ojs-3.5.0-1-php.md` |
| **Destino** | Migração completa de OJS **3.5.0-0** para OJS **3.5.0-1** (tag `3_5_0-1`), imagem Docker compatível, banco/conteúdo migrados, RJP/OJS operando com sucesso |
| **Autor** | Ricardo **Brito** do Nascimento (britodfbr) <brito@incolume.com.br> |
| **Coautor** | Nefário OpenCode <dev@incolume.com.br> |

## 1. Objetivo

Migrar o `rjp-ojs` de OJS **3.5.0-0** para OJS **3.5.0-1** (tag `3_5_0-1`,
release `3.5.0.1`, 2025-07-09) — patch inicial da linha 3.5 com correções de
convites, revisão, depósito de DOI, sitemap e notificações. Sucesso: container
com OJS 3.5.0-1, conteúdo SGBD/arquivos migrado, RJP/OJS operando com sucesso.

## 2. Premissas e restrições

- **Pré-condição:** Sprint 025 (3.5.0-0) concluída e validada.
  Migração **versão a versão**, conforme regra PKP.
- **Versão alvo OJS:** 3.5.0-1 (tag `3_5_0-1`), conforme
  `compatibilidade-ojs-3.5.0-1-php.md`.
- **Fonte de verdade:** `dbscripts/xml/version.xml` e
  `lib/pkp/composer.json` da tag `3_5_0-1`; release notes da linha 3.5.
- **PHP (matriz do artefato):** mínimo 8.2 (`^8.2`); 8.3 recomendado; 8.4
  esperado por constraint, validar em homologação; < 8.2 incompatível.
- **Decisão de PHP nesta sprint:** usar `php:8.3-fpm-alpine` (8.3.x), recomendado pela linha 3.5; mínimo 8.2
  suportado; migração de PHP fica em sprint própria (a confirmar/registrar).
- **SGBD:** PostgreSQL 16-alpine.
- **Conteúdo:** volumes existentes (`pgdata`, `db`, `private`, `public`,
  `config`) — upgrade in-place com dados.
- **Sem upgrade fora da linha alvo:** não pular para 3.5.0-2+ nesta sprint.
- **Backup obrigatório antes do upgrade.** Sem backup validado, não iniciar T-003.
- **Não usar `OJS_CLI_INSTALL=1`** em instância já instalada.
- **Sem commit de segredos.**
- **Issue tracker:** 1 tarefa = 1 issue, conforme `AGENTS.md`.


## 2.1 Escopo de stack (sprint)

| Componente | Versão/valor | Observação |
|---|---|---|
| OJS (alvo) | 3.5.0-1 (tag `3_5_0-1`) | Origem: 3.5.0-0 |
| PHP (runtime) | 8.3.x (`php:8.3-fpm-alpine`) — alvo recomendado; 8.4 validar conforme artefato | Linha 3.5: mínimo 8.2, recomendado 8.3, 8.4 validar (conforme artefato de compatibilidade). |
| Alpine (base) | Alpine (base da imagem `php` oficial `-alpine`; versão exata a confirmar no build) | Confirmar tag/digest no build |
| Web server | nginx (Alpine) + php-fpm | Conforme stack do subprojeto |
| PostgreSQL | 16-alpine (`postgres:16-alpine`) | Driver: PostgreSQL (driver `pgsql`/`pdo_pgsql`) |
| Framework PHP | pkp-lib (framework OJS/PKP) + Laravel (versão conforme `lib/pkp/composer.lock` da tag alvo) + Smarty/templates (conforme linha) | Confirmar versões no `composer.lock` da tag OJS alvo |
| Plugins | Plugins padrão do OJS (tag alvo) + plugins locais `rjp-ojs` (validar compatibilidade na migração) | Sem upgrade fora da linha alvo |
| Node/build assets | Conforme toolchain da tag OJS alvo | Ver `package.json`/lock da tag |

## 3. Critério de sucesso (Sprint 026)

- [ ] Container `ojs` ativo e saudável.
- [ ] OJS migrado para **3.5.0-1** (confirmado por `version.xml`).
- [ ] Acesso web funcional (HTTP/HTTPS, login).
- [ ] Conteúdo SGBD/arquivos preservado e acessível.
- [ ] Fluxos críticos do RJP/OJS validados (home, login, submissão, revisão,
  publicação, DOI/depósito, PDF/galley, tarefas agendadas).
- [ ] Imagem Docker reaproveitando a base da 3.5.0-0, sem regressão.

## 4. Estado atual observado (base para a migração)

> Reflete o estado registrado no artefato (data de corte 2026-12-08). Reconferir
> antes de executar; resolver qualquer drift de `OJS_VERSION` em T-002.

| Artefato | Estado observado (artefato) | Ação planejada |
|---|---|---|
| `Dockerfile` | `ARG` inconsistente (`3_3_0-15` assets, `3_3_0-23` runtime) | Unificar em `3_5_0-1` |
| `docker-compose.yml` / `dotenv` | default `3_3_0-23` | Ajustar para `3_5_0-1`; alinhar `IMAGE_TAG` |
| Runtime | `php:8.3-fpm-alpine` (8.3.x) | PHP 8.3.x recomendado (linha 3.5); mínimo 8.2 |
| DB/volumes | PostgreSQL 16; volumes existentes | Upgrade in-place com dados |
| `pyproject.toml` (rjp-ojs) | versão do subprojeto (a confirmar) | Bump conforme regra (1 tarefa = 1 bump) |
| `config.inc.php` | linha 3.5 (ajustado na sprint 025) | Preservar; validar contra template 3.5.0-1 |

## 5. Motivadores técnicos (3.5.0-1)

- **Patch inicial da 3.5:** correções de convites, revisão, depósito de DOI,
  sitemap e notificações.
- **Laravel 11** mantido; PHP >= 8.2.
- **Manutenção da linha 3.5 LTS:** reduzir distância para o patch recomendado
  (3.5.0-6).
- **Segurança/hardening:** correções funcionais/segurança de fluxo.
- **Sem quebra estrutural de config:** manter `app_key`/`[schedule]`/`[cache]`
  introduzidos na 3.5.0-0.

## 6. Sequência e execução paralela

### Trilha crítica

1. T-001 Backup/rollback.
2. T-002 Ajustar versão e construir imagem OJS 3.5.0-1.
3. T-003 Executar upgrade.
4. T-004 Validar runtime/web/versão.
5. T-005 Validar conteúdo e fluxos críticos.
6. T-006 Consolidar evidências e runbook.

### Paralelismo

- **Paralelo A:** T-001 || preparação dos ajustes de build da T-002 (sem aplicar
  no ambiente vivo antes do backup).
- **Sequencial obrigatório:** T-003 depende de T-001 + T-002; T-004 depende de
  T-003; T-005 depende de T-004; T-006 ao final.

```text
T-001 backup ----\
                  +--> T-003 upgrade --> T-004 validação web/versão --> T-005 conteúdo/RJP --> T-006
T-002 build -----/
```

## 7. Tarefas detalhadas

### T-001 - Backup e plano de rollback

**Título sugerido:** `[rjp-ojs][sprint-026] Backup e rollback antes da migração para OJS 3.5.0-1`

**Escopo**
- Backup antes de iniciar; suspender escrita/cron.
- Dump em `assets/bkp/rjp-ojs-db-ojs-3.5.0-1.sql`.
- Copiar `volumes/db`, `private`, `public`, `config/config.inc.php`.
- Documentar rollback (DB + volumes + tag de imagem).

**Critérios de aceite**
- [ ] Dump gerado e integridade verificada.
- [ ] Backup de arquivos/config concluído.
- [ ] Rollback documentado e reproduzível.

**Evidências**
- Caminho, tamanho/hash, data/hora.

---

### T-002 - Build da imagem OJS 3.5.0-1 (PHP 8.3.x)

**Título sugerido:** `[rjp-ojs][sprint-026] Build imagem OJS 3.5.0-1 com PHP 8.3.x-alpine`

**Escopo**
- Unificar `OJS_VERSION=3_5_0-1` em Dockerfile (assets + runtime), compose e
  dotenv; remover drift de `ARG`.
- Usar `php:8.3-fpm-alpine` e nginx.
- Build `--no-cache` na primeira validação.

**Critérios de aceite**
- [ ] Build concluído sem erro.
- [ ] Imagem contém OJS 3.5.0-1.
- [ ] `OJS_VERSION` consistente em Dockerfile/compose/dotenv.
- [ ] PHP 8.3.x/alpine confirmado.
- [ ] `nginx -t` e `php-fpm -t` OK.

**Evidências**
- Log de build, `docker image ls`, `php -v`, `version.xml`.

---

### T-003 - Executar migração/upgrade OJS

**Título sugerido:** `[rjp-ojs][sprint-026] Executar upgrade OJS 3.5.0-0 -> 3.5.0-1`

**Escopo**
- Subir stack com imagem nova sobre volumes existentes.
- Garantir `OJS_CLI_INSTALL=0`.
- Executar `ojs-upgrade`; monitorar logs.

**Critérios de aceite**
- [ ] Upgrade conclui sem erro fatal.
- [ ] Schema/dados migrados para 3.5.0-1.
- [ ] Sem loop de restart.
- [ ] `config.inc.php` preservado.

**Evidências**
- Saída do `ojs-upgrade`, logs, status.

---

### T-004 - Validar runtime, web e versão

**Título sugerido:** `[rjp-ojs][sprint-026] Validar container, web e versão 3.5.0-1`

**Escopo**
- `docker compose ps`, healthcheck, HTTP/HTTPS.
- Confirmar 3.5.0-1 por `version.xml`/UI.
- Verificar "Informações do sistema" (sem segredos expostos).

**Critérios de aceite**
- [ ] `ojs` ativo; `pgsql` healthy.
- [ ] HTTP/HTTPS respondem; login funcional.
- [ ] Versão 3.5.0-1 confirmada.
- [ ] Sem exposição de segredos na UI.

**Evidências**
- `docker compose ps`, `curl -I`, evidência de versão.

---

### T-005 - Validar conteúdo migrado e fluxos críticos

**Título sugerido:** `[rjp-ojs][sprint-026] Validar conteúdo migrado e operação do RJP/OJS em 3.5.0-1`

**Escopo**
- Amostragem de revistas, usuários, submissões, arquivos.
- Fluxos: home, login, submissão, revisão, publicação, DOI/depósito, PDF/galley,
  tarefas agendadas.
- Validar correções do patch (convites, sitemap, notificações).

**Critérios de aceite**
- [ ] Dados principais acessíveis.
- [ ] Arquivos públicos/privados acessíveis.
- [ ] Sem erros críticos.
- [ ] Fluxos críticos validados, incluindo os corrigidos no patch.

**Evidências**
- Checklist de amostragem e resultado.

---

### T-006 - Consolidar runbook e evidências

**Título sugerido:** `[rjp-ojs][sprint-026] Consolidar runbook e evidências da migração 3.5.0-1`

**Escopo**
- Atualizar o plano com status real, comandos e evidências.
- Registrar pendências (PHP 8.3; 3.5.0-2) e próximos passos.

**Critérios de aceite**
- [ ] Plano atualizado por tarefa.
- [ ] Runbook reproduzível.
- [ ] Evidências anexadas/referenciadas.

## 8. Riscos e mitigação

- **Iniciar sem backup.** Mitigação: T-001 obrigatória.
- **Drift de versão** em Dockerfile/compose/dotenv. Mitigação: unificar em T-002.
- **`base_url`/`SERVERNAME` divergente.** Mitigação: validar em T-004.
- **Regressão em convites/DOI/sitemap.** Mitigação: validar esses fluxos em T-005.
- **Plugins/tema da 3.5.0-0 incompatíveis com o patch.** Mitigação: validar e
  registrar bloqueios.
- **PHP 8.2 EOL** (a confirmar data na matriz oficial). Mitigação: registrar
  migração de PHP em sprint própria.
- **`docs/README.md` da tag pode faltar no raw.** Mitigação: confirmar no
  tarball oficial e `version.xml`.

## 9. Evidências a registrar

- [ ] Dump DB em `assets/bkp/rjp-ojs-db-ojs-3.5.0-1.sql` (+ arquivos/config).
- [ ] Log de build da 3.5.0-1.
- [ ] `php -v`, `nginx -t`, `php-fpm -t`.
- [ ] Saída do `ojs-upgrade`.
- [ ] `docker compose ps` e logs.
- [ ] Evidência de versão 3.5.0-1.
- [ ] Checklist de conteúdo migrado.
- [ ] Evidência dos fluxos críticos.

## 10. Definição de pronto (DoD)

- [ ] AC de todas as tarefas atendidos e evidências anexadas.
- [ ] OJS 3.5.0-1 confirmado; web e login funcionais.
- [ ] Conteúdo migrado validado; fluxos críticos verdes.
- [ ] Rollback documentado e testável.
- [ ] Pendências (PHP, 3.5.0-2) registradas como issues próprias.
- [ ] Issue de rastreio aberta antes da execução e fechada no commit final, com
  branch/worktree a partir de `develop` e bump de versão.
