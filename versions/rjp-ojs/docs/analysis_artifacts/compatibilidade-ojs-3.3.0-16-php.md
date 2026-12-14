# Compatibilidade e migração — OJS 3.3.0-16 × PHP

| Campo | Valor |
|-------|-------|
| **Objeto** | Open Journal Systems **3.3.0-16** (tag `3_3_0-16`) |
| **Release** | `3.3.0.16` — 2023-11-17 |
| **Fonte oficial** | `docs/README.md`, `docs/release-notes/README-3.3.0`, `dbscripts/xml/version.xml` (tag `3_3_0-16`, PKP); `pkp-lib` `composer.json` (`3_3_0-16`) |
| **Data de corte** | **2026-12-08** |
| **Escopo** | Compatibilidade OJS 3.3.0-16 × PHP; orientação de migração do subprojeto `versions/rjp-ojs` a partir de OJS 3.3.0-15 |
| **Método** | Leitura do código/config local (`Dockerfile`, `docker-compose.yml`, `dotenv`, `README.md`, `pyproject.toml`) + fontes oficiais PKP + doc local `compatibilidade-ojs-3.3.0-15-php.md` |
| **Lacuna de governança** | `AGENTS.md` não encontrado na raiz do repositório (``ojs/` (raiz do workspace)`) na data de corte; nenhuma issue/branch de rastreio foi criada nesta análise |
| **Versão** | 0.1.1 |
| **Status** | Rascunho t?cnico |
| **Autor** | Ricardo **Brito** do Nascimento (britodfbr) <brito@incolume.com.br> |
| **Coautor** | Nefário OpenCode <dev@incolume.com.br> |

---

## 1. Objetivo

> **Regra de migração (PKP, para evitar problemas):** conforme <https://docs.pkp.sfu.ca/dev/upgrade-guide/en/>, saltos grandes aumentam risco. Migrar **versão por versão**, validando backup/upgrade/smoke test em cada etapa antes de avançar para a próxima.

Orientar a migração do `versions/rjp-ojs` de OJS **3.3.0-15** para OJS **3.3.0-16**, com foco em compatibilidade de PHP e riscos operacionais.

## 2. Delta 3.3.0-15 → 3.3.0-16

