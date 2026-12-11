# Plano Sprint 024 - rjp-ojs (Migração OJS 3.4.0-11 -> 3.4.0-12)

| Campo | Valor |
|---|---|
| **Data** | 2026-12-11 |
| **Versão** | 0.1.3 |
| **Status** | Proposto |
| **Subprojeto** | `versions/rjp-ojs` |
| **Issue de rastreio** | #45 (https://github.com/development-incolume/incolume.py.docker-ojs/issues/45) |
| **Sprint anterior** | Sprint 023 (`plan-sprint-023.md`) |
| **Artefato base** | `versions/rjp-ojs/docs/analysis_artifacts/compatibilidade-ojs-3.4.0-12-php.md` |
| **Destino** | Migração incremental para OJS 3.4.0-12 (tag `3_4_0-12`), imagem otimizada e RJP/OJS validado |
| **Autor** | Ricardo **Brito** do Nascimento (britodfbr) <brito@incolume.com.br> |
| **Coautor** | Nefário OpenCode <dev@incolume.com.br> |

## 1. Objetivo

Migrar o `rjp-ojs` de OJS **3.4.0-11** para OJS **3.4.0-12** (tag `3_4_0-12`,
release `3.4.0.12` de 2026-10-30), release com correções de segurança e controle
de acesso. Sucesso: container funcionando com 3.4.0-12, conteúdo migrado, RJP/OJS
operando nos fluxos críticos e imagem otimizada.

## 2. Premissas e restrições

