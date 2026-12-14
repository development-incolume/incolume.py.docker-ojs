# Levantamento de dependências — OJS 3.3.0.15

| Campo | Valor |
|-------|-------|
| **Projeto de origem** | ``ojs/` (raiz do workspace)-official` |
| **Produto** | Open Journal Systems (OJS) — upstream `pkp/ojs` |
| **Versão localizada** | **`3.3.0.15`** (tag `3_3_0-15`, release `3.3.0`, data `2023-06-27`) |
| **Status** | Rascunho t?cnico |
| **Commit da tag** | `23b233967f44367d001516b1d4827df435195b9f` |
| **Como foi localizada** | O clone local aponta para o fork `incolumepy-prospections/ojs` (sem tags). A tag foi obtida do upstream via `git fetch --depth 1 --no-tags https://github.com/pkp/ojs.git refs/tags/3_3_0-15` e lida em `FETCH_HEAD`, **sem checkout** (o working tree permaneceu em `main`/3.6.0.0). |
| **Data do levantamento** | 2026-12-02 |
| **Método** | `git show FETCH_HEAD:<arquivo>`, `git ls-tree`, locks/manifestos da tag e manifestos dos submódulos nos commits fixados |
| **Versão** | 0.1.1 |
| **Autor** | Ricardo **Brito** do Nascimento (britodfbr) <brito@incolume.com.br> |
| **Coautor** | Nefário OpenCode <dev@incolume.com.br> |

> Os submódulos não estão inicializados no checkout local. As dependências de submódulos foram lidas diretamente dos repositórios upstream nos commits fixados pela tag.

---

## 1. Requisitos de plataforma (runtime)

### PHP

- **PHP 7.3 ou superior** — o `composer.json` do `pkp-lib` fixa `config.platform.php = 7.3.0`.
- **Composer 2.x**.
- A tag **não declara** `php` nem `ext-*` na seção `require` do `pkp-lib` (apenas o `platform`); os requisitos de extensões são os da linha OJS 3.3.

**Extensões usuais da linha 3.3** (documentação PKP; não declaradas no `composer.json` desta tag):

`bcmath`, `ctype`, `curl`, `dom`, `fileinfo`, `filter`, `ftp`, `gd`, `hash`, `iconv`, `intl`, `json`, `libxml`, `mbstring`, `openssl`, `pcre`, `phar`, `session`, `simplexml`, `spl`, `tokenizer`, `xml`, `xmlreader`, `xmlwriter`, `zip`, `zlib`.

### Banco de dados

- **MySQL 5.6+**, **MariaDB 10.1+** ou **PostgreSQL 9.5+** (linha 3.3).
- O CI (`.travis.yml`) valida **PostgreSQL 9.5** e **MySQL**.

### Sistema operacional

- Linux, BSD, Solaris, macOS ou Windows.

### Node.js (build de front-end)

- **Sem versão fixada** (`package.json` não possui `engines`).
- Toolchain baseada em **`@vue/cli-service` 4.5.19** (Vue 2 / Webpack).
- O CI usa o Node padrão da imagem `ubuntu focal` do Travis e Python 3.3 (declarado como “Required by Javascript linter/builder”).

---

## 2. Dependências PHP (Composer)

### 2.1 Núcleo — `lib/pkp` (submódulo `pkp/pkp-lib` @ `5cad3a1534781d682b242b528158b957702948f1`)

**`require` (26 pacotes):**

| Pacote | Restrição |
|--------|-----------|
| `ralouphie/getallheaders` | `*` |
| `components/jqueryui` | `1.*` |
| `components/jquery` | `^3.5` |
| `wikimedia/less.php` | `3.*` |
| `phpmailer/phpmailer` | `6.*` |
| `smarty/smarty` | `^4.3` |
| `ezyang/htmlpurifier` | `4.*` |
| `moxiecode/plupload` | `2.*` |
| `tinymce/tinymce` | `4.*` |
| `michelf/php-markdown` | `1.*` |
| `slim/slim` | `3.*` |
| `pimple/pimple` | `3.*` |
| `laravel/framework` | `^7.0` |
| `firebase/php-jwt` | `5.*` |
| `danielstjules/stringy` | `^3.1` |
| `adodb/adodb-php` | `dev-v5.20.18-mods-magicport` |
| `gettext/gettext` | `^4.6` |
| `sokil/php-isocodes` | `^3.0` |
| `doctrine/dbal` | `^2.10` |
| `guzzlehttp/guzzle` | `^6.5` |
| `league/flysystem` | `^1.0` |
| `league/flysystem-sftp` | `^1.0` |
| `staudenmeir/laravel-upsert` | `^1.3` |
| `cweagans/composer-patches` | `^1.7` |
| `composer/semver` | `*` |
| `php81_bc/strftime` | `^0.5.0` |

