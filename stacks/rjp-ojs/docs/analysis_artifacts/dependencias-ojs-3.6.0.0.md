# Levantamento de dependências — OJS 3.6.0.0 (`ojs-official`)

| Campo | Valor |
|-------|-------|
| **Projeto analisado** | ``ojs/` (raiz do workspace)-official` |
| **Produto** | Open Journal Systems (OJS) — repositório oficial `pkp/ojs` |
| **Versão** | `3.6.0.0` (tag `3_6_0-0`, release `3.6.0`).1 |
| **Status** | Rascunho t?cnico |
| **Branch / commit** | `main` / `1ecda99591ab1ec80e585e1ff776796c56f4f815` (2026-12-01) |
| **Data do levantamento** | 2026-12-02 |
| **Método** | Manifestos (`package.json`, `package-lock.json`, `composer.json`, `composer.lock`, `.gitmodules`, README, workflows) e manifestos dos submódulos nos commits fixados |
| **Observação** | Os submódulos não estão inicializados (diretórios vazios), e `node_modules`/`vendor` não estão presentes. As versões abaixo vêm dos manifestos/locks e do conteúdo upstream nos commits fixados. |
| **Autor** | Ricardo **Brito** do Nascimento (britodfbr) <brito@incolume.com.br> |
| **Coautor** | Nefário OpenCode <dev@incolume.com.br> |

---

## 1. Requisitos de plataforma (runtime)

### PHP

- **PHP 8.2 ou superior** (`composer.json` do `pkp-lib`: `php: ^8.2`).
- **Composer 2.x** (`composer-plugin-api 2.6.0`, `composer-runtime-api 2.2.2`).

**Extensões PHP exigidas** (README, `check-platform-reqs`):

| Extensão | Observação |
|----------|-----------|
| `ext-bcmath` | obrigatória |
| `ext-ctype` | atendida por `symfony/polyfill-ctype` |
| `ext-curl` | obrigatória |
| `ext-dom` | obrigatória |
| `ext-fileinfo` | obrigatória |
| `ext-filter` | obrigatória |
| `ext-ftp` | obrigatória |
| `ext-gd` | obrigatória |
| `ext-hash` | obrigatória |
| `ext-intl` | obrigatória |
| `ext-json` | obrigatória |
| `ext-libxml` | obrigatória |
| `ext-mbstring` | atendida por `symfony/polyfill-mbstring` |
| `ext-openssl` | obrigatória |
| `ext-pcre` | obrigatória |
| `ext-phar` | obrigatória |
| `ext-session` | obrigatória |
| `ext-simplexml` | obrigatória |
| `ext-spl` | obrigatória |
| `ext-tokenizer` | obrigatória |
| `ext-xml` | obrigatória |
| `ext-xmlwriter` | obrigatória |
| `ext-zip` | obrigatória |
| `ext-zlib` | obrigatória |
| `lib-pcre` | ≥ 10.x |

> O `composer.json` do `lib/pkp` declara explicitamente: `ext-bcmath`, `ext-gd`, `ext-intl`, `ext-mbstring`, `ext-xml`, `ext-zip`.

### Banco de dados

- **MySQL 5.7.22+**, **MariaDB 10.3+** ou **PostgreSQL 9.5+**.

### Sistema operacional

- Linux, BSD, Solaris, macOS ou Windows.

### Node.js (build de front-end)

- `engines`: **`^20.19.0 || >=22.12.0`**.
- CI oficial usa **Node 20**.

---

## 2. Dependências PHP (Composer)

### 2.1 Núcleo — `lib/pkp` (submódulo `pkp/pkp-lib` @ `371581be02`)

**`require`:**

