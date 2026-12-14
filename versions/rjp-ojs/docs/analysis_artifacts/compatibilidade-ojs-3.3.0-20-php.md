# Compatibilidade e migração — OJS 3.3.0-20 × PHP

| Campo | Valor |
|-------|-------|
| **Objeto** | Open Journal Systems **3.3.0-20** (tag `3_3_0-20`) |
| **Release** | `3.3.0.20` — 2024-11-29 |
| **Fonte oficial** | `dbscripts/xml/version.xml` (tag `3_3_0-20`, PKP); `lib/pkp/composer.json` (tag `3_3_0-20`); `config.TEMPLATE.inc.php` (tag `3_3_0-20`); `docs/README.md` ausente na tag `3_3_0-20` (GitHub raw 404 na data de corte) |
| **Data de corte** | **2026-12-08** |
| **Escopo** | Compatibilidade OJS 3.3.0-20 × PHP; orientação de migração do subprojeto `versions/rjp-ojs` a partir de OJS 3.3.0-19 |
| **Método** | Leitura de fontes oficiais PKP + estado local de `versions/rjp-ojs` + docs locais anteriores |
| **Lacuna de governança** | `AGENTS.md` ausente na raiz do repositório na data de corte; nenhuma issue/branch de rastreio criada nesta análise |
| **Versão** | 0.1.1 |
| **Status** | Rascunho t?cnico |
| **Autor** | Ricardo **Brito** do Nascimento (britodfbr) <brito@incolume.com.br> |
| **Coautor** | Nefário OpenCode <dev@incolume.com.br> |

---

## 1. Objetivo

> **Regra de migração (PKP, para evitar problemas):** conforme <https://docs.pkp.sfu.ca/dev/upgrade-guide/en/>, saltos grandes aumentam risco. Migrar **versão por versão**, validando backup/upgrade/smoke test em cada etapa antes de avançar para a próxima.

Orientar a migração do `versions/rjp-ojs` de OJS **3.3.0-19** para OJS **3.3.0-20**, com foco em compatibilidade de PHP e riscos operacionais.

## 2. Delta 3.3.0-19 → 3.3.0-20

| Item | 3.3.0-19 | 3.3.0-20 |
|---|---|---|
| Tag / release | `3_3_0-19` / 3.3.0.19 (2024-08-23) | `3_3_0-20` / 3.3.0.20 (2024-11-29) |
| PHP declarado (README oficial) | 7.3.x, 7.4.x, 8.0.x | **Inconsistência na fonte:** `docs/README.md` da tag `3_3_0-20` ainda mostra cabeçalho/conteúdo de `3_3_0-19`; `version.xml` e release notes confirmam `3.3.0.20` (2024-11-29) |
| `pkp-lib` `composer.json` platform | `php: 7.3.0` | `php: 7.3.0` (**sem mudança**) |
| Build 3.3.0-20 (release notes) | — | #9877 Provide submission/book DOI/URN via OMP OAI; além de itens já listados no 3.3.0-19 (#6055, #9812, #10277, #10249, #10213) — indica release de consolidação/correção de empacotamento |
| Dependências PHP/JS (composer) | jquery via components | Ajuste de empacotamento: `components/jqueryui` removido, adicionados `jquery/ui` 1.13.3 e `jquery/validation` 1.19.5 com repositórios package; adicionado script `copyVendorAssets` |

### Impacto para o `rjp-ojs`

- **Baixo impacto funcional para OJS:** #9877 é voltado a OMP/OAI (DOI/URN de submissão/livro); não deve alterar fluxo OJS típico.
- **Build/empacotamento:** mudanças no `composer.json` (jquery/ui/validation) podem afetar build de assets/dependências; validar build da imagem.
- **PHP 8.2:** sem correção PHP específica nova; mantém correções acumuladas até 3.3.0-18.
- **Observação de integridade:** README desatualizado na tag 3.3.0-20 exige usar `version.xml`/release notes como fonte de versão.

## 3. Matriz de compatibilidade — OJS 3.3.0-20 × PHP

