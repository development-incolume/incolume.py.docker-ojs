# Plano Sprint 010 - rjp-ojs (Migração OJS 3.3.0-23 -> 3.3.0-24)

| Campo | Valor |
|---|---|
| **Data** | 2026-12-11 |
| **Versão** | 0.1.3 |
| **Status** | Proposto |
| **Subprojeto** | `versions/rjp-ojs` |
| **Issue de rastreio** | #31 (https://github.com/development-incolume/incolume.py.docker-ojs/issues/31) |
| **Sprint anterior** | Sprint 009 (`plan-sprint-009.md`) |
| **Artefato base** | `versions/rjp-ojs/docs/analysis_artifacts/compatibilidade-ojs-3.3.0-24-php.md` |
| **Destino** | OJS 3.3.0-24 migrado e validado, escalada de privilégio #13482 fechada, imagem Docker otimizada (menor tamanho possível), conteúdo SGBD/arquivos preservado e RJP/OJS operando com sucesso |
| **Autor** | Ricardo **Brito** do Nascimento (britodfbr) <brito@incolume.com.br> |
| **Coautor** | Nefário OpenCode <dev@incolume.com.br> |

## 1. Objetivo

Migrar o `rjp-ojs` de OJS **3.3.0-23** para OJS **3.3.0-24** (tag `3_3_0-24`,
release 2026-10-30), com imagem Docker compatível (PHP 8.2.36 + nginx), upgrade
in-place do banco/conteúdo existente e validação de acesso web. Sucesso:
container funcionando em 3.3.0-24, conteúdo migrado, escalada "add reviewer" ->
Site Admin (#13482) e PDF/CVE-2024-4367 (#13616) fechadas, RJP/OJS operando e
imagem otimizada ao menor tamanho possível sem quebra de runtime/upgrade.

## 2. Premissas e restrições

- **Pré-condição:** Sprint 009 (3.3.0-22 -> 3.3.0-23) concluída e validada;
  drift de versão eliminado. Migração versão a versão, conforme regra PKP
  (<https://docs.pkp.sfu.ca/dev/upgrade-guide/en/>).
- **Versão alvo OJS**: 3.3.0-24 (tag `3_3_0-24`), conforme
  `compatibilidade-ojs-3.3.0-24-php.md`.
- **Fonte de verdade da versão:** `dbscripts/xml/version.xml` e release notes
  da tag `3_3_0-24`.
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
| OJS (alvo) | 3.3.0-24 (tag `3_3_0-24`) | Origem: 3.3.0-23 |
| PHP (runtime) | 8.2.36 (`php:8.2-fpm-alpine`) | PHP 8.2.36 (pragmático para linha 3.3; EOL PHP 8.2 a confirmar na matriz oficial). |
| Alpine (base) | Alpine (base da imagem `php` oficial `-alpine`; versão exata a confirmar no build) | Confirmar tag/digest no build |
| Web server | nginx (Alpine) + php-fpm | Conforme stack do subprojeto |
| PostgreSQL | 16-alpine (`postgres:16-alpine`) | Driver: PostgreSQL (driver `pgsql`/`pdo_pgsql`) |
| Framework PHP | pkp-lib (framework OJS/PKP) + Laravel (versão conforme `lib/pkp/composer.lock` da tag alvo) + Smarty/templates (conforme linha) | Confirmar versões no `composer.lock` da tag OJS alvo |
| Plugins | Plugins padrão do OJS (tag alvo) + plugins locais `rjp-ojs` (validar compatibilidade na migração) | Sem upgrade fora da linha alvo |
| Node/build assets | Conforme toolchain da tag OJS alvo | Ver `package.json`/lock da tag |

## 3. Critério de sucesso

- [ ] Container `ojs` ativo e saudável com stack Docker.
- [ ] OJS instalado/migrado na versão **3.3.0-24** (`3_3_0-24`).
- [ ] Acesso web funcional (HTTP/HTTPS, login/tela inicial).
- [ ] Aplicação migrada e **RJP/OJS funcionando com sucesso** (fluxos críticos
  operacionais validados).
- [ ] Conteúdo SGBD existente totalmente migrado e acessível (DB + arquivos
  privados/públicos + config preservada).
- [ ] Escalada #13482 e mitigações de acesso/PDF da versão alvo validadas
  (atribuição de avaliador, merge/API de usuários, pdf.js #13616).
- [ ] Imagem Docker otimizada ao menor tamanho possível, com medição
  antes/depois e sem quebra de runtime/upgrade.

## 4. Estado atual observado (base para a migração)

> O estado abaixo reflete o repositório na data do artefato base
> (`compatibilidade-ojs-3.3.0-24-php.md`, corte 2026-12-08). A execução da
> Sprint 009 deve ter corrigido o drift do `Dockerfile`; reconferir antes de
> T-002.

| Artefato | Estado observado | Ação planejada |
|---|---|---|
| `Dockerfile` | `ARG OJS_VERSION=3_3_0-15` (linha 24, assets) **e** `3_3_0-23` (linha 63, runtime) | Unificar em `ARG OJS_VERSION=3_3_0-24` único (assets e runtime) |
| `docker-compose.yml` | `OJS_VERSION: ${OJS_VERSION:-3_3_0-23}`; imagem `incolume/rjp-ojs:${IMAGE_TAG:-0.10.0a4}` | Ajustar default para `3_3_0-24`; alinhar `IMAGE_TAG` ao versionamento |
| `dotenv` | `OJS_VERSION=3_3_0-23`, `IMAGE_TAG=0.10.0a4` | Ajustar para `3_3_0-24` e tag alinhada |
| `README.md` | Declara OJS `3_3_0-23` como default | Atualizar para `3.3.0-24` após migração validada |
| `pyproject.toml` (rjp-ojs) | `version = "0.10.0a6"` (defasado vs `IMAGE_TAG` `0.10.0a4`) | Bump pela ferramenta ao implementar (1 tarefa = 1 bump); unificação raiz/subprojetos |
| Runtime | `php:8.2-fpm-alpine` (README: 8.2.36), nginx 1.30, PostgreSQL 16 | Manter PHP 8.2.36; confirmar no build |
| Volumes locais | `volumes/pgdata`, `volumes/db`, `volumes/private`, `volumes/public`, `volumes/config` presentes | Tratar como upgrade de instância com dados (in-place) |

## 5. Motivadores técnicos (3.3.0-24)

- **Crítico — controle de acesso:** #13482 (valida IDs de grupo de usuário ao
  inscrever/criar avaliadores no fluxo editorial; fecha escalada "add reviewer"
  -> Site Admin, pendente desde relatórios anteriores), #13494 (nível de
  administração no merge de usuários), #13438 (nível parcial de administração
  na API de usuários).
