# Compatibilidade e migração — OJS 3.3.0-23 × PHP

| Campo | Valor |
|-------|-------|
| **Objeto** | Open Journal Systems **3.3.0-23** (tag `3_3_0-23`) |
| **Release** | `3.3.0.23` — 2026-09-18 |
| **Fonte oficial** | `docs/README.md`, `docs/release-notes/README-3.3.0`, `dbscripts/xml/version.xml` (tag `3_3_0-23`, PKP); `pkp-lib` `composer.json` (`3_3_0-23`) |
| **Data de corte** | **2026-12-08** |
| **Escopo** | Compatibilidade OJS 3.3.0-23 × PHP; orientação de migração do subprojeto `versions/rjp-ojs` a partir de OJS 3.3.0-22 |
| **Método** | Leitura de fontes oficiais PKP + estado local de `versions/rjp-ojs` + docs locais anteriores |
| **Lacuna de governança** | `AGENTS.md` ausente na raiz do repositório na data de corte; nenhuma issue/branch de rastreio criada nesta análise |
| **Versão** | 0.1.1 |
| **Status** | Rascunho t?cnico |
| **Autor** | Ricardo **Brito** do Nascimento (britodfbr) <brito@incolume.com.br> |
| **Coautor** | Nefário OpenCode <dev@incolume.com.br> |

---

## 1. Objetivo

> **Regra de migração (PKP, para evitar problemas):** conforme <https://docs.pkp.sfu.ca/dev/upgrade-guide/en/>, saltos grandes aumentam risco. Migrar **versão por versão**, validando backup/upgrade/smoke test em cada etapa antes de avançar para a próxima.

Orientar a migração do `versions/rjp-ojs` de OJS **3.3.0-22** para OJS **3.3.0-23**, com foco em compatibilidade de PHP e riscos operacionais.

## 2. Delta 3.3.0-22 → 3.3.0-23

| Item | 3.3.0-22 | 3.3.0-23 |
|---|---|---|
| Tag / release | `3_3_0-22` / 3.3.0.22 (2025-11-19) | `3_3_0-23` / 3.3.0.23 (2026-09-18) |
| PHP declarado (README oficial) | 7.3.x, 7.4.x, 8.0.x, 8.1.x, 8.2.x | 7.3.x, 7.4.x, 8.0.x, 8.1.x, 8.2.x (**sem mudança**) |
| `pkp-lib` `composer.json` platform | `php: 7.3.0` | `php: 7.3.0` (**sem mudança**) |
| Segurança | #12022/#11978/#11973/#12039/#11977 | **#12977** desabilita carregamento de entidade XML externa (hardening XXE); **#13014** escape do título de galley no plugin PDF viewer; **#13024** valida categoria de plugin por whitelist antes de carregar; **#13030** restringe extensão de arquivo no import nativo; **#13294** checagem cruzada submission ID/file ID em `SubmissionDocumentsFilesGridHandler`; **#13335** limita extensões de imagem por finalidade; **#13344** garante que imagens de capa sejam arquivos de imagem; **#13343** impede autores de confirmar revisões abertas |
| Sessão/estabilidade | — | **#9859** corrige falhas menores por IDs de sessão obsoletos |
| Outros fixes (build 3.3.0-23) | — | #12163, #12189, #12291, #12003, #11995, #13036, #11832, #12182, #12091 |

### Impacto para o `rjp-ojs`

- **Segurança (alto):** #12977/#13030/#13024/#13335/#13344 reforçam defesa contra XXE, upload/import malicioso e carregamento indevido de plugin. Relevante para qualquer instância exposta.
- **Alinhamento com o subprojeto:** `docker-compose.yml`, `dotenv` e `README.md` do `rjp-ojs` já apontam para `3_3_0-23` como default; o `Dockerfile` ainda está inconsistente (assets em `3_3_0-15`, runtime em `3_3_0-23`). Migrar/alinhar para 3.3.0-23 elimina esse drift.
- **PHP 8.2:** permanece oficialmente suportado.