- **Pré-condição:** Sprint 023 (3.4.0-10 -> 3.4.0-11) concluída e validada.
  Migração versão a versão, conforme regra PKP
  (<https://docs.pkp.sfu.ca/dev/upgrade-guide/en/>).
- **Versão alvo:** OJS **3.4.0-12** (tag `3_4_0-12`). Não avançar para outra
  release fora da linha alvo nesta sprint.
- **PHP:** mínimo `8.0.2`; runtime `php:8.2-fpm-alpine` (8.2.36) mantido.
  8.3+ não validado — não usar.
- **SGBD:** PostgreSQL 16-alpine, driver `postgres`.
- **Fonte de conteúdo (in-place):** `volumes/pgdata`, `volumes/private`,
  `volumes/public`, `volumes/config`.
- **Sem upgrade fora da linha alvo.**
- **Backup obrigatório antes do upgrade.** Sem backup validado, não iniciar T-003.
- **Não usar `OJS_CLI_INSTALL=1`** em instância já instalada.
- **Sem commit de segredos.**


## 2.1 Escopo de stack (sprint)

| Componente | Versão/valor | Observação |
|---|---|---|
| OJS (alvo) | 3.4.0-12 (tag `3_4_0-12`) | Origem: 3.4.0-11 |
| PHP (runtime) | 8.2.36 (`php:8.2-fpm-alpine`) | PHP 8.2.36 (conservador; linha 3.3/3.4). Não usar 8.3 na linha 3.4 sem validação oficial. |
| Alpine (base) | Alpine (base da imagem `php` oficial `-alpine`; versão exata a confirmar no build) | Confirmar tag/digest no build |
| Web server | nginx (Alpine) + php-fpm | Conforme stack do subprojeto |
| PostgreSQL | 16-alpine (`postgres:16-alpine`) | Driver: PostgreSQL (driver `pgsql`/`pdo_pgsql`) |
| Framework PHP | pkp-lib (framework OJS/PKP) + Laravel (versão conforme `lib/pkp/composer.lock` da tag alvo) + Smarty/templates (conforme linha) | Confirmar versões no `composer.lock` da tag OJS alvo |
| Plugins | Plugins padrão do OJS (tag alvo) + plugins locais `rjp-ojs` (validar compatibilidade na migração) | Sem upgrade fora da linha alvo |
| Node/build assets | Conforme toolchain da tag OJS alvo | Ver `package.json`/lock da tag |

## 3. Critério de sucesso

- [ ] Container `ojs` ativo e saudável.
- [ ] OJS migrado para **3.4.0-12** (`3_4_0-12`), confirmado por `version.xml`/UI.
- [ ] PHP 8.2.36 mantido e mínimo 8.0.2 atendido.
- [ ] Acesso web funcional.
- [ ] Conteúdo migrado e acessível.
- [ ] RJP/OJS operando nos fluxos críticos validados.
- [ ] Imagem otimizada com medição antes/depois.

## 4. Estado atual observado (base para a migração)

> Estado conforme artefato base (corte 2026-12-08); pode mudar até a execução.

| Artefato | Estado observado | Ação planejada |
|---|---|---|
| `Dockerfile` | `ARG OJS_VERSION=3_3_0-15` (assets) e `3_3_0-23` (runtime) | Unificar em `OJS_VERSION=3_4_0-12` |
| `docker-compose.yml` / `dotenv` | default `3_3_0-23` | Ajustar para `3_4_0-12`; alinhar `IMAGE_TAG` |
| Runtime | `php:8.2-fpm-alpine` (8.2.36) | Manter; confirmar no build |
| DB/volumes | PostgreSQL 16; volumes existentes | Upgrade in-place com backup obrigatório |
| `pyproject.toml` (rjp-ojs) | Versão do subprojeto existente | Bump conforme regra |

## 5. Motivadores técnicos (3.4.0-12)

- **Correções de segurança e controle de acesso:** validação de `userGroupId` de
  reviewer (#13482), merge de usuários admin (#13494), API de usuários (#13438),
  desabilitação de `isEvalSupported` no pdf.js (**CVE-2024-4367**, #13616),
  escapes (#13621/#13623).
- **Motivo forte para sair da 3.4.0-11:** inclui o fix do CVE-2024-4367
  (pdf.js) e o controle de acesso de reviewer.
- **Linha 3.4 consolidada:** Laravel 9, Flysystem 3, DBAL 3, Guzzle 7,
  Symfony Mailer 6, locales `en_US` -> `en`, formatos de data.
- **PHP mínimo 8.0.2**; 8.2.x recomendado.

## 6. Sequência e execução paralela

### Trilha crítica

1. T-001 Backup/rollback.
2. T-002 Ajuste de versão e build 3.4.0-12 (PHP 8.2.36).
3. T-003 Migração/upgrade.
4. T-004 Validação runtime/web/versão.
5. T-005 Validação de conteúdo e fluxos (inclui CVE-2024-4367 e acesso).
6. T-006 Otimização de imagem.
7. T-007 Consolidação de evidências.

### Paralelismo recomendado

- **Paralelo A:** T-001 (backup) || preparação de build T-002.
- **Paralelo B:** preparação de otimização (T-006) após T-002; medição final só
  após T-004/T-005.
- **Sequencial:** T-003 depende de T-001+T-002; T-004 de T-003; T-005 de T-004.

```text
T-001 backup/rollback ----\
                           +--> T-003 upgrade --> T-004 --> T-005 --> T-006 --> T-007
T-002 build 3.4.0-12 -----/                       ^
                                                  |
T-006 preparação otimização -----------------------/
```

## 7. Tarefas detalhadas

### T-001 - Backup e plano de rollback

**Título sugerido:** `[rjp-ojs][sprint-024] Backup e rollback antes da migração 3.4.0-11 -> 3.4.0-12`

**Escopo**
- `pg_dump` em `assets/bkp/rjp-ojs-db-ojs-3.4.0-12.sql`.
- Cópia de `volumes/private`, `volumes/public`, `volumes/config/config.inc.php`.
- Suspender escrita/cron; documentar rollback.

**Critérios de aceite**
- [ ] Dump em `assets/bkp/rjp-ojs-db-ojs-3.4.0-12.sql` verificado.
- [ ] Backup de arquivos/config concluído.
- [ ] Rollback documentado e reproduzível.

**Evidências**
- Caminho/tamanho/hash, data/hora.

---

### T-002 - Ajuste de versão e build OJS 3.4.0-12 (PHP 8.2.36)

**Título sugerido:** `[rjp-ojs][sprint-024] Build OJS 3.4.0-12 com PHP 8.2.36`

**Escopo**
- Unificar `OJS_VERSION=3_4_0-12` em Dockerfile/compose/dotenv.
- Manter `php:8.2-fpm-alpine` (8.2.36).
- Construir imagem (`--no-cache` na primeira validação).

**Critérios de aceite**
- [ ] Build sem erro.
- [ ] Imagem contém OJS 3.4.0-12.
- [ ] `OJS_VERSION` consistente.
- [ ] PHP 8.2.36 confirmado; `nginx -t`/`php-fpm -t` OK.

**Evidências**
- Log de build, `docker image ls`, `php -v`.

---

### T-003 - Executar migração/upgrade OJS (conteúdo SGBD)

**Título sugerido:** `[rjp-ojs][sprint-024] Executar upgrade OJS para 3.4.0-12 nos volumes existentes`

**Escopo**
- Subir stack sobre volumes existentes; `OJS_CLI_INSTALL=0`.
- Executar `ojs-upgrade`; monitorar logs.

**Critérios de aceite**
- [ ] Upgrade conclui sem erro fatal.
- [ ] Schema/dados migrados para 3.4.0-12.
- [ ] Sem loop de restart.
- [ ] `config.inc.php` preservado.

**Evidências**
- Saída do `ojs-upgrade`, logs, status.

---

### T-004 - Validar runtime, web e versão

**Título sugerido:** `[rjp-ojs][sprint-024] Validar container e acesso web no OJS 3.4.0-12`

**Escopo**
- `docker compose ps`, healthcheck `pgsql`, HTTP/HTTPS.
- Confirmar versão 3.4.0-12.

**Critérios de aceite**
- [ ] Container ativo; `pgsql` healthy.
- [ ] `http://localhost:8081` e `https://localhost:1443` respondem.
- [ ] Login funcional.
- [ ] Versão reportada: 3.4.0-12.

**Evidências**
- `docker compose ps`, `curl -I`, evidência de versão.

---

### T-005 - Validar conteúdo migrado e RJP/OJS funcionando

**Título sugerido:** `[rjp-ojs][sprint-024] Validar integridade e operação do RJP/OJS`

**Escopo**
- Validar dados pós-upgrade; fluxos críticos.
- Validar segurança: `userGroupId` de reviewer (#13482), merge de usuários
  (#13494), API de usuários (#13438), PDF viewer sem `isEvalSupported`
  (CVE-2024-4367, #13616), escapes (#13621/#13623).

**Critérios de aceite**
- [ ] Dados principais acessíveis.
- [ ] Arquivos públicos/privados acessíveis.
- [ ] Controle de acesso de reviewer e PDF viewer validados.
- [ ] Sem erros críticos.
- [ ] RJP/OJS funcionando nos fluxos validados.

**Evidências**
- Checklist de amostragem, testes de segurança, logs.

---

### T-006 - Otimizar imagem Docker

**Título sugerido:** `[rjp-ojs][sprint-024] Otimizar tamanho da imagem OJS 3.4.0-12`

**Escopo**
- Medir antes/depois; reduzir camadas; revisar `.dockerignore`; preservar
  runtime/upgrade.

**Critérios de aceite**
- [ ] Tamanho antes/depois documentado.
- [ ] Imagem otimizada.
- [ ] Runtime/upgrade não quebrados.

**Evidências**
- `docker image ls`, `docker history`, tabela comparativa.

---

### T-007 - Consolidar runbook e evidências

**Título sugerido:** `[rjp-ojs][sprint-024] Consolidar runbook e evidências da migração 3.4.0-12`

**Escopo**
- Atualizar plano com status/evidências; registrar próximos passos (avaliação de
  nova release da linha 3.4 ou 3.5 LTS em projeto dedicado).

**Critérios de aceite**
- [ ] Plano atualizado por tarefa.
- [ ] Runbook reproduzível.
- [ ] Evidências referenciadas.

## 8. Riscos e mitigação

| Risco | Mitigação |
|---|---|
| Iniciar sem backup | Backup obrigatório em `assets/bkp/` antes de T-003 |
| Drift de versão | Unificar em `3_4_0-12` |
| `base_url`/`SERVERNAME` divergente | Revisar `allowed_hosts`/`base_url` |
| PHP < 8.0.2 | Manter 8.2.36 |
| Regressão no controle de acesso de reviewer | Validar em T-005 |
| PDF viewer pdf.js (CVE-2024-4367) | Validar viewer com `isEvalSupported` desabilitado |
| Plugins/tema incompatíveis | Validar em T-005 |
| CRLF em entrypoint | Validar startup |
| Otimização remover arquivo necessário | Não alterar `exclude.list` sem validação |

## 9. Evidências a registrar

- [ ] Backup DB em `assets/bkp/rjp-ojs-db-ojs-3.4.0-12.sql` + arquivos/config.
- [ ] Log de build 3.4.0-12.
- [ ] `php -v`, `nginx -t`, `php-fpm -t`.
- [ ] Saída do `ojs-upgrade`.
- [ ] `docker compose ps` e logs pós-upgrade.
- [ ] Evidência de versão 3.4.0-12.
- [ ] Checklist de amostragem + testes de segurança (reviewer/PDF).
- [ ] Tabela de tamanho da imagem antes/depois.

## 10. Definição de pronto (DoD)

- [ ] Container `ojs` saudável em OJS 3.4.0-12 com PHP 8.2.36.
- [ ] Conteúdo migrado e acessível; fluxos críticos e itens de segurança validados.
- [ ] Imagem otimizada com medição antes/depois.
- [ ] Runbook e evidências consolidados.
- [ ] Issue de rastreio criada e encerrada com `Closes #<id>`.
