# Compatibilidade e vulnerabilidades — OJS 3.3.0-15 × PHP

| Campo | Valor |
|-------|-------|
| **Objeto** | Open Journal Systems **3.3.0-15** (tag `3_3_0-15`) |
| **Commit da tag** | `23b233967f44367d001516b1d4827df435195b9f` |
| **Data de lançamento** | 2023-06-27 |
| **Fonte de referência PHP** | <https://www.php.net/supported-versions.php> e <https://www.php.net/eol.php> |
| **Data de corte** | **2026-12-02** |
| **Método** | `docs/README.md` da tag, `composer.json` do `pkp-lib`, `.travis.yml`, release notes oficiais, NVD/CVE e advisories do PHP |
| **Escopo** | Compatibilidade com a linguagem PHP, CVEs do OJS 3.3.0-15, CVEs do runtime PHP e dependências de terceiros |
| **Versão** | 0.1.1 |
| **Status** | Rascunho t?cnico |
| **Autor** | Ricardo **Brito** do Nascimento (britodfbr) <brito@incolume.com.br> |
| **Coautor** | Nefário OpenCode <dev@incolume.com.br> |

---

## 0. Critério sobre "security fixes vencendo/vencidos"

Conforme solicitado, o relatório **não trata como proteção válida** os *security fixes* cuja janela está vencendo ou já venceu. Na prática, isso significa:

1. **Janelas de suporte do PHP vencidas ou vencendo** (7.3, 7.4, 8.0, 8.1 e 8.2) são listadas, mas **não contam como ambiente seguro** — mesmo que ainda recebam algum patch isolado.
2. **CVEs cujo fix já foi publicado** são registradas como "fix disponível" e **excluídas do risco residual**; elas aparecem apenas como caminho de mitigação (upgrade/patch).
3. O **risco residual** é calculado sobre o que permanece sem correção aplicada no par **OJS 3.3.0-15 + PHP**.

> Observação: o OJS 3.3.0-15 é de **junho/2023**. Todos os CVEs de OJS listados abaixo foram corrigidos **depois** dele, em releases posteriores da linha 3.3. Ou seja: no 3.3.0-15 eles estão **todos abertos**, e o "fix vencido" é justamente o que ele não tem.

---

## 1. Linha do tempo oficial do PHP (php.net, 02/12/2026)

Cada branch tem **2 anos de suporte ativo** (bugs + segurança) e **2 anos adicionais apenas para segurança crítica**, totalizando 4 anos.

| Branch | Lançamento inicial | Suporte ativo até | Suporte de segurança até | Situação em 2026-12-02 |
|--------|--------------------|-------------------|--------------------------|-------------------------|
| **8.6** | 2026-11-19 | 2028-12-31 | 2030-12-31 | **Ativo** |
| **8.5** | 2025-11-20 | 2027-12-31 | 2029-12-31 | **Ativo** |
| **8.4** | 2024-11-21 | 2026-12-31 *(em 28 dias)* | 2028-12-31 | **Ativo** (ativo vence em 28 dias) |
| **8.3** | 2023-11-23 | 2025-12-31 *(vencido)* | 2027-12-31 | **Somente security fixes** |
| **8.2** | 2022-12-08 | 2024-12-31 *(vencido)* | **2026-12-31 *(em 28 dias)*** | **Somente security fixes; EOL em 28 dias** |
| 8.1 | 2021-12-02 | — | 2025-12-31 *(11 meses atrás)* | **EOL** |
| 8.0 | 2020-11-26 | — | 2023-11-26 *(3 anos atrás)* | **EOL** |
| 7.4 | 2019-11-28 | — | 2022-11-28 *(4 anos atrás)* | **EOL** |
| 7.3 | 2018-12-06 | — | 2021-12-06 *(4 anos, 11 meses atrás)* | **EOL** |

**Leitura direta:** em 02/12/2026, as únicas branches com suporte são **8.3, 8.4, 8.5 e 8.6**. A **8.2 expira em 28 dias**. As branches que o OJS 3.3 declara suportar (7.3–8.2) estão **todas em EOL ou a 28 dias do EOL**.

---

## 2. O que o OJS 3.3.0-15 declara suportar

### 2.1 Documentação oficial da tag (`docs/README.md`)

```
Recommended server requirements:
* PHP 7.3.x, 7.4.x, or 8.0.x
* MySQL >= 4.1 or PostgreSQL >= 9.5
```

