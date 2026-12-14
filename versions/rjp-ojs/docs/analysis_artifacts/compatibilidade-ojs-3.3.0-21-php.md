# Compatibilidade e migração — OJS 3.3.0-21 × PHP

| Campo | Valor |
|-------|-------|
| **Objeto** | Open Journal Systems **3.3.0-21** (tag `3_3_0-21`) |
| **Release** | `3.3.0.21` — 2025-05-23 |
| **Fonte oficial** | `docs/README.md`, `docs/release-notes/README-3.3.0`, `dbscripts/xml/version.xml` (tag `3_3_0-21`, PKP); `pkp-lib` `composer.json` (`3_3_0-21`) |
| **Data de corte** | **2026-12-08** |
| **Escopo** | Compatibilidade OJS 3.3.0-21 × PHP; orientação de migração do subprojeto `versions/rjp-ojs` a partir de OJS 3.3.0-20 |
| **Método** | Leitura de fontes oficiais PKP + estado local de `versions/rjp-ojs` + docs locais anteriores |
| **Lacuna de governança** | `AGENTS.md` ausente na raiz do repositório na data de corte; nenhuma issue/branch de rastreio criada nesta análise |
| **Versão** | 0.1.1 |
| **Status** | Rascunho t?cnico |
| **Autor** | Ricardo **Brito** do Nascimento (britodfbr) <brito@incolume.com.br> |
| **Coautor** | Nefário OpenCode <dev@incolume.com.br> |

---

## 1. Objetivo

> **Regra de migração (PKP, para evitar problemas):** conforme <https://docs.pkp.sfu.ca/dev/upgrade-guide/en/>, saltos grandes aumentam risco. Migrar **versão por versão**, validando backup/upgrade/smoke test em cada etapa antes de avançar para a próxima.

Orientar a migração do `versions/rjp-ojs` de OJS **3.3.0-20** para OJS **3.3.0-21**, com foco em compatibilidade de PHP e riscos operacionais.

## 2. Delta 3.3.0-20 → 3.3.0-21

| Item | 3.3.0-20 | 3.3.0-21 |
|---|---|---|
| Tag / release | `3_3_0-20` / 3.3.0.20 (2024-11-29) | `3_3_0-21` / 3.3.0.21 (2025-05-23) |
| PHP declarado (README oficial) | 7.3.x, 7.4.x, 8.0.x (histórico; README da tag 3.3.0-20 estava inconsistente) | **7.3.x, 7.4.x, 8.0.x, 8.1.x, 8.2.x** (mudança relevante) |
| `pkp-lib` `composer.json` platform | `php: 7.3.0` | `php: 7.3.0` (sem mudança) |
| Compatibilidade PHP 8.x | correções acumuladas até 3.3.0-18 | **#11049** corrige reset de senha com falha no PHP 8.1; suporte oficial passa a incluir 8.1/8.2 |
| Segurança | #10213/#10249 consolidados | **#10738** bloqueia importação de usuário XML com `role_id = ROLE_ID_SITE_ADMIN` (mitiga escalada de privilégio via import; alinhado ao CVE-2024-56525); **#11399** faz escape correto do nome de arquivo no upload bounce de plugin; **#11242** corrige concatenação de URL para evitar redirecionamento por subdomínio |

### Correções 3.3.0-21 com impacto direto para o `rjp-ojs`

- **CVE-2024-56525 (XXE → criação de super admin, CVSS 9.8):** corrigido na linha 3.3 em 3.3.0-21 (mapeamento já registrado no doc local de 3.3.0-15). Esta é a razão de segurança mais forte para sair de versões ≤ 3.3.0-20.
- **PHP 8.2 (runtime do subprojeto):** passa a ser oficialmente declarado no README do 3.3.0-21. Alinha contrato do upstream com o runtime já usado pelo `rjp-ojs`.
- **#11049:** corrige reset de senha em PHP 8.1; relevante para ambientes que ainda usem 8.1 e indicador de maturidade do suporte PHP 8.x.
- **#11399 / #10738:** endurecimento de upload/import.

## 3. Matriz de compatibilidade — OJS 3.3.0-21 × PHP

| PHP | Declarado pelo README 3.3.0-21 | Evidência técnica | Suporte PHP (php.net, levantamento de 2026-12-02; referência local) | Veredito para 3.3.0-21 |
|---|---|---|---|---|
| 7.3 | Sim | platform 7.3.0 | EOL 2021-12-06 | Roda, **inseguro** (sem patches) |
| 7.4 | Sim | compatível | EOL 2022-11-28 | Roda, **inseguro** |
| 8.0 | Sim | compatível | EOL 2023-11-26 | Roda, **inseguro** |
| 8.1 | Sim | declarado no README; #11049 corrigido | EOL 2025-12-31 | Declarado, mas **inseguro** (PHP EOL) |
| 8.2 | Sim | declarado no README; runtime do subprojeto 8.2.36 | Security até **2026-12-31** (23 dias após o corte) | **Melhor opção suportada pelo OJS 3.3.0-21** no curto prazo; usar 8.2.36+; planejar saída antes do EOL |
| 8.3+ | Não | não suportado pela linha 3.3 | 8.3+ com suporte | **Incompatível com OJS 3.3.0-21** |

