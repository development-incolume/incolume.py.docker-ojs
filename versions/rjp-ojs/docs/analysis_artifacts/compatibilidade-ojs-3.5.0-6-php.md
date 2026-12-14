# Compatibilidade e migração — OJS 3.5.0-6 × PHP

| Campo | Valor |
|-------|-------|
| **Objeto** | Open Journal Systems **3.5.0-6 LTS** (tag `3_5_0-6`) |
| **Release** | `3.5.0.6` — 2026-10-31 |
| **Fonte oficial** | `dbscripts/xml/version.xml` (tag `3_5_0-6`, PKP); `lib/pkp/composer.json` (tag `3_5_0-6`); `docs/release-notes/README-3.5.0` |
| **Data de corte** | **2026-12-08** |
| **Escopo** | Compatibilidade OJS 3.5.0-6 × PHP; orientação de migração incremental do subprojeto `versions/rjp-ojs` |
| **Método** | Leitura de fontes oficiais PKP (GitHub raw) + estado local de `versions/rjp-ojs` + guia de upgrade PKP |
| **Lacuna de governança** | `AGENTS.md` ausente na raiz do repositório na data de corte; nenhuma issue/branch de rastreio criada nesta análise |
| **Versão** | 0.1.1 |
| **Status** | Rascunho t?cnico |
| **Autor** | Ricardo **Brito** do Nascimento (britodfbr) <brito@incolume.com.br> |
| **Coautor** | Nefário OpenCode <dev@incolume.com.br> |

---

## 1. Regra de migração (PKP)

Conforme o guia oficial de upgrade (<https://docs.pkp.sfu.ca/dev/upgrade-guide/en/>): saltos pequenos (ex.: 3.3.0-6 → 3.3.0-7) tendem a menor risco; saltos grandes (ex.: 2.4 → 3.2) são complexos. **Para evitar problemas, a migração do `rjp-ojs` deve ser feita versão por versão**, validando cada etapa (backup, upgrade, smoke test) antes de avançar para a próxima.

## 2. Contexto desta versão

- **Linha:** 3.5 LTS (mais recente no archive PKP em 2026-12-08)
- **Versão anterior imediata (referência):** 3.5.0-5
- **PHP mínimo (composer):** 8.2.0 (`require.php: ^8.2`, `platform.php: 8.2.0`)
- **PHP mais recente compatível (orientação):** 8.3.x recomendado; 8.4.x esperado por `^8.2` porém validar em homologação
- **Laravel:** 12.x (composer 3.5.0-6)
- Linha 3.5 LTS: mudança major em relação à 3.4/3.3 (Laravel 12, PHP ≥ 8.2, dashboard/workflow novo, convites, ORCID, JATS, config `app_key`/`[schedule]`/`[cache]`).

### Delta resumido
Build 3.5.0-6 (LTS): correções de segurança/controle de acesso e estabilidade (ex.: #13482 valida userGroupId reviewer, #13494 merge users admin, #13438 API usuários, #13616 desabilita isEvalSupported pdf.js/CVE-2024-4367, #13621/#13623 escape, #13030 extensão import nativo, #12977 XXE, #13335/#13344 imagens, #13294 checagem submission/file, #13560 higiene de arquivos públicos). Ver `docs/release-notes/README-3.5.0` para lista completa.

### Segurança / hardening
Inclui hardening forte (XXE, upload/import, autorização, pdf.js, escape de saída). É o patch 3.5 recomendado (não ficar em 3.5.0-0..5).

## 3. Matriz de compatibilidade — OJS 3.5.0-6 × PHP

| PHP | Veredito para 3.5.0-6 |
|---|---|
| 8.2.x | Mínimo suportado (`^8.2` / platform 8.2.0). |
| 8.3.x | **Recomendado** para rjp-ojs (suporte PHP ativo; validar extensões/plugins). |
| 8.4.x | Esperado por constraint `^8.2`, mas **validar em homologação** antes de produção. |
| < 8.2 | Incompatível. |

## 4. Estado observado do subprojeto `versions/rjp-ojs` (base para migração)

| Artefato | Estado observado | Impacto |
|---|---|---|
| `Dockerfile` | ARG `OJS_VERSION=3_3_0-15` (assets) e `3_3_0-23` (runtime) | Inconsistência crítica; unificar antes de migrar |
| `docker-compose.yml` / `dotenv` | default `3_3_0-23` | Atualizar para a versão alvo da etapa |
| Runtime | `php:8.2-fpm-alpine` (8.2.36) | Atende mínimo 8.2; recomendado avaliar **PHP 8.3** na migração para 3.5 |
| DB/volumes | PostgreSQL 16; volumes `pgdata/db/private/public/config` existentes | Upgrade com dados; backup obrigatório |

## 5. Passo de migração recomendado (incremental)

1. **Backup** (DB dump + `volumes/private` + `volumes/public` + `volumes/config`).
2. **Ajustar** `Dockerfile`/compose/dotenv para `OJS_VERSION=3_5_0-6` (um único ARG) e base PHP `8.3-fpm-alpine` (recomendado) ou `8.2-fpm-alpine` (mínimo).
3. **Revisar `config.inc.php`** conforme `config.TEMPLATE.inc.php` da 3.5 (`app_key`, `[schedule]`, `[cache]`, filas, sessões/cookies).
4. **Build/Up**: `docker compose build --no-cache ojs && docker compose up -d`.
5. **Upgrade**: `docker compose exec ojs ojs-upgrade` (ou fluxo oficial equivalente).
6. **Validar**: versão instalada `3.5.0.6`, login, submissão, revisão, decisão, publicação, DOI/OAI, PDF/galley, e-mails, tarefas agendadas, logs.
7. Só promover após homologação completa com cópia dos dados.

## 6. Riscos e pendências

- Salto 3.3→3.5 é grande: **não pular direto em produção** sem homologação; seguir trilha incremental por versão/linha.
- Plugins/tema customizados do RJP precisam validação na 3.5.
- `docs/README.md` da tag 3.5.0-6 retornou 404 no raw GitHub no teste; confirmar requisitos no tarball oficial.
- Sem `AGENTS.md` na raiz e sem issue de rastreio (governança pendente).

## 7. Referências

- PKP upgrade guide: <https://docs.pkp.sfu.ca/dev/upgrade-guide/en/>
- Archive OJS: <https://pkp.sfu.ca/software/ojs/download/archive/>
- version.xml `3.5.0-6`: <https://raw.githubusercontent.com/pkp/ojs/3_5_0-6/dbscripts/xml/version.xml>
- composer pkp-lib `3.5.0-6`: <https://raw.githubusercontent.com/pkp/pkp-lib/3_5_0-6/composer.json>
- Release notes (linha 3.5): <https://raw.githubusercontent.com/pkp/ojs/3_5_0-6/docs/release-notes/README-3.5.0>

---

**Estado:** documento gerado (rascunho técnico). Nenhum teste executado; nenhuma migração aplicada; nenhum commit realizado. Pendências de governança: criar issue de rastreio antes de commit/alterações adicionais e alinhar versionamento do subprojeto (`pyproject.toml`/`IMAGE_TAG`) conforme regra do projeto.