> A própria tag **não lista PHP 8.1 nem 8.2**. O suporte a 8.1/8.2 só aparece na documentação de releases posteriores (a 3.3.0-23, de 18/09/2026, lista `7.3.x, 7.4.x, 8.0.x, 8.1.x, 8.2.x`).

### 2.2 Composer (`lib/pkp/composer.json`)

- `config.platform.php = 7.3.0`
- **Nenhum** `php` ou `ext-*` declarado em `require`
- Dependências resolvidas para a API do PHP 7.3

### 2.3 CI da tag (`.travis.yml`)

| Job | PHP | Banco |
|-----|-----|-------|
| Validação | 8.0 | — |
| pgsql | 7.3, 7.4, 8.0, 8.1, **8.2.0** (`LIBONIG_INSTALL=1`) | PostgreSQL 9.5 |
| mysql | 7.3, 7.4, 8.0, 8.1, **8.2.0** (`LIBONIG_INSTALL=1`) | MySQL |

Ou seja: **testado** até 8.2.0, mas **documentado** apenas até 8.0.

---

## 3. Matriz de compatibilidade — OJS 3.3.0-15 × PHP

Legenda: ✅ suportado/testado · ⚠️ funciona com ressalvas · ❌ não suportado

| PHP | Docs da tag | CI da tag | Suporte PHP em 2026-12-02 | Veredito para o 3.3.0-15 |
|-----|-------------|-----------|---------------------------|---------------------------|
| **7.3** | ✅ | ✅ | EOL desde 2021-12-06 | ⚠️ Roda, mas **inseguro** (sem patches) |
| **7.4** | ✅ | ✅ | EOL desde 2022-11-28 | ⚠️ Roda, mas **inseguro** |
| **8.0** | ✅ | ✅ | EOL desde 2023-11-26 | ⚠️ Roda, mas **inseguro** |
| **8.1** | ❌ | ✅ | EOL desde 2025-12-31 | ⚠️ Roda com bugs conhecidos; **inseguro** |
| **8.2** | ❌ | ✅ (8.2.0) | Security até **2026-12-31** | ⚠️ **Melhor opção "as-is"**, mas exige 8.2.36 e expira em 28 dias |
| **8.3** | ❌ | ❌ | Security até 2027-12-31 | ❌ Não suportado pela linha 3.3 |
| **8.4** | ❌ | ❌ | Ativo até 2026-12-31 | ❌ Não suportado pela linha 3.3 |
| **8.5** | ❌ | ❌ | Ativo até 2027-12-31 | ❌ Não suportado pela linha 3.3 |
| **8.6** | ❌ | ❌ | Ativo até 2028-12-31 | ❌ Não suportado pela linha 3.3 |

### Conclusão da matriz

> **Não existe combinação "OJS 3.3.0-15 + PHP oficialmente suportado + PHP com suporte de segurança" que se sustente depois de 31/12/2026.**
>
> - A linha 3.3 **não declara** suporte a PHP 8.3+ (nem a 3.3.0-23, de setembro/2026, mudou isso).
> - O único PHP da faixa oficial que ainda tem segurança é o **8.2**, e ele **expira em 28 dias**.
> - O 3.3.0-15 é anterior às correções de compatibilidade com PHP 8.x que entraram nas releases 3.3.0-16 a 3.3.0-21.

---

## 4. Bugs de compatibilidade com PHP 8.x no 3.3.0-15

Correções que **só existem em releases posteriores** (portanto, ausentes no 3.3.0-15):

| Issue | Problema | Corrigido em |
|-------|----------|--------------|
| #9450 | `count(): Argument #1 must be of type Countable\|array` (PHP 8) | 3.3.0-16 |
| #9307 | Fatal error no OJS 3.3 em PHP 8 | 3.3.0-17 / 3.3.0-18 |
| #9643 | Fatal error nas últimas releases do PHP 8.x | 3.3.0-17 |
| #9535 | `DOMDocument::loadXML(): Argument #1 ($source) must not be empty` | 3.3.0-17 |
| #9586 | Incompatibilidade PHP 8 ao navegar pelas categorias (OMP) | 3.3.0-17 |
| #9775 | Exportação CrossRef falha em PHP 8.2 quando a submissão não tem abstract | 3.3.0-18 |
| #10029 | Fatal error ao buscar usuários sem papel na revista | 3.3.0-18 |
| #10034 | Checkboxes de atribuição de papel instáveis em alguns ambientes PHP | 3.3.0-18 |
| #11049 | Reset de senha falha em PHP 8.1 | 3.3.0-21 |