## 3. Matriz de compatibilidade — OJS 3.3.0-23 × PHP

| PHP | Declarado pelo README 3.3.0-23 | Evidência técnica | Suporte PHP (php.net, levantamento de 2026-12-02; referência local) | Veredito para 3.3.0-23 |
|---|---|---|---|---|
| 7.3 | Sim | platform 7.3.0 | EOL 2021-12-06 | Roda, **inseguro** (sem patches) |
| 7.4 | Sim | compatível | EOL 2022-11-28 | Roda, **inseguro** |
| 8.0 | Sim | compatível | EOL 2023-11-26 | Roda, **inseguro** |
| 8.1 | Sim | declarado no README | EOL 2025-12-31 | Declarado, mas **inseguro** (PHP EOL) |
| 8.2 | Sim | declarado no README; runtime do subprojeto 8.2.36 | Security até **2026-12-31** (23 dias após o corte) | **Melhor opção suportada pelo OJS 3.3.0-23** no curto prazo; usar 8.2.36+; planejar saída antes do EOL |
| 8.3+ | Não | não suportado pela linha 3.3 | 8.3+ com suporte | **Incompatível com OJS 3.3.0-23** |

**Conclusão:** 3.3.0-23 é o melhor alvo dentro da linha 3.3 para o `rjp-ojs` (suporte declarado a PHP 8.2 + correções de segurança mais recentes). O bloqueio estrutural permanece: EOL do PHP 8.2 em 2026-12-31 e ausência de suporte a PHP 8.3+ na linha 3.3.

## 4. Risco residual após migração para 3.3.0-23

Situação dos itens de segurança conhecidos após esta migração (residual = ainda em aberto):

| Item | Situação |
|---|---|
| CVE-2024-56525 (XXE → super admin) | Corrigido em 3.3.0-21; #12977 adiciona hardening XXE adicional |
| CVE-2025-13469 (XSS em `paymentForm.tpl`) | Mitigado por #12022 no 3.3.0-22 |
| CVE-2026-111609 (IDOR em assinaturas) | 3.3.0-24 previsto / 3.5.0-6 (verificar disponibilidade) |
| `pkp-lib` #13482 (escalação “add reviewer” → Site Admin) | Patch `13486.diff`; 3.3.0-24 previsto |
| CVE-2024-7902 (open redirect) | Verificar status no branch 3.3 |
| CVE-2024-25434/25436/25438 (XSS armazenado) | Releases posteriores da linha 3.3 |
| Dependências EOL | Laravel 7, Guzzle 6, Smarty 4.3, TinyMCE 4, Doctrine DBAL 2, Flysystem 1, Slim 3, Vue 2, Chart.js 2 |
| PHP 8.2 após 2026-12-31 | Sem correções futuras; qualquer CVE novo no runtime fica sem patch para a branch |

## 5. Estado observado do subprojeto `versions/rjp-ojs`

| Artefato | Estado observado | Impacto |
|---|---|---|
| `Dockerfile` | `ARG OJS_VERSION=3_3_0-15` (linha 24, estágio assets) **e** `ARG OJS_VERSION=3_3_0-23` (linha 63, runtime) | **Inconsistência crítica de build**: assets podem ser compilados para 3.3.0-15 enquanto runtime aponta para 3.3.0-23 |
| `docker-compose.yml` | `OJS_VERSION: ${OJS_VERSION:-3_3_0-23}`; imagem `incolume/rjp-ojs:${IMAGE_TAG:-0.10.0a4}` | Default do compose já aponta para 3.3.0-23 |
| `dotenv` | `OJS_VERSION=3_3_0-23`, `IMAGE_TAG=0.10.0a4` | Default de ambiente já aponta para 3.3.0-23 |
| `README.md` | Declara OJS `3_3_0-23` como default | Coerente com compose/dotenv; incoerente com ARG do estágio assets |
| `pyproject.toml` | `version = "0.10.0a6"` | Defasado em relação ao `IMAGE_TAG` (`0.10.0a4`) usado no compose/dotenv |
| Runtime | `php:8.2-fpm-alpine` (README: 8.2.36), nginx 1.30, PostgreSQL 16 no compose | Alinhado com suporte declarado do OJS 3.3.0-23 |
| Volumes locais | Existem `volumes/pgdata`, `volumes/db`, `volumes/private`, `volumes/public`, `volumes/config` | Migração deve ser tratada como **upgrade de instância com dados**, não instalação limpa |