**`require-dev` (2):** `phpunit/phpunit ~9`, `psy/psysh @stable`.

**Configuração:** `vendor-dir = lib/vendor`, `component-dir = lib/components`, `platform.php = 7.3.0`, `allow-plugins.cweagans/composer-patches = true`.

### 2.2 Plugin `plugins/paymethod/paypal`

**`require`:**

| Pacote | Restrição | Resolvido no lock |
|--------|-----------|-------------------|
| `symfony/event-dispatcher` | `~2.7` | `v2.8.52` |
| `omnipay/paypal` | `~3.0` | `v3.0.2` |
| `php-http/guzzle6-adapter` | `*` | `v2.0.1` |

**`config.platform.php`:** `7.3.0`.

**Pacotes resolvidos no `composer.lock` (22):**

`clue/stream-filter v1.4.1`, `guzzlehttp/guzzle 6.5.4`, `guzzlehttp/promises v1.3.1`, `guzzlehttp/psr7 1.6.1`, `moneyphp/money v3.3.1`, `omnipay/common v3.0.4`, `omnipay/paypal v3.0.2`, `php-http/discovery 1.7.4`, `php-http/guzzle6-adapter v2.0.1`, `php-http/httplug 2.1.0`, `php-http/message 1.8.0`, `php-http/message-factory v1.0.2`, `php-http/promise v1.0.0`, `psr/http-client 1.0.0`, `psr/http-message 1.0.1`, `ralouphie/getallheaders 3.0.3`, `symfony/event-dispatcher v2.8.52`, `symfony/http-foundation v4.4.9`, `symfony/mime v4.4.9`, `symfony/polyfill-intl-idn v1.17.0`, `symfony/polyfill-mbstring v1.17.0`, `symfony/polyfill-php72 v1.17.0`.

### 2.3 Plugin `plugins/generic/citationStyleLanguage` (submódulo @ `648ae36eb7078ad3b8c38de012f1ab0aa48d2641`)

| Pacote | Restrição |
|--------|-----------|
| `citation-style-language/locales` | `@dev` |
| `seboettg/citeproc-php` | `^2.5` |
| `seboettg/collection` | `^3.1` |
| `myclabs/php-enum` | `^1.8` |

---

## 3. Dependências JavaScript/Node

### 3.1 Raiz (`package.json` / `package-lock.json`)

- **Lockfile:** `lockfileVersion 2`, **1.524 entradas** de pacotes (diretas + transitivas).
- **Sem `workspaces`** e **sem `engines`**.
- **Build:** `vue-cli-service build --no-clean`.
- **Browserslist:** `> 1%`, `last 2 versions`, `ie >= 10`.

**`dependencies` (15 diretas):**

| Pacote | Restrição | Resolvido |
|--------|-----------|-----------|
| `@tinymce/tinymce-vue` | `^1.1.0` | 1.1.2 |
| `chart.js` | `^2.9.4` | 2.9.4 |
| `clone-deep` | `^4.0.1` | 4.0.1 |
| `debounce` | `^1.2.0` | 1.2.0 |
| `moment` | `^2.27.0` | 2.29.1 |
| `tinymce` | `^4.9.11` | 4.9.11 |
| `v-tooltip` | `^2.0.3` | 2.0.3 |
| `vue` | `^2.6.12` | 2.6.12 |
| `vue-autosuggest` | `^2.2.0` | 2.2.0 |
| `vue-chartjs` | `^3.5.1` | 3.5.1 |
| `vue-color` | `^2.7.1` | 2.7.1 |
| `vue-js-modal` | `^1.3.35` | 1.3.35 |
| `vue-scrollto` | `^2.20.0` | 2.20.0 |
| `vue2-dropzone` | `^3.6.0` | 3.6.0 |
| `vuedraggable` | `^2.24.3` | 2.24.3 |

**`devDependencies` (18 diretas):**

| Pacote | Restrição | Resolvido |
|--------|-----------|-----------|
| `@foreachbe/cypress-tinymce` | `^1.0.0` | 1.0.0 |
| `@vue/cli-plugin-babel` | `^4.5.15` | 4.5.19 |
| `@vue/cli-plugin-eslint` | `^4.5.15` | 4.5.19 |
| `@vue/cli-service` | `^4.5.15` | 4.5.19 |
| `@vue/eslint-config-prettier` | `^4.0.1` | 4.0.1 |
| `babel-eslint` | `^10.1.0` | 10.1.0 |
| `cypress` | `^5.6` | 5.6.0 |
| `cypress-failed-log` | `^2.7.0` | 2.7.0 |
| `cypress-file-upload` | `^3.5.1` | 3.5.3 |
| `cypress-wait-until` | `^1.7.1` | 1.7.1 |
| `element-resize-event` | `^3.0.3` | 3.0.3 |
| `eslint` | `^5.16.0` | 5.16.0 |
| `eslint-plugin-vue` | `^5.2.3` | 5.2.3 |
| `google-closure-compiler-java` | `^20200719.0.0` | 20200719.0.0 |
| `less` | `^3.12.2` | 3.12.2 |
| `less-loader` | `^4.1.0` | 4.1.0 |
| `lint-staged` | `^8.2.1` | 8.2.1 |
| `vue-template-compiler` | `^2.6.12` | 2.6.12 |