> O 3.3.0-15 já traz alguns ajustes pontuais de PHP 8.1 (#8794 — erro fatal em assinatura institucional com PHP 8.1.16; #8663 — exportação Native XML com metadados de idioma em PHP 8), mas **não** o conjunto acima.

---

## 5. Vulnerabilidades do OJS 3.3.0-15

Todas as faixas abaixo **incluem** o 3.3.0-15 (lançado em 27/06/2023).

### 5.1 CVEs publicados

| CVE | Tipo | CVSS | Faixa afetada | Fix disponível | Observação |
|-----|------|------|---------------|----------------|------------|
| **CVE-2024-56525** | **XXE → criação de super admin + plugin backdoor** | **9.8 CRÍTICO** | `< 3.3.0.21` | 3.3.0-21 | Papel *Journal Editor* envia XML de usuário malicioso e escala para super admin no contexto da revista |
| **CVE-2023-5626** | CSRF | 8.8 (NVD) / 3.5 (huntr) | `< 3.3.0-16` | 3.3.0-16 | — |
| **CVE-2023-6671** | CSRF | 8.8 (NVD) / 6.3 (INCIBE) | 3.3.0.13 | 3.3.0-16 (mesma leva de CSRF) | Reportado pela INCIBE |
| **CVE-2023-47271** | Bypass de validação de imagem no import/export nativo (leva a RCE conforme Packet Storm) | 5.3 | `< 3.3.0-16` | 3.3.0-16 | `pkp-lib` #9464 |
| **CVE-2023-5894** | XSS armazenado | 5.4 | `< 3.3.0-16` | 3.3.0-16 | — |
| **CVE-2024-50965** | XSS | 5.4 | `< 3.3.0.16` | 3.3.0-16 | — |
| **CVE-2024-25434** | XSS armazenado (campo *Publicname*) | 5.4 | 3.3 | Release posterior da linha 3.3 | — |
| **CVE-2024-25436** | XSS armazenado (Produção / *Add Discussion*) | 6.1 | 3.3 | Release posterior da linha 3.3 | — |
| **CVE-2024-25438** | XSS armazenado (Submissão / *Add Discussion*) | 6.1 | 3.3 | Release posterior da linha 3.3 | — |
| **CVE-2024-7902** | Open redirect (`/login/signOut?source=`) | 6.1 / 4.3 | `≤ 3.4.0-6` | Release posterior | — |
| **CVE-2025-13469** | XSS em `plugins/paymethod/manual/templates/paymentForm.tpl` | 4.8 / 2.4 | 3.3.0 / 3.4.0 / 3.5.0 | Release posterior (`pkp-lib` #12022) | Exige papel elevado |
| **CVE-2026-111609** | IDOR entre revistas em assinaturas (`editSubscription`/`updateSubscription`) | 5.1 | `≤ 3.5.0-5` | 3.5.0-6 / 3.3.0-24 (previsto) | Publicado em 2026-10-16; PoC pública |

### 5.2 Falha sem CVE atribuído — "add reviewer" → Site Administrator

| Campo | Valor |
|-------|-------|
| **Referência** | `pkp-lib` issue **#13482** — *Validate user group IDs when enrolling/creating reviewers in editorial workflow* |
| **Tipo** | Escalação de privilégio (validação de `userGroupId`) |
| **Impacto** | Um editor envia o formulário de "adicionar revisor" com `userGroupId` de **Site Administrator** e a conta vira admin de todo o site |
| **Afeta** | OJS **3.3, 3.4 e 3.5** (inclui o 3.3.0-15) |
| **Fix** | Patch oficial: `pkp-lib` PR **#13486.diff** (linha 3.3); release prevista **3.3.0-24** |
| **Estado em 2026-10-16** | Pacotes oficiais de download ainda **não** incluíam o fix; apenas o patch |
| **Exploração observada** | Caso real documentado em 2026-10-15: conta antiga promovida a admin e tentativa de instalar `RqcCall.inc.php` como backdoor |

### 5.3 Contexto de exploração

A PKP declarou, no anúncio da 3.3.0-21 (23/05/2025):

> *"We are aware of reports of automated attacks against outdated versions of OJS, particularly **3.3.0-15 and older**."*

Ou seja: o 3.3.0-15 não é apenas "antigo" — ele é **citado nominalmente** como alvo de ataques automatizados.

---

## 6. Vulnerabilidades do runtime PHP relevantes

Como o OJS 3.3.0-15 só roda em PHP 7.3–8.2, interessam os CVEs que atingem essas branches.

### 6.1 Críticos recentes (2026)

| CVE | Tipo | CVSS | Afeta | Corrigido em | KEV |
|-----|------|------|-------|--------------|-----|
| **CVE-2026-109618** | RCE não autenticado ("php2shell") | **9.2** | PHP 5.4+ (mod_php, FPM, CGI, FrankenPHP, LiteSpeed) | **8.2.35**, 8.3.36, 8.4.27, 8.5.12 | ✅ 2026-10-26 |
| **CVE-2026-109619** | RCE não autenticado ("php2shell") | **9.2** | PHP 5.4+ | **8.2.35**, 8.3.36, 8.4.27, 8.5.12 | ✅ 2026-10-26 |
| **CVE-2026-115560** | Validação de entrada → RCE / modificação de arquivo / corrupção de sessão / DoS | **9.2** | 8.2–8.5 | **8.2.36**, 8.3.37, 8.4.28, 8.5.13, 8.6.0 | — |
| **CVE-2026-126714** | TOCTOU em sessão → RCE ("phpAfterShell") | **9.2** | 8.2–8.5 | **8.2.36**, 8.3.37, 8.4.28, 8.5.13, 8.6.0 | — |
| **CVE-2026-129289** | Interpretação inconsistente de HTTP → execução de código (FastCGI) | **9.2** | 8.2–8.5 | **8.2.36**, 8.3.37, 8.4.28, 8.5.13, 8.6.0 | — |
| **CVE-2026-129496** | Use-after-free → crash/RCE | **9.2** | 8.2–8.5 | **8.2.36**, 8.3.37, 8.4.28, 8.5.13, 8.6.0 | — |
| **CVE-2026-129481** | Use-after-free na limpeza de sessão → RCE | **9.2** | 8.3–8.5 | 8.3.37, 8.4.28, 8.5.13, 8.6.0 *(não listado para 8.2.36)* | — |
| **CVE-2026-129291** | Use-after-free no FPM → LPE | 8.8 | 8.2–8.5 | **8.2.36**, 8.3.37, 8.4.28, 8.5.13, 8.6.0 | — |
| **CVE-2026-129182** | Use-after-free → RCE | **9.2** | 8.5+ | 8.5.13, 8.6.0 | — |
| **CVE-2026-129474** | Use-after-free → RCE | **9.2** | 8.5+ | 8.5.13, 8.6.0 | — |
| **CVE-2026-6103** | Integer overflow no parser TAR do `phar` → injeção de entrada | 4.3 / 3.3 | `< 8.2.34`, `< 8.3.35`, `< 8.4.26`, `< 8.5.11` (e 5.6–8.1 EOL) | 8.2.34, 8.3.35, 8.4.26, 8.5.11 | — |
| **CVE-2026-6722** | RCE via use-after-free na extensão SOAP | — | Branches com SOAP | Release da linha | — |

**Consequência prática:** o **8.2.36** (19/11/2026) é o **mínimo** para a branch 8.2. Qualquer 8.2.x anterior está exposto ao php2shell e à leva de novembro/2026.

### 6.2 CVEs históricos ainda relevantes em branches EOL

Branches 7.3, 7.4, 8.0 e 8.1 **não recebem mais correções**. Qualquer CVE publicado após o EOL da branch permanece aberto para sempre. Exemplos: a própria dupla php2shell (corrigida só em 8.2+), CVE-2026-6103 (afeta 5.6–8.1 EOL) e toda a leva de novembro/2026.

---

## 7. Dependências de terceiros do 3.3.0-15 — EOL e exposição

| Dependência | Versão no 3.3.0-15 | Situação | Exposição conhecida |
|-------------|--------------------|----------|---------------------|
| `laravel/framework` | `^7.0` | **EOL** (2021) | Sem patches de segurança |
| `guzzlehttp/guzzle` | `^6.5` (lock do PayPal: **6.5.4**) | **EOL** | CVE-2022-31042, CVE-2022-31043, CVE-2022-31090, CVE-2022-31091 (corrigidos em 6.5.8) |
| `smarty/smarty` | `^4.3` (pode resolver 4.3.0) | Branch antiga | CVE-2023-28447 (XSS, corrigido em 4.3.1) |
| `tinymce/tinymce` | `4.*` (4.9.11) | **EOL** | Sem patches; editor rico exposto a XSS |
| `firebase/php-jwt` | `5.*` | Branch EOL | Sem patches |
| `doctrine/dbal` | `^2.10` | **EOL** | Sem patches |
| `league/flysystem` | `^1.0` | **EOL** | Sem patches |
| `slim/slim` | `3.*` | **EOL** | Sem patches |
| `moment` (JS) | `^2.27.0` (2.29.1) | Legado | CVE-2022-24785 (path traversal, 2.29.2) e CVE-2022-31129 (ReDoS, 2.29.4) |
| `vue` (JS) | `^2.6.12` | **EOL desde 2023-12-31** | Sem patches de segurança |
| `chart.js` (JS) | `^2.9.4` | **EOL** | Sem patches |
| `jquery` (JS) | `3.5` | Antigo | Recomendado 3.7.1 |

> O `composer.lock` do núcleo **não** está na árvore da tag; as versões exatas dependem do `composer install` com `platform.php = 7.3.0`. Já o plugin PayPal tem lock próprio e fixa versões vulneráveis (Guzzle 6.5.4, Symfony 2.8).

---

## 8. "Security fixes vencendo/vencidos" — inventário explícito

### 8.1 Janelas de suporte que vencem ou já venceram

| Ativo | Data-limite | Situação | Impacto |
|-------|-------------|----------|---------|
| **PHP 8.2** | **2026-12-31** | **Vence em 28 dias** | É o **último** PHP oficialmente compatível com OJS 3.3 |
| PHP 8.1 | 2025-12-31 | Vencido há 11 meses | Sem patches |
| PHP 8.0 | 2023-11-26 | Vencido há 3 anos | Sem patches |
| PHP 7.4 | 2022-11-28 | Vencido há 4 anos | Sem patches |
| PHP 7.3 | 2021-12-06 | Vencido há ~5 anos | Sem patches |
| OJS 3.3 (LTS) | — | 3.3.0-15 é **8 releases** atrás da 3.3.0-23 (2026-09-18) | Sem os fixes de 2023–2026 |

### 8.2 Fixes já publicados (excluídos do risco residual)

Estes CVEs **têm correção disponível** e, portanto, não entram na conta de "sem saída":

| CVE | Corrigido em |
|-----|--------------|
| CVE-2023-5626, CVE-2023-5894, CVE-2023-6671, CVE-2023-47271, CVE-2024-50965 | 3.3.0-16 |
| CVE-2024-56525 | 3.3.0-21 |
| CVE-2024-25434, CVE-2024-25436, CVE-2024-25438, CVE-2024-7902 | Releases posteriores da linha 3.3 |
| CVE-2025-13469 | Release posterior (`pkp-lib` #12022) |
| CVE-2026-111609 | 3.5.0-6 / 3.3.0-24 (previsto) |
| pkp-lib #13482 | Patch `13486.diff`; release 3.3.0-24 (prevista) |
| CVE-2026-109618/109619 | PHP 8.2.35 |
| CVE-2026-115560, -126714, -129289, -129291, -129496 | PHP 8.2.36 |
| CVE-2026-6103 | PHP 8.2.34 |

### 8.3 O que sobra como risco residual real

1. **OJS 3.3.0-15 sem upgrade** → todos os CVEs da seção 5 abertos, incluindo o **9.8 XXE** e a escalação "add reviewer".
2. **PHP 8.2 após 31/12/2026** → nenhuma correção nova; qualquer CVE futuro fica aberto.
3. **PHP 7.3–8.1** → já sem correção; php2shell e a leva de novembro/2026 **nunca** serão corrigidos nessas branches.
4. **Dependências EOL** (Laravel 7, Guzzle 6, Doctrine DBAL 2, Flysystem 1, Slim 3, Vue 2, TinyMCE 4) → sem patches, independentemente do PHP.

---

## 9. Veredito de risco

| Dimensão | Avaliação |
|----------|-----------|
| Compatibilidade funcional com PHP suportado | ❌ Nenhuma branch com suporte (8.3+) é oficialmente compatível com OJS 3.3 |
| Compatibilidade com PHP 8.2 | ⚠️ Funciona com 8.2.36, mas com bugs históricos e EOL em 28 dias |
| Segurança do OJS 3.3.0-15 | ❌ **Crítica** — XXE 9.8, escalação de privilégio, CSRF/XSS/RCE, ataques automatizados citados pela PKP |
| Segurança do runtime PHP | ❌ **Crítica** em 7.3–8.1; ⚠️ aceitável apenas em 8.2.36 até 2026-12-31 |
| Dependências de terceiros | ❌ Várias EOL sem patches |
| **Risco residual global** | 🔴 **CRÍTICO** |

> **Resumo em uma frase:** o OJS 3.3.0-15 não pode ser considerado seguro em **nenhuma** versão de PHP — as branches que ele suporta estão em EOL, a única com segurança (8.2) expira em 28 dias, e o próprio OJS acumula falhas críticas corrigidas somente em releases posteriores.

---

## 10. Recomendações

### Imediatas (antes de 31/12/2026)

1. **Atualizar o OJS** para **3.3.0-23** (ou 3.3.0-24, quando publicada) — corrige CVE-2024-56525, CSRF/XSS e a maior parte dos bugs de PHP 8.
2. **Aplicar o patch `pkp-lib` #13482** (`13486.diff` para a linha 3.3) enquanto o 3.3.0-24 não sai — fecha a escalação "add reviewer".
3. **Rodar em PHP 8.2.36** (ou superior dentro da 8.2) enquanto a branch existir. **Não** usar 7.3–8.1.
4. **Auditar** contas com papel de Site Administrator, arquivos `.php` recentes em `plugins/` e logs de `enroll-reviewer`.

### Estruturais (2027)

5. **Migrar para OJS 3.5 LTS** e **PHP 8.3/8.4/8.5** — única combinação com suporte de segurança de longo prazo.
6. **Substituir as dependências EOL** via upgrade (Laravel 7 → 12, Guzzle 6 → 7, Vue 2 → 3, TinyMCE 4 → 7).
7. **Endurecer a configuração**: `allowed_hosts`, `force_ssl`, `session_samesite`, bloqueio de SVG, diretório de arquivos fora do webroot, WAF e monitoramento de processos PHP.

### Regra de decisão

| Se… | Então… |
|-----|--------|
| Precisa manter 3.3.0-15 por compatibilidade | É **dívida de segurança crítica**; trate como sistema legado isolado, com WAF e sem exposição pública |
| Pode atualizar dentro da linha 3.3 | Vá para **3.3.0-23/24** + **PHP 8.2.36** (válido até 2026-12-31) |
| Precisa de sustentabilidade | Migre para **OJS 3.5 LTS + PHP 8.3+** |

---

## 11. Fontes

- PHP — *Supported Versions*: <https://www.php.net/supported-versions.php>
- PHP — *Unsupported Branches (EOL)*: <https://www.php.net/eol.php>
- CISA — *Critical Vulnerabilities in PHP Require Immediate Patching* (21–26/10/2026): <https://www.cisa.gov/news-events/alerts/2026/10/21/critical-vulnerabilities-php-require-immediate-patching>
- The Hacker News — *PHP Fixes 7 Critical Flaws* (19/11/2026): <https://thehackernews.com/2026/11/php-fixes-7-critical-flaws-including.html>
- PHP security advisories: <https://github.com/php/php-src/security/advisories>
- OJS 3.3.0-15 — `docs/README.md`, `package.json`, `.travis.yml`, `dbscripts/xml/version.xml` (tag `3_3_0-15`)
- OJS 3.3.0-21/23 — release notes `docs/release-notes/README-3.3.0`
- `pkp-lib` `composer.json` nas tags `3_3_0-15`, `3_3_0-21`, `3_3_0-23`
- NVD — CVE-2023-5626, CVE-2023-6671, CVE-2023-47271, CVE-2024-25434/25436/25438, CVE-2024-50965, CVE-2024-56525, CVE-2024-7902, CVE-2025-13469, CVE-2026-111609
- Open Journal Theme — *Critical OJS Vulnerability: "Add Reviewer" flaw* (17/10/2026): <https://openjournaltheme.com/the-assessor-who-became-an-ojs-admin-overnight-what-happened-why-and-how-to-fix-it>
- `pkp-lib` issue #13482 e PR #13486 (`13486.diff`)
- PKP Forum — anúncio da 3.3.0-21 (23/05/2025)
