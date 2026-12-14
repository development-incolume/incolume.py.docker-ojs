# Compatibilidade e migração — OJS 3.3.0-22 × PHP

| Campo | Valor |
|-------|-------|
| **Objeto** | Open Journal Systems **3.3.0-22** (tag `3_3_0-22`) |
| **Release** | `3.3.0.22` — 2025-11-19 |
| **Fonte oficial** | `docs/README.md`, `docs/release-notes/README-3.3.0`, `dbscripts/xml/version.xml` (tag `3_3_0-22`, PKP); `pkp-lib` `composer.json` (`3_3_0-22`) |
| **Data de corte** | **2026-12-08** |
| **Escopo** | Compatibilidade OJS 3.3.0-22 × PHP; orientação de migração do subprojeto `versions/rjp-ojs` a partir de OJS 3.3.0-21 |
| **Método** | Leitura de fontes oficiais PKP + estado local de `versions/rjp-ojs` + docs locais anteriores |
| **Lacuna de governança** | `AGENTS.md` ausente na raiz do repositório na data de corte; nenhuma issue/branch de rastreio criada nesta análise |
| **Versão** | 0.1.1 |
| **Status** | Rascunho t?cnico |
| **Autor** | Ricardo **Brito** do Nascimento (britodfbr) <brito@incolume.com.br> |
| **Coautor** | Nefário OpenCode <dev@incolume.com.br> |

---

## 1. Objetivo

> **Regra de migração (PKP, para evitar problemas):** conforme <https://docs.pkp.sfu.ca/dev/upgrade-guide/en/>, saltos grandes aumentam risco. Migrar **versão por versão**, validando backup/upgrade/smoke test em cada etapa antes de avançar para a próxima.

Orientar a migração do `versions/rjp-ojs` de OJS **3.3.0-21** para OJS **3.3.0-22**, com foco em compatibilidade de PHP e riscos operacionais.

## 2. Delta 3.3.0-21 → 3.3.0-22

| Item | 3.3.0-21 | 3.3.0-22 |
|---|---|---|
| Tag / release | `3_3_0-21` / 3.3.0.21 (2025-05-23) | `3_3_0-22` / 3.3.0.22 (2025-11-19) |
| PHP declarado (README oficial) | 7.3.x, 7.4.x, 8.0.x, 8.1.x, 8.2.x | 7.3.x, 7.4.x, 8.0.x, 8.1.x, 8.2.x (**sem mudança**) |
| `pkp-lib` `composer.json` platform | `php: 7.3.0` | `php: 7.3.0` (**sem mudança**) |
| Segurança | #10738/#11399/#11242 | **#12022** escape correto de instruções de pagamento (mapeado ao CVE-2025-13469 no doc local); **#11978** CSRF check no formulário de login; **#11973** sanitiza nomes de arquivos de issue importados; **#12039** restringe `hrefs` apenas para imports via linha de comando; **#11977** escape de busca por palavra-chave no coletor de instituição; **#11974** validação de cor base no tema padrão |
| Outros fixes (build 3.3.0-22) | — | #10139 busca por autor não puxa keywords; #11598 título com prefixo no depósito Crossref (OPS); #11305 hook em `PKPReviewerReviewStep3Form::saveForLater`; #10941 políticas de seção inativa não exibidas na página de submissões |

### Impacto para o `rjp-ojs`

- **Segurança:** #12022, #11978, #11973, #12039 e #11977 reduzem superfície XSS/CSRF/import. Migração recomendada.
- **PHP 8.2:** sem mudança de contrato; segue oficialmente suportado pelo 3.3.0-22.
- **Operação:** patch pequeno, baixo risco de regressão esperado (ainda assim validar login, pagamento, import e busca).

## 3. Matriz de compatibilidade — OJS 3.3.0-22 × PHP

| PHP | Declarado pelo README 3.3.0-22 | Evidência técnica | Suporte PHP (php.net, levantamento de 2026-12-02; referência local) | Veredito para 3.3.0-22 |
|---|---|---|---|---|
| 7.3 | Sim | platform 7.3.0 | EOL 2021-12-06 | Roda, **inseguro** (sem patches) |
| 7.4 | Sim | compatível | EOL 2022-11-28 | Roda, **inseguro** |
| 8.0 | Sim | compatível | EOL 2023-11-26 | Roda, **inseguro** |
| 8.1 | Sim | declarado no README | EOL 2025-12-31 | Declarado, mas **inseguro** (PHP EOL) |
| 8.2 | Sim | declarado no README; runtime do subprojeto 8.2.36 | Security até **2026-12-31** (23 dias após o corte) | **Melhor opção suportada pelo OJS 3.3.0-22** no curto prazo; usar 8.2.36+; planejar saída antes do EOL |
| 8.3+ | Não | não suportado pela linha 3.3 | 8.3+ com suporte | **Incompatível com OJS 3.3.0-22** |

