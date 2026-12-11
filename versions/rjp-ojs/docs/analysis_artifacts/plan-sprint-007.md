# Plano Sprint 007 - rjp-ojs (Migração OJS 3.3.0-20 -> 3.3.0-21)

| Campo | Valor |
|---|---|
| **Data** | 2026-12-11 |
| **Versão** | 0.1.3 |
| **Status** | Proposto |
| **Subprojeto** | `versions/rjp-ojs` |
| **Issue de rastreio** | #28 (https://github.com/development-incolume/incolume.py.docker-ojs/issues/28) |
| **Sprint anterior** | Sprint 006 (`plan-sprint-006.md`) |
| **Artefato base** | `versions/rjp-ojs/docs/analysis_artifacts/compatibilidade-ojs-3.3.0-21-php.md` |
| **Destino** | OJS 3.3.0-21 migrado e validado, imagem Docker otimizada (menor tamanho possível), conteúdo SGBD/arquivos preservado e RJP/OJS operando com sucesso |
| **Autor** | Ricardo **Brito** do Nascimento (britodfbr) <brito@incolume.com.br> |
| **Coautor** | Nefário OpenCode <dev@incolume.com.br> |

## 1. Objetivo

Migrar o `rjp-ojs` de OJS **3.3.0-20** para OJS **3.3.0-21** (tag `3_3_0-21`,
release 2025-05-23), com imagem Docker compatível (PHP 8.2.36 + nginx), upgrade
in-place do banco/conteúdo existente e validação de acesso web. Sucesso:
container funcionando em 3.3.0-21, conteúdo migrado, CVE-2024-56525 fechado pela
linha alvo, RJP/OJS operando e imagem otimizada ao menor tamanho possível sem
quebra de runtime/upgrade.

## 2. Premissas e restrições

