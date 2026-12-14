# Compatibilidade e migra??o - OJS 3.5.0-7 ? PHP

| Campo | Valor |
|-------|-------|
| **Objeto** | Open Journal Systems **3.5.0-7 LTS** (tag `3_5_0-7`) |
| **Release** | `3.5.0.7` - 2026-12-04 |
| **Fonte oficial** | `dbscripts/xml/version.xml` (tag `3_5_0-7`, PKP); `lib/pkp/composer.json` (tag `3_5_0-7`); `docs/release-notes/README-3.5.0` (se??o 3.5.0-7) |
| **Data de corte** | **2026-12-14** |
| **Escopo** | Compatibilidade OJS 3.5.0-7 ? PHP; orienta??o de migra??o incremental do subprojeto `versions/rjp-ojs` |
| **M?todo** | Leitura de fontes oficiais PKP (GitHub raw: version.xml, composer.json, release notes) + estado local de `versions/rjp-ojs` + guia de upgrade PKP; p?ginas docs.pkp.sfu.ca protegidas por Anubis (acesso indireto via release notebook/guia conhecido) |
| **Lacuna** | `https://docs.pkp.sfu.ca/learning-ojs/about-ojs/en/#whats-new` e `https://docs.pkp.sfu.ca/dev/release-notebooks/en/3.5-release-notebook` retornaram bloqueio Anubis no fetch autom?tico; conte?do de 3.5.0-7 confirmado pelo `README-3.5.0` no tag oficial. |
| **Vers?o** | 0.1.0 |
| **Autor** | Ricardo Brito do Nascimento (Britodfbr) <brito@incolume.com.br> |
| **Coautor** | Alfred (OpenCode) <dev@incolume.com.br> |

---

## 1. Regra de migra??o (PKP)