**Conclusão:** 3.3.0-21 é o primeiro release da série analisada que alinha formalmente o suporte a PHP 8.2 com o runtime do `rjp-ojs`. Ainda não resolve a sustentabilidade pós-2026-12-31.

## 4. Risco residual após migração para 3.3.0-21

Situação dos itens de segurança conhecidos após esta migração (residual = ainda em aberto):

| Item | Situação |
|---|---|
| CVE-2024-56525 (XXE → super admin) | **Corrigido em 3.3.0-21** (não residual nesta versão) |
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
| Runtime | `php:8.2-fpm-alpine` (README: 8.2.36), nginx 1.30, PostgreSQL 16 no compose | **Alinhado com o suporte declarado pelo OJS 3.3.0-21**; EOL PHP 8.2 em 2026-12-31 |
| Volumes locais | Existem `volumes/pgdata`, `volumes/db`, `volumes/private`, `volumes/public`, `volumes/config` | Migração deve ser tratada como **upgrade de instância com dados**, não instalação limpa |

## 6. Plano de migração recomendado (3.3.0-20 → 3.3.0-21)

### 6.1 Pré-migração

1. **Backup validado** (obrigatório): dump do PostgreSQL + cópia de `volumes/private`, `volumes/public`, `volumes/config/config.inc.php`. Registrar local e data do backup.
2. **Janela de manutenção**: suspender acesso de escrita e cron/agendamentos durante o upgrade.
3. **Verificação de integridade/comprometimento** (recomendado ao sair de versões ≤ 3.3.0-20): revisar contas admin inesperadas, plugins PHP suspeitos em `plugins/`, logs de importação XML/usuários, e acessos administrativos.
4. **Confirmar alvo**: avaliar salto para 3.3.0-23/24 (já referenciado no compose/dotenv) após validação.

### 6.2 Mudanças de configuração (mínimo para 3.3.0-21)

1. **Unificar `OJS_VERSION=3_3_0-21`** em:
   - `Dockerfile`: remover duplicidade e manter um único `ARG OJS_VERSION=3_3_0-21` (estágio assets e runtime coerentes).
   - `docker-compose.yml`: `OJS_VERSION: ${OJS_VERSION:-3_3_0-21}`.
   - `dotenv` (e `.env` local): `OJS_VERSION=3_3_0-21`.
2. **Manter PHP 8.2.36** (`php:8.2-fpm-alpine`). Esta é agora uma combinação explicitamente suportada pelo OJS 3.3.0-21.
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

1. Confirmar versão instalada = `3.3.0.21`.
2. Acessar home, login, submissão, fluxo editorial, galley/PDF.
3. Testar reset de senha (superfície #11049).
4. Testar import/export XML e fluxos administrativos de usuários/plugins (superfícies #10738/#11399).
5. Validar tarefas agendadas: `docker compose exec ojs ojs-run-scheduled`.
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
| Permanecer em 3.3.0-20 | **Não**. 3.3.0-21 corrige CVE-2024-56525 (XXE/super admin, crítico) e oficializa PHP 8.2. |
| Migrar para 3.3.0-21 | **Sim, fortemente recomendado**. Melhor ponto da linha 3.3 para o runtime PHP 8.2.36 do `rjp-ojs`. |
| Permanecer em 3.3.0-21 após migração | **Transitório** até 2026-12-31 (EOL PHP 8.2). Ainda faltam correções presentes em 3.3.0-23/24. |
| Migrar para 3.3.0-23/24 | **Preferível dentro da linha 3.3**. Validar compatibilidade e patches. |
| Migrar para OJS 3.5 LTS + PHP 8.3+ | **Alvo estrutural** para sustentabilidade pós-EOL do PHP 8.2. |

## 8. Evidências e referências

- OJS 3.3.0-21 README: `https://raw.githubusercontent.com/pkp/ojs/3_3_0-21/docs/README.md`
- OJS 3.3.0-21 release notes: `https://raw.githubusercontent.com/pkp/ojs/3_3_0-21/docs/release-notes/README-3.3.0`
- OJS 3.3.0-21 version.xml: `https://raw.githubusercontent.com/pkp/ojs/3_3_0-21/dbscripts/xml/version.xml`
- pkp-lib 3.3.0-21 composer.json: `https://raw.githubusercontent.com/pkp/pkp-lib/3_3_0-21/composer.json`
- PHP supported versions: <https://www.php.net/supported-versions.php>
- PHP EOL branches: <https://www.php.net/eol.php>
- Documento local base: `versions/rjp-ojs/docs/analysis_artifacts/compatibilidade-ojs-3.3.0-20-php.md`
- Documento local (base histórica): `versions/rjp-ojs/docs/analysis_artifacts/compatibilidade-ojs-3.3.0-15-php.md`

---

**Estado:** documento gerado (rascunho técnico). Nenhum teste executado; nenhuma migração aplicada; nenhum commit realizado. Pendências de governança: criar issue de rastreio antes de commit/alterações adicionais e alinhar versionamento do subprojeto (`pyproject.toml`/`IMAGE_TAG`) conforme regra do projeto.