- **Pré-condição:** Sprint 006 (3.3.0-19 -> 3.3.0-20) concluída e validada.
  Migração versão a versão, conforme regra PKP
  (<https://docs.pkp.sfu.ca/dev/upgrade-guide/en/>).
- **Versão alvo OJS**: 3.3.0-21 (tag `3_3_0-21`), conforme
  `compatibilidade-ojs-3.3.0-21-php.md`.
- **Fonte de verdade da versão:** `dbscripts/xml/version.xml` e release notes
  da tag `3_3_0-21`.
- **PHP**: 8.2.36 / `php:8.2-fpm-alpine` (opção pragmática de curto prazo na
  linha 3.3; manter; não usar 7.3-8.1; não usar 8.3+ na linha 3.3 nesta
  sprint). EOL do PHP 8.2: 2026-12-31 (planejar saída antes do EOL).
- **SGBD**: PostgreSQL 16-alpine (compose atual), driver `postgres`.
- **Fonte de conteúdo (migração in-place)**: volumes existentes em
  `versions/rjp-ojs/volumes/` (`pgdata`, `db`, `private`, `public`, `config`).
- **Sem upgrade fora da linha alvo**: não migrar para 3.4/3.5 nesta sprint.
- **Backup obrigatório antes do upgrade** (DB + arquivos + config). Sem backup
  validado, não iniciar T-003.
- **Não usar `OJS_CLI_INSTALL=1`** em instância já instalada.
- **Sem commit de segredos**: `.env` não versionado com credenciais reais.
- **Governança**: 1 tarefa = 1 issue; issue de rastreio deste plano a criar na
  execução, conforme AGENTS.md.


## 2.1 Escopo de stack (sprint)

| Componente | Versão/valor | Observação |
|---|---|---|
| OJS (alvo) | 3.3.0-21 (tag `3_3_0-21`) | Origem: 3.3.0-20 |
| PHP (runtime) | 8.2.36 (`php:8.2-fpm-alpine`) | PHP 8.2.36 (pragmático para linha 3.3; EOL PHP 8.2 a confirmar na matriz oficial). |
| Alpine (base) | Alpine (base da imagem `php` oficial `-alpine`; versão exata a confirmar no build) | Confirmar tag/digest no build |
| Web server | nginx (Alpine) + php-fpm | Conforme stack do subprojeto |
| PostgreSQL | 16-alpine (`postgres:16-alpine`) | Driver: PostgreSQL (driver `pgsql`/`pdo_pgsql`) |
| Framework PHP | pkp-lib (framework OJS/PKP) + Laravel (versão conforme `lib/pkp/composer.lock` da tag alvo) + Smarty/templates (conforme linha) | Confirmar versões no `composer.lock` da tag OJS alvo |
| Plugins | Plugins padrão do OJS (tag alvo) + plugins locais `rjp-ojs` (validar compatibilidade na migração) | Sem upgrade fora da linha alvo |
| Node/build assets | Conforme toolchain da tag OJS alvo | Ver `package.json`/lock da tag |

## 3. Critério de sucesso

- [ ] Container `ojs` ativo e saudável com stack Docker.
- [ ] OJS instalado/migrado na versão **3.3.0-21** (`3_3_0-21`).
- [ ] Acesso web funcional (HTTP/HTTPS, login/tela inicial).
- [ ] Aplicação migrada e **RJP/OJS funcionando com sucesso** (fluxos críticos
  operacionais validados).
- [ ] Conteúdo SGBD existente totalmente migrado e acessível (DB + arquivos
  privados/públicos + config preservada).
- [ ] Superfícies de segurança da 3.3.0-21 validadas (reset de senha #11049,
  import/upload #10738/#11399, URL #11242).
- [ ] Imagem Docker otimizada ao menor tamanho possível, com medição
  antes/depois e sem quebra de runtime/upgrade.

## 4. Estado atual observado (base para a migração)

> O estado abaixo reflete o repositório na data do artefato base
> (`compatibilidade-ojs-3.3.0-21-php.md`, corte 2026-12-08). A execução da
> Sprint 006 ou outras alterações podem mudar esses valores antes da execução
> desta sprint; reconferir antes de T-002.

| Artefato | Estado observado | Ação planejada |
|---|---|---|
| `Dockerfile` | `ARG OJS_VERSION=3_3_0-15` (linha 24, estágio assets) **e** `3_3_0-23` (linha 63, runtime) | Unificar para um único `ARG OJS_VERSION=3_3_0-21` coerente em assets e runtime |
| `docker-compose.yml` | `OJS_VERSION: ${OJS_VERSION:-3_3_0-23}`; imagem `incolume/rjp-ojs:${IMAGE_TAG:-0.10.0a4}` | Ajustar default para `3_3_0-21`; alinhar `IMAGE_TAG` ao versionamento |
| `dotenv` | `OJS_VERSION=3_3_0-23`, `IMAGE_TAG=0.10.0a4` | Ajustar para `3_3_0-21` e tag alinhada |
| `README.md` | Declara OJS `3_3_0-23` como default | Atualizar para `3.3.0-21` após migração validada |
| `pyproject.toml` (rjp-ojs) | `version = "0.10.0a6"` (defasado vs `IMAGE_TAG` `0.10.0a4`) | Bump pela ferramenta ao implementar (1 tarefa = 1 bump); unificação raiz/subprojetos |
| Runtime | `php:8.2-fpm-alpine` (README: 8.2.36), nginx 1.30, PostgreSQL 16 | Manter PHP 8.2.36; confirmar no build |
| Volumes locais | `volumes/pgdata`, `volumes/db`, `volumes/private`, `volumes/public`, `volumes/config` presentes | Tratar como upgrade de instância com dados (in-place) |

## 5. Motivadores técnicos (3.3.0-21)

- **Segurança — CVE-2024-56525 (XXE -> criação de super admin, CVSS 9.8):**
  corrigido na linha 3.3 em 3.3.0-21. Razão de segurança mais forte para sair de
  <= 3.3.0-20.
- **Suporte oficial a PHP 8.2:** 3.3.0-21 declara 7.3/7.4/8.0/**8.1**/**8.2**
  no README; alinha o contrato upstream ao runtime já usado pelo `rjp-ojs`.
- **#11049:** corrige reset de senha com falha sob PHP 8.1 (superfície de
  teste).
- **Hardening de upload/import:** #10738 (bloqueia import XML de usuário com
  `ROLE_ID_SITE_ADMIN`), #11399 (escape de nome de arquivo no upload bounce de
  plugin), #11242 (concatenação de URL contra redirecionamento por subdomínio).