### 3.2 Submódulo `lib/ui-library` (`pkp/ui-library` @ `e6607bc9d9cc64503e77a3410a476908e223ce19`)

**`dependencies` (22):** `@tinymce/tinymce-vue ^1.1.2`, `chart.js ^2.9.4`, `clone-deep ^4.0.1`, `core-js ^3.8.0`, `debounce ^1.2.0`, `dedent ^0.7.0`, `highlight.js ^10.4.1`, `html-entities ^1.3.1`, `marked ^0.7.0`, `moment ^2.27.0`, `raw-loader ^1.0.0`, `tinymce ^4.9.11`, `v-tooltip ^2.0.3`, `vue ^2.6.12`, `vue-autosuggest ^2.2.0`, `vue-chartjs ^3.5.1`, `vue-color ^2.7.1`, `vue-js-modal ^1.3.35`, `vue-router ^3.4.9`, `vue-scrollto ^2.20.0`, `vue2-dropzone ^3.6.0`, `vuedraggable ^2.24.3`.

**`devDependencies` (12):** `@vue/cli-plugin-babel ^4.5.15`, `@vue/cli-plugin-eslint ^4.5.15`, `@vue/cli-service ^4.5.15`, `@vue/eslint-config-prettier ^4.0.1`, `babel-eslint ^10.1.0`, `element-resize-event ^3.0.3`, `eslint ^5.16.0`, `eslint-plugin-vue ^5.2.3`, `less ^3.12.2`, `less-loader ^4.1.0`, `lint-staged ^8.2.1`, `vue-template-compiler ^2.6.12`.

### 3.3 Tema

- A tag 3.3.0-15 contém apenas `plugins/themes/default` (**não há `eidos`** nesta versão).

---

## 4. Tooling, scripts e CI

### Scripts npm (raiz)

| Script | Comando |
|--------|---------|
| `dev` | `vue-cli-service build --no-clean --watch` |
| `build` | `vue-cli-service build --no-clean` |
| `lint` | `vue-cli-service lint js/load.js lib/pkp/js/load.js lib/pkp/js/classes/VueRegistry.js` |

### Configuração de qualidade

- **ESLint 5** + `eslint-plugin-vue 5` + `@vue/eslint-config-prettier` (parser `babel-eslint`).
- **PostCSS** com `autoprefixer`.
- **Cypress 5** para E2E (com plugins `cypress-file-upload`, `cypress-wait-until`, `cypress-failed-log`, `@foreachbe/cypress-tinymce`).
- **lint-staged 8**.

### CI (`.travis.yml`)

- Distribuições: `focal` e `bionic`.
- Matriz PHP: **7.3, 7.4, 8.0, 8.1, 8.2**; validação em **8.0**.
- Bancos: **PostgreSQL 9.5** e **MySQL**.
- `LEGACY_SSL=1` em vários jobs; `LIBONIG_INSTALL=1` para PHP 8.2.
- Chrome beta; pacotes `libvulkan1`, `libu2f-udev`.
- Submódulos: `submodules: false` + script `tools/startSubmodulesTRAVIS.sh`.
- Python 3.3 (para o linter/builder JS).

---

## 5. Submódulos Git (`.gitmodules` da tag — 17)

> Todos os diretórios estão vazios no checkout local. Para operar a 3.3.0-15 é necessário inicializá-los.

