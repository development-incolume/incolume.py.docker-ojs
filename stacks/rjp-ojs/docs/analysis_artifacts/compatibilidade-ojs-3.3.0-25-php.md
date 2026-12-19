# Compatibilidade e migração — OJS 3.3.0-25 × PHP

| Campo | Valor |
|-------|-------|
| **Objeto** | Open Journal Systems **3.3.0-25** (tag `3_3_0-25`) |
| **Release** | `3.3.0.25` — 2026-12-04 |
| **Fonte oficial** | `docs/README.md`, `docs/release-notes/README-3.3.0`, `dbscripts/xml/version.xml` (tag `3_3_0-25`, PKP); `pkp-lib` `composer.json` (`3_3_0-25`) |
| **Data de corte** | **2026-12-08** |
| **Escopo** | Compatibilidade OJS 3.3.0-25 × PHP; orientação de migração do subprojeto `versions/rjp-ojs` a partir de OJS 3.3.0-24 |
| **Método** | Leitura de fontes oficiais PKP + estado local de `versions/rjp-ojs` + docs locais anteriores |
| **Lacuna de governança** | `AGENTS.md` ausente na raiz do repositório na data de corte; nenhuma issue/branch de rastreio criada nesta análise |
| **Versão** | 0.1.1 |
| **Status** | Rascunho t?cnico |
| **Autor** | Ricardo **Brito** do Nascimento (britodfbr) <brito@incolume.com.br> |
| **Coautor** | Nefário OpenCode <dev@incolume.com.br> |

---

## 1. Objetivo

> **Regra de migração (PKP, para evitar problemas):** conforme <https://docs.pkp.sfu.ca/dev/upgrade-guide/en/>, saltos grandes aumentam risco. Migrar **versão por versão**, validando backup/upgrade/smoke test em cada etapa antes de avançar para a próxima.

Orientar a migração do `versions/rjp-ojs` de OJS **3.3.0-24** para OJS **3.3.0-25**, com foco em compatibilidade de PHP e riscos operacionais.

## 2. Delta 3.3.0-24 → 3.3.0-25

| Item | 3.3.0-24 | 3.3.0-25 |
|---|---|---|
| Tag / release | `3_3_0-24` / 3.3.0.24 (2026-10-30) | `3_3_0-25` / 3.3.0.25 (2026-12-04) |
| PHP declarado (README oficial) | 7.3.x, 7.4.x, 8.0.x, 8.1.x, 8.2.x | **7.3.x, 7.4.x, 8.0.x, 8.1.x, 8.2.x, 8.3.x** (adiciona PHP 8.3) |
| `pkp-lib` `composer.json` platform | `php: 7.3.0` | `php: 7.3.0` (**sem mudança**) |
| Segurança / hardening | #13482/#13494/#13438/#13616 etc. | **#13971** restringe open redirect em `signOutAsUser`; **#13967** garante que ID de arquivo de submissão só é aceito para operações apropriadas; **#13843** escape adequado de títulos de submissão; **#13952** melhorias no tratamento de saída de templates; **#13933** melhorias no tratamento de conteúdo TinyMCE; **#13939** melhorias no preview de páginas customizadas; **#13958** melhorias na exibição de erro de plugins de exportação; **#13847** correção de validação de identificador ORCID; **#13867** remove capacidade não usada de cópia BCC ao remetente |
| Estabilidade/bugs | — | #13687 retorna 404 (não 500) para revisão de arquivo inexistente; #13711 404 em issue galley sem segmento; #13693 warning em `installPluginVersion.php`; #13786 (3.3 only) correção de tema padrão |

### Impacto para o `rjp-ojs`