**Conclusão:** 3.3.0-22 mantém o melhor alinhamento disponível na linha 3.3 para PHP 8.2. O limite estrutural permanece: PHP 8.2 sai de suporte em 2026-12-31 e a linha 3.3 não suporta PHP 8.3+.

## 4. Risco residual após migração para 3.3.0-22

Situação dos itens de segurança conhecidos após esta migração (residual = ainda em aberto):

| Item | Situação |
|---|---|
| CVE-2024-56525 (XXE → super admin) | Corrigido em 3.3.0-21 |
| CVE-2025-13469 (XSS em `paymentForm.tpl`) | **Mitigado por #12022 no 3.3.0-22** (mapeamento do doc local) |
| CVE-2026-111609 (IDOR em assinaturas) | 3.3.0-24 previsto / 3.5.0-6 |
| `pkp-lib` #13482 (escalação “add reviewer” → Site Admin) | Patch `13486.diff`; 3.3.0-24 previsto |
| CVE-2024-7902 (open redirect) | Release posterior / verificar status no branch 3.3 |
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
| Runtime | `php:8.2-fpm-alpine` (README: 8.2.36), nginx 1.30, PostgreSQL 16 no compose | **Alinhado com o suporte declarado pelo OJS 3.3.0-22**; EOL PHP 8.2 em 2026-12-31 |
| Volumes locais | Existem `volumes/pgdata`, `volumes/db`, `volumes/private`, `volumes/public`, `volumes/config` | Migração deve ser tratada como **upgrade de instância com dados**, não instalação limpa |

## 6. Plano de migração recomendado (3.3.0-21 → 3.3.0-22)

### 6.1 Pré-migração

1. **Backup validado** (obrigatório): dump do PostgreSQL + cópia de `volumes/private`, `volumes/public`, `volumes/config/config.inc.php`. Registrar local e data do backup.
2. **Janela de manutenção**: suspender acesso de escrita e cron/agendamentos durante o upgrade.
3. **Confirmar alvo**: avaliar salto para 3.3.0-23/24 (já referenciado no compose/dotenv) após validação.

### 6.2 Mudanças de configuração (mínimo para 3.3.0-22)

1. **Unificar `OJS_VERSION=3_3_0-22`** em:
   - `Dockerfile`: remover duplicidade e manter um único `ARG OJS_VERSION=3_3_0-22`.
   - `docker-compose.yml`: `OJS_VERSION: ${OJS_VERSION:-3_3_0-22}`.
   - `dotenv` (e `.env` local): `OJS_VERSION=3_3_0-22`.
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

1. Confirmar versão instalada = `3.3.0.22`.
2. Validar login (CSRF #11978), fluxo de pagamento/instruções (#12022), import de issue/arquivos (#11973/#12039), busca.
3. Acessar home, submissão, fluxo editorial, galley/PDF.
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
| Permanecer em 3.3.0-21 | **Não recomendado**. 3.3.0-22 fecha XSS/CSRF/import relevantes (#12022/#11978/#11973/#12039/#11977). |
| Migrar para 3.3.0-22 | **Sim**. Melhor release 3.3 disponível para PHP 8.2 antes de 3.3.0-23. |
| Permanecer em 3.3.0-22 após migração | **Transitório** até 2026-12-31 (EOL PHP 8.2). |
| Migrar para 3.3.0-23/24 | **Preferível dentro da linha 3.3**. |
| Migrar para OJS 3.5 LTS + PHP 8.3+ | **Alvo estrutural** pós-EOL do PHP 8.2. |

## 8. Evidências e referências

- OJS 3.3.0-22 README: `https://raw.githubusercontent.com/pkp/ojs/3_3_0-22/docs/README.md`
- OJS 3.3.0-22 release notes: `https://raw.githubusercontent.com/pkp/ojs/3_3_0-22/docs/release-notes/README-3.3.0`
- OJS 3.3.0-22 version.xml: `https://raw.githubusercontent.com/pkp/ojs/3_3_0-22/dbscripts/xml/version.xml`
- pkp-lib 3.3.0-22 composer.json: `https://raw.githubusercontent.com/pkp/pkp-lib/3_3_0-22/composer.json`
- PHP supported versions: <https://www.php.net/supported-versions.php>
- PHP EOL branches: <https://www.php.net/eol.php>
- Documento local base: `versions/rjp-ojs/docs/analysis_artifacts/compatibilidade-ojs-3.3.0-21-php.md`

---

**Estado:** documento gerado (rascunho técnico). Nenhum teste executado; nenhuma migração aplicada; nenhum commit realizado. Pendências de governança: criar issue de rastreio antes de commit/alterações adicionais e alinhar versionamento do subprojeto (`pyproject.toml`/`IMAGE_TAG`) conforme regra do projeto.
