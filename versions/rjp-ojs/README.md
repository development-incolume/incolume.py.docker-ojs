# rjp-ojs

Imagem Docker do Open Journal Systems (OJS) para a Revista Jurídica da
Presidência, derivada do `rjp-0-8-0` com duas mudanças estruturais:

- **Apache → nginx** (PHP-FPM via socket unix);
- **PHP 8.1 → PHP 8.2** (`php:8.2-fpm-alpine`, 8.2.36 em 02/12/2026).

## Escopo

| Item | Versão |
|------|--------|
| Base | `php:8.2-fpm-alpine` (Alpine 3.24) |
| PHP | 8.2.36 |
| Servidor web | nginx 1.30 |
| OJS | `3_3_0-23` (default; configurável) |
| Banco | MySQL/MariaDB ou PostgreSQL |

O PHP 8.2 é a última branch compatível com a linha OJS 3.3 e expira em
**31/12/2026**. O diagnóstico completo está em
[`docs/analysis_artifacts/compatibilidade-ojs-3.3.0-15-php.md`](docs/analysis_artifacts/compatibilidade-ojs-3.3.0-15-php.md).

## Construir

```shell
docker build -t incolume/rjp-ojs:0.1.0 .
```

Com proxy corporativo:

```shell
docker build \
  --build-arg HTTP_PROXY="10.1.101.101:8080" \
  --build-arg HTTPS_PROXY="10.1.101.101:8080" \
  -t incolume/rjp-ojs:0.1.0 .
```

Para reproduzir uma versão específica do OJS:

```shell
docker build --build-arg OJS_VERSION=3_3_0-15 -t incolume/rjp-ojs:3.3.0-15 .
```

> A `3_3_0-15` é a versão analisada no relatório de compatibilidade e **não
> deve ir para produção** (CVEs abertos, inclusive CVE-2024-56525).

## Executar com Docker Compose (recomendado)

```shell
cp dotenv .env          # ajuste portas/senhas/SERVERNAME
docker compose up -d --build
```

Acesso: `http://localhost:8081` (redireciona para HTTPS pelo OJS) ou
`https://localhost:1443`.

Serviços: `db` (MariaDB 10.11), `ojs` (nginx+php-fpm), `pgsql`
(PostgreSQL 16, opcional) e `pgadmin`. Para subir só OJS+MariaDB:

```shell
docker compose up -d --build db ojs
```

Para usar PostgreSQL em vez de MariaDB, ajuste no `.env`:
`OJS_DB_HOST=pgsql`, `OJS_DB_USER/NAME/PASSWORD` conforme `POSTGRES_*` e
suba `pgsql ojs`.

Volumes locais ao projeto (em `./volumes/`):

| Volume | Montagem | Conteúdo |
|--------|----------|----------|
| `./volumes/private` | `/var/www/files` | arquivos privados |
| `./volumes/public` | `/var/www/html/public` | arquivos públicos |
| `./volumes/config` | `/var/www/conf` | `config.inc.php` persistido (symlink) |
| `./volumes/db` | `/var/lib/mysql` | dados MariaDB |
| `./volumes/logs/db` | `/var/log/mysql` | logs MariaDB |
| `./volumes/migration` | `/docker-entrypoint-initdb.d` | SQL inicial |
| `./volumes/pgdata` | `/var/lib/postgresql/data` | dados PostgreSQL |
| `./volumes/pgadmin` | `/var/lib/pgadmin` | dados pgAdmin |

> O `config.inc.php` é semeado em `./volumes/config/` no primeiro start e o
> container cria um symlink para ele. Isso preserva a instalação após
> `docker compose down/up` e rebuilds.

## Executar (docker run)

```shell
docker run -d --name rjp-ojs \
  -p 8081:80 -p 1443:443 \
  -e SERVERNAME=localhost \
  -e OJS_DB_HOST=db \
  -e OJS_DB_USER=ojs \
  -e OJS_DB_PASSWORD=ojs \
  -e OJS_DB_NAME=ojs \
  -v rjp-files:/var/www/files \
  -v rjp-public:/var/www/html/public \
  incolume/rjp-ojs:0.1.0
```

Para instalar automaticamente no primeiro start, use `OJS_CLI_INSTALL=1`
(o banco precisa estar acessível).

> O instalador grava `base_url` com o `SERVERNAME` informado e o OJS passa a
> recusar outros hosts (`400 Bad Request: Server host ... not allowed`).
> Acesse pelo nome configurado, ou libere hosts extras em
> `[general] allowed_hosts` no `config.inc.php`.

