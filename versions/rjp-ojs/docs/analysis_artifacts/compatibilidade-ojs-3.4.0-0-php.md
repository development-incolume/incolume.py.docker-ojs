# Compatibilidade e migração — OJS 3.4.0-0 × PHP

| Campo | Valor |
|-------|-------|
| **Objeto** | Open Journal Systems **3.4.0-0** (tag `3_4_0-0`) |
| **Release** | `3.4.0.0` — 2023-06-09 |
| **Fonte oficial** | `docs/release-notes/README-3.4.0`, `dbscripts/xml/version.xml` (tag `3_4_0-0`, PKP); `pkp-lib` `composer.json` (`3_4_0-0`) |
| **Data de corte** | **2026-12-08** |
| **Escopo** | Compatibilidade OJS 3.4.0-0 × PHP; orientação de migração do subprojeto `versions/rjp-ojs` a partir de OJS 3.3.0-25 |
| **Método** | Leitura de fontes oficiais PKP + estado local de `versions/rjp-ojs` + docs locais anteriores |
| **Lacuna de governança** | `AGENTS.md` ausente na raiz do repositório na data de corte; nenhuma issue/branch de rastreio criada nesta análise |
| **Versão** | 0.1.1 |
| **Status** | Rascunho t?cnico |
| **Autor** | Ricardo **Brito** do Nascimento (britodfbr) <brito@incolume.com.br> |
| **Coautor** | Nefário OpenCode <dev@incolume.com.br> |

---

## 1. Objetivo

> **Regra de migração (PKP, para evitar problemas):** conforme <https://docs.pkp.sfu.ca/dev/upgrade-guide/en/>, saltos grandes aumentam risco. Migrar **versão por versão**, validando backup/upgrade/smoke test em cada etapa antes de avançar para a próxima.

Orientar a migração do `versions/rjp-ojs` de OJS **3.3.0-25** (linha 3.3 LTS) para OJS **3.4.0-0** (primeira release da linha 3.4), com foco em compatibilidade de PHP e riscos operacionais.

## 2. Alerta crítico de migração

**Não recomendado migrar 3.3.0-25 → 3.4.0-0.**

- OJS 3.3.0-25 foi lançado em 2026-12-04 e contém correções de segurança acumuladas até #13971/#13967/#13843 etc.
- OJS 3.4.0-0 foi lançado em 2023-06-09 (primeiro release da linha 3.4) e **não contém** as correções de segurança incorporadas na linha 3.3.0-16..25.
- Migrar para 3.4.0-0 representaria regressão de segurança. Se a decisão for sair da linha 3.3, usar a **release 3.4.x mais recente** disponível e validar seu changelog de segurança.

## 3. Delta 3.3.0-25 (3.3 LTS) → 3.4.0-0 (nova linha)

| Item | 3.3.0-25 | 3.4.0-0 |
|---|---|---|
| Linha | 3.3 LTS | 3.4 (nova linha major) |
| Data | 2026-12-04 | 2023-06-09 |
| PHP declarado (3.3.0-25 README) | 7.3.x–8.3.x | Não confirmado por README no raw (404 no caminho); mínimo prático definido por composer |
| PHP mínimo (composer platform) | `7.3.0` | **`8.0.2`** |
| Laravel | 7.x | **9.x** |
| Symfony Mailer | PHPMailer legado | **symfony/mailer ^6.0** |
| Flysystem | 1.x | **3.x** |
| Doctrine DBAL | 2.x | **3.x** |
| Guzzle | 6.5 | **7.x** |
| TinyMCE | 4.x | **5.7+** |
| Smarty | 4.3 | 4.x |
| PHPUnit | 9 | 9 |
| jQuery | 3.7.1 (empacotado) | ^3.5 (components) |

### Mudanças de configuração (3.4.0-0)

- Formatos de data/hora em `config.inc.php` devem migrar de `strftime` para `datetime.format` (`date_format_short`, `date_format_long`, `datetime_format_short`, `datetime_format_long`, `time_format`).
- Nova seção `[queues]` (`default_connection`, `default_queue`, `disable_jobs_run_at_shutdown`).
- `i18n.client_charset` removido (apenas UTF-8).
- Códigos de locale mudam (ex.: `en_US` → `en`); revisar `locale/`.
- `captcha.captcha_on_login` adicionado.
- `allowed_hosts`, `session_samesite`, `force_ssl` com comportamento de cookie seguro.

## 4. Matriz de compatibilidade — OJS 3.4.0-0 × PHP