## 6. Plano de migração recomendado (3.3.0-22 → 3.3.0-23)

### 6.1 Pré-migração

1. **Backup validado** (obrigatório): dump do PostgreSQL + cópia de `volumes/private`, `volumes/public`, `volumes/config/config.inc.php`. Registrar local e data do backup.
2. **Janela de manutenção**: suspender acesso de escrita e cron/agendamentos durante o upgrade.
3. **Auditoria rápida** (recomendado): contas admin inesperadas, plugins PHP suspeitos, logs de import/upload.

### 6.2 Mudanças de configuração (mínimo para 3.3.0-23)

1. **Unificar `OJS_VERSION=3_3_0-23`** em:
   - `Dockerfile`: remover duplicidade e manter um único `ARG OJS_VERSION=3_3_0-23` (estágio assets e runtime coerentes). **Prioridade alta** porque o repo já assume 3.3.0-23 em compose/dotenv/README.
   - `docker-compose.yml`: manter/confirmar `OJS_VERSION: ${OJS_VERSION:-3_3_0-23}`.
   - `dotenv` (e `.env` local): manter/confirmar `OJS_VERSION=3_3_0-23`.
2. **Manter PHP 8.2.36** (`php:8.2-fpm-alpine`).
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

### 6.4 Pós-migração (validação)

1. Confirmar versão instalada = `3.3.0.23`.
2. Validar import nativo (extensões/arquivos), upload de imagens de capa, carregamento de plugins, visualização de galley PDF.
3. Validar login, submissão, fluxo editorial, publicação.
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
| Permanecer em 3.3.0-22 | **Não recomendado**. 3.3.0-23 adiciona hardening de segurança importante (XXE/import/plugin/imagens). |
| Migrar para 3.3.0-23 | **Sim, preferível dentro da 3.3**. É o default já assumido pelo `rjp-ojs`; falta apenas corrigir o ARG inconsistente no `Dockerfile`. |
| Permanecer em 3.3.0-23 após migração | **Transitório** até 2026-12-31 (EOL PHP 8.2). Monitorar 3.3.0-24. |
| Migrar para 3.3.0-24 | Avaliar quando lançado; esperado para fechar #13482/CVE-2026-111609. |
| Migrar para OJS 3.5 LTS + PHP 8.3+ | **Alvo estrutural** pós-EOL do PHP 8.2. |

## 8. Evidências e referências

- OJS 3.3.0-23 README: `https://raw.githubusercontent.com/pkp/ojs/3_3_0-23/docs/README.md`
- OJS 3.3.0-23 release notes: `https://raw.githubusercontent.com/pkp/ojs/3_3_0-23/docs/release-notes/README-3.3.0`
- OJS 3.3.0-23 version.xml: `https://raw.githubusercontent.com/pkp/ojs/3_3_0-23/dbscripts/xml/version.xml`
- pkp-lib 3.3.0-23 composer.json: `https://raw.githubusercontent.com/pkp/pkp-lib/3_3_0-23/composer.json`
- PHP supported versions: <https://www.php.net/supported-versions.php>
- PHP EOL branches: <https://www.php.net/eol.php>
- Documento local base: `versions/rjp-ojs/docs/analysis_artifacts/compatibilidade-ojs-3.3.0-22-php.md`

---

**Estado:** documento gerado (rascunho técnico). Nenhum teste executado; nenhuma migração aplicada; nenhum commit realizado. Pendências de governança: criar issue de rastreio antes de commit/alterações adicionais e alinhar versionamento do subprojeto (`pyproject.toml`/`IMAGE_TAG`) conforme regra do projeto.