> O redirecionamento HTTP → HTTPS vem do próprio OJS (a imagem define
> `HTTPS=on`, como no `rjp-0-8-0`); o virtual host da porta 80 não tem
> `return 301` próprio.

## Validado

- build completo (`node:20-alpine` + `php:8.2-fpm-alpine`), com `nginx -t` e
  `php-fpm -t` executados durante o build;
- instalação real contra MariaDB 10.11: 114 tabelas, admin criado,
  `installed = On`, `/var/www/files` populado;
- home e `/index/login` em `200`, `/index/install` redirecionando para o site
  depois de instalado, nenhum `warning`/`deprecated` no HTML;
- `restart` idempotente: certificado reaproveitado e `server_name` mantido.

## Variáveis de ambiente

| Variável | Default | Descrição |
|----------|---------|-----------|
| `SERVERNAME` | `localhost` | `server_name` do nginx e CN do certificado |
| `OJS_CLI_INSTALL` | `0` | `1` instala via web quando `installed = Off` |
| `OJS_BASE_URL` | — | força `base_url` no config (ex.: `https://localhost:1443`) |
| `OJS_DB_HOST` | `localhost` | host do banco |
| `OJS_DB_USER` | `ojs` | usuário |
| `OJS_DB_PASSWORD` | — | senha (obrigatória para `OJS_CLI_INSTALL=1`) |
| `OJS_DB_NAME` | `ojs` | base |
| `OJS_VERSION` | `3_3_0-23` | tag do OJS usada no build |
| `OJS_WEB_CONF` | `/etc/nginx/http.d/ojs.conf` | config do virtual host |
| `OJS_CONF` | `/var/www/html/config.inc.php` | config do OJS |

## Volumes

- `/var/www/files` — arquivos privados (submissões, galleys, backups);
- `/var/www/html/public` — arquivos públicos.
- `/var/www/conf` — quando montado, o `config.inc.php` é persistido ali e
  symlinkado; recomendado no compose.

## Comandos auxiliares

| Comando | Função |
|---------|--------|
| `ojs-start` | entrypoint (cron + php-fpm + nginx) |
| `ojs-pre-start` | ajusta `server_name`, `restful_urls` e certificado |
| `ojs-cli-install` | instalação inicial via HTTP |
| `ojs-upgrade` | `php tools/upgrade.php upgrade` |
| `ojs-migrate` | migração assistida a partir de `/var/www/files/migration` |
| `ojs-patch <url>` | aplica um commit `.patch` no código |
| `ojs-variable <var> <valor>` | altera uma variável do `config.inc.php` |
| `ojs-run-scheduled` | tarefas agendadas (cron horário) |

## Estrutura

```
Dockerfile
docker-compose.yml           # stack local (db + ojs + pgsql + pgadmin)
dotenv                       # template -> copie para .env
exclude.list                 # arquivos removidos da imagem final
root/
  etc/nginx/nginx.conf
  etc/nginx/http.d/ojs.conf
  etc/nginx/snippets/ojs-common.conf
  usr/local/etc/php/conf.d/0-ojs.ini
  usr/local/etc/php-fpm.d/zz-ojs.conf
  usr/local/bin/ojs-*
volumes/                     # dados locais (gitignored, só READMEs)
  config/  db/  logs/db/  migration/  pgadmin/  pgdata/  private/  public/
```

## Notas de segurança

- O código fica `root:root`; apenas `cache/`, `public/`, `files/` e
  `config.inc.php` pertencem ao usuário do PHP-FPM (`www-data`).
- Execução de PHP é bloqueada em `/lib/` e `/public/`, e só ocorre para
  arquivos `.php` existentes.
- `config.inc.php`, `cache/`, `tools/`, `dbscripts/` e arquivos `.sql/.log/.ini/.sh`
  são negados no nginx.
- O certificado é autoassinado e gerado no start (mesmo comportamento do
  `rjp-0-8-0`); em produção, monte um certificado válido em
  `/etc/ssl/nginx/server.{pem,key}`.
- A imagem oficial não ativa `php.ini-production`, então o `0-ojs.ini` fixa
  `display_errors=Off`, `log_errors=On` (`/dev/stderr`) e
  `error_reporting` sem `E_DEPRECATED`/`E_STRICT`.
- `exclude.list` é o do `rjp-0-8-0` com **uma correção**: a linha que apagava
  `plugins/paymethod/paypal/vendor/symfony/event-dispatcher/` foi removida —
  é dependência declarada do `omnipay/common` e o plugin quebrava sem ela.
- PHP 8.2 sai de suporte em **31/12/2026**. Para 2027+, migrar para OJS 3.5 LTS
  com PHP 8.3+.