| PHP | Contrato prático (linha 3.3) | Evidência técnica | Suporte PHP (php.net, levantamento de 2026-12-02; referência local) | Veredito para 3.3.0-20 |
|---|---|---|---|---|
| 7.3 | Declarado historicamente (7.3.x) | platform 7.3.0 | EOL 2021-12-06 | Roda, **inseguro** (sem patches) |
| 7.4 | Declarado historicamente (7.4.x) | compatível | EOL 2022-11-28 | Roda, **inseguro** |
| 8.0 | Declarado historicamente (8.0.x) | compatível | EOL 2023-11-26 | Roda, **inseguro** |
| 8.1 | Não declarado | patches de depreciação 8.1 no pkp-lib 3.3.0-20 | EOL 2025-12-31 | Roda com ressalvas, **inseguro** e fora do README |
| 8.2 | Não declarado | correções PHP 8.x acumuladas (#9775/#9643/#9535/#9307); runtime real do subprojeto já é 8.2.36 | Security até **2026-12-31** (23 dias após o corte) | **Opção pragmática de curto prazo**: usar apenas 8.2.36+; planejar saída antes do EOL |
| 8.3+ | Não | não suportado pela linha 3.3 | 8.3+ com suporte | **Incompatível com OJS 3.3.0-20** |

**Conclusão:** 3.3.0-20 não muda a matriz de compatibilidade PHP. É atualização pequena; o risco estrutural da linha 3.3 permanece.

## 4. Risco residual após migração para 3.3.0-20

Permanece aberto (corrigido apenas em releases 3.3 posteriores ou pendente):

| Item | Situação |
|---|---|
| CVE-2024-56525 (XXE → criação de super admin, CVSS 9.8) | Afeta `< 3.3.0-21`; **3.3.0-20 permanece vulnerável** |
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

## 6. Plano de migração recomendado (3.3.0-19 → 3.3.0-20)

### 6.1 Pré-migração

1. **Backup validado** (obrigatório): dump do PostgreSQL + cópia de `volumes/private`, `volumes/public`, `volumes/config/config.inc.php`. Registrar local e data do backup.
2. **Janela de manutenção**: suspender acesso de escrita e cron/agendamentos durante o upgrade.
3. **Confirmar alvo**: avaliar salto para 3.3.0-23/24 (já referenciado no compose/dotenv) após validação.

### 6.2 Mudanças de configuração (mínimo para 3.3.0-20)

1. **Unificar `OJS_VERSION=3_3_0-20`** em:
   - `Dockerfile`: remover duplicidade e manter um único `ARG OJS_VERSION=3_3_0-20` (estágio assets e runtime coerentes).
   - `docker-compose.yml`: `OJS_VERSION: ${OJS_VERSION:-3_3_0-20}`.
   - `dotenv` (e `.env` local): `OJS_VERSION=3_3_0-20`.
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

1. Confirmar versão instalada = `3.3.0.20` (usar `version.xml`/admin UI; README da tag upstream está inconsistente).
2. Acessar home, login, submissão, fluxo editorial, galley/PDF.
3. Validar build de assets (mudança de empacotamento jQuery/UI/validation no composer do pkp-lib).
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
| Permanecer em 3.3.0-19 | **Não recomendado**. 3.3.0-20 consolida correções e ajusta empacotamento de dependências. |
| Migrar para 3.3.0-20 | **Sim, como passo de manutenção**. Baixo risco funcional; validar build por mudança de dependências JS no composer. |
| Permanecer em 3.3.0-20 após migração | **Somente transitório** até 2026-12-31. Risco residual crítico (ex.: CVE-2024-56525) permanece. |
| Migrar para 3.3.0-23/24 | **Preferível dentro da linha 3.3**. Validar compatibilidade e patches. |
| Migrar para OJS 3.5 LTS + PHP 8.3+ | **Alvo estrutural** para sustentabilidade pós-EOL do PHP 8.2. |

## 8. Evidências e referências

- OJS 3.3.0-20 release notes: `https://raw.githubusercontent.com/pkp/ojs/3_3_0-20/docs/release-notes/README-3.3.0`
- OJS 3.3.0-20 version.xml: `https://raw.githubusercontent.com/pkp/ojs/3_3_0-20/dbscripts/xml/version.xml`
- OJS 3.3.0-20 README (inconsistente na tag): `https://raw.githubusercontent.com/pkp/ojs/3_3_0-20/docs/README.md`
- pkp-lib 3.3.0-20 composer.json: `https://raw.githubusercontent.com/pkp/pkp-lib/3_3_0-20/composer.json`
- PHP supported versions: <https://www.php.net/supported-versions.php>
- PHP EOL branches: <https://www.php.net/eol.php>
- Documento local base: `versions/rjp-ojs/docs/analysis_artifacts/compatibilidade-ojs-3.3.0-19-php.md`

---

**Estado:** documento gerado (rascunho técnico). Nenhum teste executado; nenhuma migração aplicada; nenhum commit realizado. Pendências de governança: criar issue de rastreio antes de commit/alterações adicionais e alinhar versionamento do subprojeto (`pyproject.toml`/`IMAGE_TAG`) conforme regra do projeto.