| Pacote | Restrição |
|--------|-----------|
| `php` | `^8.2` |
| `ext-bcmath` | `*` |
| `ext-gd` | `*` |
| `ext-intl` | `*` |
| `ext-mbstring` | `*` |
| `ext-xml` | `*` |
| `ext-zip` | `*` |
| `altcha-org/altcha` | `^1.3` |
| `composer/semver` | `^3.4` |
| `cweagans/composer-patches` | `^1.7` |
| `dflydev/base32-crockford` | `^1.0` |
| `elcobvg/laravel-opcache` | `^0.5.0` |
| `ezyang/htmlpurifier` | `^4.17` |
| `firebase/php-jwt` | `6.*` |
| `geoip2/geoip2` | `~3.0` |
| `gettext/gettext` | `5.*` |
| `gettext/translator` | `1.2.*` |
| `guzzlehttp/guzzle` | `^7.0` |
| `kevinlebrun/colors.php` | `^1.0` |
| `kirkbushell/eloquence` | `^12.0` |
| `laravel/framework` | `^12.0` |
| `league/flysystem` | `^3.0` |
| `league/flysystem-ftp` | `^3.0` |
| `league/flysystem-sftp-v3` | `^3.0` |
| `michelf/php-markdown` | `2.*` |
| `moxiecode/plupload` | `2.*` |
| `mpdf/mpdf` | `^8.2` |
| `opensearch-project/opensearch-php` | `^2.4` |
| `phpmailer/phpmailer` | `6.*` |
| `ralouphie/getallheaders` | `*` |
| `sentry/sentry` | `^4.16` |
| `smarty/smarty` | `4.*` |
| `sokil/php-isocodes` | `^4.1` |
| `sokil/php-isocodes-db-i18n` | `^4.0` |
| `symfony/html-sanitizer` | `^7.4` |
| `symfony/mailer` | `^7.0` |
| `tinymce/tinymce` | `^7.6` |
| `wikimedia/less.php` | `3.*` |
| `zing/laravel-scout-opensearch` | `^3.4` |

**`require-dev`:**

| Pacote | Restrição |
|--------|-----------|
| `captainhook/captainhook` | `^5.10` |
| `captainhook/plugin-composer` | `^5.3` |
| `friendsofphp/php-cs-fixer` | `^3.8` |
| `mockery/mockery` | `^1.6` |
| `phpstan/extension-installer` | `^1.4` |
| `phpunit/phpunit` | `~11` |
| `psy/psysh` | `@stable` |
| `shipmonk/dead-code-detector` | `^1.1` |

**Configuração relevante:** `vendor-dir = lib/vendor`, `platform.php = 8.2.0`, `platform-check = true`.

### 2.2 Plugin `plugins/paymethod/paypal`

**`require`:**

| Pacote | Restrição | Resolvido no lock |
|--------|-----------|-------------------|
| `symfony/event-dispatcher` | `^7.0` | `v7.2.0` |
| `omnipay/paypal` | `^3.0` | `v3.0.2` |
| `guzzlehttp/guzzle` | `^7.0` | `7.15.2` |
| `php-http/guzzle7-adapter` | `^1.0` | `1.1.0` |

**Pacotes resolvidos no `composer.lock` (24):**

`clue/stream-filter v1.7.0`, `guzzlehttp/guzzle 7.15.2`, `guzzlehttp/promises 2.5.1`, `guzzlehttp/psr7 2.13.0`, `moneyphp/money v4.6.0`, `omnipay/common v3.4.0`, `omnipay/paypal v3.0.2`, `php-http/discovery 1.20.0`, `php-http/guzzle7-adapter 1.1.0`, `php-http/httplug 2.4.1`, `php-http/message 1.16.2`, `php-http/message-factory 1.1.0`, `php-http/promise 1.3.1`, `psr/event-dispatcher 1.0.0`, `psr/http-client 1.0.3`, `psr/http-factory 1.1.0`, `psr/http-message 2.0`, `ralouphie/getallheaders 3.0.3`, `symfony/deprecation-contracts v3.6.0`, `symfony/event-dispatcher v7.2.0`, `symfony/event-dispatcher-contracts v3.5.1`, `symfony/http-foundation v7.4.13`, `symfony/polyfill-mbstring v1.33.0`, `symfony/polyfill-php80 v1.37.0`.

### 2.3 Plugin `plugins/generic/citationStyleLanguage` (submódulo @ `f849f00fec`)

| Pacote | Restrição |
|--------|-----------|
| `citation-style-language/locales` | (declarado) |
| `seboettg/citeproc-php` | (declarado) |
| `seboettg/collection` | (declarado) |

> Os demais submódulos de plugins não declaram `composer.json` próprio (ver seção 5).

---

## 3. Dependências JavaScript/Node

### 3.1 Raiz (`package.json`, `package-lock.json`)

- **Workspaces:** `plugins/themes/eidos`.
- **Lock:** 696 entradas de pacotes (diretas + transitivas).
- **Override:** `vite ^8.3.5`.
- **`postinstall`:** copia `swiper` e `altcha` para `plugins/themes/default/js/lib/swiper` e `lib/pkp/js/lib/altcha`.

**`dependencies` (diretas):**

