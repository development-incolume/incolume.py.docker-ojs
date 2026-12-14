# Plano Sprint 032 — rjp-ojs (Atualização PHP 8.4 → 8.6 no OJS 3.5.0-6)

| Campo | Valor |
|---|---|
| **Data** | 2026-12-08 |
| **Versão** | 0.1.3 |
| **Status** | Postergado (replanejado da Sprint 032) |
| **Subprojeto** | `versions/rjp-ojs` |
| **Issue de rastreio (plano)** | https://github.com/development-incolume/incolume.py.docker-ojs/issues/12 |
| **Roadmap** | Sprints 002–031 projetadas a partir dos documentos de compatibilidade em `versions/rjp-ojs/docs/analysis_artifacts/`; Sprint 032 = última fase (atualização de PHP) |
| **Referência PHP** | https://www.php.net/supported-versions.php (consultado em 2026-12-08) |
| **Destino** | Atualizar runtime PHP 8.4 → 8.6 mantendo OJS 3.5.0-6 e dados existentes |
| **Autor** | Ricardo **Brito** do Nascimento (britodfbr) <brito@incolume.com.br> |
| **Coautor** | Nefário OpenCode <dev@incolume.com.br> |

## 1. Objetivo

> **Posterga??o:** este plano foi postergado da Sprint 032 para a Sprint 033 (issue #65). Conte?do t?cnico preservado.

Atualizar o runtime da imagem Docker de PHP 8.4 para PHP 8.6 no ambiente `rjp-ojs` já migrado para OJS 3.5.0-6, preservando dados/volumes existentes.

## 2. Base (php.net supported versions, 2026-12-08)

| Branch | Release inicial | Fim suporte ativo | Fim suporte segurança | Situação na data de corte |
|---|---|---|---|---|
| 8.4 | 2024-11-21 | 2026-12-31 | 2028-12-31 | Suportada; suporte ativo termina em 2026-12-31 |
| 8.5 | 2025-11-20 | 2027-12-31 | 2029-12-31 | Suportada |
| 8.6 | 2026-11-19 | 2028-12-31 | 2030-12-31 | Suportada (branch mais recente) |

**Leitura:** PHP 8.4 permanece com suporte de segurança até 2028-12-31, mas o suporte ativo termina em 2026-12-31. PHP 8.6 amplia a janela (ativo até 2028-12-31, segurança até 2030-12-31).


## 2.1 Escopo de stack (sprint)

| Componente | Versão/valor | Observação |
|---|---|---|
| OJS (alvo) | 3.5.0-6 (tag `3_5_0-6`) | Atualização de runtime PHP (sem migração de versão OJS) |
| PHP (runtime) | 8.6.x (`php:8.6-fpm-alpine`) — alvo; origem 8.4.x | Conforme objetivo da sprint (8.4 → 8.6) |
| Alpine (base) | Alpine (base da imagem `php` oficial `-alpine`; versão exata a confirmar no build) | Confirmar tag/digest no build |
| Web server | nginx (Alpine) + php-fpm | Conforme stack do subprojeto |
| PostgreSQL | 16-alpine | Driver: PostgreSQL (driver `pgsql`/`pdo_pgsql`) |
| Framework PHP | pkp-lib (framework OJS/PKP) + Laravel (versão conforme `lib/pkp/composer.lock` da tag 3.5.0-6) + Smarty/templates (conforme linha) | Confirmar versões no `composer.lock` da tag OJS alvo |
| Plugins | Plugins padrão do OJS 3.5.0-6 + plugins locais `rjp-ojs` (validar compatibilidade) | Sem upgrade fora da linha alvo |
| Node/build assets | Conforme toolchain da tag OJS 3.5.0-6 | Ver `package.json`/lock da tag |

## 3. Premissas e restrições

- **OJS alvo**: 3.5.0-6 (sem mudança de versão OJS nesta sprint).
- **Migração de runtime**: PHP 8.4 → PHP 8.6.
- **Dados/volumes**: preservar `volumes/pgdata`, `volumes/private`, `volumes/public`, `volumes/config`.
- **Compatibilidade OJS/PHP 8.6**: premissa a validar antes do cutover (matriz oficial PKP/OJS 3.5.x + testes de smoke). Não assumir compatibilidade sem evidência.
- **Extensões PHP**: manter conjunto exigido pelo OJS/stack (incluindo pgsql/pdo_pgsql, intl, gd, zip, xml, mbstring etc.).
- **Sem commit de segredos**.
- **Issue tracker**: https://github.com/development-incolume/incolume.py.docker-ojs/issues.

## 4. Critério de sucesso

- [ ] Imagem Docker do `rjp-ojs` construída com PHP 8.6.
- [ ] Stack sobe com volumes existentes.
- [ ] OJS 3.5.0-6 acessível e funcional (HTTP/HTTPS, login/tela inicial).
- [ ] `php -v` no container reporta PHP 8.6.x.
- [ ] Sem regressão crítica em logs (PHP-FPM/nginx/OJS).
- [ ] Conteúdo existente acessível após subida.

## 5. Sequência e execução paralela

### Trilha crítica

1. T-001 Validar compatibilidade OJS 3.5.0-6 × PHP 8.6.
2. T-002 Backup/rollback.
3. T-003 Atualizar Dockerfile/compose para PHP 8.6.
4. T-004 Build e smoke técnico.
5. T-005 Subir stack com volumes existentes e validar web/OJS.
6. T-006 Validar conteúdo e regressão.
7. T-007 Otimização/limpeza e evidências.

### Paralelismo recomendado

- **Paralelo A:** T-001 (compatibilidade/extensões) || T-002 (backup/rollback).
- **Paralelo B:** T-003 (ajuste Dockerfile) pode iniciar após T-001 definir tag base; T-007 (preparação de checklist) em paralelo.
- **Sequencial obrigatório:** T-004 depende de T-003; T-005 depende de T-002+T-004; T-006 depende de T-005.

```text
T-001 compatibilidade PHP 8.6 ----\
                                   +--> T-003 Dockerfile/PHP 8.6 --> T-004 build/smoke --> T-005 subir+web --> T-006 conteúdo/regressão --> T-007 evidências
T-002 backup/rollback -------------/
```

## 6. Tarefas detalhadas (prontas para abertura como issues)

### T-001 — Validar compatibilidade OJS 3.5.0-6 × PHP 8.6

**Título sugerido:** `[rjp-ojs][sprint-032] Validar compatibilidade do OJS 3.5.0-6 com PHP 8.6`

**Escopo**
- Confirmar suporte/compatibilidade do OJS 3.5.0-6 com PHP 8.6 (docs PKP, release notes, issues).
- Confirmar extensões PHP necessárias e mudanças do PHP 8.6 (migration guide).

**Critérios de aceite**
- [ ] Matriz de compatibilidade registrada (fonte + data).
- [ ] Lista de extensões/configurações PHP validada.
- [ ] Bloqueios identificados (ou “sem bloqueio conhecido”).

**Evidências**
- Links oficiais, nota de compatibilidade no plano.

---

### T-002 — Backup e rollback

**Título sugerido:** `[rjp-ojs][sprint-032] Backup e rollback antes da atualização PHP 8.6`

**Escopo**
- Backup de DB, `private`, `public`, `config`.
- Definir rollback para imagem PHP 8.4 anterior.

**Critérios de aceite**
- [ ] Backup concluído.
- [ ] Rollback documentado e testável.

---

### T-003 — Atualizar Dockerfile/compose para PHP 8.6

**Título sugerido:** `[rjp-ojs][sprint-032] Atualizar runtime Docker para PHP 8.6`

**Escopo**
- Trocar imagem base para `php:8.6-fpm-alpine` (ou tag equivalente validada).
- Revisar extensões, pacotes de sistema e configurações PHP.
- Manter `OJS_VERSION`/versão OJS inalterados (3.5.0-6).

**Critérios de aceite**
- [ ] Dockerfile/compose atualizados para PHP 8.6.
- [ ] Build sem erro.
- [ ] `php -v` = 8.6.x.

---

### T-004 — Build e smoke técnico

**Título sugerido:** `[rjp-ojs][sprint-032] Build e smoke técnico PHP 8.6`

**Escopo**
- Build da imagem.
- Smoke: `php -v`, `php-fpm -t`, `nginx -t`, extensões carregadas.

**Critérios de aceite**
- [ ] Build ok.
- [ ] Testes de configuração ok.
- [ ] Extensões críticas presentes.

---

### T-005 — Subir stack e validar OJS 3.5.0-6

**Título sugerido:** `[rjp-ojs][sprint-032] Validar OJS 3.5.0-6 em PHP 8.6`

**Escopo**
- Subir stack com volumes existentes.
- Validar acesso web e operação básica.

**Critérios de aceite**
- [ ] Container ativo.
- [ ] HTTP/HTTPS respondem.
- [ ] OJS 3.5.0-6 funcional.

---

### T-006 — Validar conteúdo e regressão

**Título sugerido:** `[rjp-ojs][sprint-032] Validar conteúdo e regressão após PHP 8.6`

**Escopo**
- Amostragem de dados/arquivos existentes.
- Revisar logs por warnings/errors críticos.

**Critérios de aceite**
- [ ] Conteúdo acessível.
- [ ] Sem regressão crítica.

---

### T-007 — Otimização e evidências

**Título sugerido:** `[rjp-ojs][sprint-032] Otimizar imagem PHP 8.6 e consolidar evidências`

**Escopo**
- Medir tamanho antes/depois.
- Aplicar otimizações seguras.
- Consolidar runbook/evidências.

**Critérios de aceite**
- [ ] Antes/depois documentado.
- [ ] Evidências completas.

## 7. Runbook mínimo (rascunho)

```powershell
# 1) Backup (obrigatório)
docker compose -f versions/rjp-ojs/docker-compose.yml exec -T pgsql pg_dump -U ojs ojs > .tmp/backup-ojs-pre-php86.sql

# 2) Build
docker compose -f versions/rjp-ojs/docker-compose.yml build ojs

# 3) Subir
docker compose -f versions/rjp-ojs/docker-compose.yml up -d

# 4) Validar runtime
docker compose -f versions/rjp-ojs/docker-compose.yml exec ojs php -v
docker compose -f versions/rjp-ojs/docker-compose.yml exec ojs php-fpm -t

# 5) Validar web
curl -I http://localhost:8081
```

## 8. Riscos

- OJS 3.5.0-6 pode não ter compatibilidade validada com PHP 8.6 no momento da execução.
- Extensões/pacotes da imagem base PHP 8.6 podem mudar comportamento.
- Regressões silenciosas em plugins/tema.

## 9. Fora de escopo

- Upgrade/downgrade do OJS.
- Migração de SGBD.
- Mudanças de infraestrutura além da imagem/runtime PHP.