- **PHP 8.3 passa a ser declarado** no README do 3.3.0-25. Isso abre caminho para sair do PHP 8.2 (EOL 2026-12-31) sem trocar de linha OJS.
- **Segurança:** #13971 (open redirect), #13967 (autorização por arquivo de submissão), #13843/#13952/#13933 (escape/output handling) são motivos concretos para migrar.
- **Operação:** inclui correções de erro 500→404 e bug do tema padrão (#13786).

## 3. Matriz de compatibilidade — OJS 3.3.0-25 × PHP

| PHP | Declarado pelo README 3.3.0-25 | Evidência técnica | Suporte PHP (php.net, levantamento de 2026-12-02; referência local) | Veredito para 3.3.0-25 |
|---|---|---|---|---|
| 7.3 | Sim | platform 7.3.0 | EOL 2021-12-06 | Roda, **inseguro** (sem patches) |
| 7.4 | Sim | compatível | EOL 2022-11-28 | Roda, **inseguro** |
| 8.0 | Sim | compatível | EOL 2023-11-26 | Roda, **inseguro** |
| 8.1 | Sim | declarado no README | EOL 2025-12-31 | Declarado, mas **inseguro** (PHP EOL) |
| 8.2 | Sim | declarado no README | Security até **2026-12-31** | Suportado pelo OJS, mas **janela PHP termina em 2026-12-31** |
| 8.3 | **Sim (novo)** | declarado no README 3.3.0-25 | Suportado pelo PHP (security até 2027-12-31, conforme ciclo PHP) | **Melhor opção de runtime** para 3.3.0-25: suportado pelo OJS e com janela de segurança PHP maior |
| 8.4+ | Não | não declarado | Ativo até 2026-12-31 | Não declarado pelo 3.3.0-25 |

**Conclusão:** 3.3.0-25 é o primeiro release da série analisada que declara PHP 8.3. Para o `rjp-ojs`, isso permite planejar migração de runtime para PHP 8.3 mantendo OJS 3.3.0-25.

## 4. Risco residual após migração para 3.3.0-25

Situação dos itens de segurança conhecidos após esta migração (residual = ainda em aberto):

| Item | Situação |
|---|---|
| `pkp-lib` #13482 (escalada “add reviewer” → Site Admin) | Corrigido em 3.3.0-24 |
| CVE-2024-56525 (XXE → super admin) | Corrigido em 3.3.0-21; hardening adicional em 3.3.0-23 |
| CVE-2024-4367 (pdf.js) | Mitigado por #13616 no 3.3.0-24 |
| CVE-2025-13469 (XSS em `paymentForm.tpl`) | Mitigado por #12022 no 3.3.0-22 |
| CVE-2026-111609 (IDOR em assinaturas) | Não identificado explicitamente no changelog 3.3.0-25 consultado; verificar status no tracker PKP |
| Dependências EOL | Laravel 7, Guzzle 6, Smarty 4.3, TinyMCE 4, Doctrine DBAL 2, Flysystem 1, Slim 3, Vue 2, Chart.js 2 |
| PHP 8.2 após 2026-12-31 | Evitável ao migrar runtime para PHP 8.3 (declarado pelo 3.3.0-25) |

## 5. Estado observado do subprojeto `versions/rjp-ojs`

| Artefato | Estado observado | Impacto |
|---|---|---|
| `Dockerfile` | `ARG OJS_VERSION=3_3_0-15` (linha 24, estágio assets) **e** `ARG OJS_VERSION=3_3_0-23` (linha 63, runtime) | Inconsistência de build; versão efetiva pode não ser a pretendida |
| `docker-compose.yml` | `OJS_VERSION: ${OJS_VERSION:-3_3_0-23}`; imagem `incolume/rjp-ojs:${IMAGE_TAG:-0.10.0a4}` | Default do compose aponta para 3.3.0-23 |
| `dotenv` | `OJS_VERSION=3_3_0-23`, `IMAGE_TAG=0.10.0a4` | Default de ambiente aponta para 3.3.0-23 |
| `README.md` | Declara OJS `3_3_0-23` como default | Diverge do ARG do estágio assets no Dockerfile |
| `pyproject.toml` | `version = "0.10.0a6"` | Defasado em relação ao `IMAGE_TAG` (`0.10.0a4`) usado no compose/dotenv |
| Runtime | `php:8.2-fpm-alpine` (README: 8.2.36), nginx 1.30, PostgreSQL 16 no compose | Precisa ser reavaliado: 3.3.0-25 declara PHP 8.3; manter 8.2 é possível no curto prazo, mas 8.3 é melhor alvo |
| Volumes locais | Existem `volumes/pgdata`, `volumes/db`, `volumes/private`, `volumes/public`, `volumes/config` | Migração deve ser tratada como **upgrade de instância com dados**, não instalação limpa |

## 6. Plano de migração recomendado (3.3.0-24 → 3.3.0-25)

### 6.1 Pré-migração

1. **Backup validado** (obrigatório): dump do PostgreSQL + cópia de `volumes/private`, `volumes/public`, `volumes/config/config.inc.php`. Registrar local e data do backup.
2. **Janela de manutenção**: suspender acesso de escrita e cron/agendamentos durante o upgrade.
3. **Decidir runtime PHP**: manter 8.2.36 (mínima mudança) ou subir para 8.3 (recomendado pelo suporte declarado do 3.3.0-25).

### 6.2 Mudanças de configuração (mínimo para 3.3.0-25)

1. **Unificar `OJS_VERSION=3_3_0-25`** em:
   - `Dockerfile`: remover duplicidade e manter um único `ARG OJS_VERSION=3_3_0-25`.
   - `docker-compose.yml`: `OJS_VERSION: ${OJS_VERSION:-3_3_0-25}`.
   - `dotenv` (e `.env` local): `OJS_VERSION=3_3_0-25`.
2. **Runtime PHP (recomendado):** testar `php:8.3-fpm-alpine` (suportado pelo 3.3.0-25). Se houver restrição operacional, manter `php:8.2-fpm-alpine` temporariamente.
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

1. Confirmar versão instalada = `3.3.0.25`.
2. Validar login/logout, `signOutAsUser` (superfície #13971), upload/download de arquivos (#13967/#13687).
3. Validar preview de páginas customizadas/TinyMCE/export plugins (#13939/#13933/#13958).
4. Validar ORCID, submissão, fluxo editorial, publicação, PDF/galley.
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
| Permanecer em 3.3.0-24 | **Não recomendado**. 3.3.0-25 adiciona PHP 8.3 declarado e correções de segurança/saída. |
| Migrar para 3.3.0-25 em PHP 8.2 | **Aceitável como passo imediato** (baixo risco de mudança). |
| Migrar para 3.3.0-25 em PHP 8.3 | **Preferível** para o subprojeto: remove dependência do PHP 8.2 (EOL 2026-12-31) mantendo linha OJS 3.3. |
| Migrar para OJS 3.5 LTS + PHP 8.3+ | **Alvo estrutural** para suporte de longo prazo do produto (não só do PHP). |

## 8. Evidências e referências

- OJS 3.3.0-25 README: `https://raw.githubusercontent.com/pkp/ojs/3_3_0-25/docs/README.md`
- OJS 3.3.0-25 release notes: `https://raw.githubusercontent.com/pkp/ojs/3_3_0-25/docs/release-notes/README-3.3.0`
- OJS 3.3.0-25 version.xml: `https://raw.githubusercontent.com/pkp/ojs/3_3_0-25/dbscripts/xml/version.xml`
- pkp-lib 3.3.0-25 composer.json: `https://raw.githubusercontent.com/pkp/pkp-lib/3_3_0-25/composer.json`
- PHP supported versions: <https://www.php.net/supported-versions.php>
- PHP EOL branches: <https://www.php.net/eol.php>
- Documento local base: `versions/rjp-ojs/docs/analysis_artifacts/compatibilidade-ojs-3.3.0-24-php.md`

---

**Estado:** documento gerado (rascunho técnico). Nenhum teste executado; nenhuma migração aplicada; nenhum commit realizado. Pendências de governança: criar issue de rastreio antes de commit/alterações adicionais e alinhar versionamento do subprojeto (`pyproject.toml`/`IMAGE_TAG`) conforme regra do projeto.
