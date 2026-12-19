# Specificação Técnica — Reestruturação Estrutura do Projeto

**Status:** Rascunho  
**Versão:** 1.0.0  
**Data:** 2026-12-19  
**Autor:** Ricardo **Brito** do Nascimento (Britodfbr)  
**Coautor:** Gru COO (OpenCode, nemotron-3.5-super-vl-free) <dev@incolume.com.br>  
**Issue:** #4 (centralizadora/discursiva)  
**ADR vinculado:** `docs/analysis_artifacts/ADR.md`  
**PRD vinculado:** `docs/analysis_artifacts/PRD.md`

## 1. Árvore-alvo

```text
.
├── AGENTS.md
├── pyproject.toml
├── uv.lock
├── version.txt
├── .env.example                  # modelo (senhas mascaradas); .env não versionado
├── compose.yml                   # base unificada na raiz
├── docker/                       # comum — fonte única de verdade
│   ├── compose/                  # overrides por stack: <stack>.yml
│   │   ├── ojs-lab.yml
│   │   ├── rjp-ojs.yml
│   │   ├── ojs-3-2-1-4.yml
│   │   └── rjp-0-<n>.yml         # uma por stack legado
│   ├── ojs/                      # Dockerfile base unificado da imagem OJS
│   │   └── Dockerfile            # recebe o que varia via ARG
│   ├── nginx/                    # migrado de incolume_docker_ojs/nginx
│   ├── apache/
│   └── scripts/                  # scripts comuns de build/entrypoint
├── src/                          # código Python (mantido)
│   └── ojs/
├── stacks/                       # ex-versions/ — uma pasta por stack/variante
│   ├── ojs-lab/
│   ├── rjp-ojs/
│   ├── ojs-3-2-1-4/
│   ├── rjp-0-1-0/
│   │   ...
│   └── rjp-0-9-0/
├── docs/
│   └── analysis_artifacts/
│       ├── ADR.md
│       ├── PRD.md
│       ├── SPEC.md
│       └── plan-sprint-0001.md
└── wt/                           # worktrees locais de tarefa
```

## 2. Componentes

### 2.1 `compose.yml` (raiz)
- Base unificada: redes, volumes comuns, serviços base sem imagem fixa.
- Não contém senhas nem segredos.
- Referenciado por todos os overrides de stack via `-f`.

### 2.2 `docker/compose/<stack>.yml`
- Um arquivo por stack ativa: `ojs-lab`, `rjp-ojs`, `ojs-3-2-1-4`, `rjp-0-1-0` … `rjp-0-9-0`.
- Cada um referencia o Dockerfile base em `docker/ojs/Dockerfile`.
- Passa `build.args` (ex.: `OJS_VERSION`, `PHP_VERSION`) e `environment` próprios da stack.
- Não duplica lógica de build.

### 2.3 `docker/ojs/Dockerfile`
- Único ponto de verdade para a imagem base do OJS.
- Recebe variações via `ARG`: `OJS_VERSION`, `PHP_VERSION`, dependências opcionais.
- Sem senhas hardcoded.

### 2.4 `docker/nginx/`, `docker/apache/`, `docker/scripts/`
- Configurações e scripts comuns, migrados/consolidados de `incolume_docker_ojs/nginx` e locais.
- Nenhuma lógica específica de versão aqui.

### 2.5 `stacks/`
- Ex-`versions/`. Cada subpasta contém apenas o que varia por stack: `.env` local, artefatos, override específico.
- Nenhum Dockerfile duplicado aqui (exceto exceção documentada).

### 2.6 `.env.example`
- Gerado a partir do `dotenv` atual, com senhas mascaradas/removidas.
- `.env` (real) não versionado; adicionado ao `.gitignore`.

### 2.7 `src/`
- Código Python existente (`src/ojs`). Mantido sem alteração de função.

## 3. Fluxo de build por stack

```bash
docker compose -f compose.yml -f docker/compose/<stack>.yml up --build
```

Validação de configuração (todas as stacks):

```bash
docker compose -f compose.yml -f docker/compose/<stack>.yml config
```

## 4. Dependências de execução (ordem)

| Bloco | Tarefas | Dependências |
|-------|---------|--------------|
| A (paralelo) | T-01 … T-06 | — |
| B | T-07, T-08 | T-01, T-06 |
| C | T-09 … T-11 | T-07, T-08 |

## 5. Critérios de aceitação

- [ ] Árvore aplicada conforme seção 1.
- [ ] `docker compose -f compose.yml -f docker/compose/<stack>.yml config` válido para **todas** as stacks atuais.
- [ ] `uv run ruff check .` verde na raiz.
- [ ] Nenhuma referência quebrada a `versions/` ou `dotenv` em `AGENTS.md`, `README.md`, `pyproject.toml` e compose.
- [ ] Nenhum segredo versionado (`.env.example` sem senhas reais).

## 6. Rastreabilidade

- Issue centralizadora: #4
- ADR: `docs/analysis_artifacts/ADR.md`
- PRD: `docs/analysis_artifacts/PRD.md`
- Plan-sprint: `docs/analysis_artifacts/plan-sprint-0001.md` (sub-issue #70)