- **Sem mudança de plataforma:** `pkp-lib` composer platform segue `php: 7.3.0`.

## 6. Sequência e execução paralela

### Trilha crítica

1. T-001 Backup/rollback.
2. T-002 Unificar versão e construir imagem OJS 3.3.0-21 + PHP 8.2.36.
3. T-003 Migração/upgrade sobre dados existentes (`ojs-upgrade`).
4. T-004 Validação runtime/web + versão instalada.
5. T-005 Validação de conteúdo SGBD/arquivos migrado + RJP/OJS funcionando.
6. T-006 Otimização de imagem (menor tamanho possível, medição final).
7. T-007 Consolidação de evidências e runbook.

### Paralelismo recomendado

- **Paralelo A:** T-001 (backup/rollback) || preparação dos ajustes de
  build/config da T-002 (sem aplicar no ambiente vivo); aplicação apenas após
  backup confirmado.
- **Paralelo B:** T-006 (preparação de otimizações Dockerfile/.dockerignore)
  pode iniciar após T-002; medição final só após T-004/T-005.
- **Sequencial obrigatório:** T-003 depende de T-001 + T-002; T-004 depende de
  T-003; T-005 depende de T-004.

```text
T-001 backup/rollback ----\
                           +--> T-003 upgrade --> T-004 validação web/versão --> T-005 validação conteúdo --> T-006 medição final --> T-007
T-002 build 3.3.0-21 ------/                                                               ^
                                                                                           |
T-006 preparação otimização ---------------------------------------------------------------/
```

## 7. Tarefas detalhadas

### T-001 - Backup e plano de rollback

**Título sugerido:** `[rjp-ojs][sprint-007] Backup e rollback antes da migração para OJS 3.3.0-21`

**Escopo**
- Backup **antes** de qualquer alteração/upgrade.
- Confirmar janela de manutenção; suspender escrita e cron durante o upgrade.
- Backup do PostgreSQL (`pg_dump`) em `assets/bkp/` (raiz do repositório),
  nomenclatura `rjp-ojs-db-ojs-<ojs-version>.sql`
  (ex.: `assets/bkp/rjp-ojs-db-ojs-3.3.0-21.sql`).
- Cópia de `volumes/private`, `volumes/public`, `volumes/config/config.inc.php`.
- Registrar procedimento de rollback (restore DB + volumes + tag de imagem).

**Critérios de aceite**
- [ ] Dump em `assets/bkp/rjp-ojs-db-ojs-3.3.0-21.sql` com integridade verificada.
- [ ] Backup de arquivos/config concluído.
- [ ] Passos de rollback documentados e reproduzíveis.

**Evidências:** caminho do backup, tamanho/hash, data/hora.

---

### T-002 - Build da imagem OJS 3.3.0-21 (PHP 8.2.36)

**Título sugerido:** `[rjp-ojs][sprint-007] Build imagem OJS 3.3.0-21 com PHP 8.2.36-alpine`

**Escopo**
- Atualizar `Dockerfile`, `docker-compose.yml`, `dotenv` para OJS 3.3.0-21.
- Uniformizar `OJS_VERSION=3_3_0-21` (assets + runtime + compose + dotenv);
  remover duplicidade de `ARG OJS_VERSION`.