| Item | 3.3.0-15 | 3.3.0-16 |
|---|---|---|
| Tag / release | `3_3_0-15` / 3.3.0.15 (2023-06-27) | `3_3_0-16` / 3.3.0.16 (2023-11-17) |
| PHP declarado (README oficial) | 7.3.x, 7.4.x, 8.0.x | 7.3.x, 7.4.x, 8.0.x (**sem mudança**) |
| `pkp-lib` `composer.json` platform | `php: 7.3.0` | `php: 7.3.0` (**sem mudança**) |
| Compatibilidade PHP 8.x | Ajustes pontuais (#8794, #8663) | **#9450** corrige fatal `count(): Argument #1 must be of type Countable\|array` no PHP 8; `pkp-lib` inclui `php81_bc/strftime` e patches de depreciação PHP 8.1 (laravel/smarty/slim/guzzle/doctrine/adodb/stringy/pimple/gettext) |
| Segurança / hardening | Base 3.3.0-15 | **#9464** sanitiza nome de imagem de capa no import nativo (mitiga CVE-2023-47271 / RCE por import/export nativo); **#9315** bloqueia SVG; **#9326** invalida sessões ao desabilitar conta; **#9376/#9406/#9407/#9409/#9410** adicionam checks CSRF; **#9138** remove uso de `mt_rand` para segredo; **#9301** remove confirmação de e-mail no reset de senha; **#9503/#9504** melhorias de acessibilidade/formulários |
| Configuração | — | Novo `allowed_hosts` (proteção contra HOST injection, #7649); `session_samesite` (default `Lax`); `security.force_ssl` também marca cookie `Secure`; ajustes `[proxy]`; remoção de `db.persistent`; novo `db.collation`; opções SMTP OAuth |

### CVEs do 3.3.0-15 com correção disponível no 3.3.0-16 (mapeamento do doc local)

| CVE | Tipo | Correção |
|---|---|---|
| CVE-2023-47271 | Bypass de validação de imagem no import/export nativo (RCE conforme Packet Storm) | 3.3.0-16 |
| CVE-2023-5626 | CSRF | 3.3.0-16 |
| CVE-2023-6671 | CSRF | 3.3.0-16 |
| CVE-2023-5894 | XSS armazenado | 3.3.0-16 |
| CVE-2024-50965 | XSS | 3.3.0-16 |

**Leitura:** migrar 15→16 fecha um conjunto crítico de exposição conhecido no 3.3.0-15. Não elimina o risco estrutural da linha 3.3.

## 3. Matriz de compatibilidade — OJS 3.3.0-16 × PHP

| PHP | Declarado pelo README 3.3.0-16 | Evidência técnica | Suporte PHP (php.net, levantamento de 2026-12-02; referência local) | Veredito para 3.3.0-16 |
|---|---|---|---|---|
| 7.3 | Sim | platform 7.3.0 | EOL 2021-12-06 | Roda, **inseguro** (sem patches) |
| 7.4 | Sim | compatível | EOL 2022-11-28 | Roda, **inseguro** |
| 8.0 | Sim | compatível | EOL 2023-11-26 | Roda, **inseguro** |
| 8.1 | Não | patches de depreciação 8.1 no pkp-lib 3.3.0-16; CI histórica da linha 3.3 testou 8.1 | EOL 2025-12-31 | Roda com ressalvas, **inseguro** e fora do README |
| 8.2 | Não | #9450 corrige fatal PHP 8; linha 3.3 testada historicamente até 8.2.0; runtime real do subprojeto já é 8.2.36 | Security até **2026-12-31** (23 dias após o corte) | **Opção pragmática de curto prazo**: usar apenas 8.2.36+; planejar saída antes do EOL |
| 8.3+ | Não | não suportado pela linha 3.3 | 8.3+ com suporte | **Incompatível com OJS 3.3.0-16** |

**Conclusão:** não existe combinação “OJS 3.3.0-16 + PHP declarado + PHP com suporte de segurança após 2026-12-31” dentro da linha 3.3. A migração 15→16 é necessária, mas insuficiente como posição final.

## 4. Risco residual após migração para 3.3.0-16

Permanece aberto (corrigido apenas em releases 3.3 posteriores ou pendente):

| Item | Situação |
|---|---|
| CVE-2024-56525 (XXE → criação de super admin, CVSS 9.8) | Afeta `< 3.3.0-21`; **3.3.0-16 permanece vulnerável** |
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
| `docker-compose.yml` | `OJS_VERSION: ${OJS_VERSION:-3_3_0-23}`; imagem `incolume/rjp-ojs:${IMAGE_TAG:-0.10.0a4}` | Default do compose aponta para 3.3.0-23, divergente do estágio assets do Dockerfile |
| `dotenv` | `OJS_VERSION=3_3_0-23`, `IMAGE_TAG=0.10.0a4` | Default de ambiente aponta para 3.3.0-23 |
| `README.md` | Declara OJS `3_3_0-23` como default | Diverge do ARG do estágio assets no Dockerfile |
| `pyproject.toml` | `version = "0.10.0a6"` | Defasado em relação ao `IMAGE_TAG` (`0.10.0a4`) usado no compose/dotenv |
| Runtime | `php:8.2-fpm-alpine` (README: 8.2.36), nginx 1.30, PostgreSQL 16 no compose | Coerente com mitigação pragmática para 3.3.x; EOL PHP 8.2 em 2026-12-31 |
| Volumes locais | Existem `volumes/pgdata`, `volumes/db`, `volumes/private`, `volumes/public`, `volumes/config` | Migração deve ser tratada como **upgrade de instância com dados**, não instalação limpa |

## 6. Plano de migração recomendado (3.3.0-15 → 3.3.0-16)

### 6.1 Pré-migração

1. **Backup validado** (obrigatório): dump do PostgreSQL (`volumes/pgdata`/serviço `pgsql`) + cópia de `volumes/private`, `volumes/public`, `volumes/config/config.inc.php`. Registrar local e data do backup.
2. **Janela de manutenção**: colocar OJS em modo de manutenção/indisponibilidade controlada; suspender cron/agendamentos durante o upgrade.
3. **Confirmar alvo**: este relatório cobre 3.3.0-16. Se o objetivo real for reduzir mais risco, considerar salto para 3.3.0-23/24 (já referenciado no compose/dotenv) após validação.

### 6.2 Mudanças de configuração (mínimo para 3.3.0-16)

1. **Unificar `OJS_VERSION=3_3_0-16`** em:
   - `Dockerfile`: remover duplicidade e manter um único `ARG OJS_VERSION=3_3_0-16` (estágio assets e runtime coerentes).
   - `docker-compose.yml`: `OJS_VERSION: ${OJS_VERSION:-3_3_0-16}`.
   - `dotenv` (e `.env` local): `OJS_VERSION=3_3_0-16`.
2. **Manter PHP 8.2.36** (`php:8.2-fpm-alpine`). Não usar 7.3–8.1; não usar 8.3+ na linha 3.3.
3. **Revisar tag da imagem** (`IMAGE_TAG`/`pyproject.toml`) para evitar drift de versão (pendência de governança: bump de versão deve seguir regra do projeto).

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
- O upgrade deve rodar contra o banco existente; não usar `OJS_CLI_INSTALL=1` em instância já instalada.

### 6.4 Pós-migração (validação)

1. Confirmar versão instalada (DB/`version.xml` no container) = `3.3.0.16`.
2. Acessar home, login, submissão, fluxo editorial, galley/PDF.
3. Testar import/export nativo (superfície do CVE-2023-47271).
4. Testar reset de senha, criação/edição de usuário, atribuição de avaliador.
5. Validar tarefas agendadas: `docker compose exec ojs ojs-run-scheduled`.
6. Revisar logs (`volumes/logs`, nginx/php-fpm) sem erros fatais/deprecation bloqueante.

### 6.5 Hardening recomendado (3.3.0-16)

No `config.inc.php` persistido (`volumes/config/config.inc.php`):

- Configurar `allowed_hosts` com JSON dos hosts válidos (mitiga HOST injection, #7649).
- Manter `force_ssl = On` e `session_samesite = Lax` (ou política mais restrita validada).
- Confirmar `restful_urls`/`base_url` coerentes com `SERVERNAME`/`OJS_BASE_URL`.
- Confirmar bloqueio de SVG (comportamento esperado após #9315) e validar política de upload.
- Revisar credenciais SMTP/OAuth se aplicável (novas opções no 3.3.0-16).

## 7. Decisão recomendada

| Opção | Recomendação |
|---|---|
| Permanecer em 3.3.0-15 | **Não**. Vulnerável a CVEs com correção já disponível (inclui RCE por import nativo CVE-2023-47271). |
| Migrar para 3.3.0-16 | **Sim, como mitigação imediata**. Exige PHP 8.2.36 e backup/upgrade controlado. |
| Permanecer em 3.3.0-16 após migração | **Somente transitório** até 2026-12-31. Risco residual crítico (ex.: CVE-2024-56525) permanece. |
| Migrar para 3.3.0-23/24 | **Preferível dentro da linha 3.3** (reduz mais CVEs conhecidos). Validar compatibilidade e patches. |
| Migrar para OJS 3.5 LTS + PHP 8.3+ | **Alvo estrutural** para sustentabilidade pós-EOL do PHP 8.2. |

## 8. Evidências e referências

- OJS 3.3.0-16 (tag `3_3_0-16`): `https://raw.githubusercontent.com/pkp/ojs/3_3_0-16/docs/README.md`
- OJS 3.3.0-16 release notes: `https://raw.githubusercontent.com/pkp/ojs/3_3_0-16/docs/release-notes/README-3.3.0`
- OJS 3.3.0-16 version.xml: `https://raw.githubusercontent.com/pkp/ojs/3_3_0-16/dbscripts/xml/version.xml`
- pkp-lib 3.3.0-16 composer.json: `https://raw.githubusercontent.com/pkp/pkp-lib/3_3_0-16/composer.json`
- PHP supported versions: <https://www.php.net/supported-versions.php>
- PHP EOL branches: <https://www.php.net/eol.php>
- PKP OJS 3.3.0-16 download/release: <https://pkp.sfu.ca/ojs/ojs_download/> (referência de release)
- Documento local base: `versions/rjp-ojs/docs/analysis_artifacts/compatibilidade-ojs-3.3.0-15-php.md`

---

**Estado:** documento gerado (rascunho técnico). Nenhum teste executado; nenhuma migração aplicada; nenhum commit realizado. Pendências de governança: criar issue de rastreio antes de commit/alterações adicionais e alinhar versionamento do subprojeto (`pyproject.toml`/`IMAGE_TAG`) conforme regra do projeto.