- **Segurança — PDF:** #13616 (desabilita `isEvalSupported` no pdf.js; mitiga
  CVE-2024-4367).
- **Escapes de saída:** #13437 (motivo de desativação do usuário), #13621
  (título da submissão na página do avaliador), #13623 (declaração de
  copyright).
- **Endurecimento de arquivos/IDs:** #13560/#13581/#13637/#13663 (gestão de
  arquivos públicos/revisões/IDs).
- **PHP 8.2:** permanece oficialmente suportado. PHP 8.3+ não é declarado nesta
  versão (aparece no 3.3.0-25).

## 6. Sequência e execução paralela

### Trilha crítica

1. T-001 Backup/rollback.
2. T-002 Unificar versão e construir imagem OJS 3.3.0-24 + PHP 8.2.36.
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
T-002 build 3.3.0-24 ------/                                                               ^
                                                                                           |
T-006 preparação otimização ---------------------------------------------------------------/
```

## 7. Tarefas detalhadas

### T-001 - Backup, plano de rollback e auditoria de segurança

**Título sugerido:** `[rjp-ojs][sprint-010] Backup, rollback e auditoria antes da migração para OJS 3.3.0-24`

**Escopo**
- Backup **antes** de qualquer alteração/upgrade.
- **Auditoria de segurança** (fortemente recomendada): revisar contas com papel
  Site Admin, usuários promovidos recentemente, plugins `.php` inesperados e
  logs de ações de avaliador/merge de usuários (superfícies
  #13482/#13494/#13438).
- Confirmar janela de manutenção; suspender escrita e cron durante o upgrade.
- Backup do PostgreSQL (`pg_dump`) em `assets/bkp/` (raiz do repositório),
  nomenclatura `rjp-ojs-db-ojs-<ojs-version>.sql`
  (ex.: `assets/bkp/rjp-ojs-db-ojs-3.3.0-24.sql`).
- Cópia de `volumes/private`, `volumes/public`, `volumes/config/config.inc.php`.
- Registrar procedimento de rollback (restore DB + volumes + tag de imagem).

**Critérios de aceite**
- [ ] Dump em `assets/bkp/rjp-ojs-db-ojs-3.3.0-24.sql` com integridade verificada.
- [ ] Backup de arquivos/config concluído.
- [ ] Auditoria de contas admin/plugins/logs registrada.
- [ ] Passos de rollback documentados e reproduzíveis.

**Evidências:** caminho do backup, tamanho/hash, data/hora; relatório da auditoria.

---

### T-002 - Build da imagem OJS 3.3.0-24 (PHP 8.2.36)

**Título sugerido:** `[rjp-ojs][sprint-010] Build imagem OJS 3.3.0-24 com PHP 8.2.36-alpine`

**Escopo**
- Atualizar `Dockerfile`, `docker-compose.yml`, `dotenv` para OJS 3.3.0-24.
- Uniformizar `OJS_VERSION=3_3_0-24` (assets + runtime + compose + dotenv);
  remover duplicidade de `ARG OJS_VERSION`.
- Manter base `php:8.2-fpm-alpine` e nginx.
- Construir imagem (`--no-cache` na primeira validação).

**Critérios de aceite**
- [ ] Build concluído sem erro.
- [ ] Imagem contém OJS 3.3.0-24.
- [ ] `OJS_VERSION` consistente em Dockerfile/compose/dotenv.
- [ ] PHP 8.2.36/alpine confirmado no container.
- [ ] `nginx -t` e `php-fpm -t` OK.

**Evidências:** log de build, `docker image ls`, `php -v`, verificação de versão.

---

### T-003 - Executar migração/upgrade OJS (conteúdo SGBD)

**Título sugerido:** `[rjp-ojs][sprint-010] Executar upgrade OJS para 3.3.0-24 nos volumes existentes`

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
- [ ] Schema/dados migrados para 3.3.0-24.
- [ ] Sem loop de restart no container.
- [ ] `config.inc.php` preservado (`volumes/config` intacto).

**Evidências:** saída do `ojs-upgrade`, logs, status dos containers.

---

### T-004 - Validar runtime, web e versão

**Título sugerido:** `[rjp-ojs][sprint-010] Validar container e acesso web no OJS 3.3.0-24`

**Escopo**
- Validar `docker compose ps`, healthcheck do `pgsql`, HTTP/HTTPS.
- Confirmar versão 3.3.0.24 por `version.xml`/UI admin.
- Verificar UI administrativa sem exposição de segredos (#10213).

**Critérios de aceite**
- [ ] Container `ojs` ativo; `pgsql` healthy.
- [ ] `http://localhost:8081` e `https://localhost:1443` respondem.
- [ ] Login/tela inicial funcional.
- [ ] Versão reportada: 3.3.0-24 (confirmada por `version.xml`/UI).
- [ ] Segredos de provedores não expostos na UI.

