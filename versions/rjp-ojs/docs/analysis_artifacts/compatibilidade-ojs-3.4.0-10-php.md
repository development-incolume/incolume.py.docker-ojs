# Compatibilidade e migração — OJS 3.4.0-10 × PHP

| Campo | Valor |
|-------|-------|
| **Objeto** | Open Journal Systems **3.4.0-10** (tag `3_4_0-10`) |
| **Release** | `3.4.0.10` — 2025-11-21 |
| **Fonte oficial** | `dbscripts/xml/version.xml` (tag `3_4_0-10`, PKP); `lib/pkp/composer.json` (tag `3_4_0-10`); `docs/release-notes/README-3.4.0` (tag alvo, PKP) |
| **Data de corte** | **2026-12-08** |
| **Escopo** | Compatibilidade OJS 3.4.0-10 × PHP; orientação de migração incremental do subprojeto `versions/rjp-ojs` |
| **Método** | Leitura de fontes oficiais PKP (GitHub raw) + estado local de `versions/rjp-ojs` + guia de upgrade PKP |
| **Lacuna de governança** | `AGENTS.md` ausente na raiz do repositório na data de corte; nenhuma issue/branch de rastreio criada nesta análise |
| **Versão** | 0.1.1 |
| **Status** | Rascunho t?cnico |
| **Autor** | Ricardo **Brito** do Nascimento (britodfbr) <brito@incolume.com.br> |
| **Coautor** | Nefário OpenCode <dev@incolume.com.br> |

---

## 1. Regra de migração (PKP)

Conforme o guia oficial de upgrade (<https://docs.pkp.sfu.ca/dev/upgrade-guide/en/>): saltos pequenos (ex.: 3.3.0-6 → 3.3.0-7) tendem a menor risco; saltos grandes (ex.: 2.4 → 3.2) são complexos. **Para evitar problemas, a migração do `rjp-ojs` deve ser feita versão por versão**, validando cada etapa (backup, upgrade, smoke test) antes de avançar.

## 2. Contexto desta versão

- **Linha:** 3.4
- **Versão anterior imediata (referência):** 3.4.0-9
- **PHP mínimo (composer):** 8.0.2
- **PHP mais recente compatível (orientação):** 8.2.x (conservador; validar 8.3)
- **Laravel:** 9
- Linha 3.4: mudança major em relação à 3.3 (Laravel 9, Flysystem 3, DBAL 3, Guzzle 7, Symfony Mailer 6, locales `en_US`→`en`, formatos de data).

### Delta resumido
Correções de segurança importantes (escape de instruções de pagamento #12022, CSRF no login #11978, escape na busca por palavra-chave #11977, validação de cor do tema #11974, sanitização de nome de arquivo no import #11973, hrefs apenas em import via CLI #12039).

### Segurança / hardening
Inclui #12022/#11978/#11977/#11974/#11973/#12039 (alinhado ao 3.3.0-22).

## 3. Matriz de compatibilidade — OJS 3.4.0-10 × PHP

| PHP | Veredito para 3.4.0-10 |
|---|---|
| 8.0.x | Mínimo técnico (composer platform 8.0.2). EOL no PHP; evitar em produção. |
| 8.1.x | Compatível em geral com Laravel 9; PHP EOL. Evitar. |
| 8.2.x | **Recomendado (conservador)** para esta linha, sujeito a validação do stack/plugins. |
| 8.3+ | Não validado por fonte oficial consultada para 3.4; tratar como pendência de homologação. |
| < 8.0 | Incompatível. |

## 4. Estado observado do subprojeto `versions/rjp-ojs` (base para migração)

| Artefato | Estado observado | Impacto |
|---|---|---|
| `Dockerfile` | ARG `OJS_VERSION=3_3_0-15` (assets) e `3_3_0-23` (runtime) | Inconsistência crítica; unificar antes de migrar |
| `docker-compose.yml` / `dotenv` | default `3_3_0-23` | Atualizar para a versão alvo da etapa |
| Runtime | `php:8.2-fpm-alpine` (8.2.36) | Compatível com 3.4/3.5 mínimo; para 3.5 recomendar avaliação de PHP 8.3 |
| DB/volumes | PostgreSQL 16; volumes `pgdata/db/private/public/config` existentes | Upgrade com dados; backup obrigatório |

## 5. Passo de migração recomendado (incremental)

1. **Backup** (DB dump + `volumes/private` + `volumes/public` + `volumes/config`).
2. **Ajustar** `Dockerfile`/compose/dotenv para `OJS_VERSION=3_4_0-10` (um único ARG).
3. **Build/Up**: `docker compose build --no-cache ojs && docker compose up -d`.
4. **Upgrade**: `docker compose exec ojs ojs-upgrade` (ou fluxo oficial equivalente).
5. **Validar**: versão instalada `3.4.0.10`, login, submissão, revisão, publicação, PDF/galley, tarefas agendadas, logs.
6. Só então avançar para a próxima versão.

## 6. Riscos e pendências

- Salto de linha (3.3→3.4 ou 3.4→3.5) exige janela maior, validação de plugins/tema, revisão de `config.inc.php`.
- `docs/README.md` pode não estar disponível no raw para algumas tags; confirmar PHP suportado no pacote/tarball oficial antes de produção.
- Sem `AGENTS.md` na raiz e sem issue de rastreio (governança pendente).

## 7. Referências

- PKP upgrade guide: <https://docs.pkp.sfu.ca/dev/upgrade-guide/en/>
- Archive OJS: <https://pkp.sfu.ca/software/ojs/download/archive/>
- version.xml `3.4.0-10`: <https://raw.githubusercontent.com/pkp/ojs/3_4_0-10/dbscripts/xml/version.xml>
- composer pkp-lib `3.4.0-10`: <https://raw.githubusercontent.com/pkp/pkp-lib/3_4_0-10/composer.json>
- Release notes (linha 3.4): <https://raw.githubusercontent.com/pkp/ojs/3_4_0-10/docs/release-notes/README-3.4.0>

---

**Estado:** documento gerado (rascunho técnico). Nenhum teste executado; nenhuma migração aplicada; nenhum commit realizado. Pendências de governança: criar issue de rastreio antes de commit/alterações adicionais e alinhar versionamento do subprojeto (`pyproject.toml`/`IMAGE_TAG`) conforme regra do projeto.