| Pacote | Restrição | Resolvido |
|--------|-----------|-----------|
| `@atlaskit/pragmatic-drag-and-drop` | `^1.7.7` | 1.7.7 |
| `@atlaskit/pragmatic-drag-and-drop-hitbox` | `^1.1.0` | 1.1.0 |
| `@fastify/deepmerge` | `^3.2.0` | 3.2.0 |
| `@headlessui/vue` | `^1.7.23` | 1.7.23 |
| `@highlightjs/vue-plugin` | `^2.1.2` | 2.1.2 |
| `@lk77/vue3-color` | `^3.0.6` | 3.0.6 |
| `@sciflow/editor-core` | `^0.1.1` | 0.1.1 |
| `@sciflow/editor-start` | `^0.1.1` | 0.1.1 |
| `@sciflow/pandoc-ast` | `^0.1.1` | 0.1.1 |
| `@tinymce/tinymce-vue` | `^6.1.0` | 6.3.0 |
| `@vue-a11y/announcer` | `^3.1.5` | 3.1.5 |
| `@vueuse/core` | `^10.11.1` | 10.11.1 |
| `altcha` | `^2.3.0` | 2.3.0 |
| `chart.js` | `^4.4.8` | 4.5.0 |
| `clone-deep` | `^4.0.1` | 4.0.1 |
| `copyfiles` | `^2.4.1` | 2.4.1 |
| `debounce` | `^1.2.1` | 1.2.1 |
| `dompurify` | `^3.4.16` | 3.4.17 |
| `dropzone-vue3` | `^1.0.2` | 1.0.2 |
| `element-resize-event` | `^3.0.6` | 3.0.6 |
| `floating-vue` | `^2.0.0` | 2.0.0 |
| `highlight.js` | `^11.11.1` | 11.11.1 |
| `jquery` | `^3.7.1` | 3.7.1 |
| `jquery-ui` | `^1.14.1` | 1.14.1 |
| `jquery-validation` | `~1.21.0` | 1.21.0 |
| `luxon` | `^3.6.1` | 3.7.2 |
| `mathjax` | `^4` | 4.1.1 |
| `ofetch` | `^1.4.1` | 1.4.1 |
| `pandoc-wasm` | `^1.1.0` | 1.1.0 |
| `pinia` | `^2.3.1` | 2.3.1 |
| `primevue` | `^4.3.3` | 4.4.0 |
| `prosemirror-model` | `1.25.8` | 1.25.8 |
| `reka-ui` | `^2.8.0` | 2.8.0 |
| `swiper` | `^12.1.2` | 12.2.0 |
| `tiny-emitter` | `^2.1.0` | 2.1.0 |
| `tinymce` | `^7.9.3` | 7.9.3 |
| `uuid` | `^9.0.1` | 9.0.1 |
| `vivliostyle-pdf` | `^0.3.3` | 0.3.4 |
| `vue` | `^3.5.13` | 3.5.22 |
| `vue-chartjs` | `^5.3.2` | 5.3.2 |
| `vue-draggable-plus` | `^0.6.0` | 0.6.0 |

**`devDependencies` (diretas):**

| Pacote | Restrição | Resolvido |
|--------|-----------|-----------|
| `@rushstack/eslint-patch` | `^1.11.0` | 1.12.0 |
| `@vitejs/plugin-vue` | `^6.0.4` | 6.0.4 |
| `@vue/eslint-config-prettier` | `^8.0.0` | 8.0.0 |
| `autoprefixer` | `^10.4.21` | 10.4.21 |
| `cypress` | `^14.5.3` | 14.5.4 |
| `cypress-failed-log` | `2.10` | 2.10.0 |
| `cypress-file-upload` | `^5.0.8` | 5.0.8 |
| `cypress-iframe` | `^1.0.1` | 1.0.1 |
| `cypress-wait-until` | `^2.0.1` | 2.0.1 |
| `eslint` | `^8.57.1` | 8.57.1 |
| `eslint-plugin-vue` | `^9.33.0` | 9.33.0 |
| `google-closure-compiler-java` | `^20200719.0.0` | 20200719.0.0 |
| `husky` | `^8.0.3` | 8.0.3 |
| `less` | `^4.3.0` | 4.4.1 |
| `lint-staged` | `^16.1.4` | 16.2.3 |
| `postcss` | `^8.5.3` | 8.5.31 |
| `prettier` | `^3.5.3` | 3.6.2 |
| `prettier-plugin-tailwindcss` | `^0.6.11` | 0.6.14 |
| `tailwindcss` | `^3.4.17` | 3.4.18 |
| `vite` | `^8.3.5` | 8.3.5 |
| `vite-plugin-static-copy` | `^3.1.1` | 3.1.3 |

