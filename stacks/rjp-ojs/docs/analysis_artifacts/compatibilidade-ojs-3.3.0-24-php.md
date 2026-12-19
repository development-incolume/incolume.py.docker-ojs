# Compatibilidade e migração — OJS 3.3.0-24 × PHP

| Campo | Valor |
|-------|-------|
| **Objeto** | Open Journal Systems **3.3.0-24** (tag `3_3_0-24`) |
| **Release** | `3.3.0.24` — 2026-10-30 |
| **Fonte oficial** | `docs/README.md`, `docs/release-notes/README-3.3.0`, `dbscripts/xml/version.xml` (tag `3_3_0-24`, PKP); `pkp-lib` `composer.json` (`3_3_0-24`) |
| **Data de corte** | **2026-12-08** |
| **Escopo** | Compatibilidade OJS 3.3.0-24 × PHP; orientação de migração do subprojeto `versions/rjp-ojs` a partir de OJS 3.3.0-23 |
| **Método** | Leitura de fontes oficiais PKP + estado local de `versions/rjp-ojs` + docs locais anteriores |
| **Lacuna de governança** | `AGENTS.md` ausente na raiz do repositório na data de corte; nenhuma issue/branch de rastreio criada nesta análise |
| **Versão** | 0.1.1 |
| **Status** | Rascunho t?cnico |
| **Autor** | Ricardo **Brito** do Nascimento (britodfbr) <brito@incolume.com.br> |
| **Coautor** | Nefário OpenCode <dev@incolume.com.br> |

---

## 1. Objetivo

> **Regra de migração (PKP, para evitar problemas):** conforme <https://docs.pkp.sfu.ca/dev/upgrade-guide/en/>, saltos grandes aumentam risco. Migrar **versão por versão**, validando backup/upgrade/smoke test em cada etapa antes de avançar para a próxima.

Orientar a migração do `versions/rjp-ojs` de OJS **3.3.0-23** para OJS **3.3.0-24**, com foco em compatibilidade de PHP e riscos operacionais.

## 2. Delta 3.3.0-23 → 3.3.0-24

| Item | 3.3.0-23 | 3.3.0-24 |
|---|---|---|
| Tag / release | `3_3_0-23` / 3.3.0.23 (2026-09-18) | `3_3_0-24` / 3.3.0.24 (2026-10-30) |
| PHP declarado (README oficial) | 7.3.x, 7.4.x, 8.0.x, 8.1.x, 8.2.x | 7.3.x, 7.4.x, 8.0.x, 8.1.x, 8.2.x (**sem mudança**) |
| `pkp-lib` `composer.json` platform | `php: 7.3.0` | `php: 7.3.0` (**sem mudança**) |
| Segurança / controle de acesso | #12977/#13030/#13024/#13294/#13335/#13344 | **#13482** valida IDs de grupo de usuário ao inscrever/criar avaliadores no fluxo editorial (fecha escalada “add reviewer” → Site Admin, pendente desde relatórios anteriores); **#13494** garante nível de administração adequado no merge de usuários; **#13438** exige ao menos nível parcial de administração na API de usuários; **#13437** escape do motivo de desativação do usuário; **#13621** escape do título da submissão na página do avaliador; **#13623** escape da declaração de copyright; **#13616** desabilita `isEvalSupported` no pdf.js (mitiga CVE-2024-4367); **#13560/#13581/#13637/#13663** endurecimento de gestão de arquivos públicos/revisões/IDs |

### Impacto para o `rjp-ojs`

- **Crítico:** #13482 fecha o vetor de escalada de privilégio por atribuição de avaliador (`pkp-lib` #13482), citado nos relatórios anteriores como pendente. Esta é a principal razão para migrar de 3.3.0-23 para 3.3.0-24.
- **Segurança adicional:** #13616 (pdf.js/CVE-2024-4367), #13438/#13494 (controle de acesso admin/API), múltiplos escapes de saída.
- **PHP 8.2:** permanece oficialmente suportado.

## 3. Matriz de compatibilidade — OJS 3.3.0-24 × PHP

| PHP | Declarado pelo README 3.3.0-24 | Evidência técnica | Suporte PHP (php.net, levantamento de 2026-12-02; referência local) | Veredito para 3.3.0-24 |
|---|---|---|---|---|
| 7.3 | Sim | platform 7.3.0 | EOL 2021-12-06 | Roda, **inseguro** (sem patches) |
| 7.4 | Sim | compatível | EOL 2022-11-28 | Roda, **inseguro** |
| 8.0 | Sim | compatível | EOL 2023-11-26 | Roda, **inseguro** |
| 8.1 | Sim | declarado no README | EOL 2025-12-31 | Declarado, mas **inseguro** (PHP EOL) |
| 8.2 | Sim | declarado no README; runtime do subprojeto 8.2.36 | Security até **2026-12-31** (23 dias após o corte) | **Melhor opção suportada pelo OJS 3.3.0-24** no curto prazo; usar 8.2.36+; planejar saída antes do EOL |
| 8.3+ | Não | não suportado pela linha 3.3 | 8.3+ com suporte | **Incompatível com OJS 3.3.0-24** |

