# Plano Sprint 030 - rjp-ojs (Migração OJS 3.5.0-4 -> 3.5.0-5)

| Campo | Valor |
|---|---|
| **Data** | 2026-12-11 |
| **Versão** | 0.1.5 |
| **Status** | Proposto |
| **Subprojeto** | `versions/rjp-ojs` |
| **Issue de rastreio** | #51 (https://github.com/development-incolume/incolume.py.docker-ojs/issues/51) |
| **Sprint anterior** | Sprint 029 (`plan-sprint-029.md`, migração OJS 3.5.0-3 -> 3.5.0-4) |
| **Artefato base** | `versions/rjp-ojs/docs/analysis_artifacts/compatibilidade-ojs-3.5.0-5-php.md` |
| **Destino** | Migração completa de OJS **3.5.0-4** para OJS **3.5.0-5** (tag `3_5_0-5`), imagem Docker compatível, banco/conteúdo migrados, RJP/OJS operando com sucesso |
| **Autor** | Ricardo **Brito** do Nascimento (britodfbr) <brito@incolume.com.br> |
| **Coautor** | Nefário OpenCode <dev@incolume.com.br> |

## 1. Objetivo

Migrar o `rjp-ojs` de OJS **3.5.0-4** para OJS **3.5.0-5** (tag `3_5_0-5`,
release `3.5.0.5`, 2026-06-30) — release com correções de scheduler, DOI,
convites, API keys, validações, locale e sugestão de revisor, além de hardening
(entropia de API keys #12951, XXE #12977, validações). Sucesso: container com OJS
3.5.0-5, conteúdo SGBD/arquivos migrado, RJP/OJS operando com sucesso.

> **Sequenciamento:** a migração seguinte, **3.5.0-5 -> 3.5.0-6**, já possui
> plano de migração registrado em `plan-sprint-031.md`. Esta sprint **não** cobre 3.5.0-6;
> não duplicar a etapa final da linha 3.5 aqui.

## 2. Premissas e restrições

- **Pré-condição:** Sprint 029 (3.5.0-4) concluída e validada.
  Migração **versão a versão**, conforme regra PKP.
- **Versão alvo OJS:** 3.5.0-5 (tag `3_5_0-5`), conforme
  `compatibilidade-ojs-3.5.0-5-php.md`.
- **Fonte de verdade:** `dbscripts/xml/version.xml` e
  `lib/pkp/composer.json` da tag `3_5_0-5`; release notes da linha 3.5.
- **PHP (matriz do artefato):** mínimo 8.2 (`^8.2`); 8.3 recomendado; 8.4
  esperado por constraint, validar em homologação; < 8.2 incompatível.
- **Decisão de PHP nesta sprint:** usar `php:8.3-fpm-alpine` (8.3.x), recomendado pela linha 3.5; mínimo 8.2
  suportado; migração de PHP em sprint própria (a confirmar/registrar).
- **Laravel:** 12.x nesta release (a partir de 3.5.0-5; 3.5.0-4 era 11.x) —
  validar runtime e extensões.
- **SGBD:** PostgreSQL 16-alpine.
- **Conteúdo:** volumes existentes — upgrade in-place com dados.
- **Sem upgrade fora da linha alvo:** não pular para 3.5.0-6 nesta sprint.
- **Backup obrigatório antes do upgrade.** Sem backup validado, não iniciar T-003.
- **Não usar `OJS_CLI_INSTALL=1`** em instância já instalada.
- **Sem commit de segredos.**
- **Issue tracker:** 1 tarefa = 1 issue, conforme `AGENTS.md`.


## 2.1 Escopo de stack (sprint)

| Componente | Versão/valor | Observação |
|---|---|---|
| OJS (alvo) | 3.5.0-5 (tag `3_5_0-5`) | Origem: 3.5.0-4 |
| PHP (runtime) | 8.3.x (`php:8.3-fpm-alpine`) — alvo recomendado; 8.4 validar conforme artefato | Linha 3.5: mínimo 8.2, recomendado 8.3, 8.4 validar (conforme artefato de compatibilidade). |
| Alpine (base) | Alpine (base da imagem `php` oficial `-alpine`; versão exata a confirmar no build) | Confirmar tag/digest no build |
| Web server | nginx (Alpine) + php-fpm | Conforme stack do subprojeto |
| PostgreSQL | 16-alpine (`postgres:16-alpine`) | Driver: PostgreSQL (driver `pgsql`/`pdo_pgsql`) |
| Framework PHP | pkp-lib (framework OJS/PKP) + Laravel (versão conforme `lib/pkp/composer.lock` da tag alvo) + Smarty/templates (conforme linha) | Confirmar versões no `composer.lock` da tag OJS alvo |
| Plugins | Plugins padrão do OJS (tag alvo) + plugins locais `rjp-ojs` (validar compatibilidade na migração) | Sem upgrade fora da linha alvo |
| Node/build assets | Conforme toolchain da tag OJS alvo | Ver `package.json`/lock da tag |

## 3. Critério de sucesso (Sprint 030)

- [ ] Container `ojs` ativo e saudável.
- [ ] OJS migrado para **3.5.0-5** (confirmado por `version.xml`).
- [ ] Acesso web funcional (HTTP/HTTPS, login).
- [ ] Conteúdo SGBD/arquivos preservado e acessível.
- [ ] Fluxos críticos validados (home, login, submissão, revisão, publicação,
  DOI, convites, API keys, sugestão de revisor, PDF/galley, scheduler/jobs).
- [ ] Hardening verificado (entropia de API keys, rejeição de XXE, validações).

## 4. Estado atual observado (base para a migração)

> Reflete o estado registrado no artefato (data de corte 2026-12-08). Reconferir
> antes de executar; resolver drift de `OJS_VERSION` em T-002.

| Artefato | Estado observado (artefato) | Ação planejada |
|---|---|---|
| `Dockerfile` | `ARG` inconsistente (`3_3_0-15` assets, `3_3_0-23` runtime) | Unificar em `3_5_0-5` |
| `docker-compose.yml` / `dotenv` | default `3_3_0-23` | Ajustar para `3_5_0-5`; alinhar `IMAGE_TAG` |
| Runtime | `php:8.3-fpm-alpine` (8.3.x) | PHP 8.3.x recomendado (linha 3.5); mínimo 8.2 |
| DB/volumes | PostgreSQL 16; volumes existentes | Upgrade in-place com dados |
| `pyproject.toml` (rjp-ojs) | versão do subprojeto (a confirmar) | Bump conforme regra (1 tarefa = 1 bump) |
| `config.inc.php` | linha 3.5 (ajustado na sprint 025) | Preservar; validar contra template 3.5.0-5 |

## 5. Motivadores técnicos (3.5.0-5)

- **Scheduler:** correções no agendamento de tarefas — validar jobs/cron.
- **DOI, convites, API keys e validações:** correções funcionais — validar
  depósito/consulta de DOI, convites e chaves de API.
- **Locale e sugestão de revisor:** validar idiomas e busca de revisor.
- **Hardening:** entropia de API keys (#12951), XXE (#12977) e validações —
  verificar rejeição de XML externo e geração/rotação de API keys.
- **Laravel 12.x** nesta release (salto de 11.x) — validar runtime.
- **Manutenção da linha 3.5 LTS:** próxima e última etapa já planejada
  (`plan-sprint-031.md`, migração 3.5.0-5 -> 3.5.0-6).

## 6. Sequência e execução paralela

### Trilha crítica

1. T-001 Backup/rollback.
2. T-002 Ajustar versão e construir imagem OJS 3.5.0-5.
3. T-003 Executar upgrade.
4. T-004 Validar runtime/web/versão.
5. T-005 Validar conteúdo e fluxos críticos (scheduler, DOI, API keys,
   sugestão de revisor, hardening).
6. T-006 Consolidar evidências e runbook.

### Paralelismo

- **Paralelo A:** T-001 || preparação dos ajustes de build da T-002 (sem aplicar
  antes do backup).
- **Sequencial obrigatório:** T-003 depende de T-001 + T-002; T-004 depende de
  T-003; T-005 depende de T-004; T-006 ao final.

```text
T-001 backup ----\
                  +--> T-003 upgrade --> T-004 validação web/versão --> T-005 conteúdo/RJP --> T-006
T-002 build -----/
```

## 7. Tarefas detalhadas

### T-001 - Backup e plano de rollback

**Título sugerido:** `[rjp-ojs][sprint-030] Backup e rollback antes da migração para OJS 3.5.0-5`

**Escopo**
- Backup antes de iniciar; suspender escrita/cron.
- Dump em `assets/bkp/rjp-ojs-db-ojs-3.5.0-5.sql`.
- Copiar `volumes/db`, `private`, `public`, `config/config.inc.php`.
- Documentar rollback.

**Critérios de aceite**
- [ ] Dump gerado e integridade verificada.
- [ ] Backup de arquivos/config concluído.
- [ ] Rollback documentado e reproduzível.

**Evidências**
- Caminho, tamanho/hash, data/hora.

---

### T-002 - Build da imagem OJS 3.5.0-5 (PHP 8.3.x)

**Título sugerido:** `[rjp-ojs][sprint-030] Build imagem OJS 3.5.0-5 com PHP 8.3.x-alpine`

**Escopo**
- Unificar `OJS_VERSION=3_5_0-5` em Dockerfile/compose/dotenv.
- Usar `php:8.3-fpm-alpine` e nginx.
- Build `--no-cache` na primeira validação.
- Validar runtime com Laravel 12.x (dependências do composer da tag).

**Critérios de aceite**
- [ ] Build concluído sem erro.
- [ ] Imagem contém OJS 3.5.0-5.
- [ ] `OJS_VERSION` consistente.
- [ ] PHP 8.3.x/alpine confirmado.
- [ ] `nginx -t` e `php-fpm -t` OK.
- [ ] Dependências do composer (Laravel 12.x) instaladas sem conflito.

**Evidências**
- Log de build, `docker image ls`, `php -v`, `version.xml`, log do composer.

---

### T-003 - Executar migração/upgrade OJS

**Título sugerido:** `[rjp-ojs][sprint-030] Executar upgrade OJS 3.5.0-4 -> 3.5.0-5`

**Escopo**
- Subir stack com imagem nova sobre volumes existentes.
- Garantir `OJS_CLI_INSTALL=0`.
- Executar `ojs-upgrade`; monitorar logs.

**Critérios de aceite**
- [ ] Upgrade conclui sem erro fatal.
- [ ] Schema/dados migrados para 3.5.0-5.
- [ ] Sem loop de restart.
- [ ] `config.inc.php` preservado.

**Evidências**
- Saída do `ojs-upgrade`, logs, status.

---

### T-004 - Validar runtime, web e versão

**Título sugerido:** `[rjp-ojs][sprint-030] Validar container, web e versão 3.5.0-5`

**Escopo**
- `docker compose ps`, healthcheck, HTTP/HTTPS.
- Confirmar 3.5.0-5 por `version.xml`/UI.
- Verificar "Informações do sistema" (sem segredos expostos).

**Critérios de aceite**
- [ ] `ojs` ativo; `pgsql` healthy.
- [ ] HTTP/HTTPS respondem; login funcional.
- [ ] Versão 3.5.0-5 confirmada.
- [ ] Sem exposição de segredos na UI.

**Evidências**
- `docker compose ps`, `curl -I`, evidência de versão.

---

### T-005 - Validar conteúdo migrado e fluxos críticos

**Título sugerido:** `[rjp-ojs][sprint-030] Validar conteúdo e fluxos críticos (scheduler, DOI, API keys, hardening)`

**Escopo**
- Amostragem de revistas, usuários, submissões, arquivos.
- Fluxos: home, login, submissão, revisão, publicação, PDF/galley,
  tarefas agendadas/scheduler.
- Validar **DOI**, **convites**, **API keys** (geração/rotação e entropia
  #12951), **sugestão de revisor**, **locale** e **validações**.
- Verificar **XXE** (#12977): rejeição de entidades externas em XML.
- Validar renderização de templates pós-Laravel 12.

**Critérios de aceite**
- [ ] Dados principais acessíveis.
- [ ] Arquivos públicos/privados acessíveis.
- [ ] Scheduler/jobs executam sem erro.
- [ ] DOI/convites/API keys/sugestão de revisor funcionais (amostra).
- [ ] Rejeição de XXE confirmada.
- [ ] Templates renderizam sem erro.
- [ ] Fluxos críticos validados.

**Evidências**
- Checklist de amostragem e resultado; notas de scheduler/DOI/API keys/XXE.

---

### T-006 - Consolidar runbook e evidências

**Título sugerido:** `[rjp-ojs][sprint-030] Consolidar runbook e evidências da migração 3.5.0-5`

**Escopo**
- Atualizar o plano com status real, comandos e evidências.
- Registrar pendências (PHP 8.3) e encaminhar para a etapa final já planejada
  (migração 3.5.0-6 em `plan-sprint-031.md`; atualização de PHP em `plan-sprint-032.md`).

**Critérios de aceite**
- [ ] Plano atualizado por tarefa.
- [ ] Runbook reproduzível.
- [ ] Evidências anexadas/referenciadas.
- [ ] Encaminhamento para 3.5.0-6 registrado.

## 8. Riscos e mitigação

- **Iniciar sem backup.** Mitigação: T-001 obrigatória.
- **Laravel 11 -> 12** causando quebra de runtime/dependências. Mitigação:
  validar build/composer em T-002 e templates em T-005.
- **Scheduler/jobs falhando.** Mitigação: validar agendamento e execução em T-005.
- **API keys/XXE** com hardening incompleto. Mitigação: verificar entropia e
  rejeição de XXE em T-005.
- **Drift de versão** em Dockerfile/compose/dotenv. Mitigação: unificar em T-002.
- **`base_url`/`SERVERNAME` divergente.** Mitigação: validar em T-004.
- **Plugins/tema do RJP** incompatíveis. Mitigação: validar e registrar bloqueios.
- **PHP 8.2 EOL** (a confirmar data na matriz oficial). Mitigação: registrar
  migração de PHP em sprint própria.
- **`docs/README.md` da tag pode faltar no raw.** Mitigação: confirmar no
  tarball oficial e `version.xml`.
- **Duplicação com 3.5.0-6.** Mitigação: respeitar o limite desta sprint; a
  migração 3.5.0-6 é do `plan-sprint-031.md` (o `plan-sprint-032.md` trata atualização de PHP 8.4->8.6, escopo distinto).

## 9. Evidências a registrar

- [ ] Dump DB em `assets/bkp/rjp-ojs-db-ojs-3.5.0-5.sql` (+ arquivos/config).
- [ ] Log de build da 3.5.0-5 (incluindo composer/Laravel 12).
- [ ] `php -v`, `nginx -t`, `php-fpm -t`.
- [ ] Saída do `ojs-upgrade`.
- [ ] `docker compose ps` e logs.
- [ ] Evidência de versão 3.5.0-5.
- [ ] Checklist de conteúdo migrado.
- [ ] Evidências de scheduler/DOI/API keys/XXE.
- [ ] Evidência dos fluxos críticos.

## 10. Definição de pronto (DoD)

- [ ] AC de todas as tarefas atendidos e evidências anexadas.
- [ ] OJS 3.5.0-5 confirmado; web e login funcionais.
- [ ] Conteúdo migrado validado; scheduler/DOI/API keys/XXE verificados.
- [ ] Rollback documentado e testável.
- [ ] Pendências (PHP 8.3) registradas como issues próprias.
- [ ] Encaminhamento para migração 3.5.0-6 (`plan-sprint-031.md`) confirmado, sem
  duplicar a etapa final.
- [ ] Issue de rastreio aberta antes da execução e fechada no commit final, com
  branch/worktree a partir de `develop` e bump de versão.
