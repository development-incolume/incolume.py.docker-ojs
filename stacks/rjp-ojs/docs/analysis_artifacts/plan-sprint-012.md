# Plano Sprint 012 - rjp-ojs (Migração OJS 3.3.0-25 -> 3.4.0-0)

| Campo | Valor |
|---|---|
| **Data** | 2026-12-11 |
| **Versão** | 0.1.3 |
| **Status** | Proposto |
| **Subprojeto** | `versions/rjp-ojs` |
| **Issue de rastreio** | #33 (https://github.com/development-incolume/incolume.py.docker-ojs/issues/33) |
| **Sprint anterior** | Sprint 011 (`plan-sprint-011.md`; origem 3.3.0-24 -> 3.3.0-25, a confirmar) |
| **Artefato base** | `versions/rjp-ojs/docs/analysis_artifacts/compatibilidade-ojs-3.4.0-0-php.md` |
| **Destino** | Migração de linha OJS 3.3.0-25 -> 3.4.0-0 (tag `3_4_0-0`), com imagem Docker compatível, banco/conteúdo migrado e validação de plataforma PHP |
| **Autor** | Ricardo **Brito** do Nascimento (britodfbr) <brito@incolume.com.br> |
| **Coautor** | Nefário OpenCode <dev@incolume.com.br> |

## 1. Objetivo

Migrar o `rjp-ojs` de OJS **3.3.0-25** (linha 3.3 LTS) para OJS **3.4.0-0**
(tag `3_4_0-0`, release `3.4.0.0` de 2023-06-09). Esta é uma **mudança de linha
maior**: 3.4 troca a base de plataforma (Laravel 9, Flysystem 3, DBAL 3,
Guzzle 7, Symfony Mailer 6, TinyMCE 5.7+) e eleva o PHP mínimo de `7.3.0` para
**`8.0.2`**. Sucesso: container funcionando com OJS 3.4.0-0, conteúdo migrado,
RJP/OJS operando nos fluxos críticos e **requisitos PHP/plataforma atendidos e
documentados**.

> **Alerta do artefato base (obrigatório registrar):** o próprio
> `compatibilidade-ojs-3.4.0-0-php.md` **não recomenda** migrar 3.3.0-25 ->
> 3.4.0-0 para produção: 3.4.0-0 é de 2023-06-09 e **não contém** as correções
> de segurança acumuladas na linha 3.3 até 3.3.0-25 (2026-12-04). Migrar para
> 3.4.0-0 representa **regressão de segurança**. Este plano só avança com
> decisão explícita registrada; o caminho recomendado pelo artefato é avaliar em
> laboratório isolado ou ir para a 3.4.x mais recente/3.5 LTS em projeto
> dedicado. **Decisão de negócio pendente: a confirmar antes da execução.**

## 2. Premissas e restrições