Conforme o guia oficial de upgrade (<https://docs.pkp.sfu.ca/dev/upgrade-guide/en/>): saltos pequenos (ex.: 3.3.0-6 ? 3.3.0-7) tendem a menor risco; saltos grandes (ex.: 2.4 ? 3.2) s?o complexos. **Para evitar problemas, a migra??o do `rjp-ojs` deve ser feita vers?o por vers?o**, validando cada etapa (backup, upgrade, smoke test) antes de avan?ar para a pr?xima.

## 2. Contexto desta vers?o

- **Linha:** 3.5 LTS (patch LTS mais recente no tag oficial em 2026-12-14).
- **Vers?o anterior imediata (refer?ncia):** 3.5.0-6 (`3.5.0.6`, 2026-10-31).
- **Pacote:** <https://pkp.sfu.ca/ojs/download/ojs-3.5.0-7.tar.gz>
- **PHP m?nimo (composer):** 8.2.0 (`require.php: ^8.2`, `platform.php: 8.2.0`).
- **Extens?es PHP requeridas (composer):** `bcmath`, `gd`, `intl`, `mbstring`, `xml`, `zip`.
- **PHP mais recente compat?vel (orienta??o):** 8.3.x recomendado; 8.4.x/8.5.x esperados por `^8.2`, por?m **validar em homologa??o** antes de produ??o (ver changelog PHP: <https://www.php.net/ChangeLog-8.php>).
- **Laravel:** 12.x (`laravel/framework: ^12.0`).
- **Linha 3.5 LTS:** mudan?a major em rela??o a 3.4/3.3 (Laravel 12, PHP ? 8.2, dashboard/workflow novo, convites, ORCID, JATS, config `app_key`/`[schedule]`/`[cache]`).

### Delta resumido (3.5.0-7 LTS)

Build 3.5.0-7 (2026-12-04): corre??es de estabilidade, acessibilidade, upgrade/migra??o, DOI/Datacite/Crossref, ORCID, importa??o/exporta??o, API, e-mail, JATS, sitemap/OAI, e seguran?a/higiene. Destaques (release notes oficiais):

- Upgrade/migra??o: corre??o de migra??o de c?digos de regi?o (#11758), migra??o de `supportedDefaultSubmissionLocale` por contexto (#13562), preserva??o de pap?is/usu?rios (#13552), filtros de importa??o atualizados no upgrade (#13895), corre??o de locale renomeados (#13778, #13779).
- Seguran?a/higiene: desabilita carregamento de entidades XML externas (#12977), valida??o ROR (#12899, #13847), valida??o de tipo de arquivos de contexto (#13512), higiene de arquivos p?blicos (#13560), checagem de IDs em upload/galley (#13694, #13711, #13967), restri??o de redirect `signOutAsUser` (#13971), melhorias de sa?da/template (#13952, #13958, #13964, #13966), API keys com mais entropia (hist?rico 3.5.0-5, #12951).
- DOI/metadados: falhas de dep?sito Crossref/DataCite sem erro vis?vel (#13591, #13860), exporta??o DOAJ (#13599), t?tulos com `&`/it?lico (#13807), busca por DOI (#13744).
- ORCID/afilia??es: corre??es de ORCID (#13847, #13517) e afilia??es/ROR (#12520, #13877, #13882, #13459).
- API/workflow: corre??es de usu?rios/convites/pap?is (#13438, #13494, #13299, #13313), busca OAI (#12917, #13566), sitemap (#13789), web feed (#13644).

Ver `docs/release-notes/README-3.5.0` (se??o 3.5.0-7) para lista completa.

### Seguran?a / hardening

3.5.0-7 ? patch LTS sobre 3.5.0-6: inclui corre??es adicionais de seguran?a/controle de acesso e higiene (XXE #12977, valida??es de arquivos/IDs, redirect, output escaping). Recomenda??o: **n?o permanecer em 3.5.0-0..6**; adotar 3.5.0-7.

## 3. Matriz de compatibilidade - OJS 3.5.0-7 ? PHP

| PHP | Veredito para 3.5.0-7 | Observa??o |
|---|---|---|
| 8.2.x | **M?nimo suportado** (`^8.2` / platform 8.2.0) | Base de compatibilidade do composer PKP. |
| 8.3.x | **Recomendado** para rjp-ojs | Melhor equil?brio para produ??o na linha 8.x; validar extens?es/plugins. |
| 8.4.x | Esperado por constraint `^8.2`, mas **validar em homologa??o** | Confirmar plugins/tema e extens?es. |
| 8.5.x | Esperado por constraint `^8.2`, mas **validar em homologa??o** | Vers?o recente (ver <https://www.php.net/ChangeLog-8.php>); n?o assumir sem smoke test. |
| < 8.2 | Incompat?vel | Fora do constraint do PKP. |

## 4. Estado observado do subprojeto `versions/rjp-ojs` (base para migra??o)

| Artefato | Estado observado | Impacto |
|---|---|---|
| `Dockerfile` | ARG `OJS_VERSION=3_3_0-15` (assets) e `3_3_0-23` (runtime) | Inconsist?ncia cr?tica; unificar antes de migrar |
| `docker-compose.yml` / `dotenv` | default `3_3_0-23` | Atualizar para a vers?o alvo da etapa |
| Runtime | `php:8.2-fpm-alpine` (observado em artefatos anteriores) | Atende m?nimo 8.2; recomendado avaliar **PHP 8.3** na migra??o para 3.5 |
| DB/volumes | PostgreSQL 16; volumes `pgdata/db/private/public/config` existentes | Upgrade com dados; backup obrigat?rio |

## 5. Passo de migra??o recomendado (incremental)

1. **Backup** (DB dump + `volumes/private` + `volumes/public` + `volumes/config`).
2. **Ajustar** `Dockerfile`/compose/dotenv para `OJS_VERSION=3_5_0-7` (um ?nico ARG) e base PHP `8.3-fpm-alpine` (recomendado) ou `8.2-fpm-alpine` (m?nimo).
3. **Revisar `config.inc.php`** conforme `config.TEMPLATE.inc.php` da 3.5 (`app_key`, `[schedule]`, `[cache]`, filas, sess?es/cookies).
4. **Build/Up**: `docker compose build --no-cache ojs && docker compose up -d`.
5. **Upgrade**: `docker compose exec ojs ojs-upgrade` (ou fluxo oficial equivalente).
6. **Validar**: vers?o instalada `3.5.0.7`, login, submiss?o, revis?o, decis?o, publica??o, DOI/OAI, PDF/galley, e-mails, tarefas agendadas, logs.
7. S? promover ap?s homologa??o completa com c?pia dos dados.

## 6. Riscos e pend?ncias

- Salto 3.3 ? 3.5 ? grande: **n?o pular direto em produ??o** sem homologa??o; seguir trilha incremental por vers?o/linha.
- Plugins/tema customizados do RJP precisam valida??o na 3.5.
- P?ginas `docs.pkp.sfu.ca` com conte?do "what's new"/release notebook bloquearam fetch autom?tico (Anubis); validar manualmente antes da execu??o.
- PHP 8.4/8.5: cobertos pelo constraint `^8.2`, mas sem valida??o oficial expl?cita neste artefato; exigir smoke test.
- Sem issue de rastreio anterior para esta vers?o; usar issue #63.

## 7. Refer?ncias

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

**Estado:** documento gerado (rascunho t?cnico). Nenhum teste executado; nenhuma migra??o aplicada; nenhum commit realizado.