### 3.2 Tema `plugins/themes/eidos` (workspace)

- **Lock:** 90 entradas.

| Pacote | Restrição | Resolvido | Tipo |
|--------|-----------|-----------|------|
| `swiper` | `^12.2.0` | 12.2.0 | dependency |
| `@tailwindcss/postcss` | `^4.2.4` | 4.2.4 | dev |
| `baseline-browser-mapping` | `^2.10.27` | 2.10.27 | dev |
| `debounce` | `^3.0.0` | 3.0.0 | dev |
| `postcss` | `^8.4.47` | 8.5.13 | dev |
| `postcss-custom-media` | `^11.0.1` | 11.0.6 | dev |
| `postcss-nesting` | `^13.0.0` | 13.0.2 | dev |
| `tailwindcss` | `^4.2.4` | 4.2.4 | dev |
| `vite` | `^8.0.10` | 8.0.10 | dev |
| `vite-pkp-theme` | `^0.2.0` | 0.2.0 | dev |

### 3.3 Submódulo `lib/ui-library` (`pkp/ui-library` @ `b2cc4e3cac`)

Biblioteca de UI com manifesto próprio (não é workspace da raiz). Principais grupos:

- **Runtime:** `@atlaskit/pragmatic-drag-and-drop`, `@atlaskit/pragmatic-drag-and-drop-hitbox`, `@fastify/deepmerge`, `@headlessui/vue`, `@highlightjs/vue-plugin`, `@lk77/vue3-color`, `@sciflow/editor-core`, `@sciflow/editor-start`, `@sciflow/pandoc-ast`, `@tinymce/tinymce-vue`, `@vue-a11y/announcer`, `@vueuse/core`, `chart.js`, `clone-deep`, `debounce`, `dompurify`, `dropzone-vue3`, `element-resize-event`, `floating-vue`, `highlight.js`, `html-entities`, `luxon`, `marked`, `mathjax`, `ofetch`, `pandoc-wasm`, `pinia`, `primevue`, `prosemirror-model`, `reka-ui`, `tiny-emitter`, `tinymce`, `uuid`, `vivliostyle-pdf`, `vue`, `vue-chartjs`, `vue-draggable-plus`, `vue-router`.
- **Desenvolvimento:** Storybook (`@storybook/*`, `storybook`), Chromatic, ESLint/Prettier, `vite`, `vitest`, `msw`, `tailwindcss 3.4`, `postcss`, `cross-env`, `http-proxy-middleware`, `rollup-plugin-copy`, `husky`, `lint-staged`.

### 3.4 Plugin `plugins/generic/crossref` (submódulo @ `2eacd683e0`)

- `devDependencies`: `@vitejs/plugin-vue`, `vite`.

---

## 4. Tooling, scripts e CI

### Scripts npm (raiz)

| Script | Comando |
|--------|---------|
| `dev` | `vite build --watch --mode development` |
| `dev:frontend` | `vite build --watch --mode development --config vite.config.frontend.js` |
| `build` | `build:backend` + `build:frontend` + `build -w eidos` |
| `build:backend` | `vite build` |
| `build:frontend` | `vite build --config vite.config.frontend.js` |
| `lint` | `eslint --fix ...` |
| `format` | `prettier --write ...` |
| `php-fix` | `php lib/pkp/lib/vendor/bin/php-cs-fixer ...` |
| `prepare` | `husky install` |
| `postinstall` | copia `swiper`/`altcha` |

### Ferramentas de qualidade

- **ESLint 8**, **Prettier 3**, **Husky 8**, **lint-staged 16**, **php-cs-fixer** (Composer dev), **PHPUnit 11**, **Mockery**, **PHPStan** (extension-installer), **Cypress 14** (E2E).

### CI (`.github/workflows/main.yml`)

- `runs-on: ubuntu-24.04`.
- Matriz: **PHP 8.2** (validate; pgsql/mariadb/mysql; upgrade a partir de `stable-3_3_0`, `stable-3_4_0`, `stable-3_5_0`) e **PHP 8.3** (mysql/pgsql).
- `node_version: 20`.
- Ação: `pkp/pkp-github-actions@v1`.

---

## 5. Submódulos Git (`.gitmodules`)

> Todos os diretórios estão **vazios** no checkout atual. É necessário `git submodule update --init --recursive`.

