# Compatibilidade e migração - OJS 3.5.0-7 → PHP

| Campo | Valor |
|-------|-------|
| **Objeto** | Open Journal Systems **3.5.0-7 LTS** (tag `3_5_0-7`) |
| **Release** | `3.5.0.7` - 2026-12-04 |
| **Fonte oficial** | `dbscripts/xml/version.xml` (tag `3_5_0-7`, PKP); `lib/pkp/composer.json` (tag `3_5_0-7`); `docs/release-notes/README-3.5.0` (seção 3.5.0-7) |
| **Data de corte** | **2026-12-14** |
| **Escopo** | Compatibilidade OJS 3.5.0-7 × PHP; orientação de migração incremental do subprojeto `versions/rjp-ojs` |
| **Método** | Leitura de fontes oficiais PKP (GitHub raw: version.xml, composer.json, release notes) + estado local de `versions/rjp-ojs` + guia de upgrade PKP; páginas docs.pkp.sfu.ca protegidas por Anubis (acesso indireto via release notebook/guia conhecido) |
| **Lacuna** | `https://docs.pkp.sfu.ca/learning-ojs/about-ojs/en/#whats-new` e `https://docs.pkp.sfu.ca/dev/release-notebooks/en/3.5-release-notebook` retornaram bloqueio Anubis no fetch automático; conteúdo de 3.5.0-7 confirmado pelo `README-3.5.0` no tag oficial. |
| **Versão** | 0.1.1 |
| **Status** | Rascunho t?cnico |
| **Autor** | Ricardo Brito do Nascimento (Britodfbr) <brito@incolume.com.br> |
| **Coautor** | Alfred (OpenCode) <dev@incolume.com.br> |

---

## 1. Regra de migração (PKP)