| Caminho | Repositório | Commit fixado | Manifesto |
|---------|-------------|---------------|-----------|
| `lib/pkp` | `pkp/pkp-lib` | `5cad3a1534` | `composer.json` |
| `plugins/generic/usageStats` | `pkp/usageStats` | `9379fee1be` | — |
| `plugins/generic/customBlockManager` | `pkp/customBlockManager` | `8d6870bae0` | — |
| `plugins/generic/staticPages` | `pkp/staticPages` | `e8117dc70b` | — |
| `plugins/generic/tinymce` | `pkp/tinymce` | `c65fdc0ed5` | — |
| `plugins/generic/pdfJsViewer` | `pkp/pdfJsViewer` | `d27aa1c37f` | — |
| `docs/manual` | `pkp/ojs-user-guide` | `d8f681d308` | — |
| `plugins/generic/lensGalley` | `asmecher/lensGalley` | `ec8920cb8f` | — |
| `plugins/generic/googleAnalytics` | `pkp/googleAnalytics` | `a21d94f1bf` | — |
| `plugins/generic/orcidProfile` | `pkp/orcidProfile` | `1832071674` | — |
| `plugins/blocks/makeSubmission` | `pkp/makeSubmission` | `e700e9a6c9` | — |
| `plugins/reports/reviewReport` | `pkp/reviewReport` | `94dbd1acd1` | — |
| `lib/ui-library` | `pkp/ui-library` | `e6607bc9d9` | `package.json` |
| `plugins/generic/citationStyleLanguage` | `pkp/citationStyleLanguage` | `648ae36eb7` | `composer.json` |
| `plugins/reports/counter/classes/COUNTER` | `ulsdevteam/COUNTER` | `b906f11dc6` | — |
| `plugins/blocks/browse` | `pkp/browse` | `4849b2bd55` | — |
| `plugins/generic/googleScholar` | `pkp/googleScholar` | `648b0a67c9` | — |

> `plugins/paymethod/paypal` **não é submódulo** nesta versão: está no próprio repositório e possui `composer.json` + `composer.lock`.

---

## 6. Resumo quantitativo

| Categoria | Quantidade |
|-----------|-----------|
| Pacotes Composer (núcleo `lib/pkp`, diretos) | 26 `require` + 2 `require-dev` |
| Pacotes Composer (plugin PayPal, lock) | 22 |
| Pacotes Composer (citationStyleLanguage) | 4 `require` |
| Dependências JS diretas (raiz) | 15 `dependencies` + 18 `devDependencies` |
| Pacotes JS no lock (raiz) | 1.524 |
| Dependências JS diretas (`lib/ui-library`) | 22 + 12 dev |
| Submódulos Git | 17 |
| Submódulos com manifesto próprio | 3 (`lib/pkp`, `lib/ui-library`, `citationStyleLanguage`) |
| Temas incluídos | 1 (`default`) |

---

## 7. Diferenças relevantes em relação à 3.6.0.0

| Item | 3.3.0.15 | 3.6.0.0 |
|------|----------|---------|
| PHP | 7.3+ (platform 7.3.0) | 8.2+ |
| Laravel | `^7.0` | `^12.0` |
| Guzzle | `^6.5` | `^7.0` |
| Vue | 2.6 | 3.5 |
| Build | Vue CLI 4.5 (Webpack) | Vite 8 |
| Temas | `default` | `default` + `eidos` (workspace) |
| CI | Travis (PHP 7.3–8.2) | GitHub Actions (PHP 8.2/8.3) |
| Submódulos | 17 | 18 |
| Node | sem `engines` | `^20.19.0 || >=22.12.0` |

---

## 8. Como reproduzir / preparar a 3.3.0-15

```bash
# 1) Obter a tag (o clone local não a possui)
git fetch --depth 1 --no-tags https://github.com/pkp/ojs.git refs/tags/3_3_0-15

# 2) Criar uma área de trabalho isolada na tag (sem tocar no main)
git worktree add ../ojs-3.3.0-15 FETCH_HEAD
cd ../ojs-3.3.0-15

# 3) Submódulos
git submodule update --init --recursive

# 4) Dependências PHP
composer --working-dir=lib/pkp install
composer --working-dir=plugins/paymethod/paypal install
composer --working-dir=plugins/generic/citationStyleLanguage install

# 5) Dependências JS e build
npm install
npm run build

# 6) (opcional) configuração e servidor de desenvolvimento
cp config.TEMPLATE.inc.php config.inc.php
php -S localhost:8000
```

### Lacunas identificadas

- A tag não está no clone local (fork sem tags); foi lida via `FETCH_HEAD` do upstream, **sem checkout**.
- Submódulos vazios e `node_modules`/`lib/pkp/lib/vendor` ausentes.
- Apenas o plugin PayPal possui `composer.lock` na árvore; `lib/pkp` e `citationStyleLanguage` têm apenas `composer.json` (versões exatas só após `composer install`).

---

## 9. Fontes consultadas (na tag `3_3_0-15`)

- `dbscripts/xml/version.xml`
- `package.json`, `package-lock.json`
- `README.md`
- `.gitmodules`, `.travis.yml`
- `plugins/paymethod/paypal/composer.json`, `plugins/paymethod/paypal/composer.lock`
- `git ls-tree` para os commits dos submódulos
- Manifestos upstream: `pkp/pkp-lib`, `pkp/ui-library`, `pkp/citationStyleLanguage` nos commits fixados