| PHP | Compatibilidade com OJS 3.4.0-0 | Evidência | Suporte PHP (corte 2026-12-08) | Veredito |
|---|---|---|---|---|
| 7.3 | Não | composer platform 8.0.2; Laravel 9 requer ^8.0.2 | EOL | **Incompatível** |
| 7.4 | Não | Laravel 9 requer ^8.0.2 | EOL | **Incompatível** |
| 8.0 | Mínimo técnico | composer platform `8.0.2` | EOL (2023-11-26) | **Incompatível para uso seguro** |
| 8.1 | Provável (dentro da faixa 8.x inicial) | Laravel 9 suporta 8.0–8.2 | EOL (2025-12-31) | **Não recomendado** |
| 8.2 | Provável | Laravel 9 suporta 8.2 | Security até 2026-12-31 | **Possível no curto prazo**, mas 3.4.0-0 é antigo e sem patches 3.3.0-25 |
| 8.3 | Não alvo do 3.4.0-0 | linha 3.4 posterior evoluiu; 3.4.0-0 é de 2023 | Suportado pelo PHP | **Não recomendado para 3.4.0-0** sem validação |

**Conclusão:** OJS 3.4.0-0 exige PHP ≥ 8.0.2. O runtime atual do `rjp-ojs` (PHP 8.2.36) atende o requisito mínimo de PHP, mas a migração para 3.4.0-0 é desaconselhada por regressão de segurança.

## 5. Impacto específico no `versions/rjp-ojs`

| Área | Impacto |
|---|---|
| Imagem base | `php:8.2-fpm-alpine` atende PHP mínimo, mas Dockerfile/extensões precisam revisão para Laravel 9/Flysystem 3/DBAL 3 |
| Extensões PHP | Revisar necessidade de extensões adicionais/removidas para stack 3.4 (intl, mbstring, xml, zip, gd, pgsql etc. já presentes; validar composer) |
| Banco | Migração de schema 3.3→3.4 é major; exige `upgrade.php` e testes completos |
| Locale | Códigos de locale mudam (`en_US`→`en`); revisar config e dados |
| Config | Atualizar formatos de data/hora e nova seção `[queues]` |
| Plugins/tema | Plugins do 3.3 podem ser incompatíveis com 3.4; validar tema/customizações |
| Dados/volumes | `volumes/config/config.inc.php` precisará ajustes; DB precisa upgrade irreversível sem backup |

## 6. Plano recomendado

### Se o objetivo for segurança (recomendado)
1. **Não migrar para 3.4.0-0.**
2. Permanecer/ir para **OJS 3.3.0-25** (ou mais recente da 3.3) com **PHP 8.3** (declarado no 3.3.0-25).
3. Planejar migração de linha para **3.4.x mais recente** ou **3.5 LTS** em projeto separado, com matriz de plugins/tema/dados.

### Se o objetivo for avaliação técnica da 3.4 (somente laboratório)
1. Usar ambiente isolado, sem dados de produção.
2. Subir OJS 3.4.0-0 com PHP 8.2.36 para validar boot/build.
3. Não promover para produção.
4. Repetir avaliação na última 3.4.x.

## 7. Decisão recomendada

| Opção | Recomendação |
|---|---|
| Migrar produção 3.3.0-25 → 3.4.0-0 | **Não**. Regressão de segurança e mudança major desnecessária. |
| Migrar produção 3.3.0-25 → 3.4.x mais recente | **Somente com projeto dedicado** (plugins, tema, locale, DB, rollback). |
| Migrar produção 3.3.0-25 → 3.5 LTS | **Alvo estrutural preferível** para suporte de longo prazo. |
| Manter 3.3.0-25 e subir PHP para 8.3 | **Sim, recomendação imediata**. |

## 8. Evidências e referências

- OJS 3.4.0-0 release notes: `https://raw.githubusercontent.com/pkp/ojs/3_4_0-0/docs/release-notes/README-3.4.0`
- OJS 3.4.0-0 version.xml: `https://raw.githubusercontent.com/pkp/ojs/3_4_0-0/dbscripts/xml/version.xml`
- pkp-lib 3.4.0-0 composer.json: `https://raw.githubusercontent.com/pkp/pkp-lib/3_4_0-0/composer.json`
- Documento local base: `versions/rjp-ojs/docs/analysis_artifacts/compatibilidade-ojs-3.3.0-25-php.md`
- PHP supported versions: <https://www.php.net/supported-versions.php>

---

**Estado:** documento gerado (rascunho técnico). Nenhum teste executado; nenhuma migração aplicada; nenhum commit realizado. Pendências de governança: criar issue de rastreio antes de commit/alterações adicionais e alinhar versionamento do subprojeto (`pyproject.toml`/`IMAGE_TAG`) conforme regra do projeto.
