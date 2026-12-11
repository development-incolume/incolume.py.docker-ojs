# Plano Sprint 006 - rjp-ojs (Migração OJS 3.3.0-19 -> 3.3.0-20)

| Campo | Valor |
|---|---|
| **Data** | 2026-12-10 |
| **Versão** | 0.1.3 |
| **Status** | Proposto |
| **Subprojeto** | `versions/rjp-ojs` |
| **Issue de rastreio** | #21 (https://github.com/development-incolume/incolume.py.docker-ojs/issues/21) |
| **Sprint anterior** | Sprint 005 (`plan-sprint-005.md`, issue #20) |
| **Artefato base** | `versions/rjp-ojs/docs/analysis_artifacts/compatibilidade-ojs-3.3.0-20-php.md` |
| **Destino** | Migração completa para OJS 3.3.0-20, imagem Docker otimizada (menor tamanho possível), aplicação migrada e RJP/OJS funcionando com sucesso |
| **Autor** | Ricardo **Brito** do Nascimento (britodfbr) <brito@incolume.com.br> |
| **Coautor** | Nefário OpenCode <dev@incolume.com.br> |

## 1. Objetivo

Migrar o `rjp-ojs` de OJS **3.3.0-19** para OJS **3.3.0-20** (tag `3_3_0-20`,
release 2024-11-29), com imagem Docker compatível (PHP 8.2.36 + nginx), upgrade
do banco/conteúdo existente e validação de acesso web. Sucesso: container
funcionando com OJS na versão 3.3.0-20, conteúdo totalmente migrado, RJP/OJS
operando com sucesso e imagem Docker otimizada ao menor tamanho possível sem
quebra de runtime/upgrade.

## 2. Premissas e restrições

- **Pré-condição:** Sprint 005 (3.3.0-18 -> 3.3.0-19) concluída e validada.
  Migração versão a versão, conforme regra PKP
  (<https://docs.pkp.sfu.ca/dev/upgrade-guide/en/>).
- **Versão alvo OJS**: 3.3.0-20 (tag `3_3_0-20`), conforme
  `compatibilidade-ojs-3.3.0-20-php.md`.
- **Fonte de verdade da versão:** usar `dbscripts/xml/version.xml` e release
  notes; o `docs/README.md` da tag `3_3_0-20` upstream está inconsistente
  (mostra conteúdo de 3.3.0-19).
- **PHP**: 8.2.36 / `php:8.2-fpm-alpine` (opção pragmática de curto prazo;
  manter; não usar 7.3-8.1; não usar 8.3+ na linha 3.3). EOL do PHP 8.2:
  2026-12-31 (planejar saída antes do EOL).
- **SGBD**: PostgreSQL 16-alpine (compose atual), driver `postgres`.
- **Fonte de conteúdo (migração in-place)**: volumes existentes em
  `versions/rjp-ojs/volumes/` (`pgdata`, `private`, `public`, `config`).
- **Sem upgrade fora da linha alvo**: não migrar para 3.4/3.5 nesta sprint.
- **Backup obrigatório antes do upgrade** (DB + arquivos + config). Sem backup
  validado, não iniciar T-003.
- **Não usar `OJS_CLI_INSTALL=1`** em instância já instalada.
- **Sem commit de segredos**: `.env` não versionado com credenciais reais.
- **Issue tracker**: 1 issue por demanda (#21 rastreia este plano; execução
  pode exigir issue(s) própria(s), conforme regra do projeto/AGENTS.md).


## 2.1 Escopo de stack (sprint)

| Componente | Versão/valor | Observação |
|---|---|---|
| OJS (alvo) | 3.3.0-20 (tag `3_3_0-20`) | Origem: 3.3.0-19 |
| PHP (runtime) | 8.2.36 (`php:8.2-fpm-alpine`) | PHP 8.2.36 (pragmático para linha 3.3; EOL PHP 8.2 a confirmar na matriz oficial). |
| Alpine (base) | Alpine (base da imagem `php` oficial `-alpine`; versão exata a confirmar no build) | Confirmar tag/digest no build |
| Web server | nginx (Alpine) + php-fpm | Conforme stack do subprojeto |
| PostgreSQL | 16-alpine (`postgres:16-alpine`) | Driver: PostgreSQL (driver `pgsql`/`pdo_pgsql`) |
| Framework PHP | pkp-lib (framework OJS/PKP) + Laravel (versão conforme `lib/pkp/composer.lock` da tag alvo) + Smarty/templates (conforme linha) | Confirmar versões no `composer.lock` da tag OJS alvo |
| Plugins | Plugins padrão do OJS (tag alvo) + plugins locais `rjp-ojs` (validar compatibilidade na migração) | Sem upgrade fora da linha alvo |
| Node/build assets | Conforme toolchain da tag OJS alvo | Ver `package.json`/lock da tag |

## 3. Critério de sucesso (Sprint 006)

- [ ] Container `ojs` ativo e saudável com stack Docker.
- [ ] OJS instalado/migrado na versão **3.3.0-20** (`3_3_0-20`).
- [ ] Acesso web funcional (HTTP/HTTPS, login/tela inicial).
- [ ] Aplicação migrada e **RJP/OJS funcionando com sucesso** (fluxos críticos
  operacionais validados).
- [ ] Conteúdo SGBD existente totalmente migrado e acessível (DB + arquivos
  privados/públicos + config preservada).
- [ ] Build de assets/dependências validado (mudança de empacotamento
  jQuery/UI/validation no composer do pkp-lib 3.3.0-20).
- [ ] Imagem Docker construída com versão OJS/PHP compatível e **otimizada ao
  menor tamanho possível** (com medição antes/depois e sem quebra de
  runtime/upgrade).

## 4. Estado atual observado (base para a migração)

> Observação: o estado abaixo reflete o repositório na data do plano
> (`develop`, 2026-12-10). A execução da sprint 005 ou outras alterações podem
> mudar esses valores antes da execução da sprint 006.

| Artefato | Estado observado | Ação planejada |
|---|---|---|
| `Dockerfile` | `ARG OJS_VERSION` duplicado: `3_3_0-15` (estágio assets) e `3_3_0-23` (runtime) | Unificar para um único `ARG OJS_VERSION=3_3_0-20` coerente em assets e runtime |
| `docker-compose.yml` | `OJS_VERSION: ${OJS_VERSION:-3_3_0-23}`; imagem `incolume/rjp-ojs:${IMAGE_TAG:-0.10.0a4}` | Ajustar default para `3_3_0-20`; alinhar `IMAGE_TAG` ao versionamento do subprojeto |
| `dotenv` | `OJS_VERSION=3_3_0-23`, `IMAGE_TAG=0.10.0a4` | Ajustar para `3_3_0-20` e tag alinhada |
| `README.md` | Declara OJS `3_3_0-23` como default | Atualizar para `3.3.0-20` após migração validada |
| `pyproject.toml` (rjp-ojs) | `version = "0.10.0a14"` (raiz: `0.10.0a14`) | Bump de versão conforme regra do projeto ao implementar (1 tarefa = 1 bump); manter unificação raiz/subprojetos |
| Runtime | `php:8.2-fpm-alpine` (8.2.36), nginx 1.30, PostgreSQL 16 | Manter PHP 8.2.36; confirmar no build |
| Volumes locais | `volumes/pgdata`, `volumes/private`, `volumes/public`, `volumes/config` presentes | Tratar como upgrade de instância com dados (in-place) |

## 5. Motivadores técnicos (3.3.0-20)

- **Consolidação/empacotamento:** 3.3.0-20 traz ajuste de empacotamento no
  composer do pkp-lib (`components/jqueryui` removido; `jquery/ui` 1.13.3 e
  `jquery/validation` 1.19.5 adicionados; script `copyVendorAssets`). Impacto
  principal: validar build de assets.
- **Correção de escopo OMP/OAI:** #9877 (DOI/URN de submissão/livro via OAI no
  OMP) — baixo impacto funcional para OJS típico.
- **Sem mudança de matriz PHP:** mantém contrato prático da linha 3.3
  (7.3/7.4/8.0 historicamente) e `pkp-lib` platform `php: 7.3.0`; mantém as
  correções PHP 8.x acumuladas até 3.3.0-18 (incluindo #9775).
- **Observação de integridade upstream:** README da tag 3.3.0-20 inconsistente;
  usar `version.xml`/release notes para confirmar versão.

## 6. Sequência e execução paralela

### Trilha crítica

1. T-001 Backup/rollback.
2. T-002 Unificar versão e construir imagem OJS 3.3.0-20 + PHP 8.2.36.
3. T-003 Migração/upgrade sobre dados existentes (`ojs-upgrade`).
4. T-004 Validação runtime/web + versão instalada.
5. T-005 Validação de conteúdo SGBD/arquivos migrado + RJP/OJS funcionando.
6. T-006 Otimização de imagem (menor tamanho possível, medição final).
7. T-007 Consolidação de evidências e runbook.

### Paralelismo recomendado

- **Paralelo A:** T-001 (backup/rollback) || preparação dos ajustes de
  build/config da T-002 (sem aplicar no ambiente vivo) - aplicação apenas após
  backup confirmado.
- **Paralelo B:** T-006 (preparação de otimizações Dockerfile/.dockerignore)
  pode iniciar após T-002, mas a medição final só após T-004/T-005.
- **Sequencial obrigatório:** T-003 depende de T-001 + T-002; T-004 depende de
  T-003; T-005 depende de T-004.

```text
T-001 backup/rollback ----\
                           +--> T-003 upgrade --> T-004 validação web/versão --> T-005 validação conteúdo --> T-006 medição final --> T-007
T-002 build 3.3.0-20 ------/                                                               ^
                                                                                           |
T-006 preparação otimização ----------------------------------------------------------------/
```

## 7. Tarefas detalhadas

### T-001 - Backup e plano de rollback

**Título sugerido:** `[rjp-ojs][sprint-006] Backup e rollback antes da migração para OJS 3.3.0-20`

**Escopo**
- **Realizar backup antes de iniciar** qualquer alteração/upgrade.
- Confirmar janela de manutenção e suspender escrita/cron durante upgrade.
- Backup do PostgreSQL (`pg_dump`) salvo em `assets/bkp/` (raiz do
  repositório), nomenclatura: `rjp-ojs-db-ojs-<ojs-version>.sql`
  (ex.: `assets/bkp/rjp-ojs-db-ojs-3.3.0-20.sql`).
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

### T-002 - Build da imagem OJS 3.3.0-20 (PHP 8.2.36)

**Título sugerido:** `[rjp-ojs][sprint-006] Build imagem OJS 3.3.0-20 com PHP 8.2.36-alpine`

**Escopo**
- Atualizar `Dockerfile`, `docker-compose.yml`, `dotenv` para OJS 3.3.0-20.
- Uniformizar `OJS_VERSION=3_3_0-20` (estágio assets + runtime + compose +
  dotenv). Remover duplicidade de `ARG OJS_VERSION`.
- Manter base `php:8.2-fpm-alpine` e nginx.
- Construir imagem (`--no-cache` recomendado na primeira validação).
- Validar que o build de assets não quebrou com as mudanças de dependências
  jQuery/UI/validation do pkp-lib 3.3.0-20.

**Critérios de aceite**
- [ ] Build concluído sem erro.
- [ ] Imagem contém OJS 3.3.0-20.
- [ ] `OJS_VERSION` consistente em Dockerfile/compose/dotenv.
- [ ] PHP 8.2.36/alpine confirmado no container.
- [ ] `nginx -t` e `php-fpm -t` OK.
- [ ] Build de assets concluído sem erro (empacotamento jQuery/UI/validation).

**Evidências**
- Log de build, `docker image ls`, `docker compose exec ojs php -v`,
  verificação de versão OJS no container.

---

### T-003 - Executar migração/upgrade OJS (conteúdo SGBD)

**Título sugerido:** `[rjp-ojs][sprint-006] Executar upgrade OJS para 3.3.0-20 nos volumes existentes`

**Escopo**
- Subir stack com imagem nova apontando para volumes existentes.
- Garantir `OJS_CLI_INSTALL=0` (instância já instalada).
- Executar `ojs-upgrade` (wrapper de `php tools/upgrade.php upgrade`).
- Monitorar logs do upgrade e do container.

**Passos sugeridos (PowerShell, na raiz do repositório)**
1. `docker compose -f versions/rjp-ojs/docker-compose.yml up -d --build`
2. `docker compose -f versions/rjp-ojs/docker-compose.yml exec ojs ojs-upgrade`
3. `docker compose -f versions/rjp-ojs/docker-compose.yml logs --tail=200 ojs`

**Critérios de aceite**
- [ ] Upgrade conclui sem erro fatal.
- [ ] Schema/dados migrados para 3.3.0-20.
- [ ] Sem loop de restart no container.
- [ ] `config.inc.php` preservado (symlink/volume `volumes/config` intacto).

**Evidências**
- Saída do `ojs-upgrade`, logs, status dos containers.

---

### T-004 - Validar runtime, web e versão

**Título sugerido:** `[rjp-ojs][sprint-006] Validar container e acesso web no OJS 3.3.0-20`

**Escopo**
- Validar `docker compose ps`, healthcheck do `pgsql`, resposta HTTP/HTTPS.
- Confirmar versão OJS 3.3.0-20 por `version.xml` e/ou UI admin (não confiar no
  README upstream da tag).
- Verificar página administrativa "Informações do sistema" (segredos não devem
  aparecer, #10213).

**Critérios de aceite**
- [ ] Container `ojs` ativo; `pgsql` healthy.
- [ ] `http://localhost:8081` e `https://localhost:1443` respondem.
- [ ] Login/tela inicial funcional.
- [ ] Versão reportada: 3.3.0-20 (confirmada por `version.xml`/UI).
- [ ] Segredos de provedores não expostos na UI administrativa (#10213).

**Evidências**
- `docker compose ps`, `curl -I`, evidência de versão (`dbscripts/xml/version.xml`
  ou tela/log de upgrade), captura/nota da validação administrativa.

---

### T-005 - Validar conteúdo totalmente migrado e RJP/OJS funcionando

**Título sugerido:** `[rjp-ojs][sprint-006] Validar integridade do conteúdo migrado e operação do RJP/OJS`

**Escopo**
- Validar acesso aos dados existentes após upgrade (DB + arquivos).
- Conferir revistas, usuários, submissões/arquivos públicos/privados
  (amostragem representativa).
- Verificar integridade básica do SGBD (conexão, contagem de tabelas/objetos
  chave, ausência de erro crítico).
- Validar fluxos críticos: home, login, submissão, fluxo editorial, galley/PDF.
- Validar tarefas agendadas (`ojs-run-scheduled`) quando aplicável.

**Critérios de aceite**
- [ ] Dados principais acessíveis na interface.
- [ ] Arquivos públicos/privados acessíveis.
- [ ] Sem erros críticos de dados ausentes.
- [ ] SGBD acessível e consistente após upgrade.
- [ ] RJP/OJS funcionando com sucesso nos fluxos críticos validados.

**Evidências**
- Checklist de amostragem (entidades verificadas) e resultado; consultas de
  conferência (somente leitura) quando aplicável.

---

### T-006 - Otimizar imagem Docker (menor tamanho possível)

**Título sugerido:** `[rjp-ojs][sprint-006] Otimizar tamanho da imagem OJS 3.3.0-20`

**Escopo**
- Medir baseline antes/depois (`docker image ls`, `docker history`).
- Aplicar otimizações seguras e compatíveis para atingir o menor tamanho
  possível sem quebrar runtime/upgrade:
  - reduzir camadas/repetição de `apk` onde seguro;
  - manter limpeza de cache/apks no mesmo layer;
  - revisar `.dockerignore` para reduzir contexto de build;
  - remover artefatos temporários desnecessários no runtime final;
  - preservar dependências necessárias (ex.: `event-dispatcher` do PayPal, já
    tratado no `exclude.list`).
- Não remover arquivos exigidos em runtime/upgrade.

**Critérios de aceite**
- [ ] Tamanho antes/depois documentado.
- [ ] Imagem final otimizada ao menor tamanho possível dentro das restrições de
  compatibilidade.
- [ ] Runtime e upgrade não quebrados.
- [ ] Otimizações registradas.

**Evidências**
- `docker image ls`, `docker history`, tabela comparativa.

---

### T-007 - Consolidar runbook e evidências

**Título sugerido:** `[rjp-ojs][sprint-006] Consolidar runbook e evidências da migração 3.3.0-20`

**Escopo**
- Atualizar este plano com status real, comandos executados e evidências.
- Registrar pendências/bloqueios e decisão de próximos passos (ex.: 3.3.0-21,
  3.3.0-23/24 ou OJS 3.5 LTS).

**Critérios de aceite**
- [ ] Plano atualizado com status por tarefa.
- [ ] Runbook reproduzível.
- [ ] Evidências anexadas/referenciadas.

## 8. Runbook mínimo (rascunho)

```powershell
# executar na raiz do repositório
# 0) Backup (obrigatório, antes de iniciar) - ajustar nomes de container/serviço conforme ambiente
#    salvar em assets/bkp/ com nomenclatura: rjp-ojs-db-ojs-<ojs-version>.sql
docker compose -f versions/rjp-ojs/docker-compose.yml exec -T pgsql pg_dump -U $env:POSTGRES_USER $env:POSTGRES_DB > assets/bkp/rjp-ojs-db-ojs-3.3.0-20.sql

# 1) Build (a partir de versions/rjp-ojs)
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
> por `version.xml`/UI (README upstream da tag 3.3.0-20 é inconsistente).

## 9. Riscos

- **Iniciar sem backup (risco de perda de dados).** Mitigação obrigatória:
  realizar backup antes de iniciar e salvar em `assets/bkp/` (raiz do
  repositório) com nomenclatura `rjp-ojs-db-ojs-<ojs-version>.sql`
  (ex.: `assets/bkp/rjp-ojs-db-ojs-3.3.0-20.sql`), além de cópia de
  `volumes/private`, `volumes/public` e `volumes/config/config.inc.php`.
- Upgrade sobre volumes existentes sem backup válido (risco de perda de dados).
- Drift de versão (`3_3_0-15`/`3_3_0-23`/`3_3_0-20`) causar build/upgrade
  inconsistente se não unificar todos os pontos.
- `base_url`/`SERVERNAME` divergente causando erro de host ("not allowed").
- CVE-2024-56525 (XXE, CVSS 9.8) permanece em 3.3.0-20 (afeta `< 3.3.0-21`);
  migração não elimina esse CVE.
- Mudança de empacotamento jQuery/UI/validation no pkp-lib 3.3.0-20 pode quebrar
  build de assets; validar build e interface.
- PHP 8.2 EOL em 2026-12-31; risco de exposição após a data.
- Incompatibilidade de plugins/tema/locales no conjunto real.
- CRLF em scripts de entrypoint (issue conhecida #7) quebrando startup.
- Otimização de imagem pode remover arquivo necessário se `exclude.list`/camadas
  forem alterados sem validação.

## 10. Fora de escopo

- Migração para OJS 3.4/3.5.
- Troca de PostgreSQL por outro SGBD.
- Correção do CVE-2024-56525 sem salto para release que contenha fix (>= 3.3.0-21).
- Hardening completo de produção (WAF, TLS gerenciado, observabilidade).

## 11. Evidências esperadas (checklist)

- [ ] Backup DB em `assets/bkp/rjp-ojs-db-ojs-<ojs-version>.sql` + arquivos/config com caminho e data.
- [ ] Log de build da imagem 3.3.0-20.
- [ ] Saída de `php -v`, `nginx -t`, `php-fpm -t`.
- [ ] Saída do `ojs-upgrade`.
- [ ] `docker compose ps` e logs pós-upgrade.
- [ ] Evidência de versão 3.3.0-20 (`version.xml`/UI).
- [ ] Checklist de amostragem de conteúdo migrado.
- [ ] Tabela de tamanho da imagem antes/depois (otimização).
- [ ] Evidência de RJP/OJS funcionando com sucesso (fluxos críticos).

## 12. Pendências de governança

- Issue de rastreio do plano: #21. Antes de implementar: abrir issue(s) de
  execução conforme regra (1 tarefa = 1 issue), criar branch/worktree a partir
  de `develop`, e aplicar bump de versão conforme regra do projeto.
- PR somente para `main`/`master`; integração em `develop` por merge local
  `--no-ff` após QA verde.
- Versionamento/release unificado: raiz `pyproject.toml` é fonte única; manter
  `versions/rjp-ojs` e `versions/ojs-lab` no mesmo número da raiz.