| Caminho | Repositório | Commit fixado | Manifesto |
|---------|-------------|---------------|-----------|
| `lib/pkp` | `pkp/pkp-lib` | `371581be02` | `composer.json` |
| `lib/ui-library` | `pkp/ui-library` | `b2cc4e3cac` | `package.json` |
| `plugins/generic/customBlockManager` | `pkp/customBlockManager` | `1f8d452d8c` | — |
| `plugins/generic/staticPages` | `pkp/staticPages` | `45d02c085e` | — |
| `plugins/generic/tinymce` | `pkp/tinymce` | `16368cd2ed` | — |
| `plugins/generic/pdfJsViewer` | `pkp/pdfJsViewer` | `b7e5188047` | — |
| `plugins/generic/lensGalley` | `asmecher/lensGalley` | `6a6e32bc56` | — |
| `plugins/generic/googleAnalytics` | `pkp/googleAnalytics` | `48b24c26f2` | — |
| `plugins/blocks/makeSubmission` | `pkp/makeSubmission` | `f75b658940` | — |
| `plugins/reports/reviewReport` | `pkp/reviewReport` | `4ddc24d428` | — |
| `plugins/generic/citationStyleLanguage` | `pkp/citationStyleLanguage` | `f849f00fec` | `composer.json` |
| `plugins/reports/counter/classes/COUNTER` | `pkp/COUNTER` | `13f0cc070e` | — |
| `plugins/blocks/browse` | `pkp/browse` | `89a6d31a9c` | — |
| `plugins/generic/googleScholar` | `pkp/googleScholar` | `b645175e70` | — |
| `plugins/generic/crossref` | `pkp/crossref-ojs` | `2eacd683e0` | `package.json` |
| `plugins/generic/webFeed` | `pkp/webFeed` | `7436935862` | — |
| `plugins/generic/jatsTemplate` | `pkp/jatsTemplate` | `d0c5e6169b` | — |
| `plugins/oaiMetadataFormats/oaiJats` | `pkp/oaiJats` | `627c48842a` | — |
| `plugins/generic/pflPlugin` | `pkp/pflPlugin` | `622c85dcb1` | — |

---

## 6. Resumo quantitativo

| Categoria | Quantidade |
|-----------|-----------|
| Extensões PHP exigidas | 24 (README) / 6 explícitas no `composer.json` |
| Pacotes Composer (núcleo `lib/pkp`, diretos) | 39 `require` (7 de plataforma + 32 pacotes) + 8 `require-dev` |
| Pacotes Composer (plugin PayPal, lock) | 24 |
| Dependências JS diretas (raiz) | 41 `dependencies` + 21 `devDependencies` |
| Pacotes JS no lock (raiz) | 696 |
| Dependências JS diretas (tema `eidos`) | 1 + 9 dev |
| Pacotes JS no lock (`eidos`) | 90 |
| Submódulos Git | 18 |
| Submódulos com manifesto próprio | 4 (`lib/pkp`, `lib/ui-library`, `citationStyleLanguage`, `crossref`) |

---

## 7. Como reproduzir / preparar o ambiente

```bash
# 1) Submódulos (obrigatório; estão vazios no checkout atual)
git submodule update --init --recursive

# 2) Dependências PHP do núcleo
composer -d lib/pkp install

# 3) Dependências PHP de plugins que têm composer.json
composer -d plugins/paymethod/paypal install
composer -d plugins/generic/citationStyleLanguage install

# 4) Dependências JS (raiz + workspace eidos)
npm ci

# 5) Build do front-end
npm run build

# 6) (opcional) qualidade
npm run lint
npm run format
composer -d lib/pkp run fix
```

### Lacunas identificadas no checkout

- `lib/pkp`, `lib/ui-library` e os 16 plugins-submódulo estão **vazios** (não inicializados).
- `node_modules/` e `lib/pkp/lib/vendor/` **não existem** (dependências não instaladas).
- O `composer.lock` do núcleo (`lib/pkp/composer.lock`) não está disponível localmente; as versões do núcleo acima são as **restrições** declaradas, não versões resolvidas. Para versões exatas, rode `composer -d lib/pkp install` e consulte o lock gerado.

---

## 8. Fontes consultadas

- `package.json`, `package-lock.json`
- `plugins/themes/eidos/package.json`, `plugins/themes/eidos/package-lock.json`
- `plugins/paymethod/paypal/composer.json`, `plugins/paymethod/paypal/composer.lock`
- `.gitmodules`, `git ls-tree HEAD`
- `README.md` (seção *Requirements*)
- `.github/workflows/main.yml`
- `dbscripts/xml/version.xml`
- Manifestos upstream de `pkp/pkp-lib`, `pkp/ui-library`, `pkp/citationStyleLanguage` e `pkp/crossref-ojs` nos commits fixados
