# Compatibilidade e migração — OJS 3.3.0-19 × PHP

| Campo | Valor |
|-------|-------|
| **Objeto** | Open Journal Systems **3.3.0-19** (tag `3_3_0-19`) |
| **Release** | `3.3.0.19` — 2024-08-23 |
| **Fonte oficial** | `docs/README.md`, `docs/release-notes/README-3.3.0`, `dbscripts/xml/version.xml` (tag `3_3_0-19`, PKP); `pkp-lib` `composer.json` (`3_3_0-19`) |
| **Data de corte** | **2026-12-08** |
| **Escopo** | Compatibilidade OJS 3.3.0-19 × PHP; orientação de migração do subprojeto `versions/rjp-ojs` a partir de OJS 3.3.0-18 |
| **Método** | Leitura de fontes oficiais PKP + estado local de `versions/rjp-ojs` + docs locais anteriores |
| **Lacuna de governança** | `AGENTS.md` ausente na raiz do repositório na data de corte; nenhuma issue/branch de rastreio criada nesta análise |
| **Versão** | 0.1.1 |
| **Status** | Rascunho t?cnico |
| **Autor** | Ricardo **Brito** do Nascimento (britodfbr) <brito@incolume.com.br> |
| **Coautor** | Nefário OpenCode <dev@incolume.com.br> |

---

## 1. Objetivo

> **Regra de migração (PKP, para evitar problemas):** conforme <https://docs.pkp.sfu.ca/dev/upgrade-guide/en/>, saltos grandes aumentam risco. Migrar **versão por versão**, validando backup/upgrade/smoke test em cada etapa antes de avançar para a próxima.

Orientar a migração do `versions/rjp-ojs` de OJS **3.3.0-18** para OJS **3.3.0-19**, com foco em compatibilidade de PHP e riscos operacionais.

## 2. Delta 3.3.0-18 → 3.3.0-19

| Item | 3.3.0-18 | 3.3.0-19 |
|---|---|---|
| Tag / release | `3_3_0-18` / 3.3.0.18 (2024-07-19) | `3_3_0-19` / 3.3.0.19 (2024-08-23) |
| PHP declarado (README oficial) | 7.3.x, 7.4.x, 8.0.x | 7.3.x, 7.4.x, 8.0.x (**sem mudança**) |
| `pkp-lib` `composer.json` platform | `php: 7.3.0` | `php: 7.3.0` (**sem mudança**) |
| Compatibilidade PHP 8.x | #9775 (Crossref/PHP 8.2), #10029/#10034 | Sem correção PHP específica nova no build 3.3.0-19 |
| Segurança / privacidade | #9789/#9837/#10179/#10180 | **#10213** oculta/remove segredos de provedores na página administrativa “Informações do sistema” (complementa #9789) |
| Dados/upgrade | #9487/#9953 | **#10249** corrige perda limitada de dados em tabelas de settings ao migrar de versão < 3.3.0 |
| Outros fixes (build 3.3.0-19) | — | #6055 seleção de categoria não recarregava no passo 1 da submissão; #9812 galeria de plugins não visível nas configurações do site; #10277 contribuidores em listas exigiam envio de e-mail na decisão editorial |

### Impacto para o `rjp-ojs`