- Manter base `php:8.2-fpm-alpine` e nginx.
- Construir imagem (`--no-cache` na primeira validação).

**Critérios de aceite**
- [ ] Build concluído sem erro.
- [ ] Imagem contém OJS 3.3.0-21.
- [ ] `OJS_VERSION` consistente em Dockerfile/compose/dotenv.
- [ ] PHP 8.2.36/alpine confirmado no container.
- [ ] `nginx -t` e `php-fpm -t` OK.

**Evidências:** log de build, `docker image ls`, `php -v`, verificação de versão.

---

### T-003 - Executar migração/upgrade OJS (conteúdo SGBD)

**Título sugerido:** `[rjp-ojs][sprint-007] Executar upgrade OJS para 3.3.0-21 nos volumes existentes`

**Escopo**
- Subir stack com imagem nova apontando para volumes existentes.
- Garantir `OJS_CLI_INSTALL=0` (instância já instalada).
- Executar `ojs-upgrade` (wrapper de `php tools/upgrade.php upgrade`).
- Monitorar logs do upgrade e do container.

**Passos sugeridos (na raiz do repositório)**
1. `docker compose -f versions/rjp-ojs/docker-compose.yml up -d --build`
2. `docker compose -f versions/rjp-ojs/docker-compose.yml exec ojs ojs-upgrade`
3. `docker compose -f versions/rjp-ojs/docker-compose.yml logs --tail=200 ojs`

**Critérios de aceite**
- [ ] Upgrade conclui sem erro fatal.
- [ ] Schema/dados migrados para 3.3.0-21.
- [ ] Sem loop de restart no container.
- [ ] `config.inc.php` preservado (`volumes/config` intacto).

**Evidências:** saída do `ojs-upgrade`, logs, status dos containers.

---

### T-004 - Validar runtime, web e versão

**Título sugerido:** `[rjp-ojs][sprint-007] Validar container e acesso web no OJS 3.3.0-21`