**Evidências:** `docker compose ps`, `curl -I`, evidência de versão, nota de validação administrativa.

---

### T-005 - Validar conteúdo migrado e RJP/OJS funcionando

**Título sugerido:** `[rjp-ojs][sprint-010] Validar conteúdo migrado e operação do RJP/OJS`

**Escopo**
- Validar dados existentes após upgrade (DB + arquivos), amostragem de
  revistas, usuários, submissões, arquivos públicos/privados.
- Validar fluxos críticos: home, login, submissão, fluxo editorial, galley/PDF.
- Testar superfícies da 3.3.0-24: atribuição/papéis de avaliador (#13482) —
  confirmar que promoção indevida a Site Admin não ocorre; merge de usuários e
  API de usuários (#13494/#13438); visualização de PDF/galley (pdf.js #13616).
- Validar import/export, uploads e tarefas agendadas (`ojs-run-scheduled`).

**Critérios de aceite**
- [ ] Dados principais acessíveis na interface.
- [ ] Arquivos públicos/privados acessíveis.
- [ ] Sem erros críticos de dados ausentes.
- [ ] Fluxo de avaliador não permite escalada a Site Admin (#13482).
- [ ] PDF/galley renderiza corretamente (#13616).
- [ ] RJP/OJS funcionando nos fluxos críticos validados.

**Evidências:** checklist de amostragem e resultado; teste de escalada de papel;
verificação de render de PDF; consultas de conferência (somente leitura).

---

### T-006 - Otimizar imagem Docker (menor tamanho possível)

**Título sugerido:** `[rjp-ojs][sprint-010] Otimizar tamanho da imagem OJS 3.3.0-24`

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

**Título sugerido:** `[rjp-ojs][sprint-010] Consolidar runbook e evidências da migração 3.3.0-24`

**Escopo**
- Atualizar plano com status real, comandos executados e evidências.
- Registrar pendências/bloqueios e decisão de próximos passos (3.3.0-25 com
  PHP 8.3, ou OJS 3.5 LTS).

**Critérios de aceite**
- [ ] Plano atualizado com status por tarefa.
- [ ] Runbook reproduzível.
- [ ] Evidências anexadas/referenciadas.

## 8. Riscos e mitigação

- **Iniciar sem backup (risco de perda de dados).** Backup obrigatório em
  `assets/bkp/rjp-ojs-db-ojs-3.3.0-24.sql` + cópia de volumes antes de T-003.
- **Contas já comprometidas** (escalada #13482 explorada antes do upgrade) não
  são revertidas pela migração — executar auditoria na T-001.
- **Drift de versão** (`3_3_0-15`/`3_3_0-23`/`3_3_0-24`) causar build/upgrade
  inconsistente — unificar todos os pontos na T-002.
- **`base_url`/`SERVERNAME` divergente** causando erro de host "not allowed".
- **CVE-2026-111609 (IDOR em assinaturas)** não identificado explicitamente no
  changelog 3.3.0-24; verificar status no tracker PKP (residual a confirmar).
- **PHP 8.2 EOL em 2026-12-31**; risco de exposição após a data.
- **Regressão em fluxo de avaliador/merge de usuários/PDF** (superfícies
  alteradas) — cobrir na T-005.
- **Incompatibilidade de plugins/tema/locales** no conjunto real.
- **CRLF em scripts de entrypoint** (issue conhecida #7) quebrando startup.
- **Otimização de imagem** pode remover arquivo necessário se
  `exclude.list`/camadas forem alterados sem validação.

## 9. Evidências a registrar

- [ ] Backup DB em `assets/bkp/rjp-ojs-db-ojs-3.3.0-24.sql` + arquivos/config (caminho e data).
- [ ] Relatório de auditoria de contas admin/plugins/logs.
- [ ] Log de build da imagem 3.3.0-24.
- [ ] Saída de `php -v`, `nginx -t`, `php-fpm -t`.
- [ ] Saída do `ojs-upgrade`.
- [ ] `docker compose ps` e logs pós-upgrade.
- [ ] Evidência de versão 3.3.0-24 (`version.xml`/UI).
- [ ] Checklist de amostragem + teste de escalada (#13482) + render PDF (#13616).
- [ ] Tabela de tamanho da imagem antes/depois.
- [ ] Evidência de RJP/OJS funcionando (fluxos críticos).

## 10. Definição de pronto (DoD)

- [ ] Todos os critérios de sucesso da seção 3 atendidos.
- [ ] Todos os AC das T-001 a T-007 verdes.
- [ ] Escalada #13482 comprovadamente fechada (teste negativo documentado).
- [ ] Evidências da seção 9 registradas e referenciadas no plano.
- [ ] Runbook reproduzível e versionado.
- [ ] Versão instalada confirmada = 3.3.0-24 por `version.xml`/UI.
- [ ] Issue(s) de execução criada(s) e encerrada(s) com `Closes`; bump de
  versão aplicado pela ferramenta; integração em `develop` por merge local
  `--no-ff` após QA verde.
- [ ] Próximo passo (3.3.0-25) registrado.