Conforme o guia oficial de upgrade (<https://docs.pkp.sfu.ca/dev/upgrade-guide/en/>): saltos pequenos (ex.: 3.3.0-6 → 3.3.0-7) tendem a menor risco; saltos grandes (ex.: 2.4 → 3.2) são complexos. **Para evitar problemas, a migração do `rjp-ojs` deve ser feita versão por versão**, validando cada etapa (backup, upgrade, smoke test) antes de avançar para a próxima.

## 2. Contexto desta versão

- **Linha:** 3.5 LTS (patch LTS mais recente no tag oficial em 2026-12-14).
- **Versão anterior imediata (referência):** 3.5.0-6 (`3.5.0.6`, 2026-10-31).
- **Pacote:** <https://pkp.sfu.ca/ojs/download/ojs-3.5.0-7.tar.gz>
- **PHP mínimo (composer):** 8.2.0 (`require.php: ^8.2`, `platform.php: 8.2.0`).
- **Extensões PHP requeridas (composer):** `bcmath`, `gd`, `intl`, `mbstring`, `xml`, `zip`.
- **PHP mais recente compatível (orientação):** 8.3.x recomendado; 8.4.x/8.5.x esperados por `^8.2`, porém **validar em homologação** antes de produção (ver changelog PHP: <https://www.php.net/ChangeLog-8.php>).
- **Laravel:** 12.x (`laravel/framework: ^12.0`).
- **Linha 3.5 LTS:** mudança major em relação a 3.4/3.3 (Laravel 12, PHP ≥ 8.2, dashboard/workflow novo, convites, ORCID, JATS, config `app_key`/`[schedule]`/`[cache]`).

### Delta resumido (3.5.0-7 LTS)

Build 3.5.0-7 (2026-12-04): correções de estabilidade, acessibilidade, upgrade/migração, DOI/DataCite/Crossref, ORCID, importação/exportação, API, e-mail, JATS, sitemap/OAI e segurança/higiene. Destaques (release notes oficiais):

- Upgrade/migração: correção de migração de códigos de região (#11758), migração de `supportedDefaultSubmissionLocale` por contexto (#13562), preservação de papéis/usuários (#13552), filtros de importação atualizados no upgrade (#13895), correção de locales renomeados (#13778, #13779).
- Segurança/higiene: desabilita carregamento de entidades XML externas (#12977), validação ROR (#12899, #13847), validação de tipo de arquivos de contexto (#13512), higiene de arquivos públicos (#13560), checagem de IDs em upload/galley (#13694, #13711, #13967), restrição de redirect `signOutAsUser` (#13971), melhorias de saída/template (#13952, #13958, #13964, #13966), API keys com mais entropia (histórico 3.5.0-5, #12951).
- DOI/metadados: falhas de depósito Crossref/DataCite sem erro visível (#13591, #13860), exportação DOAJ (#13599), títulos com `&`/itálico (#13807), busca por DOI (#13744).
- ORCID/afiliações: correções de ORCID (#13847, #13517) e afiliações/ROR (#12520, #13877, #13882, #13459).
- API/workflow: correções de usuários/convites/papéis (#13438, #13494, #13299, #13313), busca OAI (#12917, #13566), sitemap (#13789), web feed (#13644).

Ver `docs/release-notes/README-3.5.0` (seção 3.5.0-7) para a lista completa.

### Segurança / hardening

3.5.0-7 é patch LTS sobre 3.5.0-6: inclui correções adicionais de segurança/controle de acesso e higiene (XXE #12977, validações de arquivos/IDs, redirect, output escaping). Recomendação: **não permanecer em 3.5.0-0..6**; adotar 3.5.0-7.

## 3. Matriz de compatibilidade - OJS 3.5.0-7 × PHP

| PHP | Veredito para 3.5.0-7 | Observação |
|---|---|---|
| 8.2.x | **Mínimo suportado** (`^8.2` / platform 8.2.0) | Base de compatibilidade do composer PKP. |
| 8.3.x | **Recomendado** para rjp-ojs | Melhor equilíbrio para produção na linha 8.x; validar extensões/plugins. |
| 8.4.x | Esperado por constraint `^8.2`, mas **validar em homologação** | Confirmar plugins/tema e extensões. |
| 8.5.x | Esperado por constraint `^8.2`, mas **validar em homologação** | Versão recente (ver <https://www.php.net/ChangeLog-8.php>); não assumir sem smoke test. |
| < 8.2 | Incompatível | Fora do constraint do PKP. |

## 4. Estado observado do subprojeto `versions/rjp-ojs` (base para migração)

| Artefato | Estado observado | Impacto |
|---|---|---|
| `Dockerfile` | ARG `OJS_VERSION=3_3_0-15` (assets) e `3_3_0-23` (runtime) | Inconsistência crítica; unificar antes de migrar |
| `docker-compose.yml` / `dotenv` | default `3_3_0-23` | Atualizar para a versão alvo da etapa |
| Runtime | `php:8.2-fpm-alpine` (observado em artefatos anteriores) | Atende mínimo 8.2; recomendado avaliar **PHP 8.3** na migração para 3.5 |
| DB/volumes | PostgreSQL 16; volumes `pgdata/db/private/public/config` existentes | Upgrade com dados; backup obrigatório |

## 5. Passo de migração recomendado (incremental)

1. **Backup** (DB dump + `volumes/private` + `volumes/public` + `volumes/config`).
2. **Ajustar** `Dockerfile`/compose/dotenv para `OJS_VERSION=3_5_0-7` (um único ARG) e base PHP `8.3-fpm-alpine` (recomendado) ou `8.2-fpm-alpine` (mínimo).
3. **Revisar `config.inc.php`** conforme `config.TEMPLATE.inc.php` da 3.5 (`app_key`, `[schedule]`, `[cache]`, filas, sessões/cookies).
4. **Build/Up**: `docker compose build --no-cache ojs && docker compose up -d`.
5. **Upgrade**: `docker compose exec ojs ojs-upgrade` (ou fluxo oficial equivalente).
6. **Validar**: versão instalada `3.5.0.7`, login, submissão, revisão, decisão, publicação, DOI/OAI, PDF/galley, e-mails, tarefas agendadas, logs.
7. Só promover após homologação completa com cópia dos dados.

## 6. Riscos e pendências

- Salto 3.3 → 3.5 é grande: **não pular direto em produção** sem homologação; seguir trilha incremental por versão/linha.
- Plugins/tema customizados do RJP precisam validação na 3.5.
- Páginas `docs.pkp.sfu.ca` com conteúdo "what's new"/release notebook bloquearam fetch automático (Anubis); validar manualmente antes da execução.
- PHP 8.4/8.5: cobertos pelo constraint `^8.2`, mas sem validação oficial explícita neste artefato; exigir smoke test.
- Sem issue de rastreio anterior para esta versão; usar issue #63.

## 7. Referências

- PKP upgrade guide: <https://docs.pkp.sfu.ca/dev/upgrade-guide/en/>
- Download OJS 3.5.0-7: <https://pkp.sfu.ca/ojs/download/ojs-3.5.0-7.tar.gz>
- Archive OJS: <https://pkp.sfu.ca/software/ojs/download/archive/>
- Release notebook 3.5 (PKP): <https://docs.pkp.sfu.ca/dev/release-notebooks/en/3.5-release-notebook>
- What's new in OJS 3.5 (PKP): <https://docs.pkp.sfu.ca/learning-ojs/about-ojs/en/#whats-new>
- PHP 8 changelog: <https://www.php.net/ChangeLog-8.php>
- version.xml `3.5.0-7`: <https://raw.githubusercontent.com/pkp/ojs/3_5_0-7/dbscripts/xml/version.xml>
- composer pkp-lib `3.5.0-7`: <https://raw.githubusercontent.com/pkp/pkp-lib/3_5_0-7/composer.json>
- Release notes (linha 3.5): <https://raw.githubusercontent.com/pkp/ojs/3_5_0-7/docs/release-notes/README-3.5.0>

---

**Estado:** documento revisado (texto/encoding corrigidos). Nenhum teste executado; nenhuma migração aplicada.