**Conclusão:** 3.3.0-24 mantém suporte declarado a PHP 8.2 e fecha a escalada #13482. Não adiciona suporte a PHP 8.3+ (isso aparece no 3.3.0-25).

## 4. Risco residual após migração para 3.3.0-24

Situação dos itens de segurança conhecidos após esta migração (residual = ainda em aberto):

| Item | Situação |
|---|---|
| `pkp-lib` #13482 (escalada “add reviewer” → Site Admin) | **Corrigido em 3.3.0-24** |
| CVE-2024-56525 (XXE → super admin) | Corrigido em 3.3.0-21; hardening adicional em 3.3.0-23 |
| CVE-2025-13469 (XSS em `paymentForm.tpl`) | Mitigado por #12022 no 3.3.0-22 |
| CVE-2024-4367 (pdf.js) | **Mitigado por #13616 no 3.3.0-24** |
| CVE-2026-111609 (IDOR em assinaturas) | Não identificado explicitamente no changelog 3.3.0-24 consultado; verificar status no tracker PKP |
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
| Runtime | `php:8.2-fpm-alpine` (README: 8.2.36), nginx 1.30, PostgreSQL 16 no compose | Alinhado com suporte declarado do OJS 3.3.0-24 |
| Volumes locais | Existem `volumes/pgdata`, `volumes/db`, `volumes/private`, `volumes/public`, `volumes/config` | Migração deve ser tratada como **upgrade de instância com dados**, não instalação limpa |

## 6. Plano de migração recomendado (3.3.0-23 → 3.3.0-24)

### 6.1 Pré-migração

1. **Backup validado** (obrigatório): dump do PostgreSQL + cópia de `volumes/private`, `volumes/public`, `volumes/config/config.inc.php`. Registrar local e data do backup.
2. **Auditoria de segurança antes do upgrade** (fortemente recomendada): revisar contas com papel Site Admin, usuários promovidos recentemente, plugins `.php` inesperados e logs de ações de avaliador/merge de usuários (superfícies #13482/#13494/#13438).
3. **Janela de manutenção**: suspender acesso de escrita e cron/agendamentos durante o upgrade.

### 6.2 Mudanças de configuração (mínimo para 3.3.0-24)

1. **Unificar `OJS_VERSION=3_3_0-24`** em:
   - `Dockerfile`: remover duplicidade e manter um único `ARG OJS_VERSION=3_3_0-24`.
   - `docker-compose.yml`: `OJS_VERSION: ${OJS_VERSION:-3_3_0-24}`.
   - `dotenv` (e `.env` local): `OJS_VERSION=3_3_0-24`.
2. **Manter PHP 8.2.36** (`php:8.2-fpm-alpine`).
3. **Revisar tag da imagem** (`IMAGE_TAG`/`pyproject.toml`) para evitar drift.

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

1. Confirmar versão instalada = `3.3.0.24`.
2. Validar fluxos de avaliador/atribuição de papéis (superfície #13482).
3. Validar merge de usuários e API de usuários (perfis administrativos).
4. Validar visualização de PDF/galley (pdf.js #13616).
5. Validar import/export, uploads, tarefas agendadas.
6. Revisar logs (`volumes/logs`, nginx/php-fpm) sem erros fatais/deprecation bloqueante.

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
| Permanecer em 3.3.0-23 | **Não**. 3.3.0-24 fecha a escalada crítica #13482 e mitiga CVE-2024-4367 (pdf.js). |
| Migrar para 3.3.0-24 | **Sim, fortemente recomendado**. |
| Permanecer em 3.3.0-24 após migração | **Transitório** até 2026-12-31 (EOL PHP 8.2). |
| Migrar para 3.3.0-25 | **Preferível** (adiciona suporte declarado a PHP 8.3 e mais correções). |
| Migrar para OJS 3.5 LTS + PHP 8.3+ | **Alvo estrutural** pós-EOL do PHP 8.2. |

## 8. Evidências e referências

- OJS 3.3.0-24 README: `https://raw.githubusercontent.com/pkp/ojs/3_3_0-24/docs/README.md`
- OJS 3.3.0-24 release notes: `https://raw.githubusercontent.com/pkp/ojs/3_3_0-24/docs/release-notes/README-3.3.0`
- OJS 3.3.0-24 version.xml: `https://raw.githubusercontent.com/pkp/ojs/3_3_0-24/dbscripts/xml/version.xml`
- pkp-lib 3.3.0-24 composer.json: `https://raw.githubusercontent.com/pkp/pkp-lib/3_3_0-24/composer.json`
- PHP supported versions: <https://www.php.net/supported-versions.php>
- PHP EOL branches: <https://www.php.net/eol.php>
- Documento local base: `versions/rjp-ojs/docs/analysis_artifacts/compatibilidade-ojs-3.3.0-23-php.md`

---

**Estado:** documento gerado (rascunho técnico). Nenhum teste executado; nenhuma migração aplicada; nenhum commit realizado. Pendências de governança: criar issue de rastreio antes de commit/alterações adicionais e alinhar versionamento do subprojeto (`pyproject.toml`/`IMAGE_TAG`) conforme regra do projeto.