- **Segurança operacional:** #10213 reduz risco de exposição de segredos em tela administrativa.
- **Migração:** #10249 é relevante apenas para quem migra de versões anteriores a 3.3.0; no cenário 3.3.0-18→3.3.0-19 o impacto é baixo.
- **PHP 8.2:** sem mudança específica; mantém as correções acumuladas até 3.3.0-18 (incluindo #9775).

## 3. Matriz de compatibilidade — OJS 3.3.0-19 × PHP

| PHP | Declarado pelo README 3.3.0-19 | Evidência técnica | Suporte PHP (php.net, levantamento de 2026-12-02; referência local) | Veredito para 3.3.0-19 |
|---|---|---|---|---|
| 7.3 | Sim | platform 7.3.0 | EOL 2021-12-06 | Roda, **inseguro** (sem patches) |
| 7.4 | Sim | compatível | EOL 2022-11-28 | Roda, **inseguro** |
| 8.0 | Sim | compatível | EOL 2023-11-26 | Roda, **inseguro** |
| 8.1 | Não | patches de depreciação 8.1 no pkp-lib 3.3.0-19 | EOL 2025-12-31 | Roda com ressalvas, **inseguro** e fora do README |
| 8.2 | Não | correções PHP 8.x acumuladas até 3.3.0-18 (#9775/#9643/#9535/#9307); runtime real do subprojeto já é 8.2.36 | Security até **2026-12-31** (23 dias após o corte) | **Opção pragmática de curto prazo**: usar apenas 8.2.36+; planejar saída antes do EOL |
| 8.3+ | Não | não suportado pela linha 3.3 | 8.3+ com suporte | **Incompatível com OJS 3.3.0-19** |

**Conclusão:** 3.3.0-19 é patch pontual (segurança administrativa + correções menores). Não altera a matriz de compatibilidade PHP.

## 4. Risco residual após migração para 3.3.0-19

Permanece aberto (corrigido apenas em releases 3.3 posteriores ou pendente):

| Item | Situação |
|---|---|
| CVE-2024-56525 (XXE → criação de super admin, CVSS 9.8) | Afeta `< 3.3.0-21`; **3.3.0-19 permanece vulnerável** |
| #11049 reset de senha falha em PHP 8.1 | Corrigido em 3.3.0-21 |
| CVE-2025-13469 (XSS em `paymentForm.tpl`) | Fix em release posterior da linha 3.3 |
| CVE-2026-111609 (IDOR em assinaturas) | 3.3.0-24 previsto / 3.5.0-6 |
| `pkp-lib` #13482 (escalação “add reviewer” → Site Admin) | Patch `13486.diff`; 3.3.0-24 previsto |
| CVE-2024-7902 (open redirect) | Release posterior |
| CVE-2024-25434/25436/25438 (XSS armazenado) | Releases posteriores da linha 3.3 |
| Dependências EOL | Laravel 7, Guzzle 6, Smarty 4.3, TinyMCE 4, Doctrine DBAL 2, Flysystem 1, Slim 3, Vue 2, Chart.js 2 |
| PHP 8.2 após 2026-12-31 | Sem correções futuras; qualquer CVE novo no runtime fica sem patch para a branch |

## 5. Estado observado do subprojeto `versions/rjp-ojs`

| Artefato | Estado observado | Impacto |
|---|---|---|
| `Dockerfile` | `ARG OJS_VERSION=3_3_0-15` (linha 24, estágio assets) **e** `ARG OJS_VERSION=3_3_0-23` (linha 63, runtime) | Inconsistência de build; versão efetiva pode não ser a pretendida |
| `docker-compose.yml` | `OJS_VERSION: ${OJS_VERSION:-3_3_0-23}`; imagem `incolume/rjp-ojs:${IMAGE_TAG:-0.10.0a4}` | Default do compose aponta para 3.3.0-23 |
| `dotenv` | `OJS_VERSION=3_3_0-23`, `IMAGE_TAG=0.10.0a4` | Default de ambiente aponta para 3.3.0-23 |
| `README.md` | Declara OJS `3_3_0-23` como default | Diverge do ARG do estágio assets no Dockerfile |
| `pyproject.toml` | `version = "0.10.0a6"` | Defasado em relação ao `IMAGE_TAG` (`0.10.0a4`) usado no compose/dotenv |
| Runtime | `php:8.2-fpm-alpine` (README: 8.2.36), nginx 1.30, PostgreSQL 16 no compose | Coerente com linha 3.3.0.x em PHP 8.2; EOL PHP 8.2 em 2026-12-31 |
| Volumes locais | Existem `volumes/pgdata`, `volumes/db`, `volumes/private`, `volumes/public`, `volumes/config` | Migração deve ser tratada como **upgrade de instância com dados**, não instalação limpa |

## 6. Plano de migração recomendado (3.3.0-18 → 3.3.0-19)

### 6.1 Pré-migração

1. **Backup validado** (obrigatório): dump do PostgreSQL + cópia de `volumes/private`, `volumes/public`, `volumes/config/config.inc.php`. Registrar local e data do backup.
2. **Janela de manutenção**: suspender acesso de escrita e cron/agendamentos durante o upgrade.
3. **Confirmar alvo**: avaliar salto para 3.3.0-23/24 (já referenciado no compose/dotenv) após validação.

### 6.2 Mudanças de configuração (mínimo para 3.3.0-19)

1. **Unificar `OJS_VERSION=3_3_0-19`** em:
   - `Dockerfile`: remover duplicidade e manter um único `ARG OJS_VERSION=3_3_0-19` (estágio assets e runtime coerentes).
   - `docker-compose.yml`: `OJS_VERSION: ${OJS_VERSION:-3_3_0-19}`.
   - `dotenv` (e `.env` local): `OJS_VERSION=3_3_0-19`.
2. **Manter PHP 8.2.36** (`php:8.2-fpm-alpine`). Não usar 7.3–8.1; não usar 8.3+ na linha 3.3.
3. **Revisar tag da imagem** (`IMAGE_TAG`/`pyproject.toml`) para evitar drift (pendência de governança: bump de versão deve seguir regra do projeto).

### 6.3 Execução

```shell
# na raiz de versions/rjp-ojs
docker compose build --no-cache ojs
docker compose up -d
docker compose exec ojs php -v
docker compose exec ojs nginx -t
docker compose exec ojs php-fpm -t
docker compose exec ojs ojs-upgrade
```

Observações:
- `ojs-upgrade` executa `php tools/upgrade.php upgrade` (conforme `README.md` do subprojeto).
- Não usar `OJS_CLI_INSTALL=1` em instância já instalada.

### 6.4 Pós-migração (validação)

1. Confirmar versão instalada = `3.3.0.19`.
2. Acessar home, login, submissão, fluxo editorial, galley/PDF.
3. Verificar página administrativa de informações do sistema (segredos não devem aparecer, #10213).
4. Validar tarefas agendadas: `docker compose exec ojs ojs-run-scheduled`.
5. Revisar logs (`volumes/logs`, nginx/php-fpm) sem erros fatais/deprecation bloqueante.

### 6.5 Hardening recomendado

No `config.inc.php` persistido (`volumes/config/config.inc.php`):

- Configurar `allowed_hosts` com JSON dos hosts válidos.
- Manter `force_ssl = On` e `session_samesite = Lax` (ou política mais restrita validada).
- Confirmar `restful_urls`/`base_url` coerentes com `SERVERNAME`/`OJS_BASE_URL`.
- Confirmar bloqueio de SVG e política de upload.
- Revisar credenciais SMTP/OAuth se aplicável.

## 7. Decisão recomendada

| Opção | Recomendação |
|---|---|
| Permanecer em 3.3.0-18 | **Não recomendado**. 3.3.0-19 corrige exposição de segredos na UI admin (#10213) e bug de migração (#10249). |
| Migrar para 3.3.0-19 | **Sim, como passo de manutenção**. Baixo risco de regressão (patch pequeno); manter PHP 8.2.36 e backup/upgrade controlado. |
| Permanecer em 3.3.0-19 após migração | **Somente transitório** até 2026-12-31. Risco residual crítico (ex.: CVE-2024-56525) permanece. |
| Migrar para 3.3.0-23/24 | **Preferível dentro da linha 3.3**. Validar compatibilidade e patches. |
| Migrar para OJS 3.5 LTS + PHP 8.3+ | **Alvo estrutural** para sustentabilidade pós-EOL do PHP 8.2. |

## 8. Evidências e referências

- OJS 3.3.0-19 README: `https://raw.githubusercontent.com/pkp/ojs/3_3_0-19/docs/README.md`
- OJS 3.3.0-19 release notes: `https://raw.githubusercontent.com/pkp/ojs/3_3_0-19/docs/release-notes/README-3.3.0`
- OJS 3.3.0-19 version.xml: `https://raw.githubusercontent.com/pkp/ojs/3_3_0-19/dbscripts/xml/version.xml`
- pkp-lib 3.3.0-19 composer.json: `https://raw.githubusercontent.com/pkp/pkp-lib/3_3_0-19/composer.json`
- PHP supported versions: <https://www.php.net/supported-versions.php>
- PHP EOL branches: <https://www.php.net/eol.php>
- Documento local base: `versions/rjp-ojs/docs/analysis_artifacts/compatibilidade-ojs-3.3.0-18-php.md`

---

**Estado:** documento gerado (rascunho técnico). Nenhum teste executado; nenhuma migração aplicada; nenhum commit realizado. Pendências de governança: criar issue de rastreio antes de commit/alterações adicionais e alinhar versionamento do subprojeto (`pyproject.toml`/`IMAGE_TAG`) conforme regra do projeto.