**Escopo**
- Validar `docker compose ps`, healthcheck do `pgsql`, HTTP/HTTPS.
- Confirmar versão 3.3.0.21 por `version.xml`/UI admin.
- Verificar UI administrativa sem exposição de segredos (#10213).

**Critérios de aceite**
- [ ] Container `ojs` ativo; `pgsql` healthy.
- [ ] `http://localhost:8081` e `https://localhost:1443` respondem.
- [ ] Login/tela inicial funcional.
- [ ] Versão reportada: 3.3.0-21 (confirmada por `version.xml`/UI).
- [ ] Segredos de provedores não expostos na UI.

**Evidências:** `docker compose ps`, `curl -I`, evidência de versão, nota de validação administrativa.

---

### T-005 - Validar conteúdo migrado e RJP/OJS funcionando

**Título sugerido:** `[rjp-ojs][sprint-007] Validar conteúdo migrado e operação do RJP/OJS`

**Escopo**
- Validar dados existentes após upgrade (DB + arquivos), amostragem de
  revistas, usuários, submissões, arquivos públicos/privados.
- Validar fluxos críticos: home, login, submissão, fluxo editorial, galley/PDF.
- Testar superfícies da 3.3.0-21: reset de senha (#11049), import/export XML e
  usuários/plugins (#10738/#11399).
- Validar tarefas agendadas (`ojs-run-scheduled`).

**Critérios de aceite**
- [ ] Dados principais acessíveis na interface.
- [ ] Arquivos públicos/privados acessíveis.
- [ ] Sem erros críticos de dados ausentes.
- [ ] Reset de senha funcional; import/export sem bloqueio.
- [ ] RJP/OJS funcionando nos fluxos críticos validados.

**Evidências:** checklist de amostragem e resultado; consultas de conferência (somente leitura).

---

### T-006 - Otimizar imagem Docker (menor tamanho possível)

**Título sugerido:** `[rjp-ojs][sprint-007] Otimizar tamanho da imagem OJS 3.3.0-21`

**Escopo**
- Medir baseline antes/depois (`docker image ls`, `docker history`).
- Otimizações seguras: reduzir camadas/`apk` onde seguro; limpeza de cache no
  mesmo layer; revisar `.dockerignore`; remover artefatos temporários do
  runtime final; preservar dependências necessárias (ex.: `event-dispatcher` do
  PayPal em `exclude.list`).
- Não remover arquivos exigidos em runtime/upgrade.

**Critérios de aceite**
- [ ] Tamanho antes/depois documentado.
- [ ] Imagem otimizada ao menor tamanho possível dentro da compatibilidade.
- [ ] Runtime e upgrade não quebrados.
- [ ] Otimizações registradas.

**Evidências:** `docker image ls`, `docker history`, tabela comparativa.

---

### T-007 - Consolidar runbook e evidências

**Título sugerido:** `[rjp-ojs][sprint-007] Consolidar runbook e evidências da migração 3.3.0-21`

**Escopo**
- Atualizar plano com status real, comandos executados e evidências.
- Registrar pendências/bloqueios e decisão de próximos passos (3.3.0-22 e
  seguintes, ou OJS 3.5 LTS).

**Critérios de aceite**
- [ ] Plano atualizado com status por tarefa.
- [ ] Runbook reproduzível.
- [ ] Evidências anexadas/referenciadas.

## 8. Riscos e mitigação

- **Iniciar sem backup (risco de perda de dados).** Backup obrigatório em
  `assets/bkp/rjp-ojs-db-ojs-3.3.0-21.sql` + cópia de volumes antes de T-003.
- **Drift de versão** (`3_3_0-15`/`3_3_0-23`/`3_3_0-21`) causar build/upgrade
  inconsistente — unificar todos os pontos na T-002.
- **`base_url`/`SERVERNAME` divergente** causando erro de host "not allowed".
- **CVE-2025-13469 (XSS em `paymentForm.tpl`)** segue residual após 3.3.0-21
  (fix em release posterior da linha 3.3).
- **PHP 8.2 EOL em 2026-12-31**; risco de exposição após a data.
- **Incompatibilidade de plugins/tema/locales** no conjunto real.
- **CRLF em scripts de entrypoint** (issue conhecida #7) quebrando startup.
- **Otimização de imagem** pode remover arquivo necessário se
  `exclude.list`/camadas forem alterados sem validação.

## 9. Evidências a registrar

- [ ] Backup DB em `assets/bkp/rjp-ojs-db-ojs-3.3.0-21.sql` + arquivos/config (caminho e data).
- [ ] Log de build da imagem 3.3.0-21.
- [ ] Saída de `php -v`, `nginx -t`, `php-fpm -t`.
- [ ] Saída do `ojs-upgrade`.
- [ ] `docker compose ps` e logs pós-upgrade.
- [ ] Evidência de versão 3.3.0-21 (`version.xml`/UI).
- [ ] Checklist de amostragem de conteúdo migrado + teste reset de senha/import.
- [ ] Tabela de tamanho da imagem antes/depois.
- [ ] Evidência de RJP/OJS funcionando (fluxos críticos).

## 10. Definição de pronto (DoD)

- [ ] Todos os critérios de sucesso da seção 3 atendidos.
- [ ] Todos os AC das T-001 a T-007 verdes.
- [ ] Evidências da seção 9 registradas e referenciadas no plano.
- [ ] Runbook reproduzível e versionado.
- [ ] Versão instalada confirmada = 3.3.0-21 por `version.xml`/UI.
- [ ] Issue(s) de execução criada(s) e encerrada(s) com `Closes`; bump de
  versão aplicado pela ferramenta; integração em `develop` por merge local
  `--no-ff` após QA verde.
- [ ] Próximo passo (3.3.0-22) registrado.
