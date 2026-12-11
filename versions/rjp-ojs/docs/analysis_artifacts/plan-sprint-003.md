# Plano Sprint 003 - rjp-ojs (Migração OJS 3.3.0-16/23 -> 3.3.0-17)

| Campo | Valor |
|---|---|
| **Data** | 2026-12-09 |
| **Versão** | 0.1.3 |
| **Status** | Proposto |
| **Subprojeto** | `versions/rjp-ojs` |
| **Issue de rastreio** | #13 (https://github.com/development-incolume/incolume.py.docker-ojs/issues/13) |
| **Sprint anterior** | Sprint 002 (`plan-sprint-002.md`, issue #11) |
| **Artefato base** | `versions/rjp-ojs/docs/analysis_artifacts/compatibilidade-ojs-3.3.0-17-php.md` |
| **Destino** | Migração completa para OJS 3.3.0-17, imagem Docker compatível/otimizada, conteúdo SGBD migrado |
| **Autor** | Ricardo **Brito** do Nascimento (britodfbr) <brito@incolume.com.br> |
| **Coautor** | Nefário OpenCode <dev@incolume.com.br> |

## 1. Objetivo

Migrar o `rjp-ojs` para OJS **3.3.0-17** (tag `3_3_0-17`, release 2024-02-23),
com imagem Docker compatível (PHP 8.2.36 + nginx), upgrade do banco/conteúdo
existente e validação de acesso web. Sucesso: container funcionando com OJS na
versão 3.3.0-17 e conteúdo totalmente migrado.

## 2. Premissas e restrições

- **Versão alvo OJS**: 3.3.0-17 (tag `3_3_0-17`), conforme
  `compatibilidade-ojs-3.3.0-17-php.md`.
- **PHP**: 8.2.36 / `php:8.2-fpm-alpine` (opção pragmática de curto prazo;
  manter; não usar 7.3-8.1; não usar 8.3+ na linha 3.3). EOL do PHP 8.2:
  2026-12-31 (planejar saída).
- **SGBD**: PostgreSQL 16-alpine (compose atual), driver `postgres`.
- **Fonte de conteúdo (migração in-place)**: volumes existentes em
  `versions/rjp-ojs/volumes/` (`pgdata`, `private`, `public`, `config`).
- **Sem upgrade fora da linha alvo**: não migrar para 3.4/3.5 nesta sprint.
- **Backup obrigatório antes do upgrade** (DB + arquivos + config). Sem backup
  validado, não iniciar T-003.
- **Não usar `OJS_CLI_INSTALL=1`** em instância já instalada.
- **Sem commit de segredos**: `.env` não versionado com credenciais reais.
- **Issue tracker**: 1 issue por demanda (#13 rastreia este plano).


## 2.1 Escopo de stack (sprint)

| Componente | Versão/valor | Observação |
|---|---|---|
| OJS (alvo) | 3.3.0-17 (tag `3_3_0-17`) | Origem: a confirmar |
| PHP (runtime) | 8.2.36 (`php:8.2-fpm-alpine`) | PHP 8.2.36 (pragmático para linha 3.3; EOL PHP 8.2 a confirmar na matriz oficial). |
| Alpine (base) | Alpine (base da imagem `php` oficial `-alpine`; versão exata a confirmar no build) | Confirmar tag/digest no build |
| Web server | nginx (Alpine) + php-fpm | Conforme stack do subprojeto |
| PostgreSQL | 16-alpine (`postgres:16-alpine`) | Driver: PostgreSQL (driver `pgsql`/`pdo_pgsql`) |
| Framework PHP | pkp-lib (framework OJS/PKP) + Laravel (versão conforme `lib/pkp/composer.lock` da tag alvo) + Smarty/templates (conforme linha) | Confirmar versões no `composer.lock` da tag OJS alvo |
| Plugins | Plugins padrão do OJS (tag alvo) + plugins locais `rjp-ojs` (validar compatibilidade na migração) | Sem upgrade fora da linha alvo |
| Node/build assets | Conforme toolchain da tag OJS alvo | Ver `package.json`/lock da tag |

## 3. Critério de sucesso (Sprint 003)

- [ ] Container `ojs` ativo e saudável com stack Docker.
- [ ] OJS instalado/migrado na versão **3.3.0-17** (`3_3_0-17`).
- [ ] Acesso web funcional (HTTP/HTTPS, login/tela inicial).
- [ ] Conteúdo SGBD existente totalmente migrado e acessível (DB + arquivos
  privados/públicos + config preservada).
- [ ] Imagem Docker construída com versão OJS/PHP compatível e otimizada, com
  medição antes/depois.

## 4. Estado atual observado (base para a migração)

| Artefato | Estado observado | Ação planejada |
|---|---|---|
| `Dockerfile` | `ARG OJS_VERSION` duplicado: `3_3_0-15` (estágio assets, linha ~24) e `3_3_0-23` (runtime, linha ~63) | Unificar para um único `ARG OJS_VERSION=3_3_0-17` coerente em assets e runtime |
| `docker-compose.yml` | `OJS_VERSION: ${OJS_VERSION:-3_3_0-23}`; imagem `incolume/rjp-ojs:${IMAGE_TAG:-0.10.0a4}` | Ajustar default para `3_3_0-17`; alinhar `IMAGE_TAG` ao versionamento do subprojeto |
| `dotenv` | `OJS_VERSION=3_3_0-23`, `IMAGE_TAG=0.10.0a4` | Ajustar para `3_3_0-17` e tag alinhada |
| `README.md` | Declara OJS `3_3_0-23` como default | Atualizar para `3.3.0-17` após migração validada |
| `pyproject.toml` | `version = "0.10.0a8"` | Bump de versão conforme regra do projeto (1 tarefa = 1 bump) ao implementar |
| Runtime | `php:8.2-fpm-alpine` (8.2.36), nginx 1.30, PostgreSQL 16 | Manter PHP 8.2.36; confirmar no build |
| Volumes locais | `volumes/pgdata`, `volumes/private`, `volumes/public`, `volumes/config` presentes | Tratar como upgrade de instância com dados (in-place) |

## 5. Sequência e execução paralela

### Trilha crítica

1. T-001 Backup/rollback.
2. T-002 Unificar versão e construir imagem OJS 3.3.0-17 + PHP 8.2.36.
3. T-003 Migração/upgrade sobre dados existentes (`ojs-upgrade`).
4. T-004 Validação runtime/web + versão instalada.
5. T-005 Validação de conteúdo SGBD/arquivos migrado.
6. T-006 Otimização de imagem (medição final antes/depois).
7. T-007 Consolidação de evidências e runbook.

### Paralelismo recomendado

- **Paralelo A:** T-001 (backup/rollback) || preparação dos ajustes de
  build/config da T-002 (sem aplicar no ambiente vivo) - merge/aplicação apenas
  após backup confirmado.
- **Paralelo B:** T-006 (preparação de otimizações Dockerfile/.dockerignore)
  pode iniciar após T-002, mas a medição final só após T-004/T-005.
- **Sequencial obrigatório:** T-003 depende de T-001 + T-002; T-004 depende de
  T-003; T-005 depende de T-004.

```text
T-001 backup/rollback ----\
                           +--> T-003 upgrade --> T-004 validação web/versão --> T-005 validação conteúdo --> T-006 medição final --> T-007
T-002 build 3.3.0-17 ------/                                                               ^
                                                                                           |
T-006 preparação otimização ----------------------------------------------------------------/
```

## 6. Tarefas detalhadas

### T-001 - Backup e plano de rollback

**Título sugerido:** `[rjp-ojs][sprint-003] Backup e rollback antes da migração para OJS 3.3.0-17`

**Escopo**
- **Realizar backup antes de iniciar** qualquer alteração/upgrade.
- Confirmar janela de manutenção e suspender escrita/cron durante upgrade.
- Backup do PostgreSQL (`pg_dump`) salvo em `assets/bkp/` (raiz do
  repositório), nomenclatura: `rjp-ojs-db-ojs-<ojs-version>.sql`
  (ex.: `assets/bkp/rjp-ojs-db-ojs-3.3.0-17.sql`).
- Cópia/backup de `volumes/private`, `volumes/public`,
  `volumes/config/config.inc.php` (e demais artefatos relevantes).
- Registrar procedimento de rollback (restore DB + restore volumes + voltar tag
  de imagem).

**Critérios de aceite**
- [ ] Dump PostgreSQL gerado em `assets/bkp/rjp-ojs-db-ojs-<ojs-version>.sql` e integridade verificada.
- [ ] Backup de arquivos/config concluído.
- [ ] Passos de rollback documentados e reproduzíveis.

**Evidências**
- Caminho do backup (`assets/bkp/...`), tamanho/hash (quando aplicável), data/hora.

---

### T-002 - Build da imagem OJS 3.3.0-17 (PHP 8.2.36)

**Título sugerido:** `[rjp-ojs][sprint-003] Build imagem OJS 3.3.0-17 com PHP 8.2.36-alpine`

**Escopo**
- Atualizar `Dockerfile`, `docker-compose.yml`, `dotenv` para OJS 3.3.0-17.
- Uniformizar `OJS_VERSION=3_3_0-17` (estágio assets + runtime + compose +
  dotenv). Remover duplicidade de `ARG OJS_VERSION`.
- Manter base `php:8.2-fpm-alpine` e nginx.
- Construir imagem (`--no-cache` recomendado na primeira validação).

**Critérios de aceite**
- [ ] Build concluído sem erro.
- [ ] Imagem contém OJS 3.3.0-17.
- [ ] `OJS_VERSION` consistente em Dockerfile/compose/dotenv.
- [ ] PHP 8.2.36/alpine confirmado no container.
- [ ] `nginx -t` e `php-fpm -t` OK.

**Evidências**
- Log de build, `docker image ls`, `docker compose exec ojs php -v`,
  verificação de versão OJS no container.

---

### T-003 - Executar migração/upgrade OJS (conteúdo SGBD)

**Título sugerido:** `[rjp-ojs][sprint-003] Executar upgrade OJS para 3.3.0-17 nos volumes existentes`

**Escopo**
- Subir stack com imagem nova apontando para volumes existentes.
- Garantir `OJS_CLI_INSTALL=0` (instância já instalada).
- Executar `ojs-upgrade` (wrapper de `php tools/upgrade.php upgrade`).
- Monitorar logs do upgrade e do container.

**Passos sugeridos (PowerShell, na raiz de `versions/rjp-ojs`)**
1. `docker compose up -d --build`
2. `docker compose exec ojs ojs-upgrade`
3. `docker compose logs --tail=200 ojs`

**Critérios de aceite**
- [ ] Upgrade conclui sem erro fatal.
- [ ] Schema/dados migrados para 3.3.0-17.
- [ ] Sem loop de restart no container.
- [ ] `config.inc.php` preservado (symlink/volume `volumes/config` intacto).

**Evidências**
- Saída do `ojs-upgrade`, logs, status dos containers.

---

### T-004 - Validar runtime, web e versão

**Título sugerido:** `[rjp-ojs][sprint-003] Validar container e acesso web no OJS 3.3.0-17`

**Escopo**
- Validar `docker compose ps`, healthcheck do `pgsql`, resposta HTTP/HTTPS.
- Confirmar versão OJS 3.3.0-17.

**Critérios de aceite**
- [ ] Container `ojs` ativo; `pgsql` healthy.
- [ ] `http://localhost:8081` e `https://localhost:1443` respondem.
- [ ] Login/tela inicial funcional.
- [ ] Versão reportada: 3.3.0-17.

**Evidências**
- `docker compose ps`, `curl -I`, evidência de versão (`dbscripts/xml/version.xml`
  ou tela/log de upgrade).

---

### T-005 - Validar conteúdo totalmente migrado

**Título sugerido:** `[rjp-ojs][sprint-003] Validar integridade do conteúdo migrado (SGBD + arquivos)`

**Escopo**
- Validar acesso aos dados existentes após upgrade (DB + arquivos).
- Conferir revistas, usuários, submissões/arquivos públicos/privados
  (amostragem representativa).
- Verificar integridade básica do SGBD (conexão, contagem de tabelas/objetos
  chave, ausência de erro crítico).

**Critérios de aceite**
- [ ] Dados principais acessíveis na interface.
- [ ] Arquivos públicos/privados acessíveis.
- [ ] Sem erros críticos de dados ausentes.
- [ ] SGBD acessível e consistente após upgrade.

**Evidências**
- Checklist de amostragem (entidades verificadas) e resultado; consultas de
  conferência (somente leitura) quando aplicável.

---

### T-006 - Otimizar imagem Docker

**Título sugerido:** `[rjp-ojs][sprint-003] Otimizar tamanho da imagem OJS 3.3.0-17`

**Escopo**
- Medir baseline antes/depois (`docker image ls`, `docker history`).
- Aplicar otimizações seguras e compatíveis:
  - reduzir camadas/repetição de `apk` onde seguro;
  - manter limpeza de cache/apks no mesmo layer;
  - revisar `.dockerignore` para reduzir contexto de build;
  - preservar dependências necessárias (ex.: `event-dispatcher` do PayPal, já
    tratado no `exclude.list`).
- Não remover arquivos exigidos em runtime/upgrade.

**Critérios de aceite**
- [ ] Tamanho antes/depois documentado.
- [ ] Runtime e upgrade não quebrados.
- [ ] Otimizações registradas.

**Evidências**
- `docker image ls`, `docker history`, tabela comparativa.

---

### T-007 - Consolidar runbook e evidências

**Título sugerido:** `[rjp-ojs][sprint-003] Consolidar runbook e evidências da migração 3.3.0-17`

**Escopo**
- Atualizar este plano com status real, comandos executados e evidências.
- Registrar pendências/bloqueios e decisão de próximos passos (ex.: 3.3.0-23/24).

**Critérios de aceite**
- [ ] Plano atualizado com status por tarefa.
- [ ] Runbook reproduzível.
- [ ] Evidências anexadas/referenciadas.

## 7. Runbook mínimo (rascunho)

```powershell
# executar em: versions/rjp-ojs
# 0) Backup (obrigatório) - ajustar nomes de container/serviço conforme ambiente
docker compose -f versions/rjp-ojs/docker-compose.yml exec -T pgsql pg_dump -U $env:POSTGRES_USER $env:POSTGRES_DB > assets/bkp/rjp-ojs-db-ojs-3.3.0-17.sql

# 1) Build
docker compose build --no-cache ojs

# 2) Subir
docker compose up -d

# 3) Confirmar runtime
docker compose exec ojs php -v
docker compose exec ojs nginx -t
docker compose exec ojs php-fpm -t

# 4) Upgrade (instância já instalada; NÃO usar OJS_CLI_INSTALL=1)
docker compose exec ojs ojs-upgrade

# 5) Validar
docker compose ps
docker compose logs --tail=200 ojs
curl -I http://localhost:8081
curl -k -I https://localhost:1443
```

> Observações: validar nomes reais de serviços/volumes, credenciais e caminho de
> backup antes de executar. Não sobrescrever backups existentes. O OJS pode
> redirecionar HTTP para HTTPS conforme `base_url`/`force_ssl`.

## 8. Riscos

- **Iniciar sem backup (risco de perda de dados).** Mitigação obrigatória:
  realizar backup antes de iniciar e salvar em `assets/bkp/` (raiz do
  repositório) com nomenclatura `rjp-ojs-db-ojs-<ojs-version>.sql`
  (ex.: `assets/bkp/rjp-ojs-db-ojs-3.3.0-17.sql`), além de cópia de
  `volumes/private`, `volumes/public` e `volumes/config/config.inc.php`.
- Upgrade sobre volumes existentes sem backup válido (risco de perda de dados).
- Drift de versão (`3_3_0-15`/`3_3_0-23`/`3_3_0-17`) causar build/upgrade
  inconsistente se não unificar todos os pontos.
- `base_url`/`SERVERNAME` divergente causando erro de host ("not allowed").
- CVE-2024-56525 (XXE) permanece em 3.3.0-17 (afeta `< 3.3.0-21`); migração
  reduz outros riscos, mas não elimina esse.
- PHP 8.2 EOL em 2026-12-31; risco de exposição após a data.
- Incompatibilidade de plugins/tema/locales no conjunto real.
- CRLF em scripts de entrypoint (issue conhecida #7) quebrando startup.
- Otimização de imagem pode remover arquivo necessário se `exclude.list`/camadas
  forem alterados sem validação.

## 9. Fora de escopo

- Migração para OJS 3.4/3.5.
- Troca de PostgreSQL por outro SGBD.
- Correção do CVE-2024-56525 sem salto para release que contenha fix (>= 3.3.0-21).
- Hardening completo de produção (WAF, TLS gerenciado, observabilidade).

## 10. Evidências esperadas (checklist)

- [ ] Backup DB + arquivos/config com caminho e data.
- [ ] Log de build da imagem 3.3.0-17.
- [ ] Saída de `php -v`, `nginx -t`, `php-fpm -t`.
- [ ] Saída do `ojs-upgrade`.
- [ ] `docker compose ps` e logs pós-upgrade.
- [ ] Evidência de versão 3.3.0-17.
- [ ] Checklist de amostragem de conteúdo migrado.
- [ ] Tabela de tamanho da imagem antes/depois.

## 11. Pendências de governança

- Não há `AGENTS.md` na raiz do repositório nem em `versions/rjp-ojs` na data
  deste plano (lacuna registrada; regras seguidas pelo AGENTS do perfil).
- Antes de implementar: abrir/confirmar issue de execução, criar branch/worktree
  a partir da branch de integração (`develop`), e aplicar bump de versão
  conforme regra do projeto.
- PR somente para `main`/`master`; integração em `develop` por merge local
  `--no-ff` após QA verde.