- **Pré-condição:** instância em OJS **3.3.0-25** íntegra, com backup validado.
  Migração versão a versão, conforme regra PKP
  (<https://docs.pkp.sfu.ca/dev/upgrade-guide/en/>).
- **Versão alvo:** OJS **3.4.0-0** (tag `3_4_0-0`), conforme artefato base. Não
  avançar para 3.4.0-1 nesta sprint.
- **PHP:** mínimo técnico `8.0.2` (composer platform); runtime atual
  `php:8.2-fpm-alpine` (8.2.36) **atende** o mínimo. Matriz do artefato:
  - 7.3/7.4: incompatível (Laravel 9 exige ^8.0.2).
  - 8.0: mínimo técnico, EOL — não usar em produção.
  - 8.1: não recomendado (EOL).
  - **8.2: compatível, possível no curto prazo** — manter 8.2.36.
  - 8.3+: **não alvo** do 3.4.0-0 sem validação — não usar nesta sprint.
- **SGBD:** PostgreSQL **16-alpine** (compose atual), driver `postgres`.
- **Fonte de conteúdo (migração in-place):** `volumes/pgdata`, `volumes/private`,
  `volumes/public`, `volumes/config`.
- **Sem upgrade fora da linha alvo:** não migrar para 3.4.0-1+ nem 3.5 nesta
  sprint.
- **Backup obrigatório antes do upgrade** (DB + arquivos + config). Sem backup
  validado, não iniciar T-003.
- **Não usar `OJS_CLI_INSTALL=1`** em instância já instalada.
- **Sem commit de segredos**: `.env` não versionado com credenciais reais.
- **Config obrigatória da linha 3.4:** migrar formatos de data/hora
  (`strftime` -> `datetime.format`), nova seção `[queues]`, remoção de
  `i18n.client_charset`, revisão de códigos de locale (`en_US` -> `en`),
  `captcha.captcha_on_login`, `allowed_hosts`/`session_samesite`/`force_ssl`.


## 2.1 Escopo de stack (sprint)

| Componente | Versão/valor | Observação |
|---|---|---|
| OJS (alvo) | 3.4.0-0 (tag `3_4_0-0`) | Origem: 3.3.0-25 |
| PHP (runtime) | 8.2.36 (`php:8.2-fpm-alpine`) | PHP 8.2.36 (conservador; linha 3.3/3.4). Não usar 8.3 na linha 3.4 sem validação oficial. |
| Alpine (base) | Alpine (base da imagem `php` oficial `-alpine`; versão exata a confirmar no build) | Confirmar tag/digest no build |
| Web server | nginx (Alpine) + php-fpm | Conforme stack do subprojeto |
| PostgreSQL | 16-alpine (`postgres:16-alpine`) | Driver: PostgreSQL (driver `pgsql`/`pdo_pgsql`) |
| Framework PHP | pkp-lib (framework OJS/PKP) + Laravel (versão conforme `lib/pkp/composer.lock` da tag alvo) + Smarty/templates (conforme linha) | Confirmar versões no `composer.lock` da tag OJS alvo |
| Plugins | Plugins padrão do OJS (tag alvo) + plugins locais `rjp-ojs` (validar compatibilidade na migração) | Sem upgrade fora da linha alvo |
| Node/build assets | Conforme toolchain da tag OJS alvo | Ver `package.json`/lock da tag |

## 3. Critério de sucesso

- [ ] Container `ojs` ativo e saudável com stack Docker.
- [ ] OJS instalado/migrado na versão **3.4.0-0** (`3_4_0-0`), confirmado por
      `version.xml`/UI.
- [ ] PHP 8.2.36 atende ao mínimo `8.0.2` e está confirmado no container.
- [ ] `config.inc.php` migrado para formato 3.4 (data/hora, `[queues]`, locale).
- [ ] Acesso web funcional (HTTP/HTTPS, login/tela inicial).
- [ ] Conteúdo SGBD existente migrado e acessível (DB + arquivos + config).
- [ ] Build de assets/dependências validado (Laravel 9/Flysystem 3/DBAL 3).
- [ ] RJP/OJS operando nos fluxos críticos validados.
- [ ] Decisão sobre a regressão de segurança (3.4.0-0 antigo) registrada.

## 4. Estado atual observado (base para a migração)

> Estado conforme artefato base (`compatibilidade-ojs-3.4.0-0-php.md`, corte
> 2026-12-08). A execução da Sprint 011 ou outras alterações podem mudar estes
> valores antes da execução.

| Artefato | Estado observado | Ação planejada |
|---|---|---|
| `Dockerfile` | `ARG OJS_VERSION=3_3_0-15` (assets) e `3_3_0-23` (runtime) | Unificar em `OJS_VERSION=3_4_0-0` (assets + runtime) |
| `docker-compose.yml` / `dotenv` | default `3_3_0-23` | Ajustar para `3_4_0-0`; alinhar `IMAGE_TAG` |
| Runtime | `php:8.2-fpm-alpine` (8.2.36) | Mantém PHP 8.2.36 (atende mínimo 8.0.2); revisar extensões para stack 3.4 |
| `volumes/config/config.inc.php` | Formato 3.3 (`strftime`, sem `[queues]`) | Migrar para formato 3.4 antes/durante upgrade |
| DB/volumes | PostgreSQL 16; `pgdata/db/private/public/config` existentes | Upgrade in-place com backup obrigatório |
| Locale | Códigos `en_US` | Revisar para `en` |
| `pyproject.toml` (rjp-ojs) | Versão do subprojeto existente | Bump conforme regra (1 tarefa = 1 bump) |

## 5. Motivadores técnicos (3.4.0-0)

- **Mudança major de plataforma:** Laravel 7.x -> **9.x**; PHPMailer legado ->
  **symfony/mailer ^6.0**; Flysystem 1.x -> **3.x**; Doctrine DBAL 2.x -> **3.x**;
  Guzzle 6.5 -> **7.x**; TinyMCE 4.x -> **5.7+**.
- **PHP mínimo elevado:** de `7.3.0` para **`8.0.2`** — quebra a premissa PHP da
  linha 3.3; exige revisão de extensões e do Dockerfile.
- **Configuração:** formatos de data/hora via `datetime.format`; seção `[queues]`
  (`default_connection`, `default_queue`, `disable_jobs_run_at_shutdown`);
  remoção de `i18n.client_charset`; códigos de locale (`en_US` -> `en`);
  `captcha.captcha_on_login`; `allowed_hosts`/`session_samesite`/cookie seguro.
- **Banco:** migração de schema 3.3 -> 3.4 é major; exige `upgrade.php` e testes
  completos.
- **Risco de regressão de segurança:** 3.4.0-0 não incorpora correções
  acumuladas na linha 3.3 até 3.3.0-25.

## 6. Sequência e execução paralela

### Trilha crítica

1. T-001 Backup/rollback.
2. T-002 Ajuste de versão/plataforma (Dockerfile/PHP/config) e build 3.4.0-0.
3. T-003 Migração/upgrade sobre dados existentes (`ojs-upgrade`).
4. T-004 Validação runtime/web/versão/plataforma.
5. T-005 Validação de conteúdo e fluxos críticos.
6. T-006 Otimização de imagem (medição final).
7. T-007 Consolidação de evidências e runbook.

### Paralelismo recomendado

- **Paralelo A:** T-001 (backup) || preparação dos ajustes de build/config de
  T-002 (sem aplicar no ambiente vivo).
- **Paralelo B:** preparação de otimização (T-006) após T-002; medição final só
  após T-004/T-005.
- **Sequencial obrigatório:** T-003 depende de T-001 + T-002; T-004 depende de
  T-003; T-005 depende de T-004.

```text
T-001 backup/rollback ----\
                           +--> T-003 upgrade --> T-004 valid. web/versão --> T-005 conteúdo --> T-006 medição --> T-007
T-002 build 3.4.0-0 ------/                                ^
                                                           |
T-006 preparação otimização --------------------------------/
```

## 7. Tarefas detalhadas

### T-001 - Backup e plano de rollback

**Título sugerido:** `[rjp-ojs][sprint-012] Backup e rollback antes da migração 3.3.0-25 -> 3.4.0-0`

**Escopo**
- Backup **antes** de qualquer alteração/upgrade.
- Suspender escrita/cron durante o upgrade.
- `pg_dump` em `assets/bkp/` com nomenclatura `rjp-ojs-db-ojs-3.4.0-0.sql`.
- Cópia de `volumes/private`, `volumes/public`, `volumes/config/config.inc.php`.
- Documentar rollback (restore DB + volumes + tag de imagem anterior).

**Critérios de aceite**
- [ ] Dump PostgreSQL em `assets/bkp/rjp-ojs-db-ojs-3.4.0-0.sql` e integridade verificada.
- [ ] Backup de arquivos/config concluído.
- [ ] Passos de rollback documentados e reproduzíveis.

**Evidências**
- Caminho/tamanho/hash do backup, data/hora.

---

### T-002 - Ajuste de versão/plataforma e build OJS 3.4.0-0 (PHP 8.2.36)

**Título sugerido:** `[rjp-ojs][sprint-012] Build OJS 3.4.0-0 com PHP 8.2.36 e ajustes de plataforma`

**Escopo**
- Unificar `OJS_VERSION=3_4_0-0` em Dockerfile (assets+runtime), compose, dotenv.
- Confirmar `php:8.2-fpm-alpine` (8.2.36) >= `8.0.2`; revisar extensões
  necessárias para Laravel 9/Flysystem 3/DBAL 3 (intl, mbstring, xml, zip, gd,
  pgsql etc.).
- Preparar `config.inc.php` para formato 3.4 (data/hora, `[queues]`, remover
  `i18n.client_charset`, revisar locale `en_US` -> `en`).
- Construir imagem (`--no-cache` na primeira validação).
- Validar build de assets com o novo stack.

**Critérios de aceite**
- [ ] Build concluído sem erro.
- [ ] Imagem contém OJS 3.4.0-0.
- [ ] `OJS_VERSION` consistente em Dockerfile/compose/dotenv.
- [ ] PHP 8.2.36/alpine confirmado; mínimo 8.0.2 atendido.
- [ ] Extensões PHP validadas para o stack 3.4.
- [ ] `nginx -t` e `php-fpm -t` OK.

**Evidências**
- Log de build, `docker image ls`, `docker compose exec ojs php -v`, `php -m`,
  versão OJS no container.

---

### T-003 - Executar migração/upgrade OJS (conteúdo SGBD)

**Título sugerido:** `[rjp-ojs][sprint-012] Executar upgrade OJS para 3.4.0-0 nos volumes existentes`

**Escopo**
- Subir stack com imagem nova sobre volumes existentes.
- Garantir `OJS_CLI_INSTALL=0` (instância já instalada).
- Executar `ojs-upgrade` (wrapper de `php tools/upgrade.php upgrade`).
- Monitorar logs do upgrade e do container.

**Passos sugeridos (PowerShell, raiz do repositório)**
1. `docker compose -f versions/rjp-ojs/docker-compose.yml up -d --build`
2. `docker compose -f versions/rjp-ojs/docker-compose.yml exec ojs ojs-upgrade`
3. `docker compose -f versions/rjp-ojs/docker-compose.yml logs --tail=200 ojs`

**Critérios de aceite**
- [ ] Upgrade conclui sem erro fatal.
- [ ] Schema/dados migrados para 3.4.0-0.
- [ ] Sem loop de restart no container.
- [ ] `config.inc.php` preservado e migrado para formato 3.4.

**Evidências**
- Saída do `ojs-upgrade`, logs, status dos containers.

---

### T-004 - Validar runtime, web, versão e plataforma

**Título sugerido:** `[rjp-ojs][sprint-012] Validar container, acesso web e versão 3.4.0-0`

**Escopo**
- Validar `docker compose ps`, healthcheck do `pgsql`, resposta HTTP/HTTPS.
- Confirmar versão 3.4.0-0 por `version.xml` e/ou UI admin.
- Confirmar stack de plataforma (Laravel 9, mailer) sem erro no log.
- Verificar UI administrativa (sem segredos expostos).

**Critérios de aceite**
- [ ] Container `ojs` ativo; `pgsql` healthy.
- [ ] `http://localhost:8081` e `https://localhost:1443` respondem.
- [ ] Login/tela inicial funcional.
- [ ] Versão reportada: 3.4.0-0 (`version.xml`/UI).
- [ ] Sem erro crítico de plataforma no log.

**Evidências**
- `docker compose ps`, `curl -I`, evidência de versão, captura/nota da UI.

---

### T-005 - Validar conteúdo migrado e RJP/OJS funcionando

**Título sugerido:** `[rjp-ojs][sprint-012] Validar integridade do conteúdo e operação do RJP/OJS`

**Escopo**
- Validar dados pós-upgrade (DB + arquivos).
- Conferir revistas, usuários, submissões/arquivos públicos/privados.
- Validar fluxos críticos: home, login, submissão, fluxo editorial, galley/PDF.
- Validar tarefas agendadas (`ojs-run-scheduled`) e filas `[queues]`.

**Critérios de aceite**
- [ ] Dados principais acessíveis na interface.
- [ ] Arquivos públicos/privados acessíveis.
- [ ] Sem erros críticos de dados ausentes.
- [ ] Filas/tarefas agendadas operando.
- [ ] RJP/OJS funcionando nos fluxos críticos validados.

**Evidências**
- Checklist de amostragem, consultas de conferência (somente leitura), logs.

---

### T-006 - Otimizar imagem Docker (menor tamanho possível)

**Título sugerido:** `[rjp-ojs][sprint-012] Otimizar tamanho da imagem OJS 3.4.0-0`

**Escopo**
- Medir baseline antes/depois (`docker image ls`, `docker history`).
- Reduzir camadas/repetição de `apk`; limpar cache no mesmo layer; revisar
  `.dockerignore`; remover artefatos temporários.
- Não remover arquivos exigidos em runtime/upgrade.

**Critérios de aceite**
- [ ] Tamanho antes/depois documentado.
- [ ] Imagem final otimizada ao menor tamanho possível.
- [ ] Runtime e upgrade não quebrados.

**Evidências**
- `docker image ls`, `docker history`, tabela comparativa.

---

### T-007 - Consolidar runbook e evidências

**Título sugerido:** `[rjp-ojs][sprint-012] Consolidar runbook e evidências da migração 3.4.0-0`

**Escopo**
- Atualizar este plano com status real, comandos e evidências.
- Registrar pendências/bloqueios e decisão sobre a regressão de segurança.
- Decidir próximos passos (3.4.0-1, 3.4.x mais recente ou 3.5 LTS).

**Critérios de aceite**
- [ ] Plano atualizado com status por tarefa.
- [ ] Runbook reproduzível.
- [ ] Evidências anexadas/referenciadas.

## 8. Riscos e mitigação

| Risco | Mitigação |
|---|---|
| **Regressão de segurança** (3.4.0-0 antigo, sem correções da 3.3.0-25) | Decisão explícita registrada; restringir a laboratório ou redirecionar para 3.4.x recente/3.5 LTS |
| Iniciar sem backup (perda de dados) | Backup obrigatório em `assets/bkp/` antes de T-003 |
| PHP < 8.0.2 quebra a aplicação | Manter 8.2.36; validar `php -v` e extensões antes do upgrade |
| Config 3.3 incompatível (data/hora, `[queues]`, locale) | Migrar `config.inc.php` em T-002; validar em T-004 |
| Drift de versão (`3_3_0-15`/`3_3_0-23`/`3_4_0-0`) | Unificar todos os pontos em `3_4_0-0` |
| `base_url`/`SERVERNAME` divergente | Revisar `allowed_hosts`/`base_url` |
| Plugins/tema 3.3 incompatíveis com 3.4 | Inventariar e validar em T-005 |
| CRLF em entrypoint (issue conhecida) | Validar startup; converter se necessário |
| Otimização remover arquivo necessário | Não alterar `exclude.list` sem validação |

## 9. Evidências a registrar

- [ ] Backup DB em `assets/bkp/rjp-ojs-db-ojs-3.4.0-0.sql` + arquivos/config (caminho, data).
- [ ] Log de build da imagem 3.4.0-0.
- [ ] Saída de `php -v`, `php -m`, `nginx -t`, `php-fpm -t`.
- [ ] Saída do `ojs-upgrade`.
- [ ] `docker compose ps` e logs pós-upgrade.
- [ ] Evidência de versão 3.4.0-0 (`version.xml`/UI).
- [ ] Diff/registro do `config.inc.php` migrado (sem segredos).
- [ ] Checklist de amostragem de conteúdo migrado.
- [ ] Tabela de tamanho da imagem antes/depois.
- [ ] Registro da decisão sobre a regressão de segurança.

## 10. Definição de pronto (DoD)

- [ ] Container `ojs` saudável em OJS 3.4.0-0 com PHP 8.2.36.
- [ ] Conteúdo migrado e acessível; RJP/OJS operando nos fluxos críticos.
- [ ] `config.inc.php` em formato 3.4 e locale revisado.
- [ ] Imagem otimizada com medição antes/depois.
- [ ] Runbook e evidências consolidados.
- [ ] Decisão de segurança registrada e próximos passos definidos.
- [ ] Issue de rastreio criada e encerrada com `Closes #<id>`.
